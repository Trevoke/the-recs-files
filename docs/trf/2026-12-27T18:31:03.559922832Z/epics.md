The reification is brought up to the records standing at 2026-12-27T18:31:03.559922832Z. The versions before are planned, and carried out or being so, in docs/trf/2026-12-27T15:08:40.601709860Z/, whose second epic is on the branch trf-2026-12-27-search-model, and in docs/trf/2026-12-27T18:12:03.457342200Z/. This folder goes on from congruence at d55d292c.

The records since, in the four proposals it reifies:
- TRF-270: `BR-286: A newer Lean never stops the service from starting`, `UI-162: The reply that says which data descriptions Lean does not compile` and `UC-284: Take the recs-db and the service of a newer release`, which are new; and `UC-285: Start the records service`, which supersedes UC-282 and cites BR-286.
- TRF-271: `BR-287: Each task has an agent of its own, and each review another`, which is new; and UC-286, which stood for a few seconds: what cites UC-240 goes to `UC-288: Reify a change in the system's reification modalities` at once.
- TRF-272: `BR-288: The agent asks when a word takes a second meaning`, which is new; and `UC-287: Draft a record in its category's form`, which supersedes UC-272 and adds its §2e, §2e1, §2e2 and §2e2a.
- TRF-273: `BR-289: The agent pushes only as AGENTS.md or the record keeper says`, which is new; `UC-288: Reify a change in the system's reification modalities`, `UC-289: Agree to a proposal` and `UC-290: Start a system's records from its reification`, which supersede UC-286, UC-281 and UC-269; and `UI-163: The report that tells the record keeper a change is reified`, which supersedes UI-111 and adds its §2.

TRF-268 and TRF-269, before them, are planned on trf-2026-12-27-small-items, with every citation they move.

What they change:
- recs-db says which standing data descriptions the service's Lean does not compile, and an agent that takes a newer release for the record keeper asks it: `UC-284 §4, §5a1: Take the recs-db and the service of a newer release`.
- The agent pushes nothing unless AGENTS.md or the record keeper says so, and says that it did not: BR-289.
- It asks when its draft uses a word in a second meaning: BR-288.
- Which agent carries out a task, and which reviews it, is said outright: BR-287.
- Every section of a successor that a place cites has the key it had.

The places that cite a withdrawn record, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out, at d55d292c:
- UC-240: 231 rows of docs/reification-skills-map.csv and 30 lines of skills/skill-flow.dot.
- UC-272: 26 rows of the map.
- UC-281: 1 line of README.md, 34 of service/, 14 of recs_db/ and 1 of the skill flow, and 32 rows of the map.
- UC-269: 56 rows of the map and 6 lines of the skill flow.
- UI-111: 7 rows of the map and 2 lines of the skill flow.
- UC-282: none. UC-280, which it superseded: 94 lines of service/, 2 of packaging/, 1 of docs/knowledge-base/ and 13 rows of the map, which trf-2026-12-27-search-model moves to UC-282.

The epics, in order:

1. recs-db check compile names each standing data description the service's Lean does not compile, and what cites the withdrawn records cites those that stand: `BR-286: A newer Lean never stops the service from starting`, `UI-162: The reply that says which data descriptions Lean does not compile` and `UC-284 §4, §4a, §4b, §5, §5a, §5a1: Take the recs-db and the service of a newer release`.
2. The agent pushes only as it is told, asks when a word takes a second meaning, and hands each task to an agent of its own: `BR-289: The agent pushes only as AGENTS.md or the record keeper says`, `UI-163: The report that tells the record keeper a change is reified`, `BR-288: The agent asks when a word takes a second meaning`, `BR-287: Each task has an agent of its own, and each review another`, `UC-287 §2e, §2e1, §2e2, §2e2a: Draft a record in its category's form`, `UC-288 §8, §9, §10c1, §11, §11c1: Reify a change in the system's reification modalities`, `UC-289 §9: Agree to a proposal` and `UC-290 §9: Start a system's records from its reification`. It rests on epic 1 for the citations alone.
3. The agent takes the recs-db and the service of a newer release for the record keeper, and what cites the start cites the use case that stands: `UC-284: Take the recs-db and the service of a newer release` and `UC-285: Start the records service`. Its first task rests on epics 1 and 2; its second waits until epic 2 of docs/trf/2026-12-27T15:08:40.601709860Z/ is merged, whose files it changes.

Each has one user story, whose reification checks, in epic-1-story-1-checks.md, epic-2-story-1-checks.md and epic-3-story-1-checks.md, are the epic's.

Where this meets the branches beside it:
- trf-2026-12-27-small-items moves other citations in the same files and rows of the map. A line both change is settled by taking that branch's line and running the script of step 2 of epic-1-story-1-task-1.md again, which changes only what is still to be moved. The line of skills/recs-kickstart/agents-seed.md that lists the checks of recs-db is changed by both, and keeps what each says.
- trf-2026-12-27-search-model changes the start, the service's web.ex a few lines from the new check, and packaging/. Its rows of the map stand beside this one's, and git cannot merge the file: this branch's map is taken, and step 2 of epic-2-story-1-task-1.md of docs/trf/2026-12-27T15:08:40.601709860Z/, which moves citations alone, run again. Nothing else conflicts, as that branch stood at 7b39f2a5. The third epic of its folder, on the skills, changes other lines of the seed and of recs-kickstart's reference on the service.
- AGENTS.md of this system lists the checks of recs-db, and says nothing of check compile: the line is the record keeper's to agree.
