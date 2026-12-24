---
carried-out: 8da1dad0334566ddd5fda161ac74232d7d826bf0
---
1. See the check fail on the reification map and the skill flow as they are, for `UC-240 §1, §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`. It asks of each record they name whether it stands, of each section they give whether its record has it, and of each row whether its lines are inside its file. Run it with bash from the root of the worktree, with the records service running; it takes about a minute and a half, and reads the records alone:

       db=$(git rev-parse --path-format=absolute --git-common-dir)/../recs_db; t=$(mktemp -d)
       { awk -F, 'NR > 1 { print $1 "," $2 }' docs/reification-skills-map.csv
         awk '{ gsub(/\\n/, " "); r = ""
                while (match($0, /[A-Z]+-[0-9]+|§[A-Za-z0-9]+|var [0-9]+|[()]/)) {
                  w = substr($0, RSTART, RLENGTH); $0 = substr($0, RSTART + RLENGTH)
                  if (w == "(") was = r; else if (w == ")") r = was
                  else if (w ~ /-/) { r = w; print r "," } else { sub(/^§/, "", w); print r "," w } } }' skills/skill-flow.dot
       } | sort -u > $t/named
       cut -d, -f1 $t/named | sort -u | while read -r r; do (cd "$db" && ./recs-db show $r) > $t/$r; done
       while IFS=, read -r r s; do
         sed -n 2p $t/$r | grep -q '^Accepted since' || echo "$r does not stand"
         test -z "$s" || grep -qE "^(Step|Extension|Variation|Interest|Section|Example) $s( \(|:)" $t/$r || echo "$r has no §$s"
       done < $t/named | sort | uniq -c
       awk -F, 'NR > 1 { if (!($3 in n)) { n[$3] = 0; while ((getline l < $3) > 0) n[$3]++ }
                         if ($4 < 1 || $5 < $4 || $5 > n[$3]) print "outside its file: " $0 }' docs/reification-skills-map.csv
       wc -l < $t/named; rm -r $t

   It says that IO-176, UC-220 and UI-110 do not stand, under 1, 44 and 1 of the 342 names it reads, and nothing else. The counts of this plan are those of revision d68e9d0; a row the map gains before this task adds to the names read here and in 5, and to the rows left in 4.
2. Name the standing record in each row of the reification map that names one of the three, for `UC-240 §1, §8d1: Reify a change in the system's reification modalities`, `IO-188: The files of a change's plans and inferences` and `UI-130: The reply that names each record standing at one version and not the other`:

       awk -F, -v OFS=, '
       { sub(/^UC-220$/, "UC-240", $1)
         sub(/^IO-176$/, "IO-188", $1)
         sub(/^UI-110$/, "UI-130", $1)
         print }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv

   196 rows change, 164, 30 and 2, and none is added: `git diff --numstat` says 196 and 196. No section's key changes: the one thing that moved between the two use cases, a user story's reification checks, from §5 to §6, is on no line these rows give. The one row left at §5, skills/recs-reviewing-code/SKILL.md 18, is on the user stories an epic's file lists, which `UC-240 §5: Reify a change in the system's reification modalities` still has. Commit the map alone, with `UC-240 §8d1: Reify a change in the system's reification modalities` in the message.
3. Name the standing record in the skill flow, for `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`, `UC-240 §5, §6, §10: Reify a change in the system's reification modalities`, `IO-188 §story-checks: The files of a change's plans and inferences` and `BR-247: Reification checks run on a records store of their own`. The check, seen to say "not so" three times:

       for l in '"the user story'"'"'s tasks\nUC-240 §6 (IO-188), §6a"' \
         '\nUC-240 §4, §6, §10 (IO-188, BR-207, BR-247, UI-111)"' \
         'plan_tasks   -> "recs-reification-checks" [kind=delegate, style=dashed, constraint=false, label="UC-240 §6"];'
       do grep -qF -- "$l" skills/skill-flow.dot && echo so || echo not so; done

   Keep what the picture says today, then change the flow:

       says() { dot -Tsvg "$1" | sed 's/&#45;/-/g' | grep -oE '<(title|text)[^>]*>[^<]*' | sed 's/^[^>]*>//' | sort; }
       new='s/UC-220/UC-240/g; s/IO-176/IO-188/g; s/UI-110/UI-130/g'
       was=$(mktemp); is=$(mktemp)
       says skills/skill-flow.dot | sed "$new" > $was
       sed -i -e "$new" \
         -e '/^      plan_tasks /s/§6, §6a/§6 (IO-188), §6a/' \
         -e '/^    "recs-reification-checks" /s/§4, §5, §10 (IO-188, BR-207, /§4, §6, §10 (IO-188, BR-207, BR-247, /' \
         -e '/^  plan_stories -> "recs-reification-checks" /{s/plan_stories/plan_tasks  /;s/§5/§6/}' skills/skill-flow.dot
       says skills/skill-flow.dot > $is; diff $was $is; rm $was $is

   - 55 namings on 46 lines change their record, and `git diff --numstat` says 46 and 46;
   - the node of the user story's tasks gains `IO-188: The files of a change's plans and inferences`; the node of the epic's user stories keeps it, as its file is one of them too;
   - the node of recs-reification-checks says §4, §6, §10, and gains `BR-247: Reification checks run on a records store of their own`;
   - line 81, the edge that has a user story's reification checks written, goes from the user story's tasks, at §6.
   Run the check again: it says "so" three times. `dot` reads the flow with no error, before and after, and gives 169 titles and lines of text each time; but for the three records renamed, the difference is those two nodes and that edge, its title and its label, and nothing else. No picture of the flow is kept in the repository, so none is made again. Commit the flow alone, with `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` in the message.
4. Remove the rows whose lines do not hold what they name, a fault older than this change, for `IO-170: A reification map`, whose writer keeps each row "on the lines that reify its section, changing or removing the row where a change to the file moves, changes or removes them". Keep the five in a file:

       rows=$(mktemp); cat > $rows <<'END'
       UC-240,8b1a2,skills/recs-subagent-driven-development/SKILL.md,16,16
       UL-118,,skills/recs-subagent-driven-development/SKILL.md,10,10
       UL-118,,skills/recs-reification-checks/SKILL.md,10,10
       UL-150,,skills/recs-receiving-code-review/SKILL.md,3,3
       UL-152,,skills/recs-reviewing-code/SKILL.md,28,28
       END
       sed -i 's/^ *//' $rows; grep -cxFf $rows docs/reification-skills-map.csv

   It says 5. Read each line first:
   - the record keeper changing the standing records, `UC-240 §8b1a2: Reify a change in the system's reification modalities`, is on line 17 of recs-subagent-driven-development, which keeps its row, and not on line 16;
   - neither line 10 says `UL-118: System` (Record management);
   - line 3 of recs-receiving-code-review no longer says `UL-150: Task` (Record reification), and line 28 of recs-reviewing-code no longer says `UL-152: Reification review` (Record reification).
   Then:

       grep -vxFf $rows docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv
       grep -cxFf $rows docs/reification-skills-map.csv; rm $rows

   It says 0. 5 rows go, and of 1308 the map holds 1303, under its header. Commit the map alone, with `IO-170: A reification map` in the message.
5. Run the check of 1 again, after the last change: it prints 318, the names it reads, and nothing else. `git diff --stat` from the revision the task started from names docs/reification-skills-map.csv and skills/skill-flow.dot alone, so no text of a skill changed, for `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`.
