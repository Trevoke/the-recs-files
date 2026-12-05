# Proposal: the term Lineage (withdrawn)


Withdrawn, 2026-12-05: the record keeper decided there is no lineage; an edge is moved to the successor when its record is superseded (rework.org line 60, 2026-12-05).
Draft, 2026-12-04, of one term (record keeper, 2026-12-04, `rework.org` line 60): "An edge points at a record's lineage, not at one version of it ... "Lineage" is not yet a term: the word is a candidate, with the others the drafts need. ... the term goes first, in a proposal of its own". The analysis it rests on is `../edge-lineage/analysis.md` (proposed split, 1).

Nothing here stands: the record is in `ul-lineage.json`, proposed and accepted only on a throwaway store (the dry run is in `../edge-lineage/edge-lineage.md`, where this proposal is replayed before the decision that uses it). `ul-lineage-generator.py` wrote it, checking that its identifier is unused in the standing store and that each record it has an edge to stands. `recs-db check form` of the JSON against the standing store (port 4790) passes: "The change would be applied; nothing was written."

## The term

### `UL-20261204-ftxh: Lineage` (candidate), in `BC-20261202-rngh: Record management`

```org
A record, each successor that replaces it, and each successor of those in turn.
```

Edges: belongs_to `BC-20261202-rngh: Record management`; uses `UL-20261015-0twc: Record`; uses `UL-20261015-5wrg: Successor`.

- **The word** is a candidate, not yet agreed (rework.org line 60). Agreeing to this proposal agrees to it.
- **Forward only.** A record's lineage is the record and what replaces it, never what it replaced: an edge reads the record that stands in the lineage of the record it names, so the lineage has to run from that record onwards. A record that replaces two (a merge) is in the lineage of each; two records that each replace one (a split) are both in its lineage; a lineage that ends in a retired record has no record standing in it.
- **Placement.** Record management, beside `UL-20261015-5wrg: Successor`, `UL-20261015-sc9n: Superseded` and `UL-20261203-40yg: Edge`: a lineage is made by superseding, which is a record change, and it is what an edge reads through.

### Checked against the words the taxonomy owns

| Term | Its definition | How Lineage sits beside it |
|---|---|---|
| `UL-20261015-5wrg: Successor` | "A record that replaces one or more superseded records." | Lineage is built from it, in its own word "replaces"; a successor is one record, a lineage the record and every successor after it. |
| `UL-20261015-sc9n: Superseded` | "The status of a withdrawn record that one or more successors replace. Its text stands as written." | A status of one record; every record of a lineage but its last ones is superseded. |
| `UL-20261015-agvt: Withdrawn` | "An accepted record that no longer holds." | A lineage holds withdrawn records and, unless it ends in a retirement, standing ones. |
| `UL-20261015-b7wy: Standing record` | "An accepted record that is not withdrawn." | "The record that stands in a lineage" is a standing record of it; none where the lineage ends in a retired record, two or more after a split. |
| `UL-20261202-vjda: Version` | "The time a record change is written, shared by every record and status change in it." | A time, not a record. Lineage keeps "version" from being used for one record of a lineage, as the analysis asks. |

`BR-20261202-04tp: Defined words are not offered as candidates`: no standing term defines "lineage". `BR-20261128-qmrt: A concept goes by one term`: no standing term names a record with its successors.

## Invalidated sentences

Rule, written before reading the hits: a sentence is invalidated where it uses "lineage", or a synonym for a record and its successors ("chain of successors", "history of a record", "predecessors"), in a sense other than the definition; a sentence about the history of the store or of git stands.

Searched the 134 standing records (`--json show` of every projection on 4790) for "lineage", "line of", "predecessor", "ancest", "descend", "chain of succ", "history":

| Hit | Verdict |
|---|---|
| "lineage" | No hit in any standing record. |
| "history" in `ADR-20261203-m6dh`, `ADR-20261203-r04a`, `ADR-20261203-t91j`, `ADR-20261203-w8q6`, `ADR-20261029-cfj8` | Stand: the history of the store or of git, not a record and its successors. |
| "record history" in `BR-20261202-04tp` and `BR-20261202-fmxy` | Stand: a made-up candidate word in an example. |
| "history" in `UW-20261015-nqdn` step 2 | Stands: a project's git history. |

This proposal invalidates no sentence and gives no record a successor. Under the decision it comes before (records with an edge to a superseded record are examined, and take a successor only for a change of their own), adding a term gives nothing else a successor either: no standing record's text uses the word, so none takes a USES edge to it.

## Outside the records (not this proposal's; listed for a sweep at the record keeper's direction)

`recs-db lineage ID` walks both ways: it prints what the record supersedes and what supersedes it. `AGENTS.md` ("Traverses the `:SUPERSEDES` DAG backwards to reveal predecessor history") and the `recs-*` skills' tool line ("`lineage ID` gives what it supersedes") describe it as walking backwards. Under the term, a record's lineage runs forwards only, so the command's name and those sentences say "lineage" for more than the term means (the command) or for the other direction (the sentences). `tools/recs_relate.py`, `service/lib/recs_service/reads.ex` and `web.ex` name the read `lineage` too.

## Candidate words awaiting agreement

- **Lineage** (`UL-20261204-ftxh`), defined "A record, each successor that replaces it, and each successor of those in turn." Over "line of succession", which names an order rather than the records, and "history", which the records already use for the store's history.
