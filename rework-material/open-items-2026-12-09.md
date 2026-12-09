# The open items of rework.org, checked against the store

Read-only analysis, 2026-12-09, of `rework.org` at 01be1fc. Every record named
here was opened with `./recs-db show`, its edges read with `cites` and
`cited-by`; proposals with `./recs-db proposal TRF-n`. `./recs-db proposals`
lists no open proposal; `./recs-db check citations` reports that every standing
record cites only standing records.

The record keeper's order (rework.org, "* Open", 2026-12-09): (1) the records
about records, (2) the older record-shape work, then, not now, (3) the
reification: the skills, AGENTS.md, the evals, the service and recs-db.

Classification: DONE (a standing record, an accepted proposal or a commit
settles it), STALE (what it names no longer exists, or a later ruling replaced
it), OPEN 1, OPEN 2 or OPEN 3 (by the group above).

Counts over the 57 unchecked items: DONE 10, STALE 1, OPEN 1: 10, OPEN 2: 16,
OPEN 3: 20. Section 1b adds 24 more items that rework.org states as open
(an `Open:`, a `Remaining:`, a "still to decide") without a checkbox of their
own, and three found while checking.

---

## 1. Every unchecked item

| Line | The item, in short | Class | Evidence, or what it is and depends on |
|---|---|---|---|
| 46 | Gherkin is constrained to ubiquitous-language verbs | OPEN 2 | No record holds it: `IO-74: A business rule's text opens with its rule and numbers its examples` reads an example as free lines after its name, and `SG-4: Question card` fixes Given, When and Then for the question card only. Ruling first: what a "ubiquitous-language verb" is (line 187 counts a verb as a use of a term where it carries the term's meaning). Then an `IO-74` successor or a new business rule. Depends on the business-rule form question in section 3 ("Does `IO-74` fix the Given, When and Then lines?"). |
| 47 | Redo the example feature (F-20261114-st19) and `ears-over-gherkin.org` from Wynne | OPEN 2 (record half STALE) | The feature is gone: TRF-118 dissolved F-27 *The agent writes an example* into the question card, now `SG-4: Question card` (TRF-131). `docs/knowledge-base/ears-over-gherkin.org` still argues "why feature records are written in EARS" (last commit a417447), and no feature stands. Ruling first: rewrite the entry from `wynne-example-mapping.org`, or drop it now that features are retired. A knowledge-base change, not a record. |
| 52 | Redo the placement tests | OPEN 2 | `UL-83: Placement tests` stands (TRF-124) with the old two questions; the 12-question triage draft (`cockburn-spokes/triage.md`) is in no record. Ruling first: whether the triage becomes a record, and of which category (a business rule; an I/O record beside the forms; a step of `UC-108: Draft a record in its category's form`). Then a successor of `UL-83`. Depends on the forms for the six categories (group 1), since the triage places records into UI, SG, IO and PERF. |
| 90 | AGENTS.md "Framing a question" follows `UC-104: Answer a question the agent raises` and its reply | DONE | 62d9ec9 "AGENTS.md: framing a question follows UC-104, its reply and the question card"; AGENTS.md now holds the layers, the bounded context with each term and the Given/When/Then card. |
| 94 | The framing example is a full Wynne card | DONE | `SG-4: Question card` (TRF-131, succeeding SG-1 of TRF-118): name, `Rule:` line, Given/And, When, Then/And. |
| 95 | An undecided outcome as labelled options, not a bare `?` | DONE | `SG-4` "never write the outcome as a bare question mark", and its fifth refused example. |
| 96 | Options in the Given, the Then under each | DONE | `SG-4` "put the options in the Given, labelled (a), (b) … and play out the Then under each". |
| 104 | Where a project keeps its records database is no ADR: a use case step, a UI record, the default location as a business rule | OPEN 2 (kickstart) | No standing ADR on the store's location (ADR-81jq is gone); but no step of `UC-115: Start a project's records from its reification` chooses where the records database is kept, no UI record presents it, and no business rule gives the default (the service's default is `$XDG_DATA_HOME/recs/store`, `service/lib/recs_service/config.ex`). Already ruled: a successor of `UC-115`, a new UI record and a new business rule. Depends on the UI form (group 1). |
| 106 | The ubiquitous language projection read in two tiers | OPEN 3 | Recorded: `ADR-128 §Consequences: Ship the system as skills` "the ubiquitous language in two tiers among them". `./recs-db projection UL` still lists every term flat. recs-db and the service. |
| 134 | The Lean is a property of the record; the agent compiles a throwaway Lean project | OPEN 3 | `UC-108 §2b1, var 2b` hold the compile; nothing compiles yet ("check compile" remaining, line 145). |
| 135 | The compile is a write rule of the service | OPEN 3 | No write rule compiles Lean. Its business rule is not recorded either; the service work. |
| 139 | Lean 4 is the skills' default; installing it is part of installing recs-db; a knowledge-base entry on Lean 4 | OPEN 3 | No Lean 4 entry under `docs/knowledge-base/`. Skills and packaging. |
| 142 | recs-db ships with the skills; skills may name its commands; CONTRIBUTING.md narrowed | OPEN 3 | `ADR-128 §Consequences` has the agent run recs-db's commands; shipping it with the skills and the CONTRIBUTING.md rule are reification. |
| 146 | The queries must serve root conditions and second-order effects (Unverified) | OPEN 3 (research) | The second-order half is carried in the records by `UC-105: Find what a proposal changes` and `ADR-126: Make each change to the system in one record, and find what it affects through the graph`; no use case finds root conditions. Whether two hops is the right shape is still unresearched. |
| 163 | The user workflows citing superseded user workflows come in one at a time | DONE | No F or UW record stands or is proposed (rework.org line 320, checked 2026-12-09; projections above); the last went by TRF-117 to TRF-121. |
| 190 | Improve the status terms: Accepted (Proposal context) is the act of agreeing, not a status; Accepted (Record management) is the status of a record in force | OPEN 2 | `UL-69: Accepted` (Proposal context) and `UL-60: Accepted` (Record management) still define statuses (the item's UL-36 and UL-22 are their old numbers). Ruling first: the words. Then successors of the terms and of every record that uses them. Depends on the term-form question "Must a definition substitute for its term?" (section 3, UL), which touches the same seven status terms. |
| 200 | Later: an interest's stakeholder name counts as citing a term, like a field | OPEN 1 (later) | A successor of `BR-86: A proposed record's text cites in double brackets each term it uses and each use case it calls`, then the service. The record keeper marked it "later". |
| 201 | Later: a term for a proposal not yet sent ("draft") | OPEN 1 (later) | Ruling first: whether it is needed, and the word. A new term in the Proposal context. |
| 202 | Wherever the agent shows a term, it gives its bounded context | DONE | `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` "Give a term with its bounded context after its citation, in parentheses" (TRF-118). |
| 210 | Later: vector embeddings help the agent judge whether words say a term | OPEN 3 | Service; waits on the embedding model work (line 263). |
| 229 | No fixed rule places a word like "due"; the agent raises a second meaning in one bounded context | DONE | Overtaken by `BR-82: No two terms of one bounded context are spelled alike` (TRF-117), `UC-108 §2c` and `UC-104 §3b`, which stop and ask where a word is spelled like a term of its bounded context. "Shows every way the word is used there" is not written in a record; the skill may carry it. |
| 230 | Rename `Term` to "Ubiquitous language term" through *Rename a term* (UW-20261014-svb1) | OPEN 2 | The route is gone: TRF-117 retired *Rename a term*; a rename is now an ordinary proposal. `UL-15: Term` still stands. Ruling first: confirm the rename still holds, now that `BR-90: A record's title is short and tells a reader of its category why and when to open it` and the title ruling (line 371) give a term its word as its title. Then a successor of `UL-15`, and a successor for each record whose sentence says the old word (line 170). |
| 234 | "Cataloged text" goes; no failing test about the UI without the UI record it asserts | OPEN 3 | "cataloged" still in `skills/recs-test-driven-development/SKILL.md` and five other skill files. |
| 237 | Kickstart drafts use case by use case from the heart of the core domain, ADRs last | DONE (records) | `UC-115 §5, §6: Start a project's records from its reification` (TRF-120, TRF-124). The kickstart skill follows in group 3. |
| 238 | The entry-point analyzer owns timing evidence; the history analyzer keeps written reasons | OPEN 3 | A recs-kickstart skill matter; no record names the analyzers. |
| 241 | The order of the first eval attempts | OPEN 3 | Evals. |
| 244 | Every record reaches the vision through at least one stakeholder interest, as a check | OPEN 2 | No record holds the check. Research and ruling first: what the trace is (interest to vision) and who runs it. Depends on the use-case form question "One line to a party?" (section 3, UC), since interests are what the trace ends at. |
| 262 | The Lean compile is one of the service's write rules, on a pinned Lean | OPEN 3 | As line 135. |
| 263 | Embeddings: model F2LLM-v2-1.7B, pinned, fetched on first start; what gets a vector is open | OPEN 3 | Service. |
| 269 | AGENTS.md holds only every-reply guidance and project facts; procedures move into skills | OPEN 3 | Partly done: 2d8618d "cut to what every reply needs", 8342121 "cite no record". AGENTS.md is 198 lines and still holds the comment procedure ("How to work on the reification"). |
| 271 | The service fetches Lean 4 and `relate serve` at pinned versions | OPEN 3 | Service. |
| 275 | Where the service does not run `relate serve`, it refuses a Relate of another version | OPEN 3 | Service. |
| 293 | The use case changes first and the UI follows; the service reports a step a person sees that no UI record presents | OPEN 2 | No record holds it. `BR-66: A record has edges only to its own category and the categories its category points to` lets a use case point to a UI record, not the reverse, so "no UI record presents it" means a step with no edge to one. Ruling first: how a step is marked as one a person sees. Then a business rule; the report is service work. Depends on the UI form. |
| 294 | A repoint that changes only a key is shown apart from a real change | STALE | The 2026-12-05 rulings replaced repointing by successors with moving edges in place (`ADR-110: Move each edge that says what a record rests on to the successor of the record it names, in place`): a key-only move gives the citing record no successor at all, and `UI-47: The reply that shows a proposal` lists the moves apart, under "Moved edges". |
| 303 | Two AGENTS.md; the shipped one is written and checked by evals, never generated | OPEN 3 | The records half is done: `ADR-130: The skills and AGENTS.md keep their citations in a reification map` and `ADR-122: The system lives apart from any project that uses it`. The eval-checked shipped AGENTS.md is reification. Note: line 362 (2026-12-08) says AGENTS.md "is generated from" the records, against this line's "It is not generated from the records' text"; a ruling may be needed on which holds. |
| 305 | In an adopting project's AGENTS.md the shipped text sits in a marked section | OPEN 3 | recs-kickstart. No record holds it; it may want an ADR when the reification is taken up. |
| 337 | How the graph tells decisions about agentic reification from those about code | OPEN 2 | Ruling first (the record keeper was "wondering"). Ties to line 392; `ADR-119: The code reification skills are a prototype adapted from superpowers` is the decision named. |
| 338 | Where the skills and AGENTS.md meet the records: a mapping apart from the text | OPEN 2 | The word and the decision are done: `UL-84: Reification map`, `ADR-130` (TRF-125, TRF-133). Open: the map's form (an I/O record), and whether the skill flow of `ADR-120: Keep the order of the skills in a skill flow beside them` is it or sits beside it (ruling). Depends on line 392. |
| 339 | Code: a mapping may be healthier than comments as citations | OPEN 2 | Ruling first ("maybe"). `ADR-131: A comment in code or a test is a citation and nothing else` stands until then. Depends on line 338's form. |
| 344 | Where "a changed record means a new plan" stands as a record | OPEN 2 | `ADR-123: A plan keeps the citations it was written with` speaks only of bringing the reification in line; `UC-116 §6b2: Reify a change to the system` covers only a decision that comes out of the plan. Ruled (lines 342 and 343), so drafting only: a new ADR, or a successor of `ADR-123`. |
| 345 | Planning for reification by ordered tasks of two kinds | OPEN 2 (later) | Ruling first on the words for the two kinds; the record keeper wants it after the system is usable. |
| 353 | The one pass over service/ and recs_db/ comments | OPEN 3 | Code. |
| 354 | How to write each category becomes records; forms for UI, SG, IO, PERF, UL, BC; the writing rules | OPEN 1 | Partly done: attachments (TRF-130, `UL-88: Attachment`), cite rather than restate (`BR-89: A record cites another record rather than restate it`), titles (`BR-90`). Open: the six form records, and the writing rules not yet recorded (brief, defining, one reason to change, one decision per proposal). Research done (`rework-material/form-research/`). Rulings first: the questions in section 3. Then six new I/O records, with their attachments, and a successor of `UC-108`, whose §1 names only four form records. |
| 360 | No record says an abandoned record's text stands as written and its identifier stays taken | OPEN 1 | The identifier half is done: `ADR-108 §Consequences: Number each category of record, and proposals, from a sequence of its own that the service draws` "an abandoned record keeps its number", and `BR-77 §1: A record a revision removes from its proposal is abandoned`. The text half is open: `ADR-113: Every change to what an accepted record says supersedes it` covers accepted records only, and `UL-87: Abandoned` may not hold it (`BR-66` gives a term no edge to a decision). Ruling first: a successor of `ADR-113`, or a business rule. |
| 372 | The standing UI, I/O, DD and SG titles take their category's form; long ADR titles shortened | OPEN 1 | Successors. Depends on line 381 (each category's title form). |
| 377 | No record says how a reply refers to a record no proposal file holds yet | OPEN 1 | Ruling first. `SG-8: A proposed record's section` covers only a record a proposal proposes. A new style guide record, or a successor of `SG-6: Reference to a record`. Ties to the UI question on plain-text record names (section 3). |
| 378 | `UL-91: Quote` (Record management) uses `UL-75: Retirement` (Proposal context); may a term use a term of another bounded context? | OPEN 1 | Ruling first. Then a business rule, and a successor of `UL-91` if the answer is no. |
| 379 | The examples of BR-75, BR-86 and BR-87 use "Quote", now a real term; `UC-104 §7` could name the question card | OPEN 1 | Successors of `BR-75: A term belongs to one bounded context`, `BR-86` and `BR-87: A proposed record's text cites in double brackets only records it has an edge to` with another example word, and of `UC-104` using `UL-89: Question card` (a use case may use a term). Light ruling: which example word, and whether `UC-104 §7` changes. |
| 381 | Each category's title form is its own decision, recorded with its form; PERF's is not ruled | OPEN 1 | Part of line 354. Ruling first for PERF. Successors of `IO-74`, `IO-75`, `IO-76` and `IO-82` to give their title forms. |
| 387 | Situations no use case covers: a bug found outside a plan; merging and pushing after the record keeper agrees | OPEN 2 | New use cases of Record reification; rulings first. `UC-116` ends at §8, the record keeper agreeing. Depends on line 392. |
| 390 | ADR-121 names "the one recs-kickstart carries, this repository's, and an adopting project's own facts"; say any project's AGENTS.md | OPEN 1 | Its successor, `ADR-130 §Decision`, still names them (TRF-133 kept the sentence). Ruled: a successor of `ADR-130`. No dependency. |
| 391 | Spelling alike beyond lowercasing (Straße, non-Roman scripts) | OPEN 3 (deferred) | Deferred by the record keeper, with embeddings; a successor of `BR-82` would come with it. |
| 392 | Bounded contexts for reification: one general, one per specific reification | OPEN 2 | Ruling first (a direction, line 329). New bounded context records, and a successor of `BC-4: Record reification`. |
| 393 | `skills/skill-flow.dot` was never written | OPEN 3 | Skills catch-up. |
| 394 | A use case carries an accepted rename into the code, tests and skills | DONE | `UC-116 §4, §5, §6: Reify a change to the system` (TRF-121, TRF-124, TRF-126): §4 finds each place that cites a record the change superseded or retired, "or says a term it superseded". |
| 395 | A flow that extracts a component reused across UI records into a style guide record | OPEN 2 | A new use case; ruling first (line 301 leaves it to judgement). Depends on the SG form (group 1). |
| 396 | `recs-db proposal TRF-130` lists no moves | DONE | No longer reproduces: on 2026-12-09 `./recs-db proposal TRF-130` lists each move of an edge to ADR-99 under "Moves:". No fix commit identified. |

## 1b. Stated open without a checkbox of their own

| Line | The item | Class | Evidence, or what it is and depends on |
|---|---|---|---|
| 72 | "Open: the proposals' bounded context and the records' bounded context are both a knowledge graph; the tension is to be resolved" | OPEN 1 | Ruling first. |
| 72 | Remaining: Core domain at setup, and the agent placing each term | OPEN 1 | Partly overtaken: `UC-115 §5` has the record keeper name the core domain and the bounded contexts at the start, so a shipped bounded context named "Core domain" may be moot. `UC-108 §2a` asks which word names a term, not which bounded context it goes in. Ruling first: whether a Core domain default is still wanted. Then a successor of `UC-108`. |
| 72 | Remaining: raster image files beside the store | OPEN 3 | Service. |
| 72 | Remaining: the shared-subfunction check in recs-writing-records | OPEN 3 | Skills. |
| 72 | Remaining: a Record realization use case succeeding *Realize a change to the system* | DONE | `UC-116` (TRF-121, TRF-124). |
| 72 | "the conversation about UI-20261128-5qtt, the reply that shows a proposal, is still to have" | DONE | `UI-47` stands, the last of fourteen agreed versions of the reply (`./recs-db lineage UI-47`), through TRF-129 and TRF-131 most recently. |
| 100, 105 | Remaining: the old records and projections still under docs/ | DONE | cfcb1a4 "Delete the org records and projections under docs/, now in the store". |
| 115 | Remaining: the read endpoint applying "Accepted, as of P" | OPEN 3 | Service. |
| 129 | Remaining: a reification naming its point | OPEN 3 | No record; reification. |
| 145 | Remaining: check compile | OPEN 3 | recs-db. |
| 216 | Remaining: writing the imports into a Lean file | OPEN 3 | recs-db. |
| 227 | A retirement's reason makes no edge (the record keeper's hunch, being explored) | OPEN 1 | Ruling first. |
| 270, 273, 274 | Remaining: single-binary packaging; the one pinned Lean; fetching the pinned `relate serve` | OPEN 3 | Packaging and service. |
| 280 | "Open: whether the service checks that every citation in a record's text has an edge" | DONE | `BR-87` (TRF-129; its first version BR-59 by TRF-115), with the 2026-12-05 ruling that a citation is an edge. |
| 302 | Remaining: the question card style guide record | DONE | `SG-4: Question card` (TRF-131). |
| 311 | Remaining: the vision template as reference advice in the skills | OPEN 3 | Skills. |
| 338 | "Open: its name, its form, and ADR-120" | see line 338 | Name done (`UL-84`); form and `ADR-120` open. |
| 363 | "To check: whether SG-3's five rules are one element; whether SG-1 and SG-3 run long because an agent reads them" | DONE | TRF-131 split them into `SG-4` to `SG-8`. |
| 370 | "Open: whether a style guide record is titled by a headword" | DONE | Line 371 ruling, `BR-90` (TRF-132), `SG-4: Question card` (TRF-131). |
| 373 | "Open: each new term's bounded context" | DONE | Lines 374 and 375; `UL-89`, `UL-90`, `UL-91` belong to `BC-2: Record management` (TRF-131). |
| 382 | "Open: no record says how a decision cites the knowledge base" | OPEN 1 | `UL-80: Citation` lets a citation name a knowledge-base heading, and `ADR-131` lets code cite one; no record says how an ADR cites one, and `ADR-98: Write the knowledge base in org` is about the writing. Ruling first. Then perhaps a successor of `IO-75: An architectural decision's text holds its context, decision and consequences, in that order`, taken up with the forms. |
| 385 | Remaining: the reviewer skill `recs-reviewing-code` | OPEN 3 | Skills catch-up. |
| 400 | Remaining: "reification" in AGENTS.md, the skills, the evals, README, docs | OPEN 3 | Reification. |
| gap.md | The one successor gap.md listed as due now and not yet made: ADR-99's successor cites ADR-108 | OPEN 1 | TRF-129 made eleven of the twelve. The twelfth was not: `ADR-128 §Consequences` still says "the decision that the service draw each identifier's number" with no edge to `ADR-108` (TRF-130 and TRF-133 kept the sentence). Ruled already (restating, line 358). A successor of `ADR-128`. No dependency. |

Found while checking. These need a look, and were not followed further:
- The text of `UC-115 §7` still reads `[[ADR-90 §Decision][…]]`, while its edge goes to `ADR-122` (`./recs-db cites UC-115`). The 2026-12-05 ruling has the move rewrite the text with the edge. This may be a defect in the move's rewrite (group 3), or the store may be showing the text it held before the move.
- `DD-36: A category is one of the kinds of record, named by its prefix` says "kinds" in its title and docstring. Line 191 rules that "kind" for a category is reworded to "category".
- `UI-36: The reply that lists the open proposals, each by its source record` and `IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` are still cited by nothing.

---

## 2. Groups 1 and 2 in a working order

Each step says whether the record keeper must rule first. "Questions before
successors": no successor in a step is drafted before its question is answered.

### Group 1: the records about records

1. **Two successors already ruled.** No ruling needed and no dependency; either can go at any point.
   - A successor of `ADR-128` that cites `ADR-108` where it restates it (gap.md's leftover).
   - A successor of `ADR-130` that says any project's AGENTS.md (line 390).
   One proposal each, since a proposal holds one decision.
2. **The form questions.** The record keeper rules: the gap.md questions of section 3, category by category, one situation at a time. Also the title form for PERF (line 381), and which writing rules become business rules (line 354: brief, defining, one reason to change, one decision per proposal). Suggested order: UL and IO first, since the I/O form is the form of every form record and the UL questions also touch the status terms of group 2. Then UI and SG, then UC, BR, ADR, BC and DD.
3. **The six form records, each with its title form.** The record keeper rules each draft. New I/O records for UI, SG, IO, PERF, UL and BC, each with its attachments (`ADR-128`, `UL-88`). Successors of `IO-74`, `IO-75`, `IO-76` and `IO-82` add their title forms (line 381), and a successor of `UC-108` names all ten form records. This depends on step 2: forms come before title forms, and both before the title successors.
4. **Gap successors and title successors, by category.** The record keeper agrees each proposal. Which records take a successor is set by the step 2 answers (up to about 45, section 3). In the same pass, the titles of the standing UI, I/O, DD and SG records and the long ADR titles take their category's form (line 372). A record that takes a successor for both reasons takes one successor, if the record keeper allows the two in one proposal. This depends on steps 2 and 3.
5. **Small items that need a ruling.** Each item is one question to the record keeper, and each can be asked at any point. The drafting waits on the answer.
   - The text of an abandoned record stands as written (line 360): a successor of `ADR-113`, or a business rule.
   - May a term use a term of another bounded context (line 378)? A business rule, and perhaps a successor of `UL-91`.
   - A reply's reference to a record no proposal file holds (line 377). Ask it together with the UI question on plain-text record names.
   - How a decision cites the knowledge base (line 382). It ties into the ADR form, step 2.
   - The example word that replaces "Quote" in `BR-75`, `BR-86` and `BR-87`, and whether `UC-104 §7` names the question card (line 379).
   - Core domain at setup, and the agent placing each term (line 72).
   - The tension between the proposals' and the records' knowledge graphs (line 72).
   - Whether a retirement's reason makes an edge (line 227).
   - Later, by the record keeper's word: the "draft" term (line 201), and a stakeholder name counting as citing a term (line 200).

### Group 2: the older record-shape work

1. **Status terms** (line 190). The record keeper rules the words first. This depends on group 1's UL answer to "must a definition substitute for its term?". Then successors of `UL-60`, `UL-69` and the status terms beside them, and of the records whose sentences change.
2. **The Term rename** (line 230). The record keeper confirms the rename first. Then a successor of `UL-15`, and successors for the sentences it invalidates. This depends on the UL form (group 1).
3. **Gherkin and examples** (lines 46, 47). The record keeper rules what a "ubiquitous-language verb" is, and whether `ears-over-gherkin.org` is rewritten or dropped. Then a successor of `IO-74`, or a new business rule. This depends on group 1's BR answer on Given, When and Then.
4. **Placement tests** (line 52). The record keeper rules whether the 12-question triage becomes a record, and of which category. Then a successor of `UL-83`. This depends on group 1's forms, since the triage places records into the six categories.
5. **Kickstart: where the records database is kept** (line 104). Already ruled. A successor of `UC-115`, a new UI record and a new business rule for the default location. This depends on the UI form (group 1).
6. **The UI follows the use case** (line 293). The record keeper rules first: how a step is marked as one a person sees. Then a new business rule; the report itself is group 3. This depends on the UI form.
7. **Tracing to the vision** (line 244). Research, then a ruling. Then a new business rule or use case. This depends on group 1's UC answer on interests.
8. **Bounded contexts for reification** (lines 392, 337, 329). The record keeper rules the contexts first. Then new BC records, and a successor of `BC-4`; gap.md's question on `BC-4` waits here.
9. **The reification map's form, and code comments or a map** (lines 338, 339). After step 8. The record keeper rules first on `ADR-120`'s skill flow and on comments against a map. Then a new I/O record for the map, and perhaps a successor of `ADR-131`.
10. **Planning.** "A changed record means a new plan" (line 344) is ruled already, so it can be drafted at any point: a new ADR or a successor of `ADR-123`. "Planning for reification by tasks" (line 345) comes after the system is usable, and the record keeper must agree the words for the two kinds of task first.
11. **Uncovered situations** (lines 387, 395). After step 8. The record keeper rules each first. They are new use cases: a bug found outside a plan; merging and pushing after agreement; extracting a component into a style guide record. The last depends on the SG form.

---

## 3. The open questions in gap.md, and the successors each blocks

gap.md was written on 2026-12-08, before TRF-129, TRF-131, TRF-132 and TRF-133.
Its record numbers are brought up to date here:
- UI-31 → UI-39, UI-32 → UI-40, UI-33 → UI-46, UI-34 → UI-45, UI-37 → UI-47, UI-38 → UI-48
- UL-58 → UL-85, UL-59 → UL-86, UL-67 → UL-87
- BR-60 → BR-86, BR-81 → BR-87
- SG-1 → SG-4, SG-3 → SG-6, SG-7, SG-8
- ADR-99 → ADR-128

What has been settled since is marked so.

### UI
- **Is a command's stream and exit status part of the UI record, or an I/O record of its own?** Blocks `UI-35: The reply recs-db gives when a proposal is revised` and `UI-36`.
- **Is the plain-text record name a style guide record of its own?** Blocks `UI-35` and `UI-36`, and ties to line 377. The handle form of the old UI-34 is settled: `SG-8`, which `UI-45: The reply that tells the record keeper why a write rule refused a change` cites.
- **Do the shared words become style guide records?** The shared words are "The records are as they were.", "Back to …", and "left as it was proposed" (the two wordings differ). The record keeper also chooses which wording holds. Blocks `UI-39: The reply that tells the record keeper a record no longer stands`, `UI-40: The reply that tells the record keeper the proposal is already accepted or abandoned` and `UI-45`; the store still shows all three phrases in them. "(candidate)" is settled: `SG-5: Candidate mark`.
- **Is each condition a section with a key?** Blocks every UI record (eight). It also decides whether a business rule example can cite the one line a person sees.
- **One example to each condition: required, or the writer's choice?** Blocks `UI-39`, `UI-45` and `UI-36`.
- **Does `UI-36` keep a reason to exist with no use case citing it?** Blocks `UI-36`: it would be retired, or cited.

### IO
- **Is the paragraph on who writes, who reads and whether the form may change required in every I/O record?** Blocks up to ten records: `IO-71`, `IO-72`, `IO-74`, `IO-75`, `IO-76`, `IO-77`, `IO-81`, `IO-82` and `IO-83`, and `IO-80` for its change promise.
- **Do the four form records take a reader's list and a refused example?** Blocks `IO-74`, `IO-75`, `IO-76` and `IO-82`.
- **One spelling for the lead lines?** Blocks `IO-71`, `IO-77`, `IO-80`, `IO-81` and `IO-83`.
- **Is strict reading stated once, in a business rule each I/O record cites?** Blocks a new business rule, and a successor of each I/O record that reads.
- **Are entries and examples sections?** Blocks every I/O record (thirteen).
- **Does recs-db read the I/O form itself?** Blocks no successor; it is a reification question.
- Not a question in gap.md: `IO-77` is cited by nothing.

### SG
- Settled: one rule, or a family under one headword. The Parnas ruling (line 366) and TRF-131 split SG-1 and SG-3 into `SG-4` to `SG-8`; gap.md's checks A and B are answered by that split.
- **Is "where it applies" required?** Blocks `SG-2`. `ADR-131` gives a second citation form for code beside it, and neither record says which binds where.
- **Does the form carry slots?** Blocks every style guide record (six).
- **Are the base rules and the elements one form or two?** Blocks `SG-2`, `SG-6`, `SG-7: Quote` and `SG-8` (the rules) against `SG-4` and `SG-5` (the elements).
- **Do the variations and the shared words of the UI records become style guide records?** See UI above. Answering it may add new records, not successors.
- Missing records, not successors: "No message ends in a period", and recs-db's renderings of a record name, a section list and a status.

### UL
- **Where do the layout sentences go?** Blocks `UL-61: Projection`, `UL-62: Identifier`, `UL-64: Title`, `UL-77: Invariant` and `UL-80: Citation`. The store still shows `UL-62` and `UL-80` restating the file form and the citation form.
- **Must a definition substitute for its term?** Blocks the seven status terms: `UL-56: Proposed`, `UL-60`, `UL-69`, `UL-70: Abandoned` (Proposal context), `UL-85: Superseded`, `UL-86: Retired` and `UL-87`. It is also the gate for group 2's status terms (line 190).
- **Is a definition by list allowed?** Blocks `UL-72: Record change` and `UL-78: Edge`.
- **Does a term keep its refused words, and under what label?** Blocks `UL-49: Category`, `UL-68: Invalidated sentence` and `UL-81: Reification`.
- **May a term carry a second sentence?** Blocks `UL-1: Record`. The terms `UL-1` uses without citing them stay uncited whatever the answer, because `BR-67: No chain of edges leads back to the record it starts from` refuses the loop.
- Settled: the restated behaviour in UL-58, UL-59 and UL-67 was taken out by `UL-85`, `UL-86` and `UL-87` (TRF-129). This is what left line 360 open.

### BC
- **Does `BC-2` drop its sweep clause now?** Sweep was retired by TRF-127, and `BC-2` still says "carries a changed word into every place that uses it". Blocks one successor of `BC-2`.
- **Does `BC-4` wait for the bounded contexts for reification?** Its purpose says "working software". Blocks a successor of `BC-4`, and waits on group 2, step 8.
- **The name suffix; people or a project; one to three sentences; relationships.** Blocks `BC-1: Proposal context`, or `BC-2` and `BC-4`.

### PERF
- **The form of the first performance record, and its title form** (line 381). Blocks no successor, since no PERF record stands; it blocks the first PERF record.

### UC
- **One line to a party?** Blocks a successor of `IO-76`, and nine use cases that would merge their lines: `UC-88: Change the standing records`, `UC-92: Review a proposal`, `UC-96: Supersede an accepted record`, `UC-104`, `UC-106: Create a proposal`, `UC-107: Retire an accepted record`, `UC-109: Agree to a proposal`, `UC-115` and `UC-116`.
- **Does a subfunction carry stakeholders and a trigger?** Blocks `UC-104`.
- **Is a two-step scenario allowed?** Blocks `UC-88`, `UC-91: Abandon a proposal`, `UC-94: Validate a proposal against the standing records`, `UC-101: Send a proposal` and `UC-108`.
- **Does the form gain an open-issues field?** Blocks a successor of `IO-76`.
- Not a question, and waiting on the forms: `UC-108` names the ten form records once they stand (line 354).

### BR
- **Is a list of conditions one rule?** Blocks a split of `BR-66`, and perhaps of `BR-86` and `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`.
- **Does a business rule that only repeats a data description's invariant stand?** Blocks `BR-75` and `BR-78: A proposal has a title`.
- **Does `IO-74` fix the Given, When and Then lines?** Blocks a successor of `IO-74`, and ties to line 46.
- Settled: BR-60 and BR-81 now cite `ADR-114` as `BR-86` and `BR-87` (TRF-129).

### ADR
- **Does a procedure-shaped decision stand?** Blocks `ADR-110`.
- **May a one-off migration hold several choices in one record?** Blocks `ADR-124: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`.
- **Do "harness capability" and "harness profile" become terms, or leave `ADR-9`?** Either way, a successor of `ADR-9: Render each harness's package from capability markers and a harness profile`.
- Ruled already, not done: `ADR-128` cites `ADR-108` (section 1b). Long titles now fall under `BR-90` (line 372).

### DD
- **Does `DD-36` still list a message catalog record (`msg`)?** It also still lists feature and user workflow, which `DD-40 §v3: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges` excludes. Blocks a successor of `DD-36`, which could also reword its "kinds" (line 191).
