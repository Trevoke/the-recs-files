# Notes: callers of `UC-103: Answer a question the agent raises`

## What is proposed

`proposal.org`, titled "Answer a question the agent raises calls nothing, and each stop for the record keeper's decision calls it", source record `?uc-answer`:

| Handle | Kind | Title | Supersedes |
|---|---|---|---|
| `?uc-answer` | UC | Answer a question the agent raises | `UC-103` |
| `?uc-find` | UC | Find what a proposal changes | `UC-89` |
| `?uc-create` | UC | Create a proposal | `UC-93` |
| `?uc-retire` | UC | Retire an accepted record | `UC-95` |
| `?uc-draft` | UC | Draft a record in its category's form | `UC-100` |
| `?uc-agree` | UC | Agree to a proposal | `UC-102` |

Moves of edges, from `cited-by` of each record superseded (a caller inside the proposal calls the handle directly):
- `UC-88: Change the standing records`: its calls of `Create a proposal` at 1, `Retire an accepted record` at var 1, `Agree to a proposal` at 2b1.
- `UC-92: Review a proposal`: `Find what a proposal changes` at 3a1, `Agree to a proposal` at 4.
- `UC-94: Validate a proposal against the standing records`: `Find what a proposal changes` at 2.
- `UC-96: Supersede an accepted record`: `Find what a proposal changes` at 4, `Draft a record in its category's form` at 3 and 3a1.
- `UC-97: Revise a proposal`: `Find what a proposal changes` at 3, `Draft a record in its category's form` at 2.
- `cited-by UC-103` was empty.

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/uc-103-callers/proposal.org`:

```
The change would be applied; nothing was written.
```

`loop-probe.org`, the dry run that showed the chain, is deleted.

## Where each changed section went

- `UC-103 §3b1, §3b2` → `?uc-answer` §3b1: offering candidate words is held here once; it brings each layer down to the terms with the candidate words, as `UI-38: The reply that brings the record keeper a question` gives, and continues at 8 (the question), as §3a does. The record keeper's agreement is the answer at 9. §3b's condition adds the clash: "or the word is spelled like another term of its bounded context". Its business rules: `BR-82: No two terms of one bounded context are spelled alike` at 3b; `BR-83: Words their bounded context already has are not offered as candidates`, `BR-62: A concept goes by one term` and `BR-64: New terms wait for the record keeper's agreement` at 3b1.
- `UC-103 §9a1, §9a2` → `?uc-answer` §9a1: the agent says so; the use case succeeds. No calls.
- `UC-89 §8c1, §8c2` → `?uc-find` §8c1: the agent asks the record keeper (the call) which successor and sections carry it, or whether none does, with the record's citation; back to 8.
- `UC-93 §2a1, §2a2` → `?uc-create` §2a1: the agent asks which category it goes in, with what each test found; continue at 3.
- `UC-93 §3a1` → `?uc-create` §3a1: the agent asks whether to supersede that record; §3a2 and §3a2a stay.
- `UC-95 §1a1` → `?uc-retire` §1a1: the same sentence, its "asks the record keeper" now the call.
- `UC-95 §3a1` → `?uc-retire` §3a1: the agent asks whether to supersede the record, with what replaces it; §3a2 stays.
- `UC-100 §2a1, §2a2, §2a3` → `?uc-draft` §2a1 (asks which word names the term) and §2a2 (was §2a3: drafts its ubiquitous language record into the proposal); continue at 2. Its business rules lines for §2a1, §2a2 go to `?uc-answer` §3b1.
- `UC-100 §2c1, §2c2` → `?uc-draft` §2c1: asks which word names the record's term in place of that spelling; back to 2. `BR-82` moves from 2c1 to 2c, the condition it states; `BR-83`, `BR-62`, `BR-64` go to `?uc-answer` §3b1.
- `UC-102 §4a1, §4a2` → `?uc-agree` §4a1 (the agent asks whether to revise the proposal or accept it as it stands, with what it found), §4a2 (was §4a1: the record keeper revises; back to 2), §4a2a (was §4a2: agrees to accept; continue at 5), in the alternative form `UC-93 §3a2a` uses.
- Every other section is copied as `show` gives it, citations shortened to the identifier as `uw-4-conversion/proposal.org` writes them; edges are taken from `show`, with the changed sections' edges redrawn by hand.

No skill, test or code line cites a section this proposal removes or renumbers (`grep` over `skills/`, `service/lib`, `recs_db/`, `evals/`).

## Choices and what settled them

- **`Answer a question the agent raises` calls nothing; each stop for the record keeper's decision calls it; the refine loop stays with the caller** (rework.org "Framing a question", first bullet, 2026-12-08). So each calling extension says what is decided, then continues or goes back within its own use case.
- **Offering candidate words lives in `Answer a question the agent raises`** (rework.org drafting check, 2026-12-04: shared behaviour goes in the subfunction the callers share; it cannot call `Draft a record in its category's form` back, by `BR-67`).
- **§3b ends at the question** (my reading, kept as the coordinator directed; the ruling does not say otherwise): a question about which word to use is at the bounded context layer, as §3a's is, so it goes from there to the question and no further (rework.org "Framing a question": "down to the layer the question is about and no further").
- **The clash is in §3b's condition** (my reading): `Draft a record in its category's form` §2c is to call it, and "the records have no word for the situation" does not plainly cover a word that is taken.
- **A call is cited in brackets with the step's phrase as its words** (rework.org, "A call is cited in brackets too"); "the record keeper" inside "asks the record keeper" cites `UL-6: Record keeper` through the call's bracket (rework.org, 2026-12-06, a term inside a call's words).
- **`UC-95 §1a` calls it**: it asks the record keeper why the record no longer holds, a stop the ruling's "every such stop is a question the agent raises" covers, though it asks for a reason rather than between outcomes.
- **The success guarantee of `Answer a question the agent raises` is unchanged**: the answer going back to the use case that asked is Cockburn's ordinary return of a sub use case (`docs/knowledge-base/cockburn-use-cases.org`: "The outer, or calling, use case simply builds on the success or failure of the step naming the sub use case").

## Left as they are

- `UC-92 §2a: Review a proposal`: the agent shows what it found and continues at 3; it asks for no decision.
- `UC-100 §2b: Draft a record in its category's form`: the agent shows each record that does not compile; back to 2. A report, no decision.
- `UC-102 §3` and `§5b, §5c: Agree to a proposal`: listed in `questions.md` as open, not framed.

## How obvious it was

With the ruling, obvious: each asking extension becomes one call followed by its own continuation, and the moves come straight from `cited-by`. The judgement calls were the wording of each "asks … whether/which" step, putting the clash into §3b's condition, and the `UC-102 §4a` renumbering. The draft passed `check form` on its first run.
