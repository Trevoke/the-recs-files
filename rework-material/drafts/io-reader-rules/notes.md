# Notes: what recs-db does with a file it reads leaves the I/O records, for business rules that cite them

One proposal, `proposal.org`, source record `?br-strict`. It holds six new
business rules, six I/O successors, and twelve moved edges of nine records.
Nothing is retired, and no term is new. The rulings it carries are in
rework.org, under "Form questions, rulings 2026-12-09", I/O: (7), (8), (9),
"The words", (10), (11), "Reader lists", "Writer lists". Background:
`rework-material/gap-answers-best-guess.md`, "## IO", questions 1 to 6. Where
they differ, the rulings hold: strict reading is a business rule, not an
architectural decision (question 4).

Opened with `./recs-db show` before use: IO-71 to IO-85, BR-66, BR-70, BR-75,
BR-80, BR-89, BR-90, BR-91, BR-92, ADR-108, ADR-134, DD-37, DD-43, UI-46,
UI-47, UI-52, UI-53, UC-97, UC-101, UC-108 and UC-119. Also read:
`./recs-db projection BR`, `UI` and `UL`; `./recs-db lineage UI-45`
(successor: UI-52); `./recs-db cited-by` for IO-71, IO-72, IO-74 to IO-82
and IO-84; and the refusals in `recs_db/lib/recs_db/proposal_file.ex` and
`record_in_file.ex`, to get the line each example points at.

`./recs-db check form proposal.org` gives "The change would be applied;
nothing was written." (status 0), on the first run.

## Strict reading

What "strict reading" means here comes from the reader lists themselves. Each
one ends the same way: recs-db "refuses the whole file, and sends nothing,
where …; pointing at the line" (`IO-72: A block is read whole, from its begin line to its end line`,
`IO-78: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`,
`IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`,
`IO-84: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`),
and IO-84 says how it points: "the file's path, a colon and the number of
the line, counted from 1". Gap-answers question 4 sums it up as "refuse
whatever the grammar does not read, and send nothing".

The rulings make the writer lists part of the form ("what the grammar cannot
say is still the form"). So the form is the grammar, the entries and what the
writer does, and the strict-reading rule refuses a line that breaks any one
of them.

## The new business rules (all titles candidates)

Each one has the form of `IO-74: A business rule's text opens with its rule and numbers its examples`
and the shape of `BR-92: A proposal moves each edge of a standing record to a record it supersedes`
and `BR-75: A term belongs to one bounded context`. Each title is a sentence,
following `BR-90: A record's title is short and tells a reader of its category why and when to open it`.
Each one cites the I/O records it covers, which
`BR-66: A record has edges only to its own category and the categories its category points to`
allows.

1. `?br-strict` recs-db refuses a whole file any line of which is not in its form.
   Rule: recs-db sends a file only where each line of it is in the form its
   I/O record gives, by its grammar, its entries and what its writer does
   (IO-71, ?io-72, IO-74, IO-75, IO-76, ?io-78, ?io-79, IO-81, ?io-82,
   ?io-84). Where a line is not, recs-db refuses the whole file and sends
   nothing, pointing at that line by the file's path, a colon and the line's
   number, counted from 1.
   Examples:
   - 1, the one where each line is in its form
   - 2, the one where a block has no end line
   - 3, the one where one record of two has an edge name recs-db does not read
   - 4, the one where a removal has text under it
   - 5, the one where a data description's invariants skip a number
   - 6, the one where a retirement gives a title the records database does not hold
2. `?br-case` recs-db reads a file in any case or order only where org does.
   Rule: recs-db reads three names in any case, as org reads them: a
   keyword's, an edge's and a block's. It also reads a record's edges in any
   order. It reads every other word of a file's form as written, including
   Retire, Move and Remove, each handle and each identifier.
   Examples:
   - 1, the one where Ola writes an edge name in lowercase
   - 2, the one where Ola writes a keyword's name in lowercase
   - 3, the one where a record's edges come in another order
   - 4, the one where Ola writes Retire in lowercase (refused, citing `?br-strict`)
3. `?br-as-held` recs-db sends a file's records as the file holds them.
   Rule: recs-db sends each record's text as the file holds it, each block
   whole with its lines as the file holds them. It sends the records,
   retirements, moves and removals in the order the file holds them.
   Examples:
   - 1, the one where a block holds a line that reads like a step
   - 2, the one where a revision removes a record before it adds one
4. `?br-invariants` recs-db refuses a file whose proposal would break an invariant the file shows.
   Rule: recs-db refuses a proposal or revision file, and sends nothing,
   where the file alone shows that its proposal would break
   `DD-43 §v3, §v5, §v6, §v8: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`:
   - §v3: two records headed by one handle
   - §v5: a handle in an edge or a text that heads no record of the file
   - §v6: a move to a name that heads no record of the file
   - §v8: a source record that is neither a record of the file nor one it retires

   It points at the line, as `?br-strict` gives.
   Examples:
   - 1, the one where an edge names a handle a record of the file heads
   - 2, the one where an edge names a handle no record of the file heads
   - 3, the one where two records are headed by one handle
   - 4, the one where the source record heads no record of the file
5. `?br-once` recs-db does not send a file twice.
   Rule: recs-db refuses the whole file, and sends nothing, where the file
   holds what recs-db writes into a file the service has made or revised a
   proposal from (`?br-written`). That is a proposal file with a proposal
   keyword, or a revision file with a handle-headed record that carries an
   IDENTIFIER. It points at that line.
   Examples:
   - 1, the one where Ola sends a proposal file a second time
   - 2, the one where Ola sends a revision file a second time
   - 3, the one where Ola sends a new revision file
6. `?br-written` recs-db writes into a file the identifiers the service drew for it.
   Rule:
   - Where the service makes a proposal, recs-db writes the proposal keyword
     under the source record, and an IDENTIFIER into each record's edges,
     as `IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`
     answers them.
   - Where the service revises one, recs-db writes an IDENTIFIER into each
     record the revision file adds.
   - It changes nothing else in the file. On any other answer, a dry run or
     a refusal among them, it changes nothing in the file.

   Examples:
   - 1, the one where the service makes Ola's proposal
   - 2, the one where Ola only checks the proposal
   - 3, the one where a write rule refuses the proposal
   - 4, the one where the service revises a proposal and the revision adds a record
   - 5, the one where the revision file cannot be written (cites `UI-53: The reply recs-db gives when a proposal is revised`)

### How the refusals are grouped

The refusals fall into three rules, one for each decision. Each refusal in a
reader list went to one of them:

- **Not in the form → `?br-strict`.** This covers:
  - every fault the grammar does not read: a keyword or edge name it does not
    read, a line in the edges that is no edge, a revises or removal name that
    is no identifier, a retirement with no reason, a block with no end line,
    text outside a data description's block;
  - every fault against an entry: no title, no source record, no revises, no
    KIND, a KIND that is no category's prefix, a record of a proposal file
    headed by an identifier, a move under an edge name a move does not move;
  - every fault against a writer line: an edge name twice, a removal with
    text, one identifier named twice, a retirement or move title other than
    the records database's, an import line in the block, invariants not
    numbered in order.

  These faults are not listed in the rule. The I/O records already say each
  one, and listing them would restate those records (`BR-89: A record cites another record rather than restate it`).
  The examples show one fault of each kind.
- **The file shows a broken invariant of the proposal → `?br-invariants`.**
  This covers two records under one handle, a handle that heads no record of
  the file, a move to a name that heads no record of the file, and a source
  record that names nothing the file holds or retires. None of these is the
  form of one line. Each is an invariant of DD-43 that the service also
  refuses. recs-db's own decision is to refuse it first, because recs-db can
  point at the line where the service can only name a handle. These faults
  are listed in the rule, since no I/O record holds them, and the rule cites
  the DD-43 sections, as BR-75 cites `DD-45 §v3`.
- **The file was already sent → `?br-once`.** This covers a proposal keyword
  already there, and a handle-headed record of a revision file that carries
  an IDENTIFIER. The grammar reads both, so they are not strict reading. They
  are refused because the file was sent once.

Leniency (`?br-case`) is a fourth decision: it says which spellings count as
in the form. It is not a refusal.

### Where each line of the reader lists went

- IO-72:
  - "reads a block whole…" and "reads no line of a block as a heading, an
    edge or a section…" go to no rule. The grammar of IO-72 already holds
    them, and so do the forms that cite it: IO-84's `text` rule ("up to the
    next h1 line outside a block"), IO-74, IO-75 and IO-76 ("no line inside
    one is read by this grammar"), IO-81 ("reads no edge inside a block"),
    and IO-82's grammar, which reads the invariants inside its one block.
  - "sends the block … as the file holds it" goes to `?br-as-held`.
  - The refusal goes to `?br-strict`, example 2.
- IO-77: I judge "recs-db, reading: on a 200 without dry_run, writes … into
  the proposal file …; on any other answer, changes nothing in the file" to
  be a reader list. recs-db is the reader of the service's answer, and the
  line says what it does on reading it. It goes to `?br-written`.
- IO-78:
  - keyword names in any case, and Retire, Move and Remove as written, go to
    `?br-case`;
  - "sends … in the order the file holds them" goes to `?br-as-held`;
  - the first refusal goes to `?br-strict`, with "a revises … whose name is
    no identifier" in example 4's kind;
  - the refusal of a handle-headed record carrying an IDENTIFIER goes to
    `?br-once`;
  - "once the service answers, writes … an IDENTIFIER" goes to `?br-written`.
- IO-79:
  - keyword names in any case, and Retire as written, go to `?br-case`;
  - "sends the title, …, in the order the file holds them" goes to
    `?br-as-held`, and the retirement's identifier and reason to
    `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`,
    which already holds them;
  - the refusals go to `?br-strict`, except the source record, which goes to
    `?br-invariants` §v8, and the proposal keyword already there, which goes
    to `?br-once`;
  - "once the service answers, writes the proposal keyword…" goes to
    `?br-written`.
- IO-82: "reads the block's invariants, and nothing else of the Lean" is
  held by its own section entry and "A data description has no fields". The
  refusal goes to `?br-strict`, example 5.
- IO-84:
  - edge names in any case, and edges in any order, go to `?br-case`;
  - "reads a block whole" is held by IO-72's grammar, as above;
  - "sends the text as the file holds it, blocks and all" goes to
    `?br-as-held`, and "with the fields and sections it reads out of it" is
    held by IO-84's own `text` rule and IO-80's `fields and sections` member;
  - "keeps the records in the order the file holds them" goes to
    `?br-as-held`;
  - the refusal is split between `?br-strict` (edge name, KIND, an edge name
    twice, a line that is no edge) and `?br-invariants` (one handle heading
    two records, §v3; a handle that heads no record, §v5);
  - "points each refusal at its place…" goes to `?br-strict`'s rule.

### Writer lines that leave

- IO-84: "writes no IDENTIFIER: recs-db writes it".
- IO-79: "writes no proposal keyword: recs-db writes it".

Both go to `?br-written`, and the refusal they guard to `?br-once`. No
business rule, use case or other I/O record held them before. IO-77 held the
same thing from the answer's side, and that line leaves too. The writer lists
keep only what the writer does.

## The I/O successors

Nothing else changes in them. Text and examples are as they stand, and the
refused examples stay, as ruling (8) asks. In each one, every citation that
named another superseded I/O record now names its handle.

- `?io-72`: the "recs-db, reading:" list leaves. It has no list of entries,
  so it takes no opening word. Its USES edges to UL-49 Category, UL-63
  Section and UL-78 Edge go, since only the list used them.
- `?io-77`: the "recs-db, reading:" line leaves. "Each member:" stays (JSON).
- `?io-78`: the "recs-db, reading:" list leaves. "Each part:" becomes "Each
  rule:".
- `?io-79`:
  - the "recs-db, reading:" list leaves;
  - the writer's line "writes no proposal keyword: recs-db writes it" leaves;
  - "Each part:" becomes "Each rule:";
  - its CITES edge to `ADR-129 §Decision, §Consequences: Send each record change as its smallest unique representation`
    goes, since only the list cited it.
- `?io-82`: the "recs-db, reading:" list leaves. "Each section:" stays (a
  category's form).
- `?io-84`:
  - the "recs-db, reading:" list leaves;
  - the writer's line "writes no IDENTIFIER: recs-db writes it" leaves;
  - "Each part of a record:" becomes "Each rule:".

Ruling (11) says entries are sections, but IO-84 gives an I/O record no
sections. This is the same matter as UI-49's keys, already logged in
rework.org. The entries here are not made sections.

### Standing I/O records not touched that still open a list otherwise

Each takes "The words" at its next change (ruling (9)):

- `IO-71: A record is named in a file by its handle or its identifier`: "Each part of a name:"
- `IO-73: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`: "Each part:"
- `IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`: "Each part of an edge written in a record's text:"
- IO-80: "Each member, and what it spells of the proposal, [[DD-43]]:" and
  "Each member of a record:". Both are JSON and say "Each member", but each
  adds words.
- `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines`:
  "Each field, the body of its section …:" and "Within its sections, a use
  case's text has a section of its own for each interest, step, extension and
  variation:". It is a category's form, and neither opens "Each section:".

## Moves

Every edge of a standing record to a superseded record moves, in place, to
its successor. This follows `BR-92: A proposal moves each edge of a standing record to a record it supersedes`
and `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`.
An edge between two records this proposal supersedes is not moved: the
successor cites the other successor's handle.

| Record | Edge | To |
|---|---|---|
| IO-73 | CITES IO-84 | ?io-84 |
| IO-74 | CITES IO-72 | ?io-72 |
| IO-75 | CITES IO-72 | ?io-72 |
| IO-76 | CITES IO-72 | ?io-72 |
| IO-80 | CITES IO-79; CITES IO-84 | ?io-79; ?io-84 |
| IO-81 | CITES IO-72 | ?io-72 |
| UC-101 | CITES IO-78 from 1; CITES IO-79 from 1 | ?io-78; ?io-79 |
| UC-108 | CITES IO-82 from 1; CITES IO-82 from 2b | ?io-82 |
| UI-53 | CITES IO-78 | ?io-78 |

IO-77 is cited by nothing.

Checked by a script against `./recs-db --json cited-by` for each superseded
record, leaving out records this proposal supersedes:
needed 12, held 12, missing 0, extra 0.

## One proposal or two

The writer lines leave in the same successors (IO-79, IO-84) as the reader
lists, and `?br-once` rests on `?br-written`. So the two do not split into
independent proposals. The six rules are six decisions, but they come from
one ruling and supersede one set of records.

## Open questions (no record or ruling settles them)

1. No UI record holds the words of recs-db's own refusal of a file's form.
   UI-52 is the refusal of a write rule. IO-84's "the file's path, a colon
   and the number of the line, counted from 1" had to go somewhere, so it is
   in `?br-strict`'s rule, though it is how a reply looks. Should a UI record
   hold it (one not yet drafted), with `?br-strict` citing it?
2. Some reader lines are not in a "recs-db, reading:" list. Ruling (7) would
   take them out, but the ruling's list names five records, so they stay:
   - IO-71: "recs-db reads handles and identifiers as written, case and all."
     `?br-case` says the same, citing IO-71.
   - IO-74: "recs-db refuses …".
   - IO-75: "recs-db refuses …".
   - IO-76: "recs-db reads the sections in any order. It refuses …".
   - ?io-79 (kept as it was): "A refusal of the service that names a handle
     … recs-db points at the line of that record's heading."
   - IO-81: its "recs-db:" and "The service:" lists.
   - IO-80: "The service reads … It refuses …".
   - IO-73: "recs-db writes the file whole".

   Do these leave too, and when?
3. Some sentences say who reads and writes: "The revision file is read by
   recs-db, and written by the agent or the record keeper" (?io-78), the
   same in ?io-79, and IO-73's. Ruling (7) takes them out. They are kept
   here, since this proposal changes nothing else.
4. Ruling (8) says each of the four form records (IO-74, IO-75, IO-76,
   IO-82) takes one refused example. None has one yet. ?io-82 is superseded
   here. Should it take its refused example in this proposal?
5. No use case cites the new rules. `UC-101: Send a proposal` has no
   extension for recs-db refusing the file's form, and no step for recs-db
   writing the identifiers into the file. So the rules reach the vision by
   no use case.
6. The service's answer to a revision has no I/O record, since IO-77
   answers only a proposal. So `?br-written` says "where the service revises
   a proposal" with no form to cite.
7. A proposal file with no proposal keyword, but with a handle-headed record
   that carries an IDENTIFIER: is it refused? No record says, and
   `?br-once` does not guess.
8. UI-53 says the identifier is written into the revision file "as IO-78
   gives". Its edge moves to ?io-78, which no longer says that recs-db writes
   it; only ?io-84's IDENTIFIER rule gives its form. A UI record cannot cite
   a business rule (BR-66). Is UI-53's sentence invalidated, and does it need
   a successor here?
9. `?br-as-held` overlaps IO-80's writer line "recs-db writes the records,
   retirements and moves in the order the proposal file holds them".
   - For a revision, no I/O record holds the order.
   - Should the order be held only in `?br-as-held`?
   - Should `?br-as-held` exist at all, given that the forms citing IO-72
     already hold how a block is read?
10. `?br-strict` and the title check: checking a retirement or move title
    against the records database reads the store, not the file. It is a
    writer line of ?io-79, so it counts as form under `?br-strict`. Is it
    instead a decision of its own?
11. "Each rule:" is applied to ?io-78, ?io-79 and ?io-84, as "The words"
    rules for an ABNF grammar. But some of their entries are keyword or edge
    names, not ABNF rule names: revises, proposal, KIND, IDENTIFIER. Is
    "Each rule:" still the word for them?
12. IO-72's title, "A block is read whole, from its begin line to its end
    line", speaks of reading. It is kept.

## Faults found, not fixed

- ?io-79's first writer line ends "as ADR-108 §Decision, §Consequences
  gives,;". The stray comma is carried over as it stands.
- `?br-strict` and IO-74, IO-75 and IO-76 each state refusals now. Until
  question 2 is answered, those three records restate part of the rule.
- IO-84 and IO-72 both say names are "read in any case, as org reads them"
  (kept as the notation's own). `?br-case` says it too.
