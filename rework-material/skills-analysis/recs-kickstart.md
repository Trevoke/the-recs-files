# recs-kickstart: how the skill should change

Read-only analysis. Files: `skills/recs-kickstart/SKILL.md`, `interviewing.md`,
`agents-seed.md`, and the four analyzer prompts. Line numbers are as of commit
1bccc83.

## What the skill reifies, and what it rests on

`UC-115: Start a project's records from its reification`, the whole use case:

- §1, §2: the record keeper asks; the agent reads AGENTS.md, docs, history and
  the reification (SKILL step 1).
- §3, §2a, §2a1, §2a2, §2a2a: the record keeper chooses the reification
  modalities, or confirms the ones AGENTS.md already names, through
  `UC-104: Answer a question the agent raises` (SKILL step 2).
- §4, §4a, §4a1, §4a2, §4a2a: the agent drafts the vision and the record keeper
  agrees, or says whether they can change it; if they cannot, the use case fails
  (SKILL step 6, "vision" first; §4a has no counterpart in the skill).
- §5: the agent and the record keeper name the core domain, its bounded
  contexts, the use case at the heart of the core domain and the use cases in
  active development (SKILL steps 3 and 5).
- §6: the record keeper changes the standing records, one use case and its
  spokes at a time, the architectural decisions last, through
  `UC-88: Change the standing records` (SKILL steps 4 and 6).
- §7, §8, §8a, §8a1: AGENTS.md drafted, naming where the service is and the
  reification modalities, per `ADR-90 §Decision: The system lives apart from any project that uses it`;
  every added, changed or removed line shown; reworded until agreed
  (SKILL step 7, and `agents-seed.md`).
- §9: the agent lists the changes to the reification the standing records now
  call for (SKILL step 8).

The records it must rest on, all opened with `show`:

- `UC-88: Change the standing records`, and through it
  `UC-106: Create a proposal`, `UC-108: Draft a record in its category's form`,
  `UC-101: Send a proposal`, `UC-92: Review a proposal` and
  `UC-109: Agree to a proposal`.
- `UC-104: Answer a question the agent raises`, with
  `UI-38: The reply that brings the record keeper a question`,
  `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`,
  `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
  and
  `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`.
- `UC-114: Reify a change to the system`: where §9's list goes next.
- `ADR-90 §Decision, §Consequences: The system lives apart from any project that uses it`
  - §Decision: each project's facts in its AGENTS.md, seeded from the one recs-kickstart carries
  - §Consequences: the skills cite no project's records; every example in them is invented
- `ADR-99 §Consequences: Ship the system as skills` (each category's template in a
  skill's `assets/`, its examples in `references/`).
- `ADR-115 §Decision: Each term and each bounded context is a record of its own`.
- `ADR-89 §Decision: The agent speaks in the ubiquitous language`.
- `ADR-88: A plan keeps the citations it was written with` bears only on the
  §9 hand-over (the plan UC-114 writes), not on kickstart itself.
- Terms: `UL-81: Reification` (Record reification), `UL-82: Reification modality`
  (Record reification), `UL-83: Placement tests` (Record management),
  `UL-68: Invalidated sentence`, `UL-63: Section`, `UL-78: Edge`,
  `UL-15: Term` (Record management).
- `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`,
  `BR-75: A term belongs to one bounded context`,
  `BR-82: No two terms of one bounded context are spelled alike`,
  `BR-83: Words their bounded context already has are not offered as candidates`.
- `DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`.
- rework.org rulings: "Kickstart" (lines 236–238), "Two AGENTS.md" and the
  marked section (303–305), the vision (308), where a project keeps its store
  (102–103), the 2026-12-08 ruling that AGENTS.md keeps one or two worked
  examples each for citing and framing (329).

The skill text cites no record of this repository, as
`ADR-90 §Consequences: The system lives apart from any project that uses it`
gives; that holds after the rewrite too. Its "record" references below are for
the record keeper, not for the skill text.

## Changes

### (a) Stale record citations and old identifiers

The skill cites no real record, so nothing here is a stale citation; the
invented examples use kinds that no longer exist.

1. `agents-seed.md:134, 154–177, 332, 376, 385, 402` — `F-12: A borrower can renew a loan`,
   `MSG-4`/`MSG-5`/`MSG-6` and `UW-X §3` as invented examples. Feature, message
   catalog and user workflow are no kinds a proposal may hold
   (`DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`).
   Replace with invented use case, business rule and UI examples, in the shape
   `UI-38: The reply that brings the record keeper a question` and `SG-1` use
   ("The one where Ola renews Dune a fourth time").
2. `agents-seed.md:73–97, 258–344` — the invented prefix is `X-`; the standing
   style guide and UI records use `EX-` (`SG-2`, `SG-3`, `UI-38`). Align with
   whichever the record keeper picks (see findings); this repository's AGENTS.md
   uses `X-` too.

### (b) Old forms and words

3. "realization" → "reification" (`UL-81: Reification` (Record reification),
   `UL-82: Reification modality` (Record reification)):
   `SKILL.md:19` ("Realization modality", "realization modalities", "the forms
   its realization takes"); `agents-seed.md:3, 9, 33, 35, 245, 246, 436`. The
   eval cases `evals/cases/choosing-a-realization-modality` and
   `starting-records-from-a-realization` carry the old word in their names (for
   the evals' own catch-up, not this skill).
4. "user workflow" / "core user workflow" / "workflow" → use case:
   `SKILL.md:12, 20, 23`; `interviewing.md:4`; `entry-point-analyzer-prompt.md:13`;
   `failure-text-analyzer-prompt.md:14`; `agents-seed.md:130–131, 188–190,
   205–206, 240, 357–359, 419`. The slice is "the use case at the heart of the
   core domain and the use cases in active development" (`UC-115 §5`).
5. "features" and "message catalog" as categories: `SKILL.md:23, 56`;
   `agents-seed.md:30, 107–201, 208–209, 239, 241, 460`. A refusal's exact words
   are held in a UI record, at the extension of the step that detects it (the
   placement table filed under recs-writing-records in
   `rework-material/agents-md-moved.md`). Drop EARS and Mavin from the seed.
6. `agents-seed.md:103` "every sentence it falsifies" → invalidates
   (`UL-68: Invalidated sentence`).
7. `agents-seed.md:156` "refers to each record it supersedes by a link", with
   an org `[[...]]` file link → the store has edges (`UL-78: Edge`); no
   `:SUPERSEDES:` line on disk. Goes with the feature form section anyway.
8. `agents-seed.md:279–280` "the section's number", "A record not yet on disk
   has no sections to number" → `SG-3` says "the section's key" and "not yet in
   the records database".
9. `agents-seed.md:20–21` the kinds placeholder ("the `recs-writing-records`
   skill carries the starting set") → the seed names the kinds the service keeps:
   UC, BR, UI, SG, IO, DD, PERF, UL, BC, ADR, as this repository's AGENTS.md
   now does.
10. `agents-seed.md:236` "Vision — what the system is for, who it serves, the
    domain it works in and its bounded contexts" → "who the system serves, the
    world they will have, and the needs it meets" (moved text; rework.org 308:
    the vision follows the knowledge base, and its call for the domain and
    bounded contexts may be wrong).
11. `SKILL.md:22` "each bounded context is a ubiquitous language term, and every
    domain term is grouped under its context"; "The domain goes in
    `docs/vision.org`" → each bounded context is a record of its own, prefix BC,
    each term linked to it by an edge
    (`ADR-115 §Decision: Each term and each bounded context is a record of its own`);
    the domain does not go in the vision (rework.org 308).
12. `SKILL.md:27` "its categories and the paths of their projections" → a
    projection is a read the service answers, kept as no file (rework.org 104);
    AGENTS.md names the service's address instead (`UC-115 §7`).
13. `SKILL.md:41` "Cockburn, Evans, Mavin, Nygard" and `agents-seed.md:25–31`
    — the borrowed-forms list is now the table filed under recs-writing-records
    (Cockburn, Wynne, the published-* entries; no Mavin). See (e).

### (c) Behaviour the use cases now require that the skill lacks

14. Order of the flow (`SKILL.md:16–28`). `UC-115 §2–§9` runs: read → modalities
    → vision → name the core domain, bounded contexts, the use case at the heart
    of the core domain and those in active development → each use case and its
    spokes → architectural decisions last → AGENTS.md → list the reification
    changes. The skill names the domain (step 5) before the vision (step 6), and
    runs categories one at a time ("vision → core user workflow → … → features →
    message catalog → architectural decisions"). Replace step 6 with: one use
    case at a time, its steps and extensions, then the spokes its steps name,
    each shown beside the step that names it; the next use case reuses the
    spokes already agreed; architectural decisions last (rework.org 237,
    `UC-115 §6`).
15. Agreeing a record (`SKILL.md:24–26, 48`: "titles first … at most 5–8 per
    batch … write an agreed batch through recs-writing-records"; "Titles, then a
    batch, then write"). `UC-115 §6` goes through `UC-88: Change the standing records`:
    the agent drafts (`UC-108: Draft a record in its category's form`), finds
    what the proposal changes (`UC-105: Find what a proposal changes`), sends it
    (`UC-101: Send a proposal`); the record keeper then sees it as
    `UI-37: The reply that shows a proposal` gives and agrees
    (`UC-109: Agree to a proposal`). Nothing stands before that; the skill's
    "agree, then write" is replaced by "draft, send, show, agree, accept".
    Whether titles-first and the 5–8 batch survive is a finding.
16. Modalities already named (`SKILL.md:19` "show them to confirm") → ask
    through `UC-104: Answer a question the agent raises` (`UC-115 §2a1`); on no,
    go back to choosing (`§2a2a`).
17. Vision not agreed: absent from the skill. Add `UC-115 §4a`: ask through
    `UC-104` whether the record keeper can change the vision; if they reword it,
    redraft; if they cannot, the kickstart stops (the use case fails).
18. Every question to the record keeper (`SKILL.md:47`, `interviewing.md`
    "The loop") → framed as `UI-38: The reply that brings the record keeper a question`
    gives, wherever `UC-115` calls `UC-104` (§2a1, §4a1) and wherever
    `UC-106 §2a, §3a` and `UC-108 §2a, §2c` call it during §6. The SG-1 card
    (Given/When/Then, options (a)/(b)) replaces the interview's "recommended
    answer" in those places. The framing interview of §5 is not a `UC-104` call
    (see findings).
19. Words (`SKILL.md:22, 49`): candidates for a word are built from terms the
    ubiquitous language already defines, none spelled like a term of its bounded
    context (`BR-83: Words their bounded context already has are not offered as candidates`,
    `BR-82: No two terms of one bounded context are spelled alike`), and asked
    through `UC-108 §2a1, §2c1`.
20. AGENTS.md step (`SKILL.md:27`): name where the service is (its address, and
    how to start it), as `UC-115 §7` and `ADR-90 §Decision` give; the seed has no
    placeholder for it (`agents-seed.md:38–41` "run against the records
    service"). Put the shipped text in a marked section that an update replaces
    whole, the project's facts outside it (rework.org 305). On a reworded line,
    redraft and show again (`UC-115 §8a`).
21. Hand-over (`SKILL.md:28`): "for the record keeper to direct through
    recs-writing-records and the development flow" → the list `UC-115 §9`
    gives is what `UC-114: Reify a change to the system` starts from
    (§1b: an accepted proposal the reification does not yet follow; §4: each place
    that cites a superseded record or says a superseded term). "reworded
    messages" → changed UI records.
22. Analyzers (rework.org 238). `entry-point-analyzer-prompt.md` takes the
    timing evidence: each "when" in the code at the step it belongs to, split
    into the occasion (a trigger or a step), what the occasion covers (a defining
    rule) and any bound (a rule); its findings land as steps, extensions, and
    what each takes and produces (I/O, data description). `history-analyzer-prompt.md:111–117`
    ("Commit bodies that say how, when or where … each is a decision candidate";
    "Choices of timing and placement the code makes without comment") are cut:
    it keeps only written reasons, for the architectural decisions drafted last.
    `SKILL.md:56` red flag ("When something happens, and where, is a pattern the
    code follows … ask whether it is a decision") goes with it.
23. `failure-text-analyzer-prompt.md` reports each refusal's text for the UI
    record that holds it and the extension that detects it; per rework.org
    "The user interface in the skills", the UI record reaches layout and style
    too, so the analyzer also reports what is presented at a step (a screen, a
    command's output), not only the failure strings.

### (d) Text moved out of AGENTS.md that this skill should take

24. Nothing in `rework-material/agents-md-moved.md` is filed under
    recs-kickstart. Two pieces bear on it:
    - "drop: provenance" (the closing "Drafted by recs-kickstart from its seed;
      the analysis ran against commit …"): `SKILL.md:27` "Add a provenance line
      naming the commit the analysis ran against" goes; the commit is in git
      history.
    - The seed is the shipped AGENTS.md, and this repository's AGENTS.md carries
      the shipped text plus its own facts (rework.org 304). Every section moved
      out of AGENTS.md today therefore leaves the seed too (see (e)); the seed
      becomes today's AGENTS.md without this repository's facts (store at
      `records/store`, `RECS_RELATE_BIN`, `recs_db/`, skill text and evals as
      the modality, `CONTRIBUTING.md`), with placeholders for the target's
      facts, and keeping one or two worked examples each for citing and framing
      (rework.org, 2026-12-08). The citing of real records in today's AGENTS.md
      is a conflict (see findings).

### (e) Text the skill holds that belongs elsewhere or should go

25. `agents-seed.md:15–31` record kinds and borrowed forms; `52–105` making a
    record change; `107–201` feature form and "where each thing about a feature
    is held"; `234–248` which category a record belongs in → recs-writing-records
    (moved text, and `ADR-99 §Consequences`: templates and examples ship in a
    skill's `assets/` and `references/`). Drop from the seed.
26. `agents-seed.md:203–214` "Relationships between records" → drop: the
    service enforces
    `BR-66: A record has edges only to its own category and the categories its category points to`
    and `BR-67: No chain of edges leads back to the record it starts from`
    (moved text, "drop: edges between records").
27. `agents-seed.md:256–344` citing in full and `346–429` framing in full → cut
    to the tightened wording of today's AGENTS.md, one or two examples each,
    in the shape of `SG-2`, `SG-3`, `UI-38` and `SG-1` (layers: vision quoted,
    "We are in", "The situation: … a question because", "The words:", "The
    rule: … (candidate)", the card, "Question: at the Then", "Also open:"; a
    refuted layer is found again, `UC-104 §9c`). The old numbered-step example
    (`agents-seed.md:370–409`) goes.
28. `agents-seed.md:436–479` the comment rule in full → the tightened paragraph
    of today's AGENTS.md; the full text is filed under
    recs-test-driven-development and recs-requesting-code-review.
29. `agents-seed.md:481–501` one writer to the index → the three-line form of
    today's AGENTS.md; worktree tests and sweeps → recs-using-git-worktrees.
    `SKILL.md:27` still asks "how a worktree's tests run its own code" as a
    project fact (see findings).
30. `agents-seed.md:511–512` "A new record, and any sweep of an agreed term" →
    "A new record, a successor, a retirement and a rename go through
    `recs-writing-records`" (today's AGENTS.md).
31. `SKILL.md:41` the offer to copy borrowed-form entries into the target's
    `docs/knowledge-base/` and to drop the list from AGENTS.md → belongs to
    recs-writing-records' `references/` (`ADR-99 §Consequences`); the seed no
    longer carries the list, so the "drop it if you cannot find them" clause goes.

## Findings for the record keeper

1. Rework.org 303 says the shipped AGENTS.md "cites none of" the recs files'
   records; 304 says this repository's AGENTS.md "carries the shipped text,
   plus this repository's own facts". Today's AGENTS.md cites `UC-104`,
   `UI-38`, `SG-1`, `SG-2`, `SG-3` and `BR-82`-style rules by record name in its
   citing and framing sections. The seed cannot be today's AGENTS.md minus the
   facts without either restating those records (which rework.org 303 asks for)
   or breaking 304. Which text is the shipped one?
2. No record holds where a project keeps its records store. Rework.org 103 calls
   for a use case step, a UI record and a business rule for the default
   location; `UC-115` has no step for it, and the seed no placeholder.
3. `UC-115 §7` says AGENTS.md names the service and the modalities; the skill
   also writes `.gitignore`, copies knowledge-base entries, and asks how a
   worktree's tests run its own code. No record covers any of the three; nor
   does any record say the vision lives at `docs/vision.org` (today's AGENTS.md
   says so as a project fact).
4. `UC-115 §7` "each line it adds, changes or removes": measured against the
   seed, or against the project's existing AGENTS.md? The marked section of
   rework.org 305 would settle it, and is in no record.
5. `UC-115 §5` names the core domain, its bounded contexts and the use cases;
   no record says where the core domain's name is held ("core domain" is no
   term), and rework.org 308 doubts the vision holds it. Bounded contexts are
   BC records (`ADR-115`), reached only from terms, not from a use case's steps,
   so §6's "the spokes its steps name" does not reach them.
6. The elicitation in the skill — the framing interview, `interviewing.md`'s
   loop (one question, a recommended answer, laddering), the four analyzers,
   titles first, 5–8 records to a batch — has no record behind it. `UC-115 §5,
   §6` say only "name" and "as the agent draws it from what the project
   holds". Whether §5's questions go through `UC-104` (and its `UI-38` frame,
   which has little to cite before any record stands) is not said;
   rework.org 344 lists gathering through interviews as not yet handled.
7. Rework.org 237 (use case by use case) and 238 (the entry-point analyzer
   owns timing; the history analyzer keeps only written reasons) are open
   rulings, not records; changes 14, 22 rest on them alone.
8. `UC-115 §6` does not say whether one proposal holds a use case and its
   spokes, or each record is a proposal of its own.
9. The invented-example prefix: `X-` in AGENTS.md, `EX-` in `SG-2`, `SG-3`,
   `UI-38`, `SG-1`.

## Estimate

Large rewrite. `agents-seed.md` goes from 512 lines to roughly a third, every
section touched; SKILL.md's flow is reordered and its steps 2, 5, 6, 7 and 8
rewritten; two analyzer prompts retargeted. `interviewing.md` changes little in
form but its place against `UC-104` is open.

Riskiest change: re-cutting `agents-seed.md`. It is shipped text that lands in
every adopting project and is checked by evals written first (rework.org 303),
it decides how agents there cite and frame questions, and finding 1 leaves open
whether it restates the style guide and UI records or mirrors today's AGENTS.md.
