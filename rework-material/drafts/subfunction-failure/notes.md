# Notes: A use case fails with a subfunction it calls, unless it says otherwise

One proposal, `proposal.org`, source record `?br-fail`: one new business rule
(`?br-fail`), three successors (`?uc-130` of UC-130, `?uc-128` of UC-128,
`?uc-126` of UC-126), and 8 moved edges of 4 records. Nothing is retired. No term is new.

The direction, rework.org, "On the subfunction rule draft" (logged
2026-12-10): "Next after the subfunction rule: a proposal for how a
subfunction's failure carries to its caller (callers of UC-101 repeat its
failures; callers of UC-118 and UC-124 say nothing)." UC-101 and UC-118 are
now `UC-132: Send a proposal` and `UC-131: Answer a question the agent raises`.

Opened with `./recs-db show` before use: UC-132, UC-131, UC-124, UC-130,
UC-96, UC-119, UC-120, UC-128, UC-125, UC-126, UC-127, UC-122, UC-123, UC-129,
UC-94, IO-99, BR-66, BR-90, BR-92, BR-102, BR-103, BR-104, ADR-134, ADR-126,
UI-50, UI-46, UL-73, UL-52. `./recs-db cited-by` UC-132, UC-131, UC-124,
UC-130, UC-128, UC-94, UC-129.

Sources: `docs/knowledge-base/cockburn-use-cases.org` ("reference"),
`docs/knowledge-base/cockburn-gives-shared-behaviour-a-use-case-of-its-own-and-leaves-a-shared-screen-to-design.org`
("shared behaviour"),
`docs/knowledge-base/published-use-cases-name-the-scope-in-a-word-write-a-step-as-one-clause-and-keep-rules-out-of-the-steps.org`
("published use cases").

## The rule

`?br-fail A use case fails with a subfunction it calls, unless it says otherwise`
(the record keeper's title, at the agreement of this draft; a business rule
titled by its rule, as
`BR-90: A record's title is short and tells a reader of its category why and when to open it`
gives).

The record keeper agreed the draft with four changes, and nothing else: this
title; the question below answered (a), with a successor of UC-126; ?uc-128
§4a1a confirmed; and the open situations and faults at the end logged by the
foreman, outside this proposal.

> Rule: In a use case's text, a step that calls a subfunction goes on as it
> is written only where the subfunction succeeds; where the subfunction
> fails, the use case that calls it fails with it, unless an extension of
> that step says what the use case does instead. The condition of such an
> extension names the failure, and its steps say only what the use case that
> calls the subfunction does: no use case repeats the steps with which a
> subfunction it calls handles its own extensions, since a record cites
> another record rather than restate it, as ADR-126 §Consequences gives.

Its reason cites `ADR-126 §Consequences: Make each change to the system in one record, and find what it affects through the graph`:
- §Consequences: "A record cites another record rather than restate it."

`BR-103: Behaviour two or more use cases share is a subfunction each calls`
cites §Decision of the same record; this rule cites §Consequences, which says
the restating part outright. A business rule may cite an architectural
decision, as `BR-66: A record has edges only to its own category and the categories its category points to` gives.

The rule's first sentence says where it applies, "In a use case's text", as
`BR-102: A sentence is invalidated only by a record change that applies where it does`
asks of a record: it applies where use cases are drafted, which is
`UC-130 §2: Draft a record in its category's form`, and in no reply or file.

### From the sources, clause by clause

- *A step that calls a subfunction goes on only where it succeeds; where it
  fails, the use case that calls it fails with it.* Cockburn: "The outer, or
  calling, use case simply builds on the success or failure of the step
  naming the sub use case" [d3 p.39] (reference, lines 384–386; quoted again
  in published use cases, line 967). And "Each will ends back in the MSS, at
  a separate success exit, or in failure." [d3 p.2] (reference). The
  knowledge base's reading: "A failed sub use case rolls up into one
  condition in its caller" (reference) and "is not mirrored exit by exit in
  the caller" (published use cases).
- *Unless an extension of that step says what the use case does instead.*
  The knowledge base's own inference, not Cockburn's words: of the earlier
  Create and Agree drafts, "The examples would keep at most the one the
  caller handles differently, ... and let the others read from the sub use
  case." (published use cases, lines 1115–1117).
- *No use case repeats the steps with which a subfunction handles its own
  extensions.* The knowledge base, on Cockburn's Use Cases 13–17 (Dale
  Margel, [WEUC p.46–49]): "The caller does not repeat the callee's failure
  exits as extensions of its own." (published use cases). This is the
  knowledge base's observation of the examples, not a sentence of
  Cockburn's: Use Case 14's 4a1 calls Use Case 17, whose 2a ends "Fail!", and
  14 writes no extension for it.

### What the knowledge base lacks

- No Cockburn sentence or example shows a calling use case handling a sub
  use case's failure in an extension of the calling step by doing something
  different. The brief's "a caller handles a sub use case's failure in an
  extension of the calling step where the caller does something different"
  is held only by the knowledge base's inference above, and by "rolls up into
  one condition in its caller", which is the knowledge base's paraphrase of
  [d3 p.39]. I quote no more than that.
- Nothing says whether an ending written after the call ("continue at 2",
  "back to 8") holds where the sub use case fails. The rule decides it: it
  holds only where it succeeds.
- Nothing on a called use case whose level is User goal (see the question).

## The examples

Made up, with EX- records; Ola, with no pronoun. `EX-50: Renew a loan` keeps
the title BR-103 gives it; `EX-70: Take a payment` and `EX-71: Pay a fine`
are EX numbers no other business rule of these drafts gives a title.

1. The one where the use case says nothing of the failure: Renew a loan's
   step 4 calls Take a payment with no extension; Ola's card is declined;
   Take a payment fails and Renew a loan fails with it at step 4.
2. The one where the use case does something else: Pay a fine's step 3
   calls Take a payment, with "3a. The payment fails: the system asks the
   borrower for another card; back to 3."; Pay a fine asks Ola for another
   card. This is the shape of the store's own `UC-96 §5b` and `UC-119 §6b`.
3. The one where the use case repeats the subfunction's extension: Ola
   drafts "3a. The card is declined: the system says so; the use case
   fails."; it breaks the rule, as its steps repeat those of Take a payment's
   2a; 3a goes.

## Before calling any record contradictory: BR-102

The rule applies in a use case's text. Each use case it is measured against
below applies there too, so a difference would be a contradiction; I found
none that the rule does not settle. `IO-99` applies to the form of a use
case's text, and says nothing of what a step does on a failure; it does not
contradict the rule.

## Callers of `UC-132: Send a proposal`

`UC-132 §2a, §2a2, §2b1: Send a proposal`:
- §2a: a record the proposal supersedes or retires no longer stands
- §2a2: the agent names the record and the change that took it out of standing, as UI-50 gives; the use case fails
- §2b1: the agent tells the record keeper each rule that refused it, as UI-52 gives; the use case fails

Each caller's extension at its calling step names the failure in its
condition, and its handling neither names the record nor tells the rules
again: it goes back to an earlier step, which is the calling use case doing
something different from failing. By the rule, each is (b), kept. No
successor of a caller of UC-132 is drafted for it.

| Caller | Extension | Handling | Verdict |
|---|---|---|---|
| `UC-96: Supersede an accepted record` | §5a no longer stands | back to 2 (validate the record still stands) | kept: different |
| | §5b write rule | back to 3 (redraft) | kept: different |
| `UC-119: Create a proposal` | §6a no longer stands | back to 3 (validate no standing record already decides it) | kept: different |
| | §6b write rule | back to 4 (redraft) | kept: different |
| `UC-120: Retire an accepted record` | §5a no longer stands | back to 2 | kept: different |
| | §5b write rule | back to 4 (find what the proposal changes again) | kept: different |
| `UC-128: Revise a proposal` | §4a no longer stands | §4a1 validates the proposal (UC-94); back to 1 | kept: different |
| | §4b write rule | back to 2 | kept: different |
| | §4c removes a record | not a failure of UC-132 | untouched |

So the record keeper's reading that "callers of UC-101 repeat its failures"
holds of their conditions, not of their handling; by the rule, a condition
that names the failure is what an extension of the calling step is.

## Callers of `UC-124: Find an open proposal` and `UC-131: Answer a question the agent raises`

`UC-124 §1a1: Find an open proposal`:
- §1a1: no proposal is open; the agent says so, as UI-57 gives; the use case fails

`UC-131 §1b1: Answer a question the agent raises`:
- §1b1: the agent came to the situation while answering a question about no situation, and lists it as open; the use case fails

Each call below is followed by an ending that, by the rule, holds only where
the subfunction succeeds; where it fails, the calling use case fails with
it, and the text says nothing more. None changes.

UC-124, each "continue at 2":
- `UC-125 §1b1: Agree to a proposal`
- `UC-126 §1a1: Review a proposal`
- `UC-127 §1a1: Abandon a proposal`
- `UC-128 §1a1: Revise a proposal` (carried unchanged into `?uc-128`)

UC-131:
- `UC-119 §2a1: Create a proposal` (continue at 3), `UC-119 §3a1` (then §3a2)
- `UC-120 §1a1: Retire an accepted record` (continue at 2), `UC-120 §3a1` (then §3a2)
- `UC-122 §2a1: Reify a change to the system` (then §2a2), `UC-122 §6b1` (then §6b2)
- `UC-123 §2a1: Start a project's records from its reification` (then §2a2), `UC-123 §4a1` (then §4a2)
- `UC-125 §4a1: Agree to a proposal` (then §4a2)
- `UC-129 §8c1: Find what a proposal changes` (back to 8)
- `UC-130 §2a1: Draft a record in its category's form` (then §2a2), `UC-130 §2c1` (back to 2) (carried unchanged into `?uc-130`)

Whether UC-131 §1b can arise at any of these calls is left open (below).

## The other subfunctions, beyond the brief's list

The rule holds of every subfunction, so I read the callers of the two the
brief did not name.

`UC-94: Validate a proposal against the standing records` fails at §1a2,
§2a1 and §2b1. Its callers:
- `UC-125 §4, §4a: Agree to a proposal`: §4a asks the record keeper whether
  to revise or accept; different, kept.
- `UC-128 §4a1: Revise a proposal`: "validates the proposal against the
  standing records; back to 1". §4a is reached because a record no longer
  stands, which is UC-94's §1a, so UC-94 fails there nearly every time; by
  the rule, Revise a proposal would then fail at §4a1, where its text says
  it goes back to 1. **Drafted** in `?uc-128`, the only change to it:
  `4a1a. The proposal does not hold against the standing records: back to 1.`
  The condition is UC-125 §4a's and UC-126 §2a's words for UC-94 failing.
  This reads "back to 1" as meant for the failure; confirmed by the record
  keeper.
- `UC-126 §2a: Review a proposal`: "The proposal does not hold against the
  standing records: the agent shows the record keeper what it found;
  continue at 3." Its continuing is different, but its showing may restate
  UC-94's own §1a1, §2a1, §2b1. The record keeper answered the question
  below (a): a restatement. **Drafted** in `?uc-126`.

`UC-129: Find what a proposal changes` and `UC-130: Draft a record in its category's form`
fail only where UC-131, which they call, fails; their callers (UC-94 §2,
UC-96 §3, §3a1, §4, UC-119 §4, §5, UC-120 §4, UC-126 §3a1, UC-128 §2, §3)
say nothing of it, and stay as they are.

## The successors

`?uc-130` succeeds `UC-130: Draft a record in its category's form`. One line changes:
- `- 2: [[BR-103]]` becomes `- 2: [[BR-103]]; [[?br-fail]]`, with the edge `?br-fail from 2`.

`?uc-128` succeeds `UC-128: Revise a proposal`. Changes:
- the line `4a1a. The [[UL-73][proposal]] does not hold against the [[UL-52][standing records]]: back to 1.` is added under §4a1, with the edges `UL-52 from 4a1a`, `UL-73 from 4a1a`;
- its call at §2 names `?uc-130`, written to the successor, as both are in this proposal.

`?uc-126` succeeds `UC-126: Review a proposal`. Changes:
- §2a, `The [[UL-73][proposal]] does not hold against the [[UL-52][standing records]]: the [[UL-74][agent]] shows the [[UL-6][record keeper]] what it found; continue at 3.`, becomes `2a. The [[UL-73][proposal]] does not hold against the [[UL-52][standing records]]: continue at 3.`, the restatement removed;
- the edges only those words had go: `UL-6 from 2a`, `UL-74 from 2a`;
- its call at §4a names `?uc-128`, written to the successor, as both are in this proposal.

The successors were generated from `./recs-db --json show` of the standing
record, text and edges, so nothing else differs.

## Moves

Every edge of a standing record to UC-130, UC-128 or UC-126, from a record
not in this proposal:
- `UC-96: Supersede an accepted record`: calls UC-130 from §3, §3a1
- `UC-119: Create a proposal`: calls UC-130 from §4
- `UC-125: Agree to a proposal`: calls UC-128 from §3a, §4a2, §5b2, §5c3
- `UC-88: Change the standing records`: calls UC-126 from §2

UC-128's call of UC-130 at §2 is written to `?uc-128`, and UC-126's call of
UC-128 at §4a to `?uc-126`, not moved.

Checked by script against `./recs-db --json cited-by UC-130`, `UC-128` and `UC-126`:
needed 8, held 8, missing 0, extra 0.

`./recs-db check form proposal.org`: "The change would be applied; nothing was written."

## IO-99

`IO-99: A use case's text gives its fields and sections by its section headings and the keys of its lines`
gives the form: grammar, fields, sections. The rule is about what a step
does when a subfunction fails, not about form, and the grammar already reads
`4a1a` as an extension of step `4a1`. Nothing needs adding to IO-99; not
drafted.

## Question (answered: (a))

The vision: "Every record keeper holds the whole truth of their system in
records that never contradict one another, each one short enough to read,
and the system they get back says what the records say."

We are in `UC-126 §2, §2a: Review a proposal`.
- §2: the agent validates the proposal against the standing records (calls UC-94)
- §2a: the proposal does not hold against the standing records: the agent shows the record keeper what it found; continue at 3

The situation: Review a proposal shows what UC-94 found when UC-94 fails. A
question because UC-94 already tells the record keeper what it found at
§1a1 (UI-50), §2a1 and §2b1 (UI-46), but its §1a2 ("validates that no
standing record already decides what the proposal records; the use case
fails") does not say it shows what it found.

The words: `UL-73: Proposal` (Proposal context), `UL-52: Standing record` (Record management)

The rule: `?br-fail` (candidate): an extension of the calling step says only
what the calling use case does, and repeats none of the steps with which the
subfunction handles its own extensions. I take §2a's "continue at 3" as
Review doing something different. I am unsure whether "shows the record
keeper what it found" repeats UC-94 §1a1, §2a1, §2b1, or shows what §1a2
found, which UC-94 does not show.

The one where Ola reviews a proposal whose record no longer stands
Rule: An extension of the calling step repeats none of the subfunction's own handling (candidate).
Given Ola's open proposal supersedes `EX-2: Serve the catalogue over HTTP`, which Mara's proposal has since superseded with `EX-3: Serve the catalogue over HTTP and gRPC`
  And UC-94 has named `EX-2: Serve the catalogue over HTTP` to Ola, as UI-50 gives, and found at §1a2 that `EX-3: Serve the catalogue over HTTP and gRPC` already decides what Ola's proposal records
  And the options are:
      (a) §2a restates UC-94's own extensions; it becomes "2a. The proposal does not hold against the standing records: continue at 3."
      (b) §2a shows what UC-94 §1a2 found, which UC-94 does not show; it stays
When Review a proposal goes on at 3
Then (a) Ola has been told only that `EX-2: Serve the catalogue over HTTP` no longer stands
   | (b) the agent also shows Ola that `EX-3: Serve the catalogue over HTTP and gRPC` already decides it

Question: at the Then, (a) or (b)?

Answer (record keeper): (a). Drafted in `?uc-126`.

Logged by the foreman, not in this proposal: does the rule hold where the called use case's level is User goal (`UC-119 §3a2: Create a proposal` calls UC-96 and ends "the use case succeeds"; `UC-120 §3a2`, `UC-125 §3a, §3b`, `UC-126 §4a, §4b`)? The rule, like BR-103, names only a subfunction.
Logged by the foreman, not in this proposal: can `UC-131 §1b` (a situation met while answering a question about no situation) arise at any of the calls listed above? By the rule each would fail with it.
Confirmed by the record keeper: `?uc-128 §4a1a` reads UC-128's "back to 1" as meant for UC-94's failure.

## Other faults, listed, not fixed (logged by the foreman, not in this proposal)

- `UC-96 §5a` goes back to 2; where the record that no longer stands is the
  one UC-96 supersedes, `UC-96 §2a1` names it again, as UI-50 gives, after
  `UC-132 §2a2` named it: the record keeper is told twice. The same holds of
  `UC-120 §5a` → §2a1.
- `BR-92: A proposal moves each edge of a standing record to a record it supersedes`
  gives Ola a pronoun in its examples ("Ola agrees to her proposal").
