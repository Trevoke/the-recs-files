---
carried-out: d72a01f6950e5197b7fe96bf4ab9e2921a95ea6d
---
1. See the check fail on the text as it is, for `BR-247: Reification checks run on a records store of their own`:

       awk '/^## / { running = ($0 == "## Running the checks") }
            running && /^2\. / && /records store/ { s = 1 }
            END { exit !s }' skills/recs-reification-checks/SKILL.md && echo so || echo not so

   It says "not so".
2. Have the writer change step 2 of "Running the checks" in skills/recs-reification-checks/SKILL.md, for `BR-247: Reification checks run on a records store of their own` and `UC-240 §10: Reify a change in the system's reification modalities`. The step also says:
   - which reification checks it is about: those that read or write records, and no others;
   - where such a check runs: on a records store of their own, one made for the checks;
   - where it never runs: on the records store that holds the system's records.
   What the step says today stays, word for word. The step stays one line, and cites no record, for `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`.
3. Run the check of 1 again: it says "so". `git diff --stat` names skills/recs-reification-checks/SKILL.md alone, one line added and one removed, and `git diff` shows that step alone.
4. Move this skill's rows of the reification map, and add the row of the changed step, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`:

       awk -F, -v OFS=, '
       $3 ~ "^skills/recs-reification-checks/" {
         if ($1 == "UC-220") { $1 = "UC-240"; sub(/^5/, "6", $2) }
         if ($1 == "IO-176") $1 = "IO-188"
       }
       { print }
       $1 == "UC-240" && $2 == "10" && $3 == "skills/recs-reification-checks/SKILL.md" && $4 == 24 {
         print "BR-247", "", $3, 24, 24
       }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv

   27 rows change, 26 of SKILL.md and 1 of references/a-checks-file.md; 1 is added; and no row of this skill names a withdrawn record.
5. Commit the text and its rows together, with `BR-247: Reification checks run on a records store of their own` in the message.
