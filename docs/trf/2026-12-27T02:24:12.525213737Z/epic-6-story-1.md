---
reviewed: 208589222d460f0847d78cba5a24692d148a1b18
---
# Reading list

User story 1 of epic 6: two faults of what a refusal says. Not in this user story: the reasons the records store holds, which stay as they are; the form of a refusal in recs-db's plain reply, which no record gives; a revision that both replaces and removes one record, which `IO-160: A revision file` has no writer send; and the code of the successor of `BR-245: A use case leads to each record a proposal adds or would cut off`.

Each opened with `recs-db show ID`:
- `BR-202 §4: A proposal is accepted or abandoned once` and `UI-106: The reply that says why a write rule refused a record change`
- `IO-190 §refused: The service's answer to a record change`
- `DD-65: Retirement`, `IO-158: A proposal file`, `IO-160: A revision file`, `IO-167: A proposal as sent to the service` and `IO-183: A review file`
- `UI-119 §2: The reply that shows a record` and `SG-29: Quote`

In the code, service/lib/recs_service/proposals.ex, the write rules of service/priv/rules/ and recs_db/lib/recs_db/cli.ex.

# Tasks

Carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. A revision writes its title only to an open proposal, and recs-db prints a retirement's reason without the line end that ends it. Its plan is epic-6-story-1-task-1.md.

The user story's reification checks are in epic-6-story-1-checks.md, left as they were written.
