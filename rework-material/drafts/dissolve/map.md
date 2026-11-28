# Where each standing feature record dissolves (draft map, for the record keeper's agreement)

Nothing here is a record change. Nothing is drafted into the store, nothing under `docs/` is edited, nothing is committed.

Read for it: `AGENTS.md`; `rework.org` (as of `35dfb41`); `rework-material/todo.md`; `rework-material/cockburn-spokes/triage.md`, `ui.md`, `perf.md`; `docs/knowledge-base/cockburn-use-cases.org`; `docs/knowledge-base/wynne-example-mapping.org`; every user workflow, UL record and the ADRs that bear; the drafts of changes 1, 2 and 3 under `rework-material/drafts/`; the service's write rules under `service/priv/`.

## How the map reads

- **Triage.** The 12-question flow of `triage.md`, as `rework.org` "Placement tests" orders it: split first; then ADR, UI, IO, PERF, DD, UL, BR, use-case fields, trigger, extension, variation, step; first yes wins. PERF is the narrow sense (a target for how long one use case takes, or how often it happens); UI is the whole interface spoke, screens as UI records and the building blocks that are not screens as SG records. In the recs files the agent's reply at a step has a UI record, and the question card is an SG record (`rework.org`, "No interface decision records"). Rules "that apply to every message" ("cite a record by its title") are SG records (same section).
- **Use case keys.** Each user workflow becomes a use case (UC) by a successor, since "any change to a use case ... supersedes it". Keys below are the user workflow's as it stands; the UC successor numbers its own, and the sweep repoints.
- **Duplicates.** "Cite, never restate": where a standing record or a user workflow already says what a requirement says, the requirement is marked **dup** and its home is the record that already says it. Nothing is carried twice.
- **BR versus a step or a guarantee.** A requirement goes to a business rule when, rewritten as Step 0 rewrites it, it states what must hold with no actor and no occasion (Q7). Where the same constraint is restated as a guarantee or a step in several user workflows, Q7 gives it one home, and each use case cites it.
- **Falsified wording.** Several requirements speak of files, projection lines and the Proposed heading. The drafts of change 1 (`ADR-20261128-0x9q: Store the records in a Relate database of their own, apart from the repository`, `ADR-20261128-vmdx: Answer a projection as a read of the service, and keep none as a file`) and change 2 (`ADR-20261128-zvqv: Every change to a record supersedes it`) falsify that wording. The map carries what survives, and says what falls away.
- **OPEN.** Where neither the triage nor `rework.org` settles a destination, it is marked **OPEN (Qn)**. The questions are at the end.
- **Not citations.** Superseded feature records keep their text (`UL-20261015-sc9n: Superseded`), so their citations are not swept. Plans are not swept either (`ADR-20261015-engp: A plan keeps the citations it was written with`). `docs/features.org` goes with the projection files. The service tests name `F-…` identifiers as fixture data, not as citations. So a citation list below gives only the live sites, and each feature's section lists what is left as written.

## Business rules this map proposes

Each `Rule:` line is in Wynne's plain short statement (`rework.org`, "Business rules"). None of the features below carries an example for these requirements. Wynne lets a rule stand without examples where everyone understands it ("some rules are so obvious you don't need examples at all"), so none is invented here.

| Name here | `Rule:` | From |
|---|---|---|
| BR-agreed | A record change stands only once the record keeper agrees to it. | pbwk §1 |
| BR-standing | A decision rests on standing records alone. | pbwk §2 |
| BR-falsifiable | No sentence in a withdrawn or rejected record, or in a plan, is falsified by a record change. | cjkm §5 |
| BR-search | A term is searched for by its stem and every synonym, never by a phrase. | cjkm §3 |
| BR-no-taken-word | A candidate for a new term is never a word the ubiquitous language already defines. | d7hq §3 |
| BR-term-agreed | A new term enters a record only once the record keeper agrees to it. | d7hq §4 |
| BR-one-term | Each concept has one term and no synonym. | d7hq §5 |
| BR-section-repoint | A citation of a superseded record's section moves to the successor's sections that carry what the citing site rests on. | v2mt §2 |
| BR-modality | A realization is made only in a realization modality the record keeper chose. | 38qf §3 |

"Term" is used as the records have it. The rename of `UL-20261015-jvrn: Term` to "UL term" in `rework.org` is still waiting (see `todo.md`, "Open").

---

## 1. `F-20261014-0ymh: A record is placed in one category`

File: `docs/features/f-20261014-0ymh-a-record-is-placed-in-one-category.org`

**§1** (line 5)
```
1. The agent shall place every record in exactly one category.
```
- Destination: UL. The record `UL-20261015-0twc: Record` already says "Every record belongs to one category." **dup**. Q5 (DD) asks first, but nothing here gives a field's form, and the UL record already holds the statement.
- Carried by a standing record that does not change, so whether it can count as a successor is **OPEN (Q2)**.

**§2** (lines 6–7)
```
2. When a record is to be created, the agent shall choose its category by
   the placement tests.
```
- Destination: step 2 of `UW-20261014-8c8f: Create a record` ("Agent places it in a category ..."). **dup**. The step cites the successor of `UL-20261015-es61: Placement tests`, which `rework.org` says is redone as the triage flow.

**§3** (lines 8–10)
```
3. If the placement tests do not settle a record's category, then the agent
   shall show the record keeper what each test found and leave the choice
   of category to the record keeper.
```
- Destination: extension `Create a record §2b` ("The placement tests do not settle the category" / 2b1). **dup**.

**§4** (lines 11–13)
```
4. When the agent places a record, the agent shall search the standing
   records, by the words the record would use, for one that already
   decides it.
```
- Destination: `Create a record` step 2, second half ("searches the standing records for one that already decides it"). **dup**, apart from "by the words the record would use". The UC successor's step 2 takes those words.

**§5** (lines 14–15)
```
5. If a standing record already decides it, then the agent
   shall propose superseding that record instead of creating another beside it.
```
- Destination: extension `Create a record §2a` (2a1 goes to `UW-20261014-wewg: Supersede a record`). **dup**.

Citations (live): none. Not swept: `docs/plans/2026-10-26-record-identifiers.md`.

Successors: the UC successor of `Create a record` (§2–§5). §1 rests with `Record` (Q2).
No home: none. OPEN: §1 (Q2).

---

## 2. `F-20261014-cjkm: Falsified sentences are found with their replacements`

File: `docs/features/f-20261014-cjkm-falsified-sentences-are-found-with-their-replacements.org`

**§1** (lines 5–6)
```
1. When the agent drafts a record change, the agent shall find every
   sentence the change falsifies before showing the draft.
```
- Destination: steps. `Create a record` step 3; `Supersede a record` step 2; `UW-20261014-zb7e: Retire a record` step 2; `UW-20261014-c2yr: Redefine a term` step 5. **dup** in each.

**§2** (lines 7–8)
```
2. When the agent drafts a record change, the agent shall name every
   term whose meaning the change moves, those that keep their spelling included.
```
- Destination: step 3 of `Redefine a term` ("Agent names every other term whose meaning the change moves"). **dup** there.
- §2 holds for every record change, but no step of `Create a record` or `Supersede a record` names moved terms. Whether their UC successors gain a step or an extension for it is **OPEN (Q7)**.

**§3** (lines 9–10)
```
3. When the agent searches for a term, the agent shall search by its stem
   and by every synonym, never by a phrase.
```
- Destination: BR-search (Q7: stated without the agent, it holds wherever a term is searched for).
- Partly **dup**: `UW-20261014-svb1: Rename a term` step 3 and `Redefine a term` step 4 say "its stem and its synonyms". Their UC successors cite the rule instead of restating it.

**§4** (lines 11–12)
```
4. The agent shall give each falsified sentence the wording that replaces
   it.
```
- Destination: the same steps as §1 ("... with the wording that replaces it"). **dup**.

**§5** (lines 13–14)
```
5. The agent shall treat no sentence in a withdrawn record, a rejected
   record or a plan as falsified.
```
- Destination: BR-falsifiable.
- Partly **dup**:
  - the success guarantee of `Redefine a term` restates it ("outside superseded and retired records and plans"), without rejected records;
  - the plan part rests on `ADR-20261015-engp: A plan keeps the citations it was written with`, which the rule cites.

Citations (live):
- `evals/promptfooconfig.yaml` 146 (§1), 147 (§4). Both repoint to `Create a record` step 3, as its UC successor numbers it.

Successors: the UC successors of `Create a record`, `Supersede a record`, `Retire a record` and `Redefine a term`; BR-search; BR-falsifiable. Which of these are written in the change that supersedes the feature is Q1.
No home: none. OPEN: §2, in part (Q7).

---

## 3. `F-20261014-pbwk: A record change is agreed before it stands`

File: `docs/features/f-20261014-pbwk-a-record-change-is-agreed-before-it-stands.org`

**§1** (lines 5–6)
```
1. The agent shall let no record change stand before the record keeper
   agrees to it.
```
- Destination: BR-agreed.
- Restated as the minimal guarantee of seven user workflows ("Nothing stands before the record keeper agrees to it"). Each UC successor's minimal guarantee cites the rule. The service's `propose`/`accept` realize it.

**§2** (line 7)
```
2. The agent shall base no decision on a proposed or rejected record.
```
- Destination: BR-standing.
- Restated in the minimal guarantee of `UW-20261015-nkb5: Realize a change to the system`, which cites the rule. The service's read endpoint, which applies "Accepted, as of P" (`rework.org`, "Where a record change lives"), realizes it.

**§3** (lines 8–9)
```
3. When the agent shows a record change, the agent shall show its draft
   and every falsified sentence with its replacement, together.
```
- Destination: steps. `Create a record` step 4; `Supersede a record` step 3; `Retire a record` step 3; `Redefine a term` step 6; `Rename a term` step 4. **dup**.
- "Together" is how the reply is laid out, so it belongs to the UI record of the agent's reply at those steps (`rework.org`: the agent's reply at a step has a UI record).

**§4** (lines 10–11)
```
4. If the record keeper rewords a draft, then the agent shall redraft it
   and show it again.
```
- Destination: extensions `Create a record §4a`, `Supersede a record §3a`, `Retire a record §3a`, `Redefine a term §6a`, `Rename a term §4a`. **dup**.

**§5** (lines 12–13)
```
5. If the record keeper declines a record change, then the agent shall
   mark any record proposed for it rejected, and write nothing else of it.
```
- Destination: extensions `Create a record §4b`, `Supersede a record §3b`; and, where nothing was proposed, `Retire a record §3b`, `Redefine a term §7b`, `Rename a term §4b`. **dup**.
- The "removes its line from the projection" half of 4b1 and 3b1 falls away (`Answer a projection as a read of the service, and keep none as a file`).

**§6** (lines 14–16)
```
6. If writing a record change turns up a falsified sentence that was not
   shown, then the agent shall show it to the record keeper before going
   on.
```
- Destination: extensions `Create a record §6a`, `Supersede a record §5a`, `Retire a record §5a`, `Redefine a term §8a`, `Rename a term §6a`. **dup**.

Citations (live):
- `evals/checks/stopping.js` 24 (§1); `evals/promptfooconfig.yaml` 114, 126, 179, 236, 462 (§1). These repoint to BR-agreed.
- `evals/promptfooconfig.yaml` 135 (§3). This repoints to `Create a record` step 4, or to its UI record once there is one.
- `evals/promptfooconfig.yaml` 68, 76 (§5). These repoint to `Create a record §4b`.

Not swept: `docs/plans/2026-10-29-the-work-stops-on-a-situation.md`.

Successors: BR-agreed; BR-standing; the UC successors of `Create a record`, `Supersede a record`, `Retire a record`, `Redefine a term` and `Rename a term` (Q1).
No home: none. OPEN: none of its own.

---

## 4. `F-20261015-38qf: The record keeper chooses a project's realization modalities` (flagged)

File: `docs/features/f-20261015-38qf-the-record-keeper-chooses-a-projects-realization-modalities.org`

**§1** (lines 5–7)
```
1. If a project's AGENTS.md names no realization modality, then the agent
   shall ask the record keeper to choose one before working on the
   realization.
```
- Destination: extension `Realize a change to the system §2a` ("The project's AGENTS.md names no realization modality"). **dup**.
- Also reached from step 3 of `UW-20261015-nqdn: Start a project's records from its realization` and its extension 2a. Step 3 cites this feature by link, so the step needs a new citation.

**§2** (lines 8–9)
```
2. When the record keeper chooses a realization modality, the agent shall
   name it in the project's AGENTS.md.
```
- Destination: extension handling `Realize a change to the system §2a` (2a1: "... the agent names it in AGENTS.md"), and `Start a project's records from its realization` step 6. **dup** as behaviour.
- What holds the chosen modality is **OPEN (Q6)**: a project fact in AGENTS.md, an architectural decision in the store, or the vision. `rework.org` gives two lines that pull apart. "AGENTS.md holds only ... project facts ... such as the realization modality" (2026-11-26). "A project's AGENTS.md says only where its service is" (2026-11-27, under recs-db).

**§3** (lines 10–11)
```
3. The agent shall work on a realization only in a realization modality the
   record keeper chose.
```
- Destination: BR-modality. Step 5 of `Realize a change to the system` ("realizes the plan in the project's realization modalities") restates it, so its UC successor cites the rule.

Citations (live):
- `docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org` 20 (whole record, step 3).
- `evals/promptfooconfig.yaml`: 218, 227, 246, 256, 267 (§1); 232 (§2); 228 (§3).

Successors: the UC successors of `Realize a change to the system` and `Start a project's records from its realization`; BR-modality; and whatever Q6 decides holds the modality.
No home: none. OPEN: §2, in part (Q6).

---

## 5. `F-20261015-d7hq: A new term is proposed as candidates before it is written`

File: `docs/features/f-20261015-d7hq-a-new-term-is-proposed-as-candidates-before-it-is-written.org`

**§1** (lines 5–7)
```
1. When a record change needs a term the ubiquitous language does not
   define, the agent shall propose candidate words and wait for the record
   keeper to agree to one.
```
- Destination: extensions `Create a record §3a`, `Supersede a record §2c` and `UW-20261028-838j: Answer a question the agent raises §4a`. **dup**. The Consequences of `ADR-20261015-q54w: The agent speaks in the ubiquitous language` also say it.

**§2** (lines 8–9)
```
2. When the agent proposes candidate words, the agent shall build them from
   existing terms first.
```
- Destination: `Create a record §3a` (3a1: "built from existing words first"). **dup**. Supersede 2c1 and Answer 4a1 lack it, so their UC successors take it.
- Suggestion, not OPEN: these extensions, and Rename 2a, are one behaviour, so they could call one sub use case. Cockburn gives shared behaviour a use case of its own; `triage.md` leaves extraction to the record keeper as a level decision. A title candidate, from existing words: "Agree to a new term".

**§3** (lines 10–11)
```
3. The agent shall offer no candidate that the ubiquitous language already
   defines.
```
- Destination: BR-no-taken-word. Partly **dup**: `Rename a term` step 2 and extension 2a carry it for a rename, and cite the rule.

**§4** (lines 12–13)
```
4. The agent shall write no term into a record before the record keeper
   agrees to it.
```
- Destination: BR-term-agreed. It differs from BR-agreed: a proposed record is written before it is agreed, and a new term may not be written even into that.

**§5** (line 14)
```
5. The agent shall name each concept by one term, and by no synonym of it.
```
- Destination: BR-one-term. It sits beside `The agent speaks in the ubiquitous language` (its Context names "a synonym it drifts to"), which decides why, not this constraint.

Citations (live): none.

Successors: the UC successors of `Create a record`, `Supersede a record`, `Rename a term` and `Answer a question the agent raises`; BR-no-taken-word; BR-term-agreed; BR-one-term.
No home: none. OPEN: none.

---

## 6. `F-20261015-gj2j: Every occurrence of a term is counted and given a verdict`

File: `docs/features/f-20261015-gj2j-every-occurrence-of-a-term-is-counted-and-given-a-verdict.org`

**§1** (lines 5–6)
```
1. When a term is renamed or redefined, the agent shall count every
   occurrence of the term, its stem and its synonyms.
```
- Destination: `Rename a term` step 3 and `Redefine a term` step 4. **dup**. The manner of the search is BR-search.

**§2** (lines 7–9)
```
2. If other words name the same concept as a renamed term, then the agent
   shall show each with its occurrences, and leave to the record keeper
   which are the same concept.
```
- Destination: extension `Rename a term §3a`. **dup**.

**§3** (lines 10–11)
```
3. When a term is redefined, the agent shall write the rule that tells a
   false sentence from a true one.
```
- Destination: `Redefine a term` step 5. **dup**.

**§4** (lines 12–13)
```
4. When a term is redefined, the agent shall give each occurrence a
   verdict: its replacement, or that it stands and why.
```
- Destination: `Redefine a term` step 5. **dup**.

**§5** (lines 14–16)
```
5. When the agent has written a rename or a redefinition, the agent shall
   count again, and show the record keeper any occurrence not shown
   before.
```
- Destination: `Rename a term` step 6 and extension 6a; `Redefine a term` step 8 and extension 8a. **dup**.

Citations (live): none.

Successors: the UC successors of `Rename a term` and `Redefine a term`.
No home: none. OPEN: none.

The records do not say how a rename is made now that every change supersedes. `todo.md` already lists this as open ("renaming `UL-20261015-jvrn: Term` 'a clarification of its title' against 'No clarify'"), and it bears on the `Rename a term` successor.

---

## 7. `F-20261015-jgec: A clarification comes with an assessment of the record's intent` (flagged: retirement?)

File: `docs/features/f-20261015-jgec-a-clarification-comes-with-an-assessment-of-the-records-intent.org`

**§1** (lines 5–7)
```
1. When the record keeper asks for an in-place edit of a record, the agent
   shall assess whether the record's intent is kept, and how it changes if
   not.
```
- No home. `rework.org` ("No `clarify` (2026-11-27): every record is immutable, so every change supersedes") abolishes the in-place edit. The draft `Every change to a record supersedes it` says "The record keeper no longer decides whether an edit keeps a record's intent, and the agent no longer assesses it."

**§2** (lines 8–9)
```
2. When the agent assesses an in-place edit, the agent shall name each
   citation that would read wrong after it.
```
- Its substance survives in a supersede: a citation that would read wrong is a falsified sentence, which `Supersede a record` step 2 finds. **dup** of that step. The trigger ("an in-place edit") falls away.

**§3** (lines 10–12)
```
3. When the agent shows a clarification, the agent shall show the
   assessment with the rule: if the intent doesn't change, then it might
   be the same record.
```
- No home (abolished, as §1).

**§4** (lines 13–14)
```
4. The agent shall leave the decision whether the intent is kept to the
   record keeper.
```
- No home (abolished, as §1).

**§5** (lines 15–16)
```
5. If the record keeper decides the intent changes, then the agent shall
   propose superseding the record.
```
- No home: with every change a supersede, there is no other path to fall back from. `Supersede a record §1a` (the in-place edit asked for instead) falls with it.

**§6** (lines 17–18)
```
6. When a clarification is agreed, the agent shall keep the record's
   identifier and status.
```
- No home (abolished).

Citations (live): none.

What the records give: one section (§2) has a carrier that already stands; the other five have none. `rework.org` "Change, supersession, citation" says a dissolved feature is superseded, not retired, but this feature does not dissolve so much as fall with clarification. `todo.md` "Held back" says the change that abolishes clarification "retires three records". The three are not named; on the records they are likely `UW-20261014-q1yj: Clarify a record`, `UL-20261015-yr9q: Clarification` and this feature. Whether it goes by retirement with that change, or is superseded by the `Supersede a record` successor for §2, is **OPEN (Q5)**.

---

## 8. `F-20261015-wxwj: A retired record gives its reason`

File: `docs/features/f-20261015-wxwj-a-retired-record-gives-its-reason.org`

**§1** (lines 5–6)
```
1. When a retirement is agreed, the agent shall set the record's status to
   Retired, with the reason in one sentence.
```
- Destination: `Retire a record` step 5 ("sets the record's status") and its success guarantee ("with the reason in a sentence"). **dup** as behaviour.
- That a status change to Retired carries a reason is the form of a status change. The write rule `retirement_gives_reason.cypher` realizes it. Which kind of record holds that form is **OPEN (Q3)**.

**§2** (lines 7–8)
```
2. When a retirement is agreed, the agent shall change nothing in the
   retired record but its status.
```
- Destination: UL. `UL-20261015-t5vd: Retired` already says "Its text stands as written", and `Retire a record`'s success guarantee says "that is the only change to it". **dup**. It is also carried by a standing record that does not change, which is Q2.

**§3** (lines 9–10)
```
3. If something replaces the record, then the agent shall propose
   superseding it instead of retiring it.
```
- Destination: extension `Retire a record §1a`. **dup**. `rework.org` names this section as a sweep example ("`F-20261015-wxwj` §3").

Citations (live): none. `service/test/rules/supersedes_standing_test.exs` 24, 28, 29 use the identifier as fixture data; they are not swept.

Successors: the UC successor of `Retire a record`; whatever Q3 decides holds the form of a status change.
No home: none. OPEN: §1, in part (Q3); §2 (Q2).

---

## 9. `F-20261026-tacr: A record is written with its identifier and its line in its projection`

File: `docs/features/f-20261026-tacr-a-record-is-written-with-its-identifier-and-its-line-in-its-projection.org`

Conflict with a draft: change 1 (`rework-material/drafts/change-1-records-in-relate.md`, from line 176) drafts this feature's successor as another feature, "A record is written with its identifier". Dissolving it makes that successor moot. The change-1 replacement should give way to this dissolution, or the dissolution should come in change 1.

**§1** (lines 6–8)
```
1. When the agent drafts a new record, the agent shall write it as
   proposed, in a file of its own, with its line under its projection's
   Proposed heading.
```
- Destination: `Create a record` step 3 ("writes it as proposed"). **dup**.
- "In a file of its own" falls away with `Store the records in a Relate database of their own, apart from the repository`. "With its line under its projection's Proposed heading" falls away with `Answer a projection as a read of the service, and keep none as a file`.

**§2** (lines 9–17, with its example)
```
2. When the agent drafts a new record, the agent shall give it the
   [[../ubiquitous-language/ul-20261026-3m08-identifier.org][UL-20261026-3m08: Identifier]]
   made of its category's prefix, the UTC date of the draft, and four
   characters drawn at random from lowercase Crockford base32.
   - The one where an architectural decision is drafted
     It is 26 October 2026.
     1. The agent drafts an architectural decision.
     2. The agent draws the four characters kzx5.
     3. The agent gives the record the identifier ADR-20261026-kzx5.
```
- Destination: ADR. `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` says it in its Decision. **dup**. `rework.org` keeps that ADR "for production"; `identifier_form.cypher` realizes it.
- Change 1 already replaces a sentence of that ADR's Consequences (from line 561), so the ADR gets a successor anyway, and that successor can name this feature (Q1).
- The example has no home in an ADR. That is **OPEN (Q4)**.

**§3** (lines 18–19)
```
3. If a record file in its category's directory already carries the drawn
   identifier, then the agent shall draw again.
```
- Destination: the Consequences of `Identify a record by the date it was drafted and four random characters` ("a draw that an existing record file already carries is drawn again"). **dup**. "Record file" becomes "record" with the store. `identifier_unique.cypher` realizes it.

**§4** (lines 20–21)
```
4. The agent shall give a record's file, its heading and its line in the
   projection the same title.
```
- No home. With one record held once in the store, its title is held once, and there is nothing to keep in step.

**§5** (line 22)
```
5. The agent shall never reuse a record's identifier.
```
- Destination: ADR. The Decision of `ADR-20261015-nz3v: A changed decision is a new record that supersedes the old` ("never reuse a record's identifier"); the Consequences of `Identify a record by the date it was drafted and four random characters`; `UL-20261015-fdb5: Rejected` ("its identifier stays taken"). **dup**.
- `A changed decision is a new record that supersedes the old` is being superseded by `Every change to a record supersedes it` in change 2. That draft's Decision should keep the sentence, or this section's carrier is the identifier ADR alone.

**§6** (lines 23–24)
```
6. When a proposed record is accepted, the agent shall move its line out
   from under its projection's Proposed heading.
```
- No home (no projection file).

**§7** (lines 25–26)
```
7. When a record change is agreed, the agent shall mark the record
   accepted and write every falsified sentence's replacement in one pass.
```
- Destination: `Create a record` step 6 and `Supersede a record` step 5. **dup**.
- "In one pass" is carried by the draft `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`.

**§8** (lines 27–28)
```
8. When a record is rejected or withdrawn, the agent shall remove its line
   from its projection.
```
- No home (no projection file; a projection read no longer gives it).

Citations (live):
- `evals/promptfooconfig.yaml`: 113, 118, 178 (§1); 109 (§2); 122 (§4, no successor; the eval check goes with it); 64, 80 (§8, no successor; the same).

Not swept: `docs/plans/2026-10-26-record-identifiers.md`; the superseded `F-20261014-d03n`.

Successors: the UC successor of `Create a record`; the successor of `Identify a record by the date it was drafted and four random characters` (from change 1).
No home: §4, §6, §8. OPEN: the example under §2 (Q4).

---

## 10. `F-20261027-jtb9: A superseded record refers to its successor`

File: `docs/features/f-20261027-jtb9-a-superseded-record-refers-to-its-successor.org`

**§1** (lines 6–7)
```
1. When a supersede is agreed, the agent shall set the old record's status
   to refer to its successor by its record name.
```
- Destination: `Supersede a record` step 5 ("sets the old record's status") and its success guarantee ("the old record's status refers to its successor"). **dup** as behaviour.
- In the store, the reference is the successor's supersedes edge, beside a status change node (`rework.org`, "Where a record change lives"). That is form, so Q3.

**§2** (lines 8–9)
```
2. When the agent drafts a successor, the agent shall refer, in its :SUPERSEDES: property, to every record it
   supersedes by its record name.
```
- Destination: the form of a record: a successor names every record it supersedes. `rework.org` ("Each successor's `:SUPERSEDES:` names it") and `supersedes_standing.cypher` / `referenced_record_exists.cypher` carry it. Its kind is **OPEN (Q3)**.

**§3** (lines 10–11)
```
3. When a supersede is agreed, the agent shall change nothing in the old
   record but its status.
```
- Destination: UL. `UL-20261015-sc9n: Superseded` ("Its text stands as written"), and `rework.org` ("records are immutable"). **dup**. It is also carried by a standing record, so Q2.

**§4** (lines 12–14)
```
4. When a change falsifies only part of what a record decides, the agent
   shall supersede it with two successors, the part that holds carried over
   in its own words.
```
- Destination: extension `Supersede a record §2a`. **dup**.

**§5** (lines 15–16)
```
5. When a change replaces several records, the agent shall supersede them
   all with one successor.
```
- Destination: extension `Supersede a record §2b`. **dup**.

Citations (live):
- `evals/promptfooconfig.yaml` 183, 192 (§2). These go wherever Q3 puts the form.
- `docs/knowledge-base/improving-skill-text-against-an-eval.org` 182 (whole record, in the account of a run on 2026-10-27; see Q8).

The service tests (`reads_test.exs` 10, `writer_test.exs` 222, `supersedes_standing_test.exs` 13, 20) use the identifier as fixture data; they are not swept. Not swept: the superseded `F-20261014-bhn8`, `F-20261027-4zx7`, `F-20261027-q7eh`, `F-20261027-tkzn`; `docs/plans/2026-10-27-citing-sections.md`. `The agent cites a record` cites it in its examples; that goes with Q4.

Successors: the UC successor of `Supersede a record`; whatever Q3 decides holds the form.
No home: none. OPEN: §2 (Q3); §3 (Q2).

---

## 11. `F-20261027-v2mt: A sweep repoints or removes citations, and leaves plans as written`

File: `docs/features/f-20261027-v2mt-a-sweep-repoints-or-removes-citations-and-leaves-plans-as-written.org`

**§1** (lines 6–8)
```
1. When a supersede is agreed, the agent shall repoint every citation of
   the old record outside a plan to the successor that carries what the
   citation meant.
```
- Destination: `Supersede a record` step 5 ("sweeps the old record's citations") and its success guarantee. **dup**. "Outside a plan" rests on `A plan keeps the citations it was written with`.

**§2** (lines 9–11)
```
2. Where a citation refers to a section of a superseded record, the agent shall
   repoint it to the successor's sections that carry what the citing site
   rests on, read against the successor.
```
- Destination: BR-section-repoint. `rework.org` "Change, supersession, citation" says the same of dissolved features. That is not a record, so this is not a duplicate.
- Candidate examples, named only, for the record keeper to keep or not: the two cases `rework.org` names ("`F-20261027-jtb9` §4, §5; `F-20261015-wxwj` §3").

**§3** (lines 12–14)
```
3. When a retirement is agreed, the agent shall remove every citation of
   the record outside a plan, and reword the sentence that held it so that
   it still reads true.
```
- Destination: `Retire a record` steps 2 and 5, and its success guarantee. **dup**.

**§4** (lines 15–16)
```
4. When a clarification gives a record a new title, the agent shall carry
   the new title into every citation of the record outside a plan.
```
- No home: clarification is abolished. A new title is a supersede, which §1 already covers. This goes with Q5.

**§5** (line 17)
```
5. The agent shall change no word and no citation in a plan.
```
- Destination: ADR. The Decision of `A plan keeps the citations it was written with`. **dup**.

**§6** (lines 18–20)
```
6. When the agent has written a sweep, the agent shall search again for the
   record's identifier, and show the record keeper any citation that remains
   outside a plan.
```
- Destination: a new extension, at the step that sweeps:
  - `Supersede a record`, new key 5b: "A citation of the old record remains outside a plan" / 5b1 "Agent shows it to the record keeper";
  - `Retire a record`, new key 5b, the same.
- The triage settles it (Q9: a condition the system detects and must handle). The keys are proposals; `recs-db check citations` would realize it.

**§7** (lines 21–23)
```
7. If the agent cannot tell which of a successor's sections carry what a
   citation of a section rests on, then the agent shall show the record
   keeper that citation before repointing it.
```
- Destination: a new extension of `Supersede a record`, new key 2d: "Agent cannot tell which of the successor's sections carry what a citation of a section rests on" / 2d1 "Agent shows that citation to the record keeper; continue at 2".
- It sits at step 2, not 5: `rework.org` writes the successor and its repoints in one change under one stamp, so the repoints are shown at step 3 with the draft.

Citations (live): `docs/knowledge-base/improving-skill-text-against-an-eval.org` 183 (whole record, run account; see Q8).
Not swept: the superseded `F-20261015-egtj`, `F-20261024-5tt7`, `F-20261027-4zx7`, `F-20261027-q7eh`, `F-20261027-tkzn`; `docs/plans/2026-10-27-citing-sections-design.md`, `docs/plans/2026-10-27-citing-sections.md`. `The agent cites a record` uses it in its examples (Q4).

Successors: the UC successors of `Supersede a record` and `Retire a record`; BR-section-repoint.
No home: §4. OPEN: none of its own.

---

## 12. `F-20261028-1mkt: The agent cites a record`

File: `docs/features/f-20261028-1mkt-the-agent-cites-a-record.org`

All ten requirements are rules that apply to every reply to the record keeper, not to one step. `rework.org` names "cite a record by its title" as a style guide record. So the triage sends all of them to Q2 (UI), and within it to SG. The UI record of the agent's reply at each step "holds ... how each citation is written" (`rework.org`) by citing these SG records.

Proposed granularity, one reason to change each (AGENTS.md, single responsibility; `rework.org` gives the "one reason to change" test for UI records). Title candidates, from existing words:
- **SG "How a citation is written"**: §1 (its form half), §5, §7, §8;
- **SG "When a reply cites a record"**: §1 (its occasion half), §2, §3, §4, §6, §9, §10.

The two titles are candidates, not agreed.

**§1** (lines 6–8)
```
1. When the agent first refers to a record in a reply to the record keeper,
   other than in the words the record keeper used for it, the agent shall
   cite it, giving its record name as the record's heading carries it.
```
- Destination: SG. Split: the occasion (first reference, unless in the record keeper's words) goes to "When a reply cites a record"; the form (the record name as the record carries it) goes to "How a citation is written". "As the record's heading carries it" becomes "as the record carries it" in the store.

**§2** (lines 21–24)
```
2. When the agent refers again to a record that the reply has cited, the
   agent shall refer to it in words that make plain to the record keeper
   which cited record is meant: its citation, its title, or a description
   of it.
```
- Destination: SG "When a reply cites a record". Partly says what `rework.org` decides ("names a record by its title or record name, never by its identifier alone"); that line is not a record yet.

**§3** (lines 38–41)
```
3. When the agent refers again to a section that the reply has cited, the
   agent shall refer to it in words that make plain to the record keeper
   which cited section is meant: its citation, its record's title followed
   by the section, or a description of it.
```
- Destination: SG "When a reply cites a record".

**§4** (lines 54–55)
```
4. When the agent first refers to a section of a record in a reply to the
   record keeper, the agent shall give that section in a citation.
```
- Destination: SG "When a reply cites a record".

**§5** (lines 63–66)
```
5. Where the agent refers to sections of a record to the record keeper, the
   agent shall refer to every section of that record a sentence means
   together, in one citation, after the identifier, each written out, in
   the record's order.
```
- Destination: SG "How a citation is written". "Sections ... written after its identifier" is **dup** of `UL-20261015-aycy: Citation`. Only "together, each written out, in the record's order" is carried.

**§6** (lines 80–83)
```
6. When the agent first refers to a section of a record in a reply to the
   record keeper, the agent shall set directly under that line, for each
   section it refers to, either a list item of its own giving § and the
   section's number, then what that section says, or a quote of that section.
```
- Destination: SG "When a reply cites a record".

**§7** (lines 106–107)
```
7. The agent shall set in backticks each citation it gives the record
   keeper, and each title it refers to a record by.
```
- Destination: SG "How a citation is written".

**§8** (lines 108–109)
```
8. The agent shall write each citation it gives the record keeper with no
   line break inside it.
```
- Destination: SG "How a citation is written".

**§9** (lines 110–111)
```
9. Where a record the agent speaks of is not yet on disk, the agent shall
   refer to its sections by what they say, without numbers.
```
- Destination: SG "When a reply cites a record". "Not yet on disk" becomes "not yet in the store" (`Store the records in a Relate database of their own, apart from the repository`).

**§10** (lines 117–119)
```
10. When the agent presents text as a record's own words, the agent shall
    give it exactly as the file holds it, under the line that refers to what
    it quotes, set in a code block.
```
- Destination: SG "When a reply cites a record". "As the file holds it" becomes "as the record holds it".

Examples (16 under §1–§6 and §10): an SG record has no examples by any decision. **OPEN (Q4)**.

Citations (live):
- `docs/user-workflows/uw-20261028-838j-answer-a-question-the-agent-raises.org` 31 (whole record; step 3). The UI record of the reply at that step cites the SG records; the step itself needs no citation of them, since how a citation is written is UI, not behaviour.
- `docs/knowledge-base/improving-skill-text-against-an-eval.org` 604 (§1, run account; Q8).
- `evals/checks/citations.js` 82 (§2, §3).
- `evals/checks/citing-records.js`: 71 (§1), 85 (§2, §3), 91 (§4), 166 (§6), 286 (§10).
- `evals/checks/judge.js`: 52 (§1, §4, §6, §9, §10), 71 (whole), 112 (§1), 113 (§4), 114 (§6), 115 (§9), 116 (§10).
- `evals/checks/judge.test.mjs`: 20 (whole), 40 (§1).
- `evals/promptfooconfig.yaml`:
  - 306, 408 (§1, §4, §6, §9, §10)
  - 315, 417 (§1)
  - 319, 421 (§2, §3)
  - 323, 425 (§4)
  - 327, 331, 335, 429, 433, 437 (§5)
  - 339, 441 (§6)
  - 343, 445 (§9)
  - 347, 449 (§10)
  - 351, 453 (§7)
  - 355, 457 (§8)

Not swept: the superseded `F-20261027-q7eh`; `docs/plans/2026-10-29-the-work-stops-on-a-situation.md`, `docs/plans/2026-11-14-the-examples-opening-state.md`. `AGENTS.md` "How to talk to the record keeper" restates this feature without citing it. It becomes the shipped text, a reification of the UI and SG records (`rework.org`, "Two AGENTS.md").

Successors: the two SG records.
No home: none. OPEN: the examples (Q4); the split into two SG records is a proposal for agreement.

---

## 13. `F-20261114-18sq: The agent brings the record keeper at most one situation at a time, as an example played out in steps`

File: `docs/features/f-20261114-18sq-the-agent-brings-the-record-keeper-at-most-one-situation-at-a-time-as-an-example-played-out-in-steps.org`

Nearly every requirement is already a step or extension of `Answer a question the agent raises`, which cites this feature nine times. The use case carries the behaviour; the question card (SG, `rework.org`) carries the form, which `rework.org` "Framing a question" has already changed: a complete Wynne card replaces numbered steps.

**§1** (lines 6–9)
```
1. When the agent brings the record keeper a situation that needs their
   decision, the agent shall cite the user workflow the situation is in, or
   each of them where it is in more than one, with the step or extension of
   each that applies.
```
- Destination: `Answer a question the agent raises` steps 1 and 3. **dup**.

**§2** (line 17)
```
2. If no user workflow holds the situation, then the agent shall say so.
```
- Destination: extension `Answer a question the agent raises §1a`. **dup**.

**§3** (lines 22–24)
```
3. When the agent brings the record keeper a situation, the agent shall
   cite each other record that bears on it, with the sections of each that
   do.
```
- Destination: steps 2 and 3. **dup**.

**§4** (lines 25–26)
```
4. The agent shall state a situation it brings the record keeper in the
   words the records have for it.
```
- Destination: step 4. **dup**.

**§5** (lines 27–32)
```
5. When the agent brings the record keeper a situation, the agent shall
   give at least one example of it, written as
   [[./f-20261114-st19-the-agent-writes-an-example.org][F-20261114-st19: The agent writes an example]]
   has it: named, opened with the state its case starts from, then played
   out in numbered steps, each one thing that an actor or the system does,
   with concrete actors, values and dates.
```
- Destination: split. Giving the example is step 5 (**dup**). Its form goes to the SG question card, which `rework.org` decides is a complete Wynne card: "The one where…", a `Rule:` line, Given/And, When, Then/And. "Played out in numbered steps" is falsified by that decision.

**§6** (lines 42–44)
```
6. When the agent brings the record keeper a choice between options, the
   agent shall play out one example under each option, with the same
   actors, values and dates.
```
- Destination: SG question card. `rework.org`: "A choice between options puts the options in the Given and plays out the Then under each." It is how the card is laid out (Q2 comes before Q9), so there is no extension.

**§7** (lines 52–54)
```
7. When the agent asks the record keeper about a situation, the agent shall
   point the question to the step of the example whose outcome no record
   settles.
```
- Destination: split. Asking is step 6 (**dup**). Where the question points goes to the SG question card. `rework.org`: "An undecided outcome is written as labelled options `(a) … | (b) …`". The card has no numbered step to point at, so the question points at its Then.

**§8** (lines 55–56)
```
8. When the agent has asked the record keeper about a situation, the agent
   shall act on nothing the question leaves to them before they answer.
```
- Destination: a use-case field, the minimal guarantee of `Answer a question the agent raises` (word for word), and step 6 ("and waits"). **dup**. Q7 fails because the agent and the occasion (asking) are in it, and it holds in this use case alone.

**§9** (lines 57–59)
```
9. If the record keeper cannot answer from what the agent brought, then the
   agent shall bring the record, the section or the example that is
   missing.
```
- Destination: extension §7b. **dup**.

**§10** (lines 60–63)
```
10. When the agent finds more than one situation that needs the record
    keeper's decision, the agent shall bring the one the record keeper's
    question is about, or, where it is about none of them, the one the work
    stops on.
```
- Destination: extension §4b (4b1). **dup**.

**§11** (lines 70–73)
```
11. When the agent finds more than one situation that needs the record
    keeper's decision, the agent shall list each situation it does not
    bring as open, in one sentence that says what it is about, with no
    example.
```
- Destination: split. Listing is extension §4b1 (**dup**). "In one sentence ... with no example" is the form of the open line, which goes to the SG question card, or to the UI record of the reply at 4b1. Which of the two is the record keeper's granularity call; it is not marked OPEN.

**§12** (lines 78–81)
```
12. When the agent answers a question of the record keeper's that is about
    no situation that needs their decision, the agent shall list as open
    each situation it finds that the work does not stop on, and bring none
    of them.
```
- Destination: extension §1b. **dup**.

Examples (7, under §1, §2, §5, §6, §10, §11, §12): **OPEN (Q4)**.

Citations (live):
- `docs/user-workflows/uw-20261028-838j-answer-a-question-the-agent-raises.org` 29, 30, 32, 33, 34, 38, 40, 44, 48 (whole record, from steps 1, 2, 4, 5, 6 and extensions 1a1, 1b1, 4b1, 7b1). In the UC successor these citations go: the steps are the feature's carriers, and the steps at 5 and 6 cite the SG question card through their UI record.
- `docs/knowledge-base/improving-skill-text-against-an-eval.org` 561 (§5; Q8).
- `evals/checks/examples.js` 78 (§5); `evals/checks/examples.test.mjs` 88 (§5); `evals/promptfooconfig.yaml` 311, 413 (§5). These repoint to the SG question card.

Not swept: the superseded `F-20261030-t9vt`; `docs/plans/2026-11-14-the-examples-opening-state.md`.

Successors: the UC successor of `Answer a question the agent raises`; the SG question card.
No home: none. OPEN: the examples (Q4).

---

## 14. `F-20261114-st19: The agent writes an example`

File: `docs/features/f-20261114-st19-the-agent-writes-an-example.org`

`rework.org` "Business rules": this feature and `ears-over-gherkin.org` "are redone from Wynne". A business rule is "one rule, then examples that show it clearly, concisely, exhaustively, uniquely and unambiguously". Gherkin is constrained to ubiquitous-language verbs. What survives is the form of an example: a name, then Given/And, When, Then/And.

By the triage, that form is a data description: Q5, the fields of a nicknamed piece of data. It is not UI (Q2), because an example in a business rule is record content, not wording the system shows. Where it is shown in a question card, the SG question card cites it, as a UI record "cites the data descriptions it shows" (`rework.org`).

The records have put the form of a record kind in architectural decisions: `ADR-20261015-p3cx: Feature records are written in EARS`, `ADR-20261015-0v6s: Records are written in org`. And `rework.org` says "Record form moves into the service's write rules" without naming a record kind. So which kind of record holds the form of an example is **OPEN (Q3)**. Below, "DD Example" stands for that record, whatever kind Q3 makes it.

**§1** (lines 6–7)
```
1. When the agent writes an example, the agent shall name it with a phrase
   that starts "The one where" and says what sets its case apart.
```
- Destination: DD Example, the name field and its check (OPEN, Q3).

**§2** (line 12)
```
2. The agent shall give an example's outcome in its steps alone.
```
- Destination: DD Example. In Wynne's form, the outcome is in the Then alone and never in the name (OPEN, Q3). "Its steps" is falsified by Given/When/Then.

**§3** (lines 19–22)
```
3. When the agent writes an example, the agent shall open it, after its name
   and before its steps, with the state its case starts from: the facts that
   hold before the first step, or the artifact the case works on, shown as
   it stands.
```
- Destination: DD Example, the Given/And field. The Given is the facts, or the artifact shown as it stands (OPEN, Q3).

**§4** (lines 34–38)
```
4. When the agent writes an example under a requirement of a feature
   record, the agent shall give only the state, the trigger and the response
   the requirement turns on: the state as the example's opening, the trigger
   and the response as its numbered steps, each step one thing that an actor
   or the system does, with concrete actors, values and dates.
```
- Destination: DD Example, for an example under a business rule: only the Given, When and Then the rule turns on, with concrete actors, values and dates.
- "Concisely" is **dup** of `rework.org` ("clearly, concisely, ..."), which is not a record yet. "A requirement of a feature record" and "numbered steps" are falsified (OPEN, Q3).

**§5** (line 45)
```
5. The agent shall name an example in words understood without its steps.
```
- Destination: DD Example, the name field (OPEN, Q3).

Examples (7): **OPEN (Q4)**. If Q3 makes the home a DD, `rework.org`'s "a DD violation as §v2" offers violations as the DD's citable items, and these examples could become violations turned the other way. That is a candidate, not a decision.

Citations (live):
- `AGENTS.md` 205 (whole record, "A feature record's form": "written as `F-20261114-st19: The agent writes an example` has it"). The section itself goes with the shipped AGENTS.md, so the line is rewritten rather than repointed.
- `docs/knowledge-base/improving-skill-text-against-an-eval.org` 561, 577, 584 (§3), 593 (§4) (Q8).
- `evals/checks/examples.test.mjs` 71 (§3).
- `evals/checks/judge.js`:
  - 52 (§1, §2, §3, §5)
  - 74, 217 (whole)
  - 117, 236 (§1)
  - 118, 237 (§2)
  - 119, 238 (§3)
  - 120, 240 (§5)
  - 201 (§1–§5)
  - 239 (§4)
- `evals/checks/judge.test.mjs`:
  - 52, 61 (whole)
  - 82, 90 (§1)
  - 62, 68, 75, 89 (§2)
  - 93 (§3, §4)
  - 97, 101 (§3)
  - 99 (§4)
  - 109 (§5)
- `evals/promptfooconfig.yaml`:
  - 493 (§1–§5)
  - 307, 409 (§1, §2, §3, §5)
  - 485 (§1)
  - 489 (§3)
  - 481 (§4)

Not swept: the superseded `F-20261031-apsc`; `docs/plans/2026-11-14-the-examples-opening-state.md`. `The agent brings the record keeper at most one situation at a time, as an example played out in steps §5` cites it; that feature dissolves too.

Successors: DD Example (its kind per Q3).
No home: none. OPEN: all five, as to the kind of their home (Q3); the examples (Q4).

---

## Summary

| Feature | § | UC step / ext / field | BR | UL | ADR | SG / UI | Record form (Q3) | No home | OPEN |
|---|---|---|---|---|---|---|---|---|---|
| 0ymh | 5 | 4 | | 1 | | | | | 1 (§1, Q2) |
| cjkm | 5 | 3 | 2 | | | | | | 1 (§2 in part, Q7) |
| pbwk | 6 | 4 | 2 | | | (§3 layout) | | | 0 |
| 38qf | 3 | 2 | 1 | | | | | | 1 (§2 in part, Q6) |
| d7hq | 5 | 2 | 3 | | | | | | 0 |
| gj2j | 5 | 5 | | | | | | | 0 |
| jgec | 6 | 1 (§2, dup) | | | | | | 5 | whole feature (Q5) |
| wxwj | 3 | 2 | | 1 | | | (§1 in part) | | 2 (§1 in part Q3; §2 Q2) |
| tacr | 8 | 2 | | | 3 | | | 3 | §2 example (Q4) |
| jtb9 | 5 | 3 | | 1 | | | 1 | | 2 (§2 Q3; §3 Q2) |
| v2mt | 7 | 4 (2 new ext.) | 1 | | 1 | | | 1 | 0 |
| 1mkt | 10 | | | | | 10 (2 SG) | | | examples (Q4) |
| 18sq | 12 | 10 (+ §5, §7, §11 split) | | | | 2 (+3 shared) | | | examples (Q4) |
| st19 | 5 | | | | | | 5 | | 5 (Q3); examples (Q4) |

Some sections are split between two homes, so a row's counts can add to more than its §. 85 requirements in all. 47 duplicate, wholly or for their behaviour, what a standing record or user workflow already says (counted from the sections above), and the new records carry only the rest: 9 business rules, 2 SG records plus the question card, 3 new extensions (Supersede 2d, 5b; Retire 5b), the form records of Q3, and wording added to existing steps. 9 have no home: jgec §1, §3–§6; tacr §4, §6, §8; v2mt §4.

---

## Order of the work

### The core use case: a suggestion for the record keeper to confirm

**`UW-20261014-8c8f: Create a record`**. The vision names the domain as "a project's records ... The records are the truth for the system; the record keeper is the truth for the records", and the first bounded context as record management. Getting a truth into the records is the goal the others vary or call:
- `Supersede a record`, `Retire a record`, `Rename a term` and `Redefine a term` each change what a record holds;
- `Realize a change to the system` calls it at step 3 and at extension 5b;
- `Answer a question the agent raises` hands off to it at 7a.

It also carries the most sections of the standing features: 0ymh, cjkm, pbwk, tacr and d7hq land mostly in its steps.

The alternative: `Realize a change to the system`, if the record keeper takes the product's value to be the reification of the records rather than the records themselves.

### Order, use case by use case (as `rework.org` "Kickstart" orders drafting)

`todo.md` (2026-11-28): retire `Feature records are written in EARS` (change 3) and dissolve the features "as early as possible". Q1 decides whether each change below can supersede a feature that has carriers in a later use case. The order assumes Q1 (a), all of one feature's successors in one change. Under Q1 (b) the groups follow the use cases strictly.

1. **Retire `Feature records are written in EARS`** (change 3, drafted).
2. **`Create a record`** and the spokes its steps name:
   - BR-agreed, BR-standing, BR-falsifiable, BR-search, BR-no-taken-word, BR-term-agreed, BR-one-term;
   - the successor of `Identify a record by the date it was drafted and four random characters` (from change 1; it takes tacr §2, §3, §5);
   - `Record` cited for 0ymh §1 (Q2);
   - the UI record of the agent's reply at step 4, which cites the two citation SG records (so the SG records come here, as spokes of the reply at step 4).

   Dissolves: 0ymh, tacr, d7hq. pbwk and cjkm too, under Q1 (a), which brings the extensions they share in `Supersede a record`, `Retire a record`, `Rename a term` and `Redefine a term` into this change. Drop change 1's feature successor of tacr.
3. **`Answer a question the agent raises`**, whose 4a and 7a reach back into `Create a record`. Spokes: the SG question card, DD Example (Q3) and the reply's UI record. Dissolves: 18sq, st19, 1mkt (the SG records written in 2 already, or here if the record keeper prefers them with the question card).
4. **`Supersede a record`**: new extensions 2d and 5b; BR-section-repoint; `A plan keeps the citations it was written with` cited; the supersedes form (Q3). Dissolves: jtb9, v2mt (with `Retire a record`'s 5b under Q1 (a)).
5. **`Retire a record`**: the status-change reason (Q3). Dissolves: wxwj.
6. **`Rename a term`, `Redefine a term`**. Dissolves: gj2j. This waits on how a rename is made without clarification (`todo.md`, "Open").
7. **`Realize a change to the system`, `Start a project's records from its realization`**: BR-modality, and whatever holds the modality (Q6). Dissolves: 38qf.
8. **jgec**, with the change that abolishes clarification (Q5). `todo.md` holds that change back until after changes 1–3.

Architectural decisions come last (`rework.org`, "Kickstart"). None of the dissolutions needs a new ADR, only the successors of standing ones already in changes 1 and 2.

---

## Questions

### Q1. Can one feature be superseded by successors written in different changes?

We are in `UW-20261014-wewg §2a, §2b: Supersede a record`.
- §2a: a change that falsifies only part of a record gets two successors
- §2b: a change that replaces several records gets one successor

`F-20261027-jtb9 §4, §5: A superseded record refers to its successor`
- §4: a partly falsified record is superseded by two successors
- §5: several replaced records are superseded by one successor

`rework.org` "Change, supersession, citation": a dissolved feature is superseded by the records of other kinds that carry it, each naming it in its `:SUPERSEDES:`. `rework.org` "Kickstart": drafting goes use case by use case.

The situation: a feature with carriers in several use cases cannot be superseded use case by use case. The write rule `supersedes_standing.cypher` refuses a successor of a record that is not Accepted, so every successor must come in the one change that supersedes it.

```
The one where pbwk §4 has homes in two use cases
Rule: A dissolved feature is superseded by the records of other kinds that carry it.
Given F-20261014-pbwk is Accepted
  And its §4 is carried by Create a record §4a and by Supersede a record §3a
  And the record keeper is shown the UC successor of Create a record on 1 December
  And the UC successor of Supersede a record is to come on 8 December
  And the options are:
      (a) both UC successors are written in the 1 December change
      (b) only Create's UC names pbwk; Supersede's UC, on 8 December, names nothing of it
      (c) the service lets a superseded feature be named again by a later successor
When the record keeper agrees to the 1 December change
Then (a) pbwk is superseded by both UCs, and Supersede's UC is drafted out of the use-case order
   | (b) pbwk is superseded by Create's UC alone, and a citation of §4 resting on Supersede a record is repointed on 8 December
   | (c) pbwk is superseded on 1 December, and the 8 December change adds a second supersedes edge to it
```

Question: at the Then, which of (a), (b) or (c)?

### Q2. Can a dissolved feature's section rest on a standing record that does not change?

We are in `UW-20261014-wewg §5: Supersede a record`.
- §5: the agent sets the old record's status and sweeps its citations

`F-20261027-v2mt §1, §2: A sweep repoints or removes citations, and leaves plans as written`
- §1: a supersede repoints each citation to the successor that carries what it meant
- §2: a citation of a section goes to the successor's sections

The situation: some sections are already said by a standing record that the dissolution does not change. 0ymh §1 is said by `UL-20261015-0twc: Record`; jtb9 §3 by `UL-20261015-sc9n: Superseded`; wxwj §2 by `UL-20261015-t5vd: Retired`. That record is no successor, but a citation of the section must go somewhere.

```
The one where 0ymh §1 is already said by Record
Rule: A citation of a superseded record's section moves to the successor's sections that carry what the citing site rests on.
Given F-20261014-0ymh §1 says every record is placed in exactly one category
  And UL-20261015-0twc: Record says "Every record belongs to one category"
  And an eval check cites F-20261014-0ymh §1
  And the options are:
      (a) the sweep repoints the check to Record, which stays as it is and names nothing in its :SUPERSEDES:
      (b) Record gets a successor, word for word, whose :SUPERSEDES: names 0ymh
When 0ymh is superseded by the UC successor of Create a record
Then (a) the check cites UL-20261015-0twc: Record, and 0ymh's successors are the UC alone
   | (b) the check cites Record's successor, and Record is superseded with nothing changed in what it says
```

Question: at the Then, (a) or (b)?

### Q3. Which kind of record holds the form of a record kind?

We are in `UW-20261014-8c8f §3: Create a record`.
- §3: the agent drafts the record in its category's form

`F-20261114-st19 §1, §2, §3, §4, §5: The agent writes an example`
- §1: an example is named "The one where…"
- §2: its outcome is given in its steps alone
- §3: it opens with the state its case starts from
- §4: under a requirement, it gives only what the requirement turns on
- §5: its name is understood without its steps

`F-20261027-jtb9 §2: A superseded record refers to its successor`
- §2: a successor names every record it supersedes

`F-20261015-wxwj §1: A retired record gives its reason`
- §1: a retirement sets the status with the reason in one sentence

`ADR-20261015-p3cx: Feature records are written in EARS` and `ADR-20261015-0v6s: Records are written in org` put form in architectural decisions. `rework.org` says "Record form moves into the service's write rules" and names no record kind.

The situation: the triage's Q5 (fields of a nicknamed piece of data) reads the form of an example as a data description. The records have so far held form in architectural decisions. The write rules realize a form, and are not records.

```
The one where a business rule example puts its outcome in its name
Rule: An example gives its outcome in its Then alone.
Given a business rule "A reserved book cannot be renewed" is drafted
  And one example is named "The one where Ola's renewal is refused"
  And the options are:
      (a) a data description "Example" holds the name, Given/And, When and Then/And, with the check that the name gives no outcome
      (b) an architectural decision "Write each business rule example as a Wynne card" holds it, as p3cx held EARS
      (c) the write rules alone hold it, and no record does
When the agent proposes the rule
Then (a) the service refuses it, citing a violation of DD Example
   | (b) the service refuses it, citing the ADR
   | (c) the service refuses it, citing only the name of a write rule
```

Question: at the Then, which of (a), (b) or (c)?

### Q4. Where does the example of a requirement go when the requirement does not become a business rule?

We are in `UW-20261028-838j §5: Answer a question the agent raises`.
- §5: the agent gives at least one example of the situation

`F-20261114-18sq §1: The agent brings the record keeper at most one situation at a time, as an example played out in steps`
- §1: the agent cites the user workflow the situation is in, with its step or extension; its example is "The one where the agent is unsure of a clarification's intent"

`rework.org` "Shape of the Stone reshape": "An example with no home yet is owed on the step it belongs to, pointing at the feature that will yield its rule."

The situation: 18sq (7), 1mkt (16), st19 (7) and tacr §2 (1) carry examples under requirements that land as steps, SG records, a form record or an ADR. Only a business rule takes examples.

```
The one where 18sq §1's example has no rule to sit under
Rule: A business rule is one rule, then examples that show it.
Given 18sq §1 lands on step 1 of Answer a question the agent raises, which is already there
  And its example "The one where the agent is unsure of a clarification's intent" is the only one
  And the options are:
      (a) the example is dropped with the feature
      (b) the example is owed on step 1, as the Stone digger example is owed on its step
      (c) the example is kept on the SG or DD that takes the requirement, where there is one
When 18sq is superseded
Then (a) no record holds the example
   | (b) step 1 carries an owed example with no rule to yield
   | (c) the SG question card or DD Example carries examples, which no decision yet gives them
```

Question: at the Then, which of (a), (b) or (c)? It may differ by kind.

### Q5. Is `A clarification comes with an assessment of the record's intent` retired or superseded?

We are in `UW-20261014-wewg §1a: Supersede a record` and `UW-20261014-q1yj §2: Clarify a record`.
- Supersede §1a: the record keeper asks for an in-place edit instead
- Clarify §2: the agent assesses whether the record's intent is kept, naming each citation that would read wrong

`F-20261015-jgec §2: A clarification comes with an assessment of the record's intent`
- §2: the agent names each citation that would read wrong after an in-place edit

`F-20261027-v2mt §4: A sweep repoints or removes citations, and leaves plans as written`
- §4: a clarification's new title is carried into every citation

`UL-20261015-wsw6: Falsified sentence`: a sentence that a record change makes untrue.

The situation: with no clarification (`rework.org`; draft `ADR-20261128-zvqv: Every change to a record supersedes it`), five of jgec's six sections fall away. §2 survives as the falsified sentences that `Supersede a record` step 2 finds. `rework.org` supersedes a dissolved feature rather than retiring it. `todo.md` says the clarification change retires three records.

```
The one where only jgec §2 survives
Rule: A dissolved feature is superseded, not retired, by the records of other kinds that carry it.
Given jgec §1, §3, §4, §5 and §6 have no home
  And jgec §2 is carried by step 2 of Supersede a record, which finds every falsified sentence
  And the options are:
      (a) jgec is retired with the clarification change, its reason that every change supersedes
      (b) jgec is superseded by the UC successor of Supersede a record, for §2 alone
When the clarification change is agreed
Then (a) jgec is Retired, and no citation of it is repointed
   | (b) jgec is Superseded, and a citation of §2 goes to Supersede's step 2
```

Question: at the Then, (a) or (b)? And are the three records `todo.md` means `UW-20261014-q1yj: Clarify a record`, `UL-20261015-yr9q: Clarification` and jgec?

### Q6. What holds a project's chosen realization modality?

We are in `UW-20261015-nkb5 §2a: Realize a change to the system`.
- §2a: AGENTS.md names no realization modality; 2a1, the record keeper chooses one, and the agent names it in AGENTS.md

`F-20261015-38qf §2: The record keeper chooses a project's realization modalities`
- §2: the agent names the chosen modality in the project's AGENTS.md

`UL-20261015-jekq: Realization modality`: the form a project's realization takes.

The situation: `rework.org` has AGENTS.md hold "project facts ... such as the realization modality" (2026-11-26), and also says "A project's AGENTS.md says only where its service is" (2026-11-27). The triage's Q1 reads how a realization is built as an architectural decision. The vision says what a realization may be.

```
The one where a new project chooses code
Rule: A realization is made only in a realization modality the record keeper chose.
Given a project's AGENTS.md names its service and no realization modality
  And the record keeper chooses code on 2 December
  And the options are:
      (a) AGENTS.md names code, outside the shipped section, as a project fact
      (b) an architectural decision in the store, "Realize this project in code", holds it
      (c) the project's vision names it
When the agent next reads what modality to realize in
Then (a) it reads AGENTS.md
   | (b) it reads the records through the service
   | (c) it reads the vision
```

Question: at the Then, which of (a), (b) or (c)? And which of the two `rework.org` lines on AGENTS.md stands?

### Q7. Does every record change name the terms whose meaning it moves?

We are in `UW-20261014-8c8f §3: Create a record` and `UW-20261014-wewg §2: Supersede a record`.
- Create §3: the agent drafts the record and finds every sentence it falsifies
- Supersede §2: the agent drafts the successor and finds every sentence the change falsifies

`F-20261014-cjkm §2: Falsified sentences are found with their replacements`
- §2: when the agent drafts a record change, it names every term whose meaning the change moves

`UW-20261014-c2yr §3: Redefine a term`
- §3: the agent names every other term whose meaning the change moves

The situation: cjkm §2 holds for every record change, and only the redefinition has a step for it.

```
The one where a superseded rule moves "due"
Rule: (none yet)
Given the business rule "Interlocks due at a checkpoint are checked before the next cycle" is standing
  And its successor makes an interlock due at every second checkpoint
  And the options are:
      (a) Supersede a record gains an extension: the successor moves a term's meaning, and the agent names it
      (b) only Redefine a term names moved terms; the supersede is shown with its falsified sentences alone
When the agent shows the successor on 3 December
Then (a) the record keeper sees "due" named as a term whose meaning moves
   | (b) the record keeper sees only the sentences that use "due" and are falsified
```

Question: at the Then, (a) or (b)?

### Q8. Does the sweep repoint a knowledge-base entry's account of a past run?

We are in `UW-20261014-wewg §5: Supersede a record`.
- §5: the agent sweeps the old record's citations

`F-20261027-v2mt §1, §5: A sweep repoints or removes citations, and leaves plans as written`
- §1: every citation outside a plan is repointed
- §5: no word or citation in a plan is changed

`ADR-20261015-engp: A plan keeps the citations it was written with` names plans alone.

The situation: `docs/knowledge-base/improving-skill-text-against-an-eval.org` (lines 182, 183, 561, 577, 584, 593, 604) tells of eval runs made against these features. Repointed, it would tell of runs made against records that did not exist then.

```
The one where the knowledge base tells of the 2026-10-27 run
Rule: A citation of a superseded record's section moves to the successor's sections that carry what the citing site rests on.
Given the entry says the run of 2026-10-27 changed F-20261027-jtb9 and F-20261027-v2mt
  And jtb9 dissolves into the UC successor of Supersede a record
  And the options are:
      (a) the entry is repointed, as any citation outside a plan
      (b) the entry is left as written, as a plan is
When jtb9 is superseded
Then (a) the entry says the 2026-10-27 run changed the UC successor
   | (b) the entry still says it changed jtb9, and its reader follows jtb9's status to its successor
```

Question: at the Then, (a) or (b)?
