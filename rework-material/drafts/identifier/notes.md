# Notes: Identifier in Record management and in Proposal context; Record name cites Identifier and Title

One proposal, `proposal.org`, source record `?ul-101`: 11 records, of which
one is new (`?ul-proposal-identifier`) and 10 are successors; 77 edges of 44
standing records move. Nothing is retired.

Direction: the record keeper's rulings, rework.org (2026-12-10):
- "Identifier and Record name": "(a), Identifier is "The label that tells
  one record from every other.", with no edge to Record name; Record name
  keeps its text and cites Identifier and Title with edges."
- "Identifier in two contexts": one term in each bounded context, as
  Accepted (UL-93, UL-94) and Abandoned (UL-98, UL-95) are; Identifier
  (Proposal context) "The label that tells one proposal from every other.";
  each sentence meaning a proposal's identifier takes the Proposal context
  term.

Opened before use (`./recs-db show`): UL-101, UL-109, UL-99, UL-102, UL-73,
UL-93, UL-94, UL-95, UL-98, UL-103, UL-118, UL-119, UL-122, UL-63, UL-123,
BC-7, BC-8, BR-67, and each standing record whose text says identifier
(section 3); the lineage of UL-101 and UL-109 (neither has a successor). No
proposal is open. No term of Proposal context is spelled Identifier.

## 1. The three terms

- `?ul-101: Identifier` (Record management), succeeds UL-101: "The label
  that tells one [[UL-99][record]] from every other." Uses UL-99. Its edge
  to UL-109 goes.
- `?ul-proposal-identifier: Identifier` (Proposal context, BC-7), new: "The
  label that tells one [[UL-73][proposal]] from every other." Uses UL-73
  Proposal.
- `?ul-109: Record name` (Record management), succeeds UL-109: "A
  [[UL-99][record's]] [[?ul-101][identifier]] and its [[UL-102][title]],
  together." UL-109's words; uses UL-99, `?ul-101` and UL-102.

## 2. BR-67, no chain of edges leads back

- `?ul-101` uses UL-99 Record, which uses nothing; UL-102 Title uses UL-99
  only. Every chain from `?ul-101` or `?ul-109` ends at Record.
- `?ul-proposal-identifier` uses UL-73 Proposal, which uses UL-103 Record
  change (uses UL-99) and UL-119 Record keeper (uses UL-118 System, which
  uses nothing). No chain reaches either Identifier, Record name or a
  record this proposal supersedes.
- UL-123 Citation uses UL-101 (moves to `?ul-101`), UL-63, UL-99 and UL-122
  Knowledge base (uses UL-118); UL-76 Handle uses UL-101. Nothing the three
  terms use reaches Citation, Handle or Record name.
- The eight swept successors keep their predecessors' edges, each
  repointed to a successor where it named a superseded record, and gain
  only edges to `?ul-proposal-identifier`, from which no chain leads back.

## 3. Each record that says identifier, read with the new definitions in place

`cited-by UL-101` gives 45 edges of 38 records; `search identifier` adds
BR-139, IO-100 and IO-125, none of which means a proposal's identifier.

Read right, of a record: each sentence where identifier names a record's
(ADR-152, ADR-162, ADR-168, ADR-169, ADR-176, ADR-180, BR-122, BR-129,
BR-131, BR-136, the data descriptions, IO-117, IO-126, IO-129, IO-130,
IO-132, SG-15, SG-17, SG-19, SG-21, UI-73, UI-74, UL-76, UL-123).

Mean a proposal's identifier, and swept: ADR-129, ADR-160, BR-132, IO-123,
IO-127, IO-128, IO-131 and UI-72 (section 4).

## 4. The swept sentences

Each successor changes only the citation below, and writes UL-101, UL-109
and each record this proposal supersedes by its handle.

| Record | Section | Old | New |
|---|---|---|---|
| ADR-129 | Context | "the proposal's identifier", no edge | "the proposal's [[?ul-proposal-identifier][identifier]]"; uses from Context; the record's identifier keeps `?ul-101` |
| ADR-129 | Consequences | "the [[UL-73][proposal's]] identifier", no edge | "[[?ul-proposal-identifier][identifier]]"; uses from Consequences; keeps `?ul-101` |
| ADR-160 | Context | "a proposal ... needs an identifier", no edge | "[[?ul-proposal-identifier][identifier]]"; uses from Context; keeps `?ul-101` |
| ADR-160 | Decision | "We will [[UL-101][identify]] each record ..., and each proposal by the prefix TRF" | "We will [[?ul-101][identify]] each record ..., and [[?ul-proposal-identifier][identify]] each proposal by the prefix TRF" (one word added); uses from Decision |
| ADR-160 | Consequences | "An [[UL-101][identifier]] is short to say and to type: UC-1, BR-12, TRF-13." | "An [[?ul-101][identifier]] or a proposal's [[?ul-proposal-identifier][identifier]] is short to say and to type: UC-1, BR-12, TRF-13." (words added); uses from Consequences |
| BR-132 | rule | "the proposal's [[UL-101][identifier]]" | "the proposal's [[?ul-proposal-identifier][identifier]]"; the record's next "the identifier the service drew for its handle" takes [[?ul-101][identifier]], so its edge stays cited |
| IO-123 | proposal member | "the proposal's identifier, which the service drew", no edge | "the proposal's [[?ul-proposal-identifier][identifier]]"; keeps `?ul-101` |
| IO-127 | opening | "its [[UL-101][identifier]] and title, and the identifier it drew for each handle" | "its [[?ul-proposal-identifier][identifier]] ..., and the [[?ul-101][identifier]] it drew for each handle" |
| IO-127 | proposal member | "the [[UL-101][identifier]] the service drew for the proposal" | "the [[?ul-proposal-identifier][identifier]] ..." |
| IO-128 | revises member | "the identifier of the open proposal", no edge | "the [[?ul-proposal-identifier][identifier]] of the open proposal"; keeps `?ul-101` |
| IO-131 | name member | "the proposal's name, its identifier and its title", no edge | "its [[?ul-proposal-identifier][identifier]]"; keeps `?ul-101` |
| UI-72 | opening | "in the order of their [[UL-101][identifiers]]" (proposals) | "[[?ul-proposal-identifier][identifiers]]"; no sentence of UI-72 means a record's identifier, so its edge to UL-101 is not carried to the successor |

UI-72's "the proposal's record name" stays, as ruled (rework.org: whether a
proposal has a record name, at a change of its own).

## 5. Moves

Every edge of a standing record to UL-101, UL-109 or a swept record moves to
its successor, at the section it stands at and to the same sections of the
successor. `check-moves.py`: needed 77, held 77, missing 0, extra 0.

## 6. Check

`./recs-db check form rework-material/drafts/identifier/proposal.org`:
"The change would be applied; nothing was written."

## 7. Questions

- Ruled (2026-12-10, "Identifier in two contexts"): does a proposal have an
  identifier? Yes, the Proposal context term; done in this draft.
- Open: in IO-123 (`"#+PROPOSAL: " identifier`), IO-128 (`"#+REVISES: "
  identifier`) and IO-127 (`"proposal": identifier`), the grammar rule
  identifier, which IO-130 gives as naming "a record the records store
  holds", also writes a proposal's identifier. Left as it stands.
- Open: ADR-160 §Decision and §Consequences take added words so the
  proposal's identifier can be cited (table above); the record keeper may
  prefer other words.
