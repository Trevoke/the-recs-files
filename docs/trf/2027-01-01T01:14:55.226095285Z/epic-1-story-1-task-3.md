---
carried-out: d91ac328068616e1d414a82cbc985a488500ecca
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-start-says-skill in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T01:14:55.226095285Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Nothing here rests on tasks 1 and 2, and no file here is theirs. `git status --short -- skills docs/reification-skills-map.csv` lists nothing.
2. The text and the map: `block 2 >$P/skill.py; python3 $P/skill.py` ends 0 and says nothing. Lines change and none is added, so each row of the map keeps its lines:
   - references/the-service.md and agents-seed.md say what the service says it waits on, and that the record keeper waits for "the service answers at", for `UI-186: The reply the service gives as it starts`.
   - Step 6 and the seed leave the line on git worktrees out, with no question, where the history shows one person committing straight to the main branch, for `BR-291: The agent stops only for what it can't settle itself`.
   - Step 8 shows each new UL term with its definition beside the use case's steps, for `UC-307 §2a1, §2a2: Draft a record in its category's form`, and has an architectural decision found on the way wait for the last round, for `UC-309 §10: Start a system's records from its reification`.
   - recs-writing-records has one definition reworded where two UL terms would each use the other, for `BR-226: No chain of up to eleven edges leads back to its start`.

       def sub(p, a, b):
           with open(p, encoding="utf-8") as f: s = f.read()
           assert s.count(a) == 1, (p, s.count(a), a[:80])
           with open(p, "w", encoding="utf-8") as f: f.write(s.replace(a, b))

       KICK = "skills/recs-kickstart/"
       sub(KICK + "references/the-service.md", "The service says which it is fetching, and answers once it has both.",
           "The service says which it is fetching, then that it is loading the model, and last \"the service answers at\" and its place: from then on recs-db reaches it, and it goes on running.")
       sub(KICK + "references/the-service.md", "Wait until they say what became of it.",
           "Wait until they say that it said \"the service answers at\", or what else became of it.")
       sub(KICK + "agents-seed.md", "system's service there included, finds both and needs no network. Until the service\nhas them, it says which it is fetching, and `recs-db` cannot reach the service: wait.",
           "system's service there included, finds both and needs no network. The service says what it waits on,\nand last \"the service answers at\" and its place; until then `recs-db` cannot reach it: wait.")
       sub(KICK + "agents-seed.md", "how a worktree's checks run that worktree's files; this line is\n  left out where the record keeper wants none>.",
           "how a worktree's checks run that worktree's files; this line is left out,\n  and nothing asked, where the history shows one person committing straight to the main branch; and left out where the record keeper wants none>.")
       sub(KICK + "SKILL.md", "Ask only for what neither the system's files nor the record keeper's answers show; where docs/",
           "Ask only for what neither the system's files nor the record keeper's answers show: where the history shows one person committing straight to the main branch, leave the line on git worktrees out, and ask nothing of it; where docs/")
       sub(KICK + "SKILL.md", "beside each step the titles of the records it names, before you write those records out.",
           "beside each step the titles of the records it names, and each new UL term it uses with the definition you would give it, before you write those records out.")
       sub(KICK + "SKILL.md", "   - An architectural decision goes in one proposal with",
           "   - An architectural decision found on the way waits until each of those use cases stands: note it, and go on. It then goes in one proposal with")
       sub("skills/recs-writing-records/SKILL.md", "or a use case it calls, has the words the sentence says.",
           "or a use case it calls, has the words the sentence says. Where two UL terms would each use the other, reword the definition of one so that it no longer says the other's word: no chain of edges leads back to the record it starts from.")

       MAP = "docs/reification-skills-map.csv"
       NEW = {"UC-308": "UC-313", "UI-182": "UI-186", "UI-135": "UI-187"}
       AFTER = {
           "UI-186,,skills/recs-kickstart/agents-seed.md,63,65": ["UC-313,4,skills/recs-kickstart/agents-seed.md,64,65"],
           "UI-186,,skills/recs-kickstart/references/the-service.md,13,14": ["UC-313,3,skills/recs-kickstart/references/the-service.md,14,14", "UC-313,4,skills/recs-kickstart/references/the-service.md,14,16", "UI-186,,skills/recs-kickstart/references/the-service.md,16,16"],
           "BR-254,,skills/recs-kickstart/agents-seed.md,10,12": ["BR-291,,skills/recs-kickstart/agents-seed.md,13,15"],
           "BR-258,,skills/recs-kickstart/SKILL.md,28,28": ["BR-291,,skills/recs-kickstart/SKILL.md,28,28"],
           "UC-309,10,skills/recs-kickstart/SKILL.md,31,34": ["UC-307,2a1,skills/recs-kickstart/SKILL.md,32,32"],
           "BR-315,,skills/recs-writing-records/SKILL.md,45,45": ["BR-226,,skills/recs-writing-records/SKILL.md,45,45"],
       }
       with open(MAP, encoding="utf-8") as f: rows = f.read().splitlines()
       out = []
       for row in rows:
           record, rest = row.split(",", 1)
           row = NEW.get(record, record) + "," + rest
           out += [row] + AFTER.pop(row, [])
       assert AFTER == {} and len(set(out)) == len(out), (AFTER, len(out), len(set(out)))
       with open(MAP, "w", encoding="utf-8") as f: f.write("\n".join(out) + "\n")

3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" three times. Then the four packages: `for p in claude codex pi agy; do node packaging/build.mjs $p $P/$p v0.0.0-test >$P/$p.log 2>&1 && echo "so: $p"; done` names each.

       if git grep -qE '\b(UC-308|UI-182|UI-135)\b' -- skills docs/reification-skills-map.csv AGENTS.md CONTRIBUTING.md; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if [ "$(git diff --numstat HEAD -- skills | cut -f1,2 | tr '\t\n' '- ')" = "3-3 4-4 2-2 1-1 " ]; then echo "so: ten lines of the skills changed"; else echo "not so: the skills"; fi
       if [ -z "$(sort docs/reification-skills-map.csv | uniq -d)" ] && [ "$(git diff --numstat HEAD -- docs/reification-skills-map.csv | cut -f1,2)" = "$(printf '24\t16')" ]; then echo "so: the map has eight rows more"; else echo "not so: the map"; fi

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "recs-kickstart: wait for the line that says where the service answers, each new UL term shown with its definition, no needless question; recs-writing-records: two UL terms that use each other" -- skills/recs-kickstart/SKILL.md skills/recs-kickstart/agents-seed.md skills/recs-kickstart/references/the-service.md skills/recs-writing-records/SKILL.md docs/reification-skills-map.csv
