---
carried-out: fa7826a89d8bec2b587d70afa4d20fafbb7b677e
---
1. See the check fail on the text as it is, for `UC-240 §6: Reify a change in the system's reification modalities`:

       awk '/Take up the next user story, and only now break it into tasks/ { t = NR }
            /subagent write/ && /epic-n-story-m-checks\.md/ { c = NR }
            END { exit !(t && c && t < c) }' skills/recs-writing-plans/SKILL.md && echo so || echo not so

   It says "not so".
2. Have the writer change steps 5, 6 and 8 of skills/recs-writing-plans/SKILL.md, for `UC-240 §5, §6: Reify a change in the system's reification modalities` and `IO-188 §story-checks: The files of a change's plans and inferences`, whose writer writes a user story's checks file "when work on that user story starts":
   - step 5 is today's step 6, word for word but its number;
   - step 6 has one fresh subagent write the reification checks of the user story taken up, in epic-n-story-m-checks.md, once that user story is broken into tasks. It tells the subagent that it writes reification checks, that user story's records, by record name, and the path of its checks file; once it returns, the checks file is recorded in version control, and what it reports apart is taken up as a decision no one record holds;
   - step 8 sends the work back to step 5 for the epic's next user story, to step 7 for the next task and to step 4 for the next epic.
   Each step stays one line.
3. Run the check of 1 again: it says "so". `git diff --stat` names skills/recs-writing-plans/SKILL.md alone, and `git diff` shows steps 5, 6 and 8 alone.
4. Move this skill's rows of the reification map, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`:

       awk -F, -v OFS=, '
       $3 == "skills/recs-writing-plans/SKILL.md" {
         was = $4
         if (was == 23) { $4 = $5 = 24; if ($1 == "UC-220") sub(/^5/, "6", $2) }
         if (was == 24) $4 = $5 = 23
         if ($1 == "UC-220") $1 = "UC-240"
         if ($1 == "IO-176") $1 = "IO-188"
       }
       { print }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv

   62 rows change, none is added, and no row of this file names a withdrawn record.
5. Commit the text and its rows together, with `UC-240 §5, §6: Reify a change in the system's reification modalities` in the message.
