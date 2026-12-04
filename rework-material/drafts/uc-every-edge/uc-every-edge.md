# Proposal: what rests on a superseded or retired record is every record with an edge to it but a supersede edge

Draft, 2026-12-04, of one decision (record keeper, 2026-12-04, `rework.org`, commit e0b930a): "What rests on a superseded or retired record is every record with an edge to it but a supersede edge: a call, an import or a term's bounded context counts as a citation or a use does. Each such record is examined while the proposal's effects are explored, and takes a successor, if only to update the edge; `Agree to a proposal` §6, `Review a proposal` §3a1 and `Find the sentences a proposal invalidates` §1 take successors saying so." Nothing here stands: the records are in `uc-every-edge.json`, proposed and accepted only on a throwaway store. `uc-every-edge-generator.py` wrote them from the standing store of 2026-12-04 (`recs-db --json show` of each use case), with the form reader `parts.py` from `../ul-four-terms/`. `recs-db check form` of the JSON against the standing store (port 4790) passes: "The change would be applied; nothing was written."

## Reading guide

- `uc-every-edge.json`: 7 records, all use cases, each the successor of one standing use case: three reworded as the decision says, three reworded for its consequence (a successor for every record with an edge), one repointed by the walk of the effect graph.
- This file: what is open, the successors and why, the invalidated sentences with their replacements, the candidate words, where the plan reads cites and uses only, and the dry run.

## Open

Nothing stops this draft.

Settled, and drawn here: a record with an edge to a record the proposal supersedes or retires, but no invalidated sentence (a call whose use case keeps its title invalidates none), takes a successor all the same. The record keeper's words: "if you supersede a use case B that is being used by another use case A, then you have to have a successor to use case A, if only to update the link. What you do have to do absolutely is examine use case A to determine whether it needs to be changed more substantially or not (this should be done as part of the proposal when we explore the potential impact of the update)"; `rework.org` (commit e0b930a): each such record "takes a successor, if only to update the edge". It is a consequence of this decision, so `UC-20261203-sk57 §6: Create a proposal`, `UC-20261203-g2mb §4: Revise a proposal` (and both success guarantees) and `UC-20261203-ym03 §2, §2a: Validate a proposal against the standing records` take reworded successors in this proposal.

- The examination is `Find the sentences a proposal invalidates`: its §1 gives the agent each such record, and its §4 finds the sentences in it the proposal invalidates.
- The update of the edge needs no new words: `BR-20261203-5x6q §4, §5, §6: A proposal's records rest only on standing records and on one another` already refuses to accept a proposal whose record keeps an edge to a record that no longer stands, so a successor that kept the edge to the superseded or retired record could not be agreed to.

Also open (one line each; not framed):
- `ADR-20261203-y5p4 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` says "a proposal's records cite and use only standing records and one another": still true, narrower than `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`; already open from br-proposal-edges, and not about what rests on a superseded record.
- `UW-20261014-wewg: Supersede a record` (success guarantee, §5), `UW-20261014-zb7e: Retire a record` (success guarantee, §2, §5) and `F-20261027-v2mt §1, §3, §6: A sweep repoints or removes citations, and leaves plans as written` say "every citation of" the record: still true of the file-based records they were written for, which hold no calls or imports, and narrower than the decision.
- `Agree to a proposal §6` read as written lists the agreed proposal's own successors among the standing records with an edge to what it superseded (a supersede edge); the successor keeps that, as the old wording did ("supersedes"), and the plan's Also open already notes it.
- `UC-20261203-k2yq §3a2: Review a proposal` ("what changes because of it, and what changes because of that") stays true and is not reworded.
- `Validate a proposal against the standing records`' new 2b1 has no UI record; `UI-20261203-kqgc: The reply that tells the record keeper an invalidated sentence has no successor` presents only 2a1. The UI catches up after the use case (`rework.org`, 2026-11-27).
- `UI-20261203-2qxr: The reply that shows a proposal` lists the invalidated sentences and their successors; it does not say how a successor that only updates an edge is shown. It stays true, and is narrower.
- A proposal that retires two records, one with an edge to the other, has no successor for the first, so 2b fails it. The old 2a had the same gap for a retired record holding an invalidated sentence.

## The successors

| Superseded | Successor | Why |
|---|---|---|
| UC-20261203-1g6y Agree to a proposal | UC-20261204-fbfk | The decision: 6 and 6a say "has, or holds a record that has, an edge to" where they said "cites, uses, supersedes or retires"; 6 trades its USES edge to `UL-20261015-aycy: Citation` for one to `UL-20261203-40yg: Edge`, 6a adds one to `Edge`. Repointed: 4 calls `Validate a proposal against the standing records`' successor, 3a, 4a1, 5b2 and 5c3 `Revise a proposal`'s |
| UC-20261203-k2yq Review a proposal | UC-20261204-esee | The decision: 3a1 says "Leaving out each edge from a record to a record it supersedes, … has an edge to" where it said "cites or uses", and trades its USES edge to `Citation` for one to `Edge`. Repointed: 2 calls `Validate a proposal against the standing records`' successor, 4 `Agree to a proposal`'s, 4a `Revise a proposal`'s |
| UC-20261203-zmam Find the sentences a proposal invalidates | UC-20261204-bmvj | The decision: 1 as 3a1 above; its USES edge to `Citation` becomes one to `Edge` |
| UC-20261203-ym03 Validate a proposal against the standing records | UC-20261204-hwtm | The consequence: 2 also validates a successor for each record with an edge (but supersede) to a record the proposal supersedes or retires, and gains a USES edge to `Edge`; a new extension 2b, with 2b1, fails validation where one has none (USES `Record`, `Edge`, `Proposal`, `Successor`; 2b1 `Agent`, `Record`, `Edge`). Repointed: 2 calls `Find the sentences a proposal invalidates`' successor |
| UC-20261203-g2mb Revise a proposal | UC-20261204-xg7w | The consequence: 4 and the success guarantee add the same successors; 4 gains a USES edge to `Edge`, as does the record. Repointed: 3 calls `Find the sentences a proposal invalidates`' successor, 4a2 `Validate a proposal against the standing records`' |
| UC-20261203-sk57 Create a proposal | UC-20261204-9g0x | The consequence: 6 and the success guarantee add the same successors; 6 gains a USES edge to `Edge`, as does the record. Repointed: 5 calls `Find the sentences a proposal invalidates`' successor |
| UC-20261203-hf59 Change the standing records | UC-20261204-pabt | Repointed: 1, 2 and 2b1 call the successors of `Create a proposal`, `Review a proposal` and `Agree to a proposal` |

Each keeps its title, its fields, its parts and every other edge of the record it supersedes, but for the changes above. `Validate a proposal against the standing records` is the only one that gains parts (2b, 2b1). `Change the standing records` only repoints: its text is unchanged, since a call names its use case by title, and it is the one record here that takes a successor "if only to update the edge", as the decision says.

The walk of the effect graph, 2026-12-04, on the standing store, with `recs-db cited-by ID --all` (only standing citers listed; the rest are superseded):
- `Agree to a proposal` is called by `Review a proposal` (4) and `Change the standing records` (2b1).
- `Review a proposal` is called by `Change the standing records` (2).
- `Find the sentences a proposal invalidates` is called by `Create a proposal` (5), `Revise a proposal` (3) and `Validate a proposal against the standing records` (2).
- `Validate a proposal against the standing records` is called by `Agree to a proposal` (4), `Review a proposal` (2) and `Revise a proposal` (4a2), all in the set.
- `Revise a proposal` is called by `Agree to a proposal` (3a, 4a1, 5b2, 5c3) and `Review a proposal` (4a), both in the set.
- `Create a proposal` is called by `Change the standing records` (1).
- `Change the standing records` is a summary use case nothing calls; the walk ends there.
- Rewording `Create a proposal`, `Revise a proposal` and `Validate a proposal against the standing records` adds no record to the walk: all three were already in it, and so is each record that calls them.
- No record of another kind has an edge to any of the seven. No proposed record is open (`projection UC --proposed`, `BR`, `UL`: none).
- A search of every standing record's text (134 records, Cypher over each record's latest status) for "cites or uses", "cite and use", "cites, uses", "supersedes or retires", "superseded or retired", "rests on", "second-order", "needs attention", "cited by" and "records that cite" finds, besides the three, only the records under Also open and sentences about other matters (`Only standing records count in a decision`, the write rules, `Edge`'s definition, the I/O format of a record in a file).

Direction and loops (queried on the throwaway store after acceptance): the seven successors' edges go to UC (CALLS, SUPERSEDES), ADR, BR, IO, UI (CITES) and UL (USES), all categories a use case points to. No chain of edges from any of the seven leads back to it.

## Invalidated sentences

In `UC-20261204-fbfk` (Agree to a proposal), Main success scenario:
```
6. The recs files give the agent each standing record and each open proposal that cites, uses, supersedes or retires a record the proposal superseded or retired.
```
becomes
```
6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.
```
and, in Extensions:
```
6a. Nothing cites, uses, supersedes or retires a record the proposal superseded or retired: the use case succeeds.
```
becomes
```
6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.
```
("has an edge" keeps the supersede edge in 6 and 6a, as "supersedes" did, and a proposal's edge to a record it would retire, as "retires" did; "holds a record that has" carries what an open proposal's records cite, use, call, import or supersede.)

In `UC-20261204-esee` (Review a proposal), Extensions:
```
    3a1. The recs files give the agent each record that cites or uses it, and each record that cites or uses those.
```
becomes
```
    3a1. Leaving out each edge from a record to a record it supersedes, the recs files give the agent each record that has an edge to it, and each record that has an edge to those.
```

In `UC-20261204-bmvj` (Find the sentences a proposal invalidates), Main success scenario:
```
1. The recs files give the agent each record that cites or uses a record the proposal supersedes or retires, and each record that cites or uses those.
```
becomes
```
1. Leaving out each edge from a record to a record it supersedes, the recs files give the agent each record that has an edge to a record the proposal supersedes or retires, and each record that has an edge to those.
```

In `UC-20261204-9g0x` (Create a proposal), Success guarantee:
```
The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates.
```
becomes
```
The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates and, leaving out each edge from a record to a record it supersedes, for each record that has an edge to a record the proposal supersedes or retires.
```
and, in Main success scenario:
```
6. The agent proposes the record, with a successor for each record that holds an invalidated sentence.
```
becomes
```
6. The agent proposes the record, with a successor for each record that holds an invalidated sentence and, leaving out each edge from a record to a record it supersedes, for each record that has an edge to a record the proposal supersedes or retires.
```

In `UC-20261204-xg7w` (Revise a proposal), Success guarantee:
```
The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate.
```
becomes
```
The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate and, leaving out each edge from a record to a record it supersedes, for each record that has an edge to a record the proposal supersedes or retires.
```
and, in Main success scenario:
```
4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence.
```
becomes
```
4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence and, leaving out each edge from a record to a record it supersedes, for each record that has an edge to a record the proposal supersedes or retires.
```

In `UC-20261204-hwtm` (Validate a proposal against the standing records), Main success scenario:
```
2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one.
```
becomes
```
2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one and, leaving out each edge from a record to a record it supersedes, for each record that has an edge to a record the proposal supersedes or retires.
```
and, after 2a1, which stays as it is, a new extension:
```
2b. Leaving out each edge from a record to a record it supersedes, a record that has an edge to a record the proposal supersedes or retires has no successor in it:
    2b1. The agent names the record and the edge; the use case fails.
```
(2a stays: a sentence the proposal invalidates still needs its successor, whether or not its record has an edge.)

No other sentence is invalidated.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it. "Edge" is the agreed term, not a candidate.
- "Leaving out each edge from a record to a record it supersedes", the phrase `BR-20261203-5x6q` and `BR-20261203-6c5x: No chain of edges leads back to the record it starts from` stand with, opening 3a1 and 1.
- "has, or holds a record that has, an edge to" in 6 and 6a. The alternative "each standing record, each record of an open proposal and each open proposal that has an edge to" gives the agent records of open proposals rather than the proposals themselves, which the plan's Task 25 answers.
- 2b and 2b1 of `Validate a proposal against the standing records`: "has no successor in it", after 2a; "names the record and the edge", after 2a1. The alternative is to widen 2a to cover both, which would give 2a1 two kinds of thing to name.
- 6a's "No standing record and no open proposal has, or holds a record that has, an edge to", over "Nothing has an edge to", which would also reach superseded and abandoned records' edges.

## Where the plan reads cites and uses only (not edited)

`rework-material/plans/proposal-node-service.md`:
- Task 25 (lines 2322-2441), "An agreement answers what now needs attention": the Records line (2324) cites `UC-20261203-1g6y §6, §6a` and quotes `rework.org` 2026-12-02 ("link to", which already reaches every edge); the code already walks every edge (`cited_by/2` with `@citing`, CITES, USES, CALLS, IMPORTS, BELONGS_TO; the open-proposal walk `type(e) IN $rels OR type(e) = 'SUPERSEDES'`, and RETIRES); the three tests make only CITES edges, none a call, an import or a term's bounded context; the citation line above `attention/2` (2427) and the commit message (2438-2439, "cites, uses, supersedes or retires") read the old wording.
- Task 30 (around 2863-2870): recs-db prints each record's edge as `String.downcase(rel)`, so a term's bounded context prints "belongs_to it"; the test (2807-2818) checks only "cites it".
- `check citations`: the service already reads every edge but supersede (`Reads.check_citations/2`, `@citing`); recs-db's usage line (`recs_db/lib/recs_db/cli.ex` line 22) says "standing records that cite one no longer standing", narrower. The plan's counts at 3837 and 3949 (5 lines) stay true: this draft leaves `check citations` at 5 lines.
- Review and blast radius: no task builds `Review a proposal §3a1` or `Find the sentences a proposal invalidates §1`; `Reads.cited_by/3` (all five edge kinds, one hop) is the read either would use, and the second hop is not built.
- The plan builds no check of `Validate a proposal against the standing records §2, §2b` (validation is the agent's); Tasks that cite `Create a proposal §6` (706, 3071) and `Revise a proposal §4` (1181, 1285, 3133) build the write, which the reworded steps do not change.
- Records lines to repoint to the successors once this is accepted: 55-56 (all five user goals and the summary), 706 and 3071 (`Create a proposal §6`), 957 and 1085 (`Agree to a proposal §5`), 1181, 1285, 1296, 1878, 3133, 3152 (`Revise a proposal`), 1949 (`Agree to a proposal §5c, §5c1, §5c2`), 2324, 2427, 2438, 2780, 2793, 2887 (`Agree to a proposal`), 2446, 2954, 3024, 3160 (`Review a proposal`), 2599 (`Validate a proposal against the standing records §1a1`).
- Also open line 96 (the agreed proposal's own successors in §6) stays true of the successor.

## Dry run

Run 2026-12-04 (again, after the redraw) on a fresh throwaway store in the session's scratchpad; the standing store (port 4790) was only read.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"), served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`; each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`.
- **Replay:** in order, each proposed and accepted (`accept ${=ids}`), each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason (exit 0); `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (5 lines, byte for byte) then matched the standing store's.
- **This draft:** `check form` against the standing store (4790) exit 0; on the throwaway store `check form` exit 0 ("The change would be applied; nothing was written."); propose exit 0; accept exit 0.

```
== check citations before: exit 1 (5 lines), as on 4790
== check citations after: exit 1 (5 lines)
identical
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nkb5: Realize a change to the system, at 5b, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nqdn: Start a project's records from its realization, at 5, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
== projection UC
UC-20261203-4y25: Draft a record in its category's form
UC-20261203-fhv3: Abandon a proposal
UC-20261204-9g0x: Create a proposal
UC-20261204-bmvj: Find the sentences a proposal invalidates
UC-20261204-esee: Review a proposal
UC-20261204-fbfk: Agree to a proposal
UC-20261204-hwtm: Validate a proposal against the standing records
UC-20261204-pabt: Change the standing records
UC-20261204-xg7w: Revise a proposal
== cited-by
-- UC-20261204-fbfk
UC-20261204-esee: Review a proposal, at 4
UC-20261204-pabt: Change the standing records, at 2b1
-- UC-20261204-esee
UC-20261204-pabt: Change the standing records, at 2
-- UC-20261204-bmvj
UC-20261204-9g0x: Create a proposal, at 5
UC-20261204-hwtm: Validate a proposal against the standing records, at 2
UC-20261204-xg7w: Revise a proposal, at 3
-- UC-20261204-hwtm
UC-20261204-esee: Review a proposal, at 2
UC-20261204-fbfk: Agree to a proposal, at 4
UC-20261204-xg7w: Revise a proposal, at 4a2
-- UC-20261204-xg7w
UC-20261204-esee: Review a proposal, at 4a
UC-20261204-fbfk: Agree to a proposal, at 3a
UC-20261204-fbfk: Agree to a proposal, at 4a1
UC-20261204-fbfk: Agree to a proposal, at 5b2
UC-20261204-fbfk: Agree to a proposal, at 5c3
-- UC-20261204-9g0x
UC-20261204-pabt: Change the standing records, at 1
-- UC-20261204-pabt
== each superseded use case: no standing record cites, uses or calls it
== loops from the seven: []
== kinds pointed to: UC (CALLS, SUPERSEDES), ADR, BR, IO, UI (CITES), UL (USES)
== show (the consequence, as it stands on the throwaway store)
2b. Leaving out each edge from a record to a record it supersedes, a record that has an edge to a record the proposal supersedes or retires has no successor in it:
    2b1. The agent names the record and the edge; the use case fails.
```

The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.
