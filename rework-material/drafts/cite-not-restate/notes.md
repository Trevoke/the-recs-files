# Notes: A record cites another record rather than restate it

## What is proposed

From rework.org, "Open items from the skills analysis, 2026-12-08", the ruling
that begins "Ruled (record keeper, 2026-12-08): a record cites another record
rather than restate it", and the successors
`rework-material/form-research/gap.md` lists as "now". One proposal,
`proposal.org`, source record `?cite-not-restate`: one new architectural
decision, one new business rule, eleven successors, and 59 moves (166 edges). Nothing is retired.

Every record below was opened with `./recs-db show` before it was changed.
Each successor keeps its predecessor's title and text verbatim except where
said, and every edge its new text still uses. Where a successor names another
record of this proposal (`UI-34`, `UL-58`, `UL-59`), it names it by its handle.

## The new architectural decision

`?adr-one-place: Make each change to the system in one record, and find what it affects through the graph`,
in the form of `IO-75: An architectural decision's text holds its context, decision and consequences, in that order`,
at the record keeper's ruling on the first draft.
- §Context: a truth restated in several records is found and changed in each,
  by a search through every record, which negates the purpose of the graph;
  cites `ADR-94 §Context: Store the graph of the records in a Relate database`.
- §Decision: each truth is stated in one record, a change to it is made in that
  record, and what the change affects is found by following edges.
- §Consequences: a record cites another record rather than restate it; a change
  to a truth is made once.
- Terms used, all standing: `UL-1: Record`, `UL-72: Record change`,
  `UL-78: Edge`, `UL-80: Citation` (Record management).
- §Consequences says what the business rule holds but has no edge to it:
  `BR-66: A record has edges only to its own category and the categories its category points to`
  gives an architectural decision edges only to terms and its own category.
  The edge runs the other way: the rule cites the decision.

## The new business rule

`?cite-not-restate: A record cites another record rather than restate it`, in
the form of `IO-74: A business rule's text opens with its rule and numbers its examples`.

- Rule: a record's text does not restate what another record says, and cites
  that record where it rests on it. It gives two reasons, each a citation:
  - `ADR-99 §Context: Ship the system as skills`: the agent "holds only what
    fits its context window".
  - `?adr-one-place §Decision: Make each change to the system in one record, and find what it affects through the graph`:
    a change is made in one record, and what it affects is found by following
    edges. (The first draft cited `ADR-94 §Context` here.)
- Three examples: a screen that cites its style guide record; a screen that
  restates it; a term that restates a decision it cannot cite, whose sentence
  comes out, as `BR-66: A record has edges only to its own category and the categories its category points to`
  gives (the one edge from a section, `BR-66 from 3`).
- Terms used, all standing: `UL-1: Record`, `UL-80: Citation`, `UL-74: Agent`,
  `UL-78: Edge` (Record management). "Restate" is the ruling's own
  plain word; no term is coined.

## The successors

UI records: each cites `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
in place of the example `EX-1 §2: A loan is renewed at most twice`, as
`UI-38: The reply that brings the record keeper a question` already writes it.
- `UI-31: The reply that tells the record keeper a record no longer stands`: that one sentence; edge to `SG-2` added.
- `UI-32: The reply that tells the record keeper the proposal is already accepted or abandoned`: the same. gap.md is right: it restates, in the same sentence as the others.
- `UI-34: The reply that tells the record keeper why a write rule refused a change`: the same. Its handle form (`?renew §3: Renew a loan`) is a variation of `SG-2`, not a restatement; it stays (gap.md leaves it to a ruling).
- `UI-33: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`: also "quotes the sentence exactly in a code block" becomes "quotes the sentence as `SG-3` gives"; edges to `SG-2` and `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant` added.
- `UI-37: The reply that shows a proposal`: also an invalidated sentence and the wording that replaces it are "each quoted as `SG-3` gives"; edges to `SG-2` and `SG-3` added. A retirement's reason stays "quoted exactly in a code block", as the record keeper ruled: a retirement's reason is the proposal's words, not a record's.
- `UI-38`: takes out what restates `UC-104: Answer a question the agent raises`: the opening "narrows its context layer by layer ... answer it directly" (§6), "Where the question is about the vision ..." (§1a), "Where the question is about what a term means ..." (§3a). The paragraph on a question about no situation stays verbatim, as the record keeper ruled. No edge changes: its text still uses every term it used. The use case's steps cite the UI record, through the moves.

Terms, each a definition by genus and difference with the behaviour taken out:
- `UL-58: Superseded` (Record management): drops "Its text stands as written", which `ADR-113 §Decision: Every change to what an accepted record says supersedes it` holds.
- `UL-59: Retired` (Record management): the same.
- `UL-67: Abandoned` (Record management): drops "Its text stands as written and its identifier stays taken"; `ADR-108 §Decision, §Consequences: Number each category of record, and proposals, from a sequence of its own that the service draws` holds the identifier. Its edge to `UL-62: Identifier` goes with the sentence.

Business rules:
- `BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls`: its rule adds "as `ADR-114 §Decision` gives"; edge to `ADR-114 §Decision: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` added. Its examples cite `UI-34`'s successor.
- `BR-81: A proposed record's text cites in double brackets only records it has an edge to`: the same.

## The moves

`BR-79: A proposal moves each edge of a standing record to a record it supersedes`
asks a move for each edge of a standing record outside the proposal to one of
the eleven. The file holds 59 "* Move" headings, 166 edges, built from
`./recs-db --json cited-by` of each of the eleven: uses edges to the three
terms (most of them), cites edges to the UI records (`UI-34` alone from 23
business rule examples), and the cites by `UC-101: Send a proposal` §2b1 of
`BR-60` and `BR-81`. `check form` does not check that the moves are complete:
a copy with the `UC-104` move taken out also passed. The moves are complete
because they were generated from `cited-by`, not because the check says so.

## For the record keeper to decide

1. No record holds that an abandoned record's text stands as written.
   `ADR-113 §Decision` covers accepted records only, and an abandoned record
   was never accepted. Taking the sentence out of `UL-67` leaves it nowhere.

## Ruled (record keeper, on the first draft)

- The reason for the graph becomes the new architectural decision, and the
  rule cites it in place of `ADR-94 §Context`.
- `UI-38`'s paragraph on a question about no situation stays.
- `UI-37`'s retirement reason stays "quoted exactly in a code block".

## check form

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/cite-not-restate/proposal.org`:
```
The change would be applied; nothing was written.
```
