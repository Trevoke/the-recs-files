# Notes: `UC-112: Start a project's records from its realization` fails where the record keeper does not agree to the vision and cannot change it

## What is proposed

`proposal.org`, source record `?uc-start`, kind UC, supersedes `UC-112: Start a project's records from its realization`.

`UC-112 §4: Start a project's records from its realization` reads:
```
4. The [[UL-74][agent]] drafts the project's vision, and the [[UL-6][record keeper]] agrees to it.
```
It has no extension. `?uc-start` adds §4a, §4a1, §4a2, §4a2a:
```
4a. The [[UL-6][record keeper]] does not agree to the vision:
    4a1. The [[UL-74][agent]] [[UC-104][asks the record keeper]] whether they can change the vision.
    4a2. The [[UL-6][record keeper]] rewords the draft; back to 4.
    4a2a. The [[UL-6][record keeper]] cannot change the vision: the use case fails.
```
New edges: `CALLS UC-104 from 4a1`; `UL-6 from 4a`, `UL-6 from 4a1` (cited through the call's bracket, rework.org 2026-12-06), `UL-74 from 4a1`, `UL-6 from 4a2`, `UL-6 from 4a2a`. Every other field, section and edge is copied from `./recs-db show UC-112`.

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/uc112-vision/proposal.org`:
```
The change would be applied; nothing was written.
```

## Edges moved

`./recs-db cited-by UC-112` prints nothing: no standing record has an edge to it, so the proposal moves none. No line of `skills/`, `service/lib`, `recs_db/`, `evals/`, `docs/` or `AGENTS.md` names `UC-112`.

## Choices and what settled them

- **Two cases, from the ruling** (rework.org "* Open", "** The vision", second bullet, record keeper 2026-12-08): they have the power to change the vision and change it; or they do not, and the work on the product stops.
- **§4a1 calls `UC-104: Answer a question the agent raises`**: the agent's work stops at step 4 without an agreed vision, and only the record keeper can say which case holds; rework.org "** Framing a question", first bullet: every stop for the record keeper's decision calls it. Form after `UC-112 §2a1, §2a2, §2a2a` and `UC-109 §4a1, §4a2, §4a2a: Agree to a proposal` (ask; one answer and its continuation; the alternative in the colon form).
- **"Changes it" is the record keeper rewording the draft, back to 4**: the vision is `docs/vision.org`, a file and no record, so no `UC-88: Change the standing records` call and no record change; step 4 redrafts from their wording and asks for agreement again, as `UC-112 §8a` loops to 7.
- **"Does not have the power" ends the use case: "the use case fails"** (rework.org "** Actors": the primary actor's goal is not delivered). "A bailing out of the whole product at that level" reaches beyond this use case; inside it, failure is all a step can say.
- **"The power to change the vision" in words the records have**: the ubiquitous language projection has no term for power or authority (`./recs-db search power`, `authority`, `owns`: nothing). `UL-6: Record keeper` is "the person or team who directs a project's record changes"; the vision is no record, so it does not settle who changes the vision. The draft says "can change the vision" / "cannot change the vision": "change" and "vision" are words `UC-112` already says, and no new term is written. See `questions.md` for the wording check.

## Minimal guarantee at §4a2a

"No record change stands before the record keeper agrees to it, and the realization is unchanged." At step 4 the use case has made no record change (the first is at step 6, through `Change the standing records`) and has changed nothing in the realization (step 9 only lists changes). Both hold when it fails at §4a2a. The guarantee says nothing of the drafted `docs/vision.org`, so whether the draft is kept or removed on failure is not settled by any record; listed as open in `questions.md`.
