# recs-tdd-and-debugging: how recs-test-driven-development and recs-systematic-debugging should change

Analysis only; no skill was changed. Records read through `./recs-db show`
on 2026-12-07 (store as of TRF-124).

## What the skills reify

`UC-114 §6, §6a, §6b: Reify a change to the system`
- §6: the agent carries out the plan in the project's reification modalities, checking each step against the records it cites
- §6a: a check fails; 6a1: the agent finds the cause before changing the reification; back to 6
- §6b: carrying out the plan turns up a decision no record holds; 6b1: the agent asks the record keeper through `UC-104: Answer a question the agent raises`; 6b2: the record keeper changes the standing records (`UC-88: Change the standing records`); back to 6

- recs-test-driven-development reifies `Reify a change to the system §6` where the reification modality (`UL-82: Reification modality`) is code: the failing test is the check of a plan step against the records it cites. Its hand-off to recs-verification-before-completion is `Reify a change to the system §7` (show the reification and how it was checked).
- recs-systematic-debugging reifies `Reify a change to the system §6a` (find the cause before changing the reification). Where the cause is a decision no record holds, or code that disagrees with a record, it leaves through `Reify a change to the system §6b`.
- Both are prototype skills under `ADR-119 §Consequences: The code reification skills are a prototype adapted from superpowers`: how they serve the steps (red-green-refactor, the four phases, the supporting techniques) stands in no record and changes without a record change. Only the parts that touch the records are measured below.

Records the skills must rest on (each opened with `show`):
- `UC-114: Reify a change to the system` (§6, §6a, §6b, minimal guarantee, success guarantee)
- `UC-104: Answer a question the agent raises`, with `UI-38: The reply that brings the record keeper a question`, `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`, `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`, `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
- `UC-88: Change the standing records` (the record keeper's, not the agent's)
- `BR-61: Only standing records count in a decision`
- `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`, `BR-83: Words their bounded context already has are not offered as candidates`, `ADR-89: The agent speaks in the ubiquitous language`
- `ADR-88: A plan keeps the citations it was written with`
- `ADR-120: Keep the order of the skills in a skill flow beside them` (the hand-offs between these skills are edges of the skill flow)
- `DD-36: A category is one of the kinds of record, named by its prefix` (the kinds a skill may name)
- `UI-34: The reply that tells the record keeper why a write rule refused a change` as a worked instance of a UI record holding a refusal's words
- Rulings in `rework.org`: "A refusal is an extension at the step that detects it" (Shape of the Stone reshape); "Cataloged text goes. ... NO FAILING TEST ABOUT THE USER INTERFACE WITHOUT THE UI RECORD IT ASSERTS" (The user interface in the skills); "A business rule example cites the UI record that holds the message a person sees" (No interface decision records); the comment rule (AGENTS.md, "How to work on the reification").

## Changes

### (a) Stale record citations and old identifiers

Neither skill cites a real record. The invented identifiers are in the retired form.

1. `recs-test-driven-development/SKILL.md:67-77` — worked example "entry MSG-4 covers a refund requested after the return window". No message catalog record can stand (`MSG` has no standing records; the ruling dissolves the catalog into UI records). Rewrite with an invented business rule ("A refund is given only inside the return window"), the use case extension that refuses the refund, and the UI record holding the refusal's words, each by an `EX-` record name as `UI-34` and `UI-38` write their examples.
2. `recs-test-driven-development/SKILL.md:158, 262, 360, 365` — "rejects an empty email (MSG-3)". Same retirement; and see (c) 4 for where the citation goes.
3. `recs-systematic-debugging/SKILL.md:218` — `ADR-12: One connection per client`: form is right under `SG-2: A citation gives a record's record name...`; switch the prefix to `EX-` for consistency with the records' own invented examples (optional).

### (b) Old forms and words

4. `recs-test-driven-development/SKILL.md:16` — "such as user workflows, architectural decisions, features, a ubiquitous language, or a message catalog". `DD-36` names the kinds now standing: use cases, business rules, data descriptions, I/O, UI, performance, style guide, ubiquitous language, architectural decisions, bounded contexts. Replace the list; say "the records sit upstream of the tests" via `Reify a change to the system §6`.
5. `recs-test-driven-development/SKILL.md:49-77` "The Record Is the Red Phase" and its Iron Law line 57 "NO FAILING TEST ABOUT CATALOGED TEXT WITHOUT THE RECORD IT ASSERTS". The ruling replaces it word for word: "NO FAILING TEST ABOUT THE USER INTERFACE WITHOUT THE UI RECORD IT ASSERTS". It reaches everything a UI record holds; "character for character" applies to wording, and a test about layout or style asserts the UI record by its own means. Rewrite the section on that rule.
6. "cataloged text" / "catalog" at lines 51, 60, 63, 65, 175, 341, 365, 438 — each becomes "the UI record's text" or "the UI record". Line 404 "matches its record's current text exactly" becomes "its UI record's".
7. "human partner" at `recs-test-driven-development/SKILL.md:26, 415, 442`, `testing-anti-patterns.md:37, 259`, `recs-systematic-debugging/SKILL.md:220, 243` — the term is "record keeper" (`UL-6: Record keeper`); `BR-62` allows no synonym.
8. "feature" in the description (`recs-test-driven-development/SKILL.md:3`) and lines 21, 174, 224, 254, 398. Feature records are retired; the word now reads as a retired category. Use "behaviour" or "a plan step"; the description could name `Reify a change to the system §6` as the occasion ("Use when carrying out a plan step that changes code"). Wording of the description is the skill author's; the clash is what to fix.
9. `recs-test-driven-development/SKILL.md:265` — "cite the records or workflow steps the file walks". "Workflow steps" becomes "use case steps and extensions", cited per `SG-2`.
10. `recs-systematic-debugging/SKILL.md:98-115` — "Workflow" there is a CI workflow, not the record kind. Harmless, but `BR-62` in a skill that also says "use case": consider "CI job".
11. The comment rule's heading is "How to work on the reification" in AGENTS.md; neither skill says "realization", so nothing to sweep there. "Sweep" (`UL-54: Sweep`) is a standing term and stays.

### (c) Behaviour the use cases now require that the skills lack

12. **Assert only standing records.** `UC-114` minimal guarantee ("no change to the reification rests on a record that does not stand") and `BR-61: Only standing records count in a decision`. `recs-test-driven-development/SKILL.md:51, 60` say "the record first ... then the test goes red". Add: the RED asserts the UI record's text once it stands (accepted through `UC-109: Agree to a proposal`), never a proposed record's.
13. **The agent does not propose unbidden.** `recs-test-driven-development/SKILL.md:65` "propose the entry first", `:60` "see recs-writing-records", `:419` "propose, wait (recs-writing-records)". The use case is `Reify a change to the system §6b`: the agent asks through `UC-104: Answer a question the agent raises`; the record keeper changes the standing records (`UC-88`). Replace each with that route.
14. **Where a refusal lives.** Teach the three places a refusal is held, per the rulings: the extension of the use case step that detects it, the business rule that says what is refused, and the UI record that holds the words a person sees. The test asserts the UI record's wording; its citation line cites the business rule, "whatever user interface record gives the words of its refusal" (comment rule, `rework-material/agents-md-moved.md`).
15. **The test's citation goes above the check, not in its name.** `recs-test-driven-development/SKILL.md:157-158, 262` put "(MSG-3)" at the end of the test name. AGENTS.md: "A test's check message says what the check asserts; the record it rests on is a citation line above the check", and a citation is a record name (`SG-2`), never a bare identifier. Replace the "Cites its record" row and requirement with the citation-line form. (How a test is named is open; see findings.)
16. **Debugging reads the records through recs-db, and the right ones.** `recs-systematic-debugging/SKILL.md:72-77` "Check the Records". Add: open with `./recs-db show` the records the failing step of the plan cites, and `./recs-db context` of the use case it is in; read only standing ones (`BR-61`).
17. **Debugging's exits follow `Reify a change to the system §6a, §6b`.** A cause in the code: fix it under recs-test-driven-development, back to §6. A cause that is a decision no record holds, or code disagreeing with a record: §6b, asking through `UC-104` framed as `UI-38` and `SG-1` give (vision, use case step, terms, business rule, Given/When/Then card, question). `recs-systematic-debugging/SKILL.md:76` "the remedy starts at the record, with the record keeper" and `:218-220` "Raise the question against that record ... with your human partner" become that route. The current text uses no question card; `SG-1` replaces the numbered-steps example of the old AGENTS.md with Given/When/Then.
18. **"No root cause" handling.** `recs-systematic-debugging/SKILL.md:291` "Implement appropriate handling (retry, timeout, error message)". An error message a person sees is a UI record's to hold (change 5), and new handling behaviour is a decision: §6b, not an implementation choice.
19. **Citing to the record keeper.** Wherever either skill has the agent tell the record keeper about a record (debugging Phase 4.5, TDD "When Stuck"), add that the reply cites per `SG-2` and `SG-3`.
20. **Reification modality.** `Reify a change to the system §2` reads the modalities from AGENTS.md. recs-test-driven-development is the code modality's check; for skill text the project uses recs-skills-test-driven-development. A one-line pointer avoids running code TDD on skill text.
21. **Plans.** Neither skill edits a plan. If debugging leads to a record change (§6b2), nothing in the skills should tell the agent to update the plan in place (`ADR-88`; ruling of 2026-12-08: "when a record changes, a new plan is written"). See findings on the conflict with §6b2.

### (d) Text moved out of AGENTS.md that these skills should take

22. `rework-material/agents-md-moved.md`, "recs-test-driven-development and recs-requesting-code-review: the comment rule, in full". recs-test-driven-development should take it (reworded "realization" to "reification"), in place of `SKILL.md:265` and checklist lines 406-407. Key sentences it gains: a comment is a citation and nothing else; never restates what it points at; one record to a line; cite the section carrying the claim; where the claim rests on a business rule, cite the business rule whatever UI record gives the refusal's words; "Assume any other comment is wrong" with the subagent search; a test's check message is a comment for this rule; the knowledge base paragraph. AGENTS.md keeps the brief form, so the skill is where the full rule and its reasons live.
23. Nothing filed under recs-systematic-debugging. The worktree passage ("a worktree's tests read the main tree's modules") is filed under recs-using-git-worktrees; it bears on a debugging session that sees green or red for code it never touched, so recs-systematic-debugging could point to that skill under "Check Recent Changes / Environmental differences" (a pointer, not the text).

### (e) Text the skills hold that belongs elsewhere or should go

24. "Speak using the ubiquitous language" (`recs-test-driven-development/SKILL.md:79-85`, `recs-systematic-debugging/SKILL.md:268-274`) — the same three bullets twice, and a third time in AGENTS.md "No new term without agreement", which every session loads. It also lags AGENTS.md: it lacks `BR-83` (candidates spelled like no term of their bounded context). Either drop both copies (AGENTS.md carries it) or cut to one line pointing at `ADR-89` and `BR-64`. Restating is where the three drift apart.
25. `recs-systematic-debugging/condition-based-waiting.md:97-107` — "Comment explaining WHY" as a requirement, and the example's prose comments ("200ms = 2 ticks at 100ms intervals - documented and justified"). This teaches the comment the comment rule forbids. Replace with: the timing fact goes into `docs/knowledge-base/` (with the run that shows it) and the comment is a citation of that heading.
26. Prose comments inside "good" examples teach the same thing: `defense-in-depth.md:57` "In tests, refuse git init outside temp directories"; `testing-anti-patterns.md:88, 143, 206`; `condition-based-waiting-example.ts:1-3, 38, 138-157`. The skill text is this project's reification, and the comment rule binds every site. The BAD/GOOD markers are teaching annotations of the skill, not of the code they show; the explanatory comments inside GOOD examples should go.
27. `recs-systematic-debugging/find-polluter.sh:2-4, 21-44` — a script shipped in the skill with prose comments. Same rule: usage text belongs in the script's usage output, the rest goes.
28. "Real-World Impact" (`recs-systematic-debugging/SKILL.md:308-314`, `condition-based-waiting.md:109-115`) — figures from a superpowers session, not established here. Under the knowledge base's standard ("an entry says ... where that came from"), they are unsourced claims; drop, or keep as superpowers' provenance. `ADR-119` leaves this free; low priority.

## Findings for the record keeper

- **The refusal rule is a ruling, not a record.** "NO FAILING TEST ABOUT THE USER INTERFACE WITHOUT THE UI RECORD IT ASSERTS" is open (`[ ]`) in `rework.org`, and no standing record says that a test asserts a UI record's wording, or that a business rule example cites the UI record holding the message. Under `ADR-119 §Consequences: The code reification skills are a prototype adapted from superpowers`, "a part of the prototype that must hold is raised as a record change"; this looks like one.
- **`UC-114 §6b: Reify a change to the system` and the plans ruling.** 6b2 returns to step 6 to carry out the same plan after the record keeper changes the standing records; the 2026-12-08 ruling says "when a record changes, a new plan is written". Back to 6, or back to 5? Debugging's exit through 6b depends on the answer.
- **`DD-36` and `DD-40` still admit message catalog records.** `DD-36: A category is one of the kinds of record, named by its prefix` lists `msg` (and `f`, `uw`); `DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges` §v3 refuses only `f` and `uw`, so a message catalog record can still be proposed, against the ruling that dissolves the catalog into UI records.
- **How a test is named.** `rework.org` lists "Is a test named after the business rule example it checks ('The one where…')?" as an open improvement. The skill's current "(MSG-3)" suffix must go (change 15); what replaces it in the name is not decided.
- **No use case for a defect found outside a plan.** recs-systematic-debugging is for "any bug, test failure, or unexpected behavior". `Reify a change to the system §6a` covers a check that fails while carrying out a plan. A bug the record keeper reports in running code enters at step 1 (trigger "wants the system to do something it does not yet do") only loosely. Whether that is the intended route is for the record keeper.
- **No terms for "use case", "business rule", "UI record", "test", "check".** The skills need these words; `DD-36` names the categories in its docstrings, but the ubiquitous language has no term for any of them, and `Reify a change to the system §6, §6a` say "check" without an edge to a term. A finding, not a proposal.
- **The skill flow is missing.** `ADR-120: Keep the order of the skills in a skill flow beside them` names `skills/skill-flow.dot`, which was never written (`rework.org`, Improvements). The edges these skills would hold: recs-systematic-debugging to recs-test-driven-development at `Reify a change to the system §6a`; recs-test-driven-development to recs-verification-before-completion at `Reify a change to the system §7`.
- **No evals.** `evals/cases/` has no case for either skill; the changes above would land with no eval written first. The record keeper skipped evals on purpose for this pass; noted only.

## Estimate

recs-test-driven-development: **medium** — one section rewritten ("The Record Is the Red Phase" and its worked example), the comment rule taken in, words swept, the naming convention and its table row replaced. The red-green-refactor body stays (`ADR-119`).
recs-systematic-debugging: **small to medium** — "Check the Records", Phase 4.5 and "No Root Cause" rerouted through `UC-114 §6a, §6b` and `UC-104`; supporting files' comments cleaned.

Riskiest change: change 5 with 14 and 15, the red phase. It moves the target of a test's assertion from a single catalog entry to a UI record, with the business rule as the citation line, and it rests on a ruling no record yet holds and on a naming question still open. Written ahead of those records, the skill would teach a form the record keeper has not agreed to.
