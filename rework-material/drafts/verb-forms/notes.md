# Notes: the verb-forms sweep

One proposal, `proposal.org`, source record `?uc-146`: 32 successors, each
adding only a citation of a term's verb sense where its record owes one, or
(UC-146 i1, UC-154 i1) the proposal's term in place of a record's, or (UC-154,
UC-155, UC-160, UI-83) the identifiers its edges already name; and 41 moved
edges of 22 records. The edges to UC-154, UC-155 and UI-83 are all held by
records of the proposal (UC-146, UC-165), and name their handles. Nothing is retired. No term is new.

The direction: rework.org, "The verb-forms sweep" (record keeper,
2026-12-11), on the analysis `rework-material/analysis/verb-forms/classification.tsv`
(ef43df2). A bracket is owed once per edge, as
`BR-115: A proposed record's text cites each term used and use case called`
stands:
- Rule: the text of each record cites, in double brackets, outside a block,
  each term it has a uses edge to, "in the section the edge goes from, or
  anywhere in its text where the edge goes from the whole record"; example 9:
  a term counts as cited where a use case's field says it.

Each bracket was read against
`BR-169: A word cites a term only where its definition could replace it`:
- Rule: a word cites a term only where the term's definition, or for a verb
  its verb sense, could replace it and the sentence still reads.

Opened with `./recs-db show` before use: BR-115, BR-169, UL-129, UL-130,
UL-131, UL-132, UL-133, UL-135, UL-136, UL-139, UL-140, and each record of the
analysis's C and U rows, read again through the service's `/records/ID` route
(every one still stands as the analysis read it; no proposal is open).

`./recs-db check form rework-material/drafts/verb-forms/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

`timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/verb-forms/proposal.org`:
"needed 41 held 41 missing 0 extra 0".

## 1. Where each category holds its edges

Read over every standing record: every uses edge of a business rule (249),
a UI record (112) and an I/O record (160) goes from the whole record; an
architectural decision's go from its section (412, and 27 from the whole
record); a use case's go from its step, extension or interest (669), and from
the whole record for the terms its fields say (101). No use case field holds a
double bracket.

So a business rule, a UI record or an I/O record owes one bracket for a term,
at the first use that reads; an architectural decision or a use case, one in
each section that uses it; and a use case's field owes an edge from the whole
record and no bracket (BR-115 example 9).

## 2. The citations added (33 rows, 33 brackets, 3 edges with no bracket)

Each successor adds a uses edge to the term, from the section (ADR, UC) or
from the whole record (BR, UI, IO, a UC field), as section 1 gives.

cite, `UL-129: Citation` (Record management), "mention by its identifier,
with any sections of it a sentence means, or by a heading of the knowledge
base" (8 brackets, 3 field edges):
- BR-153, example 3: "`EX-41: The renewal receipt` [[UL-129][cites]] `EX-20: Due date`".
- BR-154, its rule: "a UI record that each of their steps [[UL-129][cites]]".
- BR-156, example 1: "whose step 3 [[UL-129][cites]] EX-3".
- BR-158, example 2: "step 2 of the successor of `EX-5: Return a book` [[UL-129][cites]] `EX-6: A late book is fined`".
- BR-170, its rule: "a record [[UL-129][cites]] another record rather than restate it".
- UC-160 §3: "each step of it [[UL-129][citing]] the records it reifies".
- UC-160 §4: "checking each step against the records it [[UL-129][cites]]".
- UC-160 §4c1: "The agent [[UL-129][cites]], where the code performs the operation, the heading of the knowledge base" (the verb sense's "or by a heading of the knowledge base").
- UC-158, UC-161, UC-165, success guarantee ("cites no withdrawn record", "cites no record the change superseded", "each cited"): an edge to UL-129 from the whole record.

propose, `UL-130: Proposed` (Record management), "submit for the record
keeper's agreement" (7):
- ADR-89 §Consequences: "is [[UL-130][proposed]] before it is used".
- BR-89, example 1: "When Ola [[UL-130][proposes]] the UI record".
- BR-137, example 1: "When Ola [[UL-130][proposes]] a successor".
- BR-157, example 1: "EXP-7 [[UL-130][proposes]] EX-36".
- BR-164, example 1: "proposals/loan.org [[UL-130][proposes]] the term" (the file submits the term, as the record keeper sends it).
- IO-145: "a record a proposal [[UL-130][proposes]] by its handle".
- UI-84, condition 3, in the Say words: "'The change is left as it was [[UL-130][proposed]].'"

stand, `UL-133: Standing record` (Record management), "be accepted, and
still hold" (7):
- ADR-188 §Context: "joined [[UL-133][standing records]]".
- BR-67, example 1: "and both [[UL-133][stand]]".
- BR-89, example 1: "\"A date is written day, month, year\" [[UL-133][stands]]".
- IO-144: "EX-20, the [[UL-133][standing record]] titled Due date".
- UC-147 §4a: "No [[UL-133][standing]] business rule holds the situation" (as three standing records already bracket "standing" before a noun).
- UI-88, condition 2: "Where no [[UL-133][standing]] business rule holds the situation".
- UI-89, condition 3, in the Say words: "'This change does not invalidate [[UL-133][standing records]].'"

retire, `UL-135: Retired` (Record management), "withdraw, and replace by
nothing" (1):
- BR-157, example 1: "and [[UL-135][retires]] EX-4".

accept, a record's, `UL-131: Accepted` (Record management), "count as agreed
to by the record keeper" (3):
- ADR-163 §Consequences: "an [[UL-131][accepted]] record, its edges and its text".
- ADR-167 §Context: "a record of its own that, once [[UL-131][accepted]], retires the record it names".
- BR-163, example 5: "`EX-46: Loan`, has since been [[UL-131][accepted]]".

supersede, `UL-136: Superseded` (Record management), "withdraw, and replace
with one or more other records" (6):
- BR-137, example 5's title: "the same proposal [[UL-136][supersedes]] the term".
- BR-153, example 1: "Ola's proposal [[UL-136][supersedes]] `EX-20: Due date` with `EX-35: Due date`".
- UC-119 §3a1, UC-138 §3a1: "whether to [[UL-136][supersede]] that record" / "the record".
- UI-85: "a record their record change [[UL-136][supersedes]] or retires".
- UI-89, its sixth item, in the Say words: "[record name of the record the proposal [[UL-136][supersedes]] or retires]".

abandon, a proposal's, `UL-140: Abandoned` (Proposal context), "drop, with
every record it proposes" (1):
- UI-89, its last item, in the Say words: "'Agree, revise, defer or [[UL-140][abandon]]?'" (the proposal the reply shows).

## 3. UC-146 i1 and UC-154 i1

"wants the [[UL-73][proposal]] to [[UL-133][stand]] whole" cited a record's
term about a proposal. It now reads "wants the [[UL-73][proposal]] to be
[[UL-132][accepted]] whole, as they agreed to it, or not at all", with
`UL-132: Accepted` (Proposal context), "Agreed to by the record keeper, with
every record it proposes": "to be agreed to by the record keeper, with every
record it proposes, whole". It is the word of UC-146's own step 5 ("The system
[[UL-132][accepts]] the proposal whole"). Its i1 edge to UL-133 goes, and one
to UL-132 comes; UL-133 stays used from the whole record and from i2.

UC-154 i1, at the record keeper's ruling (rework.org, "On the verb-forms
draft", 2026-12-11): "so that it never stands" now reads "so that it is never
[[UL-132][accepted]]" ("so that it never counts as agreed to by the record
keeper, with every record it proposes"), with an edge from i1 to UL-132. i1
held no edge to UL-133, so none goes.

## 4. The C rows not bracketed (41)

- Once per edge (24): a later use where an earlier use cites the term from
  the same section, or from the whole record: BR-153 (cite at examples 3 and
  4, three; supersede at example 3, one), BR-137 (propose at examples 2 to 7,
  eight), BR-89 (stand, examples 2 and 3), BR-67 (stand, examples 2 and 3),
  BR-157 (retire, the Then of example 1), BR-164 (propose, examples 2 and 3),
  ADR-167 §Context (the second "accepted record"), ADR-188 §Context (the
  second "standing records"), UI-84 (condition 4's Say words), UI-85 (its Say
  words, "was superseded by"), UI-88 (its example's heading).
- A use case field whose record already has the edge from the whole record
  (13): UC-119 (twice), UC-137 (twice), UC-138 (twice), UC-146, UC-155
  ("proposed"/"proposes", UL-130); UC-154 ("standing", "stands", UL-133;
  "retire", UL-135); UC-161 ("superseded", UL-136). UC-137 takes no successor.
- Not bracketed with UL-133, as ruled (1): UC-154 i1, section 3.

The rows the rulings made plain: ADR-134 §Context, ADR-153 §Consequences and
UC-163's success guarantee ("as they stood/stand"), and ADR-167
§Consequences's "Accepted and Abandoned" (two rows).

## 5. A change beyond the brackets: citations of superseded records

UC-160's text cited `BR-61: Only standing records count in a decision` (its business rules,
at 3 and 4) and `UI-82: The reply that names each place citing a withdrawn record` (§2), both
superseded at TRF-185's version, while its edges had moved to their
successors `BR-151` and `UI-94`. `check form` refused the successor for
citing records it has no edge to; its text now names `BR-151` and `UI-94`,
with the titles as they were, as its edges do.

At the record keeper's ruling (rework.org, "On the verb-forms draft"), three
more standing records with the same fault take successors whose text names
what their edges already name, titles unchanged:
- UC-154 §2a: UI-79 → UI-91 (The reply that says a proposal is already
  accepted or abandoned); its business rules at 2a: BR-73 → BR-152 (Only a
  proposed or an accepted record changes status).
- UC-155 §4: UI-80 → UI-92 (The reply recs-db gives when a proposal is
  revised).
- UI-83: SG-22 → SG-32 (Reference to a record); SG-15 → SG-28 (Citation).

## 6. Questions for the record keeper

None open: UC-154 i1 was ruled (section 3).

## 7. Faults found, not fixed

- The four standing records whose text cited a superseded record its edges
  no longer name are fixed here (section 5); the cause, that a move rewrites
  the edge and not the identifier in the text, is logged in rework.org for the
  reification.
