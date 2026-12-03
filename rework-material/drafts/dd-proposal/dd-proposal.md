# The first data description: a proposal, its JSON, and the data description text form (accepted)

Accepted (record keeper, 2026-12-03) into the records database: proposed at version 2026-12-03T15:10:46.356616244Z, accepted at version 2026-12-03T15:10:46.572916497Z, the 15 records in one change (`dd-proposal.json`), with successors for the records citing the superseded ones (rework.org, 1788a84). Its candidate words and "To confirm" choices were agreed with it. `check citations` stayed at 21 lines. What follows is the draft as it was agreed.

First draft, 2026-12-03 (UTC), from the record keeper's decision in `rework.org` (commit db504b9; the end of the paragraph after "Retiring goes through a proposal"): "The first data description is what a proposal consists of, drawn from the payload recs-db sends the service (its title; each record with its handle, kind, title, text and edges; each retirement with its identifier and reason); its JSON spelling is an I/O record. The data description text form is drawn from it, in a change of its own straight after the I/O change." It follows the I/O change (`io-proposal-file/`) and the bounded-context business rule (`bc-business-rule/`), both accepted today.

It is measured against two knowledge base entries: `Published data descriptions name each part, say in one indicative sentence what it is, and carry its invariant as a part` and `Published format specifications give the grammar, what each field means, what a reader must do with it, and examples`, and against `rework.org`, "Data descriptions".

Nothing here is a record change: nothing is proposed or accepted in the records database. It was proposed and accepted into a throwaway store only (see "Dry run"). The records are in `dd-proposal.json` beside this file.

## Reading guide

The 15 records of this change, in reading order. Each is in full under "The records, in full", with its edges.

What a proposal consists of, one type to a data description, each built from the ones before it:
1. `DD-20261203-e875: A category is one of the kinds of record, named by its prefix`
2. `DD-20261203-bkh9: A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes`
3. `DD-20261203-kf90: An identifier is a record's category and a number from that category's own sequence`
4. `DD-20261203-1j3f: An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports`
5. `DD-20261203-rqsw: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`
6. `DD-20261203-mz1c: A retirement is the identifier of a record a proposal would retire, and the reason`
7. `DD-20261203-fzpa: A proposal is its title, the records it proposes and the records it would retire`

Its JSON, to the service and back:
8. `IO-20261203-as63: A proposal is sent to the service as one JSON object of its title, its records and its retirements`
9. `IO-20261203-x0p7: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`

The data description text form, drawn from 1-7:
10. `IO-20261203-wfrx: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`

The successors the text form needs (see "Open", the question):
11. `IO-20261203-7jmf: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` (successor of `IO-20261203-8wg2`, same title): a data description's parts are read from inside its Lean block, as `IO-20261203-wfrx` gives.
12. `IO-20261203-8x1n: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` (successor of `IO-20261203-z7x3`, same title): repoints `IO-20261203-8wg2` to `IO-20261203-7jmf`; nothing else changes.
13. `IO-20261203-ee61: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes` (successor of `IO-20261203-v6d1`, same title): repoints `IO-20261203-8wg2` and `IO-20261203-z7x3`; nothing else changes.
14. `IO-20261203-gt7r: A review file holds the proposal's name and status, each record's text and each retirement's reason` (successor of `IO-20261203-ezpt`, same title): repoints `IO-20261203-8wg2` and `UI-20261203-483q`; nothing else changes.
15. `UI-20261203-wc6q: The reply that shows a proposal` (successor of `UI-20261203-483q`, same title): its edge to `IO-20261203-ezpt` goes to `IO-20261203-gt7r`; its text does not change.

Count by kind: 7 DD, 7 IO, 1 UI; 10 new, 5 successors.

Then, in this order: open; settled; the change; measured against the knowledge base; where today's code differs; the words it moves; the records, in full; invalidated sentences; checked and still true; dry run; candidate words.

## Open

### The question: does superseding the record block take successors for the records that cite it?

We are in `UC-20261202-gwsw §6: Create a proposal`.
- §6: the agent proposes the record, with a successor for each record that holds an invalidated sentence

`IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`, its "text" entry and its "recs-db, reading" list:
```
- text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-gkx5 gives, a business rule's parts as IO-20261203-5jnz gives, an architectural decision's as IO-20261203-8r65 gives; a record of any other category has no fields and no parts. It has no default.
```
```
- reads a block whole and reads nothing inside it: no line of a block is a heading, an edge, or a part of IO-20261203-gkx5, IO-20261203-5jnz or IO-20261203-8r65, whatever it begins with;
```

`rework.org`, "Change, supersession, citation": "a DD violation as §v2", and "A use of a superseded term is stale, as a citation of a superseded record is".

The situation: a data description's invariants are its parts, cited as §v1, §v2, and they sit inside its Lean block, so the data description text form invalidates the two sentences above and the record block takes a successor. Three standing I/O records cite the record block by its identifier, in their text and their edges, and hold no invalidated sentence; `Create a proposal §6` gives a successor only to a record that holds one, while `rework.org` calls their citation stale once the record block is superseded. `UI-20261203-483q: The reply that shows a proposal` cites one of the three, the review file record.

The one where Ola agrees to the first data description
The records database holds `IO-20261203-8wg2` and the three that cite it, the proposal file, revision file and review file records, all accepted on 3 December at 14:24; `check citations` lists 21 lines.

Under successors for every record that cites it (as drafted):
1. Ola agrees to the proposal of the 15 records on 3 December at 16:00.
2. `IO-20261203-7jmf` supersedes `IO-20261203-8wg2`; the proposal file, revision file and review file records and the reply that shows a proposal each give way to a successor that cites the new identifiers.
3. `check citations` lists 21 lines, as before.

Under a successor for the record block alone:
1. Ola agrees to the proposal of 11 records on 3 December at 16:00.
2. `IO-20261203-7jmf` supersedes `IO-20261203-8wg2`; the proposal file, revision file and review file records stand, citing `IO-20261203-8wg2`.
3. `check citations` lists 24 lines: the three standing records each cite a superseded record, for a sweep to repoint later.

Question: at step 2, do the three records that cite the record block, and the reply that cites the review file record, take successors in this change?

Recommendation: successors for all four, as drafted: their only change is the identifier they cite, and `check citations` does not grow.

Also open (one line each; not framed):
- `IO-20261203-gkx5` and `IO-20261203-8r65` read "A block is as {REC} gives it": a placeholder never filled, standing since this morning; it is meant to name the record block.
- The data description of a revision, and of an agreement and an abandonment, which `ADR-20261202-0v53 §Consequences` gives a representation each, is not drafted.
- The service does not compile a data description's Lean yet (`rework.org`, "Data descriptions": the compile is a write rule); the dry run compiled the seven by hand.
- A handle cannot be a Lean module name: Lake refused `import «?thing»` ("Lean.ModuleSetup.name: expected a `Name`"). The agent's own compile of a draft before it is sent must stand an identifier in for each handle; where and how is not decided.
- Handle, edge, retirement and invariant have no ubiquitous language record; each is used here, and the first three in the accepted I/O records already.

### To confirm at the reading (agreeing to the records as drafted confirms them)

- Seven data descriptions, one type each, as `rework.org` "Data descriptions" has it ("Each type is a data description of its own"): category, handle and identifier are their own, each a type the proposal's types are built from. The six kinds of edge are cases of the one Edge type, not a type of their own.
- The Edge type takes one case per edge kind, each carrying only what that kind takes: a supersession names a record by identifier only (a successor supersedes a standing record), a belonging names a bounded context, and a citation, a use, a call and an import name a record with sections and the citing part, as `IO-20261203-8wg2`'s citation grammar gives all four. A record named is a handle or an identifier, Lean's `Handle ⊕ Identifier`, with no type of its own.
- An identifier is a category and a number, as `ADR-20261202-00dr` decides; today's dated identifiers are not identifiers of this data description, and a proposal that names one (every proposal sent before the migration) cannot be stated in it (see "Where today's code differs").
- A handle's name is the letters after its question mark; the question mark is how it is written, given by the I/O records.
- The data description calls the record's kind its category, the ubiquitous language's word (`UL-20261015-3avc: Category`); the JSON member and the file's edge stay `kind`, as `IO-20261203-8wg2` and the plan have them.
- Each invariant is a field named v and its number (`v1`, `v2`), its part's kind Violation, its key that name, so that a citation reads §v2 as `rework.org` decides; the part's text is the invariant that holds, not a violation of it.
- The fields and parts recs-db reads out of a record's text are sent in the JSON but are no part of the proposal's data description: the text holds them.
- The data descriptions carry the invariants the proposal's own data decides, each with a docstring. Three of them a business rule also states, and each cites it from its part: `DD-20261203-fzpa §v1, §v4: A proposal is its title, the records it proposes and the records it would retire` (`BR-20261202-w20k: A proposal has a title`; `BR-20261202-ew84: One status change per record per record change`), `DD-20261203-rqsw §v4: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges` (`BR-20261203-rqpt: A term belongs to one bounded context`). A rule that needs the records database (a retired or superseded record stands, a bounded context exists, a cited record stands) stays the business rule's alone.
- `DD-20261203-rqsw §v3: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`, no feature or user workflow, rests on `rework.org` (a0ecbde) and is cited from no record; `IO-20261203-7jmf` holds recs-db's refusal of one.
- `DD-20261203-fzpa §v5: A proposal is its title, the records it proposes and the records it would retire` holds for a handle named in an edge; a handle named in a text heads a record of the file too, but the Lean does not read the text, so recs-db's refusal (`IO-20261203-7jmf`) holds that half.
- A retirement carries no title: the title in a proposal file is for its reader, and recs-db checks it before sending (`IO-20261203-z7x3`).
- The answer is an I/O record of its own (`IO-20261203-x0p7`), read as covered by "the JSON blob that we send to and from"; it gives the 400, 409 and 503 answers beside the 200.
- The service refuses a JSON member it does not read, as recs-db refuses an edge name it does not read, rather than pass over it; the service today passes over one.
- A data description imports each data description its type is built from in its Lean and also writes an IMPORTS edge to each; recs-db refuses the two where they name different records, rather than read the edges out of the imports.
- The DD text form allows functions after the type, each with a docstring, so an invariant can name one (`Edge.target`, `Edge.isBelongsTo`).
- The DD and IO titles state what each thing is; `IO-20261203-as63` and `IO-20261203-x0p7` are titled from the proposal's and the service's side, not recs-db's.

## Settled

- The first data description is what a proposal consists of, drawn from the payload, and its JSON is an I/O record; the text form is drawn from it (`rework.org`, db504b9).
- A data description is Lean 4, its reading in docstrings: one on the type, one on each field, and the invariant as a proof field with its own docstring (`rework.org`, "Data descriptions", 2026-11-28).
- Each type is a data description of its own; a reference to another is an import in the Lean and an edge in the graph (`rework.org`, "Data descriptions").
- A DD invariant is cited as §v2 (`rework.org`, "Change, supersession, citation").
- A record's text artifacts sit in blocks (`IO-20261203-8wg2`, `rework.org` c87a53e); a data description's Lean is one.
- A handle is `?` and lowercase letters, digits and hyphens (b1cfa4c); a proposal file proposes no feature or user workflow (a0ecbde).

## The change

The plan's Task 5 payload (`rework-material/plans/proposal-node-service.md`) is the proposal as recs-db sends it: `{"op": "propose", "title", "records": [{"handle", "kind", "title", "text", "fields", "parts", "cites", "supersedes"}], "retires": [{"id", "reason"}]}`, answered with `{"version", "proposal", "title", "ids"}`. The seven data descriptions say what that proposal is, apart from how it is spelt; `IO-20261203-as63` and `IO-20261203-x0p7` are its spelling, member by member; `IO-20261203-wfrx` is the form the seven are written in, as `IO-20261203-5jnz` and `IO-20261203-8r65` are for a business rule and an architectural decision.

Each data description's Lean compiles: the seven, written to a Lake project of their own (Lean 4.36.0, `autoImplicit` off), one module to a record named by its identifier, built with no error and no warning (see "Dry run").

## Measured against the knowledge base

Data descriptions (`Published data descriptions …`):
- Each type opens with a docstring that says what it is, in the indicative: "A proposal is …", "An identifier is …", as "A DFA is …" does.
- One sentence a field and a case, in the domain's words.
- A composite is a structure (proposal, proposed record, retirement, handle, identifier); a choice among kinds an inductive (category, edge), as JSON is six cases.
- The rule is part of the data: each invariant a proof field with its docstring, as `PlainDate.valid` is, so a proposal with an empty title, two records under one handle or a dangling handle cannot be built.
- No example values and no rationale in the Lean; the reason for each choice is in the records the data descriptions cite.

The JSON (`Published format specifications …`):
- The form first, as a template of the object, then one entry to each member, its type, meaning and default when absent, as JSON:API and RFC 9457 give a member.
- What recs-db writes apart from what the service reads.
- Each answer by its HTTP status, one situation to a line, as JSON:API's 409.
- Examples chosen for their edges, each read: two records naming each other by handle are left to `IO-20261203-8x1n`; here a retirement over two lines, a successor whose step cites two sections and a default rel, a dangling handle refused, a dry run, and a refusal with its rows.

## Where today's code differs

The data descriptions are drawn from the proposal as the records and the plan define it. Today:
- recs-db sends `{"ops": [{"op": "propose", "record": {...}}, ...], "dry_run": ...}`: one operation per record, each named by the dated identifier its drafter chose, with no proposal, no title and no handle; a retirement is an operation of its own (`retire`, with a reason), written at once (`recs_db/lib/recs_db/cli.ex`, `service/lib/recs_service/change.ex`).
- The service answers `{"stamp": ...}`, or `{"stamp": ..., "dry_run": true}`, with no proposal and no identifiers; 400 `malformed` and 409 `refused` are as `IO-20261203-x0p7` gives them (`service/lib/recs_service/web.ex`, `writer.ex`).
- Identifiers are dated, and the write rule `identifier_form` takes four characters of Crockford's base 32 only (no i, l, o or u): the dry run's first `check form` was refused on eight identifiers, drawn again.
- The service takes a record of kind F or UW and the part kind Requirement, passes over a member it does not read, defaults `rel` to CITES, and compiles no Lean.
- The plan takes a handle as "any non-empty string that does not begin like an identifier" (Task 5); `rework.org` b1cfa4c narrowed it to `?` and lowercase letters, digits and hyphens, which `Handle` holds.

## The words this change moves

No defined word changes its meaning. `Proposal` (`UL-20261202-za86`) is what `DD-20261203-fzpa` describes as sent; `Category`, `Identifier`, `Title`, `Proposed`, `Retired`, `Section`, `Citation`, `Version` are used as defined. "Data description" is a category's name, as "business rule" is. Stems swept in the standing records: `data description`, `lean`, `json`, `payload`, `invariant`, `violation`, `handle`, `edge`, `retire`; verdicts under "Invalidated sentences" and "Checked and still true".

## The records, in full

Each record as `dd-proposal.json` holds it, with its edges: 1-11 in full; the successors 12-15 by what changes, their text and edges otherwise the standing record's, word for word.

### `DD-20261203-e875: A category is one of the kinds of record, named by its prefix` (DD)

```
#+begin_src lean
/-- A category is the kind a record is, named by the prefix its identifier opens with. -/
inductive Category where
  /-- A use case, prefix UC. -/
  | uc
  /-- A business rule, prefix BR. -/
  | br
  /-- A data description, prefix DD. -/
  | dd
  /-- An input/output format, prefix IO. -/
  | io
  /-- A user interface record, prefix UI. -/
  | ui
  /-- A performance record, prefix PERF. -/
  | perf
  /-- A style guide record, prefix SG. -/
  | sg
  /-- A ubiquitous language record, prefix UL. -/
  | ul
  /-- An architectural decision, prefix ADR. -/
  | adr
  /-- A bounded context, prefix BC. -/
  | bc
  /-- A feature, prefix F. -/
  | f
  /-- A user workflow, prefix UW. -/
  | uw
  /-- A message catalog record, prefix MSG. -/
  | msg
#+end_src
```

Edges: (record) uses UL-20261015-3avc; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08

### `DD-20261203-bkh9: A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes` (DD)

```
#+begin_src lean
/-- A handle is the name a proposal gives a record it proposes, until the service draws the record's identifier. -/
structure Handle where
  /-- The handle's name, as it is written after its question mark. -/
  name : String
  /-- The name is not empty, and holds only lowercase letters, digits and hyphens. -/
  v1 : name ≠ "" ∧ ∀ c ∈ name.toList, (c.isLower || c.isDigit || c == '-') = true
#+end_src
```

Parts: Violation v1, "The name is not empty, and holds only lowercase letters, digits and hyphens."

Edges: (record) cites ADR-20261202-00dr §Consequences; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08

### `DD-20261203-kf90: An identifier is a record's category and a number from that category's own sequence` (DD)

```
#+begin_src lean
import «DD-20261203-e875»

/-- An identifier is what tells one record from every other: its category and a number from that category's own sequence. -/
structure Identifier where
  /-- The record's category, whose prefix the identifier opens with. -/
  category : Category
  /-- The number the service drew from the category's sequence. -/
  number : Nat
  /-- The number is 1 or more. -/
  v1 : 0 < number
#+end_src
```

Parts: Violation v1, "The number is 1 or more."

Edges: (record) imports DD-20261203-e875; (v1) cites ADR-20261202-00dr §Decision; (record) uses UL-20261026-3m08; (record) uses UL-20261015-3avc; (record) uses UL-20261015-0twc

### `DD-20261203-1j3f: An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports` (DD)

```
#+begin_src lean
import «DD-20261203-bkh9»
import «DD-20261203-kf90»

/-- An edge links a proposed record to a record it names: a record of the same proposal, by its handle, or a record the records database holds, by its identifier. -/
inductive Edge where
  /-- The proposed record supersedes the record it names. -/
  | supersedes (record : Identifier)
  /-- The proposed term belongs to the bounded context it names. -/
  | belongsTo (context : Handle ⊕ Identifier)
  /-- The proposed record cites the record it names, at the sections listed, from the part of its own whose key is given. -/
  | cites (record : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed record uses the term it names, at the sections listed, from the part of its own whose key is given. -/
  | uses (term : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed use case calls the use case it names, at the sections listed, from the part of its own whose key is given. -/
  | calls (useCase : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed data description imports the data description it names, at the sections listed, from the part of its own whose key is given. -/
  | imports (description : Handle ⊕ Identifier) (sections : List String) (part : Option String)

/-- The record an edge names. -/
def Edge.target : Edge → Handle ⊕ Identifier
  | .supersedes r => .inr r
  | .belongsTo c => c
  | .cites r _ _ => r
  | .uses t _ _ => t
  | .calls u _ _ => u
  | .imports d _ _ => d

/-- Whether an edge is a term's link to its bounded context. -/
def Edge.isBelongsTo : Edge → Bool
  | .belongsTo _ => true
  | _ => false
#+end_src
```

Edges: (record) imports DD-20261203-bkh9; (record) imports DD-20261203-kf90; (record) cites ADR-20261202-tce7 §Decision; (record) uses UL-20261015-0twc; (record) uses UL-20261202-za86; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-jvrn; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-aycy; (record) uses UL-20261015-sc9n; (record) uses UL-20261026-3m08

### `DD-20261203-rqsw: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges` (DD)

```
#+begin_src lean
import «DD-20261203-e875»
import «DD-20261203-bkh9»
import «DD-20261203-1j3f»

/-- A proposed record is a record as a proposal proposes it: its handle, category, title, text and edges. -/
structure ProposedRecord where
  /-- The handle the proposal names the record by. -/
  handle : Handle
  /-- The record's category. -/
  category : Category
  /-- The record's title. -/
  title : String
  /-- The record in its category's form. -/
  text : String
  /-- The record's edges, in the order they were written. -/
  edges : List Edge
  /-- The title is not empty. -/
  v1 : title ≠ ""
  /-- The text is not empty. -/
  v2 : text ≠ ""
  /-- The record is neither a feature nor a user workflow. -/
  v3 : category ≠ .f ∧ category ≠ .uw
  /-- A term belongs to exactly one bounded context. -/
  v4 : category = .ul → (edges.filter Edge.isBelongsTo).length = 1
#+end_src
```

Parts: Violation v1, "The title is not empty."; Violation v2, "The text is not empty."; Violation v3, "The record is neither a feature nor a user workflow."; Violation v4, "A term belongs to exactly one bounded context."

Edges: (record) imports DD-20261203-e875; (record) imports DD-20261203-bkh9; (record) imports DD-20261203-1j3f; (v4) cites BR-20261203-rqpt; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-0twc; (record) uses UL-20261202-za86; (record) uses UL-20261015-3avc; (record) uses UL-20261028-chtt; (record) uses UL-20261015-jvrn

### `DD-20261203-mz1c: A retirement is the identifier of a record a proposal would retire, and the reason` (DD)

```
#+begin_src lean
import «DD-20261203-kf90»

/-- A retirement is a record a proposal would retire, with the reason the proposal gives. -/
structure Retirement where
  /-- The identifier of the record to retire. -/
  record : Identifier
  /-- Why the proposal retires the record. -/
  reason : String
  /-- The reason is not empty. -/
  v1 : reason ≠ ""
#+end_src
```

Parts: Violation v1, "The reason is not empty."

Edges: (record) imports DD-20261203-kf90; (record) cites ADR-20261202-09ta §Decision; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-0twc; (record) uses UL-20261202-za86; (record) uses UL-20261026-3m08

### `DD-20261203-fzpa: A proposal is its title, the records it proposes and the records it would retire` (DD)

```
#+begin_src lean
import «DD-20261203-bkh9»
import «DD-20261203-1j3f»
import «DD-20261203-rqsw»
import «DD-20261203-mz1c»

/-- A proposal is its title, the records it proposes and the records it would retire. -/
structure Proposal where
  /-- The proposal's title. -/
  title : String
  /-- Each record the proposal proposes, in the order it was written. -/
  records : List ProposedRecord
  /-- Each record the proposal would retire, in the order it was written. -/
  retirements : List Retirement
  /-- The title is not empty. -/
  v1 : title ≠ ""
  /-- The proposal proposes or retires at least one record. -/
  v2 : records ≠ [] ∨ retirements ≠ []
  /-- No two of its records have one handle. -/
  v3 : (records.map ProposedRecord.handle).Nodup
  /-- No record is retired twice. -/
  v4 : (retirements.map Retirement.record).Nodup
  /-- Each handle an edge names is the handle of one of its records. -/
  v5 : ∀ r ∈ records, ∀ e ∈ r.edges, ∀ h : Handle, e.target = .inl h → ∃ s ∈ records, s.handle = h
#+end_src
```

Parts: Violation v1, "The title is not empty."; Violation v2, "The proposal proposes or retires at least one record."; Violation v3, "No two of its records have one handle."; Violation v4, "No record is retired twice."; Violation v5, "Each handle an edge names is the handle of one of its records."

Edges: (record) imports DD-20261203-bkh9; (record) imports DD-20261203-1j3f; (record) imports DD-20261203-rqsw; (record) imports DD-20261203-mz1c; (v1) cites BR-20261202-w20k; (v4) cites BR-20261202-ew84; (record) cites ADR-20261202-09ta §Decision; (record) uses UL-20261202-za86; (record) uses UL-20261028-chtt; (record) uses UL-20261015-0twc

### `IO-20261203-as63: A proposal is sent to the service as one JSON object of its title, its records and its retirements` (IO)

```
Format: JSON (RFC 8259): one object, the body of recs-db's POST to the service's /changes, of content type application/json.

    {"op": "propose",
     "title": string,
     "records": [record, ...],
     "retires": [retirement, ...],
     "dry_run": true or false}

    record     = {"handle": handle, "kind": prefix, "title": string, "text": string,
                  "fields": {name: string or [string, ...], ...},
                  "parts": [{"kind": string, "key": string, "text": string, "stakeholder": string}, ...],
                  "cites": [{"to": handle or identifier, "rel": rel, "sections": [string, ...], "from": string}, ...],
                  "supersedes": [identifier, ...]}
    retirement = {"id": identifier, "reason": string}
    rel        = "CITES" / "USES" / "CALLS" / "IMPORTS" / "BELONGS_TO"

A handle is written "?" and its name, an identifier its category's prefix, "-" and its number, a prefix in capitals, as IO-20261203-7jmf gives them.

Each member, and what it spells of the proposal, DD-20261203-fzpa:
- op: "propose". It has no default.
- title: the proposal's title. It has no default.
- records: each proposed record, DD-20261203-rqsw, in the proposal's order. Absent, none.
- retires: each retirement, DD-20261203-mz1c: id, the identifier of the record to retire, and reason, the reason. Absent, none.
- dry_run: true has the service check the proposal and write nothing. Absent, false. It is no part of the proposal.

Each member of a record:
- handle, kind, title, text: the record's handle, its category's prefix, its title, and its text, in org, each handle in it written as above. None has a default.
- cites: each of the record's edges, DD-20261203-1j3f, but a supersession: to, the record the edge names; rel, the edge's kind, absent CITES; sections, each section the edge means, without its §, absent none, for the whole record; from, the key of the record's own part that holds the edge, absent, the whole record. A BELONGS_TO edge has no sections and no from. Absent, the record has no such edge.
- supersedes: the identifier each supersession edge names. Absent, none.
- fields and parts: what recs-db reads out of the text by the record's category, as IO-20261203-7jmf gives; a part with its kind (Interest, Step, Extension, Variation, Example, Section or Violation), its key, its text, and an interest's stakeholder. They are no part of the proposal: the text holds them. Absent, none.

recs-db writes the records and retirements in the order the proposal file holds them, and no member that is not listed here.

The service reads the members in any order. It refuses an object with a member it does not read, a member of another type than this record gives, or a value that breaks an invariant of DD-20261203-fzpa, DD-20261203-rqsw, DD-20261203-mz1c, DD-20261203-1j3f, DD-20261203-bkh9 or DD-20261203-kf90; it answers as IO-20261203-x0p7 gives.

Example, the proposal of IO-20261203-8x1n's example, as recs-db sends it:

    {"op": "propose", "title": "Define a quote",
     "records": [{"handle": "?quote", "kind": "UL", "title": "Quote",
                  "text": "The price offered for a set of line items, valid until its expiry date.\n",
                  "fields": {}, "parts": [],
                  "cites": [{"to": "BC-2", "rel": "BELONGS_TO"}],
                  "supersedes": []}],
     "retires": [{"id": "ADR-4", "reason": "Job notifications are sent by email,\nand no broker carries them.\n"}],
     "dry_run": false}

The proposal Define a quote proposes the term drafted as ?quote, in the bounded context BC-2, and retires ADR-4 for a reason of two lines.

Example, a successor whose step cites two examples:

    {"op": "propose", "title": "Renew loans for a fixed period",
     "records": [{"handle": "?renew", "kind": "UC", "title": "Renew a loan",
                  "text": "** Primary actor\nBorrower\n...",
                  "fields": {"actor": "Borrower", ...},
                  "parts": [..., {"kind": "Step", "key": "3a1", "text": "The library refuses the renewal."}],
                  "cites": [{"to": "BR-12", "sections": ["1", "3"], "from": "3a1"},
                            {"to": "UL-7", "rel": "USES"}],
                  "supersedes": ["UC-4"]}]}

?renew supersedes UC-4; its step 3a1 cites examples 1 and 3 of BR-12, the first edge's rel being CITES by default, and the use case as a whole uses UL-7. With no retires and no dry_run, it retires nothing and the service writes it. The rest of its text, fields and parts is left out here.

Example, refused:

    {"op": "propose", "title": "Define a quote",
     "records": [{"handle": "?quote", "kind": "UL", "title": "Quote", "text": "A price offered.\n",
                  "cites": [{"to": "BC-2", "rel": "BELONGS_TO"}, {"to": "?expiry", "rel": "USES"}]}]}

?expiry heads no record of the proposal, which breaks v5 of DD-20261203-fzpa; the service refuses the proposal and writes nothing.
```

Edges: (record) cites DD-20261203-fzpa; (record) cites DD-20261203-rqsw; (record) cites DD-20261203-mz1c; (record) cites DD-20261203-1j3f; (record) cites DD-20261203-bkh9; (record) cites DD-20261203-kf90; (record) cites IO-20261203-7jmf; (record) cites IO-20261203-8x1n; (record) cites IO-20261203-x0p7; (record) cites ADR-20261202-0v53 §Decision, §Consequences; (record) cites ADR-20261128-jkhk §Decision; (record) cites UC-20261202-gwsw §6; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261028-chtt; (record) uses UL-20261015-3avc; (record) uses UL-20261026-3m08; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-jvrn

### `IO-20261203-x0p7: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` (IO)

```
Format: JSON (RFC 8259): one object, the body of the service's answer to IO-20261203-as63, of content type application/json. The HTTP status tells which object it is:

    200  {"version": version, "proposal": identifier, "title": string, "ids": {handle: identifier, ...}}
    200  {"version": version, "dry_run": true}
    400  {"malformed": [{"at": string, "problem": string}, ...]}
    409  {"refused": [{"rule": string, "rows": [{column: value, ...}, ...]}, ...]}
    503  {"error": string}

Each member:
- version: the version of the record change, as ADR-20261202-3yct gives it: a time in UTC, RFC 3339, to the nanosecond, e.g. "2026-12-03T14:24:27.171941374Z".
- proposal: the identifier the service drew for the proposal, TRF, "-" and a number, e.g. "TRF-7".
- title: the proposal's title, as it was sent.
- ids: each handle of the proposal, with the identifier the service drew for its record.
- dry_run: true: the service checked the proposal and wrote nothing; version is the one the change would have taken.
- malformed: each place where the object does not hold the form of IO-20261203-as63: at, the member's path from "change", e.g. "change.records[0].handle"; problem, what is wrong there.
- refused: each write rule that refused the proposal: rule, its name; rows, what it found, each row an object of the rule's own columns.
- error: why the service could not apply the change.
Only a 200 without dry_run makes a proposal; every other answer writes nothing.

recs-db, reading: on a 200 without dry_run, writes the proposal's identifier and each record's identifier into the proposal file, as IO-20261203-8x1n gives; on any other answer, changes nothing in the file.

Example, made:

    {"version": "2026-12-03T14:24:27.171941374Z", "proposal": "TRF-7", "title": "Define a quote", "ids": {"?quote": "UL-36"}}

The service made the proposal TRF-7, Define a quote, under that version, and drew UL-36 for the record drafted as ?quote.

Example, checked only:

    {"version": "2026-12-03T14:24:27.171941374Z", "dry_run": true}

The proposal would be made under that version; nothing was written, and no identifier was drawn.

Example, refused:

    {"refused": [{"rule": "a_proposal_retires_only_a_standing_record",
                  "rows": [{"proposal": "TRF-7", "retired": "ADR-4", "status": "Retired", "version": "2026-11-30T09:12:00.000000000Z", "reason": "Job notifications are sent by email."}]}]}

The proposal would retire ADR-4, which another change retired under that version, for that reason; nothing was written.
```

Edges: (record) cites IO-20261203-as63; (record) cites IO-20261203-8x1n; (record) cites ADR-20261202-3yct §Decision; (record) cites ADR-20261202-00dr §Decision; (record) cites ADR-20261128-dwfj §Decision; (record) uses UL-20261202-vjda; (record) uses UL-20261202-za86; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-0twc

### `IO-20261203-wfrx: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` (IO)

```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is DD. A block is as IO-20261203-7jmf gives it.

    dd-text    = "#+begin_src lean" LF *import lean "#+end_src" LF
    import     = "import «" name "»" LF   ; name as IO-20261203-7jmf gives it
    lean       = 1*line                   ; Lean 4 source, as Lean's grammar gives it
    invariant  = docstring 2SP "v" key " : " 1*(VCHAR / SP) LF
    key        = 1*DIGIT
    docstring  = 2SP "/-- " 1*(VCHAR / SP) " -/" LF

Each part:
- Violation: each invariant of the type, a field of its structure named v and a number: its key that name (v1, v2…), its text the invariant's docstring, between "/-- " and " -/". A citation names it as a section, §v2.
A data description has no fields; one with no invariant has no parts.

The writer:
- writes the Lean in one block of language lean, and nothing outside it;
- opens the block with an import of each data description the type is built from, naming it by its handle or identifier, and writes an IMPORTS edge to each, as IO-20261203-7jmf gives;
- defines one type: a structure, a thing made of named fields, or an inductive, a thing that is one of several cases;
- opens the type's docstring with what the type is, in the indicative ("A retirement is …"), and gives each field and each case a docstring of one sentence that says what it is;
- writes each invariant of the type as a field named v and its number, numbered from 1 in order, its type the proposition that holds, its docstring the invariant in one sentence;
- may define, after the type, a function on it that an invariant or another data description names, with a docstring of one sentence;
- writes no comment but a docstring.

recs-db, reading:
- reads the block's import lines and invariants, and nothing else of the Lean;
- refuses a data description whose text holds anything outside its one lean block, whose imports and IMPORTS edges do not name the same records, or whose invariants are not numbered 1, 2, 3… in order; pointing at the line.

Whether the Lean compiles is not read from the text; compiling it tells, as UC-20261202-n4ej §2b gives.

Example:

    #+begin_src lean
    import «?identifier»

    /-- A retirement is a record a proposal would retire, with the reason the proposal gives. -/
    structure Retirement where
      /-- The identifier of the record to retire. -/
      record : Identifier
      /-- Why the proposal retires the record. -/
      reason : String
      /-- The reason is not empty. -/
      v1 : reason ≠ ""
    #+end_src

One type, Retirement, built from the data description drafted as ?identifier, which the record's IMPORTS edge names too; one Violation, key v1, "The reason is not empty.", cited as §v1.
```

Edges: (record) cites IO-20261203-7jmf; (record) cites UC-20261202-n4ej §1, §2b; (record) uses UL-20261015-0twc; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-aycy

### `IO-20261203-7jmf: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` (IO)

Supersedes: IO-20261203-8wg2

```
Grammar (ABNF, RFC 5234), for a record in a file written in org mode.

    record       = heading edges text
    heading      = h1 name SP title LF
    name         = handle / identifier
    handle       = "?" 1*(%x61-7A / DIGIT / "-")
    identifier   = prefix "-" 1*DIGIT / prefix "-" 8DIGIT "-" 4(%x61-7A / DIGIT)
    prefix       = 1*4(%x41-5A)
    title        = 1*(VCHAR / SP)
    edge         = edge-name ":" SP value
    edge-name    = "KIND" / "SUPERSEDES" / "BELONGS_TO" / "CITES" / "USES"
                   / "CALLS" / "IMPORTS" / "IDENTIFIER"
    citation     = name [SP section *(", " section)] [SP "from" SP part-key]
    section      = "§" 1*(VCHAR except ",")
    part-key     = 1*VCHAR
    text         = 1*(line / block)  ; up to the next h1 line outside a block, or the end of the file
    h1           = "* "
    edges        = ":PROPERTIES:" LF 1*(":" edge-name ":" SP value LF) ":END:" LF
    block        = "#+begin_" block-name *(SP / VCHAR) LF *line "#+end_" block-name LF
    block-name   = "src" / "example" / "export" / "quote" / "verse" / "center" / "comment"

VCHAR, here and in the grammars that build on this one, is any character but a line break and a space. Keywords, property keys and block names are read in any case, as org reads them: =#+title:=, =:Kind:= and =#+BEGIN_SRC= are =#+TITLE:=, =:KIND:= and =#+begin_src=.

The value each edge takes:

    KIND         = prefix
    SUPERSEDES   = identifier *(", " identifier)
    BELONGS_TO   = name
    CITES, USES, CALLS, IMPORTS = citation *("; " citation)
    IDENTIFIER   = identifier

Each part of a record:
- name: a handle or an identifier. A handle names a record the file proposes, until the service draws its identifier; an identifier names a record the records database holds. It has no default.
- title: the record's title, the rest of the heading line. It has no default.
- KIND: the prefix of the record's category. It has no default.
- SUPERSEDES: each record the record supersedes. Absent, it supersedes none.
- BELONGS_TO: the bounded context a term belongs to. Absent, the record belongs to none.
- CITES, USES, CALLS, IMPORTS: the record's edges of that kind, each a citation. Absent, the record has none of that kind.
- citation: the record cited, then each section of it the edge means, then, where one part of the citing record holds the edge, "from" and that part's key. Without sections it means the whole record; without "from" the whole citing record holds it.
- IDENTIFIER: the identifier the service drew for the record's handle. Absent, the service has not yet answered.
- text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-gkx5 gives, a business rule's parts as IO-20261203-5jnz gives, an architectural decision's as IO-20261203-8r65 gives, a data description's as IO-20261203-wfrx gives; a record of any other category has no fields and no parts. It has no default.

The writer:
- writes each heading and each edge on one line, however long it runs;
- writes each edge name once in a record, and KIND in every record;
- names another record of the same file by its handle, in its text and its edges, and any other record by its identifier;
- writes no IDENTIFIER: recs-db writes it;
- writes a text artifact of the record (CSS, HTML, SVG, the source of a diagram, a data description's Lean) in a block, and, inside a block, puts a comma before each line that begins with "*", ",*", "#+" or ",#+", as org requires.

recs-db, reading:
- reads edge names in any case, and handles and identifiers as written, case and all;
- reads the edges in any order, and keeps the records in the order the file holds them when it sends them;
- reads a block whole and reads nothing inside it but a data description's Lean, as IO-20261203-wfrx gives: no line of a block is a heading, an edge, or a part of IO-20261203-gkx5, IO-20261203-5jnz or IO-20261203-8r65, whatever it begins with;
- sends the text as the file holds it, blocks and all, with the fields and parts it reads out of it;
- refuses the whole file, and sends nothing, where a record has an edge name it does not read, no KIND, a KIND that is no category's prefix, an edge name twice, or a line in its edges that is no edge; where two records are headed by one handle; where a handle in an edge or a text heads no record of the file; or where a record has KIND F or UW, since features and user workflows are no longer drafted, pointing at its :KIND: line;
- points each refusal at its place: the file's path, a colon and the number of the line, counted from 1.

Example, a new term:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-2
    :USES: ?quote
    :END:
    The last day on which a ?quote can be accepted.

A new term, Expiry date, in the bounded context BC-2. Its text and its USES name the term its file heads ?quote; the service replaces both with the identifier it draws for ?quote.

Example, a successor whose step cites two sections:

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :SUPERSEDES: UC-4
    :CITES: BR-12 §1, §3 from 3a1
    :USES: UL-7
    :END:

UC-4 is superseded by the use case drafted as ?renew; its step 3a1 cites examples 1 and 3 of BR-12, and the use case as a whole uses UL-7. Its text is left out here.

Example, refused:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :USE: ?quote
    :END:

USE is no edge name recs-db reads, so it refuses the file, pointing at the line of :USE:, rather than send a term with no edge to ?quote.

Example, a feature, refused:

    * ?export Export takes a saved filter
    :PROPERTIES:
    :KIND: F
    :END:

recs-db refuses the file, pointing at the line of :KIND: F: a feature is no longer drafted, and what it would say goes into records of other kinds.

Example, a UI record whose text holds HTML in a block:

    * ?review-screen The review screen
    :PROPERTIES:
    :Kind: UI
    :END:
    The review screen lists the proposal's records:
    #+begin_src html
    <ol>
    2. not a step
    </ol>
    #+end_src

:Kind: is read as KIND. The line "2. not a step" is inside a block, so recs-db reads it as part of the text and as nothing else; the record is sent with the block in its text.
```

Edges: (record) cites IO-20261203-gkx5; (record) cites IO-20261203-5jnz; (record) cites IO-20261203-8r65; (record) cites ADR-20261202-00dr §Consequences; (record) cites ADR-20261202-tce7 §Decision; (record) cites ADR-20261202-0v53 §Decision; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-3avc; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-jvrn; (record) uses UL-20261015-aycy; (record) uses UL-20261027-1z2h; (record) cites IO-20261203-wfrx

### `IO-20261203-8x1n: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` (IO)

Supersedes: IO-20261203-z7x3

Edges: (record) cites IO-20261203-7jmf; (record) cites ADR-20261202-0v53 §Decision, §Consequences; (record) cites ADR-20261202-00dr §Decision, §Consequences; (record) cites BR-20261202-w20k; (record) cites UC-20261202-gwsw §6; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-x3nr; (record) uses UL-20261202-zd85; (record) uses UL-20261015-5dhq

### `IO-20261203-ee61: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes` (IO)

Supersedes: IO-20261203-v6d1

Edges: (record) cites IO-20261203-7jmf; (record) cites IO-20261203-8x1n; (record) cites ADR-20261202-0v53 §Context, §Consequences; (record) cites UC-20261202-htdx §4; (record) cites BR-20261202-fkdw; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261202-zd85; (record) uses UL-20261015-5dhq

### `IO-20261203-gt7r: A review file holds the proposal's name and status, each record's text and each retirement's reason` (IO)

Supersedes: IO-20261203-ezpt

Edges: (record) cites IO-20261203-7jmf; (record) cites UC-20261202-h0xd §3; (record) cites UI-20261203-wc6q; (record) cites BR-20261202-w20k; (record) uses UL-20261202-za86; (record) uses UL-20261028-wm45; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261202-6rs9; (record) uses UL-20261202-71v4; (record) uses UL-20261015-0twc

### `UI-20261203-wc6q: The reply that shows a proposal` (UI)

Supersedes: UI-20261203-483q

Edges: (record) cites UC-20261202-h0xd §3; (record) cites UC-20261202-kcn4 §2; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261128-yyb8; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy; (record) uses UL-20261015-qzvs; (record) uses UL-20261202-za86; (record) cites IO-20261203-gt7r

## Invalidated sentences

Standing records only, quoted exactly as the records database holds them (read 2026-12-03). None is written before the record keeper agrees.

Count: 4 items, all in `IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`, all held by `IO-20261203-7jmf`, invalidated by `IO-20261203-wfrx` (a data description's parts are read from inside its Lean block).

1. Its "text" entry:
   ```
   - text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-gkx5 gives, a business rule's parts as IO-20261203-5jnz gives, an architectural decision's as IO-20261203-8r65 gives; a record of any other category has no fields and no parts. It has no default.
   ```
   Replacement:
   ```
   - text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-gkx5 gives, a business rule's parts as IO-20261203-5jnz gives, an architectural decision's as IO-20261203-8r65 gives, a data description's as IO-20261203-wfrx gives; a record of any other category has no fields and no parts. It has no default.
   ```
2. The writer's text artifacts (Lean was not among them):
   ```
   - writes a text artifact of the record (CSS, HTML, SVG, the source of a diagram) in a block, and, inside a block, puts a comma before each line that begins with "*", ",*", "#+" or ",#+", as org requires.
   ```
   Replacement:
   ```
   - writes a text artifact of the record (CSS, HTML, SVG, the source of a diagram, a data description's Lean) in a block, and, inside a block, puts a comma before each line that begins with "*", ",*", "#+" or ",#+", as org requires.
   ```
3. recs-db reading a block:
   ```
   - reads a block whole and reads nothing inside it: no line of a block is a heading, an edge, or a part of IO-20261203-gkx5, IO-20261203-5jnz or IO-20261203-8r65, whatever it begins with;
   ```
   Replacement:
   ```
   - reads a block whole and reads nothing inside it but a data description's Lean, as IO-20261203-wfrx gives: no line of a block is a heading, an edge, or a part of IO-20261203-gkx5, IO-20261203-5jnz or IO-20261203-8r65, whatever it begins with;
   ```
4. recs-db sending the text:
   ```
   - sends the text as the file holds it, blocks and all, with the fields and parts it reads out of the text outside its blocks;
   ```
   Replacement:
   ```
   - sends the text as the file holds it, blocks and all, with the fields and parts it reads out of it;
   ```

Repointed, not invalidated (the question under "Open"): `IO-20261203-z7x3` (twice in its text, once in its edges), `IO-20261203-v6d1` (`8wg2` and `z7x3`, twice each in its text, once each in its edges), `IO-20261203-ezpt` (`8wg2` once in its text and its edges; `UI-20261203-483q` in its edges), `UI-20261203-483q` (`IO-20261203-ezpt` in its edges).

## Checked and still true

- `UC-20261202-n4ej §1, §2b: Draft a record in its category's form` ("The recs files give the agent the template and the examples for the record's category"; "The record is a data description whose Lean does not compile"): `IO-20261203-wfrx` is the data description's template, its example a data description of this change; the compile is §2b's, and the text form leaves it there. Its var 2' and var 2b hold.
- `UL-20261202-za86: Proposal` ("One or more record changes submitted together for the record keeper's agreement"): `DD-20261203-fzpa §v2: A proposal is its title, the records it proposes and the records it would retire` is its "one or more".
- `UL-20261026-3m08: Identifier` ("its category's prefix, then what is unique to it in that category"): the number is what is unique; the dated form is unique too, and the term holds for both.
- `UL-20261015-3avc: Category` ("The kind a record is. It gives the record its form and the prefix of its identifier"): `Category` is its thirteen kinds.
- `BR-20261202-w20k: A proposal has a title`, `BR-20261202-ew84: One status change per record per record change`, `BR-20261203-rqpt: A term belongs to one bounded context`: each stated again as an invariant, and cited from it.
- `ADR-20261202-00dr: Number each kind of record, and proposals, from a sequence of its own that the service draws`, `ADR-20261202-0v53: Send each record change as its smallest unique representation`, `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`, `ADR-20261202-3yct: Pass each version between the service and its clients as a string, to the nanosecond`, `ADR-20261128-jkhk: Serve the records service over HTTP`, `ADR-20261128-dwfj: Hold the write rules in the records service`: what the records here build on.
- `IO-20261203-gkx5`, `IO-20261203-5jnz`, `IO-20261203-8r65`: say nothing of a data description.
- `rework.org` "Data descriptions", the line "A data description has two fields: its Lean, pure code with no comments, and its description, in English, kept apart": replaced by the line after it (2026-11-28), which this change follows.

## Dry run

Run 2026-12-03 (UTC) on a fresh throwaway store in the session's scratchpad; the standing store (served on port 4790) was not written, and afterwards still held no DD record and its seven IO records. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). The service ran against it with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`, started three seconds after the load, and each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`. Replayed in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`. Every projection (UL, UC, BR, ADR, IO, UI, BC, DD, F, UW, MSG) and `check citations` (21 lines) then matched the standing store's line for line.

The Lean, first: the seven modules, each named by its record's identifier (`DD-20261203-fzpa.lean`…), in a Lake project with every module a root and `autoImplicit` off, Lean 4.36.0:

```
✔ [2/16] Built «DD-20261203-bkh9»
✔ [4/16] Built «DD-20261203-e875»
✔ [6/16] Built «DD-20261203-kf90»
✔ [8/16] Built «DD-20261203-1j3f»
✔ [10/16] Built «DD-20261203-mz1c»
✔ [12/16] Built «DD-20261203-rqsw»
✔ [14/16] Built «DD-20261203-fzpa»
Build completed successfully (16 jobs).
```

Then the change (the first `check form`, before the eight identifiers were drawn again in Crockford's base 32, was refused by `identifier_form`; the run below is the one after):

```
== check form dd-proposal.json
The change would be applied; nothing was written.
exit 0
== propose dd-proposal.json
Applied at 2026-12-03T14:35:21.102652611Z
exit 0
== accept its 15
Applied at 2026-12-03T14:35:21.297062041Z
exit 0
== check citations, after
exit 1 (21 lines)
identical to before
== projection DD
DD-20261203-1j3f: An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports
DD-20261203-bkh9: A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes
DD-20261203-e875: A category is one of the kinds of record, named by its prefix
DD-20261203-fzpa: A proposal is its title, the records it proposes and the records it would retire
DD-20261203-kf90: An identifier is a record's category and a number from that category's own sequence
DD-20261203-mz1c: A retirement is the identifier of a record a proposal would retire, and the reason
DD-20261203-rqsw: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges
== projection IO
IO-20261203-5jnz: A business rule's text opens with its rule and numbers its examples
IO-20261203-7jmf: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text
IO-20261203-8r65: An architectural decision's text holds its context, decision and consequences, in that order
IO-20261203-8x1n: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason
IO-20261203-as63: A proposal is sent to the service as one JSON object of its title, its records and its retirements
IO-20261203-ee61: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes
IO-20261203-gkx5: A use case's text gives its fields and parts by its section headings and the keys of its lines
IO-20261203-gt7r: A review file holds the proposal's name and status, each record's text and each retirement's reason
IO-20261203-wfrx: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered
IO-20261203-x0p7: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle
== lineage IO-20261203-8wg2
Superseded by:
  IO-20261203-7jmf: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text (Accepted)
== lineage UI-20261203-483q
Supersedes:
  UI-20261202-nw1z: The reply that shows a proposal (Superseded)
  UI-20261128-5qtt: The reply that shows a proposal (Superseded)
Superseded by:
  UI-20261203-wc6q: The reply that shows a proposal (Accepted)
== check form, a rule citing DD-20261203-fzpa §v5
The change would be applied; nothing was written.
exit 0
== check form, a rule citing DD-20261203-fzpa §v9
The service refused the change:
  cited_section_exists
    record: BR-20261203-zz0b, referenced: DD-20261203-fzpa, section: v9
exit 1
```

The two citations at the end were checked, not proposed: a citation of `DD-20261203-fzpa §v5` joins its part, and one of §v9 is refused by `cited_section_exists`, so a data description's invariants are sections the write rules check. The 15 records add no line to `check citations`. The service was stopped by its pid.

What it does not show: the service today takes these records one operation each, under dated identifiers, so the run shows nothing of the proposal operation, handles, or the answer `IO-20261203-x0p7` gives, none of which exists yet; and no Lean compile, which the service does not run.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it. Checked against the words the taxonomy owns: none redefines a term; "category", "identifier", "title", "proposed", "retired", "section", "citation" and "version" are used as the ubiquitous language defines them.

- The ten new titles (1-10 above).
- The Lean type names: `Category`, `Handle`, `Identifier`, `Edge`, `ProposedRecord`, `Retirement`, `Proposal`.
- The Lean field, case and argument names: `name`; `category`, `number`; `handle`, `title`, `text`, `edges`; `record`, `reason`; `records`, `retirements`; the cases `uc`, `br`, `dd`, `io`, `ui`, `perf`, `sg`, `ul`, `adr`, `bc`, `f`, `uw`, `msg` and `supersedes`, `belongsTo`, `cites`, `uses`, `calls`, `imports`; their arguments `record`, `context`, `term`, `useCase`, `description`, `sections`, `part`; the functions `Edge.target`, `Edge.isBelongsTo`.
- The invariant field names `v1`, `v2`… and the part kind `Violation` for them (the service's and `rework.org`'s word).
- "Edge", "retirement" and "proposed record" as the names of three data descriptions: the first two are in the accepted I/O records' text, the third is `Proposed` and `Record` combined. "Invariant" and "docstring" (Lean's word) in the text form.
- The JSON member names, all of them the plan's (Task 5, Task 12): `op`, `title`, `records`, `retires`, `dry_run`; `handle`, `kind`, `text`, `fields`, `parts`, `cites`, `supersedes`; `to`, `rel`, `sections`, `from`; `id`, `reason`; `key`, `stakeholder`; in the answer `version`, `proposal`, `ids`, `malformed` (`at`, `problem`), `refused` (`rule`, `rows`), `error`.
