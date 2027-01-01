---
carried-out: ba5a7b1e
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-31-edge-held-once in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2026-12-31T23:41:24.809922315Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-31T23:41:24.809922315Z/epic-1-story-1-task-1.md; block $1); }

1. The tools: `first 1 >$P/env.sh`. `git grep -c 'edge_given_twice' -- recs_db/lib/recs_db/proposal_file.ex` ends in 2, as task 1 is carried out; where it says nothing, stop.
2. Move each citation, for `UC-219 §i2: Bring the reification up to the standing records`: `block 2 >$P/citations.py; python3 $P/citations.py` says `150 citations moved in 25 files`; run again, `0 citations moved in 0 files`. Each keeps its section, as the successors keep the keys. In cli_test.exs the two checks of a change answered as malformed, sent and as a dry run, gain the citation of `UC-312 §2d, §var 2: Send a proposal`, which they hold already.

       import re, subprocess
       NEW = {"UC-310": "UC-312", "BR-321": "BR-323", "BR-300": "BR-324"}
       OLD = re.compile(r"\b(UC-310|BR-321|BR-300)\b(?=(?: §(?:var )?[0-9a-z]+(?:, §(?:var )?[0-9a-z]+)*)?: )")
       CLI = "recs_db/test/recs_db/cli_test.exs"
       FORM = "        # BR-309: A file or object not wholly in its form is refused whole\n"
       EXIT = "        # IO-182 §1: Exit statuses and streams of recs-db\n"
       SENT = FORM + EXIT + "        assert {1, reply} = CLI.run(sent.(path), malformed)"
       DRY = FORM + EXIT + "        assert CLI.run(dry.(path), malformed)"

       files = subprocess.run(["git", "grep", "-lE", r"\b(UC-310|BR-321|BR-300)\b", "--", "recs_db", "service"], capture_output=True, text=True).stdout.split("\n")[:-1]
       count = 0
       for path in files:
           with open(path, encoding="utf-8", newline="") as f:
               text = f.read()
           if path == CLI:
               for held, section in ((SENT, "§2d"), (DRY, "§2d, §var 2")):
                   assert text.count(held) == 1, held
                   text = text.replace(held, "        # UC-312 " + section + ": Send a proposal\n" + held)
           text, n = OLD.subn(lambda m: NEW[m[1]], text)
           count += n
           with open(path, "w", encoding="utf-8", newline="") as f:
               f.write(text)
       print(count, "citations moved in", len(files), "files")

3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" three times. Then `(. $P/env.sh; tests moved recs_db)` says `464 tests, 0 failures (11 excluded)`, and `(. $P/env.sh; tests moved-service service $near)` says `150 tests, 0 failures`: two of the files are Cypher the service reads.

       if git grep -qE '\b(UC-310|BR-321|BR-300)\b' -- recs_db service; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if git diff -U0 HEAD -- service recs_db | grep -E '^[-+]' | grep -vE '^(---|\+\+\+) |^[-+] *(#|//) (UC-31[02]|BR-32[134]|BR-300)\b' | grep -q .; then echo "not so: more than a citation changed"; else echo "so: citations alone changed"; fi
       if [ "$(git diff HEAD -- recs_db/test | grep -c '^+ *# UC-312 §2d')" = 2 ]; then echo "so: a malformed change is cited twice"; else echo "not so: UC-312 §2d"; fi

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only HEAD -- service recs_db >$P/files
       git commit -q -m "Every citation in the code names a record that stands, up to 2026-12-31T23:41:24.809922315Z" --pathspec-from-file=$P/files
