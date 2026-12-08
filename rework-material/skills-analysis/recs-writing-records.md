# recs-writing-records: how the skill should change

Analysis only; no skill, record or store was changed. Read against the records
store as it stood on 2026-12-07 (TRF-124 the latest accepted proposal), the
cut `AGENTS.md` (1bccc83), `rework-material/agents-md-moved.md` and
`rework.org`. Line numbers are `skills/recs-writing-records/SKILL.md`'s (the
skill's only file, 160 lines).

## What the skill reifies

The summary use case and every use case under it:

- `UC-88 §1, §2, §2a, §2b, §var 1: Change the standing records`
  - §1: the record keeper creates a proposal
  - §2: the record keeper reviews the proposal
  - §2a: the proposal is abandoned
  - §2b: deferred; agreed in a sitting of its own
  - §var 1: the proposal adds a record, supersedes one or retires one
- `UC-106: Create a proposal`: tell, place (§2, §2a), check that no standing record already decides it (§3, §3a), draft (§4), find what it changes (§5), send (§6, §6a, §6b).
- `UC-108: Draft a record in its category's form`: template and examples (§1), draft (§2), a new term (§2a), Lean that does not compile (§2b), a term spelled like another (§2c), the categories (§var 2').
- `UC-105: Find what a proposal changes`: §1 to §8, §5a, §8a, §8b, §8c.
- `UC-101: Send a proposal`: §1, §2, §2a, §2b.
- `UC-96: Supersede an accepted record` (with §3a, the split, and §var 1, the merge), `UC-107: Retire an accepted record`, `UC-97: Revise a proposal`, `UC-91: Abandon a proposal`, `UC-92: Review a proposal`, `UC-94: Validate a proposal against the standing records`, `UC-109: Agree to a proposal`.

Who calls it: `UC-114 §3, §6b2: Reify a change to the system` and
`UC-115 §6: Start a project's records from its reification` call
`Change the standing records`.
- §3: the agent and the record keeper settle the change, and the record keeper changes the standing records
- §6b2: the record keeper changes the standing records with a decision the plan turned up

What it calls: `UC-104: Answer a question the agent raises`, from each stop
for the record keeper's decision (`UC-106 §2a1, §3a1`, `UC-108 §2a1, §2c1`,
`UC-105 §8c1`, `UC-107 §1a1, §3a1`, `UC-109 §4a1`).

The records it must rest on:

- Decisions: `ADR-99: Ship the system as skills` (its §Consequences puts each category's template in a skill's `assets/` and its examples in `references/`); `ADR-89: The agent speaks in the ubiquitous language`; `ADR-108: Number each category of record, and proposals, from a sequence of its own that the service draws`; `ADR-109: Send each record change as its smallest unique representation`; `ADR-110: Move each edge that says what a record rests on to the successor of the record it names, in place`; `ADR-113: Every change to what an accepted record says supersedes it`; `ADR-114: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`; `ADR-115: Each term and each bounded context is a record of its own`; `ADR-88: A plan keeps the citations it was written with`.
- Business rules: `BR-60` to `BR-84` as `UC-101 §2b1: Send a proposal` lists them, plus `BR-61: Only standing records count in a decision`, `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`, `BR-65: Withdrawn records, abandoned records and plans hold no invalidated sentence`, `BR-77: A record a revision removes from its proposal is abandoned`, `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`, `BR-83: Words their bounded context already has are not offered as candidates`.
- Forms: `IO-71`, `IO-72`, `IO-73`, `IO-74`, `IO-75`, `IO-76`, `IO-78`, `IO-79`, `IO-81`, `IO-82`, `IO-83` (record in a file, block, review file, the category text forms, revision file, proposal file, edge in double brackets).
- Replies: `UI-31`, `UI-32`, `UI-33`, `UI-34`, `UI-35`, `UI-37: The reply that shows a proposal`, `UI-38: The reply that brings the record keeper a question`; `SG-1`, `SG-2`, `SG-3`.
- Data: `DD-37: A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes`, `DD-39: A retirement is the identifier of a record a proposal would retire, and the reason`, `DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`, `DD-41`, `DD-42`, `DD-43`.
- Terms (Record management unless marked): `UL-1: Record`, `UL-49: Category`, `UL-50: Successor`, `UL-51: Withdrawn`, `UL-52: Standing record`, `UL-54: Sweep`, `UL-56: Proposed`, `UL-58: Superseded`, `UL-59: Retired`, `UL-60: Accepted`, `UL-61: Projection`, `UL-63: Section`, `UL-67: Abandoned`, `UL-72: Record change`, `UL-76: Handle` (Proposal context), `UL-68: Invalidated sentence` (Proposal context), `UL-73: Proposal` (Proposal context), `UL-75: Retirement` (Proposal context), `UL-79: Source record` (Proposal context), `UL-78: Edge`, `UL-80: Citation`, `UL-83: Placement tests`.

## Changes the skill needs

### (a) Stale record citations, old identifiers, tools that are gone

1. **Example identifiers.** L20-27 (`UL-9`, `ADR-12`, `F-7`, `UW-3`, `MSG-4`), L42, L80 (`F-7`, `F-12`), L103 (`F-7 §2`), L112 (`UL-9`), L133-137 (`ADR-7`), L158. F, UW and MSG are no categories now (`DD-40` refuses F and UW; there is no message catalog). The records' own examples name made-up records by the made-up prefix EX (`UI-37`, `BR-80`; rework.org, ruling of 2026-12-03 on sample output). Change: every example identifier to an EX record (or X, as `AGENTS.md` does; see finding 13).
2. **Dated identifier drawn by the agent.** L54-56: "the category's prefix, the UTC date of the draft, and four characters drawn at random… `ADR-20261026-kzx5`", with shell and PowerShell commands. `ADR-108 §Decision, §Consequences` has the service draw the next number of each category's sequence, and a proposal name each new record by a handle (`UL-76: Handle`, `DD-37`, `IO-71`). Change: delete the drawing; say a new record is headed `?handle` and gets its identifier from the service.
3. **recs-db paths and commands.** L48 "`./bin/recs-db search` or `skills/scripts/recs-db search`, which runs a hybrid semantic vector and Lucene full-text search"; L49 `recs-db blast-radius`; L61 `recs-db sync`, `recs-db stale-citations`. Both paths wrap the retired Python `tools/recs_relate.py`; the current recs-db's usage has none of `blast-radius`, `sync`, `stale-citations`, and `search` is a word search (no embedding model is chosen yet, rework.org "Embeddings"). Change: name the current commands: `search`, `context`, `cited-by`, `uses`, `lineage`, `check form`, `propose`, `supersede`, `revise [--dry-run]`, `proposal TRF-N --file PATH`, `accept`, `abandon`, `retire ID --reason --title`, `check citations`. Name recs-db as shipped with the skills (rework.org "recs-db", first item), not by a repository path.
4. **"The project's AGENTS.md" as the source of form and status.** L14, L18, L42-43, L65, L80: AGENTS.md "says which categories exist and where each one's projection lives", "shows each [line], good and bad", is "where AGENTS.md puts [a status]". The cut AGENTS.md holds none of it. The forms are `IO-83`, `IO-81`, `IO-72` and the category forms; status is what `recs-db show` reports; a projection is a read (`UL-61: Projection`). Change: cite those records, and keep "the project's AGENTS.md" only for where the service is and the reification modality.

### (b) Old forms and words

5. **Frontmatter description** (L3): "a decision, definition, workflow, feature, or exact failure text… or when an agreed term must be swept across the codebase". Change: name the categories that stand (use case, business rule, UI, style guide, I/O format, data description, performance target, term, bounded context, architectural decision), and creating, revising, agreeing to and abandoning a proposal as well as superseding and retiring; drop "swept across the codebase" (item 23).
6. **Categories table** (L16-27): Features/EARS, User workflows/Cockburn, Message catalog; Vision as "its domain and bounded contexts". Change: take the moved table and category list (item 26). Bounded context is a category of its own (`ADR-115`). The vision says who it serves, the world they will have and the needs it meets (rework.org "The vision", 2026-11-29: the domain and bounded contexts left it).
7. **Placement tests** (L31-36): "→ it is a feature, not an architectural decision"; "survive a change of realization"; the worked example "names a verb and an argument — a feature". `UL-83: Placement tests` says "a change of reification". Change: "behaviour, held by a use case and its spokes" (moved text, L121-123), "reification", and an example that places a step, a business rule and a term.
8. **Falsified.** L49, L59-61, L83, L153: "falsifies", "falsified sentences". The term is `UL-68: Invalidated sentence` (Proposal context). Change: "invalidates", "invalidated sentence", throughout.
9. **Rejected, and projection lines.** L60 "mark the record Rejected and remove its line from its projection"; L67-72 statuses Proposed / Accepted / Rejected / Superseded / Retired, "the proposed ones under its Proposed heading; a rejected or withdrawn record's line is removed". A proposed record that is not accepted is `UL-67: Abandoned`; a proposal is `UL-69: Accepted` or `UL-70: Abandoned` (both Proposal context); a projection is a read with `--proposed` (`UL-61: Projection`), with no line to remove. Change: statuses Proposed, Accepted, Abandoned, Withdrawn (Superseded, Retired) for a record, and Accepted, Abandoned for a proposal; declining goes through `UC-91: Abandon a proposal` (`recs-db abandon TRF-N`, refusal as `UI-32`).
10. **How a successor names what it supersedes.** L80: "refers to each record it supersedes, by record name, where AGENTS.md says: 'Supersedes F-7…'. The old record's status becomes 'Superseded by F-12…'". A successor carries a supersede edge in its `:SUPERSEDES:` property (`IO-83`), and agreement writes the status (`UC-109 §5`). Change: say so.
11. **Sweep as how a standing record's text changes.** L12 ("every sentence written under the old one changes with it, in one pass"), L59, L83, L85 ("A sweep is the one way a standing record's text changes. It may rewrite a standing record's sentences to carry an agreed word change, or repoint a citation"), L87-106, L145, L153-154. Now the only in-place change to an accepted record is the move of an edge, made by the acceptance with the text that cites it (`ADR-113 §Consequences`, `ADR-110 §Decision`). A sentence that still says a renamed term's old word is an invalidated sentence, held by a successor in the proposal that renames the term (`ADR-114 §Consequences`, `BR-80 §5: An updated edge goes to the successor and sections that carry what its record rests on`).
   - §5: the one where the used term is renamed

   Change: replace the record half of the sweep with `UC-105: Find what a proposal changes` (item 15). `UL-54: Sweep` still stands: see finding 1.
12. **Rename and redefinition swept differently** (L95, L99-101: grep the stem, count, a rule for false and true before reading). Rework.org ("recs-db", the ruling of 2026-12-06 on redefinition) retires naming every term a change moves and the stem search. The uses edge says which records use a term; a small search finds where; a vector search narrows the rest. Change: drop the grep-stem procedure. Keep "a verdict for every record kept" as `UC-105 §3, §4, §5`'s vetting and examining.
13. **Section citations repointed by hand** (L49, L103: "map old section citations to the successor's corresponding sections… where that is unclear, it goes back to the record keeper"). Now `UC-105 §8, §8a, §8b, §8c` with `BR-80`: the agent gives each edge's successor and sections as a `* Move` heading of the proposal file (`IO-79`), and asks through `UC-104` where it cannot tell. Change: cite those.
14. **"kind"** in L58, from `recs-db projection KIND`. The ubiquitous language says `UL-49: Category` (rework.org, 2026-12-07: a record says "category", never "kind"). Change: say "category" in prose; the argument name stays as recs-db prints it.

### (c) Behaviour the use cases now require that the skill lacks

15. **Finding what a proposal changes** (`UC-105`), in place of L59 and the sweep's steps 1-3: edges in from the system (`cited-by`, `context`) leaving out supersede edges (§1); the related list (`search`) (§2); vetting it and keeping what bears, each record set aside named with one line why, for `UI-37`'s 'Set aside' (§3); examining each record and following edges on past one that needs no change (§4, the effect graph of rework.org); invalidated sentences and their replacements (§5, §6), none in withdrawn or abandoned records or plans (`BR-65`); successors, including one without the edge for each record with an edge to a retired record (§7); each edge's move (§8, `BR-80`). Rework.org ("Actors", 2026-11-29): a recall-first search the agent vets is part of every proposal.
16. **The proposal file and sending it** (`UC-101`, `IO-79`, `IO-78`): `#+TITLE:` (`BR-78`), `#+SOURCE_RECORD:` (`UL-79: Source record` (Proposal context)), records under `?handle` headings, `* Retire ID title` with its reason, `* Move ID title` with the edges it moves; `check form` as the dry run; `propose` (or `supersede`); refusals told as `UI-31` (a record no longer stands) and `UI-34` (a write rule refused it), and the caller's way back (`UC-106 §6a, §6b`, `UC-96 §5a, §5b`, `UC-107 §5a, §5b`). The skill names none of this.
17. **Text that cites its edges** (`BR-60`, `BR-81`, `IO-81`, `ADR-114 §Decision`): each term a record uses and each use case it calls, in double brackets with the words the sentence says; each other edge in double brackets with its sections and no title. Edges only in the directions `BR-66: A record has edges only to its own category and the categories its category points to` allows, no loop (`BR-67`), and only to standing records and records of the same proposal (`BR-70`). The skill's only rule is L42's "in the form the project's AGENTS.md gives".
18. **Template and examples per category** (`UC-108 §1, §var 2'`, `ADR-99 §Consequences`): each category's template in the skill's `assets/` and its examples in `references/`, loaded when needed, after `IO-76` (use case), `IO-74` (business rule), `IO-75` (architectural decision), `IO-82` (data description), and the knowledge-base sources the moved table names for the rest. The skill has no `assets/` or `references/`; L44 says "Read two neighbouring records". This is the largest single addition (finding 3).
19. **Every stop asks through `UC-104: Answer a question the agent raises`**, its reply as `UI-38` gives, its card as `SG-1` gives: the category the placement tests leave open (`UC-106 §2a1`), whether to supersede a record that already decides it (`§3a1`), the word for a new term (`UC-108 §2a1`, with `BR-64` and `BR-83`), a spelling its bounded context has (`§2c1`, `BR-82`), which successor carries an edge (`UC-105 §8c1`), a retirement's missing reason (`UC-107 §1a1`), something that replaces a record to retire (`§3a1`), a proposal that does not hold at agreement (`UC-109 §4a1`). The skill now says "propose the candidates… and wait" (L53) and "goes back to the record keeper" (L103, L105), with no frame. Citations in every reply follow `SG-2` and `SG-3`, a term with its bounded context in parentheses; L42 has only the record name rule.
20. **Checking that no standing record already decides it** (`UC-106 §3, §3a`, `BR-61`), and for supersede and retire, that the record still stands (`UC-96 §2`, `BR-71`; `UC-107 §2`, `BR-74`) and that nothing replaces a record being retired (`UC-107 §3, §3a`). L48 has "check whether a related decision… already exists" without the outcomes.
21. **Review, agreement, revision, abandonment** (`UC-92`, `UC-109`, `UC-97`, `UC-91`, `UC-94`). The skill has one "show, wait" step (L60) and one "accept" step (L61). Needed:
    - showing the proposal as `UI-37` gives, with the review file from `recs-db proposal TRF-N --file PATH` (`IO-73`), ending "Agree, revise, defer or abandon?";
    - deferring, which leaves the proposal open (`UC-88 §2b`);
    - validating against the standing records before acceptance (`UC-109 §4`, `UC-94`), with `UI-33` for a missing successor or move of an edge;
    - the acceptance refusals (`UC-109 §5a, §5b, §5c`);
    - after `accept`, giving each standing record and open proposal with an edge to what it superseded or retired, as what now needs attention (`UC-109 §6, §7`);
    - revising with a revision file (`IO-78`, `revise --dry-run`, the reply `UI-35`), a removed record abandoned (`BR-77`);
    - abandoning with `recs-db abandon` (`UC-91`, `UI-32`).
22. **Split and merge as the use cases give them.** L49 "supersede it with two records (one for each half…)" against `UC-96 §3a`, which drafts a successor for the section of the decision that still holds, carried over in its own words, and `UC-96 §var 1`, one successor of several (merge). The edges of a record split in two go as `UC-105 §8a` gives.
23. **The reification is not this skill's work.** Rework.org ("Categories and identifiers", 2026-12-04): a proposal neither finds nor changes the reification; code, tests, skills and plans stay coherently outdated until `UC-114 §4, §5, §6: Reify a change to the system` brings them up to date.
    - §4: the agent finds each place in the reification that cites a record the change superseded or retired, or says a term it superseded
    - §5: the agent writes a plan that reifies the change and brings each place found up to date
    - §6: the agent carries out the plan

    Change: the skill ends at acceptance and hands off to the skill that reifies `Reify a change to the system` (recs-brainstorming and recs-writing-plans, by their descriptions), saying what it superseded and retired.
24. **The shared-subfunction drafting check.** Rework.org (2026-12-04, still under "Remaining"): before writing the same clause into two or more use cases, the drafter checks whether they call a shared subfunction, and if they do puts the clause there, retitling the subfunction where its title no longer covers it, citing the knowledge-base entry `Cockburn gives shared behaviour a use case of its own and leaves a shared screen to design`. Change: add it to drafting (`UC-108 §2`).
25. **A new term's bounded context.** `BR-75: A term belongs to one bounded context` refuses a term without one; rework.org (2026-12-02) has the agent ask whether a new term goes into Core domain or a new bounded context, write the term's `BELONGS_TO` edge into the proposal file, and remind the record keeper to rename Core domain. The skill says nothing of bounded contexts (finding 7).

### (d) Text moved out of AGENTS.md that this skill should take

26. **"The record kinds"** (moved L12-38): take the table of prefixes and the knowledge-base sources each category's form borrows from, as the index to the `references/` of item 18. Leave out "F and UW are kinds being converted" (no feature or user workflow stands; `DD-40`). Say "category" for "kind". The vision line goes with its sources (finding 9).
27. **"Making a record change"** (moved L42-103):
    - Take the writing rules into "Writing Rules" with their examples: be brief, define by defining (the skill has both, L40-41), one reason to change, the title as a headline. No record holds these (finding 2).
    - Take the flow bullets as citations of `UC-88`, `UC-106`, `UC-101`, `UC-109`, with the two steps the skill lacks: validating against the standing records before `accept`, and showing what now needs attention.
    - Leave out the project facts the skill must not carry, since it ships to other projects: `rework-material/drafts/*/proposal.org`, "committed alone", "in a commit of its own" (finding 4).
28. **"Which category a record belongs in"** (moved L107-127): take whole, "realization" read as "reification", replacing L16-36.
29. **"Where each thing about a use case is held"** (moved L131-154): take whole. Its last sentence, a sentence moved to its place is a record change proposed with its wording, matches `UC-105 §6, §7`.
30. **"A rename"** (moved L158-169): take it: a rename is a successor of the term (`UC-96`), refused where `BR-82` holds (and caught first at `UC-108 §2c`), whose using records' invalidated sentences `UC-105` finds (`BR-80 §5`). Drop its out-of-date last sentence; the reification side is `UC-114 §4` (item 23). The cut `AGENTS.md` (L204-205) routes "a new record, a successor, a retirement and a rename" here, and L171-172 still says "sweep the agreed word everywhere in one pass" (finding 1).
31. **"Edges between records"** (moved L171-195, filed as drop): agree to drop the copy. The skill cites `BR-66` and `BR-67` and lets the refusal (`UI-34`) teach the rest, since a copied table can go out of date where the rule cannot.
32. **Citing and framing in full** (moved L274-460), filed under recs-brainstorming or drop: this skill takes neither copy. It cites `UC-104`, `UI-38`, `SG-1`, `SG-2`, `SG-3` (item 19). `AGENTS.md` keeps the worked examples (rework.org "Reification", 2026-12-08).

### (e) Text the skill holds that belongs elsewhere or should go

33. **"A Record's Sentence Stays in the Record"** (L115-139): the comment rule in code and tests, with a Python example. The moved text files the comment rule under recs-test-driven-development and recs-requesting-code-review, and `AGENTS.md` keeps it in brief. Move it there. Keep in this skill only that a record cites, never restates, another record (finding 2), which bears on drafting.
34. **Sweeps steps 4-8** (L102-113): changing code, comments, tests and docs in one pass, re-grepping, "nothing is committed while a sentence you know to be false is still standing", the Tim Pope commit message and its example. These belong to the reification of `UC-114 §4, §5, §6` (recs-writing-plans, recs-executing-plans, recs-finishing-a-development-branch), or go. "Withdrawn records and plans are left as written" stays, citing `BR-65` and `ADR-88`.
35. **Red Flags** (L141-160):
    - rows that go with the sweep: L145, L152, L153, L154;
    - rows that go to the comment rule's skills: L150, L151;
    - rows that stay, each citing its record: L146 (`BR-62`), L147 (`UC-106 §1` with `ADR-99 §Consequences`), L148 (`BR-64`), L149, L155 (`ADR-88`), L156 (`ADR-113`), L157 (`UL-59: Retired`), L158 (`SG-3`; the bare `ADR-12` becomes an EX record).
36. **L72 and L76 restate the terms.** "A standing record is an accepted record that is not withdrawn"; "A record is never deleted, and its identifier is never reused". Cite `UL-52: Standing record`, `UL-67: Abandoned` and `ADR-108 §Consequences` rather than restate them.

## Findings for the record keeper

Each is a gap or a seeming contradiction, not a decision.

1. **`UL-54: Sweep` and `ADR-88: A plan keeps the citations it was written with` describe a step no use case holds.** `UL-54` defines a sweep as one pass that carries an agreed change to a term, or to a record's citations, into every sentence it reaches. `ADR-88 §Context` says "A sweep repoints the citations of a superseded record, removes those of a retired one, and replaces a renamed or redefined term". Now the acceptance moves edges (`ADR-110`), invalidated sentences take successors (`UC-105`, `ADR-113`), and the reification is brought up to date by `UC-114 §4, §5, §6`, which say "brings each place found up to date" and never "sweep". The cut `AGENTS.md` L171-172 still says "sweep the agreed word everywhere in one pass". Open: does the sweep keep a meaning, for instance as what `Reify a change to the system §4, §5, §6` do, or does `Sweep` take a retirement and `A plan keeps the citations it was written with` a successor?
2. **The rules for writing a record's text have no record.** Being brief, defining by defining, one reason to change, a title that is a headline, one decision to a proposal with its consequences (rework.org, 2026-12-03), and citing rather than restating another record (rework.org, 2026-11-27, "Cite, never restate"). They lived in `AGENTS.md` and now only in the moved text. No category is plainly theirs (a style guide record is for what screens are made with). The skill would carry text that reifies no record.
3. **No form record for five categories.** `UC-108 §1` cites forms for use cases (`IO-76`), business rules (`IO-74`), architectural decisions (`IO-75`) and data descriptions (`IO-82`) only. No record gives the text form of a UI, style guide, I/O format, performance target, term or bounded context record, yet `UC-108 §var 2'` lists UI, style guide and term records, and leaves performance targets, I/O formats and bounded contexts out. The skill's templates for those would rest on the knowledge base alone.
4. **Committing proposal files.** The moved text says the proposal file is committed alone, and the acceptance goes in a commit of its own. No standing record says so. Rework.org says git holds no records (`ADR-20261015-70tz`, one commit for each record change, is superseded), and this project commits its store only with the service stopped. Open: is committing proposal files a fact of this project for its `AGENTS.md`, or does it go? No record says where a project keeps its proposal files either, so the skill cannot name a place.
5. **Placement tests.** `UL-83: Placement tests` (Record management) defines two questions. Rework.org "Placement tests" still has them "to be redone", with a twelve-question triage draft. The skill can only follow `UL-83` until that is decided.
6. **The tools behind the subfunctions are not all built.** `UC-105 §2` has the system give a list of related standing records, which rework.org makes a recall-first and vector search; recs-db's `search` is a word search and the embedding model is not chosen. `UC-108 §2b, §var 2b` has the system compile a data description's Lean; recs-db has no `check compile`. The skill will have to say what the agent does in their place.
7. **A new term's bounded context is asked nowhere.** `UC-108 §2a, §2a1, §2a2: Draft a record in its category's form`.
   - §2a: the record needs a term the ubiquitous language does not define
   - §2a1: the agent asks which word names the term
   - §2a2: the agent drafts the term's record into the proposal

   No step asks which bounded context the term belongs to, though `BR-75: A term belongs to one bounded context` refuses a term without one. Rework.org's Core domain bootstrap, and the agent asking and reminding the record keeper to rename it, are still "Remaining".
8. **The skill flow is missing.** `ADR-120: Keep the order of the skills in a skill flow beside them` names `skills/skill-flow.dot`, which was never written (rework.org "Improvements"). The hand-off of item 23 would be one of its edges.
9. **The vision template has no home.** Rework.org "The vision" keeps the three-section template "as reference advice in the skills" under "Remaining". The vision is no record, so `UC-108` does not draft it; `UC-115` is the only use case that drafts a vision. Open: does that advice go to this skill or to recs-kickstart?
10. **Two commands make a proposal.** recs-db has both `propose FILE` and `supersede FILE` ("as propose; each record names what it supersedes"). `UC-101 §1` and `IO-79` know one proposal file. Open: is `supersede` still meant, or is it a remnant?
11. **Example prefix in skills.** The records' examples use EX, and the cut `AGENTS.md` uses X. Rework.org rules only on examples inside records. Open: which do the skills use?

## Estimate

**Large rewrite.** Every section but "Writing Rules" changes. The categories,
placement tests, statuses, flow, superseding and sweeps are replaced by the
use cases' flow. Two sections leave for other skills. New material comes in:
the proposal and revision files, the double-bracket edge form, review and
agreement replies, asking through `UC-104`, and a template and examples for
each of ten categories in `assets/` and `references/`. The evals that test
this skill (`proposing-a-record`, `rejecting-a-proposed-record`,
`superseding-two-features`, `writing-an-old-doc-as-a-feature`) are on the old
shape too (rework.org "Evals"); they were not run.

**Riskiest change:** removing the sweep (items 11, 12, 23, 34). It takes away
the skill's grep-every-stem recall and its one-pass change to code. Recall
then rests on `UC-105`'s edges and a word search, with the vector search not
built (finding 6), and on another skill picking up `UC-114 §4` once
acceptance is done, while the skill flow that would hold that hand-off does
not exist (finding 8) and `UL-54: Sweep` still stands (finding 1). Done
loosely, an accepted rename leaves the reification saying the old word, and
no skill owns finding it.
