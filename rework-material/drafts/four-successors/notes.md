# Notes: Carry out standing rulings, and drop the prefixes F, UW and MSG

One proposal, `proposal.org`, source record `?adr-128`: seven successors and
sixteen moves (21 edges). Nothing is retired, no term is new. The rulings are
in rework.org: lines 191, 390, 391, gap.md §2, and "Rulings on the four
successors" (2026-12-09), which keeps the four in one proposal, lets
`UL-49: Category` (Record management) stand, and has `DD-36` drop the prefixes
f, uw and msg with whatever that reaches. Every record named here was opened
with `./recs-db show` before it was used. Each successor's text is the stored
text (`--json show`) with only the replacements below; its edges are the
original's, generated from `--json show`, with each edge to a superseded
record pointed at its successor, and the changes named below.

## The successors, old and new

1. `?uc-115` succeeds `UC-115: Start a project's records from its reification`.
   - §7, old: "as [[ADR-90 §Decision][ADR-90 §Decision: The system lives apart from any project that uses it]] gives"
   - §7, new: "as [[ADR-122 §Decision]] gives"
   - The stored text holds step 7 once; the "Step 7:" line `show` prints is
     derived from it. Edges unchanged.
2. `?adr-128` succeeds `ADR-128: Ship the system as skills`.
   - §Consequences, old: "[[ADR-89 §Decision]] answers the first, and the
     decision that the service draw each [[UL-62][identifier's]] number the second."
   - §Consequences, new: "[[ADR-89 §Decision]] answers the first, and
     [[ADR-108 §Decision]] the second."
   - Edges: adds CITES `ADR-108 §Decision` from Consequences; drops USES
     `UL-62` from Consequences, whose sentence is gone (`BR-86`, `BR-87`).
3. `?adr-130` succeeds `ADR-130: The skills and AGENTS.md keep their citations in a reification map`.
   - §Decision, old: "We will write the skills and AGENTS.md, the one
     recs-kickstart carries, this repository's, and an adopting project's own
     facts in it, with no citation of a record, ..."
   - §Decision, new: "We will write the skills and any project's AGENTS.md
     with no citation of a record, ..."
   - §Context's edge to `ADR-128 §Context` goes to `?adr-128 §Context`.
4. `?dd-36` succeeds `DD-36: A category is one of the kinds of record, named by its prefix`.
   - Title, old: "A category is one of the kinds of record, named by its prefix"
   - Title, new: "A record is of one category, named by its prefix"
   - Docstring, old: "A category is the kind a record is, named by the prefix its identifier opens with."
   - Docstring, new: "A record's category, named by the prefix its identifier opens with."
   - Cases, old: ... `bc`, then "A feature, prefix F." `| f`, "A user
     workflow, prefix UW." `| uw`, "A message catalog record, prefix MSG." `| msg`.
   - Cases, new: ends at `bc`; the three cases and their docstrings go.
   - The type keeps its name `Category`; `?dd-40` and `DD-41` import it.
5. `?dd-40` succeeds `DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`.
   - Title, new (`BR-90`): "A proposed record is a handle, a category, a title, a text and edges"
   - v3, old: "The record is neither a feature nor a user workflow."
     `v3 : category ≠ .f ∧ category ≠ .uw`. New: gone; the type cannot
     hold `.f` or `.uw`, so it cannot arise (and would not compile).
   - v4, old: `v4 : category = .ul → ...`, "A term belongs to exactly one
     bounded context." New: the same invariant, numbered `v3`; `check form`
     refuses a gap ("v4 is not numbered v3").
   - Text cites `[[?dd-36]]` for `[[DD-36]]`; its import goes to `?dd-36`.
6. `?io-83` succeeds `IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`.
   Its F/UW refusal restated "a KIND that is no category's prefix", once F
   and UW are no prefix.
   - recs-db refusal, old: "...; where two records are headed by one handle;
     where a handle in an edge or a text heads no record of the file; or where
     a record has KIND F or UW, since features and user workflows are no longer
     drafted, pointing at its :KIND: line;"
   - New: "...; where two records are headed by one handle; or where a handle
     in an edge or a text heads no record of the file;"
   - "Example, a feature, refused" (`:KIND: F`, and "recs-db refuses the
     file, pointing at the line of :KIND: F: a feature is no longer drafted,
     and what it would say goes into records of other categories."): gone.
   - Title and edges unchanged.
7. `?br-65` succeeds `BR-65: Withdrawn records, abandoned records and plans hold no invalidated sentence`.
   - Example 1, old: "Given the standing user workflow "Supersede a record" reads ..."
   - Example 1, new: "Given the standing use case "Supersede a record" reads ..."
   - No user workflow can stand once UW is no category. Edges unchanged.

## The moves

By `BR-79`, each to the same sections of the successor (`BR-80`), the text
rewritten with the edge (`ADR-110`, `IO-81`):

- to `?adr-128 §Context`: `BR-89: A record cites another record rather than restate it`;
  `BR-90: A record's title is short and tells a reader of its category why and when to open it`;
  `UC-96: Supersede an accepted record` (3, 4); `UC-106: Create a proposal` (2, 4, 5);
  `UC-107: Retire an accepted record` (4).
- to `?adr-128 §Context, §Consequences`: `ADR-129: Send each record change as its smallest unique representation` (§Context).
- to `?adr-130 §Decision`: `ADR-122: The system lives apart from any project that uses it` (§Consequences);
  `ADR-131: A comment in code or a test is a citation and nothing else` (§Consequences).
- to `?adr-130 §Context`: `ADR-131` (§Context).
- to `?dd-36` (IMPORTS): `DD-41: An identifier is a record's category and a number from that category's own sequence`.
- to `?dd-40 §v3`, from `DD-40 §v4`: `BR-75: A term belongs to one bounded context`; the invariant renumbered, not changed.
- to `?dd-40`: `DD-43: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves` (IMPORTS);
  `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` (CITES).
- to `?io-83`: `IO-73: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`;
  `IO-78: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`;
  `IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`;
  `IO-80`.
- to `?br-65`: `UC-105: Find what a proposal changes` (5).

`UC-115` is cited by nothing. Edges held by superseded records need no move:
`ADR-130` to `ADR-128`, `DD-40` to `DD-36`.

Checked by script: the 21 edges `./recs-db --json cited-by` gives for the seven
superseded records, less those held by superseded records, equal the 21 edges
of the file's moves; none missing, none extra.

## What dropping F, UW and MSG reaches, checked

`./recs-db search` for "feature", "user workflow", "message catalog" and
"msg", and a scan of every standing record's title and text (all ten
projections) for F, UW, MSG, msg, feature(s) and user workflow(s):

- Successors above: `DD-36`, `DD-40`, `IO-83`, `BR-65`.
- `DD-41`: imports `Category` and uses it as a type only, no `.f`, `.uw` or
  `.msg`; no successor, its import moves. No other `DD` matches on a case.
- `ADR-124: Migrate the records once: ...`: tells of features and user
  workflows during the migration (§Context, §Decision, §Consequences). Left;
  see choice 5.
- `ADR-129`: "Each feature of recs-db and the skills" is plain English. Left.
- `IO-71: A record is named in a file by its handle or its identifier`: its
  prefix grammar is any 1 to 4 capitals, naming no category. Left.
- Other search hits (UC-91, UC-92, UC-96, UC-97, UC-106, UC-107, UC-109,
  IO-76, ADR-131, BR-66) hold none of the words; the search matched them on
  "user" or "workflow" alone.
- No F or UW record stands (`projection F`, `projection UW`); no MSG record
  was ever written.

## check form

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/four-successors/proposal.org`, run from `recs_db/`:
```
The change would be applied; nothing was written.
```
(An earlier run, with `DD-40`'s v4 kept as v4, refused: "v4 is not numbered v3".)

## Choices no ruling settles

1. Source record `?adr-128`; any of the seven would do. The proposal's title
   now names the prefixes too.
2. `?dd-36`'s title and docstring are reworded, since "category" for "kind"
   word for word reads "one of the categories of record" (ruled to stand).
3. `?dd-40`'s v4 is renumbered v3, and `BR-75`'s edge moves from §v4 to §v3;
   `check form` refuses a gap, so the other option is a form ruling that
   allows one.
4. `?br-65` example 1 says "use case" for "user workflow"; the quoted step
   "Agent marks the successor rejected" stays as it was. Dropping the
   example's subject to "a standing record" is the other option.
5. `ADR-124` still tells of features and user workflows, as the migration
   found and left them ("A feature's and a user workflow's are left as they
   are"; "keeps citations the categories forbid until records of other
   categories replace it"). It is the history of a decision; left as it is.
   Its last clause is now done (no F or UW stands): whether that invalidates
   it is the record keeper's.
6. What can no longer describe the superseded and retired F and UW records,
   which stay in the store: `?dd-36`'s `Category` and `DD-41`'s `Identifier`
   have no case for F or UW, so neither type describes `F-26` or `UW-4`, and
   `?io-83` refuses a file with KIND F or UW as no category's prefix. Nothing
   standing says what category such a record is in, or how the service, the
   projections and `show` treat it. Left for the record keeper.
7. The reification follows later: recs-db's F/UW refusal and its message,
   and any F/UW/MSG case in the service, are code, not records.
8. Not in this proposal, "kind" elsewhere: `IO-83` keeps the `KIND` property
   name, an identifier recs-db reads.
