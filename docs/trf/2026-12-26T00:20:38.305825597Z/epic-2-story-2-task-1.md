---
carried-out: bd2db86ef7186b9a204cf43a013fbb0f1f6ed851
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-2-story-2-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-241 §1, §2, §3, §2a, §2a1, §2a2, §2a2a: Start a system's records from its reification`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 5 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       lacks() { say "$([ -e $kick/$1 ] && /usr/bin/grep -ciE -- "$2" $kick/$1)" 0 "$3"; }
       has SKILL.md '**Announce at start:** "I'\''m using the recs-kickstart skill' 'the skill announces itself'
       has SKILL.md 'use case at the heart of its core domain, the use cases in active development' 'the overview says what the records start from'
       has SKILL.md 'its history, the bodies of the commits included, and its reification.' 'step 1 reads the four things'
       has SKILL.md 'ask the record keeper to confirm them instead, and to choose where they do not' 'step 2 has the modalities confirmed, or chosen'
       lacks SKILL.md 'REQUIRED|existing codebase|existing project' 'no skill is named that the text loads, and no project'

2. The front matter, the overview, and steps 1 and 2 of skills/recs-kickstart/SKILL.md, for `UC-241 §1, §2, §3, §2a, §2a1, §2a2, §2a2a: Start a system's records from its reification`, `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`, `ADR-171 §Decision: The recs files live apart from any system that uses them` and `BR-62: A concept goes by one term`. From inferences 287 to 289. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 5 times, `git status --short` shows the files named below alone, and `sha256sum -c $P/sums`, with $P/sums written by `block 3 >$P/sums`, finds each as it should be.

       cat >$P/swap.py <<'PY'
       import sys
       path, first, stop, new = sys.argv[1:]
       lines = open(path, encoding='utf-8').read().splitlines(True)
       a = next(i for i, line in enumerate(lines) if line.startswith(first))
       b = next(i for i in range(a + 1, len(lines)) if lines[i].startswith(stop))
       lines[a:b] = open(new, encoding='utf-8').read().splitlines(True)
       open(path, 'w', encoding='utf-8').write(''.join(lines))
       PY
       cat >$P/new-1 <<'NEW'
       ---
       name: recs-kickstart
       description: Use when the record keeper wants to start the records of a system that has a reification, such as code, and keeps no records yet, or only scattered docs — before any other recs-* skill can be used there.
       ---

       # Kickstarting a System's Records

       ## Overview

       Start the records of a system that already does its work: its vision, the use case at the heart of its core domain, the use cases in active development, and the records they touch. What the system does is drawn from what it holds; why it does it, and what its words mean, come from the record keeper. No record stands before the record keeper agrees to it, and nothing in the reification changes. The rest of the records come later, each with the change that needs it.

       **Announce at start:** "I'm using the recs-kickstart skill to start the system's records."

       Until the system's own AGENTS.md is drafted, talk to the record keeper as `agents-seed.md`, in this skill's directory, says under "How to talk to the record keeper", as far as there is a vision and there are records to cite.

       ## The Flow

       1. **Read what the system holds,** before you ask anything of it: its AGENTS.md, README and docs, any record of a decision among them, its history, the bodies of the commits included, and its reification. Where the repository holds more than one system, ask the record keeper which one's records to start.
       2. **The reification modalities.** Before any other question about the system, ask the record keeper to choose its reification modalities, one or several: the forms its reification takes, such as code or skills. Where its AGENTS.md already names them, ask the record keeper to confirm them instead, and to choose where they do not. Files already in the system are not a choice.
       NEW
       python3 $P/swap.py skills/recs-kickstart/SKILL.md '---' '3. **Framing' $P/new-1

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       e0b9dbd624e61686aab9c917dac1ff67b03b9ae36a8ade41687889ded7611bb7  skills/recs-kickstart/SKILL.md

4. The rows of the reification map for skills/recs-kickstart/, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once. Two rows of the seed's examples change with them, for `ADR-171 §Consequences: The recs files live apart from any system that uses them`, as the review of user story 1 found.

       map=docs/reification-skills-map.csv
       cat >$P/rows <<'ROWS'
       UC-241,1,skills/recs-kickstart/SKILL.md,3,3
       UC-241,,skills/recs-kickstart/SKILL.md,10,10
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,14,14
       UC-189,,skills/recs-kickstart/SKILL.md,14,14
       SG-32,,skills/recs-kickstart/SKILL.md,14,14
       UC-241,2,skills/recs-kickstart/SKILL.md,18,18
       UC-241,3,skills/recs-kickstart/SKILL.md,19,19
       UL-120,,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a1,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a2,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a2a,skills/recs-kickstart/SKILL.md,19,19
       UC-241,9,skills/recs-kickstart/SKILL.md,27,27
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,27,27
       BR-258,,skills/recs-kickstart/SKILL.md,27,27
       ROWS
       awk -F, -v rows=$P/rows '
       $3 ~ "^skills/recs-kickstart/" && $3 != "skills/recs-kickstart/agents-seed.md" {
         if (!n++) while ((getline line < rows) > 0) print line
         next
       }
       { print }' $map >$map.new && mv $map.new $map
       python3 - <<'PY'
       path, seed = 'docs/reification-skills-map.csv', 'skills/recs-kickstart/agents-seed.md'
       rows = open(path).read().splitlines()
       at = rows.index(f'ADR-171,Consequences,{seed},76,87')
       rows[at] = f'ADR-171,Consequences,{seed},63,87'
       at = rows.index(f'ADR-182,Decision,{seed},177,185')
       rows.insert(at + 1, f'ADR-171,Consequences,{seed},177,185')
       open(path, 'w').write('\n'.join(rows) + '\n')
       PY

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1396 alone. Then read each row of a line this task changed beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the files and the map together, for `UC-241 §1, §2, §3, §2a, §2a1, §2a2, §2a2a: Start a system's records from its reification`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
