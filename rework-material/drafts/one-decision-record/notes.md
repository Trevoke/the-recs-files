# Notes: a record holds one decision

One proposal, `proposal.org`, source record `?br-141`: one successor (BR-141)
and the move of 1 edge of 1 standing record. Nothing is retired. No term is
new: no term holds "decision", so it stays a plain word, as in BR-141.

Direction: the record keeper (`rework.org`):
- "One decision to a record" (2026-12-10): (b), one general rule, superseding
  BR-141, holding every category: a record is "a decision record", not "a
  record of decisions" but "a record of a single decision". "The power and the
  trick is to capture meaningful decisions — the fewest possible decisions
  with the greatest possible impact."
- TRF-166's ruling: "an ADR holds one decision. that decision can be big or
  small, and 'consequences' indicate what happens as a result, but it's one
  decision"; its reason ADR-155 §Decision.
- The Parnas rulings (2026-12-08, 2026-12-09): a style guide record holds one
  decision likely to change, each other such decision a record of its own
  (example 6).

## The record

| Handle | Record | What it is |
|--------|--------|------------|
| `?br-141` | BR-141 → successor | "A record holds one decision", in IO-122's form. Cites ADR-155 §Decision (the reason) and IO-115 (an architectural decision's consequences), as BR-141 did. Uses UL-99 Record, UL-107 Category, UL-129 Citation, UL-136 Superseded (verb sense) in the rule, UL-130 Proposed (verb sense) in example 1. BR-141's UL-99/UL-130/UL-136 edges kept; UL-107 and UL-129 are new. |

The rule's text:

    Rule: A record of any category holds one decision, big or small, since a
    citation of the record then names one decision, and a change to a
    decision supersedes one record, as ADR-155 §Decision gives. What follows
    from the decision holds no decision of its own: an architectural
    decision's consequences, as IO-115 gives them, say only what happens as a
    result of its decision. A record is kept for a meaningful decision, so
    the records hold the fewest possible decisions with the greatest possible
    impact.

Examples: 1 to 3 are BR-141's, unchanged (architectural decision). 4, a use
case "Renew a loan" whose steps and extension are parts of one decision,
holds. 5, a business rule "A loan is renewed at most twice" that adds how far
a renewal moves the due date, breaks. 6, a style guide record "Due date" that
adds how a message greets the borrower, breaks (Parnas: likely to change
apart). 7, three business rules holding one decision three times, break; one
record "A loan is renewed at most twice" holds it (the fewest decisions with
the greatest impact). 8, a business rule refusing a renewal when the book is
reserved, the loan overdue, or renewed twice: a list of conditions that is one
decision, when a renewal is refused; holds (ruling (29), added at the record
keeper's direction, 2026-12-10).

Ola has no pronoun. No record is named by identifier in the examples; titles
are quoted, as BR-141 and BR-117 write them.

## Moves

BR-141 is cited by UC-156 (`Draft a record in its category's form`) at step 2
alone; that edge moves to `?br-141`. UC-156 needs no successor: step 2 is
where every record is drafted (var 2'), and the rule now holds there for
every category, not only for architectural decisions.

`rework-material/drafts/form-io/check-moves.py`:

    superseded: {'BR-141': '?br-141'}
    needed 1 held 1 missing 0 extra 0

## Records that say this for one category

- IO-115 (`The text of an architectural decision`): gives the three sections;
  says nothing on one decision. No contradiction; unchanged.
- IO-104 (`The text of a style guide record`): "The rule covers one decision
  likely to change" left the form (ruling (7)); it says nothing on one
  decision. No contradiction; unchanged.
- UC-156 step 2: its only citer; the edge moves.
- ADR-155 §Decision ("state each truth in one record") and UL-99 Record ("a
  short statement of one truth"): agree with the rule; unchanged (see
  question 1).
- ADR-162 (each term and each bounded context is a record of its own): agrees;
  unchanged.
- None contradicts the general rule, so none changes in this proposal.

rework.org items this closes, when accepted: "A general rule 'a record holds
one decision', which would also hold the style guide candidate"; "A business
rule (candidate): a style guide record holds one decision likely to change".

## Questions for the record keeper (ruled 2026-12-10)

1. UL-99 Record says "one truth", ADR-155 §Decision "each truth", the rule
   "one decision". Are a truth and a decision one concept (BR-62: a concept
   goes by one term)? If so, UL-99 at its next change (it would move 260
   edges, as a rework.org item notes).
   Ruled: logged for UL-99's next change, not in this proposal.
2. The record keeper's sentence on meaningful decisions is written into the
   rule, and example 7 breaks it (three records holding one decision). Is it
   part of the rule, or guidance only, outside the rule and its examples?
   Ruled: the sentence stays in the rule, example 7 as drafted.
3. Ruling (29), "a list of conditions is one rule when the list is one
   decision", is held by no record; an example here could hold it. Add one?
   Ruled: yes; example 8 holds it.

## Checks

`./recs-db check form proposal.org`: "The change would be applied; nothing
was written."
