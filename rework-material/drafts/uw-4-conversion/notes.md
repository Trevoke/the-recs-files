# How UW-4: Rename a term was converted (draft, unassisted)

Nothing here stands. `proposal.org` passes `./recs-db check form` ("The change would be applied; nothing was written."), run from `recs_db/` against the service on 4790 on 2026-12-07. Records were read through `recs-db` (`show`, `cites`, `cited-by`, `lineage`, `projection`, `search`, `proposals`); `docs/` was not read for records. The draft follows the record keeper's answers to Q1 and its first Also-open item (`rework.org`, 2026-12-07, under the UW-4 bullets).

## What the draft proposes

| Handle | Kind | Title | Supersedes / retires |
|---|---|---|---|
| retirement (source record `UW-4`) | — | — | retires `UW-4: Rename a term` |
| `?br-spelling` | BR | No two terms of one bounded context are spelled alike | none |
| `?br-63` | BR | Words their bounded context already has are not offered as candidates | `BR-63: Defined words are not offered as candidates` |
| `?uc-draft` | UC, subfunction | Draft a record in its category's form | `UC-90: Draft a record in its category's form` |
| `?uc-send` | UC, subfunction | Send a proposal | `UC-99: Send a proposal` |
| `?uc-agree` | UC, user goal | Agree to a proposal | `UC-98: Agree to a proposal` |

Moves of edges (from `cited-by`): the calls of `Draft a record in its category's form` from `UC-93 §4: Create a proposal`, `UC-96 §3, §3a1: Supersede an accepted record` and `UC-97 §2: Revise a proposal`; of `Send a proposal` from `UC-93 §6: Create a proposal`, `UC-95 §5: Retire an accepted record`, `UC-96 §5: Supersede an accepted record` and `UC-97 §4: Revise a proposal`; of `Agree to a proposal` from `UC-88 §2b1: Change the standing records` and `UC-92 §4: Review a proposal`. `UW-4: Rename a term` has no edges in or out, so its retirement moves nothing.

The three successors carry their records' text and edges as they stand (copied from `show` by a script, the citations of records other than terms written bare, as the bracketing pass writes them), with only these changes:
- `?uc-draft`: extension 2c, "The record is a term spelled like another term of its bounded context": 2c1 the agent names that term to the record keeper and offers candidate words, 2c2 the record keeper agrees to one, back to 2; its Business rules line cites `?br-spelling`, `?br-63` (in place of `BR-63: Defined words are not offered as candidates`, at 2a1 too) and `BR-62: A concept goes by one term` at 2c1, `BR-64: New terms wait for the record keeper's agreement` at 2c2.
- `?uc-send`: `?br-spelling` and `BR-75: A term belongs to one bounded context` added to the write rules at 2b1.
- `?uc-agree`: `?br-spelling` added to the write rules at 5b1.

## What settled each choice

- **Retired, not superseded** (Q1 (a), record keeper, 2026-12-07): on the records side a rename is an ordinary record change, so UW-4 goes as `UW-2: Redefine a term` went. The reason follows `UW-2`'s retirement reason (TRF-112). It names records by title, not identifier, where this proposal supersedes them.
- **The system refuses the clash as a write rule; the agent says so when it checks the new spelling; a business rule states it** (record keeper, 2026-12-07, answering the first Also-open item). So `?br-spelling` is cited from the write-rule extensions of `Send a proposal` (2b1, at sending and revising) and `Agree to a proposal` (5b1, at acceptance), as `BR-71: A successor replaces only a standing record` is cited from both; and the agent's check is extension 2c of `Draft a record in its category's form`, the subfunction every drafting path reaches (`UC-96 §3: Supersede an accepted record` for a rename, `UC-93 §4: Create a proposal` for a new term). This follows the `rework.org` drafting check: a clause shared by several callers goes into the subfunction they call.
- **The realization is not reached by this proposal**: how a rename reaches the code is the realization flow's, parked under "* Improvements" (record keeper, 2026-12-07); the retirement reason says so.
- **The rule's form** follows Wynne and `IO-74: A business rule's text opens with its rule and numbers its examples`: a `Rule:` line, then numbered "The one where" examples with Given/When/Then, cases on both sides of the rule, a made-up domain ("Sales", "Shipping", "Quote") as `BR-75: A term belongs to one bounded context` uses, and refusals "as `UI-34: The reply that tells the record keeper why a write rule refused a change` gives".
- **The rule is stated for every term, not a rename only.** It follows the ruling's first clause, "no two terms spelled alike stand in one bounded context". A new term spelled like a standing one would make two (example 4). The coordinator listed this as unanswered, so it stays on the open list for the record keeper to confirm. If they mean renames only, example 4 and the "another term" of extension 2c narrow.
- **Examples 5 and 6** follow from "stand": a proposal that supersedes the term holding the spelling frees it (5), and two open proposals that each make the spelling are refused at the second acceptance (6). These are my reading of the ruling, not a ruling of their own.
- **Section by section** (unchanged from the first pass): §1 goes to `UC-96 §1: Supersede an accepted record`. §2 and §2a go to `?br-spelling` and `?uc-draft` 2c. §3 and §3a fall away by the retirement reason of `F-9: Every occurrence of a term is counted and given a verdict`: uses are found by the uses edge (`UC-89 §1: Find what a proposal changes`) and synonyms by `BR-62: A concept goes by one term`. §4 goes to `UC-98 §2` (now `?uc-agree` §2) with `UI-37: The reply that shows a proposal`. §4a goes to `UC-97: Revise a proposal`. §4b goes to `UC-91: Abandon a proposal`. §5 and §6 go to `?uc-agree` §3 and §5. §6a goes to `?uc-agree` §4 through `UC-94 §2a: Validate a proposal against the standing records`. The success guarantee goes to `?uc-agree`'s, with its exceptions held by `BR-65: Withdrawn records, abandoned records and plans hold no invalidated sentence` and `ADR-88: A plan keeps the citations it was written with`; its reach into the code is parked.
- **No invalidated sentence elsewhere.** The walk over the records with edges to the three superseded use cases (their callers) and the records near the rule found no sentence the proposal makes untrue: `BR-75 §4: A term belongs to one bounded context` (same word in another bounded context, made) agrees with example 3, and `ADR-115 §Consequences: Each term and each bounded context is a record of its own` ("and so does a rename") holds. `BR-63: Defined words are not offered as candidates` is listed as open, not as invalidated, since it governs offering words, not standing.

## The second round of rulings (`rework.org`, 2026-12-07, commit 4178c78)

- **Case is ignored**: `?br-spelling`'s rule says "whatever their case", and example 7 is the one where the spelling differs only in case ("Offer" stands, "offer" refused).
- **A word is ruled out only within its own bounded context**: `?br-63` supersedes `BR-63: Defined words are not offered as candidates`. It keeps its rule and its two examples, each now set in a bounded context, and adds example 3 ("lead" the metal in Materials leaves "lead" free in Sales) and example 4 (case: "offer" not offered where "Offer" stands). Case in candidate offering follows from the clash ignoring case; it is my combination of the two rulings. The only edge to `BR-63` is from `UC-90 §2a1: Draft a record in its category's form`, which this proposal supersedes, so no move is needed: `?uc-draft` cites `?br-63` at 2a1 and 2c1.
- **The rule binds every new term; a rename is a new term**: kept. No wording in the rule, its examples, extension 2c or the retirement reason limits it to a rename.
- **`BR-75: A term belongs to one bounded context` at sending**: named in `?uc-send` 2b1.
- **`BR-75` at acceptance: not named, since the service does not effectively run it there.** All rules in `service/priv/rules` run on every operation (`RecsService.Rules.check`, called from `Writer.handle_call`), but `a_term_belongs_to_one_bounded_context.cypher` checks only `$cites` (the edges written) and the terms recorded at the change's version. On agree, `Proposals.write(:agree)` passes `params(id, "agree", [], ...)`, so `$cites` is empty, and no term is recorded at the agreement's version (a proposed record keeps the version it was proposed at). The rule can find nothing at acceptance. Its own citation line names only `BR-75 §2, §3, §5` (propose and revise). So `?uc-agree` 5b1 is left without it.
- `BR-79: A proposal moves each edge of a standing record to a record it supersedes` counts only records still standing after the change (its Cypher requires Accepted before and after), so the edges of records this proposal itself supersedes need no move.

## Findings for the record keeper (not decisions)

- The store as it stands holds no two terms spelled alike in one bounded context: the two "Accepted" (`UL-60: Accepted`, `UL-69: Accepted`) and the two "Abandoned" (`UL-67: Abandoned`, `UL-70: Abandoned`) are each split between Record management and Proposal context. The new write rule would refuse nothing standing.
- The service enforces neither `?br-spelling` nor `?br-63`'s bounded-context reading yet (the agent offers candidates; the write rule is code work after agreement). For `?br-spelling` to hold at acceptance (example 6), its write rule must look at the terms the proposal makes standing at agreement, which `BR-75`'s rule does not do.

## How obvious it was

The records side was obvious once the shape was settled: three agreed records already said a rename is an ordinary record change, and every section of `Rename a term` but §2 had a standing home. The work stopped exactly where today's rulings were needed (whose refusal, and which use case reaches the code). After the answers, the only judgement calls were where the agent's check sits (the shared drafting subfunction, by the drafting check) and the cases that follow from "stand" (examples 5 and 6).
