---
carried-out: false
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-5, on the branch trf-2026-12-26-kickstart-story-5, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T16:49:37.116346770Z/epic-2-story-5-task-4.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text and the map as they are, for `BR-249 §1: Starting the records service loses no record change`, `UC-256 §i2: Start a system's records from its reification` and `IO-170 §record, §section: A reification map`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times, then "so" 2 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       seed=skills/recs-kickstart/agents-seed.md map=docs/reification-skills-map.csv
       say "$(tr '\n' ' ' <$seed | /usr/bin/grep -cF 'have the record keeper stop the service and start it again, from the root of that git worktree, at once, before you read a record')" 1 'the start is in the worktree whose copy changed'
       say "$(/usr/bin/grep -c "^BR-256,1,$seed," $map)" 0 'no line of the command is said to end what holds the records store'
       say "$(/usr/bin/grep -c "^UC-256,i2,$seed,70,70\$" $map)" 1 'the line that leaves what is no copy as it is has its row'
       say "$(/usr/bin/grep -c "^BR-257,,$seed,69,69\$" $map)" 1 'the line before it keeps its own'
       say "$(sed -n 70p $seed | /usr/bin/grep -c 'holds something other than a copy of the records store: nothing was changed')" 1 'line 70 is that line'

2. What agents-seed.md says of a start after a pull, a merge or a checkout, from inference 422, and the rows of the map: `block 2 | bash`, once. Then `bash $P/checks.sh` says "so" 5 times; `git diff --numstat` shows 4 lines added and 4 removed in skills/recs-kickstart/agents-seed.md, 1 and 1 in docs/reification-skills-map.csv, and nothing else, but for epic-2-story-5-checks.md where another agent is at work on it: leave that be.

       cat >$P/edit.py <<'PY'
       def swap(path, old, new):
           text = open(path, encoding='utf-8').read()
           assert text.count(old) == 1, (path, old, text.count(old))
           open(path, 'w', encoding='utf-8').write(text.replace(old, new))
       SEED, MAP = 'skills/recs-kickstart/agents-seed.md', 'docs/reification-skills-map.csv'
       swap(SEED, """service started, have the record keeper stop the service and start it again at
       once, before you read a record and before a proposal is accepted: only as it
       starts does the service take up what the copy holds, and where each holds a
       record change the other lacks, it refuses to start.
       """, """service started, have the record keeper stop the service and start it again, from
       the root of that git worktree, at once, before you read a record and before a
       proposal is accepted: only as it starts does the service take up what the copy
       holds, and where each holds a record change the other lacks, it refuses to start.
       """)
       swap(MAP, f'BR-256,1,{SEED},69,69\n', f'UC-256,i2,{SEED},70,70\n')
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`: `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       48fcc23839616deaaf3d0c4b458c7372a9292459dfd5bd5849c9ec0e33f29f24  skills/recs-kickstart/agents-seed.md
       c4617ac8f1c23553c846869554d6b1474f126c999c36f3bc4f780eb21d07b25d  docs/reification-skills-map.csv

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1528 alone. The text keeps its number of lines, so no other row moves.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest) / { s = $0; sub(/^(Section|Step|Extension|Interest) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit skills/recs-kickstart/agents-seed.md and docs/reification-skills-map.csv together, by their names, for `BR-249 §1: Starting the records service loses no record change` and `UC-256 §i2: Start a system's records from its reification`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
