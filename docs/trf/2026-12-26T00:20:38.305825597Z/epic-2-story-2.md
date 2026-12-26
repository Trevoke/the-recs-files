---
reviewed: false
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

Steps 7 and 8 and the last row of the second table stay as they are: they are user story 4's.

How step 6 reads without P1: `UC-241 §8: Start a system's records from its reification` has the record keeper start the service, with RECS_STORE set where they named a folder of their own, and the text says that, asks them to, and waits. It gives no command, and nothing of where the service, recs-db or relate come from. That is right as it stands, and not enough for an adopter: until user story 3 they learn from nothing here how to start it. Since a service started the wrong way can write another system's records into their folder, the text has the agent see that the records store is empty before the first proposal, whichever command P1 brings. What it says where the service cannot be reached is to give recs-db's reply and stop; user story 3 puts `UC-241 §7a, §8a: Start a system's records from its reification` there. P2 and P3 touch no line of this user story.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md; nothing is trained on, held out or compared. Each task's first step writes its checks of the text, seen to fail before the text changes and to hold after; its sums say that the files are the ones planned; and each row of the map names a standing record, a section it has and lines the file has. After each task one read-only reviewer, through recs-skills-requesting-review, who did not write it, is given the reading list and the difference by its two SHAs, and answers: does each changed sentence say what its section says, and nothing no section says; does it hold for a system that is no code; does it say or settle anything of P1, P2 or P3. After the last task, one review of the whole user story, which reads the skill through once as the lending library's agent.

The writer is a fresh subagent for each task, not under leash while the evals are aside, told not to read the history of evals/cases/; it gets this file and its task's plan, and runs the steps as they are written.

After the tasks nothing is copied to .claude/skills/ before the record keeper agrees to the difference. docs/reification-skills.version stays as it is until user story 6.

# Inferences

They are 286 to 300 of the change, kept here until this branch and trf-2026-12-26-gaps-epic-1 meet, as that branch holds this folder's inferences.md; they then go at its end, word for word, and this heading goes, from `IO-188 §inferences: The files of a change's plans and inferences`.

286. What remains of epic 2 goes on in this folder, as TRF-235 moved the version, from `IO-188: The files of a change's plans and inferences`. Its user stories keep their numbers, 2 to 6, so that each is one user story in both folders, and TRF-235 withdrew no record this user story reifies. The inferences 239 to 248 and 280 to 285 of docs/trf/2026-12-25T20:52:58.298054911Z/ hold.
287. SKILL.md names no skill it loads, but in steps 7 and 8, which user story 4 rewrites: it says that the record keeper changes the standing records, and recs-writing-records is loaded by its description, from `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` and the record keeper's ruling of 2026-12-12 on recs-brainstorming (rework.org). It announces itself as every other skill does, from the same ruling.
288. The reification is read before the record keeper is asked for the reification modalities, from `UC-241 §2, §3: Start a system's records from its reification`, so the two analyzers that read all of it are dispatched in step 1. Which system of a repository that holds several is the one thing asked before, as nothing can be read of it until then.
289. Until the system has an AGENTS.md that says how to talk to the record keeper, the agent takes that from the seed, from `UC-189: Answer a question the agent raises` and `ADR-171 §Decision: The recs files live apart from any system that uses them`.
290. The entry-point analyzer reports each "when" split into the occasion, what it covers and its bound, and the history analyzer reports only the reasons written down, from the record keeper's ruling of 2026-11-26 (rework.org). The failure-text analyzer's report serves the UI records and the domain-name analyzer's the terms and bounded contexts, from `UC-241 §7, §8: Start a system's records from its reification`; both go once the use cases are named, as they look only at what serves those.
291. Each prompt is dispatched as "a subagent with this text", which names no harness's tool, from `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns`.
292. Where docs/records-store.name is there already, as where another session began the work, the question is not asked again and the file is left, from `BR-251 §3: A committed file names the records store's folder, once`. The agent commits the file as it writes it, as that rule has a committed file.
293. The eight characters are drawn by a command, from `ADR-183 §Consequences: Ship the recs files as skills`, by which characters an agent is asked to draw repeat. The lines of .gitignore are left to user story 5: they are for the files of a copy in the repository, which waits on P2.
294. The vision is written to its file once agreed to, under three headings, the vision, who it serves and the needs it meets, as this system's is, from `UC-241 §6: Start a system's records from its reification`. The core domain is written nowhere: it says which use case comes first. How many use cases are in active development is not bounded, as `UC-241 §7: Start a system's records from its reification` gives no number.
295. interviewing.md holds how the vision and the names are asked for, one question at a time, from `UC-241 §6, §7: Start a system's records from its reification`. "I don't know" is listed as open, as `UI-102: The reply that brings the record keeper a question` lists what is open, and no record holds an open question.
296. A use case goes in one proposal with the records its steps name and the terms and bounded contexts they need, from `BR-245: A use case leads to each record a proposal adds or would cut off`, so no batch of one category is shown or sent. The titles are shown beside the steps that name them before the records are written out, from the record keeper's ruling of 2026-11-26 (rework.org).
297. The records store is seen to be empty before the first proposal, with `recs-db since` from a version before any record, from `BR-253 §1: A first start with no copy makes an empty records store` and `UI-130 §1: The reply that names each record standing at one version and not the other`. Where it names records of this system, as in a session that goes on with the work, the work goes on. It does not tell this system's service from another's whose records store is empty too.
298. The version the reification last followed is not read here, though it is that of the records before the first record change: user story 4 writes the version files and has it read, from `UC-241 §9: Start a system's records from its reification`.
299. When something happens is a step or a trigger of a use case, and its bound a business rule, and not an architectural decision, from `UL-83: Placement tests` (Record management) and the ruling inference 290 names; the red flag that said otherwise goes, with the one on sources of the knowledge base, which the skill no longer fills.
300. The skill flow gives recs-kickstart the steps its text carries out, §9 and §11 among them, which steps 7 and 8 carry out in part, and its four prompt templates as nodes, from `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. What it hands off to at its end is user story 4's.
