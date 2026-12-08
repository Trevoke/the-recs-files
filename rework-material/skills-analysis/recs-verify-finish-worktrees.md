# recs-verify-finish-worktrees: how the three skills should change

Skills: `skills/recs-verification-before-completion/SKILL.md` (172 lines),
`skills/recs-finishing-a-development-branch/SKILL.md` (256 lines),
`skills/recs-using-git-worktrees/SKILL.md` (247 lines). Each is one file;
none has prompts, templates or scripts. Read against AGENTS.md as cut today,
`rework-material/agents-md-moved.md`, `rework.org`, and the standing records
through `./recs-db`. Analysis only; no skill changed.

## 1. What the skills reify, and what they rest on

`UC-114 §6, §6a, §7, §8, §8a: Reify a change to the system`
- §6: the agent carries out the plan in the project's reification modalities, checking each step against the records it cites
- §6a: a check fails; the agent finds the cause before changing the reification; back to 6
- §7: the agent shows the record keeper the reification and how it was checked
- §8: the record keeper agrees
- §8a: the record keeper declines the reification; the agent and the record keeper settle what differs; back to 3

Its success guarantee: "the reification does what those records say, checked
against them, and cites no record the change superseded or retired."

- `recs-verification-before-completion` reifies `Reify a change to the system §7`
  (show the reification and how it was checked), the checking half of §6, and
  the success guarantee's "cites no record the change superseded or retired".
  It hands §6a to `recs-systematic-debugging`.
- `recs-finishing-a-development-branch` comes after `Reify a change to the system §8`
  (the record keeper agrees) and must carry §8a (declined: back to 3, not
  back to the code). What it does after agreement — merge, push, keep,
  discard — no step holds (finding F1).
- `recs-using-git-worktrees` serves `Reify a change to the system §6` (the
  place where the plan is carried out). No step names isolation.

The three are prototype skills: `ADR-119 §Consequences: The code reification skills are a prototype adapted from superpowers`
- §Consequences: each prototype skill serves the steps of a use case; how it serves them stands in no record and changes without a record change; a part that must hold is raised as a record change.

So most of what these skills do (gates, options, directory order) needs no
record; it must only not contradict one.

Records the skills must rest on (each opened with `show`):

- `UC-114: Reify a change to the system` — above.
- `UC-104: Answer a question the agent raises` — every stop for the record keeper's decision (`Reify a change to the system §6b` calls it); its 9a ("the answer needs a record change") is where a finding goes.
- `UC-88: Change the standing records` — `Reify a change to the system §3` and §6b2 call it; §8a goes back to 3, so a declined reification can end in a record change.
- `UI-38: The reply that brings the record keeper a question` and `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then` — the form of any question these skills raise.
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` and `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant` — how the §7 reply cites what each change reifies.
- `BR-61: Only standing records count in a decision` — the business rule `Reify a change to the system` gives at 5 and 6; a check against a record rests on a standing one.
- `ADR-88: A plan keeps the citations it was written with` — a plan is checked against, never brought up to date (`rework.org`, "Plans", 2026-12-08).
- `ADR-89 §Decision: The agent speaks in the ubiquitous language`, `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`, `BR-83: Words their bounded context already has are not offered as candidates` — the "Speak using the ubiquitous language" section in all three.
- `ADR-90 §Consequences: The system lives apart from any project that uses it`
  - §Consequences: the skills cite no project's records, this repository's included; every example is invented; a rule one project needs goes in that project's AGENTS.md.
- `ADR-120 §Decision: Keep the order of the skills in a skill flow beside them` — where the hand-offs between these skills, and the steps they reify, are cited (the file was never written; `rework.org`, "Improvements").
- `UL-81: Reification` (Record reification), `UL-82: Reification modality` (Record reification), `UL-54: Sweep` (Record management), `UL-80: Citation` (Record management).

Because of `The system lives apart from any project that uses it §Consequences`,
the changes below put behaviour in the skill text in the records' words, and
put the citations of `Reify a change to the system` steps in the skill flow,
not in the shipped skill text.

## 2. Changes

### (a) Stale record citations and old identifiers

None of the three skills cites a record by identifier. The one stale
reference is a command:

- a1. `recs-verification-before-completion/SKILL.md:53-54` and `:69`: "recs-db stale-citations", "Record citations valid | recs-db stale-citations: 0 stale citations". `recs-db` has no `stale-citations`; its `check citations` lists standing records that cite one no longer standing — records, not the reification. The success guarantee of `Reify a change to the system` asks that the reification cite no record the change superseded or retired, and `Reify a change to the system §4` finds those places. Change: drop the command (CONTRIBUTING: no tool command is baked into a skill); the row becomes "each record the reification cites stands: opened fresh, its status read; for one that does not, its successor found by its lineage" — the project's command for it named in its AGENTS.md. See finding F3.

### (b) Old forms and words

- b1. `recs-verification-before-completion/SKILL.md:68`, `:120-121`: "Cataloged text conforms", "Work touches text the project catalogs (error messages, refusal text)". The message catalog is gone; the exact words of what a person is shown, a refusal included, are a user interface record's (`UI-38: The reply that brings the record keeper a question` is the model: "Say '…'"). Change: "Text a user interface record gives conforms | that record read fresh; the test asserts its current exact words".
- b2. `recs-verification-before-completion/SKILL.md:67`, `:117-119`: "Requirements met | Line-by-line checklist", "Re-read plan → Create checklist → Verify each". `Reify a change to the system §6` checks each plan step against the records it cites. Change: "Each plan step checked against the records it cites, each opened fresh" in place of "requirements" and "checklist".
- b3. `recs-verification-before-completion/SKILL.md:144-148`: "your human partner said …", "Missing requirements shipped - incomplete features", "Honesty is a core value. If you lie, you'll be replaced." Superpowers residue: "human partner" is the record keeper (`UL-6: Record keeper` (Record management)); "requirements"/"features" name retired forms. Change: remove the section, or keep one line naming the record keeper.
- b4. `recs-finishing-a-development-branch/SKILL.md:42-43`: "a decision made, a workflow step that went otherwise, a missing term, refusal text that changed". Change: "a decision no record holds, a step or extension that went otherwise, a missing term, a business rule, the words a person is shown, the form of a file or a piece of data" — use case, business rule, user interface, I/O format, data description.
- b5. `recs-finishing-a-development-branch/SKILL.md:3`, `:10`, `:82`; `recs-using-git-worktrees/SKILL.md:3`, `:156`, `:220`: "implementation is complete", "Implementation complete", "Ready to implement <feature-name>", "starting feature work". Not record forms in the strict sense, but "feature" was a record kind until this week. Change: "the reification" / "the change" (`UL-81: Reification` (Record reification)); git's `feature/auth` branch names may stay.
- b6. `recs-finishing-a-development-branch/SKILL.md:73`, `:217`; `recs-using-git-worktrees/SKILL.md:41`, `:174`: "Ask User", "confirm with the user". Change: "the record keeper".
- b7. All three, "Speak using the ubiquitous language" (`verification:133-139`, `finishing:184-190`, `worktrees:159-165`): "Propose candidates, wait, then sweep the agreed word everywhere in one pass." AGENTS.md now says candidates are "built from terms the ubiquitous language already defines, none spelled like a term of its bounded context" (`BR-83: Words their bounded context already has are not offered as candidates`); a rename is a successor through `recs-writing-records`, and the reification side of it is `Reify a change to the system §4`. Change: candidates per `Words their bounded context already has are not offered as candidates`, the agreed word going through `recs-writing-records` and the reification's places found as that step does. "Sweep" itself stands (`UL-54: Sweep` (Record management)).

No occurrence of EARS, user workflow, falsified, realization, "part" for section, "link" for edge, or org files on disk in the three skills. ("linked packages" at `worktrees:37`, `:126-132` is npm/raco linking, not an edge; it stays.)

### (c) Behaviour the use cases require that the skills lack

- c1. `recs-verification-before-completion`, no section: `Reify a change to the system §7` — show the record keeper the reification and how it was checked. The skill speaks only of "claims" to an unnamed reader. Change: add the step: the reply gives the diff of the reification, each change beside the record and sections it reifies, cited as `A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` and `A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant` give; then each check run, with its fresh output; then each situation left open, one line each. No user interface record gives this reply (finding F2); the shape here is the prototype's, per `The code reification skills are a prototype adapted from superpowers §Consequences`.
- c2. `recs-verification-before-completion`, no section: `Reify a change to the system §8` — then wait for the record keeper's agreement. Change: the skill ends on the §7 reply and waits; nothing is merged, pushed or claimed done before agreement.
- c3. `recs-verification-before-completion` and `recs-finishing-a-development-branch`, no section: `Reify a change to the system §8a` — declined: settle what differs, back to 3. The skills have no "declined" path. Change: on a decline, the agent does not patch the reification on its own reading; it settles what differs with the record keeper, asking through `UC-104: Answer a question the agent raises` where no record settles it, and where the answer needs a record change (`Answer a question the agent raises` 9a) goes through `recs-writing-records` (`UC-88: Change the standing records`); then back to `recs-brainstorming`/`recs-writing-plans` as step 3 onward gives. A new plan is written, not the old one edited (`ADR-88: A plan keeps the citations it was written with`; `rework.org`, "Plans").
- c4. `recs-verification-before-completion/SKILL.md:69` (with a1): the success guarantee's "cites no record the change superseded or retired" as a check of its own, before the §7 reply.
- c5. `recs-verification-before-completion/SKILL.md:78`, `:92`, `:123-124`: "read it fresh" is right; add that a check rests only on a standing record (`BR-61: Only standing records count in a decision`): a proposed record is not yet a record to check against.
- c6. `recs-verification-before-completion`, "Red Flags"/"Key Patterns": `Reify a change to the system §6a` — a failing check: find the cause before changing the reification. Change: on a failed check, hand to `recs-systematic-debugging`; never edit until the claim passes.
- c7. `recs-finishing-a-development-branch/SKILL.md:18-58` (Step 1): the gates run before the options, but nothing requires the record keeper's agreement (`Reify a change to the system §8`). Change: Gate 0 — the record keeper agreed to the reification shown by `recs-verification-before-completion`. Today `recs-executing-plans:49-50` and `recs-subagent-driven-development:85` hand straight to this skill, skipping §7–§8 (their groups' concern; flagged so the skill flow carries the order).
- c8. `recs-finishing-a-development-branch/SKILL.md:40-56` (Gate 2, "findings raised"): "raised with the record keeper" has no form. Change: each is raised through `Answer a question the agent raises`, framed as `UI-38: The reply that brings the record keeper a question` gives, one situation at a time with the others on `Also open:` lines; one that needs a record change goes through `recs-writing-records`. "Finding" is not a term of the records; the skill may say "a situation that needs the record keeper's decision" (the trigger of `Answer a question the agent raises`).
- c9. `recs-finishing-a-development-branch/SKILL.md:24-26`, `:113`: the gate is "tests pass". The reification modality need not be code (`UL-82: Reification modality` (Record reification)). Change: "the project's checks for its reification modalities, as its AGENTS.md names them, pass".
- c10. `recs-finishing-a-development-branch`: an internal contradiction to fix with the rest. Step 5 (`:170`) cleans the worktree for options 1, 2, 4; the quick reference (`:197`), Common Mistakes (`:224-225`) and Red Flags (`:247`) keep it for option 2. Pick one (superpowers keeps it for 2).

### (d) Text moved out of AGENTS.md that these skills should take

From `rework-material/agents-md-moved.md`, "recs-using-git-worktrees: a worktree's tests, and sweeps":

- d1. Take into `recs-using-git-worktrees` "Run Project Setup"/"Verify Clean Baseline" (`:104-149`), merging with `:126-132`: "A second worktree gives a second index and does not, on its own, give a second copy of the code under test. Where the ecosystem links a package to one path, every test run resolves it there whatever directory it starts in, and a worktree's tests read the main tree's modules, reporting green or red for code the run never touched." The skill's `:126-132` says the same more weakly ("may resolve"); keep one wording.
- d2. Take into `recs-using-git-worktrees`, a new short section: "With both [a second index and a second copy of the code under test], two agents may write at once; with only the index, the second is testing the first's code and nothing says so." It ties to the one-writer rule AGENTS.md keeps and `recs-subagent-driven-development` owns ("One writer per worktree").
- d3. Take into `recs-using-git-worktrees`, a new section on what a worktree is to a sweep: "A worktree sits under a directory `.gitignore` holds. It is a second checkout … A sweep walking the tree from the root therefore edits a branch nobody is working on while the main tree reports clean. Confine a sweep to the directories it means … Repair reaches the other worktree with `git -C <path>` from this one." The skill already makes the directory ignored (`:56-72`), so it is the skill that creates the hazard. Say "reification" where the text would say "realization". It bears equally on `Reify a change to the system §4` (finding places in the reification); `recs-writing-records` may want a pointer.
- d4. Do NOT take: "This project's evals copy the skills from the `skills/` beside their own `evals/` into each run's project, so a worktree's evals run that worktree's skills; run them from the worktree's own `evals/`." It is a fact of this project (`The system lives apart from any project that uses it §Consequences`: a rule one project needs goes in its AGENTS.md; CONTRIBUTING: no project facts in a skill). Its place is this repository's AGENTS.md or the project-only `recs-skills-*` skills (finding F5).
- d5. `recs-using-git-worktrees/SKILL.md:30-39` ("Check AGENTS.md" for worktree requirements) stays: it is how d4-like facts reach the skill.

Nothing filed under "recs-verification-before-completion" or "recs-finishing-a-development-branch" in the moved file.

### (e) Text the skills hold that belongs elsewhere or should go

- e1. The "Speak using the ubiquitous language" section, identical in all three (and in other recs-* skills). `ADR-89 §Decision: The agent speaks in the ubiquitous language` has the skills tell the agent; AGENTS.md now carries "No new term without agreement" every reply. Keep one line pointing at it, or keep the section and align it with b7; do not let three copies drift.
- e2. `recs-verification-before-completion/SKILL.md:141-148` ("Why This Matters", failure memories): superpowers' own history; goes (b3).
- e3. `recs-finishing-a-development-branch/SKILL.md:96-98`: "Commit and PR text follow Tim Pope's rules … Conventional-commit types … are welcome." No record holds a commit style; it is a project fact, so it belongs in a project's AGENTS.md (`The system lives apart from any project that uses it §Consequences`), or stays as prototype detail.
- e4. `recs-verification-before-completion/SKILL.md:45-51`, `recs-finishing-a-development-branch/SKILL.md:26`, `recs-using-git-worktrees/SKILL.md:108-145`: ecosystem command lists (npm, cargo, pytest, raco). CONTRIBUTING allows them as examples; keep, marked as examples.
- e5. The worktree paragraphs in `skills/recs-kickstart/agents-seed.md:487-500` duplicate d1–d3. Once the skill takes them, the seed keeps only the project-fact slot ("record here how this project does it"). That is the kickstart group's change; flagged.

## 3. Findings for the record keeper

- F1. No step of `Reify a change to the system` holds what follows the record keeper's agreement at §8: merging, pushing, keeping or discarding the branch. `recs-skills-finishing-a-development-branch` says so outright ("No step of the workflow holds what comes after; this skill does, until a record does"). `The code reification skills are a prototype adapted from superpowers §Consequences` lets the prototype do it without a record; whether "the reification reaches the project's main line" belongs in the success guarantee or a step is the record keeper's to say.
- F2. No user interface record gives the reply at `Reify a change to the system §7` (the reification and how it was checked), though `rework.org` (2026-11-27, "the agent's reply at those steps has a UI record") asks for one where a step's reply has a layout. `UI-38: The reply that brings the record keeper a question` is the only reply of its kind.
- F3. No command finds the places in a reification that cite a record no longer standing (`Reify a change to the system §4` and its success guarantee); `recs-db check citations` covers standing records only. The verification skill's `stale-citations` points at a command that no longer exists. Whether this is a `recs-db` check, an eval check, or skill text alone is open.
- F4. `The system lives apart from any project that uses it §Consequences` says the skills cite no project's records, this repository's included, while the brief (and `rework.org`) expects the skills to ask through `Answer a question the agent raises`, frame per `The reply that brings the record keeper a question`, and reify `Reify a change to the system` steps. The two meet only if the skill text says the behaviour in words and the skill flow of `Keep the order of the skills in a skill flow beside them §Decision` carries the citations — and that file was never written (`rework.org`, "Improvements"). Until it is, nothing ties these skills to the steps they reify.
- F5. The evals-in-a-worktree fact (d4) left AGENTS.md today filed under `recs-using-git-worktrees`, but it is a project fact the shipped skill may not carry; nothing in the project now says it. It wants a home in AGENTS.md or in `recs-skills-*`.
- F6. `UL-54: Sweep` (Record management) stands and `ADR-88: A plan keeps the citations it was written with` uses it, while the brief lists "sweep" among old words and `Reify a change to the system §4` says "finds each place … " with no edge to the term. Whether "sweep" stays the word for the reification side of a rename is open.
- F7. `recs-skills-verification-before-completion` and `recs-skills-finishing-a-development-branch` (project-only) still cite `UW-20261015-nkb5 §6, §7: Realize a change to the system`, an identifier from before the migration; their successor is `Reify a change to the system` §7, §8, §8a. Outside this group's skills; noted for whoever owns them.

## 4. Estimate

- `recs-verification-before-completion`: medium — a new §7/§8/§8a ending (c1–c3), the citations check rewritten (a1/c4), the residue cut (b3).
- `recs-finishing-a-development-branch`: small to medium — an agreement gate (c7), the raising of situations through `Answer a question the agent raises` (c8), the decline path (c3), kinds and words (b4–b6), the cleanup contradiction (c10).
- `recs-using-git-worktrees`: small — the moved paragraphs (d1–d3) and two word swaps.

Overall: medium.

Riskiest change: c1–c3, turning verification from "evidence before any claim" into the §7 reply and the §8 wait, with the §8a decline going back to the records rather than to the code. It reorders the hand-off from `recs-executing-plans` and `recs-subagent-driven-development` (which today go straight to finishing), has no user interface record to measure the reply against (F2), and no skill flow to hold the order (F4).
