# Proposal: the direction and no-loop rules say "edge" (accepted)

Accepted (record keeper, 2026-12-03) into the records database, option (a) with the candidate titles: proposed at version 2026-12-04T01:18:19.412564155Z, accepted at version 2026-12-04T01:18:19.612406925Z, `BR-20261203-5ybq` and `BR-20261203-6c5x`. `check citations` stayed at 5 lines. What follows is the draft as it was agreed.

Draft, 2026-12-03, of one decision: `BR-20261203-f00j: A record cites only its own category and the categories its category points to` and `BR-20261203-0zhs: No chain of citations leads back to the record it starts from` say "cites, uses, calls, imports or belongs to" (and "citations, uses, calls, imports and belongings"), and now that `UL-20261203-40yg: Edge` stands, each takes a successor that says "edge" in place of that list, with a USES edge to `Edge`. Nothing here stands: the records are in `br-edge-wording.json`, proposed and accepted only on a throwaway store. `br-edge-wording-generator.py` wrote them from the standing store of 2026-12-03 (it reads both rules with `recs-db --json show` and takes the form reader `parts.py` from `../ul-four-terms/`).

## Reading guide

- `br-edge-wording.json`: 2 records, both business rules: `BR-20261203-5ybq` succeeds `BR-20261203-f00j`, `BR-20261203-6c5x` succeeds `BR-20261203-0zhs`.
- This file: what is open, the successors and why, the invalidated sentences with their replacements, the candidate words and titles, where the plan cites the two rules, and the dry run.

## Open

One question stops this draft: the JSON is drafted under option (a) below, which keeps the rules' substance, and the generator writes option (b) with `OPTION = 'b'`.

No use case holds the situation. It is the write rule check of a proposal, `UC-20261203-y3pe §6b1: Create a proposal`, and its business rules do not yet list either rule:
- §6b1: the agent tells the record keeper each rule that refused the proposal and what it found

`UL-20261203-40yg: Edge` reads:
```
A link the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it links to.
```

`BR-20261203-f00j: A record cites only its own category and the categories its category points to` lists the edges it governs: "cites, uses, calls, imports or belongs to". `BR-20261203-0zhs §1: No chain of citations leads back to the record it starts from` treats a record and the record its successor supersedes as one:
- §1: a successor of "The date format" that cites "The loan export", which cites "The date format", "would lead back to itself"

The situation: an edge from a record to a record it supersedes is an edge, and neither rule names it today. Writing "edge" alone brings it into both rules.

In the store, 16 such edges join records of two categories: 9 use cases supersede features, 1 use case supersedes a user workflow, 4 business rules supersede features, and 2 bounded contexts supersede terms. `rework.org` has a dissolved feature superseded by records of other kinds.

The one where a business rule takes over a feature
The feature "A borrower can renew a loan" stands.

Under (a), an edge to a record a record supersedes stays outside both rules:
1. Ola proposes the business rule "A reserved book is not renewed", which supersedes "A borrower can renew a loan".
2. The recs files take the proposal.

Under (b), every edge is inside both rules:
1. Ola proposes the business rule "A reserved book is not renewed", which supersedes "A borrower can renew a loan".
2. The recs files refuse the proposal: a business rule points to no feature, and "A reserved book is not renewed" reaches "A borrower can renew a loan" in one edge, which the no-loop rule reads, as its §1 does, as the rule leading back to itself.

Question: at step 2, does the edge from a record to a record it supersedes come under the direction rule and the no-loop rule?

Under (b), every successor breaks the no-loop rule as `BR-20261203-0zhs §1` reads a loop, and plan Task 24 checks it that way. Read with a record as one record and no more, no loop in the store runs through an edge to a superseded record (queried on the throwaway store).

Also open (one line each; not framed):
- `UC-20261203-y3pe: Create a proposal` §6b1 does not list the direction and no-loop rules among the write rules that refuse a proposal; the record keeper's decision of today that the service refuses such a proposal would reach that use case in a change of its own.
- `ADR-20261203-2nmq: Migrate the records once: renumber each record and bring its citations into the categories each category points to in place, and write a node for each past proposal at its own versions` says "citations, uses, calls, imports and belongings" twice; it stays true, and rewording it is a change of its own.
- The two rules' examples say "successor", "proposes" and "stand" without a USES edge to `UL-20261015-5wrg: Successor`, `UL-20261202-za86: Proposal` or `UL-20261015-b7wy: Standing record`; the successors carry the edges as they stand, with `Edge` added (and `Superseded` under option (a)).

## The successors

Each keeps its examples and every edge of the record it supersedes, and changes only its rule line and its title.

| Superseded | Successor | Why |
|---|---|---|
| BR-20261203-f00j A record cites only its own category and the categories its category points to | BR-20261203-5ybq | The rule line says "edge"; USES `Edge`, and `Superseded` under (a) |
| BR-20261203-0zhs No chain of citations leads back to the record it starts from | BR-20261203-6c5x | The rule line says "edge"; USES `Edge`, and `Superseded` under (a) |

No other record takes a successor. The walk of the effect graph, 2026-12-03:
- `recs-db cited-by` of each rule, with and without `--all`, gives nothing: no record cites, uses, calls or imports either.
- Each rule cites only terms (`Record`, `Category`, `Citation`, `Term`; `Record`, `Citation`), and a term cites no business rule, so neither rule lies on a loop, nor does either successor.
- A search of every record's text for the two identifiers, "calls, imports", "imports or belongs", "chain of citations", "direction" and "loop" finds, besides the two rules, `ADR-20261203-2nmq` (and its superseded predecessors), whose sentences stay true (Also open), and three `Agent` terms, whose "direction" is the record keeper's ("at the record keeper's direction").
- Edges of both successors: business rule to term only, which the direction table allows (a business rule points to terms).

## Invalidated sentences

Under (a), in `BR-20261203-5ybq`:
```
Rule: A record cites, uses, calls, imports or belongs to only a record of its own category or of a category its category points to:
```
becomes
```
Rule: A record has an edge only to a record it supersedes, a record of its own category, or a record of a category its category points to:
```
and the rest of the rule line (the categories each category points to) is kept word for word.

In `BR-20261203-6c5x`:
```
Rule: No record cites, uses, calls, imports or belongs to a record from which a chain of citations, uses, calls, imports and belongings leads back to it.
```
becomes
```
Rule: Leaving out each edge from a record to a record it supersedes, no record has an edge to a record from which a chain of edges leads back to it.
```

Under (b), the replacements are instead:
```
Rule: A record has an edge only to a record of its own category or of a category its category points to:
```
```
Rule: No record has an edge to a record from which a chain of edges leads back to it.
```

No sentence of another record is invalidated under (a): the rules govern the same edges as before. Under (b), the 16 standing edges named in Open break the direction rule, and `rework.org`'s dissolution of features into records of other kinds would be refused.

## Candidate words and titles awaiting agreement

None is written into a standing record before the record keeper agrees to it.
- Title of `BR-20261203-5ybq`, candidate: "A record has edges only to its own category and the categories its category points to". The alternative is to keep "A record cites only its own category and the categories its category points to", whose "cites" is narrower than the rule.
- Title of `BR-20261203-6c5x`, candidate: "No chain of edges leads back to the record it starts from". The alternative is to keep "No chain of citations leads back to the record it starts from".
- The rule lines above, under whichever option is chosen; under (a), the phrases "a record it supersedes" and "Leaving out each edge from a record to a record it supersedes".
- "Edge" is the agreed term, swept in, not a candidate.

## Where the plan cites the two rules (not edited)

`rework-material/plans/proposal-node-service.md`, by identifier and title:
- line 92 (by title) and line 100 ("Also open": the rewording is a change of its own);
- lines 1599–1600, Part 3, the count of edges and loops that break each rule;
- Task 23, lines 2111 (heading), 2113 (Records), 2116–2117 and 2125 (file and rule names from the title), 2191 (citation line), 2198–2202 (commit message);
- Task 24, lines 2209 (heading), 2211 (Records), 2214–2215 and 2223 (file and rule names), 2280 (citation line), 2287–2291 (commit message);
- Task 38, lines 3688 (citation lines above the table and the loop check) and 3707 (commit message);
- Task 41, line 3789 (Records).

The Cypher of Task 23 checks `CITES`, `USES`, `CALLS`, `IMPORTS` and `BELONGS_TO` only, and Task 24's chain likewise, with a `SUPERSEDES` edge read as leading back: that is option (a). Where a title changes, the file names, rule names and citation lines of Tasks 23–24 change with it.

## Dry run

Run 2026-12-04 00:54 UTC (2026-12-03 local) on a fresh throwaway store in the session's scratchpad; the standing store (port 4790) was only read, and afterwards held neither new record (`recs-db show BR-20261203-5ybq`: "no record").
- **Store and service:** loaded from `docs/` with `mix recs.load_org` ("no refusals"), served on 4797 against Bolt 17697.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW) and `check citations` (5 lines, byte for byte) then matched the standing store's.

```
== check form
The change would be applied; nothing was written.
exit 0
== propose
Applied at 2026-12-04T00:54:12.629690575Z
exit 0
== accept
Applied at 2026-12-04T00:54:12.818231046Z
exit 0
== check citations after: exit 1 (5 lines)
identical
== projection BR (the change's lines)
BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to
BR-20261203-6c5x: No chain of edges leads back to the record it starts from
== lineage
Superseded by:
  BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to (Accepted)
Superseded by:
  BR-20261203-6c5x: No chain of edges leads back to the record it starts from (Accepted)
```

`check citations` stayed at 5 lines, before and after: nothing cited either rule, so nothing was left citing a superseded one. The evidence for the question, read on the same store: 16 `SUPERSEDES` edges join two categories (UC>F 9, UC>UW 1, BR>F 4, BC>UL 2), and no chain over every kind of edge leads from a superseded record back to its successor. The service was stopped by its pid.
