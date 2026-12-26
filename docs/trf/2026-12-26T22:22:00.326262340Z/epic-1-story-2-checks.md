Run this once, in one shell, with `REV` set to the revision the checks are run on. It reads the files of that revision from git into a folder of its own, reads the records from the service by reads alone, and lists each citation in `citations.txt` there. It prints the path of the folder, which is `$T` in each check, and how many citations it found of a record that stands. Delete the folder by that path after the last check. A traceback, or a count of 0, means that the checks have not been run.

```
REPO=/home/stag/src/workbench/recs-files-relatedb
T=$(mktemp -d); echo "$T"
git -C $REPO archive "$REV" README.md service recs_db packaging docs/knowledge-base | tar -x -C "$T"
( cd $REPO/recs_db && for i in UC-265 UC-262 UI-152 BR-270 BR-272 BR-273; do
    ./recs-db --json show $i > "$T/$i.show" && ./recs-db --json lineage $i > "$T/$i.lineage"; done )
cat > "$T/citations.py" <<'PY'
import json, os, re, sys
root = sys.argv[1]
stands, withdrawn = {}, {}
for i in "UC-265 UC-262 UI-152 BR-270 BR-272 BR-273".split():
    show = json.load(open(f"{root}/{i}.show"))
    text = show["record"]["text"]
    assert show["status"] == "Accepted", i + " no longer stands"
    keys = {s["key"]: s["text"] for s in show["sections"]}
    if i.startswith("UI"):
        keys = dict(re.findall(r"^(\d+)\. (.*)$", text, re.M))
    stands[i] = (show["record"]["title"], keys)
    for p in json.load(open(f"{root}/{i}.lineage"))["predecessors"]:
        withdrawn[p["id"]] = (p["title"], i)
titles = {t for t, _ in list(stands.values()) + list(withdrawn.values())}
flat = lambda s: re.sub(r"\s*\n[ \t]*(?:#|//)?[ \t]*", " ", s)
starts = lambda s, t: s.startswith(t) and not re.match(r"\w", s[len(t):])
name = re.compile(r"\b([A-Z]{1,4}-\d+)((?:\s+(?:#\s*)?§[^:`\"]{1,120})?):\s")
for folder, dirs, files in os.walk(root):
    for f in sorted(files):
        path = os.path.join(folder, f)
        shown = os.path.relpath(path, root)
        if folder == root and f != "README.md": continue
        try: text = open(path, encoding="utf-8").read()
        except UnicodeDecodeError: continue
        for m in name.finditer(text):
            i, sections = m[1], re.findall(r"§\s*([\w-]+)", m[2])
            tail = flat(text[m.end() - 1:m.end() + 300]).lstrip()
            line = text.count("\n", 0, m.start()) + 1
            title = next((t for t in sorted(titles, key=len, reverse=True) if starts(tail, t)), None)
            if title is None and i not in stands: continue
            at = f"{shown}:{line}: {i}" + "".join(f" §{s}" for s in sections)
            if i not in stands: print("WITHDRAWN" if i in withdrawn and title == withdrawn[i][0] else "OTHER RECORD", at, "|", title)
            elif title != stands[i][0]: print("OTHER TITLE", at, "|", tail[:80])
            else:
                for s in sections:
                    if s not in stands[i][1]: print("NO SUCH SECTION", at, "|", s)
                print("STANDS", at)
                below = (l.strip() for l in text.splitlines()[line:] if l.strip() and not re.match(r"\s*(#|//)", l))
                print("    above:", next(below, "nothing"))
                for s in sections:
                    if s in stands[i][1]: print("    §" + s + ":", re.sub(r"\[\[[^\]]*\]\[([^\]]*)\]\]", r"\1", flat(stands[i][1][s])))
                whole = text.splitlines()[line - 1].strip()
                c = None if f.endswith((".md", ".org")) else re.match(r"(?:#|//)+\s*(.*)$", whole)
                if c and not re.fullmatch(re.escape(i) + r"( §[\w-]+(, §[\w-]+)*)?: " + re.escape(title), c[1]):
                    print("NOT A CITATION ALONE", at, "|", whole)
PY
python3 "$T/citations.py" "$T" > "$T/citations.txt" && grep -c "^STANDS" "$T/citations.txt"
```

1. Look for each citation of a withdrawn record of starting the service or of agreeing to a proposal: `grep -E '^(WITHDRAWN|OTHER RECORD|OTHER TITLE)' "$T/citations.txt"`. No line begins with `WITHDRAWN`: where a citation gave one of the records that `UC-265: Start the records service`, `UC-262: Agree to a proposal`, `UI-152: The reply the service gives when a start fails`, `BR-270: A start reads the copy only where the records store is missing`, `BR-272: A first start with no copy makes an empty records store` or `BR-273: A start takes only a folder not there or empty` supersedes, it gives one that stands, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has each comment cite a record by its record name. A line that begins with `OTHER RECORD` or `OTHER TITLE` is read in its file: it is found so only where it names a made-up record of an example or of test data, not one of these records under a wrong identifier or a wrong title.

2. Look for each citation of those six records that gives a section the record does not hold, or that shares its comment line with other words: `grep -E '^(NO SUCH SECTION|NOT A CITATION ALONE)' "$T/citations.txt"`. It prints nothing: each section a citation gives is in the record, and each comment is a citation and nothing else, one to a line, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.

3. Read each citation that says what a start does with the copy or with the folder of the records store: `grep -A 9 -E '^STANDS .*: (UC-265 .*§3|BR-270|BR-272|BR-273|UI-152 .*§1[23])' "$T/citations.txt"`. After each come the first line below it that is no comment, and the text of each section it gives; where that line does not show what the code or the test does, read on in the file. The section says what the code does or the test asserts there, and not another case that had the same key in a withdrawn record:
   - `UC-265 §3a, §3a1: Start the records service`: the folder holds no records store and no other file, and the copy becomes the records store;
   - `UC-265 §3b, §3b1: Start the records service`: there is no copy either, and the service starts on a new, empty records store;
   - `UC-265 §3c, §3c1: Start the records service`: the folder holds no records store and the copy cannot be read, and the service refuses to start;
   - `UC-265 §3d, §3d1: Start the records service`: the folder holds no records store but other files, and the service refuses to start and leaves the folder as it was;
   - `UI-152 §12, §13: The reply the service gives when a start fails`: the words of that refusal, §13 where `RECS_STORE` names the folder.

4. Read what `docs/knowledge-base/` says a start of the service does with a copy: `for f in "$T"/docs/knowledge-base/*.org; do awk -v f="${f##*/}" 'BEGIN { RS = "" } /[Ss]tart/ && /[Cc]op(y|ies)|clone|records\/store/ && /service|worktree/ { print "== " f; print; print "" }' "$f"; done`. Of the passages printed, read those that say what a start of the records service does, and the whole entry where a passage is not plain alone. Each says what these records say, and none says that a start puts a copy in the place of a records store that is there, or refuses because the copy holds a record change the records store lacks:
   - where the records store is there, the service starts on it, as it is, and leaves the copy as it was, whatever each holds, as `BR-270 §2, §3: A start reads the copy only where the records store is missing` says;
   - where it is missing, and its folder is not there or is empty, the copy in the worktree the service is started in becomes the records store, as `BR-270 §1: A start reads the copy only where the records store is missing` and `BR-273 §4: A start takes only a folder not there or empty` say;
   - where it is missing and the copy cannot be read, the service refuses to start, as `UC-265 §3c, §3c1: Start the records service` says.

5. Read README.md whole, `cat "$T/README.md"`, as a record keeper who has not started the service yet. It tells them, in one place or in several, each of these, and says nothing against any:
   - where the records store is there, a start is on it, as it is, with other files in its folder too, and leaves the copy at `records/store` as it was, even one that holds a record change the records store lacks, as `BR-270 §2: A start reads the copy only where the records store is missing` and `BR-273 §6: A start takes only a folder not there or empty` say;
   - where the folder is not there or is empty, the copy at `records/store` in the worktree the service is started in becomes the records store, as `BR-270 §1: A start reads the copy only where the records store is missing` and `BR-273 §4: A start takes only a folder not there or empty` say;
   - where there is no copy either, the service starts on a new, empty records store, as `BR-272 §1: A first start with no copy makes an empty records store` says;
   - where the folder holds other files and no records store, the service refuses to start, with a copy or with none, and leaves the folder as it was, as `BR-273 §1, §7: A start takes only a folder not there or empty` says.
