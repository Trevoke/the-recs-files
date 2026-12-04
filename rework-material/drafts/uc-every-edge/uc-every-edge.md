# Proposal: what rests on a superseded or retired record is every record with an edge to it but a supersede edge (accepted)

Accepted (record keeper, 2026-12-04) into the records database: proposed at version 2026-12-04T17:44:06.343165439Z, accepted at version 2026-12-04T17:44:06.600929768Z, the 9 records of `uc-every-edge.json`. `check citations` stayed at 5 lines. What follows is the draft as it was agreed.

Draft, 2026-12-04, of one decision (record keeper, 2026-12-04, `rework.org`, commit e0b930a): "What rests on a superseded or retired record is every record with an edge to it but a supersede edge: a call, an import or a term's bounded context counts as a citation or a use does. Each such record is examined while the proposal's effects are explored, and takes a successor, if only to update the edge; `Agree to a proposal` §6, `Review a proposal` §3a1 and `Find the sentences a proposal invalidates` §1 take successors saying so."

Two further agreements shape this draft:
- **A successor for every record with an edge (2026-12-04).** Each such record takes a successor even where the proposal invalidates no sentence in it. The record keeper's words: "if you supersede a use case B that is being used by another use case A, then you have to have a successor to use case A, if only to update the link. What you do have to do absolutely is examine use case A to determine whether it needs to be changed more substantially or not (this should be done as part of the proposal when we explore the potential impact of the update)". This is a consequence of the decision, so it belongs in this proposal.
- **The operation lives once, in the subfunction (2026-12-04).** The record keeper agreed that `UC-20261203-zmam: Find the sentences a proposal invalidates` takes a successor titled "Find what a proposal changes" (level Subfunction), carrying the whole operation: the walk over every edge but supersede, the examination, the invalidated sentences and their replacements, and the successors. The use cases that call it say only that they call it.
- **No successor for a retired record, and the replies (2026-12-04, `rework.org`, commit 5c3888a).** "A record the proposal retires takes no successor: `Find what a proposal changes` drafts none for it. The two replies that show a missing successor and a proposal cover a successor whose only change is its edge, in the same proposal."

Nothing here stands: the records are in `uc-every-edge.json`, proposed and accepted only on a throwaway store. `uc-every-edge-generator.py` wrote them from the standing store of 2026-12-04 (`recs-db --json show` of each use case), with the form reader `parts.py` from `../ul-four-terms/`. `recs-db check form` of the JSON against the standing store (port 4790) passes: "The change would be applied; nothing was written."

## Reading guide

- `uc-every-edge.json`: 9 records, each the successor of one standing record. Seven are use cases: the subfunction, five use cases reworded around it, and one repointed. Two are user interface records: the reply for a missing successor and the reply that shows a proposal.
- This file: what is open, the successors and why, the invalidated sentences with their replacements, the candidate words, where the plan reads cites and uses only, and the dry run.

## Open

Nothing stops this draft. The wording below under Candidate words awaits agreement.

How the decision is carried, in the records' own terms:
- **The examination:** `Find what a proposal changes` §4 examines each record given at §1 and kept at §3. Following the record keeper's line on the effect graph (`rework.org`, 2026-12-03), it "follows on past a record that needs no change of its own".
- **The update of the edge, and the retired record:** §7 says it, and leaves out each record the proposal retires ("updating that edge at the least"). `BR-20261203-5x6q §4, §5, §6: A proposal's records rest only on standing records and on one another` already refuses to accept a proposal whose record keeps an edge to a record that no longer stands.

Also open (one line each; not framed):
- `ADR-20261203-y5p4 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` says "a proposal's records cite and use only standing records and one another". The record keeper has decided (2026-12-04) that it takes a successor saying "have edges only to", in a proposal of its own after this one.
- `UW-20261014-wewg: Supersede a record` (success guarantee, §5), `UW-20261014-zb7e: Retire a record` (success guarantee, §2, §5) and `F-20261027-v2mt §1, §3, §6: A sweep repoints or removes citations, and leaves plans as written` say "every citation of" the record. They are still true of the file-based records they were written for, which hold no calls or imports, and narrower than the decision.
- The paragraph of `The reply that shows a proposal` for a proposal shown again after a revision names only a successor added for an invalidated sentence, not one added only to update an edge. It stays true, and is narrower.
- `Agree to a proposal §6` read as written lists the agreed proposal's own successors among the standing records with an edge to what it superseded (a supersede edge). The successor keeps that, as the old wording did ("supersedes"); the plan's Also open already notes it.

## The successors

| Superseded | Successor | Why |
|---|---|---|
| UC-20261203-zmam Find the sentences a proposal invalidates | UC-20261204-bmvj Find what a proposal changes | The decision and the agreed shape. New title. 1 walks every edge but supersede (USES `Edge` in place of `Citation`). New 4 examines and follows on (USES `Agent`, `Record`, `Edge`). Old 4 and 5 become 5 and 6, and 4a becomes 5a, which now continues at 7. New 7 drafts the successors (USES `Agent`, `Successor`, `Record`, `Edge`, `Proposal`, `Superseded`, `Retired`, `Invalidated sentence`). The Business rules line moves from 4 to 5. |
| UC-20261203-sk57 Create a proposal | UC-20261204-9g0x | 5 calls the subfunction by its new title. 6 proposes "each successor drafted at 5" (drops its USES `Invalidated sentence`). The success guarantee says "each record it changes". |
| UC-20261203-g2mb Revise a proposal | UC-20261204-xg7w | As Create: 3 calls the subfunction by its new title; 4 revises "with each successor drafted at 3" (drops its USES `Invalidated sentence`); the success guarantee says "each record they change". Repointed: 4a2 calls `Validate a proposal against the standing records`' successor. |
| UC-20261203-ym03 Validate a proposal against the standing records | UC-20261204-hwtm | 2 calls the subfunction by its new title and validates that the proposal holds each successor drafted (drops its USES `Invalidated sentence`). One extension: 2a, a drafted successor missing from the proposal (USES `Successor`, `Proposal` in place of `Invalidated sentence`); 2a1 names the record and each sentence invalidated in it, and cites `UI-20261204-2fg0`, the successor of `UI-20261203-kqgc`. |
| UC-20261203-k2yq Review a proposal | UC-20261204-esee | The decision: 3a1 calls the subfunction in place of describing the walk (CALLS it, USES `Agent`, `Proposal`; drops `Record`, `Citation`). 3a2 stays. Repointed: 2 calls `Validate a proposal against the standing records`' successor, 4 `Agree to a proposal`'s, 4a `Revise a proposal`'s; 3 cites `The reply that shows a proposal`'s. |
| UC-20261203-1g6y Agree to a proposal | UC-20261204-fbfk | The decision: 6 and 6a say "has, or holds a record that has, an edge to", a report after agreement, not a call. 6 trades its USES edge to `UL-20261015-aycy: Citation` for one to `UL-20261203-40yg: Edge`; 6a adds one to `Edge`. Repointed: 4 calls `Validate a proposal against the standing records`' successor; 3a, 4a1, 5b2 and 5c3 call `Revise a proposal`'s; 2 cites `The reply that shows a proposal`'s. |
| UI-20261203-kqgc The reply that tells the record keeper an invalidated sentence has no successor | UI-20261204-2fg0 The reply that tells the record keeper a record the proposal changes has no successor (candidate) | The decision: a second case, a record the proposal changes only through its edge, with its wording and an example; the first case and its example stay. New title. USES `Edge` and `Successor` added. |
| UI-20261203-2qxr The reply that shows a proposal | UI-20261204-p45q | The decision: one line gives each successor whose only change is its edge; the first example becomes three records, with such a successor. USES `Edge` added. |
| UC-20261203-hf59 Change the standing records | UC-20261204-pabt | Repointed: 1, 2 and 2b1 call the successors of `Create a proposal`, `Review a proposal` and `Agree to a proposal`. Its text is unchanged: the one record here that takes a successor "if only to update the edge". |

Each keeps its title (but the subfunction and the missing-successor reply), its fields (but the two success guarantees), its parts and every other edge of the record it supersedes.

Validate keeps one extension: once 2 validates against the subfunction's successors, a missing successor is one case, whether or not its record holds an invalidated sentence. 2a1 names the sentences where there are any.

The walk of the effect graph, 2026-12-04, on the standing store, with `recs-db cited-by ID --all` (only standing citers listed; the rest are superseded):
- `Find the sentences a proposal invalidates` is called by `Create a proposal` (5), `Revise a proposal` (3) and `Validate a proposal against the standing records` (2). All three name it by title in their text, so the new title reaches each. No other standing record's text names it ("finds the sentences", "Find the sentences", searched over all 134 standing records). After this draft, `Review a proposal` (3a1) calls it too.
- `Validate a proposal against the standing records` is called by `Agree to a proposal` (4), `Review a proposal` (2) and `Revise a proposal` (4a2).
- `Revise a proposal` is called by `Agree to a proposal` (3a, 4a1, 5b2, 5c3) and `Review a proposal` (4a).
- `Agree to a proposal` is called by `Review a proposal` (4) and `Change the standing records` (2b1).
- `Review a proposal` and `Create a proposal` are called by `Change the standing records` (2, 1).
- `Change the standing records` is a summary use case nothing calls; the walk ends there.
- `UI-20261203-kqgc` is cited by `Validate a proposal against the standing records` (2a1) alone; `UI-20261203-2qxr` by `Agree to a proposal` (2) and `Review a proposal` (3) alone. All are in the set, so the two replies add no record to the walk.
- No other record has an edge to any of the nine. No proposed record is open (`projection UC --proposed`, `BR`, `UL`: none).
- A search of every standing record's text (134 records, Cypher over each record's latest status) for "cites or uses", "cite and use", "cites, uses", "supersedes or retires", "superseded or retired", "rests on", "second-order", "needs attention", "cited by", "records that cite" and "successor … invalidat" finds, besides these records, only the records under Also open and sentences about other matters.

Direction and loops (queried on the throwaway store after acceptance):
- The use cases' edges go to UC (CALLS, SUPERSEDES), ADR, BR, IO, UI (CITES) and UL (USES), all categories a use case points to.
- The two replies' edges go to IO (CITES), UL (USES) and UI (SUPERSEDES), all categories a user interface record points to.
- No chain of edges from any of the nine leads back to it.

## Invalidated sentences

### `UC-20261204-bmvj` (Find what a proposal changes; was Find the sentences a proposal invalidates)

The title:
```
Find the sentences a proposal invalidates
```
becomes
```
Find what a proposal changes
```

Main success scenario:
```
1. The recs files give the agent each record that cites or uses a record the proposal supersedes or retires, and each record that cites or uses those.
2. The recs files give the agent a list of standing records found to be related to the proposal.
3. The agent vets that list, keeping each record that bears on the proposal.
4. The agent finds each sentence in the records given and kept that the proposal invalidates.
5. The agent drafts the wording that replaces each invalidated sentence.
```
becomes
```
1. Leaving out each edge from a record to a record it supersedes, the recs files give the agent each record that has an edge to a record the proposal supersedes or retires, and each record that has an edge to those.
2. The recs files give the agent a list of standing records found to be related to the proposal.
3. The agent vets that list, keeping each record that bears on the proposal.
4. The agent examines each record given and kept, and follows the edges on past a record that needs no change of its own.
5. The agent finds each sentence in the records examined that the proposal invalidates.
6. The agent drafts the wording that replaces each invalidated sentence.
7. Leaving out each edge from a record to a record it supersedes, and each record the proposal retires, the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least, and for each record that holds an invalidated sentence.
```
(2, 3 and the replacement wording, now 6, are unchanged.)

Extensions:
```
4a. The proposal invalidates no sentence: the use case succeeds.
```
becomes
```
5a. The proposal invalidates no sentence: continue at 7.
```

Business rules: `- 4: ` becomes `- 5: `, the rule as it was.

### `UC-20261204-9g0x` (Create a proposal)

Success guarantee:
```
The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates.
```
becomes
```
The proposal is made: the record proposed, with a successor proposed for each record it changes.
```

Main success scenario:
```
5. The agent _finds the sentences the proposal invalidates_.
6. The agent proposes the record, with a successor for each record that holds an invalidated sentence.
```
becomes
```
5. The agent _finds what the proposal changes_.
6. The agent proposes the record, with each successor drafted at 5.
```

### `UC-20261204-xg7w` (Revise a proposal)

Success guarantee:
```
The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate.
```
becomes
```
The proposal holds the revised records, with a successor proposed for each record they change.
```

Main success scenario:
```
3. The agent _finds the sentences the proposal now invalidates_.
4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence.
```
becomes
```
3. The agent _finds what the proposal now changes_.
4. The agent revises the proposal, with each successor drafted at 3.
```

### `UC-20261204-hwtm` (Validate a proposal against the standing records)

Main success scenario:
```
2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one.
```
becomes
```
2. The agent _finds what the proposal changes_, validating that the proposal holds each successor drafted.
```

Extensions:
```
2a. A sentence the proposal invalidates has no successor in it:
    2a1. The agent names the invalidated sentence and the record that holds it; the use case fails.
```
becomes
```
2a. A successor drafted at 2 is not in the proposal:
    2a1. The agent names the record it would succeed, and each sentence the proposal invalidates in that record; the use case fails.
```

### `UC-20261204-esee` (Review a proposal)

Extensions:
```
    3a1. The recs files give the agent each record that cites or uses it, and each record that cites or uses those.
```
becomes
```
    3a1. The agent _finds what the proposal changes_.
```

### `UC-20261204-fbfk` (Agree to a proposal)

Main success scenario:
```
6. The recs files give the agent each standing record and each open proposal that cites, uses, supersedes or retires a record the proposal superseded or retired.
```
becomes
```
6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.
```

Extensions:
```
6a. Nothing cites, uses, supersedes or retires a record the proposal superseded or retired: the use case succeeds.
```
becomes
```
6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.
```
("has an edge" keeps the supersede edge in 6 and 6a, as "supersedes" did, and a proposal's edge to a record it would retire, as "retires" did. "holds a record that has" carries what an open proposal's records cite, use, call, import or supersede.)

### `UI-20261204-2fg0` (The reply that tells the record keeper a record the proposal changes has no successor; was The reply that tells the record keeper an invalidated sentence has no successor)

The title:
```
The reply that tells the record keeper an invalidated sentence has no successor
```
becomes
```
The reply that tells the record keeper a record the proposal changes has no successor
```

After the first paragraph, which stays, a new paragraph:
```
Where the proposal changes the record only through its edge, the reply names the record the proposal supersedes or retires and the record whose edge links to it, each by its record name, and the edge by its kind. Say 'This proposal [supersedes or retires] [record name of the record it supersedes or retires], and holds no successor for [record name of the record whose edge links to it], which [cites, uses, calls, imports or belongs to] it.', then 'Revise the proposal to add a successor that updates the edge.'
```
and, after the example, which stays, a second example:
```
Example, where the proposal changes the record only through its edge:

    This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it.
    Revise the proposal to add a successor that updates the edge.
```

### `UI-20261204-p45q` (The reply that shows a proposal)

After the line for a change that invalidates no sentence, a new line:
```
- then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'
```

The first example:
```
Example, for a proposal of two records, one of them a successor for an invalidated sentence:

    This change proposes two records.

    `EX-10: A withdrawn book names why it was withdrawn` (candidate)
    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)
```
becomes
```
Example, for a proposal of three records, one of them a successor for an invalidated sentence and one a successor whose only change is its edge:

    This change proposes three records.

    `EX-10: A withdrawn book names why it was withdrawn` (candidate)
    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)
    `EX-15: Withdraw a book`
```
and, after its invalidated sentence and before "Agree, revise, defer or abandon?", a new line:
```
    `EX-15: Withdraw a book` changes only its edge to `EX-12: The reply that tells a librarian a book is no longer on the shelf`.
```
(`EX-15: Withdraw a book` keeps its title, so it carries no "(candidate)".)

No other sentence is invalidated. `Change the standing records` changes no sentence.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it. "Edge" is the agreed term, and "Find what a proposal changes" the agreed title; neither is a candidate.
- **"Leaving out each edge from a record to a record it supersedes"**, opening Find 1 and 7. It is the phrase `BR-20261203-5x6q` and `BR-20261203-6c5x: No chain of edges leads back to the record it starts from` stand with.
- **Find 4:** "examines each record given and kept, and follows the edges on past a record that needs no change of its own". The last words are from `rework.org`'s effect-graph line.
- **Find 5:** "in the records examined", over "given and kept".
- **Find 7:** "Leaving out … each record the proposal retires", covering both halves, over "other than one the proposal retires" after "each record", which would read on the first half alone; and "drafts a successor for each record that has an edge to …, updating that edge at the least, and for each record that holds an invalidated sentence". "at the least" stands for the record keeper's "if only to update the link".
- **Find 5a:** "continue at 7". The alternative leaves 5a out, since 6 has nothing to draft where nothing is invalidated.
- **Callers:** "each successor drafted at 5" (Create 6), "at 3" (Revise 4), "each successor drafted" (Validate 2), and "A successor drafted at 2 is not in the proposal" (Validate 2a). These cite the step that calls the subfunction, as `continue at 3` does elsewhere.
- **The success guarantees:** "each record it changes" (Create) and "each record they change" (Revise), read from the agreed title "what a proposal changes". The alternative restates the two kinds of record, which the record keeper asked to keep in the subfunction alone.
- **Validate 2a1:** "names the record it would succeed, and each sentence the proposal invalidates in that record".
- **The missing-successor reply:** its title "The reply that tells the record keeper a record the proposal changes has no successor"; the edge-only case's wording ("This proposal [supersedes or retires] …, and holds no successor for …, which [cites, uses, calls, imports or belongs to] it.", "Revise the proposal to add a successor that updates the edge."); its example's records `EX-6: Renew a loan` and `EX-7: Pay a fine`.
- **The reply that shows a proposal:** "[record name of the successor] changes only its edge to [record name …]"; the example's `EX-15: Withdraw a book`.
- **Agree 6 and 6a:** "has, or holds a record that has, an edge to". The alternative, "each record of an open proposal", gives the agent records rather than the proposals the plan's Task 25 answers.

## Where the plan reads cites and uses only (not edited)

`rework-material/plans/proposal-node-service.md`:
- **Task 25** (lines 2322-2441), "An agreement answers what now needs attention":
  - The Records line (2324) cites `UC-20261203-1g6y §6, §6a` and quotes `rework.org` 2026-12-02 ("link to", which already reaches every edge).
  - The code already walks every edge: `cited_by/2` with `@citing` (CITES, USES, CALLS, IMPORTS, BELONGS_TO), the open-proposal walk `type(e) IN $rels OR type(e) = 'SUPERSEDES'`, and RETIRES.
  - The three tests make only CITES edges; none makes a call, an import or a term's bounded context.
  - The citation line above `attention/2` (2427) and the commit message (2438-2439, "cites, uses, supersedes or retires") read the old wording.
- **Task 30** (around 2863-2870): recs-db prints each record's edge as `String.downcase(rel)`, so a term's bounded context prints "belongs_to it". The test (2807-2818) checks only "cites it".
- **`check citations`:** the service already reads every edge but supersede (`Reads.check_citations/2`, `@citing`). recs-db's usage line (`recs_db/lib/recs_db/cli.ex` line 22) says "standing records that cite one no longer standing", which is narrower. The plan's counts at 3837 and 3949 (5 lines) stay true: this draft leaves `check citations` at 5 lines.
- **Review and blast radius:** no task builds `Find what a proposal changes` §1 or the second hop. `Reads.cited_by/3` (all five edge kinds, one hop) is the read it would use. `Review a proposal` 3a1 now calls the subfunction, so one read serves both.
- **Validation:** the plan builds no check of `Validate a proposal against the standing records` §2 or §2a (validation is the agent's). The Tasks that cite `Create a proposal §6` (706, 3071) and `Revise a proposal §4` (1181, 1285, 3133) build the write, which the reworded steps do not change.
- **Records lines to repoint to the successors once this is accepted:**
  - 55-56 (all five user goals and the summary);
  - `Create a proposal §6`: 706, 3071;
  - `Agree to a proposal §5`: 957, 1085;
  - `Revise a proposal`: 1181, 1285, 1296, 1878, 3133, 3152;
  - `Agree to a proposal §5c, §5c1, §5c2`: 1949;
  - `Agree to a proposal`: 2324, 2427, 2438, 2780, 2793, 2887;
  - `Review a proposal`: 2446, 2954, 3024, 3160;
  - `Validate a proposal against the standing records §1a1`: 2599.
- The plan names `Find the sentences a proposal invalidates` nowhere.
- The two replies: the plan names `UI-20261203-kqgc` nowhere. It cites `UI-20261203-2qxr: The reply that shows a proposal` at line 64 (the UI records the refusal rows must fill), line 135 and lines 3160 and 3194 (the path of the review file). Each is repointed to `UI-20261204-p45q` once this is accepted. No task builds the reply's new line for a successor whose only change is its edge.
- Also open line 96 (the agreed proposal's own successors in §6) stays true of the successor.

## Dry run

Run 2026-12-04, after the redraw, on a fresh throwaway store in the session's scratchpad. The standing store (port 4790) was only read.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). Served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`. Each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`.
- **Replay:** in order, each proposed and accepted (`accept ${=ids}`), each exit 0:
  - `ul-abandoned.json`, change 1, change 2;
  - `ADR-20261015-p3cx` retired with change 3's reason (exit 0);
  - `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`.

  Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (5 lines, byte for byte) then matched the standing store's.
- **This draft (9 records):** `check form` against the standing store (4790) exit 0; on the throwaway store, `check form` exit 0, propose exit 0, accept exit 0.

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
UC-20261204-bmvj: Find what a proposal changes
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
UC-20261204-esee: Review a proposal, at 3a1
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
-- UI-20261204-2fg0
UC-20261204-hwtm: Validate a proposal against the standing records, at 2a1
-- UI-20261204-p45q
UC-20261204-esee: Review a proposal, at 3
UC-20261204-fbfk: Agree to a proposal, at 2
== projection UI
UI-20261203-0r5b: The reply that tells the record keeper why a write rule refused a change
UI-20261203-4prr: The reply that tells the record keeper a record no longer stands
UI-20261203-nv78: The reply that tells the record keeper the proposal is already accepted or abandoned
UI-20261204-2fg0: The reply that tells the record keeper a record the proposal changes has no successor
UI-20261204-p45q: The reply that shows a proposal
== each superseded record: no standing record cites, uses or calls it
== loops from the nine: []
== kinds pointed to: from UC, UC (CALLS, SUPERSEDES), ADR, BR, IO, UI (CITES), UL (USES); from UI, IO (CITES), UL (USES), UI (SUPERSEDES)
```

The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.
