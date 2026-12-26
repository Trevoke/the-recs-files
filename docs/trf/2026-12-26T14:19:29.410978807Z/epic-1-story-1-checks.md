# User story 1 of epic 1: a pushed tag has GitHub make the release, then publish each harness's package

Nothing is tagged on GitHub, pushed to it, released, started or uploaded by these checks. They read `.github/workflows/package.yml`, and run here the steps of its job `release` that make the release, and those of its job `package` that ask `gh` something, on a repository made for the checks, with a stand-in for `gh` and one for `packaging/build-release.sh`, with no network. What only a pushed tag shows is in `epic-1-checks.md`: checks 15 and 16 look at the release GitHub made and at its run, and check 17 at each harness's package. What the files of a release are is in its checks 2 to 9, and the text of the release in its check 11.

## Set-up

Run this once with bash, from the root of a checkout of the revision checked, and keep the path it prints: it is `Q`. It needs git, jq, util-linux, and `/usr/bin/python3` with PyYAML.

`TAG` is a tag of the repository made for the checks alone. Where the job holds a tag to a version written in the repository, set it to the tag of that version.

```bash
TAG=v0.0.0
Q=$(mktemp -d /tmp/checks.XXXXXX)
echo "$TAG" >"$Q/tag"
mkdir "$Q/source" "$Q/stand-in"
git archive HEAD -- . ':(exclude)records/store' | tar -x -C "$Q/source"
cp "$Q/source/.github/workflows/package.yml" "$Q/package.yml"

cat >"$Q/source/packaging/build-release.sh" <<'END'
echo "$*" >>"$STAND_IN/built"
if [ "$FAILS" = build ]; then echo 'stand-in: the build stopped here' >&2; exit 1; fi
mkdir -p "$1" && cd "$1" || exit 1
for one in recs-db recs-service; do
  echo "$one of $(git -C "$GITHUB_WORKSPACE" rev-parse HEAD)" >"$one-linux-amd64"
done
sha256sum recs-db-linux-amd64 recs-service-linux-amd64 >SHA256SUMS
END

(
  export HOME=$Q GIT_CONFIG_NOSYSTEM=1
  cd "$Q/source" || exit 1
  git init -q -b main
  git config user.name Ola
  git config user.email ola@example.org
  git add -A -f && git commit -qm marked
  git tag "$TAG"
  echo later >later-than-the-tag
  git add later-than-the-tag && git commit -qm later
  git clone -q --bare . "$Q/origin.git"
)

cat >"$Q/stand-in/gh" <<'END'
#!/usr/bin/python3 -I
import json, os, re, shutil, subprocess, sys
out = os.environ["STAND_IN"]
args = sys.argv[1:]
with open(out + "/gh", "a") as log:
    log.write(" ".join(args) + "\n")
def finish(tag):
    with open(out + "/made", "a") as made:
        made.write(tag + "\n")
def released():
    return open(out + "/made").read().split() if os.path.exists(out + "/made") else []
def unknown():
    sys.exit("the stand-in for gh does not know: gh " + " ".join(args))
def asked(rest, takes):
    plain, given = [], {}
    while rest:
        one = rest.pop(0)
        name, equals, value = one.partition("=")
        if one.startswith("-") and name in takes:
            given[takes[name]] = value if equals else rest.pop(0)
        elif not one.startswith("-"):
            plain.append(one)
    return plain, given
def answer(about, given):
    if "jq" in given:
        sys.exit(subprocess.run(["/usr/bin/jq", "-r", given["jq"]], input=json.dumps(about), text=True).returncode)
    print(json.dumps(about))
    sys.exit(0)
if args[:1] == ["api"]:
    plain, given = asked(args[1:], {"-q": "jq", "--jq": "jq", "-H": "header", "--header": "header", "-X": "method", "--method": "method"})
    path = re.fullmatch(r"/?repos/(?:ola/checks|\{owner\}/\{repo\})/releases/tags/([^/?]+)", plain[0] if len(plain) == 1 else "")
    if not path or given.get("method", "GET") != "GET":
        unknown()
    if path[1] not in released():
        print('{"message": "Not Found", "status": "404"}')
        sys.exit("gh: Not Found (HTTP 404)")
    if "--silent" in args:
        sys.exit(0)
    answer({"tag_name": path[1], "name": path[1], "draft": False, "prerelease": False, "id": 1}, given)
if args[:1] != ["release"]:
    sys.exit(0)
command, rest = args[1] if len(args) > 1 else "", args[2:]
if command == "view":
    plain, given = asked(rest, {"-q": "jq", "--jq": "jq", "--json": "json", "-R": "repo", "--repo": "repo", "-t": "template", "--template": "template"})
    tag = plain[0] if plain else (released() or [""])[-1]
    if tag not in released():
        sys.exit("release not found")
    about = {"tagName": tag, "name": tag, "isDraft": False, "isPrerelease": False}
    if "json" in given:
        answer({k: about.get(k) for k in given["json"].split(",")}, given)
    print(tag)
    sys.exit(0)
if command not in ("create", "upload", "edit"):
    unknown()
if os.environ.get("FAILS") == "release":
    sys.exit("stand-in: the release was refused")
takes = {"-F": "file", "--notes-file": "file", "-n": "notes", "--notes": "notes", "-t": "", "--title": "",
         "--target": "", "-R": "", "--repo": "", "--discussion-category": "", "--notes-start-tag": "", "--tag": ""}
plain, draft = [], None
while rest:
    one = rest.pop(0)
    name, equals, value = one.partition("=")
    if one.startswith("-") and name in takes:
        value = value if equals else rest.pop(0)
        if takes[name] == "file":
            value = sys.stdin.read() if value == "-" else open(value).read()
        if takes[name]:
            open(out + "/notes", "w").write(value)
    elif name in ("--draft", "-d"):
        draft = value != "false"
    elif not one.startswith("-"):
        plain.append(one)
tag, files = plain[0], plain[1:]
if command == "create" and tag in released():
    sys.exit("a release with the same tag name already exists: " + tag)
os.makedirs(out + "/files", exist_ok=True)
for one in files:
    shutil.copy(one.split("#")[0], out + "/files")
if (command == "create" and not draft) or (command == "edit" and draft is False):
    finish(tag)
END
printf '#!/bin/sh\nexit 0\n' | tee "$Q/stand-in/sudo" >"$Q/stand-in/apt-get"
chmod 755 "$Q/stand-in"/*

cat >"$Q/workflow.py" <<'END'
"""workflow.py starts TAG | triggers | job EVENT TAG | run EVENT TAG | after EVENT RESULT | marked EVENT"""
import itertools, os, re, subprocess, sys, yaml
Q = os.environ["Q"]
TAG = open(Q + "/tag").read().strip()
flow = yaml.safe_load(open(Q + "/package.yml"))
on = flow.get("on", flow.get(True))
on = {on: None} if isinstance(on, str) else {k: None for k in on} if isinstance(on, list) else on
jobs = flow["jobs"]
NAME = "ola/checks"

def git(*args, cwd=Q + "/origin.git"):
    return subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True).stdout.strip()

def contexts(event, tag):
    given = {}
    for name, one in ((on.get("workflow_dispatch") or {}).get("inputs") or {}).items():
        given[name] = tag if "tag" in name.lower() else (one or {}).get("default", "")
    pushed = event == "push"
    return {
        "github": {"event_name": event, "ref": "refs/tags/" + tag if pushed else "refs/heads/main",
                   "ref_name": tag if pushed else "main", "ref_type": "tag" if pushed else "branch",
                   "sha": git("rev-parse", (tag if pushed else "main") + "^{commit}"), "repository": NAME,
                   "repository_owner": "ola", "actor": "ola", "token": "stand-in", "run_id": "1",
                   "server_url": "https://github.com", "event": {"inputs": given}},
        "inputs": {} if pushed else given, "vars": {}, "env": {}, "steps": {}, "needs": {}, "matrix": {},
        "runner": {"os": "Linux", "arch": "X64"}, "secrets": SECRETS, "state": True}

TOKEN = re.compile(r"\s*(?:('(?:[^']|'')*')|(&&|\|\||==|!=|<=|>=|[!()<>,])|(-?\d+(?:\.\d+)?)|([A-Za-z_][\w-]*(?:\.[\w*-]+)*)|(\[|\])|\.([\w-]+))")
def text(v):
    return "" if v is None else str(v).lower() if isinstance(v, bool) else str(v)
def look(name, c):
    v = c
    for p in name.split("."):
        v = index(v, p)
    return v
class Secrets:
    def __str__(self):
        return "stand-in"
SECRETS = Secrets()
def index(v, key):
    if v is SECRETS:
        return "stand-in"
    if isinstance(v, list):
        return v[int(key)] if re.fullmatch(r"\d+", text(key)) and int(key) < len(v) else None
    if not isinstance(v, dict):
        return None
    return next((v[k] for k in v if str(k).lower() == text(key).lower()), None)
def value(source, c):
    source, at, py = source.strip(), 0, []
    start, opened = 0, []  # where the last operand starts in py, and where each open bracket's does
    while at < len(source):
        m = TOKEN.match(source, at)
        if not m:
            raise SystemExit("an expression these checks do not read: " + source)
        at = m.end()
        s, op, number, name, bracket, field = m.groups()
        if bracket == "[" or field:
            py.insert(start, "index(")
            py.append("," if bracket else ", %r)" % field)
            if bracket:
                opened.append(start)
            continue
        if bracket or op == ")":
            start = opened.pop() if opened else 0
            py.append(")")
            continue
        if op == "(":
            opened.append(len(py) - 1 if py and py[-1].startswith("call_") else len(py))
        elif not op:
            start = len(py)
        if s:
            py.append(repr(s[1:-1].replace("''", "'")))
        elif op:
            py.append({"&&": " and ", "||": " or ", "!": " not "}.get(op, op))
        elif number:
            py.append(number)
        elif source[at:].lstrip().startswith("("):
            py.append("call_" + name.lower())
        elif name in ("true", "false", "null"):
            py.append({"true": "True", "false": "False", "null": "None"}[name])
        else:
            py.append("look(%r, c)" % name)
    same = lambda a: a.lower() if isinstance(a, str) else a
    calls = {
        "call_success": lambda: c["state"], "call_failure": lambda: c["failed"] if "failed" in c else not c["state"],
        "call_always": lambda: True, "call_cancelled": lambda: False,
        "call_contains": lambda a, b: text(b).lower() in ([text(x).lower() for x in a] if isinstance(a, list) else text(a).lower()),
        "call_startswith": lambda a, b: text(a).lower().startswith(text(b).lower()),
        "call_endswith": lambda a, b: text(a).lower().endswith(text(b).lower()),
        "call_format": lambda f, *a: re.sub(r"\{(\d+)\}", lambda m: text(a[int(m[1])]), f),
        "call_hashfiles": lambda *a: "0", "call_tojson": text, "call_fromjson": lambda a: yaml.safe_load(text(a))}
    try:
        return eval("".join(py).strip(), {"__builtins__": {}, "look": look, "index": index, "c": c, **calls})
    except Exception:
        raise SystemExit("an expression these checks do not read: " + source)
def filled(v, c):
    return re.sub(r"\$\{\{(.*?)\}\}", lambda m: text(value(m[1], c)), text(v), flags=re.S)
def runs_if(condition, c):
    if condition is None:
        return c["state"]
    source = re.sub(r"^\s*\$\{\{(.*)\}\}\s*$", r"\1", text(condition), flags=re.S)
    if not re.search(r"\b(success|failure|always|cancelled)\s*\(", source):
        return bool(c["state"] and value(source, c))
    return bool(value(source, c))
def needs(name):
    n = jobs[name].get("needs") or []
    return [n] if isinstance(n, str) else n
def before(name):
    found = set()
    for n in needs(name):
        found |= {n} | before(n)
    return found

def after(event, result):
    """the jobs that start, where the job release ends with result"""
    ends, started = {}, []
    while len(ends) < len(jobs):
        for name in [n for n in jobs if n not in ends and all(m in ends for m in needs(n))]:
            c = contexts(event, TAG)
            c["state"] = all(ends[n] == "success" for n in before(name))
            c["failed"] = any(ends[n] == "failure" for n in before(name))
            c["needs"] = {n: {"result": ends[n], "outputs": {}} for n in needs(name)}
            go = runs_if(jobs[name].get("if"), c)
            ends[name] = (result if name == "release" else "success") if go else "skipped"
            if name == "release" and jobs[name].get("continue-on-error"):
                ends[name] = "success"
            if go:
                started.append(name)
    return started

def own_checkouts(name, c):
    for level in (flow, jobs[name]):
        c["env"].update({k: filled(v, c) for k, v in (level.get("env") or {}).items()})
    for step in jobs[name].get("steps") or []:
        if text(step.get("uses")).startswith("actions/checkout@"):
            given = {k: filled(v, c) for k, v in (step.get("with") or {}).items()}
            if given.get("repository", NAME) in ("", NAME):
                yield given.get("ref") or c["github"]["sha"], given.get("path") or "."

def matrices(one):
    given = (one.get("strategy") or {}).get("matrix")
    if not isinstance(given, dict):
        return [{}]
    lists = {k: v for k, v in given.items() if k not in ("include", "exclude") and isinstance(v, list)}
    found = [dict(zip(lists, v)) for v in itertools.product(*lists.values())] if lists else []
    listed = list(found)
    for more in given.get("include") or []:
        fits = [m for m in listed if all(m[k] == more[k] for k in lists if k in more)]
        for m in fits:
            m.update(more)
        if not fits:
            found.append(dict(more))
    return found or [{}]

PUSHES = re.compile(r"\bgit\b[^\n;|&]*\b(push|clone)\b|\bgh repo\b|\bsecrets\s*(\.(?!GITHUB_TOKEN\b)|\[)", re.I)

def steps(name, c, tag):
    """runs the steps of a job: whether it ended well, and whether it came to publish"""
    out = os.environ["STAND_IN"]
    one, making = jobs[name], name == "release"
    asked = published = stopped = False
    secret = [k for level in (flow, one) for k, v in (level.get("env") or {}).items() if PUSHES.search(text(v))]
    pushes = lambda step: PUSHES.search(yaml.safe_dump(step, width=10 ** 6)) or any(
        re.search(r"\b%s\b" % re.escape(k), text(step.get("run"))) for k in secret)
    places = "%s/%s-%d" % (out, name, len(os.listdir(out)))
    work, temp, home = places + "/work", places + "/temp", places + "/home"
    for folder in (work, temp, home):
        os.makedirs(folder)
    c["github"]["workspace"], c["runner"]["temp"] = work, temp
    base = {"PATH": Q + "/stand-in:/usr/bin:/bin", "HOME": home, "STAND_IN": out, "FAILS": os.environ.get("FAILS", ""),
            "CI": "true", "GITHUB_ACTIONS": "true", "GITHUB_WORKSPACE": work, "RUNNER_TEMP": temp,
            "GIT_CONFIG_NOSYSTEM": "1", "RUNNER_OS": "Linux", "RUNNER_ARCH": "X64"}
    for k in ("event_name", "ref", "ref_name", "ref_type", "sha", "repository", "actor", "run_id", "server_url"):
        base["GITHUB_" + k.upper()] = c["github"][k]
    for level in (flow, one):
        c["env"].update({k: filled(v, c) for k, v in (level.get("env") or {}).items()})
    where = {**((flow.get("defaults") or {}).get("run") or {}), **((one.get("defaults") or {}).get("run") or {})}
    for n, step in enumerate(one["steps"], 1):
        title = step.get("name") or step.get("uses") or "step %d" % n
        own = dict(c, env={**c["env"]})
        own["env"].update({k: filled(v, c) for k, v in (step.get("env") or {}).items()})
        if not runs_if(step.get("if"), own):
            print("== passed over: " + title); continue
        uses, status = text(step.get("uses")), 0
        ours = uses.startswith("actions/checkout@") and filled((step.get("with") or {}).get("repository", NAME), own) in ("", NAME)
        if not making and not ours and pushes(step):
            if asked or re.search(r"\bgit\b[^\n;|&]*\bpush\b", text(step.get("run"))):
                published = True
                print("== come to, and not run here, it publishes: " + title)
            else:
                print("== not run here, it clones or reads a secret: " + title)
            continue
        if stopped:
            print("== not run here: " + title); continue
        files = {k: "%s/%s-%d" % (temp, k, n) for k in ("ENV", "OUTPUT", "PATH", "STEP_SUMMARY")}
        for f in files.values():
            open(f, "w").close()
        if uses.startswith("actions/checkout@"):
            given = {k: filled(v, own) for k, v in (step.get("with") or {}).items()}
            if given.get("repository", NAME) not in ("", NAME):
                print("== not run here: " + title); continue
            folder = os.path.join(work, given.get("path", ""))
            ref = given.get("ref") or c["github"]["sha"]
            print("== " + title, flush=True)
            status = subprocess.run(["git", "clone", "-q", Q + "/origin.git", folder], env=base).returncode \
                or subprocess.run(["git", "-c", "advice.detachedHead=false", "checkout", "-q", re.sub("^refs/(tags|heads)/", "", ref), "--"], cwd=folder, env=base).returncode
        elif uses or re.search(r"\b(curl|wget)\b", step["run"]) or not re.search(r"\b(gh|git|build-release\.sh|GITHUB_(ENV|OUTPUT|PATH))\b" if making else r"\b(gh|GITHUB_(ENV|OUTPUT|PATH))\b", step["run"]):
            print("== not run here: " + title); continue
        else:
            asked = asked or bool(re.search(r"\bgh\b", step["run"]))
            print("== " + title, flush=True)
            script = "%s/step-%d" % (temp, n)
            open(script, "w").write(filled(step["run"], own))
            shell = step.get("shell") or where.get("shell") or ("sh -e {0}" if one.get("container") else "bash -e {0}")
            shell = {"bash": "bash --noprofile --norc -eo pipefail {0}", "sh": "sh -e {0}"}.get(shell, shell)
            env = {**base, **own["env"], **{"GITHUB_" + k: f for k, f in files.items()}}
            folder = os.path.join(work, filled(step.get("working-directory") or where.get("working-directory") or "", own))
            try:
                status = subprocess.run(shell.replace("{0}", script).split(), cwd=folder, env=env,
                                        stdin=subprocess.DEVNULL, timeout=120).returncode
            except subprocess.TimeoutExpired:
                print("the step did not end in 120 seconds"); status = 1
        print(open(files["STEP_SUMMARY"]).read(), end="", flush=True)
        told = {}
        for k in ("ENV", "OUTPUT"):
            told[k], lines = {}, open(files[k]).read().splitlines()
            while lines:
                line = lines.pop(0)
                if re.match(r"[^=]+<<", line):
                    key, end = line.split("<<", 1)
                    told[k][key] = "\n".join(iter(lambda: lines.pop(0) if lines else end, end))
                elif "=" in line:
                    key, v = line.split("=", 1)
                    told[k][key] = v
        c["env"].update(told["ENV"])
        added = open(files["PATH"]).read().split()
        base["PATH"] = ":".join([Q + "/stand-in"] + added + base["PATH"].split(":")[1:])
        result = "success" if status == 0 else "failure"
        if status:
            print("the step failed: %s, exit status %d" % (title, status), flush=True)
        kept = status and step.get("continue-on-error")
        if step.get("id"):
            c["steps"][step["id"]] = {"outputs": told["OUTPUT"], "outcome": result, "conclusion": "success" if kept else result}
        if status and not kept:
            c["state"] = False
            stopped = not making
    if one.get("continue-on-error"):
        print("the run goes on where this job fails")
    return c["state"], published

def job(event, tag):
    c = contexts(event, tag)
    if not runs_if(jobs["release"].get("if"), c):
        print("the job release does not start"); return 1
    return 0 if steps("release", c, tag)[0] else 1

def run(event, tag):
    """runs each job that starts, those that do not wait for the job release before it; writes how each ended"""
    ends = {}
    while len(ends) < len(jobs):
        ready = [n for n in jobs if n not in ends and all(m in ends for m in needs(n))]
        for name in [n for n in ready if n != "release"] or ready:
            c = contexts(event, tag)
            c["state"] = all(ends[n] == "success" for n in before(name))
            c["failed"] = any(ends[n] == "failure" for n in before(name))
            c["needs"] = {n: {"result": ends[n], "outputs": {}} for n in needs(name)}
            if not runs_if(jobs[name].get("if"), c):
                ends[name] = "skipped"
                print("= the job %s does not start" % name, flush=True)
                continue
            ends[name] = "success"
            for matrix in matrices(jobs[name]):
                print("= the job %s starts %s" % (name, " ".join(map(text, matrix.values()))), flush=True)
                own = dict(c, github=dict(c["github"]), runner=dict(c["runner"]), env={}, steps={}, state=True, matrix=matrix)
                del own["failed"]
                well, published = steps(name, own, tag)
                with open(os.environ["STAND_IN"] + "/ends", "a") as told:
                    told.write("%s %s %s\n" % (name, "well" if well else "failed", "published" if published else "nothing"))
                if not well and not jobs[name].get("continue-on-error"):
                    ends[name] = "failure"
    with open(os.environ["STAND_IN"] + "/read", "w") as told:
        told.write("the workflow was followed to its end\n")
    return 0

command, rest = sys.argv[1], sys.argv[2:]
if command == "triggers":
    for name, given in on.items():
        for key in (given or {}) if name == "push" else [""]:
            print((name + " " + key).strip())
elif command == "starts":
    def pattern(p):
        p = re.sub(r"\*\*", "\0", p.replace(".", r"\."))
        return p.replace("*", "[^/]*").replace("\0", ".*")
    tags = (on.get("push") or {}).get("tags") or []
    sys.exit(0 if any(re.fullmatch(pattern(p), rest[0]) for p in ([tags] if isinstance(tags, str) else tags)) else 1)
elif command == "job":
    sys.exit(job(*rest))
elif command == "run":
    sys.exit(run(*rest))
elif command == "after":
    print("\n".join(after(*rest)))
elif command == "marked":
    c = contexts(rest[0], TAG)
    for name in after(rest[0], "success"):
        if name != "release":
            for ref, folder in own_checkouts(name, c):
                print(name, git("rev-parse", ref + "^{commit}") or "unknown", folder)
END

cat >"$Q/functions.sh" <<'END'
TAG=$(cat "$Q/tag")
MARKED=$(git -C "$Q/origin.git" rev-parse "$TAG^{commit}")
is() { local what=$1; shift; if "$@"; then echo "yes: $what"; else echo "NO: $what"; fi; }
not() { ! "$@"; }
holds() { grep -Fq -- "$2" "$1"; }
workflow() { /usr/bin/python3 -I "$Q/workflow.py" "$@"; }
job() {
  local name=$1; shift
  R=$D/$name; mkdir -p "$R"
  STAND_IN=$R workflow job "$@" >"$R/out" 2>&1; status=$?
  sed 's/^/    /' "$R/out"
}
has_release() { mkdir -p "$D/$1"; echo "$TAG" >"$D/$1/made"; }
whole_run() {
  local name=$1; shift
  R=$D/$name; mkdir -p "$R"
  STAND_IN=$R workflow run "$@" >"$R/out" 2>&1
  sed 's/^/    /' "$R/out"
  is 'the workflow was followed, and the stand-in knew what it was asked' [ -s "$R/read" -a -z "$(grep 'the stand-in for gh does not know' "$R/out")" ]
}
packages_published() { grep -q '^package ' "$R/ends" && not grep -qE '^package (failed|well nothing)' "$R/ends"; }
none_published() { [ -s "$R/read" ] && [ -z "$(grep ' published$' "$R/ends" 2>/dev/null)" ]; }
says_no_release() { grep -vE '^(=|the step failed: |the stand-in )' "$R/out" | grep -qiw release; }
made() { [ "$(cat "$R/made" 2>/dev/null)" = "$TAG" ]; }
the_three() { [ "$(ls -A "$R/files" 2>/dev/null | LC_ALL=C sort | tr '\n' ' ')" = 'SHA256SUMS recs-db-linux-amd64 recs-service-linux-amd64 ' ]; }
from_the_tag() {
  local one
  for one in recs-db recs-service; do
    [ -n "$MARKED" ] && [ "$(cat "$R/files/$one-linux-amd64" 2>/dev/null)" = "$one of $MARKED" ] || return 1
  done
}
END

cat >"$Q/check" <<'END'
#!/usr/bin/bash
Q=$(dirname "$(readlink -f "$0")")
D=$(mktemp -d "$Q/one.XXXXXX")
{ echo '. "$Q/functions.sh"'; cat; } >"$D/body.sh"
unshare --user --net --map-current-user env -i PATH="$Q/stand-in:/usr/bin:/bin" HOME="$D" GIT_CONFIG_NOSYSTEM=1 \
  LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1 Q="$Q" D="$D" bash "$D/body.sh"
rm -rf "$D"
END
chmod 755 "$Q/check"
echo "$Q"
```

Set `Q` first in each shell the blocks are run in, and take a block without its indent, so that its last line is `END` alone. `"$Q/check"` runs a block with no network, an environment and a home of its own, no sign-in to GitHub, and the stand-ins first on its `PATH`.

A check is found so where it prints a line that opens "yes:", and none that opens "NO:". A block that prints neither was not run: report it as failing. Lines set in by four spaces are what the job printed. Of the job's steps, those that name `gh`, git, `build-release.sh`, or a file that hands a value to a later step are run, but for one that downloads with curl or wget; each other one is printed after "not run here:", since it sets up the build, which these checks do not run. Read those lines, and report one that does more than that. Of the steps of `package`, those that ask `gh` something are run, with those that only hand a value on, up to the first that fails; none is run that pushes, clones a package's repository or reads a secret, `GITHUB_TOKEN` aside. One of these the job comes to after it has asked, or that pushes, is printed after "it publishes:", and stands for the package published. The stand-in answers `gh release view` and `gh api repos/OWNER/NAME/releases/tags/TAG` by whether the release is made. "an expression these checks do not read" says that the check could not be made: report it as failing.

Once every check is run, delete the folder: `rm -rf "$Q"`.

## Checks

1. Read what starts the workflow: a pushed tag of a release does, and no pushed branch and nothing else does but a person by hand, so nothing is released before the record keeper pushes a tag, as `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` says; and the job `release` starts on it.

   ```bash
   "$Q/check" <<'END'
   is 'a pushed tag starts it' workflow starts "$TAG"
   is 'a pushed tag of another version starts it' workflow starts v12.3.4
   workflow triggers >"$D/triggers"; cat "$D/triggers"
   is 'what starts it was read' holds "$D/triggers" 'push tags'
   is 'nothing else starts it but a person by hand' [ -s "$D/triggers" -a -z "$(grep -vxE 'push tags|workflow_dispatch' "$D/triggers")" ]
   workflow after push success >"$D/started"
   is 'the job release starts on a pushed tag' grep -qx release "$D/started"
   END
   ```

2. Read each other workflow of the repository: none makes a release or publishes a harness's package, so nothing goes round the release, as `ADR-211 §Decision: Publish each harness's package only once its release is made` says. The block prints the name of each other workflow: read it too, since the block looks only for the usual commands.

   ```bash
   "$Q/check" <<'END'
   cd "$Q/source/.github/workflows"
   is 'the workflow that makes the release is there' [ -s package.yml ]
   find . -type f ! -path ./package.yml | sort >"$D/others"; cat "$D/others"
   while read -r file; do
     grep -lE 'git push|gh release|action-gh-release|repository_dispatch|gh workflow run' "$file"
   done <"$D/others" >"$D/found"
   is 'no other makes a release or pushes a package' [ -s package.yml -a ! -s "$D/found" ]
   END
   ```

3. Run the job `release` as a pushed tag starts it, the branch having moved on since the tag: it runs the one command that makes the files, on what the tag marks, and makes the release of that tag with the two binaries and SHA256SUMS, as `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed`, `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` and `IO-195 §program, §platform: The files of a release of the recs files` say; and the release says which machines linux-amd64 names, as `IO-195 §platform: The files of a release of the recs files` gives them.

   ```bash
   "$Q/check" <<'END'
   job one push "$TAG"
   is 'the job ends well' [ "$status" = 0 ]
   is 'the command was run once' [ "$(wc -l <"$R/built")" = 1 ]
   is 'the release of the tag is made' made
   is 'its files are the three' the_three
   is 'the binaries are built from what the tag marks' from_the_tag
   is 'the checksums are of these files' eval '( cd "$R/files" && sha256sum --check --strict SHA256SUMS >"$D/sums" 2>&1 )'
   tr -d '`' <"$R/notes" | tr -s '[:space:]' ' ' >"$D/text"
   for words in 'linux-amd64' 'x86-64 Linux' 'glibc 2.39 or later' 'libgcc_s.so.1'; do
     is "the release says: $words" holds "$D/text" "$words"
   done
   END
   ```

4. Follow a run started by hand with a tag whose release is made: it publishes every harness's package, as `ADR-211 §Decision: Publish each harness's package only once its release is made` allows once that release is made. This holds whether the job `release` starts by hand or not.

   ```bash
   "$Q/check" <<'END'
   has_release one
   whole_run one workflow_dispatch "$TAG"
   is 'the packages are published' packages_published
   END
   ```

5. Follow a run started by hand with a tag that was pushed and has no release: it publishes no package while there is none, and says so, as `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made` says. Then follow one with a tag that was never pushed: it publishes no package and makes no release, since nothing is released before the record keeper pushes a tag, as `ADR-210 §Consequences: Have GitHub build and make each release when its tag is pushed` says. Neither asks the run to make a release; where the job `release` starts by hand and makes the first tag's, that tag has one, and its packages may follow.

   ```bash
   "$Q/check" <<'END'
   whole_run one workflow_dispatch "$TAG"
   if made; then
     echo 'the run made the release of the tag'
     is 'what it released is built from what the tag marks' from_the_tag
   else
     is 'no package is published' none_published
     is 'the run says that there is no release' says_no_release
   fi
   whole_run two workflow_dispatch v99.99.99
   is 'a tag never pushed: no release is made' [ -s "$R/read" -a ! -e "$R/made" -a ! -e "$R/files" ]
   is 'a tag never pushed: no package is published' none_published
   END
   ```

6. Run the job where the command that makes the files fails: the run fails, says what failed, and leaves the tag with no release, as `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` says.

   ```bash
   "$Q/check" <<'END'
   export FAILS=build
   job one push "$TAG"
   is 'the command was run' [ -s "$R/built" ]
   is 'the job fails' [ "$status" != 0 ]
   is 'it says which step failed' grep -q '^the step failed: ' "$R/out"
   is 'it shows what the command said' holds "$R/out" 'stand-in: the build stopped here'
   is 'no release is made' [ -s "$R/built" -a ! -e "$R/made" ]
   is 'the run does not go on as if it had not failed' [ -s "$R/out" -a -z "$(grep '^the run goes on' "$R/out")" ]
   END
   ```

7. Run the job where the files are made and GitHub refuses the release: the run fails and says what failed, as `ADR-210 §Decision: Have GitHub build and make each release when its tag is pushed` says of any of it.

   ```bash
   "$Q/check" <<'END'
   export FAILS=release
   job one push "$TAG"
   is 'the files were made' [ -s "$R/built" ]
   is 'the release was asked for' grep -qE '^release (create|upload|edit)' "$R/gh"
   is 'the job fails' [ "$status" != 0 ]
   is 'it shows what GitHub said' holds "$R/out" 'stand-in: the release was refused'
   is 'no release is made' [ -s "$R/gh" -a ! -e "$R/made" ]
   END
   ```

8. Follow a run started by a pushed tag, where the release is made, where the build fails, and where GitHub refuses the release: every harness's package is published once the release is made, and none where it is not, as `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made` and `ADR-210 §Consequences: Have GitHub build and make each release when its tag is pushed` say. A run started by hand is in checks 4 and 5. Then read the job `release`: no step of it publishes a package.

   ```bash
   "$Q/check" <<'END'
   whole_run one push "$TAG"
   is 'the release is made' made
   is 'the packages are published' packages_published
   for fails in build release; do
     export FAILS=$fails
     whole_run "$fails" push "$TAG"
     is "the $fails fails: the job release failed" grep -q '^release failed' "$R/ends"
     is "the $fails fails: no release is made" [ -s "$R/read" -a ! -e "$R/made" ]
     is "the $fails fails: no package is published" none_published
   done
   END
   ```

9. Look at what the job `package` takes the packages from, for a pushed tag and for a start by hand: one of its checkouts of this repository is what the tag marks, since they are the packages of that tag, as `ADR-211 §Decision: Publish each harness's package only once its release is made` says. The block prints each checkout: the job, the commit, the folder it goes to, `.` being the job's own, and whether the tag marks it. Then read the job's steps: the skills are taken from the folder of the one the tag marks, and nothing but the tools that make the packages from another.

   ```bash
   "$Q/check" <<'END'
   for event in push workflow_dispatch; do
     workflow marked "$event" >"$D/from"
     while read -r name commit folder; do
       if [ "$commit" = "$MARKED" ]; then echo "$event: $name $commit $folder, as the tag marks it"; else echo "$event: $name $commit $folder, not the tag's"; fi
     done <"$D/from"
     is "$event: the job takes this repository as the tag marks it" [ -n "$MARKED" -a -n "$(grep "^package $MARKED " "$D/from")" ]
   done
   END
   ```

10. Read CONTRIBUTING.md, under Releasing, as the record keeper about to release: what it says agrees with the records. Pushing the release's tag is what they do, and no file is built or uploaded by hand; GitHub then makes the release with the binaries, as `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` says; each harness's package is published only after it; and where the run fails, there is no release and no package is published, a change to the skills' text alone included, as `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made` says. The block prints that part, or says that there is none; reading it is the check.

    ```bash
    "$Q/check" <<'END'
    awk '/^ *```/ { fence = !fence } !fence && /^#+ / { match($0, /^#+/); if (on && RLENGTH <= deep) on = 0; if (!on && /Releasing/) { on = 1; deep = RLENGTH } } on' "$Q/source/CONTRIBUTING.md" >"$D/part"
    cat "$D/part"
    is 'there is a part on releasing' [ "$(wc -l <"$D/part")" -gt 1 ]
    is 'it speaks of the tag' grep -qiw tag "$D/part"
    is 'it speaks of the release' grep -qiw release "$D/part"
    is 'it speaks of the packages' grep -qiE 'packages?' "$D/part"
    END
    ```
