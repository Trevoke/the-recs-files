# Notes: A record name in a reply recs-db gives is written as one style guide record gives

One proposal, `proposal.org`, source record `?sg-name`: one new style guide
record, three UI successors, and 2 moved edges of 2 records. Nothing is
retired. No term is new. The rulings are rework.org, "Form questions, rulings
2026-12-09", UI (2) ("The plain-text record name is a style guide record: a
variation of SG-2, in the context of a reply"), Style guide (13) ("where it
applies" is required, in the first sentence) and (15) (base rules and elements
are one form); "No override" (2026-11-27: "A variation is a record of its own
that points to the record it varies from"). Background:
`rework-material/gap-answers-best-guess.md`, UI "### 2. Is the plain-text
record name a style guide record of its own?".

Opened with `./recs-db show` before use: UI-54, UI-55, UI-56, UI-50, SG-2,
SG-4, SG-5, SG-6, SG-7, SG-8, BR-66, BR-80, BR-89, BR-90, BR-92, BR-99,
UC-97, ADR-134, IO-89, IO-91, IO-98, UL-66, UL-101, UL-106; the titles of
every standing term, I/O record, bounded context and style guide record
(`./recs-db projection`); `./recs-db cited-by` UI-54, UI-55, UI-56; `./recs-db
lineage` of each. `./recs-db check form proposal.org`: "The change would be
applied; nothing was written."

## Which records restate the sentence

`./recs-db search plain text` and a grep of the text of every standing record
for "plain text": the sentence "Each record name in it is written in plain
text, as … is." stands in UI-54, UI-55 and UI-56, and nowhere else. ADR-94,
ADR-98 and ADR-114 say "plain text" of org files and of a record name wrapped
in a file; neither is a reply's words.

## The new record

`?sg-name A record name in a reply recs-db gives` (candidate title).

- `BR-66: A record has edges only to its own category and the categories its category points to`
  lets a style guide record cite a style guide record (its own category), and
  a UI record cite a style guide record; `?sg-name` cites `SG-2`, the three
  successors cite `?sg-name`.
- It is a variation of `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`:
  a record of its own whose CITES edge points to the record it varies from
  ("No override"). It says only where it departs from SG-2: no backticks, and
  no bounded context after a term's record name. What SG-2 says otherwise
  (the record name as the record carries it, on one line) holds through the
  edge, not restated (`BR-89: A record cites another record rather than restate it`).
- Its first sentence says where it applies, "In a reply recs-db gives", and
  states the decision (ruling 13; `BR-90: A record's title is short and tells a reader of its category why and when to open it`).
- Its form is that of SG-6, SG-7 and SG-8: one sentence, then
  "Recommended:" and "Not recommended:", the latter annotated inline as SG-2
  and SG-8 do (ruling 15). No slot line (ruling 14 sets none).

### The bounded context, a second departure

SG-2 gives "a term with its bounded context after its citation, in
parentheses". UI-56's example, "the projection of three standing terms", lists
`EX-2: Loan`, `EX-13: Renewal`, `EX-40: Quote` with none, and UI-56's
sentence points at `EX-2: Loan` as the plain-text record name; recs-db's
`projection UL` prints none either. A variation that said only "no backticks"
would, through SG-2, give `EX-2: Loan (Lending)` in that reply. So `?sg-name`
says both departures. See question 2.

## The successors: changed text, old and new

Only the one sentence changes in each, plus the form of two cited edges in
UI-56 (below). Titles, the rest of the text and the examples are kept as they
are.

`?ui-54` succeeds `UI-54: The reply that lists the open proposals, each by its source record`.
- Old: "Each record name in it is written in plain text, as TRF-7: Define a quote is."
- New: "Each [[UL-66][record name]] in it is written as [[?sg-name]] gives."
- Edges: CITES `?sg-name` added; USES unchanged (UL-66 already used).

`?ui-55` succeeds `UI-55: The reply recs-db gives when a proposal is revised`.
- Old: "Each record name in it is written in plain text, as TRF-7: Define a quote is."
- New: "Each [[UL-66][record name]] in it is written as [[?sg-name]] gives."
- Edges: CITES `?sg-name` added; USES unchanged.

`?ui-56` succeeds `UI-56: The reply that lists a projection's records, in the order of their identifiers`.
- Old: "Each record name in it is written in plain text, as EX-2: Loan is."
- New: "Each [[UL-66][record name]] in it is written as [[?sg-name]] gives."
- Edges: CITES `?sg-name` added; USES unchanged.
- The store holds UI-56's two cited edges with a description,
  "[[DD-44][DD-44: A record is of one category, named by its prefix]]" and
  "[[IO-85][IO-85: Exit statuses and streams of recs-db]]", where
  `IO-98: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`
  gives the writer "no record name, title or description in an edge written
  as cited gives". The successor writes them `[[DD-44]]` and `[[IO-85]]`, as
  UI-54 and UI-55 hold theirs. The words a reader sees do not change.

The sentence keeps "Each … in it is written as … gives", the shape
`UI-50: The reply that tells the record keeper a record no longer stands`
uses for its citations and SG-2.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`,
each as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
gives, to the one successor, as
`BR-80: An updated edge goes to the successor and sections that carry what its record rests on`
gives. UI-54 and UI-56 are cited by no record. UI-55 is cited, to the whole
record, by:
- `BR-99: recs-db writes into a file the identifiers the service drew for it`, from example 5;
- `UC-97: Revise a proposal`, from step 4.

A script compared the `* Move` blocks with `./recs-db --json cited-by` for
UI-54, UI-55 and UI-56: 2 needed, 2 held, none missing, none extra. No
proposal is open.

## The title

Chosen: "A record name in a reply recs-db gives" (candidate). A name, as
`BR-90` example 2 ("Date") and the titles ruling give a style guide record,
built like `SG-8: A proposed record's section`: the thing written, then where.
Its words are the term Record name (`UL-66: Record name` (Record management))
and plain words the UI records already use ("reply", "recs-db").

Alternatives, for the record keeper to choose:
- "Record name in recs-db's replies" (candidate);
- "Plain-text record name" (candidate). Shorter, and the ruling's own words,
  but "plain-text record name" reads as a compound of the term Record name,
  a word that would need the record keeper's agreement as a new term before
  it is written into a record.

## Open questions for the record keeper

1. SG-2 states no "where it applies" yet (ruling 13; gap-answers SG 1
   expects its successor to open "In a reply to the record keeper, …").
   `UC-97 §4: Revise a proposal` has the agent give the record keeper
   recs-db's reply, so a reply recs-db gives reaches the record keeper. Once
   SG-2 is scoped, does `?sg-name` vary from it inside its scope (a reply to
   the record keeper that recs-db gives), or does SG-2's scope leave recs-db's
   replies out, so that `?sg-name` applies a rule to a place SG-2 does not
   reach?
2. Does the variation drop a term's bounded context, as UI-56's example
   shows, or does recs-db give a term's record name its bounded context in
   parentheses, as SG-2 gives? The draft takes UI-56's example as standing.
3. The title: one of the three above, or another.

## Bearing on the open-proposals draft

The open-proposals draft (rework.org ruling (6)) would have successors of
`UC-121: Agree to a proposal` and `UC-92: Review a proposal` cite UI-54, which
this proposal supersedes. Whichever of the two is accepted second is refused:
this one, lacking the moves of the two new edges (`BR-92`); or that one, its
records resting on a record no longer standing (`BR-70: A proposal's records rest only on standing records and on one another`).
That draft was not made; see the report.

## Other faults found, not fixed

- UI-56's stored text writes descriptions on its cited edges, against IO-98's
  writer line (above); the successor writes them without.
- IO-89's writer line ends ", as [[ADR-108 …]] gives,;" with a stray comma.
