---
reviewed: e8dace24e548d8eb9df7ec05f1749652538d2678
---
# Reading list

User story 1 of epic 4: the service's answer where a record no longer stands. Not in this user story: what recs-db prints, which is what the service answers, as today; an agreement, which gives its refusals first already; and a move that cannot be made where every record superseded and retired still stands, which stays malformed.

Each opened with `recs-db show ID`:
- `BR-209 §2, §3, §5: A successor replaces only a standing record` and `BR-210: A proposal retires only a standing record`
- `UC-243 §2a, §2a1, §2a2, §var 2: Send a proposal` and `UC-199 §4a: Revise a proposal`
- `IO-190 §malformed, §proposal, §refused: The service's answer to a record change`
- `ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence`
- `BR-225 §9, §10: A proposal moves each standing record's edge to what it supersedes`

In the code, service/lib/recs_service/writer.ex, proposals.ex and proposals/moves.ex.

# Tasks

Carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. The fault of a move is held until the write rules have been asked, and a record that no longer stands comes before it; the number drawn for a proposal is taken out of the rows that refuse it. Its plan is epic-4-story-1-task-1.md.

The user story's reification checks are in epic-4-story-1-checks.md, left as they were written. Check 23, of a move of a withdrawn use case's edge, is met by an answer that names the move as malformed, at `change.moves[0].record`, as inference 528 says.
