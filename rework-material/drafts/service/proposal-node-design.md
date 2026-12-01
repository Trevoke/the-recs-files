# The proposal node in the records service and recs-db (working design)

Draft, 2026-12-01, from `recs-brainstorming`. Nothing here is a record change: no record is proposed and nothing is written to the records database. No code and no plan yet. Every name below for a node label, edge type, property or command is a candidate, not agreed.

Records were read through `recs-db` against the running service; `docs/` was not read for records.

## Status of this document

- **Decided**: settled by `rework.org` or by an accepted record; cited where it comes from.
- **Proposed**: implementation-level choices this design makes, which no record needs to hold; open to the record keeper's correction but not waiting on them.
- **Open**: needs the record keeper's decision. Each is framed at the end, in the order the design needs the answers (Q1 to Q7).

## Why

`rework.org` ("Actors", 2026-12-01): "The store holds each proposal as a node that links the record changes submitted together: an edge to each record it proposes, and an edge carrying the reason to each accepted record it would retire; agreeing accepts the proposal whole, under one stamp", option (a) over a pending status change on the record and over a separate retirement record.

The service today has no proposal:
- `propose` writes records with a Proposed status change; nothing groups the records proposed together except their shared stamp.
- `accept` and `abandon` take record identifiers, any set of them, so one acceptance can take part of a proposal, or parts of two.
- `retire` writes a Retired status change at once (`service/lib/recs_service/change.ex`, `@moves`), outside any proposal, so a retirement cannot wait for the record keeper's agreement, as `UC-20261128-r2ff var 1: Change the standing records` and the draft `Retire an accepted record §5` need.

This unblocks Q1 of `rework-material/drafts/use-cases/supersede-and-retire/supersede-and-retire.md`: with a proposal that can hold a retirement, option (a) there (successors reading "supersedes or retires") becomes realizable.

## The store as it stands (measured 2026-12-01)

- 121 records: 95 Accepted, 25 Superseded, 1 Retired; none Proposed or Abandoned, so no proposal is open.
- 82 distinct stamps carry a Proposed status change. Each group of records proposed at one stamp was accepted whole, at one later stamp (no group split across two acceptances). No record was ever revised (every record's `recorded_at` equals its Proposed stamp).
- One retirement, written directly: `ADR-20261015-p3cx` Retired at `2026-11-28T21:08:24.606156560Z`, its reason on the status-change node.

So every past proposal can be read back exactly from the stamps (Q6).

## Decided

1. **A proposal is a node.** It has an edge to each record it proposes and an edge, carrying the reason, to each accepted record it would retire (`rework.org`, 2026-12-01). Candidate names: label `Proposal`, edges `PROPOSES` and `RETIRES {reason}`.
2. **Agreeing accepts the proposal whole, under one stamp** (`rework.org`, 2026-12-01; `UC-20261128-4wsa §5: Agree to a proposal`; `ADR-20261128-qd7w §Decision: Write each record change to the records database under one stamp of its own`). At that stamp: every record it proposes takes Accepted; every record those supersede takes Superseded (as `supersede/3` in `writer.ex` does now); every record it retires takes Retired.
3. **A retirement takes effect only at agreement.** Until then the retired record stays Accepted and standing; a `RETIRES` edge is not a status. Every "Accepted, as of P" read (`ADR-20261128-agq7 §Consequences: Keep the history of the records as the time each record was written and a node for each status change`) is therefore unchanged by an open retirement.
4. **A revision replaces a proposed record wholesale, and no earlier wording is kept** (`rework.org` "Change, supersession, citation": "A revised record's =recorded_at= becomes the stamp of the revision, and no earlier wording of it is kept"; `ADR-20261128-agq7 §Consequences`). The writer's `revise/3` already does this; it stays.
5. **Defer leaves no trace.** "A review leaves no trace" and a deferred proposal stays proposed (`rework.org` "Actors"; `UC-20261128-d79g §4c: Review a proposal`; `UC-20261128-4wsa §3c: Agree to a proposal`). A review and a deferral send nothing to the service and write nothing.
6. **Only a standing record is superseded, or retired.** `BR-20261128-bz1d: A successor replaces only a standing record` and `BR-20261128-xzqx §4: Only a proposed or an accepted record changes status` (a proposed record retired is refused). Checked at proposing and again at agreeing.
7. **One status change per record per record change** (`BR-20261128-wppm: One status change per record per record change`). This already refuses an agreement in which one record would be both superseded and retired.
8. **Validating only reports** (`rework.org` "Actors"; `UC-20261128-e9d1: Validate a proposal against the standing records`): the service adds no validation step; only the write rules bind, at proposing, revising and agreeing.

## Proposed (implementation level)

- **Operations become proposal operations.** A record change carries at most one proposal operation: create a proposal (its proposed records and its retirements), revise a proposal, agree to a proposal, abandon a proposal. The record-level `accept`, `abandon` and `retire` operations go: a status changes only through a proposal. (Whether an agreement may take two proposals in one record change is not asked: one proposal per record change follows from "agreeing accepts the proposal whole, under one stamp", and keeps a proposal's outcome at a stamp of its own.)
- **The reason lives on the `RETIRES` edge.** At agreement the Retired status change is written as now; it carries the reason copied from the edge, so `show` of a retired record reads the same as `p3cx` does today. (Alternative, if a copy is unwanted: the status change links to its proposal and `show` reads the reason there.)
- **Reads.** `show` of a record names the open proposal that proposes or retires it, if any. A new read lists open proposals; another shows one proposal: its records, its retirements with reasons, and its outcome once closed. The standing reads (`projection`, `cites`, `cited-by`, `uses`, `search`, `context`, `check citations`, the Cypher read) do not change.
- **The proposal is written in the same transaction as its records, under the same stamp,** by the one writer, as every change is now.

## Write rules

Depending on the answers, as marked. Each is a named Cypher statement in `service/priv/rules/`, with its test in `service/test/rules/`.

Changed:
- `retirement_gives_reason`: checks the reason on each `RETIRES` edge written at the stamp (proposing or revising), instead of on the Retired status change.
- `supersedes_standing`: gains its retirement twin, that every record a proposal retires is Accepted at proposing, at revising and at agreeing (candidate `retires_standing`, or one rule for both).
- `revise_only_proposed`: also refuses a revision of a proposal that is closed (Q2).
- `status_move`: unchanged for records; gains the proposal's own moves if Q2 is (a).

Added:
- **accepted whole**: at an agreement's stamp, every record the proposal proposes takes Accepted and every record it retires takes Retired; no record takes Accepted or Retired at that stamp outside it.
- **abandoned whole**: likewise for Abandoned (and per Q2 for the retirements).
- **one proposal to a proposed record**: each proposed record has exactly one proposal that proposes it (Q3).
- **one proposal to a record change**: a record change creates, revises, agrees to or abandons one proposal.
- **retirement not doubled** (only if Q3 is (a)): no accepted record is retired or superseded by two open proposals.

Kept as they are: `identifier_form`, `identifier_unique`, `referenced_record_exists`, `cited_section_exists`, `citing_part_exists`, `one_status_change_per_change`.

## recs-db

Shape depends on Q1 and Q7. As recommended:
- `propose FILE`: the file holds the proposal: its records (each with any `supersedes`) and its retirements (identifier and reason). Prints the proposal's name. `supersede FILE` stays as `propose` with the check that each record names what it supersedes.
- `retire ID --reason SENTENCE`: proposes a proposal holding that one retirement, and prints its name.
- `revise PROPOSAL FILE [--dry-run]`.
- `accept PROPOSAL`, `abandon PROPOSAL`.
- `proposals` (open ones) and `proposal PROPOSAL` (one, in full). `projection KIND --proposed` stays.
- `check form FILE` covers the whole proposal file.

## Invalidated sentences found so far

For the record change that follows the answers; none is drafted. Each would go through `recs-writing-records`.

1. `UC-20261128-4wsa: Agree to a proposal`, success guarantee: "Every record of the proposal stands, and every record it supersedes is superseded, in one record change." Omits what it retires (the draft's invalidated sentence 4).
2. `UC-20261128-4wsa §5a: Agree to a proposal` and `UC-20261128-e9d1 §1, §1a: Validate a proposal against the standing records`: name only what the proposal supersedes (the draft's invalidated sentence 5).
3. The precondition "Every record of the proposal is proposed." of `UC-20261128-d79g: Review a proposal`, `UC-20261128-pswg: Revise a proposal`, `UC-20261128-4wsa: Agree to a proposal`, `UC-20261128-va65: Abandon a proposal` and `UC-20261128-e9d1: Validate a proposal against the standing records`: a record a proposal retires is accepted.
4. `UC-20261128-va65 §2: Abandon a proposal` ("The recs files mark every record of the proposal Abandoned.") and its success guarantee ("Every record of the proposal is Abandoned."): a record the proposal would retire is not Abandoned; it stays Accepted. Wording depends on Q2.
5. `ADR-20261128-qd7w §Consequences: Write each record change to the records database under one stamp of its own`: "No change node and no second numbering is kept, so a change carries nothing of its own beyond its stamp". A proposal node spans several record changes and is not a change node, but under Q1 (a) it carries a second numbering, and under any option it carries the reason a change retires a record. To weigh once Q1 is answered.
6. `UL-20261128-x9mt: Abandoned` and `UL-20261015-x3nr: Accepted` define statuses of a record. Under Q2 (a) a proposal takes them too, which either supersedes both or needs words of their own (candidates to be offered, none written).
7. `BR-20261128-xzqx §3: Only a proposed or an accepted record changes status`: "When Ola retires it / Then its status moves to Retired". Retiring is now proposing and agreeing; the example still holds if "retires" reads as the agreement. To check against the record keeper's reading.
8. `UW-20261014-zb7e §5: Retire a record` (the old user workflow, which the draft supersedes): "Agent sets the record's status". Already superseded by the draft `Retire an accepted record`.

Outside the records (realization, left behind as the reification is): recs-db's usage text; `writer_test.exs` "a retirement carries its reason"; the `retire`, `accept` and `abandon` paths of `change.ex`, `writer.ex` and `cli.ex`; `org_load.ex`, which proposes and accepts by record identifier.

## Architectural decisions this implies (candidates only)

- **Hold each proposal as a node that links the records it proposes and the accepted records it would retire.** Context: a retirement proposes no new record; the options were a pending status change on the record, a separate retirement record, and a proposal node (`rework.org`, 2026-12-01). May cite `ADR-20261128-agq7` and `ADR-20261128-qd7w`.
- Per Q1: **Name a proposal by the stamp of the record change that made it** (if (b) or (c)), or **Identify a proposal by the date it was made and four random characters** (if (a); then perhaps a successor of `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` rather than a record of its own).
- Per Q2: **Keep a proposal's outcome as a status change on its node** (if (a)).
- Per item 5 above: a successor of `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`, if its Consequences no longer hold.

## Open questions, framed

One situation each, in the order the design needs them. The cards follow `rework.org` "Framing a question": a Wynne card, the options in the Given and the Then played under each.

### Q1. How is a proposal named?

We are in `UC-20261128-4wsa §1: Agree to a proposal` and `UC-20261128-va65 §1: Abandon a proposal`.
- `Agree to a proposal §1`: the record keeper asks the agent for a proposal to agree to
- `Abandon a proposal §1`: the record keeper tells the agent which proposal to abandon

`UL-20261128-2rd1: Proposal`: one or more record changes submitted together for the record keeper's agreement.

`ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`, and `ADR-20261128-qd7w §Consequences: Write each record change to the records database under one stamp of its own`.
- §Consequences: a change is found by its stamp; no change node and no second numbering is kept

The situation: the record keeper names a proposal to agree to it or abandon it. A proposal that only retires holds no record of its own to name it by.

```
The one where Ola agrees to a proposal that only retires
Rule: (none settles it)
Given the architectural decision "Back up the records database every night" stands
  And on 2 December Ola proposed its retirement, with the reason "The service does no backup.", in the record change stamped 2026-12-02T09:00:00.000000001Z
  And the options are:
      (a) the proposal takes an identifier of its own, in the form of records' identifiers with a prefix of its own (e.g. P-20261202-k3m9; prefix a candidate)
      (b) the proposal is named by the stamp of the record change that made it
      (c) as (b), and recs-db also takes the identifier of any record the proposal proposes or retires, where that names one open proposal
When Ola agrees to it on 4 December
Then (a) the agent sends: accept P-20261202-k3m9
   | (b) the agent sends: accept 2026-12-02T09:00:00.000000001Z
   | (c) the agent sends: accept ADR-… (the record being retired), and the recs files find the one open proposal that retires it
```

Question: at the Then, (a), (b) or (c)?

Recommendation: (c). It needs no new identifier form and no new prefix (so no term to agree, and no second numbering against `Write each record change to the records database under one stamp of its own §Consequences`); a stamp is unique to its record change, and one record change makes at most one proposal; and the record keeper names a proposal by a record they know. Where a record names two open proposals (Q3 (b)), recs-db refuses the shorthand and names both by their stamps.

### Q2. What does abandoning do to a proposal's retirements, and does a proposal keep its outcome?

We are in `UC-20261128-va65 §2: Abandon a proposal`, reached from `UC-20261128-d79g §4b: Review a proposal` or `UC-20261128-4wsa §3b: Agree to a proposal`.
- `Abandon a proposal §2`: the recs files mark every record of the proposal Abandoned

`UL-20261128-x9mt: Abandoned`: the status of a proposed record that was not accepted; its text stands as written and its identifier stays taken.

`ADR-20261128-agq7 §Decision: Keep the history of the records as the time each record was written and a node for each status change`.
- §Decision: each status a record takes is a status-change node, added and never changed

The situation: a retired record is accepted, not proposed, so it cannot be marked Abandoned. A proposal that only retires holds nothing that `Abandon a proposal §2` can mark, and nothing then records that it closed.

```
The one where Ola abandons a proposal that only retires
Rule: (none settles it)
Given the architectural decision "Back up the records database every night" stands
  And on 2 December Ola proposed its retirement, with the reason "The service does no backup."
  And the options are:
      (a) the proposal takes status changes of its own: Abandoned, or Accepted, at the stamp of the record change that closes it; its edges, the reason included, are kept
      (b) abandoning deletes the proposal's retirement edges; a proposal left with no record is deleted with them
When Ola abandons the proposal on 3 December
  And Mara asks on 5 December what became of the record's retirement
Then (a) the recs files show the proposal Abandoned since 3 December, with its reason; the decision still stands
   | (b) nothing in the records says a retirement was ever proposed; the decision still stands
```

Question: at the Then, (a) or (b)?

Recommendation: (a). It is how `Keep the history of the records as the time each record was written and a node for each status change` keeps a record's history; a closed proposal stays readable as an abandoned record does; and Q5 and Q6 need a proposal's open and close stamps. It means a proposal is Accepted or Abandoned, words the ubiquitous language defines for a record (invalidated sentence 6): candidate words, or successors of `Abandoned` and `Accepted`, would come back for agreement.

### Q3. Can one record sit in two open proposals?

We are in `UC-20261128-r2ff §2b: Change the standing records`.
- §2b: the proposal is deferred, and agreed in a sitting of its own, so several proposals are open at once

`BR-20261128-bz1d §2, §3: A successor replaces only a standing record`
- §2: Mara's successor accepted first, Ola's proposal of her own successor refused
- §3: Ola's successor proposed, Mara's accepted since, Ola's agreement refused

`UC-20261128-r2ff: Change the standing records`, interest i2: no other record keeper's change lost or overwritten.

The situation: two record keepers each propose something for one accepted record, one to retire it and one to supersede it (or both to retire it), while both proposals are open. A proposed record belongs to the proposal that proposed it; this design proposes it belongs to no other.

```
The one where Mara proposes a successor to a record Ola proposed to retire
Rule: Only a standing record is superseded.
Given the architectural decision "Serve the records service over HTTP" stands
  And on 2 December Ola proposed its retirement, with the reason "The service is reached over MCP alone."
  And the options are:
      (a) a record that an open proposal retires or supersedes cannot be retired or superseded by another open proposal
      (b) it can; whichever proposal is agreed first wins, and the other is refused when agreed
When Mara proposes "Serve the records service over MCP", superseding it, on 3 December
  And Ola agrees to her proposal on 4 December
  And Mara agrees to hers on 5 December
Then (a) Mara's proposal is refused on 3 December, naming Ola's proposal; Ola's agreement retires the record
   | (b) Mara's proposal is made; Ola's agreement retires the record; Mara's agreement is refused, naming Ola's retirement
```

Question: at the Then, (a) or (b)? And: does a proposed record belong to exactly one proposal?

Recommendation: (b), and yes. (b) is what `A successor replaces only a standing record §3` already says for two successors, so a retirement behaves as a supersession does; under (a) a deferred proposal would block every other record keeper's change to that record for as long as it stays open.

### Q4. What does a revision do to a record it drops from a proposal?

We are in `UC-20261128-pswg §4: Revise a proposal`.
- §4: the agent revises the proposal, with a successor for each record that holds an invalidated sentence

`UL-20261128-x9mt: Abandoned` (as in Q2); `rework.org` "Change, supersession, citation": a revised record's earlier wording is not kept.

The situation: a revision can add a record to the proposal (a successor for a newly found invalidated sentence) and can leave one out. A record left out is already in the store, Proposed, with its identifier, and another open proposal may cite it. (Changing or removing a retirement, or its reason, is a revision of wording, and leaves no trace, as decided.)

```
The one where Ola drops a business rule from her proposal
Rule: (none settles it)
Given Ola's open proposal proposes the use case "Retire an accepted record" and the business rule "A record is retired with the reason it no longer holds"
  And Mara's open proposal cites the business rule
  And the options are:
      (a) a record left out of a revision is deleted, and its identifier is free again
      (b) a record left out of a revision is Abandoned at the revision's stamp, its text kept and its identifier taken
When Ola revises her proposal on 3 December, leaving the business rule out
Then (a) the business rule is gone, and Mara's proposal cites a record that does not exist
   | (b) the business rule is Abandoned since 3 December, and Mara's proposal cites an abandoned record
```

Question: at the Then, (a) or (b)?

Recommendation: (b). It is what `Abandoned` defines ("a proposed record that was not accepted"); identifiers stay unique for good; and Mara's citation still names a record, which her agreement can refuse or her revision repoint. This also bears on the open item in `rework-material/todo.md` ("a revision that drops a part another proposal cites").

### Q5. How do reads "as of P" treat proposals?

We are in no user workflow: reading the records as of a point is not yet a step of any use case.

`ADR-20261128-agq7 §Consequences: Keep the history of the records as the time each record was written and a node for each status change`
- §Consequences: the records as they stood at any point are read from the times on records and status changes; a revised proposed record carries the time of its revision, and its earlier wordings are not kept

The situation: the standing records as of P are not touched by proposals (decided 3). A proposal as of P is not fully recoverable: a revision after P has replaced its records' wording and its retirements.

```
The one where Mara asks what was open on 2 December
Rule: (none settles it)
Given on 2 December at 09:00 Ola proposed the business rule "A record is retired with the reason it no longer holds" and the retirement of "Back up the records database every night"
  And on 3 December Ola revised the business rule's text and the retirement's reason
  And on 4 December Ola agreed to the proposal
  And the options are:
      (a) proposals are read as of P: those open at P, with what they hold now, each record revised after P marked so
      (b) proposals are read only as they stand now; asking for proposals as of P is refused
When Mara asks for the proposals open as of 2 December at 12:00
Then (a) Ola's proposal, with the 3 December wording, marked "revised after 2 December 12:00"
   | (b) the recs files refuse, saying proposals are read only as they stand now
```

Question: at the Then, (a) or (b)?

Recommendation: (b). No decision rests on a proposal (`Keep the history of the records as the time each record was written and a node for each status change §Consequences` accepts losing earlier wordings for that reason), and (a) shows wording that was not what stood at P. Today `projection KIND --proposed --as-of P` answers from the stamps; under (b) it is refused. Which proposal accepted a record, and when, stays readable now under either option (Q2 (a)).

### Q6. Are the 82 past proposals and the one direct retirement given proposal nodes?

We are in no user workflow: this is the store's migration.

`ADR-20261128-qd7w §Consequences: Write each record change to the records database under one stamp of its own`
- §Consequences: a change is everything recorded at its stamp, and is found by it

`ADR-20261128-szsy §Decision: Take each record change's stamp from Relate's clock, through one clock node`
- §Decision: each record change takes its stamp from the clock node

The situation: 121 records were proposed at 82 stamps with no proposal node; every group was accepted whole at one stamp and none was revised, so each past proposal is exact from the stamps. `ADR-20261015-p3cx` was retired directly, with no proposal.

```
The one where Mara asks which proposal accepted "Change the standing records"
Rule: (none settles it)
Given "Change the standing records" was proposed with 27 other records at 2026-11-29T18:41:50.711125230Z and accepted with them at 2026-11-29T18:41:56.165574518Z
  And the options are:
      (a) a one-time migration writes a proposal node for each of the 82 stamps, made at its Proposed stamp and Accepted at its acceptance stamp, and one for the retirement of "Feature records are written in EARS", made and Accepted at its retirement stamp with its reason; it writes no record and no status change of a record, and takes no stamp of its own
      (b) nothing is migrated; the reads take records proposed at one stamp, with no proposal node, as one proposal, and show the direct retirement as having none
When Mara asks on 5 December
Then (a) the proposal of 29 November 18:41:50, its 28 records, accepted 29 November 18:41:56, read from its node
   | (b) the same answer, worked out by the read from the stamps; every proposal read has two paths, one for records with a proposal node and one for those without
```

Question: at the Then, (a) or (b)?

Recommendation: (a). The derivation is exact today (measured above), so the migration adds nothing that is not already in the stamps, and every read keeps one shape. The migration writes past stamps on nodes it creates, outside the clock node; that the clock is not moved is the point to agree to.

### Q7. How do recs-db's commands take a proposal?

We are in `UC-20261128-gbqx §6: Create a proposal` and `UC-20261128-pswg §4: Revise a proposal`.
- `Create a proposal §6`: the agent proposes the record, with a successor for each record that holds an invalidated sentence
- `Revise a proposal §4`: the agent revises the proposal, with a successor for each record that holds an invalidated sentence

`rework.org` "recs-db": the command set is a starting point; a CLI command's output and help text are a screen (`rework.org` "No interface decision records"), and no UI record yet presents them.

The situation: the agent sends a whole proposal when it creates one; at a revision it may change one record of several.

```
The one where Ola revises one record of a proposal of five
Rule: (none settles it)
Given Ola's open proposal proposes five records and retires one
  And the options are:
      (a) revise takes the whole proposal, as propose does; whatever the file leaves out is dropped (Q4)
      (b) revise takes only what changes: the records replaced or added, each retirement added or reworded, and each record or retirement to drop, named
When Ola rewords one of the five records on 3 December
Then (a) the agent sends a file of all five records and the retirement, one of them reworded
   | (b) the agent sends a file of the one reworded record
```

Question: at the Then, (a) or (b)? And: does `retire ID --reason SENTENCE` stay, as a proposal of that one retirement, beside retirements in a proposal file?

Recommendation: (a), and yes. (a) matches "a revision replaces wholesale" one level up, and a file is the proposal as the record keeper agrees to it; the `revise` endpoint already replaces records wholesale. A lone `retire` keeps the common case, a retirement with its successors drafted later, to one command.

## Next

Once the answers are in: the record changes they imply (the ADRs above, the invalidated sentences), each through `recs-writing-records` at the record keeper's direction; then `recs-writing-plans` for the service and recs-db.
