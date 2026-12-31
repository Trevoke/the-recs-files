---
carried-out: bf130d723b2f9d8bc3184dfb994ee27a1d7c034f
---
Every command is run in bash from the root of a worktree with this plan in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2026-12-31T17:23:21.884917385Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-31T17:23:21.884917385Z/epic-1-story-1-task-1.md; block $1); }

1. Nothing here rests on tasks 1 and 2, and no file here is theirs. `git status --short -- skills docs/reification-skills-map.csv README.md` lists nothing.
2. The text, the map, the skill flow and README.md: `block 2 >$P/skill.py; python3 $P/skill.py` ends 0 and says nothing. In skills/recs-writing-records/SKILL.md two lines change, and none is added, so each row of the map keeps its lines:
   - In step 8, a refused file is put right once and sent again, and a second refusal, or that of a file sent already, goes to the record keeper, for `UC-310 §1a1, §1a1a, §1b1: Send a proposal`.
   - In Revise, a refused revision file goes the way of step 8, for `UC-199 §4: Revise a proposal`, which calls UC-310.

       import csv, io, re
       def sub(p, a, b):
           with open(p, encoding="utf-8") as f: s = f.read()
           assert s.count(a) == 1, (p, s.count(a), a[:80])
           with open(p, "w", encoding="utf-8") as f: f.write(s.replace(a, b))

       SKILL = "skills/recs-writing-records/SKILL.md"
       sub(SKILL, "   - recs-db refuses the file: give the record keeper recs-db's reply, the line it points at and what is wrong there, and stop.\n",
           "   - recs-db refuses the file: put right what its reply points at, and send the file again. Where it refuses the file put right too, or refuses it as one sent already, change nothing more in the file, give the record keeper recs-db's reply, the line it points at and what is wrong there, and stop.\n")
       sub(SKILL, "Where recs-db refuses the file, stop; where the service could not be reached, or failed, do as step 8 says.",
           "Where recs-db refuses the file, or the service could not be reached, or failed, do as step 8 says.")

       MAP = "docs/reification-skills-map.csv"
       with open(MAP, encoding="utf-8") as f: rows = f.read().splitlines()
       out = []
       for row in rows:
           record, section, rest = row.split(",", 2)
           if record in ("UC-302", "UC-304"):
               record = {"UC-302": "UC-311", "UC-304": "UC-310"}[record]
           row = ",".join([record, section, rest])
           out.append(row)
           if row == "UC-310,1a1," + SKILL + ",68,68":
               out += ["UC-310," + s + "," + SKILL + ",68,68" for s in ("1a1a", "1b1")] + ["BR-310,," + SKILL + ",68,68"]
           if row == "UC-310,1a1," + SKILL + ",90,90":
               out += ["UC-310," + s + "," + SKILL + ",90,90" for s in ("1a1a", "1b1", "2c1")]
           if row == "UI-91,," + SKILL + ",95,95":
               out += ["UC-311,5f2," + SKILL + ",95,95"]
       assert len(out) == len(rows) + 7 and len(set(out)) == len(out), (len(rows), len(out), len(set(out)))
       with open(MAP, "w", encoding="utf-8") as f: f.write("\n".join(out) + "\n")

       sub("skills/skill-flow.dot", "UC-294, UC-302)", "UC-294, UC-311)")
       sub("README.md", "`UC-304: Send a proposal` and `UC-302: Agree to a proposal`", "`UC-310: Send a proposal` and `UC-311: Agree to a proposal`")

3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" three times.

       if git grep -qE '\b(UC-30[24]|DD-66)\b' -- skills docs/reification-skills-map.csv README.md CONTRIBUTING.md AGENTS.md docs/knowledge-base packaging; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if [ "$(git diff --numstat HEAD -- skills/recs-writing-records/SKILL.md | cut -f1,2)" = "$(printf '2\t2')" ]; then echo "so: two lines of the skill changed"; else echo "not so: the skill"; fi
       if [ -z "$(sort docs/reification-skills-map.csv | uniq -d)" ] && [ "$(git diff --numstat HEAD -- docs/reification-skills-map.csv | cut -f1,2)" = "$(printf '53\t46')" ]; then echo "so: the map has seven rows more"; else echo "not so: the map"; fi

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "recs-writing-records: a refused file is put right once and sent again" -- skills/recs-writing-records/SKILL.md skills/skill-flow.dot docs/reification-skills-map.csv README.md
