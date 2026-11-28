# Create a record, brought into the new shape (drafts for the record keeper)

Nothing here is a record change. Nothing is proposed, nothing under `docs/` is edited, nothing is committed. Titles of new records are candidates. Identifiers were drawn at random and checked against the loaded store and the drafts under `rework-material/`: none is used.

Files:
- `create-a-record.json`: the 16 records as one change, in the form `service/lib/recs_service/change.ex` accepts. One edge, from `UC-20261128-4wsa §4`, cites the change 2 draft `ADR-20261128-qd7w`, so this file passes `check form` only beside change 2.
- `create-a-record.without-change-2-edge.json`: the same, without that edge, for a dry run against the store alone.

Depends on the pending drafts:
- change 1 (`ADR-20261128-0x9q`, `ADR-20261128-dpfk`), accepted into the records database on 2026-11-28 (stamp 2026-11-28T20:28:52.794120530Z; the change file is `rework-material/drafts/change-1-records-in-relate.json`): the records live in the store and every write goes through the service, so step 4 proposes to the store and the write rules refuse at 4c; without it, steps 4 and 5 fall back to files and commits.
- change 2 (`ADR-20261128-zvqv`, `ADR-20261128-qd7w`), accepted into the records database on 2026-11-28 (stamp 2026-11-28T21:03:21.902715029Z; the change file is `rework-material/drafts/change-2-history-in-the-graph.json`): every change to an accepted record supersedes (a proposed record is revised), so "write the replacements" becomes "a successor for each record that holds a falsified sentence", accepted in one change under one stamp (`Agree to a record change §4`).
- `BR-20261128-wppm` and `BR-20261128-bz1d`'s refusals are the sentences change 2 cut from `qd7w` and sent to a business rule.

## The change

| Record | Kind | Supersedes |
|---|---|---|
| `UC-20261128-gbqx: Create a record` | UC | `UW-20261014-8c8f`, `F-20261014-0ymh`, `F-20261015-d7hq`, `F-20261026-tacr` |
| `UC-20261128-4wsa: Agree to a record change` (subfunction, level to confirm) | UC | `F-20261014-pbwk`, `F-20261026-tacr` |
| `BR-20261128-4gs6: A record change stands only once the record keeper agrees to it` | BR | `F-20261014-pbwk` |
| `BR-20261128-5hxk: A decision rests on standing records alone` | BR | `F-20261014-pbwk` |
| `BR-20261128-h8h7: No sentence in a withdrawn or abandoned record, or in a plan, is falsified by a record change` | BR | none (`F-20261014-cjkm` held back, see "What it dissolves") |
| `BR-20261128-bz1d: Only a standing record is superseded` | BR | none (realized by `supersedes_standing.cypher`) |
| `BR-20261128-2j6n: A citation names a record, and sections of it, that exist` | BR | none (`referenced_record_exists`, `cited_section_exists`, `citing_part_exists`) |
| `BR-20261128-xzqx: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired` | BR | none (`status_move.cypher`) |
| `BR-20261128-wppm: A record takes at most one status change in a change` | BR | none (`one_status_change_per_change.cypher`) |
| `BR-20261128-45v1: A candidate for a new term is never a word the ubiquitous language already defines` | BR | `F-20261015-d7hq` |
| `BR-20261128-a7j8: A new term enters a record only once the record keeper agrees to it` | BR | `F-20261015-d7hq` |
| `BR-20261128-qmrt: Each concept has one term and no synonym` | BR | `F-20261015-d7hq` |
| `UI-20261128-5qtt: The reply that shows a proposed record change` | UI | none |
| `UI-20261128-ekje: The reply that tells the record keeper why the recs files refused a change` | UI | none |
| `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct` | ADR | none |

No SG, DD, IO or PERF record is drafted:
- UL: none drafted. `UL-20261128-x9mt: Abandoned` was accepted into the records database on 2026-11-28 (stamp 2026-11-28T18:19:06.693174722Z) and supersedes `UL-20261015-fdb5: Rejected`; the steps and rules cite it by `USES` edges, and the three `USES` edges to `UL-20261015-fdb5` (`Agree to a record change §2b1`, `BR-20261128-h8h7`, `BR-20261128-xzqx`) point at it.
- SG: the UI records cite `F-20261028-1mkt: The agent cites a record`, which stands; its dissolution into SG records belongs to `Answer a question the agent raises`.
- DD: the form of each category (step 3, var 3) is the map's Q3, still open.
- IO: the service's answer to recs-db crosses no boundary of the scope (both are inside the recs files), and the record keeper reads the UI record's reply, not the wire format.
- PERF: no target is given.

## Vision reach

| Interest | Vision line it reaches |
|---|---|
| Create i1, Agree i1 | `docs/vision.org:15` "Records change only at the record keeper's direction." |
| Create i2, Agree i2 | `docs/vision.org:4-5` "keep the truth of a system in records"; `:20-21` "The records are the truth for the system" |
| Create i3 | `docs/vision.org:11` "clear, concise, readable and understandable units of text, at the record keeper's desired level of granularity" |
| Create i4 | `docs/vision.org:4-5`, `:20-21` (one truth, one record) |
| Create i5, Agree i3 | `docs/vision.org:14-15` "the person or team whose job is to manage a project's records" |

Every business rule, UI record and the ADR reaches an interest through a step or extension that cites it (the ADR cites `Create a record §2, §3`).

## The records, in full

### `UC-20261128-gbqx: Create a record` (UC)

Supersedes: UW-20261014-8c8f, F-20261014-0ymh, F-20261015-d7hq, F-20261026-tacr

Fields: actor = Record keeper; scope = The recs files: the skills, recs-db and the service (black-box); level = User goal; minimal_guarantee = Every exit holds `BR-20261128-4gs6: A record change stands only once the record keeper agrees to it`; a proposal that does not stand is kept, and no decision rests on it (`BR-20261128-5hxk: A decision rests on standing records alone`).; success_guarantee = The record stands in its category, and every record that held a sentence it falsifies is superseded, in the same change, by a successor that holds the replacement.

```
** Primary actor
Record keeper

** Scope
The recs files: the skills, recs-db and the service (black-box)

** Level
User goal

** Minimal guarantee
Every exit holds `BR-20261128-4gs6: A record change stands only once the record keeper agrees to it`; a proposal that does not stand is kept, and no decision rests on it (`BR-20261128-5hxk: A decision rests on standing records alone`).

** Success guarantee
The record stands in its category, and every record that held a sentence it falsifies is superseded, in the same change, by a successor that holds the replacement.

** Trigger
The record keeper asks the recs files to record something about the system.

** Stakeholders and interests
- i1. Record keeper: what is recorded is what they agreed to, and nothing of it stands before they agree.
- i2. Record keeper: once the record stands, no standing record holds a sentence it makes untrue.
- i3. Record keeper: the record states one truth, under a title that states its substance, in the category its kind calls for.
- i4. Record keeper: the truth it states is held in one record, never in a second beside one that already decides it.
- i5. Record keeper: where other record keepers change the records at the same time, no change of theirs is lost or overwritten, and nothing stands that was agreed against records that no longer stand.

** Main success scenario
1. The record keeper tells the recs files what is to be recorded.
2. The recs files place it in a category by the placement tests, and validate that no standing record already decides it.
3. The recs files draft the record in its category's form, and find every sentence it falsifies, with the wording that replaces it, as `BR-20261128-h8h7: No sentence in a withdrawn or abandoned record, or in a plan, is falsified by a record change` bounds them.
4. The recs files propose the record, with a successor for each record that holds a sentence it falsifies.
5. The record keeper agrees to the record change: `UC-20261128-4wsa: Agree to a record change`.

** Extensions
2a. A standing record already decides it:
    2a1. The record keeper supersedes that record: `UW-20261014-wewg: Supersede a record`; the use case ends.
2b. The placement tests do not settle the category:
    2b1. The recs files show the record keeper what each test found.
    2b2. The record keeper picks the category; continue at 3.
3a. The record needs a term the ubiquitous language does not define:
    3a1. The recs files offer candidate words, built from terms the ubiquitous language already defines, as `BR-20261128-45v1: A candidate for a new term is never a word the ubiquitous language already defines` and `BR-20261128-qmrt: Each concept has one term and no synonym` bound them.
    3a2. The record keeper agrees to one, as `BR-20261128-a7j8: A new term enters a record only once the record keeper agrees to it` requires; the recs files draft its ubiquitous language record into the record change; continue at 3.
3b. The record is a data description whose Lean does not compile:
    3b1. The recs files show the record keeper each record that does not compile; back to 3.
4a. The identifier drawn for a record is already taken:
    4a1. The recs files draw another, as `ADR-20261026-77gd §Consequences: Identify a record by the date it was drafted and four random characters` has it; back to 4.
4b. Another record keeper's change has taken a record whose successor is proposed out of standing since step 3:
    4b1. The recs files refuse the proposal, as `BR-20261128-bz1d: Only a standing record is superseded` requires, and tell the record keeper which record and which change took it; back to 3.
4c. The write rules refuse the proposal:
    4c1. The recs files tell the record keeper each rule that refused it and what that rule found (`BR-20261128-2j6n: A citation names a record, and sections of it, that exist`, `BR-20261128-xzqx: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired`, `BR-20261128-wppm: A record takes at most one status change in a change`); back to 3.
5a. The record keeper declines (Agree to a record change ends at its 2b):
    5a1. The use case ends in failure.
5b. Another record keeper's change has taken a record the change supersedes out of standing since step 4 (Agree to a record change ends at its 3a):
    5b1. Back to 2.
5c. The write rules refuse the acceptance (Agree to a record change ends at its 4a):
    5c1. Back to 3.

** Technology and data variations
var 3. The record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form.
```

Edges: 1 uses UL-20261015-5dhq; 2 uses UL-20261015-3avc; 2 uses UL-20261015-es61; 2 uses UL-20261015-b7wy; 3 uses UL-20261015-0twc; 3 uses UL-20261015-3avc; 3 uses UL-20261015-wsw6; 3 cites BR-20261128-h8h7; 4 uses UL-20261015-qzvs; 4 uses UL-20261015-5wrg; 4 uses UL-20261015-wsw6; 5 calls UC-20261128-4wsa; 5 uses UL-20261015-5dhq; 5 uses UL-20261015-4pyj; 2a1 calls UW-20261014-wewg; 2b uses UL-20261015-es61; 2b2 uses UL-20261015-3avc; 3a uses UL-20261015-jvrn; 3a1 cites BR-20261128-45v1; 3a1 cites BR-20261128-qmrt; 3a2 cites BR-20261128-a7j8; 4a uses UL-20261026-3m08; 4a1 cites ADR-20261026-77gd §Consequences; 4b uses UL-20261015-b7wy; 4b uses UL-20261015-5wrg; 4b1 cites BR-20261128-bz1d; 4c1 cites BR-20261128-2j6n; 4c1 cites BR-20261128-xzqx; 4c1 cites BR-20261128-wppm; (record) cites BR-20261128-4gs6; (record) cites BR-20261128-5hxk

### `UC-20261128-4wsa: Agree to a record change` (UC)

Supersedes: F-20261014-pbwk, F-20261026-tacr

Fields: actor = Record keeper; scope = The recs files: the skills, recs-db and the service (black-box); level = Subfunction (to confirm); precondition = The calling use case has proposed every record of the change.; minimal_guarantee = Every exit holds `BR-20261128-4gs6: A record change stands only once the record keeper agrees to it`.; success_guarantee = Every proposed record of the change is accepted, and every record it supersedes is superseded, in one change.

```
** Primary actor
Record keeper

** Scope
The recs files: the skills, recs-db and the service (black-box)

** Level
Subfunction (to confirm)

** Precondition
The calling use case has proposed every record of the change.

** Minimal guarantee
Every exit holds `BR-20261128-4gs6: A record change stands only once the record keeper agrees to it`.

** Success guarantee
Every proposed record of the change is accepted, and every record it supersedes is superseded, in one change.

** Trigger
A use case that has proposed a record change reaches the step that names this one.

** Stakeholders and interests
- i1. Record keeper: they agree to the change as it stands in the records, with every sentence it falsifies in front of them.
- i2. Record keeper: the change stands whole or not at all, at one point in time.
- i3. Record keeper: where other record keepers change the records at the same time, an agreement given against records that have since changed does not stand.

** Main success scenario
1. The recs files show the record keeper every proposed record of the change, and every falsified sentence with the wording that replaces it.
2. The record keeper agrees.
3. The recs files validate the change against the records as they now stand.
4. The recs files accept the change: every proposed record of it accepted, and every record it supersedes superseded, in one change, as `BR-20261128-4gs6: A record change stands only once the record keeper agrees to it` allows.

** Extensions
2a. The record keeper rewords the draft:
    2a1. The recs files revise the proposed records of the change as the record keeper reworded them; back to 1.
2b. The record keeper declines:
    2b1. The recs files mark every proposed record of the change Abandoned; the use case ends in failure.
3a. A record the change supersedes no longer stands, another record keeper's change having taken it out of standing:
    3a1. The recs files refuse the change, as `BR-20261128-bz1d: Only a standing record is superseded` requires, and tell the record keeper which record and which change took it; the use case ends in failure.
3b. The records hold a sentence the change falsifies that was not shown at 1:
    3b1. The recs files draft its replacement and propose its successor into the change; back to 1.
4a. The write rules refuse the acceptance:
    4a1. The recs files tell the record keeper each rule that refused it and what that rule found (`BR-20261128-xzqx: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired`, `BR-20261128-wppm: A record takes at most one status change in a change`); the use case ends in failure.
```

Edges: trigger uses UL-20261015-4pyj; trigger uses UL-20261015-qzvs; 1 uses UL-20261015-qzvs; 1 uses UL-20261015-wsw6; 1 uses UL-20261015-5dhq; 2a1 uses UL-20261015-qzvs; 3 uses UL-20261015-4pyj; 4 uses UL-20261015-x3nr; 4 uses UL-20261015-sc9n; 4 uses UL-20261015-4pyj; 4 cites BR-20261128-4gs6; 4 cites ADR-20261128-qd7w §Decision; 2b1 uses UL-20261128-x9mt; 3a uses UL-20261015-b7wy; 3a1 cites BR-20261128-bz1d; 3b uses UL-20261015-wsw6; 3b1 uses UL-20261015-5wrg; 4a1 cites BR-20261128-xzqx; 4a1 cites BR-20261128-wppm

### `BR-20261128-4gs6: A record change stands only once the record keeper agrees to it` (BR)

Supersedes: F-20261014-pbwk

Fields: rule = A record change stands only once the record keeper agrees to it.

```
Rule: A record change stands only once the record keeper agrees to it.

1. The one where Ola declines the proposed rule
Given the business rule "A loan renews at most twice" is proposed on 2 December at 09:00
  And its change proposes a successor to the use case "Renew a loan"
When Ola declines the change at 09:20
Then the rule and the successor are Abandoned
  And "Renew a loan" stands as it stood
```

Edges: (record) uses UL-20261015-4pyj; (record) uses UL-20261015-5dhq

### `BR-20261128-5hxk: A decision rests on standing records alone` (BR)

Supersedes: F-20261014-pbwk

Fields: rule = A decision rests on standing records alone.

```
Rule: A decision rests on standing records alone.

1. The one where Mara plans beside a proposed rule
Given the business rule "A loan renews at most twice" is proposed on 2 December
When Mara plans the renewal work on 3 December
Then her plan cites no section of it
```

Edges: (record) uses UL-20261015-b7wy

### `BR-20261128-h8h7: No sentence in a withdrawn or abandoned record, or in a plan, is falsified by a record change` (BR)

Fields: rule = No sentence in a withdrawn or abandoned record, or in a plan, is falsified by a record change.

```
Rule: No sentence in a withdrawn or abandoned record, or in a plan, is falsified by a record change.

1. The one where a superseded decision says otherwise
Given ADR "Retry every failed job from one shared queue" is Superseded
  And Ola proposes a business rule that each provider's failed jobs retry from a queue of their own
When the recs files find the sentences the rule falsifies
Then no sentence of the superseded ADR is among them

2. The one where a plan names the shared queue
Given the plan of 2 November says "failed jobs retry from the shared queue"
When the recs files find the sentences the same rule falsifies
Then the plan's sentence is not among them

3. The one where an abandoned record names the shared queue
Given an abandoned business rule reads "Every failed job waits in the shared queue"
When the recs files find the sentences the same rule falsifies
Then its sentence is not among them
```

Edges: (record) uses UL-20261015-wsw6; (record) uses UL-20261015-agvt; (record) uses UL-20261128-x9mt; (record) uses UL-20261015-4pyj

### `BR-20261128-bz1d: Only a standing record is superseded` (BR)

Fields: rule = Only a standing record is superseded.

```
Rule: Only a standing record is superseded.

1. The one where Mara supersedes it first
Given the business rule "A loan renews at most twice" is Accepted
  And Mara's successor to it is accepted on 2 December at 09:58
When Ola proposes her own successor to it at 10:00
Then the recs files refuse the proposal, naming Mara's successor

2. The one where the record is only proposed
Given the business rule "A loan renews at most twice" is Proposed
When Ola proposes a successor to it
Then the recs files refuse the proposal

3. The one where Mara's successor is accepted between Ola's proposal and her agreement
Given Ola proposes a successor to "A loan renews at most twice" on 2 December at 09:00
  And Mara's successor to it is accepted at 09:30
When Ola agrees to her change at 10:00
Then the recs files refuse to accept it, naming Mara's successor
```

Edges: (record) uses UL-20261015-b7wy; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-5wrg; 1 cites UI-20261128-ekje; 2 cites UI-20261128-ekje; 3 cites UI-20261128-ekje

### `BR-20261128-2j6n: A citation names a record, and sections of it, that exist` (BR)

Fields: rule = A citation names a record, and sections of it, that exist.

```
Rule: A citation names a record, and sections of it, that exist.

1. The one where a cited step does not exist
Given the use case "Renew a loan" has steps 1 to 4
When Ola proposes a UI record that cites its step 5
Then the recs files refuse the proposal, naming step 5

2. The one where the cited record was never written
Given no record BR-20261202-zz9q exists
When Ola proposes a use case that cites it
Then the recs files refuse the proposal, naming BR-20261202-zz9q

3. The one where the citing step does not exist
Given Ola's proposed use case has steps 1 to 5
When it carries a citation from its step 7
Then the recs files refuse the proposal, naming step 7
```

Edges: (record) uses UL-20261015-aycy; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-0twc; 1 cites UI-20261128-ekje; 2 cites UI-20261128-ekje; 3 cites UI-20261128-ekje

### `BR-20261128-xzqx: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired` (BR)

Fields: rule = A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired.

```
Rule: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired.

1. The one where an abandoned rule is accepted
Given the business rule "A loan renews at most twice" is Abandoned on 2 December
When Ola accepts it on 3 December
Then the recs files refuse it

2. The one where a proposed rule is retired
Given the business rule "A loan renews at most twice" is Proposed
When Ola retires it
Then the recs files refuse it
```

Edges: (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; (record) uses UL-20261128-x9mt; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-t5vd; 1 cites UI-20261128-ekje; 2 cites UI-20261128-ekje

### `BR-20261128-wppm: A record takes at most one status change in a change` (BR)

Fields: rule = A record takes at most one status change in a change.

```
Rule: A record takes at most one status change in a change.

1. The one where a rule is proposed and accepted at once
Given no record of the rule "A loan renews at most twice" exists
When one change proposes it and accepts it
Then the recs files refuse the change
```

Edges: (record) uses UL-20261015-4pyj; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; 1 cites UI-20261128-ekje

### `BR-20261128-45v1: A candidate for a new term is never a word the ubiquitous language already defines` (BR)

Supersedes: F-20261015-d7hq

Fields: rule = A candidate for a new term is never a word the ubiquitous language already defines.

```
Rule: A candidate for a new term is never a word the ubiquitous language already defines.

1. The one where "projection" is already taken
Given the ubiquitous language defines "Projection"
  And Ola's record needs a word for the history of one record's status
When the recs files offer candidate words
Then "projection" is not among them
```

Edges: (record) uses UL-20261015-jvrn

### `BR-20261128-a7j8: A new term enters a record only once the record keeper agrees to it` (BR)

Supersedes: F-20261015-d7hq

Fields: rule = A new term enters a record only once the record keeper agrees to it.

```
Rule: A new term enters a record only once the record keeper agrees to it.

1. The one where Ola has not yet answered
Given Ola's record needs a word for the records changed together
  And the recs files offered "change set" and "batch" on 2 December at 10:00
  And Ola has not answered
When the recs files draft the record
Then the draft holds neither word
```

Edges: (record) uses UL-20261015-jvrn; (record) uses UL-20261015-5dhq; (record) uses UL-20261015-0twc

### `BR-20261128-qmrt: Each concept has one term and no synonym` (BR)

Supersedes: F-20261015-d7hq

Fields: rule = Each concept has one term and no synonym.

```
Rule: Each concept has one term and no synonym.

1. The one where a teammate is a record keeper
Given the ubiquitous language defines "Record keeper"
When a step speaks of another record keeper on the team
Then it says "record keeper", and no other word for them
```

Edges: (record) uses UL-20261015-jvrn; (record) uses UL-20261015-5dhq

### `UI-20261128-5qtt: The reply that shows a proposed record change` (UI)

```
Presents `UC-20261128-4wsa §1, §3b1: Agree to a record change`.

The reply gives each proposed record of the change by its record name, then its text exactly as the records database holds it, in a code block.
Under them, each falsified sentence: the citation of its record, the sentence quoted exactly in a code block, then the wording that replaces it in a code block, then the record name of the successor that carries it.
A title or a word not yet agreed is marked as a candidate.
The reply ends by asking the record keeper to agree, reword or decline.
Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.
```

Edges: (record) cites UC-20261128-4wsa §1, §3b1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-wsw6; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy

### `UI-20261128-ekje: The reply that tells the record keeper why the recs files refused a change` (UI)

```
Presents `UC-20261128-gbqx §4b1, §4c1: Create a record` and `UC-20261128-4wsa §3a1, §4a1: Agree to a record change`.

The reply names each rule that refused the change by its record name, then, under it, each thing the rule found, one to a line, each record by its record name and each section by its citation.
It ends with the step the work goes back to, by its citation.
Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.
```

Edges: (record) cites UC-20261128-gbqx §4b1, §4c1; (record) cites UC-20261128-4wsa §3a1, §4a1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy

### `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct` (ADR)

```
** Context
The record keeper directs record changes in conversation, in their own words, and agrees to them there.
A record change needs judgement in prose: placing a record by the placement tests, drafting it in its
category's form, and finding every sentence it falsifies across the records. An LLM agent reads and
writes prose, and holds only what fits its context window.
** Decision
We will have the recs files act through an LLM agent: the skills instruct it, recs-db is its way to the
records, and the service holds the write rules.
** Consequences
The record keeper directs and agrees in conversation. What the agent does is checked by evals, and the
write rules check what it writes, whatever it read. The agent reads the records in bounded reads, such
as the ubiquitous language in two tiers, since the records outgrow its context window. A word it coins
or drifts to is one no one agreed to, as `ADR-20261015-q54w: The agent speaks in the ubiquitous language`
answers, and it draws no identifier itself, as
`ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` has it.
```

Edges: Context uses UL-20261015-5dhq; Context uses UL-20261015-4pyj; Context uses UL-20261015-es61; Context uses UL-20261015-wsw6; Context cites UC-20261128-gbqx §2, §3; Decision uses UL-20261015-3h0t; Consequences uses UL-20261015-3h0t; Consequences cites ADR-20261015-q54w; Consequences cites ADR-20261026-77gd §Decision

## Choices of form (for the record keeper to agree with the record)

1. **Fields.** `actor`, `scope`, `level`, `precondition` (only where there is one), `minimal_guarantee` and `success_guarantee` are string fields on the record. The same text sits under org headings in the record's text, in the order of Cockburn's template. Guarantees are fields, not parts, so they can't be the `from` of an edge. Their citations (`BR-…-4gs6`, `BR-…-5hxk`) hang on the record as a whole.
2. **Text and parts.** The text is the whole use case, readable as it stands. The parts repeat the pieces a citation reaches, as the org load and the change 1 JSON already do.
3. **Keys, as Cockburn writes them.** A step is `1`…`5`. An extension's condition is an Extension part keyed `2a`. Each handling step is a Step part of its own, keyed `2a1`. The org load kept the handling inside the extension's text; `todo.md` lists "extension sub-steps as keys" as open. Keying the handling steps lets a UI record cite `4b1` and lets `2a1` carry a CALLS edge.
4. **Trigger, interests, variations.** The trigger is a Trigger part keyed `trigger`. Interests are keyed `i1`… and tied to one Stakeholder node, `Record keeper`. The other record keepers on a team are an interest of that same stakeholder, since `UL-20261015-5dhq: Record keeper` is "the person or team" and `BR-…-qmrt` gives the concept one term. A variation is keyed by the step it varies (`var 3`), as Cockburn's worked example numbers them.
5. **Naming a sub use case.** The step gives the use case's record name in backticks and carries a CALLS edge to it: `Create §5` to `Agree to a record change`, and `Create §2a1` to `Supersede a record`. Any other citation is a CITES edge from the part. A UL term used is a USES edge from the part.
6. **Black-box subjects.** The system's steps have "the recs files" as their subject, and the actor's steps have "the record keeper". The agent, a skill and the service are never named.
7. **Conditions and handling.** A condition is a phrase that ends at the colon. Handling ends with "continue at N", "back to N", "the use case ends" or "the use case ends in failure".
8. **A failed subfunction rolls up.** Each failure exit of `Agree to a record change` is one extension of the caller's step that names it: `Create §5a`–`§5c` for Agree `2b`, `3a` and `4a`. The condition names the exit. Agree `2a` (rewording) is not an exit: it ends in a loop back to Agree `1`, inside the subfunction, so the caller has no extension for it and never sees it. A reworded proposal is edited in place, so nothing is left to redraft, and Cockburn's form handles a loop by its "back to N" and rolls up only an exit.
9. **Business rule.** The `Rule:` line opens the text and is also a `rule` field. Each example is an Example part keyed `1`…, written as a Wynne card: "The one where…", Given/And, When, Then/And. An example whose Then is a refusal cites the UI record of the reply, as `rework.org` line 183 has it.
10. **UI record.** It opens with a "Presents" line that names the keys it presents, and its CITES edge to the use case carries those keys as sections. It holds only the layout.
11. **Level of the subfunction.** It reads "Subfunction (to confirm)" until you set it.
12. **Scope.** "The recs files: the skills, recs-db and the service (black-box)", per `rework.org` line 48.

## What it dissolves

The map's Q1 is still open. The write rules let a feature be superseded only once (`supersedes_standing.cypher` refuses a successor to a record that isn't Accepted), so every successor of a feature has to arrive in the same change. The JSON names in `supersedes` only the features that Create's change can carry whole. Drop those lines if you'd rather wait.

**Create alone can dissolve these:**

| Feature § | Carried by |
|---|---|
| `F-20261014-0ymh §1: A record is placed in one category` | `UL-20261015-0twc: Record` ("Every record belongs to one category"), which doesn't change (map Q2) |
| 0ymh §2 | `Create a record §2` |
| 0ymh §3 | `Create a record §2b, §2b1, §2b2` |
| 0ymh §4 | `Create a record §2` ("by the words the record would use" is left to the step's realization) |
| 0ymh §5 | `Create a record §2a, §2a1` |
| `F-20261015-d7hq §1: A new term is proposed as candidates before it is written` | `Create a record §3a, §3a1, §3a2` |
| d7hq §2 | `Create a record §3a1` |
| d7hq §3 | `BR-20261128-45v1` |
| d7hq §4 | `BR-20261128-a7j8` |
| d7hq §5 | `BR-20261128-qmrt` |
| `F-20261014-pbwk §1: A record change is agreed before it stands` | `BR-20261128-4gs6` |
| pbwk §2 | `BR-20261128-5hxk` |
| pbwk §3 | `Agree to a record change §1`; "together" is the layout of `UI-20261128-5qtt` |
| pbwk §4 | `Agree to a record change §2a, §2a1` |
| pbwk §5 | `Agree to a record change §2b, §2b1` |
| pbwk §6 | `Agree to a record change §3b, §3b1` |
| `F-20261026-tacr §1: A record is written with its identifier and its line in its projection` | `Create a record §4`; "a file of its own" and "the Proposed heading" fall with change 1 |
| tacr §2 | the Decision of `ADR-20261026-77gd`, which doesn't change (map Q2); its example has no home (map Q4) |
| tacr §3 | the Consequences of `ADR-20261026-77gd` (Q2), and `Create a record §4a, §4a1` |
| tacr §4, §6, §8 | no home |
| tacr §5 | the Consequences of `ADR-20261026-77gd` and `UL-20261128-x9mt: Abandoned` (Q2) |
| tacr §7 | `Agree to a record change §4` |

pbwk dissolves here because the subfunction carries §3–§6 for all five callers (Supersede, Retire, Rename and Redefine name it when they come in). Without the subfunction, pbwk's extensions would have carriers in four later use cases.

**Create can't dissolve this one alone:**
- `F-20261014-cjkm: Falsified sentences are found with their replacements`
  - §1 and §4: `Create a record §3`.
  - §5: `BR-20261128-h8h7`, drafted with no `supersedes`.
  - §2 (name the terms a change moves): carried only by `Redefine a term` step 3. Whether Create gains a step for it is map Q7.
  - §3 (search by stem and synonym, `BR-search` in the map): its carriers are `Rename a term` and `Redefine a term`, and Create's steps don't need it.
  - So cjkm waits for those use cases, or for map Q1 (a) to bring their successors into this change.
- Live citations to repoint once these features are superseded (from the map): `evals/promptfooconfig.yaml` and `evals/checks/stopping.js`, for pbwk §1, §3, §5 and tacr §1, §2, §4, §8.

## Falsified sentences

### Standing records and `AGENTS.md`

1. `AGENTS.md:17-24` (the list of projections) has no use case, business rule or UI category.
   - Replacement: add `- **Use cases** (UC) — recs-db projection UC` and `- **Business rules** (BR) — recs-db projection BR`, in change 1's wording (`recs-db projection <KIND>`).
   - UI records have no projection (`rework.org` line 173), so no line is added for them.
   - `User workflows` and `Features` stay while records of those kinds stand.
2. `AGENTS.md:264-265`, "A user workflow record may refer to feature records, message catalog records, ubiquitous language records, as well as other user workflow records." Replacement, added beside it:
   ```
   A use case record may refer to business rule, UI, ubiquitous language and architectural decision records, and to other use case and user workflow records.
   A business rule record may refer to ubiquitous language and UI records.
   A UI record may refer to the use cases whose steps it presents, and to business rule, data description, style guide and feature records.
   ```
3. `AGENTS.md:270-271`, "An architectural decision record may refer to ubiquitous language records and other architectural decision records." Replacement: "An architectural decision record may refer to ubiquitous language records, other architectural decision records, and the records its argument rests on." (`rework.org` line 144; `ADR-…-6w7y` cites `Create a record §2, §3`.)
4. `AGENTS.md:292-299` (which category a record belongs in) has no use case, business rule or UI line.
   - Replacement: add `- **Use cases** what a person is trying to achieve with the recs files, step by step, with the extensions where it goes otherwise, and the stakeholders' interests it protects.`
   - Add `- **Business rules** one rule, stated plainly, with the examples that show it.`
   - Add `- **UI** what presents a step or extension to a person, and how.`
5. `AGENTS.md:165-170`, quoted:
   ```
   A new record is written to its file with `:STATUS: Proposed` and its line under
   `* Proposed`, committed alone, and then shown to the record keeper with every
   sentence it falsifies and the wording that replaces each: they agree to a file
   that exists. Nothing stands before they agree. Accepting it, once they have,
   marks it Accepted, moves its line out from under `* Proposed` and writes the
   replacements, in a commit of its own.
   ```
   Replacement (it rests on changes 1 and 2 as well):
   ```
   A new record is proposed to the records database, with a successor for each
   record that holds a sentence it falsifies, and then shown to the record keeper
   with every sentence it falsifies and the wording that replaces each: they agree
   to a record that exists. Nothing stands before they agree. Accepting it, once
   they have, accepts the record and its successors in one change.
   ```
6. `docs/ubiquitous-language/ul-20261015-fdb5-rejected.org:5-6`, "The status of a proposed record the record keeper declined." Replaced by `UL-20261128-x9mt: Abandoned` (record keeper, 2026-11-28), which supersedes this record and reads "The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken." The three `USES` edges to `UL-20261015-fdb5` point at it.
6a. `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org:37`, "Agent marks the successor rejected and removes its line from the projection; the use case ends". Replacement: "Agent marks the successor abandoned and removes its line from the projection; the use case ends".
6b. `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:12`, "in the realization rests on a proposed or rejected record." Replacement: "in the realization rests on a proposed or abandoned record."
6c. `docs/architectural-decisions/adr-20261015-70tz-a-record-change-is-one-commit-of-its-own.org:15`, "accepts or rejects it." Replacement: "accepts or abandons it."
6d. Standing records this change supersedes or holds back carry the same word: `docs/features/f-20261014-pbwk-a-record-change-is-agreed-before-it-stands.org:7, :13` ("proposed or rejected"; "mark any record proposed for it rejected"), `docs/features/f-20261026-tacr-a-record-is-written-with-its-identifier-and-its-line-in-its-projection.org:27` ("rejected or withdrawn"), `docs/user-workflows/uw-20261014-8c8f-create-a-record.org:34` ("marks the record rejected") and, held back, `docs/features/f-20261014-cjkm-falsified-sentences-are-found-with-their-replacements.org:13` ("a withdrawn record, a rejected"). Replacements: "proposed or abandoned"; "mark any record proposed for it abandoned"; "abandoned or withdrawn"; "marks the record abandoned"; "a withdrawn record, an abandoned". Their successors above carry Abandoned.
7. `docs/ubiquitous-language/ul-20261015-es61-placement-tests.org:5-7`, "The two questions that settle a record's category: …". Two questions no longer settle among UC, BR, UI, SG, DD and IO, which `Create a record §2` places by. The replacement waits on the triage (`rework.org` line 41).
8. `docs/vision.org:4`, "The Recs Files are a set of skills that instruct an agent". The scope is now the skills, recs-db and the service. Candidate: "The Recs Files are a set of skills, with recs-db and the service they work through, that instruct an agent…". The vision is a single file and changes in place at your direction.
9. `docs/vision.org:6-7`, "each category's records are read through a projection named after it". UI records have no projection of their own. Candidate: "and the records of most categories are read through a projection named after the category."
10. Citations of the superseded `UW-20261014-8c8f: Create a record`. Each repoint is a successor of the citing record, which makes it a second-order effect (OPEN, see below):
    - `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:19` (step 3) and `:32` (5b1)
    - `docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org:22` (step 5)
    - `docs/user-workflows/uw-20261028-838j-answer-a-question-the-agent-raises.org:46` (7a1)
    - In each, the replacement swaps `[[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]` for `UC-20261128-gbqx: Create a record`.

11. `docs/ubiquitous-language/ul-20261015-yr9q-clarification.org:5-6`, quoted:
    ```
    An in-place edit to a record's wording that keeps its intent, as the record
    keeper decides.
    ```
    The record keeper's decision of 2026-11-28 adds a second in-place edit, the revising of a proposed record, with no test of intent, which this definition does not describe; change 2's `zvqv` already abolishes the first. The replacement is open: retire it, or leave it to name the revising of a proposed record (the verb is settled, see "Verb for editing a proposal").
12. `docs/architectural-decisions/adr-20261015-nz3v-a-changed-decision-is-a-new-record-that-supersedes-the-old.org:13-16` (Decision), quoted:
    ```
    We will make every change to what a record decides as a new record that
    supersedes the old, and never reuse a record's identifier. We will edit a
    record in place only as a clarification, when the record keeper decides
    that its intent is kept.
    ```
    `nz3v` stands until `zvqv` is accepted, and `zvqv` supersedes it. The sentence "every change to what a record decides as a new record that supersedes the old" is false of a proposed record; `zvqv`, narrowed to accepted records, carries the replacement.
13. `docs/user-workflows/uw-20261014-8c8f-create-a-record.org:31-32`, quoted:
    ```
    *** 4a. Record keeper rewords the draft
    **** 4a1. Agent redrafts; back to 4
    ```
    Under the decision, the reworded proposal is revised. `UC-20261128-4wsa: Agree to a record change` 2a, 2a1 carries it, so `Create a record` has no extension for it. The superseding of `8c8f` by `Create a record` already covers this line.
14. The same sentence, "Record keeper rewords the draft ... Agent redrafts", stands at `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org:34-35` (3a, 3a1), `docs/user-workflows/uw-20261014-q1yj-clarify-a-record.org:28-29` (4b, 4b1), `docs/user-workflows/uw-20261014-zb7e-retire-a-record.org:26-27` (3a, 3a1, a reworded reason), `docs/user-workflows/uw-20261014-svb1-rename-a-term.org:29-30` (4a, 4a1), `docs/user-workflows/uw-20261014-c2yr-redefine-a-term.org:29-30` (6a, 6a1) and `docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org:29-30` (7a, 7a1). "Agent redrafts" is not false in itself, but where the draft is a proposed record the decision turns it into an edit in place; each is rewritten when its use case is brought into the new shape, and `Agree to a record change §2a1` is the carrier for the ones that call it.
15. `docs/features/f-20261014-pbwk-a-record-change-is-agreed-before-it-stands.org:10-11`, "If the record keeper rewords a draft, then the agent shall redraft it and show it again." Carried by `Agree to a record change §2a1`, as the table above says.

Checked and still true: `UL-20261015-3h0t: Agent` (the agent sits inside the recs files that draft), `docs/vision.org:14-16`, `UL-20261015-qzvs: Proposed` ("written for the record keeper's agreement, before they have given it" fits a record edited freely), the Consequences of `ADR-20261015-q54w`, and `AGENTS.md:489-490` (`BR-…-a7j8`).

What falls to changes 1, 2 or 3 and not to this change is left to their lists: the projection lines and files, `:SUPERSEDES:` drawers, commits, and the EARS form.

### Skills (left behind, as the reification is; listed apart)

- `skills/recs-writing-records/SKILL.md:20-27`: the categories table has no use case, business rule or UI. "User workflows" and "Features" still read as the forms.
- `:54`: "Draft it, write it to disk as Proposed, and commit it alone."
- `:58`: "If a record file in the category's directory already carries the identifier, draw again; read the directory…". The line under its projection's Proposed heading is part of the same sentence.
- `:60`: "If the record keeper declines, mark the record Abandoned and remove its line from its projection; its file and its identifier stay". Under `Agree to a record change §2b1`, the projection part is gone.
- `:61`: "Mark the record Accepted, move its line out from under the Proposed heading, and write every falsified sentence's replacement. Run `recs-db sync` … `recs-db stale-citations`". `recs-db` has no `sync` or `stale-citations` now (`check citations`), and the replacements are successors accepted in one change.
- `:72`: "A projection lists standing and proposed records, the proposed ones under its Proposed heading".
- `:112-113`: commit before a falsified sentence is left; one commit.
- "user workflow" appears in `recs-brainstorming` (4), `recs-kickstart` (3), `recs-executing-plans` (2), and once each in `recs-writing-records`, `recs-subagent-driven-development`, `recs-test-driven-development` and `recs-writing-plans`. These are for the UW→UC sweep, not this change alone.

## Dry run

Re-run 2026-11-28 after change 2 was accepted: a throwaway store, loaded from `docs/`, took `ul-abandoned.json`, change 1 and change 2 by `propose` and `accept`; `check form` of `create-a-record.json` then passed (exit 0). The standing store was not used.

Re-run 2026-11-28 after change 1 was accepted: the throwaway store, loaded from `docs/`, took `ul-abandoned.json` and change 1 by `propose` and `accept` before the checks. `create-a-record.json` alone is still refused by `referenced_record_exists` for its edge to `ADR-20261128-qd7w`, as above; change 2 and `create-a-record.json` together pass `check form` (exit 0). The standing store was not used for the dry run.

Re-run 2026-11-28 after `UL-20261128-x9mt: Abandoned` was accepted into the standing store. The throwaway store, loaded from `docs/`, took that record by `propose` and `accept` before the checks, so the edges to it resolve (it is not a record of this draft). A throwaway store was loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` (79 records, no refusals). The service ran against it with `RECS_STORE=<scratch>/store RECS_PORT=4791 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17688 mix run --no-halt`, and each check was run from `recs_db/` with `./recs-db --service http://127.0.0.1:4791 check form <file>`. The standing store was not used.

```
== create-a-record.json, store alone
The service refused the change:
  referenced_record_exists
    record: UC-20261128-4wsa, referenced: ADR-20261128-qd7w
exit 1
== create-a-record.without-change-2-edge.json, store alone
The change would be applied; nothing was written.
exit 0
== change 2 records + create-a-record.json
The change would be applied; nothing was written.
exit 0
== change 1 + change 2 records + create-a-record.json
The change would be applied; nothing was written.
exit 0
```

The first run drew `UL-20261128-oqee`, which `identifier_form` refused (the four characters exclude i, l, o and u); the record is `UL-20261128-x9mt`. The service was stopped by its pid, and no `relate serve` is left.

What the write rules let through or can't check:
- **A successor of a different kind is not refused.** A UC superseding a UW and BRs superseding Fs pass. That is what `rework.org` line 57 calls for. No rule compares kinds in either direction.
- **The rules don't refuse an acceptance whose predecessor someone else superseded in the meantime.** This was read from the code, not run, since `check form` sends only proposals. (Commit 53af099 may have changed this; not rechecked.)
- `status_move.cypher` allows Proposed to Accepted or Abandoned, and Accepted to Superseded or Retired.
- Editing a proposed record is not a status move and `check form` has no such operation: nothing here checked step `Agree to a record change §2a1` against a rule.
- No write rule realizes the Lean compile of `Create a record §3b` yet.
- `check form` can't dry-run accept, abandon or retire. Nothing checked the steps of `Agree to a record change` against the rules.

## Settled: what becomes of a reworded proposal

The question "The one where Ola rewords the proposed rule" (options (a) Withdrawn, (b) Rejected, now Abandoned, (c) superseded) is settled by the record keeper's decision of 2026-11-28 (`rework.org`, "Every record is immutable except a proposed one"): a proposed record is a decision still being shaped, not yet in the system, and is edited freely; once accepted, any change supersedes it. None of (a), (b) or (c): a rewording edits the proposal in place, with the same identifier and no status change.

- `Agree to a record change §2a, §2a1` now reads "The record keeper rewords the draft" / "The recs files revise the proposed records of the change as the record keeper reworded them; back to 1."
- The loop stays inside the subfunction. A rewording is not an exit, and Cockburn's form rolls up only an exit, so `Create a record` loses its old 5a and its extensions 5b, 5c, 5d become 5a, 5b, 5c (declines, a record taken out of standing, the write rules refuse the acceptance).
- "Revise" is the verb the record keeper chose for editing a proposed record (`rework.org`): the revised record's `recorded_at` becomes the stamp of the revision, and no earlier wording of it is kept.
- It also settles the former follow-on about `Agree to a record change §3a1`: that exit refuses the change and ends in failure; the proposed records stay Proposed and, being editable, can be edited and brought back to `Create a record §5b1` ("Back to 2"). No record says whether they should instead be abandoned.
- No business rule or UI record is falsified: `BR-20261128-bz1d` example 2 (a successor to a record that is only Proposed is refused) still holds, and now is the reason to revise instead; `BR-20261128-wppm` counts status changes, and a revision makes none; `UI-20261128-5qtt` already ends by asking the record keeper to "agree, reword or decline", which `Agree §1` shows again after an edit.

## Withdrawn, and how it fits

- `UL-20261015-agvt: Withdrawn` defines the word as the parent of `UL-20261015-t5vd: Retired` and `UL-20261015-sc9n: Superseded` ("The status of a withdrawn record that nothing replaces" and "...that one or more successors replace"): an accepted record that no longer holds.
- The decision of 2026-11-28 replaces Rejected and Withdrawn as a proposal's status with Abandoned: `BR-20261128-xzqx` has no move to Withdrawn, so `Withdrawn` names only an accepted record that no longer holds, as the UL record says. The service's `withdraw` operation is gone.

## Verb for editing a proposal

Settled by the record keeper (`rework.org`, 2026-11-28): revising. The text below is the question as it stood.

The records hold no verb for it (`Clarification` is the in-place edit of an accepted record that keeps its intent, and abolished by `zvqv`). Candidates, for the record keeper to pick or refuse, checked against the ubiquitous language: "revise" (the service's op in progress is called revise), "reshape", "amend". 

### Also open

- Whether a business rule states that only a proposed record is revised (candidate title: *Only a proposed record is revised*), beside `BR-20261128-bz1d: Only a standing record is superseded`; the draft states it only in change 2's `zvqv`.
- Whether a rewording that needs a new term, or a different category, or changes which sentences are falsified, is handled inside `Agree to a record change §2a1` or sent back to `Create a record`; `Agree §3b` catches only a falsified sentence found at validation.
- Whether `UL-20261015-4pyj: Record change` ("Creating, superseding, retiring or clarifying a record") includes the revising of a proposed record.
- Whether the citations of `Create a record` in `Realize a change to the system`, `Start a project's records from its realization` and `Answer a question the agent raises` are repointed in this change, which supersedes three user workflows before their own import, or are left citing a superseded record.
- Map Q1: whether cjkm waits for Rename and Redefine, or all its successors come in this change.
- Map Q2: 0ymh §1 and tacr §2, §3, §5 rest on standing records that don't change (`Record`, `77gd`, and `Abandoned`, drafted here).
- Map Q3: what holds each category's form (`Create a record §3` and var 3).
- Map Q4: the example under tacr §2.
- Map Q7: whether Create names the terms whose meaning a new record moves (cjkm §2).
- Review Q3: whether "every sentence it falsifies" reaches skills, `AGENTS.md` and code, or only the records.
- What becomes of a proposal when the record keeper leaves before answering: it stays Proposed with no exit.
- Whether a record another record keeper accepts during the change, and that decides the same thing, is detected: no rule says what "decides the same thing" means to a check.
- Whether a change records who made it: today "tell which change took it" (`Create §4b1`, `Agree §3a1`) can name the change only by its stamp and its records.
- Whether the service being unreachable is an extension (`*a`) of these use cases.
- Whether a use case may cite an architectural decision (`Create §4a1` cites `77gd`).
- Whether `Create §2b` names `UW-20261028-838j: Answer a question the agent raises`, as the review proposes, rather than its own 2b1–2b2.
- Whether "Choose a word for a new concept" is pulled out now; `Create §3a` carries it inline.
- The successor of `UL-20261015-es61: Placement tests`, which waits on the triage.
- `docs/vision.org:4` and `:6-7`, against the scope decision and UI records having no projection.
