# Notes: code reification (rework.org, "The skills we ship" and the rulings under it, record keeper, 2026-12-11)

The rulings drafted: "The skills we ship", "On the skills map" (first and second pass: (4), (5), (8), (9)), "The order of the reification work", "On the tiers", "The end of the reification work". The analysis behind them: `rework-material/analysis/skills-map/map.md`.

Sixteen records: a bounded context, three terms, three use case successors, eight business rules and a UI record. No edge moves. Draft only: nothing was proposed.

## Second round (record keeper, 2026-12-11, rework.org "On the code reification draft")

Questions 1, 3 to 8 stand as drafted. Three changes, and nothing else:

- (2) "the checks the record keeper runs" becomes "reification checks" wherever it stood: `?uc-197` 4 and 5 ("each with the reification checks that verify it is reified correctly"), 10 ("and the reification checks the record keeper runs, as `?ui-report` gives"), 11 ("The record keeper runs the reification checks."), 11a ("A reification check finds the reification wrong:"), and `?ui-report`. "reification" in "reification checks" is left plain, unbracketed: by `BR-233: A word cites a term only where its definition could replace it`, "the work that makes a system do what its records say checks" does not read. The checks of `?br-checks-run` are the agent's own, not reification checks, and keep their words.
- (9) The red cord holds in planning too. `IO-162: The text of a use case` keys each extension to one step (extension-key = step-key and a letter), so one extension cannot cover 3 to 6. 3a holds the handling, as 8b does: "3a. Working out the change turns up a decision no one record holds: 3a1. The agent infers the decision from the records that, put together, settle it, and keeps the inference for its report; it goes on with the step that turned up the decision. 3a1a. Neither one record nor records put together settle it: 3a1a1. The agent asks the record keeper whether a record is missing, or a record is missing a section, an extension or a detail. 3a1a2. The record keeper changes the standing records with the answer; back to 1, keeping the steps already carried out." 4a, 5a and 6a ("Planning the epics", "Breaking the epic into user stories", "Breaking the user story into tasks" turns up a decision no one record holds) each "continue at 3a1". 8b is left as agreed.
- (10) `?ui-report`: "The report that tells the record keeper a change is reified", a first draft in the form of `IO-156: The text of a UI record`, cited from `?uc-197` 10. It gives what was reified, epic by epic and user story by user story with the records each reifies; how it was checked; each inference with the records put together to make it; and the reification checks. One condition, where no inference was made. Its citations follow `SG-28` (its one cites edge). Two library examples (EX-34, EX-13, EX-45). To iterate on: whether the epics and user stories are listed, the headings' words ("Reified", "Checked", "Inferred", "For you to check"), and whether each reification check names the epic or user story it verifies.

## New records

- `?code-reification`: Code reification (BC). "Gives the people who decide what a piece of software must do its code, built a piece at a time in the order that spares rework, and a way to check each piece." In the form of `IO-102: The title and text of a bounded context`: one sentence, whom it serves and what it gives them, no citation, no word a term defines, no other bounded context named.
- `?epic`: Epic, `?user-story`: User story, `?task`: Task (UL, each BELONGS_TO `?code-reification`), in the form of `IO-166: The text of a ubiquitous language record` (IO-166 is the standing successor of IO-149; it has none of its own). The drafted definition is (a) under "Questions" below.
- Business rules, each cited from the step of `?uc-197` that governs it (the steps are those of the successor):
  - `?br-structure-first` (steps 4, 5): "Work no end user sees comes before the work the end user sees that rests on it". From "The order of the reification work".
  - `?br-one-at-a-time` (5, 6, 7): "One epic, one user story and one task at a time, in order". From the same.
  - `?br-planned-when-started` (5, 6): "An epic or a user story is broken down only when work on it starts". From the same.
  - `?br-ui-test` (8): "No failing test of what the system shows without the UI record it asserts". From "On the skills map, second pass" (4).
  - Candidates from the skills' text (ruling (8): tests kept, fixtures reused, plans written, work verified, become business rules):
    - `?br-keep-tests` (8): "A test is removed or loosened only where a record it cites was withdrawn" (map.md question 8 (b); recs-test-driven-development, the implementer prompt, recs-finishing-a-development-branch gate 1).
    - `?br-reuse-setup` (8): "A test uses the tests' own fixtures and setup before adding its own" (recs-test-driven-development L418, the implementer prompt's "follow existing patterns", map.md question 8).
    - `?br-task-plan` (7): "A task's plan holds only its steps, each citing the records it reifies" (map.md question 6 (a): only what `UC-197 §3` and `ADR-194 §Decision` need; no How to Speak, Do Not Modify or Cataloged-Text section).
    - `?br-checks-run` (8, 10): "Work is reported done only on checks run after its last change" (recs-verification-before-completion item 1, "no claim without fresh evidence").

Every example is set in the lending library and names only the records of `docs/knowledge-base/each-made-up-record-an-example-names-has-one-identifier-one-title-and-one-category.org`, as `ADR-200 §Decision: Name only the knowledge base's made-up records in an example` gives: EX-34, EX-13, EX-16, EX-45, EX-4 with EXP-11, EX-12. Ola takes no pronoun.

## Where the tiers live, and why

In `?uc-197`, the successor of `UC-197: Reify a change in the system's reification modalities`, and not in `UC-172: Bring the reification up to the standing records` (the brief's draft) or a new subfunction.

- `BR-216: Behaviour two or more use cases share is a subfunction each calls`: `UC-172 §4` and `UC-174 §4: Reify a change to the system` both call `UC-197`. A change the record keeper settles under `UC-174` is ordered into epics, user stories and tasks exactly as one found under `UC-172 §3` is; put in `UC-172`, the tiers would either be missing from `UC-174` or written twice.
- "On the skills map" (1) gives the high-level planning `UC-172` and `UC-197 §1, §2`; with the tiers in `?uc-197`, steps 1 to 6 are that planning, step 7 is the per-task plan (recs-writing-plans) and step 8 carrying it out (the code skills).
- "On the skills map, second pass" (5) puts what follows the end (merge, push, the version) after `UC-197 §6`, so the end of the work is in `?uc-197` already, and a report of the whole change cannot come out of a use case run once per task.
- No new subfunction for a task: only `?uc-197` would call it, so `BR-216` does not ask for one, and a record more is a decision more to keep. "Carrying out a task" is `?uc-197` steps 7 and 8 with their extensions 8a, 8b, 8c, which are the old 3, 4, 4a, 4b, 4c.

So `?uc-172` keeps its steps; it changes only where it said the record keeper agrees (below). The steps of `?uc-197` are renumbered; no record and no skill cites a section of `UC-197` (`cited-by UC-197`: `UC-172` and `UC-174` at their step 4, both superseded here; the skills cite nothing, `ADR-179 §Decision`).

## Successors: the changed lines

Each is the standing text word for word but these lines.

`?uc-197` (UC-197):
- 3 to 11, new. 3: the agent works out what reifying each record of the change means, reading those records and only as much of the reification as it needs. 4: the plan for the whole change, its epics in order, which reify the change and bring each place found up to date, each with the checks the record keeper runs. 5: the next epic, broken into user stories in order, each with its checks. 6: the next user story, broken into tasks in order. 7 (the old 3, per task): "writes a plan for the next task, each step of it citing the records it reifies". 8 (the old 4) adds "; back to 7 for the user story's next task, to 6 for the epic's next user story, and to 5 for the next epic". 9: "merges the reification of the change in the system's version control". 10 (the old 5, widened): "a report of the reification and how it was checked, listing each inference it made, with the records it put together to make it, and the checks the record keeper runs". 11: "The record keeper runs the checks."
- Old 5 "shows the record keeper the reification and how it was checked" is folded into 10; old 6 "The record keeper agrees." and 6a "declines … the use case fails" are gone.
- 4a, 4c become 8a, 8c, their "back to 4" now "back to 8", otherwise word for word.
- 4b widened to 8b: "Carrying out the plan turns up a decision no one record holds: 8b1. The agent infers the decision from the records that, put together, settle it, and keeps the inference for its report; back to 8. 8b1a. Neither one record nor records put together settle it: 8b1a1. The agent asks the record keeper whether a record is missing, or a record is missing a section, an extension or a detail. 8b1a2. The record keeper changes the standing records with the answer; back to 1, keeping the steps already carried out." (8b1a2 is the old 4b2, "with it" now "with the answer".)
- 11a, new: "A check the record keeper runs finds the reification wrong: 11a1. The agent and the record keeper settle what differs, and the record keeper changes the standing records with each decision that belongs in a record; back to 1, the change now holding what differs, and keeping the steps already carried out." (Question 3.)
- Business rules: "- 3, 4: BR-207" becomes "- 7, 8: BR-207"; the eight new rules added at their steps.

`?uc-172` (UC-172):
- Minimal guarantee. Before: "… and the version the reification last followed is unchanged until the record keeper agrees to the reification." After: "… unchanged until the reification follows each record accepted or withdrawn after it."
- i5, new: "wants the work to stop only on a question that neither one record nor records put together settle." (The red cord, "On the tiers" (2). Not asked for in the brief; it can be dropped.)
- 4a, 4a1 ("The record keeper declines the reification … back to 3.") removed: declining is gone, and what replaces it is `?uc-197` 11a, which both callers share (`BR-216`).
- Step 4's call now names `?uc-197`. Step 5 (keep the version in AGENTS.md) stays here: question 4.

`?uc-174` (UC-174):
- i5, new, as in `?uc-172`.
- 4a, 4a1 ("The record keeper declines the reification: … settle what differs; back to 3.") removed, for the same reason.
- Step 4's call now names `?uc-197`.

Edges: each successor keeps every standing edge but those of the removed sections (`UC-172` 4a, 4a1, its call of `UC-188` among them; `UC-174` 4a, 4a1), with `UL-141` used from i5 and the call moved to `?uc-197`. The uses edges carried by a call's words (`UL-118`, `UL-120` from 2; `UL-137` from 4; `UL-144` from 3a1; `UL-133` from 3; in `?uc-197` `UL-144` from 8b1a1 and `UL-133` from 8b1a2, 11a1) are kept.

## Every record that said the record keeper agrees to the reification

Searched: every standing record's text, read from the service, for "agree", "declin", "how it was checked" and "checked against".

- `UC-197 §5, §6, §6a`: shows the reification; the record keeper agrees; declines and the use case fails. Changed: 10, 11, 11a.
- `UC-172`, Minimal guarantee: "unchanged until the record keeper agrees to the reification". Changed, as above.
- `UC-172 §4a, §4a1`: the record keeper declines the reification. Removed.
- `UC-174 §4a, §4a1`: the record keeper declines the reification. Removed.

Not changed: `UC-174`'s and `UC-172`'s success guarantees ("checked against them") still hold; `ADR-183: Ship the recs files as skills` and `UC-188`, `UC-194` and the rest speak of agreeing to record changes, not to the reification; `UC-196 §8` is agreement to AGENTS.md lines in kickstart, which is left out of this pass; `BC-9: Record reification` says "what they have agreed to" of the records.

## Reachability

A walk from every use case of level User goal or Summary that would stand (`?uc-172`, `?uc-174` and the ten standing ones), leaving out the edges to `UC-172`, `UC-174` and `UC-197`, reaches all sixteen records: `?uc-172` and `?uc-174` call `?uc-197`; `?uc-197` cites the eight rules and `?ui-report` and uses `?epic`, `?user-story` and `?task`; each term BELONGS_TO `?code-reification`. Every standing record an edge of the three superseded use cases named is still reached.

## Moves

None. `UC-197` is called by `UC-172` and `UC-174` only, both superseded here; nothing has an edge to `UC-172` or `UC-174`. check-moves: needed 0, held 0, missing 0, extra 0.

## Checks

- `timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/code-reification/proposal.org`: "needed 0 held 0 missing 0 extra 0".
- `./recs-db check form ../rework-material/drafts/code-reification/proposal.org`: "The change would be applied; nothing was written."

## Questions for the record keeper

1. The definitions (the recommended one is drafted).
   - Epic. (a) "A body of work within the reification of a whole change, one of those the plan for that change holds in order." (b) "One of the largest parts of the reification of a change, below the change itself." Recommendation (a): it says what sets an epic apart from a user story or a task, the plan for the whole change, without a list.
   - User story. (a) "A part of an epic that gives one stakeholder something of value. Its stakeholder is the end user, or the record keeper where no end user sees the work." (b) "A part of an epic that is of value on its own to the end user, or to the record keeper where the end user sees none of it." Recommendation (a): the definition is one sentence; the record keeper as stakeholder ("On the tiers" (3)) is the second sentence `IO-166` allows.
   - Task. (a) "A part of a user story small enough for one implementer to carry out from a plan of its own." (b) "The smallest part of a user story, one an implementer carries out." Recommendation (a): it ties a task to the per-task plan of step 7.
2. The word for the record keeper's "QA plan". The draft says "the checks the record keeper runs to verify that it is reified correctly" and "runs the checks". Candidates, each spelled like no term of Record reification or Code reification: (a) "reification checks", built on `UL-137: Reification` (Record reification); (b) "verification plan"; (c) "QA plan", the record keeper's own word. Recommendation (a), as AGENTS.md asks to build on an existing term first; the sweep of the agreed word then replaces the plain words in 4, 5, 10, 11, 11a.
3. What happens when the record keeper's checks find the reification wrong (`?uc-197` 11a). (a) Drafted: they settle what differs, the record keeper changes the records with each decision that belongs in one, and the work goes back to 1 with what differs added to the change, keeping the steps done, as 8b1a2 does. (b) What differs becomes one new epic; back to 5, skipping 1 to 4 (fewer tokens, but a record withdrawn at 11a1 would leave its citations unfound). (c) No extension: the use case ends at 11, and a finding starts a new run of `UC-174` or `UC-172`. Recommendation (a).
4. Where the version the reification last followed is kept. "On the skills map, second pass" (5) lists it after the end of `UC-197`. Moved into `?uc-197`, `UC-174` would keep it too, and wrongly: given Ola accepted `EX-12: A loan renews twice` at one version and nothing reified it, when Ola then reifies `EX-45: The renewal screen` through `UC-174`, keeping that later version would mark `EX-12` as reified. (a) Drafted: it stays at `?uc-172` 5, after `?uc-197` returns (so after the record keeper's checks), and the minimal guarantee says it is unchanged until the reification follows each record accepted or withdrawn after it. (b) In `?uc-197` after the merge, with an extension that keeps it only when the change holds every record accepted or withdrawn since it. Recommendation (a).
5. Verification as a step (drafted, `?uc-197` 11) or as a use case of its own the record keeper starts from the report ("the verification flow carries it out"). Recommendation: the step; a use case of its own is worth it only once its own steps exist.
6. Which candidate rules to keep (prefer few):
   - `?br-task-plan`: keep (map.md question 6 (a)); judge the wording.
   - `?br-keep-tests`: keep (map.md question 8 (b)); judge whether "changed to assert less" is the line.
   - `?br-checks-run`: keep; judge whether it is a decision or generic practice under `ADR-178 §Consequences`.
   - `?br-reuse-setup`: to judge. Ruling (8) makes it a record; map.md classed it generic practice (d). Recommendation: keep, since ruled, or drop to prototype skill text.
   - Not drafted: "the whole test suite passes before a merge" (folded into `?br-checks-run`); a plan's location, header and step size (prototype under `ADR-178`); the commit convention and check commands (the system's AGENTS.md, ruling (2)).
7. `?br-structure-first`: the ruling says structure "generally" comes first. Drafted as "before the work the end user sees that rests on it", so where none rests on it the agent may order either (example 2). The alternative is the plain "always first". Recommendation: as drafted.

Also open:
- Epic, User story and Task are terms of Code reification, and `?uc-197` uses them for every reification modality, skill text included.
- `ADR-135: Write the skill text once, in words no harness owns` says "keep a task list", a harness's to-do list, not a Task; no sentence is invalidated (`BR-233`), but a reader may read one for the other.
- "push" (ruling (5)) is folded into "merges … in the system's version control".
- The report of step 10 has no UI record yet; one may follow, as `UI-104` gives step 2's reply.
- Inference is drafted only where carrying out the plan turns up a decision (8b); planning (3 to 6) may turn one up too.
- No `#+PROPOSAL` line: the proposal has no TRF number.
