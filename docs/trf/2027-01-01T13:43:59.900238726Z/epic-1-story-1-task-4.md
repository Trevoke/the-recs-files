---
carried-out: 3c6ed77eedfba47ae42bc2845b60950e2680d9f5
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-tests-records-c in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-4.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. `git status --short -- skills docs/reification-skills-map.csv` lists nothing. No file here is another task's.
2. The text and the map: `block 2 >$P/skill.py; python3 $P/skill.py` ends 0 and says nothing. For `BR-326: A test is removed or loosened only where no standing record gives what it checks`, three skills that gave the one case of BR-238 give both. Lines change and none is added, so each row of the map keeps its lines; each row of ADR-186, UI-125, IO-229 and BR-238 names the successor. No other skill text changes: what ADR-229, UI-188 and IO-232 add is done by recs-db and the service, and no skill says otherwise.

       def sub(p, a, b):
           with open(p, encoding="utf-8") as f: s = f.read()
           assert s.count(a) == 1, (p, s.count(a), a[:80])
           with open(p, "w", encoding="utf-8") as f: f.write(s.replace(a, b))
       
       sub("skills/recs-test-driven-development/SKILL.md", "only where a record it cites was withdrawn. A test that fails",
           "only where a record it cites was withdrawn, or where no standing record gives what it checks and the record keeper agrees to it. A test that fails")
       sub("skills/recs-systematic-debugging/SKILL.md", "only a withdrawn record it cites allows that.",
           "only a withdrawn record it cites allows that, or the record keeper's agreement where no standing record gives what it checks.")
       sub("skills/recs-reviewing-code/SKILL.md", "but where a record it cites was withdrawn. A new test",
           "but where a record it cites was withdrawn, or where no standing record gives what it checks and the record keeper agreed to it. A new test")
       
       NEW = {"ADR-186": "ADR-229", "UI-125": "UI-188", "IO-229": "IO-232", "BR-238": "BR-326"}
       MAP = "docs/reification-skills-map.csv"
       with open(MAP, encoding="utf-8") as f: rows = f.read().splitlines()
       rows = [(lambda record, rest: NEW.get(record, record) + "," + rest)(*row.split(",", 1)) for row in rows]
       with open(MAP, "w", encoding="utf-8") as f: f.write("\n".join(rows) + "\n")
       with open("skills/skill-flow.dot", encoding="utf-8") as f: dot = f.read()
       with open("skills/skill-flow.dot", "w", encoding="utf-8") as f: f.write(dot.replace("BR-238", "BR-326"))

3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" three times. Then the four packages: `for p in claude codex pi agy; do node packaging/build.mjs $p $P/$p v0.0.0-test >$P/$p.log 2>&1 && echo "so: $p"; done` names each.

       if git grep -qwE 'ADR-186|ADR-208|UI-125|IO-229|BR-284|BR-238' -- skills docs/reification-skills-map.csv AGENTS.md CONTRIBUTING.md; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if [ "$(git diff --numstat HEAD -- skills | cut -f1,2 | tr '\t\n' '- ')" = "1-1 1-1 1-1 3-3 " ]; then echo "so: a line of each of three skills, and three of skill-flow.dot, changed"; else echo "not so: the skills"; fi
       if [ -z "$(sort docs/reification-skills-map.csv | uniq -d)" ] && [ "$(git diff --numstat HEAD -- docs/reification-skills-map.csv | cut -f1,2)" = "$(printf '33\t33')" ]; then echo "so: 33 rows of the map changed"; else echo "not so: the map"; fi

4. Commit: `git commit -q -m "recs-test-driven-development, recs-systematic-debugging, recs-reviewing-code: a test no record gives goes where the record keeper agrees; the map of TRF-291 and TRF-292" -- skills docs/reification-skills-map.csv`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
