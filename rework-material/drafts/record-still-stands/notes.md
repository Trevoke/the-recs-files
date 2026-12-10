# Notes: Validate that a record still stands

One proposal, `proposal.org`, source record `?uc-stands`: one new use case
(`?uc-stands`), three successors (`?uc-96` of UC-96, `?uc-120` of UC-120,
`?uc-94` of UC-94), and 6 moved edges of 5 records. Nothing is retired. No
term is new; the title of `?uc-stands` is a candidate.

The direction, rework.org (logged 2026-12-10): "Follow-on: UC-96 §2, §2a,
§2a1 and UC-120 §2, §2a, §2a1 (validate the record still stands) are word for
word the same; a subfunction under the subfunction rule."

Opened with `./recs-db show` before use: UC-96, UC-120, UC-94, UC-124, IO-99,
BR-103, BR-105, BR-71, BR-74, UI-50, BR-66, BR-92, ADR-134, and the callers
UC-88, UC-119, UC-125, UC-132, UC-134, UC-135. `./recs-db cited-by` UC-96,
UC-120, UC-94.

## The rules applied

`BR-103: Behaviour two or more use cases share is a subfunction each calls`:
- Rule: shared behaviour, "whether steps or an extension with the steps that
  handle it", is a use case of its own whose level is Subfunction, which each
  calls from the step or extension that held it.
- Example 4, "The one where the shared step has an extension", is this case:
  a validating step with an extension that fails.

`BR-105: A use case fails with a subfunction it calls, unless it says otherwise`:
- Rule: where the subfunction fails, the caller fails with it, unless an
  extension of the calling step says what the caller does instead; no caller
  repeats the steps with which the subfunction handles its own extensions.

`IO-99: A use case's text gives its fields and sections by its section headings and the keys of its lines`:
- "A use case whose level is "Subfunction" holds no "Stakeholders and
  interests", "Trigger", "Minimal guarantee" or "Success guarantee" section."

Model: `UC-124: Find an open proposal`: actor, scope, level, main success
scenario, extensions, nothing else.

## The new use case

`?uc-stands Validate that a record still stands` (candidate title).

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Main success scenario
1. The [[UL-74][agent]] validates that the [[UL-99][record]] still [[UL-52][stands]].

** Extensions
1a. The [[UL-99][record]] no longer [[UL-52][stands]]:
    1a1. The [[UL-74][agent]] names the [[UL-99][record]] and the change that took it out of [[UL-52][standing]], as [[UI-50]] gives; the use case fails.
```

Its step and extension are UC-96's and UC-120's §2, §2a, §2a1, renumbered;
its 1a1 cites `UI-50: The reply that tells the record keeper a record no longer stands`
as theirs did. No precondition, no variations, no business rules (see the
question below for why no rule). Edges: CITES UI-50 from 1a1; USES UL-52,
UL-74, UL-99 at the sections whose words hold them, and UL-52, UL-99 for the
record, as UC-124 uses UL-73 for its title.

## The successors

`?uc-96` succeeds `UC-96: Supersede an accepted record`:
- §2 `The [[UL-74][agent]] validates that the [[UL-99][record]] still [[UL-52][stands]].`
  becomes `The [[UL-74][agent]] [[?uc-stands][validates that the record still stands]].`, with the edge `?uc-stands from 2`;
- §2a and §2a1 go, with their edges (UL-52, UL-99 from 2a; UI-50, UL-52, UL-74, UL-99 from 2a1): by BR-105 it fails with the subfunction, and it does nothing different;
- `- 2: [[BR-71]]` stays.

`?uc-120` succeeds `UC-120: Retire an accepted record`:
- §2, §2a, §2a1 as `?uc-96`;
- §3a2's call of UC-96 is written to `?uc-96`, as both are in this proposal;
- `- 2: [[BR-74]]` stays.

`?uc-94` succeeds `UC-94: Validate a proposal against the standing records` (see "Why UC-94"):
- §1 `The [[UL-74][agent]] validates that each [[UL-99][record]] the [[UL-73][proposal]] [[UL-96][supersedes]] or [[UL-97][retires]] still [[UL-52][stands]].`
  becomes `The [[UL-74][agent]] [[?uc-stands][validates that each record the proposal supersedes or retires still stands]].`, with the edge `?uc-stands from 1`;
- §1a1 (naming the record, as UI-50 gives) goes, with its edges: the subfunction's 1a1 says it;
- §1a2 becomes §1a1, its text and edges unchanged: by BR-105 an extension of
  the calling step that says what the caller does instead, here a further
  validation before it fails;
- `- 1a1: [[BR-71]]; [[BR-74]]` becomes `- 1: [[BR-71]]; [[BR-74]]`, at the calling step;
  `- 1a2: [[BR-61]]` becomes `- 1a1: [[BR-61]]`.

The successors were generated from `./recs-db --json show` of the standing
record, text and edges, and diffed against it; nothing else differs. In
each, the words "record", "stands", "proposal", "supersedes", "retires" now
inside the call's double brackets keep their USES edges at that step, as
`UC-96 §3` keeps UL-49 and UL-50 inside its call of UC-133.

## Why UC-94

BR-103 calls for it. `UC-94 §1, §1a, §1a1` hold the same validation and the
same naming as UC-96 §2, §2a, §2a1: §1a1's words are §2a1's, less "the use
case fails". The behaviour they share is a step with the extension that
handles it, which is BR-103's example 4; leaving UC-94 out would leave the
naming in two records, the change BR-103 exists to prevent.

Two readings I drafted, for the record keeper to confirm:
- UC-94 calls the subfunction for each record the proposal supersedes or
  retires; the subfunction speaks of one record. UC-94's old §1a1 also named
  one record ("names the record"), so the first record that no longer stands
  ends the validation, as before.
- UC-94's §1a1 (old §1a2) is "doing something else" in BR-105's sense: it
  validates further before it fails. It stays, and is not a repetition of the
  subfunction's handling.

## The logged question: each caller cites its own rule

Logged in rework.org: "Shared behaviour whose callers cite different rules
(UC-96 §2 cites BR-71, UC-120 §2 BR-74): one subfunction with the rule held by
each caller? Settle with the first such case." This is that case; the draft
does not settle it, and drafts the reading below.

Drafted: the subfunction cites no rule; each caller keeps citing its own at
its calling step: `?uc-96 §2` cites `BR-71: A successor replaces only a standing record`,
`?uc-120 §2` cites `BR-74: A proposal retires only a standing record`,
`?uc-94 §1` cites both (moved from its old §1a1).

Why this reading: the validation is the same for every caller, but why a
record must still stand depends on what the caller does with it. BR-71 holds
for superseding ("Only a standing record is superseded"), BR-74 for retiring
("Only a standing record is retired"); neither holds for the other's caller.
Put in the subfunction, both rules would reach UC-96 through its call, and
BR-74 does not apply where a record is superseded. The rule stays where it
applies.

The alternative: the subfunction cites both BR-71 and BR-74 at its §1 (or
§1a1), and the callers cite neither. That keeps every citation of the
shared behaviour in one record, as BR-103 asks of the behaviour itself, and
a new caller would not need to know which rule to cite; but each caller would
rest, through the call, on a rule that does not apply to it, and a third
caller that needs a record to stand for a reason of its own (UC-94 needs it
for both) would add its rule to the subfunction.

## Logged fault: §5a names the record twice

Logged in rework.org (from TRF-148's notes): where the record UC-96
supersedes no longer stands, `UC-96 §5a` goes back to §2, and §2a1 names that
record again after `UC-132 §2a2: Send a proposal` named it; `UC-120 §5a`
likewise.

`UC-132 §2a2: Send a proposal`:
- §2a2: the agent names the record and the change that took it out of standing, as UI-50 gives; the use case fails

The subfunction does not change this. `?uc-96 §5a` and `?uc-120 §5a` still go
back to 2, which now calls `?uc-stands`, and its §1a1 names the record again:
the second naming moves from the caller's §2a1 into the subfunction's §1a1,
and still happens. Not fixed here.

## Moves

Every edge of a standing record to UC-96, UC-120 or UC-94, from a record not
in this proposal:
- `UC-88: Change the standing records`: calls UC-96 and UC-120 from var 1
- `UC-119: Create a proposal`: calls UC-96 from §3a2
- `UC-125: Agree to a proposal`: calls UC-94 from §4
- `UC-134: Revise a proposal`: calls UC-94 from §4a1
- `UC-135: Review a proposal`: calls UC-94 from §2

UC-120's call of UC-96 at §3a2 is written to `?uc-120`, not moved.

Checked by script against `./recs-db --json cited-by UC-96`, `UC-120` and
`UC-94`: needed 6, held 6, missing 0, extra 0; the one edge among records of
this proposal (UC-120 §3a2 to UC-96) written to the successor.

`./recs-db check form proposal.org`: "The change would be applied; nothing was written."

## Open, for the record keeper

- The logged question above: each caller cites its own rule (drafted), or the subfunction cites both.
- The title `Validate that a record still stands` is a candidate.
- `?uc-94`: confirm the two readings under "Why UC-94".

## Other faults, listed, not fixed

- `UC-132 §2a2: Send a proposal` holds the subfunction's §1a1 word for word
  (naming the record, as UI-50 gives; the use case fails), after the system
  refuses the proposal at §2a1, not after the agent validates. Whether
  BR-103 calls for it to call `?uc-stands`, or for the naming alone to be a
  step of each (BR-103's example 3, one step with no extension of its own),
  is not drafted here.
- `UC-125 §5a: Agree to a proposal` (a record the proposal supersedes or
  retires no longer stands; the system refuses; back to 4) reaches the same
  naming through UC-94; no change follows from this draft.
- The double naming at `UC-96 §5a` and `UC-120 §5a`, above.
