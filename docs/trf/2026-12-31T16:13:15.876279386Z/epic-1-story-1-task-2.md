---
carried-out: false
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-31-optionparser in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-31T16:13:15.876279386Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-31T16:13:15.876279386Z/epic-1-story-1-task-1.md; block $1); }

1. The tools: `first 1 >$P/env.sh`. `git grep -c 'UI-183' -- recs_db/lib/recs_db/cli.ex` says 3 or more, as task 1 is carried out; where it says nothing, stop.
2. Move each citation, for `UC-219 §i2: Bring the reification up to the standing records`, `UI-183: The reply recs-db gives when it is called wrongly` and `UI-184: The reply recs-db gives when the service cannot be reached or fails`: `block 2 >$P/citations.py; python3 $P/citations.py` says `134 citations moved in 17 files`; run again, `0 citations moved in 0 files`. UI-169 §1 becomes UI-183 §2, and its §2 becomes §1. It moves the citations of the tests and the code, the rows of docs/reification-skills-map.csv, whose lines stay as they are, and one in skills/skill-flow.dot. The plans under docs/trf/ keep theirs, for `ADR-224: A plan keeps the citations it was written with`; so do rework.org, rework-material/ and records/, which are not the reification.

       import re, subprocess, sys
       NEW = {"UI-169": ("UI-183", {"1": "2", "2": "1"}), "UI-151": ("UI-184", {})}
       OLD = re.compile(r"\b(UI-169|UI-151)\b((?: §[0-9]+(?:, §[0-9]+)*)?)")
       WHERE = ["recs_db/lib", "recs_db/test", "service/lib", "service/test", "skills", "docs/reification-skills-map.csv", "packaging", "README.md", "CONTRIBUTING.md", "docs/knowledge-base"]

       def moved(m):
           new, places = NEW[m[1]]
           sections = sorted((places.get(s, s) for s in re.findall(r"[0-9]+", m[2])), key=int)
           return new + (" " + ", ".join("§" + s for s in sections) if sections else "")

       files = subprocess.run(["git", "grep", "-lE", r"\bUI-(169|151)\b", "--", *WHERE], capture_output=True, text=True).stdout.split("\n")[:-1]
       count = 0
       for path in files:
           with open(path, encoding="utf-8", newline="") as f:
               text = f.read()
           text, n = OLD.subn(moved, text)
           count += n
           with open(path, "w", encoding="utf-8", newline="") as f:
               f.write(text)
       print(count, "citations moved in", len(files), "files")

3. The entry of the knowledge base the last one took the place of goes, as no comment cites it since task 1: `git rm -q docs/knowledge-base/optionparser-reads-no-json-and-json-false-as-a-boolean-option-and-refuses-both-as-a-count.org`.
4. See that it is whole: `block 4 >$P/whole.sh; bash $P/whole.sh` says "so" three times. Then `(. $P/env.sh; tests moved)` says `461 tests, 0 failures (11 excluded)`. In service/ comments alone change, so its tests are not run.

       if git grep -qE '\bUI-(169|151)\b' -- recs_db service skills docs/reification-skills-map.csv docs/knowledge-base packaging README.md CONTRIBUTING.md AGENTS.md; then echo "not so: a citation of UI-169 or UI-151 is left"; else echo "so: none is left"; fi
       if git diff -U0 HEAD -- service recs_db | grep -E '^[-+]' | grep -vE '^(---|\+\+\+) |^[-+] *# UI-1[0-9]+' | grep -q .; then echo "not so: more than a citation changed"; else echo "so: citations alone changed"; fi
       if git grep -q 'optionparser-reads-no-json' -- recs_db service skills docs/knowledge-base; then echo "not so: the old entry is cited"; else echo "so: nothing cites the old entry"; fi

5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`; `git status --short` then lists nothing. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only -z HEAD >$P/files
       git add --pathspec-from-file=$P/files --pathspec-file-nul -u
       git commit -q -m "Every citation names a record that stands, up to 2026-12-31T16:13:15.876279386Z" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --pathspec-from-file=$P/files --pathspec-file-nul
