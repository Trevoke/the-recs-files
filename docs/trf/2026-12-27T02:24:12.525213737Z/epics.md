The reification is brought up to the records standing at 2026-12-27T02:24:12.525213737Z, which moved while epic 2 of docs/trf/2026-12-27T00:43:44.150839519Z/epics.md was being carried out: its task is carried out, at e93061ff, and the findings of its reviews at b3079ae0, 9adabf90 and 21aba945, on the branch trf-2026-12-27-kickstart-story-4; nothing of it is merged. This folder goes on from there, with congruence at e5dd3816 merged in, at 60f8e64a. The records TRF-256 and TRF-257 brought since: `UC-268: Agree to a proposal`, which supersedes UC-262, and `UC-269: Start a system's records from its reification`, which supersedes UC-267.

What the successors change:
- UC-262, to UC-268: §8d and §8d1, a service on another machine, are new; every other section has the same key and says the same.
- UC-267, to UC-269: the order. AGENTS.md, the version files and the copy (§7, §8, §9, once §8, §9 and §11) come before the record changes (§10, once §7), and the list of the changes they call for is last (§11, once §10). Where the service holds records already, the agent says where it answers and which it holds, and the use case fails (§4b1); UC-267 §4b2, §4b2a and §4b2a1 are carried by none. With a service on another machine, no copy is made and the start goes on (§9a). UC-267 §9a, §9a1, §11a, §11b and §11b1 are §8a, §8a1, §9a, §9b and §9b1.

The places that cite a withdrawn record, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out:
- UC-262: 31 lines of service/, 14 of recs_db/, 1 of README.md, 30 rows of docs/reification-skills-map.csv and 1 line of skills/skill-flow.dot.
- UC-267: 59 rows of docs/reification-skills-map.csv and 11 lines of skills/skill-flow.dot. No skill's text names it.

The epics, in order:

1. recs-kickstart starts records only where there are none, and has AGENTS.md, the version files and the copy come before the first record change, for `UC-269: Start a system's records from its reification`: SKILL.md and agents-seed.md of skills/recs-kickstart/, docs/reification-skills-map.csv and skills/skill-flow.dot.
2. What cites UC-262 cites `UC-268: Agree to a proposal`, and the map says where a service on another machine is taken up: service/, recs_db/, README.md, docs/reification-skills-map.csv and skills/skill-flow.dot. Citations alone change.

What remains of the folder before this one, docs/trf/2026-12-27T00:43:44.150839519Z/:
- Its epic 2 goes on as epic 1 here. The reification reviews that its epic-2.md and epic-2-story-1.md still ask for are made of the work of both folders, once, for the files here.
- Its checks files stay as written. epic-1-story-1-checks.md here takes the place of its epic-2-story-1-checks.md, whose 1 to 8 start from UC-267's order and from records held already. Of its epic-1-story-1-checks.md, 1 to 7 and 10 to 13 give way to those here, and so does its epic-1-checks.md, wherever they expect what UC-267 alone says; 8 and 9, on another place for the service and on a start that fails, hold as they are; check 1 of epic-1-checks.md, the download, waits for a release. Of its epic-2-story-1-checks.md, check 4, the first line with a release, is still run, from a fresh start: the checks here have none on it.
- User story 6 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md, and epic 4 there, stay held until a release is published.

Each epic has one user story, and its reification checks are that user story's, in epic-1-story-1-checks.md and epic-2-story-1-checks.md.

A fault of the merged reification, found by a triage of rework.org at 409c3646, with the records as they stood, is an epic of its own:

3. Where a record the record keeper asked to supersede or retire stops standing before the proposal is sent, recs-writing-records stops, for `UC-176: Supersede an accepted record` and `UC-177: Retire an accepted record`: one line of skills/recs-writing-records/SKILL.md, and docs/reification-skills-map.csv. It rests on neither epic 1 nor epic 2, and its one user story's reification checks, in epic-3-story-1-checks.md, are the epic's.

Two faults of the service, met by the agents that ran epic 3's reification checks, with the records as they stood, are an epic of their own:

4. A proposal or a revision that names a record no longer standing is refused for that, though the change that took it out of standing also undid a move the proposal holds; and a refused proposal gives no number as its own. For `BR-209 §2: A successor replaces only a standing record`, `UC-243 §2a, §2a1: Send a proposal`, `UC-199 §4a: Revise a proposal` and `ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence`: three files of service/lib/ and their tests. It rests on no other epic, and its one user story's reification checks, in epic-4-story-1-checks.md, are the epic's.

What epic 4's review and reification checks found the service still owes, with the records as they stood, is an epic of its own:

5. A revision of an open proposal whose superseded or retired record has fallen, a revision of an accepted proposal that holds a move, and a proposal that moves the edge of a withdrawn use case are refused, each naming what the write rule found. For `UC-199 §4a: Revise a proposal`, `BR-202 §4: A proposal is accepted or abandoned once`, `BR-225 §9, §10: A proposal moves each standing record's edge to what it supersedes` and `UI-106 §2: The reply that says why a write rule refused a record change`: three files of service/lib/, one write rule and their tests. It rests on epic 4, and its one user story's reification checks, in epic-5-story-1-checks.md, are the epic's.

Two small faults of what a refusal says, older than epic 5 and seen by its review and reification checks, are an epic of their own:

6. The refusal of a revision of a proposal already accepted or abandoned names it by the title it keeps, and recs-db prints a retirement's reason without the line end that ends it, in a refusal, in show and in proposal. For `BR-202 §4: A proposal is accepted or abandoned once`, `IO-190 §refused: The service's answer to a record change`, `IO-158: A proposal file` and `UI-119 §2: The reply that shows a record`: service/lib/recs_service/proposals.ex, recs_db/lib/recs_db/cli.ex and their tests. It rests on no other epic, and its one user story's reification checks, in epic-6-story-1-checks.md, are the epic's.
