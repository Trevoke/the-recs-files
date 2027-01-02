---
carried-out: ffdff90e
---
Every command is run in bash from the root of a worktree with this plan in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2026-12-31T17:23:21.884917385Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-31T17:23:21.884917385Z/epic-1-story-1-task-1.md; block $1); }

1. The tools: `first 1 >$P/env.sh`. `git grep -c 'held_twice' -- service/lib/recs_service/change.ex` ends in 2, as task 1 is carried out; where it says nothing, stop.
2. Move each citation, for `UC-219 §i2: Bring the reification up to the standing records`: `block 2 >$P/citations.py; python3 $P/citations.py` says `158 citations moved in 20 files`; run again, `0 citations moved in 0 files`. UC-304 §1a1 becomes `UC-310 §1a: Send a proposal`, where recs-db refuses a file, or, in the three tests of a file sent already, `UC-310 §1b: Send a proposal`; the test of an acceptance refused because the proposal was abandoned cites `UC-311 §5f1: Agree to a proposal`.

       import re, subprocess
       OLD = re.compile(r"\b(UC-304|UC-302)\b((?: §(?:var )?[0-9a-z]+(?:, §(?:var )?[0-9a-z]+)*)?)(?=: )")
       NEW = {"UC-304": "UC-310", "UC-302": "UC-311"}
       SENT = "recs_db/test/recs_db/cli_test.exs"
       FIRST = '  test "recs-db refuses the whole proposal file sent again without its proposal keyword'
       AFTER = '  test "a proposal file whose I/O record gives its form after Grammar'
       ONCE = '  # UC-302 §5b1: Agree to a proposal\n  # BR-202 §3: A proposal is accepted or abandoned once\n'

       files = subprocess.run(["git", "grep", "-lE", r"\bUC-30[24]\b", "--", "recs_db", "service"], capture_output=True, text=True).stdout.split("\n")[:-1]
       count = 0
       for path in files:
           with open(path, encoding="utf-8", newline="") as f:
               text = f.read()
           begin = end = -1
           if path == SENT:
               assert text.count(FIRST) == text.count(AFTER) == text.count(ONCE) == 1
               text = text.replace(ONCE, ONCE.replace("§5b1", "§5f1"))
               begin, end = text.rindex("\n\n", 0, text.index(FIRST)), text.index(AFTER)

           def moved(m):
               refused = "§1b" if begin <= m.start() < end else "§1a"
               sections = re.sub(r"§1a1\b", refused, m[2]) if m[1] == "UC-304" else m[2]
               return NEW[m[1]] + sections

           text, n = OLD.subn(moved, text)
           count += n
           with open(path, "w", encoding="utf-8", newline="") as f:
               f.write(text)
       print(count, "citations moved in", len(files), "files")

3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" three times. Then `(. $P/env.sh; tests moved recs_db)` says `462 tests, 0 failures (11 excluded)`. In service/ comments alone change, so its tests are not run again.

       if git grep -qE '\b(UC-30[24]|DD-66)\b' -- recs_db service; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if git diff -U0 HEAD -- service recs_db | grep -E '^[-+]' | grep -vE '^(---|\+\+\+) |^[-+] *# UC-3[0-9]+ ' | grep -q .; then echo "not so: more than a citation changed"; else echo "so: citations alone changed"; fi
       if [ "$(git diff HEAD -- recs_db/test | grep -c '^+ *# UC-310 §1b: ')" = 5 ]; then echo "so: a file sent already is cited 5 times"; else echo "not so: UC-310 §1b"; fi

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only HEAD -- service recs_db >$P/files
       git commit -q -m "Every citation in the code names a record that stands, up to 2026-12-31T17:23:21.884917385Z" --pathspec-from-file=$P/files
