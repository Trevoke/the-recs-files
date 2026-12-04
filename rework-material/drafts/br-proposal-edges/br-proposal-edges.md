# Proposal: a proposal's records have edges, every kind but supersede, only to standing records and their own proposal's (accepted)

Accepted (record keeper, 2026-12-04) into the records database, with the rule line, example 7 and the 5c and 5c2 rewording: proposed at version 2026-12-04T05:03:12.855579566Z, accepted at version 2026-12-04T05:03:13.111736021Z, the 6 records of `br-proposal-edges.json`. `check citations` stayed at 5 lines. What follows is the draft as it was agreed.

**This draft depends on `rework-material/drafts/uc-write-rules/` being accepted first.** Its five use cases supersede that draft's successors (`UC-20261203-p6hr`, `UC-20261203-4fse`, `UC-20261203-8nmh`, `UC-20261203-mbjd`, `UC-20261203-23zk`), not the standing records those supersede. On the standing store of today `check form` refuses it for that reason alone (below); were uc-write-rules abandoned or revised, this draft is drawn again.

Draft, 2026-12-03, of one decision (record keeper, 2026-12-03, `rework.org`, commit dc1204c): "A record of a proposal has edges, every kind but supersede, only to standing records and records of its own proposal, so open proposals never call, cite, use or import each other's records and each is accepted or abandoned on its own; `BR-20261203-xkmb` takes a successor saying so, in a proposal of its own." Nothing here stands: the records are in `br-proposal-edges.json`, proposed and accepted only on a throwaway store. `br-proposal-edges-generator.py` wrote them: the rule from the standing store of 2026-12-03 (`recs-db --json show`), the use cases from `../uc-write-rules/uc-write-rules.json`, with the form reader `parts.py` from `../ul-four-terms/`.

## Reading guide

- `br-proposal-edges.json`: 6 records, one business rule and five use cases, each the successor of one record.
- This file: what is open, the successors and why, the invalidated sentences with their replacements, the candidate words, where the plan's Task 21 stands, and the dry run.

## Open

Nothing stops this draft: the decision settles what the rule governs, and the rest is wording, below under Candidate words.

The decision also answers the question uc-write-rules left open (whether `Agree to a proposal` names `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`): every edge but supersede comes under `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`, so agreement cannot close a loop, and uc-write-rules as drafted (`AGREE = None`, repointed only) is the option that stands. This draft is drawn from it so.

Also open (one line each; not framed):
- `ADR-20261203-y5p4 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` says "a proposal's records cite and use only standing records and one another": still true, narrower than the rule; rewording it ("have edges, every kind but supersede, only to…") is a change of its own, and would reach every record that cites the decision.
- `UC-20261203-8nmh §6, §6a: Agree to a proposal`, `UC-20261203-mbjd §3a1: Review a proposal` and `UC-20261203-zmam §1: Find the sentences a proposal invalidates` say "cites or uses" for what rests on a superseded or retired record; whether a call or an import of it needs attention too is a change of its own.

## The successors

| Superseded | Successor | Why |
|---|---|---|
| BR-20261203-xkmb A proposal's records rest only on standing records and on one another | BR-20261203-5x6q | The decision: the rule line says "has edges", supersede edges left out as `BR-20261203-6c5x` words it; a seventh example shows a call refused; USES `UL-20261203-40yg: Edge` |
| UC-20261203-p6hr Create a proposal (uc-write-rules) | UC-20261203-sk57 | Repointed: 6b1 names and cites the rule's successor |
| UC-20261203-4fse Revise a proposal (uc-write-rules) | UC-20261203-g2mb | Repointed: 4b1 names and cites the rule's successor |
| UC-20261203-8nmh Agree to a proposal (uc-write-rules) | UC-20261203-1g6y | 5c and 5c2 say "edge" where they said "cites or uses" and "citation", as the rule now reaches every edge but supersede; 5c1 names and cites the rule's successor; 3a, 4a1, 5b2 and 5c3 call `Revise a proposal`'s successor |
| UC-20261203-mbjd Review a proposal (uc-write-rules) | UC-20261203-k2yq | Repointed: 4 calls `Agree to a proposal`'s successor, 4a `Revise a proposal`'s |
| UC-20261203-23zk Change the standing records (uc-write-rules) | UC-20261203-hf59 | Repointed: 1, 2 and 2b1 call the successors of `Create a proposal`, `Review a proposal` and `Agree to a proposal` |

The rule keeps its title, its six examples, and every edge of the record it supersedes; it adds a USES edge to `Edge` and a CITES edge from example 7 to `UI-20261203-0r5b: The reply that tells the record keeper why a write rule refused a change`, as examples 2 and 3, which refuse a proposal the same way, cite it. The title stays: "rest only on" already reaches every edge. Each use case keeps its title, its fields, its parts and every other edge; `Agree to a proposal`'s 5c adds a USES edge to `Edge`, and its 5c2 trades its USES edge to `UL-20261015-aycy: Citation` for one to `Edge`.

The walk of the effect graph, 2026-12-03, with `recs-db cited-by` (and `--all`, which gives the same), on the throwaway store after uc-write-rules:
- `A proposal's records rest only on standing records and on one another` is cited by `Create a proposal` (6b1), `Revise a proposal` (4b1) and `Agree to a proposal` (5c1), uc-write-rules' successors all three.
- `Create a proposal` is called by `Change the standing records` (1).
- `Revise a proposal` is called by `Agree to a proposal` (3a, 4a1, 5b2, 5c3) and `Review a proposal` (4a).
- `Agree to a proposal` is called by `Change the standing records` (2b1) and `Review a proposal` (4).
- `Review a proposal` is called by `Change the standing records` (2), a summary use case nothing calls; the walk ends there.
- No proposed record is open on the standing store (`projection BR --proposed`, `projection UC --proposed`).
- A search of every standing record's text for "cite and use", "cites and uses", "cites or uses", "rest only", "own proposal", "another proposal" and "open proposals" finds, besides these records, `ADR-20261203-y5p4` and the "cites or uses" of second-order effects (Also open), and `BR-20261203-31qg: A proposed record belongs to one proposal`, whose example stays true.

Direction and loops: the rule's new edges go to a term and a user interface, both categories a business rule points to; `Agree to a proposal`'s new edges go to a term. No chain of edges from any of the six successors leads back to it (queried on the throwaway store).

## Invalidated sentences

In `BR-20261203-5x6q`:
```
Rule: A record of a proposal cites and uses only standing records and records of its own proposal.
```
becomes
```
Rule: Leaving out each edge from a record to a record it supersedes, a record of a proposal has edges only to standing records and records of its own proposal.
```
and, after example 6, a new example:
```
7. The one where the called use case is in another proposal
Given Ola's open proposal proposes the use case "Pay a fine"
When Mara proposes a use case whose step 3 calls it
Then the recs files refuse the proposal, naming Ola's proposal
```

In `UC-20261203-1g6y` (Extensions):
```
5c. A record of the proposal cites or uses a record that no longer stands:
```
becomes
```
5c. A record of the proposal has an edge to a record that no longer stands and that it does not supersede:
```
and
```
    5c2. The agent tells the record keeper each citation that refused it and what the records now say of the record it names.
```
becomes
```
    5c2. The agent tells the record keeper each edge that refused it and what the records now say of the record it links to.
```
("and that it does not supersede" leaves to 5a, `A successor replaces only a standing record`, the record the proposal supersedes.)

The Business rules lines of `Create a proposal` (6b1), `Revise a proposal` (4b1) and `Agree to a proposal` (5c1) change only `BR-20261203-xkmb` to `BR-20261203-5x6q`, the title as it was. No other sentence is invalidated.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it. "Edge" is the agreed term, not a candidate.
- The rule line above; "Leaving out each edge from a record to a record it supersedes" is the phrase `BR-20261203-6c5x` already stands with.
- Example 7's title, "The one where the called use case is in another proposal", its records ("Pay a fine", Ola, Mara), and its CITES edge to `The reply that tells the record keeper why a write rule refused a change`.
- `Agree to a proposal` 5c: "has an edge to a record that no longer stands and that it does not supersede"; 5c2: "each edge that refused it", "the record it links to" (from `Edge`'s "the record it links to"). The alternative is to leave 5c and 5c2 as they are and repoint only, which keeps "cites or uses" in a use case whose rule now reaches calls and imports.
- The title stays "A proposal's records rest only on standing records and on one another"; no candidate is offered.

## Where the plan's Task 21 stands (not edited)

`rework-material/plans/proposal-node-service.md` cites `A proposal's records rest only on standing records and on one another` at:
- line 63, the list of business rules the write rules hold (`BR-20261203-xkmb`);
- line 1947, Task 21's heading (by title);
- line 1949, its Records line: `BR-20261203-xkmb §1, §2, §3, §4, §5, §6` and `UC-20261203-zs3h §5c, §5c1, §5c2: Agree to a proposal`; after this draft and uc-write-rules, `BR-20261203-5x6q §1–§7` and `UC-20261203-1g6y §5c, §5c1, §5c2`;
- line 2058, the rule file's citation line;
- line 2069, the commit message (`BR-20261203-xkmb`, and "uses of terms included", which now reads narrower than "every edge but supersede");
- line 2348, Task 25's note (by title; stays true).

The check matches the new wording: the Cypher walks `CITES`, `USES`, `CALLS`, `IMPORTS` and `BELONGS_TO` from each record and part, leaving `SUPERSEDES` out, which is the rule line of `BR-20261203-5x6q`. What it lacks is a test for example 7: the six tests name the six examples, and none makes a call (`uc_citing(id, "CALLS")` against another proposal's use case would be the seventh). File and module names come from the title, which stays.

## Dry run

Run 2026-12-03 on a fresh throwaway store in the session's scratchpad; the standing store (port 4790) was only read, and afterwards held none of the six successors (`recs-db show` of each of the six: "no record").
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"), served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt` three seconds after the load; each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`.
- **Replay:** in order, each proposed and accepted (`accept ${=ids}`), each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` then matched the standing store's. Then `uc-write-rules.json`, proposed and accepted, exit 0.
- **On the standing store**, `check form` of this JSON refuses, for uc-write-rules alone:

```
The service refused the change:
  referenced_record_exists
    record: UC-20261203-1g6y, referenced: UC-20261203-8nmh
    record: UC-20261203-g2mb, referenced: UC-20261203-4fse
    record: UC-20261203-hf59, referenced: UC-20261203-23zk
    record: UC-20261203-k2yq, referenced: UC-20261203-mbjd
    record: UC-20261203-sk57, referenced: UC-20261203-p6hr
exit 1
```

On the throwaway store after uc-write-rules:

```
== check citations before: exit 1 (5 lines)
== check form
The change would be applied; nothing was written.
exit 0
== propose
exit 0
== accept
exit 0
== check citations after: exit 1 (5 lines)
identical
ADR-20261026-y9zt: A record refers to another record by an org link to its file, at Decision, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nkb5: Realize a change to the system, at 5b, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261015-nqdn: Start a project's records from its realization, at 5, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-8c8f: Create a record (Superseded; superseded by UC-20261128-gbqx)
== projections
BR-20261203-5x6q: A proposal's records rest only on standing records and on one another
UC-20261203-1g6y: Agree to a proposal
UC-20261203-g2mb: Revise a proposal
UC-20261203-hf59: Change the standing records
UC-20261203-k2yq: Review a proposal
UC-20261203-sk57: Create a proposal
== cited-by
-- BR-20261203-5x6q
UC-20261203-1g6y: Agree to a proposal, at 5c1
UC-20261203-g2mb: Revise a proposal, at 4b1
UC-20261203-sk57: Create a proposal, at 6b1
-- UC-20261203-sk57
UC-20261203-hf59: Change the standing records, at 1
-- UC-20261203-g2mb
UC-20261203-1g6y: Agree to a proposal, at 3a
UC-20261203-1g6y: Agree to a proposal, at 4a1
UC-20261203-1g6y: Agree to a proposal, at 5b2
UC-20261203-1g6y: Agree to a proposal, at 5c3
UC-20261203-k2yq: Review a proposal, at 4a
-- UC-20261203-1g6y
UC-20261203-hf59: Change the standing records, at 2b1
UC-20261203-k2yq: Review a proposal, at 4
-- UC-20261203-k2yq
UC-20261203-hf59: Change the standing records, at 2
-- UC-20261203-hf59
== lineage
Supersedes:
  BR-20261203-xkmb: A proposal's records rest only on standing records and on one another (Superseded)
  BR-20261202-g8p7: A proposal's records rest only on standing records and on one another (Superseded)
```

`check citations` stayed at the same 5 lines before and after, the standing store's 5: every citation and call of a superseded record was repointed in the same change. The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.
