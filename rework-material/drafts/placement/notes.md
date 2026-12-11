# Notes: the records no use case reached, placed under the use case step that governs each

Direction (record keeper, 2026-12-11, rework.org "Records no use case reaches"): the hierarchy runs from the use case down; a record is placed by finding the use case, and its step or extension, that governs it. A business rule is reached through the use case's Business rules entry for the step; a UI, I/O, data description or architectural decision through "as … gives" in the step text (IO-118, BR-111). Fewest records cited: a record reached through another is not cited again, unless the step plainly rests on it.

## Successors

Four successors, each the standing record word for word but for the lines below.

- `?uc-132` of UC-132 Send a proposal:
  - added `- 1: [[BR-159]]; [[BR-126]]; [[BR-138]]; [[BR-131]]; [[BR-162]]`
  - added `- 2a2: [[BR-176]]`
  - `- 2b1: …; [[BR-128]]` takes `; [[BR-176]]` at its end
  - edges: CITES BR-159, BR-126, BR-138, BR-131, BR-162 from 1; BR-176 from 2a2; BR-176 from 2b1
- `?uc-163` of UC-163 Review a proposal: a Business rules section, `- 3: [[BR-177]]`; edge CITES BR-177 from 3.
- `?uc-168` of UC-168 Agree to a proposal: step 5 reads "…whole, as [[ADR-187 §Decision]] and [[ADR-191 §Decision]] give."; edge CITES ADR-191 §Decision from 5.
- `?uc-173` of UC-173 Reify a change in the system's reification modalities: step 1 ends "…or says a [[UL-15][term]] it superseded, as [[ADR-123 §Decision]] gives."; edge CITES ADR-123 §Decision from 1.

## Placement of the twenty

| Record | Governing use case and step | How reached |
|---|---|---|
| BR-159 | Send a proposal §1 | Business rules `- 1`; the step plainly rests on it (it sends the file as IO-151 and IO-150 give), though BR-131, BR-162 and BR-176 also reach it |
| BR-126 | Send a proposal §1 | Business rules `- 1` |
| BR-138 | Send a proposal §1 | Business rules `- 1` |
| BR-131 | Send a proposal §1 | Business rules `- 1` |
| BR-162 | Send a proposal §1 | Business rules `- 1` |
| BR-176 | Send a proposal §2a2, §2b1 | Business rules `- 2a2` and `- 2b1` (example 2 is a 2a refusal, example 1 a 2b refusal) |
| BR-166 | Send a proposal §1 | through BR-159 |
| BR-180 | Send a proposal (no step holds writing the identifiers back) | through BR-162; question 2 |
| IO-152 | Send a proposal §2 | through BR-159, BR-176 and BR-180 |
| ADR-151 | Send a proposal §2 | through IO-152 §version |
| ADR-157 | Send a proposal §2 | through ADR-151 §Context |
| ADR-170 | none governs it | through ADR-151 §Context; question 7 |
| BR-177 | Review a proposal §3 | Business rules `- 3` (new section) |
| ADR-191 | Agree to a proposal §5 | "as ADR-191 §Decision gives" |
| ADR-123 | Reify a change in the system's reification modalities §1 | "as ADR-123 §Decision gives" |
| UI-90 | held | question 3 |
| ADR-135 | held | question 4 |
| ADR-177 | held | question 4 |
| ADR-181 | held | question 5 |
| ADR-193 | held | question 6 |

Checked by walking every edge (but SUPERSEDES) from the 22 standing use cases with the four successors' edges added: of the twenty, only UI-90, ADR-135, ADR-177, ADR-181 and ADR-193 stay unreached. UL-114 Attachment is also unreached; rework.org already holds it (owed to the ten form records).

## Moves

Nine edges move, all CALLS: UC-164 (UC-163 from 2a1; UC-168 from 2, 2c1), UC-166 (UC-132 from 6), UC-171 (UC-132 from 4), UC-172 (UC-173 from 4), UC-174 (UC-173 from 4), UC-176 (UC-132 from 5), UC-177 (UC-132 from 5). No successor names another; no handle edges among them. check-moves.py: needed 9, held 9, missing 0, extra 0.

## Questions

1. Send a proposal has no extension for recs-db refusing the file before it sends it (BR-159, BR-131, BR-162). Proposed: `1a. recs-db refuses the file:` / `1a1. The agent tells the record keeper the line recs-db points at and what is wrong there; the use case fails.`, with BR-159, BR-131 and BR-162 moved to `- 1a1`. No UI record gives that reply.
2. No step of Send a proposal holds recs-db writing the identifiers the service drew back into the file (BR-180, reached through BR-162). Options: (a) step 2 reads "The system makes the proposal, or revises it, as [[IO-152]] gives, and writes the identifiers it drew into the file.", with `- 2: [[BR-180]]`; (b) a step 3 of its own with that second clause; (c) leave it reached through BR-162. Recommended: (a).
3. UI-90 The reply that lists a projection's records: no step lists a projection. Options: (a) Create a proposal §3 reads "The agent validates that no standing record already decides it, from the standing records of its category, as [[UI-90]] gives."; (b) Learn what the system does in a situation §2; (c) retire it, with `projection` left to the reification. Recommended: (a).
4. ADR-135 (skill text in words no harness owns) and ADR-177 (the evals' questions in a repository of their own) govern how the recs files' own skill text is written and tested, not a step of a use case the recs files serve; citing them from Reify a change in the system's reification modalities §4 would make every system's reification follow them. Options: (a) that step; (b) a use case of the recs files' own reification, both under it; (c) retire them as history. Recommended: (b), when the record keeper takes up that use case; neither is history, both still hold.
5. ADR-181 (check a chain of edges up to eleven edges) governs the check BR-171 makes at Send a proposal §2b1, but BR-171 says no chain leads back at all, and ADR-181 lets a chain of twelve or more through. Options: (a) BR-171's successor cites ADR-181 §Decision (a business rule points to architectural decisions, BR-111) and says it holds up to eleven edges; (b) Send a proposal §2b reads "A write rule refuses the proposal, a chain of edges checked as [[ADR-181 §Decision]] gives:"; (c) retire it. Recommended: (a).
6. ADR-193 (migrate the records once, in place): the migration has run; it governs no step. Options: (a) a step of an existing use case (none fits); (b) a use case of the reification (a one-time run); (c) retire it as history. Recommended: (c), once its last consequence, citations of old identifiers outside the records brought in line at the record keeper's direction, is done or dropped.
7. ADR-170 (write the service in Elixir) is reached once the cluster is, through ADR-151 §Context, but no step governs it. Recommended: leave it reached that way; otherwise it goes with question 4 (b).

## Other faults found (not fixed)

- UC-173's standing text writes descriptions on cited edges (`[[UI-94][UI-94: …]]`, `[[ADR-182 §Decision][…]]`, `[[BR-151][BR-151: …]]`), as do UC-170 and UC-171; copied as they stand into `?uc-173`. check form passes them.
- UC-132 2a1 and 2b1 each end their use case, but recs-db's own refusal at step 1 has no extension (question 1).
