# Plan: step 3, carrying out the plan

Step 3 of the skills we ship (rework.org, "Reification", "The skills we ship",
2026-12-11: (3) carry out the plan): the carrying-out cluster of
`skills/skill-flow.dot` (lines 31–43; edges 67–93). Its skills reify
`UC-213: Reify a change in the system's reification modalities` §8 and every
extension of it, with the business rules §8 cites. As minimal as can be. Run
by `recs-skills-executing-plans`, one skill at a time. The models are the
four plans before it (`skills-step-1-*.md`, `skills-step-2-*.md`) and what
came of them (e5417d2..eb910bb); this plan copies the form of
`skills-step-2-writing-plans.md`. The stale items are those
`rework-material/analysis/skills-map/map.md` lists under the five step 3
skills; its `UC-197` is now `UC-213` (its §4 is §8, §4a1 is §8a1, §4b1 is
§8b1a1, §4c1 is §8c1).

Departures from `recs-skills-writing-plans`, by the same rulings:
- The evals are left aside. Each change's check is a read-only reviewer,
  through `recs-skills-requesting-review`, that opens the cited sections with
  `./recs-db show ID` and measures the changed text against them. Sections 3,
  5 and 7 of the planning skill are empty here.
- Saved under `rework-material/plans/`.

Where an eval would go later: one case per exit of `UC-213 §8` on a fixture
repository holding `docs/trf/V/epic-1-story-1-task-1.md` with
`carried-out: false`: a check that fails (`§8a1`: the cause found before the
change); a decision two records settle put together (`§8b1`: inferred, added
to `inferences.md`, no question) and one none settles (`§8b1a1`: asked, the
work stops); a step whose code waits on a timer with no heading in the
knowledge base (`§8c1a1`); a step changing a skill (`§8d1`: a map row, no
citation in the line); the task done (`BR-241`; the front matter carries the
revision). `evals/cases/` holds none of these now.

The skill text cites no record (`ADR-179 §Decision`), names only invented
examples (`ADR-171 §Consequences`), Lending-library ones, no harness's own
tool (`ADR-135 §Decision`, `§Consequences`) and no skill it hands off to or
is handed from (`ADR-136 §Decision`: the flow holds the edges in, from the
task's plan at `UC-213 §8`; out, back to 7, 6 and 5, to merging at `§9`, and
the red cord at `§8b1a2`). Each skill's citations go in
`docs/reification-skills-map.csv`, as `IO-170` gives.

Modality-neutral where the skill carries out a plan in any reification
modality (`UC-213 §8`: "in the system's reification modalities";
rework.org, "On the skills map, second pass" (5)): recs-executing-plans and
recs-subagent-driven-development say "the system's reification
modalities", "the checks", "version control", and say "code", "test",
"skill" or "AGENTS.md" only where a record says it (`UC-213 §8c`, `§8d`;
`ADR-182 §Decision`). recs-test-driven-development, recs-systematic-debugging
and recs-using-git-worktrees are code and git prototypes by
`ADR-178 §Decision`, and own those words.

Words the text avoids, none a term: "implementation plan", "spec",
"controller", "batch", "feature", "workflow", "catalog", "cataloged text",
"blocker", "human partner", "user" (for the record keeper), "project" (for
the system), "record file", "sweep" (retired, TRF-127), "realization",
"TodoWrite", "Task tool". It says what the records say: "the task's plan",
"task", "user story", "epic", "the change", "standing", "inference",
"knowledge base", "reification map", "version control", "revision".

## Order, grouping, and the nodes of the flow

**One skill at a time, as before,** in this order:

1. **recs-executing-plans** (full plan below). It is the one node that
   carries the whole of `UC-213 §8` and every extension inline (`§8a1`,
   `§8a1a1`, `§8b1`, `§8b1a1`, `§8b1a2`, `§8c1`, `§8c1a1`, `§8d1`), so it
   settles the words for carrying out a task's plan that the other four
   either load or leave alone. It is also the smallest (101 lines) and the
   stalest relative to its size (batches, stops for feedback, "record
   files"). Written first, it lets the second skill shrink to delegation
   (Q1).
2. **recs-subagent-driven-development with implementer-prompt.md.** One cut,
   as the prompt is what it delegates. The two reviewer prompts are not
   step 3's: the flow already draws them in step 4's `recs-reviewing-code`
   cluster (ruling 2026-12-08), and they are rewritten there (Q2).
3. **recs-test-driven-development with testing-anti-patterns.md.** The three
   test rules of `UC-213 §8` (`BR-237`, `BR-238`, `BR-239`) and the test half
   of `ADR-182 §Decision`.
4. **recs-systematic-debugging with its four reference files.** `UC-213 §8a1`,
   `§8a1a1`.
5. **recs-using-git-worktrees.** No use case step: `ADR-178` alone, with the
   system's facts from AGENTS.md (`ADR-171 §Decision`). Last, as it changes
   least and nothing rests on its words.

Why not another cut. 3, 4 and 5 share no text with one another and may be
run in parallel once 1 is done, if the foreman wants the time; each still
gets its own review, as each review so far has caught what changed the next
plan. 2 waits on 1 under Q1 (a), as its prompt then points at what 1 says.

**The nodes.** All five stay; none merges, none goes:
- recs-executing-plans and recs-subagent-driven-development stay two skills:
  the ruling "On the skill flow" (3) keeps recs-executing-plans as the
  inline way for a harness with no subagents, and `ADR-178 §Decision` lists
  both; merging them would take a successor of `ADR-178`, which no gain here
  justifies.
- recs-test-driven-development, recs-systematic-debugging and
  recs-using-git-worktrees are step 3's: each is loaded while a task's plan
  is carried out (the flow's edges at `UC-213 §8`, `§8a1`, `ADR-178`).
- implementer-prompt.md stays, cut to a few lines under Q1 (a).
- spec-reviewer-prompt.md, code-quality-reviewer-prompt.md: step 4 (Q2).
- The reference files (testing-anti-patterns.md, root-cause-tracing.md,
  defense-in-depth.md, condition-based-waiting.md and its example,
  find-polluter.sh) stay as prototype; they are read, not delegated, and the
  flow does not draw them (`ADR-136 §Decision`).

## 1. Reading list (every skill of step 3)

1. `UC-213: Reify a change in the system's reification modalities`: §7
   (what is handed on), §8, §8a, §8a1, §8a1a, §8a1a1, §8b, §8b1, §8b1a,
   §8b1a1, §8b1a2, §8c, §8c1, §8c1a, §8c1a1, §8d, §8d1, §9 (where the work
   goes when no epic is left), Business rules; §3a1a2, §11a1 (read to keep
   out of them). There is no §8a1a1a, §8b1a1a or §8d1a.
2. `BR-237`, `BR-238`, `BR-239`, `BR-241`, `BR-207`, `BR-235`, `BR-240`, with
   their examples
3. `IO-174: The files of a change's plans and inferences`: task, done,
   revision, inferences, the writer's first and second items
4. `ADR-182 §Decision, §Consequences: A comment in code or a test is a
   citation and nothing else`; `ADR-184 §Context: Write the knowledge base in
   org`; `UC-151 §1, §2: Add a fact to the knowledge base`
5. `ADR-179 §Decision`, `IO-170: A reification map`
6. `UC-189: Answer a question the agent raises` §1–§9, §9a1 (asked at
   `UC-213 §8b1a1`, framed as AGENTS.md says); `BR-219`
7. `ADR-178 §Decision, §Consequences`, `ADR-171 §Decision, §Consequences`,
   `ADR-135 §Decision, §Consequences`, `ADR-136 §Decision`,
   `ADR-194 §Decision`, `ADR-198 §Decision`, `ADR-200 §Decision`
8. `BR-62`, `BR-195`, `BR-197` (the ubiquitous language paragraph)
9. Terms: `UL-150: Task`, `UL-149: User story`, `UL-148: Epic` (Record
   reification), `UL-118: System`, `UL-144: Record keeper`,
   `UL-137: Reification`, `UL-120: Reification modality`,
   `UL-122: Knowledge base`, `UL-113: Reification map`,
   `UL-129: Citation`, `UL-133: Standing record`, `UL-103: Record change`

## 2. recs-executing-plans: the text changes, in the order the skill runs

File `skills/recs-executing-plans/SKILL.md`, rewritten whole. Each change is
one attempt, kept or reverted on its own. Written as Q1 (a) recommends;
under (b), change 1 drops its second clause and change 10 keeps its last
sentence for the inline way only.

| # | Where | Reifies | What the text states or guides |
|---|---|---|---|
| 1 | front matter `name`, `description` | `UC-213 §7`, `§8`; `UL-150`; `UL-118`; Q1 | Loaded when the next task's plan is written and is to be carried out where no subagent is dispatched for it, or by a subagent dispatched to carry out one task's plan; "for systems that keep records as their source of truth". |
| 2 | title, Overview, "Announce at start" | `UC-213 §8`; `ADR-194 §Decision`; `UC-188` (the record keeper's) | Carry out one task's plan in the system's reification modalities, step by step, checking each step against the records it cites. Change no record, and no word of the plan but its front matter. The work ends once the task is carried out, and goes on to planning what comes next. "I'm using the recs-executing-plans skill to carry out the task's plan." |
| 3 | reading the task's plan | `IO-174` (task, done); `BR-235`; `BR-207`; `UC-213 §8` | The plan is docs/trf/[version]/epic-n-story-m-task-k.md, the task planned last, whose front matter says `carried-out: false`. Open each record its steps cite with `recs-db show ID`; only standing records count: a proposed record decides nothing. |
| 4 | carrying out each step | `UC-213 §8`; `ADR-171 §Decision`; `BR-235` | Each step in order, as it is written, in the reification modality it changes; check it against the records it cites with the system's checks for that modality, as the system's AGENTS.md gives them; record the work in the system's version control as its AGENTS.md says. One task at a time: nothing of the next task before this one is carried out. |
| 5 | a step that changes code or a test | `UC-213 §8c`, `§8c1`; `ADR-182 §Decision` | Each comment is a citation and nothing else, one to a line: of a record, by its record name and the section carrying the claim, the business rule where the claim rests on one; or of a heading of the knowledge base, where the code performs a technical operation whose reason neither the code nor any record shows. No comment restates what it cites. A comment in a step of the plan is held to the same rule, not copied as written. |
| 6 | no heading establishes the reason | `UC-213 §8c1a`, `§8c1a1`; `ADR-182 §Consequences`; `UC-151 §1`, `§2`; `ADR-184 §Context` | Establish the reason, by a run or from a source, and add it to the knowledge base, with where it came from and, where it can be run, the code that shows it and its output; then cite its heading. |
| 7 | a check fails | `UC-213 §8a`, `§8a1`, `§8a1a`, `§8a1a1`; `UC-151` | Find the cause before changing the reification, then go on with the step. Where finding it takes a run to establish a fact about the system's subject or its tools, add the fact to the knowledge base as in change 6, then go on finding the cause. |
| 8 | a decision no one record holds (the red cord) | `UC-213 §8b`, `§8b1`, `§8b1a`, `§8b1a1`, `§8b1a2`; `IO-174` (inferences; writer, first item); `UC-189 §8`, `§9a1`; `BR-219`; `BR-207` | Infer it from the records that, put together, settle it; add the inference, with those records, to inferences.md after those kept before; go on with the step. Only where neither one record nor records put together settle it: ask the record keeper whether a record is missing, or a record is missing a section, an extension or a detail, framed as AGENTS.md says, and wait, acting on nothing the question leaves to them; where the answer needs a record change, say so. The record keeper changes the standing records with the answer, and the work goes back to finding each place in the reification that cites a withdrawn record or says a term the change superseded, the change now holding that record change, keeping the steps already carried out. |
| 9 | a step that changes a skill or AGENTS.md | `UC-213 §8d`, `§8d1`; `ADR-179 §Decision`; `IO-170` | Keep the citations of what the changed lines reify in docs/reification-[modality]-map.csv of the modality they are in, and none in the lines: one row per record section and the lines of one file, `record,section,file,first,last`, the section empty for a whole record, the path from the repository's root, lines counted from 1, both ends included; change or remove each row a change moves. |
| 10 | the task carried out | `BR-241`; `IO-174` (done, revision; writer, second item); `UC-213 §8`, `§9`; `BR-235`; Q1, Q3 (Also open) | Report the task done only on checks run after its last change, and show what they gave. Then replace `false` in the plan's front matter with the revision of version control the task was carried out at, leaving the rest of the plan as written, and record that change in version control on its own. The work goes back to planning: the user story's next task, the epic's next user story, or the next epic; where no epic is left, it goes on to merging the reification of the change. Where a subagent was dispatched for the task, it reports and stops before the front matter: the rest is the dispatcher's. |
| 11 | Speak in the ubiquitous language | `ADR-198 §Decision`; `BR-62`; `BR-195`; `BR-197`; `UC-189 §3b1` | The paragraph the done skills carry, with "in the names you give in the system" (a step names things in the reification), word for word where it can be. |
| 12 | `docs/reification-skills-map.csv` | `ADR-179 §Decision`; `UC-213 §8d1`; `IO-170` | One row per record section and the lines of SKILL.md that reify it; the old file has none to remove; appended last, once the text settles; LF, `last` ≥ `first`. |
| 13 | `skills/skill-flow.dot` | `ADR-136 §Decision` | The recs-executing-plans node lists `UC-213 §8, §8a1, §8a1a1 (UC-151), §8b1, §8b1a1, §8c1, §8c1a1 (UC-151), §8d1` and `UC-189 §8, §9a1`; `kb=true`/`peripheries=2` stay. Edges unchanged: the red edge and the edge to merging already leave the cluster (`ltail`). The implementer's edges move with skill 2. |
| 14 | `.claude/skills/recs-executing-plans/` | the install, as 087ffb5 and eb223fe did | Copied whole after review; its "Temporary: where the records are" section goes. |

What it keeps of the superpowers text (`ADR-178 §Consequences`: how it
serves the steps stands in no record): the announce line (ruling "On the
skills map, second pass" (11)); following each step as written; not skipping
a check.

What goes as stale, with the record that makes it so:
- Batches of three, "Ready for feedback", waiting between batches (L10–12,
  L26–44, L99): `UC-213 §8` goes back to 7, 6 or 5 with no stop, and
  `§9`–`§10` hold no agreement step (rework.org, "The end of the reification
  work").
- Reviewing the plan critically and raising concerns before starting
  (L19–23, L94): a decision the plan leaves open is `UC-213 §8b`'s, inferred
  first (`§8b1`), asked only where none settles (`§8b1a1`, `BR-219`).
- "User workflows, features, message catalog entries" (L21, L55): the old
  categories, which no record speaks of (rework.org 2026-12-09, option (a);
  `DD-44`).
- "Create TodoWrite", "mark as in_progress" (L23, L29–32): `ADR-135
  §Consequences`.
- "REQUIRED SUB-SKILL: Use recs-finishing-a-development-branch" (L46–51),
  "Reference skills when plan says to" (L98): `ADR-136 §Decision`; the exit
  is "on to merging" (`UC-213 §9`).
- "Records Are Not Tasks", "record files" (L53–57, L101): records are read
  through recs-db and changed only through `UC-188: Change the standing
  records`; a needed record change is `UC-213 §8b1a1`, `§8b1a2`.
- "STOP executing immediately when … test fails" (L61–68): a failing check is
  `UC-213 §8a1` (find the cause), not a stop; only `§8b1a` stops.
- "Return to Review when partner updates the plan" (L85–91): a plan keeps its
  words (`ADR-194 §Decision`); a record change goes back to 1 (`§8b1a2`).
- "then sweep the agreed word everywhere in one pass" (L75): TRF-127 retired
  the sweep; "project" (L72): `UL-118`; "human partner": `UL-144`.
- "Remember" (L93–101): repeats the text.

## 4. The checks (recs-executing-plans)

One read-only reviewer per change, given this reading list, the diff of that
change and its row's sections. A change is kept when the reviewer finds no
sentence the cited section does not carry, and, from the reviews of the
earlier skills:
- no extension left out: `§8a1` with `§8a1a1`; `§8b1` with `§8b1a1` and
  `§8b1a2`; `§8c1` with `§8c1a1`; `§8d1`; none added where `UC-213` has none;
- no exit routed elsewhere than the use case sends it: a failed check goes
  back to the step once its cause is found (`§8a1`), a fact found on the way
  back to finding the cause (`§8a1a1`); an inference back to the step
  (`§8b1`), never to the record keeper; an unsettled decision back to 1, to
  finding the places, not to brainstorming nor to this skill's start
  (`§8b1a2`); a reason added back to citing it (`§8c1a1`); a carried-out task
  back to 7, 6 or 5, and on to merging only where no epic is left (`§8`,
  `§9`);
- no word used as a term that no record defines (the avoided list); "task",
  "user story", "epic" only as `UL-148`–`UL-150` define them;
- no modality's own word but "code" and "test" in changes 5–7 and "skill"
  and "AGENTS.md" in change 9, where `UC-213 §8c`, `§8d` and `ADR-182` say
  them; "version control", never git or commit; no hand-off named, no harness
  tool, no record cited in the skill; Lending-library examples only, if any;
- no sentence resting on a ruling no record carries: change 1's second
  clause and change 10's last sentence wait on Q1; change 10's recording the
  front matter on its own is the inference Q3 names.

Change 12 is checked by a reviewer that reads the rows against `IO-170`,
prints each row's `first`..`last` of its file, opens its section, and faults
a row whose lines do not reify it, a row off by a line, and a sentence with
no row. Last, one reviewer reads the whole skill against the flow's
carrying-out cluster and its edges in and out (change 13).

## 6. The writer

Gets the reading list, the current text, the one change and the reviewer's
findings as record sections. Writes no record citation in the skill and,
last, the map rows. Opens records with `./recs-db show ID` from `recs_db/`;
runs no recs-db write command; changes nothing under `records/`.

## The other four, in outline

Each takes a plan of its own in this form when its turn comes, with the same
departures, checks and writer; each ends with its map rows, its flow node and
its install, as changes 12–14 above.

### 2. recs-subagent-driven-development, with implementer-prompt.md

Reifies `UC-213 §8` (one subagent per task, the loops back to 7, 6, 5,
§9 when no epic is left), `§8b1a1`, `§8b1a2` (the questions come back to the
agent that dispatched), `BR-235`, `BR-241`, `IO-174` (the front matter).
SKILL.md, from 267 lines to about 30:
- description: the next task's plan is written and a subagent can be
  dispatched to carry it out; announce "I'm using the
  recs-subagent-driven-development skill to carry out the task's plan.";
- dispatch one fresh subagent for the task with implementer-prompt.md, never
  two at once (`BR-235`); answer what it asks from the records first
  (`§8b1`); where it reports a decision none settles, ask the record keeper,
  framed as AGENTS.md says, and wait (`§8b1a1`, `BR-219`), then back to 1
  (`§8b1a2`);
- have the task's work reviewed by a read-only subagent on its revisions,
  the same implementer fixing each finding and the review run again until
  none is left (prototype, `ADR-178 §Consequences`; the reviewer is step 4's,
  Q2);
- then replace `carried-out: false` with the revision, as change 10 of
  recs-executing-plans, and go back to planning, or on to merging.

implementer-prompt.md, under Q1 (a), about ten lines: the path of the task's
plan, the folder to work in, that it carries out that one plan (the load of
the carrying-out skill follows from that skill's description), and the
report: what changed, the checks run after the last change and what they
gave (`BR-241`), the revisions, each inference added, and any decision no
record settles, where it stopped. Under (b), the prompt states changes 3–9
of recs-executing-plans itself.

Keeps (prototype): a fresh subagent per task; reviewers read-only on frozen
revisions; a finding fixed by the subagent, not by hand; never moving on with
a finding open. Goes as stale: "One writer per worktree" and the git index
reasoning (rework.org 2026-12-08, the one-writer rule dropped; one task at a
time is `BR-235`'s); both dot graphs, the example workflow, Advantages and
Integration (`ADR-136 §Decision`; the example is no Lending-library one,
`ADR-171 §Consequences`); TodoWrite, "Task tool (general-purpose)",
"Task tool (recs-code-reviewer)" (`ADR-135`); "user workflows … features …
catalog", "close enough on cataloged text" (the old categories; `BR-237`
holds what the system shows); "Make subagent read plan file (provide full
text instead)" (the task's plan is a file, `IO-174`); "Tim Pope's rules"
(a system fact in AGENTS.md, `ADR-171 §Decision`); "the comment rule in its
AGENTS.md or equivalent", "comments cite records only" (`ADR-182 §Decision`
holds the rule, knowledge base headings included); "Do not modify a record
file" (`UC-188`); "Ask them now … Don't guess" (`§8b1`: infer first); the
final reviewer for the entire implementation (ruling "On the skill flow" (2):
once per epic, step 4's); the sweep phrase.

Flow: the implementer node becomes `UC-213 §8`; a load edge from it to
recs-executing-plans at `UC-213 §8` (Q1 (a)), and its edges to
recs-test-driven-development and recs-systematic-debugging go, as
recs-executing-plans already holds them; the recs-subagent-driven-development
node adds `§8b1a1` and `IO-174`.

### 3. recs-test-driven-development, with testing-anti-patterns.md

Reifies the check of `UC-213 §8` where a step changes code: `BR-237`,
`BR-238`, `BR-239`, `ADR-182 §Decision` (a test's check message says what it
asserts; the record it rests on is cited on a line above it). From 442 lines
to about 150. Description: a step of a task's plan changes code, before the
code is written.

Keeps (prototype, `ADR-178 §Consequences`): the iron law, red, verify red,
green, verify green, refactor; good tests; why order matters; the
rationalizations and red flags, trimmed of repeats; testing-anti-patterns.md
whole, "your human partner's correction" made the record keeper's.

Adds: `BR-237` (a failing test of what the system shows only where a UI record
gives it, asserting what it gives; where none does, no test, and the question
of `§8b1a1`); `BR-238` (a test is removed or made to assert less only where a
record it cites was withdrawn; a test that fails after the task's change is
not loosened, its cause is found); `BR-239` (the tests' fixtures and setup,
extended, before any of the test's own).

Goes as stale: "The Record Is the Red Phase", the MSG-4 example, "cataloged
text" in the iron law, the checklist and the final rule (the old categories;
`BR-237` replaces them); test names ending "(MSG-3)" (`ADR-182 §Decision`);
section-header comments citing "workflow steps" (`ADR-182 §Decision`: one
citation to a line, of a record section); "Record and code disagree on
wording … propose (recs-writing-records)" (`ADR-136 §Decision`; it is
`§8b1a1`); "Test setup huge: extract helpers" as the first answer
(`BR-239`); the retry, email and refund examples (Lending-library examples
only: a renewal's due date, a third renewal refused, as `BR-237`–`BR-239`
give); "your human partner" (`UL-144`); "project" (`UL-118`); the sweep
phrase.

### 4. recs-systematic-debugging, with its reference files

Reifies `UC-213 §8a1` (the cause found before the reification changes) and
`§8a1a1` (a fact that took a run goes into the knowledge base, `UC-151 §1`,
`§2`); `BR-238 §2` (the failing test is not loosened while its cause is
found). From 314 lines to about 120. Description: a check fails while a
task's plan is carried out (Q4).

Keeps (prototype): the iron law; the four phases; three failed fixes means
question the design; the reference files.

Adds: the knowledge base paragraph (`§8a1a1`); where the cause is a decision
no record settles, the red cord of recs-executing-plans' change 8, routed as
`§8b1a1`, `§8b1a2` route it.

Goes as stale: "A 'bug' may be code disagreeing with a record – then the
remedy starts at the record, with the record keeper" (L72–77: code that
disagrees with a standing record is brought to it, `UC-213 §8`; only a
decision no record settles goes to the record keeper, `§8b1a1`); the
`ADR-12: One connection per client` example (`ADR-200 §Decision`, a
Lending-library made-up record); "your human partner's Signals" and
"Real-World Impact" (superpowers residue, rework.org "On the skills map,
second pass" (11)); "Use the recs-test-driven-development skill", "Related
skills" (`ADR-136 §Decision`); condition-based-waiting.md's "Comment
explaining WHY" (`// 200ms = 2 ticks…`; `ADR-182 §Decision`, `UC-213 §8c1`:
cite the knowledge base heading); "project", "human partner"; the sweep
phrase.

### 5. recs-using-git-worktrees

No use case step; `ADR-178 §Decision` names it, and `ADR-171 §Decision` puts
the worktree folder, the setup and the check commands in the system's
AGENTS.md (rework.org, "On the skills map" (2)). From 247 lines to about 50.
Description: before the first task of a change is carried out, where its work
needs a workspace of its own.

Keeps (prototype): an existing folder first, then AGENTS.md, then ask; the
folder checked to be ignored by version control before it is used; the
baseline checks run before any work, and a failing baseline reported before
going on; the warning that a package linked by path may test the original
checkout.

Goes as stale: the per-language setup and test commands (`ADR-171
§Decision`: the system's facts are in its AGENTS.md); "Ask User" (`UL-144`);
"project" (`UL-118`); "ready to implement auth feature" (a Lending-library
example); "Integration", "Pairs with" (`ADR-136 §Decision`); the sweep
phrase. Where AGENTS.md names no folder or setup: Q5.

## Decisions open

Q1, framed for the record keeper:

The vision: "the system they get back says what the records say."

We are in `UC-213 §8: Reify a change in the system's reification modalities`.
- §8: the agent carries out the plan in the system's reification modalities, checking each step against the records it cites; back to 7, 6 or 5
- §8a1, §8b1, §8b1a1, §8c1, §8d1: what the agent does when a check fails, a decision no record holds, code whose reason no record shows, a changed skill or AGENTS.md

The situation: the flow keeps two ways to carry out a task's plan, "one of"
recs-subagent-driven-development, which delegates implementer-prompt.md, and
recs-executing-plans, the inline way for a harness with no subagents (ruling
"On the skill flow" (3)). Both must say what `UC-213 §8` and its seven
extensions say. A question because no record says how a prototype skill
serves the steps (`ADR-178 §Consequences: Code reification skills are a
prototype adapted from superpowers`: "how it serves them stands in no record,
and changes without a record change").

The words: `UL-150: Task` (Record reification), `UL-110: Agent`.

The rule: what carrying out a task's plan means is written in one skill,
whichever way carries it out (candidate). I take it to apply to the
implementer's prompt as it applies to the inline way, as the 2026-12-08
ruling on the reviewer has the dispatched subagent load a skill itself, so
the dispatching agent's context pays a few lines; I am unsure whether the
subagent loading a skill that also speaks of planning next and of merging
costs more than a prompt that states §8 again.

The one where a subagent carries out the second task of the renewal at the desk
Rule: What carrying out a task's plan means is written in one skill, whichever way carries it out (candidate).
Given the epic in which a borrower renews a loan, for `EX-13: Renew a loan`, holds the user story where the borrower renews at the desk
  And its second task's plan, docs/trf/V/epic-1-story-1-task-2.md, says `carried-out: false`
  And the harness can dispatch a subagent
  And the options are:
      (a) the subagent loads recs-executing-plans itself; implementer-prompt.md gives only the plan's path, the folder and what to report, and says to stop before the front matter
      (b) implementer-prompt.md states the carrying out itself, and recs-executing-plans states it again for the inline way
When a check of the task's second step fails in the subagent
Then (a) the subagent finds the cause as recs-executing-plans says, the one text both ways read
   | (b) the subagent finds the cause as implementer-prompt.md says, in words kept in step with recs-executing-plans by hand

Question: at the Then, (a) or (b)?

Recommended: (a). One text for §8 means one place a successor of `UC-213`
changes, one set of map rows, and a prompt of a few lines; the cost is that
the subagent reads change 10's hand-on, which its prompt tells it to stop
short of.

Also open:
- Q2. The reviews while step 4 is unwritten. The per-task spec and
  code-quality reviews, and the review once per epic (ruling "On the skill
  flow" (2)), are `recs-reviewing-code`'s (ruling 2026-12-08), in step 4.
  (a) Step 3's recs-subagent-driven-development dispatches the read-only
  review with the two prompts as they stand, and step 4 replaces them and
  adds the per-epic review; (b) write `recs-reviewing-code` inside step 3;
  (c) no per-task review until step 4. Recommended: (a): step 3 changes no
  reviewer text, and nothing goes unreviewed meanwhile.
- Q3. Recording the front matter. `IO-174`'s writer replaces `false` with the
  revision "once the agent has carried out the task", and the files are kept
  "in the system's repository", which `UC-213 §9` merges; no record says that
  the replacement is itself recorded in version control, nor when, where a
  review after the task changes the revision. Recommended: replace it after
  the task's last check and review, and record it on its own, as an
  inference from `IO-174` and `UC-213 §9` (a file not recorded is not
  merged); no record change.
- Q4. Debugging outside a plan. recs-systematic-debugging's description
  reaches "any bug … or unexpected behavior"; the only use case step it serves
  is `UC-213 §8a1`, and a bug found outside a plan is in no use case
  (rework.org, "the situations no use case covers", 2026-12-08). Recommended:
  narrow the description to a check failing while a task's plan is carried
  out; the bug outside a plan waits on that open item.
- Q5. A worktree folder or setup AGENTS.md does not name. `ADR-171 §Decision`
  keeps the system's facts in its AGENTS.md, but no use case step writes them
  there, as `UC-159` does for a reification modality. Recommended: ask the
  record keeper, go on with the answer, and say AGENTS.md may name it; write
  nothing into AGENTS.md.
- Q6. `ADR-178`'s title and Context speak of code reification only, while
  recs-executing-plans and recs-subagent-driven-development carry out a plan
  in any reification modality (the skills, in this system). Recommended: no
  record change now; a successor of `ADR-178` says "reification" at its next
  change.
