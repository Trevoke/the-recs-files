# Audit of the first UW -> UC conversion

Read-only, from the live store through `recs-db show|cites|cited-by|lineage|projection|proposal`, 2026-12-06.

The first conversion: `TRF-83: Change the standing records through proposals` (accepted 2026-11-29T18:41:56) superseded `UW-1: Create a record` with `UC-6: Create a proposal`, and four features with it; `TRF-95: Supersede and retire an accepted record through a proposal` (2026-12-04T20:30:27) superseded `UW-5: Supersede a record` with `UC-41: Supersede an accepted record` (and its sibling `UW-6: Retire a record` with `UC-61`). Standing successors today: `UC-79: Create a proposal`, `UC-82: Supersede an accepted record`, `UC-81: Retire an accepted record`, with `UC-48`, `UC-74`, `UC-76`, `UC-77`, `UC-78`, `UC-80`, `UC-84`, `UC-85`, `UC-86`.

## 1. Features linked to UW-1 and UW-5

Neither user workflow has an edge to any feature (`recs-db cites UW-1`: only 2a -> UW-5; `cites UW-5`: only 1a -> UW-3), and no feature cites either (`cited-by UW-1`, `cited-by UW-5`: user workflows and superseded use cases only). The link is by content: the features each step realizes, and the features the conversion's successors name in `Supersedes`.

| Feature | Link to UW-1 / UW-5 | Status | By what |
|---|---|---|---|
| `F-1: A record is placed in one category` | UW-1 §2, §2a, §2b | Superseded (TRF-83) | UC-6 -> standing `UC-79: Create a proposal` |
| `F-4: A record is written with its line in its projection` | UW-1 §3, §6 | Superseded (earlier) | F-13, then UC-1/UC-6 -> `UC-79`, `UC-86` |
| `F-5: A record change is agreed before it stands` | UW-1 §4–§6, §4a, §4b, §6a; UW-5 §3–§5, §3a, §3b, §5a | Superseded (TRF-83) | `BR-3`; UC-1/3/4/7/9 -> standing `UC-77`, `UC-78`, `UC-80`, `UC-85`, `UC-86` |
| `F-7: A new term is proposed as candidates before it is written` | UW-1 §3a; UW-5 §2c | Superseded (TRF-83) | `BR-7`, `BR-10`, `BR-18`, UC-5 -> `UC-76: Draft a record in its category's form` |
| `F-13: A record is written with its identifier and its line in its projection` | UW-1 §3, §6; UW-5 §2, §5 | Superseded (TRF-83) | UC-1, UC-6 -> `UC-79`, `UC-86` |
| `F-18: A sweep repoints or removes citations, and leaves plans as written` | UW-5 §5 and success guarantee | Superseded (TRF-96, 2026-12-04) | UC-66, BR-44 -> `UC-74: Find what a proposal changes`, `BR-45` |
| `F-3: Falsified sentences are found with their replacements` | UW-1 §3, §4, §6a; UW-5 §2, §3, §5a | **Standing (Accepted)** | nothing; `UC-2: Find the sentences a proposal invalidates` superseded nothing |
| `F-15: A superseded record refers to its successor` | UW-5 §2, §5, §2a, §2b, success guarantee | **Standing (Accepted)** | nothing |
| `F-10: A clarification comes with an assessment of the record's intent` | UW-5 §1a (and UW-3) | **Standing (Accepted)** | nothing |
| `F-11: A retired record gives its reason` | none in UW-1/UW-5; UW-6 (sibling, converted by TRF-95) | **Standing (Accepted)** | nothing |
| `F-6`, `F-9`, `F-19`, `F-26`, `F-27` | none | Standing | not touched (see 2) |

No standing feature was retired; none of the standing nine has a successor (`lineage`: "Nothing supersedes it" for F-3, F-9, F-10, F-11; F-15 only supersedes F-2).

## 2. Each standing feature's requirements against the standing records

### `F-3: Falsified sentences are found with their replacements` — partly carried

| § | Says | Carried by |
|---|---|---|
| 1 | find every sentence the change falsifies before showing the draft | `UC-79 §5`, `UC-82 §4`, `UC-81 §4` (finds what the proposal changes); `UC-74 §5`; shown at `UC-78 §3`, `UC-86 §2` |
| 2 | name every term whose meaning the change moves | not carried by any use case or spoke; it is `UW-2: Redefine a term` §3 |
| 3 | search for a term by stem and every synonym, never a phrase | not carried; `UC-74 §2` is a recall-first search with no stem/synonym rule; it is `UW-2 §4`, `UW-4: Rename a term` §3 |
| 4 | give each falsified sentence its replacement wording | `UC-74 §6`; `UI-26` (Invalidated sentences) |
| 5 | no sentence in a withdrawn, rejected record or plan is falsified | `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` (cited at `UC-74 §5`) |

Verdict: §1, §4, §5 carried by the conversion and should be superseded by those records; §2, §3 belong to the term workflows UW-2 and UW-4, not yet converted.

### `F-15: A superseded record refers to its successor` — fully carried

| § | Says | Carried by |
|---|---|---|
| 1 | old record's status refers to its successor | `UC-86` success guarantee / §5; the supersedes edge, `DD-29` (`Edge.supersedes`); `UL-19: Superseded` |
| 2 | successor's SUPERSEDES names every record it supersedes | `DD-29`; `IO-56` (SUPERSEDES edge); `UC-82` var 1 |
| 3 | change nothing in the old record but its status | `ADR-82 §Consequences` (status and edges are the only changes) |
| 4 | part falsified -> two successors, the part that holds carried over in its own words | `UC-82 §3a`; citations assigned per `UC-74 §8a`, `BR-45` example 2 |
| 5 | several records replaced -> one successor | `UC-82` var 1 |

Verdict: fully carried; should be superseded and is not. Text still uses the old file form (`:SUPERSEDES:` property).

### `F-10: A clarification comes with an assessment of the record's intent` — not carried; contradicted

| § | Says | Carried by |
|---|---|---|
| 1–4, 6 | assess intent of an in-place edit, name citations that read wrong, show the rule, leave the decision to the record keeper, keep identifier and status | none; `ADR-82 §Decision, §Consequences: Every change to what an accepted record says supersedes it` says "There is no clarification" |
| 5 | if the intent changes, propose superseding | `UC-82` (every change supersedes) |

Verdict: touched by the conversion only through UW-5 §1a, which no standing use case carries, deliberately: ADR-82 removes clarification. F-10 (with `UW-3: Clarify a record` and `UL-24: Clarification`) still stands against ADR-82; it is a retirement candidate, not a carry-over. Belongs to UW-3.

### `F-11: A retired record gives its reason` — fully carried, by the sibling conversion

| § | Says | Carried by |
|---|---|---|
| 1 | status Retired, with the reason in one sentence | `UC-81 §1`, §1a; `DD-30 §v1` (reason not empty; "one sentence" is not carried); `UC-86` success guarantee |
| 2 | change nothing but its status | `ADR-82 §Consequences` |
| 3 | something replaces it -> supersede instead | `UC-81 §3`, §3a |

Verdict: carried (bar "one sentence") by the UW-6 conversion (TRF-95), not by UW-1/UW-5; should be superseded and is not.

### Not touched by the conversion

| Feature | Belongs to | Evidence |
|---|---|---|
| `F-6: The record keeper chooses a project's realization modalities` | `UW-8: Start a project's records from its realization` §3 | `cited-by F-6` |
| `F-9: Every occurrence of a term is counted and given a verdict` | `UW-2: Redefine a term` §4, §5, §8; `UW-4: Rename a term` §3, §3a, §6 | text match; no edges |
| `F-19: The agent cites a record` | `UW-9: Answer a question the agent raises` §3 | `cited-by F-19` (standing: UW-9 only; superseded UI-1..UI-18 cited it, their standing successors do not) |
| `F-26: The agent brings the record keeper at most one situation at a time, ...` | `UW-9` §1, §1a, §1b, §2, §4, §4b, §5, §6, §7b | `cited-by F-26` |
| `F-27: The agent writes an example` | `UW-9`, through `F-26 §5` | `cited-by F-27` |

## 3. Standing records still citing a feature the conversion carried

| Citing record | Cites | Note |
|---|---|---|
| `F-19: The agent cites a record` §6, §10 (examples) | `F-15 §2` | F-15 fully carried |
| `service/priv/rules/retirement_gives_reason.cypher` line 2 (realization, not a record) | `F-11 §1` | carried by `DD-30 §v1` |
| none | F-1, F-4, F-5, F-7, F-13, F-18 | `cited-by` empty for each |

Also left by the conversion (`recs-db check citations`): standing `UW-3` §4a, `UW-7` §3, §5b, `UW-8` §5, `UW-9` §7a still cite superseded `UW-1` / `UW-5` (rework.org: brought in one at a time).

## 4. Steps of UW-1 and UW-5 against the standing use cases

| Step | Carried by |
|---|---|
| UW-1 §1 | `UC-79 §1` |
| UW-1 §2 | `UC-79 §2`, §3 |
| UW-1 §3 | `UC-79 §4`, §5, §6 (projection lines obsolete: projection is a read) |
| UW-1 §4 | `UC-78 §3`, `UC-86 §2` |
| UW-1 §5 | `UC-86 §3` |
| UW-1 §6 | `UC-86 §5` (replacements are successors in the proposal) |
| UW-1 §2a | `UC-79 §3a` |
| UW-1 §2b | `UC-79 §2a` |
| UW-1 §3a | `UC-76 §2a` |
| UW-1 §4a | `UC-78 §4a`, `UC-86 §3a` -> `UC-85` |
| UW-1 §4b | `UC-77`, `UC-78 §4b`, `UC-86 §3b` (rejected -> Abandoned) |
| UW-1 §6a | `UC-80 §2a`, `UC-86 §4a` |
| UW-5 §1 | `UC-82 §1` |
| UW-5 §2 | `UC-82 §3`, §4, §5 |
| UW-5 §3 | `UC-78 §3` (`UI-26`) |
| UW-5 §4 | `UC-86 §3` |
| UW-5 §5 | `UC-86 §5`, success guarantee; sweep as edge moves: `UC-74 §8`, `BR-45`, `BR-57`, `ADR-81`; plans: `ADR-4` |
| **UW-5 §1a** (in-place edit -> clarify) | **not carried**; dropped by `ADR-82`, yet `UW-3`, `F-10`, `UL-24` stand |
| UW-5 §2a | `UC-82 §3a`; `UC-74 §8a`, `BR-45` |
| UW-5 §2b | `UC-82` var 1 |
| UW-5 §2c | `UC-76 §2a` |
| UW-5 §3a | `UC-78 §4a` -> `UC-85` |
| UW-5 §3b | `UC-77`, `UC-78 §4b` |
| UW-5 §5a | `UC-80 §2a`, `UC-86 §4a` |
