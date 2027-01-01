---
carried-out: 0ac15efd2828936931f2857878913ea495d26dd8
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-tests-records in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-5.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }
       tidying() { printf '%s\n' "$(plan=rework-material/plans/2027-01-01-test-tidying.md; block $1)" | sed '/./,$!d'; }

1. Once tasks 2, 3 and 4 are reviewed: `for b in a b c; do git merge -q --no-edit trf-2027-01-01-tests-records-$b || break; done`; each merges with no conflict, as no two change one file. Then `first 1 >$P/env.sh; first 2 >$P/names.exs`.
2. What tests went and came: `block 2 >$P/cmp.sh; bash $P/cmp.sh <the SHA at the top of epic-1-story-1-task-1.md>`. Of the lines that open with `<`, nine are the tests tasks 2 and 3 take out, one of which, "a field that cites the edge and is not found raises", the record keeper had not agreed to and task 6 puts back; the other two, "a field that occurs twice in the text, decided differently, raises" and "identifiers of any other prefix come after PERF", are renamed, and stand again under `>`. Of the five under `>`, those are two; two are of record_in_file_test.exs, on empty lines; one is of edge_moves_agree_test.exs, which its loop makes twice. Any other line: stop.

       names() {
         for f in $(git ls-tree -r --name-only $1 -- recs_db/test service/test | grep '_test.exs$'); do
           git show $1:$f | sed -nE 's/^ *test "(.*)"(, .*)? do$/\1/p' | sed "s|^|$(basename $f): |"
         done | sort
       }
       diff <(names $1) <(names HEAD) | grep '^[<>]' | cut -c1-150

3. The test that each test has a citation, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. Its text is that of step 26 of rework-material/plans/2027-01-01-test-tidying.md: `tidying 26 | sed s/MODULE/RecsDb/ >recs_db/test/recs_db/citations_test.exs; tidying 26 | sed s/MODULE/RecsService/ >service/test/recs_service/citations_test.exs`. `(. $P/env.sh; tests cited-db recs_db test/recs_db/citations_test.exs; tests cited service test/recs_service/citations_test.exs)` says `2 tests, 0 failures` twice. Where a test is named instead, its citation is owed: stop.
4. See each fail: `block 4 >$P/uncited.sh; (. $P/env.sh; . $P/uncited.sh)` takes the citation of one test out in each suite, says `2 tests, 1 failure` and then the file, the line and the name of that test, for recs_db and then for service, and puts each file back. `git status --short` then lists the two new files alone.

       uncited() {
         f=$2/test/$2/$3; [ -e $f ] || f=service/test/recs_service/$3
         cp $f $P/kept
         python3 - $f "$4" <<'PY'
       import sys
       path, name = sys.argv[1:]
       lines = open(path, encoding="utf-8").read().split("\n")
       at = next(i for i, line in enumerate(lines) if line.strip().startswith('test "' + name))
       while lines[at - 1].strip().startswith("# "):
           del lines[at - 1]
           at -= 1
       open(path, "w", encoding="utf-8").write("\n".join(lines))
       PY
         tests $1 $2 $5 | tail -1
         grep "$3:" $P/out/$1
         cp $P/kept $f
       }
       uncited uncited-db recs_db record_text_test.exs "blank lines outside" test/recs_db/citations_test.exs
       uncited uncited service former_id_test.exs "search matches an old" test/recs_service/citations_test.exs

5. Both suites whole, side by side: `(. $P/env.sh; cores=0-7 tests all-db recs_db) & (. $P/env.sh; tests all service); wait` ends `467 tests, 0 failures (11 excluded)` and `940 tests, 0 failures (7 excluded)`. Where the one check "once the service says that it answers …" of start_copy_test.exs fails, do as step 28 of rework-material/plans/2027-01-01-test-tidying.md says.
6. Commit: `git add recs_db/test/recs_db/citations_test.exs service/test/recs_service/citations_test.exs && git commit -q -m "Each test cites the record it rests on, or a heading of the knowledge base: a test of each suite holds it"`. In rework-material/plans/2027-01-01-test-tidying.md, replace false under "Task 7" with the SHA of that commit; commit it by name. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
