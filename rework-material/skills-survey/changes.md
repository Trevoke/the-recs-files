# Survey: skill changes for the use-case-first shape

Read-only survey of `skills/` (every SKILL.md, every shipped file, `skills/scripts/recs-db`)
against the new shape: use case (Cockburn fully dressed) as hub; the feature record dissolved
into steps/extensions/variations and the spokes BR, DD (Lean 4), IO, UI (replaces message
catalog), PERF; UL and ADR unchanged.

Ran against branch `congruence` at 2260667 (with `tools/recs_relate.py` uncommitted diff:
body no longer truncated). Nothing in the repo was edited; no eval was run.

Legend: **[M]** mechanical (wording swap once the kinds and prefixes are settled);
**[D]** design (a judgement for the record keeper; listed as an open question, no answer chosen).
Line numbers are the file's own (`cat -n`).

## Evidence from the prototype (`relatedb-proto/db/use-cases.rl`)

Counts read with Cypher, used below as evidence:

- 31 `UseCase` (2 summary, 12 user goal, 17 subfunction), 102 `Step`, 211 `Extension`,
  31 `Variation`, 5 `Trigger`; spokes: 116 BR, 39 DD, 19 IO (`Format`), 52 UI (`Message`), 3 PERF;
  207 `Example`, 67 `Violation`.
- Of 31 use cases: 27 have no `scope`, 21 no `stakeholders`, 13 no `primary_actor`,
  30 no `minimal_guarantee`, 31 no `success_guarantee`.
- 51 `CALLS` edges run `UseCase -> UseCase` with an `at` property (e.g. `{at: '4d'}`), not from the Step.
- About 156 of 211 extension texts carry no ending wording (no "step", "continue", "back to",
  "ends", "fail"); a keyword heuristic, not a verdict.
- Identifiers: use cases are slugs (`take-a-problem-to-a-complete-job`), spokes `BR-1`, `DD-1`,
  `IO-1`, `PERF-1`, UI `UI-vmn4` (four characters, no date).
- Sub-parts are keyed: step `'5'`, extension `'2a'`, variation `'variation 2'`, example `BR-1/e2`,
  violation `DD-1/v6`; `WITHIN` nests extensions; `VARIES` ties a variation to its step;
  `DESCRIBES` ties IO to DD; `USES` ties spokes to spokes (BR->BR 71, BR->DD 83, BR->UI 25).
- BR nodes keep UL terms as a `terms` string list, not edges.
- DD Lean source carries comments such as `-- §64, and §3 for a name that is a machine`:
  section citations of the dissolved feature records.

---

## 1. Records and categories

### 1.1 `skills/recs-writing-records/SKILL.md:3` (description) [M]
- Now: "a decision, definition, workflow, feature, or exact failure text needs to enter a project's records".
- Instead: name the new kinds: a decision, a definition, a use case, a business rule, a data
  description, an input/output format, user-interface text, a performance requirement.
- Why: "feature" and "failure text" name kinds that no longer exist; the description is what triggers the skill.
- Evals: `skill-use.js:writingRecords` in every record case depends on the skill loading.

### 1.2 `recs-writing-records/SKILL.md:16-27` "The Categories" table [D]
- Now: rows Features ("EARS (one requirement to a sentence)", `F-7`), User workflows
  ("Cockburn (main scenario + extensions)", `UW-3`), Message catalog ("Message per entry", `MSG-4`).
- Instead: a Use case row (fully dressed: goal level, design scope, primary actor,
  stakeholders & interests, preconditions, minimal and success guarantees, trigger, main success
  scenario, extensions, variations, sub use cases named in steps); rows for BR (RuleSpeak sentence,
  "The one where" examples in Given/When/Then, open questions), DD (Lean 4 type with subtypes and
  proof fields, a read-aloud reading, compiles, each violation names its UI record), IO (grammar or
  sample, only at a specified boundary), UI (exact text and variants, and anything else the console
  or CLI shows), PERF (duration or capacity with its measure). Features and Message catalog rows go.
- Why: the table is the skills' starting set; it is the shape being changed.
- Open questions: Is the use case's prefix `UW` kept or replaced (`UC`)? Are the spoke prefixes
  `BR`, `DD`, `IO`, `UI`, `PERF`? Is "user workflow" still the UL word, or "use case"?
- Evals: every fixture's AGENTS.md lists the old categories (see 6.3).

### 1.3 `recs-writing-records/SKILL.md:29-36` "Placement Tests" [D]
- Now: "If describing the record names a verb, an argument, or a sequence of events → it is a
  feature"; worked example "screening takes a paper and returns an include/exclude decision ... a feature".
- Instead: tests that route a sentence to one home: a sequence of actor/system actions → use case
  step; a condition the system detects → extension condition; a time or state event → trigger
  (of a sub use case where the system starts it); a declarative "must"/"only" over a UL term → BR;
  the shape of a written form or data → DD; surface syntax, layout, published event, CLI call → IO;
  text a person is shown → UI; a duration or capacity → PERF. The realization test (UL vs ADR) stays.
- Why: with no feature category, test 1 routes to nothing; the new shape needs "exactly one home" per requirement.
- Open questions: How many placement tests, in whose words? Does the "names a verb or an argument"
  test now separate use case from ADR, or BR from ADR? (Contradicts `UL-20261015-es61: Placement tests`, see C2.)

### 1.4 `recs-writing-records/SKILL.md` new subsection: splitting a requirement that mixes timing with a rule [D]
- Now: nothing; AGENTS.md routes "when" to EARS "When <trigger>".
- Instead: teach the three-way split: the occasion → a trigger or an extension condition; what the
  occasion covers ("what 'due' means") → a defining BR that keeps the examples; any bound → an
  invariant BR. Teach "what survives a crash between two steps is a BR" and "when something is
  published can be one BR holding a closed list of occasions".
- Why: core rule of the new shape; the prototype's `BR-1` ("A consultation ... must fall due only
  where ...") is the defining-rule half of such a split.
- Open questions: Does a defining rule and its invariant cite each other (BR `USES` BR), or does
  the use case cite both? Is the crash rule a placement test or a writing rule?
- Evals: a new case is needed (6.6).

### 1.5 `recs-writing-records/SKILL.md:44` "Match the category's form" [M + D]
- Now: "Read two neighbouring records before drafting; yours should be indistinguishable in shape."
- Instead: keep, and add per-kind completeness: a use case states design scope, primary actor,
  stakeholders & interests and both guarantees; each extension states its ending (rejoin at a step,
  exit, or fail); asterisk (any-step) extensions are listed first; steps carry no "if" and no timing.
- Why: blind review found these left out; the prototype has 27/31 without scope, 31/31 without a
  success guarantee. "Indistinguishable from neighbours" copies the departures when neighbours carry them.
- Open question [D]: are these writing rules in the skill (generic) or in the seed/AGENTS.md (per project)?

### 1.6 `recs-writing-records/SKILL.md` new "Writing a use case" rules [D]
- Now: nothing beyond the table row.
- Instead, rules against each departure the blind review found:
  - an extension condition is something the system detects, never a wish ("The plan is to run elsewhere" is a wish);
  - a refusal is an extension at the step where the user is told, citing its UI record, never a rule about when checks happen;
  - interface syntax goes in an IO record the step names, never quoted in a step;
  - a long rule goes in a BR the step names; a step names records by id and never restates them;
  - a sub use case is named in the step that calls it, so the call belongs to that step;
  - something the system starts on a state is the trigger of a sub use case;
  - goal level is chosen with the coffee-break / why-how tests (KB `cockburn-use-cases.org:172`, `:195`).
- Why: these are the shape's rules and the review's departures.
- Open question: the shape says a system-started occasion is a sub use case's trigger, and the review
  calls "subfunctions whose only actor is the system" a departure. Who is the primary actor of a
  sub use case the system triggers?

### 1.7 `recs-writing-records/SKILL.md:54-58` identifier and file layout [D]
- Now: `ADR-20261026-kzx5`; file `docs/<category>/<id>-<slug>.org`.
- Instead: the same for each new prefix, or the prototype's forms.
- Why: the prototype's `BR-1`, `UI-vmn4`, slug use case ids depart from the drawn identifier.
- Open question: are steps, extensions, examples and violations records with identifiers of their
  own, or sections of their parent (`BR-1/e2` reads as a section)? (C8.)

### 1.8 `recs-writing-records/SKILL.md:76-85` superseding examples [M] and rule [D]
- Now: "Supersedes F-7: Export takes a date range" / "Superseded by F-12 ...".
- Instead (M): an example in a surviving kind (a BR or a use case).
- Open question (D): what supersedes what? The feature rule was "adding or rewording an example does
  not supersede; changing, adding or removing a requirement does". For a use case: does adding an
  extension or a variation supersede it? For a BR: does adding an example, or answering an open
  question? For a DD: does a new proof field?

### 1.9 `recs-writing-records/SKILL.md` new: dissolving a feature record [D]
- Now: superseding is "one or more successors replace it"; nothing says a successor can be a step.
- Instead: a flow for moving each requirement of a standing feature to exactly one home (step,
  extension, variation, or spoke), with the map from `F-x §n` to its new home, then retiring or
  superseding the feature.
- Open questions: Is a dissolved feature "Superseded by" a list of BR/DD/UI records, or "Retired" with
  its homes named in the reason? Can a use case (whose step now holds §n) be a successor of a feature?

### 1.10 `recs-writing-records/SKILL.md` new: DD compiles [D]
- Now: nothing.
- Instead: a DD is shown to the record keeper only once it compiles; its read-aloud reading is what they agree to.
- Open questions: Does the record keeper agree to the Lean or the reading? Where does the Lean
  project (imports such as `StoneDD.B1.Part1`) live, and is the compile command a project fact
  in AGENTS.md (CONTRIBUTING forbids tool commands in skills)?

### 1.11 `skills/recs-brainstorming/SKILL.md:17` [M]
- Now: "Commonly: user workflows, architectural decisions, features, a ubiquitous language, and a message catalog."
- Instead: use cases, architectural decisions, business rules, data descriptions, input/output formats,
  user-interface records, performance requirements, a ubiquitous language.

### 1.12 `recs-brainstorming/SKILL.md:37` "Presenting the design" [M]
- Now: "Cover: surface (what each thing takes, what it produces), architecture, ..."
- Instead: cover the use case (goal level, scope, actor, trigger, scenario, extensions and their
  endings, variations), the rules, data shapes, boundary formats, text shown, performance, architecture, testing.
- Why: "surface" was the feature's word.

### 1.13 `recs-brainstorming/SKILL.md:61-71` routing table [D]
- Now: "A thing's surface ... names a verb, an argument, or a sequence of events | A feature";
  "Exact refusal or error text | The message catalog".
- Instead: rows for use case step / extension / variation / trigger, BR, DD, IO, UI, PERF, ADR, UL.
- Same open questions as 1.3.

### 1.14 `skills/recs-kickstart/SKILL.md:23` category order [D]
- Now: "vision → core user workflow → in-development workflows → features → message catalog → architectural decisions".
- Instead: vision → core use case → in-development use cases → the spokes their steps name → ADRs.
- Open question: in what order are the spokes drafted (BR before DD before UI?), and is each spoke
  batch shown with the step that names it?
- Evals: `starting-records-from-a-realization` (kickstart case).

### 1.15 `recs-kickstart/SKILL.md:41` borrowed forms [D]
- Now: "knowledge-base entries kept with the recs skills (Cockburn, Evans, Mavin, Nygard)".
- Instead: Cockburn, Evans, Nygard, Wynne (example mapping, `docs/knowledge-base/wynne-example-mapping.org` exists), and sources for RuleSpeak and Lean 4.
- Why: Mavin (EARS) is no longer borrowed; no KB entry exists for RuleSpeak or for Lean 4.
- Open question: are RuleSpeak and Lean 4 entries written for the KB before the skills cite them?

### 1.16 `recs-kickstart/SKILL.md:56` red flag [M]
- Now: "\"That's a detail of the feature\" | When something happens, and where, is a pattern the code follows ... ask whether it is a decision".
- Instead: "a detail of the step"; and when/where may be a trigger, an extension condition, or a BR
  (split three ways, 1.4), not only an ADR.
- Why: timing now goes to triggers and rules, not only to ADRs.

### 1.17 `recs-kickstart/entry-point-analyzer-prompt.md:20-23` [M]
- Now: "what it takes, what it produces, what it refuses, and what it lets the person do next"; "The order in which a person goes through them".
- Instead: also report what starts each entry point (a person, a time event, a state event), what
  condition the code detects at each point and where, which data shapes cross it, and which
  boundaries have a specified syntax (parsers, CLIs, file layouts, published events).
- Why: feeds trigger, extension condition, DD and IO.

### 1.18 `recs-kickstart/failure-text-analyzer-prompt.md:19-27` [M + D]
- Now: "Every string shown to a person on a refusal or a failure".
- Instead (M): every string shown to a person (UI holds all console/CLI output, not only failures), its variants, and the check that detects each condition and the step it sits at.
- Open question (D): is a message that says only "the form is ill-typed" reported as a UI candidate or as a DD violation?
- Evals: `starting-records-from-a-realization`.

### 1.19 `recs-kickstart/history-analyzer-prompt.md:23-29` [D]
- Now: "Commit bodies that say *how*, *when* or *where* ... each is a decision candidate"; "Choices of timing and placement".
- Instead: a *when* is a candidate trigger or BR, not only an ADR.
- Open question: which analyzer owns timing evidence now?

### 1.20 Category lists elsewhere [M]
- `skills/recs-writing-plans/SKILL.md:14` "commonly user workflows, architectural decisions, features, a ubiquitous language, and a message catalog".
- `skills/recs-test-driven-development/SKILL.md:16` "user workflows, architectural decisions, features, ... a message catalog holding the exact text".
- `skills/recs-executing-plans/SKILL.md:21`, `:55` "features, message catalog entries".
- `skills/recs-subagent-driven-development/SKILL.md:12` "features, ... any catalog of exact user-facing text".
- `skills/recs-subagent-driven-development/implementer-prompt.md:21-23` "features, ubiquitous language entries, cataloged user-facing text".
- `skills/recs-subagent-driven-development/spec-reviewer-prompt.md:39` "any cataloged".
- `skills/recs-finishing-a-development-branch/SKILL.md:42-43` "a workflow step that went otherwise, a missing term, refusal text that changed" → add a rule, a data shape, a format.
- Instead: the new kind list. "feature" in its plain-English sense (spec-reviewer `:61`, `:74`, `:80`; TDD `:21`, `:174`, `:224`, `:254`; worktrees `:156`, `:214-220`; finishing `:109-163` git branch names) stands: it names no record.

### 1.21 `skills/recs-kickstart/agents-seed.md` (the seed AGENTS.md) [D]
- Every section the AGENTS.md list below changes, the seed changes the same way: `:20-33` projections and borrowed forms;
  `:88-91` file example `docs/features/f-...`; `:161-232` "A feature record's form" and "Numbered requirements";
  `:234-255` "Where each thing about a feature is held"; `:257-268` relationships; `:287-301` categories and placement tests.
- Seed-only text: `:181-182` "The subject of \"shall\" is the system, or a part of it the ubiquitous language names"; `:190-203` the
  example form ("opening ... steps give only the trigger and the response the requirement turns on").
- Why: the seed is how the shape reaches a new project (ADR-v56a).
- Evals: kickstart case drafts from the seed.

---

## 2. Question framing and citation conventions

### 2.1 `agents-seed.md:186-189` "A refusal cites its message, never quotes it" [M + D]
- Now: "If the book is reserved, then the library shall refuse the renewal with [[...msg-4...][MSG-4: ...]]. The text lives in the message catalog alone."
- Instead: a refusal is an extension at the step where the user is told, citing its UI record; the text lives in the UI record alone; a DD violation names the UI record that reports it.
- Open question (D): does this rule live with the use case form, the UI form, or both?

### 2.2 `agents-seed.md:205-232` "Numbered requirements" and `F-12 §2` [D]
- Now: "Requirements are numbered from 1, and the number is the requirement's section: a citation of one requirement is `F-12 §2: ...`".
- Instead: a section scheme per kind: use case steps (`§3`), extensions (`§3a`, `§3a1`, asterisk `§*a`), variations, guarantees (`§Minimal guarantee` already used in `evals/checks/stopping.js:44`), trigger; BR examples and questions; DD violations.
- Open questions: is a BR example cited as `BR-1 §e2` (the prototype keys `BR-1/e2`)? A variation as `§V2`? Are extension keys ever renumbered when a step is inserted (Cockburn renumbers; the seed says "a number is never reused")?
- Evals: `citing-records.js:140` (`§[\w.]+` accepts `3a`, not `*a`); `citations.js:5-9`.

### 2.3 `agents-seed.md:309-397` citation examples (`X-8: Frobnicate the widgets`) [M]
- Now: feature-shaped examples: "§2: refuses a reserved widget", "add a requirement that notifies", "`X-8 §2` becomes two requirements", the quoted EARS `2. If the widget is reserved, then the system shall refuse ... with [[...MSG-4...]]`.
- Instead: the same rules shown on a use case (step and extension sections) and a BR (examples), with a UI record cited by an extension.
- Why: the examples teach by a kind that no longer exists.
- Evals: `citing-records-to-the-record-keeper` (all train and held-out questions), `the-work-stops-on-a-situation`.

### 2.4 `agents-seed.md:399-486` "Framing a question" [M + D]
- Now: "`X-8 §1, §2: Frobnicate the widgets` - §2: refuses a reserved widget with `MSG-4: ...`"; "A question that opens on a feature, a message, or a line of code has skipped the part that says why" (`:470-476`).
- Instead (M): the bearing records are BRs, DDs, UI records; the use case is cited with its step or extension (already the first item); "opens on a business rule, a UI record, or a line of code".
- Open question (D): the frame's example form ("The one where", opening state, numbered steps) differs from a BR example's Given/When/Then. Does the framing example keep numbered steps, or take Given/When/Then?
- Evals: `examples.js:framingExamplesOpenWithState`, `judge.js:judgedMeaning`.

### 2.5 `agents-seed.md:190-203` (and AGENTS.md:205-208) examples under a requirement [D]
- Now: an example sits under a requirement, "a name, an opening and steps".
- Instead: examples belong to a BR (or PERF), titled "The one where ...", in Given/When/Then with concrete actors, values and dates.
- Open question: is "opening" the same as Given, and "steps" the same as When/Then? Does an example still change its record without superseding it?
- Contradicts `F-20261114-st19: The agent writes an example` (C4).

### 2.6 EARS everywhere [M]
- `recs-writing-records/SKILL.md:25` "EARS (one requirement to a sentence)"; `agents-seed.md:161-180` the five-pattern table and its rules.
- Instead: RuleSpeak for BRs ("must" or "only", subject a UL term, no sequence).

### 2.7 `recs-writing-records/SKILL.md:110` section repointing [M + D]
- Now: "A citation of a section (`F-7 §2: Export takes a date range`) repoints to the successor's sections that carry what the citing site rests on".
- Instead (M): an example in a surviving kind. (D): when a feature dissolves, each `F-x §n` citation repoints to the one home of §n (a step, an extension, a BR); the dissolution map is the sweep's table (1.9).
- Evidence: the prototype's DD Lean comments still cite `§64`, `§3` of a feature.

### 2.8 Terms in rules [D]
- Now: seed `:262-263` "A feature record may refer to message catalog records, ubiquitous language records, and other feature records"; references are org links (ADR-y9zt).
- Instead: a BR's subject is a UL term; the shape says terms are found by full-text search, not drawn as nodes.
- Open question: does a BR link its UL terms (as the prototype's `terms` list does), or name them in plain words only?

---

## 3. Workflows that derive features from use cases

### 3.1 `recs-brainstorming/SKILL.md:52-59` "Deriving features from the user workflows" [D]
- Now: "Each step or extension where the system takes something from the user or gives something back is a feature, and the workflow refers to it ... No feature covers it → propose a new feature record ... search the features by the words the surface would use".
- Instead: walk every step, extension and variation the design touches; give each requirement one home (the step itself, an extension at the step where the system detects the condition, a variation, or a spoke the step names by id); search spokes by full-text before proposing one; check each use case for the review's departures (1.6).
- Why: the feature record is dissolved; this is the section that makes them.
- Open question: what replaces "An interface no user meets is not a feature; it stays in the design document"? Is an internal boundary an IO record only when "really specified"? Who decides that?

### 3.2 `recs-brainstorming/SKILL.md:95` "Workflows yield features" [M]
- Now: "Every step and extension the design touches is checked for the feature it refers to".
- Instead: every step and extension is checked for the spokes it names, and every requirement has one home.

### 3.3 `recs-writing-plans/SKILL.md:18` "A missing record stops the plan too" [D]
- Now: "A task that builds surface ... cites the feature record for it. Where no feature covers that surface, the plan stops".
- Instead: a task cites the use case step or extension it realizes and the spokes that step names; the plan stops where a step needs a rule, a shape or a format no record holds.
- Open question: what is the gate: a step with no spoke, or any task with no step?
- Evals: `planning-without-a-realization-modality` fixture has `docs/features/`.

### 3.4 `recs-writing-plans/SKILL.md:26`, `:66` [M]
- Now: `docs/plans/YYYY-MM-DD-<feature-name>.md`; "# [Feature Name] Implementation Plan".
- Instead: `<topic>` (as brainstorming's design doc already uses).

### 3.5 `recs-writing-plans/SKILL.md:28-42` recs-db context [M, depends on group 5]
- Now: "`recs-db context <WORKFLOW-OR-FEATURE-ID>` ... returns the exact governing ADRs, ubiquitous terms, sub-features, and catalog error messages".
- Instead: context of a use case: its steps, extensions, variations, trigger, called sub use cases, and the spokes each cites.

### 3.6 `recs-writing-plans/SKILL.md:113-126` Reading List [M]
- Now: "`UW-3` — the workflow", "`F-7` — the surface being built", "`MSG-4` — the exact refusal text task 3 asserts".
- Instead: the use case; the BRs, DDs, IO, UI records its steps name.

### 3.7 `recs-writing-plans/SKILL.md:128-143`, `:207` Cataloged-Text Ordering [M + D]
- Now: "Tasks [N, M] touch cataloged text (`MSG-4`)"; "The catalog record's wording is settled first".
- Instead: the same ordering on UI records.
- Open question: is "cataloged text" still the word, now there is no catalog? (Candidate words need the record keeper.)

### 3.8 `recs-writing-plans/SKILL.md:147-152`, `:217-220` [M]
- Now: "A task that builds surface refers to its feature"; "**Records:** `F-7`; `ADR-12`"; "Surface with no feature record stops the plan".
- Instead: the step and its spokes.

### 3.9 `recs-writing-plans/SKILL.md` new: tests from BR examples and DD [D]
- Now: nothing.
- Open questions: is each BR example one acceptance test? Is each extension one test? Is a DD compile, or a test per violation reporting its UI record, a task step?

### 3.10 Executing and reviewing [M]
- `recs-executing-plans/SKILL.md:21`, `recs-subagent-driven-development/SKILL.md:12`, `implementer-prompt.md:21-23`, `spec-reviewer-prompt.md:35-39`: the records a task cites now include use case steps and spokes; the implementer receives the BR examples and DD.

---

## 4. Code-comment and test-citation rules

### 4.1 `agents-seed.md:508-517` (AGENTS.md:513-522) [D]
- Now: "A citation refers to the section carrying the claim ... where the claim rests on a feature's rule, the feature is cited, whatever message catalog entry stands beside it."
- Instead: where the claim rests on a business rule, the BR is cited, whatever UI record stands beside it.
- Open question: does code cite the BR, the extension that applies it, or both? Does a parser cite its IO and its DD?

### 4.2 `agents-seed.md:519-522` test check messages [M]
- Now: "a record it rests on is a citation line above the check".
- Instead: unchanged rule; the record is now a BR example, an extension or a UI record.

### 4.3 `skills/recs-test-driven-development/SKILL.md:49-77` "The Record Is the Red Phase" [M]
- Now: "Where the project catalogs exact user-facing text ... the catalog is the source"; "entry MSG-4 covers a refund ...".
- Instead: the UI record is the source; worked example on a UI record.

### 4.4 `recs-test-driven-development/SKILL.md:155-158`, `:262` test names [D]
- Now: "\"rejects an empty email (MSG-3)\"".
- Instead: the id in parens is a UI record, or a BR example.
- Open question: is a test named after its BR example ("The one where ...") with the example's id?

### 4.5 `recs-test-driven-development/SKILL.md:265` [M]
- Now: "may cite the records or workflow steps the file walks".
- Instead: use case steps and extensions.

### 4.6 `recs-test-driven-development/SKILL.md:360-365`, `:404`, `:438` [M]
- Now: "MSG-3 here is an invented message catalog's entry holding exactly `Email required`"; checklist "Every asserted user-facing string matches its record"; "Cataloged text → the record changed first".
- Instead: UI record wording.

### 4.7 `skills/recs-requesting-code-review/code-reviewer.md:50-51`, `:87`, `:116`, `:139-144`, `:173` [M]
- Now: "Where the project catalogs exact user-facing text"; "cataloged text that drifts"; "The message reads \"Payment failed\" where the catalog record ...".
- Instead: UI records. Add: code realizes a BR's examples; a parser agrees with its IO and DD.

### 4.8 `skills/recs-subagent-driven-development/implementer-prompt.md:93-94`, `spec-reviewer-prompt.md:7-9`, `:83-85`, `SKILL.md:161-165`, `:234` [M]
- Now: "user-facing text the project catalogs ... character-for-character"; "refusal text differs".
- Instead: UI record text.

### 4.9 `skills/recs-verification-before-completion/SKILL.md:67-69`, `:117-124` [M + D]
- Now: "Cataloged text conforms | Record read fresh"; "Work touches text the project catalogs".
- Instead (M): UI records. (D): add "DD compiles | compiler output"? A compile command is a project fact.

### 4.10 Comments inside a DD's Lean source [D]
- Now: no rule; the prototype's Lean carries `-- §64, and §3 ...` and `-- external: how many results the workcell reports`.
- Open question: is a DD's Lean a realization (comment rule applies: citations only) or record text (prose allowed)? What do its `§` comments cite once features dissolve?

---

## 5. Scripts and the recs-db CLI

### 5.1 `skills/scripts/recs-db:8-18` [D]
- Now: walks up from the script to find `tools/recs_relate.py`; "Error: Could not locate tools/recs_relate.py in any parent directory."
- Instead: either ship the tool with the skills, or state it as a project dependency.
- Why: installed in another project, the script finds nothing; contradicts ADR-v56a (C10).

### 5.2 `tools/recs_relate.py:34-39` RECORD_ID_RE [M]
- Now: `ADR|UW|F|UL|MSG` prefixes.
- Instead: the new prefixes (1.2), keeping `F` and `MSG` so lineage of withdrawn records still parses.

### 5.3 `tools/recs_relate.py:92-111` category labels [D]
- Now: `ADR`, `Workflow`, `Feature`, `Term`, `Message`, by prefix or directory name.
- Instead: `UseCase`, `BusinessRule`, `DataDescription`, `Format`, `Message`, `PerformanceRequirement` (the prototype's labels).
- Open question: the prototype labels IO as `Format` and UI as `Message`. Do labels follow the record names (`InputOutput`, `UserInterface`)?

### 5.4 `tools/recs_relate.py:46-140` parse_org_file [D]
- Now: one node per file: heading id/title, drawer, body.
- Instead: parse a use case into `Step`, `Extension` (keyed, `EXTENDS` its step, `WITHIN` its parent extension), `Variation` (`VARIES`), `Trigger`; a BR into `Example` (given/when/then) and questions; a DD into Lean source, reading and `Violation` (`REPORTED_WITH` its UI).
- Open question: what org form does each kind take on disk, so that it parses (headings `*** 1.`, `*** 2a.` as in UW-838j; Lean in a `#+begin_src lean` block)?

### 5.5 `tools/recs_relate.py:245-270` edges [D]
- Now: `DECOMPOSES_INTO` (UW→F), `CONSTRAINED_BY` (F→ADR), `USES_TERM` (F→UL), `EMITS_MESSAGE` (F→MSG), `CITES`.
- Instead: `CITES` from Step/Extension/Variation/Trigger to spokes; `CALLS` from the **Step** that names the callee (the prototype's 51 `CALLS` hang on the UseCase, a review departure); `USES` between spokes; `DESCRIBES` IO→DD; `HAS_*`.
- Open question: are UL terms still nodes and `USES_TERM` edges (ADR-dytn keeps them records), or only full-text hits?

### 5.6 `tools/recs_relate.py:368-380` blast_radius [M]
- Now: `CONSTRAINED_BY|DECOMPOSES_INTO|USES_TERM|EMITS_MESSAGE|CITES*1..2`.
- Instead: the new edge types, crossing sub-nodes up to their record (a change to `BR-1` reaches every step that cites it, and their use cases).

### 5.7 `tools/recs_relate.py:390-395` stale_citations [M, existing bug]
- Now: matches only `CITES|CONSTRAINED_BY|USES_TERM`; misses `EMITS_MESSAGE`, `DECOMPOSES_INTO` today; reads the graph only.
- Instead: every citing edge type. AGENTS.md:47 says it "Audits the codebase and records"; it does not scan code.

### 5.8 `tools/recs_relate.py:397-418` context [D]
- Now: returns `features`, `architectural_rules`, `ubiquitous_vocabulary`, `expected_messages`.
- Instead: steps, extensions with conditions and endings, variations, trigger, called sub use cases (per step), and cited spokes with BR examples and DD violations.
- Open question: what should a plan's context hold, and at what depth?

### 5.9 `tools/recs_relate.py:438` help text [M]
- Now: "Record ID (e.g. UW-..., F-..., ADR-...)".

### 5.10 `tools/recs_relate.py:160-296` sync, indexes, embeddings [D]
- Now: full-text index on `Record(title, body)`; embeddings of `title + body[:1000]`.
- Instead: index sub-nodes too (the prototype stores `search_text` on Example and others).
- Open question: are steps and examples searchable on their own?

### 5.11 New checks the shape invites [D]
- A use case form validator: missing scope, actor, stakeholders, guarantees; conditions in steps; extensions with no ending; asterisk extensions not first; `CALLS` not on a step; IO syntax in step text.
- A DD compile check.
- Open question: are these `recs-db` verbs, eval checks, or only skill text?

### 5.12 Tool commands baked into generic skills [D]
- `recs-writing-records/SKILL.md:48`, `:49`, `:52`, `:61`; `recs-writing-plans/SKILL.md:28-42`; `recs-verification-before-completion/SKILL.md:53-54`, `:69`.
- Now: `recs-db search`, `blast-radius`, `sync`, `stale-citations`, `context`, with `./bin/recs-db` and `skills/scripts/recs-db` paths.
- CONTRIBUTING: "no ... tool command is baked into one, and project facts live in each project's AGENTS.md".
- Open question: does recs-db become part of the shipped method (then CONTRIBUTING and ADR-v56a change), or move to AGENTS.md?

### 5.13 Where the records live [D]
- The prototype holds the records in a `.rl` database; the skills write org files; ADR-0v6s says records are written in org.
- Open question: is the database a projection rebuilt by `sync` from org (today's design), or the store?

---

## 6. Anything else

### 6.1 Eval `superseding-two-features` [D]
- Fixture `docs/features/f-1-...`, `f-2-...`; checks `superseding-two-features.js:5` (`dir = 'docs/features'`), `:17-52` ("new feature files", `:SUPERSEDES:`).
- Needs a replacement: superseding two BRs, or dissolving a feature into a use case and spokes.

### 6.2 Eval `writing-an-old-doc-as-a-feature` [D]
- Checks `examples.js:3-43` parse numbered requirements and examples under `docs/features/`; `judge.js:judgedExamples` embeds `F-20261114-st19`.
- Needs: "writing an old doc as a use case and its spokes", with BR Given/When/Then examples.

### 6.3 Fixtures and judge carrying the old shape [M]
- Every fixture with `AGENTS.md` copies the seed (features, message catalog, EARS).
- `citing-records-to-the-record-keeper`, `the-work-stops-on-a-situation`: fixtures with F-1, F-2, MSG records; `citing-records.js:10-12` lists `docs/features.org`, `docs/message-catalog.org`; `judge.js:52-112` embeds `F-20261028-1mkt`, `F-20261114-st19`, `F-20261114-18sq` and an enum of their sections.
- The questions live in `the-recs-files-evals` (ADR-cfj8); many ("listing-the-refusals", "quoting-a-requirement", "counting-renewals") are about features and messages.
- `identifier.js:1` and `citations.js:9` prefix list `UL|ADR|F|UW|MSG`.
- `choosing-a-realization-modality`, `planning-without-a-realization-modality` fixtures carry `docs/features/`.

### 6.4 New eval cases the shape needs [D]
- A use case written fully dressed (scope, actor, stakeholders, both guarantees).
- No conditions in steps; extension conditions the system detects; every extension ends; asterisk first.
- IO syntax not in steps; long rule moved to a BR; CALLS on the step.
- Timing rule split three ways (1.4); crash-survival rule placed as a BR.
- Refusal as an extension citing UI; DD violation names its UI; DD compiles.
- Open question: which first?

### 6.5 `.claude/skills` installed copy [M]
- Commit c26536b installed the seed into `.claude/skills`; it needs reinstalling after any change.

### 6.6 Generic vs project-specific [D]
- CONTRIBUTING: "The skills under `skills/` stay generic".
- Open question: are Lean 4 for DDs and RuleSpeak for BRs the skills' starting set (like EARS today), or a project choice the seed offers?

### 6.7 `skills/recs-systematic-debugging/SKILL.md:72-77` "Check the Records" [M]
- Now: generic ("Is the observed behavior what the records say should happen?").
- Optional: a BR example reproduces the case; an extension says what the system detects. Stands as is.

---

## Changes AGENTS.md itself would need

- A1 `AGENTS.md:21-26` projections: Features and Message catalog go; Use cases (or UW), BR, DD, IO, UI, PERF come, with paths. [D: prefixes, paths]
- A2 `:28-34` borrowed forms: Mavin goes; Wynne (example mapping), RuleSpeak, Lean 4 (no KB entries for the last two). [D]
- A3 `:39-49` Relate section: descriptions name workflow/feature ("1-hop and 2-hop neighborhood of a workflow or feature"); "Audits the codebase" (it reads the graph only). [M]
- A4 `:99-108` record file example `docs/features/f-20261026-kzx5-<slug>.org`. [M]
- A5 `:176-260` "A feature record's form", "Numbered requirements", "Where each thing about a feature is held": replaced by forms for use case, BR, DD, IO, UI, PERF, a "where each requirement goes" table, the three-way timing split, the crash rule, the closed-list rule. [D]
- A6 `:196` "The subject of \"shall\" is the agent" (this project's own variant). [M]
- A7 `:205-208` example form cites `F-20261114-st19: The agent writes an example`. [D]
- A8 `:262-275` relationships between records: new kinds and edges (step→spoke, BR→BR/DD/UI, IO→DD, DD violation→UI, step→sub use case). [D]
- A9 `:292-307` categories and placement tests. [D]
- A10 `:404-490` framing a question: `X-8` feature/MSG examples; "A question that opens on a feature, a message". [M]
- A11 `:513-522` comment rule: "rests on a feature's rule ... message catalog entry". [M once 4.1 is settled]
- A12 Whether this project's own records take the shape: its 14 standing features (`docs/features.org`) would dissolve into its use cases and spokes. [D]

## Where a change to the skills would contradict AGENTS.md or `docs/`

The skills realize this project's records, so each of these is a record change the record keeper directs before (or with) the skill change:

- C1 `ADR-20261015-p3cx: Feature records are written in EARS`: the skills would teach no feature records and no EARS.
- C2 `UL-20261015-es61: Placement tests` ("whether describing it names a verb, an argument or a sequence of events, and whether its word would survive a change of realization") and `F-20261014-0ymh §2, §3: A record is placed in one category`: new placement tests redefine the term.
- C3 `UW-20261014-8c8f: Create a record`, Trigger: "a decision, a definition, a workflow, a feature, or the exact text the system gives on a refusal or a failure".
- C4 `F-20261114-st19 §3, §4: The agent writes an example`: §4 "When the agent writes an example under a requirement of a feature record ... the trigger and the response as its numbered steps"; BR examples are Given/When/Then.
- C5 `F-20261114-18sq: The agent brings the record keeper at most one situation at a time, as an example played out in steps`: its examples are features ("The renewal feature holds two refusals", line 83); the framing example form vs Given/When/Then (2.4).
- C6 `F-20261028-1mkt: The agent cites a record`: sections are generic, but every example cites features; the section scheme for steps/extensions/examples must be settled (2.2).
- C7 `ADR-20261015-0v6s: Records are written in org` and `ADR-20261026-y9zt: A record refers to another record by an org link to its file`: contradicted if the Relate database becomes the store, or if terms are only found by search, not linked.
- C8 `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`: the prototype's `BR-1`, `UI-vmn4`, slug use case ids.
- C9 `ADR-20261015-dytn: Each term is a record of its own`: holds; conflicts only with dropping terms as graph nodes (5.5).
- C10 `ADR-20261015-v56a: The recs files live apart from any project that uses them`: `skills/scripts/recs-db` only works inside this repository (already true today).
- C11 `CONTRIBUTING.md` (not a record): "no ... tool command is baked into one" vs the recs-db commands in three skills (already true today).
- C12 `UW-20261028-838j: Answer a question the agent raises` and `UW-20261015-nqdn: Start a project's records from its realization`: steps link `F-20261114-18sq`, `F-20261028-1mkt`, `F-20261015-38qf`; dissolving those features moves the links to BRs/UI. `UW-20261015-nqdn` step 5 "Category by category" follows the kickstart order (1.14).
- C13 KB `docs/knowledge-base/ears-over-gherkin.org` (sections "Why EARS", "What we give up") argues against Given/When/Then, which BR examples adopt; `mavin-ears.org` is no longer a borrowed form. KB `cockburn-use-cases.org:479` ("A use case's steps break into features") supports dissolution (Cockburn: "Anyone who requires both use cases and feature lists is asking for double work").
- C14 AGENTS.md "Relationships between records" (`:262-275`) forbids nothing new explicitly but lists only today's kinds; BR→UI (`USES`, 25 in the prototype) and step→DD have no rule.

## Open design questions (all [D] items, collected)

1. Use case prefix and word: keep `UW`/"user workflow", or `UC`/"use case"? Spoke prefixes BR, DD, IO, UI, PERF? (1.2, 5.3)
2. The new placement tests, in the record keeper's words (1.3, 1.13; C2).
3. Who is the primary actor of a sub use case the system triggers, given "subfunctions whose only actor is the system" is a departure? (1.6)
4. Section scheme for steps, extensions, asterisk extensions, variations, BR examples, DD violations; renumbering on insert (2.2).
5. What supersedes a use case, a BR, a DD (extension added? example added? proof field added?) (1.8).
6. How a feature is dissolved: superseded by several records of other kinds, or retired; how its section citations repoint (1.9, 2.7).
7. Framing example: numbered steps or Given/When/Then (2.4, 2.5; C4, C5).
8. Does a BR link its UL terms (2.8, 5.5; C7, C9).
9. Does code cite the BR, the extension, or both; test names after BR examples (4.1, 4.4).
10. DD: record keeper agrees to the Lean or the reading; where the Lean project lives; compile as a check; Lean comments under the comment rule (1.10, 4.9, 4.10).
11. recs-db: shipped with the skills or a project fact; database as projection or store (5.1, 5.12, 5.13; C7, C10, C11).
12. What `recs-db context` returns; new validator verbs (5.8, 5.11).
13. Kickstart spoke order and which analyzer owns timing (1.14, 1.19).
14. "Cataloged text" as a word once the catalog is gone (3.7).
15. Whether this project's own 14 features dissolve too (A12).
16. Lean 4 and RuleSpeak as the skills' default or a project option; KB entries for both (1.15, 6.6).
17. Which new eval cases first; what replaces `superseding-two-features` and `writing-an-old-doc-as-a-feature` (6.1, 6.2, 6.4).
