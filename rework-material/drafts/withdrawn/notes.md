# Notes: Withdrawn, defined by a phrase that reads in place of it; Standing record no longer uses Withdrawn

One proposal, `proposal.org`, source record `?ul-51`: 2 successors,
`?ul-51` (Withdrawn) and `?ul-52` (Standing record), both of Record
management (BC-8). 95 edges of 48 standing records move. Nothing is retired.

Direction: the record keeper's ruling, rework.org (2026-12-10), "Withdrawn":
"(a), Withdrawn is "Once accepted, and no longer holding."; Standing record
is "An accepted record that still holds.", and no longer uses Withdrawn."

Opened before use (`./recs-db show`): UL-51, UL-52, UL-93, UL-96, UL-97,
UL-99, UL-118, UL-119, BR-67, BR-118, BR-119, ADR-123, SG-13, UI-71; the
lineage of UL-51 and UL-52 (each supersedes one record, neither has a
successor). No proposal is open.

## 1. The two successors

- `?ul-51: Withdrawn` (Record management): "Once [[UL-93][accepted]], and no
  longer holding." Uses UL-93 (Accepted). Its edge to UL-99 (Record) goes:
  the text no longer says record.
- `?ul-52: Standing record` (Record management): "An [[UL-93][accepted]]
  [[UL-99][record]] that still holds." Uses UL-93 and UL-99. Its edge to
  UL-51 goes.

## 2. BR-67, no chain of edges leads back

The chains from the successors, read with `show` over every uses and cites
edge: UL-93 Accepted uses UL-119 Record keeper, which uses UL-118 System,
which uses nothing; UL-99 Record uses nothing. No chain from `?ul-51` or
`?ul-52` reaches Withdrawn, Standing record, UL-96 Superseded or UL-97
Retired, so UL-96 and UL-97, which use Withdrawn, close no loop through it.

## 3. Each record whose text says withdrawn, read with the new definition in place

`search withdrawn` and `cited-by UL-51` give: ADR-123, BR-118, BR-119,
UL-96, UL-97, UL-52 (superseded here), SG-13 and UI-71.

- UL-96 Superseded: "Once accepted, and no longer holding, and replaced by
  one or more other records." Reads right.
- UL-97 Retired: "Once accepted, and no longer holding, and replaced by
  nothing." Reads right.
- ADR-123 §Consequences: "A plan may cite a record once accepted, and no
  longer holding, or use a word since renamed". Reads right. Its next
  sentence, "its reader follows the withdrawn record's status to its
  successor", reads as before; a retired record has no successor (a fault
  that predates this change, listed, not fixed).
- BR-118 rule: "No sentence in a record once accepted and no longer
  holding, or in an abandoned record, or in a plan, is invalidated by a
  record change." Reads right; example 2, "the withdrawn architectural
  decision", reads right.
- BR-119 rule: "the edges of a record once accepted and no longer holding
  ... are never moved." Reads right; example 6, "the withdrawn use case",
  reads right.
- SG-13 Candidate mark and UI-71 The reply that shows a proposal: "withdrawn"
  is a word of the library examples ("A withdrawn book"), not the term; no
  edge, nothing to read in place.

## 4. Moves

Every edge of a standing record to UL-51 or UL-52 moves to its successor, at
the same section: 6 edges to UL-51 less UL-52's own (UL-52 is superseded in
this proposal) and 90 to UL-52, 95 in all, from 48 records.
`rework-material/drafts/form-io/check-moves.py`: needed 95, held 95,
missing 0, extra 0.

## 5. Check

`./recs-db check form rework-material/drafts/withdrawn/proposal.org`: "The
change would be applied; nothing was written."
