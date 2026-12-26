---
carried-out: f258ff38d949757e128dffbe4fb7447aa428e1a8
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-2-story-2-task-4.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-241 §6, §7, §6a, §6a1, §6a2, §6a2a: Start a system's records from its reification`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 5 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       lacks() { say "$([ -e $kick/$1 ] && /usr/bin/grep -ciE -- "$2" $kick/$1)" 0 "$3"; }
       has SKILL.md 'Where they do not agree, ask whether they can change it' 'step 4 says what comes of a vision not agreed to'
       has SKILL.md 'the product'\''s core domain; its bounded contexts; the use case at the heart of the core domain; and the use cases in active development' 'step 5 names the four'
       has SKILL.md 'each bounded context is a record of its own category, and every domain term belongs to its bounded context' 'a bounded context is a record of its own category'
       lacks SKILL.md 'Framing interview|Domain pass|ubiquitous language term' 'the interview and the domain pass are gone'
       lacks interviewing.md 'workflow|skeleton|batch|elicit authoring|laddering|\bcode\b' 'interviewing.md has no withdrawn word, and asks for the names alone'

2. Steps 4 and 5 of skills/recs-kickstart/SKILL.md, and interviewing.md whole, for `UC-241 §6, §7, §6a, §6a1, §6a2, §6a2a: Start a system's records from its reification` and `ADR-162 §Decision: Each term and each bounded context is a record of its own`. From inferences 294 and 295. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 5 times, `git status --short` shows the files named below alone, and `sha256sum -c $P/sums`, with $P/sums written by `block 3 >$P/sums`, finds each as it should be.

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
       4. **The vision.** Draft the system's vision from what you read, and show it to the record keeper, in three parts, each under a heading of its own: the vision, who it serves, and the needs it meets. Write it to docs/vision.org once they agree to it. Where they do not agree, ask whether they can change it: where they can, they reword it, and you show the draft again; where they cannot, say that the system's records cannot be started without a vision they agree to, and stop.
       5. **The names.** Name with the record keeper, one question at a time as `interviewing.md` says: the product's core domain; its bounded contexts; the use case at the heart of the core domain; and the use cases in active development. Draw each name you offer from what you read. A word that means two things in two parts of the system is a sign of two bounded contexts. Write none of them down yet: each bounded context is a record of its own category, and every domain term belongs to its bounded context, and both come in 6 with the use case that needs them. Once the use cases are named, dispatch two subagents in parallel, with the texts of `domain-name-analyzer-prompt.md` and `failure-text-analyzer-prompt.md`, and open what their claims cite, as in 1. Where one goes against a name agreed to, ask again.
       NEW
       python3 $P/swap.py skills/recs-kickstart/SKILL.md '4. **Framing' '6. **' $P/new-1
       cat >skills/recs-kickstart/interviewing.md <<'NEW'
       # Interviewing the Record Keeper

       The record keeper knows what the system is for, what its words mean to the
       people who use it, and which use case carries its value, and can seldom write
       it down on a blank page. They can say what is wrong with a draft. So put a draft
       in front of them: of the vision, then of the core domain, its bounded contexts,
       the use case at its heart, and the use cases in active development.

       Adapted from the elicitation-interviewer agent of the professor-synapse skill.

       ## How to ask

       1. **One question at a time.** Several at once are a blank page again. Wait for
          the answer before you choose the next.
       2. **Offer your reading.** Give each question the answer you would guess, marked
          as your guess, with the file and line or the commit it comes from. Ask
          nothing that what the system holds already settles.
       3. **Ask what tells your readings apart.** Name to yourself the two or three
          things the last answer could mean, and ask the one question that tells them
          apart. Where no answer would change the draft, do not ask.
       4. **Go from the rule to a case, and back.** Given a rule, ask when it last
          applied. Given a case, ask what made that the right thing to do. The first
          rule offered is often a slogan.
       5. **Say what was left out:** the step they skipped, what an answer takes for
          granted, where it goes against an earlier answer or against the system.
       6. **Show what changed.** Show a draft whole once, and after that only what
          changed in it. Do not raise again what they have agreed to.

       Four ways to put a question: "this or that, and why?"; "when would you not do
       this?"; "Ola comes to the desk with an overdue book: what happens next?"; and
       what a newcomer would ask, which gets the obvious said aloud.

       **Stop** once a draft no longer surprises them. "I don't know" is an answer:
       list it as open, and go on with the work it does not touch.
       NEW

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       0646fa7113a0b93614a148ed52a4c4bd8bb93a926bc17c053ad177f6fb76a9ba  skills/recs-kickstart/SKILL.md
       3e731ea9cd4c61bcac7023e333a626575940031e367f90b0d3c774e156cb6b2e  skills/recs-kickstart/interviewing.md

4. The rows of the reification map for skills/recs-kickstart/, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once. 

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
       UC-241,4,skills/recs-kickstart/SKILL.md,20,20
       UC-241,5,skills/recs-kickstart/SKILL.md,20,20
       UC-241,4a,skills/recs-kickstart/SKILL.md,20,20
       BR-250,,skills/recs-kickstart/SKILL.md,20,20
       BR-251,,skills/recs-kickstart/SKILL.md,20,20
       BR-254,,skills/recs-kickstart/SKILL.md,20,20
       UC-241,6,skills/recs-kickstart/SKILL.md,21,21
       UC-241,6a,skills/recs-kickstart/SKILL.md,21,21
       UC-241,6a1,skills/recs-kickstart/SKILL.md,21,21
       UC-241,6a2,skills/recs-kickstart/SKILL.md,21,21
       UC-241,6a2a,skills/recs-kickstart/SKILL.md,21,21
       UC-241,7,skills/recs-kickstart/SKILL.md,22,22
       ADR-162,Decision,skills/recs-kickstart/SKILL.md,22,22
       UC-241,9,skills/recs-kickstart/SKILL.md,27,27
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,27,27
       BR-258,,skills/recs-kickstart/SKILL.md,27,27
       UC-241,7,skills/recs-kickstart/domain-name-analyzer-prompt.md,1,42
       UC-241,8,skills/recs-kickstart/domain-name-analyzer-prompt.md,1,42
       UC-241,2,skills/recs-kickstart/entry-point-analyzer-prompt.md,1,39
       UC-241,8,skills/recs-kickstart/failure-text-analyzer-prompt.md,1,42
       UC-241,2,skills/recs-kickstart/history-analyzer-prompt.md,1,37
       UC-241,8,skills/recs-kickstart/history-analyzer-prompt.md,1,37
       UC-241,6,skills/recs-kickstart/interviewing.md,1,34
       UC-241,7,skills/recs-kickstart/interviewing.md,1,34
       UI-142,,skills/recs-kickstart/references/the-records-store.md,3,7
       BR-257,,skills/recs-kickstart/references/the-records-store.md,7,7
       IO-186,,skills/recs-kickstart/references/the-records-store.md,9,24
       ADR-183,Consequences,skills/recs-kickstart/references/the-records-store.md,19,22
       BR-251,,skills/recs-kickstart/references/the-records-store.md,24,24
       ROWS
       awk -F, -v rows=$P/rows '
       $3 ~ "^skills/recs-kickstart/" && $3 != "skills/recs-kickstart/agents-seed.md" {
         if (!n++) while ((getline line < rows) > 0) print line
         next
       }
       { print }' $map >$map.new && mv $map.new $map

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1422 alone. Then read each row of a line this task changed beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the files and the map together, for `UC-241 §6, §7, §6a, §6a1, §6a2, §6a2a: Start a system's records from its reification`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
