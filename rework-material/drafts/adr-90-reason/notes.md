# Notes: a successor of `ADR-90: The system lives apart from any project that uses it`

## What is proposed

`proposal.org`, source record `?adr-90`, kind ADR, supersedes `ADR-90: The system lives apart from any project that uses it`, title kept.

From rework.org, "What the agent reads cites nothing, 2026-12-08": AGENTS.md cites no record, this repository's included, and neither do the skills; the reason goes in the ADR.

- §Context: ADR-90's paragraph kept; a second paragraph gives the reason, citing `ADR-99 §Context: Ship the system as skills` ("holds only what fits its context window") rather than restating it.
- §Decision: kept word for word.
- §Consequences: "The skills cite no project's records" becomes "The skills and AGENTS.md, the one recs-kickstart carries and this repository's, cite no project's records"; one sentence added pointing to the skill flow of `ADR-120 §Decision: Keep the order of the skills in a skill flow beside them`, which already keeps edges citing use case steps beside the skills. It names no mapping and decides nothing on the open mapping item.

Edges: `CITES ADR-99 §Context from Context`, `ADR-120 §Decision from Consequences`; `USES` UL-1, UL-74, UL-80 from Context; UL-1, UL-80, UL-81 from Consequences.

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/adr-90-reason/proposal.org`:
```
The change would be applied; nothing was written.
```

## Edges moved

`./recs-db cited-by ADR-90`: `UC-115 §7: Start a project's records from its reification` cites `ADR-90 §Decision`. §Decision is unchanged, so the edge moves in place to the successor's §Decision on acceptance (`ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place`); no other record changes.

## Questions for the record keeper

1. The extension to AGENTS.md is placed in §Consequences, as ADR-90 placed the skills' rule, so the Decision and title are kept. But that this repository's AGENTS.md cites nothing follows from the reason in §Context, not from living apart. Raise it into §Decision (and retitle), or keep it as a consequence?
2. An adopting project's AGENTS.md holds the shipped text and the project's own facts (rework.org, "Two AGENTS.md", 2026-11-27). The draft says only the shipped one and this repository's cite nothing. Does the agent drafting an adopting project's AGENTS.md (`UC-115 §7`) also write its own facts without citations?
3. rework.org's 2026-11-27 "Two AGENTS.md" line says of this repository's AGENTS.md "the records are here for it to cite"; the 2026-12-08 ruling says it cites none. The draft follows 2026-12-08; that line is the record keeper's to amend.
4. The ADR-120 sentence in §Consequences is optional; drop it if it reads as deciding the mapping.
