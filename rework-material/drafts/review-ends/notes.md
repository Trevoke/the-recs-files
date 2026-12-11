# Notes: Review a proposal ends once the record keeper has read the proposal

One proposal, `proposal.org`, source record `?uc-162`: two successors
(`?uc-162` of UC-162, `?uc-88` of UC-88) and 4 moved edges of 4 records.
Nothing is retired. No term is new.

The ruling, rework.org, "Review and Agree" (record keeper, 2026-12-11): two
use cases with two purposes; Review a proposal ends once the record keeper has
read the proposal, and calls no Agree to a proposal: its step 4 and the
extensions 4a–4d go; agreeing is a goal the record keeper starts separately.

Opened with `./recs-db show` before use: UC-162, UC-88, UC-146, UC-139,
UC-124, UC-135, UC-126, UI-79, UL-133, IO-118, BR-148, BR-149, BR-150.
`./recs-db cited-by` UC-162, UC-88, UC-146. `./recs-db lineage UC-162`.
`./recs-db search review`, `search reviews`.

## `?uc-162 Review a proposal`

Step 4 (calls UC-146) goes, with 4a (calls UC-155), 4b (calls UC-154), 4c
(defers) and 4d, and their edges: calls UC-146 from 4, UC-155 from 4a,
UC-154 from 4b; uses UL-73 and UL-119 from 4, 4a, 4b, 4c; UL-73 and UL-133
from 4d.

3a2's "continue at 4" becomes "the use case succeeds", the words UC-146 6a
and IO-118's form use for an extension that ends the use case.

4d, "The proposal does not stand: the use case succeeds", is dropped, not
moved. Its condition is the outcome of Agree to a proposal at 4. Before 4 it
does not arise as a condition of its own: the precondition is "The proposal
is open", 1a1 finds an open proposal, and UC-139 holds the same precondition;
a proposal already accepted or abandoned is refused at acceptance, in Agree to
a proposal (5b, BR-127), as UI-79 gives, not in Review. Read at 1 or 2, "does
not stand" would hold of every open proposal, since UL-133 stand is a
record's: an open proposal's records are proposed, not accepted.

Kept as they stand, each read against the ruling:
- Precondition, "The proposal is open": still what 1 and 2 need.
- Minimal guarantee, "the standing records are exactly those the record
  keepers agreed to": it speaks of what the records hold, not of an agreement
  in this use case; with no step that changes a record, it holds trivially.
- Success guarantee: speaks only of what the record keeper has seen.
- i1, "wants to weigh the proposal against the records as they now stand
  before anyone agrees to it": it names agreeing as what the weighing comes
  before, not as a step of Review; steps 2 and 3 still serve it. A question
  below.
- i2: unchanged. No trigger, before or after.

## `?uc-88 Change the standing records`

UC-88 calls Review a proposal at 2, and relied on it to lead to agreement:
its 2a ("The proposal is abandoned") and 2b ("The proposal is deferred")
name outcomes that came from Review's 4b and 4c, which no longer arise at 2,
and with Review ending at reading no step of its main success scenario makes a
record stand, so nothing reaches its success guarantee "The standing records
hold what the record keepers agreed to". Plainly needed to keep it true.

Drafted as the record keeper ruled (rework.org, "On the review-ends draft",
2026-12-11): Review is optional. The main path goes from creating the
proposal to agreeing to it, Agree to a proposal showing the proposal at its
own 2:
- step 2, "The record keeper agrees to the proposal", calling UC-146;
- 2a, "The record keeper wants to weigh the proposal first:", with 2a1, "The
  record keeper reviews the proposal; continue at 2", calling `?uc-162` by
  handle ("weigh" as Review a proposal's i1 says it; UC-146's 1a, "A review
  has just shown the proposal: continue at 3", then takes the agreement on);
- the old 2a, 2b, 2b1, 2b1a, 2b1b renumbered 2b, 2c, 2c1, 2c1a, 2c1b, their
  text and edges unchanged. Agree to a proposal fails at its 3b (abandons)
  and 3c (defers); by BR-150 UC-88 fails with it at 2 unless an extension
  names the failure, which 2c does for deferral.
Everything else, guarantees, interests and var 1, is word for word.

Moves (UC-88's callers): UC-149 at 6, UC-158 at 4a1, UC-160 at 4b2, UC-161
at 3. No standing record other than UC-88 cites UC-162.

`python3 rework-material/drafts/form-io/check-moves.py`: needed 4 held 4
missing 0 extra 0.

`./recs-db check form`: "The change would be applied; nothing was written."

## Questions, ruled

1. (ruled 2026-12-11, rework.org "On the review-ends draft") How Change the
   standing records reaches agreement: Review is optional; the main path goes
   from creating the proposal to agreeing to it, with an extension at 2 for
   reviewing first.
2. (ruled 2026-12-11, same entry) `Review a proposal` i1 keeps "before anyone
   agrees to it", as why one reviews.

## Other faults, listed, not fixed

- UC-88's 2b1a, now 2c1a, is indented four spaces where IO-118 gives eight,
  and its 2a and 2b1a (now 2b, 2c1a) say only what BR-150 gives with no
  extension (rework.org, the open UC-88 item): carried over word for word.
- UC-88's "deferred" (2c, 2c1b) and Agree to a proposal's "defers" have no
  term.
