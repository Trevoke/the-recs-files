# Proposal: an edge that says what a record rests on reads the lineage of the record it names (superseded draft) (superseded draft)

Draft, 2026-12-04, of one decision with its consequences (record keeper, 2026-12-04, `rework.org` line 60, commits e585988, b1f3bc2, 958e7e8, c172288, 10df538, d305041, 80dffa6): "An edge points at a record's lineage, not at one version of it ... The decision and its consequences in the use cases and replies are one proposal, drafted under the rule it carries". It uses the term proposed in `../ul-lineage/` (`UL-20261204-ftxh: Lineage`, candidate), which goes first. The impact analysis is `analysis.md`, beside this file.

Nothing here stands: the records are in `edge-lineage.json`, proposed and accepted only on a throwaway store. `edge-lineage-generator.py` wrote them from the standing store of 2026-12-04 (`recs-db --json show` of each record it supersedes), with the form reader `parts.py` from `../ul-four-terms/`, and wrote `examined.json`, the records examined. `recs-db check form` of the JSON against the standing store (port 4790) is refused only for the term this proposal uses (`referenced_record_exists`, `UL-20261204-ftxh`, from four records), which does not stand there; on the throwaway store, after the term, it passes.

**Drafted under the rule it carries.** A record with an edge to a record this proposal supersedes is examined, and takes a successor only for a change of its own (the analysis's "made untrue"). The 29 records examined and left unchanged are listed below, each with its reason. Under the rule it replaces, those 29 would each have taken a successor, and theirs in turn.

## Reading guide

- `edge-lineage.json`: 18 records: 3 new (an architectural decision, an I/O format, a business rule) and 15 successors (3 ADR, 5 IO, 2 BR, 2 UC, 2 UI, 1 UL).
- `examined.json`: each standing record with an edge, but a supersede edge, to a record superseded here, with the edge.
- This file: what is open, each record and why, the invalidated sentences and their replacements, the records examined and left unchanged, the candidate words, what to confirm, the dry run.

## Open

### A question: do the use cases that propose list the new write rule?

No use case holds it: the write-rule extensions of the four use cases that send a change list the write rules by citation, and no subfunction they share holds the step that sends it.

`UC-20261204-j5a3 §6b, §6b1: Create a proposal`
- §6b: a write rule refuses the proposal
- §6b1: the agent tells the record keeper each rule that refused it and what it found; back to 4

The same extension is `UC-20261204-j36c §4b, §4b1: Revise a proposal`, `UC-20261204-jaef §5b, §5b1: Supersede an accepted record` and `UC-20261204-j3qn §5b, §5b1: Retire an accepted record`; each §…b1 lists `BR-20261203-fkvg: No citation joins a missing record or section`, `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another` and the others.

`BR-20261204-pgmm: A record's text links only to a record it has an edge to` (candidate title), proposed here, is a write rule like those.

The situation: the write rule is new, and the lists that name the write rules a proposal can break are written into four use cases, not one subfunction. `BR-20261204-3wbe: A term belongs to one bounded context` is a write rule that no use case lists.

The one where Ola's step links to a rule it has no edge to
Ola's draft use case `EX-20: Lend a book` has, at its step 2, the text "as [[EX-3]] says", and no edge to `EX-3: A reserved book is not renewed`.
1. Ola creates a proposal of `EX-20: Lend a book`.
2. The recs files refuse the proposal with the new write rule.
3. The agent tells Ola the rule that refused it, and that step 2 links to `EX-3: A reserved book is not renewed` with no edge to it; back to 4.

Under the lists left as they are (recommended, and drafted): step 3 is reached through `Create a proposal §6b`, whose list does not name the new rule; no use case takes a successor.

Under the lists naming it: step 3 is the same, and `Create a proposal`, `Revise a proposal`, `Supersede an accepted record` and `Retire an accepted record` each take a successor that adds the new rule to its list, the same clause in four use cases.

Question: at step 3, is the refusal reached through a list that names the new rule, so that four use cases take successors in this proposal?

### Also open (one line each; not framed)

- `UL-20261015-aycy: Citation` reads "A reference to a record by its record name"; a citation in a record's text is now a link that holds no record name, shown with one. Left unchanged (below): a citation is what is read, and the record name is filled in where it is shown.
- `ADR-20261026-y9zt: A record refers to another record by an org link to its file` is superseded here; its consequences about files, property drawers and renaming a file are about the records before the records database, and its successor carries none of them.
- `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`'s examples name real titles ("Only standing records count in a decision") in quotes, where examples now name only made-up records; its successor carries them as written.
- `IO-20261204-gd6k`'s example "The last day on which a ?quote can be accepted." writes a handle in a term's text, not a link; its successor carries it as written.
- Outside the records: `recs-db check citations` reports a record whose edge names a superseded record; under the decision it should report only an edge whose lineage has no standing record or whose standing record lacks a section it names (analysis, Realization). Plan work.

## The records

### The decision

**`ADR-20261204-zjy3: Point each edge that says what a record rests on at the lineage of the record it names`** (candidate title). New. The decision of rework.org line 60, in one record: cites, uses, calls, imports and belongs-to edges point at the lineage of the record they name and read the record that stands in it at the version read; supersede, proposes and retires read the record they name; a withdrawn record's edges read as of the version that withdrew it. Its consequences carry when a citing record takes a successor (a change of its own, a section not carried as it was, a split, a category its category does not point to, a retirement), that an agreement is refused where a record an edge names no longer stands, and that "an edge to a record" in a record means the record the edge reads. Cites `ADR-20261204-12he §Decision` (every change supersedes, which makes lineages), `ADR-20261203-r04a §Decision` (edges in the graph) and `ADR-20261204-15qf §Decision` (a proposal's edges).

A new decision rather than the decision written into `ADR-20261203-m6dh: Every change to an accepted record supersedes it`'s successor: m6dh decides that every change supersedes, and that stays; how an edge reads a superseded record is a decision of its own, which rests on it. The new decision cites m6dh's successor; m6dh's successor does not cite it, so no chain of edges leads back.

```org
** Context
Every change to an accepted record supersedes it, and a record that had an
edge to a superseded record took a successor of its own, if only to move
that edge to the record that replaced it: one changed sentence of one
decision superseded 29 records, 28 of them only to move an edge. An edge
names one record, the record it was written to. A record rests on what the
records it cites, uses, calls or imports say, and a term on its bounded
context; a successor supersedes the records it names, and a proposal
proposes and retires the records it names.

An edge could read the record it names, as it was written; or an edge that
says what a record rests on could point at the lineage of the record it
names, and read the record that stands in that lineage.
** Decision
We will point each cites, uses, calls and imports edge, and each edge from a
term to its bounded context, at the lineage of the record it names, and read
it as the record that stands in that lineage at the version read: each
record that stands in it, where two or more do, and the retired record it
ends in, where none does. A supersede edge, and a proposal's edge to a record
it proposes or retires, reads the record it names. A withdrawn record's edges
read as of the version that withdrew it.
** Consequences
Read as of a version, each edge reads as of that version, so a record reads
as it did then, and a withdrawn record as it did while it stood. Where a
record speaks of an edge to a record, it means the record the edge reads.

A record with an edge to a record a proposal supersedes is examined, and
takes a successor only for a change of its own, or where the records that
stand in that lineage do not carry what it rests on as the superseded record
did: a section its edge names is not carried as it was, two or more records
supersede that record, or the record that stands is of a category the
record's category does not point to. A record with an edge to a record a
proposal retires takes a successor without that edge. A record whose edges
only move on stands as it is, and one change supersedes only the records it
changes.

A proposal's records are held to the records their edges name, so an
agreement is refused where a record an edge names no longer stands, and the
proposal is revised against what changed. A supersede edge never moves, so a
successor of a record that no longer stands is refused.
```

### Its consequences, record by record

| Superseded | Successor | Why it takes one |
|---|---|---|
| `ADR-20261203-m6dh: Every change to an accepted record supersedes it` | `ADR-20261204-12he` (same title) | Two sentences of §Consequences are untrue (below). §Context and §Decision are kept word for word; §Consequences no longer uses `Citation` or `Sweep`. |
| `ADR-20261026-y9zt: A record refers to another record by an org link to its file` | `ADR-20261204-8nzg: A record cites another record in its text by a link without its record name` (candidate title) | Its §Decision ("the link's description its identifier, the section where one is meant, and its title") is what "a citation in a record's text is a link that holds no record name" replaces. The successor carries that decision, recs-db filling in the record name that stands (as of P, the one at P), and the write rule's reason. It drops y9zt's edge to `ADR-20261015-nz3v`, which y9zt's example link cited only as a sample. |
| `ADR-20261204-19gr: Migrate the records once: …` | `ADR-20261204-2xmd: Migrate the records once: renumber each record, rewrite its citations as links and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` (candidate title) | The decision says the migration rewrites every existing citation as a link, in place. 19gr's §Consequences lists the in-place changes the migration makes ("when it renumbers them, when it links each term …, and when it writes a citation the other way or drops it") as the whole of its departure from m6dh; a further one must be in the list. Four sentences change (below); it cites `ADR-20261204-8nzg §Decision`. |
| — | `IO-20261204-pha8: A link in a record's text is the handle or identifier of the record it cites and the sections it means, in double brackets` (candidate title) | New. "The text forms say a citation is a link without its name": the link is one form every text form shares, held in a record of its own as a block is (`IO-20261203-tjhx`), which each text form and the record-in-a-file record cite. It gives the grammar, what the writer writes and how recs-db shows a link (the record name that stands, as of a version the one that stood). |
| `IO-20261203-e2xj: A use case's text gives its fields and parts by …` | `IO-20261204-e5jb` (same title) | Says a citation in the text is a link, as the link record gives it; its "Business rules" sentence said "the citations it shows are CITES edges" and now says each is a link and a CITES edge. |
| `IO-20261203-f1t3: A business rule's text opens with its rule and numbers its examples` | `IO-20261204-e0xh` (same title) | Says a citation in the text is a link. |
| `IO-20261203-cmbh: An architectural decision's text holds its context, decision and consequences, in that order` | `IO-20261204-4953` (same title) | Says a citation in the text is a link. |
| `IO-20261204-gd6k: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` | `IO-20261204-y7s2` (same title) | The form of a record of any category in a file: its `text` part says each citation in it is a link, and its grammar names the link record. Its references to the three text forms go to their successors. |
| `IO-20261204-f3ky: A review file holds the proposal's name and status, each record's text and each retirement's reason` | `IO-20261204-c32f` (same title) | Its entry gave "its text as the records database holds it"; the decision has recs-db fill in the record name in the review file, so the text is shown with each link as the link record gives. |
| — | `BR-20261204-pgmm: A record's text links only to a record it has an edge to` (candidate title) | New. The write rule of the decision ("A write rule refuses a record whose text links to a record it has no edge to"). Two examples, made-up records; example 2 cites `UI-20261203-0r5b`, as the other write rules do. |
| `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another` | `BR-20261204-k9je` (same title) | Its rule says "has edges only to standing records"; an edge now reads the record that stands, so read as the decision reads an edge the rule would let examples 3 to 6 through, which the decision keeps refusing ("An agreement whose records have an edge whose lineage moved on after the proposal was made is still refused"). The rule now holds the record each edge names. Examples kept word for word. |
| `BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on` | `BR-20261204-1v61` (same title) | Example 3 drafted a successor of a record only because a term it uses was superseded, which no longer gives a record a successor; it now says the record needs a change of its own. Rule and the other examples kept. |
| `UC-20261204-zh3z: Find what a proposal changes` | `UC-20261204-xvap` (same title) | §7 said every record with an edge to a superseded record takes a successor, "updating that edge at the least"; it now gives the cases the decision gives. New §8: the agent gives each record examined that takes no successor, so that the reply can list them. Shared by Create, Revise, Validate and Review, so it is the one place both are written. §7's business rule goes to `BR-20261204-1v61`. |
| `UC-20261204-hq4t: Agree to a proposal` | `UC-20261204-9vx9` (same title) | §5c "has an edge to a record that no longer stands", and §6 and §6a "an edge to a record the proposal superseded", read as the decision reads an edge, find no edge: the edge reads the record that stands. They now say "an edge that names"; §5c2 "the record it links to" becomes "the record it names". §5c1 goes to `BR-20261204-k9je`, §2 to `UI-20261204-mcbj`. |
| `UI-20261204-jcbd: The reply that shows a proposal` | `UI-20261204-mcbj` (same title) | Its line for "each successor whose only change is its edge" names successors the rule no longer drafts; it now lists each record examined and left unchanged. Its first example changes with it; it no longer uses `Edge`. |
| `UI-20261204-2fg0: The reply that tells the record keeper a record the proposal changes has no successor` | `UI-20261204-02e4` (same title) | Its second paragraph covered a record changed "only through its edge", which no longer needs a successor for a supersession alone; it now covers a retirement and a successor that does not carry what the record rests on. Its example becomes a retirement. |
| `UL-20261026-3m08: Identifier` | `UL-20261204-dahf` (same term) | "every citation of it carry it": a link written to a record before it in its lineage reads it and holds the other's identifier. Now "each citation that names it". |

Every successor keeps the title, text, fields, parts and every other edge of the record it supersedes, but where the table says; the generator asserts each edit replaces exactly one passage. Each edge to a record superseded here goes to its successor, keeping its sections (so that no record of the proposal names a record the proposal supersedes, as `BR-20261204-k9je` requires); USES edges follow the words of each changed part.

## Invalidated sentences

Rule, written before reading the hits: a sentence is invalidated where it says that a record with an edge to a superseded record takes a successor for that edge alone; that a citation, or an edge, reads the record it was written to after that record is superseded; that a record's text names a cited record by its record name as stored; or where it speaks of "an edge to a record" in a way that, read as the record the edge reads, no longer finds what it is meant to find. A sentence about edges, citations or superseding that holds under the edge reading the record that stands in the lineage of the record it names stands.

Searched the 134 standing records for "repoint", "updat", "only its edge", "only through its edge", "edge to", "edges to", "edge that", "edges only", "reads as", "as it did", "as written", "holds it", "link", "citation" (91 hits), and each record the analysis names:

| Record | Sentence | Becomes |
|---|---|---|
| `ADR-20261203-m6dh §Consequences: Every change to an accepted record supersedes it` | "Every accepted record the project has had stays readable, beside what replaced it, and a citation of one reads as it did when it was written." | "Every accepted record the project has had stays readable, beside what replaced it." (`ADR-20261204-12he`) |
| `ADR-20261203-m6dh §Consequences: Every change to an accepted record supersedes it` | "An invalidated sentence or a citation the sweep repoints, held in an accepted record, is replaced by a successor of that record, so one record change can supersede many records." | "An invalidated sentence held in an accepted record is replaced by a successor of that record, so one record change can supersede many records." |
| `ADR-20261026-y9zt §Decision: A record refers to another record by an org link to its file` | "We will refer to a record, wherever another record refers to it, by an org link to its file, relative to the referring record's file, the link's description its identifier, the section where one is meant, and its title, as a citation carries them" | `ADR-20261204-8nzg §Decision`: "We will write each citation in a record's text as an org link that holds the identifier of the record it names and the sections it means, and no title, and recs-db will fill in the record name of the record that stands in the lineage of the record it names wherever it shows the text, as of a version the record name that stood at it. A record's text links only to a record it has an edge to." |
| `ADR-20261204-19gr §Decision` | "renumbers every record in place, replacing each old identifier in the records' text and fields with its new one, links each" | "… with its new one, rewrites each citation in the records' text as a link that holds no record name, links each" (`ADR-20261204-2xmd`) |
| `ADR-20261204-19gr §Consequences` | "It changes accepted records without superseding them, when it renumbers them, when it links each term to its bounded context, and when it writes a citation the other way or drops it" | "… when it renumbers them, when it rewrites their citations as links, when it links each term …" |
| `ADR-20261204-19gr §Consequences` | "its text as it held the old identifiers is not kept, which we accept." | "its text as it held the old identifiers and record names is not kept, which we accept." (§Context gains "Each citation in a record's text held the record name it was written with.") |
| `IO-20261203-e2xj: A use case's text gives …` | "\"Business rules\" is text only: the citations it shows are CITES edges, written in the record's edges." | "\"Business rules\" is text only: each citation it shows is a link, and a CITES edge written in the record's edges." (`IO-20261204-e5jb`; each of the three text forms also gains "A citation in the text is a link, as IO-20261204-pha8 gives it.") |
| `IO-20261204-f3ky: A review file holds …` | "- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it." | "… with its text as the records database holds it, each link in it shown as IO-20261204-pha8 gives." (`IO-20261204-c32f`) |
| `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another` | "Rule: Leaving out each edge from a record to a record it supersedes, a record of a proposal has edges only to standing records and records of its own proposal." | "Rule: Leaving out each edge from a record to a record it supersedes, each edge of a record of a proposal names a standing record or a record of its own proposal." (`BR-20261204-k9je`) |
| `BR-20261204-8qcq §3: An updated edge goes to the successor and sections that carry what its record rests on` | "Given step 1 of `EX-5: Return a book` uses the term `EX-2: Loan` / And Ola's proposal supersedes `EX-2: Loan` with `EX-13: Loan` / When the agent drafts the successor of `EX-5: Return a book`" | adds "And `EX-5: Return a book` needs a change of its own" before the When line (`BR-20261204-1v61 §3`) |
| `UC-20261204-zh3z §7: Find what a proposal changes` | "… the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least, and for each record that holds an invalidated sentence." | "… the agent drafts a successor for each record examined that holds an invalidated sentence, for each record that has an edge to a record the proposal retires, and for each record that has an edge to a record the proposal supersedes whose successors do not carry what it rests on as that record did: a section the edge names is not carried as it was, two or more records supersede that record, or a record that stands in its lineage is of a category the record's category does not point to." and "8. The agent gives each record examined that takes no successor." (`UC-20261204-xvap §7, §8`) |
| `UC-20261204-hq4t §5c, §5c2, §6, §6a: Agree to a proposal` | "5c. A record of the proposal has an edge to a record that no longer stands and that it does not supersede:"; "… what the records now say of the record it links to."; "6. … an edge to a record the proposal superseded or retired."; "6a. … an edge to a record the proposal superseded or retired: the use case succeeds." | "an edge that names a record that no longer stands …"; "… of the record it names."; "an edge that names a record the proposal superseded or retired" in §6 and §6a (`UC-20261204-9vx9`) |
| `UI-20261204-jcbd: The reply that shows a proposal` | "- then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'" | "- then, under 'Examined and left unchanged', gives each record the change examined and left unchanged, by its record name, one to a line; where there is none, it gives neither;" (`UI-20261204-mcbj`); its first example becomes a proposal of two records with `EX-15: Withdraw a book` under "Examined and left unchanged" |
| `UI-20261204-2fg0: The reply that tells …` | "Where the proposal changes the record only through its edge, the reply names …"; example "This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it." | "Where the record needs a successor only because of its edge, to a record the proposal retires or to a record the proposal supersedes whose successors do not carry what it rests on as that record did, the reply names …"; "This proposal retires `EX-7: Pay a fine`, …" (`UI-20261204-02e4`) |
| `UL-20261026-3m08: Identifier` | "A record's file, heading, projection line and every citation of it carry it." | "A record's file, heading and projection line carry it, and so does each citation that names it." (`UL-20261204-dahf`) |

Every other hit stands; the records it is in are below, under "Examined, no edge".

## Examined and left unchanged

### With an edge to a record superseded here (29, `examined.json`)

Each keeps its text and its edges; each edge reads the successor. None names a section the successor no longer carries as it did, none is split, and none is reached in a category its category does not point to (each successor is of its predecessor's category).

| Record | Edge to a record superseded here | Why unchanged |
|---|---|---|
| `ADR-20261203-t91j: Write each record change to the records database under a version of its own` | Context cites m6dh §Consequences | Rests on "A record change writes one or more records … often with successors to the records that hold the sentences it invalidates", which `ADR-20261204-12he §Consequences` carries. |
| `ADR-20261203-w8q6: Keep the history of the records as the time each record was written and a node for each status change` | Context cites m6dh §Consequences | Rests on "An accepted record never changes once written, and its status is the only thing about it that changes", carried word for word. "A record's edges come from its own text, so each is written with its record and changes only with it" holds: the stored edge never changes; what it reads moves on. |
| `ADR-20261203-tjg9: Each term and each bounded context is a record of its own` | Context cites m6dh §Decision; uses Identifier | §Decision carried word for word; "A term is cited by its record name" holds where a citation is shown. |
| `ADR-20261203-2rnh: Ship the recs files as skills`, `ADR-20261203-r04a: Store the graph of the records in a Relate database`, `ADR-20261203-rpte: Hold the write rules in the records service`, `ADR-20261204-2p6t: Number each kind of record, and proposals, from a sequence of its own that the service draws`, `ADR-20261204-3ayh: Send each record change as its smallest unique representation` | use Identifier | The term keeps its meaning; only which citations carry it is narrowed. r04a's "each citation an org link in its text" describes the files before the records database. |
| `BR-20261204-66qx: A record a revision removes from its proposal is abandoned`, `DD-20261203-e875: A category is one of the kinds of record, named by its prefix`, `DD-20261204-6wqv: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`, `DD-20261204-7vs1: A retirement is the identifier of a record a proposal would retire, and the reason`, `DD-20261204-a5np: A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes`, `DD-20261204-bg1a: An identifier is a record's category and a number from that category's own sequence`, `IO-20261203-c0yv: A record is named in a file by its handle or its identifier`, `IO-20261204-gcr3: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`, `UL-20261203-f8qy: Handle` | use Identifier | As above. 6wqv's "links it to a record it names" is what a proposal sends; the records database reads it through the lineage, as the decision says. |
| `BR-20261204-69jk: A proposal has a title` | cites the review file; uses Identifier | Rests on the review file's title line, which `IO-20261204-c32f` carries. |
| `IO-20261204-f7p1: A proposal file holds …`, `IO-20261204-fkka: A revision file names its proposal …`, `IO-20261204-h318: A proposal is sent to the service as one JSON object …` | cite the record-in-a-file record; use Identifier | Rest on its grammar of a record, which `IO-20261204-y7s2` carries; a link is text, which they send as the file holds it. |
| `UC-20261203-4y25: Draft a record in its category's form` | 1 cites the three text forms | Rests on each category's form, which each successor carries, with the link. |
| `UC-20261204-14yg: Validate a proposal against the standing records` | 2 calls Find; 2a1 cites the no-successor reply | "validating that the proposal holds each successor drafted" holds for the successors Find now drafts; 2a1 names the record it would succeed, as the reply's successor does. |
| `UC-20261204-h940: Review a proposal` | 3 cites the review file and the proposal reply; 3a1 calls Find; 4 calls Agree | Shows the proposal as those records give it; nothing in it names an edge-only successor. |
| `UC-20261204-hdbh: Change the standing records` | 2b1 calls Agree | Calls it whole. |
| `UC-20261204-j36c: Revise a proposal`, `UC-20261204-j3qn: Retire an accepted record`, `UC-20261204-j5a3: Create a proposal`, `UC-20261204-jaef: Supersede an accepted record` | call Find; their write-rule extension cites `A proposal's records rest only on standing records and on one another` | Find is called whole; the rule's successor refuses the same proposals. Their success guarantees ("a successor proposed for each record it changes") hold. Whether they list the new write rule is the open question above. |

### Examined, no edge to a record superseded here

| Record | Why unchanged |
|---|---|
| `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to` | A write rule, checked on the records a change writes; their edges name standing records (`BR-20261204-k9je`), so the record an edge names is the one it reads. Where a lineage later moves into a category the citer may not point to, Find §7 gives the citer a successor. Read as the decision reads an edge, the rule says what the decision means. |
| `BR-20261203-6c5x: No chain of edges leads back to the record it starts from` | Read as the decision reads an edge, a chain follows the records each edge reads, through lineages, which is the chain the rule means. |
| `BR-20261203-fkvg: No citation joins a missing record or section` | Checked on the records a change writes, against the records their edges name, which stand; a section a successor drops is Find §7's. |
| `BR-20261203-8rrx: A successor replaces only a standing record`, `BR-20261203-r6hv: A proposal retires only a standing record` | Supersede and retire edges read the record they name; unchanged by the decision. |
| `ADR-20261204-15qf: Hold each proposal as a node …` | "a proposal's records have edges only to standing records and one another" and "the first agreed to wins, and the other is refused at its agreement" hold, refused through the record an edge names. |
| `ADR-20261015-engp: A plan keeps the citations it was written with` | "A sweep repoints the citations of a superseded record" holds for citations outside the records (code, comments, plans); within the records nothing is repointed, and engp says nothing of them. |
| `UL-20261203-40yg: Edge` | "A link … from a record to a record it supersedes, cites, uses, calls or imports"; how an edge reads is the decision's. |
| `UL-20261015-aycy: Citation` | A citation is what is read: shown, a link carries the record name. (Also open.) |
| `UL-20261015-hw61: Sweep` | "carries an agreed change … to a record's citations, into every sentence it reaches"; a sweep still repoints citations outside the records. |
| `UL-20261015-sc9n: Superseded`, `UL-20261128-x9mt: Abandoned` | "Its text stands as written": the stored text never changes. |
| `UL-20261202-vjda: Version` | A time; no record says "version" for one record of a lineage. |
| `UL-20261028-wm45: Record name`, `UL-20261028-tk52: Reference` | Hold for what is said and shown. |
| `IO-20261203-t2t9: A data description's text is one Lean block …` | Its text holds nothing outside the Lean block, and an import names a record by its handle or identifier alone, with no title: already a citation without a record name. |
| `IO-20261203-tjhx: A block is read whole …` | Gains a citer (the link record); unchanged. |
| `UI-20261203-4prr`, `UI-20261203-0r5b`, `UI-20261203-nv78` (the other replies) | Their citations are of replies, written as `EX-1 §2: …` is, not links. |
| `UC-20261204-h6dt: Abandon a proposal` | No edge and no sentence about edges. |
| `ADR-20261203-2k1h: Write the knowledge base in org` | "breaks a link's target at a line break" is about the knowledge base. |

Following the edges on past the 29 (Find §4) finds nothing more: none changes, so what rests on them rests on what it did.

## Candidate words awaiting agreement

- **Lineage** (`../ul-lineage/`), used by the decision, the link records, `UC-20261204-xvap §7` and the Identifier's successor.
- **"Examined and left unchanged"**: the heading the reply that shows a proposal gives the records examined and left unchanged, from the decision's words. Over "Unchanged" and "Examined, no change of its own".
- **"the record an edge names"** and **"the record an edge reads"**: the record an edge was written to, and the record that stands in its lineage. "names" is `DD-20261204-6wqv`'s word ("links it to a record it names"); over "written to" and "points at".
- **"a change of its own"**: the decision's words, in `BR-20261204-1v61 §3`.
- Titles: `Point each edge that says what a record rests on at the lineage of the record it names`; `A record cites another record in its text by a link without its record name`; `A link in a record's text is the handle or identifier of the record it cites and the sections it means, in double brackets`; `A record's text links only to a record it has an edge to`; the migration's new title.

## To confirm at the reading (agreeing to the records as drafted confirms them)

- **One decision record and a successor of m6dh**, rather than the decision written into m6dh's successor (see The decision).
- **The link's form**: `[[EX-12 §2]]`, shown as `[[EX-12 §2][EX-15 §2: Renew a loan]]`, an org link whose description recs-db writes; a split shows each standing record's citation, separated by "; ".
- **"A citation in a record's text"** in each text form, as a block is, through one record each cites, rather than the link written into the record-in-a-file record alone.
- **The migration's successor**: its list of in-place changes gains the rewrite.
- **The records keep the citation form they are written in.** The records here write citations as the standing records do (identifiers, backticked record names): the link form does not stand until this proposal does, and the migration rewrites every existing citation, these included.

## The walk of the effect graph

2026-12-04, on the standing store (4790), with `recs-db --json cited-by ID --all`, standing records only, every edge but supersede, for each of the 15 records superseded here; the generator repeats it and writes `examined.json` (29 records). Each was read (`recs-db show`) and given a verdict above. No record found holds a sentence the decision invalidates, but the 15. No proposed record is open.

Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/` and `rework.org`, and against the standing store in the generator: none was used.

## Dry run

Run 2026-12-04 (UTC 2026-12-05) on a fresh throwaway store in the session's scratchpad. The standing store (port 4790) was only read.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). Served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`. Each command ran from `recs_db/` with `--service http://127.0.0.1:4797`.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`, `uc-every-edge.json`, `uc-supersede-retire.json`, `uc-find-repoints.json`, `adr-proposal-edges.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (8 lines) then matched the standing store's, byte for byte.
- **The term (`../ul-lineage/ul-lineage.json`, 1 record):** `check form` exit 0, propose exit 0, accept exit 0; `check citations` still 8 lines.
- **This draft (18 records):** `check form` exit 0, propose exit 0, accept exit 0.

```
== check citations before: exit 1 (8 lines), identical to 4790
== check citations after: exit 1 (55 lines)
   7 of the 8 lines before, unchanged
   gone: ADR-20261026-y9zt (superseded here; its successor has no edge to ADR-20261015-nz3v)
   48 new lines, from exactly the 29 records examined and left unchanged, each an edge naming a record superseded here
== projections after: 34 lines differ from 4790: the 15 superseded records gone; their 15 successors, the 3 new records and Lineage in
== lineage ADR-20261203-m6dh
Supersedes:
  ADR-20261128-zvqv: Every change to an accepted record supersedes it (Superseded)
  ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded)
Superseded by:
  ADR-20261204-12he: Every change to an accepted record supersedes it (Accepted)
== lineage ADR-20261026-y9zt
Superseded by:
  ADR-20261204-8nzg: A record cites another record in its text by a link without its record name (Accepted)
== cited-by UL-20261204-ftxh
ADR-20261204-8nzg (Context, Decision, Consequences), ADR-20261204-zjy3 (Context, Decision, Consequences), IO-20261204-pha8, UC-20261204-xvap (7)
```

The 48 new lines are expected: the service still reads an edge as the record it names, so it reports each record left unchanged as citing a superseded record. Under the decision each of them reads the successor. The lines, by record (each in "Examined and left unchanged" above):
- Identifier (`UL-20261026-3m08`, superseded by `UL-20261204-dahf`), 23 lines: 2rnh, r04a, rpte, tjg9 (2), 2p6t (3), 3ayh (2), 66qx, 69jk, e875, 6wqv, 7vs1, a5np, bg1a, c0yv, f7p1, fkka, gcr3, h318, f8qy.
- m6dh (superseded by `ADR-20261204-12he`), 3 lines: t91j §Consequences, tjg9 §Decision, w8q6 §Consequences.
- The record-in-a-file record (gd6k → y7s2), 3 lines: f7p1, fkka, h318. The review file (f3ky → c32f), 2 lines: 69jk, h940 at 3.
- The text forms (cmbh, e2xj, f1t3), 3 lines: 4y25 at 1.
- Find (zh3z → xvap), 6 lines: 14yg at 2, h940 at 3a1, j36c at 3, j3qn at 4, j5a3 at 5, jaef at 4.
- The no-successor reply (2fg0 → 02e4): 14yg at 2a1. The proposal reply (jcbd → mcbj): h940 at 3.
- Agree (hq4t → 9vx9), 2 lines: h940 at 4, hdbh at 2b1.
- `A proposal's records rest only on standing records and on one another` (5x6q → k9je), 4 lines: j36c at 4b1, j3qn at 5b1, j5a3 at 6b1, jaef at 5b1.

The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.
