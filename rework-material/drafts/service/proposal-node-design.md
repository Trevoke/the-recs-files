# The proposal node in the records service and recs-db (working design)

Draft, 2026-12-01, from `recs-brainstorming`. Revised twice the same day with the record keeper's answers: Q1–Q7 (commits 3765109..10ff924) and Q8–Q12 (commits 339edf2..e9f7d5d), all in `rework.org`, "Actors", the paragraph after "Retiring goes through a proposal". Nothing here is a record change: no record is proposed and nothing is written to the records database. No code and no plan yet. Every name below for a node label, edge type, property, file field or command is a candidate, not agreed, except the prefix TRF and the words "proposal context", which the record keeper chose.

Records were read through `recs-db` against the running service; `docs/` was not read for records. Old identifiers are used throughout, since no record is renumbered yet.

## Status of this document

- **Decided**: settled by `rework.org` or by an accepted record; cited where it comes from.
- **Proposed**: implementation-level choices this design makes, which no record needs to hold; open to the record keeper's correction but not waiting on them.
- **Open**: Q13 is framed at the end. Q1–Q12 are answered (summary at the end).

## Why

`rework.org` ("Actors", 2026-12-01): "The store holds each proposal as a node that links the record changes submitted together: an edge to each record it proposes, and an edge carrying the reason to each accepted record it would retire; agreeing accepts the proposal whole, under one stamp", option (a) over a pending status change on the record and over a separate retirement record.

The service today has no proposal:
- `propose` writes records with a Proposed status change; nothing groups the records proposed together except their shared stamp.
- `accept` and `abandon` take record identifiers, any set of them, so one acceptance can take part of a proposal, or parts of two.
- `retire` writes a Retired status change at once (`service/lib/recs_service/change.ex`, `@moves`), outside any proposal, so a retirement cannot wait for the record keeper's agreement, as `UC-20261128-r2ff var 1: Change the standing records` and the draft `Retire an accepted record §5` need.

## The store as it stands (measured 2026-12-01)

- 121 records: 95 Accepted, 25 Superseded, 1 Retired; none Proposed or Abandoned, so no proposal is open. By kind: ADR 27, BR 9, F 27, UC 9, UI 5, UL 35, UW 9.
- 82 distinct stamps carry a Proposed status change. Each group of records proposed at one stamp was accepted whole, at one later stamp. No record was ever revised.
- One retirement, written directly: `ADR-20261015-p3cx` Retired at `2026-11-28T21:08:24.606156560Z`, its reason on the status-change node.
- Old identifiers inside the store, beyond edges: in the text of 36 records, in the text of 54 parts of 24 records, and in the `used_by` field of 3 records. Edges join nodes, not identifiers, so they carry none.
- Old identifiers outside the store (files with a match / matches): `rework.org` 1/25; `rework-material/` 40/6,270; `rework-analyses/` 2/16; `docs/` 96/459; `skills/` 2/4; `.claude/skills/` 11/13; `AGENTS.md` 1/4; `CONTRIBUTING.md` 1/1; `evals/` 14/179; `service/` 23/242 and `recs_db/` 1/49, all test fixtures and test data in the old form, not citations; no code comment in `service/lib` or `recs_db/lib` cites one.

## Decided

### The node and agreement
1. **A proposal is a node.** It has an edge to each record it proposes and an edge, carrying the reason, to each accepted record it would retire. Candidate names: label `Proposal`, edges `PROPOSES` and `RETIRES {reason}`.
2. **Agreeing accepts the proposal whole, under one stamp** (`UC-20261128-4wsa §5: Agree to a proposal`; `ADR-20261128-qd7w §Decision: Write each record change to the records database under one stamp of its own`). At that stamp: the proposal takes Accepted; every record it proposes takes Accepted; every record those supersede takes Superseded; every record it retires takes Retired.
3. **A retirement takes effect only at agreement.** Until then the retired record stays Accepted and standing. Every "Accepted, as of P" read is unchanged by an open retirement.
4. **Only a standing record is superseded, or retired** (`BR-20261128-bz1d: A successor replaces only a standing record`; `BR-20261128-xzqx §4: Only a proposed or an accepted record changes status`), checked at proposing, revising and agreeing.
5. **One status change per record per record change** (`BR-20261128-wppm: One status change per record per record change`); this refuses one record both superseded and retired in one agreement.
6. **Validating only reports** (`UC-20261128-e9d1: Validate a proposal against the standing records`); only the write rules bind.
7. **Defer leaves no trace** (`UC-20261128-d79g §4c: Review a proposal`; `UC-20261128-4wsa §3c: Agree to a proposal`).

### Identity
8. **Every record and every proposal is identified by its kind's prefix and a number from that kind's own sequence**: `UC-1`, `BR-1`, `ADR-1`, `TRF-1`. TRF (The Recs Files) is the proposal's reserved prefix. The service, as the one writer, draws the next number; numbers increase and are never repeated. This supersedes `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`, whose reason, records drafted apart colliding at a merge, goes with the one writer.
9. **A proposal has a title, written in its file**: `TRF-1: Stop promising nightly backups`. People talk and type the identifier; the agent always writes the identifier with the title.
10. **A proposal is talked about by name, as a pull request is.** `ADR-20261128-qd7w §Consequences` ("no second numbering") needs a successor.

### The proposal context
11. **Proposals belong to a bounded context of their own, the proposal context.** In it, Accepted and Abandoned are a proposal's statuses, defined there; the record context keeps `UL-20261015-x3nr: Accepted` and `UL-20261128-x9mt: Abandoned` as they stand. A UL record names its bounded context, and `BR-20261128-qmrt: A concept goes by one term` holds within each context. The bounded contexts need a home in the records now, the proposal context first. Which other words move into it is settled word by word.

### Proposals over time
12. **A proposal takes status changes of its own, Accepted or Abandoned**, at the stamp of the record change that closes it, and keeps its edges and reasons.
13. **Proposals are independent.** Each has its own set of records; a proposed record belongs to exactly one proposal; a record of a proposal cites only standing records or records of the same proposal, never a record proposed in another. A change that needs another proposal's proposed record is a proposal holding that record itself.
14. **Two open proposals may act on one accepted record; the first agreed wins**, and the other is refused at its agreement, as `BR-20261128-bz1d §3` has it for two successors. (Whether a proposal that only *cites* that record is refused too is Q13.)
15. **A record that a revision removes from a proposal is Abandoned at the revision's stamp**, its text kept and its number taken. Say "a revision removes a record from the proposal".
16. **A revision replaces a proposed record wholesale, and no earlier wording is kept** (`ADR-20261128-agq7 §Consequences: Keep the history of the records as the time each record was written and a node for each status change`). Rewording or removing a retirement replaces its edge, with no trace.
17. **Proposals are read only as they are now.** A read of proposals as of P is refused. Which proposal accepted a record, and when, stays readable.

### Tokens and review
18. **Every operation uses the fewest tokens.** A proposal lives in a file; the agent has recs-db read the file and send it, so the proposal's text need never pass through the agent; recs-db sends the smallest information that makes the change. `revise` takes only what changes. `retire ID --reason SENTENCE` stays, making a proposal of that one retirement.
19. **At review, recs-db writes the proposal, with its records' text, to a file the record keeper opens**; the agent's reply gives the record names, the invalidated sentences with their replacements, and the file's path (to start with; the conversation about `UI-20261128-5qtt: The reply that shows a proposal` is still to have).

### The migration
20. **One migration writes the proposal nodes and renumbers the records.** A proposal node for each past proposal (82) and one for the direct retirement of `ADR-20261015-p3cx`, with its reason; status changes at their original stamps; the clock node left where it is. Every existing record is renumbered, and every citation of an old identifier is repointed.

## Proposed (implementation level)

### Operations
- A record change carries one proposal operation: make, revise, agree to or abandon a proposal. The record-level `accept`, `abandon` and `retire` operations go.
- An open proposal has no status change; it carries the stamp it was made at (candidate `recorded_at`) and its title.
- Abandoning writes, at one stamp, Abandoned on the proposal and on every record it proposes; records it would retire are untouched; its edges stay.
- The reason lives on the `RETIRES` edge; at agreement the Retired status change carries a copy, so `show` of a retired record reads as `p3cx` does today.

### Numbers
- **Sequences.** One node per prefix (candidate `Sequence {prefix, last}`), read and set in the change's transaction, as the clock node is. The one writer applies changes one at a time, so no two changes draw one number; a refused or dry-run change rolls back and draws nothing, so the sequence has no gaps from them. A record abandoned keeps its number.
- **Records in a file before they have numbers.** A new record's number exists only once the service draws it, but a proposal's records cite one another and its successors name what they supersede. The file names each new record by a handle of its own (candidate: `?1`, `?2`, …, unique within the file), in its fields and in the citations in its text; the service draws the numbers, replaces every handle in the text and the edges in the same transaction, and answers with the handle-to-identifier pairs; recs-db writes them back into the file. `revise` then names records by their identifiers, and new ones by fresh handles. Nothing passes through the agent but the pairs.
- **A record's number follows its kind**, so a successor of another kind (a business rule superseding a feature) takes its own kind's next number.

### The migration
- A one-time task (as `mix recs.load_org` is), run against a stopped service, in one transaction; it refuses to run where any proposal node or sequence node exists, and writes no stamp through the clock.
- **Proposal numbers**: TRF-1 to TRF-83, in the order of their Proposed stamps (`p3cx`'s retirement in its place by its stamp). Titles: the migration has no file to read them from; candidate titles are drafted per proposal and agreed with the migration (most are one record: its title can serve).
- **Record numbers**: within each kind, in the order of the old identifiers (the date drafted, then the four characters), so each projection keeps its order: ADR-1…27, BR-1…9, F-1…27, UC-1…9, UI-1…5, UL-1…35, UW-1…9. Superseded and retired records are numbered too.
- **The old identifier stays findable.** Each renumbered record keeps it as a property (candidate `former_id`); `show`, `cites`, `cited-by`, `uses` and `lineage` take an old identifier and answer for the record that carries it, saying it was renumbered; `search` matches it. Lineage cannot carry it: a renumbering supersedes nothing. The property is never written again after the migration, and no new record has one.
- **Repointed by the migration (inside the store)**: every old identifier in record text, part text and fields (`used_by`), replaced by the new one; the citation's title and sections are untouched. Edges need nothing. Records keep their `recorded_at` and their status changes.
- **The mapping**: the migration writes the old-to-new pairs to a file in the repository (candidate `rework-material/renumbering.tsv`), so a sweep outside the store reads them without the service.
- **Left to a sweep (outside the store)**, through `recs-writing-records`, each at the record keeper's direction: `AGENTS.md`, `CONTRIBUTING.md`, `skills/`, `.claude/skills/` (the installed seed, reinstalled from `skills/` rather than swept), `evals/`. `service/` and `recs_db/` test data change with the code that changes the identifier form, as fixtures, not citations.
- **Not repointed**: `docs/` (a stale snapshot, already not read for records); `rework.org`, which holds the record keeper's decisions and is theirs to repoint or leave, with the mapping beside it; `rework-material/` drafts and `rework-analyses/`, each repointed when it is next worked on, or left as history; git history.

## Write rules

Each is a named Cypher statement in `service/priv/rules/`, with its test in `service/test/rules/`. Names are candidates.

Changed:
- `identifier_form`: `^<PREFIX>-[1-9][0-9]*$`, for records by kind and for proposals with TRF; TRF is no category of `change.ex`.
- `identifier_unique`: as now, over records and proposals; with drawn numbers it guards the sequence, and the migration.
- `retirement_gives_reason`: checks the reason on each `RETIRES` edge written at the stamp.
- `supersedes_standing`: gains its retirement twin: every record a proposal retires is Accepted at proposing, revising and agreeing. At agreement this is what makes the first agreed proposal win (decided 14).
- `revise_only_proposed`: refuses a revision of a closed proposal, and of another proposal's record.
- `status_move`: for a proposal, no status change, then exactly one of Accepted or Abandoned, and nothing after.
- `referenced_record_exists`: a handle left unreplaced is refused as a missing record.

Added:
- `accepted_whole`: at an agreement's stamp, the proposal is Accepted, every record it proposes takes Accepted, every record it retires takes Retired; no record takes Accepted or Retired at that stamp outside it.
- `abandoned_whole`: at an abandonment's stamp, the proposal is Abandoned and every record it proposes takes Abandoned; no record it retires changes status.
- `removed_record_abandoned`: at a revision's stamp, each record the revision removes takes Abandoned, and only those.
- `one_proposal_to_a_record`: each proposed record has exactly one proposal that proposes it.
- `one_proposal_to_a_change`: a record change makes, revises, agrees to or abandons one proposal.
- `proposal_cites_its_own_or_standing` (decided 13): at proposing and revising, every record of the proposal cites, calls, uses or imports only records standing at the stamp or records of the same proposal. Per Q13 it may run at agreement too.
- `number_drawn`: each record and proposal made at the stamp took the next number of its sequence.

Dropped: `accepted_cites_standing` in its Q11 form (closed by decided 13).

Kept as they are: `cited_section_exists`, `citing_part_exists`, `one_status_change_per_change`.

## recs-db

Governed by decided 18: recs-db reads and writes files; what passes through the agent is identifiers, titles, stamps, paths and refusals.

| Command | Sends | Prints |
|---|---|---|
| `propose FILE` | the file: title, records (handles, any `supersedes`), retirements (identifier, reason) | `TRF-n: title proposed at STAMP`; writes the handle-to-identifier pairs into the file |
| `supersede FILE` | as `propose`, checking each record names what it supersedes | as `propose` |
| `retire ID --reason SENTENCE [--title TITLE]` | a proposal of that one retirement | as `propose` |
| `revise TRF-n FILE [--dry-run]` | records to replace (by identifier) or add (by handle), retirements to add or reword, records and retirements to remove, and a new title if any | `TRF-n revised at STAMP`, each record removed as Abandoned; writes new pairs into the file |
| `accept TRF-n` / `abandon TRF-n` | the identifier | `TRF-n: title accepted at STAMP` / `abandoned at STAMP` |
| `proposals` | — | each open proposal: `TRF-n: title`, and how many records it proposes and retires |
| `proposal TRF-n` | — | its status, each record by record name, each retirement by record name with its reason; no record text |
| `proposal TRF-n --file PATH` | — | writes the proposal, with every record's text, to PATH for the record keeper (decided 19); prints the path |
| `check form FILE` | as `propose`, dry run | one line, or the refusals |
| `show ID` | — | as now, plus the open proposal that proposes or retires it (`TRF-n: title`); an old identifier answers for the renumbered record |

A refusal prints each rule and the identifiers it names. `projection KIND --proposed` stays; with `--as-of` it is refused (decided 17). `retire` takes a title, or uses "Retire " and the record's title (candidate).

## Candidate architectural decisions

1. **Hold each proposal as a node that links the records it proposes and the accepted records it would retire.** Context: a retirement proposes no new record; the options were a pending status change, a separate retirement record, and a proposal node. Consequences: a proposal takes its own Accepted or Abandoned (decided 12), has its own records (decided 13), and is read only as it is now (decided 17). Cites `ADR-20261128-agq7`.
2. **Number each kind of record, and proposals, from a sequence of its own that the service draws.** Supersedes `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`. Context: 77gd's reason was records drafted apart colliding; one writer now applies every change. Consequences: an identifier is short to say and type; a draft cannot know its records' numbers, so a file names them by handles; a projection in identifier order lists records in the order they were proposed; a record proposed and abandoned leaves a gap. The TRF-dated identifier ADR of the previous version of this design is dropped: TRF is the proposal's prefix in this one.
3. **Successor of `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`.** Decision stands; Consequences change: a change is everything recorded at its stamp and no change node is kept, but records and proposals are numbered, a numbering beside the stamps.
4. **Send a record change as the least that makes it, from a file recs-db reads and writes** (decided 18, 19). Would retire if the record keeper did not work through an LLM agent; cites `ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills`. It covers the review file too.
5. **Migrate the store once: proposal nodes at their original stamps, and every record renumbered in place.** It departs once from `ADR-20261128-szsy §Decision: Take each record change's stamp from Relate's clock, through one clock node` (past stamps outside the clock) and from `ADR-20261128-zvqv §Decision: Every change to an accepted record supersedes it` (accepted records' text edited in place, their identifiers replaced, without a successor). Consequence: read as of a point before the migration, a record shows its new identifier and repointed text; its old wording is not kept, only its old identifier. Recording this is what stops the in-place edit from reading as a precedent.
6. Bounded contexts are UL taxonomy rather than an ADR; their home is in the checklist below.

## Record changes these answers imply (drafting checklist)

None is drafted. Each goes through `recs-writing-records` at the record keeper's direction, with its invalidated sentences. Order: the identifier ADR and the migration first (every later record is written with new numbers), then the proposal context, then the rest.

Architectural decisions:
- [ ] ADR 2, sequence numbers, superseding `ADR-20261026-77gd`.
- [ ] ADR 5, the migration.
- [ ] ADR 1, the proposal node.
- [ ] ADR 3, successor of `ADR-20261128-qd7w`.
- [ ] ADR 4, fewest tokens.
- [ ] Records citing `77gd` repointed to ADR 2 by the sweep (`cited-by` at drafting).

Ubiquitous language and the proposal context:
- [ ] A home for bounded contexts. Candidates: (a) a UL record per bounded context, defining it, and an edge from each UL record to its context; (b) a field on each UL record naming its context, the contexts listed by the UL projection's first tier (`rework.org` "Where a record change lives": the UL projection read in two tiers); (c) a record kind of its own. To bring to the record keeper.
- [ ] The proposal context's own Accepted and Abandoned: two new UL records in it. Candidate wordings: Accepted, "The status of a proposal the record keeper has agreed to, every record of it accepted with it."; Abandoned, "The status of a proposal closed without the record keeper's agreement. Its records are abandoned with it; its edges and reasons stay."
- [ ] Every existing UL record names its context (the record context), by its successor or by the migration; how depends on the home.
- [ ] Candidate words to move into the proposal context, each settled one by one: `UL-20261128-2rd1: Proposal`, `UL-20261128-s1m6: Record change`, `UL-20261128-yyb8: Invalidated sentence`, `UL-20261015-qzvs: Proposed`, `UL-20261015-5wrg: Successor`, and the verbs revise, defer and agree (not yet UL records).
- [ ] `UL-20261026-3m08: Identifier` ("its category's prefix, then what is unique to it in that category"): still true of `UC-1`; "a record's file" in it is stale since records live in the store. Whether a proposal's identifier is an Identifier is a proposal-context question.
- [ ] A word for a proposal's identifier and title together, as `UL-20261028-wm45: Record name` is for a record (candidates only).

Use cases (invalidated sentences):
- [ ] `UC-20261128-4wsa: Agree to a proposal`, success guarantee: omits what the proposal retires, and that the proposal is Accepted.
- [ ] `UC-20261128-4wsa §5a: Agree to a proposal` and `UC-20261128-e9d1 §1, §1a: Validate a proposal against the standing records`: "supersedes" only.
- [ ] The precondition "Every record of the proposal is proposed." of `Review a proposal`, `Revise a proposal`, `Agree to a proposal`, `Abandon a proposal`, `Validate a proposal against the standing records`: a retired record is accepted. Candidate: "The proposal is open."
- [ ] `UC-20261128-va65 §2: Abandon a proposal` and its success guarantee: the proposal is Abandoned, and a record it would retire stays Accepted.
- [ ] `UC-20261128-pswg: Revise a proposal`: no step says a revision removes a record from the proposal, and that the record is Abandoned.
- [ ] `UC-20261128-gbqx: Create a proposal`: a proposal is made with a title; a successor may not rest on another proposal's proposed record (decided 13); whether a step or an extension says so.
- [ ] `UC-20261128-ezb8: Draft a record in its category's form`: a record drafted has no number until proposed.
- [ ] Callers of the above, as the sweep finds them.

Business rules:
- [ ] `BR-20261128-xzqx: Only a proposed or an accepted record changes status`: a proposal's own moves, in the proposal context, as a new rule.
- [ ] `BR-20261128-bz1d: A successor replaces only a standing record`: a retirement losing to an earlier agreement (decided 14), as a successor or a rule of its own; and per Q13, a proposal that cites the record.
- [ ] New: a record a revision removes is Abandoned (decided 15).
- [ ] New: a proposed record belongs to one proposal, and cites only standing records or records of its own proposal (decided 13).
- [ ] `BR-20261128-wppm §2` ("When Ola proposes it and accepts it in one record change"): still true; to check against one proposal per change.
- [ ] Examples across the business rules name records by title, not identifier; checked, nothing to repoint beyond what the migration does.

UI records:
- [ ] `UI-20261128-5qtt: The reply that shows a proposal` (and the draft `UI-20261201-r9dj`): to the review file and the reply of decided 19, and the proposal named `TRF-n: title`; the conversation is still to have.
- [ ] `UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned`: the refusal is now that the proposal is already Accepted or Abandoned.

Elsewhere:
- [ ] `rework.org`'s paragraph holds lines the later answers overtook, for the record keeper to tidy if they choose: "each takes a TRF identifier dated from its proposal"; "The migration writes no record" (it now renumbers every record); "a citation of it from another open proposal then names an abandoned record" (proposals are independent); "they need successors that cover a proposal, or new words" (the proposal context).
- [ ] The draft supersede-and-retire Q1 is now realizable.
- [ ] `rework-material/todo.md` "Later": "hold a pending retirement in a proposal" is this card; "a revision that drops a part another proposal cites" is closed by decided 13.

Realization left behind (not records): recs-db's usage text and `cli_test.exs`; the `retire`, `accept` and `abandon` paths of `change.ex`, `writer.ex` and `cli.ex`; `org_load.ex`; the identifier form in every test fixture.

## Open question, framed

### Q13. Is an agreement refused when a record it accepts cites a record another proposal took out of standing first?

We are in `UC-20261128-4wsa §5a: Agree to a proposal`.
- §5a: a record the proposal supersedes no longer stands, and the recs files refuse the acceptance

`BR-20261128-5hxk: Only standing records count in a decision`
- Rule: a decision rests on standing records alone

`BR-20261128-bz1d §3: A successor replaces only a standing record`
- §3: Ola's successor proposed, Mara's accepted since, Ola's agreement refused, naming Mara's successor

`rework.org` "Change, supersession, citation": a use of a term follows the term's lineage, so a USES edge to a superseded UL record counts as a use of its standing successor; a citation of a section, or of a record whose text it rests on, still needs a successor when what it cites is superseded.

`rework.org` "Actors" (2026-12-01): proposals are independent; two open proposals may act on one accepted record, and the first agreed wins.

The situation: a proposal that only cites a standing record does not act on it, so "first agreed wins" does not reach it. Another proposal supersedes or retires that record and is agreed first. Today `check citations` reports such a citation after the fact, as it does for every record left citing one a later change superseded.

```
The one where Ola's retirement is agreed before Mara's use case
Rule: A decision rests on standing records alone.
Given the business rule "Only standing records count in a decision" stands
  And Mara's open proposal TRF-14 proposes a use case whose step 3 cites that rule
  And Ola's open proposal TRF-15 proposes a successor to that rule
  And the options are:
      (a) an agreement is refused where a record it accepts cites a record that no longer stands, except a USES edge to a UL record whose lineage has a standing successor
      (b) an agreement is refused where a record it accepts cites a record that no longer stands, USES edges included
      (c) the agreement goes through; check citations reports the citation
When Ola agrees to TRF-15 on 4 December
  And Mara agrees to TRF-14 on 5 December
Then (a) the recs files refuse TRF-14, naming the superseded rule and its successor; Mara revises her step 3
   | (b) as (a); and had step 3 only used a UL term Ola renamed, TRF-14 would be refused too
   | (c) Mara's use case stands, its step 3 citing a superseded rule, until a successor repoints it
```

Question: at the Then, (a), (b) or (c)?

Recommendation: (a). An agreement is a decision, and `Only standing records count in a decision` says it rests on standing records; `A successor replaces only a standing record §3` already refuses the same race when Mara's record supersedes the rule rather than citing it, so refusing here keeps "first agreed wins" one rule for acting on and resting on a record. The USES exception is the lineage rule as `rework.org` has it, and is what `check citations` already applies. A retirement has no successor, so a USES edge to a retired UL record is refused too. Under (c) a record would be accepted already citing a record that no longer stands, which the rule says no decision rests on; it is what the sweep exists to catch after a supersession, not something to accept fresh. The write rule would be `proposal_cites_its_own_or_standing` run again at agreement.

## Answered (Q1–Q12, 2026-12-01)

Frames: Q1–Q7 at commit ff71d33, Q8–Q12 at commit 71a4f7b. Recorded in `rework.org`, "Actors".
- Q1, Q8, Q9 (naming): an identifier of its own, `TRF-n`, the number drawn by the service, with a title in the file; every record kind numbered the same way, superseding `77gd` (decided 8–10).
- Q2 (outcome): status changes of its own, edges kept (decided 12).
- Q3 (two proposals, one record): the first agreed wins; a proposed record belongs to one proposal (decided 14, 13).
- Q4 (a record a revision removes): Abandoned (decided 15).
- Q5 (as of P): proposals read only as they are now (decided 17).
- Q6 (past proposals): migrated, now with renumbering (decided 20).
- Q7 (revise): only what changes, fewest tokens throughout; `retire` stays (decided 18).
- Q10 (words): the proposal context (decided 11).
- Q11 (citing a record another proposal removed): dissolved; proposals are independent (decided 13).
- Q12 (review): a file recs-db writes, to start with (decided 19).
