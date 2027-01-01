---
carried-out: 00d9ec3caba36ee46332888f9f5359aaf97c681c
---
Every command is run in bash from the root of a worktree with the branch trf-2027-01-01-migration-over in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T01:12:44.056968729Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T01:12:44.056968729Z/epic-1-story-1-task-1.md; block $1); }

1. The tools: `first 1 >$P/env.sh`. `git grep -c 'identifier_fault' -- recs_db/lib/recs_db/record_in_file.ex` ends in 2, as task 1 is carried out; where it says nothing, stop.
2. Move each citation, for `UC-219 §i2: Bring the reification up to the standing records`: `block 2 >$P/citations.py; python3 $P/citations.py` says `63 citations moved and 4 dropped in 19 files`; run again, `0 citations moved and 0 dropped in 0 files`. Each keeps its section, as the successors keep the keys. A citation of ADR-223 goes to `UI-185 §5: The reply that shows a record`, which gives what the code under it does; where UI-185 is cited on the line above it, it is dropped.

       import re, subprocess
       NEW = {"UI-181": "UI-185", "IO-201": "IO-231"}
       OLD = re.compile(r"\b(UI-181|IO-201)\b(?=(?: §[0-9a-z]+(?:, §[0-9a-z]+)*)?: )")
       GONE = re.compile(r"^ *# ADR-223 §(?:Decision|Consequences): Migrate the records once, in place$")
       SHOWS = re.compile(r"^ *# UI-185\b")

       files = subprocess.run(["git", "grep", "-lE", r"\b(UI-181|IO-201|ADR-223)\b", "--", "recs_db", "service"], capture_output=True, text=True).stdout.split("\n")[:-1]
       moved = dropped = 0
       for path in files:
           with open(path, encoding="utf-8", newline="") as f:
               text = f.read()
           text, n = OLD.subn(lambda m: NEW[m[1]], text)
           moved += n
           out = []
           for line in text.split("\n"):
               if GONE.match(line):
                   if out and SHOWS.match(out[-1]):
                       dropped += 1
                       continue
                   line = line[:line.index("#")] + "# UI-185 §5: The reply that shows a record"
                   moved += 1
               out.append(line)
           with open(path, "w", encoding="utf-8", newline="") as f:
               f.write("\n".join(out))
       print(moved, "citations moved and", dropped, "dropped in", len(files), "files")

3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" twice. Then `(. $P/env.sh; tests moved recs_db)` says `466 tests, 0 failures (11 excluded)`, and `(. $P/env.sh; tests moved-service service $near)` says `509 tests, 0 failures`.

       if git grep -qE '\b(UI-181|IO-201|ADR-223)\b' -- recs_db service; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if git diff -U0 HEAD -- service recs_db | grep -E '^[-+]' | grep -vE '^(---|\+\+\+) |^[-+] *# (UI-18[15]|IO-2[03]1|ADR-223)\b' | grep -q .; then echo "not so: more than a citation changed"; else echo "so: citations alone changed"; fi

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only HEAD -- service recs_db >$P/files
       git commit -q -m "Every citation in the code names a record that stands, up to 2027-01-01T01:12:44.056968729Z" --pathspec-from-file=$P/files
