---
reviewed: b00ef25d805c115d16cd14f5bfc3f8b2a192726a
---
The user story of epic 1 of epics.md. What a proposal's answer says changes, so the live service must be restarted after the merge, at the record keeper's direction, by no task and no subagent; until then it answers as before.

What there is, read at 046f668 and run on a scratch clone:
- move_pairing_errors of service/lib/recs_service/change.ex, line 299, tells whether an edge is moved twice by its sections in the order they are named. Two moves of one edge in two orders are both held, and the agreement answers that proposal.moves[1] is malformed, "the record holds the edge and the successor stands". It reads the moves of a proposal and of a revision alike.
- It is the one place to change. An edge's sections are compared in any order already where a move is matched with the edge a record holds, service/lib/recs_service/proposals/moves.ex lines 62 and 63, 217 and 218, and 260; and where a record's text is rewritten and read as of a version before, edge_moves.ex lines 136, 235 and 241. The write rules of service/priv/rules/ compare no edge's sections, and recs-db compares none: it sends them as they are written.
- Left out, from inferences 221 to 223: an edge that names one section twice, the migrations, and a refusal of recs-db's own.

1. The record keeper whose proposal moves one edge twice, its sections named in two orders, is told so when the proposal is made, and the record keeper who follows a citation comes to the record that carries the claim, for `BR-262 §8, §9: A file or object is read in any case or order only where this rule says`, `DD-62 §v7: Proposal` and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`.
