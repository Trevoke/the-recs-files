---
carried-out: 455780f6d9474d2c4db6adaa6360e39300ed43d4
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out, the tasks of epic-2-story-2.md included. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail, for `UC-240 §8d1: Reify a change in the system's reification modalities`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       map=docs/reification-skills-map.csv
       flow=skills/skill-flow.dot
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       say "$(/usr/bin/grep -cE '^(UC-194|UC-198|UC-222|UC-223|UC-236|UI-144),' $map)" 0 'no row names a record TRF-235 superseded'
       say "$(/usr/bin/grep -cE 'UC-(194|198|222|223|236)' $flow)" 0 'the skill flow names none'
       say "$(/usr/bin/grep -c '(UC-193, UC-192, UC-246)' $flow)" 1 'the skill flow names the use case that stands'

2. Each row of the reification map that names a record TRF-235 superseded names its successor, at the same section and the same lines, and so does the skill flow. No text of a skill changes, for `IO-170 §record, §section: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inference 305. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 3 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       sed -i -E 's/^UC-194,/UC-246,/; s/^UC-198,/UC-247,/; s/^UC-222,/UC-244,/; s/^UC-223,/UC-245,/; s/^UC-236,/UC-243,/; s/^UI-144,/UI-146,/' docs/reification-skills-map.csv
       sed -i 's/(UC-193, UC-192, UC-194)/(UC-193, UC-192, UC-246)/' skills/skill-flow.dot

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       827b1f9bb25a1b7e23eadd8ad5fba4051ba31d10b2bcb6e0a139ea4436d86f49  docs/reification-skills-map.csv
       b02aed1be119283005b070d52fac1f37aeb01409e31ba31b7c01c238eacec5d0  skills/skill-flow.dot

4. See what changed, for `IO-170: A reification map`: `git diff --numstat` says 48 lines added and as many removed in docs/reification-skills-map.csv, and 1 and 1 in skills/skill-flow.dot; `git diff --word-diff=porcelain -- docs/reification-skills-map.csv | /usr/bin/grep -E '^[-+][UC]' | cut -d, -f1 | sort | uniq -c` pairs each record with its successor, in equal numbers.

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1440 alone; it asks the service for the record of each row, and can take some minutes, so run it with a long timeout. A section of a successor that does not carry what its row's lines say is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-writing-records/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the two files together, for `UC-240 §8d1: Reify a change in the system's reification modalities`; the message cites it. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
