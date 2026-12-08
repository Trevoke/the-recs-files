# recs-writing-plans: how the skill should change

Analysis only; no skill text changed. Skill: `skills/recs-writing-plans/SKILL.md` (243 lines, the only file).
Records read through `./recs-db show`, at the store as of 2026-12-08.

## What the skill reifies, and the records it rests on

`UC-114 §4, §5: Reify a change to the system`
- §4: the agent finds each place in the reification that cites a record the change superseded or retired, or says a term it superseded
- §5: the agent writes a plan that reifies the change and brings each place found up to date, each step of it citing the records it reifies

It also enters at `UC-114 §2a: Reify a change to the system` (no reification modality in AGENTS.md: ask the record keeper through `UC-104: Answer a question the agent raises`, then name it in AGENTS.md), and it hands off to `Reify a change to the system §6` (the agent carries out the plan). §1–§3 (settling the change, `UC-88: Change the standing records`) are recs-brainstorming's; the skill starts where every decision the change needs stands (§3 done, or §3a).

Records it must rest on:
- `ADR-88 §Context, §Decision, §Consequences: A plan keeps the citations it was written with`: every word and citation in a plan stays as written when a sweep runs; a plan may cite a withdrawn record, its reader follows the record's status to its successor; every sweep skips plans. With rework.org "** Plans" (2026-12-08): a plan is never brought up to date; when a record changes, a new plan is written.
- `BR-65 §4: Withdrawn records, abandoned records and plans hold no invalidated sentence` (a plan's sentence is not invalidated by a record change).
- `BR-61: Only standing records count in a decision` (the business rule `Reify a change to the system` gives for §5 and §6).
- `ADR-89 §Decision: The agent speaks in the ubiquitous language`; `BR-62: A concept goes by one term`; `BR-64: New terms wait for the record keeper's agreement`; `BR-83: Words their bounded context already has are not offered as candidates`.
- `UC-104: Answer a question the agent raises`, `UI-38: The reply that brings the record keeper a question`, `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`, `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`, `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`.
- `UL-81: Reification` (Record reification), `UL-82: Reification modality` (Record reification), `UL-54: Sweep` (Record management), `UL-80: Citation` (Record management), `UL-63: Section` (Record management), `UL-68: Invalidated sentence` (Record management), `UL-51: Withdrawn` (Record management).
- `ADR-119 §Consequences: The code reification skills are a prototype adapted from superpowers`: how the prototype serves the use case steps stands in no record and changes without a record change. Most of the skill's form (bite-sized steps, header, mandatory sections, commits, handoff) is this prototype part.
- `ADR-120 §Decision: Keep the order of the skills in a skill flow beside them`: the handoff out of this skill is an edge of the skill flow, citing `Reify a change to the system §6`.
- `DD-36: A category is one of the kinds of record, named by its prefix` and `DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`: features, user workflows and message catalog records are no longer proposed.

## Changes

### (a) Stale record citations and old identifiers

1. **SKILL.md:122–125 (Reading List example)** — now `UW-3: [title]` "the workflow this plan implements", `ADR-12`, `F-7` "the surface being built", `MSG-4` "the exact refusal text". Records: `DD-40` (no F, UW or MSG is proposed any more); `SG-2` (sections after the identifier). Change: the example lists a use case cited with its steps and extensions (`UC-n §3, §3a: …`), the business rule with its examples, the UI record that gives the words, an I/O format, a data description, an architectural decision, each with the sections that bear; placeholder identifiers in the `EX-` form SG-2 and SG-3 use.
2. **SKILL.md:135 (Cataloged-Text Ordering example)** — "`MSG-4: [title]`". Change: the UI record that gives the exact words.
3. **SKILL.md:152 (Task Structure)** — "**Records:** `F-7: [title]`; `ADR-12: [title]`". Records: `Reify a change to the system §5` (each step cites the records it reifies), `SG-2`. Change: cite the use case step or extension and its spokes, with sections.
4. **SKILL.md:191 (commit example)** — "`UW-3: [title]` requires every order checked on arrival." Change: cite a use case step or a business rule; also the body restates the record (see (e) 3).
5. **SKILL.md:33–36** — "`recs-db context <WORKFLOW-OR-FEATURE-ID>`" returns "ADRs, ubiquitous terms, sub-features, and catalog error messages". recs-db's usage: `context USE-CASE`; run on `Reify a change to the system` it returns the use case, the business rules it cites, the use cases it calls and the terms it uses, and no architectural decision. Change: `./recs-db context UC-n` (run from `recs_db/`) for the use case the change starts from, plus `search` and `cited-by` to find the architectural decisions, UI, I/O and data description records that bear; each record then opened with `show` before it is cited (AGENTS.md "Records are read through recs-db").
6. **SKILL.md:38–42** — "`recs-db stale-citations`… Ensure no records cited in the plan are superseded." No such command. `check citations` lists standing records that cite one no longer standing; it does not read a plan or the reification. Records: `BR-61`, `UC-114` minimal guarantee (no change to the reification rests on a record that does not stand). Change: before saving, `show` each record the plan cites and confirm it is Accepted; one that is not stops the plan (`lineage` gives its successor).

### (b) Old forms and words

1. **SKILL.md:3 (description)** — "Use when you have a spec or requirements for a multi-step task". Change: trigger on `Reify a change to the system §5`: every decision the change needs stands, and the reification is to be changed; "spec or requirements" are not the project's words.
2. **SKILL.md:14** — "commonly user workflows, architectural decisions, features, a ubiquitous language, and a message catalog; the project's AGENTS.md names its actual set and where it lives". Change: the kinds AGENTS.md now lists (UC, BR, DD, IO, UI, PERF, SG, UL, BC, ADR), read from the records store with `./recs-db` (`projection KIND`, `show`), never from files.
3. **SKILL.md:18, 220 (missing feature record)** — "A task that builds surface … cites the feature record for it. Where no feature covers that surface…" and "Surface with no feature record stops the plan". Records: `DD-40`; the "Where each thing about a use case is held" table (rework-material/agents-md-moved.md, filed under recs-writing-records): what a person is shown and the exact words of a refusal is a UI record, the form of a file, request or answer an I/O format, a rule a business rule. Change: a task cites the use case step or extension it reifies and the business rule, UI, I/O or data description record that holds what it builds; where none holds it, the plan stops (see (c) 3).
4. **SKILL.md:18** — "raised with the user, to be routed through recs-brainstorming and written with recs-writing-records". Change: "the record keeper" (`UL-6: Record keeper` (Record management)), asked through `UC-104` (see (c) 3).
5. **SKILL.md:20, 211–222** — "realization modality", "realization". Records: `UL-81`, `UL-82` (TRF-124). Change: "reification modality", "reification".
6. **SKILL.md:26, 66, 228** — "`docs/plans/YYYY-MM-DD-<feature-name>.md`", "`# [Feature Name] Implementation Plan`". Change: name the plan after the change (or the use case it starts from); "feature" is a retired category.
7. **SKILL.md:101, 106 (Do Not Modify)** — "Lists the project's record files", "`[path to each record file]`". Records are in the store behind the service. Change: the executor sends no recs-db write command (`propose`, `supersede`, `revise`, `accept`, `abandon`, `retire`); a record changes only through `UC-88: Change the standing records`, at the record keeper's direction (`UC-114 §6b: Reify a change to the system`). Where the project keeps its store in the repository (this one: `records/store`, rework.org "Where a record change lives"), that path is listed too.
8. **SKILL.md:128–143 (Cataloged-Text Ordering)** — "user-facing text the project catalogs — error messages, refusals"; "the catalog record". Change: "the exact words a UI record gives"; the UI record's wording stands first (through `UC-88`, `Reify a change to the system §3`), and the test asserts it. Heading renamed in the project's words (no word chosen here; see findings).
9. **SKILL.md:49** — "sweep the agreed word everywhere in one pass". Keep "sweep" (`UL-54: Sweep` (Record management) stands), but per AGENTS.md "Which skills to use", any sweep of an agreed term goes through recs-writing-records; the plan names it, does not do it.
10. **SKILL.md:93–94 (How to Speak)** — "**[term]** — [the record's meaning]". Record: `SG-2` (a term is given with its bounded context after its citation, in parentheses). Change: each term as its citation and bounded context, then its meaning.

### (c) Behaviour the use cases now require that the skill lacks

1. **Find the places that cite a superseded or retired record, or say a superseded term (`Reify a change to the system §4`)** — the skill has nothing on it. Change: before writing tasks, the agent searches the reification (confined to the directories the reification lives in, not the repository root: AGENTS.md on worktrees, filed under recs-using-git-worktrees) for each identifier the change superseded or retired (`lineage`, the proposal's records via `./recs-db proposal TRF-n`) and each term it superseded, and lists each place found.
2. **The plan brings each place found up to date, each step citing what it reifies (`Reify a change to the system §5`)** — the skill plans only new behaviour. Change: a task, or the opening of each task, repoints each place found to the successor and the sections that carry what the site rests on, or removes it for a retired record.
3. **Stops go through `UC-104: Answer a question the agent raises`** — SKILL.md:16, 18, 20, 109–110 say "raised with the record keeper", "raise it with the user", "STOP and raise it". Records: `UC-114 §2a, §6b: Reify a change to the system` call `UC-104`; rework.org "** Framing a question": every stop for the record keeper's decision calls it. Change: each stop (a record that disagrees with the plan, no record holding what a task builds, no reification modality) is asked through `UC-104`, its reply as `UI-38` gives, with an example card as `SG-1` gives, and citations as `SG-2` and `SG-3` give; the agent then waits and acts on nothing the question leaves open (`UC-104` minimal guarantee).
4. **A plan never changes (`ADR-88`; rework.org "** Plans")** — the skill says nothing about it. Change: once saved, a plan is not edited; a sweep skips it; it may later cite a withdrawn record. When a record it rests on changes (for instance through `UC-114 §6b`), a new plan is written against the standing records, and the old one stays as written.
5. **Only standing records count (`BR-61`)** — see (a) 6; and "Open each record with `show` before you cite a section of it" (AGENTS.md) for every Reading List entry. The plan's Reading List tells the executor to read each with `./recs-db show ID`, since the records are not files.
6. **Citations in the plan as `SG-2` gives** — the Reading List (SKILL.md:115) asks for record names but not the sections; `Reify a change to the system §5` asks each step to cite the records it reifies. Change: every citation carries the sections it means, on one line, in backticks.
7. **Words (`BR-83`, `UC-104 §3b`)** — SKILL.md:50 "first combine terms the project already owns" holds; add that a candidate is checked against the terms of its bounded context and offered through `UC-104` §3b, never written before agreement (`BR-64`).
8. **Handoff as a skill-flow edge (`ADR-120`)** — SKILL.md:224–243 offers two execution skills. When the skill flow is written (rework.org "Improvements": `skills/skill-flow.dot` was never written), the handoff cites `Reify a change to the system §6`. No text change needed beyond keeping the two skill names.

### (d) Text moved out of AGENTS.md that this skill should take

`rework-material/agents-md-moved.md` files nothing under recs-writing-plans. Text filed elsewhere that this skill depends on, without taking it:
- "Where each thing about a use case is held" and "Which category a record belongs in" (recs-writing-records): the skill points a task at the right spoke (UI, I/O, BR, DD) by that table; it should refer to it, not copy it.
- The comment rule in full (recs-test-driven-development, recs-requesting-code-review): SKILL.md:197–205 "Snippets carry code, not comments" already agrees with it; keep a pointer, not a copy.
- The worktree note on confining a sweep (recs-using-git-worktrees): bears on (c) 1.

### (e) Text the skill holds that belongs elsewhere or should go

1. **SKILL.md:20, last two sentences** — "ask the record keeper to choose one, and once they have, name it in AGENTS.md. Files already in the project are not a choice." `UC-114 §2a` holds this now and recs-brainstorming meets it first (§2). Keep only a pointer to the use case; "Files already in the project are not a choice" stands in no record (findings).
2. **SKILL.md:44–50 (Speak using the ubiquitous language)** — restates `ADR-89`, `BR-62`, `BR-64`, which AGENTS.md also states. Shorten to the citations and what is particular to a plan.
3. **SKILL.md:186–194, 209 (commit example)** — the body "`UW-3: [title]` requires every order checked on arrival" restates a record beside its citation. Commits stand in no record (`ADR-119 §Consequences`); keep Tim Pope's rules, but the example should cite, not paraphrase.
4. **SKILL.md:16** — "never 'fix' a record to fit the plan" stays, worded as `UC-114` minimal guarantee ("No record change stands before the record keeper agrees to it").
5. **SKILL.md:221** — "Reference relevant skills with @ syntax": a superpowers leftover with nothing behind it in this project; drop or replace with the recs-* skill names.

## Findings for the record keeper

1. **`UC-114 §6b: Reify a change to the system` and the "** Plans" ruling disagree.** §6b2 says the record keeper changes the standing records with the decision, "back to 6": carry on with the same plan. The ruling says when a record changes a new plan is written, which would be "back to 4" or "back to 5".
2. **`ADR-88: A plan keeps the citations it was written with` says only half the ruling.** Its Decision covers sweeps ("leave every word and every citation in a plan as written when a sweep runs"); that a new plan is written when a record changes stands in no record.
3. **No extension at `UC-114 §5: Reify a change to the system`.** Writing the plan can turn up a decision no record holds, or a record that disagrees with the plan; only §6b covers this, and only while carrying out the plan.
4. **Which skill owns `UC-114 §4: Reify a change to the system` is unsettled.** It sits between brainstorming (§1–§3) and the plan (§5). rework.org "Improvements" ("Plan just in time") puts the citation pass at the start of each card; nothing decides it.
5. **No recs-db command serves §4.** `check citations` reads standing records, not the reification; finding the places that cite a superseded or retired record, or say a superseded term, is a search the agent does by hand.
6. **`context USE-CASE` leaves out architectural decisions.** A use case has no edge to an ADR, so `ADR-88` does not appear in `context UC-114`; a planner relying on `context` misses the decisions that bear.
7. **No record says a test asserts a UI record's exact words, or that the words stand before the code.** The old AGENTS.md said it of the message catalog ("Tests assert this text, so it changes here before it changes in code"); the new category text for a user interface record says only "with its exact words". The skill's Cataloged-Text Ordering rests on it. The heading also needs a word in place of "cataloged text"; none is proposed here.
8. **"Files already in the project are not a choice" (of reification modality)** stands in no record; `UC-114 §2a` says only that the record keeper chooses.
9. **`BR-65 §1: Withdrawn records, abandoned records and plans hold no invalidated sentence`** gives a "standing user workflow" in its Given, a category no longer proposed. An example only, but it reads as if user workflows still stand.
10. Not records, noted in rework.org "Improvements": "Plan just in time" (index cards, steps worked out on reaching a card) and "Planning checks where the code sits" would reshape this skill if the record keeper takes them up.

## Estimate

Medium rewrite. The mandatory-section and task scaffolding stays (prototype, `ADR-119 §Consequences`); about half the sections change words or citations, and two new pieces are added (finding the places per `UC-114 §4`, and the plan that never changes per `ADR-88`), and every stop goes through `UC-104`.

Riskiest change: (c) 1–2, finding and planning the places that cite superseded or retired records. No recs-db command does it, which skill owns `Reify a change to the system §4` is unsettled (finding 4), and a search from the repository root reaches other worktrees.
