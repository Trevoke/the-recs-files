# The nine user workflows, reviewed as use cases (for the record keeper)

Nothing here is a record change. Nothing is drafted into the store, nothing under `docs/` is edited, nothing is committed.

Read for it: `AGENTS.md`; `rework.org` in full; `docs/vision.org`; `docs/knowledge-base/cockburn-use-cases.org` and the four other Cockburn entries (`cockburn-gives-shared-behaviour-a-use-case-of-its-own-and-leaves-a-shared-screen-to-design.org`, `cockburn-places-a-requirement-by-behaviour-first-and-leaves-the-borders-between-the-other-requirements-open.org`, `cockburns-ui-spoke-holds-the-user-interface-design-that-satisfies-the-use-cases.org`, `cockburns-performance-requirement-is-a-time-and-frequency-target-on-one-use-case.org`) and `requirements-methods-keep-look-and-feel-rules-out-of-use-case-steps.org`; `rework-material/cockburn-spokes/triage.md`, `ui.md`, `perf.md`; `rework-material/todo.md`; for context, `rework-material/drafts/dissolve/map.md` and the change 2 draft; every user workflow in full; the three feature records the workflows link (`F-20261015-38qf`, `F-20261114-18sq`, `F-20261028-1mkt`); the UL records and ADRs the workflows lean on.

## How the review reads

- **Cockburn as the knowledge base records him.** Level by the coffee-break test and "ask why" (`cockburn-use-cases.org`, "The user-goal level is found with the coffee-break test"; "'Why' moves a goal up a level"); form by the fully dressed template (same entry, "Casual and fully dressed"); steps by the chapter 7 guidelines ("The main success scenario is 3–9 goal-achieving steps, with no UI detail"); extensions only for what the system "can and must detect" (`cockburn-places-a-requirement…`, "A condition is an extension only if…"); shared behaviour as a sub use case named in a step (`cockburn-gives-shared-behaviour…`).
- **`rework.org` corrects him.** "Actors" (lines 47–49), "Shape of the Stone reshape" (19, 21), "Evals" (126–127, 142), "No interface decision records" (172, 177, 182, 184), "Change, supersession, citation" (52–55), "Where a record change lives" (64–67, 72), "recs-db" (104), "Kickstart" (119–120).
- **Keys.** The keys below are each workflow's as it stands. Its use case successor numbers its own (`rework.org` line 53), and the sweep repoints.
- **What falls with changes 1 and 2.** Projection files, the `* Proposed` heading, a record's file and its org links all fall once the records live in the store and a projection is a read of the service (`rework.org` lines 64, 67). The review marks each step that rests on them as **falsified (store)** and doesn't argue it again.
- **OPEN** marks a finding that neither `rework.org` nor Cockburn settles. Each is framed under "Questions" at the end.

### The vision, which every interest must reach

`docs/vision.org` names one party served and two purposes:

```
The Recs Files are a set of skills that instruct an agent to keep the truth
of a system in records, and to realize the system from them.
```
(`docs/vision.org:4-5`)

```
The Recs Files also serve a purpose for the record keeper: they provide clear, concise, readable and understandable units of text, at the record keeper's desired level of granularity and detail.
```
(`docs/vision.org:11`)

```
The record keeper: the person or team whose job is to manage a project's
records, whether a developer or a product owner. Records change only at the
record keeper's direction. The agent is what the skills instruct.
```
(`docs/vision.org:14-16`)

```
A project's records: short statements, each with an identifier, of what its
system does and why. The records are the truth for the system; the record keeper is the
truth for the records.
```
(`docs/vision.org:19-21`)

So an interest reaches the vision when it is the record keeper's, and serves one of: (V1) the records hold the truth of the system; (V2) the system is realized from them; (V3) records change only at the record keeper's direction; (V4) the records are clear, concise, readable units at the record keeper's granularity. The vision names no other party. The agent is "what the skills instruct", not someone served.

### What all nine share

- **Stakeholders & Interests: missing from eight of nine.** Only `UW-20261028-838j: Answer a question the agent raises` has the section. `rework.org` line 126 says "Every record reaches the vision through at least one stakeholder interest", and line 127 says each use case's interests "are weighed against the vision". Each of the other eight is therefore a finding, and each section below proposes candidate interests with the vision line each reaches.
- **No variations anywhere.** No workflow has a Technology and Data Variations section. Where one is needed, the section says so.
- **No extension for a write rule's refusal.** The service "refuses a change that breaks one [write rule], whatever client sent it" (`rework.org` line 72). A refusal is "an extension at the step that detects it, where the user is told" (line 19). So every workflow whose agent writes a record change owes an extension at its writing step. None has one. How that extension is worded depends on Q2.
- **The minimal guarantee is the same sentence five times.** `Create a record`, `Redefine a term`, `Clarify a record`, `Rename a term`, `Supersede a record` and `Retire a record` each read `Nothing stands before the record keeper agrees to it.` (e.g. `uw-20261014-8c8f-create-a-record.org:12`). The map's `BR-agreed` ("A record change stands only once the record keeper agrees to it.") gives that rule one home. Each use case's minimal guarantee can still state what its own exits protect, but it should cite the rule rather than restate it (`rework.org` line 177: "Cite, never restate").
- **Scope and level are labelled on all nine.** Cockburn requires that ("Labeling the scope and level are not [optional]", `cockburn-use-cases.org:241-242`). The scope "The recs files" now covers a service as well as skills (`rework.org` lines 101, 152). Whether steps name that service is Q2.
- **Primary actor.** Every workflow has `:ACTOR: Record keeper`. That fits `rework.org` line 47: where a state starts a use case (`Answer a question the agent raises`), the primary actor is "the person whose earlier choice it serves". The agent is the LLM. By line 49 it is an actor "only where it really requests or serves a goal", and whether it is the system or an actor is Q2.

---

## 1. `UW-20261014-8c8f: Create a record`

File: `docs/user-workflows/uw-20261014-8c8f-create-a-record.org`

### Level
**User goal.** One person, one sitting, and the record keeper "can go away happy" with a decision standing in the records. Ask "why" of its steps and you get the use case's goal. Ask "why" of the use case and you get V1, keeping the truth of the system in records. The title names a goal the record keeper has at sea level, but a weak one: the goal is the decision being recorded, and "a record" is the vehicle. It passes, since "Register a new customer" is Cockburn's own sea-level example of the same shape (`cockburn-use-cases.org:184`).

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; User goal (lines 4–6) | Fine. |
| Stakeholders & Interests | none | **Finding.** Candidates: Record keeper, that a decision stands only once they agree (V3); that the records stay true once it stands, every sentence it falsifies replaced (V1); that the record reads as one decision under a headline title (V4). |
| Trigger | "Something worth recording surfaces: a decision, a definition, a workflow, a feature, or the exact text the system gives on a refusal or a failure." (lines 9–10) | The list is the old categories. "a feature" falls with change 3 (`rework.org` line 26), and "the exact text… on a refusal" now goes to a UI record (line 116, 172). The trigger should name the occasion and not list categories, because which category a thing goes in is step 2's to say. |
| Minimal guarantee | "Nothing stands before the record keeper agrees to it." (line 12) | Cite `BR-agreed`. |
| Success guarantee | "The record is written in a file of its own and listed in its category's projection, and every sentence it falsifies is replaced." (lines 14–15) | **Falsified (store):** "a file of its own" and "listed in its category's projection". What survives is "the record stands, and every sentence it falsifies is replaced". Under immutability, each replaced sentence's record is superseded in the same change, under one stamp (`rework.org` lines 52, 143, 169). |
| Main success scenario | 6 steps | In Cockburn's range. |
| Extensions | 2a, 2b, 3a, 4a, 4b, 6a | Missing: the write rule's refusal at 3 and 6, and the Lean compile failing at 3 for a data description ("a draft is shown only once it compiles, and a failure names each record that no longer compiles", `rework.org` line 95). |
| Variations | none | **Candidate:** how step 3 drafts differs by category (use case, business rule in Wynne's form, data description with its Lean, UI, SG, UL, ADR) while what is done stays the same. That fits Cockburn's "what is happening is the same, but how it is done might vary" (`triage.md` 1.11). Or it is spokes, the form of each kind (map Q3). |

### Steps
```
*** 2. Agent places it in a category, and searches the standing records for one that already decides it
*** 3. Agent drafts the record in its category's form and writes it as proposed, with its line under the projection's Proposed heading, and finds every sentence the record falsifies, with the wording that replaces it
```
(lines 18–19)
- Step 2 is two actions. Placing is a validation against `UL-20261015-es61: Placement tests`, which are being redone as the triage flow (`rework.org` lines 40–41). The step should cite them, not describe them. Searching is a validation ("validates that no standing record decides it"), and 2a is its failure. Fine.
- Step 3 has three actions. "with its line under the projection's Proposed heading" is **falsified (store)**, and it is storage detail in a step in any case. The test "would it survive a change of realization" puts it in an ADR. "finds every sentence the record falsifies" is the system's step. What makes a sentence falsifiable is the map's `BR-falsifiable`, which the step cites.
- Step 4, "Agent shows the record keeper the draft and the falsified sentences with their replacements" (line 20), is what the agent's reply says. Its layout goes to the UI record of the reply at step 4 (`rework.org` line 184).
- Step 6, "marks the record accepted, moves its line out from under the projection's Proposed heading, and writes the replacements" (line 22): the projection part is **falsified (store)**. What remains is one change: the record accepted, and each falsified sentence's record superseded.
- 4b1, "Agent marks the record rejected and removes its line from the projection" (line 34): **falsified (store)** in part. The projection is a read, so there is no line to remove.
- 3a, "Agent proposes candidate words, built from existing words first, and waits" (line 29), restates what `Supersede a record` 2c1, `Rename a term` 2a1 and `Answer a question the agent raises` 4a1 also say. See "Extract", below.

### Reach to the vision
No interests, so no reach. **Finding.** The candidates above reach V1, V3 and V4.

### Rework, recategorize or extract
**Rework.** It is a use case. Bring it in with its falsified wording cut. Extraction candidates (candidate titles; no word is agreed):
- **Agree to a record change** (candidate title, subfunction). Steps 4–6 and extensions 4a, 4b and 6a repeat, nearly word for word, in `Supersede a record` 3–5/3a/3b/5a, `Retire a record` 3–5/3a/3b/5a, `Rename a term` 4–6/4a/4b/6a and `Redefine a term` 6–8/6a/7a/8a: show the draft and its falsified sentences; the record keeper agrees, rewords or declines; the agent writes; a sentence not shown sends it back. Five goals use it, which is Cockburn's ground for a subfunction ("because many other goals use them", `cockburn-gives-shared-behaviour…`, "Behaviour many goals use is a subfunction use case"). It is also where the service's propose, accept and reject calls sit (`rework.org` line 104). The write rule's refusal would then be one extension, written once.
- **Choose a word for a new concept** (candidate title, subfunction). Create 3a, Supersede 2c, Rename 2a and Answer 4a are the same fragment. The map lands `F-20261015-d7hq` here. Four callers.

### What it refers to
- Links: `UW-20261014-wewg: Supersede a record` (2a1, line 25).
- UL terms used (each an edge once in the graph, `rework.org` line 141): `UL-20261015-5dhq: Record keeper`, `UL-20261015-3h0t: Agent`, `UL-20261015-0twc: Record`, `UL-20261015-3avc: Category`, `UL-20261015-b7wy: Standing record`, `UL-20261015-es61: Placement tests`, `UL-20261015-qzvs: Proposed`, `UL-20261015-x3nr: Accepted`, `UL-20261015-fdb5: Rejected`, `UL-20261015-xjgm: Projection`, `UL-20261015-wsw6: Falsified sentence`, `UL-20261015-jvrn: Term`.
- Carried feature sections (map): `F-20261014-0ymh: A record is placed in one category`, `F-20261026-tacr: A record is written with its identifier and its line in its projection`, `F-20261015-d7hq: A new term is proposed as candidates before it is written`, and most of `F-20261014-pbwk: A record change is agreed before it stands` and `F-20261014-cjkm: Falsified sentences are found with their replacements`.
- ADRs its falsified wording rests on: `ADR-20261015-0v6s: Records are written in org`, `ADR-20261026-y9zt: A record refers to another record by an org link to its file`, `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`.

---

## 2. `UW-20261014-wewg: Supersede a record`

File: `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org`

### Level
**User goal.** One sitting, and the record keeper goes away with a changed decision standing. The title names that goal. Under `rework.org` line 52 ("Any change to a use case or a rule supersedes it") and the change 2 draft (`ADR-20261128-zvqv: Every change to a record supersedes it`, not yet agreed), every change after a record's first goes through it. That makes it the use case most others hand off to.

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; User goal | Fine. |
| Stakeholders & Interests | none | **Finding.** Candidates: Record keeper, that what was decided before stays readable beside what replaced it (V1, V4); that nothing citing the old record goes on reading it as standing (V1); that the change stands only once they agree (V3). |
| Trigger | "The record keeper decides that what a standing record decides has changed." (line 9) | Fine. Under the change 2 draft, a change of wording or title alone also triggers it, so the trigger widens: "…that a standing record is to change". |
| Minimal guarantee | line 11 | Cite `BR-agreed`. |
| Success guarantee | "The successor is written and listed in its projection; the old record's status refers to its successor and is the only change to it; every citation of the old record outside a plan points at the successor." (lines 13–15) | "listed in its projection" is **falsified (store)**. "is the only change to it" restates `UL-20261015-sc9n: Superseded` ("Its text stands as written"), so cite it. "every citation… outside a plan" restates `ADR-20261015-engp: A plan keeps the citations it was written with`, so cite it. Whether "every citation" still reaches code is **OPEN (Q3)**. |
| Main success scenario | 5 steps | Fine. |
| Extensions | 1a, 2a, 2b, 2c, 3a, 3b, 5a | 1a falls with clarification (Q1). Missing: the write rule's refusal at 5, for example `service/priv/rules/supersedes_standing.cypher` when the old record is no longer standing because a teammate superseded it first (`rework.org` line 69, "The records are for a team"). Also missing: a successor of another kind, as when a feature dissolves into rules and steps (`rework.org` line 54). That is 2a/2b's shape, but across categories. |
| Variations | none | None needed. |

### Steps
```
*** 5. Agent marks the successor accepted, moves its line out from under the projection's Proposed heading, sets the old record's status, removes the old record's line from the projection, and sweeps the old record's citations
```
(line 21)
- Five actions, two of them **falsified (store)**. Under the service it is one change under one stamp (`rework.org` line 143): successor accepted, old record superseded, each citing record repointed as a successor of its own (line 169). The step becomes "Agent writes the change and sweeps the old record's citations".
- Step 2, "drafts the successor and writes it as proposed, with its line under the projection's Proposed heading" (line 18): the projection part is **falsified (store)**.
- 1a1, "Agent assesses whether the record's intent is kept, and how it changes if not" (line 24), restates `Clarify a record` step 2, and falls with it.
- 2a1, "assigns each citation to the successor whose half it meant" (line 28), is the map's `BR-section-repoint`, so the step cites it.
- 3, "shows the record keeper the successor, the old record's new status, and the falsified sentences with their replacements" (line 19): the reply's layout goes to the UI record of the reply at step 3.

### Reach to the vision
No interests. **Finding.** The candidates reach V1, V3 and V4.

### Rework, recategorize or extract
**Rework.** Keep it as a user goal: drop 1a, add the refusal and cross-kind extensions, cut the projection wording. Steps 3–5 and their extensions go to the candidate **Agree to a record change** subfunction. The sweep in step 5 is shared with `Retire a record` 5, `Rename a term` 6 and `Redefine a term` 8. Under immutability each of them supersedes every record it reaches. That gives a candidate subfunction **Sweep a record change through the records** (candidate title), with the repoint and the falsified-sentence extension (5a, Retire 5a, Rename 6a, Redefine 8a) written once.

### What it refers to
- Links: `UW-20261014-q1yj: Clarify a record` (1a2, line 25).
- UL terms: `Record keeper`, `Agent`, `Standing record`, `UL-20261015-5wrg: Successor`, `Proposed`, `Accepted`, `Rejected`, `Projection`, `Falsified sentence`, `UL-20261015-aycy: Citation`, `UL-20261015-hw61: Sweep`, `Superseded`, `Term`, and `UL-20261015-yr9q: Clarification` (by link).
- Carried feature sections (map): `F-20261027-jtb9: A superseded record refers to its successor`, `F-20261027-v2mt: A sweep repoints or removes citations, and leaves plans as written`, and its share of `pbwk` and `cjkm`.
- ADRs: `ADR-20261015-nz3v: A changed decision is a new record that supersedes the old` (superseded in the change 2 draft), `ADR-20261015-engp: A plan keeps the citations it was written with`.

---

## 3. `UW-20261014-zb7e: Retire a record`

File: `docs/user-workflows/uw-20261014-zb7e-retire-a-record.org`

### Level
**User goal.** One sitting. The title names the goal.

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; User goal | Fine. |
| Stakeholders & Interests | none | **Finding.** Candidates: Record keeper, that nothing goes on resting on a decision that no longer holds (V1); that the retired record stays readable (V4); that the retirement stands only once they agree (V3). |
| Trigger | "…no longer holds, and nothing replaces it." (lines 9–10) | Fine. |
| Minimal guarantee | line 12 | Cite `BR-agreed`. |
| Success guarantee | "The record's status is Retired, with the reason in a sentence, and that is the only change to it; its line is removed from its projection; every citation of it outside a plan is removed." (lines 14–16) | "its line is removed from its projection" is **falsified (store)**. "the only change to it" restates `UL-20261015-t5vd: Retired`. "with the reason in a sentence" sits against `rework.org` line 129 ("No reason line on a record change") and line 158 ("Nothing is recorded just to say why"), while the service carries `retirement_gives_reason.cypher`. **OPEN (Q4).** "every citation… outside a plan": **OPEN (Q3)**. |
| Main success scenario | 5 steps | Fine. |
| Extensions | 1a, 3a, 3b, 5a | Missing: the write rule's refusal at 5. Missing, from the map: a citation whose site cannot stand once the citation is removed (the map's new Retire 5b). |
| Variations | none | None needed. |

### Steps
- Step 1, "Record keeper tells the agent which record no longer holds, and why" (line 18): "and why" depends on Q4.
- Step 5, "Agent sets the record's status, removes its line from the projection and its citations, and writes the replacements" (line 22): the projection part is **falsified (store)**. Removing a citation from a citing record is a change to that record, so it supersedes it (`rework.org` line 52).
- Steps 3–5 and 3a, 3b, 5a: the candidate **Agree to a record change** subfunction.

### Reach to the vision
No interests. **Finding.**

### Rework, recategorize or extract
**Rework.** Small. It shares the sweep with `Supersede a record` (candidate **Sweep a record change through the records**).

### What it refers to
- Links: `Supersede a record` (1a1, line 25).
- UL terms: `Record keeper`, `Agent`, `Standing record`, `Retired`, `UL-20261015-agvt: Withdrawn` (by meaning), `Citation`, `Projection`, `Falsified sentence`, `Sweep` (5a).
- Carried feature sections (map): `F-20261015-wxwj: A retired record gives its reason`, and its share of `v2mt`, `pbwk` and `cjkm`.

---

## 4. `UW-20261014-svb1: Rename a term`

File: `docs/user-workflows/uw-20261014-svb1-rename-a-term.org`

### Level
**User goal.** It fails the coffee-break test only when the term is widespread: `rework.org` line 113 counts 97 occurrences of "term" in `docs/` and 58 in `skills/` and `AGENTS.md`. It is still one goal, finished in one session. The title names it.

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; User goal | Fine. |
| Stakeholders & Interests | none | **Finding.** Candidates: Record keeper, that each concept has one word, and that word reads the same everywhere (V4); that what was written before reads as it was (V1, through `ADR-20261015-engp` and `Superseded`). |
| Trigger | lines 9–10 | Fine. |
| Minimal guarantee | line 12 | Cite `BR-agreed`. |
| Success guarantee | "The new spelling stands wherever the old one stood, except in superseded and retired records and in plans, which stay as written." (lines 14–15) | Under immutability "stands wherever the old one stood" means **every record holding the old spelling is superseded**, the term's own record included, which gets a new title. The workflow never says that the term's own record is superseded: its step 6 replaces occurrences in place. It also reaches past the store, into skills, `AGENTS.md` and code. **OPEN (Q3).** The exceptions restate `Superseded`, `Retired` and `ADR-20261015-engp`, so they should be cited. |
| Main success scenario | 6 steps | Fine. |
| Extensions | 2a, 3a, 4a, 4b, 6a | Missing: the write rule's refusal at 6. |
| Variations | none | None. |

### Steps
```
*** 2. Agent checks the new spelling against the terms the ubiquitous language already defines
*** 3. Agent finds every occurrence of the term, its stem and its synonyms, and counts them
```
(lines 18–19)
- Step 2 "checks". Cockburn writes "validates" (`cockburn-use-cases.org:324`), so: "Agent validates that the ubiquitous language defines no term spelled so". The rule is the map's `BR-no-taken-word`.
- Step 3's "its stem and its synonyms" restates the map's `BR-search` ("A term is searched for by its stem and every synonym, never by a phrase"). Cite it.
- Step 6, "Agent replaces every occurrence in one pass, and counts again" (line 22): "in one pass" restates `UL-20261015-hw61: Sweep` ("One pass through a project…"). Under immutability "replaces" is "supersedes each record holding it". The step is missing the term's own record's successor.
- `rework.org` line 113 calls the rename of `UL-20261015-jvrn: Term` "a clarification of its title, through `Rename a term`". That conflicts with line 104 ("No `clarify`"). `todo.md` already lists the conflict as open, so it isn't framed again here.

### Reach to the vision
No interests. **Finding.** The candidates reach V4 and V1.

### Rework, recategorize or extract
**Rework.** It is a use case. Under immutability it supersedes the term's record, titled anew, and sweeps the term. It and `Redefine a term` share steps 3–6 (find, count, verdict, show, agree, replace, count again) and the extension "the count finds one not shown". That gives a candidate subfunction **Sweep a term through the records** (candidate title), or the same fragment folded into the candidate **Sweep a record change through the records**. Merging Rename and Redefine into one use case is not advised: they serve two goals, a new spelling and a new meaning, with two triggers. That is a judgement for you, not a rule.

### What it refers to
- Links: none.
- UL terms: `Term`, `Record keeper`, `Agent`, `Superseded`, `Retired`, `Sweep` (by meaning).
- ADRs: `ADR-20261015-dytn: Each term is a record of its own`, `ADR-20261015-engp`.
- Carried feature sections (map): `F-20261015-gj2j: Every occurrence of a term is counted and given a verdict`, `cjkm` §3 (`BR-search`), `d7hq` (2a), and its share of `pbwk`.

---

## 5. `UW-20261014-c2yr: Redefine a term`

File: `docs/user-workflows/uw-20261014-c2yr-redefine-a-term.org`

### Level
**User goal.** One sitting. The title names the goal.

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; User goal | Fine. |
| Stakeholders & Interests | none | **Finding.** Candidates: Record keeper, that every sentence using the term stays true under its new meaning (V1); that the other terms the change moves are named and not left to drift (V1, V4). |
| Trigger | "…a term's meaning changes and its spelling stays." (lines 9–10) | Fine. |
| Minimal guarantee | line 12 | Cite `BR-agreed`. |
| Success guarantee | "The term's record states its new meaning; every falsified sentence outside superseded and retired records and plans is replaced, and every other occurrence stands." (lines 14–16) | "replaced": each replaced sentence's record is superseded. The exceptions restate `Superseded`, `Retired` and `ADR-20261015-engp`. Reach beyond the store: **OPEN (Q3)**. |
| Main success scenario | 8 steps | In range. |
| Extensions | 1a, 6a, 7a, 8a | 1a hands off to `Clarify a record`, which falls (Q1). Under the change 2 draft, "only the definition's wording falls short" is a supersede of the UL record with no sweep of meaning, so 1a hands off to `Supersede a record`. Missing: the write rule's refusal at 8. |
| Variations | none | None. |

### Steps
- Step 4, "Agent finds every occurrence of each term, its stem and its synonyms, and counts them" (line 21): `rework.org` line 109 keeps this step as "the check" ("A redefinition does not list a UL term's uses first unless the record keeper asks"). The "stem and synonyms" part restates `BR-search`, so cite it.
- Step 5, "Agent writes the rule that tells a false sentence from a true one, and gives each occurrence a verdict" (line 22): it is the system's step. The "rule" here is the change's own test, not a business rule, so the successor should word it without "rule" to avoid a clash with the BR category. **Candidate wording**, to be agreed: "the test that tells…".
- Step 3, "Agent names every other term whose meaning the change moves" (line 20): the map's Q7 asks whether every record change does this. Not reopened here.
- Steps 6–8 and 6a, 7a, 8a: the candidate **Agree to a record change**.

### Reach to the vision
No interests. **Finding.**

### Rework, recategorize or extract
**Rework.** Repoint 1a. It shares the term sweep with `Rename a term` (see there).

### What it refers to
- Links: `UW-20261014-q1yj: Clarify a record` (1a1, line 28).
- UL terms: `Term`, `Record keeper`, `Agent`, `Successor` (step 2), `Superseded`, `Retired`, `Falsified sentence`.
- Carried feature sections (map): `gj2j`, `cjkm` §3, and its share of `pbwk`.

---

## 6. `UW-20261014-q1yj: Clarify a record` (flagged)

File: `docs/user-workflows/uw-20261014-q1yj-clarify-a-record.org`

### What the records give
- `rework.org` line 104: "No `clarify` (2026-11-27): every record is immutable, so every change supersedes."
- `rework.org` line 52: "Any change to a use case or a rule supersedes it." Line 64: "records are immutable (any change supersedes)".
- The change 2 draft's `ADR-20261128-zvqv: Every change to a record supersedes it` (not agreed) reads "A change that only brings wording closer to its intent is a supersede, and there is no clarification", and it sends `Clarify a record` to retirement.
- `todo.md` "Held back": the change that abolishes clarification "retires three records", taken after changes 1–3.
- Standing records it falsifies: `UL-20261015-yr9q: Clarification` ("An in-place edit to a record's wording that keeps its intent"); `UL-20261015-4pyj: Record change` ("Creating, superseding, retiring or clarifying a record"); `ADR-20261015-nz3v: A changed decision is a new record that supersedes the old` ("We will edit a record in place only as a clarification"); `F-20261015-jgec: A clarification comes with an assessment of the record's intent`; the example under `F-20261114-18sq §1: The agent brings the record keeper at most one situation at a time, as an example played out in steps`.
  - §1: cites the user workflow the situation is in; its example is "The one where the agent is unsure of a clarification's intent".

### Level
As written, **user goal**, and the title names one: bring a record's wording closer to its intent. The goal survives the abolition. The use case doesn't, because its whole path is an in-place edit:
```
*** 5. Agent writes the new wording into the record
```
(line 22), and the success guarantee "are changed in place; its identifier and intent are unchanged" (lines 14–16).

### Form
It has every field but Stakeholders & Interests (a **finding**) and variations. Step 3 carries a rule in prose: "with the rule: if the intent doesn't change, then it might be the same record" (line 20). That restates `ADR-20261015-nz3v`, and the hedge "might" decides nothing.

### Reach to the vision
No interests. The goal it serves, wording that reads as its intent, reaches V4. That interest has to land somewhere when the use case goes.

### Recommendation
**Retire, or supersede into `Supersede a record`.** Which of the two is **OPEN (Q1)**. Its callers move to `Supersede a record` either way: `Supersede a record §1a`, `Redefine a term §1a` and `Answer a question the agent raises §7a`.

### What it refers to
- Links: `Supersede a record` (4a1, line 27).
- UL terms: `Clarification` (by meaning), `Record keeper`, `Agent`, `Record`, `UL-20261028-chtt: Title`, `Citation`.
- Carried feature sections (map): `F-20261015-jgec` (map Q5), `v2mt` §4.
- ADRs: `ADR-20261015-nz3v`.

---

## 7. `UW-20261015-nkb5: Realize a change to the system`

File: `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org`

### Level
**Summary (kite), labelled User goal.** **Finding.** Step 3 names user-goal use cases:
```
*** 3. Agent and record keeper settle the change, and each decision that belongs in a record is made a record change ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]; [[./uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]])
```
(line 19). Steps 4–6 (plan, realize, show) are each a sitting or several, for any change of size. Cockburn: kite "is for most summary use cases, whose steps are blue goals" (`cockburn-use-cases.org:154-155`). It fails "one person, one sitting". The title names a goal the record keeper has at that level.

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; User goal (line 6) | Level should be Summary. |
| Stakeholders & Interests | none | **Finding.** Candidates: Record keeper, that the realization does what the records say, checked against them (V2); that every decision the change needed is in a record before the realization rests on it (V1, V3). |
| Trigger | "The record keeper wants the system to do something it does not yet do." (line 9) | Fine. |
| Minimal guarantee | "…nothing in the realization rests on a proposed or rejected record." (lines 11–12) | It restates the map's `BR-standing` ("A decision rests on standing records alone."). Cite it. |
| Success guarantee | lines 14–15 | Fine. Whether it should name the point of the records the realization matches (`rework.org` lines 79, 90) is open in `todo.md` ("OPEN: a step of the Realize use case, or an ADR"). |
| Main success scenario | 7 steps | In range. |
| Extensions | 1a, 2a, 5a, 5b, 7a | 2a: map Q6. 5b names only `Create a record`; a decision may need a supersede too. |
| Variations | none | **Candidate:** step 5 by realization modality (code; skill text checked by evals) is "what is the same, how it is done differs". |

### Steps
- Step 2, "and the project's realization modalities from its AGENTS.md" (line 18): where the modality is held is map Q6. The step should name the need ("the realization modality") and not the file.
- Step 4, "Agent writes a plan, each step citing the records it realizes" (line 20): `rework.org` "Improvements" (line 200, "Plan just in time") may reshape it, but that line is "not matters of records", so nothing here moves on it.
- Step 5, "realizes the plan in the project's realization modalities, checking each step against the records it cites" (line 21): "in the project's realization modalities" restates the map's `BR-modality`. The step is a whole sub-flow (TDD, review, verification), each part with failures of its own (5a is debugging).
- `rework.org` line 201 has "realization" renamed to "reification", agreed and not yet swept. The title and every step change with that sweep.
- 1a, "Record keeper refers to a user workflow…" (line 25): an alternative start, kept. "user workflow" becomes "use case" (`rework.org` line 27).

### Reach to the vision
No interests. **Finding.** The candidate interests are the only ones in the nine that reach V2.

### Rework, recategorize or extract
**Rework as a summary use case,** and probably **split** its steps into user-goal use cases it names (candidate titles): *Settle a change with the agent* (step 3; the brainstorming skill), *Plan a change from the records* (4), *Realize a plan* (5, with 5a and 5b), *Finish a change* (6–7). Each matches a `recs-*` skill the project already has. Step 3 should name `Retire a record`, `Rename a term` and `Redefine a term` too, or the candidate *Settle a change* should.

### What it refers to
- Links: `Create a record` (3, 5b1), `Supersede a record` (3).
- UL terms: `UL-20261015-4pyj: Record change`, `UL-20261015-rj8e: Realization`, `UL-20261015-jekq: Realization modality`, `UL-20261015-1phg: Record realization` (by meaning), `Proposed`, `Rejected`, `Record keeper`, `Agent`.
- Carried feature sections (map): `F-20261015-38qf: The record keeper chooses a project's realization modalities` (§1, §2 at 2a; §3 as `BR-modality`), `pbwk` §2 (`BR-standing`).
- ADRs that bear: `ADR-20261015-engp`, `ADR-20261019-m123: The code realization skills are a prototype adapted from superpowers`.

---

## 8. `UW-20261015-nqdn: Start a project's records from its realization`

File: `docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org`

### Level
**Summary, labelled User goal.** **Finding.** Step 5 calls `Create a record` batch by batch:
```
*** 5. Category by category, the agent shows titles, then bodies in batches, and each agreed batch is created ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]])
```
(line 22). For any real project it runs over several sittings. The title names the record keeper's goal at that level.

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; User goal | Level should be Summary. |
| Stakeholders & Interests | none | **Finding.** Candidates: Record keeper, that the project's truth is in records from the use case at the heart of its core domain outward, each spoke beside the step that names it (V1, V4; `rework.org` line 119); that the realization is untouched while the records are drafted (V2, minimal guarantee). |
| Trigger | "A project has a realization and keeps no records, or only scattered docs." (line 9) | **Finding.** That is a state, and nothing starts on it: step 1 ("Record keeper asks the agent to start the project's records", line 18) starts it. Cockburn's trigger is "what starts the use case" (`cockburn-use-cases.org:290-292`). The request is the trigger. The state is context of use. |
| Minimal guarantee | lines 11–12 | Cite `BR-agreed`. "the realization is unchanged" is its own. |
| Success guarantee | "The project's vision, its core user workflow, the workflows in active development and the records they touch stand, and its AGENTS.md names its projections and its realization modalities." (lines 14–16) | "AGENTS.md names its projections": a projection is a read of the service (`rework.org` line 67), and an adopting project's `AGENTS.md` holds "only where its service is" (line 101) beside a marked shipped section (line 187). Naming projections there is falsified. Whether the modality is named there is map Q6. |
| Main success scenario | 8 steps | In range. |
| Extensions | 2a, 7a | Missing: what the record keeper declines at step 7 (only rewording is covered); the analyzers finding nothing to draft from. |
| Variations | none | None needed. |

### Steps
- Step 5 is **falsified by `rework.org` "Kickstart"** (line 119): "Kickstart drafts use case by use case: it starts from the use case at the heart of the product's core domain…, drafts its steps and extensions, then the spokes its steps name, each shown beside the step that names it; then the next use case… Architectural decisions come last." "Category by category… titles, then bodies in batches" is the old order. It is also presentation (UI), so it doesn't belong in the step.
- Step 4, "Agent and record keeper name the domain, its bounded contexts, the core user workflow and the workflows in active development" (line 21): it holds. "core user workflow" becomes the use case at the heart of the core domain.
- Step 2, "reads what the project holds: its AGENTS.md, docs, history and realization" (line 19): the entry-point and history analyzers (`rework.org` line 120) are mechanisms. By line 49 they are not actors, and they stay out of the steps.
- Step 3 cites `F-20261015-38qf` whole (line 20), and that feature dissolves.
- Step 6, "Agent drafts the project's AGENTS.md… and shows every line it adds, changes or removes" (line 23): "shows every line" is the reply's layout, so it goes to UI. What the agent drafts changes: the shipped marked section plus the project's facts (`rework.org` lines 185–187).

### Reach to the vision
No interests. **Finding.** The candidates reach V1, V2 and V4. Vision line 9 ("each project's own facts live in its AGENTS.md") is the vision's own account of step 6.

### Rework, recategorize or extract
**Rework as a summary use case**, its main success scenario redrawn from `rework.org` "Kickstart": core use case first, then spokes beside steps, then the next use case, ADRs last. Its loop over use cases calls `Create a record`, and for each spoke the same.

### What it refers to
- Links: `F-20261015-38qf: The record keeper chooses a project's realization modalities` (3), `Create a record` (5).
- UL terms: `Realization`, `Realization modality`, `Projection`, `Category`, `Record change`, `Record keeper`, `Agent`.
- ADRs that bear: `ADR-20261015-v56a: The recs files live apart from any project that uses them`.
- The vision, which step 4 names.

---

## 9. `UW-20261028-838j: Answer a question the agent raises`

File: `docs/user-workflows/uw-20261028-838j-answer-a-question-the-agent-raises.org`

### Level
**Subfunction**, as labelled, and rightly. The record keeper can't "go away happy" from answering. The answer serves whatever work stopped. Like Find a Whatever, it has steps and failures of its own (7b), so it is a subfunction worth writing, not a clam. The title names the primary actor's part at that level.

### Form
| Field | Has | Finding |
|---|---|---|
| Primary actor, scope, level | Record keeper; The recs files; Subfunction | The primary actor fits `rework.org` line 47: a state ("comes to a situation that needs the record keeper's decision") starts it, and the record keeper is the person whose earlier choice it serves. |
| Stakeholders & Interests | three (lines 9–17) | See "Reach to the vision". |
| Trigger | "The agent's work — a plan, a feature, a brainstorm, a clarification — comes to a situation that needs the record keeper's decision, and the agent stops; or the record keeper asks about one." (lines 19–21) | Two triggers: a state, and a request. "a feature" and "a clarification" are falsified by changes 3 and 2. The state trigger should cite what makes a situation one "that needs the record keeper's decision" ("one no record settles", AGENTS.md "Framing a question"). That follows `rework.org` line 21: a state trigger cites the rule that defines it. |
| Minimal guarantee | lines 23–24 | Fine. It restates `F-20261114-18sq §8`; the use case keeps it as its guarantee, and the feature section dissolves into it. |
| Success guarantee | lines 26–27 | Fine. |
| Main success scenario | 7 steps | In range. |
| Extensions | 1a, 1b, 4a, 4b, 7a, 7b, 7c | 7a hands off to `Clarify a record`, which falls (Q1). 4a1 is the shared **Choose a word for a new concept** fragment. |
| Variations | none | None needed. |

### Steps
```
*** 3. Agent cites each workflow and its step or extension, then each record that bears, with what each cited section says ([[../features/f-20261028-1mkt-the-agent-cites-a-record.org][F-20261028-1mkt: The agent cites a record]])
*** 4. Agent states the situation in the words the records have for it (…)
*** 5. Agent gives at least one example of the situation, concrete enough to show what the decision is about (…)
*** 6. Agent asks the question, and waits (…)
```
(lines 31–34)
- Steps 3–6 are **one reply**. By `rework.org` line 172 an agent's reply at a step is a screen, and by line 184 "the agent's reply at those steps has a UI record. It cites the steps the reply carries and holds only what they do not say: how the reply is laid out, how each citation is written. The question card… is an SG record." So:
  - "with what each cited section says", and the order "each workflow…, then each record", are layout, and go to the UI record of this reply;
  - how a citation is written (`F-20261028-1mkt`) goes to the citation SG records the map proposes;
  - "an example of the situation" is now a Wynne card (`rework.org` lines 58–61), and its form goes to the SG question card. `F-20261114-18sq §5`'s "played out in numbered steps" is falsified by line 58 ("replacing numbered steps").
  - §5: gives at least one example of the situation, played out in numbered steps

  What stays in the steps is what the agent says: the use case, the bearing records, the situation, an example, the question. Each step is still one action toward the goal, so they can stay four steps. Merging them into one would leave a single step with no extension keys, and 4a, 4b hang off step 4.
- Steps 1–2 ("Agent finds the user workflow…", "Agent finds every other record that bears…") are the system's validations. They're fine. Every step from 1 to 6 links `F-20261114-18sq` whole, so the successor cites the rule or section each step rests on, not the whole feature.
- 1b, "The agent came to the situation while answering a question of the record keeper's that is about no situation, and the work does not stop on it" (line 39): this is the second trigger's path, so it is closer to a variation of the start than to a condition detected at step 1. It's a judgement for you, and not framed.

### Reach to the vision
```
- Record keeper: answers from their own records, with the question's context
  given and bounded, and a concrete case of it in front of them, so they need
  not work out which records, which parts of them, or which situation the
  agent means. They read a record by its title: referred to only by its
  identifier, one record is impossible for them to tell from another.
- Agent: gets an answer it can act on, resting on the records it cited.
- An interface that shows the record keeper's conversation with the agent:
  recognizes each citation, the record and every section it carries, so it
  can take the record keeper to that record and section.
```
(lines 9–17)
- **Record keeper.** This reaches the vision: V3 (the record keeper is "the truth for the records", so the decision is theirs) and V4 (readable units, read by title). It is the only traced interest in the nine.
- **Agent.** It does **not reach the vision**: "The agent is what the skills instruct" (`docs/vision.org:16`), and the vision serves only the record keeper. Its substance, that the answer rests on cited records, is already the success guarantee (lines 26–27). Whether the agent can hold an interest at all turns on whether it is the system or an actor: **OPEN (Q2)**.
- **An interface that shows the conversation.** It does **not reach the vision**, which names no such party. It is a program reading the reply. By the triage (Q3, `triage.md` line 153) the way a citation is encoded for a program to recognize is an I/O format, and its human layout is UI. Its real interest is the record keeper's, being taken to the record and section (V4). **Candidate:** fold it into the record keeper's interest, and give the citation's machine-readable form an IO record that the citation SG record cites.

### Rework, recategorize or extract
**Rework, keep as a subfunction.** It is the clearest case of shared behaviour in the nine, yet **no workflow names it in a step or extension**. Cockburn's link is the caller naming it (`cockburn-gives-shared-behaviour…`, "Any step or extension can name another use case"). Callers that should name it: `Create a record §2b` (the placement tests don't settle the category) and §3a; `Supersede a record §2c`; `Rename a term §2a` and §3a (which words name the same concept); `Realize a change to the system` 3 and §5b; `Start a project's records from its realization` 4. Its spokes: the UI record of its reply, the SG question card, the citation SG records, and the IO candidate above.

### What it refers to
- Links: `F-20261114-18sq: The agent brings the record keeper at most one situation at a time, as an example played out in steps` (1, 2, 4, 5, 6, 1a1, 1b1, 4b1, 7b1); `F-20261028-1mkt: The agent cites a record` (3); `Create a record`, `Supersede a record`, `Clarify a record` (7a1).
- UL terms: `Record keeper`, `Agent`, `Record`, `UL-20261027-1z2h: Section`, `Citation`, `Title`, `UL-20261026-3m08: Identifier`, `Record change`, `Clarification` (trigger).
- Carried feature sections (map): `18sq`, `1mkt`, `F-20261114-st19: The agent writes an example`.

---

## The use case graph

Calls and hand-offs as the workflows stand (→ names the callee, with the key):

| From | To | Key | Kind |
|---|---|---|---|
| `Create a record` | `Supersede a record` | 2a1 | hand-off, the use case ends |
| `Supersede a record` | `Clarify a record` | 1a2 | hand-off |
| `Clarify a record` | `Supersede a record` | 4a1 | hand-off |
| `Retire a record` | `Supersede a record` | 1a1 | hand-off |
| `Redefine a term` | `Clarify a record` | 1a1 | hand-off |
| `Realize a change to the system` | `Create a record`, `Supersede a record` | 3 | call (sub use case in a step) |
| `Realize a change to the system` | `Create a record` | 5b1 | call |
| `Start a project's records from its realization` | `Create a record` | 5 | call |
| `Answer a question the agent raises` | `Create a record`, `Supersede a record`, `Clarify a record` | 7a1 | call |
| `Rename a term` | none | | |

- **Summary use cases:** `Realize a change to the system` and `Start a project's records from its realization`, both mislabelled User goal. Each calls user goals in its steps.
- **User goals:** `Create a record`, `Supersede a record`, `Retire a record`, `Rename a term`, `Redefine a term`, and `Clarify a record` (going).
- **Subfunction:** `Answer a question the agent raises`. Nothing calls it, which is a finding.
- **Gaps in the graph.** The summaries call only `Create a record` and `Supersede a record`. A change may also need `Retire a record`, `Rename a term` or `Redefine a term`, and neither summary names them. Two hand-offs go into `Clarify a record`, and both repoint to `Supersede a record` when it goes.
- **No outermost use case.** Cockburn writes one summary use case at the widest scope short of bringing the primary actor inside, typically 2–5 of them (`cockburn-use-cases.org:127-130`). The two summaries would sit under one such use case (candidate title: *Keep a project's records true for its system*), whose steps would be the two summaries plus the record changes made on their own.
- **Candidate subfunctions** (candidate titles), from shared fragments: *Agree to a record change* (5 callers), *Choose a word for a new concept* (4 callers), *Sweep a record change through the records* (4 callers; *Sweep a term through the records* as a narrower cut for the 2 term use cases).

## The core use case: a suggestion for you to confirm

**`Create a record`.**
- The vision's domain is "a project's records… The records are the truth for the system" (`docs/vision.org:19-21`), and its first purpose is "to keep the truth of a system in records" (line 4–5). Putting a truth into the records is that purpose at sea level. The other record changes alter what one of these records holds, and the two summaries call it.
- `rework.org` "Kickstart" (line 119) has each later use case link "the spokes already agreed". `Create a record`'s spokes are the ones the others reuse: `BR-agreed`, `BR-falsifiable`, the placement tests, the candidate *Agree to a record change*, and the reply's UI record with the citation SG records. Starting here means each later import adds little that is new.
- It reaches V1 and V3 directly, and it is the smallest whole path through record management.

**Strongest alternative: `Supersede a record`.** Under `rework.org` line 52 and the change 2 draft, every change to a standing record is a supersede, and every hand-off in the graph above lands there: `Create a record` 2a, `Retire a record` 1a, `Clarify a record` 4a, `Answer a question the agent raises` 7a, and `Realize a change to the system` 3. A rename and a redefinition become supersedes with a sweep. If you take the core of the product to be keeping records true as they change, rather than getting them written, this is the heart. It also carries the sweep and the graph's history (`rework.org` lines 64, 143), which is where the store earns its keep. (The map names `Realize a change to the system` as its alternative. That fits if the core is reification rather than the records. The vision gives reification its first sentence, but two of its four lines, V3 and V4, are about the records alone.)

## Import order

One at a time. For each one: what it calls, and the records it makes us break down. The order agrees with the map's, except that `Clarify a record` is placed explicitly.

1. **`Create a record`** (core). Break down: `F-20261014-0ymh`, `F-20261026-tacr`, `F-20261015-d7hq`, and (map Q1 (a)) `F-20261014-pbwk`, `F-20261014-cjkm`; `UL-20261015-es61: Placement tests` (redone); `UL-20261015-xjgm: Projection` (store wording); `UL-20261015-qzvs: Proposed`, `UL-20261015-x3nr: Accepted`, `UL-20261015-fdb5: Rejected`, `UL-20261015-wsw6: Falsified sentence`, `UL-20261015-3avc: Category`, `UL-20261015-0twc: Record`; `ADR-20261026-77gd`, `ADR-20261026-y9zt`, `ADR-20261015-0v6s` (through change 1). With it, if you agree: *Agree to a record change* and *Choose a word for a new concept*, the UI record of the reply at step 4, and the citation SG records.
2. **`Answer a question the agent raises`.** `Create a record` 2b and 3a should name it, and every reply's UI record cites its citation SG records. Break down: `F-20261114-18sq`, `F-20261028-1mkt`, `F-20261114-st19`; the SG question card; the IO candidate for a citation; `UL-20261027-1z2h: Section`, `UL-20261028-chtt: Title`, `UL-20261026-3m08: Identifier`, `UL-20261028-wm45: Record name`, `UL-20261028-tk52: Reference`, `UL-20261015-aycy: Citation`. Its 7a waits on Q1.
3. **`Supersede a record`.** Break down: `F-20261027-jtb9`, `F-20261027-v2mt`; `ADR-20261015-nz3v` (through change 2), `ADR-20261015-engp`; `UL-20261015-sc9n: Superseded`, `UL-20261015-5wrg: Successor`, `UL-20261015-hw61: Sweep`; the candidate *Sweep a record change through the records*. Waits on Q1 (1a), Q2 (the refusal extension) and Q3 (the sweep's reach).
4. **`Retire a record`.** Break down: `F-20261015-wxwj`; `UL-20261015-t5vd: Retired`, `UL-20261015-agvt: Withdrawn`. Waits on Q4.
5. **`Clarify a record`, retired or superseded** (Q1), with the change that abolishes clarification (`todo.md` "Held back"), using the new `Retire a record` or `Supersede a record`. Break down: `F-20261015-jgec` (map Q5), `UL-20261015-yr9q: Clarification`, `UL-20261015-4pyj: Record change` (its definition lists clarifying).
6. **`Rename a term`.** Break down: `F-20261015-gj2j`, `cjkm` §3; `UL-20261015-jvrn: Term` (and its own pending rename); `ADR-20261015-dytn`. With it, if you agree: the candidate *Sweep a term through the records*.
7. **`Redefine a term`.** Repoint 1a. Break down: whatever of `gj2j` the rename left.
8. **`Realize a change to the system`**, as a summary, with its split if you agree. Break down: `F-20261015-38qf` (map Q6); `UL-20261015-rj8e: Realization`, `UL-20261015-jekq: Realization modality`, `UL-20261015-1phg: Record realization` (with the reification sweep); `ADR-20261019-m123`.
9. **`Start a project's records from its realization`**, as a summary redrawn from "Kickstart". Break down: what is left of `38qf`; `ADR-20261015-v56a`; the vision lines its step 4 names.

---

## Questions

### Q1. Is `Clarify a record` retired, or superseded by `Supersede a record`'s successor?

We are in `UW-20261014-wewg §1a: Supersede a record`, `UW-20261014-c2yr §1a: Redefine a term` and `UW-20261028-838j §7a: Answer a question the agent raises`.
- Supersede §1a: the record keeper asks for an in-place edit instead, and clarification takes it
- Redefine §1a: the meaning stays and only the definition's wording falls short, so clarification takes it
- Answer §7a: the answer needs a record change, which may be a clarification

`UW-20261014-q1yj: Clarify a record` (whole): an in-place edit that keeps a record's intent.

`UL-20261015-yr9q: Clarification`: an in-place edit to a record's wording that keeps its intent.

`ADR-20261015-nz3v: A changed decision is a new record that supersedes the old`: "We will edit a record in place only as a clarification".

`rework.org` line 104: "No `clarify`… every change supersedes". Line 54 supersedes a dissolved *feature* rather than retiring it, and says nothing of a use case.

The situation: clarification is abolished, but its goal, wording that reads as its intent, survives as a supersede (the change 2 draft). No record says whether the use case goes with nothing replacing it, or is superseded by `Supersede a record`'s successor, which would carry that goal.

```
The one where Ola tightens a definition's wording
Rule: Every change to a record supersedes it.
Given `Record keeper` reads "The person or team who directs a project's record changes."
  And on 2 December Ola, the record keeper, finds that "directs" falls short of its intent
  And the options are:
      (a) Clarify a record is Retired, its reason that every change supersedes
      (b) Clarify a record is Superseded by the use case successor of Supersede a record, which carries the wording-only change as an extension of its own
When Ola asks the agent to tighten the wording
Then (a) the agent starts Supersede a record at step 1, Supersede §1a, Redefine §1a and Answer §7a lose their citation of Clarify, and no key names the wording-only change
   | (b) the agent starts Supersede a record at the extension for a wording-only change, and Supersede §1a, Redefine §1a and Answer §7a are repointed to that extension
```

Question: at the Then, (a) or (b)? This is the same choice as the map's Q5 for `F-20261015-jgec: A clarification comes with an assessment of the record's intent`, so the two can be answered together.

### Q2. Is the agent the system under discussion, or an actor the recs files instruct?

We are in `UW-20261014-wewg §5: Supersede a record`, and at the writing step of every record change.
- §5: the agent marks the successor accepted, sets the old record's status and sweeps the citations

`UW-20261028-838j: Answer a question the agent raises`, Stakeholders & Interests: "Agent: gets an answer it can act on, resting on the records it cited."

`UL-20261015-3h0t: Agent`: the model that the recs files instruct, which drafts and writes record changes at the record keeper's direction.

`rework.org` line 49: "An LLM is an actor only where it really requests or serves a goal". Line 72: the service runs each write rule "and refuses a change that breaks one, whatever client sent it". Line 19: "A refusal is an extension at the step that detects it, where the user is told". Lines 101 and 152: recs-db ships "as part of the recs files", and the service ships beside it.

The situation: every workflow's scope is "The recs files" and every system step names the agent. The recs files now include a service that refuses changes. No record says whether the agent *is* the system in the steps, with the service inside it and unnamed (black-box), or whether the agent is an actor serving the record keeper's goal, with the recs files, skills and service, as the system. On that turns whether the service is named in the steps, and whether the agent can hold a stakeholder interest.

```
The one where Mara supersedes the record first
Rule: A refusal is an extension at the step that detects it, where the user is told.
Given Ola has agreed on 2 December at 09:00 to a successor of `Retire a record`
  And Mara, a teammate, superseded `Retire a record` through the service at 08:58
  And the options are:
      (a) the agent is the system under discussion; the service is inside it and never named in a step
      (b) the recs files are the system under discussion; the agent is an actor that serves Ola's goal and sends the change to them
When the agent writes the change at 09:01
Then (a) "5a. The record is no longer standing: 5a1. Agent tells Ola that Mara's change superseded it at 08:58; back to 2", and the agent holds no stakeholder interest
   | (b) "6. The recs files validate the change against the write rules. 6a. The record is no longer standing: 6a1. The recs files refuse the change, naming the write rule; 6a2. Agent tells Ola; back to 2", and the agent may hold an interest as in Answer a question the agent raises
```

Question: at the Then, (a) or (b)?

### Q3. Does a sweep reach the realization's citations, now that the records live apart from it?

We are in `UW-20261014-wewg §5: Supersede a record` and its success guarantee, and in the success guarantees of `Retire a record`, `Rename a term` and `Redefine a term`.
- §5: the agent sweeps the old record's citations
- success guarantee: "every citation of the old record outside a plan points at the successor" (`uw-20261014-wewg-supersede-a-record.org:14-15`)

`UL-20261015-hw61: Sweep`: one pass through a project that carries an agreed change to a term, or to a record's citations, into every sentence it reaches.

`ADR-20261015-engp: A plan keeps the citations it was written with`: every sweep skips plans.

`rework.org` line 64: "Git holds no records". Line 66: "The records database is a thing of its own, apart from the project's repository and any checkout". Line 65: "Two branches' record changes meet only where both write into one shared database". Line 138: finding effects "is concerned only with the world the records create and maintain". Line 200 ("Improvements", not a matter of records) has each planning card do "the citation pass that fixes the comments".

The situation: the success guarantees reach every citation outside a plan, and the comment rule puts citations in code, skill text and tests. The records now live in one shared store, apart from every checkout. No record says whether a record change's sweep still edits the realization's citations, or whether the realization repoints them when its work next reaches the record.

```
The one where a business rule cited in code is superseded
Rule: A citation of a superseded record's section moves to the successor's sections that carry what the citing site rests on.
Given `src/loans.py` on main cites "BR-20261201-k3qa §2: A reserved book is never renewed"
  And Mara's branch `renewals` cites the same section in `src/renew.py`
  And on 2 December at 10:00 Ola agrees to its successor "BR-20261202-p8vd: A reserved book is renewed only by its reserver"
  And the options are:
      (a) the sweep repoints the realization's citations in the checkout the agent runs in, as part of the record change
      (b) the sweep repoints citations in the records only; each realization repoints its own when its work next reaches the record
When the change is written at 10:00
Then (a) `src/loans.py` on main cites BR-20261202-p8vd at 10:00, and `src/renew.py` on Mara's branch still cites BR-20261201-k3qa §2 until Mara's work reaches it
   | (b) both files cite BR-20261201-k3qa §2 at 10:00, and each is repointed when a plan's card next reaches the rule
```

Question: at the Then, (a) or (b)? On it turn the success guarantees of `Supersede a record`, `Retire a record`, `Rename a term` and `Redefine a term`, and whether `Realize a change to the system` gains a step for it.

### Q4. Does a retirement still give its reason?

We are in `UW-20261014-zb7e §1, §5: Retire a record` and its success guarantee.
- §1: the record keeper tells the agent which record no longer holds, and why
- §5: the agent sets the record's status
- success guarantee: "The record's status is Retired, with the reason in a sentence" (`uw-20261014-zb7e-retire-a-record.org:14`)

`F-20261015-wxwj §1: A retired record gives its reason`
- §1: when a retirement is agreed, the agent sets the status to Retired, with the reason in one sentence

`UL-20261015-t5vd: Retired`: the status of a withdrawn record that nothing replaces; its text stands as written.

`rework.org` line 129: "No reason line on a record change". Line 158: "Nothing is recorded just to say why". Line 133: what prompted a change enters "Only content the records need in their own right". The service carries `service/priv/rules/retirement_gives_reason.cypher`.

The situation: a retirement's reason is a sentence saying why a record no longer holds, and nothing replaces it to say so. `rework.org` records no why, but its lines speak of a record change in general, and the service already refuses a retirement without one. No record says whether a retirement is the exception.

```
The one where the evals' questions move home
Rule: Nothing is recorded just to say why.
Given `ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project` stands
  And on 2 December Ola decides the evals keep no held-out questions, and nothing replaces the decision
  And the options are:
      (a) a retirement's status change carries its reason in one sentence, as the form of a retirement
      (b) a retirement's status change carries no reason; the retirement is the change itself
When the agent writes the retirement at 11:00
Then (a) the status change reads "Retired, 2026-12-02T11:00Z: the evals keep no held-out questions", and the write rule stays
   | (b) the status change reads "Retired, 2026-12-02T11:00Z", the write rule goes, and step 1 drops "and why"
```

Question: at the Then, (a) or (b)?

### Also open
- Whether a teammate who proposes record changes without directing them (`rework.org` line 69) is a stakeholder the vision serves. `docs/vision.org:14` names only "the person or team" who is record keeper.
- Whether a project still chooses its categories, now that `Start a project's records from its realization`'s success guarantee "AGENTS.md names its projections" is falsified and the categories sit in the service's write rules.
- Whether the point of the records a realization matches is a step of `Realize a change to the system` or an ADR (already open in `todo.md`).
- Whether you want the candidate subfunctions *Agree to a record change*, *Choose a word for a new concept* and *Sweep a record change through the records* (or *Sweep a term through the records*) extracted, and under which titles.
- Whether `Realize a change to the system` is split into the user-goal use cases its steps name, and under which titles.
