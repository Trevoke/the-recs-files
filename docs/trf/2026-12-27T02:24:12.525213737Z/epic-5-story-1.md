---
reviewed: 4a615b2c22c54a7a39bf8f61ebe5baeaa1d0651d
---
# Reading list

User story 1 of epic 5: three answers of the service, malformed or made today, that the records have refused. Not in this user story: the clash of `UC-244 §7: Find what a proposal changes` with `BR-245 §4: A use case leads to each record a proposal adds or would cut off`, which waits on the record keeper; a move of an edge of a record the same proposal supersedes or retires, which the records say two ways and which stays malformed until the record keeper rules (inference 532); what recs-db prints, which is the rows the service answers; and an edge the record does not hold, a successor that does not supersede what the edge names, or a record the store lacks, which stay malformed.

Each opened with `recs-db show ID`:
- `UC-199 §4a, §4b: Revise a proposal`
- `BR-202 §4: A proposal is accepted or abandoned once`
- `BR-209: A successor replaces only a standing record` and `BR-210: A proposal retires only a standing record`
- `BR-225 §9, §10: A proposal moves each standing record's edge to what it supersedes`, and its rule
- `UI-106 §2: The reply that says why a write rule refused a record change`
- `IO-190 §malformed, §refused: The service's answer to a record change`, and its last example
- `IO-167: A proposal as sent to the service` and `DD-58: Edge move`
- `BR-208 §5: An updated edge names the successor sections its record rests on` and `UC-244 §8: Find what a proposal changes`, for what is left out
- `BR-264 §4: A record change names only what the records store holds`

In the code, service/lib/recs_service/writer.ex, proposals.ex and proposals/moves.ex, and service/priv/rules/a_move_of_an_edge_acts_on_a_standing_record.cypher.

# Tasks

Carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. A revision asks the write rules of the whole open proposal, an accepted proposal is refused before its moves are looked at, and a move of an edge of a record that does not stand is refused by the write rule that names it. Its plan is epic-5-story-1-task-1.md.

The user story's reification checks are in epic-5-story-1-checks.md, left as they were written.
