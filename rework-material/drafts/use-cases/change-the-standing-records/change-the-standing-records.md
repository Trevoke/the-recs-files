# Change the standing records, brought into the new shape (accepted)

Accepted (record keeper, 2026-11-29) into the records database: proposed at stamp 2026-11-29T18:41:50.711125230Z, accepted at stamp 2026-11-29T18:41:56.165574518Z, the 28 records in one change (`change-the-standing-records.json`).

## Reading guide

The 28 records of this change, in reading order. Each is in full under "The records, in full", with its edges.

The summary:
1. `UC-20261128-r2ff: Change the standing records`

The user goals:
2. `UC-20261128-gbqx: Create a proposal`
3. `UC-20261128-d79g: Review a proposal`
4. `UC-20261128-pswg: Revise a proposal`
5. `UC-20261128-4wsa: Agree to a proposal`
6. `UC-20261128-va65: Abandon a proposal`

The subfunctions:
7. `UC-20261128-e9d1: Validate a proposal against the standing records`
8. `UC-20261128-ezb8: Draft a record in its category's form`
9. `UC-20261128-6gta: Find the sentences a proposal invalidates`

The business rules:
10. `BR-20261128-5hxk: Only standing records count in a decision`
11. `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence`
12. `BR-20261128-bz1d: A successor replaces only a standing record`
13. `BR-20261128-2j6n: No citation joins a missing record or section`
14. `BR-20261128-xzqx: Only a proposed or an accepted record changes status`
15. `BR-20261128-wppm: One status change per record per record change`
16. `BR-20261128-45v1: Defined words are not offered as candidates`
17. `BR-20261128-a7j8: New terms wait for the record keeper's agreement`
18. `BR-20261128-qmrt: A concept goes by one term`

The UI records:
19. `UI-20261128-5qtt: The reply that shows a proposal`
20. `UI-20261128-ekje: The reply that tells the record keeper why a write rule refused a change`
21. `UI-20261128-63jj: The reply that tells the record keeper a record no longer stands`
22. `UI-20261128-6q7r: The reply that tells the record keeper an invalidated sentence has no successor`
23. `UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned`

The ubiquitous language records:
24. `UL-20261128-2rd1: Proposal`
25. `UL-20261128-s1m6: Record change`
26. `UL-20261128-h0vf: Recs files`
27. `UL-20261128-xstz: Agent`

The architectural decision:
28. `ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills`

Then "Invalidated sentences": each sentence outside the change that it makes untrue, with its replacement.

### Open

Blocking agreement: nothing.

To confirm at the reading (agreeing to the records as drafted confirms them; none needs a decision first):
- `Review a proposal §4d` succeeds ("The proposal does not stand: the use case succeeds."), the verdict chosen by Review's goal ("What the decisions on advice, finding and drafting changed", item 9).
- `Agree to a proposal §3c` (defer) fails, as its goal is not delivered, where `Review a proposal §4c` (defer) succeeds; the two deferrals read differently.
- The wording of `Validate a proposal against the standing records §2`, "The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one." (item 2 of "What the agreements of 2026-11-29 changed").
- The key `var 2'` of `Draft a record in its category's form`, the variation that was `Create a proposal §var 4` (item 5 there).

Held (not blocking agreement):
- `Change the standing records §var 1` calls `UW-20261014-wewg: Supersede a record` and `UW-20261014-zb7e: Retire a record` until `Supersede an accepted record` and `Retire an accepted record` exist (held, record keeper, 2026-11-28). Both agree within themselves, so step 2 follows them only once their successors end at the proposal (invalidated sentence 11).
- The retirement guard: for a retirement, only a write rule guards against overwriting another record keeper's change (finding 14).
- Service card, pending retirement: the service applies `retire` at once; a retirement that goes through a proposal needs the service to hold a pending retirement in a proposal until it is agreed (`rework-material/todo.md`).
- Service card, the Lean compile: no write rule realizes it yet, and no business rule carries it, which `UI-20261128-ekje` would need a record name for when it refuses at `Create a proposal §6b1` or `Revise a proposal §4b1`.
- Carried from earlier drafts, unchanged: your agreement to `Recs files` with the genus "set"; `h8h7`'s exclusion; `2j6n`'s rule line; `qmrt` with no examples; edges from examples to the records they name; the Used by line and the Business rules field against the edges; finding 2 (narrow i2, or settle change 2's open question as (b)); a business rule for `revise_only_proposed`, `identifier_form` and `identifier_unique`; the candidate split from `6w7y`, *Check what the skills make the agent do by evals*; repointing the four citations of `UW-20261014-8c8f` in this change or later (item 9); map Q1, Q2, Q3, Q4, Q7; review Q3; a proposal left Proposed when its record keeper leaves; a record accepted meanwhile that decides the same thing; the service being down; whether a use case may cite an architectural decision; whether `Create a proposal §2a` names `Answer a question the agent raises`; `Recs files` naming parts a change of realization would retire; the successor of `Placement tests`; `docs/vision.org:4`, `:8-9` and `:26-27` (items 7, 8, 12).

Nothing here is a record change. Nothing is proposed, nothing under `docs/` is edited. Titles of new records are candidates, and so is every wording a record keeper reads, except what is marked agreed: the seven use case titles under "Actors" in `rework.org` (line 55), the summary's title `Change the standing records` and its success guarantee "The standing records hold what the record keepers agreed to." (`rework.org` line 56), the definitions of `Proposal` and `Record change`, the minimal guarantee "Whatever the outcome, the standing records are exactly those the record keepers agreed to.", `Review a proposal §4` and its deferral extension (agreed as "The record keeper defers: the use case ends; the proposal stays proposed.", now "The record keeper defers: the use case succeeds; the proposal stays proposed." at the record keeper's decision of 2026-11-29 on endings), and every "Say '…'" in the five UI records, `UI-20261128-5qtt`'s closing "Agree, revise, defer or abandon?" among them (record keeper, 2026-11-28); and, since the decisions of the later 2026-11-28, `Change the standing records §var 1` as it reads, the title `Validate a proposal against the standing records`, and the closings "The record keeper _revises the proposal_; back to N." and "The record keeper _abandons the proposal_; …" at `Review a proposal §4a, §4b` and `Agree to a proposal §3a, §3b`; and, since 2026-11-29, the title `Agent` and the definition of `UL-20261128-xstz`, the successor of `UL-20261015-3h0t: Agent`: "The LLM agent that the record keeper runs and the recs files instruct, which drafts record changes and sends them at the record keeper's direction."; and, since the record keeper's agreements of the later 2026-11-29 (see "What the agreements of 2026-11-29 changed"), the title `Find the sentences a proposal invalidates`, its callers' phrases "_finds the sentences the proposal invalidates_" and "…_now invalidates_", and its steps 2 to 4; `Draft a record in its category's form §var 2b`; the sentence of `ADR-20261128-6w7y` on what the use cases name, now in its Consequences; and the "Back to [citation of the step]" line of `UI-20261128-63jj`. Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/` and `rework.org`: none is used.

Redrafted 2026-11-28, at the record keeper's decisions in `rework.org` "Actors" (lines 54-55): agreeing to and reviewing a proposal are user goals of their own, what only serves a record change is a subfunction, and the record keeper's user goals on a record are Create a proposal, Review a proposal, Revise a proposal, Agree to a proposal, Abandon a proposal, Supersede an accepted record and Retire an accepted record, under the summary, then titled Add a standing record. The record keeper is not assumed to be one person, and no use case says who of a team agrees. The draft was `rework-material/drafts/use-cases/create/create-a-record.{md,json}` (17 records, `Create a record` calling `Agree to a record change`); it is moved here and renamed.

Revised 2026-11-28, at the record keeper's further decisions in `rework.org` "Actors" (line 55, commit 774faac): validating a proposal only reports, and every change to a proposal goes through `Revise a proposal`; `Review a proposal` can end by calling `Agree to a proposal`, or deferred, and leaves no trace; retiring goes through a proposal; `Proposal` is "One or more record changes submitted together for the record keeper's agreement."; and `Record change` is "Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one stamp.", drafted here as a successor of `UL-20261015-4pyj: Record change`. The change held 24 records, then 26. See "What this revision changed" and "What the latest decisions changed".

Revised 2026-11-29, at the record keeper's decision in `rework.org` "Actors" (line 51): the agent is not part of the recs files; the record keeper operates and configures it, the skills instruct it, and what it does, the record keeper does. `ADR-20261128-6w7y` is restated as `Instruct the record keeper's LLM agent through skills`, and `BR-20261128-4gs6: The record keeper's agreement makes a proposal stand` is dropped. The change held 25 records. See "What the 2026-11-29 decisions changed".

Revised again 2026-11-29, at the record keeper's later decisions of that day (`rework.org` "Actors", the line on endings): a shared subfunction, `UC-20261128-ezb8: Draft a record in its category's form` (title a candidate), holds the drafting that `Create a proposal §4` and `Revise a proposal §2` both do, with the two extensions Create §4 had; and every extension that ends its use case now says "the use case succeeds" or "the use case fails". The change holds 26 records. See "What the later 2026-11-29 decisions changed".

Revised once more 2026-11-29, at the record keeper's decision on what the steps name (`rework.org` "Actors", the sub-line under the black-box rule): a system step's subject is the agent where the work is what the skills instruct, and the recs files where it is what the write rules and the service enforce; never a skill, never the service by name. The change still holds 26 records. See "What the step-subject decision changed".

Revised later 2026-11-29, at the record keeper's decisions on advice, finding and drafting (`rework.org` "Actors", the newest sub-line, commit 8bded5c; "Data descriptions", the line on the Lean compile): validating a proposal is the agent's judgement throughout, and advice, and only the acceptance binds; a shared subfunction, `UC-20261128-6gta: Find the sentences a proposal invalidates` (title a candidate), holds what `Create a proposal §5` and `Revise a proposal §3` did; the recs files give the agent each category's template and references, and the record keeper may draft by hand; `Review a proposal` gains 4d, for an agreement that leaves the proposal not standing; and the agreed successor of `UL-20261015-3h0t: Agent` joins the change. The change holds 28 records. See "What the decisions on advice, finding and drafting changed".

Revised later still 2026-11-29, at the record keeper's decisions on searching and on template and examples (`rework.org` "Actors", the two newest lines): `Find the sentences a proposal invalidates` always also searches, for every proposal, the recs files giving the agent the records a search finds for the proposal's terms and text, a recall-first list the agent vets; `Draft a record in its category's form` says "template and examples"; `ADR-20261128-6w7y` names the skill's `assets/` and `references/`. The change still holds 28 records. See "What the decisions on searching and on template and examples changed".

Prepared for agreement 2026-11-29, at the record keeper's eight agreements of that day: `Validate a proposal against the standing records §2` names `Find the sentences a proposal invalidates`, which is now the one home of `BR-20261128-h8h7`; `Create a proposal`'s `var 4` is `Draft a record in its category's form §var 2'`; the sentence of `ADR-20261128-6w7y` on what the use cases name moves from its Context to its Consequences; the rest is kept as drafted and marked agreed. The change still holds 28 records. See "What the agreements of 2026-11-29 changed".

Retitled 2026-11-28, at the record keeper's decision in `rework.org` "Actors" (line 56): the summary `UC-20261128-r2ff` is `Change the standing records` (over "Add a standing record"), covering adding, superseding and retiring a record; the kind of change is a variation of its first step; its success guarantee is "The standing records hold what the record keepers agreed to." (agreed). The folder and files were `rework-material/drafts/use-cases/add-a-standing-record/add-a-standing-record.{md,json}`. See "What the retitling changed".

The forms are those already applied, against the knowledge base:
- use cases: `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`, and, for the subfunction, `Cockburn gives shared behaviour a use case of its own and leaves a shared screen to design`
- business rules: `Published business rules are one short sentence in the domain's words, and their examples sit either side of the rule`
- the UL records: `Published glossary entries name the kind a term is and what sets it apart, and keep usage and behaviour out`
- UI records: `Published UI specifications tie each presentation to the situation it serves and give its words as a template with an example`

Files:
- `change-the-standing-records.json`: the 28 records as one change, in the form `service/lib/recs_service/change.ex` accepts. It passes `check form` against the records database as it now stands, and was proposed and accepted into a throwaway store (see "Dry run").

How to read this file, top to bottom: the reading guide; the change; what the agreements of 2026-11-29 changed; what the decisions on searching and on template and examples changed; what the decisions on advice, finding and drafting changed; what the step-subject decision changed; what the later 2026-11-29 decisions changed; what the 2026-11-29 decisions changed; what the latest decisions of 2026-11-28 changed; what the retitling changed; what the revision before it changed; what the redraft before it changed (the use cases, the subfunction, the minimal guarantee, where each business rule and UI record went, where "record change" became "proposal", `Proposal` against the glossary entry); vision reach; the records in full; the ADR; the choices of form; findings; what the change dissolves; the invalidated sentences; the dry run; what is settled; what is open.

Rests on the accepted changes:
- Change 1, accepted 2026-11-28 at stamp 2026-11-28T20:28:52.794120530Z (`rework-material/drafts/change-1-records-in-relate.json`): `ADR-20261128-0x9q: Store the graph of the records in a Relate database` (the records live in the records database, so `Create a proposal §6` proposes to it), `ADR-20261128-dpfk: Manage concurrent access to the records through a service we ship` (every record change a client sends passes through the service, as one transaction, checked against the records as they stand when it is applied) and `ADR-20261128-dwfj: Hold the write rules in the records service` (the write rules refuse at `Create a proposal §6b`, `Revise a proposal §4b`, `Agree to a proposal §5b` and `Abandon a proposal §2a`).
- Change 2, accepted 2026-11-28 at stamp 2026-11-28T21:03:21.902715029Z (`rework-material/drafts/change-2-history-in-the-graph.json`): `ADR-20261128-zvqv: Every change to an accepted record supersedes it` (so "write the replacements" becomes "a successor for each record that holds an invalidated sentence") and `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` (the proposal is accepted under one stamp, `Agree to a proposal §5`). A proposed record is revised (`rework.org`, line 60).
- Change 3, done 2026-11-28 at stamp 2026-11-28T21:08:24.606156560Z: `ADR-20261015-p3cx: Feature records are written in EARS` is Retired. No record of this change cites it.
- `UL-20261128-x9mt: Abandoned`, accepted 2026-11-28 at stamp 2026-11-28T18:19:06.693174722Z, supersedes `UL-20261015-fdb5: Rejected`.
- `UL-20261128-yyb8: Invalidated sentence`, accepted 2026-11-28 at stamp 2026-11-28T23:54:50.121237362Z, supersedes `UL-20261015-wsw6: Falsified sentence`; the verb is "invalidate".

## The change

| Record | Kind | Level | Supersedes |
|---|---|---|---|
| `UC-20261128-r2ff: Change the standing records` (new; was "Add a standing record") | UC | Summary | none |
| `UC-20261128-gbqx: Create a proposal` (was `Create a record`) | UC | User goal | `UW-20261014-8c8f`, `F-20261014-0ymh`, `F-20261026-tacr` |
| `UC-20261128-d79g: Review a proposal` (new) | UC | User goal | `F-20261014-pbwk` |
| `UC-20261128-pswg: Revise a proposal` (new) | UC | User goal | `F-20261014-pbwk` |
| `UC-20261128-4wsa: Agree to a proposal` (was `Agree to a record change`) | UC | User goal | `F-20261014-pbwk`, `F-20261026-tacr` |
| `UC-20261128-va65: Abandon a proposal` (new) | UC | User goal | `F-20261014-pbwk` |
| `UC-20261128-e9d1: Validate a proposal against the standing records` (new; title agreed) | UC | Subfunction | `F-20261014-pbwk` |
| `UC-20261128-ezb8: Draft a record in its category's form` (new; title a candidate) | UC | Subfunction | `F-20261015-d7hq` |
| `UC-20261128-6gta: Find the sentences a proposal invalidates` (new; title agreed) | UC | Subfunction | none (`F-20261014-cjkm` held back) |
| `BR-20261128-5hxk: Only standing records count in a decision` | BR | | `F-20261014-pbwk` |
| `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence` | BR | | none (`F-20261014-cjkm` held back) |
| `BR-20261128-bz1d: A successor replaces only a standing record` | BR | | none (`supersedes_standing.cypher`) |
| `BR-20261128-2j6n: No citation joins a missing record or section` | BR | | none (`referenced_record_exists`, `cited_section_exists`, `citing_part_exists`) |
| `BR-20261128-xzqx: Only a proposed or an accepted record changes status` | BR | | none (`status_move.cypher`) |
| `BR-20261128-wppm: One status change per record per record change` | BR | | none (`one_status_change_per_change.cypher`) |
| `BR-20261128-45v1: Defined words are not offered as candidates` | BR | | `F-20261015-d7hq` |
| `BR-20261128-a7j8: New terms wait for the record keeper's agreement` | BR | | `F-20261015-d7hq` |
| `BR-20261128-qmrt: A concept goes by one term` | BR | | `F-20261015-d7hq` |
| `UI-20261128-5qtt: The reply that shows a proposal` (title was "…a proposed record change") | UI | | none |
| `UI-20261128-ekje: The reply that tells the record keeper why a write rule refused a change` | UI | | none |
| `UI-20261128-63jj: The reply that tells the record keeper a record no longer stands` | UI | | none |
| `UI-20261128-6q7r: The reply that tells the record keeper an invalidated sentence has no successor` | UI | | none |
| `UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned` | UI | | none |
| `UL-20261128-2rd1: Proposal` (new) | UL | | none |
| `UL-20261128-s1m6: Record change` (new) | UL | | `UL-20261015-4pyj` |
| `UL-20261128-h0vf: Recs files` | UL | | none |
| `UL-20261128-xstz: Agent` (new; title and definition agreed) | UL | | `UL-20261015-3h0t` |
| `ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills` (was "Act through an LLM agent that the skills instruct") | ADR | | none |

`gbqx` and `4wsa` were never proposed, so they keep their identifiers under their new titles. Every record that carries a section of `F-20261014-pbwk` names it in its `supersedes` (`rework.org` line 64): `pbwk` §1 is now `Agree to a proposal`, the one use case whose steps make a proposal stand, after the record keeper agrees at its step 3, with the definitions of `UL-20261015-qzvs: Proposed`, `UL-20261015-x3nr: Accepted` and `UL-20261015-b7wy: Standing record`; §2 is `BR-20261128-5hxk`; §3 is now shown at `Review a proposal §3` and `Agree to a proposal §2`, §4 is `Revise a proposal`, §5 is `Abandon a proposal`, §6 is `Validate a proposal against the standing records §2a`, whose report sends the record keeper to `Revise a proposal`, after which the sentence is shown at `Review a proposal §3` or `Agree to a proposal §2`.

No SG, DD, IO or PERF record is drafted, for the reasons the last draft gave: the UI records cite `F-20261028-1mkt: The agent cites a record`, which stands; the form of each category (`Draft a record in its category's form §var 2'`, which was `Create a proposal §var 4`) is the map's Q3; the service's answers cross no boundary of the scope; no target is given.

## What the agreements of 2026-11-29 changed

At the record keeper's eight agreements of 2026-11-29, which prepare the change for their reading and agreement. `check form` passes; see "Dry run". The change still holds 28 records.

1. **`Find the sentences a proposal invalidates` is kept as drafted**: its title, its callers' phrases ("_finds the sentences the proposal invalidates_" at `Create a proposal §5`, "_finds the sentences the proposal now invalidates_" at `Revise a proposal §3`) and its steps 3 and 4 are agreed; step 2 was agreed before. No text or edge changes.
2. **`Validate a proposal against the standing records §2` names `Find the sentences a proposal invalidates`**, so `BR-20261128-h8h7` has one home, `Find the sentences a proposal invalidates §4`. Step 2 now reads "The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one." (it read "The agent validates that the proposal holds a successor for each record that holds a sentence it invalidates."; the phrase is Create's, and the words after it are the validation, as Use Case 13 has "_applies a lock conversion policy_ (Use Case 14) to the request"; the wording is a candidate). It gains a CALLS edge to the subfunction and loses its CITES edge to `h8h7` and its "- 2:" Business rules line; its USES edges stay. The subfunction's Used by line and field gain `UC-20261128-e9d1 §2: Validate a proposal against the standing records`, with a record-level CITES edge to it, as for its other two callers. 2a and `UI-20261128-6q7r`, which presents 2a1, are unchanged.
3. **`Validate a proposal against the standing records` does not run at the end of `Create a proposal`.** Nothing changes; the Open item is settled, and finding 1 keeps only its first question.
4. **`Review a proposal §3a` stays as it is**, its second-order read said there and at `Find the sentences a proposal invalidates §1`. Nothing changes; the two Open items on it are settled, and so is finding 15.
5. **`Create a proposal §var 4` moves into `Draft a record in its category's form`**, keyed to its drafting step, 2, word for word: "var 2'. The record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form." `var 2` (drafting by hand) already varies step 2, so the new key is primed, as Register Arrival of a Box keys two variations of its step 4 "4'." and "4''." (knowledge base, `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`, "Register Arrival of a Box drops every field but actor, scope and level"); the key is a candidate. `var 4` carried no edge, so none moves. `Create a proposal` no longer has a Technology and data variations section.
6. **`ADR-20261128-6w7y`: the sentence on what the use cases name moves from Context to Consequences**, word for word, after the first sentence there: "The use cases name the record keeper as their primary actor, the agent for the work the skills instruct, and the recs files for what the write rules enforce and the reads they answer." It is agreed. Context now ends at "check a record change's form, not that judgement."; both paragraphs are rewrapped. The USES edge to `UL-20261128-h0vf: Recs files` moves from §Context to §Consequences, since Context no longer names the recs files; the edges to `Record keeper` and `Agent` stay on both.
7. **`Draft a record in its category's form §var 2b` is agreed** as it reads: "The recs files compile the Lean, or the record keeper compiles it on their side, the agent helping."
8. **`UI-20261128-63jj`'s "Back to [citation of the step]" line stays**, a recommendation, since the agent's advice does not bind. Nothing changes; the Open item is settled.
9. **Vision reach**: the row for `Find the sentences a proposal invalidates` now rests on `docs/vision.org:4-6`, "records that stay congruent: no standing record contradicts another, and every record change replaces each sentence it makes untrue" (commit f947a74); the Open item that the vision had no such sentence is dropped. Every other vision line number in "Vision reach" and "Invalidated sentences" is moved to the file as it now stands.
10. **Invalidated sentences**, re-checked against `docs/vision.org` as it now stands: items 7, 8 and 12 quote it exactly, at `:4`, `:8-9` (was `:6-7`) and `:26-27` (was `:24-25`); the new sentence still reads true ("Checked and still true"); nothing is added.

## What the decisions on searching and on template and examples changed

At the record keeper's decisions of 2026-11-29 (`rework.org` "Actors", the two newest lines): finding what a proposal invalidates always includes a recall-first search the agent vets, beside the citations and second-order effects, for every proposal ("that is the point of this project, managing a system to keep it congruent"); the use cases say "template and examples", and the skill format's `assets/` and `references/` are named only in the architectural decision. `check form` passes; see "Dry run". The change still holds 28 records.

1. **`Find the sentences a proposal invalidates` searches, for every proposal.** Two steps are new in its main scenario, after the citations and second-order effects of step 1: "2. The recs files give the agent the records a search finds for the proposal's terms and text." and "3. The agent vets that list, keeping each record that bears on the proposal." The old steps 2 and 3 are now 4 and 5; 4 reads "The agent finds each sentence in the records given and kept that the proposal invalidates." (it read "…in them…", which meant step 1's records alone). The old 2a is 4a, word for word, and the Business rules line for `BR-20261128-h8h7` is now "- 4:".
   - A step, not an extension: it runs for every proposal, not only one that adds a record. The list is long on purpose, recall first, and the agent vets it (knowledge base, `Change impact analysis needs trace links that say which changes cross them, and a recall-first list a person vets`, "Finding what a change affects favours recall, and a person vets the list").
   - Black-box: step 2 says "a search" and nothing of how it searches. `recs-db search` realizes it today, and the embeddings (`rework.org` "Evals", the lines on embeddings) later.
   - Edges: 2 uses `Record`, `Proposal`, `UL-20261015-jvrn: Term` (for "the proposal's terms") and `Agent`; 3 uses `Record`, `Proposal` and `Agent`; 4 gains a USES edge to `Record` ("the records given and kept"); the edges of the old 2, 3 and 2a move with their keys. The change's USES edges to `Agent` are now 48. "Vets" is the knowledge base's word and the record keeper's; no UL record defines it, so no edge.
   - Nothing outside the subfunction is re-keyed: `Create a proposal §5` and `Revise a proposal §3` name it whole, and no UI record presents a step of it.
   - A proposal that only adds a record now reaches records at step 2 (finding 16, settled).
2. **`Draft a record in its category's form §1`** now reads "The recs files give the agent the template and the examples for the record's category.", and `§var 2` "The record keeper drafts the record by hand, from the same template and examples." "References" stays out of the use case: it collides with `UL-20261028-tk52: Reference` and is the Agent Skills format's directory name (finding 17, settled). Edges unchanged.
3. **`ADR-20261128-6w7y §Consequences`** gains one sentence, after the bounded reads: "Each category's template ships in a skill's =assets/= and its examples in that skill's =references/=, loaded when needed." (agentskills.io/specification: `assets/` holds templates; `references/` holds "additional documentation that agents can read when needed"). It gains a USES edge to `UL-20261015-3avc: Category`; the paragraph is rewrapped.
4. **Vision reach**: the subfunction's citation read and its vetted search reach the vision directly, by the record keeper's reason (row added to "Vision reach").
5. **Invalidated sentences**, re-checked against the 28 records: `ADR-20261128-6w7y §Context` ("finding every sentence it invalidates across the records") and `AGENTS.md`'s `recs-db search` line still read true; nothing is added.

## What the decisions on advice, finding and drafting changed

At the record keeper's decisions of 2026-11-29 (`rework.org` "Actors", the newest sub-line, commit 8bded5c: "Validating a proposal against the standing records is the agent's judgement, and advice; only the acceptance binds, where the write rules refuse"; finding the invalidated sentences a subfunction the recs files help with; templates and references for each category's form, and drafting by hand; "Data descriptions": the compile a write rule of the service, which the record keeper may also run on their side). `check form` passes; see "Dry run". The change now holds 28 records.

1. **`Validate a proposal against the standing records` is the agent's throughout.** Its step 1 now reads "The agent validates that each record the proposal supersedes still stands." (it named the recs files); every other step already named the agent. Its three callers now read "The agent _validates the proposal against the standing records_.": `Review a proposal §2`, `Agree to a proposal §4` and `Revise a proposal §4a2` (see item 3). Each gains a USES edge to `Agent`. Its Business rules field is as it was: `BR-20261128-bz1d` at 1a1 is the rule step 1 foresees, and the rule that binds is at the acceptance (item 2).
2. **Only the acceptance binds.** How the draft reads it:
   - Where the validation finds the proposal does not hold, the record keeper decides, at a nested extension of the handling step, as `Change the standing records §2b1a` has: `Review a proposal §2a` was "The proposal does not hold against the standing records:" with 2a1 (revise) and 2a1a (keep it as it is); `Agree to a proposal §4a` was the same, its 4a1a going on to the acceptance. Now: 2a is "The proposal does not hold against the standing records: the agent shows the record keeper what it found; continue at 3." with no handling, and 4a2 is "The record keeper agrees to accept the proposal; continue at 5." ("Settled since the first draft", 2026-11-29, the last item).
   - The enforced check is the acceptance: `Agree to a proposal §5a` is now "A record the proposal supersedes no longer stands:" with "5a1. The recs files refuse the acceptance; back to 4.", split as `Create a proposal §6a` was (judgement call 2 of "What the step-subject decision changed"). The CITES edge to `BR-20261128-bz1d` and its Business rules line move from 5a to 5a1. The other write rules refuse at 5b, unchanged.
   - So a reader sees advice wherever the agent is the subject (`Review a proposal §2`, `Agree to a proposal §4`, the whole subfunction) and a binding refusal only where the recs files refuse (`Create a proposal §6a1`, `Revise a proposal §4a1`, `Agree to a proposal §5a1`, and the write-rule extensions 6b, 4b, 5b).
3. **`Revise a proposal §4a` is split the same way**: "A record the proposal supersedes no longer stands:", "4a1. The recs files refuse the revision." and "4a2. The agent _validates the proposal against the standing records_; back to 1." A revision is a write, and `supersedes_standing` refuses it as it refuses a proposal, so the refusal is enforced and the validation after it is the agent's. The CITES edge to `bz1d` moves to 4a1 (Business rules line "4a1:"), the CALLS edge to 4a2; the subfunction's Used by line and its record-level CITES edge now name `Revise a proposal §4a2`. The brief named the caller "Revise §4a"; it is now 4a2.
4. **`UC-20261128-6gta: Find the sentences a proposal invalidates`** (title a candidate, built from owned words: "sentence", `Proposal`, and the verb of `UL-20261128-yyb8: Invalidated sentence`; level Subfunction) is new. It holds what `Create a proposal §5` and `Revise a proposal §3` did, split by subject: "1. The recs files give the agent each record that cites or uses a record the proposal supersedes or retires, and each record that cites or uses those." (the read the recs files answer: the first and second order); "2. The agent finds each sentence in them that the proposal invalidates." and "3. The agent drafts the wording that replaces each invalidated sentence." (the agent's judgement); "2a. The proposal invalidates no sentence: the use case succeeds.". Its Business rules field carries `BR-20261128-h8h7` at 2, moved from `Create a proposal §5` and `Revise a proposal §3`. Edges: 1 uses `Record`, `Citation`, `Proposal`, `Superseded`, `Retired`, `Agent`; 2 cites `h8h7` and uses `Invalidated sentence`, `Proposal`, `Agent`; 3 uses `Invalidated sentence`, `Agent`; 2a uses `Proposal`, `Invalidated sentence`; record-level CITES edges to `Create a proposal §5` and `Revise a proposal §3`, its callers, and a USES edge to `Recs files`. No precondition: `Create a proposal §5` calls it before anything is proposed. The identifier was drawn from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/` and `rework.org`: unused. Now: it also searches, at its new steps 2 and 3, and the old 2, 3 and 2a are 4, 5 and 4a ("What the decisions on searching and on template and examples changed", item 1).
5. **The callers.** `Create a proposal §5` now reads "The agent _finds the sentences the proposal invalidates_." and `Revise a proposal §3` "The agent _finds the sentences the proposal now invalidates_.", each with a CALLS edge to the subfunction and a USES edge to `Proposal`; each loses its CITES edge to `h8h7` and its "- 5:" or "- 3:" Business rules line. `Validate a proposal against the standing records §2` keeps its CITES edge to `h8h7`: it judges the same exclusion when it validates that each invalidated sentence has a successor, and the brief named only Create and Revise as callers (Open: whether Validate §2 names the subfunction, so that `h8h7` has one home).
6. **`Review a proposal §3a` uses the same read; it does not name the subfunction.** It is now "The record keeper asks for a record's second-order effects:", "3a1. The recs files give the agent each record that cites or uses it, and each record that cites or uses those." and "3a2. The agent shows the record keeper what changes because of it, and what changes because of that; continue at 4.". Chosen because the subfunction's goal is the sentences a proposal invalidates, with their replacements drafted, and 3a's is what changes because of any one record the record keeper names, shown for weighing; a review drafts nothing. The read is now said twice, at `Find the sentences a proposal invalidates §1` and `Review a proposal §3a1` (finding 15). 3a1 uses `Record`, `Citation` and `Agent`; the USES edge to `Agent` moved from 3a to 3a2.
7. **`Draft a record in its category's form`** now has two steps, split by subject: "1. The recs files give the agent the template and the references for the record's category." and "2. The agent drafts the record in its category's form from them." "Template" and "references" are candidates, the record keeper's words; "reference" is already `UL-20261028-tk52: Reference` ("A mention of a record in what is said"), a different concept, so "references" collides with an owned word (`BR-20261128-qmrt: A concept goes by one term`; Open). The extensions are keyed to the drafting step, now 2: 1a is 2a (new term, "continue at 2"), 1b is 2b (Lean). Two variations are new: "var 2. The record keeper drafts the record by hand, from the same template and references." and "var 2b. The recs files compile the Lean, or the record keeper compiles it on their side, the agent helping." (both candidates). A variation, not an extension, for drafting by hand: what follows is the same, and the new-term and Lean extensions apply to a hand draft too (knowledge base, `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`, "Variations": "a list of the hows that do not change what happens"). The Business rules lines are now "2a1:" and "2a2:". The edges follow the keys; var 2 uses `Record keeper` and `Record`, var 2b `Record keeper` and `Agent`. Now: "template and examples" ("What the decisions on searching and on template and examples changed", item 2).
8. **The Lean compile in drafting** (`rework.org` "Data descriptions", the sub-line of 2026-11-29). The old 1b1, "The recs files refuse the draft.", is gone: a draft is not a write, and the compile's refusal binds where the draft is sent, which is a write rule's refusal at `Create a proposal §6b` or `Revise a proposal §4b` (each "A write rule refuses …"). While drafting, the compile is the agent's report or the record keeper's own run: 2b is "The record is a data description whose Lean does not compile:" with "2b1. The agent shows the record keeper each record that does not compile; back to 2.", and var 2b says who compiles (sending it to the recs files being the convenient way, since the service has the pinned compiler). The Open item and the Dry run note on the conflict in `rework.org`'s "Data descriptions" lines are dropped, now that the record keeper has settled it.
9. **`Review a proposal §4d`** is new: "The proposal does not stand: the use case succeeds." It rolls up the exits of `Agree to a proposal` that leave the proposal not standing, abandoned (3b) or deferred (3c), into one condition, as Cockburn has a failed sub use case roll up (knowledge base, `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`, "Extensions"); it names neither exit. Where the work goes, judged by Review's goal ("The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand."), which is delivered by step 3:
   - **the use case succeeds** (chosen): the record keeper has seen and weighed the proposal, as at 4b and 4c; what becomes of it is the summary's to take up (`Change the standing records §2a, §2b`);
   - back to 2: the review would re-validate and re-show a proposal already seen, and `Agree to a proposal` has already sent each revision back to its own step 2;
   - _revises the proposal_: `Agree to a proposal §3a, §4a1, §5b2` already revise inside the agreement, and its failing exits are the record keeper abandoning or deferring, which a revision would override;
   - the use case fails: the goal was delivered.
   4d uses `Proposal` and `Standing record`.
10. **`UL-20261128-xstz: Agent`** (title and definition agreed) supersedes `UL-20261015-3h0t: Agent`: "The LLM agent that the record keeper runs and the recs files instruct, which drafts record changes and sends them at the record keeper's direction." It draws USES edges to `UL-20261015-5dhq: Record keeper`, `UL-20261128-h0vf: Recs files` and `UL-20261128-s1m6: Record change`, the successor of `4pyj` in this change, as `Proposal` does. "LLM" has no UL record, so no edge. The identifier was drawn and checked as above: unused.
11. **The USES edges to `Agent` are repointed** from `3h0t` to `xstz`, all 46 of them (the 33 of item 3 of "What the step-subject decision changed", the three of `ADR-20261128-6w7y`, and the ten the steps above add). Lineage would let them stand on `3h0t` (`rework.org`, "A use of a term follows the term's lineage"), but every sentence of this change that names the agent means the successor's agent, the one the record keeper runs that sends record changes, and the successor is in the same change, so the edge names the record the text rests on. The four edges on `3h0t` from changes 1 and 2, already accepted, stay; lineage carries them (`uses UL-20261015-3h0t` in the dry run).
12. **`ADR-20261128-6w7y §Context`**: "and the recs files for what the write rules enforce." now reads "and the recs files for what the write rules enforce and the reads they answer." (candidate), since `Find the sentences a proposal invalidates §1`, `Draft a record in its category's form §1` and `Review a proposal §3a1` name the recs files for a read. Edges unchanged but for the repointing.
13. **Invalidated sentences.** Item 21 (`UL-20261015-3h0t: Agent`) moves to "Replaced by this record", now that its successor is in the change. Re-checked against the 28 records: nothing else is added.
14. **The UI records**, re-checked: none presents a step whose key changed. `UI-20261128-63jj` presents `Validate a proposal against the standing records §1a1`, which now follows the refusal at `Revise a proposal §4a1` or, through step 4, `Agree to a proposal §5a1`; its agreed lines are unchanged. At `Review a proposal §2`, its "Back to [citation of the step]", the first step of `Revise a proposal`, is a recommendation (Open). Now: the record keeper decides only at step 4 of the review (2026-11-29), so the line stays a recommendation to the record keeper at step 4a.

## What the step-subject decision changed

At the record keeper's decision of 2026-11-29 (`rework.org` "Actors": "The steps name the agent for what the skills instruct (judgement: placing, drafting, finding invalidated sentences, proposing), and the recs files for what the write rules and the service enforce (validating, refusing, accepting)"). `check form` passes; see "Dry run". The change still holds 26 records.

1. **Each system step and handling step, by subject.**

   | Use case | The agent | The recs files |
   |---|---|---|
   | `Change the standing records` | none (every step is the record keeper's; the extensions have no subject) | none |
   | `Create a proposal` | 2 places, 3 validates that no standing record already decides it, 4 _drafts_, 5 finds the invalidated sentences, 6 proposes; 2a1, 3a show; 6a2 names; 6b1 tells | 6a1 refuses |
   | `Review a proposal` | 3 shows; 3a shows the second-order effects | 2 _validate the proposal against the standing records_ |
   | `Revise a proposal` | 2 _drafts_, 3 finds, 4 revises; 4b1 tells | 4a _validate the proposal against the standing records_ |
   | `Agree to a proposal` | 2 shows; 5b1 tells | 4 _validate the proposal against the standing records_, 5 accept the proposal whole |
   | `Abandon a proposal` | 2a tells | 2 mark every record Abandoned |
   | `Validate a proposal against the standing records` | 1a1 names, 1a2 validates that no standing record already decides it, 2 validates that each invalidated sentence has a successor, 2a1 names | 1 validate that each superseded record still stands |
   | `Draft a record in its category's form` | 1 drafts, 1a1 offers candidate words, 1a3 drafts the UL record, 1b2 shows | 1b1 refuse the draft |

   Each user goal's step 1 is the record keeper telling or asking the agent, where it was the recs files: the agent is what the record keeper talks to (`ADR-20261128-6w7y §Consequences`, "The record keeper directs and agrees in conversation").
2. **The judgement calls.**
   1. `Validate a proposal against the standing records §2` and §1a2, and `Create a proposal §3`, name the agent, though the brief called the subfunction enforced work. No write rule in `service/priv/rules/` checks that a standing record already decides what a proposal records, or that each invalidated sentence has a successor: finding either is judgement over prose (`ADR-20261128-6w7y §Context`). Only §1 is enforced (`supersedes_standing`). The callers' steps keep "the recs files" (Open).
   2. `Create a proposal §6a1` is split: "The recs files refuse the proposal." and "6a2. The agent names the record and the change that took it out of standing; back to 3.", one clause each, the refusal enforced and the naming the agent's reply. The CITES edge to `BR-20261128-bz1d` and the Business rules line stay on 6a1, the refusal; `UI-20261128-63jj` now presents §6a2 (its text, its example's heading and its CITES edge, `§3, §6a1` → `§3, §6a2`). Its agreed lines are unchanged.
   3. `Draft a record in its category's form §1b` is split the same way: the condition, "1b1. The recs files refuse the draft." (the compile is a write rule, `rework.org`) and "1b2. The agent shows the record keeper each record that does not compile; back to 1.".
   4. Not split, where the extension's condition already carries the refusal ("A write rule refuses the proposal", "…the revision", "…the acceptance", "…it"): `Create a proposal §6b1`, `Revise a proposal §4b1`, `Agree to a proposal §5b1` and `Abandon a proposal §2a` keep one clause, now with the agent as the subject that tells. A split would give a step that restates its condition. The CITES edges to the business rules stay where they were.
   5. `Review a proposal §3a`, the second-order effects, names the agent: recs-db reads the graph, and saying what changes because of a record is reasoning over what it reads (`rework.org` "Evals": "The work is mostly reasoning; the graph's job is to put the right material, bounded, in front of the reasoner").
   6. `ADR-20261128-6w7y §Context`: "The use cases name the recs files as the system and the record keeper as its primary actor, and nothing that does the work." is now false; it reads "The use cases name the record keeper as their primary actor, the agent for the work the skills instruct, and the recs files for what the write rules enforce." (candidate, from the brief's wording, keeping the primary actor). It now states what follows from the decision more than a force before it; it could move to §Consequences (Open). No edge changes: §Context already uses `Agent` and `Recs files`.
   7. The examples of `BR-20261128-45v1` and `BR-20261128-a7j8` said "the recs files offer candidate words", "offered" and "draft the record", which `Draft a record in its category's form §1, §1a1` now give to the agent; they now say "the agent", and each gains a record-level USES edge to `UL-20261015-3h0t: Agent`. The examples of `BR-20261128-bz1d`, `2j6n`, `xzqx` and `wppm` keep "the recs files refuse …" and "the recs files propose it", which are enforced.
3. **USES edges to `UL-20261015-3h0t: Agent`**, 33 in all, one from each part that now names the agent: `Create a proposal §1, §2, §3, §4, §5, §6, §2a1, §3a, §6a2, §6b1`; `Review a proposal §1, §3, §3a`; `Revise a proposal §1, §2, §3, §4, §4b1`; `Agree to a proposal §1, §2, §5b1`; `Abandon a proposal §1, §2a`; `Validate a proposal against the standing records §1a1, §1a2, §2, §2a1`; `Draft a record in its category's form §1, §1a1, §1a3, §1b2`; and the two business rules above. Every use case keeps its record-level USES edge to `UL-20261128-h0vf: Recs files`, for its scope.
4. **The UI records**, re-checked: each presents a step that now names the agent, and each says what "the reply" gives, so none said "the recs files tell…"; only `UI-20261128-63jj` changed, for the new key (call 2). `UI-20261128-5qtt` presents `Review a proposal §3` and `Agree to a proposal §2`; `UI-20261128-ekje` `Create a proposal §6b1`, `Revise a proposal §4b1` and `Agree to a proposal §5b1`; `UI-20261128-6q7r` `Validate a proposal against the standing records §2a1`; `UI-20261128-7qsn` `Abandon a proposal §2a`. Every "Say '…'" is word for word as agreed.
5. **`UL-20261015-3h0t: Agent`** no longer holds whole: invalidated sentence 21.

## What the later 2026-11-29 decisions changed

At the record keeper's later decisions of 2026-11-29. `check form` passes; see "Dry run". The change now holds 26 records.

1. **`UC-20261128-ezb8: Draft a record in its category's form`** (title a candidate; level Subfunction) is new. It holds the drafting that `Create a proposal §4` and `Revise a proposal §2` both do: its step 1, "The recs files draft the record in its category's form.", is Create's old step 4. Create's old 4a and 4b are its 1a and 1b, word for word except the step they return to: 4a3's "continue at 4" is 1a3's "continue at 1", and 4b's "back to 4" is 1b's "back to 1", the same drafting step under its new key. Its Business rules field carries what moved: `1a1: BR-20261128-45v1, BR-20261128-qmrt` and `1a2: BR-20261128-a7j8`. Its Used by line names both callers. The edges that left Create's 4a, 4a1, 4a2 and 4a3 leave its 1a, 1a1, 1a2 and 1a3 (CITES `45v1`, `qmrt`, `a7j8`; USES `Term`, `Proposal`), it draws USES edges from step 1 to `Record` and `Category`, as Create §4 does, and record-level CITES edges to `Create a proposal §4` and `Revise a proposal §2`, as `Validate a proposal against the standing records` does to its callers. The identifier was drawn from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/` and `rework.org`: unused.
2. **`Create a proposal §4`** now reads "The recs files _draft the record in its category's form_.", with a CALLS edge to the subfunction; its 4a and 4b, their edges and the two Business rules lines for 4a1 and 4a2 are gone. `var 4` stays on Create, keyed to step 4 (Open). `6b1`'s "back to 4" now goes back to the step that names the subfunction.
3. **`Revise a proposal §2`** now reads "The recs files _draft a record in its category's form_ for each record the record keeper changes." (it was "The recs files redraft each record the record keeper changes, in its category's form."; the wording is a candidate), with a CALLS edge to the subfunction. So a revision now has the new-term and Lean extensions too (the old Open item). `4b1`'s "back to 2" goes back to it.
4. **`F-20261015-d7hq` moves** from `Create a proposal`'s `supersedes` to the subfunction's: `d7hq §1` and §2 are now `Draft a record in its category's form §1a, §1a1, §1a2, §1a3`, and Create carries no section of it (by the rule in `rework.org` "Change, supersession, citation" that each successor carrying a dissolved feature names it, as for `pbwk`). `lineage F-20261015-d7hq` in the dry run gives the subfunction and the three business rules.
5. **No UI record or edge pointed at Create §4a or §4b**, so nothing is re-keyed. `UI-20261128-ekje` cites `Create a proposal §4` (the step 6b goes back to), which stands. `ADR-20261128-6w7y §Context` cites `Create a proposal §2, §4, §5`; §4 still names the drafting, so it is kept. Three knowledge-base lines name `UC-20261128-gbqx §4b1, §4c1: Create a record`, keys of the old draft, and are left as written.
6. **Every extension that ends its use case says "the use case succeeds" or "the use case fails"** (record keeper, 2026-11-29; `rework.org` "Actors"). "back to N" and "continue at N" are unchanged. Each ending, with its use case's goal (the success guarantee) and the verdict:

   | Ending | The use case's goal | Verdict |
   |---|---|---|
   | `Review a proposal §4b`, abandon: "…; the use case ends." | "The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand." | **succeeds**: the proposal was seen and weighed before it was abandoned (record keeper's own example). Now "The record keeper _abandons the proposal_; the use case succeeds." |
   | `Review a proposal §4c`, defer: "…: the use case ends; …" | as above | **succeeds**: seen and weighed (record keeper's own example). Now "The record keeper defers: the use case succeeds; the proposal stays proposed." This is the agreed deferral wording, changed as the decision says. |
   | `Agree to a proposal §3c`, defer: "…: the use case ends; …" | "Every record of the proposal stands, and every record it supersedes is superseded, in one record change." | **fails**: nothing stands. Now "The record keeper defers: the use case fails; the proposal stays proposed." This differs from the agreed deferral wording, which it copied from `Review a proposal §4c`; check it. |
   | `Change the standing records §2a`, §2b1a, abandoned: "the use case fails" (unchanged) | "The standing records hold what the record keepers agreed to." | **fails**, kept: the change the record keeper set out to make is not made. |
   | `Create a proposal §3a`: "the use case fails" (unchanged) | "The proposal is made: …" | **fails**, kept: no proposal is made. |
   | `Agree to a proposal §3b`, abandon: "the use case fails" (unchanged) | as for §3c | **fails**, kept (record keeper's own example). |
   | `Abandon a proposal §2a`, a write rule refuses: "the use case fails" (unchanged) | "Every record of the proposal is Abandoned." | **fails**, kept. |
   | `Validate a proposal against the standing records §1a2`, §2a1: "the use case fails" (unchanged) | a subfunction, no guarantee: that the proposal holds against the standing records | **fails**, kept. |

   `Revise a proposal` and the new subfunction have no extension that ends the use case. No "the use case ends" is left in the use cases. Choice of form 7 is now settled.
7. **`rework.org`** gains the line under "Actors", after the use-case lines: "An extension that ends its use case says 'the use case succeeds' where the primary actor's goal is delivered and 'the use case fails' where it is not (record keeper, 2026-11-29; Cockburn: a use case shows how the goal 'might be delivered or might fail')."
8. **Invalidated sentences** re-checked against the 26 records: the subfunction carries text Create already had, and the endings name no sentence outside this change, so no item is added.

## What the 2026-11-29 decisions changed

At the record keeper's decision of 2026-11-29 (`rework.org` "Actors", line 51): the agent is not part of the recs files; the record keeper operates it and configures it as they choose (harness, model, their own instructions), and the skills instruct it; what the agent does, the record keeper does; the recs files recommend against a record change unbidden but cannot prevent one. `check form` passes; see "Dry run". The change now holds 25 records.

1. **`ADR-20261128-6w7y` is restated** as `Instruct the record keeper's LLM agent through skills` (it was "Act through an LLM agent that the skills instruct"), the record keeper's option (a). Its Decision: "We will ship what the recs files do as skills that instruct the LLM agent the record keeper runs, with recs-db as that agent's way to the records." Its Context keeps the three options and the published-ADR shape; see the record below and "What changed in this restatement".
2. **`BR-20261128-4gs6: The record keeper's agreement makes a proposal stand` is dropped.** Its rule, "A proposal stands only once the record keeper agrees to it.", is what `UL-20261015-qzvs: Proposed` ("written for the record keeper's agreement, before they have given it"), `UL-20261015-x3nr: Accepted` ("a record the record keeper has agreed to") and `UL-20261015-b7wy: Standing record` ("An accepted record that is not withdrawn") already say; and no record can say who may accept, since the agent that sends an acceptance is the record keeper's. Gone with it: the Business rules lines of `Change the standing records` and `Review a proposal` (each named only `4gs6`, at its minimal guarantee, so each use case's Business rules field is gone), the line "- 5: …" of `Agree to a proposal`, and the three CITES edges (from the summary and `Review a proposal` as wholes, and from `Agree to a proposal §5`). No UI record cited it. The minimal guarantee, "Whatever the outcome, the standing records are exactly those the record keepers agreed to." (agreed), is unchanged on all three.
3. **Where `F-20261014-pbwk §1` went.** `pbwk §1: A record change is agreed before it stands` ("The agent shall let no record change stand before the record keeper agrees to it.") was carried by `4gs6`. It is now `Agree to a proposal`: step 3 (the record keeper agrees) comes before step 5 (the recs files accept the proposal whole), and no other use case makes a proposal stand; the definitions of Proposed, Accepted and Standing record say the rest. `Agree to a proposal` already names `pbwk` in its `supersedes`, so `pbwk` stays superseded by the six records that carry its sections: `Review a proposal`, `Revise a proposal`, `Agree to a proposal`, `Abandon a proposal`, `Validate a proposal against the standing records` and `BR-20261128-5hxk` (`lineage F-20261014-pbwk` in the dry run). The evals' citations of `pbwk §1` repoint to `Agree to a proposal §3, §5`.
4. **Invalidated sentences re-checked** against the restated `6w7y` and the agent outside the recs files: item 4 keeps its attribution under the new title; `UL-20261015-3h0t: Agent`, `ADR-20261015-q54w`'s Context, `UL-20261128-h0vf: Recs files` and `docs/vision.org:4, 14-16` still read true ("Checked and still true"). No sentence of this change said the recs files act through an agent but `6w7y`'s own old Decision.

## What the latest decisions of 2026-11-28 changed

At the record keeper's decisions of 2026-11-28, after the retitling. `check form` passes; see "Dry run". The change then held 26 records.

1. **`var 1` is agreed** as drafted: "The proposal adds a record, _supersedes an accepted record_ or _retires an accepted record_.".
2. **`UI-20261128-6q7r: The reply that tells the record keeper an invalidated sentence has no successor`** is new, and presents `Validate a proposal against the standing records §2a1`. Its wording is agreed. It cites that step, and `Revise a proposal §1`, where the reply sends the record keeper.
3. **`UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned`** is new, and presents `Abandon a proposal §2a`. Its wording is agreed. It cites that step and `BR-20261128-xzqx: Only a proposed or an accepted record changes status`, on which the refusal rests.
4. **The four extensions that chose.** `Review a proposal §4a` and `§4b` and `Agree to a proposal §3a` and `§3b` no longer say "chooses to revise" or "chooses to abandon": each is the action, ending as it did ("back to 2", "the use case ends", "the use case fails"). The CALLS edges are kept. The conditions are no longer candidates. Now: `Review a proposal §4b` and §4c end "the use case succeeds", and `Agree to a proposal §3c` "the use case fails" ("What the later 2026-11-29 decisions changed", item 6).
5. **The title `Validate a proposal against the standing records` is agreed.**
6. **The USES edges of the superseded `UL-20261015-4pyj` and `UL-20261015-wsw6`** are no longer an Open item: `check citations` follows a term's lineage (`rework.org`, "A use of a term follows the term's lineage"; commit b4211e6). What stays invalidated is the text of `ADR-20261128-zvqv` and `ADR-20261128-qd7w`, which use the old word "falsified" (item 19), to be superseded in the todo item for changes 1 and 2 (`rework-material/todo.md`).

## What the retitling changed

At the record keeper's decision of 2026-11-28 (`rework.org` line 56). Only the summary changed; the other 23 records are as they were. `check form` passes; see "Dry run".

1. **Title.** `UC-20261128-r2ff` is `Change the standing records` (agreed; it was "Add a standing record"). It covers adding, superseding and retiring a record. It was never proposed, so it keeps its identifier.
2. **The kind of change is a variation of step 1.** The scenario keeps its order, as agreed: 1 _creates a proposal_, 2 _reviews the proposal_, the review ending by agreeing. The old 1a (_supersedes an accepted record_; continue at 2) and 1b (_retires an accepted record_; continue at 2) are gone; in their place, under "Technology and data variations", "var 1. The proposal adds a record, _supersedes an accepted record_ or _retires an accepted record_." This is the agreed "the proposal adds, supersedes or retires a record", with the two user goals' titles made its verb phrases and underlined, as a sub use case is named in a step (Cockburn's Use Case 8, knowledge base, `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`, "Enter and Update Requests"); the words "an accepted record" are added to the agreed wording for that, and are a candidate.
3. **The CALLS edges to Supersede and Retire hang on the variation.** `var 1` is a Variation part, and the service lets an edge leave any part of the citing record (`citing_part_exists` matches the part by its key), so `var 1` calls `UW-20261014-wewg: Supersede a record` and `UW-20261014-zb7e: Retire a record`, as 1a and 1b did, until `Supersede an accepted record` and `Retire an accepted record` exist. No extension is needed to carry them. `var 1` also uses `Proposal`, `Record` and `Accepted`; the USES edges of 1a and 1b to `Standing record` and `Accepted` go with them. Step 1 still calls `Create a proposal`, which is the adding.
4. **Success guarantee.** "The standing records hold what the record keepers agreed to." (agreed), where it was "The record stands, with a successor standing for each record that held a sentence it invalidates.". It fits a retirement, which leaves a record no longer standing and adds none. The minimal guarantee is as it was.
5. **Interests, re-checked against a retirement.** Both fit, and are as they were. i1 ("wants the records to hold what they agreed to, and nothing that contradicts it"): a retired record the record keepers agreed no longer holds no longer stands, so nothing standing contradicts what they agreed. i2 ("wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand"): a retirement must not overwrite a successor another record keeper wrote meanwhile; its second clause says nothing of a retirement, which makes nothing stand. What meets i2's first clause for a retirement is narrower than for a supersession (finding 14).
6. **Findings 12 and 13 are settled.** Two steps is the agreed shape, a scenario with an order and not a menu (finding 12); the agreed success guarantee fits a retirement (finding 13).
7. **Swept.** The title, in this file, in the JSON, in `rework.org` line 55 and in `rework-material/todo.md`; the folder and files moved, and the path in `rework-material/drafts/change-3-retire-ears.md`. `Change the standing records §1a, §1b` become `§var 1` wherever this file cites them.

## What this revision changed

At the record keeper's decisions of 2026-11-28 (`rework.org` line 55, commit 774faac). A "Now:" says where the retitling changed it. `check form` passes; see "Dry run".

1. **`Validate a proposal against the standing records` only validates and reports.** Its 2a1 no longer adds a successor: "The recs files name the invalidated sentence and the record that holds it; the use case fails." Its 1a already failed. Each caller now sends the record keeper to `Revise a proposal` when it fails: `Review a proposal §2a` ("the record keeper _revises the proposal_; back to 2", where it was "continue at 3"), `Agree to a proposal §4a` (the old 4b, which failed; the old 4a, "The proposal gains a successor: back to 2.", is gone), and `Revise a proposal §4a`, which calls it and now goes "back to 1" (where it failed): the record keeper says what to change, in the same use case. `UI-20261128-63jj`'s prose now says the step it ends with at `Validate a proposal against the standing records §1a1` is the first of `Revise a proposal` (it said "the calling use case's"), with a CITES edge to `Revise a proposal §1`; its agreed lines are unchanged.
2. **The "(added)" line of `UI-20261128-5qtt`.** No step adds a successor on its own now: a successor for a sentence that was not shown comes in by `Revise a proposal §4`, after the subfunction names the sentence. The agreed wording is kept, word for word, and now has its place where the proposal is next shown, at `Review a proposal §3` (the caller goes back to 2, then 3) or `Agree to a proposal §2` (back to 2): "When the proposal is shown again after a revision added a successor for an invalidated sentence that was not shown before, the reply opens instead by naming that sentence and the successor added for it, and marks that successor '(added)' after its record name". `5qtt` no longer presents, or cites, `Validate a proposal against the standing records §2a1`. What the subfunction's 2a1 says to the record keeper has no UI record (Open).
3. **`Review a proposal` can end by calling `Agree to a proposal`.** Its step 4 is "The record keeper _agrees to the proposal_." (agreed), with 4a (chooses to revise: _revises the proposal_; back to 2), 4b (chooses to abandon: _abandons the proposal_; the use case ends) and 4c "The record keeper defers: the use case ends; the proposal stays proposed." (agreed). Its minimal guarantee becomes the agreed one, "Whatever the outcome, the standing records are exactly those the record keepers agreed to.", since one of its exits now makes records stand, and it cited `BR-20261128-4gs6` for it, as the summary did (now dropped, with the Business rules line; see "What the 2026-11-29 decisions changed"). Its success guarantee is unchanged: a review leaves no trace, so it holds only what the record keeper has seen. Now: `Review a proposal §4b` and §4c end "the use case succeeds", and `Agree to a proposal §3c` "the use case fails" ("What the later 2026-11-29 decisions changed", item 6).
4. **How `Agree to a proposal` is entered from a review.** Chosen: Agree keeps its steps 1 and 2, for the sitting of its own, and gains "1a. A review has just shown the proposal: continue at 3." Cockburn's extensions include alternative success paths, keyed to the step where the condition is detected, and "continue" rejoins the scenario (knowledge base, `Cockburn Use Cases — Reference`, "Extensions are numbered by the step at which the condition is detected"); so a reader of Agree sees both entries and its step 3 is the agreement that `Review a proposal §4` names. 1a draws a CITES edge to `Review a proposal §4`. The other option, Agree starting at "The record keeper agrees" with Review as the caller that shows it, would leave the sitting of its own with no step that shows the proposal. A user goal named inside another user goal is Cockburn's rare case ("the only time I can recall seeing a blue use case inside a blue use case", Set up a Membership inside Rent a Video; knowledge base, `Cockburn gives shared behaviour a use case of its own and leaves a shared screen to design`). Agree's own 3a and 3b now read "chooses to revise" and "chooses to abandon" (they read "rewords" and "declines", the words of the old closing question), and it gains "3c. The record keeper defers: the use case ends; the proposal stays proposed.", the agreed deferral, since `5qtt` asks the same question there. Now: `Review a proposal §4b` and §4c end "the use case succeeds", and `Agree to a proposal §3c` "the use case fails" ("What the later 2026-11-29 decisions changed", item 6).
5. **The summary.** `Change the standing records` now has two steps, _creates a proposal_ and _reviews the proposal_, the review ending in the agreement. 1a and 1b both "continue at 2": superseding and retiring each produce a proposal, reviewed and agreed like any other; they still call `UW-20261014-wewg: Supersede a record` and `UW-20261014-zb7e: Retire a record` until their successors exist. Its old 2a and 2b (revise, abandon) are now `Review a proposal §4a, §4b`, inside the review; the summary rolls up the review's outcomes instead: 2a, the proposal is abandoned (fails); 2b, the proposal is deferred, handled by 2b1 "The record keeper _agrees to the proposal_ in a sitting of its own.", with 2b1a (abandoned there: fails) and 2b1b (deferred again: back to 2b1). The old 3a and 3b, `Agree to a proposal`'s two failures, are gone: it now fails only by abandonment (2b1a), since a proposal that does not hold goes to `Revise a proposal` inside it. Two steps is fewer than Cockburn's three to nine (finding 12). Now: 1a and 1b are `var 1`, and findings 12 and 13 are settled (see "What the retitling changed").
6. **`Proposal`** reads "One or more record changes submitted together for the record keeper's agreement." (agreed). Its USES edges are now `Record change` (the successor, `UL-20261128-s1m6`) and `Record keeper`; the edges to `Proposed` and `Record` are dropped, since it no longer uses either.
7. **`UL-20261128-s1m6: Record change`** is new, a successor of `UL-20261015-4pyj: Record change` ("Creating, superseding, retiring or clarifying a record."): "Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one stamp." (agreed). It draws USES edges to `UL-20261015-qzvs: Proposed`, `UL-20261015-x3nr: Accepted`, `UL-20261128-x9mt: Abandoned`, `UL-20261015-sc9n: Superseded`, `UL-20261015-t5vd: Retired` and `UL-20261015-0twc: Record`. "Revising" and "stamp" have no UL record, so no edge. No CITES edge to `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`, though "written under one stamp" is its decision: `AGENTS.md` lets a ubiquitous language record refer only to other ubiquitous language records. Every edge in the change that used `4pyj` now uses `s1m6`: `BR-20261128-h8h7`, `BR-20261128-wppm`, and `ADR-20261128-6w7y` §Context and §Consequences. The identifier was drawn from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/` and `rework.org`: unused.
8. **The check that no standing record already decides it** (finding 1), re-checked: still said twice, at `Create a proposal §3` and `Validate a proposal against the standing records §1a2`, and neither is redundant after the restructure. Create's runs before anything is drafted, with no proposal yet; the subfunction's runs on a proposal whose superseded record went out of standing, reached from `Review a proposal §2`, `Revise a proposal §4a` and `Agree to a proposal §4` (and §5a, back to 4). Sending the callers to `Revise a proposal` changes what follows the report, not where the check runs. Semantics unchanged.

## What this redraft changed

The redraft from `Create a record`, before this revision; a "Now:" says where this revision changed it.

### The use cases

- **`Change the standing records`** (Summary; then titled Add a standing record) is new. Its three steps are the user goals in their order, each the called use case's title made the step's verb phrase and underlined, with a CALLS edge to it: _creates a proposal_, _reviews the proposal_, _agrees to the proposal_. Its extensions name the other four: _supersedes an accepted record_ (1a, a CALLS edge to `UW-20261014-wewg: Supersede a record`), _retires an accepted record_ (1b, to `UW-20261014-zb7e: Retire a record`), _revises the proposal_ (2a) and _abandons the proposal_ (2b). The two old user workflows stand in until their successors exist (Open). 3a and 3b roll up the two ways `Agree to a proposal` fails (Cockburn's roll-up, as the use case entry has it). Now: two steps, the review ending in the agreement; 2a and 2b roll up the review's outcomes (item 5 above); superseding and retiring are `var 1` ("What the retitling changed").
- **`Create a proposal`** is `Create a record` ending at the proposal: its step 7 (_agrees to the record change_) and extensions 7a and 7b are gone, and its success guarantee is the proposal made. 3a no longer calls Supersede (the summary does, at 1a): it shows the record that already decides it, and fails. 6a now goes back to 3 (the check that no standing record already decides it is re-run), 6b back to 4 (redraft), the two behaviours decided. 4a3 drafts the term's UL record "into the proposal".
- **`Review a proposal`** is new. The team reads the proposal against the records as they now stand (2 names the subfunction), asks for second-order effects (3a), and settles on agreeing, revising or abandoning (4), which the summary takes up. Now: 4 calls `Agree to a proposal`, and 4a, 4b, 4c revise, abandon or defer (item 3 above).
- **`Revise a proposal`** is new. It carries what `Agree to a record change §2a` did ("the recs files revise the proposed records as reworded"), as a user goal: redraft, find what the proposal now invalidates, revise. At its writing step it has the same two extensions as Create's proposing step: 4a (a record the proposal supersedes no longer stands: the subfunction, which re-runs the check) and 4b (a write rule refuses: redraft). Now: 4a goes back to 1, where it failed (item 1 above).
- **`Agree to a proposal`** is `Agree to a record change` as a user goal of its own sitting: step 1 is the record keeper asking for the proposal (a sitting starts from them, not from a caller), so it has no Used by line. Its old 2a (rewording) names `Revise a proposal` at 3a, and its old 2b (declining) names `Abandon a proposal` at 3b. Its old step 3 and extensions 3a, 3b are the subfunction, named at 4. At acceptance, 5a (a record it supersedes no longer stands) goes back to 4, where the subfunction re-runs the check, and 5b (a write rule refuses) names `Revise a proposal`: the two behaviours decided. Now: 1a lets a review enter at 3, 3c defers, and 4a (does not hold) names `Revise a proposal` (items 1 and 4 above).
- **`Abandon a proposal`** is new. It carries what `Agree to a record change §2b` did ("mark every proposed record of the change Abandoned").
- The record keeper is "the record keeper" in every step, never one member of a team, and no step says who agrees (`rework.org` line 55).

### The subfunction, and what shares it

`UC-20261128-e9d1: Validate a proposal against the standing records` (title a candidate, built from the record keeper's own words, `rework.org` line 54, "validating that a change can be accepted"; "Validate" is the step verb the use case entry gives, "standing record" is `UL-20261015-b7wy`). It is shared by three use cases, which is the shared-behaviour entry's test ("because many other goals use them"):
- `Review a proposal §2`: the review reads the proposal against the records as they now stand;
- `Agree to a proposal §4`: after the record keeper agrees, before acceptance (old `Agree to a record change §3`);
- `Revise a proposal §4a`: a revision that supersedes a record which no longer stands.

It carries the decided re-run in one place: when a record the proposal supersedes no longer stands (1a), it names the record and the change that took it out of standing (1a1, `UI-20261128-63jj`) and validates that no standing record already decides what the proposal records (1a2), then fails. Agree 5a and Revise 4a reach it for the same condition met at a write. Its 2a is old `Agree to a record change §3b` (an invalidated sentence not shown before: a successor is added to the proposal). Now: 2a1 names the sentence and fails, and the caller sends the record keeper to `Revise a proposal` (item 1 above).

Not made a subfunction, each because nothing shares it now:
- Asking for a record's second-order effects (`rework.org` line 54 names it subfunction-level): only `Review a proposal §3a` names it, so it is a clause there (Open).
- Choosing a word for a new concept: only `Create a proposal §4a` carries it; `Revise a proposal` has no extension for it (Open). Now: it is `Draft a record in its category's form §1a`, which both name ("What the later 2026-11-29 decisions changed").
- Drafting records and finding what they invalidate, which `Create a proposal §4, §5` and `Revise a proposal §2, §3` both do: each says it in one step of its own (Open). Now: the drafting is `Draft a record in its category's form`; finding what they invalidate is still said at `Create a proposal §5` and `Revise a proposal §3` (Open).
- The check that no standing record already decides it: `Create a proposal §3` runs it before anything is drafted, so before there is a proposal to validate, and the subfunction runs it again at 1a2. The step is said twice (finding 1; re-checked, item 8 above).

### Where the minimal guarantee went

"Whatever the outcome, the standing records are exactly those the record keepers agreed to." (agreed) is the minimal guarantee of `Change the standing records`, of `Agree to a proposal`, the one use case that makes records stand, and now of `Review a proposal`, which can end by calling it. Its Business rules line, `BR-20261128-4gs6`, moved with it to the summary and to `Review a proposal`'s guarantee, and `Agree to a proposal` cited it at step 5; now `4gs6` is dropped, and no Business rules line stands beside the guarantee, since the definitions of Proposed, Accepted and Standing record carry it. The user goals that change no standing record (`Create a proposal`, `Revise a proposal`, `Abandon a proposal`) say so as their minimal guarantee, "The standing records are as they were." (a candidate, in the words of the agreed UI line "The records are as they were."). The subfunction has none.

### Business rules and UI records, step by step

None was dropped until 2026-11-29; `BR-20261128-4gs6` is dropped now (see "What the 2026-11-29 decisions changed").

| Record | Was at | Now at |
|---|---|---|
| `BR-20261128-4gs6` | Create's minimal guarantee; Agree §4 | dropped (was `Change the standing records`'s and `Review a proposal`'s minimal guarantee, and `Agree to a proposal §5`) |
| `BR-20261128-5hxk` | nothing (dropped from Create's guarantee) | `Create a proposal §3`; `Validate a proposal against the standing records §1a2`: both validate that no standing record already decides it, and only standing records count in that decision |
| `BR-20261128-h8h7` | Create §5 | `Find the sentences a proposal invalidates §4` alone (was its §2, and before that `Create a proposal §5` and `Revise a proposal §3`, which now name it; `Validate a proposal against the standing records §2` cited it too, and now names the subfunction) |
| `BR-20261128-bz1d` | Create §6a1; Agree §3a1 | `Create a proposal §6a1`; `Revise a proposal §4a1` (was §4a); `Agree to a proposal §5a1` (was §5a), each where the recs files refuse; `Validate a proposal against the standing records §1a1` |
| `BR-20261128-2j6n` | Create §6b1 | `Create a proposal §6b1`; `Revise a proposal §4b1` |
| `BR-20261128-xzqx` | Create §6b1; Agree §4a1 | `Create a proposal §6b1`; `Agree to a proposal §5b1`; `Abandon a proposal §2a` |
| `BR-20261128-wppm` | Create §6b1; Agree §4a1 | `Create a proposal §6b1`; `Agree to a proposal §5b1`; `Abandon a proposal §2a` |
| `BR-20261128-45v1`, `BR-20261128-qmrt` | Create §4a1 | `Draft a record in its category's form §2a1` (was its §1a1, and before that `Create a proposal §4a1`) |
| `BR-20261128-a7j8` | Create §4a2 | `Draft a record in its category's form §2a2` (was its §1a2, and before that `Create a proposal §4a2`) |
| `UI-20261128-5qtt` | Agree §1, §3b1 | `Review a proposal §3`; `Agree to a proposal §2`, each also when the proposal is shown again after a revision added a successor (the "(added)" line) |
| `UI-20261128-ekje` | Create §6b1; Agree §4a1 | `Create a proposal §6b1`; `Revise a proposal §4b1`; `Agree to a proposal §5b1` |
| `UI-20261128-63jj` | Create §6a1; Agree §3a1 | `Create a proposal §6a2` (was §6a1, before the refusal and the naming became two steps); `Validate a proposal against the standing records §1a1`, which ends with the first step of `Revise a proposal` |
| `UI-20261128-6q7r` | nothing (no UI record said it) | `Validate a proposal against the standing records §2a1` |
| `UI-20261128-7qsn` | nothing (no UI record said it) | `Abandon a proposal §2a` |

Every agreed "Say '…'" line is kept word for word; only what each UI record presents, and the keys and titles in its examples, changed. In the examples: `ekje`'s "Back to" is `Create a proposal §4` (6b goes back to 4, as before); `63jj`'s is `Create a proposal §3` (6a now goes back to 3). `5qtt` presents two steps that show a proposal, a review and an agreement, and both now end "Agree, revise, defer or abandon?" (agreed; it was "Agree, reword or decline?"), since a review can end by agreeing. `ekje`'s closing line for Agree is now said at `Revise a proposal §4b1` too, where the proposal is also left as it was. `Abandon a proposal §2a` has `UI-20261128-7qsn`, which ends with no "Back to", since a refused abandonment goes back to no step.

### Where "record change" became "proposal"

A record change is what the service writes under one stamp (`qd7w`); this change supersedes `UL-20261015-4pyj: Record change` ("Creating, superseding, retiring or clarifying a record.") by `UL-20261128-s1m6: Record change` ("Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one stamp."), so a proposal is now one or more record changes. "Proposal" replaces it only where the thing agreed to, revised or abandoned as a whole is meant. The judgement calls:
1. `Create a proposal §4a3` (now `Draft a record in its category's form §1a3`): "into the record change" became "into the proposal" (the UL record joins what is agreed as a whole).
2. `Create a proposal §6a`: "A record the change supersedes" became "A record the proposal supersedes".
3. Every precondition: "Every record of the change is proposed." became "Every record of the proposal is proposed."
4. `BR-20261128-4gs6` (now dropped): title, rule ("A proposal stands only once the record keeper agrees to it.") and both examples. Example 2 now has Ola abandon the proposal, where it had her decline the change: a decline now leads to `Abandon a proposal` or to `Revise a proposal`, so declining alone abandons nothing. Its USES edge to `Record change` became one to `Proposal`.
5. `BR-20261128-bz1d` examples 1 and 3: "agrees to her record change" became "agrees to her proposal"; it gains a USES edge to `Proposal`.
6. `UI-20261128-5qtt`: the title, and "the change" in its own prose; the agreed lines keep "This change proposes …", "This change does not invalidate …" and "This change also invalidates …" word for word.
7. Kept as "record change" or "change": `Agree to a proposal`'s success guarantee ("in one record change", the one stamp of `qd7w`); `BR-20261128-wppm` ("in a record change", a write); `BR-20261128-h8h7` ("invalidated by a record change", the words of `UL-20261128-yyb8`); `UI-20261128-ekje`'s title and prose ("a change" is the write refused); `UI-20261128-63jj`'s "the change that took it out of standing" (a write, named by its stamp); "no other record keeper's change" in the interests; `ADR-20261128-6w7y`, whose text was then unchanged. Every USES edge among these now goes to `s1m6`.

### `Proposal` and `Record change`, against the glossary entry

`Proposal`: "One or more record changes submitted together for the record keeper's agreement." (agreed, 2026-11-28; it was "One or more proposed records …"). It opens on a genus that is a noun phrase built on a defined term ("record changes": `UL-20261128-s1m6`), as Kubernetes's "A set of worker machines" opens on its members' kind; one difference follows in a participle; twelve words, in the entry's six to twenty-five; no usage, behaviour or realization. The overlap with `Proposed` ("written for the record keeper's agreement") is gone, since the genus no longer says "proposed". It draws USES edges to `Record change` and `Record keeper`.

`Record change`: "Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one stamp." (agreed, 2026-11-28). An act defined by acts, as the entry asks of a verb or act (PostgreSQL's "The act of finalizing a transaction"); fourteen words. Its genus is a list joined by "or", as `4pyj`'s was: the entry's "A record that joins two kinds with 'or'" finds that shape in `Citation`, where the examples open on one common kind; kept as agreed. "written under one stamp" is the difference, and is `ADR-20261128-qd7w`'s decision put as a fact of the term; no UL record may cite an ADR, so no edge carries it. The sibling `Proposal` names it in its genus; the definition does not name `Proposal`.

## Vision reach

| Interest | Vision line it reaches |
|---|---|
| `Change the standing records` i1 | `docs/vision.org:17-18` "Records change only at the record keeper's direction."; `:4-5` "keep the truth of a system in records"; `:22-23` "The records are the truth for the system" |
| `Change the standing records` i2 | `docs/vision.org:16` "the person or team whose job is to manage a project's records" |
| `Create a proposal` i1 | `docs/vision.org:4-5` "keep the truth of a system in records"; `:13` "clear, concise, readable and understandable units of text" |
| `Create a proposal` i2 | `docs/vision.org:16` "the person or team" |
| `Review a proposal` i1 | `docs/vision.org:17-18` "Records change only at the record keeper's direction."; `:22-23` "the record keeper is the truth for the records" |
| `Review a proposal` i2 | `docs/vision.org:13` "at the record keeper's desired level of granularity and detail" |
| `Revise a proposal` i1 | `docs/vision.org:17-18` "Records change only at the record keeper's direction."; `:22-23` "the record keeper is the truth for the records" |
| `Agree to a proposal` i1 | `docs/vision.org:17-18` "Records change only at the record keeper's direction." |
| `Agree to a proposal` i2 | `docs/vision.org:16` "the person or team"; `:22-23` "The records are the truth for the system" |
| `Abandon a proposal` i1 | `docs/vision.org:17-18` "Records change only at the record keeper's direction." |
| `Find the sentences a proposal invalidates §1, §2, §3` (no interest: a subfunction; the citations, the second-order effects and the vetted search, for every proposal) | `docs/vision.org:4-6` "records that stay congruent: no standing record contradicts another, and every record change replaces each sentence it makes untrue" (record keeper, 2026-11-29: "that is the point of this project, managing a system to keep it congruent") |

`Validate a proposal against the standing records` has no interests (a subfunction); it reaches the vision through the three steps that name it. `Draft a record in its category's form` has none either, and reaches it through `Create a proposal §4` (i1, "drafted as a record in its category's form") and `Revise a proposal §2` (i1). `Find the sentences a proposal invalidates` has none, and reaches it through `Create a proposal §5` (i1, "with every sentence it invalidates found"), `Revise a proposal §3` (i1) and `Validate a proposal against the standing records §2`, and directly through `docs/vision.org:4-6` (row above). `UL-20261128-xstz: Agent` reaches it through every step that names the agent, and `docs/vision.org:4` ("instruct an agent"). The line numbers are those of `docs/vision.org` since commit f947a74, which added the sentence on congruent records at lines 5-6; the history sections above quote the lines as they were before it. Every business rule and UI record reaches an interest through a step or extension that cites it (table above); `ADR-20261128-6w7y` through `Create a proposal §2, §4, §5`, which it cites; `Proposal` through every use case step that uses it; `Record change` through `Proposal`, `BR-20261128-h8h7`, `BR-20261128-wppm` and `6w7y`, and directly through `docs/vision.org:26-27`, the bounded context of record changes (invalidated sentence 12); `Recs files` through the scope of all seven use cases. Re-checked after the retitling: both of the summary's interests fit a retirement, and its agreed success guarantee reaches `:17-18` as its minimal guarantee does. Re-checked after the revision before: each interest's line is unchanged, `Review a proposal`'s minimal guarantee (now the agreed one) reaches `:17-18` as `Agree to a proposal`'s does, and no interest is left without a step that serves it.

## The records, in full

### `UC-20261128-r2ff: Change the standing records` (UC)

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

Edges: 1 calls UC-20261128-gbqx; 1 uses UL-20261015-5dhq; 1 uses UL-20261128-2rd1; 2 calls UC-20261128-d79g; 2 uses UL-20261128-2rd1; var 1 calls UW-20261014-wewg; var 1 calls UW-20261014-zb7e; var 1 uses UL-20261128-2rd1; var 1 uses UL-20261015-0twc; var 1 uses UL-20261015-x3nr; 2a uses UL-20261128-2rd1; 2a uses UL-20261128-x9mt; 2b uses UL-20261128-2rd1; 2b1 calls UC-20261128-4wsa; 2b1 uses UL-20261128-2rd1; 2b1a uses UL-20261128-2rd1; 2b1a uses UL-20261128-x9mt; 2b1b uses UL-20261128-2rd1; (record) uses UL-20261128-h0vf

### `UC-20261128-gbqx: Create a proposal` (UC)

Supersedes: UW-20261014-8c8f, F-20261014-0ymh, F-20261026-tacr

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
The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates.

** Stakeholders and interests
- i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- i2. Record keeper – wants no other record keeper's change lost or overwritten.

** Main success scenario
1. The record keeper tells the agent what is to be recorded.
2. The agent places it in a category by the placement tests.
3. The agent validates that no standing record already decides it.
4. The agent _drafts the record in its category's form_.
5. The agent _finds the sentences the proposal invalidates_.
6. The agent proposes the record, with a successor for each record that holds an invalidated sentence.

** Extensions
2a. The placement tests do not settle the category:
    2a1. The agent shows the record keeper what each test found.
    2a2. The record keeper picks the category; continue at 3.
3a. A standing record already decides it: the agent shows the record keeper that record; the use case fails.
6a. A record the proposal supersedes no longer stands:
    6a1. The recs files refuse the proposal.
    6a2. The agent names the record and the change that took it out of standing; back to 3.
6b. A write rule refuses the proposal:
    6b1. The agent tells the record keeper each rule that refused it and what it found; back to 4.

** Business rules
- 3: `BR-20261128-5hxk: Only standing records count in a decision`
- 6a1: `BR-20261128-bz1d: A successor replaces only a standing record`
- 6b1: `BR-20261128-2j6n: No citation joins a missing record or section`; `BR-20261128-xzqx: Only a proposed or an accepted record changes status`; `BR-20261128-wppm: One status change per record per record change`
```

Edges: 3 cites BR-20261128-5hxk; 6a1 cites BR-20261128-bz1d; 6b1 cites BR-20261128-2j6n; 6b1 cites BR-20261128-xzqx; 6b1 cites BR-20261128-wppm; 6b1 uses UL-20261128-xstz; 1 uses UL-20261015-5dhq; 1 uses UL-20261128-xstz; 2 uses UL-20261015-3avc; 2 uses UL-20261015-es61; 2 uses UL-20261128-xstz; 3 uses UL-20261015-b7wy; 3 uses UL-20261128-xstz; 4 calls UC-20261128-ezb8; 4 uses UL-20261015-0twc; 4 uses UL-20261015-3avc; 4 uses UL-20261128-xstz; 5 uses UL-20261128-yyb8; 5 uses UL-20261128-xstz; 6 uses UL-20261015-qzvs; 6 uses UL-20261015-5wrg; 6 uses UL-20261128-yyb8; 6 uses UL-20261128-xstz; 2a uses UL-20261015-es61; 2a2 uses UL-20261015-3avc; 3a uses UL-20261015-b7wy; 3a uses UL-20261128-xstz; 6a uses UL-20261015-b7wy; 6a uses UL-20261128-2rd1; 2a1 uses UL-20261128-xstz; 6a2 uses UL-20261128-xstz; (record) uses UL-20261128-h0vf; 5 calls UC-20261128-6gta; 5 uses UL-20261128-2rd1

### `UC-20261128-d79g: Review a proposal` (UC)

Supersedes: F-20261014-pbwk

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
Every record of the proposal is proposed.

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand.

** Stakeholders and interests
- i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- i2. Record keeper – wants to read the proposal at the level of detail they choose.

** Main success scenario
1. The record keeper asks the agent for a proposal.
2. The agent _validates the proposal against the standing records_.
3. The agent shows the record keeper the proposal, with each sentence it invalidates and its replacement.
4. The record keeper _agrees to the proposal_.

** Extensions
2a. The proposal does not hold against the standing records: the agent shows the record keeper what it found; continue at 3.
3a. The record keeper asks for a record's second-order effects:
    3a1. The recs files give the agent each record that cites or uses it, and each record that cites or uses those.
    3a2. The agent shows the record keeper what changes because of it, and what changes because of that; continue at 4.
4a. The record keeper _revises the proposal_; back to 2.
4b. The record keeper _abandons the proposal_; the use case succeeds.
4c. The record keeper defers: the use case succeeds; the proposal stays proposed.
4d. The proposal does not stand: the use case succeeds.
```

Edges: 1 uses UL-20261015-5dhq; 1 uses UL-20261128-2rd1; 1 uses UL-20261128-xstz; 2 calls UC-20261128-e9d1; 2 uses UL-20261015-b7wy; 3 uses UL-20261128-yyb8; 3 uses UL-20261128-2rd1; 3 uses UL-20261128-xstz; 4 calls UC-20261128-4wsa; 4 uses UL-20261128-2rd1; 2a uses UL-20261015-b7wy; 2a uses UL-20261128-2rd1; 3a uses UL-20261015-0twc; 3a2 uses UL-20261128-xstz; 4a calls UC-20261128-pswg; 4a uses UL-20261128-2rd1; 4b calls UC-20261128-va65; 4b uses UL-20261128-2rd1; 4c uses UL-20261128-2rd1; 4c uses UL-20261015-qzvs; (record) uses UL-20261128-h0vf; 2 uses UL-20261128-xstz; 3a1 uses UL-20261015-0twc; 3a1 uses UL-20261015-aycy; 3a1 uses UL-20261128-xstz; 4d uses UL-20261128-2rd1; 4d uses UL-20261015-b7wy; 2a uses UL-20261128-xstz

### `UC-20261128-pswg: Revise a proposal` (UC)

Supersedes: F-20261014-pbwk

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
Every record of the proposal is proposed.

** Minimal guarantee
The standing records are as they were.

** Success guarantee
The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate.

** Stakeholders and interests
- i1. Record keeper – wants the proposal to say what they now mean before anyone agrees to it.

** Main success scenario
1. The record keeper tells the agent what to change in the proposal.
2. The agent _drafts a record in its category's form_ for each record the record keeper changes.
3. The agent _finds the sentences the proposal now invalidates_.
4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence.

** Extensions
4a. A record the proposal supersedes no longer stands:
    4a1. The recs files refuse the revision.
    4a2. The agent _validates the proposal against the standing records_; back to 1.
4b. A write rule refuses the revision:
    4b1. The agent tells the record keeper each rule that refused it and what it found; back to 2.

** Business rules
- 4a1: `BR-20261128-bz1d: A successor replaces only a standing record`
- 4b1: `BR-20261128-2j6n: No citation joins a missing record or section`
```

Edges: 4a1 cites BR-20261128-bz1d; 4b1 cites BR-20261128-2j6n; 4b1 uses UL-20261128-xstz; 1 uses UL-20261015-5dhq; 1 uses UL-20261128-2rd1; 1 uses UL-20261128-xstz; 2 calls UC-20261128-ezb8; 2 uses UL-20261015-0twc; 2 uses UL-20261015-3avc; 2 uses UL-20261128-xstz; 3 uses UL-20261128-yyb8; 3 uses UL-20261128-xstz; 4 uses UL-20261128-2rd1; 4 uses UL-20261015-5wrg; 4 uses UL-20261128-yyb8; 4 uses UL-20261128-xstz; 4a2 calls UC-20261128-e9d1; 4a uses UL-20261015-b7wy; (record) uses UL-20261128-h0vf; 3 calls UC-20261128-6gta; 3 uses UL-20261128-2rd1; 4a2 uses UL-20261128-xstz

### `UC-20261128-4wsa: Agree to a proposal` (UC)

Supersedes: F-20261014-pbwk, F-20261026-tacr

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
Every record of the proposal is proposed.

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
Every record of the proposal stands, and every record it supersedes is superseded, in one record change.

** Stakeholders and interests
- i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.

** Main success scenario
1. The record keeper asks the agent for a proposal to agree to.
2. The agent shows the record keeper the proposal, with each sentence it invalidates and its replacement.
3. The record keeper agrees.
4. The agent _validates the proposal against the standing records_.
5. The recs files accept the proposal whole.

** Extensions
1a. A review has just shown the proposal: continue at 3.
3a. The record keeper _revises the proposal_; back to 2.
3b. The record keeper _abandons the proposal_; the use case fails.
3c. The record keeper defers: the use case fails; the proposal stays proposed.
4a. The proposal does not hold against the standing records:
    4a1. The record keeper _revises the proposal_; back to 2.
    4a2. The record keeper agrees to accept the proposal; continue at 5.
5a. A record the proposal supersedes no longer stands:
    5a1. The recs files refuse the acceptance; back to 4.
5b. A write rule refuses the acceptance:
    5b1. The agent tells the record keeper each rule that refused it and what it found.
    5b2. The record keeper _revises the proposal_; back to 2.

** Business rules
- 5a1: `BR-20261128-bz1d: A successor replaces only a standing record`
- 5b1: `BR-20261128-xzqx: Only a proposed or an accepted record changes status`; `BR-20261128-wppm: One status change per record per record change`
```

Edges: 5a1 cites BR-20261128-bz1d; 5b1 cites BR-20261128-xzqx; 5b1 cites BR-20261128-wppm; 5b1 uses UL-20261128-xstz; 1 uses UL-20261015-5dhq; 1 uses UL-20261128-2rd1; 1 uses UL-20261128-xstz; 2 uses UL-20261128-yyb8; 2 uses UL-20261128-2rd1; 2 uses UL-20261128-xstz; 4 calls UC-20261128-e9d1; 4 uses UL-20261015-b7wy; 5 uses UL-20261015-x3nr; 5 uses UL-20261128-2rd1; 5 cites ADR-20261128-qd7w §Decision; 1a uses UL-20261128-2rd1; 1a cites UC-20261128-d79g §4; 3a calls UC-20261128-pswg; 3a uses UL-20261128-2rd1; 3b calls UC-20261128-va65; 3b uses UL-20261128-2rd1; 3c uses UL-20261128-2rd1; 3c uses UL-20261015-qzvs; 4a1 calls UC-20261128-pswg; 4a uses UL-20261015-b7wy; 4a uses UL-20261128-2rd1; 5a uses UL-20261015-b7wy; 5b2 calls UC-20261128-pswg; (record) uses UL-20261128-h0vf; 4 uses UL-20261128-xstz; 4a1 uses UL-20261128-2rd1; 4a2 uses UL-20261128-2rd1; 4a2 uses UL-20261015-x3nr

### `UC-20261128-va65: Abandon a proposal` (UC)

Supersedes: F-20261014-pbwk

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
Every record of the proposal is proposed.

** Minimal guarantee
The standing records are as they were.

** Success guarantee
Every record of the proposal is Abandoned.

** Stakeholders and interests
- i1. Record keeper – wants a proposal they will not agree to closed, so that it never stands.

** Main success scenario
1. The record keeper tells the agent which proposal to abandon.
2. The recs files mark every record of the proposal Abandoned.

** Extensions
2a. A write rule refuses it: the agent tells the record keeper each rule that refused it and what it found; the use case fails.

** Business rules
- 2a: `BR-20261128-xzqx: Only a proposed or an accepted record changes status`; `BR-20261128-wppm: One status change per record per record change`
```

Edges: 2a cites BR-20261128-xzqx; 2a cites BR-20261128-wppm; 2a uses UL-20261128-xstz; 1 uses UL-20261015-5dhq; 1 uses UL-20261128-2rd1; 1 uses UL-20261128-xstz; 2 uses UL-20261128-2rd1; 2 uses UL-20261128-x9mt; (record) uses UL-20261128-h0vf

### `UC-20261128-e9d1: Validate a proposal against the standing records` (UC)

Supersedes: F-20261014-pbwk

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Used by
`UC-20261128-d79g §2: Review a proposal`; `UC-20261128-pswg §4a2: Revise a proposal`; `UC-20261128-4wsa §4: Agree to a proposal`

** Precondition
Every record of the proposal is proposed.

** Main success scenario
1. The agent validates that each record the proposal supersedes still stands.
2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one.

** Extensions
1a. A record the proposal supersedes no longer stands:
    1a1. The agent names the record and the change that took it out of standing.
    1a2. The agent validates that no standing record already decides what the proposal records; the use case fails.
2a. A sentence the proposal invalidates has no successor in it:
    2a1. The agent names the invalidated sentence and the record that holds it; the use case fails.

** Business rules
- 1a1: `BR-20261128-bz1d: A successor replaces only a standing record`
- 1a2: `BR-20261128-5hxk: Only standing records count in a decision`
```

Edges: 1a1 cites BR-20261128-bz1d; 1a1 uses UL-20261128-xstz; 1a2 cites BR-20261128-5hxk; 1 uses UL-20261128-2rd1; 1 uses UL-20261015-b7wy; 2 calls UC-20261128-6gta; 2 uses UL-20261015-5wrg; 2 uses UL-20261128-yyb8; 2 uses UL-20261128-2rd1; 2 uses UL-20261128-xstz; 1a uses UL-20261015-b7wy; 1a2 uses UL-20261015-b7wy; 1a2 uses UL-20261128-xstz; 2a uses UL-20261128-yyb8; 2a1 uses UL-20261128-yyb8; 2a1 uses UL-20261015-0twc; 2a1 uses UL-20261128-xstz; (record) cites UC-20261128-d79g §2; (record) cites UC-20261128-pswg §4a2; (record) cites UC-20261128-4wsa §4; (record) uses UL-20261128-h0vf; 1 uses UL-20261128-xstz

### `UC-20261128-ezb8: Draft a record in its category's form` (UC)

Supersedes: F-20261015-d7hq

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Used by
`UC-20261128-gbqx §4: Create a proposal`; `UC-20261128-pswg §2: Revise a proposal`

** Main success scenario
1. The recs files give the agent the template and the examples for the record's category.
2. The agent drafts the record in its category's form from them.

** Extensions
2a. The record needs a term the ubiquitous language does not define:
    2a1. The agent offers candidate words, built from terms the ubiquitous language already defines.
    2a2. The record keeper agrees to one.
    2a3. The agent drafts its ubiquitous language record into the proposal; continue at 2.
2b. The record is a data description whose Lean does not compile:
    2b1. The agent shows the record keeper each record that does not compile; back to 2.

** Technology and data variations
var 2. The record keeper drafts the record by hand, from the same template and examples.
var 2'. The record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form.
var 2b. The recs files compile the Lean, or the record keeper compiles it on their side, the agent helping.

** Business rules
- 2a1: `BR-20261128-45v1: Defined words are not offered as candidates`; `BR-20261128-qmrt: A concept goes by one term`
- 2a2: `BR-20261128-a7j8: New terms wait for the record keeper's agreement`
```

Edges: 1 uses UL-20261015-3avc; 1 uses UL-20261128-xstz; 2 uses UL-20261015-0twc; 2 uses UL-20261015-3avc; 2 uses UL-20261128-xstz; 2a uses UL-20261015-jvrn; 2a1 cites BR-20261128-45v1; 2a1 cites BR-20261128-qmrt; 2a1 uses UL-20261128-xstz; 2a2 cites BR-20261128-a7j8; 2a3 uses UL-20261128-2rd1; 2a3 uses UL-20261128-xstz; 2b1 uses UL-20261128-xstz; var 2 uses UL-20261015-5dhq; var 2 uses UL-20261015-0twc; var 2b uses UL-20261015-5dhq; var 2b uses UL-20261128-xstz; (record) cites UC-20261128-gbqx §4; (record) cites UC-20261128-pswg §2; (record) uses UL-20261128-h0vf

### `UC-20261128-6gta: Find the sentences a proposal invalidates` (UC)

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Used by
`UC-20261128-gbqx §5: Create a proposal`; `UC-20261128-pswg §3: Revise a proposal`; `UC-20261128-e9d1 §2: Validate a proposal against the standing records`

** Main success scenario
1. The recs files give the agent each record that cites or uses a record the proposal supersedes or retires, and each record that cites or uses those.
2. The recs files give the agent a list of standing records found to be related to the proposal.
3. The agent vets that list, keeping each record that bears on the proposal.
4. The agent finds each sentence in the records given and kept that the proposal invalidates.
5. The agent drafts the wording that replaces each invalidated sentence.

** Extensions
4a. The proposal invalidates no sentence: the use case succeeds.

** Business rules
- 4: `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence`
```

Edges: 1 uses UL-20261015-0twc; 1 uses UL-20261015-aycy; 1 uses UL-20261128-2rd1; 1 uses UL-20261015-sc9n; 1 uses UL-20261015-t5vd; 1 uses UL-20261128-xstz; 2 uses UL-20261128-2rd1; 2 uses UL-20261128-xstz; 3 uses UL-20261015-0twc; 3 uses UL-20261128-2rd1; 3 uses UL-20261128-xstz; 4 uses UL-20261015-0twc; 4 cites BR-20261128-h8h7; 4 uses UL-20261128-yyb8; 4 uses UL-20261128-2rd1; 4 uses UL-20261128-xstz; 5 uses UL-20261128-yyb8; 5 uses UL-20261128-xstz; 4a uses UL-20261128-2rd1; 4a uses UL-20261128-yyb8; (record) cites UC-20261128-gbqx §5; (record) cites UC-20261128-pswg §3; (record) cites UC-20261128-e9d1 §2; (record) uses UL-20261128-h0vf; 2 uses UL-20261015-b7wy

### `BR-20261128-5hxk: Only standing records count in a decision` (BR)

Supersedes: F-20261014-pbwk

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

Edges: (record) uses UL-20261128-yyb8; (record) uses UL-20261015-agvt; (record) uses UL-20261128-x9mt; (record) uses UL-20261128-s1m6; (record) uses UL-20261015-b7wy

### `BR-20261128-bz1d: A successor replaces only a standing record` (BR)

```
Rule: Only a standing record is superseded.

1. The one where the record stands
Given the architectural decision "Serve the records service over HTTP" stands
  And Ola has proposed a successor to it
When Ola agrees to her proposal
Then "Serve the records service over HTTP" is superseded

2. The one where Mara's successor is accepted first
Given "Serve the records service over HTTP" is superseded by Mara's successor
When Ola proposes her own successor to it
Then the recs files refuse the proposal, naming Mara's successor

3. The one where Mara's successor is accepted before Ola agrees
Given Ola has proposed a successor to "Serve the records service over HTTP"
  And Mara's successor to it has since been accepted
When Ola agrees to her proposal
Then the recs files refuse to accept it, naming Mara's successor

4. The one where the record is only proposed
Given the architectural decision "Serve the records service over MCP" is proposed
When Ola proposes a successor to it
Then the recs files refuse the proposal
```

Edges: (record) uses UL-20261015-b7wy; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-qzvs; 2 cites UI-20261128-63jj; 3 cites UI-20261128-63jj; 4 cites UI-20261128-ekje; (record) uses UL-20261128-2rd1

### `BR-20261128-2j6n: No citation joins a missing record or section` (BR)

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

Edges: (record) uses UL-20261128-s1m6; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; 2 cites UI-20261128-ekje

### `BR-20261128-45v1: Defined words are not offered as candidates` (BR)

Supersedes: F-20261015-d7hq

```
Rule: A candidate for a new term is a word the ubiquitous language does not yet define.

1. The one where the word is not yet defined
Given the ubiquitous language defines "Record" and not "record history"
  And Ola's record needs a word for the history of one record's status
When the agent offers candidate words
Then "record history" can be among them

2. The one where the word is already defined
Given the ubiquitous language defines "Projection"
  And Ola's record needs a word for the history of one record's status
When the agent offers candidate words
Then "projection" is not among them
```

Edges: (record) uses UL-20261015-jvrn; (record) uses UL-20261128-xstz

### `BR-20261128-a7j8: New terms wait for the record keeper's agreement` (BR)

Supersedes: F-20261015-d7hq

```
Rule: A new term enters a record only once the record keeper agrees to it.

1. The one where Ola agrees to a word
Given the agent offered "record history" and "status log" for the history of one record's status
  And Ola agreed to "record history"
When the agent drafts the record
Then "record history" enters the record

2. The one where Ola has not answered
Given the agent offered "record history" and "status log" for the history of one record's status
  And Ola has not answered
When the agent drafts the record
Then neither word enters the record
```

Edges: (record) uses UL-20261015-jvrn; (record) uses UL-20261015-5dhq; (record) uses UL-20261015-0twc; (record) uses UL-20261128-xstz

### `BR-20261128-qmrt: A concept goes by one term` (BR)

Supersedes: F-20261015-d7hq

```
Rule: Each concept has one term and no synonym.
```

Edges: (record) uses UL-20261015-jvrn

### `UI-20261128-5qtt: The reply that shows a proposal` (UI)

~~~~
Presents `UC-20261128-d79g §3: Review a proposal` and `UC-20261128-4wsa §2: Agree to a proposal`:
- `Review a proposal §3`: the proposal is shown for review
- `Agree to a proposal §2`: the proposal is shown for the record keeper's agreement

When the proposal is shown, the reply:
- opens by saying what the change proposes. Say 'This change proposes [number of records].'
- gives each proposed record by its record name, then its text exactly as the records database holds it, in a code block;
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
~~~~

Edges: (record) cites UC-20261128-d79g §3; (record) cites UC-20261128-4wsa §2; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261128-yyb8; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy; (record) uses UL-20261015-qzvs; (record) uses UL-20261128-2rd1

### `UI-20261128-ekje: The reply that tells the record keeper why a write rule refused a change` (UI)

```
Presents `UC-20261128-gbqx §6b1: Create a proposal`, `UC-20261128-pswg §4b1: Revise a proposal` and `UC-20261128-4wsa §5b1: Agree to a proposal`:
- `Create a proposal §6b1`: a write rule refuses the proposal
- `Revise a proposal §4b1`: a write rule refuses the revision
- `Agree to a proposal §5b1`: a write rule refuses the acceptance

The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.

It then says what became of the change, and ends with the step the work goes back to, by its citation; at `Agree to a proposal §5b1` that step is the first of `Revise a proposal`. At `Create a proposal §6b1`, say 'The records are as they were. Back to [citation of the step].' At `Revise a proposal §4b1` and `Agree to a proposal §5b1`, say 'The change is left as it was proposed. Back to [citation of the step].'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Create a proposal §6b1`, for one rule and one finding:

    `BR-20261128-2j6n: No citation joins a missing record or section` refuses this change:
    - `UI-20261203-r7tw: The reply that lists a term's uses` cites `UW-20261014-svb1 §7: Rename a term`, which has no step 7.

    The records are as they were. Back to `UC-20261128-gbqx §4: Create a proposal`.
```

Edges: (record) cites UC-20261128-gbqx §4, §6b1; (record) cites UC-20261128-pswg §1, §2, §4b1; (record) cites UC-20261128-4wsa §5b1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy

### `UI-20261128-63jj: The reply that tells the record keeper a record no longer stands` (UI)

```
Presents `UC-20261128-gbqx §6a2: Create a proposal` and `UC-20261128-e9d1 §1a1: Validate a proposal against the standing records`:
- `Create a proposal §6a2`: a record the proposal supersedes no longer stands when the record is proposed
- `Validate a proposal against the standing records §1a1`: a record the proposal supersedes no longer stands once it is proposed

The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its stamp, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [stamp].' or, for a retired record, '[record name] was retired in the change of [stamp].' At `Create a proposal §6a2`, then say 'The records are as they were.' At `Validate a proposal against the standing records §1a1`, then say 'Your change is left as it was proposed.'

Both end with the step the work goes back to, by its citation; at `Validate a proposal against the standing records §1a1` that step is the first of `Revise a proposal`. Say 'Back to [citation of the step].'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Create a proposal §6a2`:

    `ADR-20261128-jkhk: Serve the records service over HTTP` was superseded by `ADR-20261203-m3vt: Serve the records service over HTTP and MCP` in the change of 2026-12-03T09:58:01.204117350Z. The records are as they were.

    Back to `UC-20261128-gbqx §3: Create a proposal`.
```

Edges: (record) cites UC-20261128-gbqx §3, §6a2; (record) cites UC-20261128-e9d1 §1a1; (record) cites UC-20261128-pswg §1; (record) cites BR-20261128-bz1d; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-t5vd; (record) uses UL-20261128-2rd1

### `UI-20261128-6q7r: The reply that tells the record keeper an invalidated sentence has no successor` (UI)

~~~~
Presents `UC-20261128-e9d1 §2a1: Validate a proposal against the standing records`:
- `Validate a proposal against the standing records §2a1`: a sentence the proposal invalidates has no successor in it

The reply names the record that holds the invalidated sentence, by the citation of its record, and quotes the sentence exactly in a code block. It ends with the step the work goes on at, which is the first of `Revise a proposal`. Say 'This proposal invalidates a sentence of [citation of its record], and holds no successor for it:', then the sentence, then 'Revise the proposal to add its replacement.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Validate a proposal against the standing records §2a1`:

    This proposal invalidates a sentence of `ADR-20261015-q54w §Context: The agent speaks in the ubiquitous language`, and holds no successor for it:
    ```
    The record keeper and the system meet through the agent.
    ```
    Revise the proposal to add its replacement.
~~~~

Edges: (record) cites UC-20261128-e9d1 §2a1; (record) cites UC-20261128-pswg §1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy; (record) uses UL-20261128-yyb8; (record) uses UL-20261128-2rd1

### `UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned` (UI)

```
Presents `UC-20261128-va65 §2a: Abandon a proposal`:
- `Abandon a proposal §2a`: a write rule refuses the abandonment because a record of the proposal is already accepted or abandoned

The reply names the record by its record name, says which of the two it is, and names the change that made it so, by its stamp, then says what became of the records. Say '[record name] was [accepted | abandoned] in the change of [stamp].' and 'The records are as they were.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Abandon a proposal §2a`:

    `UL-20261203-m4tw: Quote` was accepted in the change of 2026-12-03T09:58:01.204117350Z.
    The records are as they were.
```

Edges: (record) cites UC-20261128-va65 §2a; (record) cites BR-20261128-xzqx; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-x3nr; (record) uses UL-20261128-x9mt; (record) uses UL-20261128-2rd1

### `UL-20261128-2rd1: Proposal` (UL)

```
One or more record changes submitted together for the record keeper's agreement.
```

Edges: (record) uses UL-20261128-s1m6; (record) uses UL-20261015-5dhq

### `UL-20261128-s1m6: Record change` (UL)

Supersedes: UL-20261015-4pyj

```
Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one stamp.
```

Edges: (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; (record) uses UL-20261128-x9mt; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-0twc

### `UL-20261128-h0vf: Recs files` (UL)

```
The set of the skills, recs-db and the records service that a project keeps its records with.
```

Edges: (record) uses UL-20261015-0twc

### `UL-20261128-xstz: Agent` (UL)

Supersedes: UL-20261015-3h0t

```
The LLM agent that the record keeper runs and the recs files instruct, which drafts record changes and sends them at the record keeper's direction.
```

Edges: (record) uses UL-20261015-5dhq; (record) uses UL-20261128-h0vf; (record) uses UL-20261128-s1m6

### `ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills` (ADR)

Restated 2026-11-29 at the record keeper's decision (`rework.org` "Actors", line 51), their option (a); it was `Act through an LLM agent that the skills instruct`. Before that, redrafted 2026-11-28 against the published examples, as changes 1 and 2 were (`git show c154e57`, `704345a`; knowledge base, `Published ADRs state the forces a decision answers, the one choice made, and what that choice brings` and `ADR guidance gives the context the forces, the decision one active choice, and the consequences all that follows`).

Modelled on: Arachne 003, "Datomic-based Configuration": the needs stated first as facts, then each option set beside them and described by what it does to them, the choice in one sentence. GOV.UK 0019, "Centralise MySQL Databases", for the risk stated plainly and said to be accepted.

```org
* ADR-20261128-6w7y Instruct the record keeper's LLM agent through skills
** Context
The record keeper directs record changes in their own words and agrees to
each before it stands, and may reword a draft, ask a question back, or
decline. A record change needs judgement over prose: placing a record in its
category by the placement tests, drafting it in its category's form, and
finding every sentence it invalidates across the records. The write rules,
held in the service, check a record change's form, not that judgement.

The record keeper could write each record change by hand and send it to the
service: every placement, draft and search for invalidated sentences is then
theirs, done by reading the records. A program could send a language model
prompts fixed in its code, one step after another: it asks the record keeper
what its steps ask, in their order, has no step for a reply its steps did not
foresee, and changes only with a change to the program. An LLM agent that
skills instruct works in conversation with the record keeper, in the harness
and on the model they run it with, beside instructions of their own: it reads
and writes prose, follows instructions written as prose, runs recs-db's
commands, and holds only what fits its context window, and what it does with
one instruction varies from run to run.
** Decision
We will ship what the recs files do as skills that instruct the LLM agent
the record keeper runs, with recs-db as that agent's way to the records.
** Consequences
The record keeper directs and agrees in conversation, in their own words,
and the agent places, drafts and finds the invalidated sentences that the
record keeper reads before agreeing. The use cases name the record keeper as
their primary actor, the agent for the work the skills instruct, and the
recs files for what the write rules enforce and the reads they answer. We
choose none of the harness, the model or the record keeper's own
instructions, and what the agent does changes with each of them and with the
skills' text, and is shown only by running it. The skills recommend, and
only the write rules bind: the agent sends record changes, and asks for the
records, through recs-db's commands, and the write rules refuse what it
sends that breaks them, whatever it read. The skills recommend against a
record change the record keeper has not asked for, and cannot prevent one; a
record change the agent sends is the record keeper's. A misplaced record, or
an invalidated sentence the agent missed, breaks no write rule, and only the
record keeper, reading the change, can catch it, a risk we accept.

A project's records can outgrow the agent's context window, so the skills
have it read them in bounded reads, the ubiquitous language in two tiers
among them. Each category's template ships in a skill's =assets/= and its
examples in that skill's =references/=, loaded when needed. A word it coins
or drifts to is one no one agreed to, and characters it is asked to draw at
random repeat; the decision that it speak in the ubiquitous language answers
the first, and the decision that a command draw each identifier the second.
Each record change made through the skills takes a harness that runs an LLM
agent, and the model's time, which we accept.
```

Edges:

- from §Context: uses UL-20261015-5dhq (Record keeper)
- from §Context: uses UL-20261128-s1m6 (Record change)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-3avc (Category)
- from §Context: uses UL-20261015-es61 (Placement tests)
- from §Context: uses UL-20261128-yyb8 (Invalidated sentence)
- from §Context: uses UL-20261128-xstz (Agent)
- from §Context: cites UC-20261128-gbqx §2, §4, §5 (Create a proposal)
- from §Context: cites ADR-20261128-dwfj §Decision (Hold the write rules in the records service)
- from §Decision: uses UL-20261128-xstz (Agent)
- from §Decision: uses UL-20261015-5dhq (Record keeper)
- from §Decision: uses UL-20261128-h0vf (Recs files)
- from §Consequences: uses UL-20261015-5dhq (Record keeper)
- from §Consequences: uses UL-20261128-xstz (Agent)
- from §Consequences: uses UL-20261128-s1m6 (Record change)
- from §Consequences: uses UL-20261128-yyb8 (Invalidated sentence)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261026-3m08 (Identifier)
- from §Consequences: uses UL-20261015-3avc (Category)
- from §Consequences: uses UL-20261128-h0vf (Recs files)
- from §Consequences: cites ADR-20261128-dwfj §Consequences (Hold the write rules in the records service)
- from §Consequences: cites ADR-20261128-jkhk §Consequences (Serve the records service over HTTP)
- from §Consequences: cites ADR-20261015-q54w §Decision (The agent speaks in the ubiquitous language)
- from §Consequences: cites ADR-20261026-77gd §Decision (Identify a record by the date it was drafted and four random characters)

What changed at the decisions on searching and on template and examples (2026-11-29): the Consequences gain one sentence, after the bounded reads, "Each category's template ships in a skill's =assets/= and its examples in that skill's =references/=, loaded when needed." (the record keeper's decision; agentskills.io/specification: `assets/` holds templates, `references/` holds "additional documentation that agents can read when needed"), and a USES edge to `UL-20261015-3avc: Category`. The paragraph is rewrapped; nothing else changes.

What changed at the decisions on advice, finding and drafting (2026-11-29): the Context's "and the recs files for what the write rules enforce." became "and the recs files for what the write rules enforce and the reads they answer." (candidate), since three steps now name the recs files for a read (item 12 of "What the decisions on advice, finding and drafting changed"); its three USES edges to `Agent` now go to `UL-20261128-xstz`.

What changed at the step-subject decision (2026-11-29): the Context's sentence "The use cases name the recs files as the system and the record keeper as its primary actor, and nothing that does the work." became "The use cases name the record keeper as their primary actor, the agent for the work the skills instruct, and the recs files for what the write rules enforce." (candidate; judgement call 6 of "What the step-subject decision changed"). Edges unchanged.

What changed in this restatement (2026-11-29):
- Title: "Instruct the record keeper's LLM agent through skills" (was "Act through an LLM agent that the skills instruct"): the agent is the record keeper's, so the recs files do not act through it; the skills instruct it.
- Context: the three options are kept (by hand; a program with fixed prompts; an agent the skills instruct). "The use cases name the recs files as the system, and nothing inside them that does the work." read as if the agent were inside the recs files, unnamed; it now reads "The use cases name the recs files as the system and the record keeper as its primary actor, and nothing that does the work." The third option now says the agent runs "in the harness and on the model they run it with, beside instructions of their own", the force the record keeper's decision names; "An LLM agent that the skills instruct" became "An LLM agent that skills instruct", since the option is any such agent. Gains a USES edge to `UL-20261128-h0vf: Recs files`, which the text names and no edge carried.
- Decision: one choice, as the record keeper worded it in outline: ship what the recs files do as skills that instruct the record keeper's LLM agent, with recs-db as its way to the records. "with recs-db as that agent's way to the records" is back in the Decision, at the record keeper's wording; it is said also by `ADR-20261128-jkhk §Consequences` ("An agent reaches the service through recs-db's commands"), which the Consequences still cite. Gains USES edges to `Record keeper` and `Recs files`.
- Consequences: added that we choose none of the harness, the model or the record keeper's own instructions, and what the agent does changes with each (folded into the sentence that it changes with the skills' text and is shown only by running it); that the skills recommend and only the write rules bind; that the skills recommend against a record change the record keeper has not asked for and cannot prevent one, and a record change the agent sends is the record keeper's. Kept: directing and agreeing in conversation; recs-db's commands and the write rules (`dwfj`, `jkhk`); the misplaced record or missed invalidated sentence caught only by the record keeper's reading, a risk accepted ("a invalidated" corrected to "an invalidated"); bounded reads and the two tiers; the coined word and the repeated draw, answered by `q54w` and `77gd`; the harness and the model's time, now "Each record change made through the skills", since a record change sent by hand needs neither.
- Edges otherwise as before: §Context cites `UC-20261128-gbqx §2, §4, §5` and `dwfj §Decision`; §Consequences cites `dwfj §Consequences`, `jkhk §Consequences`, `q54w §Decision` and `77gd §Decision`.

Before this restatement, it read:

```
** Decision
We will have the recs files act through an LLM agent that the skills
instruct.
```

What changed in the revision of 2026-11-28: its two USES edges to `Record change` now go to the successor, `UL-20261128-s1m6`; the text is unchanged. Under the new definition "agrees to each before it stands" of record changes still reads true of the proposal they make up (checked; not listed).

What changed in the redraft before: nothing. Its §Context still cites `UC-20261128-gbqx §2, §4, §5`, which are placing, drafting and finding the invalidated sentences in `Create a proposal` as they were in `Create a record`; the text is unchanged, and still reads "agrees to each before it stands" of record changes (kept: the record keeper directs record changes, and the ADR's argument does not turn on what is agreed as a whole).

Earlier, in the redraft of Create: the edge from §Context to `Create a record` came to name §2, §4, §5, Create's old §2 and §3 having become §2 to §5.

What changed from the draft before (2026-11-28, against the published ADR examples):
- Context: was what the record keeper does, what a record change needs, and what an LLM agent is. Now the forces as facts: the record keeper directs in their own words, agrees before anything stands, and may reword, ask back or decline (`rework.org` line 57, and `Agree to a record change §2a, §2b`); a record change needs judgement over prose (`Create a record §2, §4, §5`, then keyed §2 and §3); the write rules, held in the service, check form and not that judgement (`dwfj` §Decision, the edge `rework-material/todo.md` asked for); the use cases name the recs files and nothing inside them (`rework.org` lines 48 and 50, so the agent is a choice inside the recs files and no stakeholder). Then the three options, each by what it does to those forces: the record keeper writing each change by hand; a program sending a language model prompts fixed in its code; an LLM agent that the skills instruct, in conversation, which holds only what fits its context window and varies from run to run.
- Decision: was three choices ("the skills instruct it, recs-db is its way to the records, and the service holds the write rules"). Now one: act through an LLM agent that the skills instruct. "the service holds the write rules" is `dwfj`'s decision, and the Context cites it; "recs-db is its way to the records" is `jkhk` §Consequences ("An agent reaches the service through recs-db's commands"), and said more than any accepted record, since reads are not restricted to the service (`rework.org` line 79); the Consequences now say the agent sends record changes and asks for the records through recs-db's commands, citing `jkhk`.
- Consequences: kept that the record keeper directs and agrees in conversation; the write rules refuse what the agent sends that breaks them, whatever it read (`dwfj` §Consequences); bounded reads, the ubiquitous language in two tiers among them (`rework.org` lines 50 and 77); the coined word and the repeated random draw, now described rather than named, as changes 1 and 2 do, and carried by edges to `q54w` §Decision and `77gd` §Decision. Added: the risk that a misplaced record or a missed invalidated sentence breaks no write rule and only the record keeper can catch it, accepted; what the agent does changes with the skills' text and is shown only by running it; every record change takes a harness running an LLM agent and the model's time, accepted. Gone: "What the agent does is checked by evals" (a candidate split, below); "it draws no identifier itself" restated `77gd`'s Decision.
- Edges: added §Context uses Record, Category, Agent; §Context cites `dwfj` §Decision; §Consequences uses Record keeper, Record change, Invalidated sentence, Record, Identifier; §Consequences cites `dwfj` §Consequences and `jkhk` §Consequences; the cite of `q54w` now names §Decision. Kept: §Context cites `Create a record` (now §2, §4, §5); §Consequences cites `77gd` §Decision.

Splits (candidates; you decide):
- *Check what the skills make the agent do by evals* (candidate title, not drafted, no identifier drawn): split out of the old Consequences. It is a choice of its own, with options of its own (the record keeper reads every reply; evals that run the agent on cases; no check) and forces of its own (the eval questions kept apart from the agent that writes skill text, `ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`), and it would hold for a program with fixed prompts as well. Folded back, `6w7y` decides two things and its Context lacks the forces for the second.
- Not split, as already decided elsewhere: the write rules in the service (`dwfj`) and the agent reaching the service through recs-db (`jkhk`); both are now edges, not choices of `6w7y`.
- Not split: "the ubiquitous language in two tiers" names one bounded read; the two tiers are the projection feature's (`rework.org` line 77), not a choice this record makes.

Two accepted records rest on this one and were written before it (re-checked 2026-11-29, both still read true with the agent outside the recs files: the record keeper meets the system through their own agent, and the agent asked for random characters is the one the skills instruct): `ADR-20261015-q54w: The agent speaks in the ubiquitous language` ("The record keeper and the system meet through the agent") and `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` ("An agent asked for random characters repeats itself"). Neither needs a successor: the edges run from `6w7y` to them.

## Choices of form (for the record keeper to agree with the record)

Each is marked **Settled** where a decision of yours (in `rework.org`) or an accepted record decides it, **Partly settled** where one decides part of it, and **Open** otherwise. Unchanged from the last draft except where it says "Now".

1. **Fields.** Open. `actor`, `scope`, `level`, `precondition` (where there is one), `used_by` (the subfunction), `minimal_guarantee` and `success_guarantee` (every user goal and the summary) are string fields; the same text sits under org headings in the record's text, in the order of Cockburn's template. A guarantee or the scope is a field, not a part, so a citation on it (`4gs6` on the summary's guarantee, before it was dropped) and the USES edge to `Recs files` hang on the record as a whole.
2. **Text and parts.** Open. The text is the whole use case; the parts repeat the pieces a citation reaches. What markup a record's text takes in the store is open (`rework-material/todo.md`).
3. **Keys, as Cockburn writes them.** Partly settled (`rework.org` line 63). Open: the handling steps as keys of their own (`6a1`), and a one-line extension as one part (`3a`), from which its CALLS edge leaves.
4. **Interests and variations.** Settled: each interest a part tied to the one Stakeholder node, `Record keeper`; a variation keyed by the step it varies (the summary's `var 1`; `Draft a record in its category's form §var 2` and `§var 2'`, two variations of one step, primed as Register Arrival of a Box keys two variations of its step 4, "4'." and "4''." (knowledge base, `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`, "Register Arrival of a Box drops every field but actor, scope and level"), and `§var 2b`, keyed to the extension whose compile it varies, as Use Case 17 keys a variation to its 1a1). Now every user goal and the summary has interests; no subfunction has any.
5. **Naming a sub use case.** Open (`todo.md`, "CALLS against CITES"). The step makes the called use case's title its verb phrase, underlined, with no record name in the text; a CALLS edge carries the link. Now twenty CALLS edges: the summary's five (`Change the standing records §1, §2, §2b1`, and two from `§var 1`), `Create a proposal §4, §5`, `Review a proposal §2, §4, §4a, §4b`, `Revise a proposal §2, §3, §4a2`, `Agree to a proposal §3a, §3b, §4, §4a1, §5b2`, and `Validate a proposal against the standing records §2`, which names `Find the sentences a proposal invalidates` with words after the underlined phrase ("…, validating that the proposal holds a successor for each record that holds one"). `Revise a proposal §3` names `Find the sentences a proposal invalidates` with a word inside the phrase ("_finds the sentences the proposal now invalidates_"), a candidate. `Revise a proposal §2` names the subfunction with words after the underlined phrase ("_draft a record in its category's form_ for each record the record keeper changes"), as Use Case 13 does ("_applies a lock conversion policy_ (Use Case 14) to the request"; knowledge base, `Published use cases name the scope in a word, write a step as one clause, and keep rules out of the steps`). `Agree to a proposal §1a` reaches `Review a proposal §4` by a CITES edge, not a CALLS edge: it names the step it is entered from, and calls nothing.
6. **Black-box subjects.** Settled (`rework.org` "Actors", the sub-line of 2026-11-29 on what the steps name): a step's subject is the record keeper, the agent (for what the skills instruct: judgement, and the reply) or the recs files (for what the write rules and the service enforce); never a skill, never the service by name. See "What the step-subject decision changed". Now (2026-11-29) validating is the agent's, and advice, and the recs files are also the subject of a read they answer (`Find the sentences a proposal invalidates §1, §2`, `Draft a record in its category's form §1`, `Review a proposal §3a1`); see "What the decisions on advice, finding and drafting changed".
7. **Conditions and handling.** Endings now settled (record keeper, 2026-11-29; `rework.org` "Actors"): "continue at N", "back to N", "the use case succeeds" (the primary actor's goal delivered) and "the use case fails" (not delivered); "the use case ends" is gone. The rest is Open, as before.
8. **A failed sub use case rolls up.** Partly settled. Now: the summary rolls the review's outcomes into two conditions at its step 2 (abandoned; deferred), and the agreement in a sitting of its own into two more under 2b1 (abandoned; deferred again); `Review a proposal §2a`, `Agree to a proposal §4a` and `Revise a proposal §4a` roll up the subfunction's two failures into one condition each; `Review a proposal §2a1` and `Agree to a proposal §4a1` send the record keeper to `Revise a proposal`, and their 2a1a and 4a1a let the record keeper keep the proposal as it is, the validation being advice. `Review a proposal §4d` rolls up the two exits of `Agree to a proposal` that leave the proposal not standing (3b, 3c) into one condition.
9. **Business rule.** Partly settled (`rework.org` lines 33, 37). Open, as before: no `rule` field; a headline title in other words than the `Rule:` line; examples as Example parts, allowed case first; `qmrt` with none.
10. **UI record.** Partly settled (a list of keys; the agent's reply at a step has a UI record). Open, as before: the condition beside each key, "Say '…'" templates, one filled-in example.
11. **Level.** Now settled (`rework.org` lines 54-55): the summary is `Summary`, the seven goals the record keeper named are `User goal`, and what only serves them is `Subfunction`.
12. **Scope.** Settled (`rework.org` line 49): "The recs files", defined by `UL-20261128-h0vf: Recs files`.
13. **Trigger only where step 1 is not it.** Open. No use case has one: each user goal's step 1 is the record keeper asking, and the subfunction is called.
14. **Business rules field.** Open, as before. Now `Change the standing records` and `Review a proposal` have none, since `4gs6`, the only rule each named, is dropped; every other use case has one, `Draft a record in its category's form` among them, carrying the three rules that left `Create a proposal`, and `Find the sentences a proposal invalidates`, carrying `BR-20261128-h8h7`, now its one home (`Validate a proposal against the standing records` carries `BR-20261128-bz1d` and `BR-20261128-5hxk` only).
15. **Used by.** Open, as before (finding 6). Now the three subfunctions have the line: `Validate a proposal against the standing records` and `Find the sentences a proposal invalidates`, naming three steps each, and `Draft a record in its category's form`, naming two. `Agree to a proposal`, a user goal now also named at `Review a proposal §4` and `Change the standing records §2b1`, has none, as no published user goal does.

## Findings (for you to decide)

1. The check that no standing record already decides it is said twice: `Create a proposal §3` and `Validate a proposal against the standing records §1a2`. Re-checked after this revision (item 8 of "What this revision changed"): neither became redundant, and nothing here changes what either does. Create runs it before anything is drafted, when there is no proposal for the subfunction to take; the re-run you decided needs it again once there is one. "A thing said in two places is a place for the records to become inconsistent" (`rework.org`, "Cite, never restate"). Either a one-step subfunction both name (Cockburn's clam, "should never be written"), or the two steps stay. Settled in part (record keeper, 2026-11-29): `Validate a proposal against the standing records` does not run at the end of `Create a proposal`.
2. Old finding 1 stands, now on `Change the standing records` i2 and `Agree to a proposal` i2: "nothing to stand that was agreed against records that no longer stand" is met only for a record the proposal supersedes (`Validate a proposal against the standing records §1a`, `Agree to a proposal §5a`, `bz1d`). No write rule looks at a record a proposal only cites or uses (change 2's open question, option (a)).
3. `Agree to a proposal §5` cites `qd7w` §Decision (one stamp); "whole" is `dpfk` §Consequences, which no edge reaches. Whether a use case cites an architectural decision is open.
4. The service also refuses by `identifier_form`, `identifier_unique` and `revise_only_proposed`, and no business rule carries any of them, so `UI-20261128-ekje` has no record name to give for them. `revise_only_proposed` now bears on `Revise a proposal §4b` (a record another record keeper accepted or abandoned meanwhile).
5. `Revise a proposal §4a` and `Agree to a proposal §5a` reach the subfunction after a refused write, now a step of its own (`Revise a proposal §4a1`, `Agree to a proposal §5a1`); the subfunction then names the record (1a1) that the refusal found. No UI record presents 4a1 or 5a1, so the reply at 1a1 (`63jj`, "Your change is left as it was proposed.") carries both.
6. Each subfunction's Used by line restates the reverse of its CALLS edges (three each for `Validate a proposal against the standing records` and `Find the sentences a proposal invalidates`, two for `Draft a record in its category's form`), and must change whenever a caller is added (old finding 9).
7. Settled by this revision: `Revise a proposal §4a` now goes back to 1 instead of failing, so `Revise a proposal` has no failure exit for `Agree to a proposal §3a, §4a, §5b2` or `Review a proposal §2a, §4a` to catch.
8. The service being down: no use case has an extension for it (`dpfk` §Consequences).
9. Examples name records of this project by their titles in quotes, in states those records are not in, and draw no edge to them (old finding 11).
10. `UI-20261128-5qtt` says nothing of an invalidated sentence in a file that is not a record (`AGENTS.md`, `docs/vision.org`), which waits on review Q3.
11. `UL-20261128-h0vf: Recs files` names parts a change of realization would retire (old finding 10).
12. Settled (record keeper, 2026-11-28): `Change the standing records` has two steps, fewer than Cockburn's three to nine (knowledge base, `Cockburn Use Cases — Reference`, "The main success scenario is 3–9 goal-achieving steps"); it keeps a scenario with an order, creating a proposal and then reviewing it, which ends by agreeing, and is not a menu. Nothing remains.
13. Settled (record keeper, 2026-11-28): the success guarantee is "The standing records hold what the record keepers agreed to.", which fits a proposal that retires a record (`var 1`). It was "The record stands, with a successor standing for each record that held a sentence it invalidates.". Nothing remains.
14. New with the retitling. For a retirement, i2's first clause (no other record keeper's change overwritten) is met only by `BR-20261128-xzqx: Only a proposed or an accepted record changes status`, refusing at `Agree to a proposal §5b`: `Validate a proposal against the standing records §1` validates only that each record the proposal supersedes still stands, so a record superseded by another record keeper after its retirement was proposed reaches the record keeper as a write rule's refusal (`UI-20261128-ekje`), not as "no longer stands" (`UI-20261128-63jj`). This waits on the service card that holds a pending retirement in a proposal.
15. New. The read "each record that cites or uses it, and each record that cites or uses those" is said twice: `Find the sentences a proposal invalidates §1` (from what the proposal supersedes or retires) and `Review a proposal §3a1` (from one record). Naming the subfunction at 3a would draft replacements a review does not want; a subfunction for the read alone would be one step (the clam). Either the two stay, or the read becomes a record of its own that both cite (an IO record or a projection-like read, as `rework.org` "recs-db" lists `cites`, `uses` and `cited-by`). Settled (record keeper, 2026-11-29): `Review a proposal §3a` stays as it is; the two stay.
16. Settled (record keeper, 2026-11-29): a proposal that only adds a record reached no record by `Find the sentences a proposal invalidates §1`. The subfunction now always also searches, at its steps 2 and 3, for every proposal ("What the decisions on searching and on template and examples changed", item 1). Nothing remains.
17. Settled (record keeper, 2026-11-29): "references" in `Draft a record in its category's form §1` collided with `UL-20261028-tk52: Reference`. The use case now says "template and examples", and the skill format's `assets/` and `references/` are named only in `ADR-20261128-6w7y §Consequences`. Nothing remains.

## What it dissolves

The map's Q1 is still open. The write rules let a feature be superseded only once, so every successor of a feature arrives in the same change. The JSON names in `supersedes` only the features this change carries whole.

| Feature § | Carried by |
|---|---|
| `F-20261014-0ymh §1: A record is placed in one category` | `UL-20261015-0twc: Record` ("Every record belongs to one category"), which doesn't change (map Q2) |
| 0ymh §2 | `Create a proposal §2` |
| 0ymh §3 | `Create a proposal §2a, §2a1, §2a2` |
| 0ymh §4 | `Create a proposal §3` |
| 0ymh §5 | `Create a proposal §3a`, and `Change the standing records §var 1`, which names Supersede |
| `F-20261015-d7hq §1: A new term is proposed as candidates before it is written` | `Draft a record in its category's form §2a, §2a1, §2a2, §2a3` (was its §1a…, and before that `Create a proposal §4a, §4a1, §4a2, §4a3`) |
| d7hq §2 | `Draft a record in its category's form §2a1` (was its §1a1, and before that `Create a proposal §4a1`) |
| d7hq §3, §4, §5 | `BR-20261128-45v1`, `BR-20261128-a7j8`, `BR-20261128-qmrt` |
| `F-20261014-pbwk §1: A record change is agreed before it stands` | `Agree to a proposal §3, §5` (the record keeper agrees before the recs files accept), with the definitions `UL-20261015-qzvs: Proposed`, `UL-20261015-x3nr: Accepted` and `UL-20261015-b7wy: Standing record`, which don't change; it was `BR-20261128-4gs6`, now dropped |
| pbwk §2 | `BR-20261128-5hxk` |
| pbwk §3 | `Review a proposal §3` and `Agree to a proposal §2`; "together" is the layout of `UI-20261128-5qtt` |
| pbwk §4 | `Revise a proposal`, named at `Review a proposal §4a` and `Agree to a proposal §3a` |
| pbwk §5 | `Abandon a proposal`, named at `Review a proposal §4b` and `Agree to a proposal §3b` |
| pbwk §6 | `Validate a proposal against the standing records §2a, §2a1`, which names the sentence; `Review a proposal §2a` and `Agree to a proposal §4a`, which send it to `Revise a proposal`; the sentence is then shown at `Review a proposal §3` or `Agree to a proposal §2` (the "(added)" line of `UI-20261128-5qtt`) |
| `F-20261026-tacr §1: A record is written with its identifier and its line in its projection` | `Create a proposal §6`; "a file of its own" and "the Proposed heading" fall with change 1 |
| tacr §2, §3, §5 | `ADR-20261026-77gd` and `UL-20261128-x9mt: Abandoned` (map Q2); §3 also the service's `identifier_unique` |
| tacr §4, §6, §8 | no home |
| tacr §7 | `Agree to a proposal §5` |

`F-20261014-cjkm: Falsified sentences are found with their replacements` is still held back: §1 and §4 are `Find the sentences a proposal invalidates`, named at `Create a proposal §5`, `Revise a proposal §3` and `Validate a proposal against the standing records §2`, §5 is `BR-20261128-h8h7`, and §2 and §3 wait for `Rename a term` and `Redefine a term` (map Q1, Q7). Live citations to repoint once these features are superseded: `evals/promptfooconfig.yaml` and `evals/checks/stopping.js`, for pbwk §1, §3, §5 and tacr §1, §2, §4, §8.

## Invalidated sentences

Standing records, `docs/vision.org` and `AGENTS.md` only, quoted exactly from the files as they stand, each re-checked against these 28 records on 2026-11-29; superseded records, plans and knowledge-base entries are left as written (`BR-20261128-h8h7`). Each item names the record that invalidates it. None is written before you agree.

Count: 21 items (item 21, below, is new at the step-subject decision; the breakdown that follows is of the other 20). 13 are invalidated by the records of this change: 5 in `AGENTS.md` (items 1-5), 5 under `docs/` (item 6; item 9, four citing sites in three user workflows; item 10, the sentence of one of those sites; item 11, the own agreeing of `Supersede a record` and, now, `Retire a record`; item 20, two minimal guarantees, invalidated by `UL-20261128-s1m6: Record change`) and 3 in `docs/vision.org` (items 7, 8, 12). 3 are invalidated by the accepted `UL-20261128-x9mt: Abandoned` (items 13-15) and 4 by the accepted `UL-20261128-yyb8: Invalidated sentence` (items 16-19), listed here because no other list carries them. Against the last list (17 items): items 10, 11 and 12 are new; old items 10-14 are 13-17; old items 15 and 16 (`AGENTS.md:167` and the skills) are one item, 18; old item 17 is 19; none is dropped. Items 1-9 are re-attributed to the new records where the old ones named `Create a record` or `Agree to a record change`, and item 9's replacement changes. This revision: item 20 is new; item 11 now holds `Retire a record` too; item 12 is also invalidated by `UL-20261128-s1m6`, and its candidate changes; `UL-20261015-4pyj` and `nkb5:11` leave "Checked and still true". The step-subject decision: item 21 is new, `UL-20261015-3h0t: Agent` moved out of "Checked and still true"; 21 items, 14 of them invalidated by the records of this change. The decisions on advice, finding and drafting: item 21 is replaced by `UL-20261128-xstz: Agent`, a record of this change, and moves under "Replaced by this record"; 20 items stand open, and none is added. The agreements of 2026-11-29: re-checked against `docs/vision.org` as it now stands (commit f947a74, which put the sentence on congruent records at lines 5-6 and moved what followed down two lines); items 7, 8 and 12 quote it exactly, now at `:4`, `:8-9` and `:26-27`; none is added.

### Invalidated by the records of this change

Items 1-3 are invalidated by the change as a whole: the seven use cases, the nine business rules and the five UI records are the first records of the use case, business rule and UI categories.

1. `AGENTS.md:19-24`, the list of projections, which has no use case or business rule category:
   ```
   - **Vision** — `docs/vision.org`, a single file: no projection, no identifiers
   - **Ubiquitous language** (UL) — `docs/ubiquitous-language.org`
   - **Architectural decisions** (ADR) — `docs/architectural-decisions.org`
   - **Features** (F) — `docs/features.org`
   - **User workflows** (UW) — `docs/user-workflows.org`
   - **Message catalog** (MSG) — `docs/message-catalog.org`
   ```
   Replacement: add `- **Use cases** (UC) — recs-db projection UC` and `- **Business rules** (BR) — recs-db projection BR`, in change 1's wording. UI records have no projection, so no line is added for them.
2. `AGENTS.md:264-265`:
   ```
   A user workflow record may refer to feature records, message catalog records,
   ubiquitous language records, as well as other user workflow records.
   ```
   Replacement, added beside it (re-checked: `Agree to a proposal §5` cites `ADR-20261128-qd7w`; `Change the standing records` calls two user workflows; two UI records cite a business rule):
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
4. Invalidated by `ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills`, whose Context cites `Create a proposal §2, §4, §5`. `AGENTS.md:270-271`:
   ```
   An architectural decision record may refer to ubiquitous language records and other
   architectural decision records.
   ```
   Replacement: "An architectural decision record may refer to ubiquitous language records, other architectural decision records, and the records its argument rests on."
5. Invalidated by `Create a proposal §6` (the record is proposed, with its successors), `Agree to a proposal §5` (the proposal is accepted whole) and `Change the standing records` (proposing, reviewing and agreeing are goals of their own), resting on `0x9q`, `zvqv` and `qd7w`. `AGENTS.md:165-170`:
   ```
   A new record is written to its file with `:STATUS: Proposed` and its line under
   `* Proposed`, committed alone, and then shown to the record keeper with every
   sentence it falsifies and the wording that replaces each: they agree to a file
   that exists. Nothing stands before they agree. Accepting it, once they have,
   marks it Accepted, moves its line out from under `* Proposed` and writes the
   replacements, in a commit of its own.
   ```
   Replacement (candidate; it now says the proposal is agreed apart from being made), which change 2's list (`zvqv` item 4, `qd7w` item 1) and change 1's item 13 defer to:
   ```
   A new record is proposed to the records database, with a successor for each
   record that holds a sentence it invalidates. The proposal is shown to the
   record keeper with every sentence it invalidates and the wording that replaces
   each, and they agree to records that exist. Nothing stands before they agree.
   Accepting the proposal accepts the record and its successors in one change.
   ```
6. Invalidated by `Create a proposal §2`, which places a record among use case, business rule, UI, style guide, data description, input/output format, ubiquitous language and architectural decision. `docs/ubiquitous-language/ul-20261015-es61-placement-tests.org:5-7` (`UL-20261015-es61: Placement tests`):
   ```
   The two questions that settle a record's category: whether describing it
   names a verb, an argument or a sequence of events, and whether its word
   would survive a change of realization.
   ```
   Replacement: waits on the triage (`rework.org` line 41).
7. Invalidated by `UL-20261128-h0vf: Recs files` and the scope of all seven use cases, which it defines. `docs/vision.org:4`:
   ```
   The Recs Files are a set of skills that instruct an agent to keep the truth
   ```
   Candidate: "The Recs Files are a set of skills, with recs-db and the records service they work through, that instruct an agent to keep the truth". The vision is a single file and changes in place at your direction.
8. Invalidated by `UI-20261128-5qtt`, `UI-20261128-ekje` and `UI-20261128-63jj`, records of a category with no projection. `docs/vision.org:8-9`:
   ```
   belongs to a category, and each category's records are read through a
   projection named after it. A realization may be code, skill text, or other
   ```
   Candidate: "belongs to a category, and the records of most categories are read through a projection named after the category."
9. Invalidated by `Create a proposal`, which supersedes `UW-20261014-8c8f: Create a record`: the standing records that cite the superseded one. Each repoint is a successor of the citing record (`zvqv`). `check citations` in the dry run reports the same four sites.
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
   Now: in each, the replacement swaps the citation of `UW-20261014-8c8f: Create a record` for `UC-20261128-r2ff: Change the standing records`, not for `Create a proposal`: each caller wants the record standing ("settle the change", "once it stands", "each agreed batch"), which `Create a proposal` no longer gives.
10. New. Invalidated by `Change the standing records` (a record is proposed, then agreed to), the sentence of the third site of item 9, `docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org:22`, quoted there: "each agreed batch is created" puts the agreement before the creating. Replacement: "and each batch is proposed and agreed to", citing `UC-20261128-r2ff: Change the standing records`. The step is rewritten when `Start a project's records from its realization` is brought into the new shape.
11. New. Invalidated by `Change the standing records §var 1` (a proposal that supersedes or retires a record is created at step 1 and reviewed and agreed to at step 2), by your decision that agreeing is a user goal of its own (`rework.org` line 54) and by your decision that retiring goes through a proposal (line 55): `UW-20261014-wewg: Supersede a record` and `UW-20261014-zb7e: Retire a record` each agree within themselves. `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org:19-21`: `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org:19-21`:
    ```
    *** 3. Agent shows the record keeper the successor, the old record's new status, and the falsified sentences with their replacements
    *** 4. Record keeper agrees
    *** 5. Agent marks the successor accepted, moves its line out from under the projection's Proposed heading, sets the old record's status, removes the old record's line from the projection, and sweeps the old record's citations
    ```
    `docs/user-workflows/uw-20261014-zb7e-retire-a-record.org:20-22`:
    ```
    *** 3. Agent shows the record keeper the new status with its reason, and the falsified sentences with their replacements
    *** 4. Record keeper agrees
    *** 5. Agent sets the record's status, removes its line from the projection and its citations, and writes the replacements
    ```
    Replacement: held for the successors, `Supersede an accepted record` and `Retire an accepted record`, each of which ends at the proposal.
12. New. Invalidated by `Review a proposal`, `Revise a proposal`, `Agree to a proposal` and `Abandon a proposal`, goals of record management that the bounded context does not name, and by `UL-20261128-s1m6: Record change`, whose list of record changes the parenthesis no longer matches. `docs/vision.org:26-27`:
    ```
    - Record management :: making record changes (creating, superseding,
      retiring a record) and sweeping a word through the project.
    ```
    Candidate: "- Record management :: making record changes (proposing, revising, accepting, abandoning, superseding or retiring a record) and sweeping a word through the project." The parenthesis now carries `s1m6`'s list; reviewing names no record change, since a review leaves no trace.

### Invalidated by the accepted `UL-20261128-x9mt: Abandoned` (replacements held)

13. `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org:37`:
    ```
    **** 3b1. Agent marks the successor rejected and removes its line from the projection; the use case ends
    ```
    Replacement: "rejected" becomes "abandoned" (change 1's list takes "removes its line from the projection").
14. `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:11-12`:
    ```
    No record change stands before the record keeper agrees to it, and nothing
    in the realization rests on a proposed or rejected record.
    ```
    Replacement: "a proposed or abandoned record".
15. `docs/features/f-20261014-cjkm-falsified-sentences-are-found-with-their-replacements.org:13-14`, the feature held back:
    ```
    5. The agent shall treat no sentence in a withdrawn record, a rejected
       record or a plan as falsified.
    ```
    Replacement: "a withdrawn record, an abandoned record or a plan", carried by `BR-20261128-h8h7` once `cjkm` dissolves.

### Invalidated by the accepted `UL-20261128-yyb8: Invalidated sentence` (replacements held)

Every sentence that uses the old word "falsify" is untrue of the ubiquitous language. Each replacement changes the word and nothing else: "falsify" becomes "invalidate" ("falsifies", "falsified" and "falsifying" likewise), with "a" before it becoming "an". Re-counted 2026-11-28; unchanged.

16. Accepted records under `docs/`, 9 records, 22 lines (each path is `docs/` plus the directory named):
    - `features/f-20261014-cjkm-falsified-sentences-are-found-with-their-replacements.org:1, 6, 11, 14` (held back);
    - `features/f-20261014-pbwk-a-record-change-is-agreed-before-it-stands.org:9, 14`;
    - `features/f-20261026-tacr-a-record-is-written-with-its-identifier-and-its-line-in-its-projection.org:26`;
    - `features/f-20261027-jtb9-a-superseded-record-refers-to-its-successor.org:12`;
    - `architectural-decisions/adr-20261015-70tz-a-record-change-is-one-commit-of-its-own.org:7, 13` (in the records database it is superseded by `qd7w`);
    - `user-workflows/uw-20261014-8c8f-create-a-record.org:15, 19, 20, 35`;
    - `user-workflows/uw-20261014-wewg-supersede-a-record.org:18, 19, 27, 38`;
    - `user-workflows/uw-20261014-zb7e-retire-a-record.org:19, 20, 30`;
    - `user-workflows/uw-20261014-c2yr-redefine-a-term.org:14`.
    `8c8f`, `pbwk` and `tacr` are superseded by this change, so their seven lines go with them once it is accepted. Not counted: `bhn8` and `d03n`, superseded, left as written.
17. The two projection lines that carry an old title: `docs/features.org:4` (`cjkm`'s title) and `docs/ubiquitous-language.org:21` (`UL-20261015-wsw6: Falsified sentence`).
18. `AGENTS.md:167`, inside the block quoted in item 5; item 5's replacement already uses "invalidates". The skills hold the word in 8 lines (`skills/recs-writing-records/SKILL.md:49, 59, 60, 61, 83, 160`; `skills/recs-brainstorming/SKILL.md:96`; `skills/recs-kickstart/agents-seed.md:156`), and the evals too; they move with the skills.
19. Records in the records database whose text uses the old word "falsified", accepted in change 2. Their USES edges to `wsw6` are not stale: `check citations` follows a term's lineage to `UL-20261128-yyb8` (commit b4211e6). Each is replaced by a successor of its own, in the todo item that supersedes changes 1 and 2 (`rework-material/todo.md`). `ADR-20261128-zvqv: Every change to an accepted record supersedes it`, Consequences:
    ```
    typo included, takes a new identifier, a cost we accept. A falsified sentence
    ```
    `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`, Context:
    ```
    successors to the records that hold the sentences it falsifies. Each record
    ```
    Replacement: "falsified" becomes "invalidated" and "falsifies" "invalidates".

### Invalidated by `UL-20261128-s1m6: Record change` (new in this revision)

The successor of `UL-20261015-4pyj: Record change` makes a record change an act written under one stamp (proposing, revising, accepting, abandoning, superseding or retiring), where `4pyj` listed creating, superseding, retiring and clarifying. Sentences that use "record change" for an act still read true (`ADR-20261128-dpfk`, `dwfj`, `qd7w` and the rest of changes 1 and 2; `UL-20261015-5dhq: Record keeper`; `UL-20261015-kw4q: Record management`; `UL-20261128-yyb8: Invalidated sentence`; `ADR-20261019-m123`'s "raised as a record change"), and are not listed. Item 12 above is invalidated by it as well.

20. Two minimal guarantees that have a record change stand, where under the new definition what stands is a proposal, made of record changes. `docs/user-workflows/uw-20261015-nkb5-realize-a-change-to-the-system.org:11`:
    ```
    No record change stands before the record keeper agrees to it, and nothing
    ```
    `docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org:11`:
    ```
    No record change stands before the record keeper agrees to it, and the
    ```
    Replacement: "No proposal stands before the record keeper agrees to it, and", the rest of each sentence as it is (item 14 holds `nkb5`'s "rejected"). Each is rewritten when its use case is brought into the new shape.

### Replaced by this record

21. Replaced by `UL-20261128-xstz: Agent`, its successor in this change, at the record keeper's agreement of 2026-11-29 (was "Invalidated by the step subjects"). Invalidated by `Agree to a proposal §5` and `Abandon a proposal §2`, which name the recs files as what accepts a proposal and marks its records Abandoned, while the agent drafts, proposes and revises (`Create a proposal §4, §6`, `Revise a proposal §4`); and by `ADR-20261128-6w7y §Context`, where the agent runs "in the harness and on the model they run it with". `docs/ubiquitous-language/ul-20261015-3h0t-agent.org:5-6` (`UL-20261015-3h0t: Agent`):
    ```
    The model that the recs files instruct, which drafts and writes record
    changes at the record keeper's direction.
    ```
    "that the recs files instruct" still holds: the skills, part of the recs files, instruct it. "The model" and "writes record changes" do not: the agent runs on a model, and the recs files write each record change under one stamp (`ADR-20261128-qd7w`), the agent sending it. "The model" was already untrue of the restated `6w7y`, and the last check missed it. Replacement (agreed, 2026-11-29), the whole text of `UL-20261128-xstz: Agent`:
    ```
    The LLM agent that the record keeper runs and the recs files instruct, which drafts record changes and sends them at the record keeper's direction.
    ```
    `3h0t` is superseded once this change is accepted; its file under `docs/` stays as written until the records leave the org files (change 1).

### Checked and still true

- `docs/vision.org:4-7`, against the 28 records (2026-11-29):
  ```
  The Recs Files are a set of skills that instruct an agent to keep the truth
  of a system in records that stay congruent: no standing record contradicts
  another, and every record change replaces each sentence it makes untrue. The
  recs files realize the system from those records. Each record
  ```
  `Find the sentences a proposal invalidates` and `Validate a proposal against the standing records §2` are how the skills instruct the agent to it. `Agree to a proposal §4a2` lets the record keeper accept a proposal that does not hold; the sentence says what the skills instruct the agent to, and a record change the agent sends at the record keeper's direction is theirs (`ADR-20261128-6w7y §Consequences`), so it still reads true. "The recs files realize the system" fits `UL-20261128-h0vf: Recs files`.
- `UL-20261015-qzvs: Proposed` ("written for the record keeper's agreement, before they have given it") fits a record that is part of a proposal, revised or not.
- `UL-20261015-5dhq: Record keeper` ("The person or team who directs a project's record changes") and `docs/vision.org:16` ("the person or team"), against "no use case says who of a team agrees".
- `UL-20261015-5dhq: Record keeper` ("directs a project's record changes") and `UL-20261015-kw4q: Record management` ("The bounded context of record changes"), against `UL-20261128-s1m6: Record change`.
- `docs/vision.org:4` and `:16-18` and `ADR-20261015-q54w`'s Context ("The record keeper and the system meet through the agent."), against the restated `6w7y` and `Recs files` (re-checked 2026-11-29): the skills, part of the recs files, instruct the agent, and nothing in them puts the agent inside the recs files. `Recs files` ("The set of the skills, recs-db and the records service…") names no agent. `UL-20261015-3h0t: Agent` was listed here too; it is now item 21.
- `AGENTS.md` and the standing records, against the step-subject decision: no line says that use case steps never name the agent. The rule was in `rework.org` alone, which its own sub-line narrows. The knowledge base's "The recs files: the skills, recs-db and the service (black-box)" (`published-use-cases-name-the-scope-in-a-word-write-a-step-as-one-clause-and-keep-rules-out-of-the-steps.org:997`) reports an older draft and is left as written.
- `AGENTS.md:488-491`, against `BR-20261128-a7j8`.
- "Agent redrafts" in six other user workflows: redrafting a proposed record is revising it; each is rewritten when its use case is brought into the new shape.

### Skills (left behind, as the reification is; listed apart)

- `skills/recs-writing-records/SKILL.md:20-27`: the categories table has no use case, business rule or UI.
- `:54-61`: one flow from drafting to accepting ("Draft it, write it to disk as Proposed, and commit it alone", "If the record keeper declines, mark the record Rejected…", "Mark the record Accepted…"), where creating, agreeing to and abandoning a proposal are now goals of their own; `recs-db` has no `sync` or `stale-citations` now.
- `:72`, `:112-113`: the projection's Proposed heading; one commit.
- "user workflow" in seven skills, for the UW→UC sweep.

## Dry run

Re-run 2026-11-29 after the agreements of that day (28 records), on a fresh throwaway store in the session's scratchpad, with the same steps, order and commands as below; every step exit 0, `check form` "The change would be applied; nothing was written.", the propose and the accept of the 28 records applied, and `check citations` the same two lines before and six after as below. What changed with the agreements: `cited-by BR-20261128-h8h7` is now `Find the sentences a proposal invalidates, at 4` alone; `cited-by UC-20261128-6gta` adds `Validate a proposal against the standing records, at 2`; `cited-by UC-20261128-e9d1` adds `Find the sentences a proposal invalidates, cites §2`; `uses UL-20261128-h0vf` gives `ADR-20261128-6w7y` at Consequences and Decision, no longer at Context; `show UC-20261128-ezb8` has `var 2`, `var 2'` and `var 2b`. `uses UL-20261128-xstz` gives 49 lines, as the JSON has 49 such edges before and after the agreements (the 48 below was miscounted). The service was stopped by its pid; no `relate serve` or `mix run` was left.

Earlier: re-run 2026-11-29 after the decisions on searching and on template and examples (28 records), on a fresh throwaway store in the session's scratchpad; the standing store (`~/.local/share/recs/store`) was not used. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). The service ran against it with `RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`, and each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`. Re-run again 2026-11-29 after the record keeper's wording on `Review a proposal §2a`, `Agree to a proposal §4a2` and `Find the sentences a proposal invalidates §2`: the same steps and results, except that `Find the sentences a proposal invalidates §2` no longer uses `UL-20261015-jvrn: Term` (the `uses UL-20261015-jvrn` block below no longer lists it) and now uses `UL-20261015-b7wy: Standing record`. Into the throwaway store, in order, each exit 0: `ul-abandoned.json` proposed and `UL-20261128-x9mt` accepted; `change-1-records-in-relate.json` proposed and its seven records accepted; `change-2-history-in-the-graph.json` proposed and its five records accepted; `ADR-20261015-p3cx` retired with the reason in `change-3-retire-ears.json`; `ul-invalidated-sentence.json` proposed and `UL-20261128-yyb8` accepted.

```
== check form change-the-standing-records.json
The change would be applied; nothing was written.
exit 0
== check citations, before this change
ADR-20261015-dytn: Each term is a record of its own, at Context, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
exit 1
== propose change-the-standing-records.json, then accept its 28 records (throwaway store only)
Applied at 2026-11-29T15:18:04.592984655Z
exit 0
Applied at 2026-11-29T15:18:12.334604614Z
exit 0
== check citations, after this change
(the two lines above, and:)
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nkb5: Realize a change to the system, at 5b, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nqdn: Start a project's records from its realization, at 5, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
exit 1
== lineage UL-20261015-3h0t
Superseded by:
  UL-20261128-xstz: Agent (Accepted)
== uses UL-20261128-xstz
48 lines: the 46 USES edges of item 11 of "What the decisions on advice, finding and drafting changed", and the two from `Find the sentences a proposal invalidates §2, §3`
== uses UL-20261015-3h0t
ADR-20261128-bt47: Run relate serve as the one writer of the records database, at Context
ADR-20261128-dpfk: Manage concurrent access to the records through a service we ship, at Context
ADR-20261128-jkhk: Serve the records service over HTTP, at Consequences
ADR-20261128-jkhk: Serve the records service over HTTP, at Context
== cited-by UC-20261128-6gta
UC-20261128-gbqx: Create a proposal, at 5
UC-20261128-pswg: Revise a proposal, at 3
== cited-by UC-20261128-e9d1
UC-20261128-4wsa: Agree to a proposal, at 4
UC-20261128-d79g: Review a proposal, at 2
UC-20261128-pswg: Revise a proposal, at 4a2
UI-20261128-63jj: The reply that tells the record keeper a record no longer stands, cites §1a1
UI-20261128-6q7r: The reply that tells the record keeper an invalidated sentence has no successor, cites §2a1
== cited-by UC-20261128-ezb8
UC-20261128-gbqx: Create a proposal, at 4
UC-20261128-pswg: Revise a proposal, at 2
== cited-by BR-20261128-h8h7 (before the agreements of 2026-11-29; now the first line alone)
UC-20261128-6gta: Find the sentences a proposal invalidates, at 4
UC-20261128-e9d1: Validate a proposal against the standing records, at 2
== cited-by BR-20261128-bz1d
UC-20261128-4wsa: Agree to a proposal, at 5a1
UC-20261128-e9d1: Validate a proposal against the standing records, at 1a1
UC-20261128-gbqx: Create a proposal, at 6a1
UC-20261128-pswg: Revise a proposal, at 4a1
UI-20261128-63jj: The reply that tells the record keeper a record no longer stands
== uses UL-20261015-jvrn
BR-20261128-45v1: Defined words are not offered as candidates
BR-20261128-a7j8: New terms wait for the record keeper's agreement
BR-20261128-qmrt: A concept goes by one term
UC-20261128-ezb8: Draft a record in its category's form, at 2a
== uses UL-20261015-3avc
ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills, at Consequences
ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills, at Context
ADR-20261128-dwfj: Hold the write rules in the records service, at Context
UC-20261128-ezb8: Draft a record in its category's form, at 1
UC-20261128-ezb8: Draft a record in its category's form, at 2
UC-20261128-gbqx: Create a proposal, at 2
UC-20261128-gbqx: Create a proposal, at 2a2
UC-20261128-gbqx: Create a proposal, at 4
UC-20261128-pswg: Revise a proposal, at 2
```

The stamps are the throwaway store's. What it shows:
- `check citations` reports what it reported before: the two `nz3v` lines, and the four citations of `UW-20261014-8c8f` (invalidated sentence 9). No record of this change cites a record that no longer stands, and no USES edge on `3h0t` is reported: the four left on it, from changes 1 and 2, follow its lineage to `xstz`.
- The new keys (`Review a proposal §3a1, §3a2, §4d`, `Revise a proposal §4a1, §4a2`, `Agree to a proposal §4a1, §4a2, §5a1`, the subfunctions' new steps and variations) are parts the service accepts an edge from (`citing_part_exists`), and `Revise a proposal §4a2` one it accepts an edge to (`cited_section_exists`).
- `Find the sentences a proposal invalidates §2, §3, §4, §4a` are parts the service accepts edges from; `BR-20261128-h8h7` is cited from its §4 only (it was also cited from `Validate a proposal against the standing records §2`, which now calls the subfunction); the new USES edges to `Term` and `Category` are in place; `BR-20261128-bz1d` from the three refusals and from the validation.
- `check citations` reads only the records; the evals' citations of `pbwk` and `tacr` are not checked by it.

The service was stopped by its pid, and `relate serve` exited with it; no `relate serve` or `mix run` was left.

What the write rules let through or can't check, as before: a successor of a different kind is not refused; an acceptance whose predecessor someone else superseded meanwhile is refused (`BR-20261128-bz1d` example 3, now `Agree to a proposal §5a1`); revising a record that is not Proposed is refused (`revise_only_proposed`) with no business rule stating it; no write rule yet realizes the Lean compile, which `rework.org` makes a write rule of the service (it would refuse at `Create a proposal §6b` and `Revise a proposal §4b`); no write rule checks that a record's text and its edges agree (the Business rules field, the Used by line); `check form` can't dry-run accept, abandon or retire. No step of any use case was dry-run: only the records were written.

## Settled since the first draft

- **`Find the sentences a proposal invalidates` is kept as drafted, and `Validate a proposal against the standing records §2` names it** (record keeper, 2026-11-29): its title, its callers' phrases and its steps 2 to 4 are agreed; `BR-20261128-h8h7` has one home, its §4. Settles the Open items on its title and phrases, on the wordings of its steps, and on whether Validate §2 names it.
- **`Validate a proposal against the standing records` does not run at the end of `Create a proposal`** (record keeper, 2026-11-29). Settles that Open item, and finding 1's second option.
- **`Review a proposal §3a` keeps its second-order read** (record keeper, 2026-11-29). Settles the two Open items on it, and finding 15.
- **`Create a proposal §var 4` is `Draft a record in its category's form §var 2'`** (record keeper, 2026-11-29). Settles that Open item.
- **`ADR-20261128-6w7y`'s sentence on what the use cases name is in its Consequences, and agreed** (record keeper, 2026-11-29). Settles judgement call 6 of "What the step-subject decision changed".
- **`Draft a record in its category's form §var 2b` is agreed as it reads** (record keeper, 2026-11-29).
- **`UI-20261128-63jj`'s "Back to [citation of the step]" line stays, a recommendation**, since the agent's advice does not bind (record keeper, 2026-11-29). Settles that Open item.
- **The vision says the records stay congruent** (`docs/vision.org:4-6`, commit f947a74), and the vision reach of `Find the sentences a proposal invalidates` rests on it. Settles the Open item that the vision had no such sentence.
- **Finding what a proposal invalidates always includes a recall-first search the agent vets, for every proposal** (record keeper, 2026-11-29; `rework.org` "Actors": "that is the point of this project, managing a system to keep it congruent"). `Find the sentences a proposal invalidates §2, §3`, beside the citations and second-order effects of §1. Settles finding 16 and the Open item on a proposal that only adds a record.
- **The use cases say "template and examples"; the skill format's `assets/` and `references/` are named only in the architectural decision** (record keeper, 2026-11-29; `rework.org` "Actors"). `Draft a record in its category's form §1` and `§var 2`; `ADR-20261128-6w7y §Consequences`. Settles finding 17 and the Open item on "references" against `UL-20261028-tk52: Reference`.
- **Validating a proposal against the standing records is the agent's judgement throughout, and advice; only the acceptance binds** (record keeper, 2026-11-29; `rework.org` "Actors", the newest sub-line). `Validate a proposal against the standing records §1` names the agent; its callers read "The agent _validates the proposal against the standing records_." (`Review a proposal §2`, `Revise a proposal §4a2`, `Agree to a proposal §4`); the record keeper decides at `Review a proposal §4` and `Agree to a proposal §4a`, and may agree to accept a proposal that does not hold (`Agree to a proposal §4a2`); the recs files refuse at `Agree to a proposal §5a1` (`BR-20261128-bz1d`) and 5b. Settles the Open item on the mixed subfunction and its callers' subject.
- **A shared subfunction finds the sentences a proposal invalidates** (record keeper, 2026-11-29): `UC-20261128-6gta: Find the sentences a proposal invalidates` (title a candidate), named at `Create a proposal §5` and `Revise a proposal §3`; the recs files give the records that cite or use what the proposal supersedes or retires, and those that cite or use them; the agent finds the sentences and drafts each replacement; `BR-20261128-h8h7` moves to it. Settles the Open item on finding what a proposal invalidates. `Review a proposal §3a` uses the same read and does not name it (finding 15).
- **The recs files give the agent each category's template and examples, and the record keeper may draft by hand** (record keeper, 2026-11-29): `Draft a record in its category's form §1, §2` and `§var 2`. With two steps, the Open item on its single step falls.
- **The Lean compile is a write rule of the service; the record keeper may also compile on their side while drafting, the agent helping** (record keeper, 2026-11-29; `rework.org` "Data descriptions"). `Draft a record in its category's form §2b, §2b1` and `§var 2b`; the binding refusal is a write rule's, at `Create a proposal §6b` and `Revise a proposal §4b`. Settles the Open item on 1b1 and the conflict between the two "Data descriptions" lines.
- **`Review a proposal §4d`**: "The proposal does not stand: the use case succeeds." rolls up the agreement's exits that leave the proposal not standing (brief of 2026-11-29; the verdict chosen by Review's goal, for you to check). Settles the Open item on an extension at `Review a proposal §4`.
- **`UL-20261128-xstz: Agent`** (record keeper, 2026-11-29, agreed wording) supersedes `UL-20261015-3h0t: Agent`, and the change's USES edges to the agent go to it. Settles invalidated sentence 21.
- **The steps name the agent for what the skills instruct, and the recs files for what the write rules and the service enforce** (record keeper, 2026-11-29; `rework.org` "Actors", the sub-line on what the steps name): never a skill, never the service by name. Applied to all eight use cases; settles the Open item on whether the steps keep "the recs files" as their subject, and choice of form 6. See "What the step-subject decision changed".
- **A shared subfunction holds the drafting** (record keeper, 2026-11-29): `UC-20261128-ezb8: Draft a record in its category's form` (title a candidate), named at `Create a proposal §4` and `Revise a proposal §2`, with the new-term and Lean extensions that were `Create a proposal §4a, §4b` and the three business rules they cited. Settles the Open items on a revision that needs a new term or whose Lean does not compile, and on pulling choosing a word, and drafting, out as shared subfunctions (finding what a proposal invalidates stays Open).
- **An extension that ends its use case says "the use case succeeds" or "the use case fails"** (record keeper, 2026-11-29; `rework.org` "Actors"): succeeds where the primary actor's goal is delivered, fails where it is not. `Review a proposal §4b` (abandon) and §4c (defer) succeed; `Agree to a proposal §3c` (defer) fails. Settles the Open item on whether a review that abandons ends or fails, and choice of form 7's endings. The agreed deferral at `Review a proposal §4c` now reads "The record keeper defers: the use case succeeds; the proposal stays proposed."
- **The agent is not part of the recs files** (record keeper, 2026-11-29; `rework.org` line 51): the record keeper operates and configures it, the skills instruct it, and what it does, the record keeper does; the recs files recommend against a record change unbidden but cannot prevent one. `ADR-20261128-6w7y` is restated as `Instruct the record keeper's LLM agent through skills`, option (a).
- **`BR-20261128-4gs6: The record keeper's agreement makes a proposal stand` is dropped** (record keeper, 2026-11-29): the definitions of `UL-20261015-qzvs: Proposed`, `UL-20261015-x3nr: Accepted` and `UL-20261015-b7wy: Standing record` already say it, and no record can say who may accept, since the agent is the record keeper's. `pbwk §1` is now carried by `Agree to a proposal §3, §5` and those definitions. Settles the old Open item that `4gs6` may restate `Proposed`, and the one on its example 2.
- **Agreeing to and reviewing a proposal are user goals of their own**, and what only serves a record change is a subfunction (record keeper, 2026-11-28; `rework.org` line 54). So `Create a proposal` ends at the proposal and calls no agreement, and `Agree to a proposal` is a user goal (it was a subfunction; old Open, its level).
- **The user goals and the summary** (record keeper, 2026-11-28; `rework.org` line 55): Create a proposal, Review a proposal, Revise a proposal, Agree to a proposal, Abandon a proposal, Supersede an accepted record and Retire an accepted record, under the summary, now `Change the standing records`. No use case says who of a team agrees.
- **`Proposal`** (record keeper, 2026-11-28, revised): "One or more record changes submitted together for the record keeper's agreement.", drafted as `UL-20261128-2rd1` (see "`Proposal` and `Record change`, against the glossary entry").
- **Two behaviours, two extensions** (record keeper, 2026-11-28): a record the proposal supersedes that no longer stands sends the work back to the check that no standing record already decides it (`Create a proposal §6a`, back to 3; `Agree to a proposal §5a` and `Revise a proposal §4a`, through `Validate a proposal against the standing records §1a`); a write rule's refusal sends it back to redrafting (`Create a proposal §6b`, back to 4; `Revise a proposal §4b`, back to 2) or to `Revise a proposal` (`Agree to a proposal §5b`). This settles the old Open item on `Create a record §7b`.
- **"Falsified sentence" is renamed `Invalidated sentence`; the verb is "invalidate"**, accepted as `UL-20261128-yyb8`.
- **The wording of the three UI records and the minimal guarantee are agreed** (record keeper, 2026-11-28), and kept: the minimal guarantee is now on `Change the standing records`, `Review a proposal` and `Agree to a proposal`.
- **A use case's scope line reads `The recs files`**, defined by `UL-20261128-h0vf: Recs files`.
- **A reworded proposal is revised; a proposal not accepted is Abandoned; the command is `abandon`; a change is named by its stamp**, as before.
- **Validating a proposal only reports; every change to a proposal goes through `Revise a proposal`** (record keeper, 2026-11-28). `Validate a proposal against the standing records §2a1` names the sentence and fails; `Review a proposal §2a`, `Agree to a proposal §4a` and `Revise a proposal §4a` send the record keeper to `Revise a proposal`. This settles old finding 7.
- **`Review a proposal` can end by calling `Agree to a proposal`, which stays a user goal; a review can end deferred, the proposal staying proposed; a review leaves no trace** (record keeper, 2026-11-28). `Review a proposal §4`, §4a-§4c; `Agree to a proposal §1a`. Settles the old Open item on whether reviewing leaves a trace.
- **`UI-20261128-5qtt` ends "Agree, revise, defer or abandon?"** at both `Review a proposal §3` and `Agree to a proposal §2` (record keeper, 2026-11-28). Settles the old Open item on where "Agree, reword or decline?" is asked.
- **Retiring goes through a proposal, reviewed and agreed like any other** (record keeper, 2026-11-28). `Change the standing records §var 1`: a retirement is a proposal created at step 1 and reviewed at step 2. Settles the old Open item on whether a retirement is proposed apart.
- **`Record change`** (record keeper, 2026-11-28): "Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one stamp.", drafted as `UL-20261128-s1m6`, a successor of `UL-20261015-4pyj`. Settles the old Open item on whether abandoning and revising are record changes.
- **The summary is `Change the standing records`** (record keeper, 2026-11-28, over "Add a standing record"; `rework.org` line 56), covering adding, superseding and retiring a record. It keeps a scenario with an order, creating a proposal then reviewing it, which ends by agreeing; the kind of change is a variation of its first step; its success guarantee is "The standing records hold what the record keepers agreed to.". Settles findings 12 and 13.
- **`Change the standing records §var 1` is agreed** (record keeper, 2026-11-28): "The proposal adds a record, _supersedes an accepted record_ or _retires an accepted record_.".
- **`UI-20261128-6q7r`** (invalidated sentence with no successor, at `Validate a proposal against the standing records §2a1`) and **`UI-20261128-7qsn`** (a record already accepted or abandoned, at `Abandon a proposal §2a`): the wordings are agreed (record keeper, 2026-11-28).
- **"The record keeper _revises the proposal_; back to N." and "The record keeper _abandons the proposal_; …"** are the extensions at `Review a proposal §4a, §4b` and `Agree to a proposal §3a, §3b` (record keeper, 2026-11-28). Settles the old Open item on "chooses to revise" and "chooses to abandon".
- **The title `Validate a proposal against the standing records` is agreed** (record keeper, 2026-11-28).
- **`check citations` follows a term's lineage** (`rework.org`, "A use of a term follows the term's lineage"; commit b4211e6), so the sixteen USES edges on `UL-20261015-4pyj` need no successor to stay unstale (record keeper, 2026-11-28). Their text, where it uses an old word, is the todo item that supersedes changes 1 and 2 (invalidated sentence 19).
- **The record keeper decides only at the agreement; the finding's step 2 is agreed** (record keeper, 2026-11-29). `Review a proposal §2a` is "The proposal does not hold against the standing records: the agent shows the record keeper what it found; continue at 3.", with no handling (the 2a1 revise and 2a1a keep-as-is, and the CALLS edge 2a1 carried to `Revise a proposal`, are gone); `Agree to a proposal §4a` has 4a1 "The record keeper _revises the proposal_; back to 2." (CALLS edge kept) and 4a2 "The record keeper agrees to accept the proposal; continue at 5." (it replaces 4a1a, "keeps the proposal as it is"); `Find the sentences a proposal invalidates §2` is "The recs files give the agent a list of standing records found to be related to the proposal.", using `Standing record`, `Proposal` and `Agent`, no longer `Record` or `Term`. These settle the wording Open items on "keeps the proposal as it is" and on §2 ("terms and text"). "Stands" (`UL-20261015-x3nr: Accepted`, an accepted record) is kept out of these extensions: 4a2 says "agrees to accept", the record keeper's catch.

## Open

The Open list is in the reading guide at the top of this file: held items, and what to confirm at the reading. The items it settled on 2026-11-29 are in "What the agreements of 2026-11-29 changed" and "Settled since the first draft".
