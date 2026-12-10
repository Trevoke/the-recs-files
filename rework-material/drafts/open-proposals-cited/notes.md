# Notes: Finding the open proposal the record keeper means is a use case of its own

One proposal, `proposal.org`, source record `?uc-find`: one new use case,
four use case successors (`?uc-121`, `?uc-92`, `?uc-91`, `?uc-97`), and 2
moved edges of 1 record. Nothing is retired. No term is new.

The rulings, rework.org:
- "Form questions, rulings 2026-12-09", UI (6): "UI-36 keeps its reason to
  exist: an extension of UC-109 and of UC-92 cites it, since a deferred
  proposal has to be found again." UI-36 is now
  `UI-57: The reply that lists the open proposals, each by its source record`
  (TRF-144); UC-109 is now `UC-121: Agree to a proposal`.
- "Finding the open proposal the record keeper means is a subfunction"
  (2026-12-10): "it lists the open proposals as UI-57 gives, the record keeper
  names one, and where none is open the use case fails; UC-121, UC-92 and each
  other use case that starts from the record keeper naming a proposal call it."
- Use cases (26): "A subfunction follows Cockburn: no stakeholders and no
  trigger".

This redraft replaces 448aa1a, in which UC-121 and UC-92 each held the
listing in an extension of their own. The questions that draft left open,
where the listing goes back to and what happens when no proposal is open, are
settled by the subfunction.

Opened with `./recs-db show` before use: every standing use case (UC-88,
UC-91, UC-92, UC-94, UC-96, UC-97, UC-101, UC-105, UC-108, UC-118, UC-119,
UC-120, UC-121, UC-122, UC-123), UI-57, IO-96, IO-98, BR-66, BR-80, BR-89,
BR-92, ADR-134; `./recs-db cited-by` UC-121, UC-92, UC-91, UC-97. Drafted
against the store with TRF-144 accepted; no proposal is open. `./recs-db
check form proposal.org`: "The change would be applied; nothing was written."

## The new use case

`?uc-find Find an open proposal` (candidate title). The goal as a short
active verb phrase, verb and object, as `use-case-sources-name-a-use-case-by-the-primary-actors-goal-as-a-short-active-verb-phrase.org`
gives, and as Cockburn's "Find a Whatever" names it.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Minimal guarantee
The standing records and the open proposals are as they were.

** Success guarantee
The agent knows which open proposal the record keeper means.

** Main success scenario
1. The [[UL-74][agent]] lists the open [[UL-73][proposals]], as [[UI-57]] gives.
2. The [[UL-6][record keeper]] names the one they mean.

** Extensions
1a. No [[UL-73][proposal]] is open:
    1a1. The [[UL-74][agent]] says so, as [[UI-57]] gives; the use case fails.
```

- Fields, by `IO-96: A use case's text gives its fields and sections by its section headings and the keys of its lines`:
  actor, scope and level, which have no default; no precondition, no
  trigger and no stakeholders (ruling 26).
- Guarantees: `UC-118: Answer a question the agent raises` gives both;
  `UC-105: Find what a proposal changes` and
  `UC-108: Draft a record in its category's form` give neither. The draft
  follows UC-118, as the use case has a failure for the minimal guarantee to
  speak to (question 1).
- Edges: CITES UI-57 from 1 and from 1a1; USES UL-73 (and from 1 and 1a),
  UL-74 from 1 and 1a1, UL-6 from 2.
- `BR-66: A record has edges only to its own category and the categories its category points to`
  lets a use case cite a UI record and call a use case.

## The use cases checked

Each standing use case, by its level, its precondition and its step 1:

| Use case | Step 1 | Takes the extension? |
|---|---|---|
| `UC-121: Agree to a proposal` | "The record keeper asks the agent for a proposal to agree to." Precondition: "The proposal is open." | Yes, as ruled (1b, as 1a is taken) |
| `UC-92: Review a proposal` | "The record keeper asks the agent for a proposal." Precondition: "The proposal is open." | Yes, as ruled |
| `UC-91: Abandon a proposal` | "The record keeper tells the agent which proposal to abandon." Precondition: "The proposal is open." | Yes: it starts from the record keeper naming an open proposal |
| `UC-97: Revise a proposal` | "The record keeper tells the agent what to change in the proposal." Precondition: "The proposal is open." | Yes: it starts from the record keeper naming an open proposal, with the change |
| `UC-94: Validate a proposal against the standing records` | "The agent validates that each record the proposal supersedes or retires still stands." | No: a subfunction its callers give the proposal; the record keeper names nothing |
| `UC-101: Send a proposal` | "The agent sends the proposal, … or the revision of an open proposal" | No: a subfunction; its callers hold the proposal |
| `UC-105: Find what a proposal changes` | "… the system gives the agent each record that has an edge to a record the proposal supersedes or retires …" | No: a subfunction; its callers hold the proposal |
| `UC-96: Supersede an accepted record` | "The record keeper tells the agent which standing record to supersede …" | No: it makes a proposal, and names a standing record, not a proposal |
| `UC-119: Create a proposal` | "The record keeper tells the agent what is to be recorded." | No: it makes a proposal |
| `UC-120: Retire an accepted record` | "The record keeper tells the agent which standing record no longer holds, and why." | No: it makes a proposal, and names a standing record |
| `UC-88: Change the standing records` | "The record keeper creates a proposal." | No: a summary whose step 1 makes the proposal; it calls UC-92 and UC-121, which take the extension |
| `UC-108: Draft a record in its category's form` | "The system gives the agent the template and the examples …" | No: no proposal is named |
| `UC-118: Answer a question the agent raises` | "The agent finds what in the vision the situation bears on." | No: no proposal is named |
| `UC-122: Reify a change to the system` | "The record keeper tells the agent what the system should do." | No: its 1b names an accepted proposal, never an open one (question 3) |
| `UC-123: Start a project's records from its reification` | "The record keeper asks the agent to start the project's records." | No: no proposal is named |

## The callers: changed text, old and new

Each takes one extension at step 1, the same in each but for its key:
```
1a. The [[UL-6][record keeper]] does not name the [[UL-73][proposal]]:
    1a1. The [[UL-6][record keeper]] [[?uc-find][finds an open proposal]]; continue at 2.
```
In `?uc-121` it is 1b and 1b1, as UC-121's 1a is "A review has just shown
the proposal: continue at 3." Edges added in each: CALLS `?uc-find` from 1a1
(1b1); USES UL-6 and UL-73 from 1a (1b), UL-6 from 1a1 (1b1). The calling
step's actor is the record keeper, the subfunction's primary actor, as
`UC-88 §1: Change the standing records` writes "The record keeper [[UC-119][creates a proposal]]."

Beyond the extension, each call among the four goes to the successor drafted
in this proposal, as each record called no longer stands once it is accepted
(`BR-70: A proposal's records rest only on standing records and on one another`;
`BR-80: An updated edge goes to the successor and sections that carry what its record rests on`):
- `?uc-121`: 3a, 4a2, 5b2, 5c3 call `?uc-97`; 3b calls `?uc-91`.
- `?uc-92`: 4 calls `?uc-121`; 4a calls `?uc-97`; 4b calls `?uc-91`.
- `?uc-91`, `?uc-97`: no call among the four.

A diff of each record's stored text against the draft shows only the two new
lines and those calls; a diff of the edges shows only the added edges and the
calls moved to the successors.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`,
each as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
gives:
- `UC-88: Change the standing records` calls UC-92 from step 2 and UC-121
  from step 2b1: `CALLS: UC-92 from 2 to ?uc-92; UC-121 from 2b1 to ?uc-121`.
- UC-91 and UC-97 are called only by UC-92 and UC-121, and UC-121 by UC-92,
  each a record this proposal supersedes; BR-92 leaves those edges out, and
  the successors hold them, as above.

A script compared the `* Move` blocks with `./recs-db --json cited-by` for
UC-121, UC-92, UC-91 and UC-97: 2 needed, 2 held, none missing, none extra.

## Open questions for the record keeper

1. The subfunction's guarantees: the draft gives both, as UC-118 does; UC-105
   and UC-108 give none. Keep both, or none?
2. When `?uc-find` fails (no proposal open), each caller's extension says
   only "continue at 2". Does each caller say "the use case fails" there, or
   does the subfunction's failure carry to the caller, as the callers of
   UC-118 leave it?
3. `UC-122 §1b: Reify a change to the system`, where the record keeper
   names an accepted proposal the reification does not yet follow, starts
   from a proposal too, but an accepted one. Does it need a like
   subfunction for accepted proposals? Not drafted.
4. The title: "Find an open proposal" (candidate).

## Other faults found, not fixed

- UC-121 holds a CITES edge to `BR-76: One status change per record per record change`
  with no section key, beside the one from 5b1; its text cites BR-76 only
  under 5b1. The successor carries it as it stands.
