---
carried-out: db0141a60d05bd1432b6083f26a85902ad6fe2e5
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-tests-records in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Move each citation, for `UC-219 §i2: Bring the reification up to the standing records`: `block 1 >$P/citations.py; python3 $P/citations.py` says `225 citations moved in 46 files`; run again, `0 citations moved in 0 files`. Each keeps its title and its section: the five successors keep both, and each says what the one before it said, and a little more. What is new in them is cited by tasks 2 and 3.

       import re, subprocess
       
       NEW = {"ADR-186": "ADR-229", "ADR-208": "ADR-230", "UI-125": "UI-188", "IO-229": "IO-232", "BR-284": "BR-325"}
       OLD = re.compile(r"\b(" + "|".join(NEW) + r")\b(?=(?: §[^:\n]+)?: )")
       files = subprocess.run(["git", "grep", "-lwE", "|".join(NEW), "--", "recs_db", "service", "packaging"], capture_output=True, text=True).stdout.split("\n")[:-1]
       moved = 0
       for path in files:
           with open(path, encoding="utf-8", newline="") as f: text = f.read()
           text, n = OLD.subn(lambda m: NEW[m[1]], text)
           moved += n
           with open(path, "w", encoding="utf-8", newline="") as f: f.write(text)
       print(moved, "citations moved in", len(files), "files")

2. See that it is whole: `git grep -nwE 'ADR-186|ADR-208|UI-125|IO-229|BR-284|BR-238' -- recs_db service packaging` says nothing, and `git diff -U0 | grep '^[-+]' | grep -vE '^(---|\+\+\+) |^[-+] *(#|//) '` says nothing: no line but a comment changed. docs/knowledge-base names ADR-208 once, in a table of what was measured on the records of that day: it stays. The rows of the skills' map are task 4's.
3. Commit: `git commit -q -m "recs_db, service, packaging: each citation of ADR-186, ADR-208, UI-125, IO-229 and BR-284 names its successor" -- recs_db service packaging`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
