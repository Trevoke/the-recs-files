The reification is brought up to the records standing at 2026-12-31T17:23:21.884917385Z. It follows them at 2026-12-31T16:13:15.876279386Z now, in both reification modalities, skills and code. TRF-287 is all there is since:

- `UC-310: Send a proposal` supersedes UC-304. The agent puts a refused file right once (§1a1, §1a1a); a file sent already is an extension of its own (§1b); §1c speaks of a service that could not be reached too. What UC-304 §1a1 said of recs-db's refusal is now §1a and §1b.
- `UC-311: Agree to a proposal` supersedes UC-302. A proposal already accepted or abandoned is an extension of its own, §5f, where §5b1 held it. The other sections kept their places.
- `DD-68: Proposed record` supersedes DD-66. §v4 is new: no edge is held twice.

What they change:
- The service refuses a proposal or a revision one of whose records holds an edge twice, before it writes anything: `change.records[0].cites[1]: no edge is held twice`.
- recs-writing-records has the agent put a refused file right once, and send it again.

With them go two small faults noted beside them, whose records stand already:
- recs-db refuses an architectural decision with nothing under one of its headings, for `IO-204: The text of an architectural decision`.
- The service finds an entry of an I/O record on its own line, for `IO-181 §section: The text of an I/O record`, though the prose before it holds the same words. It is some ten lines.

The epics, in order:

1. What a file or a record may hold is refused as the records say, the agent puts a refused file right, and each citation names a record that stands: UC-310, UC-311, DD-68, IO-204 and IO-181.

It has one user story, whose reification checks, in epic-1-story-1-checks.md, are the epic's.

No standing record holds an edge twice, its sections taken in any order: read on 2026-12-31, 3,702 edges.
