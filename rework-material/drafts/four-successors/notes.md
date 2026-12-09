# Notes: Four successors that carry out standing rulings

One proposal, `proposal.org`, source record `?adr-128`: four successors and
ten moves (14 edges). Nothing is retired, no term is new. Every record named
here was opened with `./recs-db show` before it was used. Each successor's
text is the stored text (`--json show`) with only the replacements below; its
edges are the original's, generated from `--json show`, with each edge to a
superseded record pointed at its successor, and the changes named below.

## The successors, old and new

1. `?uc-115` succeeds `UC-115: Start a project's records from its reification`
   (rework.org line 390; open-items "Found while checking").
   - §7, old: "as [[ADR-90 §Decision][ADR-90 §Decision: The system lives apart from any project that uses it]] gives"
   - §7, new: "as [[ADR-122 §Decision]] gives"
   - The stored text holds step 7 once; the "Step 7:" line `show` prints is
     derived from it, so the one replacement fixes both. Edges unchanged (the
     edge already named `ADR-122 §Decision` from 7).
2. `?adr-128` succeeds `ADR-128: Ship the system as skills` (gap.md §2;
   open-items section 1b; `BR-89`).
   - §Consequences, old: "[[ADR-89 §Decision]] answers the first, and the
     decision that the service draw each [[UL-62][identifier's]] number the second."
   - §Consequences, new: "[[ADR-89 §Decision]] answers the first, and
     [[ADR-108 §Decision]] the second."
   - Edges: adds CITES `ADR-108 §Decision` from Consequences; drops USES
     `UL-62` from Consequences, since the sentence that used it is gone
     (`BR-86`, `BR-87`). An ADR may cite an ADR (`BR-66`).
3. `?adr-130` succeeds `ADR-130: The skills and AGENTS.md keep their citations in a reification map`
   (rework.org line 391; open-items line 390).
   - §Decision, old: "We will write the skills and AGENTS.md, the one
     recs-kickstart carries, this repository's, and an adopting project's own
     facts in it, with no citation of a record, ..."
   - §Decision, new: "We will write the skills and any project's AGENTS.md
     with no citation of a record, ..."
   - §Context's edge to `ADR-128 §Context` goes to `?adr-128 §Context`.
4. `?dd-36` succeeds `DD-36: A category is one of the kinds of record, named by its prefix`
   (rework.org line 191).
   - Title, old: "A category is one of the kinds of record, named by its prefix"
   - Title, new: "A record is of one category, named by its prefix"
   - Docstring, old: "A category is the kind a record is, named by the prefix its identifier opens with."
   - Docstring, new: "A record's category, named by the prefix its identifier opens with."
   - No Lean identifier holds "kind": the type is `Category`, its cases
     `uc` … `msg`. `DD-40` and `DD-41` import it and use `Category`; nothing
     breaks. Edges unchanged.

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
- to `?dd-36` (IMPORTS): `DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`;
  `DD-41: An identifier is a record's category and a number from that category's own sequence`.

`UC-115` is cited by nothing. `ADR-130`'s edge to `ADR-128` needs no move:
`ADR-130` is superseded here.

Checked by script: the 14 edges `./recs-db --json cited-by` gives for the four
superseded records, less those held by superseded records, equal the 14 edges
of the file's moves; none missing, none extra.

## check form

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/four-successors/proposal.org`, run from `recs_db/`:
```
The change would be applied; nothing was written.
```

## Choices no ruling settles

1. One proposal for four successors, as the brief asks; open-items §2 step 1
   says "one proposal each, since a proposal holds one decision" for the
   `ADR-128` and `ADR-130` successors. Splitting is the other option.
2. Source record `?adr-128`, chosen as the one that rests on a gap.md ruling;
   any of the four would do.
3. `?dd-36`'s title and docstring: replacing "kind" by "category" word for
   word gives "A category is one of the categories of record", so both were
   reworded. Other titles: "The categories of record, each named by its
   prefix"; "A category is named by the prefix its records' identifiers open with".
4. `?dd-36` still lists `f`, `uw` and `msg` (open-items, DD question); left,
   as the brief changes only "kind".
5. `?uc-115` writes the short form `[[ADR-122 §Decision]]` (`IO-81`: the
   writer writes no record name in a cited edge); the stored text held the
   long form.
6. `?adr-128`'s "characters it is asked to draw at random repeat" stays as
   the problem `ADR-108 §Decision` answers; only the restated decision goes.
7. Not in this proposal, "kind" for a category elsewhere: `UL-49: Category`
   (Record management) defines it as "The kind a record is"; `IO-83` keeps the
   `KIND` property name, an identifier recs-db reads.
