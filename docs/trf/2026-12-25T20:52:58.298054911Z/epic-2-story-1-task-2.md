---
carried-out: 03c98660103744122fa12145372603f59c415223
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell. P is a new folder of your scratchpad, made with `mktemp -d` and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. The commands are

       plan=docs/trf/2026-12-25T20:52:58.298054911Z/epic-2-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks of skills/recs-kickstart/SKILL.md to a file, and see each fail on the text as it is, for `UC-241 §3, §9: Start a system's records from its reification`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" three times.

       skill=skills/recs-kickstart/SKILL.md
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       say "$(/usr/bin/grep -ciE 'realization|borrowed forms|projections|copy of a sourced' $skill)" 0 "no withdrawn word, and nothing the seed no longer has"
       say "$(sed -n 19p $skill | /usr/bin/grep -c '^2\. \*\*Reification modalities\.\*\*')" 1 "step 2 asks for the reification modalities"
       say "$(sed -n 27p $skill | /usr/bin/grep -c '^7\. \*\*AGENTS\.md\.\*\*.*each `<…>`.*where the service is.*folder of the records store.*worktrees.*merged')" 1 "step 7 names each place to fill"

2. Change four places of skills/recs-kickstart/SKILL.md, and no other: `export P; block 2 | bash`. Step 2 of "The Flow" says reification, for `UC-241 §3, §2a, §2a1: Start a system's records from its reification` and `UL-120: Reification modality`; step 7 names each place of the seed to fill, for `UC-241 §9: Start a system's records from its reification`, `ADR-171 §Decision: The recs files live apart from any system that uses them` and `BR-258 §1, §2, §3: Every system's service is at one usual place by default`; and what is said of the borrowed forms goes, a paragraph and a row of the table, as the seed no longer names them. From inferences 241 and 248. Then `bash $P/checks.sh` says "so" three times, and `git diff --stat` shows this file alone, with 2 insertions and 5 deletions.

       cat >$P/edit.py <<'PY'
       path = 'skills/recs-kickstart/SKILL.md'
       text = open(path, encoding='utf-8').read()
       changes = [
           ("2. **Realization modality.** Before any other question, ask the record keeper to choose the project's realization modalities: the forms its realization takes, such as code or skill text.",
            "2. **Reification modalities.** Before any other question, ask the record keeper to choose the project's reification modalities: the forms its reification takes, such as code or skill text."),
           ("from `agents-seed.md` in this skill's directory: its categories and the paths of their projections, its realization modalities, and how a worktree's tests run its own code (ask). Show",
            "from `agents-seed.md` in this skill's directory, with each `<…>` in it replaced by what it asks for: the reification modalities, with where each lives and the command that runs its checks; where the service is, the place the seed gives unless the record keeper named another; the folder of the records store; whether git worktrees are used, and how; and how the work is recorded and a change is merged. Ask only for what neither the project's files nor the record keeper's answers show. Show"),
           ("| A knowledge-base entry | a copy of a sourced entry, or nothing | memory |\n", ""),
           ("The seed's list of borrowed forms points at knowledge-base entries kept with the recs skills (Cockburn, Evans, Mavin, Nygard). Offer to copy them into the target's `docs/knowledge-base/`; if you cannot find them, drop the list from the target's AGENTS.md.\n\n", ""),
       ]
       for before, after in changes:
           assert text.count(before) == 1, before
           text = text.replace(before, after)
       open(path, 'w', encoding='utf-8').write(text)
       PY
       python3 $P/edit.py

3. The rows of the reification map for the two changed lines, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 3 | bash`, once; 7 rows are added.

       map=docs/reification-skills-map.csv
       cat >$P/rows <<'ROWS'
       UC-241,3,skills/recs-kickstart/SKILL.md,19,19
       UL-120,,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a1,skills/recs-kickstart/SKILL.md,19,19
       UC-241,9,skills/recs-kickstart/SKILL.md,27,27
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,27,27
       BR-258,,skills/recs-kickstart/SKILL.md,27,27
       ROWS
       awk -F, -v rows=$P/rows '
       $3 == "skills/recs-kickstart/agents-seed.md" && !n++ { while ((getline line < rows) > 0) print line }
       { print }' $map >$map.new && mv $map.new $map

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1380 alone. Read each beside its section, as in the task before.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/SKILL.md$"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the skill and the map together, for `UC-241 §3, §9: Start a system's records from its reification`: `git status --short` shows those two files alone; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
