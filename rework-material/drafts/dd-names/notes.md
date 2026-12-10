# Notes: data descriptions titled by their type's name

One proposal, `proposal.org`, source record `?io-111`: a successor of
`IO-111: The text of a data description` that says how a data description is
titled, and successors of the eight standing data descriptions (DD-44,
DD-47 to DD-53), each titled by its type's name; 22 moved edges of 10
standing records. Nothing is retired. No term is new (but see question 1).

Direction: the record keeper's ruling, rework.org, "A data description's
title" (2026-12-10): (b), a data description is titled by its type's name,
as an I/O record is by a name ("Proposed record"); the sentence saying what
the type is stays the docstring's, in the text. IO-111 takes a successor
saying so, and the eight standing data descriptions take successors titled
by name.

Opened with `./recs-db show` before use: IO-111, IO-100, IO-102, IO-103,
IO-104, IO-105, IO-126, BR-117, UL-102; each of the eight data descriptions
(`--json show`, text and edges); each citer of IO-111 and of the eight
(UI-74, BR-126, BR-128, BR-130, BR-131, BR-78, IO-126, IO-129, UC-138,
UC-148), for its raw text. `./recs-db projection UL` for the names.

## IO-111's successor

Two changes; the rest of the text, its title and its first sentence are
IO-111's, line for line.

- A first line in the writer's list, as IO-100 and IO-105 put the title line
  first and IO-104 words it ("writes the title as a name for what the rule
  governs, … and not as the rule"):

  > - titles the record with the name of the type its block defines, its
  >   words those of the type's identifier split before each capital letter,
  >   the first opening with a capital and each other in lowercase, as
  >   "Proposed record" for ProposedRecord, and says what the type is in the
  >   type's docstring, not in its [[UL-102][title]];

  How the title relates to the identifier: the identifier's words, split
  before each capital, in sentence case; so ProposedRecord is "Proposed
  record", EdgeMove "Edge move", Retirement "Retirement". The line uses
  `UL-102: Title` (Record management), a new USES edge.
- An example, after the first one, "Example, a data description in a
  file:": the Retirement example under the heading `* ?retirement
  Retirement`, KIND DD, IMPORTS ?identifier; its paragraph reads the title as
  the name of the type the block defines, with what a retirement is left to
  the docstring, and gives ProposedRecord's title, Proposed record. It says
  "in a file" without citing IO-126, as IO-105's example does (IO-104 cites
  IO-126); so no new CITES edge. See question 3.

No refused example of a title was added; see question 2.

## The titles

Each title checked by script against the one `structure` or `inductive` its
Lean block defines.

| Record | Old title | New title | Lean type |
|--------|-----------|-----------|-----------|
| DD-44 | A record is of one category, named by its prefix | Category | `Category` |
| DD-47 | A handle is a name for a record a proposal proposes | Handle | `Handle` |
| DD-48 | A retirement is a record a proposal would retire, and the reason | Retirement | `Retirement` |
| DD-49 | An identifier is a category and a number from that category's sequence | Identifier | `Identifier` |
| DD-50 | A move of an edge is a standing record's edge and the successor it moves to | Edge move | `EdgeMove` |
| DD-51 | A proposal is its title, source record, proposed records, retirements and moves | Proposal | `Proposal` |
| DD-52 | A proposed record is a handle, category, title, text and edges | Proposed record | `ProposedRecord` |
| DD-53 | An edge of a proposed record names a record by its handle or identifier | Edge | `Edge` |

Names that read the same as a term's title (expected, as ruled):

- DD-44 Category, `UL-107: Category` (Record management)
- DD-47 Handle, `UL-76: Handle` (Record management)
- DD-48 Retirement, `UL-75: Retirement` (Record management)
- DD-49 Identifier, `UL-101: Identifier` (Record management)
- DD-51 Proposal, `UL-73: Proposal` (Record management)
- DD-53 Edge, `UL-105: Edge` (Record management)

Near a term, not the same:

- DD-52 Proposed record: `UL-92: Proposed` and `UL-99: Record`; "proposed
  record" is a phrase the records write, no term's title.
- DD-50 Edge move: `UL-105: Edge`; see question 1.

## Changed beyond the title

Each successor's text and edges are its record's (`--json show`, generated
by script): the one change in the text is that each data description of
this proposal is cited by its handle in the line before the block (DD-49's
and DD-52's `[[DD-44]]` read `[[?dd-44]]`, and likewise DD-47, DD-49, DD-48,
DD-50, DD-52, DD-53 where they are imported), and each IMPORTS edge names
the handle, as the edges among records of one proposal go to the successor.

- DD-44, the type's docstring: "A record's category, named by the prefix its
  identifier opens with." reads "A category is what a record is of, named by
  the prefix its identifier opens with." Why: IO-111's writer opens the
  type's docstring with what the type is, in the indicative; ruled to be
  fixed here (rework.org, "On the data description names draft",
  2026-12-10). "What a record is of" follows DD-44's old title ("A record is
  of one category"); no word is new, and the docstring holds no edge, the
  line before the block already citing record, category and identifier.
  Nothing else in DD-44 changes.

## Records naming a data description by its old title

None. Each citer's raw text names the data description bare (`[[DD-44]]`,
`[[DD-51 §v1]]`), and a search of the text of all 176 standing records (each
category's projection, `--json show`) finds none of the eight old titles and
no data description cited with a description.

## Moves

22 edges of 10 standing records: BR-130 (8, IO-111 and seven data
descriptions), IO-129 (5), UC-148 (IO-111 from 1 and from 2b), BR-126
(IO-111), IO-126 (IO-111), UI-74 (DD-44), BR-78 (DD-51 §v1), BR-131 (DD-51
§v3, §v5, §v6, §v8), BR-128 (DD-52 §v3), UC-138 (DD-48 §v1 from 1a1). Each
successor keeps its invariants' keys, so each moved edge names the same
sections. `check-moves.py`: needed 22, held 22, missing 0, extra 0.

## Check

`./recs-db check form ../rework-material/drafts/dd-names/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

## Other faults found, not fixed

- Reification: check form reads no title against its category's form, as it
  reads no I/O record's text against IO-100 (the open rework item); a data
  description titled by a sentence would pass.

## Questions, ruled

Ruled (rework.org, "On the data description names draft", record keeper,
2026-12-10): 1, (a) "Edge move" stands, its type's identifier spelled out;
2, no refused example of a title, as no rule refuses one; 3, IO-111 keeps
its title. DD-44's docstring fixed in this proposal (above).


1. "Edge move", DD-50's title by the drafted rule, is a word no record writes;
   the records say "a move of an edge" (DD-50's docstring, ADR-163's title).
   It is the Lean identifier EdgeMove read as the rule gives. Is "Edge move"
   agreed as DD-50's title, or (b) the type is named otherwise first, so
   that its name reads as the records do?
2. IO-100's writer gives one refused example wherever a business rule refuses
   a text out of the form; IO-111 already has one (invariants that skip a
   number), and no business rule or check refuses a data description's
   title. IO-104's refused example shows a title that states the rule. Add a
   refused example of a data description titled by a sentence ("A retirement
   is a record a proposal would retire, and the reason"), or leave it, as
   drafted?
3. IO-111's title, "The text of a data description", and its first sentence
   are kept, though the record now says how a data description is titled,
   as IO-104 and IO-105 do; IO-102 is titled "The title and text of a
   bounded context". Keep, as drafted, or retitle?
