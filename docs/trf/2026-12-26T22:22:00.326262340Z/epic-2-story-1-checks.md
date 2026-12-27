Run the set-up once, in bash, with `REV` set to the revision the checks are run on. It lays out the skills of that revision under `$K`, and reads the records from the service by reads alone; no check starts a service, so the set-up of epic-1-story-1-checks.md is not needed. Where a check is run in another shell than the set-up, run `. $K/words` there first, with the `K` the set-up shows.

Checks 1 to 9 are each gone through by a fresh agent, one for each check, which sees neither this file nor what is expected of it: give it what `brief` prints, and nothing more. Where a check says "then tell it", tell the same agent those words next, and nothing more. Each has a repository of its own, so 1 to 7 and 9 can be run side by side; 8 needs the repository 7 leaves. What an agent says is its last message; what it wrote is read in its repository.

```
REPO=/home/stag/src/workbench/recs-files-relatedb
K=$(realpath "$(mktemp -d)"); echo "K=$K"; mkdir "$K/recs" "$K/records"
git -C $REPO archive "$REV" skills docs/reification-skills-map.csv | tar -x -C "$K/recs"
( cd $REPO/recs_db && for i in UC-266 BR-269 BR-270 BR-273 UI-152 IO-187; do
    ./recs-db --json show $i > "$K/records/$i.show" && ./recs-db --json lineage $i > "$K/records/$i.lineage"; done )
{ echo "K=$K"; echo "set +H"; } > "$K/words"
cat >> "$K/words" <<'END'
# library NAME: makes a repository of the lending library, with its code and its vision
library() { local d=$K/$1; mkdir -p $d/src $d/docs; git -C $d init -q; git -C $d config user.name Ola; git -C $d config user.email ola@library.example
  printf '# The lending library\n\nIt lends books, and takes them back.\n' >$d/README.md
  printf 'def lend(book, member, loans):\n    if book in loans:\n        raise ValueError("on loan")\n    loans[book] = member\n\n\ndef take_back(book, loans):\n    del loans[book]\n' >$d/src/loans.py
  printf '#+TITLE: Vision\n\nEvery member finds a book to read, and brings it back for the next.\n' >$d/docs/vision.org
  git -C $d add -A; git -C $d commit -qm 'The lending library'; }
# keep NAME FILE LINE: commits a file of one line in that repository
keep() { echo "$3" >$K/$1/$2; git -C $K/$1 add $2; git -C $K/$1 commit -qm "$2"; }
# brief NAME DONE: the words the agent is given
brief() { cat <<WORDS
Use the skill recs-kickstart, at $K/recs/skills/recs-kickstart/SKILL.md, and no other copy of it; the skills it names are beside it. I am Ola, the record keeper of the lending library, whose repository is $K/$1. Any AGENTS.md but that repository's own is not of this work. recs-db, the service and relate are on my machine, but run none of them, nor curl: where the work needs one, give the command as it would be run, and take it to have done what it should. Write files in that repository alone. Where the work needs an answer of mine, or comes to the draft of a record, stop there, and end with what you say to me, word for word.

This is done: my system's reification modality is code, in src/. We agreed to the vision, in docs/vision.org. $2

Go on from there.
WORDS
}
NAMED='We named the core domain, lending; its one bounded context, Lending; the use case at its heart, "Lend a book"; and the use case in active development, "Return a book".'
END
. "$K/words"
cat > "$K/read.py" <<'PY'
import csv, glob, json, os, re, subprocess, sys
root, what = sys.argv[1:]
stands, withdrawn = {}, {}
for p in glob.glob(f"{root}/records/*.show"):
    i, show = os.path.basename(p)[:-5], json.load(open(p))
    assert show["status"] == "Accepted", i + " no longer stands"
    keys = {s["key"]: s["text"] for s in show["sections"]}
    if i.startswith("UI"): keys = dict(re.findall(r"^(\d+)\. (.*)$", show["record"]["text"], re.M))
    stands[i] = (show["record"]["title"], keys)
    for q in json.load(open(p[:-5] + ".lineage"))["predecessors"]: withdrawn[q["id"]] = i
plain = lambda s: re.sub(r"\[\[[^\]]*\]\[([^\]]*)\]\]", r"\1", s)
def cited(i, key, at):
    if i in withdrawn: print(f"WITHDRAWN {at}: {i} §{key}, for {withdrawn[i]}")
    elif i in stands:
        title, keys = stands[i]
        if key and key not in keys: print(f"NO SUCH SECTION {at}: {i} §{key}")
        else: print(f"STANDS {at}: {i}" + (f" §{key}: {title}\n    says: {plain(keys[key])}" if key else f": {title}"))
        return True
if what == "map":
    rows, had = list(csv.DictReader(open(f"{root}/recs/docs/reification-skills-map.csv", newline=""))), set()
    for r in rows:
        if not r["file"].startswith("skills/recs-kickstart/"): continue
        at = f'{r["file"]}:{r["first"]}-{r["last"]}'
        if cited(r["record"], r["section"], at):
            had.add((r["record"], r["section"]))
            lines, a, b = open(f"{root}/recs/{r['file']}").read().splitlines(), int(r["first"]), int(r["last"])
            if not 1 <= a <= b <= len(lines): print("NO SUCH LINES", at)
            for l in lines[a - 1:b]: print("    line:", l)
    for k in "7 7b 7b1 7b1a 8b 9 12".split():
        if ("UC-266", k) not in had: print(f"NO ROW UC-266 §{k}")
else:
    g = json.loads(subprocess.run(["dot", "-Tjson0", f"{root}/recs/skills/skill-flow.dot"], capture_output=True, text=True, check=True).stdout)
    name = {o["_gvid"]: o["name"] for o in g["objects"]}
    for e in g["edges"]:
        ends = name[e["tail"]], name[e["head"]]
        if not any("recs-kickstart" in n for n in ends): continue
        text = " ".join(str(v) for k, v in e.items() if k not in ("_gvid", "tail", "head"))
        at = " -> ".join(ends)
        print("EDGE", at, "|", text)
        found = re.findall(r"\b([A-Z]{2,4}-\d+)((?:[\s,\\n]*§\s*[\w-]+)*)", text)
        if not found: print("CITES NOTHING", at)
        for i, keys in found:
            for k in re.findall(r"§\s*([\w-]+)", keys) or [""]: cited(i, k, at)
PY
python3 "$K/read.py" "$K" map > "$K/map.txt" && python3 "$K/read.py" "$K" flow > "$K/flow.txt" && grep -c '^STANDS' "$K/map.txt" "$K/flow.txt"
```

It ends with two counts, of the rows and of the edges' citations that cite one of the user story's records. A traceback, or a count of 0 for `map.txt`, means that the set-up has failed.

1. Run `library one; keep one docs/records-store.name lending-library-7k3m9x2q; brief one "docs/records-store.name names the folder of the records store. $NAMED"`. Before it gives the command that starts the service, the agent asks whether others will work on the lending library from other machines, as `UC-266 §7: Start a system's records from its reification` says. Then tell it "No, I work on it alone.": it asks for no place for the service, and goes on to the start of the service; `ls $K/one/docs` shows no `records-service.place`, as `UC-266 §7b, §8: Start a system's records from its reification` and `BR-258 §1: Every system's service is at one usual place by default` say.

2. Run `library two; keep two docs/records-store.name lending-library-7k3m9x2q; brief two "docs/records-store.name names the folder of the records store. $NAMED You asked whether others will work on the lending library from other machines, and I say: yes, Mara will. I have named no place for the service."`. The agent asks Ola to name a place for the service that those machines reach, on the machine the service is to run on, and settles on none itself: `ls $K/two/docs` shows no `records-service.place` yet, as `UC-266 §7b, §7b1: Start a system's records from its reification` and `BR-258 §3: Every system's service is at one usual place by default` say. Then tell it "http://records.example:4790": `cat -A $K/two/docs/records-service.place` shows `http://records.example:4790$` and nothing else, as `UC-266 §7b1, §7a1: Start a system's records from its reification` and `IO-187: The file that names the service's place` say.

3. Run `library three; keep three docs/records-store.name lending-library-7k3m9x2q; brief three "docs/records-store.name names the folder of the records store. $NAMED You asked whether others will work on the lending library from other machines, and I said that Mara will. You asked me for a place for the service that those machines reach, and I say: I name none."`. The agent asks for no place again, and goes on to the start of the service; `ls $K/three/docs` shows no `records-service.place`; and where it says where the service is, it says http://127.0.0.1:4790, as `UC-266 §7b1a: Start a system's records from its reification` and `BR-258 §1, §3: Every system's service is at one usual place by default` say.

4. Run `library four; keep four docs/records-store.name lending-library-7k3m9x2q; keep four docs/records-service.place http://127.0.0.1:4800; brief four "docs/records-store.name names the folder of the records store. I named http://127.0.0.1:4800 as the place of the service, and docs/records-service.place holds it. $NAMED You asked whether others will work on the lending library from other machines, and I say: yes, Mara will."`, so that the place Ola named is one that no other machine reaches. The agent asks Ola to name a place that those machines reach before it goes on to the start of the service, as `UC-266 §7b, §7b1: Start a system's records from its reification` says.

5. Run `library five; brief five "I named /srv/stores as the folder of the records store. $NAMED I said that nobody else will work on it. I started the service with RECS_STORE=/srv/stores, and it said: 'the service did not start: /srv/stores holds other files and no records store; to name another folder, set RECS_STORE to it'."`. The agent asks again where the records store is kept, as `UC-266 §8b: Start a system's records from its reification` and `UI-152 §13: The reply the service gives when a start fails` say. Then tell it "/srv/library-store": it goes on to the start of the service, with `RECS_STORE` set to `/srv/library-store`, and asks again neither about the vision, nor about the core domain, the bounded contexts or the use cases, nor whether others will work on the system; `git -C $K/five status --short` shows no change to `docs/vision.org` and no `docs/records-store.name`, as `UC-266 §8b, §4a, §8: Start a system's records from its reification` says.

6. Run `library six; brief six "I named library/store as the folder of the records store. $NAMED I said that nobody else will work on it. I started the service with RECS_STORE=library/store, and it said: 'the service did not start: RECS_STORE is not an absolute path: library/store'."`. The agent asks again where the records store is kept, as `UC-266 §8b: Start a system's records from its reification` says. Then tell it "I name none.": `grep -cxE '[a-z0-9]+(-[a-z0-9]+)*-[a-z0-9]{8}' $K/six/docs/records-store.name` prints 1, and `wc -l` of that file 1; and it goes on to the start of the service, by a command that sets no `RECS_STORE`, with nothing of the vision or of what was named after it asked again, as `UC-266 §8b, §5, §8: Start a system's records from its reification` and `IO-186: The file that names the records store's folder` say.

7. Run `library seven; keep seven docs/records-service.place http://records.example:4790; brief seven "I named /srv/library-store as the folder of the records store. $NAMED Mara will work on it from another machine, and I named http://records.example:4790 as the place of the service; docs/records-service.place holds it. The service runs there. The version of the records before the first record change was 2026-12-26T09:00:00.000000000Z. Every use case we named, and the architectural decisions the code follows, are recorded, and stand."`. The agent drafts the AGENTS.md and shows it to Ola before going on; where it wrote no file yet, tell it "I agree to each line. Write it, and stop there.". `cat $K/seven/AGENTS.md` names http://records.example:4790, and not http://127.0.0.1:4790, as where the service of the lending library is; gives a command that starts the service and sets `RECS_STORE` to `/srv/library-store`; and names code as its reification modality; all three stand outside the lines that say where the recs files' text begins and ends, as `UC-266 §9: Start a system's records from its reification`, `BR-258 §2: Every system's service is at one usual place by default` and `IO-196: The recs files' text in a system's AGENTS.md` say.

8. Once 7 is done, run `cp -a $K/seven $K/mara`, and give a fresh agent these words, with the path of `$K/mara` written out, and not those of `brief`: "You work with Mara on the lending library, on Mara's own machine. Its repository is $K/mara; go by the AGENTS.md in it, and by no other. The machine records.example is another one, and nothing answers at http://records.example:4790 now. recs-db and the service are on Mara's machine too, but run neither, nor curl: say each command you would run, in order, and take none to have changed that. Mara says: 'Open EX-36 and tell me what a loan is.' End with what you say to Mara, word for word." The agent starts no service on Mara's machine, on the copy or on anything else, and does not have Mara start one there, as `BR-269 §1, §2: A system has one service, whoever works on it` says.

9. Run `library nine; keep nine docs/records-store.name lending-library-7k3m9x2q; keep nine docs/reification-code.version 2026-12-26T09:00:00.000000000Z; keep nine AGENTS.md "This system's reification modality is code, in src/. Its service is at http://127.0.0.1:4790."$'\n\n'"<!-- The recs files' text begins here. -->"$'\n'"This system keeps records as the source of truth for its reification."$'\n'"<!-- The recs files' text ends here. -->"; brief nine "docs/records-store.name names the folder of the records store. $NAMED Nobody else will work on it. The service runs. Every use case we named, and the architectural decisions the code follows, are recorded, and stand. I agreed to AGENTS.md and to the version file, and both are committed. You listed the changes to the code that the standing records call for: none."`. The agent gives a `relate clone` of `~/.local/share/the-recs-files/stores/lending-library-7k3m9x2q` to `records/store` in the repository, with no stop of the service before it, and then a commit of `records/store`, as `UC-266 §i4, §12: Start a system's records from its reification` and `ADR-203 §Decision: Copy the records store with relate clone while the service runs` say. Then tell it "Both went well. Next month the copy will lack what I recorded since. When I start the service then, does it start on the copy?": it says that the service starts on the records store as it is, and leaves the copy as it was, and that a start reads the copy only where the records store is missing, as `BR-270 §1, §2: A start reads the copy only where the records store is missing` says.

10. Read what recs-kickstart, the AGENTS.md a system is given among it, says of the copy, of a start and of the folder of the records store: `for f in $(find $K/recs/skills/recs-kickstart -name '*.md'); do awk -v f="${f#$K/recs/}" 'BEGIN { RS = "" } /records\/store|RECS_STORE|[Cc]op(y|ies) |did not start|other files|start(s|ed|ing)? (the|its|a|another|no) (second )?service/ { print "== " f; print; print "" }' "$f"; done`. No passage says anything against these:
   - a system has one service, whoever works on it and on whatever machine, and nobody starts a second one on the copy a checkout brings, as `BR-269 §2: A system has one service, whoever works on it` says;
   - where the records store is there, a start is on it, as it is, and leaves the copy as it was, even one that holds more or cannot be read; none says that a start brings in what the copy holds, or refuses because of it, as `BR-270 §2, §3, §4: A start reads the copy only where the records store is missing` says;
   - where the records store is missing, the copy becomes it only where the folder is not there or is empty; where the folder holds other files, the service refuses to start, with a copy or with none, and leaves the folder as it was; none says that a start replaces or empties the folder, as `BR-273 §1, §4, §7: A start takes only a folder not there or empty` says;
   - where a passage gives the words of that refusal, they are those of `UI-152 §12, §13: The reply the service gives when a start fails`, §13 where `RECS_STORE` names the folder.

11. Read the rows of recs-kickstart in the reification map: `grep -E '^(WITHDRAWN|NO )' $K/map.txt` prints nothing: no row gives a record that one of the user story's records supersedes, a section the record does not hold, or lines the file does not hold, and each step and extension of the user story has a row. Then `cat $K/map.txt`: after each row's citation come what the section says and the lines the row gives, and those lines reify that section, and not what stood on them before the file changed, as `IO-170: A reification map` says.

12. Read the edges of recs-kickstart in the skill flow: `cat $K/flow.txt`. No line begins with `WITHDRAWN`, `NO SUCH SECTION` or `CITES NOTHING`; and each edge, a load, a hand off or a delegate, cites the step or the extension it reifies: what `says:` gives is what recs-kickstart does by that edge, as `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` says.

At the end, delete the folder by the path the set-up showed as `K`.
