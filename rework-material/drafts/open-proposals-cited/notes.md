# Notes: Agree to a proposal and Review a proposal list the open proposals where the record keeper does not name one

One proposal, `proposal.org`, source record `?uc-121`: two use case successors,
`?uc-121` and `?uc-92`, and 2 moved edges of 1 record. Nothing is retired. No
term is new.

The ruling, rework.org, "Form questions, rulings 2026-12-09", UI (6): "UI-36
keeps its reason to exist: an extension of UC-109 and of UC-92 cites it, since
a deferred proposal has to be found again." UI-36 is now
`UI-57: The reply that lists the open proposals, each by its source record`
(TRF-144); UC-109 is now `UC-121: Agree to a proposal`. Background:
`rework-material/gap-answers-best-guess.md`, UI "### 6. Does `UI-36` keep a
reason to exist".

Opened with `./recs-db show` before use: UC-121, UC-92, UC-88, UI-57, IO-96,
BR-66, BR-80, BR-89, BR-90, BR-92, ADR-134; `./recs-db cited-by` UC-121 and
UC-92. Drafted against the store with TRF-144 accepted; no proposal is open.
`./recs-db check form proposal.org`: "The change would be applied; nothing was
written."

## Why the extensions are needed

- `UC-121 §1, §3c: Agree to a proposal`:
  - §1: the record keeper asks the agent for a proposal to agree to
  - §3c: the record keeper defers: the use case fails; the proposal stays open
- `UC-92 §1, §4c: Review a proposal`:
  - §1: the record keeper asks the agent for a proposal
  - §4c: the record keeper defers: the use case succeeds; the proposal stays open
- `UC-88 §2b1: Change the standing records`: the record keeper agrees to the
  proposal "in a sitting of its own".

A deferred proposal is found again in a later sitting; step 1 of each use case
has no path for a record keeper who does not name it. `BR-66: A record has edges only to its own category and the categories its category points to`
lets a use case cite a UI record.

## The successors: changed text, old and new

The form is `IO-96: A use case's text gives its fields and sections by its section headings and the keys of its lines`:
an extension line keyed by its step and a letter, ending in a colon, its step
indented four spaces under it.

`?uc-121` succeeds `UC-121: Agree to a proposal`. New, under "Extensions",
after 1a (UC-121 already holds "1a. A review has just shown the proposal:
continue at 3."):
```
1b. The [[UL-6][record keeper]] does not name the [[UL-73][proposal]]:
    1b1. The [[UL-74][agent]] lists the open [[UL-73][proposals]], as [[UI-57]] gives; back to 1.
```
Edges added: CITES UI-57 from 1b1; USES UL-6 and UL-73 from 1b, UL-73 and
UL-74 from 1b1. Nothing else changes; a diff of the stored text against the
draft shows only these two lines.

`?uc-92` succeeds `UC-92: Review a proposal`. New, first under "Extensions":
```
1a. The [[UL-6][record keeper]] does not name the [[UL-73][proposal]]:
    1a1. The [[UL-74][agent]] lists the open [[UL-73][proposals]], as [[UI-57]] gives; back to 1.
```
Edges added: CITES UI-57 from 1a1; USES UL-6 and UL-73 from 1a, UL-73 and
UL-74 from 1a1.

One change beyond the extension, which the proposal needs: UC-92's step 4
calls UC-121, which this proposal supersedes, so `?uc-92` calls `?uc-121`
from 4 ("4. The record keeper [[?uc-121][agrees to the proposal]]."), as
`BR-80: An updated edge goes to the successor and sections that carry what its record rests on`
gives. Without it `?uc-92` would rest on a record that no longer stands
(`BR-70: A proposal's records rest only on standing records and on one another`).
A diff of the stored text against the draft shows only that line and the two
new ones.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`,
each as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
gives:
- `UC-88: Change the standing records` calls UC-92 from step 2 and UC-121
  from step 2b1: `CALLS: UC-92 from 2 to ?uc-92; UC-121 from 2b1 to ?uc-121`.
- UC-92's call of UC-121 from step 4 is an edge of a record this proposal
  supersedes, which BR-92 leaves out; `?uc-92` holds it, to `?uc-121`.

A script compared the `* Move` blocks with `./recs-db --json cited-by` for
UC-121 and UC-92: 2 needed, 2 held, none missing, none extra.

## Would a called subfunction hold the shared extension better?

The two extensions are word for word the same but for their keys: a
duplicated piece of behaviour, which the memory rule "shared use case
behaviour goes in the subfunction" would put in one use case both call.
Neither calls the other at step 1 (UC-92 calls UC-121 only at step 4), so
that would be a new subfunction use case, e.g. "Find an open proposal"
(candidate), called at step 1 of each, holding the listing as UI-57 gives,
and whatever else finding a deferred proposal comes to hold (the
record keeper picking one; no proposal open, question 2). Today it would hold
one step, so the gain is small; if either open question below adds a step,
the gain grows, as each added step would otherwise be written twice. The
extensions are drafted as ruled; whether to make the subfunction is the
record keeper's to decide.

## Open questions for the record keeper

1. Where the listing goes back to: the draft says "back to 1", where the
   record keeper asks again, naming a proposal. The alternative: "the record
   keeper names one; continue at 2".
2. Where no proposal is open, UI-57 says "No open proposals.", and "back to 1"
   then has nothing to name. Both use cases have the precondition "The
   proposal is open." Does the extension end there ("the use case fails"),
   or does the precondition cover it? The draft adds no such line, as it
   would be behaviour the ruling did not give.
3. Should a subfunction hold the listing (above)?

## Other faults found, not fixed

- UC-121 holds a CITES edge to `BR-76: One status change per record per record change`
  with no section key, beside the one from 5b1; its text cites BR-76 only
  under 5b1. The successor carries it as it stands.
