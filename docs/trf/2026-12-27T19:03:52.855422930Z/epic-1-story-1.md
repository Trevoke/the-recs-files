---
reviewed: false
---
# Reading list

User story 1 of epic 1. Not in this user story: the context of a use case, which is epic 3.

Each opened with `recs-db show ID`:
- `IO-213: A time given to recs-db`
- `UI-166: The reply recs-db gives when a proposal is accepted or abandoned`, `UI-167: The reply recs-db gives when asked for a proposal`, `UI-169: The reply recs-db gives when it is called wrongly` and `UI-170: The reply recs-db gives when the service refuses a record change`
- `IO-214: recs-db's answer under --json` and `IO-182: Exit statuses and streams of recs-db`

In the code, cli.ex of recs_db/lib/recs_db/ and cli_test.exs of recs_db/test/recs_db/.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. What cites the withdrawn records cites their successors. Its plan is epic-1-story-1-task-1.md.
2. recs-db takes a time as IO-213 gives it, says where a moved edge is held, and lists its options in square brackets. Its plan is epic-1-story-1-task-2.md. It rests on task 1.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.
