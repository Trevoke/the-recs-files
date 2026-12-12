# Plan: recs-brainstorming, step 1

Rewrites `skills/recs-brainstorming/SKILL.md` so that it reifies the standing
records for step 1 of the skills we ship (rework.org, "Reification", "The
skills we ship", 2026-12-11), as minimal as can be. Stale items are those
`rework-material/analysis/skills-map/map.md` lists under "recs-brainstorming:
step 1" (its `UC-174` is now `UC-204`). Run by `recs-skills-executing-plans`.
The model is `rework-material/plans/skills-step-1-writing-records.md` and what
came of it (e5417d2..e76e565).

Departures from `recs-skills-writing-plans`, by the same rulings:
- The evals are left aside. Each change's check is a read-only reviewer,
  through `recs-skills-requesting-review`, that opens the cited sections with
  `./recs-db show ID` and measures the changed text against them. Sections 3,
  5 and 7 of the planning skill are empty here.
- Saved under `rework-material/plans/`.

Where an eval would go later: `evals/cases/choosing-a-realization-modality`
and `planning-without-a-realization-modality` exercise `UC-159 §1a`, in the
old word "realization"; `the-work-stops-on-a-situation` and
`citing-records-to-the-record-keeper` exercise the asking. A case on the
store would check that the agent ends with a proposal sent and no design
document (`UC-204 §3`, ruling (7)), and one entered after a failed
reification check (`UC-207 §11a1`).

The skill text cites no record (`ADR-179 §Decision`), names only invented
examples (`ADR-171 §Consequences`), names no harness's own tool
(`ADR-135 §Consequences`) and no skill it hands off to (`ADR-136 §Decision`:
the skill flow holds the order; the brainstorming node and its edges stand as
they are). Its citations go in `docs/reification-skills-map.csv`, as
`IO-170: A reification map` gives (change 11). No `assets/` or `references/`:
the one form this skill gives, the question, is shaped by `UI-102` and
`SG-18`, and its worked examples live in AGENTS.md (rework.org, 2026-12-08:
AGENTS.md keeps the examples for framing a question). The skill holds no
example, so no actor (Ola, Mara) and no term in an example arises; if the
writer adds one, it takes no pronoun for an actor and brackets each term.

## 1. Reading list

1. `UC-204: Settle a change to the system`: trigger, minimal and success guarantees, i1, i2, i3, §1, §1a1, §2, §3, §3a
2. `UC-159 §1, §1a1, §1a2: Read the system's reification modalities`
3. `UC-207 §11, §11a1: Reify a change in the system's reification modalities` (the entry after a failed reification check, skill flow ruling (6)); `§8d1` (the map)
4. `UC-188 §1, §2: Change the standing records` (loaded at `UC-204 §3`; its steps are recs-writing-records')
5. `UC-189: Answer a question the agent raises`: §1–§9, §1a1, §1b1, §1c1, §2a1, §3a1, §3b1, §4a1, §9a1, §9b1, §9c1, §9d1
6. `UI-102: The reply that brings the record keeper a question`; `SG-18: Question card` (the card's shape, which AGENTS.md's "Framing a question" carries out with examples)
7. `ADR-198 §Decision: The agent speaks in the ubiquitous language`; `ADR-183 §Consequences: Ship the recs files as skills` (bounded reads through recs-db; no record change unasked)
8. `BR-207`, `BR-219`, `BR-62`, `BR-195`, `BR-197`, `BR-215`
9. `ADR-135 §Consequences`, `ADR-136 §Decision`, `ADR-171 §Consequences`, `ADR-179 §Decision`, `IO-170`
10. Terms: `UL-118: System`, `UL-144: Record keeper`, `UL-120: Reification modality` (Record reification), `UL-133: Standing record`, `UL-103: Record change`, `UL-137: Reification`, `UL-115: Question card`. "Reification check" and "decision" are plain words of `UC-207` and `UC-204`, not terms: the text uses them as the use cases do and defines neither.

## 2. The text changes, in the order the skill runs

File `skills/recs-brainstorming/SKILL.md`. Each change is one attempt, kept or
reverted on its own.

| # | Where | Reifies | What the text states or guides |
|---|---|---|---|
| 1 | front matter `description` (L3) | `UC-204` trigger; `UC-207 §11a`; `UL-118` | Loaded when the record keeper wants the system to do something it does not yet do, or a reification check finds the reification wrong; "for systems that keep records as their source of truth". Drops "feature, component", "projects". |
| 2 | title and Overview (L6–12) | `UC-204` success guarantee, minimal guarantee, i1; `ADR-183 §Consequences`; ruling (7) | Settle the change with the record keeper until each decision it needs stands in a record. Nothing in the reification changes, and no record change is sent the record keeper has not agreed to. No design document. "Announce at start" only as Q2 rules. Drops "ideas into designs", "200–300 words". |
| 3 | new, the start | `UC-204 §1, §1a1`; `UC-207 §11a1` | Start from what the record keeper says the system should do; where they name a use case, or a step or extension of it, read that first and frame the change from it. Entered after a failed reification check, what differs is the change. |
| 4 | "Reading the records first" (L16–18, L20) | `UC-204 §2`; `ADR-183 §Consequences`; `BR-207` | Read the records that bear on the change, and no others, with recs-db (`context` for a use case, `show`, `search`); only standing records count. Drops the old categories, "AGENTS.md says where they live", the `UW-4` example, "files, docs, recent commits". |
| 5 | L19, modalities | `UC-159 §1, §1a1, §1a2`; `UL-120` | Read the system's reification modalities from its AGENTS.md; where it names none, ask the record keeper to choose one, and name the one chosen there. "realization" → reification modality; drops "files already in the project are not a choice" (no section holds it). |
| 6 | "Understanding the idea", "Exploring approaches", "Presenting the design" (L22–38) | `UC-204 §3`, i2, i3; `UC-189 §1–§8, §1c1`; `UI-102`; `SG-18`; `BR-219` | For each decision the change needs: a standing record decides it, or records put together settle it, and the text says which; only where neither does, ask the record keeper, as AGENTS.md frames a question, one situation at a time, and wait. Drops 2–3 approaches, design sections, multiple choice (the card's options carry it), "YAGNI". Whether the answering extensions of `UC-189` are stated here is Q3. |
| 7 | "Speak using the ubiquitous language" (L40–48) | `ADR-198 §Decision`; `UC-189 §3b1`; `BR-62`, `BR-195`, `BR-197` | Speak in the system's terms, one concept one term; a missing word: candidates built from defined terms, none spelled like a term of its bounded context, asked and waited on; no candidate in any file before agreement. Drops "sweep … in one pass" (retired) and the "interlock", "order validator" examples. |
| 8 | "After the Design" (L50–73) | `UC-204 §3`; `UC-188 §1, §2`; `UC-189 §9a1`; `ADR-183 §Consequences` | Each decision that belongs in a record: the record keeper changes the standing records with it (per Q1). Drops "deriving features", the routing table, "falsifies": placement, the governing use case and what a proposal invalidates are recs-writing-records' (`UC-193 §2, §5`, `UC-129`). |
| 9 | "Documenting what remains", "Implementation" (L75–84) | `UC-204` success guarantee, `§3a`; ruling (7); `ADR-136 §Decision` | The work ends once each decision the change needs stands; where each already stands, say so, and it ends. Drops the design document, its commit, elements-of-style, worktree and plan hand-offs. |
| 10 | "Key Principles" (L86–97) and whole file | `UL-118`, `UL-144`, `ADR-135 §Consequences` | Removed: each line restates a change above or rests on no record. "project" → "system"; "user" → record keeper; no harness tool names. |
| 11 | `docs/reification-skills-map.csv` | `ADR-179 §Decision`; `UC-207 §8d1`; `IO-170` | One row per record section and the lines of SKILL.md that reify it, `section` empty for a whole record; appended after the text settles, LF, no comma in a section, `last` ≥ `first`. |
| 12 | `.claude/skills/recs-brainstorming/` | the install, as 5040898 and 031d790 did | Copied over whole from `skills/recs-brainstorming/` after review; the installed copy's "Temporary: where the records are" section goes too, unless Q4 rules otherwise. |

## 4. The checks

One read-only reviewer per change, through `recs-skills-requesting-review`,
given this reading list, the diff of that change and the row's sections. A
change is kept when the reviewer finds no sentence the cited section does not
carry, none of map.md's stale items in the lines it touched, and, from the
reviews of recs-writing-records: no extension of a cited use case left out
(`UC-204 §1a`, `§3a`; `UC-159 §1a`; `UC-207 §11a`), no word used as a term
that no record defines, no pronoun for an invented actor, no unbracketed term
in an example. Change 11 is checked by a reviewer that reads the rows
against `IO-170`, opens each row's section and line range, and faults a row
whose lines do not reify it and a sentence with no row. Last, one reviewer
reads the whole skill against `skills/skill-flow.dot`'s recs-brainstorming
node (`UC-204 §1, §1a1, §2, §3, §3a`; `UC-159 §1, §1a1, §1a2`;
`UC-207 §11a1`) and its edges (in from the record keeper and the reification
checks, a load out at `UC-204 §3`, no hand-off out).

## 6. The writer

Gets the reading list, the current text, the one change and the reviewer's
findings as record sections. Writes no record citation in the skill, and,
last, the map rows. Opens records with `./recs-db show ID` from `recs_db/`;
runs no recs-db write command; changes nothing under `records/`.

## Decisions open

Q1. Whether the text names the skill it loads at `UC-204 §3`. The flow holds
the edge as a load (13d3b62); the ruling bars naming hand-offs, and
`ADR-136 §Context` counts loads among what the flow gathers. (a) The text
names recs-writing-records. (b) It names no skill, and says the record keeper
changes the standing records with each decision, in the words of that
skill's description, so the load follows from the description.
Recommended: (b).

Q2. "Announce at start": the current text has none. (a) Add one, as
recs-writing-records has. (b) Add none: there is nothing to keep, and the
skill stays minimal. Recommended: (b).

Q3. Where `UC-189 §9b1, §9c1, §9d1` (the record keeper cannot answer,
refutes a layer, picks a situation listed as open) and `§1a1`, `§1b1` live.
AGENTS.md's "Framing a question" carries the card, one situation at a time
and the wait, and the seed (`skills/recs-kickstart/agents-seed.md`) the
picking of an open one, but not the other answers. (a) A line in this skill.
(b) AGENTS.md and its seed, as a small task after this skill, like the
writing-records plan's change 24, since every skill that asks needs them.
Recommended: (b).

Q4. The installed copy's "Temporary: where the records are" section (stale
identifiers, `context UW-ID`, and "never run propose …, by the foreman").
(a) Drop it with the copy, as the recs-writing-records install had none.
(b) Keep it in the installed copy until the rework ends. Recommended: (a):
AGENTS.md says how records are read and that no record change is made unasked.
