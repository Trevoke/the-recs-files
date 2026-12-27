---
reviewed: d9182628ba53232a38d9b819074dcafe4af1a0e0
---
# Reading list

User story 1 of epic 3. Not in this user story: the citations of the records TRF-264 superseded, which move on that change's own branch; and recs-db, which gives any refusal as it comes, as inference 648 says.

Each opened with `recs-db show ID`:
- `BR-279: A proposed record's text cites the sections its edges mean`, `BR-224: A proposed record's text cites only records it has an edge to` and `BR-244: A proposed record's text cites a record with no words of its own`
- `IO-164: An edge in a record's text`, `IO-107: A block in a record's text` and `IO-157: A handle or an identifier in a file`
- `IO-197 §refused: The service's answer to a record change` and `UI-156: The reply recs-db gives when the service refuses a record change`
- `ADR-195 §Consequences: Move an edge to a superseded record's successor, in place` and `BR-277: A proposal moves each standing record's edge to what it supersedes`
- `UC-278: Send a proposal`, `UI-155: The reply that says why a write rule refused a record change` and `IO-170: A reification map`

In the code, edge_moves.ex, `brackets` and `rewrite`, and rules.ex of service/lib/recs_service/, and the write rules of BR-224 and BR-244 in service/priv/rules/.

# Tasks

Each carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. The service refuses a proposal and a revision under the rule. Its plan is epic-3-story-1-task-1.md.
2. The text of recs-writing-records says by which edge a citation goes; the map follows; three trials. Its plan is epic-3-story-1-task-2.md. It rests on task 1, whose service the trials run.

The user story's reification checks are in epic-3-story-1-checks.md, left as they were written.
