# Notes: two small fixes, `UC-110: Start a project's records from its realization` and `BR-72: No citation joins a missing record or section`

## What is proposed

`proposal.org`, source record `?uc-start`:

| Handle | Kind | Title | Supersedes |
|---|---|---|---|
| `?uc-start` | UC | Start a project's records from its realization | `UC-110` |
| `?br-citation` | BR | No citation joins a missing record or section | `BR-72` |

Moves of edges, from `cited-by` of each record superseded:
- `cited-by UC-110` is empty: nothing to move.
- `cited-by BR-72` gives `UC-101: Send a proposal`, at 2b1: moved to `?br-citation` (`* Move UC-101 Send a proposal`).

No skill, eval, service or recs-db line cites `UC-110` or `BR-72` (`grep` over `skills/`, `service/lib`, `recs_db/`, `evals/`, `docs/`, `AGENTS.md`).

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/small-fixes-uc110-br72/proposal.org`:

```
The change would be applied; nothing was written.
```

## Fix 1: `UC-110 §2a: Start a project's records from its realization`

- §2a: the project's AGENTS.md already names its realization modalities; §2a1: the agent shows them to the record keeper to confirm; continue at 4.

`UC-110 §2a1` reads:
```
    2a1. The [[UL-74][agent]] shows them to the [[UL-6][record keeper]] to confirm; continue at 4.
```
`?uc-start` §2a1, §2a2, §2a2a read:
```
    2a1. The [[UL-74][agent]] [[UC-104][asks the record keeper]] to confirm them.
    2a2. The [[UL-6][record keeper]] confirms them; continue at 4.
    2a2a. The [[UL-6][record keeper]] does not confirm them: continue at 3.
```
Edges: `CALLS UC-104 from 2a1`; `UL-6`, `UL-74` from 2a1 kept (the record keeper cited through the call's bracket, rework.org 2026-12-06); `UL-6 from 2a2`, `UL-6 from 2a2a` added. Every other section, field and edge is copied from `show UC-110`, citations shortened to the identifier as `uw-8-conversion/proposal.org` writes them.

### Choices and what settled them

- **§2a1 calls `UC-104: Answer a question the agent raises`** (rework.org "Framing a question", first bullet: every extension where a use case stops for the record keeper's decision calls it; the refine loop belongs to the caller). Wording follows `UC-111 §2a1: Realize a change to the system` ("asks the record keeper to choose one").
- **The answer is a step of the caller, with an alternative**: the form of `UC-109 §4a: Agree to a proposal` (4a1 asks, 4a2 one answer and its continuation, 4a2a the other) and `UC-106 §3a2a: Create a proposal` (the colon form for the alternative).
- **Not confirmed goes back to step 3**, where the record keeper chooses the realization modalities; step 7 then names the chosen ones in the AGENTS.md, which the success guarantee requires. Settled by the use case: step 3 is the only step that settles the modalities.

### The rest of `UC-110: Start a project's records from its realization`, checked for other stops

- Step 3 (the record keeper chooses the modalities), step 4 (the record keeper agrees to the vision), step 5 (the agent and the record keeper name the core domain and use cases) and step 8 (the record keeper agrees): planned main-success steps, left as they are, following TRF-119, which left `Agree to a proposal §3` and similar steps alone. `UC-111 §2a1` calls `UC-104` for a choice of modality, but there the choice is an extension the agent stops on; in `UC-110` it is the main success scenario's own step 3, so it is the same case as TRF-119's planned steps, not a difference.
- §8a (the record keeper rewords a line; the agent redrafts; back to 7): the record keeper acts; the agent asks nothing. Left.
- Finding, not changed: step 4 has no extension for a record keeper who does not agree to the vision. It is no stop that fails to call `UC-104`; it is a missing extension, outside this fix.

## Fix 2: `BR-72 §1, §2: No citation joins a missing record or section`

- §1: a UI record cites step 5 of the user workflow "Rename a term"; the system proposes it.
- §2: a UI record cites its step 7; the system refuses.

The edge that breaks `BR-66: A record has edges only to its own category and the categories its category points to`: from a user interface record to a user workflow. A user interface points to style guides, I/O formats, data descriptions, architectural decisions and terms (`BR-66` Rule; AGENTS.md "## Edges between records", the UI row: SG, IO, DD, ADR, UL); neither a use case nor a user workflow is among them (`BR-66 §2` is that very case: "a user interface points to no use case"). "Rename a term" is besides a retired user workflow.

`BR-72 §1, §2` read:
```
1. The one where the cited step exists
Given the user workflow "Rename a term" has steps 1 to 6
When Ola [[UL-56][proposes]] a UI record that cites its step 5
Then the system proposes it

2. The one where the cited step does not exist
Given the user workflow "Rename a term" has steps 1 to 6
When Ola proposes a UI record that cites its step 7
Then the system refuses the [[UL-73][proposal]], naming step 7, as [[UI-34][UI-34: The reply that tells the record keeper why a write rule refused a change]] gives
```
`?br-citation` §1, §2 read:
```
1. The one where the cited section exists
Given the architectural decision "Serve the catalogue over HTTP" has the sections Context, Decision and Consequences
When Ola [[UL-56][proposes]] a UI record that cites its section Decision
Then the system proposes it

2. The one where the cited section does not exist
Given the architectural decision "Serve the catalogue over HTTP" has the sections Context, Decision and Consequences
When Ola proposes a UI record that cites its section Alternatives
Then the system refuses the [[UL-73][proposal]], naming Alternatives, as [[UI-34]] gives
```

### Choices and what settled them

- **A UI record citing a section of an architectural decision**: the UI row of `BR-66` allows it, and an architectural decision's sections (Context, Decision, Consequences, as `show ADR-90` gives) are cited by section, as `UC-110 §7` cites `ADR-90 §Decision`. The citing record stays a UI record, so only the cited record changes.
- **"Serve the catalogue over HTTP"** is the invented architectural decision of `BR-66 §3`, reused so the business rules' invented world stays one.
- **"Alternatives"** as the missing section: no architectural decision of this project's form has it. (Nygard's own Status was avoided, being a section in his form.)
- **The titles of §1, §2 say "section" where they said "step"**: the cited thing is now a section; "section" is `UL-63: Section`, already cited in the Rule. No new term.
- §3, §4, the Rule and every edge are as `show BR-72` gives them.

## Other findings

- The AGENTS.md this session was handed inline is older than the one on disk (it has "Relationships between records", features and user workflows); the on-disk file has "## Edges between records" with the table above. The draft follows the on-disk file and the store.
