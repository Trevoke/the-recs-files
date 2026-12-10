# Notes: the standing I/O records in the form of IO-100

One proposal, `proposal.org`, source record `?io-86`: twelve successors, one
for each standing I/O record out of the form (IO-86, IO-87, IO-88, IO-89,
IO-90, IO-92, IO-93, IO-94, IO-95, IO-97, IO-98, IO-99), and 62 moved edges
of 19 records. Nothing is retired. No term is new.

Direction: the record keeper, 2026-12-10: bring the standing I/O records into
the form `IO-100: The text of an I/O record` gives, through successors.

Opened with `./recs-db show` before use: IO-100, each standing I/O record
(IO-85 to IO-99, IO-102 to IO-106), BR-66, BR-86, BR-90, BR-94, BR-97,
BR-98, BR-101, BR-108, BR-109, UC-144. `cited-by` on each superseded record;
`lineage` on IO-74, IO-75, IO-76 and IO-82.

Sources: rework.org "On the I/O form draft", "Standing I/O records out of
the I/O form, each at its next change (ruling (9))", "IO-74, IO-75, IO-76 and
IO-82 have no refused example (ruling (8))", "Found 2026-12-10: IO-89's
first writer line ends "gives,;"", "IO-86's example shows review-screen text
out of IO-105 … at its next change"; `rework-material/drafts/form-io/notes.md`
(questions 7, 9, 10 and "Found, not fixed"); the model
`rework-material/drafts/ui-successors/`.

Each successor is made from the record's text as `./recs-db --json show`
gives it, changed only where IO-100 or a logged item asks; its edges are the
record's own, those to a record of this proposal written to its handle.

## Scope

`./recs-db projection IO` gives 20 standing records. Left out:

- IO-100, IO-102, IO-103, IO-104, IO-105: the form records, in form.
- IO-106 `A record in a file`: in form (a name title, its decision first,
  "Format: ABNF (RFC 5234)", "Each rule:", a refused example). Unchanged; its
  edges move.
- IO-85 `Exit statuses and streams of recs-db`: in form already (a name title,
  its decision first, "Format:", "Each exit status:"); no business rule
  refuses an exit status or a stream, as BR-108 does not cite it, so it needs
  no refused example. Unchanged.

IO-74, IO-75, IO-76 and IO-82 no longer stand: `lineage` gives IO-94, IO-95,
IO-99 (by IO-96) and IO-90 as their successors. The logged item is carried by
those four, which take a refused example here.

## Titles

| Record | Old title (characters) | New title (characters) |
|---|---|---|
| IO-86 | A block is read whole, from its begin line to its end line (58) | A block in a record's text (26) |
| IO-87 | The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle (117) | The service's answer to a proposal (34) |
| IO-88 | A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes (122) | A revision file (15) |
| IO-89 | A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves (158) | A proposal file (15) |
| IO-90 | A data description's text is a line citing its edges, … and its invariants numbered (194) | The text of a data description (30) |
| IO-92 | A record is named in a file by its handle or its identifier (59) | A handle or an identifier in a file (35) |
| IO-93 | A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves (119) | A review file (13) |
| IO-94 | A business rule's text opens with its rule and numbers its examples (67) | The text of a business rule (27) |
| IO-95 | An architectural decision's text holds its context, decision and consequences, in that order (92) | The text of an architectural decision (37) |
| IO-97 | A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves (137) | A proposal as sent to the service (33) |
| IO-98 | An edge is written in a record's text as the handle or identifier … in double brackets (204) | An edge in a record's text (26) |
| IO-99 | A use case's text gives its fields and sections by its section headings and the keys of its lines (97) | The text of a use case (22) |

Category texts take "The text of a …", as IO-100, IO-103, IO-104 and IO-105
do; files take their name; the rest name what they give the form of.

## What changed, record by record

In each: the old title, its terms marked as edges the record already holds,
is the text's first sentence; the opening "Grammar (ABNF, RFC 5234)" becomes
"Format: ABNF (RFC 5234)", with "for …" where it had none; each edge to a
record of this proposal goes to its handle. Beyond that:

- `?io-86`: both examples' reading paragraphs end "The rest of the record's
  text is left out here.", so the review-screen lines read as an excerpt of a
  record, not a whole UI record (the logged item).
- `?io-87`: "Format: JSON (RFC 8259), for the body of the service's answer
  to …, one object of content type application/json"; "Example, refused:"
  and "Example, refused, naming a record of the proposal:" become "Example, a
  refusal:" and "Example, a refusal naming a record of the proposal:" (the
  logged candidate); UL-36 in the first example becomes EX-36, as IO-100's
  writer names only made-up records, by EX.
- `?io-88`: "for a revision file"; a new refused example, a removal with text
  under it.
- `?io-89`: "for a proposal file"; "gives,;" becomes "gives;"; UL-36 becomes
  EX-36 in the first example and its paragraph.
- `?io-90`: "Each [[UL-63][section]]:" becomes "Each section:", the edge
  moving to "no [[UL-63][sections]]" in the line after; the Lean-file example
  takes a reading paragraph, which IO-100's example has; a new refused
  example.
- `?io-92`: a new refused example.
- `?io-93`: "for a review file". No refused example: no business rule
  refuses a review file (BR-108 does not cite it; BR-101 has recs-db write
  it).
- `?io-94`: "Each section:"; the UL-63 edge moves to the example's reading
  paragraph, "One [[UL-63][section]], Example, key 1, …"; a new refused
  example.
- `?io-95`: "Each section:"; the edge moves to "no [[UL-63][section]] has a
  default"; a new refused example.
- `?io-97`: "Format: JSON (RFC 8259), for the body of recs-db's POST …, one
  object of content type application/json, which spells the
  [[UL-73][proposal]], [[DD-43]]." takes the list word's qualifier, and the
  list opens "Each member:"; "Each member of a record:" becomes "Each
  member:", its entries saying "a record's …"; "title" is one entry, "the
  proposal's title, and in a record, the record's title. Neither has a
  default."; "fields and sections" becomes "fields, sections", two keys
  (question 1).
- `?io-98`: the examples are put in IO-100's form, each "Example" with its
  shown text and one reading paragraph: "Shown:" and "Shown after …" become
  "Example, as it is shown:" and "Example, as it is shown after the record it
  names is superseded:", and "Example, a term used, as it is shown after the
  term is superseded:", the old "Shown after" words moving into the
  paragraph; the examples with no paragraph (as the text holds it, a term
  used, a step that calls a use case, in a proposal file) take one. A new
  refused example.
- `?io-99`: "Each field, the body of its [[UL-63][section]] with its lines
  joined by a space and its backquotes taken out:" becomes "Each field:", and
  the qualifier the line after its entries, "Each field is the body of its
  [[UL-63][section]], its lines joined by a space and its backquotes taken
  out."; a new refused example.

The new reading paragraphs (`?io-90`'s Lean file, `?io-98`'s six) and the
new refused examples are made up for this draft: each to be read.

## Refused examples

IO-100's writer asks for one "wherever a business rule refuses a text out of
the form". `BR-108: A file or object not wholly in its form is refused whole`
cites, of these records, IO-86, IO-88, IO-89, IO-90, IO-92, IO-94, IO-95,
IO-97, IO-98 and IO-99 (and IO-87 only as the service's answer).

| Record | Refused example | Out of the form at | Refused by |
|---|---|---|---|
| IO-86 | had one (no end line) | | BR-108 |
| IO-88 | new: a removal with text under it | its fourth line | BR-108 (its example 4) |
| IO-89 | had one (source record heads no record); its "file sent twice" example is now "Example, a refusal:" | | BR-97 |
| IO-90 | new: invariants v1, v3 | the line of v3 | BR-108 (its example 5) |
| IO-92 | new: `?Expiry` | the capital E | BR-108 |
| IO-94 | new: no "Rule: " | its first line | BR-108 |
| IO-95 | new: Decision before Context | its first line | BR-108 |
| IO-97 | had two (DD-43 v5, v8) | | BR-108 |
| IO-98 | new: a title in a cited edge | the space after §2: | BR-108 |
| IO-99 | new: "** Actor" | its first line | BR-108 |

None for IO-87 (its 409 answers are in the form; no rule refuses an answer)
and IO-93 (no rule refuses a review file).

IO-88's old "Example, refused:" (a record with an IDENTIFIER, refused by
`BR-98: recs-db does not send a file twice`) shows a file in the form that
is refused for being sent once already, not a text out of the form; it is
relabelled "Example, a refusal:", as ruled, and the new one added (question 2).

## A citation of an I/O record's section

No standing record cites an I/O record's section (`cited-by` on each gives
no sections), so no move carries one; the I/O records' own citations of ADR
sections (ADR-100 §Decision, ADR-108 §Decision, §Consequences, ADR-129
§Context, §Consequences, ADR-103 §Decision, ADR-114 §Decision) are kept as
they were.

## Moves

From `./recs-db --json cited-by` on each superseded record, every edge of a
standing record not in the proposal; the edges among the twelve are written
to the successors.

- BR-94 (6), BR-95 (4), BR-98 (2), BR-99 (3), BR-100 (2), BR-101 (1),
  BR-103 (1), BR-108 (11), BR-109 (6)
- IO-100 (2), IO-102 (1), IO-103 (2), IO-104 (2), IO-105 (2), IO-106 (7)
- UC-132 from 1 (3), UC-135 from 3 (1), UC-144 from 1 and 2b (5)
- UI-66 (1)

`python3 -I rework-material/drafts/form-io/check-moves.py rework-material/drafts/io-successors/proposal.org`:

```
needed 62 held 62 missing 0 extra 0
```

`./recs-db check form ../rework-material/drafts/io-successors/proposal.org`:

```
The change would be applied; nothing was written.
```

`check form` does not read the I/O form yet: a scratch copy with "Each
part:" in place of "Each rule:", and one with "Grammar (ABNF, RFC 5234)"
back, both pass. Each successor was read against IO-100's grammar and writer
by hand.

## Questions for the record keeper

Ruled (record keeper, 2026-12-10, rework.org "On the I/O successors draft"):
questions 1, 3, 4 and 5 as drafted. Question 2: in `?io-88` and `?io-89`,
each "sent once already, refused" example (a file in the form that BR-98
refuses) is relabelled "Example, a refusal:", as `?io-87`'s. Done: `?io-88`'s
"Example, refused:" (the record with an IDENTIFIER) and `?io-89`'s "Example,
a file sent twice, refused:" both read "Example, a refusal:".

1. (Ruled: as drafted.) **IO-97's two member lists.** IO-100's writer gives no two entries one
   key, and a list opens "Each member:" only. Drafted: one "title" entry for
   both, "the proposal's title, and in a record, the record's title"; the
   record's members a second "Each member:" list, each entry saying "a
   record's …"; "fields and sections" two keys. Or one list, or keys such as
   "record title"?
2. (Ruled: relabelled "Example, a refusal:".) **IO-88's and IO-89's "sent once already" examples.** IO-100 reads
   "refused" as a text out of the form; these two show a file in the form,
   refused by BR-98. Kept as they were. Relabel them ("Example, a file sent
   once already:"), or keep them?
3. (Ruled: as drafted.) **IO-92's title.** "A handle or an identifier in a file", as a name for
   what it gives the form of; "the name of a record" was avoided beside
   `UL-66: Record name`. Or another?
4. (Ruled: as drafted.) **IO-97's title.** "A proposal as sent to the service". Or "The object
   recs-db sends the service"?
5. (Ruled: as drafted.) **"Example, a refusal:"** (IO-87): the logged candidate, taken; to be
   agreed.

## Other faults found (not fixed)

- IO-98's shown edges (`[[EX-12 §2][EX-12 §2: Renew a loan]]`) are not in
  its own grammar: described takes a name, not a name and sections, before
  "][".
- IO-97 keeps "The service reads the members in any order, and keeps source
  with the proposal …" (logged, open from TRF-141).
- `check form` does not hold a file's I/O texts to IO-100 (above); owed in
  the reification with ruling (12).
