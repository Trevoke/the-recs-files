# The proposal node in the records service and recs-db (working design)

Draft, 2026-12-01, from `recs-brainstorming`; revised the same day with the record keeper's answers to Q1–Q7 (`rework.org`, "Actors", the paragraph after "Retiring goes through a proposal"; commits 3765109..10ff924). Nothing here is a record change: no record is proposed and nothing is written to the records database. No code and no plan yet. Every name below for a node label, edge type, property, file field or command is a candidate, not agreed, except the prefix TRF, which the record keeper chose.

Records were read through `recs-db` against the running service; `docs/` was not read for records.

## Status of this document

- **Decided**: settled by `rework.org` or by an accepted record; cited where it comes from.
- **Proposed**: implementation-level choices this design makes, which no record needs to hold; open to the record keeper's correction but not waiting on them.
- **Open**: needs the record keeper's decision. Q8–Q12 are framed at the end, in the order the design needs the answers. Q1–Q7 are answered (summary at the end).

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

## Decided

### The node and agreement
1. **A proposal is a node.** It has an edge to each record it proposes and an edge, carrying the reason, to each accepted record it would retire (`rework.org`, 2026-12-01). Candidate names: label `Proposal`, edges `PROPOSES` and `RETIRES {reason}`.
2. **Agreeing accepts the proposal whole, under one stamp** (`rework.org`; `UC-20261128-4wsa §5: Agree to a proposal`; `ADR-20261128-qd7w §Decision: Write each record change to the records database under one stamp of its own`). At that stamp: the proposal takes Accepted; every record it proposes takes Accepted; every record those supersede takes Superseded (as `supersede/3` in `writer.ex` does now); every record it retires takes Retired.
3. **A retirement takes effect only at agreement.** Until then the retired record stays Accepted and standing; a `RETIRES` edge is not a status. Every "Accepted, as of P" read is unchanged by an open retirement.
4. **Only a standing record is superseded, or retired** (`BR-20261128-bz1d: A successor replaces only a standing record`; `BR-20261128-xzqx §4: Only a proposed or an accepted record changes status`). Checked at proposing, at revising and again at agreeing.
5. **One status change per record per record change** (`BR-20261128-wppm: One status change per record per record change`). This already refuses an agreement in which one record would be both superseded and retired.
6. **Validating only reports** (`rework.org` "Actors"; `UC-20261128-e9d1: Validate a proposal against the standing records`): the service adds no validation step; only the write rules bind.
7. **Defer leaves no trace** (`rework.org` "Actors"; `UC-20261128-d79g §4c: Review a proposal`; `UC-20261128-4wsa §3c: Agree to a proposal`). A review and a deferral write nothing.

### Answers of 2026-12-01
8. **A proposal has an identifier of its own** (Q1): the form of a record's identifier with the prefix TRF (The Recs Files), e.g. `TRF-20261202-k3m9`. TRF is a reserved prefix: no category takes it. A proposal is talked about by name, as a pull request is. `ADR-20261128-qd7w §Consequences` ("no second numbering") therefore needs a successor.
9. **A proposal takes status changes of its own, Accepted or Abandoned** (Q2), at the stamp of the record change that closes it, and keeps its edges, the reasons included: a closed proposal stays readable. `UL-20261128-x9mt: Abandoned` and `UL-20261015-x3nr: Accepted` need successors that cover a proposal, or new words (Q10).
10. **Two open proposals may act on one accepted record; the first agreed wins** (Q3), and the other is refused at its agreement, as `BR-20261128-bz1d §3` has it for two successors. **A proposed record belongs to exactly one proposal.**
11. **A record that a revision removes from a proposal is Abandoned at the revision's stamp** (Q4), its text kept and its identifier taken; a citation of it from another open proposal then names an abandoned record (Q11). The wording is "a revision removes a record from the proposal".
12. **A revision replaces a proposed record wholesale, and no earlier wording is kept** (`rework.org` "Change, supersession, citation"; `ADR-20261128-agq7 §Consequences: Keep the history of the records as the time each record was written and a node for each status change`). Rewording or removing a retirement replaces its edge, with no trace.
13. **Proposals are read only as they are now** (Q5). A read of proposals as of P is refused. Which proposal accepted a record, and when, stays readable.
14. **Past proposals are migrated** (Q6): one proposal node for each group of records proposed at one stamp and accepted whole at a later one (82), and one for the direct retirement of `ADR-20261015-p3cx`, with its reason (83 in all). Each takes a TRF identifier dated from its proposal, and status changes at its original stamps. The migration writes no record and no status change of a record, and leaves the clock node where it is.
15. **Every operation uses the fewest tokens** (Q7). A proposal lives in a file; the agent has recs-db read the file and send it, so the proposal's text need never pass through the agent; recs-db sends the smallest information that makes the change. `revise` takes only what changes: the records replaced or added, each retirement added or reworded, and each record or retirement to remove, named. `retire ID --reason SENTENCE` stays, making a proposal of that one retirement.

## Proposed (implementation level)

- **Operations become proposal operations.** A record change carries one proposal operation: create a proposal, revise a proposal, agree to a proposal, abandon a proposal. The record-level `accept`, `abandon` and `retire` operations go: a status changes only through a proposal. One proposal per record change follows from decided 2 and keeps each proposal's outcome at a stamp of its own.
- **An open proposal has no status change.** Decided 9 gives it only Accepted or Abandoned; it carries the stamp of the record change that made it as a property (candidate `recorded_at`, as a record has). Open is "no status change yet".
- **Abandoning a proposal** writes, at one stamp, Abandoned on the proposal and on every record it proposes; the records it would retire are untouched, and its `RETIRES` edges stay.
- **The reason lives on the `RETIRES` edge.** At agreement the Retired status change carries the reason copied from it, so `show` of a retired record reads as `p3cx` does today. (Alternative, if a copy is unwanted: the status change links to its proposal and `show` reads the reason there.)
- **The migration** is a one-time task (as `mix recs.load_org` is), run against a stopped service. For each past group it writes the node, its `PROPOSES` edges, `recorded_at` at the Proposed stamp and an Accepted status change at the acceptance stamp. For `p3cx` it writes a node made and Accepted at the retirement stamp, with a `RETIRES` edge carrying the reason. Identifiers: TRF, the UTC date of the Proposed stamp, four characters drawn as `ADR-20261026-77gd §Decision: Identify a record by the date it was drafted and four random characters` draws them. It refuses to run where any proposal node exists.
- **The standing reads do not change**: `projection`, `cites`, `cited-by`, `uses`, `search`, `context`, `check citations`, and the Cypher read's "Accepted, as of P".

## Write rules

Each is a named Cypher statement in `service/priv/rules/`, with its test in `service/test/rules/`. Names are candidates.

Changed:
- `identifier_form`: also checks a proposal's identifier, `TRF-YYYYMMDD-xxxx`; TRF is not among the categories `change.ex` accepts.
- `identifier_unique`: covers proposal identifiers with record identifiers (or apart, if TRF is only ever a proposal's).
- `retirement_gives_reason`: checks the reason on each `RETIRES` edge written at the stamp (proposing or revising), not on the Retired status change.
- `supersedes_standing`: gains its retirement twin, that every record a proposal retires is Accepted, at proposing, revising and agreeing; at agreement this is what makes the first agreed proposal win (decided 10).
- `revise_only_proposed`: refuses a revision of a closed proposal, and a revision that replaces a record of another proposal.
- `status_move`: for a proposal, no status change, then exactly one of Accepted or Abandoned; nothing after.

Added:
- `accepted_whole`: at an agreement's stamp, the proposal is Accepted, every record it proposes takes Accepted and every record it retires takes Retired; no record takes Accepted or Retired at that stamp outside it.
- `abandoned_whole`: at an abandonment's stamp, the proposal is Abandoned and every record it proposes takes Abandoned; no record it retires changes status.
- `removed_record_abandoned`: at a revision's stamp, each record the revision removes takes Abandoned, and only those.
- `one_proposal_to_a_record`: each proposed record has exactly one proposal that proposes it.
- `one_proposal_to_a_change`: a record change makes, revises, agrees to or abandons one proposal.
- Per Q11: `accepted_cites_standing`, that a record accepted cites only records standing at the agreement or accepted with it.

Kept as they are: `referenced_record_exists`, `cited_section_exists`, `citing_part_exists`, `one_status_change_per_change`.

## recs-db

Governed by decided 15: recs-db reads files and sends them; what passes through the agent is identifiers, stamps and refusals.

| Command | Sends | Prints |
|---|---|---|
| `propose FILE` | the file: its records (each with any `supersedes`) and its retirements (identifier, reason) | `TRF-… proposed at STAMP` |
| `supersede FILE` | as `propose`, checking each record names what it supersedes | as `propose` |
| `retire ID --reason SENTENCE` | a proposal of that one retirement | as `propose` |
| `revise TRF-… FILE [--dry-run]` | the file: records to replace or add, retirements to add or reword, records and retirements to remove, by identifier | `TRF-… revised at STAMP`, and each record removed, by identifier, as Abandoned |
| `accept TRF-…` / `abandon TRF-…` | the identifier | `TRF-… accepted at STAMP` / `abandoned at STAMP` |
| `proposals` | — | each open proposal: its identifier, and how many records it proposes and retires |
| `proposal TRF-…` | — | its status, each record it proposes by record name, each record it retires by record name with its reason; no record text (`show ID` gives that) |
| `check form FILE` | as `propose`, dry run | one line, or the refusals |
| `show ID` | — | as now, plus the open proposal that proposes or retires it, by identifier |

A refusal prints each rule and the identifiers it names, nothing more. `projection KIND --proposed` stays; with `--as-of` it is refused (decided 13).

Two things the token constraint touches that are not the service's: who draws a TRF identifier (Q9), and whether the agent relays a proposal's text at review (Q12).

## Candidate architectural decisions

1. **Hold each proposal as a node that links the records it proposes and the accepted records it would retire.** Context: a retirement proposes no new record; the options were a pending status change on the record, a separate retirement record, and a proposal node. Consequences: a proposal takes its own Accepted or Abandoned status changes and keeps its edges (decided 9); a proposed record belongs to one proposal (decided 10). Cites `ADR-20261128-agq7`.
2. **Identify a proposal by TRF, the date it was made and four random characters.** Kept apart from 1, so each has one reason to change, and apart from `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`, whose Decision speaks of records and their files; it cites `77gd` for the form and the draw. Who draws, and so which date, is Q9. (Folding it into 1 is the other choice: one fewer record, two reasons to change.)
3. **Successor of `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`.** Its Decision stands; its Consequences change: a change is still everything recorded at its stamp, and no change node is kept, but a proposal, spanning the record changes from its making to its close, is named by an identifier of its own, a second numbering beside the stamps.
4. **Send a record change as the least that makes it, read from a file by recs-db** (decided 15). An architectural decision by the placement test: "fewest tokens" and "the text never passes through the agent" would retire if the record keeper did not work through an LLM agent (`ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills`, which it would cite). Whether it is one record or a consequence of `6w7y` is for the drafting.
5. **Migrate past proposals to proposal nodes at their original stamps, outside the clock node.** Candidate only: it may instead be a Consequence of 1, since it is done once and no code rests on it afterwards. It departs from `ADR-20261128-szsy §Decision: Take each record change's stamp from Relate's clock, through one clock node` once, which is the reason to record it somewhere.

## Record changes these answers imply (drafting checklist)

None is drafted. Each goes through `recs-writing-records` at the record keeper's direction, with its invalidated sentences.

Architectural decisions:
- [ ] ADR 1, the proposal node (new).
- [ ] ADR 2, the TRF identifier (new), after Q9.
- [ ] ADR 3, successor of `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` (its §Consequences).
- [ ] ADR 4, fewest tokens (new), or its place settled.
- [ ] ADR 5, the migration, or a Consequence of ADR 1.

Ubiquitous language (after Q8 and Q10):
- [ ] Successors of `UL-20261015-x3nr: Accepted` and `UL-20261128-x9mt: Abandoned` covering a proposal, or new words (Q10).
- [ ] `UL-20261026-3m08: Identifier` ("The part of a record name that tells one record from every other: its category's prefix…"): a TRF identifier is no record's and TRF is no category's. A successor, or the proposal's identifier stays a realization word in ADR 2.
- [ ] Per Q8 (a): a word for a proposal's identifier and title together, as `UL-20261028-wm45: Record name` is for a record; candidates only.

Use cases (invalidated sentences):
- [ ] `UC-20261128-4wsa: Agree to a proposal`, success guarantee: "Every record of the proposal stands, and every record it supersedes is superseded, in one record change." Omits what it retires.
- [ ] `UC-20261128-4wsa §5a: Agree to a proposal` and `UC-20261128-e9d1 §1, §1a: Validate a proposal against the standing records`: "supersedes" only; "supersedes or retires".
- [ ] The precondition "Every record of the proposal is proposed." of `UC-20261128-d79g: Review a proposal`, `UC-20261128-pswg: Revise a proposal`, `UC-20261128-4wsa: Agree to a proposal`, `UC-20261128-va65: Abandon a proposal` and `UC-20261128-e9d1: Validate a proposal against the standing records`: a retired record is accepted. Candidate: "The proposal is open." (wording depends on Q10).
- [ ] `UC-20261128-va65 §2: Abandon a proposal` ("The recs files mark every record of the proposal Abandoned.") and its success guarantee ("Every record of the proposal is Abandoned."): the proposal is Abandoned too, and a record it would retire stays Accepted.
- [ ] `UC-20261128-pswg: Revise a proposal`: no step or extension says a revision removes a record from the proposal, or that the record removed is Abandoned; its success guarantee ("The proposal holds the revised records…") says nothing of them.
- [ ] Callers of the above that cite their sections, as the sweep finds them (`UC-20261128-r2ff: Change the standing records`, `UC-20261128-d79g: Review a proposal`; the draft supersede-and-retire's records).

Business rules:
- [ ] `BR-20261128-xzqx: Only a proposed or an accepted record changes status`: its rule names a record's moves only; a proposal's (none, then Accepted or Abandoned) need a rule, in a successor or a new rule. Its §3 ("When Ola retires it / Then its status moves to Retired") holds if "retires" reads as the agreement; to confirm.
- [ ] `BR-20261128-bz1d: A successor replaces only a standing record`: an example for a retirement losing to a successor agreed first (decided 10), in a successor, or a rule of its own for retirements.
- [ ] A rule that a record a revision removes is Abandoned (decided 11), new.
- [ ] A rule that a proposed record belongs to one proposal (decided 10), new.
- [ ] Per Q11: a rule that an accepted record cites only standing records, new; it cites `BR-20261128-5hxk: Only standing records count in a decision`.
- [ ] The draft `BR-20261201-12m5: A record is retired with the reason it no longer holds` (supersede-and-retire): its examples say "the recs files propose its retirement"; still true.

UI records:
- [ ] `UI-20261128-5qtt: The reply that shows a proposal` (and its draft successor `UI-20261201-r9dj`): names no proposal identifier; per Q12, shows each record's text.
- [ ] `UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned`: abandoning now takes a proposal, so the refusal is that the proposal is already Accepted or Abandoned.
- [ ] A UI record for recs-db's output at each step it serves, if CLI output is a screen here (`rework.org` "No interface decision records"); none exists.

Unblocked elsewhere:
- [ ] Draft supersede-and-retire Q1: option (a) is now realizable.
- [ ] `rework-material/todo.md` "Later": "Service: hold a pending retirement in a proposal" becomes this card; "a revision that drops a part another proposal cites" is decided 11 with Q11.

Realization left behind (not records): recs-db's usage text; `writer_test.exs` "a retirement carries its reason"; the `retire`, `accept` and `abandon` paths of `change.ex`, `writer.ex` and `cli.ex`; `org_load.ex`, which proposes and accepts by record identifier.

## Open questions, framed

One situation each, in the order the design needs them. Cards follow `rework.org` "Framing a question".

### Q8. Does a proposal have a title?

We are in `UC-20261128-4wsa §1: Agree to a proposal` and `UC-20261128-va65 §1: Abandon a proposal`.
- `Agree to a proposal §1`: the record keeper asks the agent for a proposal to agree to
- `Abandon a proposal §1`: the record keeper tells the agent which proposal to abandon

`UL-20261028-wm45: Record name`: a record's identifier and its title, together: what bounds what is said to that record and gives its context.

`rework.org` "Actors" (2026-12-01): a proposal is talked about by name, as a pull request is.

The situation: a TRF identifier alone is a code to look up, as a record's identifier is; a pull request is named by its number and its title together.

```
The one where Mara asks which proposal to agree to
Rule: (none settles it)
Given two proposals are open: TRF-20261202-k3m9, which retires "Back up the records database every night", and TRF-20261202-7wqa, which proposes three business rules on retirement
  And the options are:
      (a) a proposal has a title of its own, given in its file, and is named by its identifier and title together
      (b) a proposal has no title; it is named by its identifier, shown with the record names of what it proposes and retires
When Mara asks the agent on 3 December which proposals are waiting
Then (a) "TRF-20261202-k3m9: Stop promising nightly backups" and "TRF-20261202-7wqa: Retire a record only with its reason"
   | (b) "TRF-20261202-k3m9 (retires ADR-…: Back up the records database every night)" and "TRF-20261202-7wqa (proposes BR-…, BR-…, BR-…)"
```

Question: at the Then, (a) or (b)?

Recommendation: (a). It is how a pull request and a record are both named, so a reply that cites a proposal reads as one that cites a record; under (b) a proposal of ten records has no short name. It costs one line in the file and a word, candidate, for a proposal's identifier and title together.

### Q9. Who draws a proposal's identifier?

We are in `UC-20261128-gbqx §6: Create a proposal`.
- §6: the agent proposes the record, with a successor for each record that holds an invalidated sentence

`ADR-20261026-77gd §Decision: Identify a record by the date it was drafted and four random characters`
- §Decision: the UTC date it was drafted and four characters drawn by a command the agent runs

The situation: a record's identifier is drawn while it is drafted, so a draft can cite it. A proposal is made when it is sent; the migration dates past proposals from their proposal.

```
The one where Ola drafts over midnight
Rule: (none settles it)
Given Ola starts drafting a proposal on 1 December at 23:50 UTC
  And the options are:
      (a) the agent draws the identifier as it drafts, as for a record, and writes it into the file: TRF-20261201-…
      (b) the service draws it when the proposal is made, dated from the stamp of the record change that makes it, and recs-db prints it: TRF-20261202-…
When recs-db sends the proposal on 2 December at 00:10 UTC
Then (a) the proposal is TRF-20261201-…, and the file carried its name before it was sent
   | (b) the proposal is TRF-20261202-…, dated as the migrated ones are, and the file carries no identifier
```

Question: at the Then, (a) or (b)?

Recommendation: (b). The one writer draws and checks it against every identifier at once, the date reads as when the proposal was made (as the migration dates them), and the agent spends no call drawing it; `revise` and `accept` take it from what `propose` printed. Under (a) a draft can name its proposal before it is sent, which no step needs.

### Q10. Which words for a proposal's outcome?

We are in `UC-20261128-4wsa §5: Agree to a proposal` and `UC-20261128-va65 §2: Abandon a proposal`.
- `Agree to a proposal §5`: the recs files accept the proposal whole
- `Abandon a proposal §2`: the recs files mark every record of the proposal Abandoned

`UL-20261015-x3nr: Accepted`: the status of a record the record keeper has agreed to.
`UL-20261128-x9mt: Abandoned`: the status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
`BR-20261128-qmrt: A concept goes by one term`.

The situation: a proposal now takes Accepted or Abandoned (decided 9); both words are defined for a record only.

```
The one where Ola's proposal is agreed
Rule: A concept goes by one term.
Given Ola's proposal TRF-20261202-7wqa proposes three business rules
  And the options are:
      (a) successors widen both words:
          Accepted (candidate): "The status of a record, or of a proposal, the record keeper has agreed to."
          Abandoned (candidate): "The status of a proposed record, or of a proposal, that was not accepted. Its text stands as written and its identifier stays taken."
      (b) a proposal's outcome has words of its own, the record's words unchanged:
          Agreed (candidate): "The status of a proposal the record keeper has agreed to."
          Dropped (candidate): "The status of a proposal closed without the record keeper's agreement."
When Mara agrees to it on 4 December
Then (a) the proposal and its three rules are each Accepted at one stamp
   | (b) the proposal is Agreed, and its three rules Accepted, at one stamp
```

Question: at the Then, (a) or (b)?

Recommendation: (a). The record keeper's verdict is one concept, whether on a record or on the proposal that holds it, and the user goals already say "Agree to a proposal" and "Abandon a proposal"; (b) gives one concept two words. The successors cascade to what uses the two terms only where a sentence becomes untrue (`rework.org`: a use follows the term's lineage).

### Q11. Can an agreement accept a record that cites a record not standing?

We are in `UC-20261128-4wsa §5b: Agree to a proposal`.
- §5b: a write rule refuses the acceptance

`BR-20261128-5hxk: Only standing records count in a decision`; `BR-20261128-2j6n: No citation joins a missing record or section` (it refuses only a record or section that does not exist).

The situation: a revision now Abandons a record it removes (decided 11), and two proposals can be open at once (decided 10), so a record about to be accepted can cite one that is abandoned, or only proposed.

```
The one where Ola removes a rule Mara's use case cites
Rule: A decision rests on standing records alone.
Given Ola's open proposal proposes the business rule "A record is retired with the reason it no longer holds"
  And Mara's open proposal proposes a use case whose step 2 cites that rule
  And the options are:
      (a) an agreement is refused where a record it accepts cites a record that is neither standing nor accepted with it
      (b) the agreement goes through; check citations reports the citation afterwards
When Ola revises her proposal on 3 December, removing the rule from it, so that it is Abandoned
  And Mara agrees to her proposal on 4 December
Then (a) the recs files refuse the acceptance, naming the abandoned rule; Mara revises her use case
   | (b) Mara's use case stands, its step 2 citing an abandoned rule
```

Question: at the Then, (a) or (b)?

Recommendation: (a). It is `Only standing records count in a decision` enforced where it binds, and it also stops a record from standing on another proposal's record that is still only proposed. A record that becomes non-standing later, by a supersession, is still the sweep's and `check citations`' to find, as now.

### Q12. At review, does the proposal's text pass through the agent?

We are in `UC-20261128-d79g §3: Review a proposal`.
- §3: the agent shows the record keeper the proposal, with each sentence it invalidates and its replacement

`UI-20261128-5qtt: The reply that shows a proposal`: gives each proposed record by its record name, then its text exactly as the records database holds it.

`rework.org` "Actors" (2026-12-01): every operation uses the fewest tokens; the proposal's text need never pass through the agent.

The situation: the agent writes the proposal to a file and recs-db sends it, so its text need not enter the agent; showing it at review, as `The reply that shows a proposal` has it, puts all of it through the agent once more.

```
The one where Mara reviews a proposal of twelve records
Rule: (none settles it)
Given Ola's proposal TRF-20261202-7wqa proposes twelve records and invalidates five sentences
  And the options are:
      (a) the agent reads each record from the records database and shows its text in its reply, as now
      (b) recs-db writes the proposal, with its records' text, to a file the record keeper opens; the agent's reply gives the record names, the invalidated sentences with their replacements, and the file's path
When Mara asks the agent for the proposal on 3 December
Then (a) the reply holds the twelve records' text and the five sentences
   | (b) the reply holds twelve record names, the five sentences and a path; the twelve texts reach Mara through the file alone
```

Question: at the Then, (a) or (b)?

Recommendation: (b), if the record keeper's harness shows a file beside the conversation; the agent still reads any record it reasons about. Under (b) `The reply that shows a proposal` gets a successor, and the invalidated sentences, which are the agent's own judgement, stay in the reply.

## Answered (Q1–Q7, 2026-12-01)

For the frames, see this file at commit ff71d33. Recorded in `rework.org`, "Actors".
- Q1, how a proposal is named: (a), an identifier of its own, prefix TRF (decided 8).
- Q2, a proposal's outcome: (a), status changes of its own, edges kept (decided 9).
- Q3, one record in two open proposals: (b), the first agreed wins; a proposed record belongs to one proposal (decided 10).
- Q4, a record a revision removes: (b), Abandoned (decided 11).
- Q5, proposals as of P: (b), read only as they are now (decided 13).
- Q6, past proposals: (a), migrated (decided 14).
- Q7, revise: (b), only what changes, with the fewest tokens throughout; `retire` stays (decided 15).
