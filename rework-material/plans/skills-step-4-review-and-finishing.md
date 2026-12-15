# Plan: step 4, review and finishing

Step 4 of the skills we ship (rework.org, "Reification", "The skills we ship",
2026-12-11: (4) review what was carried out): the review cluster of
`skills/skill-flow.dot` (lines 43–55; edges 62, 73–78, 83, 85–86). Its skills
reify the review of `UC-213: Reify a change in the system's reification
modalities` §8, merging at §9, the report at §10, the hand to the record
keeper at §11, and the version kept at `UC-214: Bring the reification up to
the standing records` §3b1, §5a1, §6. As minimal as can be. Run by
`recs-skills-executing-plans`, one skill at a time. This plan copies the form
of `skills-step-3-carrying-out.md`; the models are the done skills of steps
1–3 (e5417d2..6698402). The stale items are those
`rework-material/analysis/skills-map/map.md` lists under the four step 4
skills (its `UC-197 §4` is now `UC-213 §8`, its `§5`, `§6` are `§10`, `§11`,
its `UC-172 §5` is `UC-214 §6`), and those of
`rework-material/skills-analysis/recs-code-review.md` (c1–c3, c8, d1, e1–e5).

Departures from `recs-skills-writing-plans`, by the same rulings as step 3:
- The evals are left aside. Each change's check is a read-only reviewer,
  through `recs-skills-requesting-review`, that opens the cited sections with
  `./recs-db show ID` and measures the changed text against them. Sections 3,
  5 and 7 of the planning skill are empty here.
- Saved under `rework-material/plans/`.

Where an eval would go later: on a fixture repository with
`docs/trf/V/epic-1.md`, one story and two carried-out tasks: a review of a
task whose test asserts a refusal no UI record gives (`BR-237`: a finding,
citing it); a comment in prose (`ADR-182 §Decision`); a plan citing a record
since superseded (`ADR-194 §Consequences`: no finding, measured against the
successor); a decision no one record holds and no inference kept (`UC-213
§8b1`: reported apart); and finishing on two folders under docs/trf/ (the
report's inferences from both, `IO-174`, writer, fourth item; the version file
written only after the record keeper's checks, `UC-214 §6`). `evals/cases/`
holds none of these now.

The skill text cites no record (`ADR-179 §Decision`), names only invented
examples (`ADR-171 §Consequences`), Lending-library ones, Ola and Mara with no
pronoun, no harness's own tool (`ADR-135 §Decision`, `§Consequences`) and no
skill it loads, hands off to or is handed from but its own Announce
(`ADR-136 §Decision`). A dispatcher says what the dispatched subagent does,
and the subagent loads the skill whose description matches, as any load edge
(ruling "On the step 3 plan, (1) and (5)" (1)); the ruling of 2026-12-08 that
"the controller sends only which skill" is read the same way: the dispatch
says what the review is for, and names no skill. Each skill's citations go in
`docs/reification-skills-map.csv`, as `IO-170` gives.

Modality-neutral: the review, its reception and finishing serve a change in
any reification modality (`UC-213 §8`, `§9`), and say "the system's
reification modalities", "the checks", "version control", "revision".
recs-reviewing-code keeps the word "code" in its name, as ruled, and says
"code", "test", "skill" and "AGENTS.md" only where `UC-213 §8c`, `§8d`,
`ADR-182 §Decision` and `BR-237`–`BR-239` say them: it reviews whatever a
task's plan changed.

Words the text avoids, none a term: "spec", "spec compliance",
"implementer", "implementation", "controller", "feature", "workflow",
"catalog", "cataloged text", "Critical", "Important", "Minor", "ready to
merge", "PR", "branch" (but in the finishing skill's name), "human partner",
"user", "project", "record file", "sweep" (TRF-127), "realization",
"TodoWrite", "Task tool", "gh". It says "review", "finding" and "reviewer" as
plain words, never as terms, and what the records say: "the task's plan",
"epic", "user story", "task", "standing", "inference", "knowledge base",
"reification map", "version control", "revision", "version", "reification
check".

## Order, grouping, and the nodes of the flow

**What stays, merges or goes.**
- **recs-reviewing-code** comes in (ruling 2026-12-08, (c)): one skill, loaded
  by the read-only subagent the dispatcher sends, or by the agent itself
  where no subagent can be dispatched. It takes in all three reviews:
  spec-reviewer-prompt.md, code-quality-reviewer-prompt.md and
  recs-requesting-code-review/code-reviewer.md, and what of
  agents/recs-code-reviewer.md they lack (nearly nothing, recs-code-review.md
  c8, d1).
- **recs-requesting-code-review goes.** Once the reviewer loads its own
  skill, what remains of requesting is one sentence, in the one skill that
  dispatches: send a read-only subagent the plans and the two revisions. Its
  template moves into recs-reviewing-code; "when to review" is the
  carrying-out skills' (question 1); "act on feedback" is receiving's. With it
  go agents/recs-code-reviewer.md, its copy in .claude/agents/, and the
  agent in the packages (ruling 2026-12-08).
- **recs-receiving-code-review stays, rewritten short.** It is shared: the
  dispatcher in recs-subagent-driven-development takes the reviewer's
  findings with it, the agent carrying out the plan inline takes its own
  review's findings with it, and so does the agent given the record keeper's
  own word on the reification. It holds what both carrying-out ways would
  otherwise each restate: open the section each finding cites, fix only what
  the section bears out, route a decision no one record holds, and the code
  phrase for pushing back, which the record keeper kept (rework.org, "On the
  skills map, second pass" (11)).
- **recs-verification-before-completion goes.** What it holds that a record
  carries is `BR-241: Work is reported done only on checks run after its last
  change`, one sentence that recs-executing-plans (step 6) and
  recs-subagent-driven-development (step 4) already carry, and that finishing
  carries for the report's "Checked:" (`UC-213 §10`). Loading a skill of 172
  lines for one sentence every skill that reports already says costs the
  context `ADR-179 §Context` counts.
- **recs-finishing-a-development-branch stays, rewritten:** merging (`UC-213
  §9`), the report (`§10`, `UI-107`), the hand to the record keeper (`§11`),
  and the version kept (`UC-214 §6`, `§5a1`, and `§3b1`'s "continue at 6").
  Its name stays, as `ADR-178 §Decision` lists it.
- requesting and verification go only once a successor of `ADR-178` lists the
  prototype skills without them: its §Decision names both. That successor is
  owed already (ruling "On the step 3 plan" (6)); see the questions.

**One skill at a time,** in this order:

1. **recs-reviewing-code** (full plan below). New; the others rest on what it
   is given and what it reports, as step 3's recs-executing-plans let the
   implementer prompt go.
2. **recs-receiving-code-review.** It takes in what recs-reviewing-code
   reports; recs-subagent-driven-development and recs-executing-plans load
   it, so it is written before them.
3. **recs-subagent-driven-development and recs-executing-plans**, the review
   in each: the two reviewer prompts go; the review once per epic
   (question 1). One group: both carry out `UC-213 §8`, and the review sits
   at the same point of each.
4. **recs-finishing-a-development-branch.** Shares no text with 1–3, and may
   run in parallel with them if the foreman wants the time.
5. **The removals**, once `ADR-178`'s successor stands: recs-requesting-code-review
   (with code-reviewer.md), recs-verification-before-completion,
   agents/recs-code-reviewer.md and .claude/agents/recs-code-reviewer.md;
   packaging/build.mjs (the `contents` lines 58 and 61, `copy('agents')`, the
   agy block at 166–178); evals/providers/claude.js (`recsAgents`, the copy
   into `.claude/agents`) and evals/providers/claude.test.mjs (lines 25, 65,
   69, 73, 77, which assert the agent is offered); LICENSE lines 25–30; the
   skill list in README.md; the pairs in this repository's AGENTS.md, "Which
   skills to use"; the installed copies under .claude/skills/. Plans and
   docs/plans/ keep their words (`ADR-194 §Decision`). Last, as nothing may
   still load or dispatch what goes, and it waits on a record change.

Why not another cut. Receiving merged into the carrying-out skills would say
the same five sentences in two skills and leave the record keeper's code
phrase homeless. Requesting kept would be a skill loaded to say one sentence.
Verification merged into finishing alone would leave it loaded by nothing
else; the sentence is already where it acts.

## 1. Reading list (every skill of step 4)

1. `UC-213: Reify a change in the system's reification modalities`: §1 (a
   citation of a withdrawn record), §7, §8, §8b, §8b1, §8b1a, §8b1a1,
   §8b1a2, §8c, §8c1, §8d, §8d1 (what the review measures), §9, §10, §11,
   §11a, §11a1, Business rules. There is no §9a, §10a.
2. `UC-214: Bring the reification up to the standing records`: §1a1, §3b1,
   §5, §5a, §5a1, §5b1, §6; minimal and success guarantees
3. `BR-207`, `BR-235`, `BR-237`, `BR-238`, `BR-239`, `BR-240`, `BR-241`,
   with their examples
4. `IO-174: The files of a change's plans and inferences` (all of it: the
   report reads every file it names); `IO-171: A version file`;
   `ADR-151 §Decision, §Consequences: Pass each version as a string, to the
   nanosecond`; `ADR-201 §Decision`
5. `UI-107: The report that tells the record keeper a change is reified`;
   `SG-28: Citation`
6. `ADR-182 §Decision, §Consequences: A comment in code or a test is a
   citation and nothing else`; `ADR-184 §Context`; `ADR-194 §Decision,
   §Consequences: A plan keeps the citations it was written with`
7. `ADR-179 §Decision`, `IO-170: A reification map`
8. `UC-189: Answer a question the agent raises` (asked at `UC-213 §8b1a1`);
   `UC-188: Change the standing records` (no record changes in step 4's
   skills)
9. `ADR-178 §Decision, §Consequences`, `ADR-171 §Decision, §Consequences`,
   `ADR-135 §Decision, §Consequences`, `ADR-136 §Decision`, `ADR-198
   §Decision`, `BR-62`, `BR-195`, `BR-197`
10. Terms: `UL-148: Epic`, `UL-149: User story`, `UL-150: Task` (Record
    reification), `UL-71: Version`, `UL-118: System`, `UL-144: Record
    keeper`, `UL-110: Agent`, `UL-137: Reification`, `UL-120: Reification
    modality`, `UL-122: Knowledge base`, `UL-113: Reification map`,
    `UL-129: Citation`, `UL-133: Standing record`
11. The text taken in: skills/recs-subagent-driven-development/spec-reviewer-prompt.md,
    code-quality-reviewer-prompt.md, skills/recs-requesting-code-review/code-reviewer.md,
    agents/recs-code-reviewer.md; the analyses
    rework-material/skills-analysis/recs-code-review.md and
    reviewer-agent-or-skill.md

No record places a review, per task or per epic: `recs-db search review`
finds none in `UC-213` or any business rule. The review is how the prototype
serves the check of `UC-213 §8` (`ADR-178 §Consequences`); where it sits is
question 1.

## 2. recs-reviewing-code: the text changes, in the order the skill runs

Files `skills/recs-reviewing-code/SKILL.md` and
`skills/recs-reviewing-code/references/reporting-findings.md`, new. Each
change is one attempt, kept or reverted on its own.

| # | Where | Reifies | What the text states or guides |
|---|---|---|---|
| 1 | front matter `name`, `description` | `UC-213 §8`; `ADR-178 §Consequences`; ruling 2026-12-08 | "Use when the work carried out from a task's plan, or from an epic's plans, is to be reviewed against the records they cite, changing nothing — for systems that keep records as their source of truth." No word of subagents: the dispatched reviewer and the agent reviewing inline load it alike, and the flow holds which (`ADR-136 §Decision`). |
| 2 | title, Overview, "Announce at start" | `UC-213 §8`; `UC-188` (the record keeper's); `ADR-194 §Decision` | Review the work between two revisions of the system's version control against the standing records its plans cite. Change nothing: no file, no plan, no record, nothing in version control, and run no recs-db command that writes. The work ends once the findings are reported to the agent that asked for the review. "I'm using the recs-reviewing-code skill to review the work." |
| 3 | what it is given, what it reads | `UC-213 §8`; `IO-174` (epic, story, task) | Given two revisions and the paths of the plans under docs/trf/[version]/: a task's plan, or an epic's epic-n.md with its epic-n-story-m.md files and their tasks' plans. Read the difference between the two revisions and each file as it stands at the later one, from version control; never the working tree, where other work may be under way. Read the work, not a report of it. |
| 4 | opening the records | `BR-207`; `ADR-194 §Consequences`; `UC-213 §1` | Open each record the plans cite, and each record a citation in the changed lines names, with `recs-db show ID`. Only standing records count: where a plan cites a record that no longer stands, follow it with `recs-db lineage ID` to the one standing and measure against that; the plan's own citation is no finding, as a plan keeps its words. |
| 5 | the plan carried out | `UC-213 §7`, `§8`; `BR-240`; `IO-174` (done) | Each step carried out as written, none left out; nothing done that no step and no cited record asks for; no word of a plan changed but its front matter. |
| 6 | the work against the records | `UC-213 §8`; `BR-207` | The changed lines do what each cited section says, in each case it gives, its examples included; where a plan and a record disagree, the record decides, and the finding names both. |
| 7 | comments in code and tests | `ADR-182 §Decision`, `§Consequences`; `UC-213 §8c`, `§8c1`, `§1` | Each comment is a citation and nothing else, one to a line: of a standing record, by its record name and the section carrying the claim, the business rule where the claim rests on one; or of a heading the knowledge base holds, where the code performs a technical operation whose reason neither the code nor a record shows. A test's check message says what it asserts, the record it rests on cited on the line above. Any other comment, and a citation of a withdrawn record, is a finding. |
| 8 | tests | `BR-237`, `BR-238`, `BR-239`; prototype (`ADR-178 §Consequences`) | A test of what the system shows only where a UI record gives what it shows, asserting what the record gives, word for word; no test removed or made to assert less but where a record it cites was withdrawn; the tests' own fixtures and setup used, and extended, before any of a test's own; each test of behaviour, on real code rather than mocks. |
| 9 | skills and AGENTS.md | `UC-213 §8d`, `§8d1`; `ADR-179 §Decision`; `IO-170` | No citation in a changed line of a skill or the system's AGENTS.md; each record section the changed lines reify has its row in docs/reification-[modality]-map.csv as `IO-170` gives, and no row names lines the change moved. |
| 10 | inferences | `UC-213 §8b`, `§8b1`, `§8b1a`; `IO-174` (inferences; writer, first item) | Each decision the work made that no one record holds is in the inferences.md beside the plans, with the records put together to make it; where it is missing, that is a finding. A decision that neither one record nor records put together settle is reported apart, as such: asking the record keeper is the asking agent's (`§8b1a1`), never the reviewer's. |
| 11 | words | `ADR-198 §Decision`; `BR-62`; `BR-195`; `BR-197` | Names, messages, test names and comments say the system's terms, one per concept, and no word the record keeper has not agreed to. |
| 12 | reporting the findings | `SG-28`; prototype | Each finding gives the file and its lines, what departs, and the record and section it departs from, cited as AGENTS.md says to cite a record. A departure no record section bears is not a finding: report it apart, as change 10 does. Where nothing departs, say "No finding." No severity and no verdict on merging: the asking agent sends every finding the records bear out to be fixed, and the review runs again until it finds nothing; merging follows the last epic with no stop (`UC-213 §9`). `references/reporting-findings.md` shows one report, a Lending-library one: the renewal screen's test asserting a due date `EX-45: The renewal screen` does not give, and a refusal no UI record gives, reported apart. |
| 13 | Speak in the ubiquitous language | `ADR-198 §Decision`; `BR-62`; `BR-195`; `BR-197` | The paragraph the done skills carry, "in what you report", word for word where it can be. |
| 14 | `docs/reification-skills-map.csv` | `ADR-179 §Decision`; `IO-170` | One row per record section and the lines of SKILL.md or the references file that reify it; appended last, once the text settles; LF, `last` ≥ `first`. |
| 15 | `skills/skill-flow.dot` | `ADR-136 §Decision` | A node `recs-reviewing-code` in the review cluster, labelled `UC-213 §8 (BR-207, BR-237, BR-238, BR-239, BR-240), §8b1, §8c1, §8d1`, no longer dotted. The three note nodes stay until the skills delegating them change (groups 3 and 5); the edges move with group 3. |
| 16 | `.claude/skills/recs-reviewing-code/` | the install, as 087ffb5 and eb223fe did | Copied whole after review. |

What it keeps of the superpowers text (`ADR-178 §Consequences`): read-only,
on two frozen revisions, never the working tree; read the work, do not trust
a report of it; something left out, something extra, something misread; tests
of behaviour, not mocks; only what was asked for; each finding at a file and
its lines.

What goes as stale, with the record that makes it so:
- "Task tool (general-purpose)", "Task tool (recs-code-reviewer)",
  "Use template at …" (`ADR-135 §Consequences`; ruling 2026-12-08: no agent
  type, no filled template).
- The placeholders `[FULL TEXT of task requirements]`, `[FULL TEXT of the
  cited record sections]`, `{WHAT_WAS_IMPLEMENTED}`, `{DESCRIPTION}`, "What
  Implementer Claims They Built": the plan is a file (`IO-174`), the records
  are opened from the store (`BR-207`), and the dispatch sends only the plans
  and the revisions (ruling 2026-12-08).
- "Cataloged text … character-for-character", "Where the project catalogs
  exact user-facing text", the validator.ts example: the old categories
  (rework.org 2026-12-09, option (a)); `BR-237` holds what the system shows.
- "the project's comment rule — the one in its AGENTS.md or equivalent … it
  is the project's to set", "Each sentence is true of the code as committed",
  "No comment forecasts or reminisces": `ADR-182 §Decision` binds any
  system's code, and a comment holds a citation and nothing else.
- "Was any record file modified?", "No record file modified": records are
  in the store and change only through `UC-188` at the record keeper's word;
  a diff cannot show them.
- Critical / Important / Minor, "Ready to merge? Yes/No/With fixes",
  Strengths, Recommendations: nothing acts on them (change 12).
- "recommend plan updates" (agents/recs-code-reviewer.md): `ADR-194
  §Decision`.
- "The implementer finished suspiciously quickly": the reviewer reads the
  work, not the report (change 3); "project" (`UL-118`).

## 4. The checks (recs-reviewing-code)

One read-only reviewer per change, given this reading list, the diff of that
change and its row's sections. A change is kept when the reviewer finds no
sentence the cited section does not carry, and, from the reviews of the
earlier skills:
- no extension left out that the review measures: `§8b1` with `§8b1a` (change
  10), `§8c1` with its heading (change 7), `§8d1` (change 9); none added that
  `UC-213` lacks;
- no exit routed elsewhere than the use case sends it: findings go back to
  the agent that asked; a decision no one record holds is reported apart to
  that agent, never to the record keeper, and never settled by the reviewer;
  the reviewer fixes nothing;
- no word used as a term that no record defines (the avoided list);
  "review", "finding" as plain words; "task", "user story", "epic" only as
  `UL-148`–`UL-150` define them;
- "version control", "revision", never git, commit or SHA; no harness
  tool; no skill named but in the Announce; no record cited in the skill;
  Lending-library examples only, Ola and Mara with no pronoun;
- no sentence resting on a ruling no record carries: no severity and no
  merge verdict rest on `UC-213 §9` and the dispatcher's loop, not on a
  ruling; where the review sits (per task, per epic) is not this skill's to
  say (question 1);
- every sentence mapped (change 14).

Change 14 is checked by a reviewer that reads the rows against `IO-170`,
prints each row's `first`..`last` of its file, opens its section, and faults a
row whose lines do not reify it, a row off by a line, and a sentence with no
row. Last, one reviewer reads the whole skill against the flow's review
cluster and the edges into it (change 15), and reads the three files taken in
for anything they hold that a record carries and the skill dropped.

## 6. The writer

Gets the reading list, the three files taken in, the one change and the
reviewer's findings as record sections. Writes no record citation in the
skill and, last, the map rows. Opens records with `./recs-db show ID` from
`recs_db/`; runs no recs-db write command; changes nothing under `records/`.

## The others, in outline

Each takes a plan of its own in this form when its turn comes, with the same
departures, checks and writer; each ends with its map rows, its flow node and
its install, as changes 14–16 above.

### 2. recs-receiving-code-review

Reifies what happens to a finding at `UC-213 §8`: fixed where a standing
record bears it out (`BR-207`); a decision no one record holds inferred and
kept (`§8b1`, `IO-174`), else asked (`§8b1a1`, framed as AGENTS.md says,
`UC-189`), then back to 1 (`§8b1a2`); a fix reported done only on checks run
after it (`BR-241`); a word no record defines brought as candidates
(`BR-195`, `BR-197`). From 244 lines to about 25. Description: findings on
the reification come back, from a review or from the record keeper, before
acting on any. Announce: "I'm using the recs-receiving-code-review skill to
take the findings."

Keeps (prototype, `ADR-178 §Consequences`): read every finding before acting
on any; none acted on while one is unclear, as they may be related; no
performative agreement; push back with the record's section where it does
not bear the finding out; the code phrase for pushing back (rework.org, "On
the skills map, second pass" (11)).

Goes as stale: "explicit AGENTS.md violation" (no such rule; a system's
AGENTS.md is its own, `ADR-171 §Decision`); the ban on thanks and "ANY
gratitude expression" (the same ruling (11)); `ADR-12: One connection per
client` in the examples, the bundle ID and metrics examples (Lending-library
examples only, `ADR-171 §Consequences`); "your human partner", its "rules"
(`UL-144`; prototype guidance needs no attribution); "From External
Reviewers" against "From your human partner" (a finding is taken by the
record it cites, whoever gives it, `BR-207`); "goes to your human partner as a
proposed record change" (`UC-213 §8b1a1`, `§8b1a2`); "GitHub Thread Replies"
(`ADR-135 §Consequences`: no one tool's own means); the YAGNI grep and
implementation order (repeat "only what a record asks for", change 5 of
recs-reviewing-code); the old ubiquitous language block and its sweep phrase
(the done skills' paragraph; TRF-127); "project" (`UL-118`).

Flow: the node label `UC-213 §8 (BR-207, BR-241), §8b1, §8b1a1, §8b1a2`; load
edges in from recs-subagent-driven-development and from recs-executing-plans
(`UC-213 §8`), not from the cluster as a whole.

### 3. recs-subagent-driven-development and recs-executing-plans: what they change once recs-reviewing-code exists

recs-subagent-driven-development, step 3 now: "Have the task's work reviewed
by a read-only subagent … first with spec-reviewer-prompt.md, then with
code-quality-reviewer-prompt.md, each as it stands." Once recs-reviewing-code
and the new recs-receiving-code-review stand:
- **The dispatch.** Dispatch one fresh read-only subagent to review the work,
  telling it the paths of the plans, the revision noted before the work and
  the revision the last report gives, that it changes nothing, and that it
  reports its findings to you. It names no skill and no prompt file; the
  subagent loads recs-reviewing-code by its description. That brief holds what
  is the dispatcher's: the subagent asks the record keeper nothing and fixes
  nothing.
- **Where the review sits**, by question 1's answer: (a) after each task's
  checks pass, on that task's plan and revisions, and once more after the
  epic's last task, on epic-n.md, its story files and every task's plan, from
  the revision noted before the epic's first task to the last; or (b) only
  the second. The epic's last task is the last of the last user story in
  epic-n.md and its epic-n-story-m.md. The revision before the epic's first
  task is the one noted at its dispatch, or, picking the work up again, the
  previous epic's last task's front matter revision.
- **The findings.** Take them as findings are taken (it loads
  recs-receiving-code-review by its description). Send the subagent that
  carried out the task each finding the records bear out, to fix and report
  again as in step 1, its brief saying again that a decision no one record
  settles comes back to you and that the front matter is yours; the review
  runs again on the revision the new report gives, until it finds nothing.
  The findings of the epic's review, after its tasks are carried out, go to
  one fresh subagent dispatched with them and the epic's plans, under the
  same brief (prototype, `ADR-178 §Consequences`; `UC-213 §8` keeps no step
  for a fix, and a task's front matter keeps the revision it was carried out
  at, `IO-174`).
- **The front matter** is written after the task's last check, and its last
  review where (a) (ruling "On the step 3 plan" (3)).
- **Then** back to planning (back to 7, 6, 5), or on to merging where no
  epic is left (`§8`, `§9`), as now, the epic's review first where the task
  was its last.
- **Files:** spec-reviewer-prompt.md and code-quality-reviewer-prompt.md go,
  from skills/ and .claude/skills/.
- **Flow:** the two note nodes and their delegate edges go; one delegate edge
  to recs-reviewing-code at `UC-213 §8`; the load edges to
  recs-requesting-code-review and recs-verification-before-completion go
  (group 5 removes the nodes); the load edge to recs-receiving-code-review
  starts from this node alone; the node's label adds `BR-241`.
- **Map:** the rows of step 3 re-pointed to the lines that move.

recs-executing-plans, the inline way for a harness with no subagent (ruling
"On the skill flow" (3)): where the task was the epic's last (or, under (a),
after each task's checks), review the work yourself, changing nothing while
you review, on the same plans and revisions; take the findings, fix those
the records bear out, and run the checks again (`BR-241`), until the review
finds nothing. A dispatched subagent that loads it already stops before this,
as its brief leaves what comes after the task to the dispatcher (step 3,
skill 2). Flow: load edges from recs-executing-plans to recs-reviewing-code
and recs-receiving-code-review at `UC-213 §8`.

### 4. recs-finishing-a-development-branch

Reifies `UC-213 §9` (merge in the system's version control), `§10`
(`UI-107`, `BR-241`, `IO-174`, writer, fourth item), `§11` (the record keeper
runs the reification checks) and the routes of `§11a1`; `UC-214 §6`
(`IO-171`, `ADR-151 §Consequences`), `§5a1`, `§5b1`, `§1a1`, and `§3b1`'s
"continue at 6". From 256 lines to about 30. Description: no epic of the
change is left to carry out, or the reification already follows the records
at the version it is brought up to. Announce: "I'm using the
recs-finishing-a-development-branch skill to merge and report the change."

The process, in the order the records give:
1. Where the version comes handed on because nothing differs (`UC-214
   §3b1`), go to 6.
2. Where a record of the change is reified by no epic carried out (a task's
   plan still says `carried-out: false`, or a record of the change in no
   epic), leave every version file as it is and tell the record keeper the
   change is not reified (`UC-214 §5a1`).
3. Merge the reification of the change in the system's version control as
   its AGENTS.md says (`UC-213 §9`; `ADR-171 §Decision`: the base, whether it
   is pushed, and how, are the system's facts). Where the work went on in a
   worktree, merge it where it came from and remove the worktree; where it
   went on in place, it is already where it belongs (prototype; ruling "On the
   step 3 plan, (1) and (5)" (5)).
4. Run the checks the system's AGENTS.md gives on the merged result, after
   its last change (`BR-241`).
5. Give the report as `UI-107` gives, every citation as AGENTS.md says
   (`SG-28`): "Reified:", each epic and its user stories with their records
   from epics.md and each epic-n.md; "Checked:" with what the checks of 4
   gave; "Inferred:" for each inference of the inferences.md of every
   docs/trf/ folder the change passed through, from the first after the
   version kept to the one brought up to (`IO-174`, writer, fourth item), or
   "Inferred: nothing; one record settled each decision." (`UI-107 §1`); "For
   you to check:" with each reification check epics.md and the epic files
   give, one to a line. `references/the-report.md` copies `UI-107`'s
   Lending-library example.
6. The record keeper runs the reification checks (`UC-213 §11`). Where they
   find the reification wrong, settle with them what differs; they change the
   standing records with each decision that belongs in a record, and the work
   goes back to finding the change, the change now holding what differs
   (`§11a1`; the flow's red edge). Once they say the checks found it right,
   write in each reification modality's docs/reification-[modality].version
   the version the reification was brought up to (the one handed on, or the
   folder's, which `UC-214 §1a1`, `§5b1` already settled), on one line, as the
   records service gives it, all nine digits, ending in LF (`IO-171`;
   `ADR-151 §Consequences`), and record that change in version control on
   its own (`UC-214 §6`). The version is written only now: `UC-214 §6`
   follows the subfunction `UC-213` it calls at §5, which ends after §11, and
   the minimal guarantee keeps the version until the reification follows each
   record (inferred; no record change).

Keeps (prototype): checks on the merged result before the report; the
worktree removed only once merged.

Goes as stale: the four options, "Which option?", keep as-is, discard and its
typed confirmation (`UC-213 §9`: the agent merges; rework.org "The end of the
reification work": no stop for agreement); "Gate 2: findings raised", "A
branch is not finished with an unraised finding" (each decision no record
settles is asked when it is met, `§8b1a1`; each inference goes in the report,
`§10`); detecting the base branch and "confirm with the user", `gh pr
create`, Tim Pope's rules (the system's facts in its AGENTS.md, `ADR-171
§Decision`; `ADR-135`); the test commands list (`ADR-171 §Decision`); "Quick
Reference" and its contradiction with Step 5 (map.md, item 8); "Integration",
"Called by", "Pairs with" (`ADR-136 §Decision`); the old ubiquitous language
block and its sweep phrase; "user", "project" (`UL-144`, `UL-118`).

Flow: the node label `UC-213 §9, §10 (UI-107, BR-241, IO-174)\nUC-214 §3b1,
§5a1, §6 (IO-171)`, no longer a candidate; the edge from
recs-finding-the-change at `UC-214 §3b1` no longer dotted; the load edge to
recs-verification-before-completion goes (group 5); a hand-off edge from the
record keeper's checks back to this node at `UC-214 §6`.

Once all of step 4 is reviewed, and the record keeper finds the skills right,
this project's own docs/reification-skills.version (rework.org, 2026-12-12)
is written at their word, as `UC-214 §3a1` asks for the version where none is
kept; not before.

### 5. The removals

As the order above lists, once `ADR-178`'s successor stands. Where the record
keeper answers to keep recs-requesting-code-review or
recs-verification-before-completion, each takes a plan of its own instead:
requesting cut to the dispatch of group 3 (its stale items as map.md lists
them); verification cut to `BR-241` and the gate (its stale items: `recs-db
stale-citations`, cataloged text, "24 failure memories", "project").

## Questions for the record keeper

### 1. Where the review sits (framed)

The vision: "Every record keeper holds the whole truth of their system in
records that never contradict one another, each one short enough to read, and
the system they get back says what the records say."

We are in `UC-213 §8: Reify a change in the system's reification modalities`.
- §8: the agent carries out the plan, checking each step against the records
  it cites; back to 7 for the user story's next task, to 6 for the epic's
  next user story, and to 5 for the next epic.

The situation: the agent carries out the last task of an epic, a question
because no record places a review of the work, per task or per epic. Your
rulings sit in rework.org only: "On the skill flow" (2), "review across tasks
once per epic", with each task reviewed as step 3 does it; and "On the step 3
plan" (2), "step 4 replaces them with recs-reviewing-code and the review once
per epic", which reads as one review per epic in place of a review per task.

The words: `UL-148: Epic` (Record reification), `UL-150: Task` (Record
reification)

The rule: the work of an epic is reviewed against the records its plans cite
once its last task is carried out, before the next epic is taken up
(candidate). I take it to sit at `UC-213 §8` beside `BR-235: One epic, one
user story and one task at a time, in order`, as a business rule, as the
test-first rule went: a part of the prototype that must hold is raised as a
record change (`ADR-178 §Consequences`). I am unsure whether each task's work
is also reviewed on its own.

The one where the renewal epic's last task is carried out
Rule: The work of an epic is reviewed against the records its plans cite once
its last task is carried out (candidate).
Given the epic in which a borrower renews a loan, for `EX-13: Renew a loan`,
holds two user stories, of three tasks in all
  And the options are:
      (a) each task's work is reviewed once its checks pass, and the epic's
          work once more after its last task
      (b) only the epic's work is reviewed, once, after its last task
When the agent carries out the epic's third task, and its checks pass
Then (a) the agent has the third task's work reviewed, then the work of all
         three tasks, before the next epic is taken up
   | (b) the agent has the work of all three tasks reviewed, once, before the
         next epic is taken up; no task's work was reviewed on its own

Question: at the Then, (a) or (b)?

Recommendation: (b), with the candidate rule drafted through
recs-writing-records. Each task is already held by its own checks run after
its last change (`BR-241`); one review reads one epic's records and diff, one
review here where (a) runs four, and a finding still comes back before
the next epic rests on the work. (a) only if the record keeper wants a
finding caught before the next task of the same epic rests on it.

Also open: `ADR-178 §Decision` lists "requesting and receiving code review,
verification before completion" among the prototype skills, and this plan
drops requesting and verification and adds reviewing code; recommendation:
the successor of `ADR-178` already owed (ruling "On the step 3 plan" (6),
"reification" for "code") lists "reviewing code" in place of "requesting code
review" and drops "verification before completion", in one proposal; until it
stands, group 5 waits and both skills stay as they are.

## Decisions settled

The record keeper's rulings this plan rests on (rework.org):

1. Ruled 2026-12-08, (c): `recs-reviewing-code`, a skill of its own, which the
   dispatched general subagent loads itself; the controller sends only which
   skill, the two revisions and the plan or task (read as "which review", by
   "On the step 3 plan, (1) and (5)" (1) and `ADR-136 §Decision`); it takes
   in all three reviews; the agent copies and the packages' agent go.
   (Change 1–16; group 5.)
2. "On the skill flow" (2), (3): review across tasks once per epic;
   recs-executing-plans stays, the inline way. (Group 3; question 1.)
3. "On the step 3 plan" (2), (3), (6): step 4 replaces the two reviewer
   prompts with recs-reviewing-code and the review once per epic; the
   carried-out revision after the task's last check and review; `ADR-178`'s
   next successor. (Group 3; question 1; Also open.)
4. "On the skills map, second pass" (5), (11): what follows agreement in
   words no modality owns ("version control"); keep Announce and the code
   phrase for pushing back, drop the ban on thanks and "24 failure
   memories". (Groups 2, 4.)
5. "On the plan for recs-writing-records and the version" (4) and `ADR-201`:
   one docs/reification-[modality].version per reification modality.
   (Group 4.)
6. "The end of the reification work": no stop for agreement; the report
   lists each inference. (Group 4.)
