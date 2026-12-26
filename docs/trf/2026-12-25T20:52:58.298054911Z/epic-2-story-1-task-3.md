---
carried-out: 775b3410a5cfb03d64516beeb96f5f143f55eb74
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once epic-2-story-1-task-2.md is carried out. P is a new folder of your scratchpad, made with `mktemp -d` and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-25T20:52:58.298054911Z/epic-2-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks of AGENTS.md, the seed and SKILL.md to a file, and see each fail on the text as it is, for `BR-62: A concept goes by one term`, `ADR-184 §Decision: Write the knowledge base in org`, `SG-36: Candidate mark`, `BR-219 §2: The agent acts on nothing a question leaves open until it is answered` and `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" nine times.

       seed=skills/recs-kickstart/agents-seed.md
       skill=skills/recs-kickstart/SKILL.md
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       flat() { tr '\n' ' ' <$1; }
       both() { for f in AGENTS.md $seed; do flat $f | /usr/bin/grep -cF "$1"; done | tr -d '\n'; }
       say "$(cat AGENTS.md $seed | /usr/bin/grep -ciE '\bproject\b')" 0 "neither AGENTS.md nor the seed says project"
       say "$(both 'holds, in org, what this system has established')" 11 "both say the knowledge base is in org"
       say "$(both 'each marked "(candidate)", and wait.')" 11 "both have each candidate word marked"
       say "$(both 'before they answer, and go on with the work it does not touch.')" 11 "both have the agent go on with the work the question does not touch"
       say "$(/usr/bin/grep -c 'superpowers:[a-z]' $seed)$(/usr/bin/grep -c 'superpowers:[a-z]' AGENTS.md)" 01 "AGENTS.md names skills of superpowers, and the seed names none"
       say "$(flat $seed | /usr/bin/grep -cF 'with where it lives and how it is checked>.')" 1 "the seed asks how each reification modality is checked"
       say "$(flat $seed | /usr/bin/grep -cF "how a worktree's checks run that worktree's files.")" 1 "the seed says whose files a worktree's checks run"
       say "$(sed -n '19p;27p' $skill | /usr/bin/grep -cE '\bproject\b|command that runs its checks')" 0 "steps 2 and 7 of SKILL.md say what the seed says"
       hunks=$(diff AGENTS.md $seed | /usr/bin/grep '^[0-9]' | tr '\n' ' ')
       say "$hunks" "3c3 9c9 15c15 17,18c17,18 23,24c23,25 37,54c38,40 58c44 206a193,198 214,218c206,208 " "the seed is AGENTS.md but for the nine places"

2. Change AGENTS.md, skills/recs-kickstart/agents-seed.md and two lines of skills/recs-kickstart/SKILL.md: `export P; block 2 | bash`. No line is added to or taken from any of the three. From inferences 280 to 282.
   - In AGENTS.md and the seed, "project" becomes "system", for `BR-62: A concept goes by one term` and `UL-118: System` (Record management); the knowledge base is said to be in org, for `ADR-184 §Decision: Write the knowledge base in org`; each candidate word is marked, for `SG-36: Candidate mark`; and the agent goes on with the work a question does not touch, for `BR-219 §2: The agent acts on nothing a question leaves open until it is answered`.
   - In the seed alone, no skill of superpowers is named, a reification modality is asked for with how it is checked, and a worktree's checks run that worktree's files, for `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`.
   - In SKILL.md, steps 2 and 7 say "system", and step 7 asks how each modality is checked, as the seed does, for `UC-241 §3, §9: Start a system's records from its reification` and `BR-62: A concept goes by one term`.

   Then `bash $P/checks.sh` says "so" nine times; `git diff --stat` shows the three files alone, with 26 insertions and 26 deletions; and `sha256sum AGENTS.md skills/recs-kickstart/agents-seed.md` gives 027017282bc32ddf7a140109c663e60767056af4cdf06c6f515433a9aa7349ca and 6ea5d57ff7796c899f2eb2b688dde542584d44908e9c3b18da06504042af2812.

       cat >$P/edit.py <<'PY'
       seed, agents, skill = 'skills/recs-kickstart/agents-seed.md', 'AGENTS.md', 'skills/recs-kickstart/SKILL.md'
       shared = [
           ("# How to work with this project\n", "# How to work with this system\n"),
           ("This project keeps records as", "This system keeps records as"),
           ("The people working on the\nproject, and", "The people working on the\nsystem, and"),
           ("This project's reification modalit", "This system's reification modalit"),
           ("holds what this project has established about its\n", "holds, in org, what this system has established about its\n"),
           ("This project's development flow", "This system's development flow"),
           ("spelled like a term of its bounded context, and wait.\n",
            "spelled like a term of its bounded context, each marked \"(candidate)\", and wait.\n"),
           ("record keeper before they answer.\n",
            "record keeper before they answer, and go on with the work it does not touch.\n"),
       ]
       changes = {
           agents: shared + [
               ("This project commits a copy", "This system commits a copy"),
           ],
           seed: shared + [
               ("the record keeper named for this\nproject's service>", "the record keeper named for this\nsystem's service>"),
               ("with where it lives and the command that runs its checks>.", "with where it lives and how it is checked>."),
               ("and how its checks run its own\nfiles. Left out where they want none.>",
                "and how a worktree's checks run\nthat worktree's files. Left out where they want none.>"),
               ("`superpowers:dispatching-parallel-agents` and `superpowers:writing-skills` have\n"
                "no `recs-*` counterpart and are used as-is. A new record, a successor, a\n"
                "retirement and a rename go through `recs-writing-records`.\n",
                "Where the system has a `superpowers:*` skill with no `recs-*` counterpart, it is\n"
                "used as-is. A new record, a successor, a retirement and a rename go through\n"
                "`recs-writing-records`.\n"),
           ],
           skill: [
               ("to choose the project's reification modalities", "to choose the system's reification modalities"),
               ("Files already in the project are not a choice.", "Files already in the system are not a choice."),
               ("with where each lives and the command that runs its checks;", "with where each lives and how it is checked;"),
               ("neither the project's files nor", "neither the system's files nor"),
           ],
       }
       for path, pairs in changes.items():
           text = open(path, encoding='utf-8').read()
           for before, after in pairs:
               assert text.count(before) == 1, (path, before)
               text = text.replace(before, after)
           open(path, 'w', encoding='utf-8').write(text)
       PY
       python3 $P/edit.py

3. The rows of the reification map, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 3 | bash`, once. One row goes and eight are added; no other row changes, as no line moved. From inference 283.

       cat >$P/rows.py <<'PY'
       path, seed = 'docs/reification-skills-map.csv', 'skills/recs-kickstart/agents-seed.md'
       rows = open(path).read().splitlines()
       def after(row, *new):
           assert rows.count(row) == 1, row
           at = rows.index(row) + 1
           rows[at:at] = new
       gone = f'ADR-202,Decision,{seed},193,197'
       assert rows.count(gone) == 1, gone
       rows.remove(gone)
       after('BR-219,,AGENTS.md,169,170', 'UC-189,8,AGENTS.md,169,170')
       after('BR-197,,AGENTS.md,185,187', 'SG-36,,AGENTS.md,185,187')
       after('UC-151,2,AGENTS.md,201,205', 'ADR-184,Decision,AGENTS.md,201,205')
       after(f'SG-32,,{seed},67,87', f'ADR-171,Consequences,{seed},76,87')
       after(f'SG-18,,{seed},124,132', f'ADR-171,Consequences,{seed},108,151')
       after(f'BR-219,,{seed},155,156', f'UC-189,8,{seed},155,156')
       after(f'BR-197,,{seed},171,173', f'SG-36,,{seed},171,173')
       after(f'UC-151,2,{seed},187,191', f'ADR-184,Decision,{seed},187,191')
       open(path, 'w').write('\n'.join(rows) + '\n')
       PY
       python3 $P/rows.py

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1387 alone. Then read each of the eight rows added at the lines it gives, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 == "AGENTS.md" || $3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the three files and the map together, for `BR-62: A concept goes by one term`, `ADR-184 §Decision: Write the knowledge base in org`, `SG-36: Candidate mark`, `BR-219 §2: The agent acts on nothing a question leaves open until it is answered` and `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`: `git status --short` shows those four files alone; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
