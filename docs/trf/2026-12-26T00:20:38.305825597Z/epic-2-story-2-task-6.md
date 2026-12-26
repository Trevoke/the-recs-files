---
carried-out: 45d8a31e6f6cbde04df240134c19abf85a7b7028
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-2-story-2-task-6.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the skill flow as it is, for `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" four times.

       flow=skills/skill-flow.dot
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       say "$(/usr/bin/grep -c 'recs-kickstart left out' $flow)" 0 "the flow does not leave recs-kickstart out"
       say "$(/usr/bin/grep -c '^    "recs-kickstart" \[step=0' $flow)" 1 "recs-kickstart has its node"
       say "$(/usr/bin/grep -c '^  "recs-kickstart" -> kick_[a-z]* *\[kind=delegate' $flow)" 4 "it delegates to its four prompts"
       say "$(/usr/bin/grep -c '^  "recs-kickstart" -> "recs-writing-records" \[kind=load' $flow)" 1 "it loads recs-writing-records"

2. skills/skill-flow.dot holds recs-kickstart: what hands off to it, its node, its four prompt templates as what it delegates, and the load of recs-writing-records, each with the step of `UC-241 §1, §2, §7, §8: Start a system's records from its reification` it reifies, for `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inference 300. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" four times.

       cat >$P/nodes <<'DOT'
         subgraph cluster_step0 {
           label="(0) a system's records started"; style=filled; color="#f3f3f3";
           "recs-kickstart" [step=0, label="recs-kickstart\nUC-241 §1, §2, §2a1, §3, §4 (UI-142), §4a, §5 (IO-186)\nUC-241 §6, §6a1, §6a2a, §7, §8 (BR-245), §9, §11"];
           kick_entry   [step=0, label="entry-point-analyzer-prompt.md\nUC-241 §2"];
           kick_history [step=0, label="history-analyzer-prompt.md\nUC-241 §2"];
           kick_domain  [step=0, label="domain-name-analyzer-prompt.md\nUC-241 §7"];
           kick_failure [step=0, label="failure-text-analyzer-prompt.md\nUC-241 §8"];
         }

       DOT
       cat >$P/edges <<'DOT'
         rk_241 -> "recs-kickstart" [kind="hand off", style=bold, label="UC-241 §1"];
         "recs-kickstart" -> kick_entry   [kind=delegate, style=dashed, label="UC-241 §2"];
         "recs-kickstart" -> kick_history [kind=delegate, style=dashed, label="UC-241 §2"];
         "recs-kickstart" -> kick_domain  [kind=delegate, style=dashed, label="UC-241 §7"];
         "recs-kickstart" -> kick_failure [kind=delegate, style=dashed, label="UC-241 §8"];
         "recs-kickstart" -> "recs-writing-records" [kind=load, label="UC-241 §8 (UC-188)"];

       DOT
       cat >$P/asked <<'DOT'
         rk_241    [shape=plaintext, label="record keeper:\nstart the system's records"];
       DOT
       awk -v P=$P '
       function put(name,  line) { while ((getline line < (P "/" name)) > 0) print line }
       /^  rk_204    \[shape=plaintext/ { put("asked") }
       /^  subgraph cluster_step1 \{/ { put("nodes") }
       /^  rk_204 -> "recs-brainstorming"/ { put("edges") }
       { sub(/; recs-kickstart left out\./, "."); print }' skills/skill-flow.dot >$P/flow && cat $P/flow >skills/skill-flow.dot

3. Check the flow, for `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`: `block 3 | bash` prints "drawn", then that 1 file changed, with 18 insertions and 1 deletion, and nothing between. Look at the drawing once: recs-kickstart has one edge in, from the record keeper, and five out.

       dot -Tsvg skills/skill-flow.dot >$P/flow.svg && echo drawn
       (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show UC-241 </dev/null) >$P/shown
       /usr/bin/grep 'UC-241' skills/skill-flow.dot | /usr/bin/grep -oE '§[0-9][0-9a-z]*' | tr -d '§' | sort -u | while read -r key; do
         /usr/bin/grep -qE "^(Step|Extension) $key:?" $P/shown || echo "UC-241 has no $key"
       done
       git diff --shortstat -- skills/skill-flow.dot

4. Commit the skill flow alone, for `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`; the message cites it. No row of the reification map names the skill flow, which cites its records itself. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
