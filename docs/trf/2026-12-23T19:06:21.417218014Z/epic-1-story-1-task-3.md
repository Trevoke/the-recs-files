---
carried-out: 854a48ea387be52d814fc35dc3bebc89d26ae450
---
1. Carry out steps 2 to 7 in order, then 9, each one sentence committed alone, its text and its rows together. In each: run its check and see it say "not so"; have the writer change the sentence, its paragraph staying one line and citing no record, for `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`; run the check again and see it say "so"; see `git diff` show that sentence alone; run its command on the reification map, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`; commit, with the citation the step opens with in the message.
2. What a search finds, in skills/recs-writing-records/SKILL.md, line 16, for `BR-248: A search finds each record holding any one of its words, whole`. The check:

       awk '/recs-db search WORDS/ && /title/ && /any one of/ { s = 1 }
            END { exit !s }' skills/recs-writing-records/SKILL.md && echo so || echo not so

   The sentence says of `recs-db search WORDS`: it finds the records whose title, text or a section holds any one of the words, and holds it whole. What the line says of `recs-db show` and `recs-db cited-by` stays. Its rows, 1 added:

       awk -F, -v OFS=, '
       { print }
       $1 == "ADR-183" && $3 == "skills/recs-writing-records/SKILL.md" && $4 == 16 {
         print "BR-248", "", $3, 16, 16
       }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv
3. A proposal not sent, in step 8 of "Making a proposal" in the same file, lines 40 and 41, for `UC-236 §1a1, §1b1, §2c1: Send a proposal`. The check:

       awk '/^8\. / { o = !/Where it is refused:$/ }
            /^   - recs-db refuses the file/ { f = /called wrongly/ && /cannot be reached/ && /fails/ && /stop/ }
            END { exit !(o && f) }' skills/recs-writing-records/SKILL.md && echo so || echo not so

   The first item of the list, line 41, says:
   - where recs-db refuses the file, what it says today, word for word: only this reply points at a line of the file, as `UI-125: The reply recs-db gives when it refuses a file` gives;
   - where recs-db is called wrongly, a file it cannot read included, and where the service cannot be reached or fails: give the record keeper recs-db's reply, as `UI-126: The reply recs-db gives when it is called wrongly` and `UI-139: The reply recs-db gives when the service cannot be reached or fails` give, and no line of the file is spoken of;
   - in all three, stop: each of the three sections ends "the use case fails".
   The words that open the list, the last of line 40, "Where it is refused:", take in a proposal that was never sent or never answered as well as one refused; the rest of line 40 stays. Its rows, 6 changed and 4 added:

       awk -F, -v OFS=, '
       $3 == "skills/recs-writing-records/SKILL.md" {
         if ($1 == "UC-200") $1 = "UC-236"
         if ($1 == "UI-101") $1 = "UI-125"
       }
       { print }
       $1 == "UI-125" && $3 == "skills/recs-writing-records/SKILL.md" && $4 == 41 {
         print "UC-236", "1b1", $3, 41, 41
         print "UI-126", "", $3, 41, 41
         print "UC-236", "2c1", $3, 41, 41
         print "UI-139", "", $3, 41, 41
       }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv
4. A revision not sent, in the item "Revise" of "Reviewing and agreeing to a proposal" in the same file, line 62, for `UC-236 §1, §1a1, §1b1, §2c1: Send a proposal`, whose step 1 sends "the revision of an open proposal" too. The check:

       awk '/^   - \*\*Revise:\*\*/ && /refuses the file/ && /called wrongly/ && /cannot be reached/ && /fails/ && /stop/ { s = 1 }
            END { exit !s }' skills/recs-writing-records/SKILL.md && echo so || echo not so

   The item also says: where recs-db refuses the file, or is called wrongly, or the service cannot be reached or fails, give the record keeper recs-db's reply, and stop, as for a new proposal; the proposal is shown again only where it was revised. The rest of the item stays. Its rows, 6 added:

       awk -F, -v OFS=, '
       { print }
       $1 == "UC-199" && $2 == "4c" && $3 == "skills/recs-writing-records/SKILL.md" && $4 == 62 {
         print "UC-236", "1a1", $3, 62, 62
         print "UI-125", "", $3, 62, 62
         print "UC-236", "1b1", $3, 62, 62
         print "UI-126", "", $3, 62, 62
         print "UC-236", "2c1", $3, 62, 62
         print "UI-139", "", $3, 62, 62
       }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv
5. A record that no longer stands, in the first paragraph of "Superseding and retiring" in the same file, line 47, for `UC-223 §1a1: Validate that a record still stands`. The check:

       awk '/^First validate that the record still stands/ && /recs-db lineage ID/ && /retired/ { s = 1 }
            END { exit !s }' skills/recs-writing-records/SKILL.md && echo so || echo not so

   The paragraph also says: find the record's successors with `recs-db lineage ID`, and name each one that change wrote, or say that it retired the record, as `UI-97 §1: The reply that tells the record keeper a record no longer stands` gives. As `UI-117: The reply that lists the records a record supersedes and its successors` lists every later successor too, the nearest first, the sentence keeps to those that change wrote. That the agent names the record and the change, and stops, stays. Its rows, 2 changed and 1 added:

       awk -F, -v OFS=, '
       $1 == "UC-136" && $3 == "skills/recs-writing-records/SKILL.md" { $1 = "UC-223" }
       { print }
       $1 == "UI-97" && $3 == "skills/recs-writing-records/SKILL.md" && $4 == 47 {
         print "UI-117", "", $3, 47, 47
       }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv
6. The key of a section of an I/O record, in skills/recs-writing-records/references/io-record.md, line 40, for `IO-181 §section: The text of an I/O record`. The check:

       awk '/cited by its key/ && /lowercase/ && /hyphen/ { s = 1 }
            END { exit !s }' skills/recs-writing-records/references/io-record.md && echo so || echo not so

   The sentence on the key also says: the key is the entry's in lowercase, each run of spaces in it one hyphen, as §due-date for "Due date". What the line says today stays, §due included, and assets/io-record.org stays as it is. Its rows, 2 changed, the template's and the example's:

       awk -F, -v OFS=, '
       $1 == "IO-143" && $3 ~ "^skills/recs-writing-records/" { $1 = "IO-181" }
       { print }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv
7. What a search finds, in the repository's AGENTS.md, line 27, for `BR-248: A search finds each record holding any one of its words, whole`. The check:

       awk '/^- `search WORDS`:/ && /title/ && /any one of/ { s = 1 }
            END { exit !s }' AGENTS.md && echo so || echo not so

   The line says of `search WORDS` what step 2 has the skill say, one line in place of one; skills/recs-kickstart/agents-seed.md stays as it is. Its rows, 1 added; and the 7 rows AGENTS.md already has change, each to the lines that reify its section today, 11 further down:

       awk -F, -v OFS=, '
       $3 == "AGENTS.md" {
         if (!n++) print "BR-248", "", $3, 27, 27
         $4 += 11; $5 += 11
       }
       { print }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv

   Run this command once. `sed -n 172,180p AGENTS.md` then shows the lines of `UC-189 §1a1, §1b1, §9b1, §9c1, §9d1: Answer a question the agent raises`, from "A question about the vision" to "frame it."
8. Move the rows of this skill whose sentence stays as it is, for `UC-240 §1, §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`, 18 changed:

       awk -F, -v OFS=, '
       $3 ~ "^skills/recs-writing-records/" {
         if ($1 == "UC-129") $1 = "UC-222"
         if ($1 == "UC-220") $1 = "UC-240"
         if ($1 == "BR-222") $1 = "BR-245"
         if ($1 == "IO-168") $1 = "IO-183"
         if ($1 == "UI-90") $1 = "UI-112"
       }
       { print }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv

   Then no row of this skill or of AGENTS.md names a withdrawn record, and this prints nothing:

       awk -F, '$3 ~ "^(skills/recs-writing-records/|AGENTS.md$)" &&
         $1 ~ /^(UC-129|UC-136|UC-200|UC-220|BR-222|IO-143|IO-168|UI-90|UI-101)$/' docs/reification-skills-map.csv

   Commit the rows alone, with `UC-240 §8d1: Reify a change in the system's reification modalities` in the message. Over steps 2 to 8, 35 rows changed and 13 were added.
9. What a search finds, in skills/recs-brainstorming/SKILL.md, line 17, for `BR-248: A search finds each record holding any one of its words, whole`. The check:

       awk '/recs-db search WORDS/ && /title/ && /any one of/ { s = 1 }
            END { exit !s }' skills/recs-brainstorming/SKILL.md && echo so || echo not so

   The line says of `recs-db search WORDS` what step 2 has recs-writing-records say; the rest of the line stays. Its rows, 1 added:

       awk -F, -v OFS=, '
       { print }
       $1 == "ADR-183" && $3 == "skills/recs-brainstorming/SKILL.md" && $4 == 17 {
         print "BR-248", "", $3, 17, 17
       }' docs/reification-skills-map.csv > docs/reification-skills-map.csv.new &&
         mv docs/reification-skills-map.csv.new docs/reification-skills-map.csv

   With this step the task changes 35 rows and adds 14, and the map holds 1308. The skill's rows that name a withdrawn record are the next task's.
