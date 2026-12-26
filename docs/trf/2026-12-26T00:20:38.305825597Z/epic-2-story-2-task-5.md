---
carried-out: 97be8e22bf5577c33e9f49826e68533b4cda1b1a
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-2-story-2-task-5.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-241 §8: Start a system's records from its reification` and `BR-245: A use case leads to each record a proposal adds or would cut off`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 6 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       lacks() { say "$([ -e $kick/$1 ] && /usr/bin/grep -ciE -- "$2" $kick/$1)" 0 "$3"; }
       has SKILL.md '6. **The records, one use case at a time.**' 'step 6 goes use case by use case'
       has SKILL.md 'ask the record keeper to start the service, with `RECS_STORE` set to the folder they named in 3' 'the record keeper starts the service first'
       has SKILL.md 'says that the records store is empty' 'the records store is seen to be empty before the first proposal'
       has SKILL.md 'and last the architectural decisions the reification follows' 'the architectural decisions come last'
       has SKILL.md 'go in one proposal, as a use case has to lead to each record a proposal adds' 'a use case and its records go in one proposal'
       lacks SKILL.md 'workflow|catalog|feature|One category|\bbatch\b|Evans|glossary' 'no withdrawn category or word is left'

2. Step 6 and the two tables of skills/recs-kickstart/SKILL.md, for `UC-241 §8: Start a system's records from its reification` and `BR-245: A use case leads to each record a proposal adds or would cut off`, `UC-193 §5: Create a proposal`, `BR-254: RECS_STORE names another folder for the records store`, `BR-253 §1: A first start with no copy makes an empty records store` and `UL-83: Placement tests` (Record management). The last row of the second table is user story 4's, and stays. From inferences 296 to 299. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 6 times, `git status --short` shows the files named below alone, and `sha256sum -c $P/sums`, with $P/sums written by `block 3 >$P/sums`, finds each as it should be.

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
       6. **The records, one use case at a time.** They are read and changed through the system's service, with recs-db, run in the system's repository. Before the first use case, ask the record keeper to start the service, with `RECS_STORE` set to the folder they named in 3 where they named one of their own, and wait. Then run `recs-db since 1970-01-01T00:00:00.000000000Z`: "No record stands at one version and not the other." says that the records store is empty, as it is before the first proposal. Where it names records that are not this system's, the service is another system's, or started on another's records: propose nothing, show the record keeper what it named, and stop. Where recs-db cannot reach the service, give them its reply, and stop. Then take, in this order, the use case at the heart of the core domain, with the records its steps name; each use case in active development, with the records its steps name; and last the architectural decisions the reification follows. For each:
          - Draw it from what the system holds, as the table below says, and ask the record keeper for the rest.
          - Show them the use case's steps and extensions, and beside each step the titles of the records it names, before you write those records out.
          - The record keeper changes the standing records with it: the use case and the records its steps name, the terms and bounded contexts they need among them, go in one proposal, as a use case has to lead to each record a proposal adds. Begin the next once they have agreed to this one.
          - An architectural decision goes in one proposal with the successor of the use case whose step cites it; one proposal may hold several.
       NEW
       python3 $P/swap.py skills/recs-kickstart/SKILL.md '6. **One category' '7. **' $P/new-1
       cat >$P/new-2 <<'NEW'
       ## What Comes From Where

       | Claim | Source | Never |
       |---|---|---|
       | What the system does | the file and line, opened by you | a subagent's report alone |
       | The text of a refusal or a failure | the words in the reification, character for character | a reworded version |
       | Why a decision was made | the record keeper, or the body of a commit, cited | the reification alone: where no reason is written down, ask |
       | What a word means | the record keeper | a definition you wrote and they never saw |
       | What a comment says | the record keeper, shown what it contradicts or confirms | the comment alone |

       ## Red Flags — STOP

       | Thought | Reality |
       |---|---|
       | "I'll ask all my questions at once to save the record keeper time" | Several questions at once are a blank page. One question, with the answer you would guess. |
       | "I'll draft every use case, then ask about the open points" | The second use case rests on the records of the first. One proposal, agreed to, then the next. |
       | "The record keeper said the word, so I can define it" | The word is agreed to; its definition is not until they see it. |
       | "I'll ask why they chose this storage" | Read the bodies of the commits first. Ask only what the history and the reification do not settle. |
       | "One list of terms for the whole system" | A word that means two things is a term in each of two bounded contexts. Find them before you define anything. |
       | "The comment explains it" | A comment is a claim to check. It may be out of date. |
       | "While I'm here, let me record the rest of the system" | The rest of the records come later, each with the change that needs it. |
       | "The record keeper agreed, so I'll fix the code now" | Nothing in the reification changes here. List the change for the record keeper to direct. |
       | "It happens at night, so that is an architectural decision" | When something happens is a step or a trigger of a use case, and what bounds it is a business rule. Only a pattern the reification follows, and why, is an architectural decision. |
       NEW
       python3 $P/swap.py skills/recs-kickstart/SKILL.md '## What Comes' '| "I only removed' $P/new-2

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       b6b8bc29fd4b0ae968e6342dd6cb28ba5e1f03538c6768dc1026396099423f99  skills/recs-kickstart/SKILL.md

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
       UC-241,8,skills/recs-kickstart/SKILL.md,23,23
       BR-254,,skills/recs-kickstart/SKILL.md,23,23
       BR-253,,skills/recs-kickstart/SKILL.md,23,23
       UI-130,,skills/recs-kickstart/SKILL.md,23,23
       UI-146,,skills/recs-kickstart/SKILL.md,23,23
       UC-241,8,skills/recs-kickstart/SKILL.md,24,27
       UC-188,,skills/recs-kickstart/SKILL.md,26,26
       BR-245,,skills/recs-kickstart/SKILL.md,26,27
       UC-193,5,skills/recs-kickstart/SKILL.md,27,27
       UC-241,9,skills/recs-kickstart/SKILL.md,28,28
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,28,28
       BR-258,,skills/recs-kickstart/SKILL.md,28,28
       UC-241,8,skills/recs-kickstart/SKILL.md,33,39
       UC-188,,skills/recs-kickstart/SKILL.md,46,46
       UL-83,,skills/recs-kickstart/SKILL.md,53,53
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

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1434 alone. Then read each row of a line this task changed beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the files and the map together, for `UC-241 §8: Start a system's records from its reification` and `BR-245: A use case leads to each record a proposal adds or would cut off`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
