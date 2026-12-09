# Notes: Each status term is defined by a phrase that reads in place of it

One proposal, `proposal.org`, source record `?ul-60`: seven successors and
76 moves (215 edges). Nothing is retired, no term is new, no title changes.
The rulings are rework.org, "Form questions, rulings 2026-12-09", items (17),
"Status terms", (18) and (20), and the older item "Improve the status terms,
after the bracketing pass" (2026-12-07). Every record named here was opened
with `./recs-db show` before it was used: UL-56, UL-60, UL-69, UL-70, UL-85,
UL-86, UL-87, UL-51, UL-52, UL-1, UL-6, UL-73, UL-50, UL-72, UL-75, BC-1,
BC-2, BR-66, BR-67, BR-69, BR-73, BR-77, BR-80, BR-89, BR-92, ADR-134,
IO-81, IO-84, UC-91, UC-97; `./recs-db cited-by` was run on each of the
seven. The knowledge base entry
`docs/knowledge-base/published-glossary-entries-name-the-kind-a-term-is-and-what-sets-it-apart-and-keep-usage-and-behaviour-out.org`
was read for the form of a definition.

## The successors

Each definition is a participle phrase that reads in place of the term in
"a/an <term> record" or "a/an <term> proposal", the head noun coming from
the sentence; none carries a second sentence. Each keeps its title and its
bounded context. The text keeps the house form of a term record (capital,
full stop); in substitution both drop.

| Term | Context | Old definition | New definition | Uses edges, old → new |
|---|---|---|---|---|
| `UL-56: Proposed` | Record management | The status of a record written for the record keeper's agreement, before they have given it. | Submitted for the record keeper's agreement, and awaiting it. | UL-1, UL-6 → UL-6 |
| `UL-60: Accepted` | Record management | The status of a record the record keeper has agreed to. | Agreed to by the record keeper. | UL-1, UL-6 → UL-6 |
| `UL-69: Accepted` | Proposal context | The status of a proposal the record keeper has agreed to, every record it proposes accepted with it. | Agreed to by the record keeper, with every record it proposes. | UL-1, UL-6, UL-56, UL-60, UL-73 → UL-1, UL-6, ?ul-56 |
| `UL-70: Abandoned` | Proposal context | The status of a proposal that was not agreed to, every record it proposes abandoned with it. | Dropped by the record keeper, with every record it proposes. | UL-1, UL-56, UL-73, UL-87 → UL-1, UL-6, ?ul-56 |
| `UL-85: Superseded` | Record management | The status of a withdrawn record that one or more successors replace. | Withdrawn, and replaced by one or more other records. | UL-1, UL-51 → UL-1, UL-51 |
| `UL-86: Retired` | Record management | The status of a withdrawn record that nothing replaces. | Withdrawn, and replaced by nothing. | UL-1, UL-51 → UL-51 |
| `UL-87: Abandoned` | Record management | The status of a proposed record that was not accepted. | Submitted for the record keeper's agreement, and dropped without it. | UL-1, UL-56, UL-60 → UL-6 |

Why these words:

- The three Record management statuses a record takes from its proposal
  read as one set: Proposed "submitted for the record keeper's agreement,
  and awaiting it"; Accepted "agreed to by the record keeper"; Abandoned
  "submitted for the record keeper's agreement, and dropped without it".
  The two Proposal context statuses read as a pair: "agreed to by the record
  keeper, with every record it proposes" (the record keeper's example) and
  "dropped by the record keeper, with every record it proposes".
- "Submitted ... for the record keeper's agreement" is `UL-73: Proposal`'s
  own wording ("submitted together for the record keeper's agreement"),
  without citing a Proposal context term from a Record management one.
- "Dropped" is `BC-1: Proposal context`'s word ("approve or drop it whole");
  it is no term. A record is dropped either with its proposal (`UC-91 §2:
  Abandon a proposal`) or alone, by a revision (`BR-77: A record a revision
  removes from its proposal is abandoned`); the record keeper is the actor
  of both use cases (UC-91, `UC-97: Revise a proposal`).
  - UC-91 §2: the system marks the proposal Abandoned, and every record it
    proposes Abandoned.
- "Awaiting it" keeps a proposed record apart from an abandoned one, which
  the old wording "before they have given it" did not: an abandoned record
  was never given the agreement either.
- Superseded departs from the record keeper's example ("withdrawn, and
  replaced by one or more successors"): see Open question 1.
- `UL-60: Accepted` drops the older item's "in force" reading (2026-12-07):
  a withdrawn record is "an accepted record that no longer holds"
  (`UL-51: Withdrawn`), so Accepted cannot mean in force; `UL-52: Standing
  record` holds that.

## Alternatives where I hesitate

- Proposed: "written for the record keeper's agreement, before they have
  given it" (the old words as a phrase); "submitted for the record keeper's
  agreement, and not yet agreed to".
- Accepted (Proposal context): "agreed to by the record keeper, every record
  it proposes accepted with it" (keeps the edge to UL-60, says outright what
  becomes of the records).
- Abandoned (Proposal context): "dropped without the record keeper's
  agreement, with every record it proposes"; "set aside by the record
  keeper, with every record it proposes".
- Abandoned (Record management): "once proposed, and dropped without being
  accepted" (keeps the edges to UL-56 and UL-60, but "proposed" there is the
  past act, not the status, so the substitution contradicts: "submitted ...
  and awaiting it, and dropped").
- Superseded: "withdrawn, and replaced by one or more successors" (the
  record keeper's example; see Open question 1).
- Form: lower case with no full stop, as ISO 10241-1 writes a definition
  (`agreed to by the record keeper`), against the house form of the other
  term records.
- Each phrase could open on what it is said of ("Of a record: agreed to by
  the record keeper"), as an adjective's entry in a glossary often does; it
  would keep the edge to UL-1 in each. Left out: the ruling's test is the
  phrase read after "a/an <term> record/proposal", and the bounded context
  already tells the two Accepteds and the two Abandoneds apart.

## Substitution tests

Each new definition read in place of its term in sentences of standing
records that use it (✓ reads; ✗ does not).

Proposed, "submitted for the record keeper's agreement, and awaiting it":
- `ADR-118`: "A proposed record is revised …" → "A record submitted for the
  record keeper's agreement, and awaiting it, is revised …" ✓
- `ADR-113`: "A proposed record is a decision still being shaped" → "A
  record submitted for the record keeper's agreement, and awaiting it, is a
  decision still being shaped" ✓
- `BR-61`, example 2: "the record is only proposed" → "the record is only
  submitted for the record keeper's agreement, and awaiting it" ✓
- `BR-66`, example 1: "When Ola proposes a successor …" ✗: a verb, see Open
  question 2.

Accepted (Record management), "agreed to by the record keeper":
- `UL-51: Withdrawn`: "An accepted record that no longer holds" → "A record
  agreed to by the record keeper that no longer holds" ✓
- `ADR-134 §Context`: "Every change to what an accepted record says
  supersedes it" → "Every change to what a record agreed to by the record
  keeper says supersedes it" ✓
- `BR-71`, example 2: "Mara's successor is accepted first" → "Mara's
  successor is agreed to by the record keeper first" ✓

Accepted (Proposal context), "agreed to by the record keeper, with every
record it proposes":
- `BR-92`: "a proposal is accepted only while it holds a move of each edge …"
  → "a proposal is agreed to by the record keeper, with every record it
  proposes, only while it holds a move of each edge …" ✓
- `UC-122` 1b: "names an accepted proposal that the reification does not yet
  follow" → "names a proposal agreed to by the record keeper, with every
  record it proposes, that the reification does not yet follow" ✓
- `ADR-129`: "the 28 records of one accepted proposal" ✓
- `BR-70`: "the system refuses to accept it" ✗: a verb.

Abandoned (Proposal context), "dropped by the record keeper, with every
record it proposes":
- `UC-88` extension: "The proposal is abandoned: the use case fails" → "The
  proposal is dropped by the record keeper, with every record it proposes:
  the use case fails" ✓
- `IO-73`: "'open' while the proposal is neither accepted nor abandoned" →
  "neither agreed to by the record keeper, with every record it proposes,
  nor dropped by the record keeper, with every record it proposes" ✓
  (long, but it reads)
- `UC-91 §2`: "marks the proposal Abandoned": the status by its name ✓

Superseded, "withdrawn, and replaced by one or more other records":
- `BR-71`: "Only a standing record is superseded" → "Only a standing record
  is withdrawn, and replaced by one or more other records" ✓
- `ADR-123`: "citations of a superseded record" → "citations of a record
  withdrawn, and replaced by one or more other records" ✓
- `ADR-113`: "a superseded one stays, and points at its successor" ✓
- `BR-66`: "a record it supersedes" ✗: a verb.

Retired, "withdrawn, and replaced by nothing":
- `BR-74`: "Only a standing record is retired" → "Only a standing record is
  withdrawn, and replaced by nothing" ✓
- `ADR-123`: "removes those of a retired one" → "removes those of one
  withdrawn, and replaced by nothing" ✓
- `ADR-131`: "a superseded or retired record" → "a record withdrawn, and
  replaced by one or more other records, or withdrawn, and replaced by
  nothing" ✓ (heavy)
- `BR-80`: "a record the proposal retires" ✗: a verb.

Abandoned (Record management), "submitted for the record keeper's
agreement, and dropped without it":
- `ADR-108`: "an abandoned record keeps its number" → "a record submitted
  for the record keeper's agreement, and dropped without it, keeps its
  number" ✓
- `BR-91`: "No sentence in a withdrawn or abandoned record …" → "… in a
  withdrawn record or a record submitted for the record keeper's agreement,
  and dropped without it …" ✓
- `UC-97` 4c: "the system marks that record Abandoned": the status by its
  name ✓
- `BR-77`: "abandons that record" ✗: a verb.

## The moves

Generated by script from `./recs-db --json cited-by` of each of the seven:
every edge of a standing record to one of the seven, leaving out the edges
among the seven themselves (written in the successors). All 215 are uses
edges to the whole term, from 76 standing records. The edges of UL-50,
UL-51, UL-52 and the other terms that use a status term are moved like any
other. Checked by the same script, reading the Move sections back:

    needed 215 held 215 missing 0 extra 0
    move sections 76

`./recs-db check form proposal.org`:

    The change would be applied; nothing was written.

## Open questions

1. Superseded and Successor would cite each other. `UL-50: Successor` is "A
   record that replaces one or more superseded records", and its edge to
   UL-85 moves to `?ul-85`. The record keeper's example for Superseded,
   "withdrawn, and replaced by one or more successors", would give `?ul-85` a
   uses edge to UL-50, and the two would lead back to each other, which
   `BR-67: No chain of edges leads back to the record it starts from`
   forbids; it is also the circular definition the knowledge base entry
   names as a failure. The draft says "one or more other records". Should
   Superseded name successors (and Successor drop "superseded"), or stay as
   drafted?
2. Many records cite a status term from a verb: "proposes", "accepts",
   "supersedes", "retires", "abandons" (`BR-66`, `BR-70`, `BR-77`, `BR-80`,
   `ADR-134 §Decision`, `UC-91 §2`, and the definitions of `?ul-69` and
   `?ul-70` themselves: "every record it [[proposes]]"). A participle phrase
   cannot read in place of a verb. Does a verb keep citing the status term,
   or does it cite something else, or nothing?
3. `UL-51: Withdrawn` is the same kind of adjective as the seven, and its
   definition, "An accepted record that no longer holds", does not read in
   place of it: "a withdrawn record" becomes "a an accepted record that no
   longer holds record". The successors of Superseded and Retired open on
   it. Does Withdrawn take a participle phrase too ("agreed to by the record
   keeper, and no longer holding")? It is outside the ruling's seven.

## Other faults found (not fixed)

- `ADR-107: Hold each proposal as a node that links the records it proposes
  and the accepted records it would retire` cites `UL-87: Abandoned` (a
  record's) for a proposal: "agree to it or [[abandon]] it whole" (§Decision)
  and "Abandoning a proposal marks it [[Abandoned]]" (§Consequences); both
  mean UL-70.
- `BR-69: A proposal is accepted or abandoned once` cites UL-60 (a record's
  Accepted) for a proposal in examples 2 and 4 ("Ola's proposal … is
  [[Accepted]]") and UL-87 for "Mara [[abandons]] it"; they mean UL-69 and
  UL-70.
- `IO-73` cites UL-87 for "The record keeper [[abandoned]] TRF-10"; it means
  UL-70.
- `ADR-96: Keep a node for each move of an edge, with what the edge named
  before and the text it rewrote` §Context cites UL-60 for "a proposal …
  is [[accepted]]"; it means UL-69.
- `IO-81: An edge is written in a record's text as the handle or identifier
  of the record it names and the sections it means, and a term's or a called
  use case's with the words its sentence says, in double brackets`: its
  text still reads "as [[ADR-110]] gives", while its edge was moved to
  ADR-134 by TRF-135; the text was not rewritten where it cites the edge, as
  `ADR-134 §Decision: Move an edge to a superseded record's successor, in
  place` says it is.
- `BC-2: Record management` still says it "carries a changed word into
  every place that uses it" (ruling (21) drops it; not yet carried out).
