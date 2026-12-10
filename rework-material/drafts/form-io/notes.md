# Notes: The text of an I/O record

One proposal, `proposal.org`, source record `?io-text`: one new I/O record
(`?io-text The text of an I/O record`), four successors (`?io-91` of IO-91,
`?br-93` of BR-93, `?br-96` of BR-96, `?uc-133` of UC-133), and 15 moved edges of 13 records.
Nothing is retired. No term is new.

The direction: `rework-material/analysis/form-records-plan.md` §0 and §1, and
rework.org, "Ruled (record keeper, 2026-12-10, agreeing with the foreman's
recommendations)": (1) no attachments; (2) why each section is there is not in
the form record; (3) a successor of UC-133 adding the I/O category; (4) an I/O
record's fixed opening words are "Format:" and the notation, after the
sentence stating the decision.

Opened with `./recs-db show` before use: IO-85 to IO-99 (all fourteen standing
I/O records), BR-66, BR-90, BR-93, BR-96, BR-102, UC-133, ADR-132, UL-63, and
the projection of UL. `./recs-db --json cited-by` IO-91, BR-93, UC-133, BR-96.

`./recs-db check form rework-material/drafts/form-io/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

## The form record

`?io-text The text of an I/O record` (the plan's candidate title, §1.4; a
name, as the titles ruling, option (b), gives an I/O record, with its decision
in its text's first sentence, as `IO-85: Exit statuses and streams of recs-db`
does). It is itself in the form it gives: decision sentence, "Format:", a
grammar, "Each section:", "The writer:", three examples, two of them refused
(one whole text, one fragment), as ruling (8) asks one refused example of a
form record.

Edges: cites `IO-86: A block is read whole, from its begin line to its end line`
and `IO-98: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`
(as the four standing form records do); uses UL-49 Category, UL-63 Section,
UL-99 Record, UL-102 Title, UL-105 Edge, UL-106 Citation. No business rule,
use case, UI or style guide record, as
`BR-66: A record has edges only to its own category and the categories its category points to`
gives an I/O record (plan 0.4).

What it carries, and what settles it:
- Decision sentence first, then "Format:" and the notation with its standard:
  ruling (4) of 2026-12-10; plan 0.5; the plan's recommendation 1.3 Q1 for
  "notation with its standard".
- List words "rule", "member", "section", "exit status": "The words"
  (2026-12-09, option (b)) and "Exit status edge cases" (POSIX's heading);
  "field" is the plan's recommendation 1.3 Q2 (see questions).
- Entries are sections, examples are not: ruling (11). recs-db reads the
  form: ruling (12), hence the `?io-91` and `?br-93` successors.
- "The writer" for what the grammar cannot say, as one sentence or a list:
  plan 0.3; 1.3 Q5's recommendation (both stand).
- "Example:" / "Example, <what it shows>:", a block, one reading paragraph:
  ruling (9) words.
- A refused example: ruling (8) for the form records; 1.3 Q4's recommendation
  for every I/O record (see questions).
- Examples name only made-up records (EX), a format's own identifier keeping
  its prefix: plan 0.6.
- The title form of an I/O record (a name, the decision in the text's first
  sentence) is in "The writer:", since rework.org has "Each category's title
  form is its own decision (Parnas ruling), recorded with that category's
  form".
- Nothing on who writes or reads, and no why: ruling (7); 2026-12-10 ruling (2).
  No attachment: 2026-12-10 ruling (1).

## The successors

- `?io-91 A record in a file` (successor of IO-91): §text adds "an I/O
  record's as [[?io-text]] gives" before "a record of any other category has
  no fields and no sections"; cites `?io-text`. As an I/O record changed after
  the form, it takes the form whole: its old title becomes its first sentence,
  "Grammar (ABNF, RFC 5234), for …" becomes "Format: ABNF (RFC 5234), for …",
  and it is titled by a name, "A record in a file" (candidate). Its uses
  edges gain nothing (UL-49, UL-76, UL-101, UL-102, UL-105 already stood).
- `?br-93 A file or object not wholly in its form is refused whole`
  (successor of BR-93): the list of I/O records recs-db holds a file to adds
  `?io-text` and names `?io-91` for IO-91. Its examples are as they were.
- `?br-96 recs-db reads no line of a block as a heading, an edge or a section`
  (successor of BR-96; record keeper, "On the I/O form draft"): its list
  reads "[[IO-94]], [[IO-95]], [[IO-99]], [[?io-text]], [[IO-98]] and
  [[?io-91]] give each heading, edge and section it reads". BR-96 has no
  citers. Its examples are as they were.
- `?uc-133 Draft a record in its category's form` (successor of UC-133): §1
  adds `?io-text` to the forms ("[[IO-99]], [[IO-94]], [[IO-95]], [[IO-90]] or
  [[?io-text]]"); §var 2' adds "an I/O record". Nothing else.

## Moves

Completeness by script (`check-moves.py`, run from the repository root with the proposal file as its argument, against
`./recs-db --json cited-by` of each superseded record, leaving out edges from
records the proposal itself supersedes, which the successors write):
needed 15, held 15, missing 0, extra 0.

- IO-91 (8): BR-94, BR-95, BR-98, BR-99, IO-88, IO-89, IO-93, IO-97;
  BR-93's and BR-96's edges are written in `?br-93` and `?br-96`.
- BR-93 (3): BR-97, BR-98, BR-100.
- UC-133 (4): UC-119 from 4, UC-134 from 2, UC-137 from 3 and from 3a1.

## Questions for the record keeper

The plan's recommendations, taken in the draft:

1. The word for a category's fields (plan 1.3 Q2): "Each field:", beside
   "Each section:". IO-99's "Each field, the body of its section …:" is out of
   the form at its next change.
2. How a citation names an entry (plan 1.3 Q3): by its key, the name as the
   list writes it (§barcode, §KIND, §title), the words of a uses edge where
   the name is one.
3. The refused example (plan 1.3 Q4): in every I/O record of a form a
   business rule refuses, each taking it at its next change; the form record
   says "wherever a business rule refuses a text out of the form", in words,
   with no edge to a business rule.
4. A one-sentence writer (plan 1.3 Q5): "The writer …" as one sentence and
   "The writer:" as a list both stand.

Questions the draft had to answer, which no record or ruling settles:

5. The kind of an I/O record's section: the draft takes "Section", the kind
   an architectural decision's three sections have (IO-95), so the kinds
   `IO-97: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
   lists are unchanged. The other choice is a kind of its own, which IO-97
   would then list.
6. An entry that names several (IO-91's "CITES, USES, CALLS, IMPORTS", IO-97's
   "handle, kind, title, text"): the draft makes it one section for each
   name, each with the entry's text.
7. No two entries of a record with one key: the draft's writer says so, as a
   key names one section. IO-97 has "title" in both its member lists, and
   "Each member of a record:" is no list word of the form; at IO-97's next
   change it needs a decision (a qualifier on the list word, keys such as
   "record title", or one list).
8. The list words are a closed list ("rule", "member", "section", "field",
   "exit status"); a new notation (a CSV file's "column") takes a successor of
   the form record. The other choice is any word, with the notation's own.
9. "Each [[UL-63][section]]:" (IO-90, IO-94, IO-95) writes an edge in the list
   word; the draft's grammar reads the word as written, so at their next
   change they write "Each section:", as IO-99 and the form record do.
10. "Example, refused:" means, in the form record, a text out of the form.
    `IO-87: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`
    has two examples so named that show an answer in the form, the service's
    refusal of a proposal; at its next change they take other words ("Example,
    a refusal:", candidate).
11. The title of IO-91's successor: the draft gives it a name, "A record in a
    file" (candidate), so that it is in the form the same proposal gives. The
    other choice is to keep its sentence title until a title proposal, and
    leave the title line out of the form record's writer for now.
12. The form record's title: "The text of an I/O record" (the plan's
    candidate).
13. "entry", "entry-key" and "list-word" are names of the grammar's rules, as
    IO-93's grammar has "entry", and no term; the record keeper's rulings say
    "entries". If "entry" is to be a term, it is the record keeper's word to
    agree first.

Left out, open in the plan's table 1.1 and not in its numbered questions: each
entry's default ("It has no default." / "Absent, …"; IO-85's entries and
IO-91's "citation" carry none), and plain verbs with no RFC 2119 capitals.

## Found, not fixed

- `BR-96: recs-db reads no line of a block as a heading, an edge or a section`
  ends "[[IO-94]], [[IO-95]], [[IO-99]], [[IO-98]] and [[IO-91]] give each
  heading, edge and section it reads", and does not name `?io-text`, which now
  gives sections recs-db reads. By
  `BR-102: A sentence is invalidated only by a record change that applies where it does`,
  BR-96 applies where recs-db reads a file and `?io-text` where an I/O
  record's text is read, recs-db included (ruling (12)): one place. Whether
  the sentence is invalidated, or still holds through `?io-91`, which sends an
  I/O record's text to `?io-text`, is the record keeper's; the candidate is a
  successor of BR-96 adding `?io-text` in this proposal (it has no citers; its
  edge to IO-91 is moved here).
- For the UI draft: `?io-91` §text and `?br-93`'s list take UI too, and
  BR-96's list (above); accepted after this one, the UI draft supersedes
  `?io-91` and `?br-93` by their identifiers and moves their edges again
  (IO-91's 10 citers, BR-93's 3), as plan 0.11 says.
- The standing I/O records are out of the form until their next change, as
  ruling (9) gives: 13 sentence titles and no decision sentence (all but
  IO-85), 11 "Grammar (…)" openings, no refused example in IO-90, IO-92,
  IO-93, IO-94, IO-95, IO-98, IO-99 (where a business rule refuses the form),
  IO-85's none (no rule refuses it), and items 1, 7, 9, 10 above.
- IO-89 "gives,;" and IO-97's source sentence stay logged in rework.org.

Record keeper, "On the I/O form draft" (rework.org): questions 1 to 13 agreed as drafted; BR-96 takes a successor in this proposal, which settles the first item under "Found, not fixed".
