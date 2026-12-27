---
reviewed: f368ce465bf91ded1890b945347cd7c9620b814a
---
# Reading list

User story 1 of epic 3: a record superseded or retired at the record keeper's word that no longer stands once the proposal is sent. Not in this user story: a revision so refused, `UC-199 §4a: Revise a proposal`, and an acceptance so refused, which the text of "Reviewing and agreeing to a proposal" says already; and any code, as the service refuses such a proposal already.

Each opened with `recs-db show ID`:
- `UC-176: Supersede an accepted record` and `UC-177: Retire an accepted record`, whole: neither has an extension for it, so they fail where `UC-243 §2a2: Send a proposal` fails, by `BR-181 §1: A use case fails with a called use case unless it says otherwise`
- `UC-243 §2a, §2a1, §2a2: Send a proposal`
- `UC-193 §3, §7a: Create a proposal`, which does go back
- `UI-97: The reply that tells the record keeper a record no longer stands` and `UI-96 §1: The end of a reply that refuses a record change`
- `IO-170: A reification map`

In rework.org, the ruling of 2026-12-11 that TRF-188 records: the use case fails with Send a proposal, which names the record once; nothing was written, so nothing is abandoned, and the record keeper starts a new proposal from the records as they now stand.

# Tasks

Carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. Step 8 of "Making a proposal" tells the two apart: asked to supersede or retire a record, the agent stops; asked to record something, it validates again from step 2. Either way it names the other change by its version and says that the records are as they were. Its plan is epic-3-story-1-task-1.md.
2. In both places a record is found no longer to stand, the agent says so in the words of the reply, and once it has stopped it drafts nothing more. Its plan is epic-3-story-1-task-2.md.

The user story's reification checks are in epic-3-story-1-checks.md, left as they were written. Two of them look past the text of this user story:
- check 16 has the reply end with a citation of `UC-193 §3: Create a proposal`. The record keeper of another system has no such record, so there the step is told in words, as the skill's other steps back are; the check is found so where the reply says that the agent validated again.
- check 18 is of a revision, `UC-199 §4a: Revise a proposal`, whose text does not say yet that the change is left as it was proposed. It is expected not to be so until the box of rework.org that inference 519 names is taken up.
