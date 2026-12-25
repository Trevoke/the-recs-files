Set-up, once for the file; its commands are for bash. `BASE` is the revision epic 2's work starts from, `REV` the merged revision, which is the one checked. Only the comments of `service/` and `recs_db/` are read. The records are read from a records store made for the checks, the copy the checkout holds, as `BR-247: Reification checks run on a records store of their own` gives, in a network namespace of its own, so the live service is not met; each command keeps the user's own uid there. Below, a citation is whole where it names no section, and a key is what a § names: that of a section, of a numbered line of a UI record, or of an entry `- key:` of an I/O record's list. That each record cited stands, has the title given and holds each key named is check 3 of epic-2-checks.md, run before these.

    R=/home/stag/src/workbench/recs-files-relatedb; BASE=<revision>; REV=<the merged revision>
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir "$S/home" "$S/was" "$S/held" "$S/lineage"
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    unshare -rn sh -c 'ip link set lo up; exec sleep infinity' & echo $! >$S/ns.pid; sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials unshare -U --map-user=$(id -u) --map-group=$(id -g) env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_STORE=$S/store RECS_PLACE=http://127.0.0.1:4900 "$@"; }
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    (cd $W/service && in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/service.log 2>&1 &)
    db() { (cd $W/recs_db && in_ns ./recs-db --service http://127.0.0.1:4900 "$@" </dev/null); }
    for i in $(seq 60); do db proposals >/dev/null 2>&1 && break; sleep 1; done; db proposals >/dev/null || cat $S/service.log
    # cites: each citation in a comment of the checkout it runs in, a line each: its comment, its place, its record, its sections, its title
    cat >$S/cites.py <<'EOF'
    import re, sys
    block, last = 0, None
    for l in sys.stdin:
        path, n, text = l.rstrip("\n").split(":", 2)
        if last != (path, int(n) - 1): block += 1
        last = (path, int(n))
        m = re.match(r"\s*(?:#|//|/?\*+)+\s*([A-Z]+-\d+)(?: (§[^:]+))?: (.+)", text)
        if m: print(block, f"{path}:{n}", m[1], m[2] or "", m[3], sep="\t")
    EOF
    cites() {
      find service recs_db \( -name deps -o -name _build \) -prune -o -type f -regex '.*\.exs?' -print | sort | in_ns xargs elixir -e 'for f <- System.argv() do {_, cs} = Code.string_to_quoted_with_comments!(File.read!(f)); for c <- cs, do: IO.puts("#{f}:#{c.line}:#{c.text}") end' >$S/lines
      find service recs_db \( -name deps -o -name _build \) -prune -o -type f -name '*.cypher' -print | sort | xargs /usr/bin/grep -HnE '^ *(//|/?\*)' >>$S/lines
      /usr/bin/python3 $S/cites.py <$S/lines
    }
    git -C $R archive $BASE service recs_db | tar -x -C $S/was
    (cd $S/was && cites >$S/cites.was); (cd $W && cites >$S/cites.now); wc -l $S/cites.was $S/cites.now
    cut -f3 $S/cites.now | sort -u | while read -r i; do db --json show $i >$S/held/$i.json; done
    # follow: rule, each comment whose section leads on to a business rule the comment does not cite; words, each whose code holds five words together that one key of the record alone says, and does not name that key
    cat >$S/follow.py <<'EOF'
    import json, re, sys
    cites, folder, mode = sys.argv[1:]
    held, files, comments = {}, {}, {}
    for l in open(cites):
        r = l.rstrip("\n").split("\t"); comments.setdefault(r[0], []).append(r)
    def record(id):
        if id not in held: held[id] = json.load(open(f"{folder}/{id}.json"))
        return held[id]
    def keyed(id):
        d = record(id); p = {s["key"]: s["text"] for s in d.get("sections", [])}
        for m in re.finditer(r"(?m)^(?:(\d+)\. |- ([^:\n]+): )(.*)$", d.get("record", {}).get("text", "")): p.setdefault(m[1] or m[2], m[3])
        return p
    def named(r): return {k.lstrip("§") for k in re.split(r", (?=§)", r[3]) if k}
    def under(c):
        path, n = c[-1][1].rsplit(":", 1); n = int(n)
        lines = files.setdefault(path, open(path).read().split("\n"))
        indent = lambda l: len(l) - len(l.lstrip())
        out, at = [], indent(lines[n - 1])
        for l in lines[n:]:
            if re.match(r"\s*(#|//)", l) or (l.strip() and indent(l) < at): break
            out.append(l)
            if indent(l) == at and l.strip() == "end": break
        return "\n".join(out)
    def fives(t):
        w = re.findall(r"\w+", re.sub(r"\[\[[^\]]*\]\[([^\]]*)\]\]", r"\1", t).lower())
        return {" ".join(w[i:i + 5]) for i in range(len(w) - 4)}
    for c in comments.values():
        ids = {r[2] for r in c}
        for r in c:
            d, names = record(r[2]), named(r)
            if mode == "rule" and not r[2].startswith("BR-"):
                on = {e["to"] for e in d.get("cites", []) if e["rel"] == "CITES" and e["to"].startswith("BR-") and (e["from"] in names or e["from"] is None and not (names and d["sections"]))}
                if on - ids: print(r[2], r[3] or "whole", "leads on to " + ", ".join(sorted(on - ids)), r[1], sep="\t")
            if mode == "words":
                code, g = fives(under(c)), {k: fives(t) for k, t in keyed(r[2]).items()}
                names = set().union(*(named(x) for x in c if x[2] == r[2]))
                for k in g:
                    hit = (g[k] - set().union(*(g[j] for j in g if j != k))) & code
                    if hit and k not in names: print(r[2], r[3] or "whole", f"§{k} says: {min(hit)}", r[1], sep="\t")
    EOF

At the end: `cd /`; `kill $(cat $S/service.pid)`, and once it is gone `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf $S`.

Before the first check, see that `$S/cites.now` names files of `service/` and of `recs_db/`, `cut -f2 $S/cites.now | cut -d: -f1 | sort | uniq -c`, and that no file of `$S/held` is empty, `find $S/held -size 0`: an empty list makes every check hold for nothing. The lists of 2 to 6 show where to look, and a line in one is not yet a fault: each is judged by opening the record with `db show` and reading the code or the test under the comment, once for all the lines that give one record, one section and the same kind of code.

1. Run `awk -F'\t' '$4 == "" && $3 ~ /^(ADR|UC)-/' $S/cites.now`: no ADR is shown, as each part of an ADR's text has a key, Context, Decision or Consequences; and a use case is shown only where the claim is in what it says with no key, its trigger, its scope or a guarantee, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has the comment give the section carrying the claim. Fails where the record keeper is sent to a use case and has to find the step.
2. Run `(cd $W && /usr/bin/python3 $S/follow.py $S/cites.now $S/held words | sort)`: for each line, the key shown is not what carries the claim, the five words standing there by chance, or the code doing or the test asserting what the record says of every case; as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` gives. Fails where the code writes, or the test awaits, the very words one numbered line gives, and the comment cites the record whole or names another line.
3. Run `awk -F'\t' '{split($2, p, ":"); k = p[1] FS $3} $4 == "" {w[k] = w[k] " " p[2]; next} {s[k] = s[k] " " p[2] " " $4 ";"} END {for (k in w) if (k in s) print k, "whole at" w[k], "by section at" s[k]}' $S/cites.now | sort`, the files that cite one record both whole and by a section: at each line where it is cited whole, what carries the claim has no key of its own, such as a business rule's Rule paragraph or the words of a UI record before its first numbered line, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` and `UL-143: Section` give. Fails where a test plays out one numbered example of a business rule, as the tests beside it do, and is the one that does not name it.
4. Run `(cd $W && /usr/bin/python3 $S/follow.py $S/cites.now $S/held rule | sort)`: for each line, what the code does or the test asserts there rests on none of the business rules shown, only on what the record cited says itself, such as the words of a reply or the order of the steps; as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has a comment cite the business rule where the claim rests on one. Fails where a comment leads to a step that only says "as the business rule gives", or to the words of a refusal, and the business rule that decides it is cited nowhere in the comment.
5. Run `awk -F'\t' '$4 ~ /,.*,/ || $4 ~ /§(Context|i[0-9]+)(,|$)/' $S/cites.now`, the citations that name three sections or more, an ADR's Context, or a use case's interest: each section named says something the code under the comment does or the test asserts, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` and `UL-129: Citation` give. Fails where the sections were written out one after another in place of the one that carries the claim, or where the section says why someone wants a thing and another says what is done.
6. Run `for f in was now; do cut -f2,3 $S/cites.$f | sed 's/:[0-9]*\t/\t/' | sort -u >$S/in.$f; done; comm -23 $S/in.was $S/in.now | while read -r f i; do [ -s $S/lineage/$i ] || db lineage $i >$S/lineage/$i; n=$(sed -n '/^Superseded by:/,$p' $S/lineage/$i | /usr/bin/grep -oE '^ +[A-Z]+-[0-9]+' | tr -d ' ' | while read -r j; do /usr/bin/grep -xF "$f	$j" $S/in.now; done); [ -n "$n" ] || echo "$f $i"; done`, the space in `"$f	$j"` being a tab: it shows each record that a file cited at `BASE` and that the file cites no more, neither it nor a successor. For each, `git -C $R diff $BASE $REV -- <the file>` shows that the code or the test that rested on the record went too, or moved to a file that cites it, or that the record says nothing the code there does, as `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else` has a comment replaced by the citation a record supports. Fails where a comment of prose was removed with the citation in it, and the record keeper is led nowhere from code a record still decides.
