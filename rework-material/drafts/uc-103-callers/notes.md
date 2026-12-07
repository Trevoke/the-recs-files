# Notes: callers of `UC-103: Answer a question the agent raises`

## What is proposed

Nothing yet. No `proposal.org`: every successor the change needs adds a calls edge to `Answer a question the agent raises`, and each such edge closes a chain of edges back through `UC-103 §9a2: Answer a question the agent raises` (it calls `UC-93: Create a proposal` and `UC-96: Supersede an accepted record`), which `BR-67: No chain of edges leads back to the record it starts from` refuses. How §9a2 changes is the record keeper's to decide (`questions.md`, Q1), and every record of the draft depends on it.

`loop-probe.org` is not a draft. It is the dry run that shows the refusal: a successor of `UC-89: Find what a proposal changes` whose §8c1 calls `UC-103`, with the moves of its six callers' edges. `./recs-db check form` on it:

```
The service refused the change:
  no_chain_of_edges_leads_back_to_the_record_it_starts_from
    chain: ?uc-find: Find what a proposal changes, UC-103, UC-96, UC-89, record: ?uc-find: Find what a proposal changes
      /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/uc-103-callers/loop-probe.org:4
      /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/uc-103-callers/loop-probe.org:4
```

No other write rule refused it (the moves, the brackets, the edges all passed).

## What would be drafted under each answer to Q1

Under (a), `UC-103 §9a` ends without calling (the agent says so; the use case succeeds), and:

| Handle | Kind | Title | Supersedes |
|---|---|---|---|
| `?uc-answer` | UC | Answer a question the agent raises | `UC-103` |
| `?uc-find` | UC | Find what a proposal changes | `UC-89` |
| `?uc-create` | UC | Create a proposal | `UC-93` |
| `?uc-draft` | UC | Draft a record in its category's form | `UC-100` |

with moves of edges (from `cited-by`): the calls of `Find what a proposal changes` from `UC-92 §3a1`, `UC-93 §5` (inside `?uc-create`), `UC-94 §2`, `UC-95 §4`, `UC-96 §4`, `UC-97 §3`; of `Create a proposal` from `UC-88 §1`; of `Draft a record in its category's form` from `UC-93 §4` (inside `?uc-create`), `UC-96 §3, §3a1`, `UC-97 §2`. `cited-by UC-103` is empty.

Where each changed section would go:
- `UC-89 §8c1, §8c2` → one step, `8c1`, that calls `Answer a question the agent raises` with the step's phrase as its bracket (rework.org, "A call is cited in brackets too"), back to 8.
- `UC-93 §2a1, §2a2` → `2a1`, calling it; continue at 3.
- `UC-100 §2a1, §2a2` → `2a1`, calling it for the word, then `2a2` (was §2a3) drafts the term's record into the proposal; `§2c1, §2c2` → `2c1`, calling it; back to 2. The business rules lines move with the asking: `BR-83`, `BR-62`, `BR-64`, and `BR-82` at the clash.
- `UC-103 §3b` holds offering candidate words once (see below).

Under (b), nothing is drafted: the three extensions keep their own wording, and the overlap of §3b with `UC-100 §2a` stays.

## Choices and what settled them

- **The shared asking goes into the subfunction the callers share** (rework.org drafting check, 2026-12-04; `cockburn-gives-shared-behaviour-…org`, "Behaviour many goals use is a subfunction use case"). The record keeper agreed the three callers call it.
- **Offering candidate words lives in `Answer a question the agent raises`, and `Draft a record in its category's form` calls it**: by the drafting check, the shared behaviour goes in the callee; and `UC-103` cannot call `UC-100`, since `UC-100` is to call `UC-103` (`BR-67`). It needs `UC-103 §3b` reworked so that a question about which word to use ends at the question (§8), as §3a does, rather than continuing at 3 into a business rule; that rework is my reading and is listed as open in `questions.md`, since it turns on Q1.
- **Calls edges count under `BR-67`** (rework.org, 2026-12-03: "No edges form a loop anywhere in the graph"; the dry run above).
- **A record keeper's choice inside a user goal is not asked of `UC-103` unless it is a situation no record settles** (`UC-103` trigger: "a situation that needs the record keeper's decision"). On that reading the extensions below are findings, not drafted.

## Findings

- Other standing extensions where the record keeper decides, not named in the brief:
  - `UC-93 §3a: Create a proposal`: a standing record already decides it; the agent shows it; the record keeper supersedes it or leaves it.
  - `UC-95 §1a: Retire an accepted record`: the agent asks why the record no longer holds (a missing input, not a decision between outcomes).
  - `UC-95 §3a: Retire an accepted record`: something replaces the record; the agent shows it; the record keeper supersedes it.
  - `UC-102 §4a: Agree to a proposal`: the proposal does not hold; the record keeper revises it or agrees to accept it.
  - `UC-92 §2a: Review a proposal`: the agent shows what it found, and continues; no decision asked.
  Each is a branch of its own user goal, which no record says is a question to frame; whether any calls `UC-103` is listed as open.
- `UC-95 §3a` and `UC-93 §3a2` call `Supersede an accepted record` from a choice the record keeper makes; under (a) a caller of `UC-103` would do the same after the answer, so (a) matches how these already read.
- `UC-103`'s trigger "or the record keeper asks about one" is the case §9a2 serves without a caller; under (a), the record keeper goes on through `UC-88: Change the standing records`.

## How obvious it was

The shape was obvious (one call per asking extension, the candidate words in the callee, edge moves from `cited-by`). What was not: the agreed callers cannot call `UC-103` as it stands. `UC-103` was accepted today calling two user goals, and nothing at its drafting checked that a later caller would close a chain; the brief and the records both assume the calls are free to add. The dry run found it in one try.
