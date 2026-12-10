# Notes: shorter data description titles

One proposal, `proposal.org`, source record `?dd-46`: 7 successors of
standing data descriptions whose titles are over 65 characters, each titled
by a shorter sentence describing the same type, and 16 moved edges of 6
records. Nothing is retired. No term is new.

Ruled (rework.org, "On the data description titles draft", record keeper,
2026-12-10): a data description keeps a sentence for a title, saying what
the type is; DD-43 is titled "A proposal is its title, source record,
proposed records, retirements and moves"; DD-46's six relations are its
cases and stay in the text; DD-41, DD-42, DD-43 and DD-46 stay over 65
characters, as BR-117 sets no number; DD-45 stays in the proposal.
Questions 1 to 5 below are ruled; 1 is logged against IO-111.

Direction: the record keeper, 2026-12-10: shorten the data description titles
over 65 characters, as TRF-161 did for the architectural decisions and
TRF-162 for the business rules; rework.org, "On the ADR titles draft" and "On
the business rule titles draft": each title keeps what the record describes,
the dropped detail stays in the text; where a clause is half of what is
described, the title keeps both halves; where shortening would change what is
described or lose a referent, the old title stays and the record leaves the
proposal; 65 characters is a working mark, as
`BR-117: A record's title is short and tells its reader why and when to open it`
sets no number.

How a data description's title reads: `IO-111: The text of a data description`
says nothing of the title (its grammar and its writer's list hold the text
only). Each standing data description is titled by a sentence that says what
its type is, as the type's docstring opens ("A retirement is …", IO-111's
writer); the drafted titles keep that form. See question 1.

Opened with `./recs-db show` before use: BR-117, IO-111, IO-117, UL-105, and
each of the 7 data descriptions over the mark (the whole text and edges, from
`--json show`). `./recs-db cited-by` each of the 7. `./recs-db projection UL`
for the words of the titles.

## The titles

| Record | Old title (chars) | New title (chars) |
|--------|-------------------|-------------------|
| DD-37 | A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes (92) | A handle is a name for a record a proposal proposes (51) |
| DD-39 | A retirement is the identifier of a record a proposal would retire, and the reason (82) | A retirement is a record a proposal would retire, and the reason (64) |
| DD-41 | An identifier is a record's category and a number from that category's own sequence (83) | An identifier is a category and a number from that category's sequence (70) |
| DD-42 | A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to (106) | A move of an edge is a standing record's edge and the successor it moves to (75) |
| DD-43 | A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves (119) | A proposal is its title, source record, proposed records, retirements and moves (79) |
| DD-45 | A proposed record is a handle, a category, a title, a text and edges (68) | A proposed record is a handle, category, title, text and edges (62) |
| DD-46 | An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports (106) | An edge of a proposed record names a record by its handle or identifier (71) |

What each title leaves to the text, where it stays word for word:
- DD-37: "lowercase letters, digits and hyphens", in §v1.
- DD-39: "the identifier of" the record, the field `record : Identifier`.
- DD-41: "a record's", and "own"; the field's docstring holds "the number the service drew from the category's sequence".
- DD-42: "the sections it moves to", the field `sections`; the successor is the field `successor`, "the handle of the successor that the edge moves to".
- DD-43: "the records it would retire" (retirements) and "the edges it moves" (moves): the docstring of the type and of each field, word for word as the old title.
- DD-45: the articles only.
- DD-46: the six cases (supersedes, belongs to, cites, uses, calls, imports), each a case of the type with its docstring. The title follows the type's docstring: a record of the same proposal by its handle, any other by its identifier.

Both halves kept: DD-39 (the record and the reason), DD-41 (the category and
the number), DD-42 (the edge and where it moves to), each the two fields the
type is.

## Changed beyond the title

Each successor's text and edges are its record's (`--json show`); checked by
script, line for line, against the store: the only lines changed are those
below.

- DD-39, DD-42, DD-43, DD-45, DD-46: the line before the block cites each
  data description of this proposal by its handle (`[[DD-41]]` reads
  `[[?dd-41]]`), and each IMPORTS edge names the handle. Why: IO-117's name
  rule, a record of the same proposal by its handle; the edges among records
  of one proposal go to the successor. DD-41's and DD-45's edges to DD-44
  stay (title 48 characters, not superseded).
- DD-46, the type's docstring: "An edge of a proposed record links it to a
  record it names: …" reads "An edge of a proposed record is a relation to a
  record it names: …". Why: the logged fault (rework.org, found 2026-12-09
  "ADR-115 and DD-38 say 'link' or 'linked' where the term is edge", and the
  2026-12-10 item "DD-46 (DD-38's successor) likewise to check"): checked,
  DD-46 says "links" here. "A relation … to a record it names" is
  `UL-105: Edge` (Record management)'s own definition, and it opens the
  docstring in the indicative, as IO-111's writer gives ("A retirement is
  …").
- DD-46, `Edge.isBelongsTo`'s docstring: "Whether an edge is a term's link to
  its bounded context." reads "Whether an edge is the edge from a term to its
  bounded context." Why: the same fault, the second place DD-46 says link.
  DD-46's title said "links" too; the new title says "names".

No other logged fault names a data description that is superseded here
(rework.org searched for DD-: DD-29's "part" (ruled 2026-12-07) is DD-46's =fromSection= now; the
"context edge" remedy (BR-66, DD-38) is a later change, not a fault in the
text). No "kind", "part", "link" or pronoun of Ola or Mara is left in the
drafted texts (checked by search).

## Other faults found, not fixed

- The open item "Records written since the migration write a description on
  a cited edge, which IO-117 says a cited edge does not carry": none of these
  7 is one. Their raw text holds bare edges (`[[DD-41]]`,
  `[[ADR-159 §Decision]]`); `./recs-db show` prints the description.
- IO-111 says nothing of how a data description is titled (question 1).

## Moves

16 edges of 6 standing records move to a successor: BR-110 (7), IO-116 (5),
BR-120 (DD-43 §v3, §v5, §v6, §v8), BR-78 (DD-43 §v1), BR-75 (DD-45 §v3) and
UC-138 (DD-39 §v1, from 1a1). Each successor keeps its invariants' keys, so
each moved edge names the same sections. The citers' raw text names each bare
(`[[DD-43 §v1]]`), so no title is carried in an edge's description.
`check-moves.py`: needed 16, held 16, missing 0, extra 0.

## Check

`./recs-db check form rework-material/drafts/dd-titles/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

## Questions, ruled

Ruled (rework.org, "On the data description titles draft", record keeper,
2026-12-10): 1, a sentence, as drafted, logged against IO-111; 2, "A
proposal is its title, source record, proposed records, retirements and
moves" (79); 3 (a), as drafted; 4, kept, DD-43 now at 79; 5, DD-45 stays.


1. IO-111 does not say how a data description is titled. The draft keeps the
   form every standing data description has, a sentence saying what its type
   is, as the type's docstring opens. Should a data description be titled by
   a name instead (the type's, "Handle", "Retirement"), as IO-100 titles an
   I/O record? That would be a change to IO-111 first, and these titles after.
2. DD-43: "records" and "moves" stand for "the records it proposes" and "the
   edges it moves" (retirements, `UL-75: Retirement` (Record management),
   holds the records it would retire). Does the shorter title lose its
   referents? Options: (a) as drafted (70); (b) "A proposal is its title,
   source record, records, retirements and moves of edges" (79); (c) DD-43
   keeps its old title and leaves the proposal.
3. DD-46: the six relations (supersedes, belongs to, cites, uses, calls,
   imports) are the type's cases. The draft reads them as detail and titles
   it by what an edge names, as the type's docstring does. If they are half
   of what is described: (a) as drafted (71); (b) "An edge names what a
   proposed record supersedes, belongs to, cites, uses, calls or imports"
   (90).
4. Titles over 65 characters, as BR-117 sets no number: DD-42 (75), DD-46
   (71), DD-41 (70), DD-43 (70). DD-42's shorter "A move of an edge is a
   standing record's edge and where it moves to" (67) loses the successor;
   DD-41's "An identifier is a record's category and a number from its
   sequence" (67) leaves "its" between the record and the category. Keep the
   drafted ones?
5. DD-45 (68) is 3 characters over the mark and its new title only drops
   articles. Keep it in the proposal, or leave DD-45 out with its old title
   (its edges to DD-37 and DD-46 would then be moves)?
