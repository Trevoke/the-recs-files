# Notes: the records no use case reached, placed under the use case step that governs each

Direction (record keeper, 2026-12-11, rework.org "Records no use case reaches"): the hierarchy runs from the use case down; a record is placed by finding the use case, and its step or extension, that governs it. A business rule is reached through the use case's Business rules entry for the step; a UI, I/O, data description or architectural decision through "as … gives" in the step text (IO-118, BR-111). Fewest records cited: a record reached through another is not cited again, unless the step plainly rests on it.

Revised on the record keeper's rulings (rework.org "On the placement draft", 2026-12-11): (1) Send a proposal gains 1a/1a1, the file rules that refuse cited at 1a1, those that govern sending at 1; (2) its step 2 writes the identifiers back, citing BR-180; (3) Create a proposal §3 cites UI-90; (5) BR-171 takes a successor saying it checks up to eleven edges, citing ADR-181 §Decision; (4), (6), (7) no change.

## Successors

Six successors, each the standing record word for word but for the lines below.

- `?uc-132` of UC-132 Send a proposal:
  - step 2: "2. The system makes the [[UL-73][proposal]], or revises it, and writes the [[UL-126][identifiers]] it drew into the file."
  - new extension: "1a. recs-db refuses the file:" / "    1a1. The [[UL-110][agent]] tells the [[UL-119][record keeper]] the line recs-db points at and what is wrong there; the use case fails."
  - Business rules gain `- 1: [[BR-126]]; [[BR-138]]`, `- 1a1: [[BR-159]]; [[BR-131]]; [[BR-162]]`, `- 2: [[BR-180]]`, `- 2a2: [[BR-176]]`; `- 2b1` cites `[[?br-171]]` for BR-171 and ends `; [[BR-176]]`
  - edges: CITES BR-126, BR-138 from 1; BR-159, BR-131, BR-162 from 1a1; BR-180 from 2; BR-176 from 2a2 and 2b1; ?br-171 from 2b1 (was BR-171); USES UL-110, UL-119 from 1a1; UL-126 from 2
- `?uc-163` of UC-163 Review a proposal: a Business rules section, `- 3: [[BR-177]]`; CITES BR-177 from 3.
- `?uc-166` of UC-166 Create a proposal: step 3 reads "3. The [[UL-110][agent]] validates that no [[UL-133][standing record]] already decides it, from the [[UL-133][standing records]] of its [[UL-107][category]], as [[UI-90]] gives."; step 6 calls `[[?uc-132][sends the proposal]]`; CITES UI-90 from 3, USES UL-107 from 3, CALLS ?uc-132 from 6 (was UC-132).
- `?uc-168` of UC-168 Agree to a proposal: step 5 reads "…whole, as [[ADR-187 §Decision]] and [[ADR-191 §Decision]] give."; CITES ADR-191 §Decision from 5.
- `?uc-173` of UC-173 Reify a change in the system's reification modalities: step 1 ends "…or says a [[UL-15][term]] it superseded, as [[ADR-123 §Decision]] gives."; CITES ADR-123 §Decision from 1.
- `?br-171` of BR-171: the rule reads "Rule: Leaving out each [[UL-105][edge]] from a [[UL-99][record]] to a record it [[UL-136][supersedes]], no chain of up to eleven edges leads back to the record it starts from, as [[ADR-181 §Decision]] gives."; CITES ADR-181 §Decision. Its title and three examples stay: the examples' chains are of two and three edges, which the rule still refuses or lets through as before.

## Placement of the twenty

| Record | Governing use case and step | How reached |
|---|---|---|
| BR-126 | Send a proposal §1 | Business rules `- 1` |
| BR-138 | Send a proposal §1 | Business rules `- 1` |
| BR-159 | Send a proposal §1a1 | Business rules `- 1a1` |
| BR-131 | Send a proposal §1a1 | Business rules `- 1a1` |
| BR-162 | Send a proposal §1a1 | Business rules `- 1a1` |
| BR-180 | Send a proposal §2 | Business rules `- 2` |
| BR-176 | Send a proposal §2a2, §2b1 | Business rules `- 2a2` and `- 2b1` |
| BR-166 | Send a proposal §1a1 | through BR-159 |
| IO-152 | Send a proposal §2 | through BR-180, BR-159 and BR-176 |
| ADR-151 | Send a proposal §2 | through IO-152 |
| ADR-157 | Send a proposal §2 | through ADR-151 §Context |
| ADR-170 | none governs it | through ADR-151 §Context (ruling 7) |
| BR-177 | Review a proposal §3 | Business rules `- 3` (new section) |
| UI-90 | Create a proposal §3 | "as UI-90 gives" |
| ADR-191 | Agree to a proposal §5 | "as ADR-191 §Decision gives" |
| ADR-123 | Reify a change in the system's reification modalities §1 | "as ADR-123 §Decision gives" |
| ADR-181 | Send a proposal §2b1 | through `?br-171` |
| ADR-135 | held | ruling 4: a use case of the recs files' own reification (group 3) |
| ADR-177 | held | ruling 4 |
| ADR-193 | held | ruling 6: retired once old identifiers outside the records are brought in line |

Checked by walking every edge (but SUPERSEDES) from the 22 standing use cases with the successors' edges added: only ADR-135, ADR-177, ADR-193 and UL-114 Attachment stay unreached; rework.org holds each.

## Moves

Nine edges move, all CALLS: UC-164 (UC-166 from 1; UC-163 from 2a1; UC-168 from 2, 2c1), UC-171 (UC-132 from 4), UC-172 (UC-173 from 4), UC-174 (UC-173 from 4), UC-176 (UC-132 from 5), UC-177 (UC-132 from 5). Among the proposal's records, by handle: `?uc-166` CALLS `?uc-132` from 6; `?uc-132` CITES `?br-171` from 2b1. check-moves.py: needed 9, held 9, missing 0, extra 0.

## Open

- `?uc-132` brackets "identifiers" at step 2 as UL-126 Identifier (a record's); the proposal keyword's identifier BR-180 also writes is UL-127's. The ruling's words are kept.
- BR-171's title still reads "No chain of edges leads back to the record it starts from", where its rule now checks up to eleven edges; "No chain of up to eleven edges leads back to the record it starts from" runs to 70 characters, over the 65 of TRF-162. Left as ruled.
- BR-171's examples name made-up records by title alone, as rework.org already logs for BR-84, BR-111, BR-116 and BR-149.
- No UI record gives the reply at Send a proposal 1a1 (rework.org holds it).
- UC-173's standing text writes descriptions on cited edges (`[[UI-94][UI-94: …]]`, `[[ADR-182 §Decision][…]]`, `[[BR-151][BR-151: …]]`), as do UC-170 and UC-171; copied as they stand into `?uc-173`. check form passes them.
