# Notes: UC-212 cites each record bare

One proposal, `proposal.org`, source record `?uc-212`: a successor of
`UC-212: Reify a change in the system's reification modalities`, and 1
moved edge of 1 record. Nothing new, nothing retired, no new term.

Why: TRF-203 moved UC-212's six cites edges from IO-172 to IO-173, but its
text still names IO-172 at 3a1, 4, 5, 6, 7 and 8b1: the text wrote each cite
with words, and the service rewrites on a move only a cite written bare, as
`IO-164: An edge in a record's text` gives (cited = "[[" name [sections]
"]]"; the writer writes no record name, title or description in a cite).

## What changes

Every cite in the text is written bare, 22 in 19 lines: the six of IO-172,
now `[[IO-173]]`, and 16 others written with their record name and title
(ADR-194 §Decision, UI-108, UI-107, ADR-182 §Decision, ADR-182
§Consequences, ADR-179 §Decision, IO-170, and the nine of the business rules
list: BR-234, BR-235, BR-236, BR-240, BR-207, BR-237, BR-238, BR-239,
BR-241). Calls (`[[UC-151][adds the fact to the knowledge base]]`, UC-188,
UC-189) and uses edges keep their words, as IO-164's described gives them.
Every other character is UC-212's, word for word; the edges are UC-212's 139
as the store holds them (IO-173 at 3a1, 4, 5, 6, 7, 8b1).

## Each changed line, before → after

- before: `1. The [[UL-110][agent]] finds each place in the [[UL-137][reification]] that [[UL-129][cites]] a [[UL-141][record]] the change [[UL-136][superseded]] or [[UL-135][retired]], or says a [[UL-15][term]] it superseded, as [[ADR-194 §Decision][ADR-194 §Decision: A plan keeps the citations it was written with]] gives, and the lines given by each row of a [[UL-113][reification map]] that names such a record.`
  after: `1. The [[UL-110][agent]] finds each place in the [[UL-137][reification]] that [[UL-129][cites]] a [[UL-141][record]] the change [[UL-136][superseded]] or [[UL-135][retired]], or says a [[UL-15][term]] it superseded, as [[ADR-194 §Decision]] gives, and the lines given by each row of a [[UL-113][reification map]] that names such a record.`
- before: `2. The [[UL-110][agent]] names each place found to the [[UL-144][record keeper]], [[UL-129][citing]] the [[UL-134][withdrawn]] [[UL-141][record]] it cites, or whose [[UL-15][term]] it says, as [[UI-108][UI-108: The reply that names each place citing a withdrawn record]] gives.`
  after: `2. The [[UL-110][agent]] names each place found to the [[UL-144][record keeper]], [[UL-129][citing]] the [[UL-134][withdrawn]] [[UL-141][record]] it cites, or whose [[UL-15][term]] it says, as [[UI-108]] gives.`
- before: `4. The [[UL-110][agent]] writes the plan for the whole change, kept as [[IO-172][The files of a change's plans and inferences]] gives: its [[UL-148][epics]], in order, which [[UL-137][reify]] the change and bring each place found up to date, each with the reification checks that verify it is reified correctly.`
  after: `4. The [[UL-110][agent]] writes the plan for the whole change, kept as [[IO-173]] gives: its [[UL-148][epics]], in order, which [[UL-137][reify]] the change and bring each place found up to date, each with the reification checks that verify it is reified correctly.`
- before: `5. The [[UL-110][agent]] takes up the next [[UL-148][epic]], and breaks it into [[UL-149][user stories]], kept as [[IO-172][The files of a change's plans and inferences]] gives, in order, each with the reification checks that verify it is [[UL-137][reified]] correctly.`
  after: `5. The [[UL-110][agent]] takes up the next [[UL-148][epic]], and breaks it into [[UL-149][user stories]], kept as [[IO-173]] gives, in order, each with the reification checks that verify it is [[UL-137][reified]] correctly.`
- before: `6. The [[UL-110][agent]] takes up the next [[UL-149][user story]], and breaks it into [[UL-150][tasks]], kept as [[IO-172][The files of a change's plans and inferences]] gives, in order.`
  after: `6. The [[UL-110][agent]] takes up the next [[UL-149][user story]], and breaks it into [[UL-150][tasks]], kept as [[IO-173]] gives, in order.`
- before: `7. The [[UL-110][agent]] writes a plan for the next [[UL-150][task]], kept as [[IO-172][The files of a change's plans and inferences]] gives, each step of it [[UL-129][citing]] the [[UL-141][records]] it [[UL-137][reifies]].`
  after: `7. The [[UL-110][agent]] writes a plan for the next [[UL-150][task]], kept as [[IO-173]] gives, each step of it [[UL-129][citing]] the [[UL-141][records]] it [[UL-137][reifies]].`
- before: `10. The [[UL-110][agent]] gives the [[UL-144][record keeper]] a report of the [[UL-137][reification]] and how it was checked, listing each inference it made, with the [[UL-141][records]] it put together to make it, and the reification checks the record keeper runs, as [[UI-107][UI-107: The report that tells the record keeper a change is reified]] gives.`
  after: `10. The [[UL-110][agent]] gives the [[UL-144][record keeper]] a report of the [[UL-137][reification]] and how it was checked, listing each inference it made, with the [[UL-141][records]] it put together to make it, and the reification checks the record keeper runs, as [[UI-107]] gives.`
- before: `3a1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[IO-172][The files of a change's plans and inferences]] gives; it goes on with the step that turned up the decision.`
  after: `3a1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[IO-173]] gives; it goes on with the step that turned up the decision.`
- before: `8b1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[IO-172][The files of a change's plans and inferences]] gives; back to 8.`
  after: `8b1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[IO-173]] gives; back to 8.`
- before: `8c1. The [[UL-110][agent]] [[UL-129][cites]], where the code performs the operation, the heading of the [[UL-122][knowledge base]] that establishes the reason, as [[ADR-182 §Decision][ADR-182 §Decision: A comment in code or a test is a citation and nothing else]] gives; back to 8.`
  after: `8c1. The [[UL-110][agent]] [[UL-129][cites]], where the code performs the operation, the heading of the [[UL-122][knowledge base]] that establishes the reason, as [[ADR-182 §Decision]] gives; back to 8.`
- before: `8c1a1. The [[UL-110][agent]] [[UC-151][adds the reason to the knowledge base]], as [[ADR-182 §Consequences][ADR-182 §Consequences: A comment in code or a test is a citation and nothing else]] gives; back to 8c1.`
  after: `8c1a1. The [[UL-110][agent]] [[UC-151][adds the reason to the knowledge base]], as [[ADR-182 §Consequences]] gives; back to 8c1.`
- before: `8d1. The [[UL-110][agent]] keeps the [[UL-129][citations]] of what the changed lines [[UL-137][reify]] in the [[UL-113][reification map]] of the [[UL-120][reification modality]] they are in, and not in the lines, as [[ADR-179 §Decision][ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map]] gives, each written as [[IO-170][IO-170: A reification map]] gives; back to 8.`
  after: `8d1. The [[UL-110][agent]] keeps the [[UL-129][citations]] of what the changed lines [[UL-137][reify]] in the [[UL-113][reification map]] of the [[UL-120][reification modality]] they are in, and not in the lines, as [[ADR-179 §Decision]] gives, each written as [[IO-170]] gives; back to 8.`
- before: `- 4, 5: [[BR-234][BR-234: Work no end user sees comes before the work the end user sees that rests on it]]`
  after: `- 4, 5: [[BR-234]]`
- before: `- 5, 6, 7: [[BR-235][BR-235: One epic, one user story and one task at a time, in order]]`
  after: `- 5, 6, 7: [[BR-235]]`
- before: `- 5, 6: [[BR-236][BR-236: An epic or a user story is broken down only when work on it starts]]`
  after: `- 5, 6: [[BR-236]]`
- before: `- 7: [[BR-240][BR-240: A task's plan holds only its steps, each citing the records it reifies]]`
  after: `- 7: [[BR-240]]`
- before: `- 7, 8: [[BR-207][BR-207: Only standing records count in a decision]]`
  after: `- 7, 8: [[BR-207]]`
- before: `- 8: [[BR-237][BR-237: No failing test of what the system shows without the UI record it asserts]]; [[BR-238][BR-238: A test is removed or loosened only where a record it cites was withdrawn]]; [[BR-239][BR-239: A test uses the tests' own fixtures and setup before adding its own]]`
  after: `- 8: [[BR-237]]; [[BR-238]]; [[BR-239]]`
- before: `- 8, 10: [[BR-241][BR-241: Work is reported done only on checks run after its last change]]`
  after: `- 8, 10: [[BR-241]]`

## Moves (1 edge, 1 record)

- UC-210: calls UC-212 from 5 → `?uc-212` (1)

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/uc-212-bare/proposal.org
    superseded: {'UC-212': '?uc-212'}
    needed 1 held 1 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/uc-212-bare/proposal.org
    The change would be applied; nothing was written.

Also open: other standing records may hold cites written with words, and
go stale the same way at their next move (UC-210 §3 and §6, for one, cite
UI-109 and IO-171 with words).
