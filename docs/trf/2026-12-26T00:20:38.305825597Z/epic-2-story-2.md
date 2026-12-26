---
reviewed: 193caf650eece8a3a4c64267ca1a326d8fda9e8e
---
# Reading list

User story 2 of epic 2: the record keeper starts a system's records with recs-kickstart, from what the system holds to the records of its first use cases, and the architectural decisions last. The skill is the files of skills/recs-kickstart/, and its place in skills/skill-flow.dot. Not in this user story: another place for the service (§7a, §8a, §10b), how the service is had and which command starts it, the system's AGENTS.md and version files (§9, §10), and the list of changes (§11).

Each opened with `./recs-db show ID`:
- `UC-241 §1, §2, §3, §4, §5, §6, §7, §8, §2a, §2a1, §2a2, §2a2a, §4a, §6a, §6a1, §6a2, §6a2a: Start a system's records from its reification`, and its minimal guarantee
- `UI-142: The question that asks the record keeper where the records store is kept`
- `IO-186: The file that names the records store's folder`
- `BR-250: The records store is kept outside the repository by default`, `BR-251: A committed file names the records store's folder, once`, `BR-254: RECS_STORE names another folder for the records store` and `BR-257: The records store's folder is the service's own, and is replaced whole`
- `BR-253 §1: A first start with no copy makes an empty records store` and `UI-130 §1: The reply that names each record standing at one version and not the other`
- `ADR-162 §Decision: Each term and each bounded context is a record of its own`
- `UC-188: Change the standing records`, `UC-193 §5: Create a proposal` and `BR-245: A use case leads to each record a proposal adds or would cut off`
- `UC-189: Answer a question the agent raises`
- `UL-83: Placement tests` (Record management), `UL-120: Reification modality` (Record reification) and `BR-62: A concept goes by one term`
- `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns`, `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`, `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`, `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` and `IO-170: A reification map`

# Tasks

In order, each carried out, reviewed and committed alone; the text cites no record. Tasks 1 to 5 each move the rows of the reification map with the lines.

1. SKILL.md's front matter and overview, with the line that announces the skill, and steps 1 and 2: what the system holds is read, and its reification modalities are chosen or confirmed, for `UC-241 §1, §2, §3, §2a: Start a system's records from its reification`. Two rows of the seed's examples in the reification map are put right with it, for `ADR-171 §Consequences: The recs files live apart from any system that uses them`.
2. The four analyzer prompts, and where SKILL.md dispatches them, for `UC-241 §2, §7, §8: Start a system's records from its reification` and `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns`.
3. Step 3, the folder of the records store, with references/the-records-store.md, for `UC-241 §4, §5, §4a: Start a system's records from its reification`, `UI-142: The question that asks the record keeper where the records store is kept` and `IO-186: The file that names the records store's folder`.
4. Steps 4 and 5, the vision and the names, with interviewing.md, for `UC-241 §6, §7, §6a: Start a system's records from its reification` and `ADR-162 §Decision: Each term and each bounded context is a record of its own`.
5. Step 6, the records use case by use case, with the two tables, for `UC-241 §8: Start a system's records from its reification` and `BR-245: A use case leads to each record a proposal adds or would cut off`.
6. skills/skill-flow.dot holds recs-kickstart, for `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`.
7. What the user story's review and its checks found: an open proposal looked for before the first one is drafted, a vision not agreed to asked about as a question about the vision, each file committed alone, and the lending library's name told from the system's, for `UC-241 §4, §6, §6a1, §7, §8: Start a system's records from its reification`, `UI-102 §5: The reply that brings the record keeper a question` and `UI-93 §1: The reply that lists the open proposals`.

Steps 7 and 8 and the last row of the second table stay as they are: they are user story 4's.

How step 6 reads without P1: `UC-241 §8: Start a system's records from its reification` has the record keeper start the service, with RECS_STORE set where they named a folder of their own, and the text says that, asks them to, and waits. It gives no command, and nothing of where the service, recs-db or relate come from. That is right as it stands, and not enough for an adopter: until user story 3 they learn from nothing here how to start it. Since a service started the wrong way can write another system's records into their folder, the text has the agent see that the records store is empty before the first proposal, whichever command P1 brings. What it says where the service cannot be reached is to give recs-db's reply and stop; user story 3 puts `UC-241 §7a, §8a: Start a system's records from its reification` there. P2 and P3 touch no line of this user story.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md; nothing is trained on, held out or compared. Each task's first step writes its checks of the text, seen to fail before the text changes and to hold after; its sums say that the files are the ones planned; and each row of the map names a standing record, a section it has and lines the file has. After each task one read-only reviewer, through recs-skills-requesting-review, who did not write it, is given the reading list and the difference by its two SHAs, and answers: does each changed sentence say what its section says, and nothing no section says; does it hold for a system that is no code; does it say or settle anything of P1, P2 or P3. After the last task, one review of the whole user story, which reads the skill through once as the lending library's agent.

The writer is a fresh subagent for each task, not under leash while the evals are aside, told not to read the history of evals/cases/; it gets this file and its task's plan, and runs the steps as they are written.

After the tasks nothing is copied to .claude/skills/ before the record keeper agrees to the difference. docs/reification-skills.version stays as it is until user story 6.
