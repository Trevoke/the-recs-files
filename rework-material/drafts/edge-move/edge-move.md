# Proposal: move each edge that says what a record rests on to the successor, in place (draft)

Draft, 2026-12-05, of one decision with its consequences (record keeper, 2026-12-05, `rework.org` line 60, commits c21cd4b, 5673529, 5b0c5a1, 08ba18c, 01d920f, 3b2adc8): "There is no lineage: when a record is superseded, each edge that says what another record rests on (cites, uses, calls, imports, belongs-to) is changed to the correct edge, to the successor and the sections that carry what it rests on (`BR-20261204-8qcq`), and the record that holds the edge takes no successor for that". It replaces `../edge-lineage/` (bb407b0), drafted under the 2026-12-04 lineage decisions, which the 2026-12-05 decisions replace; the term Lineage (`../ul-lineage/`) is withdrawn and nothing here uses it.

Nothing here stands: the records are in `edge-move.json`, proposed and accepted only on a throwaway store. `edge-move-generator.py` wrote them from the standing store of 2026-12-05 (`recs-db --json show` of each record it supersedes), with the form reader `parts.py` from `../ul-four-terms/`, and wrote `moves.json`. `recs-db check form edge-move.json` against the standing store (port 4790): "The change would be applied; nothing was written." (exit 0).

**Drafted under the rule it carries.** A standing record with an edge to a record this proposal supersedes takes no successor for that edge: the edge moves, in place, when the proposal is accepted. `moves.json` lists the 22 edges of 15 standing records that move, each from the record it names to the successor and sections it moves to; each was read and given a verdict below. Under the rule it replaces (`UC-20261204-zh3z §7: Find what a proposal changes`, "updating that edge at the least"), those 15 would each have taken a successor.

## Reading guide

- `edge-move.json`: 16 records: 3 new (an architectural decision, an I/O format, a business rule) and 13 successors (4 ADR, 5 IO, 1 BR, 1 UC, 2 UI).
- `moves.json`: each edge, but a supersede edge, of a standing record outside this proposal to a record superseded here: the record, its part, the kind of edge, the record and sections it names, and the successor and sections it moves to.
- This file: what is open, what became of each record of the superseded draft, each record and why, the invalidated sentences, the edges moved, the records examined and left as they are, the candidate words, what to confirm, the walk, the dry run.

## Open

### A question: does a proposal hold each edge it moves?

We are in `UC-20261204-j5a3 §5, §6: Create a proposal`.
- §5: the agent finds what the proposal changes
- §6: the agent proposes the record, with each successor drafted at 5

and in `UC-20261204-hq4t §2, §4, §5: Agree to a proposal`.
- §2: the agent shows the record keeper the proposal, with each sentence it invalidates and its replacement
- §4: the agent validates the proposal against the standing records
- §5: the recs files accept the proposal whole

`UC-20261205-wa17 §8: Find what a proposal changes` (drafted here)
- §8: for each edge of a standing record to a record the proposal supersedes, the agent gives the successor and the sections of it that the edge moves to

`DD-20261204-d1p2: A proposal is its title, the records it proposes and the records it would retire`

`UC-20261204-14yg §2: Validate a proposal against the standing records`
- §2: the agent finds what the proposal changes, validating that the proposal holds each successor drafted

The situation: the sections an edge moves to are the agent's judgement, made when it finds what the proposal changes; the edge moves at the acceptance. No record says where that judgement is held in between, or whether the record keeper is shown it.

The one where the refusal moves to step 5
Mara's standing use case `EX-5: Return a book` has, at its step 2, an edge citing step 4 of `EX-3: Renew a loan`, which refuses a reserved book.
1. On 6 December Ola creates a proposal that supersedes `EX-3: Renew a loan` with `EX-9: Renew a loan`, which refuses a reserved book at its step 5; its step 4 now sets the due date.
2. The agent finds that the edge of step 2 of `EX-5: Return a book` moves to step 5 of `EX-9: Renew a loan`.
3. On 7 December Ola reviews the proposal.
4. Ola agrees to it.
5. The recs files accept the proposal and move the edge.

Under the proposal holding each edge it moves (recommended):
1. The proposal file and the JSON sent hold "`EX-5` step 2 cites `EX-3` step 4: moves to `EX-9` step 5".
3. The reply that shows a proposal and the review file list that move.
4. Validating the proposal finds each move again and refuses a proposal that lacks one.
5. The service moves the edge as the proposal holds it.
The records that take successors for it: `DD-20261204-d1p2` (and a data description of a move), `IO-20261204-h318`, `IO-20261204-f7p1`, `IO-20261204-fkka`, `IO-20261205-3y5e` (drafted here), `UI-20261205-fkzc` and `UI-20261205-6ae8` (drafted here: a line for the moves, and a reply for a missing move), `UC-20261204-14yg` §2, and the four use cases that propose, at the step that proposes "with each successor drafted"; `UC-20261204-hq4t`'s success guarantee gains the moves.

Under the proposal not holding them:
1. The proposal holds only `EX-9: Renew a loan`.
3. Ola is shown nothing of the edge of `EX-5: Return a book`.
5. Either the service moves the edge to step 4 of `EX-9: Renew a loan`, which now sets the due date, or the agent finds the moves again and sends them with the acceptance, which Ola never saw.

Question: at step 1, does the proposal hold each edge it moves, so that Ola is shown it at step 3 and the acceptance at step 5 moves the edge as Ola agreed to?

Until it is answered, none of the records it names is drafted beyond what the decisions settle: `IO-20261205-3y5e`, `UI-20261205-fkzc` and `UI-20261205-6ae8` carry only the changes the decisions make, and the rest are not drafted.

### Also open (one line each; not framed)

- Whether the use cases that propose list the new write rule `BR-20261205-0f6c: A record's text links only to a record it has an edge to` (candidate title): the question framed in `../edge-lineage/edge-lineage.md`, "do the use cases that propose list the new write rule?", carried unanswered.
- A standing record that comes to have an edge to a record the proposal supersedes after the proposal is made (another proposal agreed first): which move it takes at the acceptance. Under the recommended answer above, validating at `Agree to a proposal §4` finds the move missing and the proposal is revised.
- Until the one-time migration, a standing record's text holds plain citations, not links: an edge's move then has no link to rewrite, and the text keeps the record it was written with until the migration writes each link from its edge as it then stands. None of the 15 records whose edges this proposal moves names a record superseded here in its text.
- An imports edge's text is an import inside a data description's Lean block, in which `IO-20261205-azj6` reads no link: how the move of an imports edge rewrites it.
- `UL-20261015-aycy: Citation` reads "A reference to a record by its record name"; a citation in a record's text is now a link with no record name, shown with one (carried from the superseded draft).
- `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`'s examples name real titles in quotes, where examples now name only made-up records (carried).
- Outside the records: under the decision, `recs-db check citations` should report no edge of a standing record to a superseded record once the service moves edges; until then it reports each edge this proposal moves (dry run). Plan work, with the move node of `ADR-20261205-70qm` and the reads as of a version.

## What became of the superseded draft's 18 records

| Superseded draft (bb407b0) | Here | Why |
|---|---|---|
| `ADR-20261204-zjy3` (edges read a lineage) | `ADR-20261205-rpn5`, new | The decision is now the move. |
| `ADR-20261204-12he` (m6dh) | `ADR-20261205-s1v8` | Now the move changes an accepted record in place, so §Decision and §Consequences change, and the title (below). |
| `ADR-20261204-8nzg` (y9zt) | `ADR-20261205-fpbt` | The link without a record name stands; recs-db fills in the record name of the record the link names, no lineage. |
| `ADR-20261204-2xmd` (19gr) | `ADR-20261205-w0s5` | As before, and "every change to what an accepted record says". |
| `IO-20261204-pha8` (link) | `IO-20261205-azj6`, new | Shown with the record name of the record it names; the service rewrites it when it moves the edge. |
| `IO-20261204-e5jb`, `-e0xh`, `-4953`, `-y7s2`, `-c32f` | `IO-20261205-t426`, `-b6ym`, `-nka4`, `-5j1p`, `-3y5e` | The same changes. |
| `BR-20261204-pgmm` (write rule) | `BR-20261205-0f6c`, new | The same rule; it still stands (2026-12-05). |
| `BR-20261204-k9je` (5x6q) | dropped | An edge names one record again; the rule holds as written, and decision 5 restates its §4, §5. |
| `BR-20261204-1v61` (8qcq) | `BR-20261205-712e` | The rule now says the edge moves, and when a successor is drafted instead. |
| `UC-20261204-xvap` (Find) | `UC-20261205-wa17` | §7, §8 and the extensions follow the move; no list of records examined and left unchanged. |
| `UC-20261204-9vx9` (Agree) | dropped | Its sentences hold: an edge names one record. Whether its success guarantee gains the moves is the question above. |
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
bounded context it belongs to; each citation in a record's text is a link
with an edge beside it. The records are read as they stand far more often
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
rests on, and rewrite the link its edge carries in the record's text, in
place, at the version that accepts the proposal. That version records where
each edge it moves pointed before, and the text of each link it rewrites. A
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

A record of an open proposal keeps each edge it was written with, and
agreeing to the proposal is refused while one names a record that no longer
stands; the proposal is revised against the successor.
```

### Its consequences, record by record

| Superseded | Successor | Why it takes one |
|---|---|---|
| `ADR-20261203-m6dh: Every change to an accepted record supersedes it` | `ADR-20261205-s1v8: Every change to what an accepted record says supersedes it` (candidate title) | Its §Decision "never edit an accepted record" and §Consequences "An accepted record never changes once written, and its status is the only thing about it that changes", "a citation of one reads as it did when it was written" and "a citation the sweep repoints … is replaced by a successor" are untrue once an edge and its link move in place. §Context is kept word for word. A move keeps what a record says, since the successor carries what it rests on; so the decision is now about what a record says. |
| `ADR-20261203-w8q6: Keep the history of the records as the time each record was written and a node for each status change` | `ADR-20261205-70qm: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge` (candidate title) | §Context "An accepted record never changes once written … each is written with its record and changes only with it" is untrue. The decision "the version that moves an edge records where it pointed before" is history: a node for each move of an edge, linked from the record that holds it, with the record and sections it named before, the text of the link rewritten, and the time; a read as of an earlier point undoes the moves after it. Cites `ADR-20261205-rpn5 §Decision`. |
| `ADR-20261026-y9zt: A record refers to another record by an org link to its file` | `ADR-20261205-fpbt: A record cites another record in its text by a link without its record name` (candidate title) | "A citation in a record's text is a link that holds no record name" (2026-12-04, standing). recs-db fills in the record name of the record the link names. It does not cite the move decision (the move decision cites it). It drops y9zt's edge to `ADR-20261015-nz3v`, which y9zt's example link cited only as a sample. |
| `ADR-20261204-19gr: Migrate the records once: …` | `ADR-20261205-w0s5: Migrate the records once: renumber each record, rewrite its citations as links and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` (candidate title) | The migration rewrites every existing citation as a link, in place (2026-12-04, standing); its list of in-place changes gains it; "After it, every change to an accepted record supersedes it" becomes "every change to what an accepted record says". Cites `ADR-20261205-fpbt §Decision`. |
| — | `IO-20261205-azj6: A link in a record's text is the handle or identifier of the record it cites and the sections it means, in double brackets` (candidate title) | New. The link's grammar; recs-db shows it with the citation of the record it names, the text as it stood at the version read; the service rewrites it when it moves the edge it carries. Cites `IO-20261203-c0yv`, `IO-20261203-tjhx`, `ADR-20261205-fpbt §Decision`, `ADR-20261205-rpn5 §Decision`. |
| `IO-20261203-e2xj`, `IO-20261203-f1t3`, `IO-20261203-cmbh` (the three text forms) | `IO-20261205-t426`, `IO-20261205-b6ym`, `IO-20261205-nka4` (same titles) | Each says a citation in the text is a link, as the link record gives it; the use case form's "Business rules" sentence says each citation is a link and a CITES edge. |
| `IO-20261204-gd6k: A record in a file is …` | `IO-20261205-5j1p` (same title) | Its `text` part says each citation in it is a link, its grammar names the link record, and its references to the text forms go to their successors. |
| `IO-20261204-f3ky: A review file holds …` | `IO-20261205-3y5e` (same title) | Each link in a record's text is shown as the link record gives. The question above may add the moves. |
| — | `BR-20261205-0f6c: A record's text links only to a record it has an edge to` (candidate title) | New. The write rule (2026-12-04, standing). |
| `BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on` | `BR-20261205-712e` (same title) | Its rule spoke only of a successor drafted for the citing record; now an edge to a record superseded with one successor moves, and a successor is drafted where the record is retired, superseded by two or more, by one of a category the record's category does not point to, or by one none of whose sections carries it. Examples 1 and 3 now end in a move and no successor; 2 and 4 are kept word for word. |
| `UC-20261204-zh3z: Find what a proposal changes` | `UC-20261205-wa17` (same title) | §7 drafted a successor for every record with an edge to a superseded record. Now §7 drafts one for an invalidated sentence and for an edge to a retired record; new §8 gives each edge's move; 8a (two or more successors: the agent says none, one or several, and drafts a successor), 8b (a category not pointed to, or no section carries it: a successor), 8c (was 7a: the record keeper says). Shared by Create, Revise, Supersede, Retire, Validate and Review, so it is the one place the move is written. Cites `BR-20261205-712e` from 7 and 8. |
| `UI-20261204-jcbd: The reply that shows a proposal` | `UI-20261205-fkzc` (same title) | Its first example's "`EX-15: Withdraw a book` changes only its edge to" a record the proposal supersedes with one successor; that edge now moves and `EX-15` takes no successor. The example now retires `EX-16: Print a receipt for every loan`, and `EX-15` changes only its edge to it. Its rule lines are kept. |
| `UI-20261204-2fg0: The reply that tells the record keeper a record the proposal changes has no successor` | `UI-20261205-6ae8` (same title) | Its second paragraph covered any record changed only through its edge; it now covers an edge to a record the proposal retires, or to a record it supersedes that the edge cannot move to. Its example becomes a retirement. |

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
| `ADR-20261026-y9zt §Decision` | "We will refer to a record, wherever another record refers to it, by an org link to its file, … the link's description its identifier, the section where one is meant, and its title" | `ADR-20261205-fpbt §Decision`: "We will write each citation in a record's text as an org link that holds the identifier of the record it names and the sections it means, and no title, and recs-db will fill in the record name of that record wherever it shows the text. A record's text links only to a record it has an edge to." |
| `ADR-20261204-19gr §Context` | "Every change to an accepted record supersedes it, and every version comes through the clock node." | "Each citation in a record's text held the record name it was written with. Every change to what an accepted record says supersedes it, …" (`ADR-20261205-w0s5`) |
| `ADR-20261204-19gr §Decision` | "renumbers every record in place, replacing each old identifier in the records' text and fields with its new one, links each" | "… with its new one, rewrites each citation in the records' text as a link that holds no record name, links each" |
| `ADR-20261204-19gr §Consequences` | "when it renumbers them, when it links each term"; "After it, every change to an accepted record supersedes it"; "its text as it held the old identifiers is not kept" | "when it renumbers them, when it rewrites their citations as links, when it links each term"; "After it, every change to what an accepted record says supersedes it"; "its text as it held the old identifiers and record names is not kept" |
| `IO-20261203-e2xj` | "\"Business rules\" is text only: the citations it shows are CITES edges, written in the record's edges." | "… each citation it shows is a link, and a CITES edge written in the record's edges." (`IO-20261205-t426`; each of the three text forms also gains "A citation in the text is a link, as IO-20261205-azj6 gives it.") |
| `IO-20261204-f3ky` | "- entry: … with its text as the records database holds it." | "… with its text as the records database holds it, each link in it shown as IO-20261205-azj6 gives." (`IO-20261205-3y5e`) |
| `BR-20261204-8qcq` | "Rule: A successor drafted for a record that has an edge to a record the proposal supersedes or retires has that edge instead to each successor …" | "Rule: An edge of a standing record to a record the proposal supersedes with one successor moves to that successor, naming the successor's sections that carry what the record rests on, read against that successor. A successor drafted for a record whose edge names a record the proposal retires, or supersedes with two or more successors, with a successor of a category the record's category does not point to, or with a successor none of whose sections carries what the record rests on, has that edge instead to each successor that carries it, naming the sections that carry it; where no successor carries it, the successor drafted has no such edge." (`BR-20261205-712e`) |
| `BR-20261204-8qcq §1, §3` | "When the agent drafts the successor of `EX-5: Return a book` / Then its step 2 cites step 5 of `EX-9: Renew a loan`" (and §3, "Then its step 1 uses `EX-13: Loan`") | "When the agent finds what Ola's proposal changes / Then the edge of step 2 of `EX-5: Return a book` moves to step 5 of `EX-9: Renew a loan`, and `EX-5: Return a book` takes no successor" (and §3, the use of step 1 moves to `EX-13: Loan`) |
| `UC-20261204-zh3z §7` | "… the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least, and for each record that holds an invalidated sentence." | "7. … the agent drafts a successor for each record that holds an invalidated sentence, and for each record that has an edge to a record the proposal retires, without that edge." "8. For each edge of a standing record to a record the proposal supersedes, the agent gives the successor and the sections of it that the edge moves to: those that carry what the record rests on." with 8a, 8b, 8c (`UC-20261205-wa17`) |
| `UI-20261204-jcbd` | "`EX-15: Withdraw a book` changes only its edge to `EX-12: The reply that tells a librarian a book is no longer on the shelf`." | "`EX-15: Withdraw a book` changes only its edge to `EX-16: Print a receipt for every loan`.", the example now retiring `EX-16` (`UI-20261205-fkzc`) |
| `UI-20261204-2fg0` | "Where the proposal changes the record only through its edge, the reply names …"; "This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it." | "Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names …"; "This proposal retires `EX-7: Pay a fine`, …" (`UI-20261205-6ae8`) |

Every other hit stands; the records it is in are below.

## The edges this proposal moves (22 edges of 15 records, `moves.json`)

Each takes no successor. Each edge moves to the one successor of the record it names, keeping its sections: each successor carries what the record rests on under the same sections, and is of its predecessor's category. None of the 15 names a record superseded here in its text, so no link is rewritten (and none of their texts holds a link yet).

| Record | Edge, and what it rests on | Verdict |
|---|---|---|
| `ADR-20261203-t91j: Write each record change to the records database under a version of its own` | Context cites m6dh §Consequences, w8q6 §Decision | Rests on successors replacing records that hold invalidated sentences, and on each record and status change carrying its time: both carried. |
| `ADR-20261203-tjg9: Each term and each bounded context is a record of its own` | Context cites m6dh §Decision | "Every change to an accepted record is a new record that supersedes it": a redefinition changes what a term says, so `s1v8 §Decision` carries it. |
| `ADR-20261204-15qf: Hold each proposal as a node …` | Context cites w8q6 §Decision; Consequences cites w8q6 §Consequences | Status-change nodes and times: carried word for word. |
| `BR-20261204-69jk: A proposal has a title` | cites the review file | The title line: carried. |
| `IO-20261204-f7p1`, `IO-20261204-fkka`, `IO-20261204-h318` | cite the record-in-a-file record | Its grammar of a record: carried, with the link. |
| `UC-20261203-4y25: Draft a record in its category's form` | 1 cites the three text forms | Each category's form: carried, with the link. |
| `UC-20261204-14yg: Validate a proposal against the standing records` | 2 calls Find; 2a1 cites the no-successor reply | Calls it whole; 2a1 names a record the proposal changes that lacks its successor, which `6ae8` still covers. Whether it validates the moves is the question above. |
| `UC-20261204-h940: Review a proposal` | 3 cites the review file and the proposal reply; 3a1 calls Find | Shows the proposal as those give it. |
| `UC-20261204-hq4t: Agree to a proposal` | 2 cites the proposal reply | As above. |
| `UC-20261204-j36c: Revise a proposal`, `UC-20261204-j3qn: Retire an accepted record`, `UC-20261204-j5a3: Create a proposal`, `UC-20261204-jaef: Supersede an accepted record` | call Find | Called whole; "a successor proposed for each record it changes" holds. Whether they propose each move is the question above. |

Following the edges on past the 15 (Find §4) finds nothing more: none changes what it says.

## Examined, no edge to a record superseded here

| Record | Why it stands |
|---|---|
| `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another` | An edge names one record; edges of an open proposal do not move, and its §4, §5 refuse the agreement, which decision 5 restates. |
| `UC-20261204-hq4t §5c, §6, §6a: Agree to a proposal` | §5c refuses a proposal whose edge names a record no longer standing, as decision 5 says; §6 gives what still has an edge to a superseded or retired record after the move: open proposals, and standing records the proposal did not move. |
| `BR-20261203-5ybq`, `BR-20261203-6c5x`, `BR-20261203-fkvg`, `BR-20261203-8rrx`, `BR-20261203-r6hv` | Checked on the records a change writes, against the records their edges name. A move into a category the record may not point to never happens: Find 8b gives that record a successor. |
| `ADR-20261204-15qf` | Its edges move (above); "a proposal's records have edges only to standing records and one another" and "the first agreed to wins" hold. "each of its moves one more write rule" means a status move (below). |
| `ADR-20261015-engp: A plan keeps the citations it was written with` | About plans; a plan's citations never move. |
| `UL-20261203-40yg: Edge`, `UL-20261015-aycy: Citation`, `UL-20261015-hw61: Sweep`, `UL-20261028-wm45: Record name`, `UL-20261028-tk52: Reference` | Hold. A sweep still carries a change to citations outside the records. |
| `UL-20261015-sc9n: Superseded`, `UL-20261015-t5vd: Retired`, `UL-20261128-x9mt: Abandoned` | "Its text stands as written": a withdrawn or abandoned record's edges never move. |
| `UL-20261026-3m08: Identifier` | "every citation of it carry it": a moved citation cites the successor. |
| `UL-20261015-yr9q: Clarification` | A move keeps what a record says, and is no edit of its wording at the record keeper's decision. |
| `UL-20261202-vjda: Version`, `UL-20261202-x1rd: Record change` | "shared by every record and status change in it": a move of an edge is also written at the version that accepts; narrower, not untrue. |
| `ADR-20261203-tjg9` | "a term that moves to another bounded context is superseded": moving a term is a change to what it says; a term whose bounded context is superseded has its edge moved. |
| `DD-20261204-6wqv`, `DD-20261204-d1p2`, `IO-20261204-gcr3`, `ADR-20261204-3ayh` | Hold as they are; the question above decides whether the proposal's data gains its moves. |
| `IO-20261203-t2t9`, `IO-20261203-tjhx` | Hold; an import in a Lean block is in Also open. |
| `UI-20261203-4prr`, `UI-20261203-0r5b`, `UI-20261203-nv78` | Their citations are of replies, written as `EX-1 §2: …` is. |
| `UC-20261204-h6dt: Abandon a proposal`, `UC-20261204-hdbh: Change the standing records` | No sentence about edges; hdbh calls Agree whole. |

## Candidate words awaiting agreement

- **"move an edge", "the move of an edge"**: the record keeper's words ("The move of edges reaches standing records only", "The version that moves an edge"). "Move" already names a status's change in `BR-20261203-kn0t` ("its status moves to Accepted", "refuse the move") and `ADR-20261204-15qf` ("each of its moves one more write rule"), so the records here always write "move of an edge" or "an edge moves", never "a move" alone.
- **"the link its edge carries"**: from the record keeper's "the link in the record's text that the edge carries", in `ADR-20261205-rpn5` and `IO-20261205-azj6`.
- **"what an accepted record says"**: in the title and §Decision of `ADR-20261205-s1v8` and in `ADR-20261205-w0s5`, over "every change to an accepted record but the move of an edge".
- **"supersedes with two or more successors"** for the record keeper's "split": the records here write the former, since "split" is no term.
- Titles: `Move each edge that says what a record rests on to the successor of the record it names, in place`; `Every change to what an accepted record says supersedes it`; `Keep the history of the records as the time each record was written and a node for each status change and each move of an edge`; `A record cites another record in its text by a link without its record name`; `A link in a record's text is the handle or identifier of the record it cites and the sections it means, in double brackets`; `A record's text links only to a record it has an edge to`; the migration's new title.

## To confirm at the reading (agreeing to the records as drafted confirms them)

- **One decision record and a successor of m6dh**, rather than the move written into m6dh's successor.
- **m6dh's successor is about what a record says**, and is retitled; a move keeps what the record says, since the successor carries what it rests on.
- **The move is made at the version that accepts the proposal**, in its one record change (decision 1, "when a record is superseded").
- **A move node keeps the link's earlier text**, not the record's whole text; a read as of an earlier point undoes the moves after it, latest first.
- **A successor none of whose sections carries what the record rests on** gives the citing record a successor (Find 8b, `712e`), as a split does: the edge cannot move to it.
- **The link's form**: `[[EX-12 §2]]`, shown as `[[EX-12 §2][EX-12 §2: Renew a loan]]`.
- **The records keep the citation form they are written in.** The records here write citations as the standing records do; the link form does not stand until this proposal does, and the migration rewrites every existing citation.

## The walk of the effect graph

2026-12-05, on the standing store (4790), with `recs-db --json cited-by ID --all`, standing records only, every edge but supersede, for each of the 13 records superseded here; the generator repeats it and writes `moves.json` (22 edges, 15 records). Each was read and given a verdict above. No record found holds a sentence the decision invalidates, but the 13. No proposed record is open. The 13 identifiers were also searched for in the text of every standing record: none names one.

Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/` and `rework.org`, and against the standing store in the generator: none was used.

## Dry run

Run 2026-12-05 on a fresh throwaway store in the session's scratchpad. The standing store (port 4790) was only read, and given `check form`.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). Served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`. Each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797`.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`, `uc-every-edge.json`, `uc-supersede-retire.json`, `uc-find-repoints.json`, `adr-proposal-edges.json` (not `ul-lineage`, not `edge-lineage`). Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (8 lines) then matched the standing store's, byte for byte.
- **This draft (16 records):** `check form` exit 0, propose exit 0, accept exit 0.

```
== check citations before: exit 1 (8 lines), identical to 4790
== check citations after: exit 1 (29 lines)
   7 of the 8 lines before, unchanged
   gone: ADR-20261026-y9zt (superseded here; its successor has no edge to ADR-20261015-nz3v)
   22 new lines: exactly the 22 edges of moves.json, each an edge of a standing record naming a record superseded here
== projections after: 29 lines differ from 4790: the 13 superseded records gone, the 16 records of this draft in
```

What the dry run shows: the 16 records pass every write rule on the standing store as replayed, and are accepted; the edges that move are exactly those of `moves.json`. What it cannot show: the service does not yet move edges, record a move of an edge, rewrite a link, or read as of a version through moves, so the 22 edges stay on the superseded records and `check citations` reports them. Under the decision, the version that accepts this proposal moves them, and `check citations` would read the 7 lines it read before. Nor can it show the link form, which no standing record holds until the migration.

The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.
