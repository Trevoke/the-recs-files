# Notes: The skills and AGENTS.md keep their citations in a reification map

## What is proposed

From rework.org, "What the agent reads cites nothing, 2026-12-08" (record keeper: (c), a decision of its own; the word "reification map", (b)). One proposal, `proposal.org`, source record `?adr-map`, three records:

1. `?ul-map Reification map`, UL, belongs to `BC-4: Record reification`, uses `UL-1: Record`, `UL-63: Section`, `UL-81: Reification`. New.
2. `?adr-map The skills and AGENTS.md keep their citations in a reification map`, ADR. New.
   - §Context: the reason, citing `ADR-99 §Context: Ship the system as skills` for the context window rather than restating it.
   - §Decision: the skills and AGENTS.md (the one recs-kickstart carries, this repository's, an adopting project's own facts in it) cite no record; the citations of what they reify are kept in a reification map apart from them.
   - §Consequences: the agent reads only what it acts on; a reader checking them reads the map; the skill flow of `ADR-120 §Decision: Keep the order of the skills in a skill flow beside them` already cites use case steps beside the skills. The map's form and file are not decided; code and the comment rule are not reached.
3. `?adr-90`, successor of `ADR-90: The system lives apart from any project that uses it`, title kept. §Context and §Decision are ADR-90's word for word (the reason paragraph of the earlier draft is dropped; it is in `?adr-map`). §Consequences keeps "every example in them is invented" and replaces "The skills cite no project's records, this repository's included" with a citation of `?adr-map §Decision`.

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/adr-90-reason/proposal.org`:
```
The change would be applied; nothing was written.
```

Spelling rule: the same file with the term retitled "Reification" is refused with `no_two_terms_of_one_bounded_context_are_spelled_alike ... spelled_alike: UL-81`, so check form applies the rule, and "Reification map" clears it. `./recs-db search map` finds no record with that word except `DD-43`, which does not use it as a term.

## Edges moved

`UC-115 §7: Start a project's records from its reification` cites `ADR-90 §Decision`. §Decision is unchanged, so on acceptance the edge moves in place to the successor (`ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place`).

## Questions for the record keeper

1. `UC-114 §4: Reify a change to the system` has the agent find "each place in the reification that cites a record the change superseded or retired". Under `?adr-map` no place in the skills or AGENTS.md cites a record, and the reification map is kept apart from them, so step 4 finds nothing in skill text unless it also reads the map. Should step 4 be changed, in this proposal or a later one?
2. In `?adr-90 §Consequences`, "they cite no record" refers to the skills, as ADR-90 did; AGENTS.md is covered only in `?adr-map`. Is that enough?
