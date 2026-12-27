---
reviewed: ffdcdfdc9b812b88fe307ccad793944422358913
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- `IO-213: A time given to recs-db`
- `UI-166: The reply recs-db gives when a proposal is accepted or abandoned`, `UI-169: The reply recs-db gives when it is called wrongly`, `UI-170: The reply recs-db gives when the service refuses a record change`, `UI-173: The reply recs-db gives when asked for a proposal` and `UI-179: The reply that shows a use case and the records it has edges to`
- `IO-215: recs-db's answer under --json` and `IO-182: Exit statuses and streams of recs-db`

In the code, cli.ex of recs_db/lib/recs_db/, cli_test.exs of recs_db/test/recs_db/, and context/3 of service/lib/recs_service/reads.ex.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. recs-db takes a time as IO-213 gives it, says where a moved edge is held, and lists its options in square brackets. Its plan is epic-1-story-1-task-1.md.
2. The context of a use case gives a record cited as a whole by its text. Its plan is epic-1-story-1-task-2.md. It rests on task 1 for the merge alone.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.
