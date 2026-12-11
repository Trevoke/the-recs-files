# Plan: recs-writing-records, step 1

Rewrites `skills/recs-writing-records/SKILL.md` so that it reifies the standing
records for step 1 of the skills we ship (rework.org, "Reification", "The
skills we ship", 2026-12-11): help the record keeper make the records
congruent and complete enough. As minimal as can be. Stale items are those
`rework-material/analysis/skills-map/map.md` lists under "recs-writing-records:
step 1". Run by `recs-skills-executing-plans`.

Departures from `recs-skills-writing-plans`, by ruling:
- The evals are left aside for now (rework.org, "The skills we ship"). No eval
  case is added or changed and no comparison is run; each change's check is a
  read-only reviewer, dispatched through `recs-skills-requesting-review`, that
  opens the cited sections with `./recs-db show ID` (not from disk) and
  measures the changed text against them. Sections 3, 5 and 7 of the planning
  skill are empty here.
- Saved under `rework-material/plans/`, as the foreman directed.

Where an eval would go later: `evals/cases/proposing-a-record`,
`rejecting-a-proposed-record` and `superseding-two-features` already exercise
this skill, in the old vocabulary (Rejected, features). Each would become a
case on the store, its checks reading the proposal recs-db holds: the proposal
made (`UC-193`), abandoned (`UC-198`), superseded (`UC-176`).

The skill text cites no record (`ADR-179 §Decision: Keep the skills' and
AGENTS.md's citations in a reification map`) and names only invented examples
(`ADR-171 §Consequences: The recs files live apart from any system that uses
them`); the citations below live in this plan, not in the text (see Q2).

## 1. Reading list

1. `UC-188 §1, §2, §2a1, §2b1, var 1: Change the standing records`
2. `UC-193 §1–§7, §2a1, §3a1, §3a2, §5a1, §5b, §7a, §7b: Create a proposal`
3. `UC-156 §1, §2, §2a1, §2a2, §2b1, §2c1, §2d1: Draft a record in its category's form`
4. `UC-129 §1–§8, §5a, §8a1, §8a2, §8b1, §8c1: Find what a proposal changes`
5. `UC-200 §1, §2, §1a1, §2a2, §2b1: Send a proposal`
6. `UC-192 §1–§3, §1a1, §3a1, §3a2: Review a proposal`
7. `UC-194 §1–§7, §1a, §3a, §3b, §3c, §4a1, §5b1, §5c2, §6a: Agree to a proposal`
8. `UC-199 §1–§4, §4c: Revise a proposal`; `UC-198 §1, §2, §2a: Abandon a proposal`
9. `UC-176 §1–§5, §3a1, var 1: Supersede an accepted record`; `UC-177 §1–§5, §1a1, §3a1: Retire an accepted record`
10. `UC-186 §1, §2, §1a1: Find an open proposal`
11. `UC-187 §1, §2, §2a1, §2b1: Validate a proposal against the standing records`; `UC-136 §1, §1a1: Validate that a record still stands`
12. `UC-189 §3b1, §8: Answer a question the agent raises` (the asking itself lives in AGENTS.md)
13. `UC-151 §1, §2: Add a fact to the knowledge base`
14. `UC-201 §3a1a1, §3a1a2, §8b1a1, §8b1a2: Reify a change in the system's reification modalities`; `UC-203 §3: Reify a change to the system` (the callers)
15. `ADR-176 §Decision`, `ADR-186 §Decision, §Consequences`, `ADR-183 §Consequences`, `ADR-135 §Consequences`, `ADR-136 §Consequences`, `ADR-179 §Decision`, `ADR-171 §Consequences`
16. `BR-195`, `BR-197`, `BR-62`, `BR-207`, `BR-213`, `BR-219`, `BR-221`, `BR-222`, `BR-228`, `BR-231`, `BR-199`, `BR-216`, `BR-232`
17. Forms and replies: `IO-158: A proposal file`, `IO-160: A revision file`, `IO-168: A review file`, `UI-90`, `UI-93`, `UI-97`, `UI-99`, `UI-101`, `UI-106`
18. Terms (Record management): `UL-118: System`, `UL-144: Record keeper`, `UL-73: Proposal`, `UL-139: Abandoned`, `UL-136: Superseded`, `UL-135: Retired`, `UL-83: Placement tests`, `UL-68: Invalidated sentence`

## 2. The text changes, in the order the skill runs

Each change is one attempt, kept or reverted on its own. File:
`skills/recs-writing-records/SKILL.md` unless named.

| # | Where | Reifies | What the text states or guides |
|---|---|---|---|
| 1 | front matter `description` (L3) | `UC-188 §1, §2`; `UC-201 §3a1a2, §8b1a2`; `UC-203 §3` | Loaded when the record keeper changes the standing records: a decision to record, a record to supersede or retire, a proposal to review, agree to, revise or abandon. Drops "workflow, feature, exact failure text", "swept", "project". |
| 2 | Overview, core principle (L8–14) | `ADR-183 §Consequences`; `UC-188` minimal guarantee; `ADR-176 §Decision` | Records change only through a proposal the record keeper agrees to, sent and accepted with recs-db; an accepted record is never edited, it is superseded. Replaces the one-pass sweep and "AGENTS.md says which categories exist". Keeps "Announce at start" (rework.org, skills map ruling 11). |
| 3 | The Categories table (L16–27) → one line | `UC-156 var 2'`; `ADR-186 §Consequences` | The ten categories by name and prefix (UC, BR, ADR, DD, IO, UI, SG, PERF, UL, BC), each listed with `recs-db projection KIND`. Drops Features, User workflows, Message catalog. |
| 4 | Placement tests (L29–36) | `UC-193 §2, §2a1`; `UL-83` | Place by the two tests; where they do not settle it, ask the record keeper with what each test found. Example reworded with an invented record, no "feature". |
| 5 | Flow step 1, Place & Search (L48) | `UC-193 §3, §3a1, §3a2`; `BR-207`; `UI-90` | Validate from the category's projection and `recs-db search` that no standing record decides it; where one does, ask whether to supersede it. Drops "bin/recs-db", `skills/scripts/recs-db`, "hybrid semantic vector and Lucene". |
| 6 | Writing Rules (L38–44) + Flow step 4 (L54–58) | `UC-156 §1, §2`; `BR-228`, `BR-231`, `BR-199`, `BR-216` | Draft in the category's form: one decision, cite rather than restate, a short title that says when to open it, shared behaviour as a subfunction. Drops "Define by defining" (ruling 10), org lines and drawers, "read two neighbours", the dated random identifier and its shell commands (see Q3 for the template). |
| 7 | Flow step 3, New term (L50–53) | `UC-156 §2a1, §2a2, §2c1`; `UC-189 §3b1`; `BR-195`, `BR-197`, `BR-62` | Candidate words built from defined terms, none spelled like a term of its bounded context; ask and wait; the agreed term drafted into the same proposal. |
| 8 | new, after drafting | `UC-156 §2d1`; `UC-151 §1, §2` | The knowledge base paragraph (rework.org, skills map ruling 12): a fact the record rests on and no heading establishes is added, with its source and, where it runs, the code and output. |
| 9 | new, after drafting | `UC-193 §5, §5a1, §5b`; `BR-222` | Find the use case that governs the record and draft its successor citing the record at that step; where none does, ask. |
| 10 | Flow step 2 Blast Radius (L49) + step 5 (L59) | `UC-129 §1–§8`; `BR-232`; `ADR-176 §Decision` | Find what the proposal changes by edges (`recs-db cited-by`, twice out, and `search` vetted), each invalidated sentence and its replacement, a successor for each record holding one, each edge move to the successor's sections; ask where it cannot tell. Replaces `blast-radius` and the sweep's steps 1–3. |
| 11 | Flow step 4, sending (L58) | `UC-200 §1, §2, §1a1, §2a2, §2b1`; `IO-158`; `BR-221`; `ADR-186 §Consequences` | Write the proposal file with handles, dry-run with `recs-db check form`, send with `recs-db propose` (or `supersede`); the service draws the identifiers and recs-db writes them back. On a refusal, give recs-db's reply. Drops "committed alone". |
| 12 | Flow step 6, Show and wait (L60) | `UC-192 §2, §3, §3a1`; `UC-187`; `IO-168`; `UI-99` | Validate, then show the proposal with each invalidated sentence and its replacement (`recs-db proposal TRF-N`, `--file` for a review file); second-order effects on request. |
| 13 | Flow step 6, declined (L60) | `UC-194 §3a, §3b, §3c`; `UC-199 §1–§4, §4c`; `UC-198 §1, §2`; `BR-213` | The record keeper agrees, revises (`recs-db revise`), abandons (`recs-db abandon`) or defers. Replaces "mark the record Rejected". |
| 14 | Flow step 7, Accept (L61) | `UC-194 §4, §4a1, §5, §5b1, §5c2, §6, §7, §6a`; `BR-219` | Only at the record keeper's agreement, `recs-db accept TRF-N`; then show what now needs attention (`recs-db check citations`, `cited-by` on each withdrawn record). Replaces "mark Accepted", `sync`, `stale-citations`, "close the sweep". |
| 15 | new, short | `UC-186 §1, §2, §1a1`; `UI-93` | Where the record keeper names no proposal, give `recs-db proposals` and let them name it. |
| 16 | Statuses (L63–72) | `UL-130`, `UL-131`, `UL-136`, `UL-135`, `UL-139`; `BR-213` | Proposed, Accepted, Superseded, Retired, Abandoned; a standing record is accepted and not withdrawn. Drops Rejected and "projection line removed". |
| 17 | Superseding and Retiring (L74–85) | `UC-176 §1–§5, §3a1, var 1`; `UC-177 §1–§5, §1a1, §3a1`; `UC-136 §1a1`; `ADR-176 §Decision` | Validate the record still stands; a partial change keeps the part that holds in a successor of its own; one successor may replace several; a retirement carries its reason and nothing replaces it. Drops "F-7" examples and "a sweep is the one way a standing record's text changes". |
| 18 | Sweeps (L87–113) | removed: `ADR-176 §Decision`; `UC-129`; `UC-201 §1` | Deleted. Finding what the records invalidate is change 10; finding the places in the reification is `UC-201 §1`, another skill's (skill flow). The commit rules go to the system's AGENTS.md (skills map ruling 2). |
| 19 | A Record's Sentence Stays in the Record (L115–139) | removed: skills map ruling 3 | Deleted: each code skill states `ADR-182`'s comment rule in its own words. |
| 20 | Red Flags (L141–160) | the rows' records: `ADR-176 §Decision`, `BR-195`, `BR-62`, `BR-213`, `ADR-183 §Consequences` | Kept only rows that rest on a record: "too small to ask", "a word before agreement", "one concept, one word", "a wording fix in place", "delete it". Sweep and comment rows removed. |
| 21 | whole file | `UL-118`, `UL-144`, `ADR-135 §Consequences`, `ADR-136 §Consequences` | "project" → "system"; "user", "your human partner" → record keeper; no harness's own tool name; no hand-off to a named next skill, the flow holds it (the red cord returns to `UC-201 §1`, `recs-finding-the-change`, not yet written). |
| 22 | `skills/scripts/recs-db` | see Q1 | It runs `tools/recs_relate.py`, which no install has. |

## 4. The checks

One read-only reviewer per change, through `recs-skills-requesting-review`,
given this reading list, the diff of that change, and the row's sections. It
answers that skill's two questions; the second (fitted to an eval question)
applies only loosely, as no eval runs. A change is kept when the reviewer
finds no sentence the cited section does not carry, and none of the stale
items map.md lists for the lines it touched. After change 22, one reviewer
reads the whole file against map.md's stale list and `skills/skill-flow.dot`'s
node for the skill (`UC-188 §1, §2, §2a1, §2b1`, `UC-156 §2d1`).

## 6. The writer

Gets the reading list, the current text, the one change and the reviewer's
findings as record sections. Opens records with `./recs-db show ID` from
`recs_db/`. Runs no recs-db write command and changes nothing under
`records/`.

## Open decisions (to the record keeper before execution)

- Q1: `skills/scripts/recs-db`. (a) delete it, the skill says `recs-db` and the
  install supplies it once the single-binary packaging lands (rework.org,
  recs-db, "Remaining"); (b) point it at `recs_db/recs-db` (works in this
  repository only, against `ADR-171`); (c) leave it for the packaging work.
  Recommended: (a).
- Q2: where this skill's citations live. (a) in this plan for now, the
  reification map waiting on its form; (b) start a reification map file now.
  Recommended: (a).
- Q3: `UC-156 §1`, the template and examples. The attachments are owed
  (rework.org, "the ten form records take their attachments"). (a) the skill
  says draft in the category's form and dry-run with `recs-db check form`,
  until the attachments land; (b) ship a template and example per category
  beside the skill now. Recommended: (a).
