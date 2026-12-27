The reification is brought up to the records standing at 2026-12-27T19:03:52.855422930Z. The versions before are planned, and carried out or being so, in docs/trf/2026-12-27T15:08:40.601709860Z/ (search by meaning), docs/trf/2026-12-27T18:24:31.580245556Z/ (small mends, merged) and docs/trf/2026-12-27T18:31:03.559922832Z/ (a newer Lean, and what the agent pushes and asks). This folder goes on from congruence at fe47b66f.

The records since, in the three proposals it reifies:
- TRF-274: `UI-164: The reply that lists a projection's records`, which supersedes UI-112. The terms are listed one bounded context at a time.
- TRF-275: `BR-290: A read with Cypher finds only records that stand, unless asked for all` and `UI-165: The reply recs-db gives to a read with Cypher`, which are new; and `UC-291: Learn what the system does in a situation`, which supersedes UC-175.
- TRF-276: `UI-166: The reply recs-db gives when a proposal is accepted or abandoned`, `UI-167: The reply recs-db gives when asked for a proposal`, `UI-168: The reply that shows a use case and the records it has edges to` and `IO-213: A time given to recs-db`, which are new; `UI-169: The reply recs-db gives when it is called wrongly`, `UI-170: The reply recs-db gives when the service refuses a record change`, `IO-214: recs-db's answer under --json`, `UC-292: Agree to a proposal`, `UC-293: Abandon a proposal`, `UC-294: Review a proposal` and `UC-295: Settle a change to the system`, which supersede UI-126, UI-156, IO-179, UC-289, UC-277, UC-192 and UC-204.

TRF-277 and what came after it are not in this change.

What they change:
- recs-db takes a day, or a day and a time of day, for a time, and nothing else: no month, year, week, day of the year, or form without the dashes and colons.
- The listing of a proposal says in which section of a record each edge it moves is held.
- The list of commands has each option in square brackets.
- `recs-db projection UL` lists the bounded contexts, each with its number of terms, and `recs-db projection UL BC-N` the terms of one.
- `recs-db read` finds the records that stand, or that stood at `--as-of`, and with `--all` every record, its status in `status`. An agent whose query relied on finding the others asks with `--all`.
- Every section of a successor that a place cites has the key it had.

The places that cite a withdrawn record, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out, are some 250 lines: in service/, recs_db/, README.md, skills/skill-flow.dot and docs/reification-skills-map.csv. UC-175 is cited nowhere, and UC-281 is, where a branch has not moved it to UC-289.

The epics, in order:

1. What cites the withdrawn records cites those that stand, once for all three proposals, and recs-db says what the records have it say: IO-213, UI-166, UI-167, UI-169, UI-170 and IO-214.
2. An agent finds the standing records a situation needs, listing terms one bounded context at a time, and reading with Cypher what stands, or stood at an earlier version: UI-164, BR-290, UI-165 and UC-291. It rests on epic 1 for the citations and for the time given.
3. The context of a use case gives each record it has an edge to as UI-168 says. It waits on the record keeper's answer to the question of inference 843, and is planned then.

An earlier version needs no epic of its own: it is some 40 lines beside the rest of task 2 of epic 2, as the service already turns back the moves of an edge for `show`.

The first two have one user story each, whose reification checks, in epic-1-story-1-checks.md and epic-2-story-1-checks.md, are the epic's.

Where this meets the branches beside it. It is carried out last, once both are merged into congruence:
- trf-2026-12-27-newer-lean changes the list of commands and the options in recs-db's cli.ex, the line of the seed under the ones this changes, and moves UC-281 to UC-289.
- trf-2026-12-27-search-model changes the service's reads.ex and web.ex near the reads.
- trf-2026-12-27-small-items is merged. Its `version?`, which refuses 2026-366, is replaced whole by the form of IO-213, which has no day of the year.
The patches of these plans were made on congruence at fe47b66f with those two merged in, at 2945db43 and 7b39f2a5. git cannot merge the map: the side that holds more is taken, and the script of step 3 of epic-1-story-1-task-1.md, which can be run again at any time, moves the citations.

AGENTS.md of this system lists what `projection KIND` gives, and says nothing of `projection UL BC-N` or of `read`: the lines are the record keeper's to agree.
