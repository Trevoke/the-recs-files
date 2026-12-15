# Notes: a reification review reads the business rules too

One proposal, `proposal.org`, source record `?reification-review`: a
successor of `UL-151: Reification review` (Record reification), and 1 moved
edge of 1 record. Nothing new, nothing retired, no new term.

The direction: rework.org "On the recs-reviewing-code review" (2) (record
keeper, 2026-12-15): UL-151 gets a successor, "...against the records its
plans cite, and the business rules a step of a plan is carried out by".

## The line changed, before → after

- before: `A read-only reading, by the [[UL-110][agent]], of the work of a [[UL-150][task]], a [[UL-149][user story]] or an [[UL-148][epic]] against the [[UL-141][records]] its plans [[UL-129][cite]].`
- after: `A read-only reading, by the [[UL-110][agent]], of the work of a [[UL-150][task]], a [[UL-149][user story]] or an [[UL-148][epic]] against the [[UL-141][records]] its plans [[UL-129][cite]], and the business rules a step of a plan is carried out by.`

The record's form is kept (IO-166: titled with the term, one definition, a
noun phrase that reads in place of the term). "Business rule" and "step" are
no terms (`recs-db projection UL`: none; a business rule is one of the
categories, and `UL-107: Category` is "The kind a record is", which does not
read in place of "business rules"), so the new words take no edge, as UC-216
says "step" and lists "Business rules" with no edge. Edges: UL-151's as the
store holds them (belongs to BC-9; uses UL-110, UL-129, UL-141, UL-148,
UL-149, UL-150).

## Moves (1 edge, 1 record)

- BR-243: uses UL-151 → `?reification-review` (1)

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/review-scope/proposal.org
    superseded: {'UL-151': '?reification-review'}
    needed 1 held 1 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/review-scope/proposal.org
    The change would be applied; nothing was written.

## Questions

None.
