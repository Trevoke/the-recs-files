# The skill flow: notes for the record keeper

Draft, 2026-12-11, on branch `congruence`. `skill-flow.dot` beside this file is
the draft of `skills/skill-flow.dot`, which `ADR-136 §Decision: Keep the order of
the skills in a skill flow beside them` requires:
- §Decision: a Graphviz graph whose nodes are the skills and the prompt templates they delegate; each edge a load, a hand off or a delegate, citing the use case step or extension it reifies, `ADR-178: Code reification skills are a prototype adapted from superpowers`, or both.

It is written first, as the design of the skill set (rework.org, "On the skills
map, second pass" (13)). Nothing under `skills/` changed and nothing was written
to the store. Render with `dot -Tsvg skill-flow.dot`; it renders with no
warning.

## The records this draft cites

- `UC-203: Reify a change to the system` (Summary)
  - §1: the record keeper tells the agent what the system should do; §1a1: the agent starts from the use case named
  - §2: the agent reads the records that bear, and reads the reification modalities
  - §3: the change is settled, and the record keeper changes the standing records; §3a: every decision already stands
  - §4: the agent reifies the change
- `UC-202: Bring the reification up to the standing records` (User goal)
  - §1: the record keeper asks; §2: the agent reads the reification modalities
  - §3: the agent finds each record accepted or withdrawn after the version the reification last followed; §3a1: none kept, ask; §3b1: none changed, say so
  - §4: the agent reifies the change; §5: the agent keeps the version in AGENTS.md
- `UC-201: Reify a change in the system's reification modalities` (Subfunction)
  - §1, §2: find and name each place citing a withdrawn record, as `UI-104: The reply that names each place citing a withdrawn record` gives
  - §3: work out what reifying each record means; §4: the plan of epics, each with its reification checks
  - §5: the next epic into user stories; §6: the next user story into tasks; §7: the next task's plan
  - §8: carry it out, checking each step; back to 7, 6 and 5; §8a1: find the cause; §8a1a1, §8c1a1: add to the knowledge base; §8c1: cite the knowledge base heading
  - §3a1, §8b1: infer from records put together; §3a1a1, §8b1a1: else ask the record keeper (the red cord); §3a1a2, §8b1a2: the record keeper changes the standing records, back to 1; §4a, §5a, §6a: continue at 3a1
  - §9: merge; §10: the report, as `UI-107: The report that tells the record keeper a change is reified` gives; §11: the record keeper runs the reification checks; §11a1: settle what differs, change the records, back to 1
- `UC-188: Change the standing records`: §1 create a proposal (`UC-193: Create a proposal`), §2 agree to it (`UC-194: Agree to a proposal`), §2a1 review it (`UC-192: Review a proposal`), §2b1 a deferred proposal
- `UC-159: Read the system's reification modalities`: §1 from AGENTS.md; §1a1, §1a2 ask and name the one chosen
- `UC-189: Answer a question the agent raises`: carried by AGENTS.md ("Framing a question"), so no node
- `UC-151: Add a fact to the knowledge base`; `UC-156: Draft a record in its category's form` §2d1 calls it
- `BR-241: Work is reported done only on checks run after its last change`

## Each node, the step it serves, the use case steps it carries out

The current skills, recs-kickstart left out, are twelve, not eleven: all twelve
are drawn. The reference files some skills read (`testing-anti-patterns.md`,
`root-cause-tracing.md`, `defense-in-depth.md`, `condition-based-waiting.md`,
`find-polluter.sh`) are not drawn: they are read, not delegated, and
`ADR-136 §Decision` names skills and the prompt templates they delegate.

| Node | Step | Use case steps | Knowledge base paragraph |
|---|---|---|---|
| recs-brainstorming | 1 | `UC-203 §1, §1a1, §2, §3, §3a`; `UC-159 §1, §1a1, §1a2`; `UC-201 §11a1` | no |
| recs-writing-records | 1 | `UC-188 §1, §2, §2a1, §2b1`; `UC-201 §3a1a2, §8b1a2, §11a1` (the record keeper's change); `UC-156 §2d1` | yes (`UC-156 §2d1` calls `UC-151`) |
| recs-finding-the-change (candidate) | 2 | `UC-202 §2, §3, §3a1, §3b1`; `UC-201 §1, §2` | no |
| recs-writing-plans, widened (candidate) | 2 | `UC-201 §3, §3a1, §4, §4a, §5, §5a, §6, §6a, §7` | yes (ruling 12: the planner's included) |
| recs-subagent-driven-development | 3 | `UC-201 §8, §8a1`, the loops back to 7, 6, 5, and the red cord at §8b1a1 | no: its implementer carries it |
| recs-executing-plans | 3 | `UC-201 §8, §8a, §8b, §8c`, inline | yes (it carries out §8 itself) |
| implementer-prompt.md | 3 | `UC-201 §8, §8a1a1, §8c1, §8c1a1` | yes |
| recs-test-driven-development | 3 | `UC-201 §8` (the check) | no |
| recs-systematic-debugging | 3 | `UC-201 §8a1, §8a1a1` | yes |
| recs-using-git-worktrees | 3 | none: `ADR-178 §Consequences` | no |
| spec-reviewer-prompt.md, code-quality-reviewer-prompt.md | 4 | `UC-201 §8` (each step checked against the records it cites) | no |
| recs-requesting-code-review, code-reviewer.md | 4 | `UC-201 §8` | no |
| recs-receiving-code-review | 4 | `UC-201 §8, §8a1`, and §8b where a finding turns up a decision | no |
| recs-verification-before-completion | 4 | `UC-201 §8, §10` under `BR-241` | no |
| recs-finishing-a-development-branch | 4 | `UC-201 §9, §10`; `UC-202 §5` | no |

The three review templates sit in a cluster for `recs-reviewing-code`, which the
record keeper ruled on 2026-12-08 (rework.org: one skill the dispatched subagent
loads itself, taking in all three reviews) and which is not yet written.

## The flow in words

1. The record keeper says what the system should do: recs-brainstorming (`UC-203 §1`), which loads recs-writing-records for each decision (`UC-203 §3`), then hands off to recs-finding-the-change at `UC-201 §1` (`UC-203 §4`, or `§3a` when all stands).
2. The record keeper asks to bring the reification up: recs-finding-the-change (`UC-202 §1`), which reads the modalities and the change since the version followed, then the places citing withdrawn records (`UC-201 §1, §2`).
3. recs-finding-the-change hands off to recs-writing-plans: the change and its epics (`UC-201 §3, §4`), the epic's user stories (§5), the story's tasks (§6), the task's plan (§7).
4. recs-writing-plans hands off the task's plan to recs-subagent-driven-development or recs-executing-plans (`UC-201 §8`); either loads recs-using-git-worktrees first (`ADR-178`).
5. recs-subagent-driven-development delegates implementer-prompt.md, then the spec and code quality reviews (`UC-201 §8`); the implementer loads recs-test-driven-development (§8) and recs-systematic-debugging (§8a1).
6. The carrying-out skill loads recs-receiving-code-review (§8, §8a1), recs-requesting-code-review (§8, which delegates code-reviewer.md) and recs-verification-before-completion (§8, `BR-241`).
7. Loops: back to recs-writing-plans for the next task (back to 7), the next user story (back to 6), the next epic (back to 5).
8. No epic left: recs-finishing-a-development-branch merges (`UC-201 §9`), loads recs-verification-before-completion and gives the report (§10, `UI-107`), keeps the version (`UC-202 §5`), and hands to the record keeper's reification checks (§11).
9. The red cord: from recs-writing-plans (`UC-201 §3a1a1, §4a, §5a, §6a`) or the carrying-out skill (§8b1a1), after the question framed as AGENTS.md gives, to recs-writing-records; from the record keeper's checks (§11a1) to recs-brainstorming; recs-writing-records then hands back to recs-finding-the-change, back to 1, keeping the steps already carried out.

## The candidate skills

### Finding the change and the places that cite withdrawn records

`UC-202 §2, §3, §3a1, §3b1` and `UC-201 §1, §2`. It has two entries: the record
keeper's request (`UC-202 §1`), and `UC-201 §1`, from recs-brainstorming and from
the red cord. `UC-202 §5` (keep the version) goes in
recs-finishing-a-development-branch, where the flow ends, not here.

Name candidates, built from the use cases' own words:
- (a) `recs-finding-the-change`: "the change" as `UC-201`'s title and `UC-202 §4` say it.
- (b) `recs-bringing-the-reification-up-to-the-standing-records`: `UC-202`'s title.

Recommendation: (a). The skill is entered from `UC-203` too, where (b)'s name
would mislead, and the shorter name costs fewer tokens wherever a skill names it.

### Planning by tier

`UC-201 §3–§7`. One skill applied at each tier, or a skill per tier?

- (a) One skill, with a short section per tier: the change and its epics (§3, §4), an epic's user stories (§5), a user story's tasks (§6), a task's plan (§7).
- (b) A skill per tier: epics, user stories, tasks.

Recommendation: (a). The tiers share most of their rules: `BR-234: Work no end user sees comes before the work the end user sees that rests on it`, `BR-235: One epic, one user story and one task at a time, in order`,
`BR-236: An epic or a user story is broken down only when work on it starts`, the red cord (§4a, §5a, §6a continue at §3a1) and the citation of the
records each item reifies; (b) writes them three times and loads three skills.
The controller loads (a) once and comes back to it at each loop from its own
context, instead of loading a skill per loop.

Today's recs-writing-plans is the task tier (`UC-201 §7`). It merges into the
tier skill, and the tier skill takes its name:
- (a) `recs-writing-plans`, kept: `UC-201 §4` and §7 both say "writes the plan", and no name changes.
- (b) `recs-planning-epics-user-stories-and-tasks`: the three terms of Code reification (`UL-145: Epic`, `UL-146: User story`, `UL-147: Task`).

Recommendation: (a).

## Questions

1. **Does the version move when the change comes from `UC-203`?** `UC-203` keeps
   no version; only `UC-202 §5` does. After a change reified from `UC-203`, the
   next `UC-202` finds its records again at §3 and works them out a second time.
   - (a) Leave it: the second pass finds them already reified, at the cost of reading them.
   - (b) A successor of `UC-203` (candidate) keeps the version after §4 when the version kept was the latest before the change.
   - Recommendation: (b), fewer tokens on the next `UC-202`.
2. **Where does the review of more than one task run?** recs-requesting-code-review now runs once, on the whole branch. `UC-201 §4, §5` give each epic and user story its own reification checks.
   - (a) Once per epic, against the epic's records.
   - (b) Once, before §9.
   - Recommendation: (a): each review reads one epic's records and diff, and a finding comes back before the next epic rests on it.
3. **Does recs-executing-plans stay?** It does `UC-201 §8` inline, and stops for review between batches, which the end of the reification work (rework.org: no stop for agreement) no longer has.
   - (a) Keep it as the inline way, for a harness with no subagents (`ADR-135`), without the stops.
   - (b) Drop it; recs-subagent-driven-development alone carries §8.
   - Recommendation: (a).
4. **Who writes a task's plan (`UC-201 §7`)?**
   - (a) The controller, with recs-writing-plans, before it delegates the implementer.
   - (b) The implementer, as the first part of its prompt.
   - Recommendation: (a): the red cord at §6a stays in the skill that plans, and the implementer prompt stays as it is.
5. **Does working out the change (`UC-201 §3`) run in a delegated prompt?** It reads the change's records and some of the reification, the heaviest read of the flow.
   - (a) In the controller, with recs-writing-plans.
   - (b) In a planner prompt (candidate) that returns the epics.
   - Recommendation: (a) for now; (b) if a run shows the controller's context too heavy.
6. **Which skill settles what differs after a reification check fails (`UC-201 §11a1`)?**
   - (a) recs-brainstorming, as at `UC-203 §3`: it ends in a record change and hands off to `UC-201 §1`.
   - (b) recs-receiving-code-review.
   - Recommendation: (a), as drawn.

Also open: `UC-159` is carried in two skills, recs-brainstorming (`UC-203 §2`) and
recs-finding-the-change (`UC-202 §2`); one step each, so the draft writes it in
both rather than a skill of its own.
