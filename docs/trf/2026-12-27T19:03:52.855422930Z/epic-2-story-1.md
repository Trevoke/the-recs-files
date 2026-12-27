---
reviewed: ffdcdfdc9b812b88fe307ccad793944422358913
---
# Reading list

User story 1 of epic 2.

Each opened with `recs-db show ID`:
- `UI-180: The reply that lists a projection's records`
- `BR-290: A read with Cypher finds only records that stand, unless asked for all`, `UI-165: The reply recs-db gives to a read with Cypher` and `UC-291: Learn what the system does in a situation`
- `IO-213: A time given to recs-db`, `IO-215: recs-db's answer under --json` and `IO-182: Exit statuses and streams of recs-db`
- `ADR-191: Keep a node for each move of an edge`

In the code, reads.ex, edge_moves.ex, relate.ex and web.ex of service/lib/recs_service/, and cli.ex of recs_db/lib/recs_db/.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. The service and recs-db list the bounded contexts, each with its number of UL terms, and the UL terms of one. Its plan is epic-2-story-1-task-1.md.
2. A read with Cypher finds the records that stand, or that stood at a version, or all, and writes nothing. Its plan is epic-2-story-1-task-2.md. It rests on task 1, whose lines are beside its own.
3. The skills and README.md say so. Its plan is epic-2-story-1-task-3.md. It rests on tasks 1 and 2.

The user story's reification checks are in epic-2-story-1-checks.md, left as they were written.
