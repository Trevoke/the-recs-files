---
carried-out: 2a98b8f37af2d7a1a7009ec4246641b1174d889b
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-5, on the branch trf-2026-12-26-kickstart-story-5, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T16:49:37.116346770Z/epic-2-story-5-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail, for `IO-170 §record: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       map=docs/reification-skills-map.csv
       say "$(/usr/bin/grep -c '250' skills/skill-flow.dot)" 0 'the skill flow names no withdrawn use case'
       say "$(/usr/bin/grep -c '^UC-250,' $map)" 0 'nor does the map'
       say "$(/usr/bin/grep -c '^UC-254,' $map)" 50 'the use case that stands has its rows'

2. The rows of the map and the labels of the skill flow go to `UC-254: Start a system's records from its reification`, which holds each section of the one before at the same key, for `UC-240 §8d1: Reify a change in the system's reification modalities`, `IO-170 §record: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. No text of a skill changes. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 3 times, `git status --short` shows the two files named in 3 alone, `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be, and `dot -Tsvg skills/skill-flow.dot >/dev/null` says nothing.

       sed -i 's/^UC-250,/UC-254,/' docs/reification-skills-map.csv
       sed -i 's/UC-250/UC-254/g; s/rk_250/rk_254/g' skills/skill-flow.dot

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       b65db41c5df92f1b8177ae62d326225f6aac8fc3fd98ea83c2c8ec33e81e54ea  docs/reification-skills-map.csv
       eea9515674eaeeec2b15ebf0de860a79c5c9e28e4aaa231063aba630f7ea2bc3  skills/skill-flow.dot

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1512 alone.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the two files, for `UC-254: Start a system's records from its reification`; the message cites it. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
