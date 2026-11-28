# Foreman's to-do list for the rework

The order of work. `rework.org` holds the record keeper's decisions alone.

## Now
- Retire `ADR-20261015-p3cx: Feature records are written in EARS` as early as
  possible, without waiting for the new placement tests (record keeper,
  2026-11-28).
- Dissolve the 14 standing feature records as early as possible (record
  keeper, 2026-11-28). The dissolution map is drafted in
  `rework-material/drafts/dissolve/map.md`, with 8 questions (Q1-Q8) for the
  record keeper. Q1 (all of a feature's successors in one change?) blocks
  dissolving use case by use case.
- Change 1 is revised for the projection decision: five records now, with
  `Answer a projection as a read of the service, and keep none as a file`.
- Show the record keeper changes 1, 2 and 3 for agreement. Nothing has been
  proposed yet.

## Held back
- `Every change to a record supersedes it` (in the change 2 drafts) abolishes
  clarification and retires three records. Take it as a change of its own,
  after changes 1–3.

## Open, for the record keeper to pick
- References inside a record's text, now that records have no file
  (`ADR-20261026-y9zt: A record refers to another record by an org link to its file`).
- What markup a record's text takes in the store.
- How a commit names the point of the records.
- Whether naming the point covers skill text in git.
- `rework.org` line on renaming `UL-20261015-jvrn: Term` "a clarification of
  its title" against "No clarify".
- "Point of the records" as a UL term.
- Service and recs-db: the UL projection in two tiers (bounded contexts, then one context's terms), once its feature is written. Open: how a UL term belongs to its bounded context in the graph.
- `docs/vision.org` lines 5-7, "read through a projection named after it".
- From the load: extension sub-steps as keys; CALLS against CITES; parts not
  loaded (triggers, guarantees, interests, examples).
- The Cypher read endpoint applying "Accepted, as of P"; citation edges
  checked against text; code as a second realization modality.

## Later
- Placement tests and forms, kind by kind, each a write rule.
- Reshape use case by use case.
- Skills and AGENTS.md, then evals.
- Lean compile, embeddings, binaries.
- Parked: `rework-material/parked/` (relate serve outlives a killed service).
