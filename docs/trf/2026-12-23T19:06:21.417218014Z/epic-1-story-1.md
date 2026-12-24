---
reviewed: 6db44ea7638c06ce62b1fb2a4a372e3ecb36ee20
---
What recs-skills-writing-plans asks a plan to hold is here: the reading list, the changes, the checks, the writer. It is kept here and not under docs/plans/, from `IO-188 §epic, §story, §task: The files of a change's plans and inferences`.

Reading list, each opened with `./recs-db show ID`:
- `UC-240 §4, §5, §6, §10: Reify a change in the system's reification modalities`
- `IO-188 §story-checks: The files of a change's plans and inferences`, and the fifth item of its "The writer"
- `BR-247: Reification checks run on a records store of their own`
- `UC-236 §1a1, §1b1, §2c1: Send a proposal`, with `UI-126: The reply recs-db gives when it is called wrongly` and `UI-139: The reply recs-db gives when the service cannot be reached or fails`
- `BR-248: A search finds each record holding any one of its words, whole`
- `UC-223 §1a1: Validate that a record still stands`, with `UI-117: The reply that lists the records a record supersedes and its successors` and `UI-97: The reply that tells the record keeper a record no longer stands`
- `IO-181 §section: The text of an I/O record`
- `IO-170: A reification map` and `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`

The tasks, in order. Each sentence is a change of its own, committed alone and kept or reverted on its own; the text cites no record. Each changed paragraph stays one line, so no line below it moves.

1. skills/recs-writing-plans/SKILL.md, for `UC-240 §5, §6: Reify a change in the system's reification modalities` and `IO-188 §story-checks: The files of a change's plans and inferences`. Steps 5 and 6 change places, and step 8 follows:
   - step 5, today "Once the epic's user stories are planned, have one fresh subagent write each user story's reification checks", becomes step 6, and says: once the user story taken up is broken into tasks, one fresh subagent writes that user story's reification checks, and no other's; the rest of the step as it is, for that one user story;
   - step 6, "Take up the next user story, and only now break it into tasks", becomes step 5, its words as they are;
   - step 8, today "to step 6 for the epic's next user story", says step 5.
   Its 54 rows of the reification map move with it, and the 8 more whose lines change places.
2. skills/recs-reification-checks/SKILL.md, "Running the checks", step 2, for `BR-247: Reification checks run on a records store of their own`. Today "Run every check of every file on the reification at that revision, in a checkout of that revision of its own, as the system's AGENTS.md says of worktrees, leaving the working tree as it is; each as it is written, skipping none." It also says: a check that reads or writes records runs on a records store made for the checks, never on the one that holds the system's records. Its 27 rows move, and it gains 1.
3. skills/recs-writing-records/, six sentences, with the same sentence on `search WORDS` in AGENTS.md, line 27, and in skills/recs-brainstorming/SKILL.md, line 17:
   - SKILL.md line 16, today "`recs-db search WORDS` for the records whose text holds the words", says: the records whose title, text or a section holds any one of the words, whole; for `BR-248: A search finds each record holding any one of its words, whole`.
   - SKILL.md step 8, its first item, today "recs-db refuses the file: give the record keeper recs-db's reply, the line it points at and what is wrong there", stays; the same item also says: where recs-db is called wrongly, or the service cannot be reached or fails, give the record keeper recs-db's reply, and stop; for `UC-236 §1b1, §2c1: Send a proposal`. The words that open the list, "Where it is refused:", take in both.
   - SKILL.md "Superseding and retiring", first paragraph, today "where it does not, name it and the change that took it out of standing, and stop", says also: find its successors with `recs-db lineage ID`, and name each one that change wrote, or say that it retired the record; for `UC-223 §1a1: Validate that a record still stands`.
   - SKILL.md "Reviewing and agreeing to a proposal", its item "Revise", says of a revision what step 8 says of a new proposal: where it was not sent, give recs-db's reply, and stop; for `UC-236 §1, §1a1, §1b1, §2c1: Send a proposal`.
   - SKILL.md "Reviewing and agreeing to a proposal", step 1, says of a record the proposal supersedes or retires that no longer stands: name it, the change and the successors it wrote, as in "Superseding and retiring"; for `UC-187 §1: Validate a proposal against the standing records` and `UC-223 §1a1: Validate that a record still stands`.
   - references/io-record.md, today "each is a section, cited by its key (§due)", says also: the key is written in lowercase, each uses edge in it read as the words it says and each run of spaces a hyphen, as §due-date for "Due date"; for `IO-181 §section: The text of an I/O record`. assets/io-record.org stays as it is.
   Its 28 rows move, and AGENTS.md's 7, whose lines had moved; 23 are gained, 14 as epic-1-story-1-task-3.md gives and 9 after its reviews.
4. docs/reification-skills-map.csv and skills/skill-flow.dot, for `UC-240 §1, §8d1: Reify a change in the system's reification modalities`: the other 196 rows, of ten skills, change their record alone; in the flow, 55 namings on 46 lines change their record, and the line that has the checks written at the user stories (81) goes from the user story's tasks, at §6; the node of the user story's tasks gains (IO-188), and the node of recs-reification-checks says §4, §6, §10 and gains BR-247. Six rows whose lines do not hold what they name are removed from the map, five as epic-1-story-1-task-4.md gives and one after its review, for `IO-170: A reification map`. No text of a skill changes.

The withdrawn records and the ones that stand in their place, in the map and the flow: UC-220 → UC-240, IO-176 → IO-188, UC-129 → UC-222, UC-136 → UC-223, UC-200 → UC-236, BR-222 → BR-245, IO-143 → IO-181, IO-168 → IO-183, UI-90 → UI-112, UI-101 → UI-125, UI-110 → UI-130.

Rows gained, 24: BR-247 at skills/recs-reification-checks/SKILL.md 24; in skills/recs-writing-records/SKILL.md, BR-248 and UI-118 at 16, UI-123 and UC-236 §var 2 at 40, UC-236 §1b1, UI-126, UC-236 §2c1 and UI-139 at 41, UI-117 at 47, UC-223 §1a1 and UI-97 at 58, and UC-236 §1, §2, §1a1, §1b1, §2c1, §var 2, UI-92, UI-125, UI-126 and UI-139 at 62; and BR-248 at AGENTS.md 27 and at skills/recs-brainstorming/SKILL.md 17. The map then holds 1311 rows.

Checked, from sentence to record, with no text to change:
- `UC-222 §1, §2, §4: Find what a proposal changes`: step 7 has each of them; the successor adds only which reply recs-db gives.
- `UC-236 §1a1: Send a proposal` and `UI-125 §1: The reply recs-db gives when it refuses a file`: "give the record keeper recs-db's reply" gives every line of it.
- `BR-244: A proposed record's text cites a record with no words of its own`: the templates and examples write each such citation bare; the service refuses the rest, and step 8 has what then. No row, as the other write rules have none.
- `BR-245: A use case leads to each record a proposal adds or would cut off`: step 6 has the use case, step 7 each edge moved.
- `IO-183: A review file`, `UI-112: The reply that lists a projection's records` and `UI-130: The reply that names each record standing at one version and not the other`: only the order of what is listed changed, and no sentence says one.

The checks. No eval case is added or changed, and none is run, unless the record keeper chooses it. Before a sentence changes, its check is run and seen to fail; after, it holds:
- task 1: in SKILL.md, the line "Take up the next user story, and only now break it into tasks" comes before the line that has a subagent write epic-n-story-m-checks.md; step 8 says step 5 for the next user story;
- task 2: the step names a records store;
- task 3: line 16 says any one of the words; the first item of step 8 has a call made wrongly and a service not reached or failing; the paragraph on superseding and retiring names `recs-db lineage`; the example's line on keys says lowercase;
- task 4: each record the map and the flow name stands, and holds each section the map gives (fails today on the eleven records above); each row's lines are inside its file; `dot` reads the flow.
Then, for tasks 1 to 3, one read-only reviewer through recs-skills-requesting-review, given the reading list and the difference: whether each changed sentence says what its section says, and nothing no section says; and that nothing else changed.

The writer of tasks 1 to 3 gets the sentence, what is to change in it, and the text of each record that bears, in its brief; of the skills it changes those sentences and nothing else. It is a fresh subagent, not under leash while the evals are aside (record keeper, 2026-12-24, rework.org), and is told not to read the history of evals/cases/. Once its sentences are written and checked, the same subagent moves the map's rows, and commits; a reviewer that did not write them reviews them.

After the tasks: the record keeper sees the difference, each sentence beside its section, and how it was checked; once they agree, the three skills changed are copied to .claude/skills/, through recs-skills-verification-before-completion. docs/reification-skills.version stays as it is, from inference 66.
