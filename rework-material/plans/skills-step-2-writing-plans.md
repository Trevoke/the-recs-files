# Plan: recs-writing-plans, step 2

Rewrites `skills/recs-writing-plans/SKILL.md` as the one planning skill for
every tier: the plan for the whole change and its epics, an epic's user
stories, a user story's tasks, and a task's plan (rework.org "On the skill
flow", 2026-12-11; "On the tiers"; "The order of the reification work"; "On
the code reification draft"). As minimal as can be. Stale items are those
`rework-material/analysis/skills-map/map.md` lists under "recs-writing-plans:
step 2, low level" (its `UC-197` is now `UC-211`): every row but 3 and 22–23
goes, and those reach step 8, not planning. Run by
`recs-skills-executing-plans`. The models are the three skill plans before it
and what came of them (e5417d2..b5a0de7).

Departures from `recs-skills-writing-plans`, by the same rulings:
- The evals are left aside. Each change's check is a read-only reviewer,
  through `recs-skills-requesting-review`, that opens the cited sections with
  `./recs-db show ID` and measures the changed text against them. Sections 3,
  5 and 7 of the planning skill are empty here.
- Saved under `rework-material/plans/`.

Where an eval would go later: one case per tier on a fixture store whose
records are `BR-234`'s, `BR-235`'s and `BR-236`'s examples (the catalogue
over gRPC before renewing a loan; the second epic not yet broken down); one
for the red cord, a decision two records settle put together (inferred, kept,
no question) and one none settles (asked, work stops); one on `BR-240 §1`'s
example, faulting a task's plan that lists terms or files not to change.
`evals/cases/planning-without-a-realization-modality` is the nearest case now.

The skill text cites no record (`ADR-179 §Decision`), names only invented
examples (`ADR-171 §Consequences`), no harness's own tool
(`ADR-135 §Consequences`) and no skill it hands off to or is handed from
(`ADR-136 §Decision`: the flow holds the edges in, from finding the change at
`UC-210 §5` / `UC-211 §3` and from carrying out at `UC-211 §8` back to 7, 6
and 5; out, to carrying out at `UC-211 §8` and the red cord at
`UC-211 §3a1a2`). Steps 1, 2 and 8 on of `UC-211` are not this skill's. It
reifies nothing and changes no record: it writes plans only. Its citations go
in `docs/reification-skills-map.csv` (change 9). `assets/`, `references/`:
none; the tiers' forms stand in no record, and the task's plan is "its steps,
each citing" (`BR-240`), said in a sentence.

Modality-neutral (rework.org, "On the skills map, second pass" (5)): the text
says "the system's reification modalities", never code, test, git, commit or
a tool; a step's checks are "the checks" of the modality. Dropped as
prototype (`ADR-178 §Consequences`) that the flow or a record now holds
elsewhere: the zero-context engineer, steps of two to five minutes, the
"For Claude" header, Cataloged-Text Ordering (`BR-237`, step 8), commit
style (a system fact, ruling (2)), the worktree context and the choice of
carrying out (the flow's "one of"), `recs-db context`/`check citations` as
given. "How to Speak" and "Do Not Modify" go: `BR-240 §1` excludes both
("no list of terms and their meanings, and no list of files not to change"),
which settles the rework.org item.

Words the text avoids, none a term: "controller", "spec", "implementation
plan", "feature", "realization", "sprint", "backlog", "QA". It says what the
records say: "the change", "epic", "user story", "task", "the plan for the
whole change", "a task's plan", "reification checks" (agreed word, UC-211's;
its UL record is owed, rework.org), "the place", "standing".

## 1. Reading list

1. `UC-211: Reify a change in the system's reification modalities`: §1, §2 (what this skill is handed), §3, §3a, §3a1, §3a1a, §3a1a1, §3a1a2, §4, §4a, §5, §5a, §6, §6a, §7, §8 (the ways back to 7, 6, 5), Business rules; §8b, §11a1 (read to keep out of them)
2. `UC-210: Bring the reification up to the standing records`: i3, i5, §4, §5, minimal guarantee
3. `BC-10: Code reification`; `UL-145: Epic`, `UL-146: User story`, `UL-147: Task` (Code reification)
4. `BR-234`, `BR-235`, `BR-236`, `BR-240`, `BR-207`, with their examples; `BR-237`–`BR-239`, `BR-241` (step 8's; read to keep out of them)
5. `UI-107: The report that tells the record keeper a change is reified` (what the plans keep for it: each epic's and user story's records, each inference and the records put together)
6. `ADR-194 §Decision, §Consequences: A plan keeps the citations it was written with`; `BR-200 §4: Withdrawn or abandoned records and plans hold no invalidated sentence`
7. `UC-189: Answer a question the agent raises` §1–§9, §9a (asked at `UC-211 §3a1a1`, framed as AGENTS.md says); `BR-219`
8. `ADR-135 §Consequences`, `ADR-136 §Decision`, `ADR-171 §Consequences`, `ADR-178 §Consequences`, `ADR-179 §Decision`, `IO-170`
9. Terms: `UL-118: System`, `UL-144: Record keeper`, `UL-137: Reification`, `UL-120: Reification modality`, `UL-133: Standing record`, `UL-129: Citation`, `UL-143: Section`, `UL-103: Record change`

## 2. The text changes, in the order the skill runs

File `skills/recs-writing-plans/SKILL.md`, rewritten whole. Each change is
one attempt, kept or reverted on its own.

| # | Where | Reifies | What the text states or guides |
|---|---|---|---|
| 1 | front matter `name`, `description` | `UC-210 §5`; `UC-211 §3`, `§8` (back to 7, 6, 5); `UL-118` | Loaded when the change, the version it is brought up to and the places citing withdrawn records are found, or when the next task, user story or epic is taken up; "for systems that keep records as their source of truth". |
| 2 | title, Overview, "Announce at start" | `UC-211 §3`–`§7`; `UC-210` minimal guarantee; ruling 2026-12-12 (2) | Plan the reification of the change, tier by tier, one at a time; reify nothing and change no record. "I'm using the recs-writing-plans skill to plan the change." |
| 3 | working out the change | `UC-211 §3`; `UC-210 §4`, i3; `BR-207` | From the records of the change and the places named, work out what reifying each record means, reading those records and only as much of the reification as it needs; only standing records count. |
| 4 | a decision no one record holds (the red cord) | `UC-211 §3a`, `§3a1`, `§3a1a`, `§3a1a1`, `§3a1a2`, `§4a`, `§5a`, `§6a`; `UC-210` i5; `UC-189 §8`, `§9a1`; `BR-219`; `UI-107` | Where working out the change, planning the epics, or breaking an epic or a user story down turns up a decision no one record holds: infer it from the records that, put together, settle it, keep the inference and those records for the report, and go on. Only where none settles it, ask the record keeper whether a record is missing, or a record is missing a section, an extension or a detail, framed as AGENTS.md says, and wait; the record keeper changes the standing records with the answer, and the work goes back to finding the change, the change now holding that record change, keeping the steps already carried out. Not at the task's plan: Q4. |
| 5 | the plan for the whole change | `UC-211 §4`; `BR-234`; `UL-145`; `UC-210 §5` | Its epics, in order, which reify the change and bring each place found up to date, each with the reification checks that verify it is reified correctly; work no end user sees before the work the end user sees that rests on it. Where it is kept: Q2. |
| 6 | the next epic | `UC-211 §5`; `BR-234`, `BR-235`, `BR-236`; `UL-146` | Taken up when the one before is carried out; broken into user stories only now, in order, against the reification as the epic before left it, each with its reification checks; each gives one stakeholder something of value, the end user, or the record keeper where no end user sees the work. |
| 7 | the next user story | `UC-211 §6`; `BR-235`, `BR-236`; `UL-147` | Broken into tasks only now, in order, each small enough for one implementer to carry out from a plan of its own. |
| 8 | the task's plan | `UC-211 §7`, `§8`; `BR-240`; `BR-207`; `BR-235`; `ADR-194 §Decision` | The next task's plan holds only its steps, each citing the standing records it reifies, as AGENTS.md cites; no list of terms, no list of files not to change. The work then goes on to carrying it out, and comes back here for the next task, user story or epic, one at a time. A plan once written keeps its words and citations. |
| 9 | `docs/reification-skills-map.csv` | `ADR-179 §Decision`; `UC-211 §8d1`; `IO-170` | One row per record section and the lines of SKILL.md that reify it, `section` empty for a whole record; the old file has none to remove; appended last, once the text settles; LF, `last` ≥ `first`. |
| 10 | `skills/skill-flow.dot` | `ADR-136 §Decision` | The plans cluster loses "(candidate)" and the dotted style; `plan_epics` gains `UC-211 §3a, §3a1a1` and `UC-189 §8`; the red edge keeps `§3a1a2` (`§3a1a1` is asking, in the node, not a hand-off); `plan_task` gains `BR-240`; `kb=true`/`peripheries=2` stay or go by Q3. Other edges unchanged. |
| 11 | `.claude/skills/recs-writing-plans/` | the install, as 087ffb5 and 19114a3 did | Copied whole from `skills/recs-writing-plans/` after review; the "Temporary: where the records are" section goes. |

## 4. The checks

One read-only reviewer per change, given this reading list, the diff of that
change and its row's sections. A change is kept when the reviewer finds no
sentence the cited section does not carry, and, from the reviews of the
earlier skills:
- no extension left out: `UC-211 §3a` with `§3a1`, `§3a1a1`, `§3a1a2`, and
  `§4a`, `§5a`, `§6a` each continuing at 3a1; none added where the use case
  has none (no `§7a`, Q4);
- no exit routed elsewhere than the use case sends it: an inference goes on
  with the step that turned it up (`§3a1`), never to the record keeper; an
  unsettled decision goes back to 1, not to brainstorming or to this skill's
  start; a carried-out task comes back at 7, 6 or 5 (`§8`), never at 3;
- no word used as a term that no record defines (the avoided list); "epic",
  "user story", "task" only as `UL-145`–`UL-147` define them;
- no modality's own word (code, test, git, commit); no hand-off named, no
  harness tool, no record cited in the skill;
- no sentence resting on a ruling no record carries: where the plans are kept
  (Q2), the knowledge base paragraph (Q3) wait on the record keeper.

Change 9 is checked by a reviewer that reads the rows against `IO-170`,
prints each row's `first`..`last` of its file, opens its section, and faults
a row whose lines do not reify it, a row off by a line, and a sentence with
no row. Last, one reviewer reads the whole skill against the flow's plan
nodes and their edges in and out (change 10).

## 6. The writer

Gets the reading list, the current text, the one change and the reviewer's
findings as record sections. Writes no record citation in the skill and,
last, the map rows. Opens records with `./recs-db show ID` from `recs_db/`;
runs no recs-db write command; changes nothing under `records/`.

## Decisions open

Q1. The tiers and modality-neutral text. `UC-211` reifies a change "in the
system's reification modalities", any of them, but `UL-145`–`UL-147` belong
to `BC-10: Code reification`, which gives "its code"; this project's modality
is skills. (a) Successors of `UL-145`–`UL-147` in `BC-9: Record reification`,
so the tiers hold for every modality; `BC-10` keeps what is code's (`BR-237`–
`BR-239`). (b) Leave them in Code reification and the skill applies them to
skills too, a word used outside its bounded context. (c) Each modality's
bounded context defines its own tiers. Recommended: (a), a record change
before change 6 is written; changes 1–5 do not wait.

Q2. Where each tier's plan, and the inferences kept for the report, are kept.
No record says; the old text's `docs/plans/YYYY-MM-DD-<feature-name>.md` is
prototype (`ADR-178 §Consequences`). `ADR-194 §Decision` and `BR-200 §4` keep
a plan's words as written, so a plan is not grown in place once others rest
on it. (a) A system fact in AGENTS.md (ruling (2) "On the skills map"): the
skill says "where the system's AGENTS.md says plans are kept", and this
project's AGENTS.md names `rework-material/plans/`; where AGENTS.md names
none, ask, as for a reification modality. (b) Prototype: a folder per change
under `docs/plans/`, one file per tier as it starts, and the inferences in a
file of their own. (c) A record (IO or BR) gives the layout. Recommended: (a)
for the place, (b)'s one file per tier as prototype, the inferences beside
them; (c) later, with the "how a plan is written" rules (ruling (8)).

Q3. The knowledge base paragraph. The flow marks every plan node `kb=true`
(ruling (12): "the planner's included"), but no step of `UC-211 §3`–`§7`
calls `UC-151: Add a fact to the knowledge base`; only `§8a1a1` and `§8c1a1`
do. (a) A successor of `UC-211` gives `§3` an extension calling `UC-151`
where working out the change takes a run to establish a fact, and the skill
carries the paragraph. (b) The skill carries none and the flow drops
`kb=true` from the plan nodes. Recommended: (a); until it is accepted, (b).

Q4. A decision turned up while writing a task's plan. `UC-211` has `§4a`,
`§5a`, `§6a` continuing at 3a1, and no `§7a`; `§8b` holds one turned up while
carrying out. (a) A successor of `UC-211` adds `§7a`: continue at 3a1. (b)
None: the task's plan states what the user story settled, and a decision
first met there waits for `§8b`. Recommended: (a), in the same proposal as
Q1 and Q3; the skill text follows the use case as it stands until then.

Also open: "a changed record means a new plan" stands in no record (rework.org
"Plans", 2026-12-08); `ADR-194` and `BR-200` keep an old plan as written, but
nothing says whether, back at 1, the plan for the whole change is written
anew for what remains. The skill text says only that a written plan keeps
its words.
