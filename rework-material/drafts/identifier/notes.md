# Notes: Identifier is the label that tells one record from every other; Record name cites Identifier and Title

One proposal, `proposal.org`, source record `?ul-101`: 2 successors,
`?ul-101` (Identifier) and `?ul-109` (Record name), both of Record
management (BC-8). 64 edges of 44 standing records move. Nothing is retired.

Direction: the record keeper's ruling, rework.org (2026-12-10), "Identifier
and Record name": "(a), Identifier is "The label that tells one record from
every other.", with no edge to Record name; Record name keeps its text and
cites Identifier and Title with edges."

Opened before use (`./recs-db show`): UL-101, UL-109, UL-99, UL-102, UL-118,
UL-122, UL-63, UL-123, BR-67, and each standing record that cites UL-101
(section 3); the lineage of UL-101 and UL-109 (neither has a successor). No
proposal is open.

## 1. The two successors

- `?ul-101: Identifier` (Record management): "The label that tells one
  [[UL-99][record]] from every other." Uses UL-99 (Record). Its edge to
  UL-109 (Record name) goes.
- `?ul-109: Record name` (Record management): "A [[UL-99][record's]]
  [[?ul-101][identifier]] and its [[UL-102][title]], together." The words
  are UL-109's; it now cites Identifier, by handle, and UL-102 Title. Uses
  UL-99, `?ul-101` and UL-102.

## 2. BR-67, no chain of edges leads back

`?ul-101` uses UL-99 Record, which uses nothing. UL-102 Title uses UL-99
only. So every chain from `?ul-101` ends at Record, and every chain from
`?ul-109` runs through Record, `?ul-101` and Title to Record: none reaches
Identifier or Record name again. The loop UL-101 -> UL-109 -> ... -> UL-101
that the ruling closed goes with UL-101's edge to UL-109.

Terms that use either: UL-123 Citation uses UL-101 (moves to `?ul-101`),
UL-63 Section, UL-99 and UL-122 Knowledge base (which uses UL-118 System,
which uses nothing); UL-76 Handle uses UL-101. Nothing Identifier, Title or
Record uses reaches Citation, Handle or Record name, so no term that uses
them closes a loop.

## 3. Each record that cites Identifier, read with the new definition in place

`cited-by UL-101` gives 45 edges of 38 records: ADR-129, ADR-152, ADR-160,
ADR-162, ADR-168, ADR-169, ADR-176, ADR-180, BR-122, BR-129, BR-131,
BR-132, BR-136, DD-54, DD-55, DD-56, DD-57, DD-58, DD-59, DD-61, IO-117,
IO-123, IO-126, IO-127, IO-128, IO-129, IO-130, IO-131, IO-132, SG-15,
SG-17, SG-19, SG-21, UI-72, UI-73, UI-74, UL-76, UL-123.

Read right, of a record: each of them where "identifier" names a record's,
among them ADR-152 ("the identifier of the record it names"), ADR-160
§Context, ADR-162, ADR-168 (the old dated identifiers), ADR-169, ADR-176,
ADR-180, BR-122, BR-129, BR-131, BR-136, the data descriptions (DD-57's
docstring, "what tells one record from every other", agrees), the I/O
records where they name a record, SG-15 ("after the identifier", which
Record name still places in the record name), SG-17, SG-19, SG-21, UI-73,
UI-74, UL-76 and UL-123.

Reads wrongly in place (a question, changed by nothing here): a proposal's
identifier. A proposal is not a record by UL-99, so "the label that tells
one record from every other" does not say what TRF-7 is:

- ADR-129 §Context, §Consequences: "the proposal's identifier" (the second
  word carries no edge).
- ADR-160 §Decision: "We will [[UL-101][identify]] ... each proposal by the
  prefix TRF"; §Consequences: "An [[UL-101][identifier]] is short to say and
  to type: UC-1, BR-12, TRF-13."
- BR-132: "the proposal's [[UL-101][identifier]]".
- IO-127: "its [[UL-101][identifier]]" (the proposal's), and "the
  [[UL-101][identifier]] the service drew for the proposal".
- IO-123 (proposal: "the proposal's identifier"), IO-128 (revises: "the
  identifier of the open proposal"), IO-131 (name: "the proposal's name,
  its identifier and its title").
- UI-72: open proposals "in the order of their [[UL-101][identifiers]]",
  and "the proposal's [[UL-109][record name]]".

The old definition ("The part of a record name that tells one record from
every other") read as wrongly in each; the fault predates this change.

## 4. Moves

Every edge of a standing record to UL-101 or UL-109 moves to its successor,
at the section it stands at; all are USES edges and none names a section of
the term. UL-101's edge to UL-109 is not moved: UL-101 is superseded here.

`check-moves.py`: needed 64, held 64, missing 0, extra 0.

## 5. Check

`./recs-db check form rework-material/drafts/identifier/proposal.org`:
"The change would be applied; nothing was written."

## 6. Faults found, listed, not fixed

- A proposal's identifier and record name (section 3): a proposal is not a
  record, yet sentences of ADR-129, ADR-160, BR-132, IO-123,
  IO-127, IO-128, IO-131 and UI-72 give it an identifier, and UI-72 a
  record name.
