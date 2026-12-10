# Notes: a labelled second sense for a term's verb

One proposal, `proposal.org`, source record `?io-103`: eleven successors
(`?io-103` of IO-103; `?ul-123` of UL-123 Citation, `?ul-92` of UL-92
Proposed, `?ul-93` of UL-93 Accepted (Record management), `?ul-94` of UL-94
Accepted (Proposal context), `?ul-125` of UL-125 Standing record, `?ul-124` of
UL-124 Withdrawn, `?ul-97` of UL-97 Retired, `?ul-96` of UL-96 Superseded, `?ul-111` of UL-111 Reification,
`?sg-19` of SG-19 Reference to a record), and 388 moved edges of 108 records.
Nothing is retired. No term is new.

The direction: rework.org, "The verb question" (record keeper, 2026-12-10):
a status or noun term takes a labelled second sense for its verb ("As a verb,
retire: …"), one term for one concept, as the sources give a word with two
senses (git "commit"); for cite, propose, stand, retire, reify, accept and
supersede; "refers" is a plain word, its edge to Reference dropped; IO-103
takes a successor allowing a labelled second sense; each verb keeps its edge.
With it: "On the term form draft" (2026-12-10), a citation's words may be an
inflected form of the term only where the term's definition reads in their
place; and 2026-12-06, a verb carrying a term's meaning takes an edge. The
pattern is the knowledge base entry "Published glossary entries name the kind
a term is and what sets it apart, and keep usage and behaviour out", its
sections on git ("commit: As a noun: … As a verb: …") and PostgreSQL
("Relation").

Opened with `./recs-db show` before use: IO-103, IO-107, IO-117, IO-126,
BR-67, SG-19, the projection of UL and each standing UL record's text and
edges; `--json cited-by` of each superseded record (by `check-moves.py`).
The uses counted below were read from every standing record's text through
the service's `/records/ID` route.

`./recs-db check form rework-material/drafts/verb-senses/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

## 1. IO-103's successor

Changed, and nothing else:
- The decision sentence adds: "and, where a verb carries the term's meaning,
  a second sense for that verb, labelled, in a paragraph of its own, which
  reads in place of the verb."
- The grammar:

      ul-text      = definition [(SP / LF) sentence] LF [LF verb-sense]
      definition   = sentence
      verb-sense   = "As a verb, " verb ": " sentence LF
      verb         = 1*ALPHA  ; the verb, in its base form

- "ALPHA is as RFC 5234 gives it." and "; its second sense is no section."
- The writer, after the definition item: "writes a second sense only for a
  verb that carries the term's meaning, one to a record, after the definition
  and a blank line: "As a verb, ", the verb in its base form, ": ", and one
  sentence, a verb phrase in the base form that reads in place of the verb in
  a sentence that uses it, as a word with two senses is given two labelled
  definitions;"
- "Example, a second sense:", before the refused example: Reserved, "Held for
  the borrower who asked for it, and kept from every other." and "As a verb,
  reserve: hold for the borrower who asks for it, and keep from every other.",
  read as "the library reserved the book" → "the library held the book for
  the borrower who asked for it, and kept it from every other".
- The writer item "writes nothing on where or how the thing is written or
  shown, and nothing on what it does or what is done with it" ends ", which
  holds of the definition only, not of a second sense." (ruled 2026-12-10,
  "On the verb senses draft", (2)).
- Its edge to UL-123 Citation goes to `?ul-123`.

The label follows git's ("As a verb: …") with the verb named, as the ruling
words it; the first sense keeps no label (the first sense stays as it
stands). recs-db reads no form for a UL record's text
(`recs_db/lib/recs_db/record_text.ex`, `form/3` falls to the catch-all for
UL: no fields, no sections), so a second paragraph breaks nothing; check
form passes.

## 2. The verb senses

Each sense is a second paragraph after the first sense, which is unchanged
(but for an edge to a record of this proposal, written by handle).

Counts of the verb, as bracketed uses of the term in standing records:
cite 42 (cites 31, cited 6, cite 5); propose 30 (proposes 29, propose 1;
"proposed" 17 more, which the first sense reads); stand 28 (stands 18, stand
9, stood 1); retire 27 (retires 19, retire 7, retiring 1); reify 5 (reifies
3, reify 2); accept 9 (UL-93 accepts 1; UL-94 accept 5, accepts 3; "accepted"
30 more, which the first senses read); supersede 38 (supersedes 33,
supersede 4, superseding 1).

Accept: the one verb use of UL-93 (BR-76, "Ola accepts in a later record
change", of a record) means a record's acceptance; all eight of UL-94 (UC-146
§5 and 4a1, 4a2a; BR-134, BR-135, BR-140; ADR-134; ADR-167) mean a
proposal's. Each stands with the term it holds.

| Term | Sense | Edges (new marked) | One use read in place |
|---|---|---|---|
| Citation | cite: mention by its identifier, with any sections of it a sentence means, or by a heading of the knowledge base. | UL-126, UL-63, UL-122 (all held) | ADR-180: "Records cite one another" → "Records mention one another by their identifier, with any sections of it a sentence means" |
| Proposed | propose: submit for the record keeper's agreement. | UL-119 (held) | BR-67 example 1: "Ola proposes a successor of …" → "Ola submits a successor of … for the record keeper's agreement" |
| Accepted (Record management) | accept: count as agreed to by the record keeper. | UL-119 (held) | BR-76: "Ola accepts in a later record change" → "Ola counts it as agreed to by the record keeper in a later record change" |
| Accepted (Proposal context) | accept: count as agreed to by the record keeper, with every record it proposes. | UL-119, UL-99, ?ul-92 (held) | UC-146 §5: "The system accepts the proposal whole" → "The system counts the proposal as agreed to by the record keeper, with every record it proposes, whole" |
| Standing record | stand: be accepted, and still hold. | ?ul-93 (held) | BR-111: "… and the user interface "The renewal screen" stand" → "… are accepted, and still hold" |
| Withdrawn | withdraw: make no longer hold, once accepted. | ?ul-93 (held) | No standing record says "withdraw"; in Retired's sense, "withdraw, and replace by nothing" → "make no longer hold, once accepted, and replace by nothing" |
| Retired | retire: withdraw, and replace by nothing. | ?ul-124 (held) | BR-136: "Ola's open proposal would retire "Serve the records service over HTTP"" → "would withdraw "Serve …", and replace it by nothing" |
| Superseded | supersede: withdraw, and replace with one or more other records. | ?ul-124, UL-99 (held) | UC-137 5a: "a record it supersedes no longer stands" → "a record it withdraws, and replaces with one or more other records, no longer stands" |
| Reification | reify: carry into what a system does. | UL-118 (new) | UL-113: "the sentence or paragraph of a reification that reifies it" → "… that carries it into what a system does" |

Withdrawn takes a verb sense, and Retired and Superseded say "withdraw",
citing it, as the record keeper ruled (2026-12-10, "On the verb senses
draft", (1)); "withdraw" now reads in place by Withdrawn's second sense.

## 3. BR-67

`BR-67: No chain of edges leads back to the record it starts from`
- Rule: leaving out each edge from a record to a record it supersedes, no
  record has an edge to a record from which a chain of edges leads back to it.

One new edge: UL-111 → UL-118; UL-118 leads to no record. Withdrawn's,
Retired's and Superseded's senses add none (UL-124 → UL-93, UL-97 → UL-124,
UL-96 → UL-124 are held by their first senses). UL-93 leads only to UL-119
and on to UL-118. A depth-first search
over every standing record's CITES and USES edges, with the ten successors'
edges in place of their predecessors', finds no loop. Superseded and Retired
say "replace" rather than "successor", as Successor uses Superseded.

## 4. "refers"

`?sg-19`, SG-19's successor: "the first time the reply refers to them" is a
plain word. Its USES edge to UL-108 Reference stays, now written where its
"Not recommended" example says "as the reply's first [[UL-108][reference]] to
the record" (ruled 2026-12-10, "On the verb senses draft", (3)). Its edges to UL-92 and UL-123 go to `?ul-92` and
`?ul-123`. Two records cite SG-19 (SG-21, UI-70) and move.

## 5. Moves

Every edge of a standing record to a superseded record moves to its
successor: 388 edges of 108 records, Withdrawn's citers among them.
`check-moves.py`: needed 388, held 388,
missing 0, extra 0.

## Questions, ruled

Ruled 2026-12-10, rework.org "On the verb senses draft":
- Retired's and Superseded's verb: (b), Withdrawn takes a verb sense, "As a
  verb, withdraw: make no longer hold, once accepted.", and Retired and
  Superseded say "withdraw", citing `?ul-124`.
- IO-103's "nothing on … what is done with it" holds of the definition only;
  the successor says so.
- SG-19's "reference": bracketed, the edge to Reference kept; "refers" stays
  plain.
- Accept's "count as agreed to by the record keeper" stands.

Still open: Superseded's sense, where its subject is the successor
(ADR-176, "a new record that supersedes it"), reads "replaces it with one or
more other records", the subject being one of them; the inflected-form rule
is held by no record (rework.org, line 398).

## Other faults found (listed, not fixed)

- UL-63 Section says "a citation can refer to" with no edge to Citation.
- UL-111 Reification's first sense says "system" with no edge to UL-118
  (logged); its verb sense now gives the record that edge.
- Unbracketed verb forms outside blocks in standing records: cite 188 in 40
  records, propose 114 in 37, stand 71 in 33, retire 88 in 27, accept 34 in
  25, supersede 63 in 22, reify 1 (UC-152); some are plain words, some field
  names (DD-58, DD-59, DD-61), not read one by one.
