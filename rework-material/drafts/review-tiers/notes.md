# Notes: three reviews under UC-215 §8; ADR-178's successor

The direction: rework.org "On the step 4 plan" (record keeper, 2026-12-15,
1e94fa4), (1) and (2), both in one proposal; "On the step 3 plan" (6):
ADR-178's next successor says "reification" for "code".

The proposal, `proposal.org`, source record `?reviews`: a new business
rule `?reviews`, a new term `?reification-review` "Reification review"
(Record reification, BC-9), a successor of `UC-215: Reify a change in the
system's reification modalities` citing the rule at 8, and the successor of
`ADR-178: Code reification skills are a prototype adapted from superpowers`;
2 moved edges of 2 records. Nothing retired.

The word: rework.org "On the word for the three reviews" (record keeper,
2026-12-15): (a) "reification review", a term of Record reification: the
agent's read-only reading of a task's, a user story's or an epic's work
against the records its plans cite; apart from a reification check (the
record keeper's) and from reviewing a proposal (UC-192). Why a term was
needed: no UL term near "review" (47 terms), and the records already say
"review" of a proposal (`UC-192: Review a proposal`, `IO-168: A review
file`).

## ?reification-review, in full

    * ?reification-review Reification review
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-9
    :USES: UL-110; UL-150; UL-149; UL-148; UL-141; UL-129
    :END:
    A read-only reading, by the [[UL-110][agent]], of the work of a [[UL-150][task]], a [[UL-149][user story]] or an [[UL-148][epic]] against the [[UL-141][records]] its plans [[UL-129][cite]].

In UL-148..150's form (IO-166): titled with the term, one definition, a
noun phrase that reads in place of the term, nothing on what is done with
it. It is set apart by its own words, as far as the definition needs: "by
the agent" (a reification check is the record keeper's, UC-215 §11), "of
the work ... against the records" (reviewing a proposal reads a proposal,
UC-192); no sentence names the other two. No term of Record reification
(Reification, Reification map, Reification modality, Epic, User story,
Task) is spelled like it.

## ?reviews, in full

    * ?reviews One reification review per task, per user story and per epic
    :PROPERTIES:
    :KIND: BR
    :USES: UL-110; ?reification-review; UL-150; UL-149; UL-148
    :END:
    Rule: The [[UL-110][agent]] makes a [[?reification-review][reification review]] of each [[UL-150][task's]] work once the task is carried out, one of each [[UL-149][user story's]] work, the work of all its tasks, once its last task's is made, and one of each [[UL-148][epic's]] work, the work of all its user stories, once its last user story's is made.

    1. The one where the renewal story's last task is carried out
    Given the user story in which the borrower renews at the desk, for `EX-13: Renew a loan`, holds two tasks
      And the agent carried out the first task and made its reification review
    When the agent carries out the second task
    Then the agent makes a reification review of the second task's work, then one of the user story's work, both tasks' together

    2. The one where the epic's last user story is reviewed
    Given the epic in which a borrower renews a loan, for `EX-13: Renew a loan`, holds two user stories in order: the borrower renews at the desk, then the borrower renews from `EX-45: The renewal screen`
      And the agent made the reification review of the first user story
    When the agent makes the reification review of the second user story
    Then the agent makes a reification review of the epic's work, both user stories' together

    3. The one where the user story's review does not stand in for a task's
    Given the user story in which the borrower renews at the desk holds two tasks
    When the agent carries out the first task
    Then the agent makes a reification review of the first task's work before it takes up the second task, and does not leave it for the user story's

Title a rule sentence, as BR-235's ("One epic, one user story and one task
at a time, in order"). The order (the task's review, then the user
story's, then the epic's, each once the one below is made) follows the
ruling's example ("the renewal story's last task carried out: the task
reviewed, then the story"). Made-up records only (ADR-200): EX-13, EX-45,
the scenes of BR-235.

## ?uc-215, the line changed

- before: `- 8: [[BR-237]]; [[BR-238]]; [[BR-239]]; [[BR-242]]`
- after: `- 8: [[BR-237]]; [[BR-238]]; [[BR-239]]; [[BR-242]]; [[?reviews]]`

Every other character is UC-215's raw text, word for word (bare cites).
Edges: UC-215's 140 as the store holds them, plus cites `?reviews` from 8
(CITES 30, USES 103, CALLS 8).

## (2) ?adr-178, in full

    * ?adr-178 Reification skills are a prototype adapted from superpowers
    :PROPERTIES:
    :KIND: ADR
    :SUPERSEDES: ADR-178
    :USES: UL-118 from Context; UL-120 from Context; UL-137 from Context; UL-141 from Context; UL-118 from Decision; UL-120 from Decision; UL-137 from Decision; UL-141 from Decision; UL-103 from Consequences; UL-141 from Consequences
    :END:
    ** Context
    Reifying a [[UL-118][system's]] [[UL-141][records]] in its [[UL-120][reification modalities]] needed a flow from brainstorming to a
    checked [[UL-137][reification]] before the records said how that flow should go.
    superpowers (Jesse Vincent, MIT) had one.
    ** Decision
    We will [[UL-137][reify]] [[UL-141][records]] in a [[UL-118][system's]] [[UL-120][reification modalities]] with skills adapted from superpowers, as a
    prototype: brainstorming, writing plans, executing plans, subagent-driven
    development, test-driven development, systematic debugging, reviewing code,
    receiving code review, git worktrees, and finishing a development branch.
    ** Consequences
    Each prototype skill serves the steps of a use case it serves; how it
    serves them stands in no [[UL-141][record]], and changes without a [[UL-103][record change]]. A part
    of the prototype that must hold is raised as a record change.

Changed lines, before → after (every other line is ADR-178's raw text, word
for word):

- Title: "Code reification skills are a prototype adapted from superpowers" →
  "Reification skills are a prototype adapted from superpowers"
- Context: "Reifying a [[UL-118][system's]] [[UL-141][records]] in code
  needed a flow from brainstorming to a" → "... [[UL-141][records]] in its
  [[UL-120][reification modalities]] needed a flow from brainstorming to a"
- Decision: "We will [[UL-137][reify]] [[UL-141][records]] in code with
  skills adapted from superpowers, as a" → "We will [[UL-137][reify]]
  [[UL-141][records]] in a [[UL-118][system's]] [[UL-120][reification
  modalities]] with skills adapted from superpowers, as a"
- Decision: "development, test-driven development, systematic debugging,
  requesting and / receiving code review, verification before completion,
  git worktrees, and / finishing a development branch." → "development,
  test-driven development, systematic debugging, reviewing code, / receiving
  code review, git worktrees, and finishing a development branch."

"Code" kept where it means code: "reviewing code", "receiving code review"
(skills of code). "In code" in Context and Decision meant any modality, and
became "in its / a system's reification modalities", built from
`UL-120: Reification modality` (Record reification), as UC-215 says "the
system's reification modalities". Edges: ADR-178's 7 uses as they stand, plus
UL-120 from Context and Decision, UL-118 from Decision (the Decision now says
"system's").

## Moves (2 edges, 2 records)

- UC-214: calls UC-215 from 5 → `?uc-215` (1)
- ADR-136: cites ADR-178 from Decision → `?adr-178` (1). ADR-136's raw text
  cites it bare (`[[ADR-178]]`), so the move rewrites its text.

The reification map rows naming ADR-178 are no edges, and are not moved.

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/review-tiers/proposal.org
    superseded: {'UC-215': '?uc-215', 'ADR-178': '?adr-178'}
    needed 2 held 2 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/review-tiers/proposal.org
    The change would be applied; nothing was written.

## "reviewing code" in ?adr-178

Kept: it names the skill (the 2026-12-08 ruling), like "systematic
debugging" and "test-driven development" in the same list, and no record
names the skill or says otherwise of it; the term names what the skill
does, not the skill.

## Questions

None.
