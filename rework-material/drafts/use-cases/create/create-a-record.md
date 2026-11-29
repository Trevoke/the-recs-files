# Create a record, brought into the new shape (drafts for the record keeper)

Nothing here is a record change. Nothing is proposed, nothing under `docs/` is edited. Titles of new records are candidates, and so is every wording a record keeper reads (each "Say '…'" in the UI records is agreed, 2026-11-28). Identifiers were drawn at random and checked against `docs/`, `rework-material/` and `rework.org`: none is used.

Redrafted 2026-11-28, at the record keeper's word that the use case format was "too verbose, not hitting the correct mix of concision and expressiveness", against the published examples in the knowledge base:
- use cases: `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`
- business rules: `Published business rules are one short sentence in the domain's words, and their examples sit either side of the rule`
- the new UL record: `Published glossary entries name the kind a term is and what sets it apart, and keep usage and behaviour out`
- UI records: `Published UI specifications tie each presentation to the situation it serves and give its words as a template with an example`, with `Published style guide entries state one rule under a headword in a sentence or two with an example` for the wording
- `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct` was redrafted against the ADR entries in the commit before this one; only one of its edges changes here.

Files:
- `create-a-record.json`: the 17 records as one change, in the form `service/lib/recs_service/change.ex` accepts. It passes `check form` against the records database as it now stands (see "Dry run").

How to read this file, top to bottom: the change; what this redraft changed, with word counts and what was dropped and where it lives now; vision reach; the records in full; the ADR; the choices of form, each marked settled or open; findings; what the change dissolves; the invalidated sentences; the dry run; what is settled; what is open.

Rests on the accepted changes:
- Change 1, accepted 2026-11-28 at stamp 2026-11-28T20:28:52.794120530Z (`rework-material/drafts/change-1-records-in-relate.json`): `ADR-20261128-0x9q: Store the graph of the records in a Relate database` (the records live in the records database, so step 6 proposes to it), `ADR-20261128-dpfk: Manage concurrent access to the records through a service we ship` (every record change a client sends passes through the service, as one transaction, checked against the records as they stand when it is applied) and `ADR-20261128-dwfj: Hold the write rules in the records service` (the write rules refuse at `Create a record §6b` and `Agree to a record change §4a`).
- Change 2, accepted 2026-11-28 at stamp 2026-11-28T21:03:21.902715029Z (`rework-material/drafts/change-2-history-in-the-graph.json`): `ADR-20261128-zvqv: Every change to an accepted record supersedes it` (so "write the replacements" becomes "a successor for each record that holds an invalidated sentence") and `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` (the change is accepted under one stamp, `Agree to a record change §4`). A proposed record is revised (`rework.org`, line 58).
- Change 3, done 2026-11-28 at stamp 2026-11-28T21:08:24.606156560Z: `ADR-20261015-p3cx: Feature records are written in EARS` is Retired. No record of this change cites it.
- `UL-20261128-x9mt: Abandoned`, accepted 2026-11-28 at stamp 2026-11-28T18:19:06.693174722Z, supersedes `UL-20261015-fdb5: Rejected`.
- `BR-20261128-wppm: One status change per record per record change`, with `BR-20261128-xzqx: Only a proposed or an accepted record changes status` as the rule it rests on, carries the sentence change 2 cut from `qd7w` ("a proposal in a change of its own, before the change that accepts or rejects it"). `BR-20261128-bz1d: A successor replaces only a standing record` is realized by `supersedes_standing.cypher`, not cut from change 2.

## The change

| Record | Kind | Supersedes |
|---|---|---|
| `UC-20261128-gbqx: Create a record` | UC | `UW-20261014-8c8f`, `F-20261014-0ymh`, `F-20261015-d7hq`, `F-20261026-tacr` |
| `UC-20261128-4wsa: Agree to a record change` | UC | `F-20261014-pbwk`, `F-20261026-tacr` |
| `BR-20261128-4gs6: The record keeper's agreement makes a record change stand` | BR | `F-20261014-pbwk` |
| `BR-20261128-5hxk: Only standing records count in a decision` | BR | `F-20261014-pbwk` |
| `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence` | BR | none (`F-20261014-cjkm` held back, see "What it dissolves") |
| `BR-20261128-bz1d: A successor replaces only a standing record` | BR | none (realized by `supersedes_standing.cypher`) |
| `BR-20261128-2j6n: No citation joins a missing record or section` | BR | none (`referenced_record_exists`, `cited_section_exists`, `citing_part_exists`) |
| `BR-20261128-xzqx: Only a proposed or an accepted record changes status` | BR | none (`status_move.cypher`) |
| `BR-20261128-wppm: One status change per record per record change` | BR | none (`one_status_change_per_change.cypher`) |
| `BR-20261128-45v1: Defined words are not offered as candidates` | BR | `F-20261015-d7hq` |
| `BR-20261128-a7j8: New terms wait for the record keeper's agreement` | BR | `F-20261015-d7hq` |
| `BR-20261128-qmrt: A concept goes by one term` | BR | `F-20261015-d7hq` |
| `UI-20261128-5qtt: The reply that shows a proposed record change` | UI | none |
| `UI-20261128-ekje: The reply that tells the record keeper why a write rule refused a change` | UI | none |
| `UI-20261128-63jj: The reply that tells the record keeper a record no longer stands` (new) | UI | none |
| `UL-20261128-h0vf: Recs files` (new) | UL | none |
| `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct` | ADR | none |

No SG, DD, IO or PERF record is drafted:
- SG: the UI records cite `F-20261028-1mkt: The agent cites a record`, which stands; its dissolution into SG records belongs to `Answer a question the agent raises`.
- DD: the form of each category (step 4, var 4) is the map's Q3, still open.
- IO: the service's answer to recs-db crosses no boundary of the scope (both are inside the recs files), and the record keeper reads the UI record's reply, not the wire format.
- PERF: no target is given.

## What this redraft changed

### Word counts (each use case's text, split on whitespace)

| Use case | Before | After | After, without the new Business rules field | Steps and extensions, before | Steps and extensions, after |
|---|---|---|---|---|---|
| `Create a record` | 799 | 558 | 453 | 522 | 296 |
| `Agree to a record change` | 447 | 254 | 208 | 278 | 174 |

The Business rules field is new: it carries, by full record name, the rules the steps used to cite inline, so some of the words moved rather than went.

### Use cases, against the use case entry

- **Scope** reads `The recs files` in both (`rework.org` line 49), with no parts list and no "(black-box)". The black-box rule stays a rule of how steps are written: every system step's subject is "the recs files".
- **Level** is one word: `User goal`, `Subfunction`. Whether `Agree to a record change` is a subfunction is under Open.
- **Stakeholders and interests**, Create: one line per interest, "Record keeper – wants …", the one stakeholder of `rework.org` line 47 (a team, a teammate being a record keeper). Old i1 and i2 merged into i1; old i3 and i4 dropped (they restated the form of a record); old i5 is i2, cut to one clause with its substance kept. Agree, a subfunction, has none.
- **Guarantees**, Create: one clause of plain fact each, no citation. Agree has none.
- **Precondition**, Agree: "Every record of the change is proposed.", the world rather than who made it so. Create has none.
- **Trigger**: dropped from both. Create's said what its step 1 says; Agree's described being called, which is now its **Used by** line.
- **Steps**: one clause each, subject first, no rule title and no "as … allows" or "as … bounds them". Create's old step 2 (place, and validate) and step 3 (draft, and find the invalidated sentences) are each two steps now, so Create has seven: Cockburn's version 4 separates a validation from an action. Each sub use case is the step's verb phrase, underlined: "The record keeper _agrees to the record change_." (step 7) and "the record keeper _supersedes that record_" (3a). Agree's last step is the action, "The recs files accept the change whole.", not a restatement of a guarantee.
- **Extensions**: conditions are short phrases of what was detected ("A record the change supersedes no longer stands", "A write rule refuses the proposal"). Handling of one action sits after the colon (Create 3a, 4b, 7a, 7b; Agree 2a, 2b); handling a UI record presents keeps its keyed step (Create 6a1, 6b1; Agree 3a1, 3b1, 4a1). Endings: "continue at N", "back to N", "the use case ends", "the use case fails".
- **Roll-up**: Create no longer mirrors Agree exit by exit ("(Agree to a record change ends at its 2b)" and its siblings are gone). It keeps the decline, which ends Create, and one condition for the recs files refusing the change, which sends the work back to drafting.
- **Business rules field**: each use case ends with one, keyed by the step (or the guarantee) that needs each rule, in the record's order. Every CITES edge from a step to a business rule is kept in the `.json`: the inline text went, the graph link stays.
- **Keys** stay Cockburn's as written (`rework.org` line 61): 2a, 2a1, var 4.

### Dropped, and where it lives now

| Dropped | Where it lives now |
|---|---|
| Create's trigger, "The record keeper asks the recs files to record something about the system." | `Create a record §1` says the same. |
| Agree's trigger, "A use case that has proposed a record change reaches the step that names this one." | Agree's Used by line, and the CALLS edge from `Create a record §7`. |
| Create i3, "the record states one truth, under a title that states its substance, in the category its kind calls for." | `UL-20261015-0twc: Record` ("A short statement of one truth about a system, with an identifier and a title that states its substance. Every record belongs to one category."), and `Create a record §2` (placing it in a category). |
| Create i4, "the truth it states is held in one record, never in a second beside one that already decides it." | `Create a record §3, §3a` (validating that no standing record already decides it, and superseding the one that does), and `rework.org` line 150 ("A record does not restate what another decides"). |
| Agree i1, "they agree to the change as it stands in the records, with every sentence it invalidates in front of them." | `Agree to a record change §1`, and `UI-20261128-5qtt: The reply that shows a proposed record change`. Create i1 is the want. |
| Agree i2, "the change stands whole or not at all, at one point in time." | `Agree to a record change §4` ("accept the change whole"), `ADR-20261128-dpfk` §Consequences ("A record change is written whole or not at all") and `ADR-20261128-qd7w` §Decision (one stamp). |
| Agree i3, "an agreement given against records that have since changed does not stand." | Create i2, and `Agree to a record change §3, §3a`. |
| Agree's minimal guarantee, "Every exit holds `BR-20261128-4gs6`…" | The Business rules field of `Agree to a record change`, at §4; the record keeper's want is Create i1. |
| Agree's success guarantee, "Every proposed record of the change is accepted, and every record it supersedes is superseded, in one change." | `Agree to a record change §4` ("accept the change whole") and Create's success guarantee. The step no longer says "superseded", so its USES edge to `UL-20261015-sc9n: Superseded` goes. |
| Create 4a, "The identifier drawn for a record is already taken: The recs files draw another …; back to 4." (dropped as a condition the record keeper never sees and need not act on: Cockburn's "Exclude any condition that does not require the system to react") | The redraw is `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` §Consequences; the check is the service's `identifier_unique` write rule. A taken identifier the recs files do not redraw before proposing now reaches the record keeper as `Create a record §6b`. The step's CITES edge to `77gd` §Consequences goes with it. |
| Create 5b, 5c, each mirroring one failure exit of Agree (its 3a and 4a) | Rolled up into `Create a record §7b` ("The recs files refuse the change: back to 4."). Each cause is told at Agree's own step, `Agree to a record change §3a1, §4a1`, by its UI record. |
| The inline rule titles ("as `BR-…-h8h7` bounds them", "as `BR-…-a7j8` requires", "as `BR-…-4gs6` allows", the three rules in Create 4c1, the two in Agree 4a1) | The Business rules field of each use case; the CITES edges from the same steps. |
| "(to confirm)" after Agree's level | Open, below. |
| Each BR's `rule` field | The `Rule:` line of its text, which `rework.org` line 37 names; `rework.org` has no `rule` field. |
| `BR-20261128-qmrt`'s one example ("it says 'record keeper', and no other word for them") | Nothing: it restated the rule. The rule is clear on its face (see the record). |

### Business rules, against the business rule entry

- `rework.org` line 37 names a business rule's `Rule:` line, "under its title"; it says nothing of a `rule` field. The field held the same sentence as the line and as the title, so it is dropped from every business rule: the text's `Rule:` line is the one place the rule is stated.
- Each title is now a headline in other words than the rule (Ambler's short name beside the exact statement): `A successor replaces only a standing record` over "Only a standing record is superseded."
- Each rule with examples has at least one case the rule lets through beside the one it refuses or excludes, and they are numbered allowed first.
- The dates and times no rule turns on are gone (`4gs6`, `5hxk`, `xzqx`, `a7j8`); `bz1d` keeps the order of two acceptances in words ("accepted first", "has since been accepted"), the only time it turns on.
- Each example has one `When`, an action.
- Rule and example share their words: `5hxk`'s examples are about "a decision" now, not "her plan"; `wppm` says "status change in a record change", not "status change in a change"; `2j6n`'s rule now names both ends a citation joins, so its example of a citing step that does not exist is in the rule's words.
- One domain: every example acts on a record of this project (the architectural decision "Serve the records service over HTTP", the user workflow "Rename a term", the term "Abandoned"), not on a library rule.
- `45v1` is stated positively ("is a word the ubiquitous language does not yet define"), which keeps its meaning. `h8h7` keeps its exclusion: stated positively it would name the text a record change does invalidate, which no record settles (Open).

### UI records, against the UI entry

- Each presents a list of keys with the condition each key is, in words, beside it.
- Each gives its wording as a template with slots, "Say '…'", and ends with one filled-in example. Every template is agreed (record keeper, 2026-11-28).
- `UI-20261128-5qtt: The reply that shows a proposed record change` now opens by saying what the change proposes and no more (it no longer cites `BR-20261128-4gs6: The record keeper's agreement makes a record change stand`, which rested on the sentence "Nothing of it stands until you agree.", dropped at your word), gives the mark for a candidate ('(candidate)'), says what shows where the change invalidates no sentence, and says what differs when the change is shown again at `Agree to a record change §3b1`.
- The old `ekje` merged two situations. It is split: `UI-20261128-ekje: The reply that tells the record keeper why a write rule refused a change` keeps the write rules (`Create a record §6b1`, `Agree to a record change §4a1`); `UI-20261128-63jj: The reply that tells the record keeper a record no longer stands` is new, for another record keeper's change that took a record out of standing (`Create a record §6a1`, `Agree to a record change §3a1`). Both say where the work goes back to when Agree ends in failure: the calling use case's step.

### `Recs files`, against the glossary entry and the UL records

- The candidate, "The skills, recs-db and the records service that a project keeps its records with.", opens on a list of members and no genus. The entry's shared form opens every definition on a genus that is a noun phrase, and its one definition by members, PostgreSQL's "Relation", names the genus before the members; Kubernetes's "Cluster" opens "A set of worker machines". So it reads "The set of the skills, recs-db and the records service that a project keeps its records with.": "set" is the genus (the vision's own word, "a set of skills"), the members and "that a project keeps its records with" the difference. Nothing else changes.
- Against the UL records: no UL record defines "recs-db", "records service" or "skill"; `UL-20261015-0twc: Record` is the one term it uses, and it draws a USES edge to it. `UL-20261015-3h0t: Agent` ("The model that the recs files instruct, …") uses "the recs files" in this sense, and still holds.
- The use cases' scope is a field, and a field cannot be the `from` of an edge; so each use case draws its USES edge to `Recs files` from the record as a whole.

## Vision reach

| Interest | Vision line it reaches |
|---|---|
| Create i1 | `docs/vision.org:15-16` "Records change only at the record keeper's direction."; `:4-5` "keep the truth of a system in records"; `:20-21` "The records are the truth for the system" |
| Create i2 | `docs/vision.org:14-15` "the person or team whose job is to manage a project's records" |

`Agree to a record change` has no interests of its own (a subfunction); it reaches the vision through `Create a record §7`, which names it, and so through Create i1 and i2. Every business rule, UI record and the ADR reaches an interest through a step or extension that cites it (the ADR cites `Create a record §2, §4, §5`). `Recs files` reaches it through the scope of both use cases.

## The records, in full

### `UC-20261128-gbqx: Create a record` (UC)

Supersedes: UW-20261014-8c8f, F-20261014-0ymh, F-20261015-d7hq, F-20261026-tacr

Fields: actor = Record keeper; scope = The recs files; level = User goal; minimal_guarantee = Whatever the outcome, the standing records are exactly those the record keepers agreed to.; success_guarantee = The record stands, with a successor standing for each record that held a sentence it invalidates.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
The record stands, with a successor standing for each record that held a sentence it invalidates.

** Stakeholders and interests
- i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.

** Main success scenario
1. The record keeper tells the recs files what is to be recorded.
2. The recs files place it in a category by the placement tests.
3. The recs files validate that no standing record already decides it.
4. The recs files draft the record in its category's form.
5. The recs files find each sentence it invalidates, with the wording that replaces it.
6. The recs files propose the record, with a successor for each record that holds an invalidated sentence.
7. The record keeper _agrees to the record change_.

** Extensions
2a. The placement tests do not settle the category:
    2a1. The recs files show the record keeper what each test found.
    2a2. The record keeper picks the category; continue at 3.
3a. A standing record already decides it: the record keeper _supersedes that record_; the use case ends.
4a. The record needs a term the ubiquitous language does not define:
    4a1. The recs files offer candidate words, built from terms the ubiquitous language already defines.
    4a2. The record keeper agrees to one.
    4a3. The recs files draft its ubiquitous language record into the record change; continue at 4.
4b. The record is a data description whose Lean does not compile: the recs files show the record keeper each record that does not compile; back to 4.
6a. A record the change supersedes no longer stands:
    6a1. The recs files refuse the proposal, naming the record and the change that took it out of standing; back to 4.
6b. A write rule refuses the proposal:
    6b1. The recs files tell the record keeper each rule that refused it and what it found; back to 4.
7a. The record keeper declines: the use case fails.
7b. The recs files refuse the change: back to 4.

** Technology and data variations
var 4. The record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form.

** Business rules
- Minimal guarantee: `BR-20261128-4gs6: The record keeper's agreement makes a record change stand`
- 5: `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence`
- 4a1: `BR-20261128-45v1: Defined words are not offered as candidates`; `BR-20261128-qmrt: A concept goes by one term`
- 4a2: `BR-20261128-a7j8: New terms wait for the record keeper's agreement`
- 6a1: `BR-20261128-bz1d: A successor replaces only a standing record`
- 6b1: `BR-20261128-2j6n: No citation joins a missing record or section`; `BR-20261128-xzqx: Only a proposed or an accepted record changes status`; `BR-20261128-wppm: One status change per record per record change`
```

Edges: 1 uses UL-20261015-5dhq; 2 uses UL-20261015-3avc; 2 uses UL-20261015-es61; 3 uses UL-20261015-b7wy; 4 uses UL-20261015-0twc; 4 uses UL-20261015-3avc; 5 uses UL-20261128-yyb8; 5 cites BR-20261128-h8h7; 6 uses UL-20261015-qzvs; 6 uses UL-20261015-5wrg; 6 uses UL-20261128-yyb8; 7 calls UC-20261128-4wsa; 7 uses UL-20261015-5dhq; 7 uses UL-20261015-4pyj; 2a uses UL-20261015-es61; 2a2 uses UL-20261015-3avc; 3a uses UL-20261015-b7wy; 3a calls UW-20261014-wewg; 4a uses UL-20261015-jvrn; 4a1 cites BR-20261128-45v1; 4a1 cites BR-20261128-qmrt; 4a2 cites BR-20261128-a7j8; 4a3 uses UL-20261015-4pyj; 6a uses UL-20261015-b7wy; 6a1 cites BR-20261128-bz1d; 6b1 cites BR-20261128-2j6n; 6b1 cites BR-20261128-xzqx; 6b1 cites BR-20261128-wppm; (record) cites BR-20261128-4gs6; (record) uses UL-20261128-h0vf

### `UC-20261128-4wsa: Agree to a record change` (UC)

Supersedes: F-20261014-pbwk, F-20261026-tacr

Fields: actor = Record keeper; scope = The recs files; level = Subfunction; used_by = UC-20261128-gbqx §7: Create a record; precondition = Every record of the change is proposed.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Used by
`UC-20261128-gbqx §7: Create a record`

** Precondition
Every record of the change is proposed.

** Main success scenario
1. The recs files show the record keeper every proposed record of the change, with each invalidated sentence and its replacement.
2. The record keeper agrees.
3. The recs files validate the change against the records as they now stand.
4. The recs files accept the change whole.

** Extensions
2a. The record keeper rewords the draft: the recs files revise the proposed records as reworded; back to 1.
2b. The record keeper declines: the recs files mark every proposed record of the change Abandoned; the use case fails.
3a. A record the change supersedes no longer stands:
    3a1. The recs files refuse the change, naming the record and the change that took it out of standing; the use case fails.
3b. A sentence the change invalidates was not shown at 1:
    3b1. The recs files propose a successor that holds its replacement; back to 1.
4a. A write rule refuses the acceptance:
    4a1. The recs files tell the record keeper each rule that refused it and what it found; the use case fails.

** Business rules
- 4: `BR-20261128-4gs6: The record keeper's agreement makes a record change stand`
- 3a1: `BR-20261128-bz1d: A successor replaces only a standing record`
- 4a1: `BR-20261128-xzqx: Only a proposed or an accepted record changes status`; `BR-20261128-wppm: One status change per record per record change`
```

Edges: 1 uses UL-20261015-qzvs; 1 uses UL-20261128-yyb8; 1 uses UL-20261015-5dhq; 3 uses UL-20261015-4pyj; 4 uses UL-20261015-x3nr; 4 uses UL-20261015-4pyj; 4 cites BR-20261128-4gs6; 4 cites ADR-20261128-qd7w §Decision; 2a uses UL-20261015-qzvs; 2b uses UL-20261128-x9mt; 3a uses UL-20261015-b7wy; 3a1 cites BR-20261128-bz1d; 3b uses UL-20261128-yyb8; 3b1 uses UL-20261015-5wrg; 4a1 cites BR-20261128-xzqx; 4a1 cites BR-20261128-wppm; (record) cites UC-20261128-gbqx §7; (record) uses UL-20261128-h0vf

### `BR-20261128-4gs6: The record keeper's agreement makes a record change stand` (BR)

Supersedes: F-20261014-pbwk

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: A record change stands only once the record keeper agrees to it.

1. The one where Ola agrees
Given Ola's record change proposes a successor to "Serve the records service over HTTP"
When Ola agrees to the record change
Then the successor stands
  And "Serve the records service over HTTP" is superseded

2. The one where Ola declines
Given Ola's record change proposes a successor to "Serve the records service over HTTP"
When Ola declines the record change
Then the successor is abandoned
  And "Serve the records service over HTTP" stands as it stood
```

Edges: (record) uses UL-20261015-4pyj; (record) uses UL-20261015-5dhq; (record) uses UL-20261015-5wrg; (record) uses UL-20261128-x9mt

### `BR-20261128-5hxk: Only standing records count in a decision` (BR)

Supersedes: F-20261014-pbwk

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: A decision rests on standing records alone.

1. The one where the record stands
Given the architectural decision "Serve the records service over HTTP" stands
When Mara decides how recs-db reaches the service
Then the decision rests on "Serve the records service over HTTP"

2. The one where the record is only proposed
Given the architectural decision "Serve the records service over MCP" is proposed
When Mara decides how recs-db reaches the service
Then the decision does not rest on "Serve the records service over MCP"
```

Edges: (record) uses UL-20261015-b7wy; (record) uses UL-20261015-qzvs

### `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence` (BR)

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: No sentence in a withdrawn or abandoned record, or in a plan, is invalidated by a record change.

1. The one where a standing record says rejected
Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then the sentence of "Supersede a record" is invalidated by the record change

2. The one where a withdrawn record says rejected
Given the withdrawn architectural decision "A record change is one commit of its own" reads "before the one that accepts or rejects it"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then its sentence is not invalidated by the record change

3. The one where an abandoned record says rejected
Given an abandoned business rule reads "A declined proposal is rejected"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then its sentence is not invalidated by the record change

4. The one where a plan says rejected
Given a plan reads "mark the declined proposal rejected"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then the plan's sentence is not invalidated by the record change
```

Edges: (record) uses UL-20261128-yyb8; (record) uses UL-20261015-agvt; (record) uses UL-20261128-x9mt; (record) uses UL-20261015-4pyj; (record) uses UL-20261015-b7wy

### `BR-20261128-bz1d: A successor replaces only a standing record` (BR)

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: Only a standing record is superseded.

1. The one where the record stands
Given the architectural decision "Serve the records service over HTTP" stands
  And Ola has proposed a successor to it
When Ola agrees to her record change
Then "Serve the records service over HTTP" is superseded

2. The one where Mara's successor is accepted first
Given "Serve the records service over HTTP" is superseded by Mara's successor
When Ola proposes her own successor to it
Then the recs files refuse the proposal, naming Mara's successor

3. The one where Mara's successor is accepted before Ola agrees
Given Ola has proposed a successor to "Serve the records service over HTTP"
  And Mara's successor to it has since been accepted
When Ola agrees to her record change
Then the recs files refuse to accept it, naming Mara's successor

4. The one where the record is only proposed
Given the architectural decision "Serve the records service over MCP" is proposed
When Ola proposes a successor to it
Then the recs files refuse the proposal
```

Edges: (record) uses UL-20261015-b7wy; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-qzvs; 2 cites UI-20261128-63jj; 3 cites UI-20261128-63jj; 4 cites UI-20261128-ekje

### `BR-20261128-2j6n: No citation joins a missing record or section` (BR)

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: A citation joins only sections and records that exist.

1. The one where the cited step exists
Given the user workflow "Rename a term" has steps 1 to 6
When Ola proposes a UI record that cites its step 5
Then the recs files propose it

2. The one where the cited step does not exist
Given the user workflow "Rename a term" has steps 1 to 6
When Ola proposes a UI record that cites its step 7
Then the recs files refuse the proposal, naming step 7

3. The one where the cited record was never written
Given no record BR-20261202-zz9q exists
When Ola proposes a use case that cites BR-20261202-zz9q
Then the recs files refuse the proposal, naming BR-20261202-zz9q

4. The one where the citing step does not exist
Given Ola's use case has steps 1 to 5
When Ola proposes it with a citation from its step 7
Then the recs files refuse the proposal, naming step 7
```

Edges: (record) uses UL-20261015-aycy; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-0twc; 2 cites UI-20261128-ekje; 3 cites UI-20261128-ekje; 4 cites UI-20261128-ekje

### `BR-20261128-xzqx: Only a proposed or an accepted record changes status` (BR)

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired.

1. The one where a proposed record is accepted
Given the architectural decision "Serve the records service over MCP" is Proposed
When Ola accepts it
Then its status moves to Accepted

2. The one where an abandoned record is accepted
Given "Serve the records service over MCP" is Abandoned
When Ola accepts it
Then the recs files refuse the move

3. The one where an accepted record is retired
Given the architectural decision "Serve the records service over HTTP" is Accepted
When Ola retires it
Then its status moves to Retired

4. The one where a proposed record is retired
Given "Serve the records service over MCP" is Proposed
When Ola retires it
Then the recs files refuse the move
```

Edges: (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; (record) uses UL-20261128-x9mt; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-t5vd; 2 cites UI-20261128-ekje; 4 cites UI-20261128-ekje

### `BR-20261128-wppm: One status change per record per record change` (BR)

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: A record takes at most one status change in a record change.

1. The one where Ola accepts in a later record change
Given Ola proposed "Serve the records service over MCP" in one record change
When Ola accepts it in a later record change
Then it takes its status change to Accepted

2. The one where Ola proposes and accepts at once
Given no record "Serve the records service over MCP" exists
When Ola proposes it and accepts it in one record change
Then the recs files refuse the record change
```

Edges: (record) uses UL-20261015-4pyj; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; 2 cites UI-20261128-ekje

### `BR-20261128-45v1: Defined words are not offered as candidates` (BR)

Supersedes: F-20261015-d7hq

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: A candidate for a new term is a word the ubiquitous language does not yet define.

1. The one where the word is not yet defined
Given the ubiquitous language defines "Record" and not "record history"
  And Ola's record needs a word for the history of one record's status
When the recs files offer candidate words
Then "record history" can be among them

2. The one where the word is already defined
Given the ubiquitous language defines "Projection"
  And Ola's record needs a word for the history of one record's status
When the recs files offer candidate words
Then "projection" is not among them
```

Edges: (record) uses UL-20261015-jvrn

### `BR-20261128-a7j8: New terms wait for the record keeper's agreement` (BR)

Supersedes: F-20261015-d7hq

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: A new term enters a record only once the record keeper agrees to it.

1. The one where Ola agrees to a word
Given the recs files offered "record history" and "status log" for the history of one record's status
  And Ola agreed to "record history"
When the recs files draft the record
Then "record history" enters the record

2. The one where Ola has not answered
Given the recs files offered "record history" and "status log" for the history of one record's status
  And Ola has not answered
When the recs files draft the record
Then neither word enters the record
```

Edges: (record) uses UL-20261015-jvrn; (record) uses UL-20261015-5dhq; (record) uses UL-20261015-0twc

### `BR-20261128-qmrt: A concept goes by one term` (BR)

Supersedes: F-20261015-d7hq

Fields: none (the `rule` field is dropped; the `Rule:` line is the rule).

```
Rule: Each concept has one term and no synonym.
```

Edges: (record) uses UL-20261015-jvrn

No examples: the rule is clear on its face, the kind Wynne and the Shouty script let stand alone; its old example restated it.

### `UI-20261128-5qtt: The reply that shows a proposed record change` (UI)

~~~~
Presents `UC-20261128-4wsa §1, §3b1: Agree to a record change`:
- §1: the change is shown for the record keeper's agreement
- §3b1: the change is shown again, with a successor added for an invalidated sentence that was not shown

When the change is shown for agreement (§1), the reply:
- opens by saying what the change proposes. Say 'This change proposes [number of records].'
- gives each proposed record by its record name, then its text exactly as the records database holds it, in a code block;
- then, under 'Invalidated sentences', gives each invalidated sentence: the citation of its record, the sentence quoted exactly in a code block, the wording that replaces it in a code block, and the record name of the successor that holds it;
- where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records'
- marks a title or a word not yet agreed by '(candidate)' after it;
- ends by asking for the record keeper's answer. Say 'Agree, reword or decline?'

When the change is shown again with a successor added (§3b1), the reply opens instead by naming the sentence that was not shown and the successor added for it, and marks that successor '(added)' after its record name; the rest is as at §1. Say 'This change also invalidates a sentence of [citation of its record], which was not shown before. [record name of the successor] is added to hold its replacement.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at §1, for a change of one record that invalidates no sentence:

    This change proposes one record.

    `BR-20261203-k7qd: A retired record names why it no longer holds` (candidate)
    ```
    Rule: A record is retired only with the reason it no longer holds.
    ```

    This change does not invalidate standing records

    Agree, reword or decline?
~~~~

Edges: (record) cites UC-20261128-4wsa §1, §3b1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261128-yyb8; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy; (record) uses UL-20261015-qzvs

Agreed (record keeper, 2026-11-28): the wording of `This change proposes [number of records].`, `This change does not invalidate standing records`, `Agree, reword or decline?` and the §3b1 line, and the marks '(candidate)' and '(added)'.

### `UI-20261128-ekje: The reply that tells the record keeper why a write rule refused a change` (UI)

```
Presents `UC-20261128-gbqx §6b1: Create a record` and `UC-20261128-4wsa §4a1: Agree to a record change`:
- `Create a record §6b1`: a write rule refuses the proposal
- `Agree to a record change §4a1`: a write rule refuses the acceptance

The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.

It then says what became of the change, and ends with the step the work goes back to, by its citation; at `Agree to a record change §4a1` that step is the calling use case's. At `Create a record §6b1`, say 'The records are as they were. Back to [citation of the step].' At `Agree to a record change §4a1`, say 'The change is left as it was proposed. Back to [citation of the step].'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Create a record §6b1`, for one rule and one finding:

    `BR-20261128-2j6n: No citation joins a missing record or section` refuses this change:
    - `UI-20261203-r7tw: The reply that lists a term's uses` cites `UW-20261014-svb1 §7: Rename a term`, which has no step 7.

    The records are as they were. Back to `UC-20261128-gbqx §4: Create a record`.
```

Edges: (record) cites UC-20261128-gbqx §4, §6b1; (record) cites UC-20261128-4wsa §4a1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy

Agreed (record keeper, 2026-11-28): every "Say '…'" line above.

### `UI-20261128-63jj: The reply that tells the record keeper a record no longer stands` (UI)

```
Presents `UC-20261128-gbqx §6a1: Create a record` and `UC-20261128-4wsa §3a1: Agree to a record change`:
- `Create a record §6a1`: a record the proposal supersedes no longer stands
- `Agree to a record change §3a1`: a record the change supersedes no longer stands when the record keeper has agreed

The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its stamp, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [stamp].' or, for a retired record, '[record name] was retired in the change of [stamp].' At `Create a record §6a1`, then say 'The records are as they were.' At `Agree to a record change §3a1`, then say 'Your change is left as it was proposed.'

Both end with the step the work goes back to, by its citation; at `Agree to a record change §3a1` that step is the calling use case's. Say 'Back to [citation of the step].'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Create a record §6a1`:

    `ADR-20261128-jkhk: Serve the records service over HTTP` was superseded by `ADR-20261203-m3vt: Serve the records service over HTTP and MCP` in the change of 2026-12-03T09:58:01.204117350Z. The records are as they were.

    Back to `UC-20261128-gbqx §4: Create a record`.
```

Edges: (record) cites UC-20261128-gbqx §4, §6a1; (record) cites UC-20261128-4wsa §3a1; (record) cites BR-20261128-bz1d; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-t5vd

Agreed (record keeper, 2026-11-28): every "Say '…'" line above.

### `UL-20261128-h0vf: Recs files` (UL)

```
The set of the skills, recs-db and the records service that a project keeps its records with.
```

Edges: (record) uses UL-20261015-0twc

Your candidate was "The skills, recs-db and the records service that a project keeps its records with."; "The set of" adds the genus the glossary entry's shared form opens on (see "What this redraft changed").

### `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct` (ADR)

Redrafted 2026-11-28 against the published examples, as changes 1 and 2 were (`git show c154e57`, `704345a`; knowledge base, `Published ADRs state the forces a decision answers, the one choice made, and what that choice brings` and `ADR guidance gives the context the forces, the decision one active choice, and the consequences all that follows`).

Modelled on: Arachne 003, "Datomic-based Configuration": the needs stated first as facts, then each option set beside them and described by what it does to them, the choice in one sentence. GOV.UK 0019, "Centralise MySQL Databases", for the risk stated plainly and said to be accepted.

```org
* ADR-20261128-6w7y Act through an LLM agent that the skills instruct
** Context
The record keeper directs record changes in their own words and agrees to
each before it stands, and may reword a draft, ask a question back, or
decline. A record change needs judgement over prose: placing a record in its
category by the placement tests, drafting it in its category's form, and
finding every sentence it invalidates across the records. The write rules,
held in the service, check a record change's form, not that judgement. The
use cases name the recs files as the system, and nothing inside them that
does the work.

The record keeper could write each record change by hand and send it to the
service: every placement, draft and search for invalidated sentences is then
theirs, done by reading the records. A program could send a language model
prompts fixed in its code, one step after another: it asks the record keeper
what its steps ask, in their order, has no step for a reply its steps did not
foresee, and changes only with a change to the program. An LLM agent that the
skills instruct works in conversation with the record keeper, in the harness
they run it in: it reads and writes prose, follows instructions written as
prose, runs recs-db's commands, and holds only what fits its context window,
and what it does with one instruction varies from run to run.
** Decision
We will have the recs files act through an LLM agent that the skills
instruct.
** Consequences
The record keeper directs and agrees in conversation, in their own words,
and the agent places, drafts and finds the invalidated sentences that the
record keeper reads before agreeing. The agent sends record changes, and asks
for the records, through recs-db's commands, and the write rules refuse what
it sends that breaks them, whatever it read. A misplaced record, or a
invalidated sentence it missed, breaks no write rule, and only the record
keeper, reading the change, can catch it, a risk we accept.

What the agent does changes with the skills' text, and is shown only by
running the agent on it. A project's records can outgrow its context window,
so it reads them in bounded reads, the ubiquitous language in two tiers among
them. A word it coins or drifts to is one no one agreed to, and characters it
is asked to draw at random repeat; the decision that it speak in the
ubiquitous language answers the first, and the decision that a command draw
each identifier the second. Every record change takes a harness that runs an
LLM agent, and the model's time, which we accept.
```

Edges:

- from §Context: uses UL-20261015-5dhq (Record keeper)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-3avc (Category)
- from §Context: uses UL-20261015-es61 (Placement tests)
- from §Context: uses UL-20261128-yyb8 (Invalidated sentence)
- from §Context: uses UL-20261015-3h0t (Agent)
- from §Context: cites UC-20261128-gbqx §2, §4, §5 (Create a record)
- from §Context: cites ADR-20261128-dwfj §Decision (Hold the write rules in the records service)
- from §Decision: uses UL-20261015-3h0t (Agent)
- from §Consequences: uses UL-20261015-5dhq (Record keeper)
- from §Consequences: uses UL-20261015-3h0t (Agent)
- from §Consequences: uses UL-20261015-4pyj (Record change)
- from §Consequences: uses UL-20261128-yyb8 (Invalidated sentence)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261026-3m08 (Identifier)
- from §Consequences: cites ADR-20261128-dwfj §Consequences (Hold the write rules in the records service)
- from §Consequences: cites ADR-20261128-jkhk §Consequences (Serve the records service over HTTP)
- from §Consequences: cites ADR-20261015-q54w §Decision (The agent speaks in the ubiquitous language)
- from §Consequences: cites ADR-20261026-77gd §Decision (Identify a record by the date it was drafted and four random characters)

What changed in this redraft of Create: only the edge from §Context to `Create a record`, which now names §2, §4, §5, Create's old §2 and §3 having become §2 to §5 (placing, validating, drafting, finding the invalidated sentences); the text is unchanged.

What changed from the draft before (2026-11-28, against the published ADR examples):
- Context: was what the record keeper does, what a record change needs, and what an LLM agent is. Now the forces as facts: the record keeper directs in their own words, agrees before anything stands, and may reword, ask back or decline (`rework.org` line 57, and `Agree to a record change §2a, §2b`); a record change needs judgement over prose (`Create a record §2, §4, §5`, then keyed §2 and §3); the write rules, held in the service, check form and not that judgement (`dwfj` §Decision, the edge `rework-material/todo.md` asked for); the use cases name the recs files and nothing inside them (`rework.org` lines 48 and 50, so the agent is a choice inside the recs files and no stakeholder). Then the three options, each by what it does to those forces: the record keeper writing each change by hand; a program sending a language model prompts fixed in its code; an LLM agent that the skills instruct, in conversation, which holds only what fits its context window and varies from run to run.
- Decision: was three choices ("the skills instruct it, recs-db is its way to the records, and the service holds the write rules"). Now one: act through an LLM agent that the skills instruct. "the service holds the write rules" is `dwfj`'s decision, and the Context cites it; "recs-db is its way to the records" is `jkhk` §Consequences ("An agent reaches the service through recs-db's commands"), and said more than any accepted record, since reads are not restricted to the service (`rework.org` line 79); the Consequences now say the agent sends record changes and asks for the records through recs-db's commands, citing `jkhk`.
- Consequences: kept that the record keeper directs and agrees in conversation; the write rules refuse what the agent sends that breaks them, whatever it read (`dwfj` §Consequences); bounded reads, the ubiquitous language in two tiers among them (`rework.org` lines 50 and 77); the coined word and the repeated random draw, now described rather than named, as changes 1 and 2 do, and carried by edges to `q54w` §Decision and `77gd` §Decision. Added: the risk that a misplaced record or a missed invalidated sentence breaks no write rule and only the record keeper can catch it, accepted; what the agent does changes with the skills' text and is shown only by running it; every record change takes a harness running an LLM agent and the model's time, accepted. Gone: "What the agent does is checked by evals" (a candidate split, below); "it draws no identifier itself" restated `77gd`'s Decision.
- Edges: added §Context uses Record, Category, Agent; §Context cites `dwfj` §Decision; §Consequences uses Record keeper, Record change, Invalidated sentence, Record, Identifier; §Consequences cites `dwfj` §Consequences and `jkhk` §Consequences; the cite of `q54w` now names §Decision. Kept: §Context cites `Create a record` (now §2, §4, §5); §Consequences cites `77gd` §Decision.

Splits (candidates; you decide):
- *Check what the skills make the agent do by evals* (candidate title, not drafted, no identifier drawn): split out of the old Consequences. It is a choice of its own, with options of its own (the record keeper reads every reply; evals that run the agent on cases; no check) and forces of its own (the eval questions kept apart from the agent that writes skill text, `ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`), and it would hold for a program with fixed prompts as well. Folded back, `6w7y` decides two things and its Context lacks the forces for the second.
- Not split, as already decided elsewhere: the write rules in the service (`dwfj`) and the agent reaching the service through recs-db (`jkhk`); both are now edges, not choices of `6w7y`.
- Not split: "the ubiquitous language in two tiers" names one bounded read; the two tiers are the projection feature's (`rework.org` line 77), not a choice this record makes.

Two accepted records rest on this one and were written before it: `ADR-20261015-q54w: The agent speaks in the ubiquitous language` ("The record keeper and the system meet through the agent") and `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` ("An agent asked for random characters repeats itself"). Neither needs a successor: the edges run from `6w7y` to them.

## Choices of form (for the record keeper to agree with the record)

Fifteen choices. Each is marked **Settled** where a decision of yours (in `rework.org`) or an accepted record decides it, **Partly settled** where one decides part of it, and **Open** otherwise.

1. **Fields.** Open. `actor`, `scope`, `level`, `precondition` (only where there is one), `used_by` (a subfunction), `minimal_guarantee` and `success_guarantee` (a user goal) are string fields on the record; the same text sits under org headings in the record's text, in the order of Cockburn's template. Guarantees and scope are fields, not parts, so they can't be the `from` of an edge: their citation (`4gs6`) and the USES edge to `Recs files` hang on the record as a whole.
2. **Text and parts.** Open. The text is the whole use case, readable as it stands. The parts repeat the pieces a citation reaches, as the org load and change 1 do. What markup a record's text takes in the store is open (`rework-material/todo.md`).
3. **Keys, as Cockburn writes them.** Partly settled: `rework.org` line 61 keys a citation by Cockburn's keys as written (§3, §2c, §*a, §var 4). Open: the handling steps as keys of their own. A two-line extension keys its condition (`6a`) and each handling step (`6a1`); a one-line extension ("3a. A standing record already decides it: …") is one part, keyed `3a`, and its CALLS edge leaves from it. Keying the handling steps lets a UI record cite `6a1`. The org load keeps the handling inside the extension's text (the dry run's `check citations` reports the old user workflows' citations at `5b` and `7a`); `todo.md` lists "extension sub-steps as keys" as open.
4. **Interests and variations.** Settled: `rework.org` line 153 makes each interest a part of its use case, linked to a stakeholder node shared across use cases; line 47 makes a teammate a record keeper; line 61 keys a variation `§var 4`. Interests are keyed `i1`… and tied to one Stakeholder node, `Record keeper`, each line "Record keeper – wants …". A variation is keyed by the step it varies (`var 4`). The same line 153 makes a trigger a part; neither use case has one now (choice 13).
5. **Naming a sub use case.** Open (`todo.md`, "CALLS against CITES"). The step makes the sub use case's goal its verb phrase, underlined (`_agrees to the record change_`), with no record name in the text; a CALLS edge carries the link: `Create §7` to `Agree to a record change`, and `Create §3a` to `UW-20261014-wewg: Supersede a record`. Any other citation is a CITES edge from the part; a UL term used is a USES edge from the part.
6. **Black-box subjects.** Settled: `rework.org` lines 48-49 (the steps name the recs files, never the agent, a skill or the service; the black-box rule stays a rule of how steps are written). The system's steps have "the recs files" as their subject, and the actor's steps have "the record keeper".
7. **Conditions and handling.** Open. A condition is a phrase of what was detected, ending at the colon. Handling of one action follows the colon on the same line; otherwise it is one or two keyed steps, three in `Create a record §4a`, where two actors act and the recs files draft the term's own record. Handling ends with "continue at N", "back to N", "the use case ends" or "the use case fails".
8. **A failed subfunction rolls up.** Partly settled: `rework.org` lines 57-58 (a proposed record is revised) make Agree 2a (rewording) a loop inside the subfunction, not an exit. Open: the roll-up. Create keeps two conditions at its step 7, the decline (`7a`, fails) and the refusal (`7b`, back to 4), and lets each cause of a refusal be told at Agree's own step.
9. **Business rule.** Partly settled: `rework.org` lines 33 and 37 (one plain `Rule:` line under its title, then Wynne's examples) and line 191 (an example cites the UI record that holds the message a person sees). Open: no `rule` field; the title a headline in other words than the `Rule:` line; the examples as Example parts keyed `1`…, each a Wynne card ("The one where…", Given/And, When, Then/And), the allowed case first; a rule that needs no examples has none (`qmrt`).
10. **UI record.** Partly settled: `rework.org` line 185 (a UI record cites the steps and extensions it presents by a list of keys) and line 195 (the agent's reply at a step has a UI record holding only what the steps do not say). Open: beside each key, the condition it is, in words; the wording as "Say '…'" templates with slots in square brackets; one filled-in example at the end, indented as a block.
11. **Level of the subfunction.** Open. It reads "Subfunction"; the question is under Open.
12. **Scope.** Settled: `rework.org` line 49. "The recs files", defined by `UL-20261128-h0vf: Recs files`.
13. **Trigger only where step 1 is not it.** Open. Neither use case has one: Create's step 1 is its trigger, and a subfunction is called (its Used by line).
14. **Business rules field.** Open. After the scenario, "** Business rules", one line per step (or guarantee) that needs a rule, in the record's order, each rule by its full record name. It restates, in text, the CITES edges from those steps (Open: whether the service shows it from the edges instead).
15. **Used by.** Open. A subfunction names its callers in one line, by citation of the step that names it (`UC-20261128-gbqx §7: Create a record`), with a CITES edge from the record. It is the reverse of the caller's CALLS edge (finding 9).

## Findings on the use cases and business rules (for you to decide)

Measured against the accepted changes 1 and 2 and the write rules in `service/priv/rules/`, and re-checked against this redraft.

1. `Create a record` i2 promises more than any step gives. Its second clause, "nothing to stand that was agreed against records that no longer stand", is met only for a record the change supersedes (`Create §6a`, `Agree §3a`, `bz1d`). `dpfk` §Consequences checks a record change "against the records as they stand when the service applies it", and no write rule looks at a record the change only cites or uses: change 2's open question ("The one where Mara redefines Projection while Ola's successor waits", `change-2-history-in-the-graph.md`) is this case, under its option (a). Either i2 is narrowed to superseded records, or that question is settled as its option (b) and a step or extension carries it.
2. `Agree to a record change §4` cites `qd7w` §Decision. `qd7w` gives the change its one stamp; "whole", which the step now says, is `dpfk` §Consequences ("A record change is written whole or not at all"), and no edge reaches `dpfk`. Whether a use case cites an architectural decision at all is open (below); with Create 4a dropped, this is the only one left.
3. `Create a record`'s Business rules field names three rules at §6b1 (`2j6n`, `xzqx`, `wppm`), and Agree's two at §4a1. The service also refuses by `identifier_form` and `identifier_unique` (with Create 4a dropped, a taken identifier not redrawn first reaches §6b), and by `revise_only_proposed` (the candidate *Only a proposed record is revised*, open below); no business rule carries any of the three, so `UI-20261128-ekje`'s template, which names a rule by its business rule's record name, has none to name for them. `retirement_gives_reason` does not bear on Create.
4. `Create §6a1` and `Agree §3a1` name "the change that took it out of standing". Under `qd7w` §Consequences a change carries nothing beyond its stamp ("who sent it, and why, is recorded nowhere, which we accept"), so `UI-20261128-63jj` names the change by its stamp and the records it wrote. This settles the old finding's gap in the UI record.
5. `Create §7b` goes back to 4 after `Agree §3a1` or `§4a1` ends in failure, and the proposed records of the first attempt stay Proposed with no step that abandons or revises them. Step 6 of the second attempt proposes records beside them.
6. `Create a record`'s minimal guarantee, "a proposal that does not stand is kept", holds for an abandoned record (`Abandoned`: "Its text stands as written"), but a revised proposal keeps none of its earlier wordings (`ADR-20261128-agq7` §Consequences, "its earlier wordings are not kept, a cost we accept"). "Kept" reads as all of it. Resolved: the agreed minimal guarantee (record keeper, 2026-11-28) no longer says "kept".
7. Old finding 7 (`Create §4a1` citing `77gd` §Consequences, whose "existing record file" no longer exists under `0x9q`) goes with Create 4a. The sentence in `77gd` stands as it was, for change 1's list or the identifier's own successor.
8. The scope's "recs files" include the records service (`UL-20261128-h0vf: Recs files`), and `dpfk` §Decision says "a service, shipped with the recs files". `Create` and `Agree` have no extension for the service being down, which `dpfk` §Consequences states ("no client changes the records while it is down"). Listed as open below.
9. `Agree to a record change`'s Used by line restates the reverse of `Create a record §7`'s CALLS edge, a copy that can fall out of step (`rework.org` line 150): when Supersede, Retire, Rename and Redefine come in, each caller's change must also supersede Agree to add itself to the line.
10. `UL-20261128-h0vf: Recs files` names recs-db and the records service, which a change of realization would retire; AGENTS.md's second test ("if changing the realization would retire the word, it belongs in an architectural decision") and the glossary entry's "Some records carry the realization in the definition" both point at it. It is the definition you gave (`rework.org` line 48), kept as it is.
11. Examples name records of this project by their titles in quotes ("Serve the records service over HTTP", "Rename a term"), in states those records are not in, and draw no edge to them; `UI-20261128-ekje` and `UI-20261128-63jj` name `UW-20261014-svb1` and `ADR-20261128-jkhk` by record name in their examples, also with no edge.
12. `UI-20261128-5qtt` says what an invalidated sentence in a record shows; it does not say what one in a file that is not a record shows (`AGENTS.md`, `docs/vision.org`, which this very list holds), which waits on review Q3.

## What it dissolves

The map's Q1 is still open. The write rules let a feature be superseded only once (`supersedes_standing.cypher` refuses a successor to a record that isn't Accepted), so every successor of a feature has to arrive in the same change. The JSON names in `supersedes` only the features that Create's change can carry whole. Drop those lines if you'd rather wait.

**Create alone can dissolve these:**

| Feature § | Carried by |
|---|---|
| `F-20261014-0ymh §1: A record is placed in one category` | `UL-20261015-0twc: Record` ("Every record belongs to one category"), which doesn't change (map Q2) |
| 0ymh §2 | `Create a record §2` |
| 0ymh §3 | `Create a record §2a, §2a1, §2a2` |
| 0ymh §4 | `Create a record §3` ("by the words the record would use" is left to the step's realization) |
| 0ymh §5 | `Create a record §3a` |
| `F-20261015-d7hq §1: A new term is proposed as candidates before it is written` | `Create a record §4a, §4a1, §4a2, §4a3` |
| d7hq §2 | `Create a record §4a1` |
| d7hq §3 | `BR-20261128-45v1` |
| d7hq §4 | `BR-20261128-a7j8` |
| d7hq §5 | `BR-20261128-qmrt` |
| `F-20261014-pbwk §1: A record change is agreed before it stands` | `BR-20261128-4gs6` |
| pbwk §2 | `BR-20261128-5hxk` |
| pbwk §3 | `Agree to a record change §1`; "together" is the layout of `UI-20261128-5qtt` |
| pbwk §4 | `Agree to a record change §2a` |
| pbwk §5 | `Agree to a record change §2b` |
| pbwk §6 | `Agree to a record change §3b, §3b1` |
| `F-20261026-tacr §1: A record is written with its identifier and its line in its projection` | `Create a record §6`; "a file of its own" and "the Proposed heading" fall with change 1 |
| tacr §2 | the Decision of `ADR-20261026-77gd`, which doesn't change (map Q2); its example has no home (map Q4) |
| tacr §3 | the Consequences of `ADR-20261026-77gd` (Q2), and the service's `identifier_unique` write rule; no step of Create carries it now that Create 4a is dropped |
| tacr §4, §6, §8 | no home |
| tacr §5 | the Consequences of `ADR-20261026-77gd` and `UL-20261128-x9mt: Abandoned` (Q2) |
| tacr §7 | `Agree to a record change §4` |

pbwk dissolves here because the subfunction carries §3–§6 for all five callers (Supersede, Retire, Rename and Redefine name it when they come in). Without the subfunction, pbwk's extensions would have carriers in four later use cases.

**Create can't dissolve this one alone:**
- `F-20261014-cjkm: Falsified sentences are found with their replacements`
  - §1 and §4: `Create a record §5`.
  - §5: `BR-20261128-h8h7`, drafted with no `supersedes`.
  - §2 (name the terms a change moves): carried only by `Redefine a term` step 3. Whether Create gains a step for it is map Q7.
  - §3 (search by stem and synonym, `BR-search` in the map): its carriers are `Rename a term` and `Redefine a term`, and Create's steps don't need it.
  - So cjkm waits for those use cases, or for map Q1 (a) to bring their successors into this change.
- Live citations to repoint once these features are superseded (from the map): `evals/promptfooconfig.yaml` and `evals/checks/stopping.js`, for pbwk §1, §3, §5 and tacr §1, §2, §4, §8.

## Invalidated sentences

Standing records, `docs/vision.org` and `AGENTS.md` only, quoted exactly from the files as they stand, with their lines, each re-checked against this redraft; superseded records, plans and knowledge-base entries are left as written (`BR-20261128-h8h7`). Each item names the record of this change that invalidates it, or, for items 10-12, the accepted record that does and whose replacements are held. None is written before you agree. Where change 1's or change 2's list already replaces part of a sentence, the item says so.

Count: 12 items. 9 are invalidated by the records of this change: 5 in `AGENTS.md` (items 1-5), 2 under `docs/` (item 6, and item 9, which covers four citing sites in three user workflows), and 2 in `docs/vision.org` (items 7, 8). 3 are invalidated by the accepted `UL-20261128-x9mt: Abandoned` (items 10-12), listed here because no other list carries them.

### Invalidated by the records of this change

Items 1-3 are invalidated by the change as a whole: `Create a record`, `Agree to a record change`, the ten business rules and the three UI records are the first records of the use case, business rule and UI categories.

1. `AGENTS.md:19-24`, the list of projections, which has no use case or business rule category:
   ```
   - **Vision** — `docs/vision.org`, a single file: no projection, no identifiers
   - **Ubiquitous language** (UL) — `docs/ubiquitous-language.org`
   - **Architectural decisions** (ADR) — `docs/architectural-decisions.org`
   - **Features** (F) — `docs/features.org`
   - **User workflows** (UW) — `docs/user-workflows.org`
   - **Message catalog** (MSG) — `docs/message-catalog.org`
   ```
   Replacement: add `- **Use cases** (UC) — recs-db projection UC` and `- **Business rules** (BR) — recs-db projection BR`, in change 1's wording (`recs-db projection <KIND>`). UI records have no projection (`rework.org` line 181), so no line is added for them. `User workflows` and `Features` stay while records of those kinds stand.
2. `AGENTS.md:264-265`:
   ```
   A user workflow record may refer to feature records, message catalog records,
   ubiquitous language records, as well as other user workflow records.
   ```
   Replacement, added beside it (re-checked: `Agree to a record change §4` still cites `ADR-20261128-qd7w`, and two UI records now cite business rules):
   ```
   A use case record may refer to business rule, UI, ubiquitous language and architectural decision records, and to other use case and user workflow records.
   A business rule record may refer to ubiquitous language and UI records.
   A UI record may refer to the use cases whose steps it presents, and to business rule, data description, style guide and feature records.
   ```
3. `AGENTS.md:292-299`, which category a record belongs in, with no use case, business rule or UI line:
   ```
   # Which category a record belongs in

   - **Vision** what the system is for, who it serves, the domain it works in and its bounded contexts.
   - **Ubiquitous language** is taxonomy: what a word means, in a sentence or two, and nothing about behaviour.
   - **Architectural decisions** a pattern the codebase follows, and why.
   - **Features** the surface behavior: what a thing takes and what it produces, as requirements in EARS.
   - **User workflows** what a person is trying to achieve, step by step, with the extensions where it goes otherwise.
   - **Message catalog** the exact text the system gives when it refuses something or something goes wrong. Tests assert this text, so it changes here before it changes in code.
   ```
   Replacement: add `- **Use cases** what a person is trying to achieve with the recs files, step by step, with the extensions where it goes otherwise, and the stakeholders' interests it protects.`, `- **Business rules** one rule, stated plainly, with the examples that show it.` and `- **UI** what presents a step or extension to a person, and how.`
4. Invalidated by `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct`, whose Context cites `Create a record §2, §4, §5`. `AGENTS.md:270-271`:
   ```
   An architectural decision record may refer to ubiquitous language records and other
   architectural decision records.
   ```
   Replacement: "An architectural decision record may refer to ubiquitous language records, other architectural decision records, and the records its argument rests on." (`rework.org` line 152.)
5. Invalidated by `Agree to a record change §4` (the recs files accept the change whole), resting on `0x9q`, `zvqv` and `qd7w`. `AGENTS.md:165-170`:
   ```
   A new record is written to its file with `:STATUS: Proposed` and its line under
   `* Proposed`, committed alone, and then shown to the record keeper with every
   sentence it falsifies and the wording that replaces each: they agree to a file
   that exists. Nothing stands before they agree. Accepting it, once they have,
   marks it Accepted, moves its line out from under `* Proposed` and writes the
   replacements, in a commit of its own.
   ```
   Replacement, which change 2's list (`zvqv` item 4, `qd7w` item 1) and change 1's item 13 defer to:
   ```
   A new record is proposed to the records database, with a successor for each
   record that holds a sentence it invalidates, and then shown to the record keeper
   with every sentence it invalidates and the wording that replaces each: they agree
   to a record that exists. Nothing stands before they agree. Accepting it, once
   they have, accepts the record and its successors in one change.
   ```
6. Invalidated by `Create a record §2`, which places a record among use case, business rule, UI, style guide, data description, input/output format, ubiquitous language and architectural decision. `docs/ubiquitous-language/ul-20261015-es61-placement-tests.org:5-7` (`UL-20261015-es61: Placement tests`):
   ```
   The two questions that settle a record's category: whether describing it
   names a verb, an argument or a sequence of events, and whether its word
   would survive a change of realization.
   ```
   Replacement: waits on the triage (`rework.org` line 41).
7. Invalidated by `UL-20261128-h0vf: Recs files` ("The set of the skills, recs-db and the records service that a project keeps its records with.") and the scope of both use cases, which it defines. `docs/vision.org:4`:
   ```
   The Recs Files are a set of skills that instruct an agent to keep the truth
   ```
   Candidate: "The Recs Files are a set of skills, with recs-db and the records service they work through, that instruct an agent to keep the truth". The vision is a single file and changes in place at your direction.
8. Invalidated by `UI-20261128-5qtt`, `UI-20261128-ekje` and `UI-20261128-63jj`, records of a category with no projection. `docs/vision.org:6-7`:
   ```
   belongs to a category, and each category's records are read through a
   projection named after it. A realization may be code, skill text, or other
   ```
   Candidate: "belongs to a category, and the records of most categories are read through a projection named after the category."
9. Invalidated by `Create a record`, which supersedes `UW-20261014-8c8f: Create a record`: the standing records that cite the superseded one. Each repoint is a successor of the citing record (`zvqv`), a second-order effect (open, below). `check citations` in the dry run reports the same four sites.
   - `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:19`:
     ```
     *** 3. Agent and record keeper settle the change, and each decision that belongs in a record is made a record change ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]; [[./uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]])
     ```
   - `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:32`:
     ```
     **** 5b1. Agent raises it as a record change ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]); once it stands, back to 5
     ```
   - `docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org:22`:
     ```
     *** 5. Category by category, the agent shows titles, then bodies in batches, and each agreed batch is created ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]])
     ```
   - `docs/user-workflows/uw-20261028-838j-answer-a-question-the-agent-raises.org:46` (change 2's `zvqv` item 16 drops the third citation here):
     ```
     **** 7a1. Agent raises it as a record change ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]; [[./uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]]; [[./uw-20261014-q1yj-clarify-a-record.org][UW-20261014-q1yj: Clarify a record]])
     ```
   In each, the replacement swaps the citation of `UW-20261014-8c8f: Create a record` for `UC-20261128-gbqx: Create a record`.

### Invalidated by the accepted `UL-20261128-x9mt: Abandoned` (replacements held)

10. `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org:37`:
    ```
    **** 3b1. Agent marks the successor rejected and removes its line from the projection; the use case ends
    ```
    Replacement: "rejected" becomes "abandoned" (change 1's list takes "removes its line from the projection").
11. `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:11-12`:
    ```
    No record change stands before the record keeper agrees to it, and nothing
    in the realization rests on a proposed or rejected record.
    ```
    Replacement: "a proposed or abandoned record".
12. `docs/features/f-20261014-cjkm-falsified-sentences-are-found-with-their-replacements.org:13-14`, the feature held back (see "What it dissolves"):
    ```
    5. The agent shall treat no sentence in a withdrawn record, a rejected
       record or a plan as falsified.
    ```
    Replacement: "a withdrawn record, an abandoned record or a plan", carried by `BR-20261128-h8h7` once `cjkm` dissolves.

### Invalidated by the accepted `UL-20261128-yyb8: Invalidated sentence` (replacements held)

The rename (record keeper, 2026-11-28) makes every sentence that uses the old word "falsify" untrue of the ubiquitous language. Items 13-17 hold them; none is replaced here. The old records in `docs/` are replaced use case by use case (the old record, as for items 10-12), and `AGENTS.md` and the skills in the skills phase. Each replacement changes the word and nothing else: "falsify" becomes "invalidate" ("falsifies", "falsified" and "falsifying" likewise), with "a" before it becoming "an". Count: 5 items; items 13-16 are 33 lines in 15 files, and item 17 is two records in the records database.

13. Accepted records under `docs/`, 9 records, 22 lines (each file's path is `docs/` plus the directory named):
    - `features/f-20261014-cjkm-falsified-sentences-are-found-with-their-replacements.org:1, 6, 11, 14` (line 1 is the title; line 14 is quoted in item 12; the record is held back, see "What it dissolves");
    - `features/f-20261014-pbwk-a-record-change-is-agreed-before-it-stands.org:9, 14`;
    - `features/f-20261026-tacr-a-record-is-written-with-its-identifier-and-its-line-in-its-projection.org:26`;
    - `features/f-20261027-jtb9-a-superseded-record-refers-to-its-successor.org:12`;
    - `architectural-decisions/adr-20261015-70tz-a-record-change-is-one-commit-of-its-own.org:7, 13` (its file reads Accepted; in the records database it is superseded by `qd7w`);
    - `user-workflows/uw-20261014-8c8f-create-a-record.org:15, 19, 20, 35`;
    - `user-workflows/uw-20261014-wewg-supersede-a-record.org:18, 19, 27, 38`;
    - `user-workflows/uw-20261014-zb7e-retire-a-record.org:19, 20, 30`;
    - `user-workflows/uw-20261014-c2yr-redefine-a-term.org:14`.
    `8c8f` and `wewg` are the records Create and `Supersede a record` replace, so their lines go with them. Not counted: `features/f-20261014-bhn8-a-superseded-record-names-its-successor.org:14` and `features/f-20261014-d03n-a-record-is-written-with-its-line-in-its-projection.org:16`, superseded, left as written (`BR-20261128-h8h7`), and plans and knowledge-base entries, left as written.
14. The two projection lines that carry an old title: `docs/features.org:4` (`cjkm`'s title) and `docs/ubiquitous-language.org:21` (`UL-20261015-wsw6: Falsified sentence`, superseded by this rename; its file `docs/ubiquitous-language/ul-20261015-wsw6-falsified-sentence.org:1` stays as written). Both projections are files that are not kept once the projection is a read of the service.
15. `AGENTS.md:167`, inside the block quoted in item 5; the replacement of item 5 already uses "invalidates".
16. The skills, 8 lines in 3 files: `skills/recs-writing-records/SKILL.md:49, 59, 60, 61, 83, 160`; `skills/recs-brainstorming/SKILL.md:96`; `skills/recs-kickstart/agents-seed.md:156` (the seed copy of the `AGENTS.md` sentence). The evals hold the word too: `evals/promptfooconfig.yaml` and eight `fixture/AGENTS.md` copies under `evals/cases/`; they move with the skills.
17. Records in the records database that use the old word and cite `wsw6`, both accepted in change 2 and not edited: `ADR-20261128-zvqv: Every change to an accepted record supersedes it` (Consequences) and `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` (Context). Each is replaced by a successor of its own, with its edge to `UL-20261128-yyb8`; until then `check citations` reports both as citing a superseded record (see "Dry run").

### Dropped from the last list

- Old item 6 (`UL-20261015-fdb5: Rejected`'s own text): superseded by `Abandoned`, accepted.
- Old item 6c (`ADR-20261015-70tz: A record change is one commit of its own`, line 15, "accepts or rejects it"): `70tz` is superseded by `qd7w`, accepted; the same words in `AGENTS.md:172-174` are change 2's (`qd7w` item 2).
- Old item 6d, its parts in `F-20261014-pbwk`, `F-20261026-tacr` and `UW-20261014-8c8f`; old item 13 (`UW-20261014-8c8f` lines 31-32, "Agent redrafts"); old item 15 (`F-20261014-pbwk` lines 10-11): sentences of records this change supersedes. Their successors here carry Abandoned and revising.
- Old item 11 (`UL-20261015-yr9q: Clarification`): change 2's list retires it (`zvqv` item 6, "there being no clarification").
- Old item 12 (`ADR-20261015-nz3v: A changed decision is a new record that supersedes the old`, Decision): superseded by `zvqv`, accepted.
- Old item 14 ("Record keeper rewords the draft … Agent redrafts" in six other user workflows): not false, as it said; moved to the checks below.

### Checked and still true

- `UL-20261015-3h0t: Agent` ("The model that the recs files instruct, which drafts and writes record changes at the record keeper's direction"), against `6w7y` and against `UL-20261128-h0vf: Recs files`: the skills, one of the recs files, instruct it. `docs/vision.org:14-16` ("The agent is what the skills instruct") and the Context of `ADR-20261015-q54w` ("The record keeper and the system meet through the agent"), against `6w7y`.
- `UL-20261015-qzvs: Proposed` ("written for the record keeper's agreement, before they have given it" fits a record that is revised).
- `AGENTS.md:488-491` ("Never write a new term into any file … before the record keeper has agreed to that specific word"), against `BR-20261128-a7j8: New terms wait for the record keeper's agreement`.
- "Agent redrafts" at `uw-20261014-wewg-supersede-a-record.org:35`, `uw-20261014-q1yj-clarify-a-record.org:29`, `uw-20261014-zb7e-retire-a-record.org:27`, `uw-20261014-svb1-rename-a-term.org:30`, `uw-20261014-c2yr-redefine-a-term.org:30` and `uw-20261015-nqdn-start-a-projects-records-from-its-realization.org:30` (all under `docs/user-workflows/`): redrafting a proposed record is revising it; each is rewritten when its use case is brought into the new shape, and `Agree to a record change §2a` carries the ones that call it.

What falls to changes 1, 2 or 3 and not to this change is left to their lists: the projection lines and files, `:SUPERSEDES:` drawers, commits, clarification, and the EARS form.

### Skills (left behind, as the reification is; listed apart)

- `skills/recs-writing-records/SKILL.md:20-27`: the categories table has no use case, business rule or UI. "User workflows" and "Features" still read as the forms.
- `:54`: "Draft it, write it to disk as Proposed, and commit it alone."
- `:58`: "If a record file in the category's directory already carries the identifier, draw again; read the directory…". The line under its projection's Proposed heading is part of the same sentence.
- `:60`: "If the record keeper declines, mark the record Rejected and remove its line from its projection; its file and its identifier stay". Under `Agree to a record change §2b` the record is Abandoned, and the projection part is gone.
- `:61`: "Mark the record Accepted, move its line out from under the Proposed heading, and write every falsified sentence's replacement. Run `recs-db sync` … `recs-db stale-citations`". `recs-db` has no `sync` or `stale-citations` now (`check citations`), and the replacements are successors accepted in one change.
- `:72`: "A projection lists standing and proposed records, the proposed ones under its Proposed heading".
- `:112-113`: commit before an invalidated sentence is left; one commit.
- "user workflow" appears in `recs-brainstorming` (4), `recs-kickstart` (3), `recs-executing-plans` (2), and once each in `recs-writing-records` (its categories table, `:26`), `recs-subagent-driven-development`, `recs-test-driven-development` and `recs-writing-plans`. These are for the UW→UC sweep, not this change alone.

## Dry run

Run 2026-11-28 on a throwaway store in the session's scratchpad; the standing store (`~/.local/share/recs/store`) was not used. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("79 records in 154 changes", "no refusals"). The service ran against it with `RECS_STORE=<scratch>/store RECS_PORT=4791 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17688 mix run --no-halt`, and each command ran from `recs_db/` with `./recs-db --service http://127.0.0.1:4791`. Into the throwaway store, in order, each exit 0: `ul-abandoned.json` proposed and `UL-20261128-x9mt` accepted; `change-1-records-in-relate.json` proposed and its seven records accepted; `change-2-history-in-the-graph.json` proposed and its five records accepted; `ADR-20261015-p3cx` retired with the reason in `change-3-retire-ears.md`; `ul-invalidated-sentence.json` proposed and `UL-20261128-yyb8` accepted. Re-run 2026-11-28 for the rename (`UL-20261128-yyb8`), the agreed wording of `UI-20261128-5qtt` and the agreed minimal guarantee, on a new throwaway store; `check form` of `create-a-record.json` passed (exit 0), and accepting its 17 records into the throwaway store applied (exit 0). The output below is the earlier run's except `check citations`, which is as the re-run reported it.

```
== check form create-a-record.json
The change would be applied; nothing was written.
exit 0
== control: Agree's Used by citing Create a record §5b1, a key the redraft no longer has
The service refused the change:
  cited_section_exists
    record: UC-20261128-4wsa, referenced: UC-20261128-gbqx, section: 5b1
exit 1
== check citations, before Create
ADR-20261015-dytn: Each term is a record of its own, at Context, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own, at Context, cites UL-20261015-wsw6: Falsified sentence (Superseded; superseded by UL-20261128-yyb8)
ADR-20261128-zvqv: Every change to an accepted record supersedes it, at Consequences, cites UL-20261015-wsw6: Falsified sentence (Superseded; superseded by UL-20261128-yyb8)
exit 1
== propose create-a-record.json, then accept its 17 records (throwaway store only)
Applied at 2026-11-28T22:52:21.751175748Z
exit 0
Applied at 2026-11-28T22:52:21.966733029Z
exit 0
== check citations, after Create
ADR-20261015-dytn: Each term is a record of its own, at Context, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own, at Context, cites UL-20261015-wsw6: Falsified sentence (Superseded; superseded by UL-20261128-yyb8)
ADR-20261128-zvqv: Every change to an accepted record supersedes it, at Consequences, cites UL-20261015-wsw6: Falsified sentence (Superseded; superseded by UL-20261128-yyb8)
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nkb5: Realize a change to the system, at 5b, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nqdn: Start a project's records from its realization, at 5, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
exit 1
== uses UL-20261128-h0vf
UC-20261128-4wsa: Agree to a record change
UC-20261128-gbqx: Create a record
== cited-by BR-20261128-bz1d
UC-20261128-4wsa: Agree to a record change, at 3a1
UC-20261128-gbqx: Create a record, at 6a1
UI-20261128-63jj: The reply that tells the record keeper a record no longer stands
```

What `check citations` says of Create:
- No record of this change cites a record that no longer stands. Every record it cites (`ADR-20261015-q54w`, `ADR-20261026-77gd`, `ADR-20261128-dwfj`, `ADR-20261128-jkhk`, `ADR-20261128-qd7w`, `F-20261028-1mkt`, `UW-20261014-wewg` and the UL terms) stands, and none of them is reported. With Create 4a dropped, only `6w7y` cites `77gd`.
- The two citations of `nz3v` (in `dytn` and `y9zt`) stand already, from change 2; no record of Create cites `dytn` or `y9zt`.
- The two citations of `UL-20261015-wsw6` (in `qd7w` and `zvqv`) are new with the rename, from change 2's records; no record of Create cites them (held, item 17).
- The four citations of `UW-20261014-8c8f` are invalidated sentence 9: they go stale the moment Create is accepted, unless their successors come in the same change (open, below). The org load keys two of them at the extension (`5b`, `7a`), not the handling step (`5b1`, `7a1`): choice of form 3.
- `check citations` reads only the records; the evals' citations of `pbwk` and `tacr` ("What it dissolves") are not checked by it.

The service was stopped by its pid; its `relate serve` exited with it, and no relate process was left.

What the write rules let through or can't check:
- **A successor of a different kind is not refused.** A UC superseding a UW and BRs superseding Fs pass. That is what `rework.org` line 62 calls for. No rule compares kinds in either direction.
- **An acceptance whose predecessor someone else superseded in the meantime is refused** (`BR-20261128-bz1d` example 3): since 53af099 the service passes every stored `supersedes` of an accepted record to `supersedes_standing.cypher`, which refuses a predecessor whose latest status before the stamp is not Accepted. Read from the code, not run: `check form` sends only proposals.
- `status_move.cypher` allows a new record to be Proposed, Proposed to Accepted or Abandoned, and Accepted to Superseded or Retired.
- Revising a proposed record is not a status move; `revise_only_proposed.cypher` refuses revising a record that is not Proposed, and no business rule of this change states it (open). Nothing here dry-ran `Agree to a record change §2a`.
- No write rule realizes the Lean compile of `Create a record §4b` yet.
- No write rule checks that a record's text and its edges agree: the Business rules field and the Used by line could name a record no edge reaches, and `check form` would pass it.
- `check form` can't dry-run accept, abandon or retire; accepting Create into the throwaway store, above, ran the acceptance rules on it once.

## Settled since the first draft

- **"Falsified sentence" is renamed `Invalidated sentence`; the verb is "invalidate"** (record keeper, 2026-11-28), accepted as `UL-20261128-yyb8: Invalidated sentence`, which supersedes `UL-20261015-wsw6: Falsified sentence`; `rework-material/drafts/ul-invalidated-sentence.json`. This file's own text and the JSON use the new word, and the USES edges to `wsw6` point to `yyb8`. What still holds the old word is listed under "Invalidated by the accepted `UL-20261128-yyb8: Invalidated sentence` (replacements held)".
- **The wording of `UI-20261128-5qtt` is agreed** (record keeper, 2026-11-28): it opens `This change proposes [number of records].`, says `This change does not invalidate standing records` where the change invalidates no sentence, and ends `Agree, reword or decline?`; the line at §3b1 is unchanged.
- **The wording of `UI-20261128-ekje` and `UI-20261128-63jj` is agreed** (record keeper, 2026-11-28): the refusal ends `The records are as they were. Back to [citation of the step].` at Create §6b1 and `The change is left as it was proposed. Back to [citation of the step].` at Agree §4a1; a record that no longer stands is told as `[record name] was superseded by [record name of each successor] in the change of [stamp].` or `[record name] was retired in the change of [stamp].`, then `The records are as they were.` at Create §6a1 or `Your change is left as it was proposed.` at Agree §3a1, then `Back to [citation of the step].`
- **The minimal guarantee of `Create a record` is agreed** (record keeper, 2026-11-28): "Whatever the outcome, the standing records are exactly those the record keepers agreed to." Its Business rules line keeps `4gs6`, which bears; `5hxk` is dropped from the line and from the edges, since the guarantee no longer says a decision rests on anything (open, above).
- **A use case's scope line reads `The recs files`** (`rework.org` line 49), defined by `UL-20261128-h0vf: Recs files`; the black-box rule stays a rule of how steps are written.
- **A reworded proposal is revised** (`rework.org` lines 57-58, "Every record is immutable except a proposed one"; "Editing a proposed record is revising it"). `Agree to a record change §2a` reads "The record keeper rewords the draft: the recs files revise the proposed records as reworded; back to 1." The loop stays inside the subfunction, so `Create a record` has no extension for it (choice of form 8). A revised record's `recorded_at` becomes the stamp of the revision, and no earlier wording is kept (`ADR-20261128-agq7` §Consequences).
- **A proposal that is not accepted is Abandoned** (`rework.org` line 59), accepted as `UL-20261128-x9mt: Abandoned`; the command is `abandon` (line 60). `UL-20261015-agvt: Withdrawn` names only an accepted record that no longer holds, the parent of `Retired` and `Superseded`; `BR-20261128-xzqx` has no move to Withdrawn.
- **The verb for editing a proposal is revise** (`rework.org` line 58), over "reshape" and "amend".
- **A change is named by its stamp** (`qd7w` §Consequences), and `UI-20261128-63jj` now says so in its template (finding 4).

## Open

- Your agreement to the definition of `UL-20261128-h0vf: Recs files` with the genus "set" added.
- The level of `Agree to a record change`: it reads "Subfunction"; whether it is one, or a user goal of its own (the record keeper's goal of agreeing, reached from five callers), is for you.
- `Create a record §7b` goes back to 4 for both causes of a refused change. Before the roll-up, a record the change supersedes that no longer stood sent the work back to 2 (placing it again, and validating that no standing record decides it, which the other record keeper's successor may now do), and a write rule's refusal back to 3. Rolled up, the first loses the validation at step 3; `Create §6a`, for the same condition at proposal, already went back to drafting. Keep 4, or go back to 2 (or 3) for both.
- `BR-20261128-4gs6: The record keeper's agreement makes a record change stand` may be phrased redundantly, since `UL-20261015-qzvs: Proposed` already says a proposed record waits for the record keeper's agreement (record keeper's remark, 2026-11-28).
- `BR-20261128-5hxk: Only standing records count in a decision` is cited by no use case now: it rested on "no decision rests on it" in the old minimal guarantee, which the agreed one drops. Whether another step cites it, or it is held back, is for you.
- `BR-20261128-h8h7` keeps its exclusion ("No sentence in a withdrawn or abandoned record, or in a plan, …"). Stated positively it would say which text a record change does invalidate: "standing records only" would also leave out proposed records, `AGENTS.md`, `docs/vision.org`, the skills and the code, which review Q3 has not settled.
- `BR-20261128-2j6n`'s rule line now names the citing section ("A citation joins only sections and records that exist."), which its example 3 carried before (now example 4); confirm the rule says what you meant it to.
- `BR-20261128-qmrt` has no examples, as the Shouty script and Wynne allow a rule clear on its face; `rework.org` line 33 writes a rule as "one rule, then examples".
- Whether an example that names a real record of this project ("Serve the records service over HTTP", "Rename a term") draws an edge to it (finding 11).
- Whether `Agree to a record change`'s Used by line stays in its text, or the service shows the callers from the CALLS edges (finding 9); and the same for the Business rules field against the CITES edges.
- Finding 1: narrow `Create a record` i2 to superseded records, or settle change 2's open question on the point a record change is based on as its option (b), with a step that carries it.
- Whether a business rule states that only a proposed record is revised (candidate title: *Only a proposed record is revised*), beside `BR-20261128-bz1d: A successor replaces only a standing record`. No accepted record states it; `revise_only_proposed.cypher` realizes it.
- Whether a business rule carries `identifier_form` and `identifier_unique`, so `UI-20261128-ekje` has a record name to give for them (finding 3).
- The candidate split from `6w7y`, *Check what the skills make the agent do by evals*: drafted as a record of its own, or left unrecorded.
- Whether a rewording that needs a new term, or a different category, or changes which sentences are invalidated, is handled inside `Agree to a record change §2a` or sent back to `Create a record`; `Agree §3b` catches only an invalidated sentence found at validation.
- Whether `UL-20261015-4pyj: Record change` ("Creating, superseding, retiring or clarifying a record") includes the revising of a proposed record (change 2's list replaces it with "Creating, superseding or retiring a record" and leaves this open too).
- Whether the citations of `Create a record` in `Realize a change to the system`, `Start a project's records from its realization` and `Answer a question the agent raises` are repointed in this change, by successors of those three user workflows before their own import, or are left citing a superseded record (invalidated sentence 9; `check citations` lists them once Create is accepted).
- What becomes of the proposed records of an attempt that Agree ends in failure, when `Create §7b` goes back to 4 (finding 5).
- Map Q1: whether `cjkm` waits for Rename and Redefine, or all its successors come in this change.
- Map Q2: `0ymh` §1 and `tacr` §2, §3, §5 rest on standing records that don't change (`Record`, `77gd`, and `Abandoned`, now accepted).
- Map Q3: what holds each category's form (`Create a record §4` and var 4).
- Map Q4: the example under `tacr` §2.
- Map Q7: whether Create names the terms whose meaning a new record moves (`cjkm` §2).
- Review Q3: whether "every sentence it invalidates" reaches skills, `AGENTS.md` and code, or only the records; and what `UI-20261128-5qtt` shows for an invalidated sentence outside the records (finding 12).
- What becomes of a proposal when the record keeper leaves before answering: it stays Proposed with no exit.
- Whether a record another record keeper accepts during the change, and that decides the same thing, is detected: no rule says what "decides the same thing" means to a check.
- Whether the service being down is an extension (`*a`) of these use cases (`dpfk` §Consequences: "no client changes the records while it is down"; finding 8).
- Whether a use case may cite an architectural decision (`Agree §4` cites `qd7w`, and finding 2 would add `dpfk`).
- Whether `Create §2a` names `UW-20261028-838j: Answer a question the agent raises`, as the review proposes, rather than its own 2a1–2a2.
- Whether "Choose a word for a new concept" is pulled out now; `Create §4a` carries it inline, in three handling steps.
- `UL-20261128-h0vf: Recs files` names parts a change of realization would retire (finding 10).
- The successor of `UL-20261015-es61: Placement tests`, which waits on the triage (invalidated sentence 6).
- `docs/vision.org:4` and `:6-7`, against `Recs files` and UI records having no projection (invalidated sentences 7, 8).
