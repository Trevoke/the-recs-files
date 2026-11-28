# Create a record, brought into the new shape (drafts for the record keeper)

Nothing here is a record change. Nothing is proposed, nothing under `docs/` is edited, nothing is committed. Titles of new records are candidates. Identifiers were drawn at random and checked against the loaded store and the drafts under `rework-material/`: none is used.

Files:
- `create-a-record.json`: the 15 records as one change, in the form `service/lib/recs_service/change.ex` accepts. It passes `check form` against the records database as it now stands (see "Dry run").

How to read this file, top to bottom: the change and its records; the redraft of `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct`; the twelve choices of form, each marked settled or open; findings on the use cases and business rules (not changed, for you to decide); what the change dissolves; the falsified sentences; the dry run; what is settled; what is open.

Rests on the accepted changes:
- Change 1, accepted 2026-11-28 at stamp 2026-11-28T20:28:52.794120530Z (`rework-material/drafts/change-1-records-in-relate.json`): `ADR-20261128-0x9q: Store the graph of the records in a Relate database` (the records live in the records database, so step 4 proposes to it), `ADR-20261128-dpfk: Manage concurrent access to the records through a service we ship` (every record change a client sends passes through the service, as one transaction, checked against the records as they stand when it is applied) and `ADR-20261128-dwfj: Hold the write rules in the records service` (the write rules refuse at `Create a record §4c` and `Agree to a record change §4a`).
- Change 2, accepted 2026-11-28 at stamp 2026-11-28T21:03:21.902715029Z (`rework-material/drafts/change-2-history-in-the-graph.json`): `ADR-20261128-zvqv: Every change to an accepted record supersedes it` (so "write the replacements" becomes "a successor for each record that holds a falsified sentence") and `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` (the change is accepted under one stamp, `Agree to a record change §4`). A proposed record is revised (`rework.org`, line 57).
- Change 3, done 2026-11-28 at stamp 2026-11-28T21:08:24.606156560Z: `ADR-20261015-p3cx: Feature records are written in EARS` is Retired. No record of this change cites it.
- `UL-20261128-x9mt: Abandoned`, accepted 2026-11-28 at stamp 2026-11-28T18:19:06.693174722Z, supersedes `UL-20261015-fdb5: Rejected`.
- `BR-20261128-wppm: A record takes at most one status change in a change`, with `BR-20261128-xzqx: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired` as the rule it rests on, carries the sentence change 2 cut from `qd7w` ("a proposal in a change of its own, before the change that accepts or rejects it"). `BR-20261128-bz1d: Only a standing record is superseded` is realized by `supersedes_standing.cypher`, not cut from change 2.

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
- UL: none drafted. The steps and rules use `Abandoned` by `USES` edges (`Agree to a record change §2b1`, `BR-20261128-h8h7`, `BR-20261128-xzqx`); no edge reaches the superseded `Rejected`.
- SG: the UI records cite `F-20261028-1mkt: The agent cites a record`, which stands; its dissolution into SG records belongs to `Answer a question the agent raises`.
- DD: the form of each category (step 3, var 3) is the map's Q3, still open.
- IO: the service's answer to recs-db crosses no boundary of the scope (both are inside the recs files), and the record keeper reads the UI record's reply, not the wire format.
- PERF: no target is given.

## Vision reach

| Interest | Vision line it reaches |
|---|---|
| Create i1, Agree i1 | `docs/vision.org:15-16` "Records change only at the record keeper's direction." |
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

Redrafted 2026-11-28 against the published examples, as changes 1 and 2 were (`git show c154e57`, `704345a`; knowledge base, `Published ADRs state the forces a decision answers, the one choice made, and what that choice brings` and `ADR guidance gives the context the forces, the decision one active choice, and the consequences all that follows`).

Modelled on: Arachne 003, "Datomic-based Configuration": the needs stated first as facts, then each option set beside them and described by what it does to them, the choice in one sentence. GOV.UK 0019, "Centralise MySQL Databases", for the risk stated plainly and said to be accepted.

```org
* ADR-20261128-6w7y Act through an LLM agent that the skills instruct
** Context
The record keeper directs record changes in their own words and agrees to
each before it stands, and may reword a draft, ask a question back, or
decline. A record change needs judgement over prose: placing a record in its
category by the placement tests, drafting it in its category's form, and
finding every sentence it falsifies across the records. The write rules,
held in the service, check a record change's form, not that judgement. The
use cases name the recs files as the system, and nothing inside them that
does the work.

The record keeper could write each record change by hand and send it to the
service: every placement, draft and search for falsified sentences is then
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
and the agent places, drafts and finds the falsified sentences that the
record keeper reads before agreeing. The agent sends record changes, and asks
for the records, through recs-db's commands, and the write rules refuse what
it sends that breaks them, whatever it read. A misplaced record, or a
falsified sentence it missed, breaks no write rule, and only the record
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
- from §Context: uses UL-20261015-wsw6 (Falsified sentence)
- from §Context: uses UL-20261015-3h0t (Agent)
- from §Context: cites UC-20261128-gbqx §2, §3 (Create a record)
- from §Context: cites ADR-20261128-dwfj §Decision (Hold the write rules in the records service)
- from §Decision: uses UL-20261015-3h0t (Agent)
- from §Consequences: uses UL-20261015-5dhq (Record keeper)
- from §Consequences: uses UL-20261015-3h0t (Agent)
- from §Consequences: uses UL-20261015-4pyj (Record change)
- from §Consequences: uses UL-20261015-wsw6 (Falsified sentence)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261026-3m08 (Identifier)
- from §Consequences: cites ADR-20261128-dwfj §Consequences (Hold the write rules in the records service)
- from §Consequences: cites ADR-20261128-jkhk §Consequences (Serve the records service over HTTP)
- from §Consequences: cites ADR-20261015-q54w §Decision (The agent speaks in the ubiquitous language)
- from §Consequences: cites ADR-20261026-77gd §Decision (Identify a record by the date it was drafted and four random characters)

What changed from the last draft:
- Context: was what the record keeper does, what a record change needs, and what an LLM agent is. Now the forces as facts: the record keeper directs in their own words, agrees before anything stands, and may reword, ask back or decline (`rework.org` line 56, and `Agree to a record change §2a, §2b`); a record change needs judgement over prose (`Create a record §2, §3`); the write rules, held in the service, check form and not that judgement (`dwfj` §Decision, the edge `rework-material/todo.md` asked for); the use cases name the recs files and nothing inside them (`rework.org` lines 48-49, so the agent is a choice inside the recs files and no stakeholder). Then the three options, each by what it does to those forces: the record keeper writing each change by hand; a program sending a language model prompts fixed in its code; an LLM agent that the skills instruct, in conversation, which holds only what fits its context window and varies from run to run.
- Decision: was three choices ("the skills instruct it, recs-db is its way to the records, and the service holds the write rules"). Now one: act through an LLM agent that the skills instruct. "the service holds the write rules" is `dwfj`'s decision, and the Context cites it; "recs-db is its way to the records" is `jkhk` §Consequences ("An agent reaches the service through recs-db's commands"), and said more than any accepted record, since reads are not restricted to the service (`rework.org` line 78); the Consequences now say the agent sends record changes and asks for the records through recs-db's commands, citing `jkhk`.
- Consequences: kept that the record keeper directs and agrees in conversation; the write rules refuse what the agent sends that breaks them, whatever it read (`dwfj` §Consequences); bounded reads, the ubiquitous language in two tiers among them (`rework.org` lines 49 and 76); the coined word and the repeated random draw, now described rather than named, as changes 1 and 2 do, and carried by edges to `q54w` §Decision and `77gd` §Decision. Added: the risk that a misplaced record or a missed falsified sentence breaks no write rule and only the record keeper can catch it, accepted; what the agent does changes with the skills' text and is shown only by running it; every record change takes a harness running an LLM agent and the model's time, accepted. Gone: "What the agent does is checked by evals" (a candidate split, below); "it draws no identifier itself" restated `77gd`'s Decision.
- Edges: added §Context uses Record, Category, Agent; §Context cites `dwfj` §Decision; §Consequences uses Record keeper, Record change, Falsified sentence, Record, Identifier; §Consequences cites `dwfj` §Consequences and `jkhk` §Consequences; the cite of `q54w` now names §Decision. Kept: §Context cites `Create a record §2, §3`; §Consequences cites `77gd` §Decision.

Splits (candidates; you decide):
- *Check what the skills make the agent do by evals* (candidate title, not drafted, no identifier drawn): split out of the old Consequences. It is a choice of its own, with options of its own (the record keeper reads every reply; evals that run the agent on cases; no check) and forces of its own (the eval questions kept apart from the agent that writes skill text, `ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`), and it would hold for a program with fixed prompts as well. Folded back, `6w7y` decides two things and its Context lacks the forces for the second.
- Not split, as already decided elsewhere: the write rules in the service (`dwfj`) and the agent reaching the service through recs-db (`jkhk`); both are now edges, not choices of `6w7y`.
- Not split: "the ubiquitous language in two tiers" names one bounded read; the two tiers are the projection feature's (`rework.org` line 76), not a choice this record makes.

Two accepted records rest on this one and were written before it: `ADR-20261015-q54w: The agent speaks in the ubiquitous language` ("The record keeper and the system meet through the agent") and `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` ("An agent asked for random characters repeats itself"). Neither needs a successor: the edges run from `6w7y` to them.

## Choices of form (for the record keeper to agree with the record)

Twelve choices. Each is marked **Settled** where a decision of yours since the draft (in `rework.org`) or an accepted record decides it, **Partly settled** where one decides part of it, and **Open** otherwise.

1. **Fields.** Open. `actor`, `scope`, `level`, `precondition` (only where there is one), `minimal_guarantee` and `success_guarantee` are string fields on the record. The same text sits under org headings in the record's text, in the order of Cockburn's template. Guarantees are fields, not parts, so they can't be the `from` of an edge. Their citations (`BR-…-4gs6`, `BR-…-5hxk`) hang on the record as a whole.
2. **Text and parts.** Open. The text is the whole use case, readable as it stands. The parts repeat the pieces a citation reaches, as the org load and change 1 do. What markup a record's text takes in the store is open (`rework-material/todo.md`).
3. **Keys, as Cockburn writes them.** Partly settled: `rework.org` line 60 keys a citation by Cockburn's keys as written (§3, §2c, §*a, §var 4). Open: the handling steps as keys of their own. A step is `1`…`5`. An extension's condition is an Extension part keyed `2a`. Each handling step is a Step part of its own, keyed `2a1`. The org load keeps the handling inside the extension's text (the dry run's `check citations` reports the old user workflows' citations at `5b` and `7a`, not `5b1` and `7a1`); `todo.md` lists "extension sub-steps as keys" as open. Keying the handling steps lets a UI record cite `4b1` and lets `2a1` carry a CALLS edge.
4. **Trigger, interests, variations.** Settled: `rework.org` line 151 makes the trigger and each interest a part of its use case, the interest linked to a stakeholder node shared across use cases; line 47 makes a teammate a record keeper; line 60 keys a variation `§var 4`. The trigger is a Trigger part keyed `trigger`. Interests are keyed `i1`… and tied to one Stakeholder node, `Record keeper`. The other record keepers on a team are an interest of that same stakeholder. A variation is keyed by the step it varies (`var 3`).
5. **Naming a sub use case.** Open (`todo.md`, "CALLS against CITES"). The step gives the use case's record name in backticks and carries a CALLS edge to it: `Create §5` to `Agree to a record change`, and `Create §2a1` to `Supersede a record`. Any other citation is a CITES edge from the part. A UL term used is a USES edge from the part.
6. **Black-box subjects.** Settled: `rework.org` line 48 (use cases are written black-box: the steps name the recs files, never the agent, a skill or the service). The system's steps have "the recs files" as their subject, and the actor's steps have "the record keeper".
7. **Conditions and handling.** Open. A condition is a phrase that ends at the colon. Handling ends with "continue at N", "back to N", "the use case ends" or "the use case ends in failure".
8. **A failed subfunction rolls up.** Partly settled: `rework.org` lines 56-57 (a proposed record is revised) make Agree `2a` (rewording) a loop inside the subfunction, not an exit. Open: the roll-up of the exits. Each failure exit of `Agree to a record change` is one extension of the caller's step that names it: `Create §5a`–`§5c` for Agree `2b`, `3a` and `4a`. The condition names the exit. Cockburn's form handles a loop by its "back to N" and rolls up only an exit.
9. **Business rule.** Partly settled: `rework.org` lines 33 and 37 (one plain `Rule:` line, then Wynne's examples) and line 189 (an example cites the UI record that holds the message a person sees). Open: the `Rule:` line repeated as a `rule` field, and the examples as Example parts keyed `1`…, each a Wynne card: "The one where…", Given/And, When, Then/And.
10. **UI record.** Settled: `rework.org` line 183 (a UI record cites the steps and extensions it presents by a list of keys) and line 193 (the agent's reply at a step has a UI record holding only what the steps do not say: layout, and how each citation is written). It opens with a "Presents" line that names the keys it presents, and its CITES edge to the use case carries those keys as sections.
11. **Level of the subfunction.** Open. It reads "Subfunction (to confirm)" until you set it.
12. **Scope.** Settled: `rework.org` line 48. "The recs files: the skills, recs-db and the service (black-box)".

## Findings on the use cases and business rules (not changed; for you to decide)

Measured against the accepted changes 1 and 2 and the write rules in `service/priv/rules/`. Nothing below is changed in the draft.

1. `Create a record` i5 promises more than any step gives. Its second clause, "nothing stands that was agreed against records that no longer stand", is met only for a record the change supersedes (`Create §4b`, `Agree §3a`, `bz1d`). `dpfk` §Consequences checks a record change "against the records as they stand when the service applies it", and no write rule looks at a record the change only cites or uses: change 2's open question ("The one where Mara redefines Projection while Ola's successor waits", `change-2-history-in-the-graph.md`) is this case, under its option (a). Either i5 is narrowed to superseded records, or that question is settled as its option (b) and a step or extension carries it.
2. `Agree to a record change §4` cites `qd7w` §Decision for "in one change". `qd7w` gives the change its one stamp; "whole or not at all", which `Agree` i2 asks for, is `dpfk` §Consequences ("A record change is written whole or not at all"), and no edge reaches `dpfk`. Whether a use case cites an architectural decision at all is open (below).
3. `Create §4c1` names three rules (`2j6n`, `xzqx`, `wppm`), and `Agree §4a1` two. The service also refuses by `identifier_form` and `identifier_unique` (`Create §4a` handles the second; no business rule or extension carries the first: the identifier `UL-20261128-oqee` was refused by it in an earlier dry run), and by `revise_only_proposed` (the candidate *Only a proposed record is revised*, open below). `retirement_gives_reason` does not bear on Create.
4. `Create §4b1` and `Agree §3a1` tell the record keeper "which change took it". Under `qd7w` §Consequences a change carries nothing beyond its stamp ("who sent it, and why, is recorded nowhere, which we accept"), so the change is named by its stamp and the records written at it. The steps hold; `UI-20261128-ekje` says nothing of how a change is named.
5. `Create §5b1` goes back to 2 after `Agree §3a1` ends in failure, and the proposed records of the first attempt stay Proposed with no step that abandons or revises them. A second attempt from step 2 drafts new records beside them.
6. `Create a record`'s minimal guarantee, "a proposal that does not stand is kept", holds for an abandoned record (`Abandoned`: "Its text stands as written"), but a revised proposal keeps none of its earlier wordings (`ADR-20261128-agq7` §Consequences, "its earlier wordings are not kept, a cost we accept"). "Kept" reads as all of it.
7. `Create §4a1` cites `77gd` §Consequences for drawing again; that section reads "a draw that an existing record file already carries is drawn again", and under `0x9q` a record has no file. The service's `identifier_unique` checks the records database. `77gd` is not superseded by any accepted change.
8. The scope names "the service", and `dpfk` §Decision "a service, shipped with the recs files". `Create` and `Agree` have no extension for the service being down, which `dpfk` §Consequences states ("no client changes the records while it is down"). Listed as open below.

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

Standing records and `AGENTS.md` only, quoted exactly from the files as they stand, with their lines; superseded records, plans and knowledge-base entries are left as written (`BR-20261128-h8h7`). Each item names the record of this change that falsifies it, or, for items 10-12, the accepted record that does and whose replacements are held. None is written before you agree. Where change 1's or change 2's list already replaces part of a sentence, the item says so.

Count: 12 items. 9 are falsified by the records of this change: 5 in `AGENTS.md` (items 1-5), 2 under `docs/` (item 6, and item 9, which covers four citing sites in three user workflows), and 2 in `docs/vision.org` (items 7, 8). 3 are falsified by the accepted `UL-20261128-x9mt: Abandoned` (items 10-12), listed here because no other list carries them.

### Falsified by the records of this change

Items 1-3 are falsified by the change as a whole: `Create a record`, `Agree to a record change`, the ten business rules and the two UI records are the first records of the use case, business rule and UI categories.

1. `AGENTS.md:19-24`, the list of projections, which has no use case or business rule category:
   ```
   - **Vision** — `docs/vision.org`, a single file: no projection, no identifiers
   - **Ubiquitous language** (UL) — `docs/ubiquitous-language.org`
   - **Architectural decisions** (ADR) — `docs/architectural-decisions.org`
   - **Features** (F) — `docs/features.org`
   - **User workflows** (UW) — `docs/user-workflows.org`
   - **Message catalog** (MSG) — `docs/message-catalog.org`
   ```
   Replacement: add `- **Use cases** (UC) — recs-db projection UC` and `- **Business rules** (BR) — recs-db projection BR`, in change 1's wording (`recs-db projection <KIND>`). UI records have no projection (`rework.org` line 179), so no line is added for them. `User workflows` and `Features` stay while records of those kinds stand.
2. `AGENTS.md:264-265`:
   ```
   A user workflow record may refer to feature records, message catalog records,
   ubiquitous language records, as well as other user workflow records.
   ```
   Replacement, added beside it:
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
4. Falsified by `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct`, whose Context cites `Create a record §2, §3`. `AGENTS.md:270-271`:
   ```
   An architectural decision record may refer to ubiquitous language records and other
   architectural decision records.
   ```
   Replacement: "An architectural decision record may refer to ubiquitous language records, other architectural decision records, and the records its argument rests on." (`rework.org` line 150.)
5. Falsified by `Agree to a record change §4` (every proposed record of the change accepted, and every record it supersedes superseded, in one change), resting on `0x9q`, `zvqv` and `qd7w`. `AGENTS.md:165-170`:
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
   record that holds a sentence it falsifies, and then shown to the record keeper
   with every sentence it falsifies and the wording that replaces each: they agree
   to a record that exists. Nothing stands before they agree. Accepting it, once
   they have, accepts the record and its successors in one change.
   ```
6. Falsified by `Create a record §2`, which places a record among use case, business rule, UI, style guide, data description, input/output format, ubiquitous language and architectural decision. `docs/ubiquitous-language/ul-20261015-es61-placement-tests.org:5-7` (`UL-20261015-es61: Placement tests`):
   ```
   The two questions that settle a record's category: whether describing it
   names a verb, an argument or a sequence of events, and whether its word
   would survive a change of realization.
   ```
   Replacement: waits on the triage (`rework.org` line 41).
7. Falsified by the scope of `Create a record` and `Agree to a record change` ("The recs files: the skills, recs-db and the service"). `docs/vision.org:4`:
   ```
   The Recs Files are a set of skills that instruct an agent to keep the truth
   ```
   Candidate: "The Recs Files are a set of skills, with recs-db and the service they work through, that instruct an agent to keep the truth". The vision is a single file and changes in place at your direction.
8. Falsified by `UI-20261128-5qtt` and `UI-20261128-ekje`, records of a category with no projection. `docs/vision.org:6-7`:
   ```
   belongs to a category, and each category's records are read through a
   projection named after it. A realization may be code, skill text, or other
   ```
   Candidate: "belongs to a category, and the records of most categories are read through a projection named after the category."
9. Falsified by `Create a record`, which supersedes `UW-20261014-8c8f: Create a record`: the standing records that cite the superseded one. Each repoint is a successor of the citing record (`zvqv`), a second-order effect (open, below). `check citations` in the dry run reports the same four sites.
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

### Falsified by the accepted `UL-20261128-x9mt: Abandoned` (replacements held)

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

### Dropped from the last list

- Old item 6 (`UL-20261015-fdb5: Rejected`'s own text): superseded by `Abandoned`, accepted.
- Old item 6c (`ADR-20261015-70tz: A record change is one commit of its own`, line 15, "accepts or rejects it"): `70tz` is superseded by `qd7w`, accepted; the same words in `AGENTS.md:172-174` are change 2's (`qd7w` item 2).
- Old item 6d, its parts in `F-20261014-pbwk`, `F-20261026-tacr` and `UW-20261014-8c8f`; old item 13 (`UW-20261014-8c8f` lines 31-32, "Agent redrafts"); old item 15 (`F-20261014-pbwk` lines 10-11): sentences of records this change supersedes. Their successors here carry Abandoned and revising.
- Old item 11 (`UL-20261015-yr9q: Clarification`): change 2's list retires it (`zvqv` item 6, "there being no clarification").
- Old item 12 (`ADR-20261015-nz3v: A changed decision is a new record that supersedes the old`, Decision): superseded by `zvqv`, accepted.
- Old item 14 ("Record keeper rewords the draft … Agent redrafts" in six other user workflows): not false, as it said; moved to the checks below.

### Checked and still true

- `UL-20261015-3h0t: Agent` ("The model that the recs files instruct, which drafts and writes record changes at the record keeper's direction"), `docs/vision.org:14-16` (including "The agent is what the skills instruct"), and the Context of `ADR-20261015-q54w` ("The record keeper and the system meet through the agent"), against `6w7y`.
- `UL-20261015-qzvs: Proposed` ("written for the record keeper's agreement, before they have given it" fits a record that is revised).
- `AGENTS.md:488-491` ("Never write a new term into any file … before the record keeper has agreed to that specific word"), against `BR-20261128-a7j8`.
- "Agent redrafts" at `uw-20261014-wewg-supersede-a-record.org:35`, `uw-20261014-q1yj-clarify-a-record.org:29`, `uw-20261014-zb7e-retire-a-record.org:27`, `uw-20261014-svb1-rename-a-term.org:30`, `uw-20261014-c2yr-redefine-a-term.org:30` and `uw-20261015-nqdn-start-a-projects-records-from-its-realization.org:30` (all under `docs/user-workflows/`): redrafting a proposed record is revising it; each is rewritten when its use case is brought into the new shape, and `Agree to a record change §2a1` carries the ones that call it.

What falls to changes 1, 2 or 3 and not to this change is left to their lists: the projection lines and files, `:SUPERSEDES:` drawers, commits, clarification, and the EARS form.

### Skills (left behind, as the reification is; listed apart)

- `skills/recs-writing-records/SKILL.md:20-27`: the categories table has no use case, business rule or UI. "User workflows" and "Features" still read as the forms.
- `:54`: "Draft it, write it to disk as Proposed, and commit it alone."
- `:58`: "If a record file in the category's directory already carries the identifier, draw again; read the directory…". The line under its projection's Proposed heading is part of the same sentence.
- `:60`: "If the record keeper declines, mark the record Rejected and remove its line from its projection; its file and its identifier stay". Under `Agree to a record change §2b1` the record is Abandoned, and the projection part is gone.
- `:61`: "Mark the record Accepted, move its line out from under the Proposed heading, and write every falsified sentence's replacement. Run `recs-db sync` … `recs-db stale-citations`". `recs-db` has no `sync` or `stale-citations` now (`check citations`), and the replacements are successors accepted in one change.
- `:72`: "A projection lists standing and proposed records, the proposed ones under its Proposed heading".
- `:112-113`: commit before a falsified sentence is left; one commit.
- "user workflow" appears in `recs-brainstorming` (4), `recs-kickstart` (3), `recs-executing-plans` (2), and once each in `recs-writing-records` (its categories table, `:26`), `recs-subagent-driven-development`, `recs-test-driven-development` and `recs-writing-plans`. These are for the UW→UC sweep, not this change alone.

## Dry run

Run 2026-11-28, after changes 1, 2 and 3 were applied to the records database, on a throwaway store in the session's scratchpad; the standing store was not used. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` (no refusals). The service ran against it with `RECS_STORE=<scratch>/store RECS_PORT=4791 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17688 mix run --no-halt`, and each command ran from `recs_db/` with `./recs-db --service http://127.0.0.1:4791`. Into the throwaway store, in order, each exit 0: `ul-abandoned.json` proposed and `UL-20261128-x9mt` accepted; `change-1-records-in-relate.json` proposed and its seven records accepted; `change-2-history-in-the-graph.json` proposed and its five records accepted; `ADR-20261015-p3cx` retired with the reason in `change-3-retire-ears.md`. Its ADR projection then matched the standing store's: `0v6s`, `70tz`, `nz3v` and `p3cx` gone, the twelve change 1 and 2 records standing.

```
== check form create-a-record.json (with the redrafted 6w7y)
The change would be applied; nothing was written.
exit 0
== control: 6w7y citing ADR-20261128-dwfj §Rationale, which does not exist
The service refused the change:
  cited_section_exists
    record: ADR-20261128-6w7y, referenced: ADR-20261128-dwfj, section: Rationale
exit 1
== check citations, before Create
ADR-20261015-dytn: Each term is a record of its own, at Context, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
exit 1
== check citations, after create-a-record.json was proposed and its 15 records accepted (throwaway store only)
ADR-20261015-dytn: Each term is a record of its own, at Context, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nkb5: Realize a change to the system, at 5b, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nqdn: Start a project's records from its realization, at 5, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
exit 1
```

What `check citations` says of Create:
- No record of this change cites a record that no longer stands. Every record it cites (`ADR-20261015-q54w`, `ADR-20261026-77gd`, `ADR-20261128-dwfj`, `ADR-20261128-jkhk`, `ADR-20261128-qd7w`, `F-20261028-1mkt`, `UW-20261014-wewg` and the UL terms) stands, and none of them is reported.
- The two citations of `nz3v` (in `dytn` and `y9zt`) stand already, from change 2; no record of Create cites `dytn` or `y9zt`.
- The four citations of `UW-20261014-8c8f` are falsified sentence 9: they go stale the moment Create is accepted, unless their successors come in the same change (open, below). The org load keys two of them at the extension (`5b`, `7a`), not the handling step (`5b1`, `7a1`): choice of form 3.
- `check citations` reads only the records; the evals' citations of `pbwk` and `tacr` ("What it dissolves") are not checked by it.

The service was stopped by its pid; its `relate serve` exited with it, and no relate process was left.

What the write rules let through or can't check:
- **A successor of a different kind is not refused.** A UC superseding a UW and BRs superseding Fs pass. That is what `rework.org` line 61 calls for. No rule compares kinds in either direction.
- **An acceptance whose predecessor someone else superseded in the meantime is refused** (`BR-20261128-bz1d` example 3): since 53af099 the service passes every stored `supersedes` of an accepted record to `supersedes_standing.cypher`, which refuses a predecessor whose latest status before the stamp is not Accepted. Read from the code, not run: `check form` sends only proposals.
- `status_move.cypher` allows a new record to be Proposed, Proposed to Accepted or Abandoned, and Accepted to Superseded or Retired.
- Revising a proposed record is not a status move; `revise_only_proposed.cypher` refuses revising a record that is not Proposed, and no business rule of this change states it (open). Nothing here dry-ran `Agree to a record change §2a1`.
- No write rule realizes the Lean compile of `Create a record §3b` yet.
- `check form` can't dry-run accept, abandon or retire; accepting Create into the throwaway store, above, ran the acceptance rules on it once.

## Settled since the first draft

- **A reworded proposal is revised** (`rework.org` lines 56-57, "Every record is immutable except a proposed one"; "Editing a proposed record is revising it"). The question "The one where Ola rewords the proposed rule" (options (a) Withdrawn, (b) Rejected, (c) superseded) is answered by none of them: a rewording edits the proposal in place, with the same identifier and no status change. `Agree to a record change §2a, §2a1` reads "The record keeper rewords the draft" / "The recs files revise the proposed records of the change as the record keeper reworded them; back to 1." The loop stays inside the subfunction, so `Create a record` has no extension for it (choice of form 8). A revised record's `recorded_at` becomes the stamp of the revision, and no earlier wording is kept (`ADR-20261128-agq7` §Consequences). No business rule or UI record is falsified by it: `bz1d` example 2 (a successor to a record that is only Proposed is refused) is the reason to revise instead; `wppm` counts status changes, and a revision makes none; `UI-20261128-5qtt` already ends by asking the record keeper to "agree, reword or decline".
- **A proposal that is not accepted is Abandoned** (`rework.org` line 58), accepted as `UL-20261128-x9mt: Abandoned`; the command is `abandon` (line 59). `UL-20261015-agvt: Withdrawn` names only an accepted record that no longer holds, the parent of `Retired` and `Superseded`; `BR-20261128-xzqx` has no move to Withdrawn, and the service's `withdraw` operation is gone.
- **The verb for editing a proposal is revise** (`rework.org` line 57), over "reshape" and "amend".
- **A change is named by its stamp** (`qd7w` §Consequences: "who sent it, and why, is recorded nowhere, which we accept"), so "which change took it" (`Create §4b1`, `Agree §3a1`) names its stamp and the records written at it (finding 4). Dropped from the open list.

## Open

- Finding 1: narrow `Create a record` i5 to superseded records, or settle change 2's open question on the point a record change is based on as its option (b), with a step that carries it.
- Whether a business rule states that only a proposed record is revised (candidate title: *Only a proposed record is revised*), beside `BR-20261128-bz1d: Only a standing record is superseded`. No accepted record states it; `revise_only_proposed.cypher` realizes it.
- The candidate split from `6w7y`, *Check what the skills make the agent do by evals*: drafted as a record of its own, or left unrecorded.
- Whether a rewording that needs a new term, or a different category, or changes which sentences are falsified, is handled inside `Agree to a record change §2a1` or sent back to `Create a record`; `Agree §3b` catches only a falsified sentence found at validation.
- Whether `UL-20261015-4pyj: Record change` ("Creating, superseding, retiring or clarifying a record") includes the revising of a proposed record (change 2's list replaces it with "Creating, superseding or retiring a record" and leaves this open too).
- Whether the citations of `Create a record` in `Realize a change to the system`, `Start a project's records from its realization` and `Answer a question the agent raises` are repointed in this change, by successors of those three user workflows before their own import, or are left citing a superseded record (falsified sentence 9; `check citations` lists them once Create is accepted).
- What becomes of the proposed records of an attempt that `Agree §3a1` ends in failure, when `Create §5b1` goes back to 2 (finding 5).
- Whether the minimal guarantee's "a proposal that does not stand is kept" means its last wording only (finding 6).
- Map Q1: whether `cjkm` waits for Rename and Redefine, or all its successors come in this change.
- Map Q2: `0ymh` §1 and `tacr` §2, §3, §5 rest on standing records that don't change (`Record`, `77gd`, and `Abandoned`, now accepted).
- Map Q3: what holds each category's form (`Create a record §3` and var 3).
- Map Q4: the example under `tacr` §2.
- Map Q7: whether Create names the terms whose meaning a new record moves (`cjkm` §2).
- Review Q3: whether "every sentence it falsifies" reaches skills, `AGENTS.md` and code, or only the records.
- What becomes of a proposal when the record keeper leaves before answering: it stays Proposed with no exit.
- Whether a record another record keeper accepts during the change, and that decides the same thing, is detected: no rule says what "decides the same thing" means to a check.
- Whether the service being down is an extension (`*a`) of these use cases (`dpfk` §Consequences: "no client changes the records while it is down"; finding 8).
- Whether a use case may cite an architectural decision (`Create §4a1` cites `77gd`; `Agree §4` cites `qd7w`, and finding 2 would add `dpfk`).
- Whether a business rule carries `identifier_form` (finding 3).
- Whether `Create §2b` names `UW-20261028-838j: Answer a question the agent raises`, as the review proposes, rather than its own 2b1–2b2.
- Whether "Choose a word for a new concept" is pulled out now; `Create §3a` carries it inline.
- The level of `Agree to a record change` (choice of form 11).
- The successor of `UL-20261015-es61: Placement tests`, which waits on the triage (falsified sentence 6).
- `docs/vision.org:4` and `:6-7`, against the scope decision and UI records having no projection (falsified sentences 7, 8).
