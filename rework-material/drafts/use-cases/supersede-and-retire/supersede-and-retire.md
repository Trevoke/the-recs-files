# Supersede an accepted record and Retire an accepted record, brought into the new shape (draft)

Draft, 2026-12-01. Nothing here is a record change: nothing is proposed, nothing under `docs/` is edited. It was proposed and accepted into a throwaway store only (see "Dry run").

## Reading guide

The 6 records of this change, in reading order. Each is in full under "The records, in full", with its edges.

The user goals:
1. `UC-20261201-crpq: Supersede an accepted record` (successor of `UW-20261014-wewg: Supersede a record`)
2. `UC-20261201-pgm5: Retire an accepted record` (successor of `UW-20261014-zb7e: Retire a record`)

The summary, re-issued so that its variation calls the two:
3. `UC-20261201-aq10: Change the standing records` (successor of `UC-20261128-r2ff: Change the standing records`, text unchanged)

The business rules:
4. `BR-20261201-12m5: A record is retired with the reason it no longer holds`
5. `BR-20261201-agt1: A citation follows what it rests on into the successor`

The UI record:
6. `UI-20261201-r9dj: The reply that shows a proposal` (successor of `UI-20261128-5qtt: The reply that shows a proposal`)

Count by kind: 3 UC, 2 BR, 1 UI. No UL, ADR, DD, IO, SG or PERF record: no step needs a word the ubiquitous language lacks, no decision of how the recs files are built is made, and the replies at the new refusal steps are those of `UI-20261128-63jj` and `UI-20261128-ekje` (see "Held").

Then, in this order: the change; how it was drafted; vision reach; the records, in full; what it dissolves; the records superseded; invalidated sentences; overlap with Redefine, Rename and Clarify; dry run; open questions, framed.

### Open

Blocking agreement, framed at the end of this file ("Open questions"):
- Q1. A retirement through a proposal is accepted by `Agree to a proposal`, whose success guarantee, its §5a and `Validate a proposal against the standing records §1` name only what a proposal supersedes: successors now (a cascade through most of the 28 accepted records) or held.
- Q2. The Used by lines of `Draft a record in its category's form` and `Find the sentences a proposal invalidates` omit the new callers: a successor of either cascades through every caller.
- Q3. `F-20261027-v2mt §1, §3`'s half that reaches citations outside the records (code comments, evals, skill text): dropped from the records, or carried by the successor of `Realize a change to the system`, which would hold `v2mt` back.
- Q4. Where `Redefine a term` and `Rename a term` sit against `Supersede an accepted record`.

To confirm at the reading (agreeing to the records as drafted confirms them; none needs a decision first):
- `Retire an accepted record §3a2` fails ("the use case fails"): the record keeper's goal, the retirement, is not delivered when they supersede instead (`rework.org` "Actors", the line on endings). `§3a2a` lets them keep the retirement, the validation being advice.
- `Supersede an accepted record §2a1` and `Retire an accepted record §2a1` go back to 1: the record named no longer stands, so the record keeper names the record anew (a successor Mara accepted, say). Their `§5a2` go back to 2, as `Create a proposal §6a2` goes back to its own validation.
- `Supersede an accepted record §5b1` goes back to 3 (redrafting, as `Create a proposal §6b1` goes back to its drafting step); `Retire an accepted record §5b1` goes back to 4, since the retirement and its reason are the record keeper's words and only the successors are redrafted.
- A citation of a superseded record is an invalidated sentence, as `ADR-20261128-zvqv §Consequences` has it ("a citation the sweep repoints, held in an accepted record, is replaced by a successor of that record") and as the accepted change's invalidated sentence 9 treated the citations of `Create a record`. So Supersede has no step of its own for repointing: `Find the sentences a proposal invalidates` finds the citing records, and `BR-20261201-agt1` sits at `Supersede an accepted record §4`.
- `UC-20261201-aq10: Change the standing records` is in this change, its text word for word, its two CALLS edges from `var 1` repointed. `rework.org` ("A use of a term follows the term's lineage") says a citation "still needs a successor when what it cites is superseded"; nothing cites `UC-20261128-r2ff`, so the successor cascades no further.
- `UI-20261201-r9dj` keeps every agreed line of `UI-20261128-5qtt` word for word and adds three (candidates): the "Supersedes [record name of each record it supersedes]." line, the "Retires [record name]:" line with the reason, and the opening for a proposal that only retires. Two examples are added.
- Map Q2 (`rework-material/drafts/dissolve/map.md`), still open, is taken as the accepted change took it for `F-20261014-0ymh §1`: a section a standing record already says, and that does not change, lands on that record (`F-20261027-jtb9 §3` on `UL-20261015-sc9n: Superseded`; `F-20261015-wxwj §2` on `UL-20261015-t5vd: Retired`; `F-20261027-v2mt §5` on `ADR-20261015-engp` and `BR-20261128-h8h7`; `F-20261027-v2mt §6` on `Validate a proposal against the standing records §2, §2a`).
- `Supersede an accepted record var 3` ("The successor replaces one record, or several at once.") is a variation, not an extension: what follows is the same (knowledge base, `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`, "Variations").
- `Supersede an accepted record §3` names the subfunction with a word swapped inside the phrase, "_drafts the successor in its category's form_", as `Revise a proposal §3` has "_finds the sentences the proposal now invalidates_".
- `BR-20261201-12m5`'s rule says "a sentence"; the write rule `retirement_gives_reason` refuses only an empty reason.

Agreed before this draft, and kept: the titles `Supersede an accepted record` and `Retire an accepted record` (`rework.org` "Actors", the record keeper's user goals); that retiring goes through a proposal (option (b)); every line of `UC-20261128-r2ff` and the agreed lines of `UI-20261128-5qtt`. Every other title and wording is a candidate.

Held (not blocking agreement):
- The service cannot hold a pending retirement in a proposal (`rework-material/todo.md`, "Later"): `retire` moves a record to Retired at once. `Retire an accepted record §5` proposes the retirement, as decided; until the service card is done, no write realizes that step, and the dry run proposed and accepted only the six records.
- `recs-db show` of a superseded record does not name its successor (`rework-material/todo.md`, "Later"); the dry run used `lineage`.
- No UI record presents `Supersede an accepted record §2a1, §4a1, §5a2, §5b1` or `Retire an accepted record §1a1, §2a1, §3a1, §5a2, §5b1`. The replies at §5a2 and §5b1 of each are those of `UI-20261128-63jj` and `UI-20261128-ekje`, whose Presents lines would need the new keys; a successor of either cascades into the business rules whose examples cite them (`bz1d`, `2j6n`, `xzqx`, `wppm`) and from there into every use case that cites those. "The use case changes first and the UI follows" (`rework.org`, "No interface decision records"), so these are work for the UI to catch up on.
- `F-20261014-cjkm` stays held back, as the accepted change left it: its §1 and §4, on which the old steps 2 relied, are already carried by `Find the sentences a proposal invalidates`, which both new use cases name; §2 and §3 wait for `Redefine a term` and `Rename a term` (map Q1, Q7; Q4 here).
- `F-20261015-jgec` stays held for the change that abolishes clarification (map Q5). `Supersede a record §1a`, which relied on its §1, is dropped (see "What it dissolves").

## The change

| Record | Kind | Level | Supersedes |
|---|---|---|---|
| `UC-20261201-crpq: Supersede an accepted record` | UC | User goal | `UW-20261014-wewg`, `F-20261027-jtb9`, `F-20261027-v2mt` |
| `UC-20261201-pgm5: Retire an accepted record` | UC | User goal | `UW-20261014-zb7e`, `F-20261015-wxwj`, `F-20261027-v2mt` |
| `UC-20261201-aq10: Change the standing records` | UC | Summary | `UC-20261128-r2ff` |
| `BR-20261201-12m5: A record is retired with the reason it no longer holds` | BR | | `F-20261015-wxwj` |
| `BR-20261201-agt1: A citation follows what it rests on into the successor` | BR | | `F-20261027-v2mt` |
| `UI-20261201-r9dj: The reply that shows a proposal` | UI | | `UI-20261128-5qtt` |

Every successor of each feature it supersedes is in this change, since the write rules let a record be superseded only once (`supersedes_standing`): `v2mt` by the two use cases and `agt1`, `wxwj` by `Retire an accepted record` and `12m5`, `jtb9` by `Supersede an accepted record`. Map Q1 does not bite.

Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/`, `rework.org` and the records database: none is used.

Rests on the accepted records: the 28 of `Change the standing records` (accepted 2026-11-29 at stamp 2026-11-29T18:41:56.165574518Z), changes 1 and 2, change 3, `UL-20261128-x9mt: Abandoned` and `UL-20261128-yyb8: Invalidated sentence`; in particular `ADR-20261128-zvqv: Every change to an accepted record supersedes it` (there is no clarification; a citation the sweep repoints is replaced by a successor of the record that holds it).

## How it was drafted

Matched to `rework-material/drafts/use-cases/change-the-standing-records/`, record by record: the fields, the order of Cockburn's template, the keys, "continue at N", "back to N", "the use case succeeds" and "the use case fails", the step subjects, the Business rules field, the JSON form `service/lib/recs_service/change.ex` accepts, and the edges (USES from each step to each UL term it uses, CALLS from a step that names a use case, CITES to a business rule from the step that needs it, a record-level USES edge to `Recs files`).

1. **The two user goals end at the proposal.** `Change the standing records §var 1` makes a proposal that supersedes or retires a record a variation of creating one: the proposal is made at the summary's step 1, and reviewed and agreed at its step 2. So each new use case is `Create a proposal` for its kind of change: the record keeper says what; the agent validates, drafts (or, to retire, validates that nothing replaces the record), _finds the sentences the proposal invalidates_ and proposes; the recs files refuse what a write rule refuses. Showing, rewording, declining, agreeing and the sweep at the acceptance are the goals of `Review a proposal`, `Revise a proposal`, `Abandon a proposal` and `Agree to a proposal`, so the old steps 3 to 5 and extensions 3a, 3b and 5a leave the two use cases ("What it dissolves").
2. **Reused by citation**: `Draft a record in its category's form` (`Supersede an accepted record §3, §3a1`, which brings its new-term and Lean extensions with it, so the old `Supersede a record §2c` has its home there); `Find the sentences a proposal invalidates` (`§4` of each: its §1 already reads "a record the proposal supersedes or retires"); `BR-20261128-bz1d`, `BR-20261128-2j6n`, `BR-20261128-xzqx` and `BR-20261128-wppm` at the validation and the refusals, as `Create a proposal` cites them.
3. **Validation is the agent's, and advice; only the proposing binds** (`rework.org` "Actors"). Each use case's step 2 validates that the record still stands; the recs files refuse at §5a1 (`bz1d`, and for a retirement `xzqx`) and §5b. `Retire an accepted record §3` validates that nothing replaces the record (the difference of `UL-20261015-t5vd: Retired`, "a withdrawn record that nothing replaces"), and the record keeper may keep the retirement (§3a2a).
4. **New business rules**, where a step needed a rule no record held:
   - `BR-20261201-12m5`, the rule the write rule `retirement_gives_reason` realizes, which no business rule carried (the accepted change's finding 4 named three such write rules; this is a fourth). It gives `UI-20261128-ekje` a record name to give when a retirement with no reason is refused. Its examples are one allowed case and one refusal, either side of the rule (knowledge base, `Published business rules are one short sentence in the domain's words, and their examples sit either side of the rule`).
   - `BR-20261201-agt1`, from `F-20261027-v2mt §2` (the map's BR-section-repoint). Its third example is the counter-case the record keeper decided, "A use of a term follows the term's lineage" (`rework.org` "Change, supersession, citation"), so the rule's edge is shown: a record that only uses a term needs no successor for that use.
5. **The UI record.** `UI-20261128-5qtt` showed a proposal's records and invalidated sentences, and nothing of what a successor supersedes or of a record the proposal retires; a proposal from either new use case could not be shown by it. Nothing cites it, so its successor is in this change alone.

## Vision reach

| Interest | Vision line it reaches |
|---|---|
| `Supersede an accepted record` i1 | `docs/vision.org:15-16` "Changing their mind safely, where a change leaves an older sentence untrue and nobody sees it until it breaks something."; `:4-5` "records that never contradict one another" |
| `Supersede an accepted record` i2 | `docs/vision.org:9` "the person or team whose job is to manage a project's records" |
| `Retire an accepted record` i1 | `docs/vision.org:15-16`, as above; `:4-5`, as above |
| `Retire an accepted record` i2 | `docs/vision.org:9`, as above |
| `Change the standing records` i1, i2 | as `UC-20261128-r2ff`, unchanged |

`BR-20261201-12m5` reaches an interest through `Retire an accepted record §1a1, §5b1`; `BR-20261201-agt1` through `Supersede an accepted record §4`; `UI-20261201-r9dj` through `Review a proposal §3` and `Agree to a proposal §2`, as `5qtt` did. The vision has been rewritten since the accepted change drafted its own table (commit 842c47a); the line numbers here are those of `docs/vision.org` as it now stands.

## The records, in full

### `UC-20261201-crpq: Supersede an accepted record` (UC)

Supersedes: UW-20261014-wewg, F-20261027-jtb9, F-20261027-v2mt

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Minimal guarantee
The standing records are as they were.

** Success guarantee
The proposal is made: the successor proposed, with a successor proposed for each record that holds a sentence it invalidates.

** Stakeholders and interests
- i1. Record keeper – wants what has changed in a standing record drafted as its successor, with every sentence the change invalidates found.
- i2. Record keeper – wants no other record keeper's change lost or overwritten.

** Main success scenario
1. The record keeper tells the agent which standing record to supersede, and what has changed in what it decides.
2. The agent validates that the record still stands.
3. The agent _drafts the successor in its category's form_.
4. The agent _finds the sentences the proposal invalidates_.
5. The agent proposes the successor, with a successor for each record that holds an invalidated sentence.

** Extensions
2a. The record no longer stands:
    2a1. The agent names the record and the change that took it out of standing; back to 1.
3a. Only part of what the record decides has changed:
    3a1. The agent _drafts a record in its category's form_ for the part that still holds, in its own words; continue at 4.
4a. The agent cannot tell which sections of the successor carry what a citation rests on:
    4a1. The agent shows the record keeper the citation.
    4a2. The record keeper names the sections; continue at 5.
5a. A record the proposal supersedes no longer stands:
    5a1. The recs files refuse the proposal.
    5a2. The agent names the record and the change that took it out of standing; back to 2.
5b. A write rule refuses the proposal:
    5b1. The agent tells the record keeper each rule that refused it and what it found; back to 3.

** Technology and data variations
var 3. The successor replaces one record, or several at once.

** Business rules
- 2: `BR-20261128-bz1d: A successor replaces only a standing record`
- 4: `BR-20261201-agt1: A citation follows what it rests on into the successor`
- 5a1: `BR-20261128-bz1d: A successor replaces only a standing record`
- 5b1: `BR-20261128-2j6n: No citation joins a missing record or section`; `BR-20261128-xzqx: Only a proposed or an accepted record changes status`; `BR-20261128-wppm: One status change per record per record change`
```

Edges: 1 uses UL-20261015-5dhq; 1 uses UL-20261015-b7wy; 1 uses UL-20261128-xstz; 2 cites BR-20261128-bz1d; 2 uses UL-20261015-b7wy; 2 uses UL-20261128-xstz; 3 calls UC-20261128-ezb8; 3 uses UL-20261015-5wrg; 3 uses UL-20261015-3avc; 3 uses UL-20261128-xstz; 4 calls UC-20261128-6gta; 4 cites BR-20261201-agt1; 4 uses UL-20261128-2rd1; 4 uses UL-20261128-yyb8; 4 uses UL-20261128-xstz; 5 uses UL-20261015-qzvs; 5 uses UL-20261015-5wrg; 5 uses UL-20261128-yyb8; 5 uses UL-20261128-xstz; 2a uses UL-20261015-b7wy; 2a1 uses UL-20261128-xstz; 3a uses UL-20261015-0twc; 3a1 calls UC-20261128-ezb8; 3a1 uses UL-20261015-3avc; 3a1 uses UL-20261128-xstz; 4a uses UL-20261027-1z2h; 4a uses UL-20261015-5wrg; 4a uses UL-20261015-aycy; 4a uses UL-20261128-xstz; 4a1 uses UL-20261015-5dhq; 4a1 uses UL-20261015-aycy; 4a1 uses UL-20261128-xstz; 4a2 uses UL-20261015-5dhq; 4a2 uses UL-20261027-1z2h; 5a uses UL-20261015-b7wy; 5a uses UL-20261128-2rd1; 5a1 cites BR-20261128-bz1d; 5a2 uses UL-20261128-xstz; 5b1 cites BR-20261128-2j6n; 5b1 cites BR-20261128-xzqx; 5b1 cites BR-20261128-wppm; 5b1 uses UL-20261128-xstz; var 3 uses UL-20261015-5wrg; var 3 uses UL-20261015-0twc; (record) uses UL-20261128-h0vf

### `UC-20261201-pgm5: Retire an accepted record` (UC)

Supersedes: UW-20261014-zb7e, F-20261015-wxwj, F-20261027-v2mt

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Minimal guarantee
The standing records are as they were.

** Success guarantee
The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record that holds a sentence it invalidates.

** Stakeholders and interests
- i1. Record keeper – wants a record that no longer holds taken out of the standing records with the reason why, and every sentence that rests on it found.
- i2. Record keeper – wants no other record keeper's change lost or overwritten.

** Main success scenario
1. The record keeper tells the agent which standing record no longer holds, and why.
2. The agent validates that the record still stands.
3. The agent validates that nothing replaces the record.
4. The agent _finds the sentences the proposal invalidates_.
5. The agent proposes the record's retirement with its reason, and a successor for each record that holds an invalidated sentence.

** Extensions
1a. The record keeper gives no reason:
    1a1. The agent asks the record keeper why the record no longer holds; continue at 2.
2a. The record no longer stands:
    2a1. The agent names the record and the change that took it out of standing; back to 1.
3a. Something replaces the record:
    3a1. The agent shows the record keeper what replaces it.
    3a2. The record keeper _supersedes the accepted record_; the use case fails.
    3a2a. The record keeper keeps the retirement: continue at 4.
5a. A record the proposal supersedes or retires no longer stands:
    5a1. The recs files refuse the proposal.
    5a2. The agent names the record and the change that took it out of standing; back to 2.
5b. A write rule refuses the proposal:
    5b1. The agent tells the record keeper each rule that refused it and what it found; back to 4.

** Business rules
- 1a1: `BR-20261201-12m5: A record is retired with the reason it no longer holds`
- 2: `BR-20261128-xzqx: Only a proposed or an accepted record changes status`
- 5a1: `BR-20261128-bz1d: A successor replaces only a standing record`; `BR-20261128-xzqx: Only a proposed or an accepted record changes status`
- 5b1: `BR-20261201-12m5: A record is retired with the reason it no longer holds`; `BR-20261128-2j6n: No citation joins a missing record or section`; `BR-20261128-wppm: One status change per record per record change`
```

Edges: 1 uses UL-20261015-5dhq; 1 uses UL-20261015-b7wy; 1 uses UL-20261128-xstz; 2 uses UL-20261015-b7wy; 2 cites BR-20261128-xzqx; 2 uses UL-20261128-xstz; 3 uses UL-20261015-0twc; 3 uses UL-20261128-xstz; 4 calls UC-20261128-6gta; 4 uses UL-20261128-2rd1; 4 uses UL-20261128-yyb8; 4 uses UL-20261128-xstz; 5 uses UL-20261015-qzvs; 5 uses UL-20261015-t5vd; 5 uses UL-20261015-5wrg; 5 uses UL-20261128-yyb8; 5 uses UL-20261128-xstz; 1a uses UL-20261015-5dhq; 1a1 cites BR-20261201-12m5; 1a1 uses UL-20261015-5dhq; 1a1 uses UL-20261128-xstz; 2a uses UL-20261015-b7wy; 2a1 uses UL-20261128-xstz; 3a uses UL-20261015-0twc; 3a1 uses UL-20261015-5dhq; 3a1 uses UL-20261128-xstz; 3a2 calls UC-20261201-crpq; 3a2 uses UL-20261015-5dhq; 3a2 uses UL-20261015-x3nr; 3a2 uses UL-20261015-0twc; 3a2a uses UL-20261015-5dhq; 5a uses UL-20261015-b7wy; 5a uses UL-20261128-2rd1; 5a1 cites BR-20261128-bz1d; 5a1 cites BR-20261128-xzqx; 5a2 uses UL-20261128-xstz; 5b1 cites BR-20261201-12m5; 5b1 cites BR-20261128-2j6n; 5b1 cites BR-20261128-wppm; 5b1 uses UL-20261128-xstz; (record) uses UL-20261128-h0vf

### `UC-20261201-aq10: Change the standing records` (UC)

Supersedes: UC-20261128-r2ff

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Summary

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
The standing records hold what the record keepers agreed to.

** Stakeholders and interests
- i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.

** Main success scenario
1. The record keeper _creates a proposal_.
2. The record keeper _reviews the proposal_.

** Extensions
2a. The proposal is abandoned: the use case fails.
2b. The proposal is deferred:
    2b1. The record keeper _agrees to the proposal_ in a sitting of its own.
    2b1a. The proposal is abandoned: the use case fails.
    2b1b. The proposal is deferred again: back to 2b1.

** Technology and data variations
var 1. The proposal adds a record, _supersedes an accepted record_ or _retires an accepted record_.
```

Edges: 1 calls UC-20261128-gbqx; 1 uses UL-20261015-5dhq; 1 uses UL-20261128-2rd1; 2 calls UC-20261128-d79g; 2 uses UL-20261128-2rd1; var 1 calls UC-20261201-crpq; var 1 calls UC-20261201-pgm5; var 1 uses UL-20261128-2rd1; var 1 uses UL-20261015-0twc; var 1 uses UL-20261015-x3nr; 2a uses UL-20261128-2rd1; 2a uses UL-20261128-x9mt; 2b uses UL-20261128-2rd1; 2b1 calls UC-20261128-4wsa; 2b1 uses UL-20261128-2rd1; 2b1a uses UL-20261128-2rd1; 2b1a uses UL-20261128-x9mt; 2b1b uses UL-20261128-2rd1; (record) uses UL-20261128-h0vf

### `BR-20261201-12m5: A record is retired with the reason it no longer holds` (BR)

Supersedes: F-20261015-wxwj

```
Rule: A record is retired only with a sentence that says why it no longer holds.

1. The one where Ola gives the reason
Given the architectural decision "Back up the records database every night" stands
When Ola proposes its retirement with the reason "The service does no backup."
Then the recs files propose its retirement with that reason

2. The one where Ola gives no reason
Given the architectural decision "Back up the records database every night" stands
When Ola proposes its retirement with no reason
Then the recs files refuse the proposal
```

Edges: (record) uses UL-20261015-t5vd; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-0twc; (record) uses UL-20261128-2rd1; 2 cites UI-20261128-ekje

### `BR-20261201-agt1: A citation follows what it rests on into the successor` (BR)

Supersedes: F-20261027-v2mt

```
Rule: A citation of a superseded record is repointed to the successor's sections that carry what the citing sentence rests on.

1. The one where the step is renumbered
Given the UI record "The reply that lists a term's uses" cites step 5 of the use case "Rename a term"
  And the successor of "Rename a term" says what step 5 said as its step 4
When Ola proposes that successor
Then the successor of "The reply that lists a term's uses" cites step 4 of it

2. The one where the record is split in two
Given the use case "Agree to a proposal" cites example 2 of the business rule "A proposal is agreed in one sitting"
  And Ola splits that rule into two successors, the second saying what example 2 said as its example 1
When Ola proposes the two successors
Then the successor of "Agree to a proposal" cites example 1 of the second successor

3. The one where a record only uses the term
Given the business rule "Defined words are not offered as candidates" uses the term "Term"
When Ola proposes a successor of "Term" that keeps its spelling
Then "Defined words are not offered as candidates" keeps its use of "Term", which follows the term to its successor
```

Edges: (record) uses UL-20261015-aycy; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-sc9n; 3 uses UL-20261015-jvrn

### `UI-20261201-r9dj: The reply that shows a proposal` (UI)

Supersedes: UI-20261128-5qtt

~~~~
Presents `UC-20261128-d79g §3: Review a proposal` and `UC-20261128-4wsa §2: Agree to a proposal`:
- `Review a proposal §3`: the proposal is shown for review
- `Agree to a proposal §2`: the proposal is shown for the record keeper's agreement

When the proposal is shown, the reply:
- opens by saying what the change proposes. Say 'This change proposes [number of records].' Where it also retires records, say 'This change proposes [number of records] and retires [number of records].', and where it only retires them, 'This change retires [number of records].'
- gives each proposed record by its record name, then its text exactly as the records database holds it, in a code block;
- after a successor, names each record it supersedes, by its record name. Say 'Supersedes [record name of each record it supersedes].'
- gives each record the change retires, by its record name, then its reason in a code block. Say 'Retires [record name]:'
- then, under 'Invalidated sentences', gives each invalidated sentence: the citation of its record, the sentence quoted exactly in a code block, the wording that replaces it in a code block, and the record name of the successor that holds it;
- where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records'
- marks a title or a word not yet agreed by '(candidate)' after it;
- ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'

When the proposal is shown again after a revision added a successor for an invalidated sentence that was not shown before, the reply opens instead by naming that sentence and the successor added for it, and marks that successor '(added)' after its record name; the rest is as when it is shown. Say 'This change also invalidates a sentence of [citation of its record], which was not shown before. [record name of the successor] is added to hold its replacement.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Agree to a proposal §2`, for a proposal of one record that invalidates no sentence:

    This change proposes one record.

    `BR-20261203-k7qd: A retired record names why it no longer holds` (candidate)
    ```
    Rule: A record is retired only with the reason it no longer holds.
    ```

    This change does not invalidate standing records

    Agree, revise, defer or abandon?

Example, at `Review a proposal §3`, for a proposal that retires one record and invalidates no sentence:

    This change retires one record.

    Retires `ADR-20261203-b4kn: Back up the records database every night`:
    ```
    The service does no backup.
    ```

    This change does not invalidate standing records

    Agree, revise, defer or abandon?

Example, at `Agree to a proposal §2`, for a proposal of one successor that invalidates no sentence:

    This change proposes one record.

    `BR-20261203-w2fn: A retired record names why it no longer holds, in one sentence` (candidate)
    ```
    Rule: A record is retired only with one sentence that says why it no longer holds.
    ```
    Supersedes `BR-20261203-k7qd: A retired record names why it no longer holds`.

    This change does not invalidate standing records

    Agree, revise, defer or abandon?
~~~~

Edges: (record) cites UC-20261128-d79g §3; (record) cites UC-20261128-4wsa §2; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261128-yyb8; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy; (record) uses UL-20261015-qzvs; (record) uses UL-20261128-2rd1; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-sc9n

## What it dissolves

### The old user workflows

| `UW-20261014-wewg: Supersede a record` | Carried by |
|---|---|
| Trigger | none: step 1 is the trigger, as in every accepted user goal (choice of form 13) |
| Minimal guarantee "Nothing stands before the record keeper agrees to it." | `Supersede an accepted record`'s minimal guarantee, "The standing records are as they were.", as `Create a proposal`'s |
| Success guarantee | `Supersede an accepted record`'s success guarantee (the proposal), and `Agree to a proposal`'s (it stands); "refers to its successor" is the supersedes edge, shown by `UI-20261201-r9dj`; "the only change to it" is `UL-20261015-sc9n: Superseded`; "every citation ... points at the successor" is the successors of the citing records, `§4`, `§5` |
| §1 | `Supersede an accepted record §1` |
| §2 | `§3` (drafts), `§4` (finds), `§5` (proposes); "with its line under the projection's Proposed heading" falls with change 1 |
| §3 | `Review a proposal §3`, `Agree to a proposal §2`, with `UI-20261201-r9dj` ("the old record's new status" is its Supersedes line) |
| §4 | `Agree to a proposal §3` |
| §5 | `Agree to a proposal §5` (accepted whole, under one stamp, the successors of the citing records with it); the projection lines fall with change 1 |
| §1a, 1a1-1a3 | dropped: there is no clarification (`ADR-20261128-zvqv §Consequences`); a change that keeps the record's intent is a successor too |
| §2a, 2a1 | `§3a, §3a1`; "assigns each citation to the successor whose half it meant" is `BR-20261201-agt1` at `§4` |
| §2b, 2b1 | `var 3` |
| §2c, 2c1, 2c2 | `Draft a record in its category's form §2a`, named at `§3` |
| §3a, 3a1 | `Revise a proposal`, named at `Review a proposal §4a` and `Agree to a proposal §3a` |
| §3b, 3b1 | `Abandon a proposal`, named at `Review a proposal §4b` and `Agree to a proposal §3b` |
| §5a, 5a1 | `Validate a proposal against the standing records §2, §2a`, named at `Agree to a proposal §4` |
| new | `§2, §2a` (the record still stands); `§4a` (from `v2mt §7`); `§5a`, `§5b` (the refusals, as `Create a proposal §6a, §6b`) |

| `UW-20261014-zb7e: Retire a record` | Carried by |
|---|---|
| Trigger | none, as above |
| Minimal guarantee | `Retire an accepted record`'s, "The standing records are as they were." |
| Success guarantee | `Retire an accepted record`'s (the proposal, with its reason); "the only change to it" is `UL-20261015-t5vd: Retired`; "its line is removed from its projection" falls with change 1; "every citation of it outside a plan is removed" is the successors of the citing records (`§4`, `§5`) and, outside the records, Q3; that it is Retired once agreed is Q1 |
| §1 | `Retire an accepted record §1`, with `§1a` where no reason is given |
| §2 | `§4` |
| §3 | `Review a proposal §3`, `Agree to a proposal §2`, with `UI-20261201-r9dj` (its Retires line gives the reason) |
| §4 | `Agree to a proposal §3` |
| §5 | `Agree to a proposal §5` (Q1; the service card for a pending retirement) |
| §1a, 1a1 | `§3, §3a, §3a2` |
| §3a, 3a1 | `Revise a proposal`, as above |
| §3b, 3b1 | `Abandon a proposal`, as above; "Nothing is written" was true when nothing was proposed before agreement, and now the proposal is abandoned |
| §5a, 5a1 | `Validate a proposal against the standing records §2, §2a`, as above |
| new | `§2, §2a`; `§3a2a`; `§5a`, `§5b` |

### The features

| Feature § | Carried by |
|---|---|
| `F-20261027-jtb9 §1: A superseded record refers to its successor` | `Supersede an accepted record §5` (the successor proposed, naming what it supersedes) and `Agree to a proposal §5` ("every record it supersedes is superseded"); by its record name in `UI-20261201-r9dj` |
| jtb9 §2 | `Supersede an accepted record §3, var 3`; `UI-20261201-r9dj`'s Supersedes line. Which record holds the form of a successor's supersedes is map Q3, still open |
| jtb9 §3 | `UL-20261015-sc9n: Superseded` ("Its text stands as written"), which doesn't change (map Q2) |
| jtb9 §4 | `Supersede an accepted record §3a, §3a1` |
| jtb9 §5 | `Supersede an accepted record var 3` |
| `F-20261027-v2mt §1: A sweep repoints or removes citations, and leaves plans as written` | in the records: `Supersede an accepted record §4, §5` with `Find the sentences a proposal invalidates §1` (the citing records) and `ADR-20261128-zvqv §Consequences` (each repoint a successor); outside the records: dropped, Q3 |
| v2mt §2 | `BR-20261201-agt1` |
| v2mt §3 | in the records: `Retire an accepted record §4, §5` (`Find the sentences a proposal invalidates §4, §5` finds the sentence that cites the retired record and drafts the wording that reads true without it); outside the records: dropped, Q3 |
| v2mt §4 | dropped: there is no clarification (`ADR-20261128-zvqv`); a new title is a successor, carried as §1 |
| v2mt §5 | `ADR-20261015-engp §Decision` and `BR-20261128-h8h7`, which don't change (map Q2) |
| v2mt §6 | `Validate a proposal against the standing records §2, §2a`, run again at `Agree to a proposal §4` before the acceptance, which doesn't change (map Q2). After the acceptance, `recs-db check citations` reports what remains; no write rule refuses it (the accepted change's finding 2) |
| v2mt §7 | `Supersede an accepted record §4a, §4a1, §4a2` |
| `F-20261015-wxwj §1: A retired record gives its reason` | `Retire an accepted record §1, §1a, §5` and `BR-20261201-12m5`; the status set at the acceptance is `Agree to a proposal §5` (Q1) |
| wxwj §2 | `UL-20261015-t5vd: Retired` ("Its text stands as written"), which doesn't change (map Q2) |
| wxwj §3 | `Retire an accepted record §3, §3a, §3a1, §3a2` |

Features the old user workflows relied on and that this change does not supersede: `F-20261014-cjkm` §1, §4 (held back; carried by `Find the sentences a proposal invalidates`, named at `§4` of each); `F-20261015-jgec` §1 (held for map Q5; `Supersede a record §1a` drops); `F-20261014-pbwk` and `F-20261015-d7hq` (already superseded by the accepted change); `F-20261026-tacr` §1, §6, §7 (already superseded).

Live citations to repoint once this change is accepted, outside the records (left for the realization; Q3 asks whether the records say so): `evals/promptfooconfig.yaml:183, 192` cite `F-20261027-jtb9 §2` (to `Supersede an accepted record §3` and `var 3`, or the form record map Q3 decides). `docs/knowledge-base/improving-skill-text-against-an-eval.org:182-183` names `jtb9` and `v2mt` in an account of a run (map Q8). The service and recs-db tests use `jtb9` and `wxwj` as fixture data, and are not swept.

## The records superseded

| Superseded | Status once accepted | Successor(s) |
|---|---|---|
| `UW-20261014-wewg: Supersede a record` | Superseded | `UC-20261201-crpq: Supersede an accepted record` |
| `UW-20261014-zb7e: Retire a record` | Superseded | `UC-20261201-pgm5: Retire an accepted record` |
| `F-20261027-jtb9: A superseded record refers to its successor` | Superseded | `UC-20261201-crpq` |
| `F-20261027-v2mt: A sweep repoints or removes citations, and leaves plans as written` | Superseded | `UC-20261201-crpq`, `UC-20261201-pgm5`, `BR-20261201-agt1` |
| `F-20261015-wxwj: A retired record gives its reason` | Superseded | `UC-20261201-pgm5`, `BR-20261201-12m5` |
| `UC-20261128-r2ff: Change the standing records` | Superseded | `UC-20261201-aq10: Change the standing records` |
| `UI-20261128-5qtt: The reply that shows a proposal` | Superseded | `UI-20261201-r9dj: The reply that shows a proposal` |

Seven records, each superseded by records in this change; the dry run's `lineage` of each shows its successors.

## Invalidated sentences

Standing records, `docs/vision.org` and `AGENTS.md`, quoted exactly from the files as they stand on 2026-12-01; superseded records, plans and knowledge-base entries are left as written (`BR-20261128-h8h7`). Each item names the record that invalidates it. None is written before you agree.

### Invalidated by the records of this change

1. Invalidated by `Supersede an accepted record`, which supersedes `UW-20261014-wewg: Supersede a record`: the standing records that cite it. `check citations` in the dry run reports the same three sites. Each repoint is a successor of the citing record (`ADR-20261128-zvqv`); each is rewritten when its use case is brought into the new shape, as the accepted change held its item 9.
   - `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:19` (`UW-20261015-nkb5 §3: Realize a change to the system`):
     ```
     *** 3. Agent and record keeper settle the change, and each decision that belongs in a record is made a record change ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]; [[./uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]])
     ```
     Replacement: both citations become one of `UC-20261201-aq10: Change the standing records`, whose `var 1` names superseding; the caller wants the record standing ("settle the change"). This replaces the accepted change's held item 9 for this line, which named `UC-20261128-r2ff`.
   - `docs/user-workflows/uw-20261028-838j-answer-a-question-the-agent-raises.org:46` (`UW-20261028-838j §7a1: Answer a question the agent raises`):
     ```
     **** 7a1. Agent raises it as a record change ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]; [[./uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]]; [[./uw-20261014-q1yj-clarify-a-record.org][UW-20261014-q1yj: Clarify a record]])
     ```
     Replacement: the three citations become one of `UC-20261201-aq10: Change the standing records` (change 2's `zvqv` item 16 already drops the third).
   - `docs/user-workflows/uw-20261014-q1yj-clarify-a-record.org:27` (`UW-20261014-q1yj §4a1: Clarify a record`):
     ```
     **** 4a1. Supersede a record ([[./uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]]); the use case ends
     ```
     Replacement: held. `Clarify a record` as a whole is already untrue under `ADR-20261128-zvqv` ("There is no clarification."), and goes with the change that abolishes clarification (`rework-material/todo.md`, "Held back"); until then, the citation becomes `UC-20261201-crpq: Supersede an accepted record`.
2. Invalidated by `UC-20261201-aq10: Change the standing records`, which supersedes `UC-20261128-r2ff`: the replacements the accepted change holds for its item 9 (the four sites that cite `Create a record`: `nkb5:19`, `nkb5:32`, `nqdn:22`, `838j:46`) and its item 10 (`nqdn:22`) name `UC-20261128-r2ff`. Replacement: they name `UC-20261201-aq10: Change the standing records`. These are held replacements in a draft, not standing text; listed so they are not written with the old identifier.
3. Invalidated by `Supersede an accepted record §3` and `Retire an accepted record §4`, which name the two subfunctions, the Used by line of each (Q2):
   - `UC-20261128-ezb8: Draft a record in its category's form`, Used by:
     ```
     `UC-20261128-gbqx §4: Create a proposal`; `UC-20261128-pswg §2: Revise a proposal`
     ```
     Replacement, held (Q2): it adds `` `UC-20261201-crpq §3, §3a1: Supersede an accepted record` ``.
   - `UC-20261128-6gta: Find the sentences a proposal invalidates`, Used by:
     ```
     `UC-20261128-gbqx §5: Create a proposal`; `UC-20261128-pswg §3: Revise a proposal`; `UC-20261128-e9d1 §2: Validate a proposal against the standing records`
     ```
     Replacement, held (Q2): it adds `` `UC-20261201-crpq §4: Supersede an accepted record` `` and `` `UC-20261201-pgm5 §4: Retire an accepted record` ``.

### Narrower than a retirement through a proposal needs (Q1)

Not untrue of any proposal the service can hold today, and untrue of the first proposal that retires a record once it can. Listed so Q1 is answered against the exact text.

4. `UC-20261128-4wsa: Agree to a proposal`, Success guarantee:
   ```
   Every record of the proposal stands, and every record it supersedes is superseded, in one record change.
   ```
   Candidate: "Every record of the proposal stands, every record it supersedes is superseded, and every record it retires is retired, in one record change."
5. `UC-20261128-e9d1: Validate a proposal against the standing records §1, §1a` and `UC-20261128-4wsa: Agree to a proposal §5a`:
   ```
   1. The agent validates that each record the proposal supersedes still stands.
   ```
   ```
   1a. A record the proposal supersedes no longer stands:
   ```
   ```
   5a. A record the proposal supersedes no longer stands:
   ```
   Candidate: "supersedes or retires" in each, as `Find the sentences a proposal invalidates §1` and `Retire an accepted record §5a` read. The accepted change's finding 14 found the same gap from the other side.

### Replaced by this record

6. `UC-20261128-r2ff: Change the standing records §var 1`'s two CALLS edges, to `UW-20261014-wewg` and `UW-20261014-zb7e`. Its text ("_supersedes an accepted record_ or _retires an accepted record_") already names the new titles; `UC-20261201-aq10` carries it word for word, its edges to `UC-20261201-crpq` and `UC-20261201-pgm5`.
7. The accepted change's invalidated sentence 11, the old user workflows agreeing within themselves (`docs/user-workflows/uw-20261014-wewg-supersede-a-record.org:19-21` and `uw-20261014-zb7e-retire-a-record.org:20-22`), with its replacement "held for the successors, ..., each of which ends at the proposal": both successors are in this change, and each ends at the proposal (`§5`).
8. `UI-20261128-5qtt: The reply that shows a proposal`, which shows nothing of what a successor supersedes or of a record the proposal retires: replaced by `UI-20261201-r9dj`.
9. The accepted change's invalidated sentence 13 (`uw-20261014-wewg-supersede-a-record.org:37`, "Agent marks the successor rejected"): the line is in a record this change supersedes, so its text stands as written and needs no replacement.

### Checked and still true

- `UL-20261015-hw61: Sweep` ("One pass through a project that carries an agreed change to a term, or to a record's citations, into every sentence it reaches."): the repoints are drafted into the proposal and written at its acceptance, once agreed.
- `ADR-20261015-engp §Context` ("A sweep repoints the citations of a superseded record, removes those of a retired one, and replaces a renamed or redefined term."), against `BR-20261201-agt1` and `Retire an accepted record §4`.
- `ADR-20261128-zvqv §Consequences` ("A falsified sentence or a citation the sweep repoints, held in an accepted record, is replaced by a successor of that record"): it is what `Supersede an accepted record §4, §5` do; its "falsified" is the accepted change's item 19.
- `UL-20261015-sc9n: Superseded`, `UL-20261015-t5vd: Retired`, `UL-20261015-5wrg: Successor`: `Retire an accepted record §3` uses t5vd's difference as written.
- `BR-20261128-xzqx` example 3 ("When Ola retires it / Then its status moves to Retired"): retiring is a record change (`UL-20261128-s1m6`), whether it is proposed first or not.
- `BR-20261128-bz1d` ("Only a standing record is superseded."), against `var 3` and `§3a`: each record superseded stands, however many.
- `UI-20261128-63jj`'s "or, for a retired record, '[record name] was retired in the change of [stamp].'": it already covers the replies at `§2a1` and `§5a2` of both new use cases, which no UI record presents yet (Held).
- `AGENTS.md:217-219` ("The sweep of the old identifier repoints each citation of a section of the old record to the successor's sections that carry what the citing site rests on."), against `BR-20261201-agt1`.
- `docs/vision.org:15-16` ("Changing their mind safely, where a change leaves an older sentence untrue and nobody sees it until it breaks something."): both new use cases find those sentences before anything is agreed.

### Skills (left behind, as the reification is; listed apart)

- `skills/recs-writing-records/SKILL.md:49`: "run `recs-db blast-radius <OLD-ID>`"; the two halves become `Supersede an accepted record §3a`, the section map `BR-20261201-agt1`.
- `:74-85` ("Superseding and Retiring a Record"): the status written straight away, the projection line removed, and "Besides a clarification (below), a sweep is the one other way a standing record's text changes": a sweep now writes successors, and there is no clarification.
- `:110`: "grep for its identifier. Comments cite records, so citations are everywhere": Q3.

## Overlap with Redefine, Rename and Clarify

Read: `UW-20261014-c2yr: Redefine a term`, `UW-20261014-svb1: Rename a term`, `UW-20261014-q1yj: Clarify a record`.

- **Clarify a record** is wholly overlapped. `ADR-20261128-zvqv` (accepted) says "There is no clarification": a change to an accepted record's wording, its title included, is a successor, which is `Supersede an accepted record` with the record's intent kept. Its §2a (a new title carried into every citation) is `Supersede an accepted record §4` with `BR-20261201-agt1`; its §2 assessment of the record's intent, §3 and §4 have no home (`F-20261015-jgec`, map Q5). Its §4a1 cites `Supersede a record` (invalidated sentence 1). It goes with the change that retires it, `Clarification` and `jgec` (`rework-material/todo.md`, "Held back"). `Supersede a record §1a`, the way into it, is dropped here.
- **Redefine a term** is a supersession of a ubiquitous language record whose spelling stays. Its §1 and §2 are `Supersede an accepted record §1, §3`; its §6 to §8, and §6a, §7a, §8a, are `Review a proposal`, `Revise a proposal`, `Abandon a proposal` and `Agree to a proposal`. What it has beyond Supersede: §3 (every other term whose meaning moves; `F-20261014-cjkm §2`, map Q7), §4 (every occurrence by stem and synonym; `cjkm §3`, `F-20261015-gj2j`) and §5 (the rule that tells a false sentence from a true one, and a verdict for each occurrence; `gj2j`). Its §1a goes to `Clarify a record`, and falls with it. Under `BR-20261201-agt1` example 3 the records that only use the term need no successor for the use; their sentences may still be invalidated, which its §5 decides.
- **Rename a term** is a supersession of a ubiquitous language record under a new title. Its §2 and §2a are what `Draft a record in its category's form §2a` and `BR-20261128-45v1` already hold; its §4 to §6 are as above. What it has beyond Supersede: §3 and §3a (every occurrence of the word, by stem and synonym, and the words that name the same concept), §6's count, and that every occurrence of the old word outside withdrawn records and plans is replaced, which is more than the citations `BR-20261201-agt1` repoints. `rework.org` "Ubiquitous language" plans the rename of `Term` "through `Rename a term`" as "a clarification of its title", which `zvqv` has since made a supersession (`rework-material/todo.md`, "Open").
- So `Supersede an accepted record` is the common part of all three, and the occurrence count and verdicts (`gj2j`, `cjkm §2, §3`) are what Redefine and Rename add. Where they sit is Q4.

## Dry run

Run 2026-12-01 on a fresh throwaway store in the session's scratchpad; the standing store (`~/.local/share/recs/store`, served on port 4790) was not used, and afterwards still listed no `UC-20261201-…` record. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). The service ran against it with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`, and each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`. Into the throwaway store, in order, each exit 0: `ul-abandoned.json` proposed and `UL-20261128-x9mt` accepted; `change-1-records-in-relate.json` proposed and its seven records accepted; `change-2-history-in-the-graph.json` proposed and its five accepted; `ADR-20261015-p3cx` retired with the reason in `change-3-retire-ears.json`; `ul-invalidated-sentence.json` proposed and `UL-20261128-yyb8` accepted; `change-the-standing-records.json` proposed and its 28 records accepted.

```
== check form supersede-and-retire.json
The change would be applied; nothing was written.
exit 0
== check citations, before this change
ADR-20261015-dytn: Each term is a record of its own, at Context, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nkb5: Realize a change to the system, at 5b, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nqdn: Start a project's records from its realization, at 5, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
exit 1
== propose supersede-and-retire.json, then accept its 6 records (throwaway store only)
Applied at 2026-12-01T17:15:38.308173555Z
exit 0
Applied at 2026-12-01T17:15:38.515159397Z
exit 0
== check citations, after this change
(the six lines above, and:)
UW-20261014-q1yj: Clarify a record, at 4a, cites UW-20261014-wewg: Supersede a record (Superseded; superseded by UC-20261201-crpq)
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-wewg: Supersede a record (Superseded; superseded by UC-20261201-crpq)
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-wewg: Supersede a record (Superseded; superseded by UC-20261201-crpq)
exit 1
== lineage UW-20261014-wewg
Superseded by:
  UC-20261201-crpq: Supersede an accepted record (Accepted)
== lineage UW-20261014-zb7e
Superseded by:
  UC-20261201-pgm5: Retire an accepted record (Accepted)
== lineage F-20261027-v2mt
Supersedes:
  F-20261015-egtj: A sweep repoints or removes citations, and leaves plans as written (Superseded)
Superseded by:
  BR-20261201-agt1: A citation follows what it rests on into the successor (Accepted)
  UC-20261201-crpq: Supersede an accepted record (Accepted)
  UC-20261201-pgm5: Retire an accepted record (Accepted)
== lineage F-20261027-jtb9
Supersedes:
  F-20261014-bhn8: A superseded record names its successor (Superseded)
Superseded by:
  UC-20261201-crpq: Supersede an accepted record (Accepted)
== lineage F-20261015-wxwj
Superseded by:
  BR-20261201-12m5: A record is retired with the reason it no longer holds (Accepted)
  UC-20261201-pgm5: Retire an accepted record (Accepted)
== lineage UC-20261128-r2ff
Superseded by:
  UC-20261201-aq10: Change the standing records (Accepted)
== lineage UI-20261128-5qtt
Superseded by:
  UI-20261201-r9dj: The reply that shows a proposal (Accepted)
== cited-by UC-20261201-crpq
UC-20261201-aq10: Change the standing records, at var 1
UC-20261201-pgm5: Retire an accepted record, at 3a2
== cited-by UC-20261201-pgm5
UC-20261201-aq10: Change the standing records, at var 1
== cited-by BR-20261201-12m5
UC-20261201-pgm5: Retire an accepted record, at 1a1
UC-20261201-pgm5: Retire an accepted record, at 5b1
== cited-by BR-20261201-agt1
UC-20261201-crpq: Supersede an accepted record, at 4
== cited-by UC-20261128-ezb8
UC-20261128-gbqx: Create a proposal, at 4
UC-20261128-pswg: Revise a proposal, at 2
UC-20261201-crpq: Supersede an accepted record, at 3
UC-20261201-crpq: Supersede an accepted record, at 3a1
== cited-by UC-20261128-6gta
UC-20261128-e9d1: Validate a proposal against the standing records, at 2
UC-20261128-gbqx: Create a proposal, at 5
UC-20261128-pswg: Revise a proposal, at 3
UC-20261201-crpq: Supersede an accepted record, at 4
UC-20261201-pgm5: Retire an accepted record, at 4
== projection UC
UC-20261128-4wsa: Agree to a proposal
UC-20261128-6gta: Find the sentences a proposal invalidates
UC-20261128-d79g: Review a proposal
UC-20261128-e9d1: Validate a proposal against the standing records
UC-20261128-ezb8: Draft a record in its category's form
UC-20261128-gbqx: Create a proposal
UC-20261128-pswg: Revise a proposal
UC-20261128-va65: Abandon a proposal
UC-20261201-aq10: Change the standing records
UC-20261201-crpq: Supersede an accepted record
UC-20261201-pgm5: Retire an accepted record
== projection UW
UW-20261014-c2yr: Redefine a term
UW-20261014-q1yj: Clarify a record
UW-20261014-svb1: Rename a term
UW-20261015-nkb5: Realize a change to the system
UW-20261015-nqdn: Start a project's records from its realization
UW-20261028-838j: Answer a question the agent raises
== projection F
F-20261014-cjkm: Falsified sentences are found with their replacements
F-20261015-38qf: The record keeper chooses a project's realization modalities
F-20261015-gj2j: Every occurrence of a term is counted and given a verdict
F-20261015-jgec: A clarification comes with an assessment of the record's intent
F-20261028-1mkt: The agent cites a record
F-20261114-18sq: The agent brings the record keeper at most one situation at a time, as an example played out in steps
F-20261114-st19: The agent writes an example
```

The stamps are the throwaway store's. What it shows:
- `check form` passes, and the propose and the accept of the six records apply: every key the edges leave from is a part the service accepts (`citing_part_exists`, `3a2a` among them), every record and section they reach exists (`referenced_record_exists`, `cited_section_exists`: `Review a proposal §3` and `Agree to a proposal §2` from `UI-20261201-r9dj`), the identifiers have their form and are unused, and each of the seven superseded records was Accepted when its successors were accepted (`supersedes_standing`).
- `check citations` adds three lines after the change, the three citing sites of `Supersede a record` (invalidated sentence 1). No record of this change cites a record that no longer stands; `UC-20261128-r2ff`'s CALLS edges to the two user workflows went with it, so it adds no line.
- `cited-by` shows the Used by lines of the two subfunctions behind their CALLS edges (invalidated sentence 3, Q2).
- Not exercised: a retirement through a proposal (the service has no such operation), and no step of any use case. `check form` cannot dry-run accept, abandon or retire.

The service was stopped by its pid, and `relate serve` exited with it; ports 4797 and 17697 were free afterwards, and no `relate serve` or `mix run` of the dry run was left.

## Open questions, framed

One situation each; each is listed in one line under "Open" in the reading guide.

### Q1. Does a retirement through a proposal get successors of the use cases that accept it now, or are they held?

We are in `UC-20261201-aq10 §2: Change the standing records`, reached through `UC-20261201-pgm5 §5: Retire an accepted record`.
- §2: the record keeper reviews the proposal, which ends by agreeing
- `Retire an accepted record §5`: the agent proposes the record's retirement with its reason

`UC-20261128-4wsa §5, §5a: Agree to a proposal`
- §5: the recs files accept the proposal whole
- §5a: a record the proposal supersedes no longer stands

`UC-20261128-e9d1 §1: Validate a proposal against the standing records`
- §1: the agent validates that each record the proposal supersedes still stands

`BR-20261128-xzqx: Only a proposed or an accepted record changes status` (example 3: an accepted record retired; example 4: a proposed record retired, refused).

The situation: `Agree to a proposal`'s success guarantee and its §5a, and `Validate a proposal against the standing records §1`, name only what a proposal supersedes (invalidated sentences 4 and 5). A successor of either now re-issues most of the accepted change: `Agree to a proposal` is named by `Review a proposal §4`, `Change the standing records §2b1`, `UI-20261201-r9dj` and `UI-20261128-ekje`; `Validate a proposal against the standing records` by `Review a proposal §2`, `Revise a proposal §4a2`, `Find the sentences a proposal invalidates`, `UI-20261128-63jj` and `UI-20261128-6q7r`; and the four business rules whose examples cite `63jj` and `ekje` are cited in turn by every use case of that change. The service cannot yet hold a retirement in a proposal (`rework-material/todo.md`, "Later").

```
The one where Mara supersedes the record Ola proposed to retire
Rule: Only a proposed or an accepted record changes status.
Given the architectural decision "Back up the records database every night" stands
  And Ola proposed its retirement on 2 December, with the reason "The service does no backup."
  And Mara's successor to it, "Back up the records database every week", was accepted on 3 December
  And the options are:
      (a) successors of Agree to a proposal and Validate a proposal against the standing records, and of each record that names them, are drafted in this change, each reading "supersedes or retires"
      (b) they are held until the service can hold a retirement in a proposal; the accepted records stay as they read
When Ola agrees to her proposal on 4 December
Then (a) the agent's validation names Mara's successor, and the recs files refuse the acceptance at the step for a record that no longer stands
   | (b) the agent's validation finds nothing, and the recs files refuse the acceptance at the step for a write rule, naming "Only a proposed or an accepted record changes status"
```

Question: at the Then, (a) or (b)?

### Q2. How does a subfunction's Used by line take a new caller?

We are in `UC-20261201-crpq §3, §4: Supersede an accepted record` and `UC-20261201-pgm5 §4: Retire an accepted record`.
- `Supersede an accepted record §3`: the agent drafts the successor in its category's form
- `Supersede an accepted record §4`: the agent finds the sentences the proposal invalidates
- `Retire an accepted record §4`: the agent finds the sentences the proposal invalidates

`UC-20261128-ezb8: Draft a record in its category's form` and `UC-20261128-6gta: Find the sentences a proposal invalidates`, each with a Used by line and a record-level CITES edge to each caller (the accepted change's choice of form 15 and finding 6, both open).

The situation: the two accepted subfunctions list their callers, and the new use cases are not among them (invalidated sentence 3). Every change to an accepted record supersedes it (`ADR-20261128-zvqv`), and a successor of either subfunction leaves every caller's CALLS edge on a superseded record, so each caller needs a successor too, and so on through the accepted change.

```
The one where Ola looks up who uses Find the sentences a proposal invalidates
Rule: Every change to an accepted record supersedes it.
Given "Find the sentences a proposal invalidates" lists Create a proposal §5, Revise a proposal §3 and Validate a proposal against the standing records §2 as its users
  And this change adds Supersede an accepted record §4 and Retire an accepted record §4 as callers
  And the options are:
      (a) the Used by field is dropped from the subfunctions; who uses one is read from the CALLS edges, as recs-db cited-by gives them
      (b) both subfunctions, and every record that names them, get successors in this change
      (c) the Used by lines stay as they read until the next change that supersedes the subfunctions, and are known to lag
When Ola reads the subfunction on 4 December
Then (a) its text names no caller, and cited-by lists all five
   | (b) its successor lists all five, and the 28-record change is re-issued with it
   | (c) its text lists three, and cited-by lists five
```

Question: at the Then, (a), (b) or (c)? (a) is a successor of each subfunction too, so it is a change of form for a later change, not this one.

### Q3. Do the records say anything of citations outside the records when a record is superseded or retired?

We are in `UC-20261201-crpq §4: Supersede an accepted record` and `UC-20261201-pgm5 §4: Retire an accepted record`.
- §4 of each: the agent finds the sentences the proposal invalidates

`F-20261027-v2mt §1, §3: A sweep repoints or removes citations, and leaves plans as written`
- §1: a supersede repoints every citation of the old record outside a plan to the successor
- §3: a retirement removes every citation of the record outside a plan, and rewords the sentence that held it

`UW-20261015-nkb5 §5: Realize a change to the system`
- §5: the agent realizes the plan, checking each step against the records it cites

The situation: `v2mt`'s "every citation ... outside a plan" reaches code comments, eval checks and skill text, which cite records by the comment rule. This change carries the half inside the records (successors of the citing records) and names the other half dropped, on `rework.org` "Evals" ("Finding second-order effects and root conditions is concerned only with the world the records create and maintain"). If the realization's citations are to be held by a record, it is the successor of `Realize a change to the system`, which is not drafted, and `v2mt` would stay held back.

```
The one where an eval check cites jtb9 §2
Rule: A citation follows what it rests on into the successor.
Given evals/promptfooconfig.yaml cites F-20261027-jtb9 §2 in a check
  And this change supersedes jtb9 by Supersede an accepted record
  And the options are:
      (a) v2mt is superseded here, its half outside the records dropped; the reification catches up when Realize a change to the system is brought into the new shape
      (b) v2mt is held back, as cjkm is, until the successor of Realize a change to the system carries the realization's citations
When Ola agrees to this change on 4 December
Then (a) v2mt is Superseded, and the eval check cites a superseded record until the realization is brought up to the records
   | (b) v2mt stands, Supersede an accepted record and Retire an accepted record name only wewg, zb7e, jtb9 and wxwj, and the eval check still cites a superseded record
```

Question: at the Then, (a) or (b)?

### Q4. Where do Redefine a term and Rename a term sit against Supersede an accepted record?

We are in `UC-20261201-crpq §3: Supersede an accepted record`, the record a ubiquitous language record.
- §3: the agent drafts the successor in its category's form

`UW-20261014-c2yr §3, §4, §5: Redefine a term`
- §3: the agent names every other term whose meaning the change moves
- §4: the agent finds every occurrence of each term, its stem and its synonyms, and counts them
- §5: the agent writes the rule that tells a false sentence from a true one, and gives each occurrence a verdict

`UW-20261014-svb1 §3, §6: Rename a term`
- §3: the agent finds every occurrence of the term, its stem and its synonyms, and counts them
- §6: the agent replaces every occurrence in one pass, and counts again

`BR-20261201-agt1: A citation follows what it rests on into the successor` (example 3: a record that only uses the term keeps its use).

The situation: both are a supersession of a ubiquitous language record, and add the occurrence count and verdicts (`F-20261015-gj2j`, `F-20261014-cjkm §2, §3`). `rework.org` "Actors" names seven user goals on a record, and neither is among them.

```
The one where Ola redefines "due"
Rule: (none yet)
Given the term "Due" stands, used by twelve records
  And Ola narrows its meaning to interlocks only, its spelling kept
  And the options are:
      (a) Redefine and Rename become variations of Supersede an accepted record §3, the record a ubiquitous language record, with the count and the verdicts as extensions there
      (b) Redefine and Rename stay user goals of their own, each naming Supersede an accepted record at a step, and adding the count and the verdicts around it
      (c) Redefine and Rename stay user goals that do the whole supersession themselves, as they read now
When Ola asks the agent to redefine "Due" on 4 December
Then (a) the agent runs Supersede an accepted record, and at step 3 counts the twelve records' occurrences and gives each a verdict
   | (b) the agent runs Redefine a term, which supersedes "Due" through Supersede an accepted record and gives the twelve records' occurrences their verdicts around it
   | (c) the agent runs Redefine a term, and Supersede an accepted record is not reached
```

Question: at the Then, (a), (b) or (c)?

Also open: `BR-20261201-12m5` says "a sentence", and the write rule checks only that a reason is there; whether the service should check for one sentence. The form of a successor's supersedes, and of a retirement's reason, is map Q3. Map Q8 (the knowledge base's account of the 2026-10-27 run naming `jtb9` and `v2mt`).
