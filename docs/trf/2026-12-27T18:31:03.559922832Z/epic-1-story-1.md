---
reviewed: 2240819382cd0014b6c54c175476be3fa6d2882a
---
# Reading list

User story 1 of epic 1. Not in this user story: what the agent does with the answer, which is epic 3.

Each opened with `recs-db show ID`:
- `BR-286: A newer Lean never stops the service from starting`, `UI-162: The reply that says which data descriptions Lean does not compile` and `UC-284: Take the recs-db and the service of a newer release`
- `BR-275: A proposal's data descriptions compile, with those that rest on them` and `IO-207: The text of a data description`
- `IO-182: Exit statuses and streams of recs-db`, `IO-179: recs-db's answer under --json`, `UI-126: The reply recs-db gives when it is called wrongly` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`

In the code, data_descriptions.ex, lean.ex and web.ex of service/lib/recs_service/, and cli.ex of recs_db/lib/recs_db/.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. What cites the withdrawn records cites their successors, but for the start's, which waits. Its plan is epic-1-story-1-task-1.md.
2. The service and recs-db check whether the standing data descriptions compile. Its plan is epic-1-story-1-task-2.md. It rests on task 1.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.
