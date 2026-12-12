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
them`). Its citations go in the reification map of this project's `skills`
modality, `docs/reification-skills-map.csv`, as `IO-170: A reification map`
gives it (header `record,section,file,first,last`, one row per record
section and the lines of one file that reify it, each line ending in LF),
and as `UC-207 §8d1: Reify a change in the system's reification modalities`
gives: the citations of the changed lines go in the map, not in the lines.
This plan writes the rows for this skill (change 23).

Rulings applied (same entry, 2026-12-11): (1) `skills/scripts/recs-db` is
deleted; (2) the reification map, above; (3) templates, references and
examples go in the skill now, as the Agent Skills specification places them
(agentskills.io: `assets/` for templates and other static files,
`references/` for documents the agent reads when needed, one level deep from
SKILL.md; no skill here uses either yet); (4) the version the reification
last followed is kept in `docs/reification-[modality].version`, not in
AGENTS.md (`ADR-201 §Decision`).

The version file, `docs/reification-skills.version` (`IO-171: A version
file`), is not written by this plan. `UC-205 §6: Bring the reification up to
the standing records` writes it when the whole reification is brought up to
a version; this plan rewrites one skill of that reification, and leaves it
in a state between versions, which `UC-205 §4` reads.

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
14. The callers: `UC-207 §3a1a1, §3a1a2, §8b1a1, §8b1a2: Reify a change in the system's reification modalities` (the red cord); `UC-204 §3: Settle a change to the system` (recs-brainstorming, which no longer reifies). Also `UC-207 §8d1` (the map), `UC-205 §4, §6: Bring the reification up to the standing records` (the version, not written here)
15a. `IO-170: A reification map`; `IO-171: A version file`; `ADR-201 §Decision: Keep the version the reification last followed in a file of its own per reification modality`
15. `ADR-176 §Decision`, `ADR-186 §Decision, §Consequences`, `ADR-183 §Consequences`, `ADR-135 §Consequences`, `ADR-136 §Consequences`, `ADR-179 §Decision`, `ADR-171 §Consequences`
16. `BR-195`, `BR-197`, `BR-62`, `BR-207`, `BR-213`, `BR-219`, `BR-221`, `BR-222`, `BR-228`, `BR-231`, `BR-199`, `BR-216`, `BR-232`
17. Forms and replies: `IO-158: A proposal file`, `IO-160: A revision file`, `IO-168: A review file`, `UI-90`, `UI-93`, `UI-97`, `UI-99`, `UI-101`, `UI-106`
18. Terms (Record management): `UL-118: System`, `UL-144: Record keeper`, `UL-73: Proposal`, `UL-139: Abandoned`, `UL-136: Superseded`, `UL-135: Retired`, `UL-83: Placement tests`, `UL-68: Invalidated sentence`

## 2. The text changes, in the order the skill runs

Each change is one attempt, kept or reverted on its own. File:
`skills/recs-writing-records/SKILL.md` unless named.

| # | Where | Reifies | What the text states or guides |
|---|---|---|---|
| 1 | front matter `description` (L3) | `UC-188 §1, §2`; `UC-207 §3a1a2, §8b1a2`; `UC-204 §3` | Loaded when the record keeper changes the standing records: a decision to record, a record to supersede or retire, a proposal to review, agree to, revise or abandon. Drops "workflow, feature, exact failure text", "swept", "project". |
| 2 | Overview, core principle (L8–14) | `ADR-183 §Consequences`; `UC-188` minimal guarantee; `ADR-176 §Decision` | Records change only through a proposal the record keeper agrees to, sent and accepted with recs-db; an accepted record is never edited, it is superseded. Replaces the one-pass sweep and "AGENTS.md says which categories exist". Keeps "Announce at start" (rework.org, skills map ruling 11). |
| 3 | The Categories table (L16–27) → one line | `UC-156 var 2'`; `ADR-186 §Consequences` | The ten categories by name and prefix (UC, BR, ADR, DD, IO, UI, SG, PERF, UL, BC), each listed with `recs-db projection KIND`. Drops Features, User workflows, Message catalog. |
| 4 | Placement tests (L29–36) | `UC-193 §2, §2a1`; `UL-83` | Place by the two tests; where they do not settle it, ask the record keeper with what each test found. Example reworded with an invented record, no "feature". |
| 5 | Flow step 1, Place & Search (L48) | `UC-193 §3, §3a1, §3a2`; `BR-207`; `UI-90` | Validate from the category's projection and `recs-db search` that no standing record decides it; where one does, ask whether to supersede it. Drops "bin/recs-db", `skills/scripts/recs-db`, "hybrid semantic vector and Lucene". |
| 6a | new files beside SKILL.md: `assets/<category>.org`, one template per form; `assets/proposal.org`, `assets/revision.org` | `UC-156 §1`; the form records it names (`IO-162`, `IO-169`, `IO-161`, `IO-165`, `IO-143`, `IO-102`, `IO-166`, `IO-155`, `IO-156`); `IO-158`, `IO-160`, `IO-126` | A fill-in template for each of the nine categories with a form record (PERF has none yet, so no template), and for a proposal and a revision file, each section as its form record gives it, handles in place of identifiers. |
| 6b | new files: `references/<category>.md`, one per template | `UC-156 §1, §2`; the same form records; `ADR-171 §Consequences` | An invented example of a record of the category, and why each section is there, from the form record and the knowledge base (rework.org, form records ruling (2), 2026-12-10). No record of this store named. |
| 6c | Writing Rules (L38–44) + Flow step 4 (L54–58) | `UC-156 §1, §2`; `BR-228`, `BR-231`, `BR-199`, `BR-216` | Draft from the category's template in `assets/` and its example in `references/`: one decision, cite rather than restate, a short title that says when to open it, shared behaviour as a subfunction; dry-run with `recs-db check form`. Drops "Define by defining" (ruling 10), org lines and drawers, "read two neighbours", the dated random identifier and its shell commands. |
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
| 18 | Sweeps (L87–113) | removed: `ADR-176 §Decision`; `UC-129`; `UC-201 §1` | Deleted. Finding what the records invalidate is change 10; finding the places in the reification is `UC-207 §1`, another skill's (skill flow). The commit rules go to the system's AGENTS.md (skills map ruling 2). |
| 19 | A Record's Sentence Stays in the Record (L115–139) | removed: skills map ruling 3 | Deleted: each code skill states `ADR-182`'s comment rule in its own words. |
| 20 | Red Flags (L141–160) | the rows' records: `ADR-176 §Decision`, `BR-195`, `BR-62`, `BR-213`, `ADR-183 §Consequences` | Kept only rows that rest on a record: "too small to ask", "a word before agreement", "one concept, one word", "a wording fix in place", "delete it". Sweep and comment rows removed. |
| 21 | whole file | `UL-118`, `UL-144`, `ADR-135 §Consequences`, `ADR-136 §Consequences` | "project" → "system"; "user", "your human partner" → record keeper; no harness's own tool name; no hand-off to a named next skill, the flow holds it (the red cord returns to `UC-207 §1`, `recs-finding-the-change`, not yet written). |
| 22 | `skills/scripts/recs-db` | ruling 1 | Deleted (it runs `tools/recs_relate.py`, which no install has). The only skill text pointing at it is SKILL.md L48, which change 5 rewrites; the rest of the old Python tool is another inventory's work. |
| 23 | `docs/reification-skills-map.csv` | `ADR-179 §Decision`; `UC-207 §8d1`; `IO-170` | Created with IO-170's header if absent. One row per record section and the lines of one file (SKILL.md, each file under `assets/` and `references/`) that reify it, `section` empty where the record as a whole is reified, `file` from the repository root, `first` and `last` counted from 1; written after the text settles. |
| 24 | `AGENTS.md`, "The reification modality" | rework.org, "This project's reification modality is named skills" (2026-12-12) | A separate small task after the skill: the section names the modality `skills` (now "skill text"), the name the map's and the version file's paths take. Not skill text; reviewed like the rest. |

## 4. The checks

One read-only reviewer per change, through `recs-skills-requesting-review`,
given this reading list, the diff of that change, and the row's sections. It
answers that skill's two questions; the second (fitted to an eval question)
applies only loosely, as no eval runs. A change is kept when the reviewer
finds no sentence the cited section does not carry, and none of the stale
items map.md lists for the lines it touched. Change 23 is checked by a
reviewer that reads the map against `IO-170` (header, columns, LF, no comma
in a section, `last` no less than `first`), opens each row's section and the
file's line range, and faults a row whose lines do not reify its section,
and a sentence of the skill with no row. After change 23, one reviewer
reads the whole skill against map.md's stale list and `skills/skill-flow.dot`'s
node for the skill (`UC-188 §1, §2, §2a1, §2b1`, `UC-156 §2d1`).

## 6. The writer

Gets the reading list, the current text, the one change and the reviewer's
findings as record sections. It writes the skill text with no citation of a
record, and, last, the reification map rows for this skill in
`docs/reification-skills-map.csv` (change 23), as `IO-170` gives them. It
writes no version file. Opens records with `./recs-db show ID` from
`recs_db/`. Runs no recs-db write command and changes nothing under
`records/`.

## Decisions

Q1 to Q3 of the first draft were ruled on 2026-12-11 (see the rulings
above); none is open.

Outside this plan: `skills/skill-flow.dot` still cites `UC-201` and `UC-203`
on its nodes and edges (both superseded by TRF-198); its successors' steps
are `UC-207` and `UC-204`/`UC-205`. The flow is not this plan's file.
