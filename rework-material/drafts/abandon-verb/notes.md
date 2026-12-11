# Notes: a verb sense for abandon, in both Abandoned terms

One proposal, `proposal.org`, source record `?ul-98`: two successors
(`?ul-98` of `UL-98: Abandoned` (Record management), `?ul-95` of
`UL-95: Abandoned` (Proposal context)), and 23 moved edges of 16 records.
Nothing is retired. No term is new.

The direction: `BR-169: A word cites a term only where its definition could
replace it`, whose rule reads a verb in place of the term's verb sense; and
rework.org, "The verb question" and "On the verb senses draft" (record keeper,
2026-12-10), done as TRF-172: a verb that carries a term's meaning takes a
labelled verb sense in the term's record. The item logged in rework.org:
"Abandoned (UL-98, a record's; UL-95, a proposal's) has no verb sense, though
"abandons" cites each".

Opened with `./recs-db show` before use: UL-98, UL-95, UL-130..UL-137,
BR-169, IO-149 (where the verb sense goes, and its shape), and each record
that cites UL-98 or UL-95. Every standing record's text was read through the
service's `/records/ID` route for "abandon" in any form.

`./recs-db check form rework-material/drafts/abandon-verb/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

`timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/abandon-verb/proposal.org`:
"needed 23 held 23 missing 0 extra 0".

## 1. The verb senses

Each definition is word for word as it stands; each successor adds only a
second paragraph, as IO-149 gives it ("As a verb, ", the verb in its base
form, ": ", one verb phrase in the base form).

- `?ul-98` (a record's): "As a verb, abandon: drop without the record
  keeper's agreement, once submitted for it." Shaped on Proposed's ("submit
  for the record keeper's agreement") and Withdrawn's ("make no longer hold,
  once accepted"). Its one edge, to UL-119, is the definition's.
- `?ul-95` (a proposal's): "As a verb, abandon: drop, with every record it
  proposes." Shaped on the proposal's Accepted, UL-132 ("count as agreed to by
  the record keeper, with every record it proposes"). Its edges, to UL-99 and
  UL-130, are the definition's.

Read in place of the verb, in the records that cite it with a verb:

- BR-168, rule (UL-98): "A revision that removes a record from its proposal
  abandons that record" reads "... drops that record without the record
  keeper's agreement, once submitted for it".
- UI-92, 1 (UL-98): "Where the revision abandoned records" reads "Where the
  revision dropped records without the record keeper's agreement, once
  submitted for it".
- BR-167, example 1 (UL-95): "When Ola abandons EXP-12" reads "When Ola drops
  EXP-12, with every record it proposes".
- BR-127, example 2 (UL-95): "When Mara abandons it" reads "When Mara drops
  it, with every record it proposes".
- IO-154, its example (UL-95): "The record keeper abandoned EXP-10" reads
  "The record keeper dropped EXP-10, with every record it proposes".
- ADR-167, Decision (UL-95): "agree to it or abandon it whole" reads "agree
  to it or drop it whole, with every record it proposes".
- ADR-167, Consequences (UL-95): "Abandoning a proposal marks it Abandoned"
  reads "Dropping a proposal, with every record it proposes, marks it
  Abandoned".
- ADR-187, Consequences (UL-95): "the proposal it made, revised, agreed to or
  abandoned" reads "... or dropped, with every record it proposes".

Every other citation of either term is the adjective or the status, which the
definition reads as it stands (ADR-167, ADR-186, ADR-188, BR-118, BR-152,
BR-167's rule, UC-154 §2, UC-155 §4c, BR-127's rule, UC-164 §2b, §2c1a,
UI-84 §4, UI-91).

## 2. The moved edges

Every edge to UL-98 or UL-95 moves to its successor, each with its section
(USES only; no record CITES either term): ADR-167 (3), ADR-186 (1), ADR-188
(1), BR-118 (1), BR-152 (1), BR-167 (2), BR-168 (1), UC-154 (4), UC-155 (1),
UI-92 (1), ADR-187 (1), BR-127 (1), IO-154 (1), UC-164 (2), UI-84 (1),
UI-91 (1): 23, 11 to `?ul-98` and 12 to `?ul-95`.

## 3. Citations of the wrong term

None found. Each bracket cites the term of the thing it speaks of: every
"abandon" of a proposal cites UL-95, and every abandoned record cites UL-98
(ADR-167's Consequences cites both in one sentence, each rightly: "marks it
[UL-95] Abandoned and every record it proposes [UL-98] abandoned"; UC-154 §2
likewise). No edge is moved to the other term.

## 4. Other faults, listed, not fixed

A verb that carries one of the terms' meanings, with no bracket (a plain word
where BR-169 would read the verb sense):

- UC-154 §1: "which proposal to abandon" (UL-95).
- UI-84 §4: "the record change accepts or abandons a proposal" (UL-95; accepts
  likewise unbracketed).
- UI-91: "a record change of theirs accepts or abandons a proposal"; "says
  whether it is accepted or abandoned" (UL-95).
- UI-92 §1: "each record it abandoned", in the sentence whose first
  "abandoned" is bracketed (UL-98).
- BR-127, example 3: "naming the change that abandoned it" (UL-95).
- BR-167, example 1, its title: "The one where Ola abandons the proposal"
  (UL-95).
- ADR-167, Context: "abandoning or revising one proposal"; Consequences: "a
  record it removes from the proposal is abandoned" (UL-98).

Whether a second use in one sentence, or a use in an example's title, takes a
bracket of its own is no part of this draft; these are listed for the next
change of each record.

The noun "abandonment" (ADR-167, Context; ADR-185) reads as neither
definition, and is a plain word.

## 5. Questions

1. `?ul-95`'s verb sense says "drop, with every record it proposes", leaving
   out "by the record keeper", which the definition says. UL-132's sense keeps
   it ("count as agreed to by the record keeper, ..."), as its verb is read
   with the change or the system as subject. Abandon's subject, in each
   citing sentence, is the one who drops the proposal: Ola, Mara, the record
   keeper, a record change, or the system marking it (ADR-187: "the proposal
   it ... abandoned"). Recommend: leave the record keeper out, as the subject
   names who drops it, and "Ola drops EXP-12 by the record keeper" would not
   read.
2. In ADR-187's Consequences, "the proposal it made, revised, agreed to or
   abandoned" reads "... or dropped, with every record it proposes", where
   "it" may be read as the change rather than the proposal. Recommend: leave
   it, as the proposal is the nearer noun; note at ADR-187's next change.
