The reification is brought up to the records standing at 2026-12-27T20:00:17.571217205Z. This folder was begun at 2026-12-27T19:03:52.855422930Z, after TRF-276, and keeps that name. The versions before are planned, and carried out or being so, in docs/trf/2026-12-27T15:08:40.601709860Z/ (search by meaning), docs/trf/2026-12-27T18:24:31.580245556Z/ (small mends, merged) and docs/trf/2026-12-27T18:31:03.559922832Z/ (a newer Lean, and what the agent pushes and asks). The images of a record, the examples and what each interest serves (TRF-279 to TRF-281) are planned on trf-2026-12-27-images, with their citations left to the last epic here. This folder goes on from congruence at fe47b66f, and its patches were made on 2e2f00f4 with trf-2026-12-27-newer-lean and trf-2026-12-27-search-model merged in.

The records since, in the five proposals it reifies:
- TRF-274: a reply that lists the bounded contexts, then the UL terms of one, now `UI-180: The reply that lists a projection's records`.
- TRF-275: `BR-290: A read with Cypher finds only records that stand, unless asked for all`, `UI-165: The reply recs-db gives to a read with Cypher` and `UC-291: Learn what the system does in a situation`.
- TRF-276: `IO-213: A time given to recs-db`, `UI-166: The reply recs-db gives when a proposal is accepted or abandoned`, `UI-169: The reply recs-db gives when it is called wrongly` and `UI-170: The reply recs-db gives when the service refuses a record change`, and use cases that name them.
- TRF-278: `IO-215: recs-db's answer under --json`, `UI-173: The reply recs-db gives when asked for a proposal`, and what `UI-179: The reply that shows a use case and the records it has edges to` and UI-180 §6 now say.
- TRF-282: `UL-155: Ubiquitous language term`, UL term for short, with a successor for each record that said "term".

What they change:
- recs-db takes a day, or a day and a time of day, for a time, and nothing else: no month, year, week, day of the year, or form without the dashes and colons.
- The listing of a proposal says in which section of a record each edge it moves is held.
- The list of commands has each option in square brackets.
- `recs-db projection UL` lists the bounded contexts, each with its number of UL terms, and `recs-db projection UL BC-N` the UL terms of one.
- The context of a use case gives a record that one of its edges means as a whole by its text. Before, the text was given only where no edge named a section.
- The service's titles, the skills, the tests and README.md say "UL term".
- `recs-db read` finds the records that stand, or that stood at `--as-of`, and with `--all` every record, its status in `status`. An agent whose query relied on finding the others asks with `--all`.

The epics, in order:

1. recs-db says what the records have it say: IO-213, UI-166, UI-169, UI-170, UI-173, UI-179 and IO-215.
2. An agent finds the standing records a situation needs, listing UL terms one bounded context at a time, and reading with Cypher what stands, or stood at an earlier version: UI-180, BR-290, UI-165 and UC-291. It rests on epic 1 for the time given.
3. The whole reification says "UL term", cites only records that stand, and keeps the version it follows: UL-155, UC-219, ADR-201 and IO-211. It is carried out when everything else is merged: epics 1 and 2, trf-2026-12-27-search-model and trf-2026-12-27-images.

No epic but the third moves a citation. A line epics 1 and 2 add cites the record that stands; the lines around it keep what they cite until then. A script moves them all, from TRF-268 on, and can be run again. It takes the place of a list of identifiers for each change.

An earlier version needs no epic of its own: it is some 40 lines beside the rest of task 2 of epic 2, as the service already turns back the moves of an edge for `show`.

Each has one user story, whose reification checks, in epic-1-story-1-checks.md, epic-2-story-1-checks.md and epic-3-story-1-checks.md, are the epic's.

Where this meets the branches beside it:
- trf-2026-12-27-newer-lean is merged, and epics 1 and 2 are ready to be carried out on congruence as it stood at 0f552f5e: their patches apply to it.
- trf-2026-12-27-search-model can go before them or after them: the patches apply with it merged in too, at a19aaa4b, where the map alone conflicts. It must be merged before epic 3. The task that trf-2026-12-27-newer-lean left waiting for it, the second of its epic 3, moves citations of the start alone: epic 3 here moves them, and nothing of it is left.
- trf-2026-12-27-images can go before epics 1 and 2 or after them. Both change recs-db's cli.ex and the service's reads.ex, so whichever comes second merges the first and is tried again. It must be merged before epic 3.
- trf-2026-12-27-small-items is merged, its epic 2 on citations included; what has been superseded since is moved by epic 3.
- git cannot merge the map: the side that holds more is taken, with the other's new rows added, and epic 3 puts the citations right.

AGENTS.md of this system says "term", and nothing of `projection UL BC-N` or of `read`. Step 7 of epic-3-story-1-task-1.md holds the text proposed, for the record keeper to agree.
