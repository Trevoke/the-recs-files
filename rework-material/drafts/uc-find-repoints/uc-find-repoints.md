# Proposal: `Find what a proposal changes` and a business rule supersede the sweep feature (accepted)

Accepted (record keeper, 2026-12-04) into the records database: proposed at version 2026-12-04T23:05:34.012625321Z, accepted at version 2026-12-04T23:05:34.283782757Z, the 10 records of `uc-find-repoints.json`. `check citations` stayed at 8 lines. What follows is the draft as it was agreed.

Draft, 2026-12-04, of the second half of one decision (record keeper, 2026-12-04, `rework.org` line 60, commits 959ed3d and 8c531a4): "the user goals `Supersede an accepted record` and `Retire an accepted record` supersede the two user workflows, and `Find what a proposal changes` with whatever carries section repointing and code citations supersedes the sweep feature", narrowed by 8c531a4: "A proposal neither finds nor changes the realization ... So the sweep feature's citations outside the records (`F-20261027-v2mt §1, §3, §5, §6`) are not carried by `Find what a proposal changes`". The first half is `uc-supersede-retire/`, accepted.

Nothing here stands: the records are in `uc-find-repoints.json`, proposed and accepted only on a throwaway store. `uc-find-repoints-generator.py` wrote them from the standing store of 2026-12-04 (`recs-db --json show` of each record it supersedes), with the form reader `parts.py` from `../ul-four-terms/`. `recs-db check form` of the JSON against the standing store (port 4790) passes: "The change would be applied; nothing was written."

## Reading guide

- `uc-find-repoints.json`: 10 records. A new business rule; `Find what a proposal changes`, with one extension and one business rule line added; eight use cases whose only change is their edges.
- This file: what is open, the successors and why, how each requirement of the sweep feature is carried, dropped or moot, the invalidated sentences, the candidate words, the effect-graph walk, the dry run.

## Open

No question blocks agreement: the decision settles what is carried and where, and the draft needed no choice no record settles. Also open (one line each; not framed):

- No reply record says how the agent shows the record keeper a citation it cannot repoint (`Find what a proposal changes §7a1`, new); the step cites none, as `Supersede an accepted record §3a1` cites none for its split.
- `UL-20261015-hw61: Sweep` ("One pass through a project that carries an agreed change to a term, or to a record's citations, into every sentence it reaches") and `ADR-20261015-engp: A plan keeps the citations it was written with` §Context, §Consequences still speak of a sweep through the project; after 8c531a4, what reaches the realization is the Record realization use case still to be drafted, and whether "sweep" stays its word is for that draft.
- `F-20261028-1mkt: The agent cites a record` uses the sweep feature as the record in its examples, by text and with no edge (`cited-by F-20261027-v2mt --all` finds no record); its sentences say what the sweep feature says, which stays true of a superseded record, and a feature cannot take a successor.

## The successors

| Superseded | Successor | Why |
|---|---|---|
| F-20261027-v2mt A sweep repoints or removes citations, and leaves plans as written | BR-20261204-8qcq An updated edge goes to the successor and sections that carry what its record rests on | The decision: "whatever carries section repointing". A new business rule: a successor drafted for a record with an edge to a record the proposal supersedes or retires has that edge instead to each successor that carries what the record rests on, read against that successor, naming the successor's sections that carry it; where none carries it, no such edge. Four examples: a cited step moves (v2mt §2); a cited record is split in two (wewg §2a1, citation half); a used term is superseded (every edge but supersede); a cited record is retired (v2mt §3, in-records half). |
| UC-20261204-bmvj Find what a proposal changes, and F-20261027-v2mt | UC-20261204-zh3z Find what a proposal changes | The decision. §7 cites the new rule (the Business rules line `- 7:`). New 7a: the agent cannot tell which successor, or which of its sections, carries what a record rests on; 7a1 the agent shows the record keeper the record's citation, with each successor; 7a2 the record keeper says which, or that none does; back to 7 (v2mt §7). Every other line is the old text exactly; the generator asserts that every old part is kept and only 7a, 7a1, 7a2 are new. Title kept: drafting each successor is already §7 of it. |
| UC-20261204-w6ms Create a proposal | UC-20261204-y8p5 | Edge only: 5 calls Find's successor; 3a2 calls Supersede's. |
| UC-20261204-xg7w Revise a proposal | UC-20261204-ky5x | Edge only: 3 calls Find's successor; 4a2 calls Validate's. |
| UC-20261204-hwtm Validate a proposal against the standing records | UC-20261204-14yg | Edge only: 2 calls Find's successor. |
| UC-20261204-9c74 Review a proposal | UC-20261204-j6j5 | Edge only: 3a1 calls Find's successor; 2, 4, 4a call Validate's, Agree's and Revise's. |
| UC-20261204-az8b Supersede an accepted record | UC-20261204-zs2h | Edge only: 4 calls Find's successor. |
| UC-20261204-q7kk Retire an accepted record | UC-20261204-p009 | Edge only: 4 calls Find's successor; 3a2 calls Supersede's. |
| UC-20261204-rhyh Agree to a proposal | UC-20261204-jz3w | Edge only: 4 calls Validate's successor; 3a, 4a1, 5b2, 5c3 call Revise's. |
| UC-20261204-grnt Change the standing records | UC-20261204-j8yx | Edge only: 1, 2, 2b1, var 1 call the successors of Create, Review, Agree, Supersede and Retire. |

Each edge-only successor keeps the title, fields, parts and every other edge of the record it supersedes; the generator asserts its text is the old text exactly, that some edge of it changed, and that no record of the proposal has an edge to a record the proposal supersedes.

### Why it is shaped this way

- **In the subfunction, never in its callers.** Repointing is how §7 of `Find what a proposal changes` updates an edge, and all six callers reach §7 through their call; none of them gains a clause.
- **A business rule, cited at §7.** A use case step says what an actor does; which successor and which sections an updated edge goes to is a rule the step follows, with examples, so it is a business rule, as `BR-20261202-zjpd` is for §5. §7's own sentence ("updating that edge at the least") stays as it is.
- **One rule.** Section repointing, the split, a used term and a retirement are four cases of one rule (the edge goes to what carries what the record rests on), so one record with four examples, not four rules.
- **The unclear case is an extension of §7.** It comes up while drafting a successor and is settled before that successor is drafted (v2mt §7: "before repointing it").
- **Both supersede the sweep feature.** The decision names "`Find what a proposal changes` with whatever carries section repointing"; the sweep feature then has two successors, as `lineage F-20261027-v2mt` shows on the throwaway store.

## How each requirement of the sweep feature is carried

`F-20261027-v2mt: A sweep repoints or removes citations, and leaves plans as written`, as the standing store holds it.

| § | Says | In the records | Outside the records |
|---|---|---|---|
| §1 | a supersede repoints every citation outside a plan to the successor that carries what it meant | **Carried**: `Find what a proposal changes §7`, with the new rule (examples 1, 2, 3) | **Dropped by decision** (8c531a4) |
| §2 | a citation of a section goes to the successor's sections that carry what the citing site rests on, read against the successor | **Carried**: the new rule ("naming the successor's sections that carry it", "read against that successor"), example 1 | **Dropped by decision** |
| §3 | a retirement removes every citation of the record, and the sentence is reworded so it still reads true | **Already carried** by the standing Find: a sentence that cites a retired record as holding is made untrue by the retirement, so it is an invalidated sentence (`UL-20261128-yyb8`: "A sentence that a record change makes untrue"), found at §5 and given its replacement at §6; §7 drafts the successor "updating that edge". The new rule's example 4 makes the edge's end explicit: no edge to it | **Dropped by decision** |
| §4 | a clarification's new title is carried into every citation | **Moot**: `ADR-20261203-m6dh: Every change to an accepted record supersedes it` §Decision, §Consequences: "There is no clarification"; a new title is a successor, whose citers come under §7 and the new rule | **Dropped by decision** |
| §5 | no word and no citation in a plan changes | Nothing to carry: a plan is outside the records; `BR-20261202-zjpd` already holds that a plan holds no invalidated sentence | **Dropped by decision** |
| §6 | after a sweep, search again for the identifier and show what remains outside a plan | **Already carried**: `Validate a proposal against the standing records §2, §2a` (each successor drafted is in the proposal), `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another` and `Agree to a proposal §5c` (an edge to a record no longer standing refuses the proposal) | **Dropped by decision** |
| §7 | where the agent cannot tell which sections carry what a citation rests on, it shows the record keeper the citation before repointing | **Carried**: `Find what a proposal changes §7a, §7a1, §7a2` (new), widened to which successor as well as which sections | **Dropped by decision** |

And the citation half of the split: `UW-20261014-wewg §2a1` ("assigns each citation to the successor whose half it meant"), whose drafting half `Supersede an accepted record §3a` carries: **carried** by the new rule, example 2.

Outside the records, `grep` for `v2mt` and `bmvj` in `skills/`, `evals/`, `service/`, `recs_db/`, `bin/`, `AGENTS.md` and `CONTRIBUTING.md` finds nothing, so nothing outside the records is left citing either.

## Invalidated sentences

None. The change adds a rule, an extension and a business rule line; it takes nothing away from a word a standing record uses. Searched over the 134 standing records (`--json show` of every projection on 4790) for "repoint", "sweep", "section", "split", "rests on", "carries", "read against", "cannot tell" and "updating that edge":

- `F-20261027-v2mt` (superseded here) and `F-20261028-1mkt` (Also open) hold the "repoint" and "v2mt" hits.
- `ADR-20261015-engp` §Context ("A sweep repoints the citations of a superseded record, removes those of a retired one"): stands; the rule repoints the records' citations, and plans stay as written.
- `ADR-20261203-m6dh` §Consequences ("a citation the sweep repoints, held in an accepted record, is replaced by a successor of that record"): stands; it is what §7 and the rule do.
- `ADR-20261203-2nmq` ("identifiers outside the records are left to sweeps, at the record keeper's"): stands, the migration's; outside the records.
- `UL-20261015-hw61: Sweep`, `BC-20261202-rngh: Record management` ("sweeping words through a project"): stand (Also open).
- The "section" hits in `IO-20261203-ptjt`, `IO-20261203-y7ak`, `DD-20261203-18ke`, `UL-20261203-40yg` ("An edge may name sections of the record it links to") are what the rule rests on, and stay true.
- `UW-20261014-q1yj: Clarify a record` ("citation of it outside a plan carries its title") is already stale under `Every change to an accepted record supersedes it` and is not this proposal's.

## Candidate words awaiting agreement

None of the following is written into a standing record before you agree to it; no new term is introduced (the terms used are `Record`, `Edge`, `Proposal`, `Superseded`, `Retired`, `Successor`, `Section`, `Citation`, `Agent`, `Record keeper`, each standing).
- The title **An updated edge goes to the successor and sections that carry what its record rests on**, and in it "updated edge", from §7's "updating that edge".
- The rule's wording: "has that edge instead to each successor that carries what the record rests on, read against that successor, naming the successor's sections that carry it; where no successor carries it, the successor drafted has no such edge."
- The examples' made-up records: `EX-2: Loan`, `EX-3: Renew a loan`, `EX-4: A loan lasts 14 days and renews twice`, `EX-5: Return a book`, `EX-6: A late book is fined`, `EX-9: Renew a loan`, `EX-11: A loan lasts 14 days`, `EX-12: A loan renews twice`, `EX-13: Loan`.
- `Find what a proposal changes §7a`: "The agent cannot tell which successor, or which of its sections, carries what a record rests on"; §7a1 "shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors"; §7a2 "says which successor and sections carry it, or that none does; back to 7".

To confirm at the reading (agreeing to the records as drafted confirms them):
- The rule's title and examples avoid "repoint", which no term defines.
- Both records supersede the sweep feature, over the business rule being a new record alone.
- §7a2 ends "back to 7", the successor then drafted as the record keeper said.

## The walk of the effect graph

2026-12-04, on the standing store (4790), with `recs-db cited-by ID --all`, standing citers only:
- `F-20261027-v2mt`: no citer.
- `UC-20261204-bmvj: Find what a proposal changes` is called by Create (5), Revise (3), Validate (2), Review (3a1), Supersede (4), Retire (4): each takes an edge-only successor.
- Their callers: Create by `Change the standing records` (1); Revise by Review (4a) and Agree (3a, 4a1, 5b2, 5c3); Validate by Review (2), Agree (4), Revise (4a2); Review by `Change the standing records` (2); Supersede by `Change the standing records` (var 1), Retire (3a2), Create (3a2); Retire by `Change the standing records` (var 1). So Agree takes an edge-only successor too.
- Agree is called by Review (4) and `Change the standing records` (2b1); `Change the standing records` is a summary nothing calls; the walk ends there. Every record examined needs no change of its own beyond its edges, but `Find what a proposal changes`.
- `Draft a record in its category's form` and `Abandon a proposal` have no edge to any record superseded here.
- No proposed record is open (`projection UC --proposed`, `projection BR --proposed`: none).

Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/`, `rework.org` and the standing store: none was used.

## Dry run

Run 2026-12-04 on a fresh throwaway store in the session's scratchpad. The standing store (port 4790) was only read.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). Served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`. Each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`.
- **Replay:** in order, each proposed and accepted (`accept ${=ids}`), each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`, `uc-every-edge.json`, `uc-supersede-retire.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (8 lines) then matched the standing store's, byte for byte.
- **This draft (10 records):** `check form` against the standing store (4790) exit 0; on the throwaway store, `check form` exit 0, propose exit 0, accept exit 0.

```
== check citations before: exit 1 (8 lines), identical to 4790
== check citations after: exit 1 (8 lines), identical to before and to 4790
== projection UC
UC-20261203-4y25: Draft a record in its category's form
UC-20261203-fhv3: Abandon a proposal
UC-20261204-14yg: Validate a proposal against the standing records
UC-20261204-j6j5: Review a proposal
UC-20261204-j8yx: Change the standing records
UC-20261204-jz3w: Agree to a proposal
UC-20261204-ky5x: Revise a proposal
UC-20261204-p009: Retire an accepted record
UC-20261204-y8p5: Create a proposal
UC-20261204-zh3z: Find what a proposal changes
UC-20261204-zs2h: Supersede an accepted record
== projection BR (the change's line)
BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on
== projection F: F-20261027-v2mt gone; 9 lines
== lineage F-20261027-v2mt
Supersedes:
  F-20261015-egtj: A sweep repoints or removes citations, and leaves plans as written (Superseded)
Superseded by:
  BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on (Accepted)
  UC-20261204-zh3z: Find what a proposal changes (Accepted)
== lineage UC-20261204-bmvj: superseded by UC-20261204-zh3z (Accepted)
== cited-by
-- UC-20261204-zh3z
UC-20261204-14yg: Validate a proposal against the standing records, at 2
UC-20261204-j6j5: Review a proposal, at 3a1
UC-20261204-ky5x: Revise a proposal, at 3
UC-20261204-p009: Retire an accepted record, at 4
UC-20261204-y8p5: Create a proposal, at 5
UC-20261204-zs2h: Supersede an accepted record, at 4
-- BR-20261204-8qcq
UC-20261204-zh3z: Find what a proposal changes, at 7
-- UC-20261204-y8p5
UC-20261204-j8yx: Change the standing records, at 1
-- UC-20261204-ky5x
UC-20261204-j6j5: Review a proposal, at 4a
UC-20261204-jz3w: Agree to a proposal, at 3a
UC-20261204-jz3w: Agree to a proposal, at 4a1
UC-20261204-jz3w: Agree to a proposal, at 5b2
UC-20261204-jz3w: Agree to a proposal, at 5c3
-- UC-20261204-14yg
UC-20261204-j6j5: Review a proposal, at 2
UC-20261204-jz3w: Agree to a proposal, at 4
UC-20261204-ky5x: Revise a proposal, at 4a2
-- UC-20261204-j6j5
UC-20261204-j8yx: Change the standing records, at 2
-- UC-20261204-zs2h
UC-20261204-j8yx: Change the standing records, at var 1
UC-20261204-p009: Retire an accepted record, at 3a2
UC-20261204-y8p5: Create a proposal, at 3a2
-- UC-20261204-p009
UC-20261204-j8yx: Change the standing records, at var 1
-- UC-20261204-jz3w
UC-20261204-j6j5: Review a proposal, at 4
UC-20261204-j8yx: Change the standing records, at 2b1
-- UC-20261204-j8yx
== each of the ten superseded records: no standing record cites, uses or calls it
== loops from the ten: []
== kinds pointed to: from UC, UC (CALLS), ADR, BR, DD, IO, UI (CITES), UL (USES); from BR, UL (USES)
```

The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.

## Note on the form

The draft writes citations in the records' text as the standing use cases and business rules do (the record name in backticks, the link held by the edge beside the text). The business rule's examples name made-up records by the prefix EX, which no category uses, and so carry no edges.
