---
reviewed: 4c9c4a18b93f143ea50e209efc22f2b115923a80
---
The user stories of epic 3 of epics.md.

1. The record keeper who starts the service for the first time on a machine knows before it that it downloads Lean, how large it is and about how long it takes, and what to do where Lean cannot be fetched; the agent waits while it is fetched. For `ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start`, `UC-274 §2g, §2g1, §2g1a: Start the records service`, `UI-153: The reply the service gives when it fetches what its binary does not carry` and `UI-154 §14, §15: The reply the service gives when a start fails`. Its task is in epic-3-story-1.md.
2. The record keeper is shown a move for each edge that needs one and no other, and no successor for a record whose edges only move; an edge that two sections of a record hold is written so that recs-db reads it. For `UC-273 §8: Find what a proposal changes`, `BR-276: An updated edge names the successor sections its record rests on`, `BR-277 §11: A proposal moves each standing record's edge to what it supersedes`, `ADR-195 §Decision, §Consequences: Move an edge to a superseded record's successor, in place`, `IO-126: A record in a file` and `IO-164: An edge in a record's text`. Its task is in epic-3-story-2.md.
3. The record keeper is shown each data description of a proposal that does not compile, and it is drafted again. For `BR-275: A proposal's data descriptions compile, with those that rest on them` and `UC-272 §2b, §2b1: Draft a record in its category's form`. Its task is in epic-3-story-3.md.
