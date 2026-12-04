# Proposal: the use cases name the direction and no-loop rules among the write rules (accepted)

Accepted (record keeper, 2026-12-04) into the records database, as drafted (agreement repoints only, under the record keeper's answer (a)): proposed at version 2026-12-04T05:03:12.153072004Z, accepted at version 2026-12-04T05:03:12.409907459Z, the 5 records of `uc-write-rules.json`. `check citations` stayed at 5 lines. What follows is the draft as it was agreed.

Draft, 2026-12-03, of one decision (record keeper, 2026-12-03, in `rework.org`): "The service refuses a proposal whose records break the direction table or close a loop, naming the rule and the edge; it checks only the proposal's records". `UC-20261203-y3pe §6b1: Create a proposal` lists, in its Business rules section, and cites from 6b1, the write rules that refuse a proposal; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to` and `BR-20261203-6c5x: No chain of edges leads back to the record it starts from` are not among them. Its successor names both, as does the successor of `UC-20261203-fh80 §4b1: Revise a proposal`; three more use cases take a successor that repoints their calls. Nothing here stands: the records are in `uc-write-rules.json`, proposed and accepted only on a throwaway store. `uc-write-rules-generator.py` wrote them from the standing store of 2026-12-03 (it reads each use case and both rules with `recs-db --json show`, and takes the form reader `parts.py` from `../ul-four-terms/`); `recs-db check form` of the JSON against the standing store (port 4790) passes.

## Reading guide

- `uc-write-rules.json`: 5 records, all use cases, each the successor of one standing use case.
- This file: what is open, the successors and why, the invalidated sentences with their replacements, the candidate words, and the dry run.

## Open

One question stops this draft: whether `Agree to a proposal` names the no-loop rule. The JSON is drafted with `Agree to a proposal` repointed only (`AGREE = None` in the generator); `AGREE = 'name'` writes the other option.

We are in `UC-20261203-zs3h §5b, §5b1: Agree to a proposal`.
- §5b: a write rule refuses the acceptance
- §5b1: the agent tells the record keeper each rule that refused it and what it found

Its Business rules section lists at 5b1 `BR-20261203-kn0t: Only a proposed or an accepted record changes status`, `BR-20261203-m1r8: One status change per record per record change` and `BR-20261203-3nxp: A proposal is accepted or abandoned once`, and at 5c1 `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`, whose rule line reads:
```
Rule: A record of a proposal cites and uses only standing records and records of its own proposal.
```

`UL-20261203-40yg: Edge` names cites, uses, calls and imports as four kinds of edge:
```
A link the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it links to.
```

`ADR-20261203-y5p4 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` reads, in part:
```
Proposals are independent: each proposed record belongs to one proposal, and
a proposal's records cite and use only standing records and one another, so
abandoning or revising one proposal never touches a record another needs. A
change that needs another proposal's proposed record is a proposal that
holds that record itself.
```

`BR-20261203-6c5x: No chain of edges leads back to the record it starts from` refuses a record from which a chain of edges leads back to it, leaving out each edge to a record it supersedes.

What is settled: agreement changes no record's edges and no record's category, so it cannot break `A record has edges only to its own category and the categories its category points to` where proposing and revising did not; `Agree to a proposal` needs it at no step. And a record's edges go only to records that stood, or were its own proposal's, when it was proposed or revised, so where every edge comes under `A proposal's records rest only on standing records and on one another`, no chain from a proposed record reaches a record that came to stand after it, and agreement cannot close a loop either.

The situation: the rule line of `A proposal's records rest only on standing records and on one another` says "cites and uses", and `Edge` holds calls and imports apart from cites and uses; the decision's last sentence ("A change that needs another proposal's proposed record is a proposal that holds that record itself") and the rule's title ("rest only on") reach every edge. Under the rule line, a call or an import may name another open proposal's record, and two proposals can then close a loop that neither proposing nor revising sees, since each sees the other's record as not standing. The plan's Task 24 checks the no-loop rule at proposing, revising and agreeing; its Task 21 checks `A proposal's records rest only on standing records and on one another` over every edge but supersedes.

The one where two open proposals' use cases call each other
Mara's open proposal proposes the use case "Pay a fine".

Under "cites and uses" only:
1. On 4 December at 09:00 Ola proposes the use case "Renew a loan", whose step 3 calls "Pay a fine".
2. The recs files take Ola's proposal.
3. On 4 December at 10:00 Mara revises her proposal so that step 2 of "Pay a fine" calls "Renew a loan"; the recs files take the revision.
4. On 4 December at 11:00 the record keeper agrees to Ola's proposal; the recs files accept it.
5. On 4 December at 12:00 the record keeper agrees to Mara's proposal: "Pay a fine" calls "Renew a loan", which now stands and calls "Pay a fine".

Under every edge:
1. On 4 December at 09:00 Ola proposes the use case "Renew a loan", whose step 3 calls "Pay a fine".
2. The recs files refuse Ola's proposal, naming Mara's proposal.

Question: does `A proposal's records rest only on standing records and on one another` govern every edge but supersedes, so that step 2 refuses Ola's proposal and agreement needs no loop check, or only cites and uses, so that at step 5 the recs files refuse the acceptance under `No chain of edges leads back to the record it starts from` and `Agree to a proposal §5b1` names it?

Under the first, `A proposal's records rest only on standing records and on one another` takes a successor whose rule line says "has edges only to" (`Edge` is the agreed term), and the plan's agreement check of the no-loop rule in Task 24 has nothing to find. Under the second, `Agree to a proposal`'s successor adds `BR-20261203-6c5x` to the 5b1 line and as a 5b1 CITES edge (`AGREE = 'name'`).

Also open (one line each; not framed):
- `Revise a proposal §4b1` does not list `Only a proposed or an accepted record changes status`, `One status change per record per record change` or `BR-20261203-qbmq: A proposal has a title`, though a revision abandons the records it removes and may retitle the proposal; this draft adds only the two rules of today's decision.
- `UC-20261203-c77a §2: Review a proposal` and `UC-20261203-ym03: Validate a proposal against the standing records` say nothing of the two rules; validation only reports, and whether it reports a break of either rule before the record keeper agrees is a change of its own.

## The successors

| Superseded | Successor | Why |
|---|---|---|
| UC-20261203-y3pe Create a proposal | UC-20261203-p6hr | The decision: the 6b1 line and its CITES edges add `A record has edges only to its own category and the categories its category points to` and `No chain of edges leads back to the record it starts from` |
| UC-20261203-fh80 Revise a proposal | UC-20261203-4fse | A revision replaces or adds records, with their edges, so it can break either rule: the 4b1 line and its CITES edges add both |
| UC-20261203-zs3h Agree to a proposal | UC-20261203-8nmh | Repointed: 3a, 4a1, 5b2 and 5c3 call `Revise a proposal`'s successor. Whether 5b1 also names the no-loop rule is the question above |
| UC-20261203-c77a Review a proposal | UC-20261203-mbjd | Repointed: 4 calls `Agree to a proposal`'s successor and 4a calls `Revise a proposal`'s |
| UC-20261203-7n8g Change the standing records | UC-20261203-23zk | Repointed: 1, 2 and 2b1 call the successors of `Create a proposal`, `Review a proposal` and `Agree to a proposal` |

Each keeps its title, its fields, its parts and every other edge of the record it supersedes. The repointing successors' text is unchanged, since a call names its use case by title.

The walk of the effect graph, 2026-12-03, with `recs-db cited-by` (and `--all`, which gives the same) from each record the change supersedes:
- `Create a proposal` is called by `Change the standing records` (1) alone.
- `Revise a proposal` is called by `Review a proposal` (4a) and `Agree to a proposal` (3a, 4a1, 5b2, 5c3). It takes a successor of its own for the rules, as the task had it; I found no reason not to.
- `Agree to a proposal` is called by `Change the standing records` (2b1) and `Review a proposal` (4).
- `Review a proposal` is called by `Change the standing records` (2).
- `Change the standing records` is a summary use case nothing calls; the walk ends there.
- No proposed use case is open on the standing store (`recs-db projection UC --proposed`).
- No user interface, business rule or I/O format cites a use case, as the direction table has it, so nothing else is reached.

Direction and loops: the five successors' edges go to use cases (18 calls), user interfaces (6), business rules (24), I/O formats (4), architectural decisions (4) and terms (130), each a category a use case points to. No chain of edges from any of them leads back to it or to the record it supersedes (queried on the throwaway store over every record, superseded ones included).

## Invalidated sentences

In `UC-20261203-p6hr` (Business rules):
```
- 6b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`; `BR-20261203-qbmq: A proposal has a title`
```
becomes
```
- 6b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`; `BR-20261203-qbmq: A proposal has a title`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`
```

In `UC-20261203-4fse` (Business rules):
```
- 4b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`
```
becomes
```
- 4b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`
```

Under `AGREE = 'name'`, in `UC-20261203-8nmh` (Business rules):
```
- 5b1: `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-3nxp: A proposal is accepted or abandoned once`
```
becomes
```
- 5b1: `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-3nxp: A proposal is accepted or abandoned once`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`
```

No other sentence is invalidated: the steps already say "each rule that refused it", which reaches the two rules.

## Candidate words awaiting agreement

None. The change writes only the two rules' record names, as they stand.

## Dry run

Run 2026-12-04 02:56 UTC (2026-12-03 local) on a fresh throwaway store in the session's scratchpad; the standing store (port 4790) was only read, and afterwards held none of the five successors (`recs-db show UC-20261203-p6hr`: "no record").
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"), served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt` three seconds after the load; each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`.
- **Replay:** in order, each proposed and accepted (`accept ${=ids}` over the file's record identifiers), each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (5 lines, byte for byte) then matched the standing store's.

```
== check form
The change would be applied; nothing was written.
exit 0
== propose
Applied at 2026-12-04T02:56:18.077205101Z
exit 0
== accept
Applied at 2026-12-04T02:56:18.291368725Z
exit 0
== check citations after: exit 1 (5 lines)
identical
== projection UC (the change's lines)
UC-20261203-23zk: Change the standing records
UC-20261203-4fse: Revise a proposal
UC-20261203-8nmh: Agree to a proposal
UC-20261203-mbjd: Review a proposal
UC-20261203-p6hr: Create a proposal
== cited-by
-- UC-20261203-p6hr
UC-20261203-23zk: Change the standing records, at 1
-- UC-20261203-4fse
UC-20261203-8nmh: Agree to a proposal, at 3a
UC-20261203-8nmh: Agree to a proposal, at 4a1
UC-20261203-8nmh: Agree to a proposal, at 5b2
UC-20261203-8nmh: Agree to a proposal, at 5c3
UC-20261203-mbjd: Review a proposal, at 4a
-- UC-20261203-8nmh
UC-20261203-23zk: Change the standing records, at 2b1
UC-20261203-mbjd: Review a proposal, at 4
-- UC-20261203-mbjd
UC-20261203-23zk: Change the standing records, at 2
-- UC-20261203-23zk
```

`check citations` stayed at 5 lines, before and after, the same 5 as the standing store's (`ADR-20261026-y9zt` and three user workflows): every call of a superseded use case was repointed in the same change, and none of the five superseded use cases is still standing. `lineage` of each successor shows it superseding its predecessor. The service was stopped by its pid; nothing listened on 4797 or 17697 afterwards.
