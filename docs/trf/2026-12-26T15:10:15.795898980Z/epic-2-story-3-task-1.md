---
carried-out: f93d41aeaf40c56f1d1b7a5b1826b5338db0713b
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-3, on the branch trf-2026-12-26-kickstart-story-3, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T15:10:15.795898980Z/epic-2-story-3-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail, for `UC-240 §8d1: Reify a change in the system's reification modalities`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       map=docs/reification-skills-map.csv
       flow=skills/skill-flow.dot
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       say "$(/usr/bin/grep -cE '^UC-24[12],' $map)" 0 'no row names a withdrawn record'
       say "$(/usr/bin/grep -cE 'UC-24[12]|rk_241' $flow)" 0 'the skill flow names none'
       say "$(/usr/bin/grep -c 'UC-250' $flow)" 11 'the skill flow names the use case that stands'

2. Each row of the reification map that names UC-241 names `UC-250: Start a system's records from its reification`, the one that names UC-242 names `UC-251: Start the records service`, at the same section and the same lines, and so does the skill flow, for `IO-170 §record, §section: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. No text of a skill changes. From inference 389. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 3 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       sed -i -E 's/^UC-241,/UC-250,/; s/^UC-242,/UC-251,/' docs/reification-skills-map.csv
       sed -i 's/UC-241/UC-250/g; s/rk_241/rk_250/g' skills/skill-flow.dot

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       a3e36f829c583aadc5af21b8b4dfa7167305747160009134b7b48743f4373c27  docs/reification-skills-map.csv
       14734d5f4ec36d4dd087e66203006c810fbfa31820c235fa6a64bfcb706d4767  skills/skill-flow.dot

4. See what changed, for `IO-170: A reification map`: `git diff --numstat` says 34 lines added and as many removed in docs/reification-skills-map.csv, and 12 and 12 in skills/skill-flow.dot; `dot -Tsvg skills/skill-flow.dot >$P/flow.svg && echo drawn` says drawn.

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1459 alone. 

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the two files together, for `UC-240 §8d1: Reify a change in the system's reification modalities`; the message cites it. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
