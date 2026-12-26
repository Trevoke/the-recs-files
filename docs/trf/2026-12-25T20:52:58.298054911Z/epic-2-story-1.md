---
reviewed: 6292f72165d0cae3dde76d3a4182539366e8ebb8
---
What recs-skills-writing-plans asks a plan to hold is here: the reading list, the changes, the checks, the writer. It is kept here and not under docs/plans/, from `IO-188 §epic, §story, §task: The files of a change's plans and inferences`.

Reading list, each opened with `./recs-db show ID`:
- `UC-241 §3, §9: Start a system's records from its reification`
- `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`
- `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` and `IO-170: A reification map`
- `UC-159 §1: Read the system's reification modalities`
- `BR-258 §1, §2, §3: Every system's service is at one usual place by default`
- `BR-250 §1, §2: The records store is kept outside the repository by default` and `BR-251: A committed file names the records store's folder, once`
- `BR-248: A search finds each record holding any one of its words, whole`
- `UC-189: Answer a question the agent raises`, `UI-102: The reply that brings the record keeper a question`, `SG-18: Question card`, `SG-28: Citation`, `SG-32: Reference to a record`, `SG-36: Candidate mark` and `BR-219: The agent acts on nothing a question leaves open until it is answered`
- `BR-195: New terms wait for the record keeper's agreement` and `BR-197: A candidate word is spelled like no term of its bounded context`
- `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` and `UC-151 §2: Add a fact to the knowledge base`
- `ADR-202 §Decision: Reification skills are a prototype adapted from superpowers`

The tasks, in order, each a change of its own, committed alone and kept or reverted on its own; the text cites no record.

1. skills/recs-kickstart/agents-seed.md, 516 lines, becomes this repository's AGENTS.md, line for line, with five places to fill and without what is only this repository's, 208 lines, for `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them` and `UC-241 §9: Start a system's records from its reification`; and the reification map takes the rows of the seed and of AGENTS.md, for `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`. AGENTS.md's text does not change.
2. skills/recs-kickstart/SKILL.md, step 2, step 7 and what it says of the borrowed forms, so that it says of the seed what the seed now holds, for `UC-241 §3, §9: Start a system's records from its reification`. The rest of SKILL.md is user story 2's and 4's.
3. The findings of task 1's review, in AGENTS.md, the seed, and the two lines of SKILL.md that say what the seed asks for: "system" for "project", for `BR-62: A concept goes by one term`; the knowledge base in org, for `ADR-184 §Decision: Write the knowledge base in org`; each candidate word marked, for `SG-36: Candidate mark`; the agent goes on with the work a question does not touch, for `BR-219 §2: The agent acts on nothing a question leaves open until it is answered`; and, in the seed alone, no skill of superpowers named, and two places to fill said better, for `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`. It is carried out after task 2, whose text and count of rows it starts from, and before the user story's review. AGENTS.md changes in this task alone; no line of the three files moves, so the lines given below hold.

The five places to fill: the reification modalities, each with where it lives and the command that runs its checks (line 17); the place of the service (23); the folder of the records store (38); git worktrees, left out where the record keeper wants none (193); how the work is recorded and a change is merged (197).

What waits on the record keeper, and where it goes in the seed once settled. The seed holds no mark of any of it:
- P1, the command that starts the service, how it is known to be down, and how recs-db is had and run: a paragraph after line 40, the end of "The records store (`recs-db`)", and, where recs-db is not simply on the PATH, line 24, "read with `recs-db`".
- P2, the copy of the records store and the command that renews it: a paragraph after line 40, before P1's.
- P3, the marks: around the recs files' text, which now runs from line 1 to line 208 with the system's own facts in the five places.

How the seed reads whole without them: it says where the service is, that the records are read with `recs-db`, and each read command, which is all an agent needs where the service runs and recs-db is to be had, whatever P1 settles; it says where the records store is and nothing of a copy, which is true of a system with none; and it reads the same with marks or without. What it cannot yet give is what `UC-241 §9: Start a system's records from its reification` also asks for, the command that starts the service: where the service is down, the agent has recs-db's reply that it cannot be reached, and nothing says how to start it. That is user story 3's, after P1, and the seed goes to no adopter before user story 6.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md; the two cases for kickstart, starting-records-from-a-realization and choosing-a-realization-modality, are owed. So nothing here is trained on, held out or compared, and there is no table of open causes. Each task's first step writes its checks of the text, seen to fail before the text changes, and to hold after:
- task 1: no withdrawn word or form in the seed; no record cited; five places to fill and no other `<`; the seed differs from AGENTS.md in the nine places planned alone; nothing in it that is only this repository's, nor of what waits;
- task 2: no withdrawn word in SKILL.md, nor what the seed no longer has; step 2 asks for the reification modalities; step 7 names each place to fill;
- task 3: no "project" in AGENTS.md or the seed; each sentence the review asked for; the seed differs from AGENTS.md in the same nine places, the last now taking in the sentence on superpowers;
- each task: each row of the map for the changed files names a standing record and a section it has, on lines the file has.
After each task, one read-only reviewer through recs-skills-requesting-review, who did not write it, given the reading list and the difference by its two SHAs, opens each section and answers: does each sentence of the seed say what its section says, by the rows of the map; does any sentence hold for this repository alone; does the seed read whole with the five places filled for an invented lending library; does it say or settle anything of P1, P2 or P3. Then one review of the user story. After them, checks 18 and 22 of docs/trf/2026-12-23T19:06:21.417218014Z/epic-1-checks.md and check 5 of its epic-1-story-1-checks.md, which failed on the seed, are run again.

The writer is a fresh subagent, not under leash while the evals are aside, told not to read the history of evals/cases/; it gets this file, inferences.md from 239 and its task's plan, and runs the steps as they are written. Where a check does not say what the plan has it say, it stops and says so.

After the tasks: the record keeper sees the difference; once they agree, skills/recs-kickstart/ is copied to .claude/skills/, through recs-skills-verification-before-completion. docs/reification-skills.version stays as it is, from inference 240.
