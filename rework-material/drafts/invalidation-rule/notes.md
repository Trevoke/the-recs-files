# Notes: A sentence is invalidated only by a record change that applies where it does

One proposal, `proposal.org`, source record `?br-applies`: one new business
rule, one use case successor (`?uc-105`), and 6 moved edges of 6 records.
Nothing is retired. No term is new.

The ruling, rework.org, "Next (record keeper, 2026-12-10)": "a proposal with a
business rule for when a sentence invalidates another, cited from UC-105 §3,
§5 (two sentences invalidate one another only where both apply to the same
situation; candidate), from the SG-2 analysis."

`UC-105 §3, §5: Find what a proposal changes`:
- §3: the agent vets that list, keeping each record that bears on the proposal
- §5: the agent finds each sentence in the records examined that the proposal invalidates

Neither says what makes a record bear on a proposal, or a sentence
invalidated.

Opened with `./recs-db show` before use: UC-105, UC-94, UL-68, BR-66, BR-80,
BR-89, BR-90, BR-91, BR-92, BR-93, ADR-134, SG-9, SG-10, IO-93, IO-94, IO-96,
IO-98, ADR-131, UC-118, UC-119, UC-122, UC-125, UC-126; `./recs-db cited-by`
UC-105, UL-68, IO-98, ADR-131, IO-93, UI-47; `./recs-db cites` UI-47, IO-93.
Drafted against the store with TRF-145 accepted.

## The term

`./recs-db search invalidat` prints nothing (search matches whole words);
`search invalidated` finds it. `UL-68: Invalidated sentence` (Proposal context)
stands, superseding UL-35 and UL-21 (Falsified sentence):
"A sentence that a [[UL-103][record change]] makes untrue." The rule keeps its
shape: a sentence is invalidated by a record change, as
`BR-91: Withdrawn records, abandoned records and plans hold no invalidated sentence`
says it. The definition says nothing of where the two sentences apply.

## The rule

`?br-applies A sentence is invalidated only by a record change that applies where it does`
(candidate title; a business rule titled by its rule, as
`BR-90: A record's title is short and tells a reader of its category why and when to open it`
example 3 gives). Form as `IO-94: A business rule's text opens with its rule and numbers its examples`
gives; made-up records with the EX- prefix in backticks, as
`BR-80: An updated edge goes to the successor and sections that carry what its record rests on`
writes them.

### How the foreman's candidate was refined

The candidate: "A sentence invalidates another only where both apply to the
same situation: reached from the same use case, or saying the same 'where it
applies'".

"Reached from the same use case" does not hold, even on the incident it comes
from. `IO-98: An edge is written in a record's text …` is reached from a use
case step: `UC-126 §3: Review a proposal` cites
`IO-93: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`,
which cites IO-98; and `UI-47: The reply that shows a proposal`, cited from
`UC-125 §2: Agree to a proposal` and UC-126 §3, cites both IO-93 and
`SG-9: A citation gives a record's record name, …`. One step, and one record,
reach both SG-9 and IO-98, which apply to different places (a reply to the
record keeper; a record's text in a file). So:

- What decides is where each sentence applies, as its record says it, in its
  first sentence (ruling (13); SG-9 opens "Wherever the agent cites a record to
  the record keeper") or its title (IO-98 "in a record's text"; ADR-131 "in code
  or a test").
- The path up to the use case step or extension is the fallback, for a record
  that says neither (example 4); a step or record that reaches both is not
  enough (example 3).
- A shared term is never enough (example 1, the incident: SG-9, IO-98 and
  ADR-131 share only `UL-106: Citation` (Record management)).
- "Bears on" (§3) is drawn from the same test: a record bears on a proposal
  only where one of its sentences applies where one of the proposal's does.
  §4 still follows edges past a kept record that needs no change.

The rule says what, not how. How an agent tells "where it applies" from the
store today, by hand:
- `./recs-db show ID`: the first sentence and the title;
- `./recs-db cited-by ID`, repeated on each record it lists, up to a use case
  step or extension (no command walks the path; remedy 2 of the analysis).

### Examples

1. three records speak of a citation in three places (the SG-2 incident,
   made up): none kept, none invalidated.
2. two records apply in a reply and one says otherwise: invalidated.
3. one step reaches records for two places (the boundary found above): not
   invalidated.
4. a record that does not say where it applies is cited by one screen: it
   applies where the screen does; not kept.

## UC-105's successor

Only its Business rules section changes; the cites edges are from 3 and 5,
as the standing use cases (UC-118, UC-125) cite their business rules, and
nothing is added inline (none of the standing use cases cites a business rule
in a step's text).

```
- 3: [[?br-applies]]
- 5: [[BR-91]]; [[?br-applies]]
- 7, 8: [[BR-80]]
```

Diff of the successor's text against UC-105's stored text: those two lines
only.

## Moves of edges

Each standing record's edge to UC-105, as
`BR-92: A proposal moves each edge of a standing record to a record it supersedes`
requires, moved as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
gives (all calls edges):

| Record | Edge | To |
|---|---|---|
| UC-94 Validate a proposal against the standing records | CALLS UC-105 from 2 | ?uc-105 |
| UC-96 Supersede an accepted record | CALLS UC-105 from 4 | ?uc-105 |
| UC-119 Create a proposal | CALLS UC-105 from 5 | ?uc-105 |
| UC-120 Retire an accepted record | CALLS UC-105 from 4 | ?uc-105 |
| UC-126 Review a proposal | CALLS UC-105 from 3a1 | ?uc-105 |
| UC-128 Revise a proposal | CALLS UC-105 from 3 | ?uc-105 |

Checked by script against `./recs-db --json cited-by UC-105`:
needed 6, held 6, missing 0, extra 0.

`./recs-db check form proposal.org`: "The change would be applied; nothing was
written."

## Questions for the record keeper

1. Other steps that find invalidated sentences, or records that bear, or a
   standing record that already decides what a proposal records. Does each cite
   the rule too (not added)?
   - `UC-94 §1a2: Validate a proposal against the standing records`: validates that no standing record already decides what the proposal records
   - `UC-94 §2a1`: names each sentence the proposal invalidates in a record (found by calling UC-105, so it may rest on UC-105's citation)
   - `UC-119 §3, §3a: Create a proposal`: validates that no standing record already decides it
   - `UC-122 §2: Reify a change to the system`: reads the records that bear on it
   - `UC-125 §2: Agree to a proposal` and `UC-126 §3: Review a proposal`: show each sentence the proposal invalidates (found through UC-94 and UC-105)
2. A record that applies to a narrower place than a standing one: does it
   invalidate the broader record's sentence there? rework.org has SG-2's
   successor say where it applies "before a record varies it", which reads as
   if a variation does not. Example: `EX-44: Date` applies on two screens and
   Ola proposes a date written otherwise on one of them. The draft leaves this
   out (example 4 keeps to a place the record does not reach).
3. A term says nothing of where it applies; by the rule's fallback it applies
   wherever a record with an edge to it applies, so a change to its definition
   reaches every sentence that uses it (as BR-80 example 5, the rename). Is
   that the intended reading?
4. "Bears on" in the rule covers the list of §2 only; the records §1 gives by
   their edges are examined at §4 whatever the rule says. Is that the intended
   reach of §3?

## Other faults found (listed, not fixed)

- `rework-material/analysis/sg-2-context-missed.md`, §2: "IO-98's path goes
  only to BRs" and "The three sets of records reached do not overlap" are not
  so: UC-126 §3 → IO-93 → IO-98, and UI-47 → IO-93 → IO-98 beside UI-47 → SG-9.
  Remedy 2's "compare two records' paths" would call SG-9 and IO-98 one
  context; the rule rests on where a record says it applies for this reason.
- `ADR-131: A comment in code or a test is a citation and nothing else` is
  cited by nothing (no path to a use case), and `cited-by ADR-131` prints
  nothing (the empty-listing ruling, owed).
- `search invalidat` prints nothing for a word stem, with no word that it found
  nothing (empty listings).
