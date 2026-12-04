# Proposal: the user goals Supersede an accepted record and Retire an accepted record supersede the two user workflows (accepted)

Accepted (record keeper, 2026-12-04) into the records database: proposed at version 2026-12-04T20:30:27.429217472Z, accepted at version 2026-12-04T20:30:27.694989029Z, the 7 records of `uc-supersede-retire.json`. `check citations` went from 5 lines to 8, the three user workflows citing `Supersede a record`, as agreed. What follows is the draft as it was agreed.

Draft, 2026-12-04, of the first half of one decision (record keeper, 2026-12-04, `rework.org` line 60, commit 462f1c8): "`UW-20261014-wewg: Supersede a record`, `UW-20261014-zb7e: Retire a record` and `F-20261027-v2mt: A sweep repoints or removes citations, and leaves plans as written` ... stay standing until records carry them, and are then superseded, not retired: the user goals `Supersede an accepted record` and `Retire an accepted record` supersede the two user workflows, and `Find what a proposal changes` with whatever carries section repointing and code citations supersedes the sweep feature."

Nothing here stands: the records are in `uc-supersede-retire.json`, proposed and accepted only on a throwaway store. `uc-supersede-retire-generator.py` wrote them from the standing store of 2026-12-04 (`recs-db --json show` of each record it supersedes), with the form reader `parts.py` from `../ul-four-terms/`. `recs-db check form` of the JSON against the standing store (port 4790) passes: "The change would be applied; nothing was written."

## Reading guide

- `uc-supersede-retire.json`: 7 records. Two new user goals, each the successor of one user workflow; `Create a proposal`, reworded at §3a; `The reply that shows a proposal`, reworded for retirements; three use cases whose only change is their edges.
- This file: what is open (one question blocks agreement; the split), the successors and why, where each of the seven things is carried, what the old user workflows held and where it goes, the invalidated sentences, the candidate words, the effect-graph walk, the dry run.

## Open

### Settled: three standing user workflows cite `Supersede a record`, and none can take a successor

Settled (record keeper, 2026-12-04, `rework.org`): (a), the three citations are left stale until use cases replace those user workflows; `check citations` goes from 5 lines to 8. The question as it was put follows.

We are in `UC-20261204-bmvj §7: Find what a proposal changes`, called from the draft `Supersede an accepted record` §4.
- §7: the agent drafts a successor for each record that has an edge to a record the proposal supersedes, updating that edge at the least.

`DD-20261203-he72 v3: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`
- v3: the record is neither a feature nor a user workflow.

The situation: three standing user workflows have an edge to `UW-20261014-wewg: Supersede a record`, and a successor of a user workflow cannot be proposed, so `Find what a proposal changes §7` cannot be carried out for them.
- `UW-20261014-q1yj: Clarify a record`, at 4a
- `UW-20261015-nkb5: Realize a change to the system`, at 3
- `UW-20261028-838j: Answer a question the agent raises`, at 7a

`Supersede a record` is cited by nothing else standing; `Retire a record` by nothing standing (`cited-by --all`, 4790).

The one where `Realize a change to the system` still calls `Supersede a record`
`UW-20261015-nkb5 §3` cites `UW-20261014-wewg`, and `UW-20261014-8c8f` (superseded by `UC-20261128-gbqx`).
1. The record keeper agrees to this proposal; `Supersede a record` is superseded by `Supersede an accepted record`.
2. The agent drafts a successor of `Realize a change to the system` that calls `Supersede an accepted record`.
3. recs-db refuses that successor: it is a user workflow.
4. `recs-db check citations` reports `Realize a change to the system` at 3 citing a superseded record: 8 lines, where it was 5.

Under (a), leave them, as the proposal of `Create a proposal` left the four citations of `Create a record` (they are 4 of today's 5 lines):
1. The record keeper agrees to this proposal as drafted.
2. `check citations` goes from 5 lines to 8, and the three stay until use cases replace those user workflows.

Under (b), hold the supersession of `Supersede a record` until those three are replaced:
1. This proposal is revised to propose `Supersede an accepted record` with no supersede edge, or is held whole.
2. `check citations` stays at 5.

Question: at step 2, which: (a) leave the three stale citations, (b) hold the supersession, or something else (for instance, retiring `Clarify a record`, which `ADR-20261203-m6dh: Every change to an accepted record supersedes it` already makes untrue, would take one of the three away)?

The dry run proposes and accepts the draft as under (a): it is accepted, and `check citations` reads 8 lines.

### The work is two proposals

The decision supersedes two things that change for different reasons, so this draft is the first proposal only, and the second is not drafted:

1. **This proposal: the two user goals.** `Supersede an accepted record` and `Retire an accepted record` supersede the two user workflows, with the consequences that make them reachable and shown: `Create a proposal §3a` calls superseding (item 2), `The reply that shows a proposal` shows retirements and their reasons (item 4), `Change the standing records var 1` calls both. Carries items 1, 2, 4 and the drafting half of item 3.
2. **Next proposal, after this one is accepted: the sweep feature.** A successor of `UC-20261204-bmvj: Find what a proposal changes` and a business rule (or rules) it cites, superseding `F-20261027-v2mt`: which of a successor's sections a citing record's successor cites (v2mt §2; item 5), the citation that goes to the half of a split record it meant (wewg §2a; the citation half of item 3), showing the record keeper a repoint the agent cannot settle before it is written (v2mt §7; item 6), and citations outside the records, plans left as written (v2mt §1, §3, §5, §6; item 7). Shared behaviour belongs in the subfunction its callers share: `Find what a proposal changes` is called by `Create a proposal` (5), `Revise a proposal` (3), `Validate a proposal against the standing records` (2), `Review a proposal` (3a1), and after this proposal by `Supersede an accepted record` (4) and `Retire an accepted record` (4); every repoint is drafted there (§7), so none of items 3, 5, 6 goes into a user goal.

   It comes after this one because proposals are independent: a successor of `Find what a proposal changes` gives successors to its callers, `Create a proposal` and `Review a proposal` among them, which this proposal supersedes; two open proposals acting on one record are refused at the second agreement. Item 7 will need the record keeper first: citations in code and skills are outside the records database, which `Find what a proposal changes §1` walks, so whether `Find what a proposal changes` reaches them or a use case of Record realization does is a question for that draft.

### Also open (one line each; not framed)

- `Create a proposal §6a, §6b`, `Revise a proposal §4a, §4b`, and the new `Supersede an accepted record §5a, §5b` and `Retire an accepted record §5a, §5b` each hold the refusals of a proposal; no subfunction they share holds the proposing step (`Draft a record in its category's form` and `Find what a proposal changes` end before it), so the clause is written in each, as `Create a proposal` and `Revise a proposal` already have it. A subfunction for proposing would hold it once; its title would be a new word.
- `The reply that shows a proposal` does not name the records a successor supersedes; `Supersede a record §3` showed "the old record's new status". None of the seven items names it.
- The draft gives a retirement's reason in the reply; `IO-20261203-7f22: A review file holds the proposal's name and status, each record's text and each retirement's reason` already holds it in the review file, as a record's text is held there and not in the reply (To confirm, below).

## The successors

| Superseded | Successor | Why |
|---|---|---|
| UW-20261014-wewg Supersede a record | UC-20261204-az8b Supersede an accepted record | The decision. A user goal: the record keeper names the record and what has changed (1), the agent validates it still stands (2), drafts the successor (3, calls `Draft a record in its category's form`), finds what the proposal changes (4, calls `Find what a proposal changes`), proposes (5). 2a: the record no longer stands. 3a: only part has changed, so a second successor carries the part that still holds (wewg §2a). var 1: one successor replaces several records (wewg §2b). 5a, 5b: the refusals, as `Create a proposal §6a, §6b`. |
| UW-20261014-zb7e Retire a record | UC-20261204-q7kk Retire an accepted record | The decision. A user goal: the record keeper names the record and why (1; 1a asks for a reason, citing `DD-20261203-5ndw v1`), the agent validates it still stands (2) and that nothing replaces it (3), finds what the proposal changes (4), and proposes the retirement with its reason (5). 3a: something replaces it, so the record keeper supersedes it (calls `Supersede an accepted record`). 5a, 5b: the refusals. |
| UC-20261204-9g0x Create a proposal | UC-20261204-w6ms | Item 2: §3a failed whenever a standing record already decided what the record keeper meant, so superseding was unreachable from it. 3a1 shows the record; 3a2 calls `Supersede an accepted record` and succeeds; 3a2a, the record keeper leaving the record as it is, fails. 3a drops its USES of `Agent`; 3a1, 3a2, 3a2a carry theirs. |
| UI-20261204-p45q The reply that shows a proposal | UI-20261204-e8m4 | Item 4: the opening counts retirements; a new line gives each retirement, its record name and its reason; a third example, a proposal that only retires. USES `Retirement` and `Retired` added. |
| UC-20261204-pabt Change the standing records | UC-20261204-grnt | var 1 already names both user goals in its text ("_supersedes an accepted record_ or _retires an accepted record_") and had no edge to either; it now CALLS both. Repointed: 1, 2 and 2b1 call the successors of `Create a proposal`, `Review a proposal` and `Agree to a proposal`. Text unchanged. |
| UC-20261204-esee Review a proposal | UC-20261204-9c74 | Edge only: 3 cites `The reply that shows a proposal`'s successor; 4 calls `Agree to a proposal`'s. Text unchanged. |
| UC-20261204-fbfk Agree to a proposal | UC-20261204-rhyh | Edge only: 2 cites `The reply that shows a proposal`'s successor. Text unchanged. |

Each keeps its title, fields, parts and every other edge of the record it supersedes; the generator asserts that the text of the three edge-only successors is the old text exactly.

### Why the user goals are shaped this way

- **Peers of `Create a proposal`, not callers of it.** `Change the standing records var 1` already makes superseding and retiring variations of its step 1, beside creating. A user goal cannot call `Create a proposal`: its §3 validates that no standing record already decides what is recorded, which a supersession always fails, and its §3a2 now calls `Supersede an accepted record`, so a call back would close a loop (`BR-20261203-6c5x: No chain of edges leads back to the record it starts from`).
- **Thin.** Each step that drafting or finding needs is a call: `Draft a record in its category's form` (Supersede 3, 3a1, with its new-term extension, wewg §2c) and `Find what a proposal changes` (Supersede 4, Retire 4, which walks every edge, examines, finds the invalidated sentences and drafts every successor, leaving out a record the proposal retires). The user goals add only what the record keeper says, the two validations, and the proposing.
- **`Change the standing records` calls them**: its var 1 names them, so it takes the CALLS edges.

### Where each of the seven things is carried

| Item | Carried by |
|---|---|
| 1. Naming a retirement and its reason as a step of a user goal | `Retire an accepted record §1, §1a, §1a1, §5` |
| 2. `Create a proposal §3a` ended in failure; superseding unreachable | `Create a proposal` (w6ms) §3a, §3a1, §3a2, §3a2a; `Retire an accepted record §3a2` also reaches it |
| 3. Splitting one record into two successors; one successor superseding several | Drafting: `Supersede an accepted record §3a, §3a1` and `var 1`. Each citation going to the half it meant: **not carried**, next proposal |
| 4. The reply does not show retirements with their reasons | `The reply that shows a proposal` (e8m4) |
| 5. Repointing a section citation to the successor's sections | **Not carried**, next proposal |
| 6. Showing the record keeper a repoint the agent cannot settle | **Not carried**, next proposal |
| 7. Citations in code and skills; plans left as written | **Not carried**, next proposal (and a question for it) |

### What the old user workflows held, and where it goes

| `UW-20261014-wewg: Supersede a record` | Carried by |
|---|---|
| Trigger | §1, as in every standing user goal, none of which has a Trigger section |
| Minimal guarantee | "The standing records are as they were.", as `Create a proposal` |
| Success guarantee | the proposal made (Supersede's), and standing (`Agree to a proposal`'s); "refers to its successor" is the supersede edge and `UL-20261015-sc9n: Superseded`; "every citation ... points at the successor" is `Find what a proposal changes §7` in the records, and outside them the next proposal |
| §1 | §1 |
| §2 | §3, §4, §5; the projection line falls with the records database |
| §3 | `Review a proposal §3` and `Agree to a proposal §2`, with `The reply that shows a proposal` (the old record's status: Also open) |
| §4, §5 | `Agree to a proposal §3, §5` |
| §1a, 1a1-1a3 (clarify) | dropped: `ADR-20261203-m6dh: Every change to an accepted record supersedes it` |
| §2a, 2a1 | §3a, §3a1; the citations' half, next proposal |
| §2b, 2b1 | var 1 |
| §2c | `Draft a record in its category's form §2a`, called at §3 |
| §3a, §3b | `Revise a proposal` and `Abandon a proposal`, from `Review a proposal §4a, §4b` and `Agree to a proposal §3a, §3b` |
| §5a | `Validate a proposal against the standing records §2a`, from `Agree to a proposal §4` |

| `UW-20261014-zb7e: Retire a record` | Carried by |
|---|---|
| Trigger, minimal guarantee | as above |
| Success guarantee | the retirement proposed with its reason (Retire's) and retired (`Agree to a proposal`'s success guarantee); "the only change to it" is `UL-20261015-t5vd: Retired`; "every citation of it ... removed": `Find what a proposal changes §5, §6` (the sentence that cites it is invalidated and reworded) in the records, and outside them the next proposal |
| §1 | §1, §1a |
| §2 | §4 |
| §3 | `Review a proposal §3`, `Agree to a proposal §2`, with the new retirement line of `The reply that shows a proposal` |
| §4, §5 | `Agree to a proposal §3, §5` |
| §1a, 1a1 | §3, §3a, §3a1, §3a2 |
| §3a, §3b, §5a | as above |

## Invalidated sentences

Standing records, quoted exactly as the standing store holds them on 2026-12-04. None is written before you agree.

### `UC-20261204-w6ms` (Create a proposal)

Extensions:
```
3a. A standing record already decides it: the agent shows the record keeper that record; the use case fails.
```
becomes
```
3a. A standing record already decides it:
    3a1. The agent shows the record keeper that record.
    3a2. The record keeper _supersedes the accepted record_; the use case succeeds.
    3a2a. The record keeper leaves that record as it is: the use case fails.
```

### `UI-20261204-e8m4` (The reply that shows a proposal)

```
- opens by saying what the change proposes. Say 'This change proposes [number of records].'
- gives each proposed record by its record name;
```
becomes
```
- opens by saying what the change proposes and retires. Say 'This change proposes [number of records].' Where it also retires records, say 'This change proposes [number of records] and retires [number of records].', and where it only retires them, 'This change retires [number of records].'
- gives each proposed record by its record name;
- then gives each retirement: the record name of the record it retires, then its reason quoted exactly in a code block. Say 'Retires [record name of the record it retires]:'
```
and, before "Example, shown again after a revision added a successor:", a new example:
```
Example, for a proposal that retires one record and invalidates no sentence:

    This change retires one record.

    Retires `EX-16: Print a receipt for every loan`:

        The library emails each borrower the details of every loan.

    The proposal, with each record's text, is in proposals/loan-receipts.org.

    This change does not invalidate standing records.

    Agree, revise, defer or abandon?
```

### Not rewritten

- `Change the standing records var 1` ("The proposal adds a record, _supersedes an accepted record_ or _retires an accepted record_.") stands: it now has the CALLS edges its text named.
- `Review a proposal` and `Agree to a proposal`: no sentence changes.
- The three user workflows of the blocking question.

### Checked and still true

Searched over the 134 standing records (`--json show` of every projection on 4790) for "retir", "Supersede an", "a standing record already", "split", "sweep", "repoint" and "section":
- `UL-20261015-t5vd: Retired` ("a withdrawn record that nothing replaces") is what `Retire an accepted record §3` validates.
- `UL-20261203-ecyy: Retirement`, `DD-20261203-5ndw` (v1, the reason is not empty), `DD-20261203-v66m`, `IO-20261203-cv30`, `IO-20261203-y7ak` and `IO-20261203-7f22` already hold a retirement and its reason in a proposal; `Retire an accepted record` cites the first three it rests on.
- `BR-20261203-8rrx`, `BR-20261203-r6hv`: cited at the user goals' validations and refusals, as `Validate a proposal against the standing records §1a1` cites them.
- `Agree to a proposal`'s success guarantee already says "every record it retires is retired".
- `ADR-20261015-engp` and `ADR-20261203-m6dh` say what a sweep and a successor do; neither names a user goal.
- The hits for "sweep", "repoint" and "section" (`ADR-20261015-engp`, `ADR-20261026-y9zt`, `ADR-20261203-2nmq`, `ADR-20261203-r04a`, `ADR-20261203-m6dh`) bear on the next proposal, not on this one.

Outside the records: `grep` for `wewg` and `zb7e` in `skills/`, `evals/`, `service/`, `recs_db/`, `bin/`, `AGENTS.md` and `CONTRIBUTING.md` finds nothing; outside the records nothing cites them.

## Candidate words awaiting agreement

The titles `Supersede an accepted record` and `Retire an accepted record` are agreed (record keeper, 2026-11-28). None of the following is written into a standing record before you agree to it; no new term is introduced.
- **Supersede an accepted record**: the success guarantee "the successor proposed, with a successor proposed for each record it changes"; i1 "wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found"; §1 "which standing record to supersede, and what has changed in what it decides"; §3a "Only part of what the record decides has changed" and §3a1 "_drafts a successor in its category's form_ for the part that still holds, carried over in its own words" (the call names the subfunction with a word swapped, as `Revise a proposal §3` does); var 1 "names one standing record, or several that one successor replaces".
- **Retire an accepted record**: the success guarantee "the record's retirement proposed with its reason, ..."; i1 "wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found"; §1 "which standing record no longer holds, and why"; §3 "validates that nothing replaces the record"; §1a1 "asks the record keeper why the record no longer holds"; §3a "Something replaces the record"; §5 "proposes the record's retirement with its reason, with each successor drafted at 4".
- **Create a proposal §3a2, §3a2a**: "_supersedes the accepted record_" (the phrase of `Change the standing records var 1`) and "leaves that record as it is".
- **The reply that shows a proposal**: "opens by saying what the change proposes and retires", the counts, "gives each retirement: ...", "Retires [record name of the record it retires]:"; the example's `EX-16: Print a receipt for every loan`, its reason and `proposals/loan-receipts.org`.

To confirm at the reading (agreeing to the records as drafted confirms them):
- `Create a proposal §3a2` ends "the use case succeeds": the proposal is made, holding what the record keeper meant as a successor. `§3a2a` fails.
- `Supersede an accepted record §2a1` and `Retire an accepted record §2a1` end "the use case fails" (the record named is out of standing, so the goal is not delivered), over "back to 1".
- `Retire an accepted record §3a2` ends "the use case fails": the retirement is not delivered when the record keeper supersedes instead (`rework.org` line 62 on endings).
- The reason is given in the reply, over leaving it in the review file only (Also open).
- One successor of several records is a variation (`var 1`), not an extension: what follows is the same.

## The walk of the effect graph

2026-12-04, on the standing store (4790), with `recs-db cited-by ID --all`, standing citers only:
- `UW-20261014-wewg` is cited by `UW-20261014-q1yj` (4a), `UW-20261015-nkb5` (3), `UW-20261028-838j` (7a): the blocking question. `UW-20261014-zb7e` (1a) is superseded here. The others are superseded records.
- `UW-20261014-zb7e`: no standing citer (its two citers, `UC-20261128-r2ff` and `UC-20261202-gpn4`, are superseded).
- `F-20261027-v2mt`: no citer; not superseded here.
- `UC-20261204-9g0x: Create a proposal` is called by `Change the standing records` (1) alone.
- `UI-20261204-p45q: The reply that shows a proposal` is cited by `Review a proposal` (3) and `Agree to a proposal` (2).
- `Review a proposal` is called by `Change the standing records` (2); `Agree to a proposal` by `Review a proposal` (4) and `Change the standing records` (2b1).
- `Change the standing records` is a summary nothing calls; the walk ends there.
- Every record each successor examines needs no change of its own beyond its edge, but `Change the standing records`, which gains two calls its text already named.
- No proposed record is open (`projection UC --proposed`: none).

Direction and loops (queried on the throwaway store after acceptance):
- The use cases' edges go to UC (CALLS), ADR, BR, DD, IO, UI (CITES) and UL (USES), all categories a use case points to.
- The reply's edges go to IO (CITES) and UL (USES).
- No chain of edges from any of the seven leads back to it.

Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/`, `rework.org` and the standing store: none was used.

## Dry run

Run 2026-12-04 on a fresh throwaway store in the session's scratchpad. The standing store (port 4790) was only read.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). Served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`. Each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`, `uc-every-edge.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (5 lines, byte for byte) then matched the standing store's.
- **This draft (7 records):** `check form` against the standing store (4790) exit 0; on the throwaway store, `check form` exit 0, propose exit 0, accept exit 0.

```
== check citations before: 5 lines, identical to 4790
== check citations after: 8 lines
> UW-20261014-q1yj: Clarify a record, at 4a, cites UW-20261014-wewg: Supersede a record (Superseded; superseded by UC-20261204-az8b)
> UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-wewg: Supersede a record (Superseded; superseded by UC-20261204-az8b)
> UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-wewg: Supersede a record (Superseded; superseded by UC-20261204-az8b)
== projection UC
UC-20261203-4y25: Draft a record in its category's form
UC-20261203-fhv3: Abandon a proposal
UC-20261204-9c74: Review a proposal
UC-20261204-az8b: Supersede an accepted record
UC-20261204-bmvj: Find what a proposal changes
UC-20261204-grnt: Change the standing records
UC-20261204-hwtm: Validate a proposal against the standing records
UC-20261204-q7kk: Retire an accepted record
UC-20261204-rhyh: Agree to a proposal
UC-20261204-w6ms: Create a proposal
UC-20261204-xg7w: Revise a proposal
== projection UW
UW-20261014-c2yr: Redefine a term
UW-20261014-q1yj: Clarify a record
UW-20261014-svb1: Rename a term
UW-20261015-nkb5: Realize a change to the system
UW-20261015-nqdn: Start a project's records from its realization
UW-20261028-838j: Answer a question the agent raises
== cited-by
-- UC-20261204-az8b
UC-20261204-grnt: Change the standing records, at var 1
UC-20261204-q7kk: Retire an accepted record, at 3a2
UC-20261204-w6ms: Create a proposal, at 3a2
-- UC-20261204-q7kk
UC-20261204-grnt: Change the standing records, at var 1
-- UC-20261204-w6ms
UC-20261204-grnt: Change the standing records, at 1
-- UC-20261204-9c74
UC-20261204-grnt: Change the standing records, at 2
-- UC-20261204-rhyh
UC-20261204-9c74: Review a proposal, at 4
UC-20261204-grnt: Change the standing records, at 2b1
-- UC-20261204-grnt
-- UI-20261204-e8m4
UC-20261204-9c74: Review a proposal, at 3
UC-20261204-rhyh: Agree to a proposal, at 2
== lineage UW-20261014-wewg: superseded by UC-20261204-az8b (Accepted)
== loops from the seven: []
== kinds pointed to: from UC, UC (CALLS), ADR, BR, DD, IO, UI (CITES), UL (USES); from UI, IO (CITES), UL (USES)
```

The service and its Relate server were stopped; nothing listened on 4797 or 17697 afterwards.

## Note on the form

The draft writes citations in the records' text as the standing use cases and replies do (the record name in backticks, the link held by the edge beside the text); no standing UC, UI, BR, IO, DD, UL or BC record holds an org link in its text (`ADR-20261019-bwyc` and `ADR-20261026-y9zt` alone do).
