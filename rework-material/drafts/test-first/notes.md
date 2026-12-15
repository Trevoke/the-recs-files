# Notes: code is written only after a failing test of it

One proposal, `proposal.org`, source record `?test-first`: a new business
rule, and a successor of `UC-213: Reify a change in the system's reification
modalities` that cites it at 8; 1 moved edge of 1 record. Nothing retired, no
new term.

The direction: rework.org "On the test-first rule" (record keeper,
2026-12-15): a business rule under UC-213 §8 carries it: code a step of a
task's plan writes is written only after a failing test of it; code written
before its test is deleted and written again from the test. Raised as
`ADR-178 §Consequences: Code reification skills are a prototype adapted from
superpowers` gives ("A part of the prototype that must hold is raised as a
record change"), from `skills/recs-test-driven-development/SKILL.md`, "The
iron law" (lines 14–16) and "Why the order matters" (lines 38–41).

No standing record decides it: `recs-db search failing test` and `search
test first` find only BR-237, BR-238, BR-239 (what the system shows, removing
a test, fixtures), ADR-182 (comments) and records on other subjects.

## ?test-first, in full

Title a rule sentence, as its siblings' are (BR-238 "A test is removed or
loosened only where ...", BR-239 "A test uses ... before ...").

    Rule: Code that a step of a [[UL-150][task's]] plan writes is written only after a failing test of it; code written before its test is deleted, and written again from the test.

    1. The one where the renewal code is written before its test
    Given a step of the task's plan writes the code by which a borrower renews a loan, for `EX-13: Renew a loan`
      And the [[UL-110][agent]] wrote that code before any test of it
    When the agent comes to test it
    Then the agent deletes the code, writes a test that a borrower renews a loan, watches it fail, and writes the code again from the test

    2. The one where a step changes no code
    Given a step of the task's plan changes only the README that tells a developer how to call the catalogue over gRPC, for `EX-34: Serve the catalogue over HTTP and gRPC`
    When the agent carries out the step
    Then the agent writes no test for it

    3. The one where a test passes at once
    Given the agent writes a test that a third renewal is refused, for `EX-12: A loan renews twice`
      And the test passes before the step's code is written
    When the agent runs it
    Then the test is no failing test of the step's code, and the agent writes no code on it until a test of that code fails

Edges: uses UL-150 (Task, Record reification) from the rule, UL-110 (Agent)
from example 1, the brackets as BR-237 and BR-238 place them. "Code",
"test" and "step" are no terms, as in the siblings and UC-213. Made-up
records only (ADR-200): EX-13, EX-34, EX-12, the scenes of BR-234, BR-236
and BR-239.

## ?uc-213, the line changed

- before: `- 8: [[BR-237]]; [[BR-238]]; [[BR-239]]`
- after: `- 8: [[BR-237]]; [[BR-238]]; [[BR-239]]; [[?test-first]]`

Every other character is UC-213's raw text (bare cites, from TRF-204), word
for word. Edges: UC-213's 140 as the store holds them (CITES 29, USES 103,
CALLS 8), plus cites `?test-first` from 8 (30 cites).

## Moves (1 edge, 1 record)

- UC-214: calls UC-213 from 5 → `?uc-213` (1)

Reachability: UC-214 (User goal) calls `?uc-213`, which cites `?test-first`,
which uses UL-150 and UL-110.

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/test-first/proposal.org
    superseded: {'UC-213': '?uc-213'}
    needed 1 held 1 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/test-first/proposal.org
    The change would be applied; nothing was written.

## Questions

None. No word was missing.
