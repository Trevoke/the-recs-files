# Notes: Title in Proposal context; each standing record that means a proposal's title cites it

One proposal, `proposal.org`, source record `?ul-proposal-title`: 15 records,
of which one is new (`?ul-proposal-title`) and 14 are successors; 33 edges of
16 standing records move. Nothing is retired.

Direction: rework.org (2026-12-10):
- "A proposal's title has no term": UL-102 Title is a record's, yet IO-133
  to IO-136 and BR-129 edge a proposal's title to it; a Title in Proposal
  context, as Identifier was split, in a proposal of its own.
- "Identifier in two contexts": one term in each bounded context, as
  Accepted and Abandoned are (done in TRF-171: UL-126, UL-127).

Opened before use (`./recs-db show` or the service's read routes): UL-102,
UL-73, UL-99, UL-103, UL-119, UL-127, UL-130, BC-7, BC-8, IO-126, IO-137,
BR-67, and each standing record whose text says title (section 3). No
proposal is open. No term of Proposal context is spelled Title.

## 1. The term

`?ul-proposal-title: Title` (Proposal context, BC-7), new, written to the
form of IO-137:

    The words that state what a [[UL-73][proposal]] is about.

UL-102's words with proposal for record, as UL-127 mirrors UL-126. Uses
UL-73.

Alternative (candidate): "The words that state what a [[UL-73][proposal]]
[[UL-130][proposes]]." It adds an edge to UL-130 Proposed (Record
management, uses UL-119), and reads in place of the term: "the proposal's
title" reads "the words that state what the proposal proposes".

## 2. BR-67, no chain of edges leads back

- `?ul-proposal-title` uses UL-73 Proposal, which uses UL-103 Record change
  (uses UL-99, which uses nothing) and UL-119 Record keeper (uses UL-118
  System, which uses nothing). No chain reaches the new term or a record
  this proposal supersedes. The alternative adds UL-130, which uses UL-119:
  no chain back either.
- The 14 successors keep their predecessors' edges, each repointed to a
  handle where it named a record this proposal supersedes, and gain only
  edges to `?ul-proposal-title` (and IO-133's kept edge to UL-102, which uses
  UL-99 only).

## 3. Each standing record that says title

All 182 standing records were read through the service; 40 say title.

Mean a record's title, not swept: ADR-152, ADR-162, ADR-176, BR-102,
BR-117, BR-130, DD-60, IO-100, IO-102, IO-104, IO-105, IO-117, IO-126,
IO-132, IO-137, SG-13, SG-15, SG-17, SG-20, SG-22, UI-64, UI-71, UL-99,
UL-102, UL-128.

Mean a proposal's title, swept (section 4): ADR-166, ADR-168, BR-78, BR-129,
DD-59, IO-129, IO-133, IO-134, IO-135, IO-136, SG-25, UI-76, UI-77, UI-78.

Mean both, left as they stand (section 6): ADR-185 §Consequences.

No use case says title; UC-124 does not.

## 4. The swept sentences

Each successor changes only the citation below, and writes each record this
proposal supersedes by its handle. A record that says a proposal's title as a
plain word took the citation and edge where its other terms are cited in
double brackets at their first mention in the section, as they are in every
one swept here (ADR-166, ADR-168, BR-78, SG-25, UI-76, UI-77, UI-78).

| Record | Section | Old | New |
|---|---|---|---|
| ADR-166 | Consequences | "a proposal's title", no edge | "a proposal's [[?ul-proposal-title][title]]"; uses from Consequences |
| ADR-168 | Consequences | "titles of the past proposals", no edge | "[[?ul-proposal-title][titles]] of the past proposals"; uses from Consequences |
| BR-78 | rule | "Every [[UL-73][proposal]] has a title", no edge | "has a [[?ul-proposal-title][title]]"; uses |
| BR-129 | 2 | "the proposal's [[UL-102][title]]" | "[[?ul-proposal-title][title]]"; no sentence of BR-129 means a record's title, so its edge to UL-102 is not carried |
| DD-59 | the terms line | "[[UL-102][title]]" | "[[?ul-proposal-title][title]]"; every title in DD-59 is the proposal's; edge to UL-102 not carried |
| IO-129 | opening | "one JSON object of its [[UL-102][title]]" | "[[?ul-proposal-title][title]]"; the rule item "[[UL-102][title]]: the proposal's title, and in a record, the record's title" means both and keeps UL-102 |
| IO-133 | opening | "the [[UL-73][proposal's]] [[UL-102][title]]" | "[[?ul-proposal-title][title]]" |
| IO-133 | rule item title | "[[UL-102][title]]: the [[UL-73][proposal's]] title." | "[[?ul-proposal-title][title]]: ..." |
| IO-133 | rule item retirement | "its identifier, its title, and the reason", no edge | "its [[UL-102][title]]", so the edge to UL-102 stays cited where the record means a retired record's title, as TRF-171 did for BR-132 |
| IO-134 | opening | "its [[UL-127][identifier]] and [[UL-102][title]]" | "[[?ul-proposal-title][title]]" |
| IO-134 | rule item title | "[[UL-102][title]]: the proposal's title, as it was sent." | "[[?ul-proposal-title][title]]: ..."; edge to UL-102 not carried |
| IO-135 | rule item title | "[[UL-102][title]]: the proposal's new title." | "[[?ul-proposal-title][title]]: ..."; edge to UL-102 not carried |
| IO-136 | rule item name | "its [[UL-127][identifier]] and its [[UL-102][title]]." | "[[?ul-proposal-title][title]]"; edge to UL-102 not carried |
| SG-25 | text | "by its [[UL-127][identifier]] and its title, together", no edge | "its [[?ul-proposal-title][title]]"; uses |
| UI-76 | opening | "by its [[UL-127][identifier]] and title", no edge | "[[?ul-proposal-title][title]]"; uses |
| UI-77 | opening | "by its [[UL-127][identifier]] and title", no edge | "[[?ul-proposal-title][title]]"; uses |
| UI-78 | opening | "the proposal's [[UL-127][identifier]] and title", no edge | "[[?ul-proposal-title][title]]"; uses |

Later mentions of a proposal's title in each record stay plain words, as
the record's other terms do after their first mention.

## 5. Moves

Every edge of a standing record to a record this proposal supersedes moves to
its successor, at the section it stands at and to the same sections of the
successor; edges among records of this proposal are written by handle.
`check-moves.py`: needed 33, held 33, missing 0, extra 0.

## 6. Check

`./recs-db check form rework-material/drafts/proposal-title/proposal.org`:
"The change would be applied; nothing was written."

## 7. Questions

- Open: the term's wording, "is about" (in the file) or "proposes"
  (section 1).
- Open: ADR-185 §Consequences, "What need pass through the agent is
  identifiers, [[UL-102][titles]], versions and refusals", means records'
  titles and proposals' titles both (IO-134 gives the proposal's title back
  through the agent). Left citing UL-102 alone, as TRF-171 left its
  "identifiers" plain; citing both would take added words.
- Open: IO-133's retirement item takes [[UL-102][title]], a citation added
  only to keep its edge to UL-102 cited; the record keeper may prefer the
  edge to go, as BR-129's, DD-59's and IO-134 to IO-136's do.
- Open: IO-129's rule item "title" cites UL-102 and describes both a
  proposal's title and a record's; left as it stands, its opening citing the
  new term.

## 8. Other faults, listed, not fixed

- The grammar rule title in IO-133 (keywords, retirement, move) and IO-135
  (keywords, removal) writes both a proposal's title and a record's, where
  IO-126 gives title as a record's heading line; as the identifier item
  logged for IO-130.
- ADR-168 holds a USES edge to UL-105 from no section, where every other
  edge of it is held from a section.
- SG-13 marks "a title ... not yet agreed" by the candidate mark; its sample
  is a record's title, and whether a proposal's title not yet agreed takes
  the mark no record says.
