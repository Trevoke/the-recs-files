# recs-brainstorming: how the skill should change

Skill read: `skills/recs-brainstorming/SKILL.md` (97 lines, the only file).
Records read with `./recs-db show`: `UC-114`, `UC-104`, `UC-88`, `UC-106`,
`UC-108`, `UC-96`, `UC-92`, `UC-109`, `UC-101`, `UC-105`, `UI-38`, `SG-1`,
`SG-2`, `SG-3`, `ADR-88`, `ADR-89`, `ADR-90`, `ADR-99 §Context`, `ADR-119`,
`ADR-120`, `BR-61`, `BR-62`, `BR-64`, `BR-82`, `BR-83`, `UL-54`, `UL-68`,
`UL-81`, `UL-82`, `UL-83`. `projection F` and `projection UW` answer "No
standing records". No eval case under `evals/cases` or `evals/checks` names
this skill.

## What the skill reifies, and what it rests on

`UC-114 §1, §1a, §1b, §2, §2a, §3, §3a: Reify a change to the system`
- §1: the record keeper tells the agent what the system should do
- §1a: the record keeper refers to a use case, or a step or extension of it; the agent reads it first and frames the change from it
- §1b: the record keeper names an accepted proposal the reification does not yet follow; the agent reads the records it proposed, superseded and retired
- §2: the agent reads the records that bear, and the reification modalities from AGENTS.md
- §2a: AGENTS.md names no reification modality; the agent asks through `UC-104` and names the chosen one in AGENTS.md
- §3: the agent and the record keeper settle the change, and the record keeper changes the standing records with each decision that belongs in a record
- §3a: every decision already stands; continue at 4

The skill ends by handing to recs-writing-records (for §3's call of
`UC-88: Change the standing records`) and to recs-using-git-worktrees and
recs-writing-plans (for §5). `UC-114 §4: Reify a change to the system` (find
each place in the reification that cites a superseded or retired record, or
says a superseded term) falls between this skill and recs-writing-plans; see
the findings.

Every question the dialogue brings for a decision is
`UC-104: Answer a question the agent raises`, its reply
`UI-38: The reply that brings the record keeper a question`, its example
`SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`,
its citations `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
and `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`.

The skill also rests on:
- `BR-61: Only standing records count in a decision` (cited by `UC-114 §5, §6`; the reading at §2 should hold it too)
- `ADR-89: The agent speaks in the ubiquitous language`, `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`, `BR-82: No two terms of one bounded context are spelled alike`, `BR-83: Words their bounded context already has are not offered as candidates`
- `UC-106 §2, §3, §3a: Create a proposal` (placing by `UL-83: Placement tests` (Record management); a standing record that already decides it is superseded through `UC-96: Supersede an accepted record`)
- `ADR-119: The code reification skills are a prototype adapted from superpowers`: how the skill serves its steps stands in no record and changes without a record change. The superpowers-derived craft (2-3 approaches, design in sections, YAGNI) is allowed to stay as prototype.
- `ADR-88: A plan keeps the citations it was written with`, for the design document (see findings).

## Changes

### (a) Stale record citations and old identifiers

1. **SKILL.md:18** — "that touches `UW-4: Import contacts from a spreadsheet`".
   The UW kind has no standing records (`projection UW`), and `SG-2` asks for
   the sections a sentence means. Replace the example with a use case
   citation carrying a section, with the list item under it as `SG-3` gives,
   e.g. "that touches `UC-4 §2: Import contacts from a spreadsheet`" with
   "- §2: …" under it. Use a made-up identifier (the records use `EX-`); the
   skill ships to projects without these records.

No other identifier appears in the skill.

### (b) Old forms and words

2. **SKILL.md:3 (description)** — "build, add, change or fix what a system does - a feature, a component, a behaviour". "Feature" names a retired kind to a reader of these skills. Take the trigger of `UC-114: Reify a change to the system`: "the record keeper wants the system to do something it does not yet do"; keep "build, add, change or fix" for triggering.
3. **SKILL.md:17** — "Commonly: user workflows, architectural decisions, features, a ubiquitous language, and a message catalog." Replace with the kinds as AGENTS.md now lists them: use cases as the hub; business rules, UI, style guide, I/O, data descriptions, performance targets, terms, bounded contexts and architectural decisions as spokes; read through `recs-db` (`projection UC`, `context UC-ID`, `show`). Add the vision file (`docs/vision.org`), which `UC-104 §1` opens every question on.
4. **SKILL.md:19** — "realization modalities … the forms the project's realization takes". Say "reification modalities" and "reification", as `UL-82: Reification modality` (Record reification) and `UL-81: Reification` (Record reification) give.
5. **SKILL.md:37** — "Cover: surface (what each thing takes, what it produces), architecture, …". "Surface" was the feature record's subject. Replace with: the steps and extensions of each use case the change touches, and the rules, replies (UI), formats (I/O) and data the change needs, then architecture, components, data flow, testing.
6. **SKILL.md:52-59, "Deriving features from the user workflows"** — whole section rests on features and user workflows. Replace with walking each step and extension of each use case the change touches (`UC-114 §1a`), and for each decision found, checking whether a standing record already decides it (`UC-106 §3, §3a`): if so, its successor goes through `UC-96: Supersede an accepted record`; if not, a new record is proposed. "An interface no user meets is not a feature" goes.
7. **SKILL.md:63-71, the routing table** — rows "A user workflow", "A feature", "The message catalog". Either restate with the current categories (use case; business rule; UI for the exact words of a refusal; I/O; data description; performance target; ubiquitous language; architectural decision) and name the two `UL-83: Placement tests` (Record management), or (recommended, see (e)) point at recs-writing-records, where the category table and the "where each thing about a use case is held" table are filed.
8. **SKILL.md:73** — "proposed together with the sentences elsewhere it makes false; recs-writing-records finds those". Say "the sentences it invalidates" (`UL-68: Invalidated sentence` (Proposal context)), found as `UC-105: Find what a proposal changes` gives, and shown with the wording that replaces each, as `UC-92 §3: Review a proposal` and `UC-109 §2: Agree to a proposal` give.
   - §3 (`UC-92`): the agent shows the proposal with each sentence it invalidates and its replacement
   - §2 (`UC-109`): the same, before the record keeper agrees
9. **SKILL.md:96 (Key principles)** — "a superseding record is proposed with what it falsifies". Same fix: "invalidates".
10. **SKILL.md:95 (Key principles)** — "**Workflows yield features**". Replace with the use case form of change 6 ("Use cases yield records": every step and extension the change touches is checked for the record that decides it).
11. **SKILL.md:12** — "route each validated decision to the category it belongs in". Keep, but say "placed in its category by the placement tests" (`UC-106 §2: Create a proposal`), the records' words for it.

### (c) Behaviour the use cases require that the skill lacks

12. **SKILL.md:16-20 (reading)** — add `UC-114 §1a: Reify a change to the system`: where the record keeper names a use case, step or extension, read it first (`./recs-db show`, `./recs-db context UC-ID`) and frame the change from it.
13. **SKILL.md:16-20** — add `UC-114 §1b: Reify a change to the system`: where the record keeper names an accepted proposal the reification does not yet follow, read it (`./recs-db proposal TRF-N`) and the records it proposed, superseded and retired (`./recs-db lineage`), and go on to step 4 with no design dialogue where `§3a` holds.
14. **SKILL.md:16-20** — add `BR-61: Only standing records count in a decision`: the design rests on what `projection KIND` lists, never on `--proposed` records.
15. **SKILL.md, new short section before "After the Design"** — add `UC-114 §3a: Reify a change to the system`: where every decision the change needs already stands, skip approaches and design and hand on to step 4. The skill today always runs the full dialogue.
16. **SKILL.md:19** — "ask the record keeper to choose one before anything else". `UC-114 §2a1` asks through `UC-104: Answer a question the agent raises`. Say so; keep "name it in AGENTS.md" (`§2a2`).
17. **SKILL.md:22-31 (questions and approaches)** — each question that asks the record keeper for a decision no record settles is `UC-104: Answer a question the agent raises`: framed layer by layer down to the layer the question is about, with one question card, as AGENTS.md's "Framing a question" gives (`UI-38`, `SG-1`). The skill's "multiple choice" becomes the card's labelled options (a), (b) under the Given and played out in the Then; "one question per message" becomes "one situation at a time, each other on an `Also open:` line". Recommend: keep "one question at a time" and "prefer options" as the skill's own words, and point at AGENTS.md for the form. Do not copy the examples (rework.org, Reification, 2026-12-08: they stay in AGENTS.md). See finding 1 before making this change.
18. **SKILL.md:22-26** — add the two `UC-104` extensions AGENTS.md no longer carries: `UC-104 §9b, §9c: Answer a question the agent raises`.
    - §9b: the record keeper cannot answer from what the question gives; the agent brings the missing record, section or example
    - §9c: the record keeper refutes a layer; the agent finds that layer again from what they said, and each layer below it
19. **SKILL.md:44-48 (ubiquitous language)** — add `BR-82`/`BR-83`: a candidate word is built from terms the ubiquitous language already defines and is spelled like no term of its bounded context, whatever its case; a missing word is asked for through `UC-104 §3b: Answer a question the agent raises`. Give a term with its bounded context when citing it (`SG-2`).
20. **SKILL.md:18 (citing)** — the citing rule here ("Cite a record the first time…; never a paraphrase where a record already says it") is thinner than `SG-2`/`SG-3` (sections, list item under the first citation of a section, bounded context for a term, description allowed later) and the "never a paraphrase" clause has no record behind it. Replace with one line pointing at AGENTS.md's "Citing a record".
21. **SKILL.md:73** — the proposal flow: say that settling ends when the record keeper has changed the standing records (`UC-114 §3`, through `UC-88: Change the standing records`): the proposal is created and sent (`UC-106`, `UC-101: Send a proposal`), shown with what it invalidates, and agreed (`UC-109`), all through recs-writing-records; the implementation does not start on a proposal that is not accepted (`UC-114` minimal guarantee, `BR-61`).
22. **SKILL.md:81-84 (implementation hand-off)** — hand on to `UC-114 §4: Reify a change to the system` before the plan: name the proposals accepted in this session (TRF-N with title) so the next skill finds each place that cites a record they superseded or retired, or says a term they superseded. Today the hand-off goes straight to worktree and plan.

### (d) Text moved out of AGENTS.md this skill should take

`rework-material/agents-md-moved.md` files two passages under "recs-brainstorming, or drop":

23. **"citing a record, in full"** — drop. `SG-2` and `SG-3` carry the rule; AGENTS.md keeps it in brief with examples (rework.org, Reification, 2026-12-08). The skill points at AGENTS.md (change 20).
24. **"framing a question, in full"** — take only the two sentences AGENTS.md dropped and `UC-104 §9b, §9c` hold (change 18): "If they cannot answer from what you brought, bring the record, the section or the example that is missing. If they refute a layer, find it again from what they said, and each layer below it." Drop the rest: the layers and both Good examples stay in AGENTS.md; the Bad examples are carried by `SG-1` (a card named by its outcome; a bare question mark) and `UI-38` (stop at the layer the question is about). Also drop the pointer "Open both with `./recs-db show`": AGENTS.md keeps "open both".

### (e) Text the skill holds that belongs elsewhere or should go

25. **SKILL.md:63-71 (routing table)** — the category table and "where each thing about a use case is held" are filed under recs-writing-records in `agents-md-moved.md`, and `UC-106 §2` places the record there. Keep one copy: the skill names the decision and hands it to recs-writing-records, rather than holding a second table that will drift.
26. **SKILL.md:77** — "Design-doc decisions are not citable from code comments … the comment cites its heading." This restates AGENTS.md's comment rule ("How to work on the reification"). Drop, or cut to "a decision code must cite needs a record".
27. **SKILL.md:45** — "sweep the agreed word everywhere in one pass" duplicates AGENTS.md "No new term without agreement". `UL-54: Sweep` (Record management) stands, so the word is fine; keep it short or point at AGENTS.md.

## Findings for the record keeper

1. **Is every question of the dialogue a `UC-104` question?** `UC-114 §3: Reify a change to the system` ("the agent and the record keeper settle the change") calls nothing; only `§2a1` and `§6b1` call `UC-104: Answer a question the agent raises`. Its trigger ("a situation that needs the record keeper's decision") fits most brainstorming questions, but a full `UI-38` reply for each refining question ("which of these two inputs matters more?") is heavy. No record says which questions in settling a change are framed.
2. **The agent's recommendation has no place in `UI-38: The reply that brings the record keeper a question`.** The skill (and superpowers) lead with a recommended option; `UI-38` gives the agent's understanding and where it is unsure, and `SG-1` labelled options, but no recommendation.
3. **The design document has no record.** SKILL.md:76 writes `docs/plans/YYYY-MM-DD-<topic>-design.md` for "purely implementation-level decisions". `UC-114` has no step for it; its success guarantee says "every decision the change needed stands in a record", while `§3` says "each decision that belongs in a record". Either some decisions belong in no record (and the design document holds them), or the design document should go. `ADR-119` lets the prototype keep it without a record. Whether `ADR-88: A plan keeps the citations it was written with` covers a design document (never swept) is not said.
4. **No skill is assigned `UC-114 §4: Reify a change to the system`.** `ADR-120: Keep the order of the skills in a skill flow beside them` names `skills/skill-flow.dot`, which was never written (rework.org, Improvements). Whether this skill or recs-writing-plans finds the places §4 names is open.
5. **Skill text citing records.** The ruling on two AGENTS.md (rework.org, 2026-11-27) says shipped text cites none of the recs files' records, as it lands in projects without them (`ADR-90: The system lives apart from any project that uses it`). No record says the same of skill text; other skills cite `ADR-12` and `UL-9`. This analysis assumes the skill keeps made-up examples and cites none of these records.
6. **"Design", "idea", "approach", "spec"** are the skill's words; none is a term, and `UC-114` says "the change". Not a record matter while `ADR-119` holds the skill as prototype, but a word the skill shows the record keeper is one `ADR-89` would have them agree to.

## Estimate

Medium rewrite: about half of the 97 lines change; "Deriving features",
the routing table and the hand-off are rewritten, the reading section gains
`UC-114 §1a, §1b, §3a`, and the dialogue section is re-pointed at
`UC-104`. The superpowers craft (approaches, sections, YAGNI) stays.

Riskiest change: 17, re-pointing the dialogue's questions at `UC-104` and
`UI-38`. Done wholesale it turns a quick back-and-forth into a framed reply
per question; done not at all it leaves decisions asked without the
vision-to-rule layers. It waits on finding 1.
