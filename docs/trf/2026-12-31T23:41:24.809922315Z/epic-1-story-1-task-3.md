---
carried-out: e79356c9e656d4f9b240cb0a06a6204d554d909c
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-31-edge-held-once-skill in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2026-12-31T23:41:24.809922315Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Nothing here rests on tasks 1 and 2, and no file here is theirs. `git status --short -- skills docs/reification-skills-map.csv README.md` lists nothing.
2. The text, the map and README.md: `block 2 >$P/skill.py; python3 $P/skill.py` ends 0 and says nothing. In skills/recs-writing-records/SKILL.md two lines change, and none is added, so each row of the map keeps its lines:
   - In step 8, the first line under "Where recs-db does not say the proposal was made" takes in "The change is malformed:", for `UC-312 §2d, §2d1, §2d1a: Send a proposal`. What it says of a file sent already, a revision file among them, stays.
   - In Revise, a revision the service finds out of its form goes the way of step 8, for `UC-199 §4: Revise a proposal`, which calls UC-312.

       def sub(p, a, b):
           with open(p, encoding="utf-8") as f: s = f.read()
           assert s.count(a) == 1, (p, s.count(a), a[:80])
           with open(p, "w", encoding="utf-8") as f: f.write(s.replace(a, b))

       SKILL = "skills/recs-writing-records/SKILL.md"
       sub(SKILL, "   - recs-db refuses the file: where it says that the file was sent already,",
           "   - recs-db refuses the file, or the service finds it out of its form, as recs-db's \"The change is malformed:\" says: where the reply says that the file was sent already,")
       sub(SKILL, "where it refuses the file put right too, change nothing more in it,",
           "where recs-db refuses the file put right too, or the service finds it out of its form again, change nothing more in it,")
       sub(SKILL, "Where recs-db refuses the file, or the service could not be reached, or failed, do as step 8 says.",
           "Where recs-db refuses the file, or the service finds it out of its form, could not be reached, or failed, do as step 8 says.")

       MAP = "docs/reification-skills-map.csv"
       NEW = {"UC-310": "UC-312", "BR-321": "BR-323", "BR-300": "BR-324"}
       with open(MAP, encoding="utf-8") as f: rows = f.read().splitlines()
       out = []
       for row in rows:
           record, rest = row.split(",", 1)
           row = NEW.get(record, record) + "," + rest
           out.append(row)
           for line in ("68", "90"):
               if row == f"UC-312,1b1,{SKILL},{line},{line}":
                   out += [f"{held},{SKILL},{line},{line}" for held in ("UC-312,2d1", "UC-312,2d1a", "UI-170,8")]
       assert len(out) == len(rows) + 6 and len(set(out)) == len(out), (len(rows), len(out), len(set(out)))
       with open(MAP, "w", encoding="utf-8") as f: f.write("\n".join(out) + "\n")

       sub("README.md", "`UC-310: Send a proposal` and `UC-311: Agree to a proposal`", "`UC-312: Send a proposal` and `UC-311: Agree to a proposal`")

3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" three times.

       if git grep -qE '\b(UC-310|BR-321|BR-300)\b' -- skills docs/reification-skills-map.csv README.md CONTRIBUTING.md AGENTS.md docs/knowledge-base packaging; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if [ "$(git diff --numstat HEAD -- skills/recs-writing-records/SKILL.md | cut -f1,2)" = "$(printf '2\t2')" ]; then echo "so: two lines of the skill changed"; else echo "not so: the skill"; fi
       if [ -z "$(sort docs/reification-skills-map.csv | uniq -d)" ] && [ "$(git diff --numstat HEAD -- docs/reification-skills-map.csv | cut -f1,2)" = "$(printf '29\t23')" ]; then echo "so: the map has six rows more"; else echo "not so: the map"; fi

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "recs-writing-records: what the service finds out of its form is put right once and sent again" -- skills/recs-writing-records/SKILL.md docs/reification-skills-map.csv README.md
