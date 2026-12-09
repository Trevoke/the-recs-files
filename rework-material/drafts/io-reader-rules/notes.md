# Notes: what recs-db and the service do with a form they read or write leaves the I/O records, for business rules that cite them

One proposal, `proposal.org`, source record `?br-strict`. It holds:
- nine new business rules;
- thirteen I/O successors, which supersede IO-71 to IO-82 (all but IO-83) and IO-84;
- one UI successor, which supersedes UI-53;
- eleven moved edges of five records.

Nothing is retired, and no term is new.

The rulings it carries are in rework.org, under "Form questions, rulings
2026-12-09", I/O:
- (7), (8), (9), (10), (11);
- "The words", "Reader lists", "Writer lists";
- "On the I/O reader-rules draft" (the second round): every reader sentence
  leaves, and so does each who-reads and who-writes sentence; UI-53 takes a
  successor; a title check against the store is form; "Each rule:" also opens
  keyword and edge-name entries; IO-72 keeps its title.

Background: `rework-material/gap-answers-best-guess.md`, "## IO", questions
1 to 6. Where they differ, the rulings hold. Strict reading is a business
rule, not an architectural decision (question 4).

Opened with `./recs-db show` before use:
- IO-71 to IO-85, UI-46, UI-47, UI-52, UI-53;
- BR-66, BR-70, BR-75, BR-80, BR-89, BR-90, BR-91, BR-92;
- ADR-104, ADR-108, ADR-114, ADR-134;
- DD-37, DD-43;
- UC-97, UC-101, UC-108, UC-119.

Also read:
- `./recs-db projection` for BR, UI and UL;
- `./recs-db lineage UI-45` (successor: UI-52);
- `./recs-db cited-by` for every superseded record;
- the refusals in `recs_db/lib/recs_db/proposal_file.ex` and
  `record_in_file.ex`, to get the line each example points at.

`./recs-db check form proposal.org` gives "The change would be applied;
nothing was written." (status 0).

## Strict reading

Strict reading is how every reader list ended: refuse the whole file, send
nothing, and point at the line. IO-84 says how it points: "the file's path, a
colon and the number of the line, counted from 1". IO-80 says the same of the
service: it refuses an object with a member it does not read, a member of the
wrong type, or a value that breaks an invariant. The service writes nothing,
and IO-77 gives its answer.

Ruling (10) says strict reading is stated once, so `?br-strict` holds both
readers. The form is the grammar, the entries and the writer lines, since the
writer lists are form. Under the second round's ruling, a title checked
against the records database counts as a writer line too.

## The business rules (all titles candidates)

Each one has the form of `IO-74: A business rule's text opens with its rule and numbers its examples`
(now `?io-74`), and the shape of
`BR-92: A proposal moves each edge of a standing record to a record it supersedes`
and `BR-75: A term belongs to one bounded context`. Each title is a sentence,
following `BR-90: A record's title is short and tells a reader of its category why and when to open it`.
Each one cites the I/O records it covers, which
`BR-66: A record has edges only to its own category and the categories its category points to`
allows.

1. `?br-strict` A file or object not wholly in its form is refused whole. *Changed in the second round.*

   recs-db sends a file only where each line is in the form its I/O record
   gives, by its grammar, its entries and what its writer does, reading case
   and order as `?br-case` gives. The forms are ?io-71, ?io-72, ?io-74,
   ?io-75, ?io-76, ?io-78, ?io-79, ?io-81, ?io-82 and ?io-84. Where a line is
   not in its form, recs-db refuses the whole file, sends nothing, and points
   at the line (path, colon, line number from 1).

   The service makes a proposal only where each member of the object is one
   ?io-80 gives, of its type, and each value keeps every invariant of DD-43,
   DD-45, DD-39, DD-38, DD-37, DD-41 and DD-42. Otherwise it refuses the
   whole object, writes nothing, and answers as ?io-77 gives.

   Examples:
   1. each line is in its form
   2. a block has no end line
   3. one record of two has an edge name recs-db does not read
   4. a removal has text under it
   5. a data description's invariants skip a number
   6. a retirement gives a title the records database does not hold
   7. the object sent holds a member the service does not read (new)
   8. a value breaks an invariant (new)
2. `?br-case` A file or object is read in any case or order only where this rule says. *Changed.*

   recs-db reads some things loosely:
   - a keyword's name, an edge's name and a block's name, in any case, as
     org does;
   - a record's edges in any order;
   - a use case's sections in any order, each once.

   The service reads an object's members in any order, as JSON does. Every
   other word of a form is read as written: Retire, Move and Remove, each
   handle and each identifier.

   Examples:
   1. edge name in lowercase
   2. keyword name in lowercase
   3. edges in another order
   4. Retire in lowercase, refused
   5. a use case gives its Scope before its Primary actor (new)
   6. a use case gives its Scope twice, refused (new)
   7. the object gives its title after its records (new)

   Example 4 and example 6 do not cite `?br-strict`, since `?br-strict` cites
   `?br-case` and no chain of edges may lead back
   (`BR-67: No chain of edges leads back to the record it starts from`).
3. `?br-as-held` recs-db sends a file's records as the file holds them. *Unchanged, but it now cites `?io-80`.*

   recs-db sends each record's text as the file holds it, blocks whole. It
   sends records, retirements, moves and removals in the file's order.

   Examples:
   1. a block holds a line that reads like a step
   2. a revision removes a record before it adds one
4. `?br-block` recs-db reads no line of a block as a heading, an edge or a section. *New.*

   recs-db reads no line of a block (?io-72) as a heading, an edge or a
   section, whatever the line begins with. The exception is where the
   category's form reads inside a block, as ?io-82 reads a data
   description's invariants. Each heading, edge and section is as ?io-74,
   ?io-75, ?io-76, ?io-81 and ?io-84 give it.

   Examples:
   1. a line in a block reads like a step
   2. a line in a block reads like an edge
   3. a data description's block holds its invariants
5. `?br-invariants` recs-db refuses a file whose proposal would break an invariant the file shows. *Unchanged.*

   It cites `DD-43 §v3, §v5, §v6, §v8: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`:
   - §v3: no two of its records have one handle
   - §v5: each handle an edge names is the handle of one of its records
   - §v6: each move of an edge goes to one of its records
   - §v8: the source record is one of its records or a record it retires

   Examples 1 to 4, as before.
6. `?br-once` recs-db does not send a file twice. *Unchanged.* Examples 1 to 3, as before.
7. `?br-written` recs-db writes into a file the identifiers the service drew for it. *Unchanged,* but it now cites `?io-77` (the first draft cited IO-77, which it superseded) and `?ui-53` from 5. Examples 1 to 5, as before.
8. `?br-refusal-line` recs-db points a refusal of the service at the heading of the record it names. *New.*

   Where the service refuses a proposal with a finding that names a handle
   of it, or the identifier of a record it retires (?io-77), recs-db points
   at the line of that record's heading in the proposal file (?io-79). It
   gives the line as `?br-strict` gives it.

   Examples:
   1. the refusal names a handle
   2. the refusal names a retired record
9. `?br-review` recs-db writes a review file whole, at the path it is asked to write it to. *New.*

   recs-db writes a review file whole, as ?io-73 gives it, at the path it is
   asked to write it to.

   Example: Ola asks for the review file of her proposal.

### How the refusals are grouped

- **`?br-strict`** takes each fault against a form: the grammar, an entry or
  a writer line, whether recs-db or the service is reading. It does not list
  the faults, because the I/O records already hold each one (BR-89). Two
  judgements:
  - IO-76's refusal of "a line … that is none of the lines that section
    holds" is form, from IO-76's own section entries.
  - IO-76's "one section twice" was held by no form. It now sits in
    `?br-case` ("in any order, each once"). The writer's order still refuses
    a section written twice.
- **`?br-invariants`** takes the DD-43 invariants that recs-db refuses before
  sending, so it can point at the line.
- **`?br-once`** takes a file that was already sent.

## Where each reader sentence went

Who-reads and who-writes sentences are dropped (ruling (7)):
- IO-73: "written by recs-db, in org mode, for a person to read, and recs-db
  never reads it". "In org mode" stays, as "The review file is in org mode."
- IO-78 and IO-79: "read by recs-db, and written by the agent or the record
  keeper". Their USES edges to UL-6 Record keeper and UL-74 Agent go with it.

The reader sentences, record by record:

- **IO-71**: "recs-db reads handles and identifiers as written, case and all"
  is dropped. `?br-case` holds it.
- **IO-72**:
  - the "recs-db, reading:" list:
    - "reads a block whole" is held by its grammar;
    - "reads no line … as a heading, an edge or a section" goes to the new
      `?br-block`;
    - "sends the block as the file holds it" goes to `?br-as-held`;
    - the refusal goes to `?br-strict`.
  - "Block names are read in any case, as org reads them" is dropped.
    `?br-case` holds it.
- **IO-73**: "recs-db writes the file whole, at the path it is asked to write
  it to" goes to the new `?br-review`. No rule held it.
- **IO-74**: "recs-db refuses a business rule whose text does not open with
  'Rule: ', or with two examples of one number" is dropped. `?br-strict`
  holds it, by the grammar and the writer line "numbers the examples from 1,
  in order".
- **IO-75**: "recs-db refuses an architectural decision with a section
  missing, out of order, twice, or of another name" is dropped. `?br-strict`
  holds it, by the grammar and the writer line "in this order, each once".
- **IO-76**:
  - "recs-db reads the sections in any order" goes to `?br-case`, as "each
    once";
  - "It refuses …" is dropped, since `?br-strict` holds it, by the fields
    with no default, section-name, and the section entries.
- **IO-77**: the "recs-db, reading:" line goes to `?br-written`. "Only a 200
  without dry_run makes a proposal; every other answer writes nothing" stays:
  it is what the answer means.
- **IO-78**:
  - keyword names in any case, and Retire, Move and Remove as written, go to
    `?br-case`;
  - "sends … in the order the file holds them" goes to `?br-as-held`;
  - the refusals go to `?br-strict`, except the handle-headed record carrying
    an IDENTIFIER, which goes to `?br-once`;
  - "once the service answers, writes … an IDENTIFIER" goes to `?br-written`.
- **IO-79**:
  - case goes to `?br-case`, and order to `?br-as-held`;
  - the refusals go to `?br-strict`, except the source record (to
    `?br-invariants` §v8) and the proposal keyword already there (to
    `?br-once`);
  - the write-back goes to `?br-written`;
  - "A refusal of the service that names a handle … recs-db points at the
    line of that record's heading" goes to the new `?br-refusal-line`.
- **IO-80**, "The service reads … refuses":
  - "reads the members in any order" goes to `?br-case`. No BR or DD held
    it.
  - "It refuses an object with a member it does not read, a member of
    another type …, or a value that breaks an invariant of DD-43 … DD-42" goes
    to `?br-strict`. No BR or DD held it: the DDs give the invariants, but
    none says the service refuses whatever breaks them. The DD list moves
    with the sentence, so ?io-80 drops its CITES edges to DD-37 and DD-41 and
    its USES edge to UL-77 Invariant.
  - "keeps source with the proposal, a handle as the identifier it draws for
    it" is placed only in part; see the open questions.
- **IO-81**:
  - "recs-db:", "sends the text as it holds each edge" is held by
    `?br-as-held`. "The service replaces a handle in it with the identifier
    it draws, and leaves a description as it is" is held by
    `ADR-108 §Consequences: Number each category of record, and proposals, from a sequence of its own that the service draws`
    ("which the service replaces, in the records' text and edges, with the
    number it draws") and
    `ADR-114 §Decision, §Consequences: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`
    ("An edge moved to a successor keeps its words"). It is dropped.
  - "recs-db:", "wherever it shows a record's text … writes each edge written
    as cited gives with the citation … as its description, and each written
    as described gives as the text holds it, the text as it stood at the
    version read" is held by `ADR-114 §Decision` ("recs-db will fill in the
    record name of that record wherever it shows the text … and recs-db will
    show those words") and
    `ADR-134 §Consequences: Move an edge to a superseded record's successor, in place`
    ("A record's text names what its edges name, as of any version"). It is
    dropped, and ?io-81's "Shown:" examples stay.
  - "recs-db:", "reads no edge inside a block" goes to `?br-block`.
  - "The service:", "where it moves an edge, rewrites its name and sections,
    wherever the text cites it, … and never rewrites a description" is held
    by `ADR-134 §Decision` ("rewrite the text of the record that holds the
    edge where it cites it") and `ADR-114 §Consequences`. It is dropped, and
    ?io-81 drops its CITES edge to ADR-134 and its USES edge to UL-71
    Version.
- **IO-82**:
  - the "recs-db, reading:" list goes to `?br-strict` (the refusal) and
    `?br-block` (it reads the invariants inside the block);
  - "Whether the Lean compiles is not read from the text; compiling the Lean
    file tells" is dropped. `UC-108 §2b, §var 2b: Draft a record in its category's form`
    holds it:
    - §2b: a data description whose Lean does not compile
    - §var 2b: the system compiles the Lean, or the record keeper does
- **IO-84**:
  - the "recs-db, reading:" list goes to `?br-case`, `?br-block`,
    `?br-as-held`, `?br-strict` and `?br-invariants`, as in the first round;
  - "Keywords and property keys are read in any case, as org reads them" is
    dropped. `?br-case` holds it.

The writer lines that leave are IO-84's "writes no IDENTIFIER: recs-db writes
it" and IO-79's "writes no proposal keyword: recs-db writes it". Both go to
`?br-written`, and the refusal they guard to `?br-once`.

What stays, as not a reader sentence:
- the examples, refused examples included (ruling (8)), with what recs-db or
  the service does in them;
- IO-80's writer paragraph, "recs-db writes the records, retirements and
  moves in the order the proposal file holds them …", which is a writer list
  and stays (rework.org logs its overlap with `?br-as-held`);
- IO-80's member entry "fields and sections: what recs-db reads out of the
  text …", which describes the member;
- the grammar notes "no line inside one is read by this grammar" in IO-74,
  IO-75 and IO-76, which speak of the grammar, not a reader;
- IO-73's "its form may change from one release of recs-db to the next".

## The successors

Each changes only what is listed here, its list word, and the citations of
other superseded records, which now name their handles.

| Successor | What left | List word |
|---|---|---|
| ?io-71 | the reader sentence | "Each part of a name:" becomes "Each rule:" |
| ?io-72 | reader list; "Block names are read in any case …"; USES UL-49, UL-63, UL-78 | none: it has no list of entries |
| ?io-73 | who-writes and who-reads sentence; "recs-db writes the file whole …" | "Each part:" becomes "Each rule:" |
| ?io-74 | refusal sentence | "Each section:" already |
| ?io-75 | refusal sentence | "Each section:" already |
| ?io-76 | reader and refusal sentences | "Within its sections, a use case's text has a section of its own for each interest, step, extension and variation:" becomes "Each section:" |
| ?io-77 | reader line | "Each member:" already |
| ?io-78 | reader list; who sentence; USES UL-6, UL-74 | "Each part:" becomes "Each rule:" |
| ?io-79 | reader list; writer line on the proposal keyword; who sentence; service-refusal sentence; CITES ADR-129; USES UL-6, UL-74 | "Each part:" becomes "Each rule:" |
| ?io-80 | service reading sentences; CITES DD-37, DD-41; USES UL-77 | "Each member, and what it spells …" and "Each member of a record:" kept |
| ?io-81 | "recs-db:" and "The service:" lists; CITES ADR-134; USES UL-71 | "Each part of an edge written in a record's text:" becomes "Each rule:" |
| ?io-82 | reader list; "Whether the Lean compiles …" | "Each section:" already |
| ?io-84 | reader list; writer line on IDENTIFIER; "Keywords and property keys are read in any case …" | "Each part of a record:" becomes "Each rule:" |
| ?ui-53 | "as IO-78 gives" and its CITES edge | a UI record takes no list word |

Two judgements on the list words:
- IO-76's field list keeps "Each field, …:". Fields are not sections, and
  "The words" gives no word for them.
- IO-80's two lists keep their wording. Both open "Each member", and the
  words after it name which object and what it spells: DD-43, which only that
  line cites for the members.

Ruling (11) says entries are sections, but IO-84 gives an I/O record no
sections. This is the same matter as UI-49's keys, logged in rework.org. The
entries are not made sections.

?io-77's example still says "recs-db points at its heading in the proposal
file, as ?io-79 gives". ?io-79 still gives the heading, though no longer the
pointing, and an I/O record cannot cite a business rule (BR-66). It is left as
it stands.

## Moves

Every edge of a standing record to a superseded record moves, in place, to
its successor, as BR-92 and `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
give. The edges between records this proposal supersedes are not moved: each
successor cites the other's handle. Most of the first round's moves are now
of that kind, since their records (IO-73, IO-74, IO-75, IO-76, IO-80, IO-81,
UI-53) are now superseded.

| Record | Edge | To |
|---|---|---|
| UC-92 | CITES IO-73 from 3 | ?io-73 |
| UC-97 | CITES UI-53 from 4 | ?ui-53 |
| UC-101 | CITES IO-78, IO-79, IO-80, each from 1 | ?io-78, ?io-79, ?io-80 |
| UC-108 | CITES IO-74, IO-75, IO-76, IO-82, from 1; IO-82 from 2b | ?io-74, ?io-75, ?io-76, ?io-82 |
| UI-47 | CITES IO-73 | ?io-73 |

Checked by a script against `./recs-db --json cited-by` for each of the 14
superseded records, leaving out records this proposal supersedes:
needed 11, held 11, missing 0, extra 0.

## Open questions and what could not be placed

1. IO-80's "keeps source with the proposal, a handle as the identifier it
   draws for it" is placed only in part, and dropped from ?io-80.
   - `DD-43: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`
     holds that a proposal has its source record.
   - ADR-108 §Consequences holds that the service replaces each handle "in
     the records' text and edges" with the number it draws.
   - No record says the source record is kept as the identifier drawn for
     its handle. Does it need a rule, or does ADR-108's successor take it?
2. The service's reading in IO-81 ("The service:", and the handle
   replacement in "recs-db:") is held by ADR-108 §Consequences,
   ADR-114 §Decision, §Consequences and ADR-134 §Decision. No standing
   business rule or data description holds it. A business rule would restate
   those decisions, so none was drafted. Is that right, or should a rule
   hold it, citing them?
3. Already logged in rework.org (second round):
   - the UI record for the refusal's words;
   - refused examples for IO-74, IO-75, IO-76 and IO-82;
   - no use case path to the vision;
   - no I/O record for a revision's answer;
   - a proposal file with an IDENTIFIER and no keyword;
   - the overlap of `?br-as-held` with IO-80's writer line.

## Faults found, not fixed

- ?io-79's first writer line ends "gives,;". It is carried over as it
  stands.
- The first draft's `?br-written` cited IO-77, a record the same proposal
  superseded, and `check form` did not refuse it. This draft cites `?io-77`.
  A write rule may be missing: should a proposal's record be refused for
  citing a record that same proposal supersedes?
