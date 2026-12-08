# Notes: A comment in code or a test is a citation and nothing else

## What is proposed

From rework.org, "Open items from the skills analysis, 2026-12-08" ("The comment rule (what a comment in code may be) is an ADR for the code reification") and "What the agent reads cites nothing, 2026-12-08" (the open item "Code: comments as citations may be the wrong vehicle too"). One proposal, `proposal.org`, source record `?adr-comment`, one new ADR, nothing superseded or retired.

- §Context: the skills and AGENTS.md are read whole, so a citation there costs context (cites `ADR-121 §Context: The skills and AGENTS.md keep their citations in a reification map`); code is compiled or run and its comments are read only by whoever works on it, where a citation sends the agent to the record. A restating comment drifts; some operations have a reason nothing shows; the knowledge base is cited by heading (cites `ADR-98 §Context: Write the knowledge base in org`); a claim can rest on a business rule while a UI record words its refusal; a check message is read when the check fails; the code already holds prose comments.
- §Decision: the rule as AGENTS.md gives it ("How to work on the reification"), in one "We will".
- §Consequences: comments are where the code's citations are held, a reification map not ruled out (cites `ADR-121 §Decision`); no drifting prose; a mechanism is said only through a knowledge-base heading; code resting on nothing carries no comment; a comment cites a superseded or retired record until the reification is brought in line; prose comments are replaced or removed as they are come across.

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/comment-rule/proposal.org`:
```
The change would be applied; nothing was written.
```

## Words

No new term. Terms used, each cited: `UL-1: Record`, `UL-58: Superseded`, `UL-59: Retired`, `UL-63: Section`, `UL-66: Record name`, `UL-74: Agent`, `UL-80: Citation`, `UL-81: Reification`, `UL-84: Reification map` (Record management; Record reification). "Comment", "test", "check message", "knowledge base" and "business rule" have no term; they are plain words, as `ADR-98: Write the knowledge base in org` already says "knowledge base" and many records say "business rule" (a category's name, not a term).

## Is a knowledge-base heading pointer within what a standing record allows?

Yes. `UL-80: Citation` (Record management) defines a citation as a reference to a record "...; or to a heading of the knowledge base". `ADR-98 §Context: Write the knowledge base in org` says the knowledge base "is cited by that heading". `BR-66: A record has edges only to its own category and the categories its category points to` lets an ADR cite ADRs and use terms only, which the edges here keep to.

## Left out of the original wording (rework-material/agents-md-moved.md)

- "dispatch a subagent to find whether a record can be pointed to": a procedure for the skills, not the decision.
- "the citations lead it" where a comment points at several: moot once a comment is only citations.
- The list of prose a comment may not carry (mechanism, constraint, order dependency, idiom, warning, rejected alternative) is in §Consequences only in brief.
- rework.org "Forward migration" (code cites each successor of a dissolved feature's section) is migration-only and stays out.

## Questions for the record keeper

1. Scope: does the decision bind this repository's own code (service/, recs_db/) only, every project that adopts the recs files through the code reification skills (`ADR-119: The code reification skills are a prototype adapted from superpowers`), or both? The draft says "code" without saying.
2. The last consequence says prose comments already in the code are replaced or removed as they are come across. Is that the intent, or should the reification be brought in line all at once?
