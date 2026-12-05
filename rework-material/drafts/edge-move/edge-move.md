# Proposal: move each edge that says what a record rests on to the successor, in place (accepted)

Draft, 2026-12-05, of one decision with its consequences (record keeper, 2026-12-05, `rework.org` line 60, commits c21cd4b, 5673529, 5b0c5a1, 08ba18c, 01d920f, 3b2adc8, 690993b, "A proposal holds each edge it moves", c7b6d96, "Sending a proposal … is a subfunction, `Send a proposal`", 7e672a9, "Having a link in a record's text means having an edge", and the record keeper's request of 2026-12-05, relayed by the coordinator: no record of this draft says "link"; each says "edge", or "where the text cites it" where the occurrence in the text is meant, since one edge may be cited several times in a text: "There is no lineage: when a record is superseded, each edge that says what another record rests on (cites, uses, calls, imports, belongs-to) is changed to the correct edge, to the successor and the sections that carry what it rests on (`BR-20261204-8qcq`), and the record that holds the edge takes no successor for that". It replaces `../edge-lineage/` (bb407b0), drafted under the 2026-12-04 lineage decisions, which the 2026-12-05 decisions replace; the term Lineage (`../ul-lineage/`) is withdrawn and nothing here uses it.

Nothing here stands: the records are in `edge-move.json`, proposed and accepted only on a throwaway store. `edge-move-generator.py` wrote them from the standing store of 2026-12-05 (`recs-db --json show` of each record it supersedes), with the form reader `parts.py` from `../ul-four-terms/`, and wrote `moves.json`. `recs-db check form edge-move.json` against the standing store (port 4790): "The change would be applied; nothing was written." (exit 0).

**Drafted under the rule it carries.** A standing record with an edge to a record this proposal supersedes takes no successor for that edge: the edge moves, in place, when the proposal is accepted. The proposal holds each edge it moves (690993b); `moves.json` lists the 37 edges of 20 standing records it would hold, each from the record it names to the successor and sections it moves to; each was read and given a verdict below. Under the rule it replaces (`UC-20261204-zh3z §7: Find what a proposal changes`, "updating that edge at the least"), those 20 would each have taken a successor.

## Reading guide

- `edge-move.json`: 28 records: 4 new (an architectural decision, an I/O format, a data description, a use case) and 24 successors (4 ADR, 8 IO, 1 DD, 1 BR, 7 UC, 2 UI, 1 UL).
- `moves.json`: what the proposal would hold as its moves of edges: each edge, but a supersede edge, of a standing record outside this proposal to a record superseded here: the record, its part, the kind of edge, the record and sections it names, and the successor and sections it moves to.
- This file: what is open, what became of each record of the superseded draft, each record and why, the invalidated sentences, the edges moved, the records examined and left as they are, the candidate words, what to confirm, the walk, the dry run.

## Open

### Answered: a proposal holds each edge it moves

The record keeper answered (a), 2026-12-05 (690993b): "A proposal holds each edge it moves, with the successor and sections the agent found for it (`Find what a proposal changes`): the record keeper is shown each move at review, validating a proposal refuses one that lacks a move, and the acceptance moves each edge as the proposal holds it". Drafted here: a data description of a move of an edge (`DD-20261205-sm8f`), the proposal's (`DD-20261205-4a3p`), the JSON, proposal file, revision file and review file (`IO-20261205-1dbe`, `-825k`, `-qk7r`, `-3y5e`), the two replies (`UI-20261205-fkzc`, `-6ae8`), `Validate a proposal against the standing records` (`UC-20261205-4thk` §2, 2b) and `Agree to a proposal`'s success guarantee (`UC-20261205-h9yd`); the move decision says the move is "as the proposal holds them". The four use cases that propose followed, below.

### Answered: `Send a proposal`

The record keeper answered (b), 2026-12-05 (c7b6d96): "Sending a proposal, its records, retirements, successors and each edge it moves, is a subfunction, `Send a proposal` (the word agreed), that Create a proposal, Supersede an accepted record, Retire an accepted record and Revise a proposal call; the refusals they repeat move into its extensions". Drafted here: `UC-20261205-yjez: Send a proposal`, new, and the successors of the four, each calling it at its proposing step, keeping only where each goes back to when the sending fails, and saying "and each edge it moves" in its success guarantee.

### Done: "edge", never "link" (record keeper, 2026-12-05)

At the record keeper's request of 2026-12-05, no record of this draft says "link": each says "edge", or "where the text cites it" where the occurrence in the text is meant. An edge is written in a record's text as `[[EX-12 §2]]`, and shown as `[[EX-12 §2][EX-12 §2: Renew a loan]]`. `ADR-20261205-fpbt` and `IO-20261205-azj6` are retitled; `UL-20261203-40yg: Edge`, whose definition began "A link the records database holds", takes a successor, `UL-20261205-6e7v: Edge`, which reads:

```
What the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it names.
```

Under the rule this proposal carries, the 12 standing records that use Edge take no successor: their USES edges move to `UL-20261205-6e7v` (in `moves.json`). The verbs "linked" and "links" in the draft's records (the migration's "links each standing term", the history decision's "a status-change node linked from its record", the no-successor reply's "whose edge links to it", Agree §5c2 "the record it links to") are reworded too: "gives … an edge to", "joined to", "whose edge names it", "the record it names".

Later, outside this draft, standing records that say "link" stay as they are: `ADR-20261203-2k1h: Write the knowledge base in org` (an org link in the knowledge base), `ADR-20261203-t91j: Write each record change to the records database under a version of its own`, `ADR-20261204-15qf: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` (its title and decision), and `DD-20261204-6wqv: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports` (its title and docstring).

### Answered: a link is an edge

The record keeper rejected the question whether `Send a proposal` lists the write rule "A record's text links only to a record it has an edge to" (2026-12-05, 7e672a9): "Having a link in a record's text means having an edge: a link with no edge is not a case there is, so no write rule refuses one and none is drafted". The write rule (`BR-20261205-0f6c`, drafted before) is dropped from the draft, with its edges. `ADR-20261205-fpbt` now decides "A link in a record's text is one of the record's edges", with the consequence "Having a link in its text is having the edge, so the text and the edges cannot part"; `ADR-20261205-rpn5` says "each citation in a record's text is a link, and a link is one of the record's edges"; `IO-20261205-azj6` tells the writer "a link is one of the record's edges". Find and the migration said nothing of the rule, and are as they were.

No question is open before the draft is whole.

### Also open (one line each; not framed)

- Whether the list of write rules in `Send a proposal` 2b1 names `BR-20261204-3wbe: A term belongs to one bounded context`, a write rule no use case names.
- A standing record that comes to have an edge to a record the proposal supersedes after the proposal is made (another proposal agreed first): validating at `Agree to a proposal §4` finds its move missing (`Validate a proposal against the standing records` 2b) and the proposal is revised.
- A move of an edge of a record that no longer stands at the acceptance (another proposal superseded it first): whether the acceptance is refused, as for a record the proposal supersedes (`Agree to a proposal` 5a), or the move is dropped. Recommended: refused, the proposal revised.
- How the proposal node holds a move of an edge (`ADR-20261204-15qf: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`, whose decision names an edge to each record proposed and to each record retired, carrying the reason): recommended, an edge to the record whose edge moves, carrying the move, as a retirement's edge carries its reason; it would give 15qf a successor.
- `Review a proposal §3` and `Agree to a proposal §2` show "the proposal, with each sentence it invalidates and its replacement"; the moves are shown through the reply that shows a proposal, which each cites, and neither step names them.
- Until the one-time migration, a standing record's text holds plain citations, not edges in double brackets: an edge's move then has nothing in the text to rewrite, and the text keeps the record it was written with until the migration writes each edge into the text from its edge as it then stands. None of the 20 records whose edges this proposal moves names a record superseded here in its text.
- An imports edge's text is an import inside a data description's Lean block, in which `IO-20261205-azj6` reads no edge: how the move of an imports edge rewrites it.
- `UL-20261015-aycy: Citation` reads "A reference to a record by its record name"; a citation in a record's text is now an edge in double brackets with no record name, shown with one (carried from the superseded draft).
- `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`'s examples name real titles in quotes, where examples now name only made-up records (carried).
- Outside the records: under the decision, `recs-db check citations` should report no edge of a standing record to a superseded record once the service moves edges; until then it reports each edge this proposal moves (dry run). Plan work, with the move node of `ADR-20261205-70qm` and the reads as of a version.

## What became of the superseded draft's 18 records

| Superseded draft (bb407b0) | Here | Why |
|---|---|---|
| `ADR-20261204-zjy3` (edges read a lineage) | `ADR-20261205-rpn5`, new | The decision is now the move. |
| `ADR-20261204-12he` (m6dh) | `ADR-20261205-s1v8` | Now the move changes an accepted record in place, so §Decision and §Consequences change, and the title (below). |
| `ADR-20261204-8nzg` (y9zt) | `ADR-20261205-fpbt` | An edge written in the text without a record name stands; recs-db fills in the record name of the record it names, no lineage. |
| `ADR-20261204-2xmd` (19gr) | `ADR-20261205-w0s5` | As before, and "every change to what an accepted record says". |
| `IO-20261204-pha8` (the old draft's link form) | `IO-20261205-azj6`, new | Shown with the record name of the record it names; the service rewrites it when it moves the edge. |
| `IO-20261204-e5jb`, `-e0xh`, `-4953`, `-y7s2`, `-c32f` | `IO-20261205-t426`, `-b6ym`, `-nka4`, `-5j1p`, `-3y5e` | The same changes. |
| `BR-20261204-pgmm` (write rule) | dropped | A link is an edge; no write rule refuses a link with no edge (7e672a9). |
| `BR-20261204-k9je` (5x6q) | dropped | An edge names one record again; the rule holds as written, and decision 5 restates its §4, §5. |
| `BR-20261204-1v61` (8qcq) | `BR-20261205-712e` | The rule now says the edge moves, and when a successor is drafted instead. |
| `UC-20261204-xvap` (Find) | `UC-20261205-wa17` | §7, §8 and the extensions follow the move; no list of records examined and left unchanged. |
| `UC-20261204-9vx9` (Agree) | `UC-20261205-h9yd` | Its steps hold: an edge names one record. Only its success guarantee changes, with the moves (690993b). |
| `UI-20261204-mcbj` (proposal reply) | `UI-20261205-fkzc` | Only its first example changes; the "Examined and left unchanged" list is dropped. |
| `UI-20261204-02e4` (no-successor reply) | `UI-20261205-6ae8` | Narrowed to the edges that cannot move. |
| `UL-20261204-dahf` (Identifier) | dropped | "every citation of it carry it" holds: a moved citation cites the successor, and carries its identifier. |
| — | `ADR-20261205-70qm`, successor of `ADR-20261203-w8q6` | New here: "the version that moves an edge records where it pointed before" is history, which w8q6 keeps. |

## The records

### The decision

**`ADR-20261205-rpn5: Move each edge that says what a record rests on to the successor of the record it names, in place`** (candidate title). New. Cites `ADR-20261205-s1v8 §Decision`, `ADR-20261205-fpbt §Decision` and `ADR-20261203-r04a §Decision` from its context, and `ADR-20261204-15qf §Decision` (a proposal's edges) from its decision.

A decision of its own rather than written into the successor of `ADR-20261203-m6dh: Every change to an accepted record supersedes it`: m6dh's successor decides what supersedes, and the move rests on it. The move decision cites m6dh's successor; m6dh's successor does not cite it, so no chain of edges leads back.

```org
** Context
Every change to what an accepted record says supersedes it. A record with an
edge to a superseded record took a successor of its own, if only to point
that edge at the record that replaced it: one changed sentence of one
decision superseded 29 records, 28 of them only for an edge. A record rests
on what the records it cites, uses, calls or imports say, and a term on the
bounded context it belongs to; each citation in a record's text is
one of its edges, written where the text cites it. The records are read as they stand far more often
than as they stood at an earlier version.

An edge could keep naming the record it was written to, the record that
holds it taking a successor; it could name the record and every successor
after it, and find the one that stands each time it is read; or it could be
moved, in place, to the successor.
** Decision
When a proposal that supersedes a record with one successor is accepted, we
will move each cites, uses, calls and imports edge of a standing record that
names it, and each edge from a standing term to it as the term's bounded
context, to that successor and the sections of it that carry what the record
rests on, as the proposal holds them, and rewrite the record's text where
it cites that edge, in place, at the version that accepts the proposal. That version records where
each edge it moves pointed before, and the text it rewrites, as it stood. A
supersede edge, a proposal's edges, and the edges of a withdrawn record or
of a record of an open proposal are never moved.
** Consequences
An edge names what stands, and a read of the standing records follows it
with no calculation; a read as of an earlier version looks up each move of
an edge made after it, and only such a read pays for it. A record's text
names what its edges name, as of any version. A withdrawn record's edges are
as they were at the version that withdrew it.

A record with an edge to a record that a proposal supersedes with two or
more successors, or with a successor of a category the record's category
does not point to, or with a successor none of whose sections carries what
the record rests on, takes a successor in that proposal, with the edges the
record keeper or their agent says it has: none, one or several. A record
with an edge to a record a proposal retires takes a successor without that
edge. A record whose edges only move takes no successor.

A proposal holds each edge it moves, with the successor and sections the
agent found for it, so the record keeper reads each move of an edge before
it stands, and a proposal that lacks one is refused at its validation.

A record of an open proposal keeps each edge it was written with, and
agreeing to the proposal is refused while one names a record that no longer
stands; the proposal is revised against the successor.
```

### Its consequences, record by record

| Superseded | Successor | Why it takes one |
|---|---|---|
| `ADR-20261203-m6dh: Every change to an accepted record supersedes it` | `ADR-20261205-s1v8: Every change to what an accepted record says supersedes it` (candidate title) | Its §Decision "never edit an accepted record" and §Consequences "An accepted record never changes once written, and its status is the only thing about it that changes", "a citation of one reads as it did when it was written" and "a citation the sweep repoints … is replaced by a successor" are untrue once an edge and its link move in place. §Context is kept word for word. A move keeps what a record says, since the successor carries what it rests on; so the decision is now about what a record says. |
| `ADR-20261203-w8q6: Keep the history of the records as the time each record was written and a node for each status change` | `ADR-20261205-70qm: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge` (candidate title) | §Context "An accepted record never changes once written … each is written with its record and changes only with it" is untrue. The decision "the version that moves an edge records where it pointed before" is history: a node for each move of an edge, linked from the record that holds it, with the record and sections it named before, the text of the link rewritten, and the time; a read as of an earlier point undoes the moves after it. Cites `ADR-20261205-rpn5 §Decision`. |
| `ADR-20261026-y9zt: A record refers to another record by an org link to its file` | `ADR-20261205-fpbt: A record's text cites each of its edges without the record name of the record it names` (candidate title) | "A citation in a record's text is a link that holds no record name" (2026-12-04, standing), said with edges: each edge is written where the text cites it, in double brackets, with the identifier and sections and no title; recs-db fills in the record name of the record it names; what the text cites in double brackets is one of the record's edges (7e672a9). It does not cite the move decision (the move decision cites it). It drops y9zt's edge to `ADR-20261015-nz3v`, which y9zt's example cited only as a sample. |
| `ADR-20261204-19gr: Migrate the records once: …` | `ADR-20261205-w0s5: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` (candidate title) | The migration rewrites every existing citation as an edge in double brackets, in place (2026-12-04, standing); its list of in-place changes gains it; "After it, every change to an accepted record supersedes it" becomes "every change to what an accepted record says"; "links each term" becomes "gives each term an edge". Cites `ADR-20261205-fpbt §Decision`. |
| — | `IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets` (candidate title) | New. The grammar (`cited`) of an edge where the text cites it; recs-db shows it with the citation of the record it names, the text as it stood at the version read; the service rewrites it, wherever the text cites it, when it moves the edge. Cites `IO-20261203-c0yv`, `IO-20261203-tjhx`, `ADR-20261205-fpbt §Decision`, `ADR-20261205-rpn5 §Decision`. |
| `IO-20261203-e2xj`, `IO-20261203-f1t3`, `IO-20261203-cmbh` (the three text forms) | `IO-20261205-t426`, `IO-20261205-b6ym`, `IO-20261205-nka4` (same titles) | Each says a citation in the text is one of the record's edges, written as `IO-20261205-azj6` gives it; the use case form's "Business rules" sentence says each citation is a CITES edge, written so and in the record's edges. |
| `IO-20261204-gd6k: A record in a file is …` | `IO-20261205-5j1p` (same title) | Its `text` part says each citation in it is one of its edges, written as `IO-20261205-azj6` gives it; its grammar names `cited` from that record; its references to the text forms go to their successors. |
| `IO-20261204-f3ky: A review file holds …` | `IO-20261205-3y5e: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` (candidate title) | Each edge a record's text is shown as the link record gives; gains `* Move <identifier> <title>` with a line for each edge it moves, and an example. |
| `BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on` | `BR-20261205-712e` (same title) | Its rule spoke only of a successor drafted for the citing record; now an edge to a record superseded with one successor moves, and a successor is drafted where the record is retired, superseded by two or more, by one of a category the record's category does not point to, or by one none of whose sections carries it. Examples 1 and 3 now end in a move and no successor; 2 and 4 are kept word for word. |
| `UC-20261204-zh3z: Find what a proposal changes` | `UC-20261205-wa17` (same title) | §7 drafted a successor for every record with an edge to a superseded record. Now §7 drafts one for an invalidated sentence and for an edge to a retired record; new §8 gives each edge's move; 8a (two or more successors: the agent says none, one or several, and drafts a successor), 8b (a category not pointed to, or no section carries it: a successor), 8c (was 7a: the record keeper says). Shared by Create, Revise, Supersede, Retire, Validate and Review, so it is the one place the move is written. Cites `BR-20261205-712e` from 7 and 8. |
| `DD-20261204-d1p2: A proposal is its title, the records it proposes and the records it would retire` | `DD-20261205-4a3p: A proposal is its title, the records it proposes, the records it would retire and the edges it moves` (candidate title) | "A proposal holds each edge it moves" (690993b). Gains `moves` and invariants v6 (each move goes to one of its records, which supersedes the record the edge names) and v7 (no edge moved twice); imports the new data description. |
| — | `DD-20261205-sm8f: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to` (candidate title) | New. The standing record that holds the edge, the edge as it stands (as `DD-20261204-6wqv` gives an edge), the handle of the successor and its sections; v1, the edge names an identifier; v2, it is no supersession. Cites `ADR-20261205-rpn5 §Decision`. |
| `IO-20261204-h318: A proposal is sent to the service as one JSON object of its title, its records and its retirements` | `IO-20261205-1dbe: … of its title, its records, its retirements and the edges it moves` (candidate title) | Gains `moves`: `{"record", "edge", "successor", "sections"}`, `edge` shaped as a record's `cites`; the second example gains a move. Cites the new data description and the record-in-a-file successor. |
| `IO-20261204-f7p1: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` | `IO-20261205-825k: … each retirement with its reason, and each edge it moves` (candidate title) | Gains `* Move <identifier> <title>` with a drawer of edges, each `<edge as it stands> to <name> [sections]`, e.g. `:CITES: EX-3 §4 from 2 to ?renew §5`; refusals for a wrong title, a wrong edge name, a name that heads no record. |
| `IO-20261204-fkka: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes` | `IO-20261205-qk7r: … only the records, retirements and moves of edges it replaces, adds or removes` (candidate title) | A Move heading replaces every move the proposal holds of that record's edges; a removal also removes them. |
| `UC-20261204-14yg: Validate a proposal against the standing records` | `UC-20261205-4thk` (same title) | §2 validates each move of an edge given; new 2b: a move not in the proposal fails, cited to the no-successor reply's successor. |
| `UC-20261204-hq4t: Agree to a proposal` | `UC-20261205-h9yd` (same title) | Success guarantee: "… every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change." |
| — | `UC-20261205-yjez: Send a proposal` | New (c7b6d96). Subfunction. 1: the agent sends the proposal, or the revision of an open one: each record, each retirement with its reason, each successor drafted and each move of an edge given (cites the proposal file, revision file and JSON successors). 2: the recs files make or revise it. 2a: a record it supersedes or retires no longer stands: refused, the agent names the record and the change; fails. 2b: a write rule refuses it: the agent tells each rule; fails. Business rules: 2a1 `8rrx`, `r6hv`; 2b1 the eight write rules the four listed, by their current identifiers (the question above). |
| `UC-20261204-j5a3: Create a proposal` | `UC-20261205-1hf3` (same title) | §6 "The agent _sends the proposal_."; 6a, 6b keep only where they go back to (3, 4); their business rules and edges leave for `Send a proposal`. Success guarantee: "…, with a successor proposed for each record it changes, and each edge it moves." |
| `UC-20261204-jaef: Supersede an accepted record` | `UC-20261205-f51k` (same title) | §5 sends the proposal; 5a, 5b go back to 2, 3. Success guarantee as above. |
| `UC-20261204-j3qn: Retire an accepted record` | `UC-20261205-dtxd` (same title) | §5 sends the proposal; 5a, 5b go back to 2, 4. Success guarantee as above. |
| `UC-20261204-j36c: Revise a proposal` | `UC-20261205-75td` (same title) | §4 "The agent _sends the proposal_, revised."; 4a: refused for a record no longer standing, 4a1 validates the proposal, back to 1 (was 4a2); 4b back to 2; 4c kept. Success guarantee: "…, and each edge they move." |
| `UL-20261203-40yg: Edge` | `UL-20261205-6e7v: Edge` (same term) | Its definition began "A link the records database holds"; now "What the records database holds from one thing to another", and "the record it links to" is "the record it names" (2026-12-05). Same meaning. |
| `UI-20261204-jcbd: The reply that shows a proposal` | `UI-20261205-fkzc` (same title) | Gains a line, under 'Moved edges', for each edge the proposal moves (690993b), and its first example shows one. Its first example's "`EX-15: Withdraw a book` changes only its edge to" a record the proposal supersedes with one successor; that edge now moves and `EX-15` takes no successor. The example now retires `EX-16: Print a receipt for every loan`, and `EX-15` changes only its edge to it. Its rule lines are kept. |
| `UI-20261204-2fg0: The reply that tells the record keeper a record the proposal changes has no successor` | `UI-20261205-6ae8: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` (candidate title) | Its second paragraph covered any record changed only through its edge; it now covers an edge to a record the proposal retires, or to a record it supersedes that the edge cannot move to. Its example becomes a retirement. A new paragraph and example: the proposal holds no move for an edge. |

Every successor keeps the title, text, fields, parts and every other edge of the record it supersedes, but where the table says; the generator asserts each edit replaces exactly one passage. USES edges follow the words of each changed part. No record of this proposal has an edge to a record it supersedes, but by a supersede edge.

## Invalidated sentences

Rule, written before reading the hits: a sentence is invalidated where it says that an accepted record, its text or its edges never change, or change only with a successor; that a record with an edge to a record superseded with one successor takes a successor for that edge; that a citation in a standing record reads what it was written to after that record is superseded; that the history of the records holds only records and status changes; or where an example shows a successor drafted only to move such an edge. A sentence about a withdrawn record's text ("Its text stands as written"), about open proposals' edges, or about a retired or split record's citers stands.

Searched the 119 standing records of the categories still drafted for "never chang", "changes only", "only thing", "in place", "as written", "reads as", "as it did", "stored text", "its edge", "edge(s) to/only/of/that/from", "repoint", "updat", "move", and each record the old draft named:

| Record | Sentence | Becomes |
|---|---|---|
| `ADR-20261203-m6dh §Decision: Every change to an accepted record supersedes it` | "We will make every change to an accepted record, its title and its wording included, as a new record that supersedes it, and never edit an accepted record." | "We will make every change to what an accepted record says, its title and its wording included, as a new record that supersedes it, and never edit what an accepted record says in place." (`ADR-20261205-s1v8`) |
| `ADR-20261203-m6dh §Consequences` | "An accepted record never changes once written, and its status is the only thing about it that changes. Every accepted record the project has had stays readable, beside what replaced it, and a citation of one reads as it did when it was written." | "An accepted record's status, and where its edges point with the links its text holds for them, are the only things about it that change once it is written. Every accepted record the project has had stays readable, beside what replaced it." |
| `ADR-20261203-m6dh §Consequences` | "An invalidated sentence or a citation the sweep repoints, held in an accepted record, is replaced by a successor of that record, …" | "An invalidated sentence held in an accepted record is replaced by a successor of that record, …" |
| `ADR-20261203-w8q6 §Context` | "An accepted record never changes once written, and its status is the only thing about it that changes. A record's edges come from its own text, so each is written with its record and changes only with it." | "An accepted record's status changes, and so does where an edge of it points, with the link its text holds for that edge, when the record the edge names is superseded; nothing else about an accepted record changes. A record's edges come from its own text, so each is written with its record." (`ADR-20261205-70qm`) |
| `ADR-20261203-w8q6 §Decision` | "We will keep, on each record's node, the time the record was written, and, for each status it takes, a status-change node … added and never changed." | "… ; and for each move of an edge, a node linked from the record that holds the edge with the record and sections the edge named before, the text of the link that was rewritten, and the time of the move; each added and never changed." |
| `ADR-20261203-w8q6 §Consequences` | "The records as they stood at any point are read from the times on records and status changes, and an accepted record and its statuses are read back exactly as they stood." | "… from the times on records, status changes and moves of edges, and an accepted record, its edges and its statuses are read back exactly as they stood." and adds "A read of the standing records follows each edge as it stands; a read as of an earlier point undoes each move of an edge made after it, latest first." |
| `ADR-20261026-y9zt §Decision` | "We will refer to a record, wherever another record refers to it, by an org link to its file, … the link's description its identifier, the section where one is meant, and its title" | `ADR-20261205-fpbt §Decision`: "We will write each citation in a record's text as an org link that holds the identifier of the record it names and the sections it means, and no title, and recs-db will fill in the record name of that record wherever it shows the text. A link in a record's text is one of the record's edges." |
| `ADR-20261204-19gr §Context` | "Every change to an accepted record supersedes it, and every version comes through the clock node." | "Each citation in a record's text held the record name it was written with. Every change to what an accepted record says supersedes it, …" (`ADR-20261205-w0s5`) |
| `ADR-20261204-19gr §Decision` | "renumbers every record in place, replacing each old identifier in the records' text and fields with its new one, links each" | "… with its new one, rewrites each citation in the records' text as an edge in double brackets that holds no record name, gives each standing term in place an edge to" |
| `ADR-20261204-19gr §Consequences` | "when it renumbers them, when it links each term"; "After it, every change to an accepted record supersedes it"; "its text as it held the old identifiers is not kept" | "when it renumbers them, when it rewrites their citations as edges in double brackets, when it gives each term an edge to its bounded context"; "After it, every change to what an accepted record says supersedes it"; "its text as it held the old identifiers and record names is not kept" |
| `IO-20261203-e2xj` | "\"Business rules\" is text only: the citations it shows are CITES edges, written in the record's edges." | "… each citation it shows is a CITES edge, written as IO-20261205-azj6 gives it and in the record's edges." (`IO-20261205-t426`; each of the three text forms also gains "A citation in the text is one of the record's edges, written as IO-20261205-azj6 gives it.") |
| `IO-20261204-f3ky` | "- entry: … with its text as the records database holds it." | "… with its text as the records database holds it, each edge it cites shown as IO-20261205-azj6 gives." (`IO-20261205-3y5e`) |
| `BR-20261204-8qcq` | "Rule: A successor drafted for a record that has an edge to a record the proposal supersedes or retires has that edge instead to each successor …" | "Rule: An edge of a standing record to a record the proposal supersedes with one successor moves to that successor, naming the successor's sections that carry what the record rests on, read against that successor. A successor drafted for a record whose edge names a record the proposal retires, or supersedes with two or more successors, with a successor of a category the record's category does not point to, or with a successor none of whose sections carries what the record rests on, has that edge instead to each successor that carries it, naming the sections that carry it; where no successor carries it, the successor drafted has no such edge." (`BR-20261205-712e`) |
| `BR-20261204-8qcq §1, §3` | "When the agent drafts the successor of `EX-5: Return a book` / Then its step 2 cites step 5 of `EX-9: Renew a loan`" (and §3, "Then its step 1 uses `EX-13: Loan`") | "When the agent finds what Ola's proposal changes / Then the edge of step 2 of `EX-5: Return a book` moves to step 5 of `EX-9: Renew a loan`, and `EX-5: Return a book` takes no successor" (and §3, the use of step 1 moves to `EX-13: Loan`) |
| `UC-20261204-zh3z §7` | "… the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least, and for each record that holds an invalidated sentence." | "7. … the agent drafts a successor for each record that holds an invalidated sentence, and for each record that has an edge to a record the proposal retires, without that edge." "8. For each edge of a standing record to a record the proposal supersedes, the agent gives the successor and the sections of it that the edge moves to: those that carry what the record rests on." with 8a, 8b, 8c (`UC-20261205-wa17`) |
| `UI-20261204-jcbd` | "`EX-15: Withdraw a book` changes only its edge to `EX-12: The reply that tells a librarian a book is no longer on the shelf`." | "`EX-15: Withdraw a book` changes only its edge to `EX-16: Print a receipt for every loan`.", the example now retiring `EX-16` (`UI-20261205-fkzc`) |
| `UI-20261204-2fg0` | "Where the proposal changes the record only through its edge, the reply names …"; "This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it." | "Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names …"; "This proposal retires `EX-7: Pay a fine`, …" (`UI-20261205-6ae8`) |

| `DD-20261204-d1p2` | "A proposal is its title, the records it proposes and the records it would retire." | "… the records it would retire and the edges it moves." (`DD-20261205-4a3p`) |
| `IO-20261204-h318` | "Each member, and what it spells of the proposal" lists title, records, retires | adds "- moves: each edge of a standing record the proposal moves, …" (`IO-20261205-1dbe`) |
| `IO-20261204-f7p1` | "proposal-file = keywords 1*(record / retirement)" | "proposal-file = keywords 1*(record / retirement / move)" (`IO-20261205-825k`) |
| `IO-20261204-fkka` | "What the file does not name stays as the proposal holds it." stands; "- removal: removes that record from the proposal, or, where the proposal retires that record, that retirement." | "…, or, where it moves edges of that record, those moves." (`IO-20261205-qk7r`) |
| `IO-20261204-f3ky` | "review-file = keywords *entry *retired" | "review-file = keywords *entry *retired *moved" (`IO-20261205-3y5e`) |
| `UC-20261204-14yg §2` | "The agent _finds what the proposal changes_, validating that the proposal holds each successor drafted." | "… holds each successor drafted and each move of an edge given." (`UC-20261205-4thk`) |
| `UC-20261204-hq4t`, success guarantee | "every record it supersedes is superseded and every record it retires is retired, in one record change." | "every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change." (`UC-20261205-h9yd`) |
| `UC-20261204-j5a3 §6`, `UC-20261204-jaef §5`, `UC-20261204-j3qn §5`, `UC-20261204-j36c §4` | "The agent proposes the record, with each successor drafted at 5." (and the like) | "The agent _sends the proposal_." (`UC-20261205-1hf3`, `-f51k`, `-dtxd`, `-75td`; Revise's: "…, revised.") |
| the four success guarantees | "… with a successor proposed for each record it changes." | "… with a successor proposed for each record it changes, and each edge it moves." (Revise: "they change, and each edge they move") |

Every other hit stands; the records it is in are below.

## The edges this proposal moves (37 edges of 20 records, `moves.json`)

Each takes no successor. Each edge moves to the one successor of the record it names, keeping its sections: each successor carries what the record rests on under the same sections, and is of its predecessor's category. None of the 20 names a record superseded here in its text, so no link is rewritten (and none of their texts holds a link yet).

| Record | Edge, and what it rests on | Verdict |
|---|---|---|
| `ADR-20261203-t91j: Write each record change to the records database under a version of its own` | Context cites m6dh §Consequences, w8q6 §Decision | Rests on successors replacing records that hold invalidated sentences, and on each record and status change carrying its time: both carried. |
| `ADR-20261203-tjg9: Each term and each bounded context is a record of its own` | Context cites m6dh §Decision | "Every change to an accepted record is a new record that supersedes it": a redefinition changes what a term says, so `s1v8 §Decision` carries it. |
| `ADR-20261204-15qf: Hold each proposal as a node …` | Context cites w8q6 §Decision; Consequences cites w8q6 §Consequences | Status-change nodes and times: carried word for word. (How it holds a move of an edge: Also open.) |
| `BR-20261204-425a: One status change per record per record change` | cites the proposal's data description §v4 | "No record is retired twice": v4 carried word for word. |
| `BR-20261204-66qx: A record a revision removes from its proposal is abandoned` | cites the revision file | Its removal of a record: carried; a removal also removes moves, which abandons no record. |
| `BR-20261204-69jk: A proposal has a title` | cites the proposal data description §v1, the proposal file and the review file | The title and its lines: carried. |
| `IO-20261204-gcr3: The service answers a proposal …` | cites the proposal file and the JSON | The handles drawn: carried; a move names its successor by a handle the answer gives. |
| `ADR-20261203-r04a`, `ADR-20261203-tjg9`, `ADR-20261204-15qf`, `ADR-20261204-2p6t`, `BR-20261203-5x6q`, `BR-20261203-5ybq`, `BR-20261203-6c5x`, `DD-20261204-6wqv`, `DD-20261204-9p6y`, `IO-20261203-c0yv`, `IO-20261203-t2t9`, `IO-20261203-tjhx` | use Edge | The term keeps its meaning: `UL-20261205-6e7v` says what the records database holds from one thing to another, as before, without "link". (6wqv's "links" and 15qf's title stay, for later.) |
| `UC-20261203-4y25: Draft a record in its category's form` | 1 cites the three text forms | Each category's form: carried, with each edge in double brackets. |
| `UC-20261204-h940: Review a proposal` | 2 calls Validate; 3 cites the review file and the proposal reply; 3a1 calls Find; 4 calls Agree; 4a calls Revise | Called and shown whole; the moves come through the reply and the review file. |
| `UC-20261204-hdbh: Change the standing records` | 1 calls Create; var 1 calls Supersede and Retire; 2b1 calls Agree | Called whole. |

Following the edges on past the 20 (Find §4) finds nothing more: none changes what it says.

## Examined, no edge to a record superseded here

| Record | Why it stands |
|---|---|
| `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another` | An edge names one record; edges of an open proposal do not move, and its §4, §5 refuse the agreement, which decision 5 restates. |
| `UC-20261204-hq4t §5c, §6, §6a: Agree to a proposal` (its successor keeps them word for word) | §5c refuses a proposal whose edge names a record no longer standing, as decision 5 says; §6 gives what still has an edge to a superseded or retired record after the move: open proposals, and standing records the proposal did not move. |
| `BR-20261203-5ybq`, `BR-20261203-6c5x`, `BR-20261203-fkvg`, `BR-20261203-8rrx`, `BR-20261203-r6hv` | Checked on the records a change writes, against the records their edges name. A move into a category the record may not point to never happens: Find 8b gives that record a successor. |
| `ADR-20261204-15qf` | Its edges move (above); "a proposal's records have edges only to standing records and one another" and "the first agreed to wins" hold. "each of its moves one more write rule" means a status move (below). |
| `ADR-20261015-engp: A plan keeps the citations it was written with` | About plans; a plan's citations never move. |
| `UL-20261203-40yg: Edge`, `UL-20261015-aycy: Citation`, `UL-20261015-hw61: Sweep`, `UL-20261028-wm45: Record name`, `UL-20261028-tk52: Reference` | Hold. A sweep still carries a change to citations outside the records. |
| `UL-20261015-sc9n: Superseded`, `UL-20261015-t5vd: Retired`, `UL-20261128-x9mt: Abandoned` | "Its text stands as written": a withdrawn or abandoned record's edges never move. |
| `UL-20261026-3m08: Identifier` | "every citation of it carry it": a moved citation cites the successor. |
| `UL-20261015-yr9q: Clarification` | A move keeps what a record says, and is no edit of its wording at the record keeper's decision. |
| `UL-20261202-vjda: Version`, `UL-20261202-x1rd: Record change` | "shared by every record and status change in it": a move of an edge is also written at the version that accepts; narrower, not untrue. |
| `ADR-20261203-tjg9` | "a term that moves to another bounded context is superseded": moving a term is a change to what it says; a term whose bounded context is superseded has its edge moved. |
| `DD-20261204-6wqv`, `DD-20261204-9p6y`, `DD-20261204-7vs1`, `ADR-20261204-3ayh` | Hold: a move of an edge uses an edge as 6wqv gives it, and a revision sends a move as it sends a record, its smallest unique representation. |
| `IO-20261203-t2t9`, `IO-20261203-tjhx` | Hold; an import in a Lean block is in Also open. |
| `UI-20261203-4prr`, `UI-20261203-0r5b`, `UI-20261203-nv78` | Their citations are of replies, written as `EX-1 §2: …` is. |
| `UC-20261204-h6dt: Abandon a proposal` | No sentence about edges; abandoning a proposal drops its moves with it. |

## Candidate words awaiting agreement

- **"move an edge", "the move of an edge"**: the record keeper's words ("The move of edges reaches standing records only", "The version that moves an edge"). "Move" already names a status's change in `BR-20261203-kn0t` ("its status moves to Accepted", "refuse the move") and `ADR-20261204-15qf` ("each of its moves one more write rule"), so the records here always write "move of an edge" or "an edge moves", never "a move" alone.
- **"what an accepted record says"**: in the title and §Decision of `ADR-20261205-s1v8` and in `ADR-20261205-w0s5`, over "every change to an accepted record but the move of an edge".
- **"supersedes with two or more successors"** for the record keeper's "split": the records here write the former, since "split" is no term.
- **"where the text cites it"**, for an edge's occurrence in a record's text (the record keeper's words, 2026-12-05); **"in double brackets"** for how it is written; **"joined to"** for a node's edge to its record in `ADR-20261205-70qm`, over "linked from".
- **`cited`**, the grammar rule of `IO-20261205-azj6` for an edge where the text cites it (`edge` is the record-in-a-file grammar's rule for a drawer line).
- **"Moved edges"**: the heading under which the reply that shows a proposal lists the moves of edges.
- **`Move`** as the heading word of a move of an edge in the proposal, revision and review files, beside `Retire` and `Remove`; and **"to"** in `:CITES: EX-3 §4 from 2 to ?renew §5`.
- **`EdgeMove`**, the data description's type name, and the JSON members `moves`, `edge`, `successor`.
- Titles: `A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`; `A proposal is its title, the records it proposes, the records it would retire and the edges it moves`; the new titles of the JSON, proposal file, revision file and review file records; `The reply that tells the record keeper a proposal lacks a successor or the move of an edge`; `Move each edge that says what a record rests on to the successor of the record it names, in place`; `Every change to what an accepted record says supersedes it`; `Keep the history of the records as the time each record was written and a node for each status change and each move of an edge`; `A record's text cites each of its edges without the record name of the record it names`; `An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets`; the migration's new title ("rewrite its citations as edges in double brackets").

## To confirm at the reading (agreeing to the records as drafted confirms them)

- **One decision record and a successor of m6dh**, rather than the move written into m6dh's successor.
- **m6dh's successor is about what a record says**, and is retitled; a move keeps what the record says, since the successor carries what it rests on.
- **The move is made at the version that accepts the proposal**, in its one record change (decision 1, "when a record is superseded").
- **A move node keeps the earlier text where the record cites the edge**, not the record's whole text; a read as of an earlier point undoes the moves after it, latest first.
- **A successor none of whose sections carries what the record rests on** gives the citing record a successor (Find 8b, `712e`), as a split does: the edge cannot move to it.
- **An edge's form in the text**: `[[EX-12 §2]]`, shown as `[[EX-12 §2][EX-12 §2: Renew a loan]]`.
- **Each caller keeps where it goes back to** when `Send a proposal` fails (Create 3, 4; Supersede 2, 3; Retire 2, 4; Revise 1 after validating, 2), and `Send a proposal` holds the refusal and what the agent tells the record keeper; `Send a proposal` 2a2 names the record for Revise too, which then validates.
- **"What a record's text cites in double brackets is one of the record's edges"**, the record keeper's "having a link in a record's text means having an edge", without "link" (no new term).
- **The forms of a move of an edge**: in JSON `{"record", "edge", "successor", "sections"}`; in the proposal file a `* Move` heading with a drawer of `<edge as it stands> to <successor> [sections]`; in a revision file a `* Move` heading replaces every move of that record's edges; in the review file one `- <KIND> <edge> to <identifier> [sections]` line each.
- **One reply for a missing successor and a missing move of an edge**, retitled, rather than a reply of its own.
- **Validation refuses only a missing move**, not one held to other sections than the agent finds again.
- **The records keep the citation form they are written in.** The records here write citations as the standing records do; the form of an edge in the text does not stand until this proposal does, and the migration rewrites every existing citation.

## The walk of the effect graph

2026-12-05, on the standing store (4790), with `recs-db --json cited-by ID --all`, standing records only, every edge but supersede, for each of the 24 records superseded here; the generator repeats it and writes `moves.json` (37 edges, 20 records). Each was read and given a verdict above. No record found holds a sentence the decisions invalidate, but the 24. No proposed record is open. The 13 identifiers of the first pass were also searched for in the text of every standing record: none names one.

Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/` and `rework.org`, and against the standing store in the generator: none was used.

## Dry run

Run 2026-12-05 on a fresh throwaway store in the session's scratchpad. The standing store (port 4790) was only read, and given `check form`.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). Served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`. Each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797`.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`, `uc-every-edge.json`, `uc-supersede-retire.json`, `uc-find-repoints.json`, `adr-proposal-edges.json` (not `ul-lineage`, not `edge-lineage`). Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (8 lines) then matched the standing store's, byte for byte.
- **This draft (28 records):** `check form` exit 0, propose exit 0, accept exit 0.

```
== check citations before: exit 1 (8 lines), identical to 4790
== check citations after: exit 1 (44 lines)
   7 of the 8 lines before, unchanged
   gone: ADR-20261026-y9zt (superseded here; its successor has no edge to ADR-20261015-nz3v)
   37 new lines: exactly the 37 edges of moves.json, each an edge of a standing record naming a record superseded here
== projections after: 52 lines differ from 4790: the 24 superseded records gone, the 28 records of this draft in
```

What the dry run shows: the 28 records pass every write rule on the standing store as replayed, and are accepted; the edges that move are exactly those of `moves.json`. What it cannot show: the service does not yet move edges, record a move of an edge, rewrite the text where it cites an edge, or read as of a version through moves, so the 37 edges stay on the superseded records; nor can a proposal yet carry its moves of edges (the service reads no `moves` member), so `moves.json` is not sent and `check citations` reports them. Under the decision, the version that accepts this proposal moves them, and `check citations` would read the 7 lines it read before. Nor can it show an edge in double brackets, which no standing record holds until the migration.

The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.
