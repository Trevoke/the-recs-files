# The proposal node in the records service and recs-db, and the one-time migration: Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-executing-plans (or recs-subagent-driven-development) to implement this plan task-by-task.

**Goal:** Hold each proposal as a node the service numbers and agrees to whole, number every record from a sequence of its kind, send each record change as its smallest unique representation, and migrate the standing store once onto that shape. Extended on 2026-12-05 (Part 5b, Tasks 57 and 58): a proposal holds each edge it moves, its agreement moves them in place and keeps a node for each move, the reads as of a version undo later moves, and the migration moves the 37 edges of `rework-material/drafts/edge-move/moves.json` at the version that accepted their proposal.

**Architecture:** The service keeps one writer (`RecsService.Writer`) applying one record change at a time under one version. A record change becomes one proposal operation (`propose`, `revise`, `agree`, `abandon`) written by a new module, `RecsService.Proposals`, over the record writes moved out of the writer into `RecsService.RecordWrites`; numbers come from `Sequence` nodes drawn in the change's transaction; each write rule stays a named Cypher statement in `service/priv/rules/`. recs-db sends those operations and prints identifiers, titles, versions and refusals. A mix task, `recs.migrate`, renumbers the store in place, writes the past proposals at their own versions outside the clock node, and links every standing term to its bounded context, in one transaction.

**Tech Stack:** Elixir 1.19 / OTP 28, Bandit + Plug, Boltx over Bolt to `relate serve` (Relate 1.2.0), ExUnit; recs-db is an escript (`recs_db/`).

---

## How to Speak

The ubiquitous language is in the records database, read with `cd recs_db && ./recs-db show ID`. This plan's work touches these defined terms (definitions as the store holds them on 2026-12-02; Handle, Edge, Retirement and Invariant as it holds them on 2026-12-03):

- **Proposal** (`UL-20261202-za86: Proposal`, in the proposal context) — one or more record changes submitted together for the record keeper's agreement.
- **Record change** (`UL-20261202-x1rd: Record change`) — proposing, revising, accepting, abandoning, superseding or retiring a record, written under one version.
- **Version** (`UL-20261202-vjda: Version`) — the time a record change is written, shared by every record and status change in it. The word is "version", never "stamp", in everything this plan adds; existing code that says `stamp` is left for its own sweep (see "Left out").
- **Accepted**, of a proposal (`UL-20261202-6rs9: Accepted`) — the status of a proposal the record keeper has agreed to, every record it proposes accepted with it.
- **Abandoned**, of a proposal (`UL-20261202-71v4: Abandoned`) — the status of a proposal that was not agreed to, every record it proposes abandoned with it.
- **Accepted**, of a record (`UL-20261015-x3nr: Accepted`) — the status of a record the record keeper has agreed to.
- **Abandoned**, of a record (`UL-20261128-x9mt: Abandoned`) — the status of a proposed record that was not accepted; its text stands as written and its identifier stays taken.
- **Proposed** (`UL-20261015-qzvs: Proposed`) — the status of a record written for the record keeper's agreement, before they have given it.
- **Superseded** (`UL-20261015-sc9n: Superseded`), **Retired** (`UL-20261015-t5vd: Retired`) — a withdrawn record that successors replace, or that nothing replaces.
- **Standing record** (`UL-20261015-b7wy: Standing record`) — an accepted record that is not withdrawn.
- **Successor** (`UL-20261015-5wrg: Successor`) — a record that replaces one or more superseded records.
- **Identifier** (`UL-20261026-3m08: Identifier`) — its category's prefix, then what is unique to it in that category: here, a number from that category's sequence (`UC-1`, `TRF-13`).
- **Record name** (`UL-20261028-wm45: Record name`) — a record's identifier and its title together. A proposal's identifier and title together are its name (`rework.org`, 2026-12-02).
- **Citation** (`UL-20261015-aycy: Citation`), **Section** (`UL-20261027-1z2h: Section`).
- **Term** (`UL-20261015-jvrn: Term`) — a word the ubiquitous language defines within one bounded context.
- **Bounded context** — a record of its own kind, prefix BC (`ADR-20261203-tjg9: Each term and each bounded context is a record of its own`); a term is linked to its bounded context by a `BELONGS_TO` edge.
- **Handle** (`UL-20261203-f8qy: Handle`, in the proposal context) — the name a proposal gives a record it proposes, until the record has an identifier.
- **Edge** (`UL-20261205-6e7v: Edge`) — what the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it names.
- **Retirement** (`UL-20261203-ecyy: Retirement`, in the proposal context) — an accepted record a proposal would retire, with the reason the proposal gives.
- **Invariant** (`UL-20261203-s9e9: Invariant`) — a condition that every value of the type a data description defines meets, each one a section of that data description. No rule of this plan is an invariant.
- Words agreed with the proposal-node draft (`rework.org`, 2026-12-02: "The proposal-node draft is agreed, its candidate words with it"): **open** (a proposal with no status yet; a plain word, not a term), **what now needs attention**, **TRF** (the proposal's reserved prefix), `BELONGS_TO`.
- Words agreed with the direction repair (`rework-material/drafts/edge-direction-repair/edge-direction-repair.md`, accepted 2026-12-03 "with the candidate words"): **edit list** (the migration's input beside the pairs file: each entry one edge of one standing record dropped or added, or one field removed, with the text of the record that changes with it), **points to** (what a category may cite), **chain** (a run of edges), **loop**.
- Names in code this plan introduces, from the design (`rework-material/drafts/service/proposal-node-design.md`), each an implementation name and no term: the label `Proposal`, the edges `PROPOSES` and `RETIRES {reason}`, the label `Sequence {prefix, last}`, the record property `former_id`, the operation names `propose`, `revise`, `agree`, `abandon`. Rule files are named after the business rule they hold, in snake case, as `a_term_belongs_to_one_bounded_context.cypher` is.

Use them exactly, in code, tests and commit messages. Coin nothing; where a task seems to need a word not listed here, stop and ask.

## Do Not Modify

- The records database at `/home/stag/.local/share/recs/store`, and the service running on port 4790 against it, until Task 42, which the foreman runs with the record keeper's go. No task before Task 42 restarts that service on this plan's code, and no record change is written to that store between the start of this plan and Task 42: a proposal written by the new code would create `Sequence` nodes, and the migration refuses a store that has them.
- `rework.org`, `docs/`, `AGENTS.md`, `CONTRIBUTING.md`, `skills/`, `.claude/skills/`, `evals/`.
- `rework-material/drafts/proposal-node/` and `rework-material/drafts/service/proposal-node-design.md`.
- `rework-material/drafts/edge-move/`, `moves.json` included.

No record is written by an executor. Tasks 1, 2 and 40 are the foreman's, through `recs-writing-records`, at the record keeper's direction. If any task seems to require changing a record, STOP and raise it with the record keeper. The plan does not proceed around it.

## Reading List

Read before executing any task, in this order, with `cd recs_db && ./recs-db show ID` (the reading copy, identical in text, is `rework-material/drafts/proposal-node/proposal-node.md`):

1. `UC-20261204-hdbh: Change the standing records` — the summary use case this plan serves.
2. `UC-20261205-1hf3: Create a proposal`, `UC-20261205-75td: Revise a proposal`, `UC-20261205-h9yd: Agree to a proposal`, `UC-20261204-h6dt: Abandon a proposal`, `UC-20261204-h940: Review a proposal` — the user goals whose "the recs files" steps the service realizes.
3. `ADR-20261204-15qf: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` — the node, agreement whole, retirement only at agreement, proposals independent, read only as they are now.
4. `ADR-20261204-2p6t: Number each kind of record, and proposals, from a sequence of its own that the service draws` — sequences, TRF, handles.
5. `ADR-20261203-t91j: Write each record change to the records database under a version of its own`; `ADR-20261203-f2k0: Take each record change's version from Relate's clock, through one clock node`; `ADR-20261203-462c: Pass each version between the service and its clients as a string, to the nanosecond`.
6. `ADR-20261204-3ayh: Send each record change as its smallest unique representation` — what recs-db sends.
7. `ADR-20261203-tjg9: Each term and each bounded context is a record of its own` — the BC kind and the edge.
8. `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions` — the migration. Its successors since end in `ADR-20261205-w0s5: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`, which adds the edit list and the rewrite of citations as edges in double brackets; the tasks below that predate it keep their citations of the first.
9. The business rules the write rules hold: `BR-20261203-8rrx: A successor replaces only a standing record`, `BR-20261203-r6hv: A proposal retires only a standing record`, `BR-20261203-3nxp: A proposal is accepted or abandoned once`, `BR-20261204-66qx: A record a revision removes from its proposal is abandoned`, `BR-20261203-31qg: A proposed record belongs to one proposal`, `BR-20261204-69jk: A proposal has a title`, `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`, `BR-20261203-fkvg: No citation joins a missing record or section`, `BR-20261203-kn0t: Only a proposed or an accepted record changes status`, `BR-20261204-425a: One status change per record per record change`, `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`, `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`.
10. The UI records whose replies the refusal rows must be able to fill: `UI-20261203-4prr: The reply that tells the record keeper a record no longer stands`, `UI-20261203-nv78: The reply that tells the record keeper the proposal is already accepted or abandoned`, `UI-20261203-0r5b: The reply that tells the record keeper why a write rule refused a change`, `UI-20261205-fkzc: The reply that shows a proposal`.
11. `rework.org`, "Actors", the paragraph after "Retiring goes through a proposal", to its end (the 2026-12-02 additions: one bounded context per term, a term with none refused, Core domain, and the answers to this plan's two questions, commits c3e3a99 and da4a4a6).
12. The design, `rework-material/drafts/service/proposal-node-design.md`, for the implementation-level choices; where it and `rework.org` disagree, `rework.org` wins.

## Cataloged-Text Ordering

No task writes text a UI record holds. The UI records above hold the agent's replies; the service and recs-db give the rows those replies are filled from (record names, versions, reasons, successors), and the tests assert those rows. recs-db's printed lines hold no UI record yet (see "Also open").

## Gates

Some tasks wait on the record keeper. Each gated task says so in its heading; do not start it until the gate is open.

- **Gate A — the I/O format spoke.** The form of the proposal file recs-db reads and writes, and of the review file it writes, is an I/O format spoke (`rework.org`, 2026-12-02). Open since 2026-12-05: Task 1 is done (see it). Tasks 34, 35 and 36, rewritten to the spoke in Part 5c with Tasks 62–76, no longer wait on it.
- **Gate B — the bounded-context rules in the records.** "A term is never linked to two bounded contexts" and "a term that belongs to no bounded context is refused" are decided in `rework.org` (2026-12-02) and held by no record; `a_term_belongs_to_one_bounded_context.cypher` (43a620b) was built without one. Task 2 drafts the record. Task 43 waits on it.
- **Gate C — the titles of the migrated proposals.** `A proposal has a title` holds for the 84 proposals the migration writes; no record gives their titles. Task 40 brings candidate titles to the record keeper; Task 42 waits on their agreement.
- **Gate D — the record keeper's go for the real migration** (Task 42), after the dry run (Task 41) is shown to them.
- **Gate E** — the text of an imports edge that moves (Task 56); see "The move of an edge (extension of 2026-12-05)". Gate A is open.

Order: Parts 1–4 in sequence, but for Tasks 23 and 24; Tasks 30–33 after Task 29; Tasks 37–39 after Task 29; Tasks 40–42 after Task 39. Until Task 34 (and Task 35 for `revise`) lands, recs-db's `propose`, `supersede`, `revise` and `check form` still send the old body, which the service refuses after Task 16. Task 43 comes after Task 42, in a worktree of its own. Tasks 23 and 24 are written in Part 3 with the other write rules and land after Task 43, in its worktree: the standing records break both rules until the migration's edit list is applied, and features and user workflows break them after it (Part 3, "What breaks the two rules"). Part 5b (Tasks 44–55, Task 53 folded into Part 5c) after Task 33, in order but for Task 56, which waits on Gate E; then Part 5c, in this order: Tasks 62–72, 34, 73, 74, 75, 35, 36, 76; then Task 37; Tasks 59, 60, 61 and 57, in that order, after Task 39; Task 58 runs inside Tasks 41 and 42, and comes last.

## Settled by the record keeper

The plan's two questions are answered in `rework.org` (2026-12-02, commits c3e3a99 and da4a4a6):

- **Question 1, (b).** Setting up the recs files proposes Core domain as a new project's first proposal, and the record keeper agrees to it. The service writes no record of its own accord.
- **Question 2, closest to (b).** The agent places each term, never the service. Drafting a term, the agent asks the record keeper whether it is a new term and, if so, whether it goes into Core domain or needs a new bounded context, and writes the term's edge into the proposal file as answered. While the bounded context is still called Core domain, the agent reminds the record keeper to give it a better name.

So the service only refuses a term with no bounded context (Task 43), switched on once the migration has linked every standing term. It never links a term to a bounded context and never writes Core domain.

The service refuses a proposal whose records break `A record has edges only to its own category and the categories its category points to` or `No chain of edges leads back to the record it starts from`, naming the rule and the edge, and checks only the proposal's records, never the whole store (`rework.org`, record keeper, 2026-12-03, over reporting the break at review). Tasks 23 and 24 build them so.

## The move of an edge (extension of 2026-12-05)

This plan is extended, rather than followed by a second plan, because the move of an edge lands inside three things it already builds, and must land before the last of them:

- the proposal operations (Tasks 5, 8, 11): a proposal holds each edge it moves (`DD-20261205-4a3p §v6, §v7: A proposal is its title, the records it proposes, the records it would retire and the edges it moves`), and the service refuses a member it does not read (`IO-20261205-1dbe: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves`), so `moves` is parsed beside `records` and `retires`;
- the agreement (Task 9): the move is made "at the version that accepts the proposal" (`ADR-20261205-rpn5 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place`), in the agreement's one record change (`UC-20261205-h9yd: Agree to a proposal`, success guarantee);
- the migration (Tasks 37–42): the 37 edges of `rework-material/drafts/edge-move/moves.json` belong to a proposal already accepted on the standing store (proposed at 2026-12-05T22:11:10.013638978Z, accepted at 2026-12-05T22:11:12.719318239Z, `rework-material/todo.md`). The migration writes that proposal as a node "at their original versions and outside the clock node" (`ADR-20261205-w0s5 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`), and its moves are made at its accepting version (`ADR-20261205-rpn5 §Decision`). Nothing writes to the standing store before Task 42 ("Do Not Modify"), and after it a version comes only through the clock node (`ADR-20261205-w0s5 §Consequences`), so a pass after the migration would move the 37 edges at a version that accepted nothing. The one-time pass is therefore part of the migration's one transaction (Task 57), built on the agreement's move (Task 49), and checked last (Task 58).

A second plan run after this one would find the migration done without the moves, and no version left to make them at.

### Reading List for Part 5b, Task 57 and Task 58

Read with `cd recs_db && ./recs-db show ID`, in this order:

1. `ADR-20261205-rpn5 §Decision, §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place` — which edges move, when, to what, and which never move.
2. `ADR-20261205-70qm §Decision, §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge` — the node for each move, and a read as of a point undoing each later move, latest first.
3. `ADR-20261205-s1v8 §Consequences: Every change to what an accepted record says supersedes it` — an accepted record's status, and where its edges point, with its text where it cites them, are all that change.
4. `ADR-20261205-fpbt §Decision, §Consequences: A record's text cites each of its edges without the record name of the record it names` and `IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets` — the edge in the text, recs-db filling in the record name, the service rewriting the text where it moves the edge.
5. `IO-20261203-tjhx: A block is read whole, from its begin line to its end line` — no edge is read inside a block.
6. `ADR-20261204-15qf §Decision, §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` — the node; two open proposals acting on one accepted record, the first agreed to wins; proposals read only as they are now.
7. `DD-20261205-sm8f §v1, §v2: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`; `DD-20261205-4a3p §v6, §v7: A proposal is its title, the records it proposes, the records it would retire and the edges it moves`; `DD-20261204-6wqv: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`.
8. `IO-20261205-1dbe: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves` — the `moves` member.
9. `IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves`; `IO-20261205-qk7r: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`; `IO-20261205-3y5e: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`; `IO-20261205-5j1p: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`.
10. `UC-20261205-yjez §1, §2: Send a proposal`; `UC-20261205-75td §4: Revise a proposal`; `UC-20261205-h9yd §5, §5a, §6: Agree to a proposal` and its success guarantee; `UC-20261205-4thk §2, §2b: Validate a proposal against the standing records` (the agent's, not the service's); `UC-20261205-wa17 §8: Find what a proposal changes`.
11. `UI-20261205-fkzc: The reply that shows a proposal` ("Moved edges") and `UI-20261205-6ae8: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` — the rows the service and recs-db give them.
12. `BR-20261205-712e §1, §3: An updated edge goes to the successor and sections that carry what its record rests on`; `BR-20261203-5x6q §4, §5: A proposal's records rest only on standing records and on one another`; `BR-20261203-fkvg: No citation joins a missing record or section`.
13. `UL-20261205-6e7v: Edge`.
14. `rework.org`, the paragraph from "There is no lineage" to "standing records outside the change keep the word until they next change"; `rework-material/drafts/edge-move/edge-move.md` (accepted), "The edges this proposal moves" and "Dry run".

### Words

Terms this extension touches, beside those of "How to Speak": **Edge** (`UL-20261205-6e7v: Edge`) — what the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire; it may name sections of the record it names. Words the accepted records hold, used as they hold them: **move of an edge**, **an edge moves**, never "a move" alone in prose (it already names a status's change); **where the text cites it**; **in double brackets**; `cited` (the grammar rule of `IO-20261205-azj6`); `EdgeMove`, `moves`, `edge`, `successor`, `sections` (`DD-20261205-sm8f`, `IO-20261205-1dbe`); `Move` (the heading word of the proposal, revision and review files); **Moved edges**.

Names in code this extension introduces, each an implementation name built from those words and no term (the record keeper may rename any before Task 45; the report that brought this plan lists them):
- the label `EdgeMove`, for both nodes below, always matched through its relationship;
- `(:Proposal)-[:MOVES {order}]->(:EdgeMove)`: a move of an edge the proposal holds, with `record`, `rel`, `from` (the key of the part that holds the edge, or null), `to` and `edge_sections` (the edge as it stands), `successor` (the identifier drawn for the record it moves to) and `sections`;
- `(:Record)-[:EDGE_MOVE]->(:EdgeMove)`: the node `ADR-20261205-70qm §Decision` keeps for each move of an edge, joined to the record that holds the edge, with the properties above and `at` (the version), `order` (its place among the moves of that version), and three lists of one entry per place the text was rewritten: `keys` (`""` for the record's text, `part:` and a part's key, `field:` and a field's name), `offsets` (where the rewritten edge starts, in the text after the rewrite) and `cited` (the edge as the text cited it before). Added and never changed;
- the module `RecsService.EdgeMoves` (the pure rewrite and undo), and `recs.migrate`'s flag `--moves`.

Each is a property node joined by a relationship, as `StatusChange` is, and no `Edge`: the write rules and reads that walk `CITES`, `USES`, `CALLS`, `IMPORTS` and `BELONGS_TO` never see them.

### How the plan reads what the records leave to the build

- The edge a move names is found by its record, its kind, the part that holds it, the record it names and its sections compared as sets. A move is held by the proposal as the record keeper read it; the service draws no move of its own and finds none missing: that is the agent's (`UC-20261205-4thk §2, §2b`), and an agreement the record keeper makes anyway (`UC-20261205-h9yd §4a2`) leaves an edge it does not move where it was, for `check citations` and the agreement's answer (Task 25) to show.
- At proposing, a move whose record does not stand, whose edge the record does not hold, whose record the same proposal supersedes or retires, or whose successor does not supersede the record the edge names is malformed (`DD-20261205-sm8f`: "an edge of a standing record"; `DD-20261205-4a3p §v6`; `ADR-20261205-rpn5 §Decision`: the edges of a withdrawn record are never moved). A move to a section its successor lacks is refused by `cited_section_exists` (`BR-20261203-fkvg`), the move passed to it as a citation.
- The text is rewritten where it cites the edge: each occurrence in double brackets, outside a block, naming the edge's record with the edge's sections, in the span of the part that holds the edge (or, for an edge the whole record holds, in no span of a part holding its own edge to that record), in the record's text, in that part's text and in a field whose text holds it. Parts and fields are verbatim spans of the record's text (measured 2026-12-05 on `UC-20261205-h9yd`: every part's text is found in the record's text).

### Gates of this extension

- **Gate E — the text of an imports edge.** Task 56 waits on the record keeper's answer (see "Also open").
A place in a standing record's text that names a record it has no edge to is settled by the record keeper (`rework.org` line 60, 2026-12-05, commit 3cc3c1b): the edge to the successor that stands, as if the edge had been there and moved; the record keeper asked where a split or a successor that no longer carries what the record rested on leaves it unclear; a made-up identifier stays as text. Task 61.

A move of an edge of a record that no longer stands at the agreement is settled by `ADR-20261204-15qf §Consequences` (the first agreed to wins; a move of an edge acts on the accepted record that holds it): the acceptance is refused (`UC-20261205-h9yd §5a`, back to 4), Task 50.

Gate A is open: the I/O format spoke Task 1 was to draft stands as `IO-20261205-825k`, `IO-20261205-qk7r`, `IO-20261205-3y5e` and `IO-20261205-5j1p`.

### Also open (one line each; not framed)

- A move of an imports edge: whether the service rewrites `import «…»` inside a data description's Lean block, a block in which no edge is read (`IO-20261205-azj6`, `IO-20261203-tjhx`), as it rewrites an edge in double brackets (Gate E, Task 56).
- `UC-20261205-h9yd §5a: Agree to a proposal` names only a record the proposal supersedes or retires, so its wording does not name the refusal Task 50 builds from `ADR-20261204-15qf §Consequences`, and no business rule holds it; a later record change, not this plan's to make.
- A place in a withdrawn record's text that names a record it has no edge to (109 outside blocks on 2026-12-05): the record keeper's answer of 2026-12-05 speaks of standing records only, so Task 61 leaves them unchanged and listed. Inside blocks, `DD-20261205-4a3p`'s Lean imports name `DD-20261203-hfmb` and `DD-20261203-18ke`, its imports edges `DD-20261204-6wqv` and four others: Gate E's.
- Tasks 1–43 were repointed on 2026-12-05 from the records the edge-move proposal superseded to their successors, and Part 6 gained `ADR-20261205-w0s5`'s rewrite of citations as edges in double brackets (Tasks 59, 60) and the edge a standing record's unedged citation takes (Task 61).
- `search --as-of` matches the text as it stands, not as of the version.
- A proposal accepted on the standing store before Task 42, on the code from before this plan, moves no edge; its edges are not in `moves.json`, and Task 58's count changes with it.

## Also open (one line each; not framed)

- `Agree to a proposal §6` read as written lists the agreed proposal's own successors among the standing records that supersede what it superseded; Task 25 builds it as written.
- recs-db's printed lines have no UI record, though `rework.org` ("Placement between UI and SG") makes a CLI command's output a screen; the plan keeps them to identifiers, titles, versions and rule rows.
- `retire` takes `--title` and refuses to send without one, as `A proposal has a title §2` refuses a proposal under no title; the design's default title ("Retire " and the record's title) is not built.
- The org loader (`mix recs.load_org`) writes the identifiers drafted in `docs/`, which `ADR-20261204-2p6t §Decision` rules out; Task 16 removes it.
- The design's rules `accepted_whole`, `abandoned_whole`, `removed_record_abandoned` and `number_drawn` check only what the writer itself writes; this plan tests that behaviour in the writer instead and builds no rule for them.

## Left out

- The sweep of "stamp" to "version" in the existing code (`RecsService.Stamp`, `$stamp` in the existing rule files, "stamp" in test names) goes through `recs-writing-records` at the record keeper's direction. This plan adds `version` beside it and passes both `stamp` and `version` to the rules.
- Sweeps of old identifiers outside the store (`ADR-20261202-2ay3 §Consequences`).
- Redrafting Supersede and Retire, the skills, and AGENTS.md.
- Core domain's proposal when the recs files are set up: the setup use case (`rework-material/todo.md`, "Later") and the skills.
- The agent's question of where a new term goes, and its reminder to rename Core domain: the skills, and a successor of `UC-20261203-4y25 §2a3: Draft a record in its category's form`.

## Conventions for every task

- Work in a worktree (`recs-using-git-worktrees`), under `.worktrees/`. `W` below is its root.
- `.relate` is not in the worktree. Every service test run sets `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate`. Written below as `$RB`:
  `export RB=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate`
- Service tests: `cd $W/service && RECS_RELATE_BIN=$RB mix test [FILE]`. recs-db tests: `cd $W/recs_db && mix test`.
- Each task ends with the full suites green. A task that ends at a count other than its "Expected" stops and reports the difference; it does not adjust tests to reach the number.
- Code comments: only a citation line, as AGENTS.md says. The plan names, in prose, which record each new module or rule realizes; the executor writes the citation comment against the code once it exists.
- Commit each task alone: `git add` the task's files, then `git commit -F -` with the message given. End every commit message with:
  ```
  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_015f8R6h9WupNrVXvbKgeu1P
  ```
- Do not rebuild or run `recs_db/recs-db` in the main tree. The escript in the worktree may be built for checks against a throwaway service only.

## Test counts

Service: 126 at the start. recs-db: 27 at the start. Each task gives the count it ends at. With Part 5b and Tasks 59, 60 and 57 in, every service Expected below already counts them: Part 5b adds 54 before Task 37, Tasks 59, 60, 61 and 57 add 25 after Task 39; Task 56 adds 2 wherever it lands. recs-db: since 2026-12-05 the recs-db tasks of Parts 5b and 5c give their count as the previous count plus the tests they add, Part 5c having moved Tasks 34–36 after Part 5b.

---

## Part 0 — Records first

### Task 1: Draft the I/O format spoke for the proposal file and the review file (foreman; opens Gate A)

Done: the spoke stands as `IO-20261205-825k`, `IO-20261205-qk7r`, `IO-20261205-3y5e` and `IO-20261205-5j1p` (accepted 2026-12-05); Gate A is open.

**Records:** `ADR-20261204-3ayh: Send each record change as its smallest unique representation`; `ADR-20261204-2p6t §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`; `UI-20261205-fkzc: The reply that shows a proposal`; `BR-20261204-69jk: A proposal has a title`.

Not an executor's task. The foreman runs `recs-writing-records` with the record keeper.

**Step 1:** Draft, under `rework-material/drafts/io-proposal-file/`, the IO record(s) that say:
- the form of a proposal file: its title; each new record by its handle, with kind, title, text, fields, parts, citations (to a handle or an identifier, with sections and the part that cites), and what it supersedes; each retirement by identifier and reason; how the handles are written in a record's text; and how recs-db writes the handle-to-identifier pairs back into the file after the service answers;
- the form of a revision file: the records it replaces (by identifier) or adds (by handle), each retirement added or reworded, each record or retirement removed, and a new title if any;
- the form of the review file recs-db writes for `proposal TRF-n --file PATH`: the proposal's name and status, each record by record name with its text, each retirement by record name with its reason.

The service side of this plan takes the payload of Task 5 whatever the file's form; the spoke decides only how recs-db maps a file to that payload and back.

**Step 2:** `check form` it against a throwaway store, as the proposal-node draft's "Dry run" did.

**Step 3:** Bring it to the record keeper with its invalidated sentences. On agreement, propose and accept it through the current service (before Task 42), or through the migrated one (after), as the foreman judges with the record keeper. Gate A opens when it stands.

### Task 2: Draft the bounded-context business rule (foreman; opens Gate B)

**Records:** `ADR-20261203-tjg9: Each term and each bounded context is a record of its own`; `rework.org` (2026-12-02).

Not an executor's task. The foreman drafts with `recs-writing-records` the business rule(s) for: a term belongs to exactly one bounded context; a term with none is refused. The rule binds what the service is sent; it places no term and writes no bounded context (see "Settled by the record keeper"). Gate B opens when it stands.

---

## Part 1 — The service, beside what it does now

The record-level operations (`propose`/`revise` of a record by identifier, `accept`, `abandon`, `retire` by identifier) keep working until Task 16, so every existing test stays green while the proposal operations are built beside them.

### Task 3: Draw numbers from a sequence of each kind

**Records:** `ADR-20261204-2p6t §Decision, §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`.

**Files:**
- Create: `service/lib/recs_service/sequence.ex`
- Create: `service/test/recs_service/sequence_test.exs`

**Step 1: Write the failing test**

```elixir
defmodule RecsService.SequenceTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Relate, Sequence}

  defp draw(conn, prefix) do
    {:ok, n} = Relate.transaction(conn, fn tx -> Sequence.draw(tx, prefix) end)
    n
  end

  test "each prefix draws 1, 2, 3 from a sequence of its own", %{conn: c} do
    assert [1, 2, 3] == for(_ <- 1..3, do: draw(c, "UL"))
    assert 1 == draw(c, "TRF")
    assert 4 == draw(c, "UL")
  end

  test "a number drawn in a rolled-back transaction is drawn again", %{conn: c} do
    assert 1 == draw(c, "BR")

    {:error, :undone} =
      Relate.transaction(c, fn tx ->
        2 = Sequence.draw(tx, "BR")
        Relate.rollback(tx, :undone)
      end)

    assert 2 == draw(c, "BR")
  end

  test "the last number drawn is kept on one node per prefix", %{conn: c} do
    draw(c, "ADR")
    draw(c, "ADR")

    assert [%{"prefix" => "ADR", "last" => 2}] ==
             rows!(c, "MATCH (s:Sequence) RETURN s.prefix AS prefix, s.last AS last")
  end
end
```

**Step 2: Run it to see it fail**

Run: `cd $W/service && RECS_RELATE_BIN=$RB mix test test/recs_service/sequence_test.exs`
Expected: FAIL, `RecsService.Sequence.draw/2 is undefined`.

**Step 3: Write the minimal implementation**

```elixir
defmodule RecsService.Sequence do
  alias RecsService.Relate

  @draw """
  MERGE (s:Sequence {prefix: $prefix}) ON CREATE SET s.last = 0
  SET s.last = s.last + 1
  RETURN s.last AS n
  """

  def draw(tx, prefix) do
    [%{"n" => n}] = Relate.query!(tx, @draw, %{prefix: prefix})
    n
  end
end
```

The executor adds the citation line of `ADR-20261204-2p6t §Decision` above `draw/2`.

**Step 4: Run the tests**

Run: `RECS_RELATE_BIN=$RB mix test`
Expected: 129 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/sequence.ex service/test/recs_service/sequence_test.exs
git commit -F - <<'EOF'
Draw each record's and proposal's number from a sequence

ADR-20261204-2p6t: Number each kind of record, and proposals, from a
sequence of its own that the service draws. One Sequence node per
prefix, read and set in the change's own transaction, so a refused
change draws nothing.
EOF
```

### Task 4: Take a numbered identifier beside the dated one

**Records:** `ADR-20261204-2p6t §Decision`. Transitional: Task 17 drops the dated form.

**Files:**
- Modify: `service/priv/rules/identifier_form.cypher`
- Modify: `service/test/rules/identifier_form_test.exs`

**Step 1: Write the failing test** (append to the module)

```elixir
  test "takes an identifier of its kind's prefix and a number", %{conn: c} do
    {:ok, _} =
      RecsService.Relate.transaction(c, fn tx ->
        RecsService.Relate.query!(tx, """
        CREATE (:Record:UL {id: 'UL-12', kind: 'UL', title: 't', text: 't',
                            recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
        """)

        rows =
          RecsService.Relate.query!(
            tx,
            File.read!(Path.join(RecsService.Rules.dir(), "identifier_form.cypher")),
            %{"stamp" => "2026-12-03T00:00:00.000000001Z"}
          )

        RecsService.Relate.rollback(tx, rows)
      end)
    |> then(fn {:error, rows} -> assert rows == [] end)
  end
```

**Step 2: Run it to see it fail**

Run: `RECS_RELATE_BIN=$RB mix test test/rules/identifier_form_test.exs`
Expected: FAIL, the rule returns `[%{"record" => "UL-12", ...}]`.

**Step 3: Write the minimal implementation** — `service/priv/rules/identifier_form.cypher`:

```cypher
MATCH (r:Record)
WHERE r.recorded_at = datetime($stamp)
  AND NOT r.id =~ ('^' + r.kind + '-[0-9]{8}-[0-9a-hjkmnp-tv-z]{4}$')
  AND NOT r.id =~ ('^' + r.kind + '-[1-9][0-9]*$')
RETURN r.id AS record, r.kind AS kind
ORDER BY record
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 130 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/identifier_form.cypher service/test/rules/identifier_form_test.exs
git commit -F - <<'EOF'
Take a numbered identifier beside the dated one

ADR-20261204-2p6t: Number each kind of record, and proposals, from a
sequence of its own that the service draws. The dated form stays
until every test sends proposals; a later change drops it.
EOF
```

### Task 5: Parse a record change as one proposal operation

**Records:** `ADR-20261204-3ayh §Decision, §Consequences: Send each record change as its smallest unique representation`; `ADR-20261204-15qf §Decision`; `BR-20261204-69jk §1, §2: A proposal has a title`; `UL-20261202-za86: Proposal` (one or more record changes).

The payload, which Task 1's spoke maps a file onto (a JSON object, one per record change):

```json
{"op": "propose", "title": "Define a quote",
 "records": [{"handle": "?quote", "kind": "UL", "title": "Quote", "text": "...",
              "fields": {}, "parts": [], "cites": [{"to": "BC-2", "rel": "BELONGS_TO"}],
              "supersedes": []}],
 "retires": [{"id": "ADR-4", "reason": "..."}]}
{"op": "revise", "proposal": "TRF-7", "title": "optional new title",
 "records": [{"id": "UL-36", ...}, {"handle": "?rule", ...}],
 "retires": [{"id": "ADR-4", "reason": "reworded"}],
 "remove": ["UL-37", "ADR-9"]}
{"op": "agree", "proposal": "TRF-7"}
{"op": "abandon", "proposal": "TRF-7"}
```

A record in `propose` is named by a handle; in `revise`, by its identifier (replaced) or a handle (added). A handle is `?` followed by lowercase letters, digits and hyphens (`^\?[a-z0-9-]+$`), e.g. `?quote` (`rework.org`, 2026-12-03, over any string that does not begin like an identifier), so it never begins like an identifier. `remove` names records of the proposal or records it retires.

**Files:**
- Modify: `service/lib/recs_service/change.ex`
- Create: `service/test/recs_service/change_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.ChangeTest do
  use ExUnit.Case, async: true

  alias RecsService.Change

  defp draft(handle), do: %{"handle" => handle, "kind" => "UL", "title" => "Quote", "text" => "A price offered."}

  test "a proposal is parsed with its title, records by handle and retirements" do
    assert {:ok, %{op: :propose, title: "Define a quote", records: [r], retires: [%{"id" => "ADR-4", "reason" => "Gone."}]}} =
             Change.parse_op(%{"op" => "propose", "title" => "Define a quote", "records" => [draft("?q")],
                               "retires" => [%{"id" => "ADR-4", "reason" => "Gone."}]})

    assert r["handle"] == "?q"
    assert r["id"] == nil
  end

  test "a proposal under no title is malformed" do
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "records" => [draft("?q")]})
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "title" => "  ", "records" => [draft("?q")]})
  end

  test "a new record is named by a handle, not an identifier" do
    assert {:malformed, problems} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [Map.put(draft(nil), "id", "UL-3")]})

    assert Enum.any?(problems, &(&1.at == "change.records[0].handle"))
    assert {:malformed, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft("UL-3")]})
  end

  test "a handle is a question mark and lowercase letters, digits and hyphens" do
    assert {:ok, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft("?quote-2")]})

    for bad <- ["quote", "?", "?Quote", "?a_b", "?a b"] do
      assert {:malformed, problems} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft(bad)]})
      assert Enum.any?(problems, &(&1.at == "change.records[0].handle"))
    end
  end

  test "a retirement gives a reason" do
    assert {:malformed, [%{at: "change.retires[0]"}]} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "retires" => [%{"id" => "ADR-4"}]})
  end

  test "a proposal proposes or retires at least one record" do
    assert {:malformed, [%{at: "change"}]} = Change.parse_op(%{"op" => "propose", "title" => "t"})
  end

  test "an agreement and an abandonment name the proposal" do
    assert {:ok, %{op: :agree, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "agree", "proposal" => "TRF-2"})
    assert {:ok, %{op: :abandon, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "abandon", "proposal" => "TRF-2"})
    assert {:malformed, [%{at: "change.proposal"}]} = Change.parse_op(%{"op" => "agree"})
  end

  test "a revision names records by identifier or handle, and what it removes" do
    assert {:ok, %{op: :revise, proposal: "TRF-2", title: nil, records: [a, b], remove: ["UL-9"]}} =
             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2",
                               "records" => [Map.put(draft(nil), "id", "UL-3"), draft("?n")],
                               "remove" => ["UL-9"]})

    assert {a["id"], b["handle"]} == {"UL-3", "?n"}
    assert {:malformed, [%{at: "change.op"}]} = Change.parse_op(%{"op" => "accept", "id" => "UL-3"})
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/change_test.exs` — Expected: FAIL, `parse_op/1 is undefined`.

**Step 3: Write the minimal implementation** — add to `RecsService.Change` (keep `parse/1` as it is until Task 16):

```elixir
  def parse_op(%{"op" => "propose"} = op), do: proposal_op(op, :propose)
  def parse_op(%{"op" => "revise"} = op), do: proposal_op(op, :revise)
  def parse_op(%{"op" => "agree"} = op), do: close_op(op, :agree)
  def parse_op(%{"op" => "abandon"} = op), do: close_op(op, :abandon)

  def parse_op(op) when is_map(op),
    do: {:malformed, [%{at: "change.op", problem: "a record change is propose, revise, agree or abandon"}]}

  def parse_op(_), do: {:malformed, [%{at: "change", problem: "a record change is an object"}]}

  defp close_op(op, tag) do
    case op["proposal"] do
      p when is_binary(p) and p != "" -> {:ok, %{op: tag, proposal: p}}
      _ -> {:malformed, [%{at: "change.proposal", problem: "the proposal is named by its identifier"}]}
    end
  end

  defp proposal_op(op, tag) do
    title = op["title"]

    title_errors =
      cond do
        tag == :revise and is_nil(title) -> []
        is_binary(title) and String.trim(title) != "" -> []
        true -> [%{at: "change.title", problem: "a proposal has a title"}]
      end

    proposal_errors =
      case {tag, op["proposal"]} do
        {:propose, nil} -> []
        {:revise, p} when is_binary(p) and p != "" -> []
        {:propose, _} -> [%{at: "change.proposal", problem: "a new proposal has no identifier yet"}]
        {:revise, _} -> [%{at: "change.proposal", problem: "the proposal is named by its identifier"}]
      end

    {records, record_errors} = listed(op, "records", &proposed_record(&1, &2, tag))
    {retires, retire_errors} = listed(op, "retires", &retirement/2)
    {remove, remove_errors} = listed(op, "remove", &removal(&1, &2, tag))

    empty =
      if tag == :propose and records == [] and retires == [] and record_errors == [] and retire_errors == [],
        do: [%{at: "change", problem: "a proposal proposes or retires at least one record"}],
        else: []

    case title_errors ++ proposal_errors ++ record_errors ++ retire_errors ++ remove_errors ++ empty do
      [] ->
        {:ok,
         %{op: tag, proposal: op["proposal"], title: title, records: records, retires: retires, remove: remove}}

      errors ->
        {:malformed, errors}
    end
  end

  defp listed(op, key, fun) do
    case Map.get(op, key, []) do
      items when is_list(items) ->
        items
        |> Enum.with_index()
        |> Enum.map(fn {item, i} -> fun.(item, "change.#{key}[#{i}]") end)
        |> Enum.reduce({[], []}, fn
          {:ok, v}, {vs, es} -> {vs ++ [v], es}
          {:error, e}, {vs, es} -> {vs, es ++ e}
        end)

      _ ->
        {[], [%{at: "change.#{key}", problem: "#{key} are a list"}]}
    end
  end

  defp retirement(%{"id" => id, "reason" => reason}, _at)
       when is_binary(id) and id != "" and is_binary(reason) and reason != "",
       do: {:ok, %{"id" => id, "reason" => reason}}

  defp retirement(_, at),
    do: {:error, [%{at: at, problem: "a retirement names a record and gives its reason"}]}

  defp removal(id, _at, :revise) when is_binary(id) and id != "", do: {:ok, id}
  defp removal(_, at, :revise), do: {:error, [%{at: at, problem: "an identifier is a non-empty string"}]}
  defp removal(_, at, :propose), do: {:error, [%{at: at, problem: "a new proposal removes nothing"}]}

  defp proposed_record(record, at, tag) when is_map(record) do
    name_errors =
      case {tag, record["handle"], record["id"]} do
        {_, h, nil} when is_binary(h) and h != "" ->
          if h =~ ~r/^\?[a-z0-9-]+$/,
            do: [],
            else: [%{at: "#{at}.handle", problem: "a handle is a ? and lowercase letters, digits and hyphens"}]

        {:revise, nil, id} when is_binary(id) and id != "" ->
          []

        {:propose, _, _} ->
          [%{at: "#{at}.handle", problem: "a new record is named by a handle"}]

        {:revise, _, _} ->
          [%{at: at, problem: "a record is named by its identifier, or by a handle if it is new"}]
      end

    case name_errors ++ body_errors(record, at) do
      [] -> {:ok, normalize(record) |> Map.put("handle", record["handle"])}
      errors -> {:error, errors}
    end
  end

  defp proposed_record(_, at, _), do: {:error, [%{at: at, problem: "a record is an object"}]}

  defp body_errors(record, at) do
    []
    |> need_string(record, "title", at)
    |> need_string(record, "text", at)
    |> need_member(record, "kind", @kinds, at)
    |> check_fields(record, at)
    |> check_parts(record, at)
    |> check_cites(record, at)
    |> check_supersedes(record, at)
    |> Enum.reverse()
  end

  defp normalize(record) do
    %{
      "id" => record["id"],
      "kind" => record["kind"],
      "title" => record["title"],
      "text" => record["text"],
      "fields" => Map.get(record, "fields", %{}),
      "parts" => Enum.with_index(Map.get(record, "parts", []), &normalize_part/2),
      "cites" => Enum.map(Map.get(record, "cites", []), &normalize_cite(&1, record["id"])),
      "supersedes" => Map.get(record, "supersedes", [])
    }
  end
```

Then make the existing `record/3` use them, so both paths share one check:

```elixir
  defp record(record, at, tag) when is_map(record) do
    case need_string([], record, "id", at) |> Enum.reverse() |> Kernel.++(body_errors(record, at)) do
      [] -> {:ok, {tag, normalize(record)}}
      errors -> {:error, errors}
    end
  end
```

The executor adds the citation lines: `ADR-20261204-3ayh §Decision` above `parse_op/1`; `BR-20261204-69jk: A proposal has a title` above the title check.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 137 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/change.ex service/test/recs_service/change_test.exs
git commit -F - <<'EOF'
Parse a record change as one proposal operation

ADR-20261204-3ayh: Send each record change as its smallest unique
representation. A change makes, revises, agrees to or abandons one
proposal; new records are named by handles. A proposal under no
title is refused, as BR-20261204-69jk: A proposal has a title says.
EOF
```

### Task 6: Replace a draft's handles with the drawn identifiers

**Records:** `ADR-20261204-2p6t §Consequences` (a draft names each new record by a handle of its own, which the service replaces, in the records' text and edges, with the number it draws).

**Files:**
- Create: `service/lib/recs_service/handles.ex`
- Create: `service/test/recs_service/handles_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.HandlesTest do
  use ExUnit.Case, async: true

  alias RecsService.Handles

  test "a handle is replaced wherever it stands whole in a text" do
    ids = %{"?1" => "UL-4", "?10" => "BR-2"}
    assert "UL-4 and BR-2, then (UL-4)." == Handles.replace("?1 and ?10, then (?1).", ids)
    assert "x?1y" == Handles.replace("x?1y", ids)
    assert "?1-b" == Handles.replace("?1-b", ids)
  end

  test "a record is bound: its identifier, text, fields, parts, citations and supersessions" do
    record = %{
      "handle" => "?r", "id" => nil, "kind" => "BR", "title" => "Uses ?t", "text" => "See ?t.",
      "fields" => %{"used_by" => "?t §2", "list" => ["?t"]},
      "parts" => [%{"kind" => "Example", "key" => "1", "text" => "?t here", "order" => 0, "stakeholder" => nil}],
      "cites" => [%{"from" => nil, "to" => "?t", "part" => nil, "rel" => "USES", "sections" => []}],
      "supersedes" => ["?t", "BR-1"]
    }

    bound = Handles.bind(record, %{"?r" => "BR-7", "?t" => "UL-3"})
    assert bound["id"] == "BR-7"
    assert bound["title"] == "Uses UL-3"
    assert bound["text"] == "See UL-3."
    assert bound["fields"] == %{"used_by" => "UL-3 §2", "list" => ["UL-3"]}
    assert [%{"text" => "UL-3 here"}] = bound["parts"]
    assert [%{"from" => "BR-7", "to" => "UL-3"}] = bound["cites"]
    assert bound["supersedes"] == ["UL-3", "BR-1"]
  end

  test "a record named by its identifier keeps it" do
    record = %{"handle" => nil, "id" => "UL-3", "title" => "t", "text" => "?n", "fields" => %{}, "parts" => [],
               "cites" => [%{"from" => "UL-3", "to" => "?n", "part" => nil, "rel" => "CITES", "sections" => []}],
               "supersedes" => []}

    bound = Handles.bind(record, %{"?n" => "UL-4"})
    assert {bound["id"], bound["text"], hd(bound["cites"])["to"]} == {"UL-3", "UL-4", "UL-4"}
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/handles_test.exs` — Expected: FAIL, module undefined.

**Step 3: Write the minimal implementation**

```elixir
defmodule RecsService.Handles do
  def replace(text, ids) when is_binary(text) do
    Enum.reduce(ids, text, fn {handle, id}, acc ->
      Regex.replace(Regex.compile!("(?<![\\w?-])" <> Regex.escape(handle) <> "(?![\\w-])"), acc, id)
    end)
  end

  def replace(list, ids) when is_list(list), do: Enum.map(list, &replace(&1, ids))
  def replace(other, _ids), do: other

  def bind(record, ids) do
    id = record["id"] || Map.fetch!(ids, record["handle"])

    record
    |> Map.put("id", id)
    |> Map.update!("title", &replace(&1, ids))
    |> Map.update!("text", &replace(&1, ids))
    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, replace(v, ids)} end))
    |> Map.update!("parts", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace(t, ids) end) end))
    |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
    |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))
  end
end
```

The executor adds the citation line of `ADR-20261204-2p6t §Consequences` above `bind/2`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 140 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/handles.ex service/test/recs_service/handles_test.exs
git commit -F - <<'EOF'
Replace a draft's handles with the identifiers drawn for them

ADR-20261204-2p6t: Number each kind of record, and proposals, from a
sequence of its own that the service draws. A handle is replaced in a
record's title, text, fields, parts, citations and supersessions.
EOF
```

### Task 7: Move the record writes out of the writer

**Records:** none new; a refactor so that `RecsService.Proposals` (Task 8) and the writer share one way to write a record.

**Files:**
- Create: `service/lib/recs_service/record_writes.ex`
- Modify: `service/lib/recs_service/writer.ex`

**Step 1:** Move `propose/3`, `revise/3`, `fill/3`, `cite/2`, `status/3` and `supersede/3` from `RecsService.Writer` into `RecsService.RecordWrites` as public functions, renamed `create/3` (was `propose/3`), `replace/3` (was `revise/3`), `fill/3`, `cite/2`, `status/3`, `supersede/3`, bodies unchanged. In `Writer.write/3` call them through the alias.

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 140 tests, 0 failures.

**Step 3: Commit**

```bash
git add service/lib/recs_service/record_writes.ex service/lib/recs_service/writer.ex
git commit -F - <<'EOF'
Move the record writes out of the writer

The proposal operations write records the same way the writer does;
one module now holds those writes for both.
EOF
```

### Task 8: Make a proposal

**Records:** `ADR-20261204-15qf §Decision, §Consequences`; `ADR-20261204-2p6t §Decision`; `ADR-20261203-t91j §Decision`; `UC-20261205-1hf3 §6: Create a proposal`, which calls `UC-20261205-yjez §1, §2: Send a proposal`; `ADR-20261204-15qf §Consequences` (a retirement takes effect only when its proposal is agreed to).

**Files:**
- Create: `service/lib/recs_service/proposals.ex`
- Modify: `service/lib/recs_service/writer.ex`
- Modify: `service/priv/rules/referenced_record_exists.cypher`
- Create: `service/test/recs_service/proposals_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.ProposalsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Reads, Writer}

  defp make(w, records, retires \\ [], title \\ "Define a quote"),
    do: Writer.apply_change(w, %{"op" => "propose", "title" => title, "records" => records, "retires" => retires})

  defp draft(kind, handle, extra \\ %{}),
    do: Map.merge(%{"handle" => handle, "kind" => kind, "title" => "Title of #{handle}", "text" => "Text of #{handle}"}, extra)

  test "a proposal is a node with its title, made at the change's version, linked to what it proposes", %{writer: w, conn: c} do
    assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote", ids: %{"?q" => "UL-1"}}} =
             make(w, [draft("UL", "?q")])

    assert [%{"title" => "Define a quote", "at" => at, "proposes" => ["UL-1"]}] =
             rows!(c, """
             MATCH (p:Proposal {id: 'TRF-1'})-[:PROPOSES]->(r:Record)
             RETURN p.title AS title, toString(p.recorded_at) AS at, collect(r.id) AS proposes
             """)

    assert RecsService.Stamp.nine(at) == v
    assert {:ok, %{status: "Proposed"}} = Reads.show(c, "UL-1")
  end

  test "each record takes the next number of its kind's sequence", %{writer: w} do
    assert {:ok, %{proposal: "TRF-1", ids: %{"?a" => "UL-1", "?b" => "BR-1", "?c" => "UL-2"}}} =
             make(w, [draft("UL", "?a"), draft("BR", "?b"), draft("UL", "?c")])

    assert {:ok, %{proposal: "TRF-2", ids: %{"?d" => "UL-3"}}} = make(w, [draft("UL", "?d")])
  end

  test "handles are replaced in text, parts and edges", %{writer: w, conn: c} do
    {:ok, _} =
      make(w, [
        draft("UL", "?term"),
        draft("BR", "?rule", %{
          "text" => "Rule: ?term is used.",
          "parts" => [%{"kind" => "Example", "key" => "1", "text" => "The one where ?term is used"}],
          "cites" => [%{"to" => "?term", "rel" => "USES"}]
        })
      ])

    assert {:ok, shown} = Reads.show(c, "BR-1")
    assert shown.record["text"] == "Rule: UL-1 is used."
    assert [%{"text" => "The one where UL-1 is used"}] = shown.parts
    assert [%{"to" => "UL-1", "rel" => "USES"}] = shown.cites
  end

  test "a retirement is an edge with its reason, and the record still stands", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))

    assert {:ok, %{proposal: "TRF-1"}} =
             make(w, [], [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], "Stop serving over HTTP")

    assert [%{"reason" => "No longer holds."}] =
             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->(:Record {id: 'ADR-20261015-aaaa'}) RETURN e.reason AS reason")

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  test "a refused proposal draws no number", %{writer: w} do
    assert {:refused, [%{rule: "referenced_record_exists"}]} =
             make(w, [draft("UL", "?a", %{"cites" => [%{"to" => "BR-404"}]})])

    assert {:ok, %{proposal: "TRF-1", ids: %{"?b" => "UL-1"}}} = make(w, [draft("UL", "?b")])
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/proposals_test.exs` — Expected: FAIL (`apply_change` takes no map).

**Step 3: Write the minimal implementation**

`service/lib/recs_service/proposals.ex`:

```elixir
defmodule RecsService.Proposals do
  alias RecsService.{Handles, RecordWrites, Relate, Sequence}

  def write(tx, %{op: :propose} = c, version) do
    trf = "TRF-#{Sequence.draw(tx, "TRF")}"
    ids = draw(tx, c.records)
    records = Enum.map(c.records, &Handles.bind(&1, ids))

    Relate.query!(
      tx,
      "CREATE (:Proposal {id: $id, title: $title, recorded_at: datetime($t)})",
      %{id: trf, title: c.title, t: version}
    )

    Enum.each(records, &RecordWrites.create(tx, &1, version))
    Enum.each(records, &RecordWrites.cite(tx, &1))
    link(tx, trf, Enum.map(records, & &1["id"]))
    set_retires(tx, trf, c.retires)

    %{
      answer: %{proposal: trf, title: c.title, ids: ids, abandoned: []},
      params: params(trf, "propose", records, [], [], c.retires)
    }
  end

  defp draw(tx, records) do
    for r <- records, r["handle"] != nil, into: %{},
        do: {r["handle"], "#{r["kind"]}-#{Sequence.draw(tx, r["kind"])}"}
  end

  defp link(_tx, _trf, []), do: :ok

  defp link(tx, trf, ids) do
    Relate.query!(
      tx,
      """
      MATCH (p:Proposal {id: $id})
      UNWIND $ids AS rid
      MATCH (r:Record {id: rid})
      CREATE (p)-[:PROPOSES]->(r)
      """,
      %{id: trf, ids: ids}
    )
  end

  defp set_retires(_tx, _trf, []), do: :ok

  defp set_retires(tx, trf, retires) do
    Relate.query!(
      tx,
      """
      MATCH (p:Proposal {id: $id})
      UNWIND $retires AS x
      MATCH (o:Record {id: x.id})
      MERGE (p)-[e:RETIRES]->(o)
      SET e.reason = x.reason
      """,
      %{id: trf, retires: retires}
    )
  end

  def params(proposal, op, written, revised, removed, retires, supersedes \\ nil) do
    cites = Enum.flat_map(written, & &1["cites"])
    supersedes = supersedes || for r <- written, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old}
    new_ids = for r <- written, r["id"] not in revised, do: r["id"]

    %{
      "proposal" => proposal,
      "op" => op,
      "ids" => if(op == "propose", do: [proposal | new_ids], else: new_ids),
      "revised" => revised,
      "removed" => removed,
      "cites" => cites,
      "supersedes" => supersedes,
      "retires" => retires,
      "status" => [],
      "references" =>
        [%{"record" => proposal, "referenced" => proposal}] ++
          Enum.map(cites, &%{"record" => &1["from"], "referenced" => &1["to"]}) ++
          Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"]}) ++
          Enum.map(retires, &%{"record" => proposal, "referenced" => &1["id"]}) ++
          Enum.map(revised ++ removed, &%{"record" => proposal, "referenced" => &1})
    }
  end
end
```

In `RecsService.Writer`, add a clause for a map, beside the list one:

```elixir
  def apply_change(writer, op, opts) when is_map(op) do
    case Change.parse_op(op) do
      {:ok, change} -> GenServer.call(writer, {:apply_op, change, opts}, 120_000)
      malformed -> malformed
    end
  end

  @impl true
  def handle_call({:apply_op, change, opts}, _from, state) do
    dry_run = Keyword.get(opts, :dry_run, false)

    result =
      Relate.transaction(state.conn, fn tx ->
        [%{"t" => t}] = Relate.query!(tx, @stamp)
        version = RecsService.Stamp.nine(t)
        done = RecsService.Proposals.write(tx, change, version)
        params = Map.merge(done.params, %{"stamp" => version, "version" => version})

        case Rules.check(tx, state.rules, params) do
          [] when dry_run -> Relate.rollback(tx, {:dry_run, version})
          [] -> Map.put(done.answer, :version, version)
          refusals -> Relate.rollback(tx, {:refused, refusals})
        end
      end)

    reply =
      case result do
        {:ok, done} -> {:ok, done}
        {:error, {:dry_run, version}} -> {:ok, %{version: version, dry_run: true}}
        {:error, {:refused, refusals}} -> {:refused, refusals}
        {:error, other} -> {:error, other}
      end

    {:reply, reply, state}
  end
```

(`def apply_change(writer, ops, opts \\ [])` keeps its default in a function head above both clauses.)

`service/priv/rules/referenced_record_exists.cypher` — a proposal is referenced too:

```cypher
UNWIND $references AS ref
WITH DISTINCT ref.record AS record, ref.referenced AS referenced
OPTIONAL MATCH (t:Record {id: referenced})
OPTIONAL MATCH (q:Proposal {id: referenced})
WITH record, referenced, t, q
WHERE t IS NULL AND q IS NULL
RETURN record, referenced
ORDER BY record, referenced
```

Citation lines the executor writes: `ADR-20261204-15qf §Decision` above `Proposals.write/3`; `ADR-20261204-2p6t §Decision` above `draw/2`; `ADR-20261204-15qf §Consequences` above `set_retires/3`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 145 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/lib/recs_service/writer.ex service/priv/rules/referenced_record_exists.cypher service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Make a proposal as a node with its records and retirements

ADR-20261204-15qf: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. The
service draws TRF-n and each record's number, replaces the handles,
and writes each retirement as an edge with its reason; the retired
record stands until the proposal is agreed to.
EOF
```

### Task 9: Agree to a proposal, whole, under one version

**Records:** `ADR-20261204-15qf §Decision, §Consequences`; `UC-20261205-h9yd §5: Agree to a proposal` and its success guarantee; `UL-20261202-6rs9: Accepted`.

**Files:**
- Modify: `service/lib/recs_service/proposals.ex`
- Modify: `service/test/recs_service/proposals_test.exs`

**Step 1: Write the failing tests** (append)

```elixir
  defp agree(w, p), do: Writer.apply_change(w, %{"op" => "agree", "proposal" => p})

  defp statuses(c, id),
    do: rows!(c, "MATCH (n {id: $id})-[:STATUS_CHANGE]->(s) RETURN s.status AS status, toString(s.at) AS at ORDER BY s.at", %{"id" => id})

  test "agreeing accepts the proposal and every record it proposes, at one version", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a"), draft("BR", "?b")])
    assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote"}} = agree(w, "TRF-1")

    for id <- ["TRF-1", "UL-1", "BR-1"] do
      assert %{"status" => "Accepted", "at" => at} = List.last(statuses(c, id))
      assert RecsService.Stamp.nine(at) == v
    end
  end

  test "agreeing supersedes what the proposal's records supersede", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("ADR", "?n", %{"supersedes" => ["ADR-20261015-aaaa"]})])
    {:ok, %{version: v}} = agree(w, "TRF-1")
    assert %{"status" => "Superseded", "at" => at} = List.last(statuses(c, "ADR-20261015-aaaa"))
    assert RecsService.Stamp.nine(at) == v
  end

  test "agreeing retires what the proposal retires, with the reason", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [], [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], "Stop it")
    {:ok, _} = agree(w, "TRF-1")
    assert {:ok, %{status: "Retired", history: history}} = Reads.show(c, "ADR-20261015-aaaa")
    assert %{"status" => "Retired", "reason" => "No longer holds."} = List.last(history)
  end

  test "agreeing to a proposal that does not exist names it", %{writer: w} do
    assert {:refused, [%{rule: "referenced_record_exists", rows: [%{"referenced" => "TRF-9"}]}]} = agree(w, "TRF-9")
  end
```

**Step 2:** Run the file — Expected: FAIL (no `write/3` clause for `:agree`).

**Step 3: Write the minimal implementation** (in `RecsService.Proposals`)

```elixir
  @before """
  CALL (r) {
    OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
    WHERE x.at < datetime($t)
    RETURN x.status AS before
    ORDER BY x.at DESC
    LIMIT 1
  }
  """

  def write(tx, %{op: :agree, proposal: id}, version) do
    title = close(tx, id, "Accepted", version)

    accepted =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
        #{@before}
        WITH r, before WHERE before = 'Proposed'
        CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime($t)})
        RETURN r.id AS id ORDER BY id
        """,
        %{id: id, t: version}
      )
      |> Enum.map(& &1["id"])

    RecordWrites.supersede(tx, accepted, version)

    retires =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record)
        #{@before}
        WITH r, e, before
        FOREACH (_ IN CASE WHEN before = 'Accepted' THEN [1] ELSE [] END |
          CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime($t), reason: e.reason}))
        RETURN r.id AS id, e.reason AS reason ORDER BY id
        """,
        %{id: id, t: version}
      )

    supersedes =
      Relate.query!(
        tx,
        """
        UNWIND $ids AS nid
        MATCH (n:Record {id: nid})-[:SUPERSEDES]->(o:Record)
        RETURN n.id AS new, o.id AS old
        """,
        %{ids: accepted}
      )

    %{
      answer: %{proposal: id, title: title, ids: %{}, abandoned: []},
      params: params(id, "agree", [], [], [], retires, supersedes)
    }
  end

  defp close(tx, id, status, version) do
    case Relate.query!(
           tx,
           """
           MATCH (p:Proposal {id: $id})
           CREATE (p)-[:STATUS_CHANGE]->(:StatusChange {status: $status, at: datetime($t)})
           RETURN p.title AS title
           """,
           %{id: id, status: status, t: version}
         ) do
      [%{"title" => title}] -> title
      [] -> nil
    end
  end
```

If Relate refuses `FOREACH`, write the retirement as two statements: one `MATCH ... WITH r, e, before WHERE before = 'Accepted' CREATE ...`, one `MATCH ... RETURN r.id, e.reason` for the params. Record which one worked in the commit body.

The executor adds the citation lines `ADR-20261204-15qf §Consequences` above the `:agree` clause and `UC-20261205-h9yd §5: Agree to a proposal` beside it.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 149 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Agree to a proposal whole, under one version

ADR-20261204-15qf: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. At the
agreement's version the proposal is Accepted, every record it
proposes is accepted, what they supersede is superseded, and what it
retires is retired with the reason its edge carries.
EOF
```

### Task 10: Abandon a proposal

**Records:** `UC-20261204-h6dt §2: Abandon a proposal` and its success guarantee; `UL-20261202-71v4: Abandoned`; `UL-20261128-x9mt: Abandoned` (its identifier stays taken).

**Files:** Modify `service/lib/recs_service/proposals.ex`, `service/test/recs_service/proposals_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  defp abandon(w, p), do: Writer.apply_change(w, %{"op" => "abandon", "proposal" => p})

  test "abandoning marks the proposal and every record it proposes Abandoned, and a retired record still stands", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("UL", "?a")], [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
    assert {:ok, %{proposal: "TRF-1", abandoned: ["UL-1"]}} = abandon(w, "TRF-1")
    assert %{"status" => "Abandoned"} = List.last(statuses(c, "TRF-1"))
    assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "UL-1")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  test "an abandoned record keeps its number", %{writer: w} do
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, _} = abandon(w, "TRF-1")
    assert {:ok, %{ids: %{"?b" => "UL-2"}}} = make(w, [draft("UL", "?b")])
  end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3: Write the minimal implementation**

```elixir
  def write(tx, %{op: :abandon, proposal: id}, version) do
    title = close(tx, id, "Abandoned", version)
    abandoned = abandon_records(tx, id, nil, version)

    %{
      answer: %{proposal: id, title: title, ids: %{}, abandoned: abandoned},
      params: params(id, "abandon", [], [], [], [], [])
    }
  end

  defp abandon_records(tx, id, only, version) do
    Relate.query!(
      tx,
      """
      MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
      WHERE $only IS NULL OR r.id IN $only
      #{@before}
      WITH r, before WHERE before = 'Proposed'
      CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Abandoned', at: datetime($t)})
      RETURN r.id AS id ORDER BY id
      """,
      %{id: id, only: only, t: version}
    )
    |> Enum.map(& &1["id"])
  end
```

Citation line: `UC-20261204-h6dt §2: Abandon a proposal` above the `:abandon` clause.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 151 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Abandon a proposal whole

UC-20261204-h6dt: Abandon a proposal. The proposal and every record
it proposes are Abandoned; every record it would retire still stands.
EOF
```

### Task 11: Revise a proposal by what changes

**Records:** `UC-20261205-75td §4, §4c: Revise a proposal`; `BR-20261204-66qx §1, §2, §3: A record a revision removes from its proposal is abandoned`; `ADR-20261204-3ayh §Consequences` (a revision sends only what it changes); `ADR-20261204-15qf §Consequences` (a revision replaces a proposed record whole and keeps no earlier wording).

**Files:** Modify `service/lib/recs_service/proposals.ex`, `service/test/recs_service/proposals_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  defp revise_p(w, p, changes), do: Writer.apply_change(w, Map.merge(%{"op" => "revise", "proposal" => p}, changes))

  test "a revision replaces a record by its identifier, wholesale, at its version", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, %{version: v}} = revise_p(w, "TRF-1", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "New."}]})
    assert {:ok, %{status: "Proposed", record: %{"title" => "Quote", "text" => "New.", "recorded_at" => ^v}}} = Reads.show(c, "UL-1")
  end

  test "a revision adds a record by handle, and a replaced record may cite it", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a")])

    assert {:ok, %{ids: %{"?b" => "BR-1"}}} =
             revise_p(w, "TRF-1", %{"records" => [
               draft("BR", "?b"),
               %{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "See ?b.", "cites" => [%{"to" => "?b"}]}
             ]})

    assert [%{"id" => "BR-1"}, %{"id" => "UL-1"}] =
             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[:PROPOSES]->(r) RETURN r.id AS id ORDER BY id")

    assert {:ok, %{record: %{"text" => "See BR-1."}}} = Reads.show(c, "UL-1")
  end

  test "a record a revision removes is Abandoned, and the agreement leaves it so", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a"), draft("BR", "?b")])
    assert {:ok, %{abandoned: ["BR-1"]}} = revise_p(w, "TRF-1", %{"remove" => ["BR-1"]})
    {:ok, _} = agree(w, "TRF-1")
    assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "BR-1")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UL-1")
  end

  test "a revision adds or rewords a retirement, on one edge", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, _} = revise_p(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "First."}]})
    {:ok, _} = revise_p(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "Second."}]})
    assert [%{"reason" => "Second."}] = rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e.reason AS reason")
  end

  test "a retirement a revision removes leaves the record standing, with no edge", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("UL", "?a")], [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
    {:ok, _} = revise_p(w, "TRF-1", %{"remove" => ["ADR-20261015-aaaa"]})
    assert [] == rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e")
    {:ok, _} = agree(w, "TRF-1")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  test "a revision may give the proposal a new title", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, _} = revise_p(w, "TRF-1", %{"title" => "Define a price"})
    assert [%{"t" => "Define a price"}] = rows!(c, "MATCH (p:Proposal {id: 'TRF-1'}) RETURN p.title AS t")
  end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3: Write the minimal implementation**

```elixir
  def write(tx, %{op: :revise, proposal: id} = c, version) do
    {added, replaced} = Enum.split_with(c.records, &(&1["handle"] != nil))
    ids = draw(tx, added)
    added = Enum.map(added, &Handles.bind(&1, ids))
    replaced = Enum.map(replaced, &Handles.bind(&1, ids))

    if c.title,
      do: Relate.query!(tx, "MATCH (p:Proposal {id: $id}) SET p.title = $title", %{id: id, title: c.title})

    Enum.each(replaced, &RecordWrites.replace(tx, &1, version))
    Enum.each(added, &RecordWrites.create(tx, &1, version))
    Enum.each(added ++ replaced, &RecordWrites.cite(tx, &1))
    link(tx, id, Enum.map(added, & &1["id"]))

    abandoned = if c.remove == [], do: [], else: abandon_records(tx, id, c.remove, version)

    Relate.query!(
      tx,
      "MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record) WHERE r.id IN $remove DELETE e",
      %{id: id, remove: c.remove}
    )

    set_retires(tx, id, c.retires)

    [%{"title" => title}] =
      case Relate.query!(tx, "MATCH (p:Proposal {id: $id}) RETURN p.title AS title", %{id: id}) do
        [] -> [%{"title" => nil}]
        rows -> rows
      end

    %{
      answer: %{proposal: id, title: title, ids: ids, abandoned: abandoned},
      params: params(id, "revise", added ++ replaced, Enum.map(replaced, & &1["id"]), c.remove, c.retires)
    }
  end
```

Citation lines: `UC-20261205-75td §4: Revise a proposal` above the clause; `BR-20261204-66qx: A record a revision removes from its proposal is abandoned` above the `abandon_records` call.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 157 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Revise a proposal by what changes

UC-20261205-75td: Revise a proposal. A revision replaces records by
identifier, adds them by handle, adds, rewords or removes a
retirement, and may retitle the proposal. A record it removes is
Abandoned, as BR-20261204-66qx: A record a revision removes from its
proposal is abandoned says.
EOF
```

### Task 12: Take a proposal operation at POST /changes

**Records:** `ADR-20261204-3ayh §Decision`; `ADR-20261203-462c §Decision` (the version passed as a string).

**Files:** Modify `service/lib/recs_service/web.ex`, `service/test/recs_service/web_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  test "a proposal operation is answered with its version, proposal and identifiers", ctx do
    assert {200, %{"version" => v, "proposal" => "TRF-1", "title" => "Define a quote", "ids" => %{"?q" => "UL-1"}}} =
             call(ctx, :post, "/changes", %{
               "op" => "propose", "title" => "Define a quote",
               "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Quote", "text" => "A price."}]
             })

    assert v =~ ~r/\.\d{9}Z$/
  end

  test "a malformed proposal operation says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "change.title"}]}} =
             call(ctx, :post, "/changes", %{"op" => "propose", "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Q", "text" => "Q"}]})
  end
```

**Step 2:** Run `test/recs_service/web_test.exs` — Expected: FAIL (400 "a record change is an object with ops").

**Step 3: Write the minimal implementation** — in `route(conn, "POST", ["changes"], o)`, before the `%{"ops" => ops}` clause:

```elixir
      %{"op" => _} = body ->
        op = Map.delete(body, "dry_run")

        case Writer.apply_change(o.writer, op, dry_run: body["dry_run"] == true) do
          {:ok, done} -> reply(conn, 200, done)
          {:refused, refusals} -> reply(conn, 409, %{"refused" => refusals})
          {:malformed, problems} -> reply(conn, 400, %{"malformed" => problems})
          {:error, error} -> reply(conn, 503, %{"error" => inspect(error)})
        end
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/web.ex service/test/recs_service/web_test.exs
git commit -F - <<'EOF'
Take a proposal operation at POST /changes

ADR-20261204-3ayh: Send each record change as its smallest unique
representation. The body is the one operation; the answer carries the
version, the proposal and the identifiers drawn for each handle.
EOF
```

---

## Part 2 — Every test through proposals; the record-level operations go

### Task 13: Test helpers for proposals; port the writer and revise tests

**Records:** `ADR-20261204-2p6t §Decision` (no client names a new record's identifier); `ADR-20261204-15qf §Decision`.

**Files:**
- Modify: `service/test/support/relate_case.ex`
- Modify: `service/test/recs_service/writer_test.exs`, `service/test/recs_service/revise_test.exs`, `service/test/recs_service/proposals_test.exs`

**Step 1:** Add to `RecsService.RelateCase` the helpers below. While Part 2 runs, `propose/3`, `revise/3` and `standing!/2` dispatch on their arguments: records carrying a `"handle"` (or a proposal identifier as `revise`'s second argument) go through the proposal operations; anything else through the old ones. Task 16 removes the old branches.

```elixir
  def draft(kind, handle, overrides \\ %{}) do
    Map.merge(
      %{"handle" => handle, "kind" => kind, "title" => "Title of #{handle}", "text" => "Text of #{handle}"},
      overrides
    )
  end

  defp handled?(records), do: Enum.all?(List.wrap(records), &Map.has_key?(&1, "handle"))

  def propose(writer, records, opts \\ []) do
    if handled?(records) and List.wrap(records) != [] or Keyword.has_key?(opts, :retires) do
      RecsService.Writer.apply_change(
        writer,
        %{
          "op" => "propose",
          "title" => Keyword.get(opts, :title, "A proposal"),
          "records" => List.wrap(records),
          "retires" => Keyword.get(opts, :retires, [])
        },
        Keyword.take(opts, [:dry_run])
      )
    else
      RecsService.Writer.apply_change(
        writer,
        Enum.map(List.wrap(records), &%{"op" => "propose", "record" => &1}),
        opts
      )
    end
  end

  def revise(writer, proposal, changes, opts) when is_binary(proposal),
    do: RecsService.Writer.apply_change(writer, Map.merge(%{"op" => "revise", "proposal" => proposal}, changes), opts)

  def revise(writer, proposal, changes) when is_binary(proposal), do: revise(writer, proposal, changes, [])

  def revise(writer, records, opts),
    do: RecsService.Writer.apply_change(writer, Enum.map(List.wrap(records), &%{"op" => "revise", "record" => &1}), opts)

  def revise(writer, records), do: revise(writer, records, [])

  def agree(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "agree", "proposal" => proposal})
  def abandon(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "abandon", "proposal" => proposal})

  def standing!(writer, records, opts \\ []) do
    if handled?(records) and List.wrap(records) != [] or Keyword.has_key?(opts, :retires) do
      {:ok, %{proposal: p, ids: ids}} = propose(writer, records, opts)
      {:ok, _} = agree(writer, p)
      ids
    else
      {:ok, _} = propose(writer, records)
      {:ok, _} = accept(writer, Enum.map(List.wrap(records), & &1["id"]))
      :ok
    end
  end

  def retire!(writer, id, reason) do
    {:ok, %{proposal: p}} = propose(writer, [], retires: [%{"id" => id, "reason" => reason}], title: "Retire #{id}")
    {:ok, _} = agree(writer, p)
    :ok
  end

  def rule_rows(conn, name, params) do
    {:ok, rows} =
      RecsService.Relate.query(conn, File.read!(Path.join(RecsService.Rules.dir(), name <> ".cypher")), params)

    rows
  end
```

Remove the local `make/4`, `draft/3`, `agree/2`, `abandon/2`, `revise_p/3` of `proposals_test.exs` and use these (`make(w, rs, ret, t)` becomes `propose(w, rs, retires: ret, title: t)`; `revise_p` becomes `revise`).

**Step 2:** Port `writer_test.exs` and `revise_test.exs`, test by test, by these rules:
- `record("UL-20261015-jvrn", extra)` becomes `draft("UL", "?term", extra)`; the record is then `"UL-1"` (each test runs on a fresh store, so the first record of a kind is number 1, in the order the records are listed). Assert the drawn identifier literally.
- `{:ok, %{stamp: s}} = propose(...)` becomes `{:ok, %{version: s}} = propose(...)`.
- `accept(w, ids)` becomes `agree(w, "TRF-n")`; `:ok = standing!(w, recs)` becomes `ids = standing!(w, recs)`.
- A record-level `retire` becomes `retire!(w, id, reason)`, or `propose(w, [], retires: [...])` and `agree`.
- `revise(w, record)` becomes `revise(w, "TRF-n", %{"records" => [record_with_its_id]})`.
- A test of a condition no proposal operation can produce any more (two status changes given to one record by one client, a client-chosen identifier) is kept by seeding the condition with `rows!/3` (raw Cypher, inside the test's store) and asserting `rule_rows/3` of the rule.
- `"a retirement carries its reason"` and `"accepting a successor supersedes what it supersedes, under the same stamp"` become the proposal forms of the same assertions.
- Keep each test's name, changed only where it names an operation that is gone ("stamp" stays in names until the sweep).

Worked example, `writer_test.exs` first test:

```elixir
  test "a proposed record is recorded with its stamp and a Proposed status change", %{writer: w, conn: c} do
    {:ok, %{version: version}} = propose(w, draft("UL", "?term"))

    assert [%{"at" => true, "status" => "Proposed", "recorded_at" => true, "title" => "Title of " <> _}] =
             rows!(
               c,
               """
               MATCH (r:Record:UL {id: 'UL-1'})-[:STATUS_CHANGE]->(s:StatusChange)
               RETURN r.recorded_at = datetime($v) AS recorded_at, r.title AS title, s.status AS status, s.at = datetime($v) AS at
               """,
               %{v: version}
             )
  end
```

**Step 3:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/writer_test.exs test/recs_service/revise_test.exs test/recs_service/proposals_test.exs` — Expected: all pass. Then `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 4: Commit**

```bash
git add service/test/support/relate_case.ex service/test/recs_service/writer_test.exs service/test/recs_service/revise_test.exs service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Send the writer's and revision's tests through proposals

ADR-20261204-2p6t: Number each kind of record, and proposals, from a
sequence of its own that the service draws. Tests name new records
by handles and assert the numbers drawn.
EOF
```

### Task 14: Port the reads and web tests

**Records:** as Task 13.

**Files:** Modify `service/test/recs_service/reads_test.exs`, `service/test/recs_service/web_test.exs`.

**Step 1:** Port by Task 13's rules. In `reads_test.exs` the `seed/1` helper becomes one `standing!` per record, as now, each returning its ids; `@term`, `@rule`, `@uc`, `@old`, `@new` become the drawn identifiers (`"UL-1"`, `"BR-1"`, `"UC-1"`, `"F-1"`, `"F-2"`). In `web_test.exs`, `propose_op/2` becomes a proposal body:

```elixir
  defp propose_body(kind, handle, extra \\ %{}),
    do: %{"op" => "propose", "title" => "A proposal", "records" => [draft(kind, handle, extra)]}
```

The test `"a refused record change names each broken rule"` needs a refusal a proposal can still meet: cite a record that does not exist, and assert `"referenced_record_exists"`. The test `"a record change is applied and answered with its stamp"` asserts `"version"`.

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 3: Commit**

```bash
git add service/test/recs_service/reads_test.exs service/test/recs_service/web_test.exs
git commit -F - <<'EOF'
Send the reads' and web tests through proposals

ADR-20261204-15qf: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire.
EOF
```

### Task 15: Port the rules tests

**Records:** as Task 13.

**Files:** Modify every file under `service/test/rules/`.

**Step 1:** Port by Task 13's rules. Where a rule guards what only the writer writes now (`identifier_form`, `identifier_unique`, `one_status_change_per_change`, `status_move`, `retirement_gives_reason`'s blank reason), seed the condition with `rows!/3` and assert `rule_rows/3`. Worked example, `status_move_test.exs`, "refuses accepting a record twice":

```elixir
  test "refuses accepting a record twice", %{conn: c} do
    rows!(c, """
    CREATE (r:Record:UL {id: 'UL-1', kind: 'UL', title: 't', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-12-03T00:00:00.000000002Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-12-03T00:00:00.000000003Z')})
    """)

    assert [%{"record" => "UL-1", "before" => "Accepted", "status" => "Accepted"}] =
             rule_rows(c, "status_move", %{"stamp" => "2026-12-03T00:00:00.000000003Z"})
  end
```

"There is no reject operation" and "there is no withdraw operation" send `%{"op" => "reject", "proposal" => "TRF-1"}` and assert `{:malformed, _}`. The tests of the two bounded-context rules name the bounded contexts by handle (`draft("BC", "?bc1")`) and cite them by handle in the same proposal.

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 3: Commit**

```bash
git add service/test/rules
git commit -F - <<'EOF'
Send the rules' tests through proposals

Where a rule guards what only the writer writes now, its test seeds
the condition and reads the rule's rows.
EOF
```

### Task 16: Remove the record-level operations and the org loader

**Records:** `ADR-20261204-15qf §Context` (an acceptance or an abandonment named any set of records); `ADR-20261204-2p6t §Decision` (the service draws each number; the org loader writes the identifiers drafted in `docs/`).

**Files:**
- Modify: `service/lib/recs_service/change.ex` (remove `parse/1`, `op/2`, `record/3`, `@moves`, `build/1`)
- Modify: `service/lib/recs_service/writer.ex` (remove the list clause of `apply_change`, `handle_call({:apply, ...})`, `write/3`, `accepted_supersedes/2`)
- Modify: `service/lib/recs_service/web.ex` (remove the `"ops"` clause; the fallback says `"a record change is an object with op"`)
- Modify: `service/test/support/relate_case.ex` (remove `record/2`, `accept/2`, and the old branches of `propose`, `revise`, `standing!`)
- Delete: `service/lib/recs_service/org_load.ex`, `service/lib/recs_service/org.ex`, `service/lib/mix/tasks/recs.load_org.ex`, `service/test/recs_service/org_load_test.exs`, `service/test/recs_service/org_test.exs`, `service/test/mix/tasks/recs.load_org_test.exs`, `service/test/fixtures/org/` (check first with `grep -rn fixtures/org service/test` that nothing else reads it)

**Step 1: Write the failing test** (append to `web_test.exs`)

```elixir
  test "a list of record-level operations is no record change", ctx do
    assert {400, %{"malformed" => [%{"at" => "body"}]}} =
             call(ctx, :post, "/changes", %{"ops" => [%{"op" => "accept", "id" => "UL-1"}]})
  end
```

**Step 2:** Run it — Expected: FAIL (the old path answers).

**Step 3:** Remove what the Files list names. `grep -rn "record(\"\|accept(\|\"ops\"" service/test service/lib` returns nothing.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 133 tests, 0 failures (159 + 1 − 12 − 12 − 3).

**Step 5: Commit**

```bash
git add -A service/lib service/test
git commit -F - <<'EOF'
Remove the record-level operations and the org loader

ADR-20261204-15qf: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. A
record change is one proposal operation; accept, abandon and retire
by record identifier are gone. The org loader wrote the identifiers
drafted in docs/, which ADR-20261204-2p6t: Number each kind of
record, and proposals, from a sequence of its own that the service
draws rules out.
EOF
```

---

## Part 3 — The write rules

Each rule is a Cypher file in `service/priv/rules/` with its test in `service/test/rules/`, as now. New rule files read `$version` (Task 8 passes it beside `$stamp`).

A rule is in force once its file is in `service/priv/rules/` (`RecsService.Rules.load/1` reads every file there). Tasks 23 and 24 are written here and land after Task 43 (see "Order").

**What breaks the two rules.** Measured on the standing store on 2026-12-03 (after the four-term proposal), over the edges of standing records:
- `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`: 16 edges break it. 4 are the bounded contexts' USES of terms (`BC-20261202-rjt8` → `UL-20261202-za86`; `BC-20261202-rngh` → `UL-20261015-hw61`, `UL-20261202-x1rd`; `BC-20261202-s3d6` → `UL-20261015-0twc`), which the migration's edit list drops (entries 86–89). 12 are from features and user workflows and stay: `UW-20261028-838j` cites `F-20261028-1mkt` (from 3) and `F-20261114-18sq` nine times (from 1, 1a, 1b, 2, 4, 4b, 5, 6, 7b); `UW-20261015-nqdn` cites `F-20261015-38qf` (from 3); `F-20261114-18sq` cites `UW-20261014-q1yj` (from 1).
- `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`: 3 loops. Two run through the bounded contexts (`UL-20261202-vjda`, `UL-20261202-x1rd`, `BC-20261202-rngh`; `UL-20261202-za86`, `BC-20261202-rjt8`), which the edit list breaks (entries 83, 86–89). One stays: `UW-20261014-q1yj` and `UW-20261014-wewg` cite each other (from 4a and 1a).

The features and user workflows keep these edges until records of other categories replace them (`ADR-20261205-w0s5 §Consequences`). recs-db refuses a proposal file that proposes a feature or a user workflow (`rework.org`, 2026-12-03), so neither rule meets them: each checks only the records of the proposal being written. Before the migration, a successor of a record on the bounded contexts' loops would be refused for edges the edit list removes, which is why both rules land after it.

### Task 17: Numbered identifiers only, proposals included

**Records:** `ADR-20261204-2p6t §Decision`.

**Files:** Modify `service/priv/rules/identifier_form.cypher`, `service/priv/rules/identifier_unique.cypher`, `service/test/rules/identifier_form_test.exs`, `service/test/rules/identifier_unique_test.exs`.

**Step 1: Write the failing tests**

- `identifier_form_test.exs`: seed `UL-20261015-jvrn` recorded at version V and assert `rule_rows(c, "identifier_form", %{"stamp" => V})` names it; seed `(:Proposal {id: 'TRF-01', recorded_at: V})` and assert it is named with kind `"TRF"`. Replace the test "takes an identifier of its kind's prefix, a date and four characters" by the numbered one Task 4 added.
- `identifier_unique_test.exs`: seed `(:Record {id: 'UL-1'})` and `(:Proposal {id: 'UL-1'})` and assert `rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})` names `UL-1`.

**Step 2:** Run both files — Expected: FAIL.

**Step 3:**

`identifier_form.cypher`:

```cypher
MATCH (n)
WHERE (n:Record OR n:Proposal) AND n.recorded_at = datetime($stamp)
WITH n, CASE WHEN n:Proposal THEN 'TRF' ELSE n.kind END AS prefix
WHERE NOT n.id =~ ('^' + prefix + '-[1-9][0-9]*$')
RETURN n.id AS record, prefix AS kind
ORDER BY record
```

`identifier_unique.cypher`:

```cypher
UNWIND $ids AS id
WITH DISTINCT id
OPTIONAL MATCH (r:Record {id: id})
OPTIONAL MATCH (q:Proposal {id: id})
WITH id, count(DISTINCT r) + count(DISTINCT q) AS n
WHERE n > 1
RETURN id AS record, n
ORDER BY record
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 135 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/identifier_form.cypher service/priv/rules/identifier_unique.cypher service/test/rules/identifier_form_test.exs service/test/rules/identifier_unique_test.exs
git commit -F - <<'EOF'
Hold every identifier to its prefix and a number

ADR-20261204-2p6t: Number each kind of record, and proposals, from a
sequence of its own that the service draws. The dated form is no
longer taken, and a proposal's identifier is TRF and a number.
EOF
```

### Task 18: A proposal is accepted or abandoned once

**Records:** `BR-20261203-3nxp §1, §2, §3, §4: A proposal is accepted or abandoned once`; `UI-20261203-nv78: The reply that tells the record keeper the proposal is already accepted or abandoned` (it names the proposal by its name, which of the two it is, and the change that made it so, by its version).

**Files:**
- Create: `service/priv/rules/a_proposal_is_accepted_or_abandoned_once.cypher`
- Create: `service/test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs`
- Modify: `service/lib/recs_service/rules.ex` (every `version` and `at` value of a row in one spelling)

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.Rules.AProposalIsAcceptedOrAbandonedOnceTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_is_accepted_or_abandoned_once"

  setup %{writer: w} do
    {:ok, _} = propose(w, draft("ADR", "?a"), title: "Serve the records service over MCP")
    :ok
  end

  test "an open proposal is agreed to", %{writer: w} do
    assert {:ok, %{proposal: "TRF-1"}} = agree(w, "TRF-1")
  end

  test "abandoning an accepted proposal is refused, naming the change that accepted it", %{writer: w} do
    {:ok, %{version: v}} = agree(w, "TRF-1")

    assert {:refused, [%{rule: @rule, rows: [%{"proposal" => "TRF-1", "title" => "Serve the records service over MCP", "status" => "Accepted", "version" => ^v}]}]} =
             abandon(w, "TRF-1")
  end

  test "agreeing to an abandoned proposal is refused, naming the change that abandoned it", %{writer: w} do
    {:ok, %{version: v}} = abandon(w, "TRF-1")
    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Abandoned", "version" => ^v}]}]} = agree(w, "TRF-1")
  end

  test "revising an accepted proposal is refused", %{writer: w} do
    {:ok, _} = agree(w, "TRF-1")
    assert @rule in broken_rules(revise(w, "TRF-1", %{"title" => "Other"}))
  end
end
```

**Step 2:** Run the file — Expected: FAIL (the second agreement goes through).

**Step 3:**

`a_proposal_is_accepted_or_abandoned_once.cypher`:

```cypher
MATCH (p:Proposal {id: $proposal})
CALL (p) {
  OPTIONAL MATCH (p)-[:STATUS_CHANGE]->(b:StatusChange)
  WHERE b.at < datetime($version)
  RETURN b.status AS status, b.at AS at
  ORDER BY b.at DESC
  LIMIT 1
}
WITH p, status, at WHERE status IS NOT NULL
RETURN p.id AS proposal, p.title AS title, status, toString(at) AS version
```

`RecsService.Rules.check/3` gives each row one spelling of its versions:

```elixir
  def check(tx, rules, params) do
    for {name, cypher} <- rules,
        rows = Relate.query!(tx, cypher, params),
        rows != [],
        do: %{rule: name, rows: Enum.map(rows, &spell/1)}
  end

  defp spell(row) do
    Map.new(row, fn
      {k, v} when k in ["version", "at"] and is_binary(v) -> {k, RecsService.Stamp.nine(v)}
      kv -> kv
    end)
  end
```

The executor adds the citation line of `BR-20261203-3nxp: A proposal is accepted or abandoned once` at the top of the rule file (as `//`), and `ADR-20261203-462c §Consequences` above `spell/1`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 139 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposal_is_accepted_or_abandoned_once.cypher service/test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs service/lib/recs_service/rules.ex
git commit -F - <<'EOF'
Refuse a second status, or a revision, of a closed proposal

BR-20261203-3nxp: A proposal is accepted or abandoned once. The
refusal names the proposal, its status and the version of the change
that closed it, all UI-20261203-nv78 needs.
EOF
```

### Task 19: Only a standing record is superseded or retired; the first agreed wins

**Records:** `BR-20261203-8rrx §1, §2, §3, §4, §5: A successor replaces only a standing record`; `BR-20261203-r6hv §1, §2, §3, §4: A proposal retires only a standing record`; `UI-20261203-4prr: The reply that tells the record keeper a record no longer stands` (the record, the change that took it out of standing by its version, and each successor or the word retired).

**Files:**
- Create: `service/priv/rules/a_proposal_retires_only_a_standing_record.cypher`
- Modify: `service/priv/rules/supersedes_standing.cypher`
- Create: `service/test/rules/a_proposal_retires_only_a_standing_record_test.exs`
- Modify: `service/test/rules/supersedes_standing_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_retires_only_a_standing_record"
  defp retiring(id, reason \\ "No longer holds."), do: [retires: [%{"id" => id, "reason" => reason}], title: "Retire it"]

  test "retiring a proposed record is refused at proposing", %{writer: w} do
    {:ok, _} = propose(w, draft("ADR", "?mcp"))
    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Proposed"}]}]} = propose(w, [], retiring("ADR-1"))
  end

  test "Mara's retirement agreed first: Ola's agreement is refused, naming it", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1", "Ola's reason."))
    {:ok, %{proposal: mara}} = propose(w, [], retiring("ADR-1", "Mara's reason."))
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Retired", "version" => ^v, "reason" => "Mara's reason."}]}]} =
             agree(w, ola)
  end

  test "Mara's successor accepted first: Ola's retirement is refused, naming the successor", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
    _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}))

    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Superseded", "successors" => ["ADR-2"]}]}]} = agree(w, ola)
  end
end
```

and in `supersedes_standing_test.exs`:

```elixir
  test "Mara's retirement agreed first: Ola's successor is refused at agreement, naming the retirement and its reason", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, draft("ADR", "?ola", %{"supersedes" => ["ADR-1"]}))
    :ok = retire!(w, "ADR-1", "Every service is reached over MCP.")

    assert {:refused, refusals} = agree(w, ola)
    assert %{rows: [%{"superseded" => "ADR-1", "status" => "Retired", "reason" => "Every service is reached over MCP."}]} =
             Enum.find(refusals, &(&1.rule == "supersedes_standing"))
  end
```

**Step 2:** Run both files — Expected: FAIL.

**Step 3:**

`a_proposal_retires_only_a_standing_record.cypher`:

```cypher
UNWIND $retires AS x
MATCH (o:Record {id: x.id})
CALL (o) {
  OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(s:StatusChange)
  WHERE s.at < datetime($version)
  RETURN s.status AS status, s.at AS at, s.reason AS reason
  ORDER BY s.at DESC
  LIMIT 1
}
WITH o, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(o)
CALL (n) {
  OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($version)
  RETURN y.status AS successor_status
  ORDER BY y.at DESC
  LIMIT 1
}
WITH o, status, at, reason, CASE WHEN successor_status = 'Accepted' THEN n.id END AS successor
RETURN $proposal AS proposal, o.id AS retired, status, toString(at) AS version, reason,
       [s IN collect(successor) WHERE s IS NOT NULL] AS successors
ORDER BY retired
```

`supersedes_standing.cypher` gains the same columns (`version`, `reason`, `successors`) after its `status` read, keeping `record`, `superseded`, `status`. If `CALL (n)` over a null `n` from the `OPTIONAL MATCH` fails in Relate, move the successor read into one `CALL (o) { OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(o) ... RETURN collect(...) AS successors }`.

Citation lines at the top of each file: `BR-20261203-r6hv: A proposal retires only a standing record`; `BR-20261203-8rrx: A successor replaces only a standing record`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 143 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposal_retires_only_a_standing_record.cypher service/priv/rules/supersedes_standing.cypher service/test/rules/a_proposal_retires_only_a_standing_record_test.exs service/test/rules/supersedes_standing_test.exs
git commit -F - <<'EOF'
Retire or supersede only a standing record; the first agreed wins

BR-20261203-r6hv: A proposal retires only a standing record, and
BR-20261203-8rrx: A successor replaces only a standing record, at
proposing, revising and agreeing. A refusal names the version of the
change that took the record out of standing, its successors or the
reason it was retired.
EOF
```

### Task 20: A proposed record belongs to one proposal

**Records:** `BR-20261203-31qg §1, §2: A proposed record belongs to one proposal`; `UC-20261205-75td §4b: Revise a proposal` and `UC-20261205-yjez §2b1: Send a proposal`.

**Files:**
- Create: `service/priv/rules/a_proposed_record_belongs_to_one_proposal.cypher`
- Create: `service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.Rules.AProposedRecordBelongsToOneProposalTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposed_record_belongs_to_one_proposal"

  test "Ola's own record is proposed by her proposal", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UL", "?quote"))
    assert [%{"p" => "TRF-1"}] = rows!(c, "MATCH (p:Proposal)-[:PROPOSES]->(:Record {id: 'UL-1'}) RETURN p.id AS p")
  end

  test "revising Mara's proposed record from Ola's proposal is refused, naming Mara's proposal", %{writer: w} do
    {:ok, _} = propose(w, draft("UL", "?quote"), title: "Mara's")
    {:ok, _} = propose(w, draft("BR", "?rule"), title: "Ola's")

    assert {:refused, refusals} =
             revise(w, "TRF-2", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "Mine."}]})

    assert %{rows: [%{"record" => "UL-1", "proposal" => "TRF-1", "title" => "Mara's"}]} = Enum.find(refusals, &(&1.rule == @rule))
  end

  test "removing a record of another proposal is refused", %{writer: w} do
    {:ok, _} = propose(w, draft("UL", "?quote"))
    {:ok, _} = propose(w, draft("BR", "?rule"))
    assert @rule in broken_rules(revise(w, "TRF-2", %{"remove" => ["UL-1"]}))
  end
end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** `a_proposed_record_belongs_to_one_proposal.cypher`:

```cypher
UNWIND $revised + $removed AS id
MATCH (r:Record {id: id})
OPTIONAL MATCH (own:Proposal {id: $proposal})-[:RETIRES]->(r)
WITH id, r, own WHERE own IS NULL
OPTIONAL MATCH (q:Proposal)-[:PROPOSES]->(r)
WITH id, q WHERE q IS NULL OR q.id <> $proposal
RETURN id AS record, q.id AS proposal, q.title AS title
ORDER BY record
```

Citation line at the top: `BR-20261203-31qg: A proposed record belongs to one proposal`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 146 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposed_record_belongs_to_one_proposal.cypher service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
git commit -F - <<'EOF'
Refuse a revision that touches another proposal's record

BR-20261203-31qg: A proposed record belongs to one proposal. A
revision replaces or removes only records its own proposal proposes,
or retirements it holds; a refusal names the other proposal.
EOF
```

### Task 21: A proposal's records rest only on standing records and on one another

**Records:** `BR-20261203-5x6q §1, §2, §3, §4, §5, §6, §7: A proposal's records rest only on standing records and on one another`; `UC-20261205-h9yd §5c, §5c1, §5c2: Agree to a proposal`; `ADR-20261204-15qf §Consequences` (proposals are independent).

**Files:**
- Create: `service/priv/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another.cypher`
- Create: `service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs`

**Step 1: Write the failing tests** — one per example of the rule, with its name:

```elixir
defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAnotherTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposals_records_rest_only_on_standing_records_and_on_one_another"

  defp rule_rows_of(result), do: Enum.find(elem(result, 1), &(&1.rule == @rule)).rows

  defp uc_citing(id, rel \\ "CITES", key \\ "3"),
    do: draft("UC", "?uc", %{"parts" => [%{"kind" => "Step", "key" => key, "text" => "x"}],
                              "cites" => [%{"to" => id, "from" => key, "rel" => rel}]})

  test "the one where the cited record stands", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    assert {:ok, _} = propose(w, uc_citing("BR-1"))
  end

  test "the one where the cited record is in another proposal", %{writer: w} do
    {:ok, _} = propose(w, draft("BR", "?quote"), title: "Ola's")
    assert [%{"record" => "UC-1", "part" => "3", "cited" => "BR-1", "status" => "Proposed", "proposal" => "TRF-1"}] =
             rule_rows_of(propose(w, uc_citing("BR-1")))
  end

  test "the one where the called use case is in another proposal", %{writer: w} do
    {:ok, _} = propose(w, draft("UC", "?pay"), title: "Ola's")
    assert [%{"record" => "UC-2", "part" => "3", "rel" => "CALLS", "cited" => "UC-1", "status" => "Proposed", "proposal" => "TRF-1"}] =
             rule_rows_of(propose(w, uc_citing("UC-1", "CALLS")))
  end

  test "the one where the cited record was superseded before Mara proposed", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    _ = standing!(w, draft("BR", "?accepted", %{"supersedes" => ["BR-1"]}))
    assert [%{"cited" => "BR-1", "status" => "Superseded", "successors" => ["BR-2"]}] = rule_rows_of(propose(w, uc_citing("BR-1")))
  end

  test "the one where Ola's successor is agreed to before Mara's use case", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    {:ok, %{proposal: mara}} = propose(w, uc_citing("BR-1"))
    _ = standing!(w, draft("BR", "?accepted", %{"supersedes" => ["BR-1"]}))
    assert [%{"record" => "UC-1", "part" => "3", "cited" => "BR-1", "successors" => ["BR-2"]}] = rule_rows_of(agree(w, mara))
  end

  test "the one where a term Mara's use case uses is superseded first", %{writer: w} do
    _ = standing!(w, draft("UL", "?proposal"))
    {:ok, %{proposal: mara}} = propose(w, uc_citing("UL-1", "USES", "2"))
    _ = standing!(w, draft("UL", "?successor", %{"supersedes" => ["UL-1"]}))
    assert [%{"part" => "2", "rel" => "USES", "cited" => "UL-1", "successors" => ["UL-2"]}] = rule_rows_of(agree(w, mara))
  end

  test "the one where the cited record is retired first", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    {:ok, %{proposal: mara}} = propose(w, uc_citing("BR-1"))
    :ok = retire!(w, "BR-1", "Every decision rests on the standing records by their definition")
    assert [%{"cited" => "BR-1", "status" => "Retired", "reason" => "Every decision rests on the standing records by their definition"}] =
             rule_rows_of(agree(w, mara))
  end
end
```

If the two bounded-context rules (Task 43, later) are in force when this runs, give each `UL` draft its `BELONGS_TO` edge.

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** The rule:

```cypher
MATCH (p:Proposal {id: $proposal})-[:PROPOSES]->(r:Record)
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at <= datetime($version)
  RETURN x.status AS now
  ORDER BY x.at DESC
  LIMIT 1
}
WITH p, r WHERE now = 'Proposed' OR (now = 'Accepted' AND $op = 'agree')
MATCH (r)-[:HAS_PART*0..1]->(src)-[e]->(t:Record)
WHERE type(e) IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
OPTIONAL MATCH (p)-[own:PROPOSES]->(t)
WITH r, src, e, t WHERE own IS NULL
CALL (t) {
  OPTIONAL MATCH (t)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($version)
  RETURN y.status AS status, y.at AS at, y.reason AS reason
  ORDER BY y.at DESC
  LIMIT 1
}
WITH r, src, e, t, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
CALL (t) {
  OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t)
  CALL (n) {
    OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(z:StatusChange)
    WHERE z.at < datetime($version)
    RETURN z.status AS ns ORDER BY z.at DESC LIMIT 1
  }
  RETURN [s IN collect(CASE WHEN ns = 'Accepted' THEN n.id END) WHERE s IS NOT NULL] AS successors
}
CALL (t) {
  OPTIONAL MATCH (q:Proposal)-[:PROPOSES]->(t)
  RETURN q.id AS proposal LIMIT 1
}
RETURN r.id AS record, CASE WHEN src:Part THEN src.key ELSE null END AS part, type(e) AS rel,
       t.id AS cited, status, toString(at) AS version, reason, successors, proposal
ORDER BY record, part, cited
```

If Relate refuses the nested `CALL`, split the successors read into a `CALL (t) { OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t) OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(z) WHERE z.at < datetime($version) WITH n, z ORDER BY z.at DESC WITH n, head(collect(z.status)) AS ns RETURN ... }` and record which form ran in the commit body.

Citation line at the top: `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`.

The rule's list of edge types already holds `CALLS` (with `CITES`, `USES`, `IMPORTS` and `BELONGS_TO`; `SUPERSEDES` is not in it), so example 7 needs no change to the Cypher: the same walk from each part to the record it links to refuses a `CALLS` edge to a record of another proposal.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 153 tests, 0 failures. A test elsewhere that now fails because its proposal cites a record of another proposal is a test the rule rightly refuses: change the test's set-up to agree to the cited record first, and say so in the commit body.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another.cypher service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs
git commit -F - <<'EOF'
Refuse a proposal whose records rest on what does not stand

BR-20261203-5x6q: A proposal's records rest only on standing records
and on one another, at proposing, revising and agreeing, by every
edge but supersede (cites, uses, calls, imports, belongs to). A
refusal names the edge, from which part, and what the records now say
of the record it links to: its successors, the reason it was retired,
or the proposal that holds it.
EOF
```

### Task 22: A retirement gives its reason, on its edge

**Records:** `ADR-20261204-15qf §Decision` (an edge, carrying the reason, to each accepted record it would retire); `BR-20261203-kn0t §3: Only a proposed or an accepted record changes status`.

**Files:** Modify `service/priv/rules/retirement_gives_reason.cypher`, `service/test/rules/retirement_gives_reason_test.exs`.

**Step 1: Write the failing test** (replace the file's one test)

```elixir
  test "refuses a retirement whose reason is blank", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    assert {:refused, [%{rule: "retirement_gives_reason", rows: [%{"record" => "ADR-1"}]}]} =
             propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "   "}], title: "Retire it")
  end
```

**Step 2:** Run it — Expected: FAIL (the blank reason passes parsing and no rule reads the edge).

**Step 3:**

```cypher
UNWIND $retires AS x
WITH x WHERE x.reason IS NULL OR trim(x.reason) = ''
RETURN x.id AS record
ORDER BY record
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 153 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/retirement_gives_reason.cypher service/test/rules/retirement_gives_reason_test.exs
git commit -F - <<'EOF'
Read a retirement's reason from its edge

ADR-20261204-15qf: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. The
reason is on the RETIRES edge from the proposal; a blank one is
refused when the retirement is proposed or reworded.
EOF
```

### Task 23: A record has edges only to its own category and the categories its category points to (lands after Task 43)

**Records:** `BR-20261203-5ybq §1, §2, §3: A record has edges only to its own category and the categories its category points to` (the table is its rule line; `rework.org`, 2026-12-03, gives the same table); `UI-20261203-0r5b: The reply that tells the record keeper why a write rule refused a change` (each finding names the record, the record it cites, and from which part).

**Files:**
- Create: `service/priv/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to.cypher`
- Create: `service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs`

**Step 1: Write the failing tests** — one per example of the rule, with its name:

```elixir
defmodule RecsService.Rules.ARecordHasEdgesOnlyToItsOwnCategoryAndTheCategoriesItsCategoryPointsToTest do
  use RecsService.RelateCase, async: false

  @rule "a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to"

  defp rule_rows_of(result), do: Enum.find(elem(result, 1), &(&1.rule == @rule)).rows

  defp renew_a_loan,
    do: draft("UC", "?renew", %{"title" => "Renew a loan", "parts" => [%{"kind" => "Step", "key" => "3", "text" => "The borrower renews."}]})

  setup %{writer: w} do
    _ = standing!(w, renew_a_loan())
    _ = standing!(w, draft("UI", "?screen", %{"title" => "The renewal screen"}))
    :ok
  end

  test "the one where a use case step cites the screen it shows", %{writer: w} do
    successor = Map.merge(renew_a_loan(), %{"handle" => "?renew2", "supersedes" => ["UC-1"],
                                             "cites" => [%{"from" => "3", "to" => "UI-1", "rel" => "CITES", "sections" => []}]})
    assert {:ok, _} = propose(w, successor)
  end

  test "the one where a user interface cites the step it serves", %{writer: w} do
    successor = draft("UI", "?screen2", %{"title" => "The renewal screen", "supersedes" => ["UI-1"],
                                         "cites" => [%{"from" => nil, "to" => "UC-1", "rel" => "CITES", "sections" => ["3"]}]})
    assert [%{"record" => "UI-2", "part" => nil, "rel" => "CITES", "cited" => "UC-1", "kind" => "UI", "cited_kind" => "UC"}] =
             rule_rows_of(propose(w, successor))
  end

  test "the one where an architectural decision cites another", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http", %{"title" => "Serve the catalogue over HTTP"}))
    assert {:ok, _} = propose(w, draft("ADR", "?next", %{"cites" => [%{"from" => nil, "to" => "ADR-1", "rel" => "CITES", "sections" => []}]}))
  end
end
```

**Step 2:** Run the file — Expected: FAIL (the user interface's citation of the step goes through).

**Step 3:** The rule, over the edges of the proposal's proposed records, the table written into it as the rule line gives it (a category not in the table, a feature's or a user workflow's, points to no other category; the edge types read leave out `SUPERSEDES`, since an edge to a record it supersedes is outside the rule):

```cypher
MATCH (p:Proposal {id: $proposal})-[:PROPOSES]->(r:Record)
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at <= datetime($version)
  RETURN x.status AS now
  ORDER BY x.at DESC
  LIMIT 1
}
WITH r WHERE now = 'Proposed'
MATCH (r)-[:HAS_PART*0..1]->(src)-[e]->(t:Record)
WHERE type(e) IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
WITH r, src, e, t,
     {UC: ['UI', 'BR', 'PERF', 'IO', 'DD', 'ADR', 'UL'],
      UI: ['SG', 'IO', 'DD', 'ADR', 'UL'],
      BR: ['UI', 'IO', 'DD', 'ADR', 'UL'],
      IO: ['DD', 'ADR', 'UL'],
      DD: ['ADR', 'UL'],
      SG: ['UL'], PERF: ['UL'], ADR: ['UL'],
      UL: ['BC'],
      BC: []} AS points_to
WHERE t.kind <> r.kind AND NOT t.kind IN coalesce(points_to[r.kind], [])
RETURN r.id AS record, CASE WHEN src:Part THEN src.key ELSE null END AS part, type(e) AS rel,
       t.id AS cited, r.kind AS kind, t.kind AS cited_kind
ORDER BY record, part, cited
```

If Relate refuses the map read by a key (`points_to[r.kind]`), write the table as one list of allowed pairs (`['UC>UI', 'UC>BR', …]`) and test `r.kind + '>' + t.kind IN pairs`; record which form ran in the commit body.

Citation line at the top: `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 273 tests, 0 failures (plus Task 56's 2, once landed). A test elsewhere that now fails because its draft has an edge to a category its category does not point to is a test the rule rightly refuses: change the draft's kind or its edge, and say so in the commit body.

**Step 5: Commit**

```bash
git add service/priv/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to.cypher service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs
git commit -F - <<'EOF'
Refuse an edge to a category the record's category does not point to

BR-20261203-5ybq: A record has edges only to its own category and the
categories its category points to, at proposing and revising. A
refusal names the record, the part the edge is from, the record it
links to, and the two categories. An edge to a record it supersedes
is outside the rule.
EOF
```

### Task 24: No chain of edges leads back to the record it starts from (lands after Task 23)

**Records:** `BR-20261203-6c5x §1, §2, §3: No chain of edges leads back to the record it starts from` (§1 and §2: a chain that reaches the record the proposed successor supersedes leads back to the successor); `UI-20261203-0r5b: The reply that tells the record keeper why a write rule refused a change`.

**Files:**
- Create: `service/priv/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from.cypher`
- Create: `service/test/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from_test.exs`

**Step 1: Write the failing tests** — one per example of the rule, with its name:

```elixir
defmodule RecsService.Rules.NoChainOfEdgesLeadsBackToTheRecordItStartsFromTest do
  use RecsService.RelateCase, async: false

  @rule "no_chain_of_edges_leads_back_to_the_record_it_starts_from"

  defp rule_rows_of(result), do: Enum.find(elem(result, 1), &(&1.rule == @rule)).rows
  defp citing(ids), do: %{"cites" => Enum.map(ids, &%{"from" => nil, "to" => &1, "rel" => "CITES", "sections" => []})}

  test "the one where an I/O format cites the one that cites it", %{writer: w} do
    _ = standing!(w, draft("IO", "?date", %{"title" => "The date format"}))
    _ = standing!(w, draft("IO", "?export", Map.put(citing(["IO-1"]), "title", "The loan export")))
    successor = draft("IO", "?date2", Map.merge(citing(["IO-2"]), %{"title" => "The date format", "supersedes" => ["IO-1"]}))
    assert [%{"record" => "IO-3", "chain" => ["IO-3", "IO-2", "IO-1"]}] = rule_rows_of(propose(w, successor))
  end

  test "the one where three decisions close a loop", %{writer: w} do
    _ = standing!(w, draft("ADR", "?db", %{"title" => "Run one database"}))
    _ = standing!(w, draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")))
    _ = standing!(w, draft("ADR", "?retry", Map.put(citing(["ADR-2"]), "title", "Retry from one queue")))
    successor = draft("ADR", "?db2", Map.merge(citing(["ADR-3"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    assert [%{"record" => "ADR-4", "chain" => ["ADR-4", "ADR-3", "ADR-2", "ADR-1"]}] = rule_rows_of(propose(w, successor))
  end

  test "the one where two decisions cite a third", %{writer: w} do
    _ = standing!(w, draft("ADR", "?db", %{"title" => "Run one database"}))
    _ = standing!(w, draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")))
    _ = standing!(w, draft("ADR", "?retry", Map.put(citing(["ADR-1"]), "title", "Retry from one queue")))
    assert {:ok, _} = propose(w, draft("ADR", "?both", citing(["ADR-2", "ADR-3"])))
  end
end
```

**Step 2:** Run the file — Expected: FAIL (both loops go through).

**Step 3:** The rule. A chain runs over the edges of standing records and of the proposal's own records, part by part, leaving out `SUPERSEDES` edges (an edge to a record it supersedes is outside the rule); it leads back where it reaches the proposed record or a record that record supersedes:

```cypher
MATCH (s:Record)-[:STATUS_CHANGE]->(x:StatusChange)
WHERE x.at <= datetime($version)
WITH s, x ORDER BY x.at DESC
WITH s, head(collect(x.status)) AS now
WITH collect(CASE WHEN now = 'Accepted' THEN s.id END) AS standing,
     collect(CASE WHEN now = 'Proposed' THEN s.id END) AS proposed
MATCH (p:Proposal {id: $proposal})-[:PROPOSES]->(r:Record)
WHERE r.id IN proposed OR (r.id IN standing AND $op = 'agree')
WITH standing, collect(r) AS rs
WITH standing, rs, [y IN rs | y.id] AS own
UNWIND rs AS r
MATCH path = (r)-[:HAS_PART|CITES|USES|CALLS|IMPORTS|BELONGS_TO*1..]->(back:Record)
WHERE (back = r OR (r)-[:SUPERSEDES]->(back))
  AND all(n IN nodes(path)[1..-1] WHERE n:Part OR n.id IN standing OR n.id IN own)
WITH r, [n IN nodes(path) WHERE n:Record | n.id] AS chain
ORDER BY size(chain)
WITH r, head(collect(chain)) AS chain
RETURN r.id AS record, chain
ORDER BY record
```

If Relate refuses the path over mixed edge types or the negative slice, walk one record to the next with `(a:Record)-[:HAS_PART*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(b:Record)` in a `CALL` that collects reachable records breadth first; record which form ran in the commit body.

Citation line at the top: `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 276 tests, 0 failures (plus Task 56's 2, once landed). A test elsewhere that now fails because its records form a loop is a test the rule rightly refuses: change its set-up, and say so in the commit body.

**Step 5: Commit**

```bash
git add service/priv/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from.cypher service/test/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from_test.exs
git commit -F - <<'EOF'
Refuse a proposed record whose edges lead back to it

BR-20261203-6c5x: No chain of edges leads back to the record it starts
from, at proposing, revising and agreeing. A chain that reaches a
record the proposed record supersedes leads back to it; an edge to a
record it supersedes is outside the rule. A refusal names the record
and the shortest chain, record by record.
EOF
```

---

## Part 4 — Reads

### Task 25: An agreement answers what now needs attention

**Records:** `UC-20261205-h9yd §6, §6a: Agree to a proposal`; `rework.org` (2026-12-02: "Agreeing to a proposal returns the records and open proposals that link to each record it supersedes or retires: what now needs attention").

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/lib/recs_service/writer.ex`, `service/test/recs_service/proposals_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  test "an agreement answers each standing record and open proposal that rests on what it superseded", %{writer: w} do
    _ = standing!(w, draft("BR", "?old"))
    _ = standing!(w, draft("UC", "?uc", %{"parts" => [%{"kind" => "Step", "key" => "3", "text" => "x"}],
                                          "cites" => [%{"to" => "BR-1", "from" => "3"}]}))
    {:ok, %{proposal: other}} = propose(w, draft("UI", "?ui", %{"cites" => [%{"to" => "BR-1"}]}), title: "Other")
    {:ok, %{proposal: p}} = propose(w, draft("BR", "?new", %{"supersedes" => ["BR-1"]}))

    assert {:ok, %{attention: [%{"id" => "BR-1", "status" => "Superseded", "records" => records, "proposals" => [%{"id" => ^other, "title" => "Other"}]}]}} =
             agree(w, p)

    assert %{"id" => "UC-1", "part" => "3", "rel" => "CITES"} in Enum.map(records, &Map.take(&1, ["id", "part", "rel"]))
  end

  test "an agreement answers each use case that calls what it superseded", %{writer: w} do
    _ = standing!(w, draft("UC", "?old"))
    _ = standing!(w, draft("UC", "?caller", %{"parts" => [%{"kind" => "Step", "key" => "2", "text" => "x"}],
                                              "cites" => [%{"to" => "UC-1", "from" => "2", "rel" => "CALLS"}]}))
    {:ok, %{proposal: p}} = propose(w, draft("UC", "?new", %{"supersedes" => ["UC-1"]}))

    assert {:ok, %{attention: [%{"id" => "UC-1", "status" => "Superseded", "records" => [%{"id" => "UC-2", "part" => "2", "rel" => "CALLS"}]}]}} =
             agree(w, p)
  end

  test "an agreement answers each I/O format that imports what it superseded", %{writer: w} do
    _ = standing!(w, draft("IO", "?old"))
    _ = standing!(w, draft("IO", "?importer", %{"cites" => [%{"to" => "IO-1", "rel" => "IMPORTS"}]}))
    {:ok, %{proposal: p}} = propose(w, draft("IO", "?new", %{"supersedes" => ["IO-1"]}))

    assert {:ok, %{attention: [%{"id" => "IO-1", "status" => "Superseded", "records" => [%{"id" => "IO-2", "rel" => "IMPORTS"}]}]}} =
             agree(w, p)
  end

  test "an agreement answers each term that belongs to a bounded context it superseded", %{writer: w} do
    _ = standing!(w, draft("BC", "?old"))
    _ = standing!(w, draft("UL", "?term", %{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}))
    {:ok, %{proposal: p}} = propose(w, draft("BC", "?new", %{"supersedes" => ["BC-1"]}))

    assert {:ok, %{attention: [%{"id" => "BC-1", "status" => "Superseded", "records" => [%{"id" => "UL-1", "rel" => "BELONGS_TO"}]}]}} =
             agree(w, p)
  end

  test "an agreement that supersedes and retires nothing answers nothing to attend to", %{writer: w} do
    {:ok, %{proposal: p}} = propose(w, draft("UL", "?a"))
    assert {:ok, %{attention: []}} = agree(w, p)
  end

  test "an agreement answers what rests on a record it retired", %{writer: w} do
    _ = standing!(w, draft("BR", "?old"))
    _ = standing!(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1"}]}))
    {:ok, %{proposal: p}} = propose(w, [], retires: [%{"id" => "BR-1", "reason" => "Gone."}], title: "Retire")
    assert {:ok, %{attention: [%{"id" => "BR-1", "status" => "Retired", "records" => [%{"id" => "UC-1"}]}]}} = agree(w, p)
  end
```

(The test's `UI` proposal cites `BR-1` while `BR-1` stands, so `A proposal's records rest only on standing records and on one another` lets it be proposed.)

**Step 2:** Run the file — Expected: FAIL (no `attention` key).

**Step 3:** In `RecsService.Reads`:

```elixir
  def attention(conn, proposal) do
    withdrawn =
      rows(
        conn,
        """
        MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(a:StatusChange {status: 'Accepted'})
        MATCH (o:Record)-[:STATUS_CHANGE]->(s:StatusChange)
        WHERE s.at = a.at AND s.status IN ['Superseded', 'Retired']
        RETURN o.id AS id, o.title AS title, s.status AS status
        ORDER BY id
        """,
        %{id: proposal}
      )

    Enum.map(withdrawn, fn o ->
      records =
        cited_by(conn, o["id"])
        |> Enum.map(&%{"id" => &1["from"], "title" => &1["title"], "rel" => &1["rel"], "part" => &1["part"]})

      successors =
        rows(
          conn,
          """
          MATCH (n:Record)-[:SUPERSEDES]->(:Record {id: $id})
          #{status_of("n", "status")}
          WITH n, status WHERE status = 'Accepted'
          RETURN n.id AS id, n.title AS title, 'SUPERSEDES' AS rel, null AS part
          ORDER BY id
          """,
          %{id: o["id"], p: @end_of_time}
        )

      proposals =
        rows(
          conn,
          """
          MATCH (q:Proposal)
          CALL (q) { OPTIONAL MATCH (q)-[:STATUS_CHANGE]->(s:StatusChange) RETURN count(s) AS closed }
          WITH q WHERE closed = 0
          OPTIONAL MATCH (q)-[ret:RETIRES]->(:Record {id: $id})
          OPTIONAL MATCH (q)-[:PROPOSES]->(:Record)-[:HAS_PART*0..1]->()-[e]->(:Record {id: $id})
          WHERE type(e) IN $rels OR type(e) = 'SUPERSEDES'
          WITH q, count(ret) + count(e) AS links WHERE links > 0
          RETURN q.id AS id, q.title AS title
          ORDER BY toInteger(substring(q.id, 4))
          """,
          %{id: o["id"], rels: @citing}
        )

      Map.merge(o, %{"records" => records ++ successors, "proposals" => proposals})
    end)
  end
```

In `Writer.handle_call({:apply_op, ...})`, after a committed agreement:

```elixir
        {:ok, %{} = done} when change.op == :agree ->
          {:ok, Map.put(done, :attention, RecsService.Reads.attention(state.conn, change.proposal))}
```

(placed before the general `{:ok, done}` clause; a dry-run agreement committed nothing, so its list is empty).

Citation line above `attention/2`: `UC-20261205-h9yd §6: Agree to a proposal`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/lib/recs_service/writer.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Answer an agreement with what now needs attention

UC-20261205-h9yd: Agree to a proposal, step 6: each standing record
and each open proposal that has, or holds a record that has, an edge
to a record the proposal superseded or retired.
EOF
```

### Task 26: Read proposals only as they are now

**Records:** `ADR-20261204-15qf §Consequences` (proposals are read only as they are now; a read of proposals as of an earlier point is refused; which proposal accepted a record, and when, stays readable); `UC-20261204-h940 §1: Review a proposal`.

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/lib/recs_service/web.ex`; create `service/test/recs_service/proposal_reads_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.ProposalReadsTest do
  use RecsService.RelateCase, async: false
  import Plug.Test

  alias RecsService.{Reads, Web}

  defp get(ctx, path) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  test "the open proposals, each with how many records it proposes and retires", %{writer: w, conn: c} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, _} = propose(w, [draft("UL", "?a"), draft("UL", "?b")], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Define a quote")
    assert [%{"id" => "TRF-2", "title" => "Define a quote", "records" => 2, "retires" => 1}] = Reads.proposals(c)
  end

  test "one proposal: its status, its records by record name, its retirements with reasons", %{writer: w, conn: c} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, _} = propose(w, draft("UL", "?a", %{"title" => "Quote"}), retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Define a quote")

    assert {:ok, %{"id" => "TRF-2", "title" => "Define a quote", "status" => nil,
                   "records" => [%{"id" => "UL-1", "title" => "Quote", "status" => "Proposed"}],
                   "retires" => [%{"id" => "ADR-1", "reason" => "Gone."}]}} = Reads.proposal(c, "TRF-2")
  end

  test "one proposal with each record's text, for review", %{writer: w, conn: c} do
    {:ok, _} = propose(w, draft("UL", "?a", %{"text" => "A price offered."}))
    assert {:ok, %{"records" => [%{"id" => "UL-1", "text" => "A price offered.", "parts" => [], "cites" => []}]}} = Reads.proposal(c, "TRF-1", text: true)
  end

  test "a read of proposals as of a version is refused, and so is the proposed projection's", ctx do
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/proposals?as_of=2026-12-01T00:00:00.000000000Z")
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/proposals/TRF-1?as_of=2026-12-01T00:00:00.000000000Z")
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/projections/UL?proposed=true&as_of=2026-12-01T00:00:00.000000000Z")
  end
end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** In `RecsService.Reads`:

```elixir
  def proposals(conn) do
    rows(
      conn,
      """
      MATCH (p:Proposal)
      CALL (p) { OPTIONAL MATCH (p)-[:STATUS_CHANGE]->(s:StatusChange) RETURN count(s) AS closed }
      WITH p WHERE closed = 0
      OPTIONAL MATCH (p)-[:PROPOSES]->(r:Record)
      #{status_of("r", "rs")}
      WITH p, count(CASE WHEN rs = 'Proposed' THEN r END) AS records
      OPTIONAL MATCH (p)-[:RETIRES]->(o:Record)
      RETURN p.id AS id, p.title AS title, records, count(o) AS retires
      ORDER BY toInteger(substring(p.id, 4))
      """,
      %{p: @end_of_time}
    )
  end

  def proposal(conn, id, opts \\ []) do
    case rows(conn, "MATCH (p:Proposal {id: $id}) RETURN p.id AS id, p.title AS title, toString(p.recorded_at) AS recorded_at", %{id: id}) do
      [] ->
        :not_found

      [p] ->
        history =
          rows(conn, "MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(s) RETURN s.status AS status, toString(s.at) AS at ORDER BY s.at", %{id: id})
          |> Enum.map(&Map.update!(&1, "at", fn at -> Stamp.nine(at) end))

        records =
          rows(
            conn,
            """
            MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
            #{status_of("r", "status")}
            RETURN r.id AS id, r.title AS title, r.kind AS kind, status
            ORDER BY id
            """,
            %{id: id, p: @end_of_time}
          )

        records =
          if Keyword.get(opts, :text, false),
            do: Enum.map(records, fn r -> {:ok, s} = show(conn, r["id"]); Map.merge(r, %{"text" => s.record["text"], "parts" => s.parts, "cites" => s.cites}) end),
            else: records

        retires =
          rows(conn, "MATCH (:Proposal {id: $id})-[e:RETIRES]->(o:Record) RETURN o.id AS id, o.title AS title, e.reason AS reason ORDER BY id", %{id: id})

        last = List.last(history)

        {:ok,
         p
         |> Map.update!("recorded_at", &Stamp.nine/1)
         |> Map.merge(%{"status" => last && last["status"], "history" => history, "records" => records, "retires" => retires})}
    end
  end
```

In `RecsService.Web`:

```elixir
  @now_only %{"error" => "proposals are read only as they are now"}

  defp route(conn, "GET", ["proposals"], o) do
    if conn.query_params["as_of"], do: reply(conn, 400, @now_only), else: reply(conn, 200, Reads.proposals(o.relate))
  end

  defp route(conn, "GET", ["proposals", id], o) do
    cond do
      conn.query_params["as_of"] -> reply(conn, 400, @now_only)
      true ->
        case Reads.proposal(o.relate, id, text: conn.query_params["text"] in ~w(1 true)) do
          {:ok, p} -> reply(conn, 200, p)
          :not_found -> reply(conn, 404, %{"error" => "no proposal #{id}"})
        end
    end
  end
```

and in the projections route, before answering: `if proposed and conn.query_params["as_of"], do: reply(conn, 400, @now_only)`.

Citation line above `proposals/1` and the routes: `ADR-20261204-15qf §Consequences`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 163 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/lib/recs_service/web.ex service/test/recs_service/proposal_reads_test.exs
git commit -F - <<'EOF'
Read proposals only as they are now

ADR-20261204-15qf: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. The
open proposals, and one proposal with its records and retirements,
with each record's text for review; a read of proposals as of a
version is refused.
EOF
```

### Task 27: show names the proposals a record belongs to

**Records:** `ADR-20261204-15qf §Consequences` (which proposal accepted a record, and when, stays readable); `UC-20261205-4thk §1a1: Validate a proposal against the standing records` (the agent names the change that took a record out of standing).

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/test/recs_service/reads_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  test "show names the proposal that proposed a record, and its status", %{writer: w, conn: c} do
    _ = standing!(w, draft("UL", "?a"), title: "Define a quote")
    assert {:ok, %{proposals: [%{"id" => "TRF-1", "title" => "Define a quote", "rel" => "PROPOSES", "status" => "Accepted"}]}} = Reads.show(c, "UL-1")
  end

  test "show names an open proposal that would retire a record, and gives none as of a version", %{writer: w, conn: c} do
    _ = standing!(w, draft("ADR", "?a"))
    {:ok, %{version: v}} = propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Retire it")
    assert {:ok, %{proposals: [_, %{"id" => "TRF-2", "rel" => "RETIRES", "status" => nil}]}} = Reads.show(c, "ADR-1")
    assert {:ok, shown} = Reads.show(c, "ADR-1", as_of: v)
    refute Map.has_key?(shown, :proposals)
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:** In `show/3`, after building the map, when `opts[:as_of]` is nil add:

```elixir
        proposals =
          rows(
            conn,
            """
            MATCH (q:Proposal)-[e:PROPOSES|RETIRES]->(:Record {id: $id})
            CALL (q) {
              OPTIONAL MATCH (q)-[:STATUS_CHANGE]->(s:StatusChange)
              RETURN s.status AS status ORDER BY s.at DESC LIMIT 1
            }
            RETURN q.id AS id, q.title AS title, type(e) AS rel, status
            ORDER BY toInteger(substring(q.id, 4))
            """,
            %{id: id}
          )
```

and put it under `:proposals`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 165 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/test/recs_service/reads_test.exs
git commit -F - <<'EOF'
Name in show the proposals a record belongs to

ADR-20261204-15qf: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. Which
proposal accepted a record, and an open one that would retire it, as
they are now.
EOF
```

### Task 28: A renumbered record is found by its old identifier

**Records:** `ADR-20261202-2ay3 §Consequences` (its old identifier stays findable).

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/lib/recs_service/web.ex`, `service/lib/recs_service/schema.ex`; create `service/test/recs_service/former_id_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.FormerIdTest do
  use RecsService.RelateCase, async: false
  import Plug.Test

  alias RecsService.{Reads, Web}

  defp get(ctx, path) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  setup %{writer: w, conn: c} do
    _ = standing!(w, draft("UL", "?a", %{"title" => "Term"}))
    _ = standing!(w, draft("UL", "?b", %{"supersedes" => ["UL-1"]}))
    rows!(c, "MATCH (r:Record {id: 'UL-1'}) SET r.former_id = 'UL-20261015-jvrn'")
    :ok
  end

  test "show of an old identifier answers for the renumbered record, saying so", ctx do
    assert {200, %{"record" => %{"id" => "UL-1"}, "renumbered_from" => "UL-20261015-jvrn"}} = get(ctx, "/records/UL-20261015-jvrn")
  end

  test "lineage of an old identifier answers for the renumbered record", ctx do
    assert {200, %{"successors" => [%{"id" => "UL-2"}]}} = get(ctx, "/records/UL-20261015-jvrn/lineage")
  end

  test "search matches an old identifier", %{conn: c} do
    assert [%{"id" => "UL-1"} | _] = Reads.search(c, "UL-20261015-jvrn", all: true)
  end
end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:**

`Reads.resolve/2`:

```elixir
  def resolve(conn, id) do
    case rows(conn, "MATCH (r:Record) WHERE r.id = $id OR r.former_id = $id RETURN r.id AS id", %{id: id}) do
      [%{"id" => ^id}] -> {id, nil}
      [%{"id" => new}] -> {new, id}
      _ -> {id, nil}
    end
  end
```

In `RecsService.Web`, every `["records", id | _]` route first does `{id, former} = Reads.resolve(o.relate, id)`, and the show route adds `"renumbered_from" => former` when `former` is not nil. In `Reads.search/3`, prepend an exact hit:

```elixir
    former =
      rows(conn, """
      MATCH (r:Record {former_id: $q})
      #{status_of("r", "status")}
      RETURN r.id AS id, r.title AS title, r.kind AS kind, status, 1.0e9 AS score, null AS part
      """, params)
```

and add `former` to `records ++ parts`. In `RecsService.Schema` add `"CREATE RANGE INDEX record_former_id IF NOT EXISTS FOR (r:Record) ON (r.former_id)"`.

Citation line above `resolve/2`: `ADR-20261202-2ay3 §Consequences`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 168 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/lib/recs_service/web.ex service/lib/recs_service/schema.ex service/test/recs_service/former_id_test.exs
git commit -F - <<'EOF'
Find a renumbered record by its old identifier

ADR-20261202-2ay3: Migrate the records once. The old identifier stays
findable: every record read takes it and answers for the renumbered
record, show says so, and search matches it.
EOF
```

### Task 29: The web answers carry the new keys

**Records:** `ADR-20261203-462c §Decision` (versions passed as strings).

**Files:** Modify `service/test/recs_service/web_test.exs`.

**Step 1: Write the tests** (append; they may pass at once, being the HTTP view of Tasks 25 and 27)

```elixir
  test "an agreement's answer carries what now needs attention", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "records" => [draft("UL", "?a")]})
    assert {200, %{"version" => _, "proposal" => ^p, "attention" => []}} = call(ctx, :post, "/changes", %{"op" => "agree", "proposal" => p})
  end

  test "an abandonment's answer names the records it abandoned", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "records" => [draft("UL", "?a")]})
    assert {200, %{"abandoned" => ["UL-1"]}} = call(ctx, :post, "/changes", %{"op" => "abandon", "proposal" => p})
  end

  test "a shown record names its proposals", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "records" => [draft("UL", "?a")]})
    assert {200, %{"proposals" => [%{"id" => ^p, "rel" => "PROPOSES"}]}} = call(ctx, :get, "/records/UL-1")
  end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 171 tests, 0 failures. Fix whatever key the JSON encoder drops (atom keys become strings through `Web.plain/1`).

**Step 3: Commit**

```bash
git add service/test/recs_service/web_test.exs
git commit -F - <<'EOF'
Check the web answers to agreeing, abandoning and showing

UC-20261205-h9yd: Agree to a proposal, step 6, over HTTP; the
abandoned records and a record's proposals likewise.
EOF
```

---

## Part 5 — recs-db

recs-db's tests use a fake HTTP function and need no service. Commands: `cd $W/recs_db && mix test`.

### Task 30: accept and abandon a proposal

**Records:** `UC-20261205-h9yd §5, §6: Agree to a proposal`; `UC-20261204-h6dt §2: Abandon a proposal`; `ADR-20261204-3ayh §Consequences` (an agreement or an abandonment is the proposal's identifier); `rework.org` ("Any text an LLM produces for the user, recs-db output included, names a record by its title or record name").

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — replace "accept and abandon send one status change per identifier, in one record change" and "abandon sends one abandon operation per identifier" by:

```elixir
  test "accept sends the agreement of one proposal and prints its name and version" do
    answer = %{"version" => "2026-12-03T09:58:01.204117350Z", "proposal" => "TRF-14", "title" => "Define a quote", "attention" => []}
    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "agree", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote accepted at 2026-12-03T09:58:01.204117350Z\n"
  end

  test "accept prints what now needs attention, by record name" do
    answer = %{
      "version" => "V", "proposal" => "TRF-14", "title" => "Define a quote",
      "attention" => [%{"id" => "BR-3", "title" => "Old rule", "status" => "Superseded",
                        "records" => [%{"id" => "UC-2", "title" => "Agree", "rel" => "CITES", "part" => "5"}],
                        "proposals" => [%{"id" => "TRF-15", "title" => "Other"}]}]
    }

    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out =~ "Now needs attention:\n"
    assert out =~ "  BR-3: Old rule (Superseded)\n"
    assert out =~ "    UC-2: Agree, at 5, cites it\n"
    assert out =~ "    TRF-15: Other\n"
  end

  test "accept prints a term's bounded context edge as belongs to it" do
    answer = %{
      "version" => "V", "proposal" => "TRF-14", "title" => "Define a quote",
      "attention" => [%{"id" => "BC-1", "title" => "Core domain", "status" => "Superseded",
                        "records" => [%{"id" => "UL-4", "title" => "Quote", "rel" => "BELONGS_TO", "part" => nil}],
                        "proposals" => []}]
    }

    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out =~ "    UL-4: Quote, belongs to it\n"
  end

  test "abandon sends the abandonment of one proposal and names each record abandoned" do
    answer = %{"version" => "V", "proposal" => "TRF-14", "title" => "Define a quote", "abandoned" => ["UL-36"]}
    {0, out} = CLI.run(["abandon", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "abandon", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote abandoned at V\nAbandoned: UL-36\n"
  end
```

**Step 2:** Run: `cd $W/recs_db && mix test` — Expected: FAIL.

**Step 3:** Replace the `[move | ids]` command with:

```elixir
  defp command([move, trf], f, http) when move in ~w(accept abandon) do
    op = if move == "accept", do: "agree", else: "abandon"
    said = if move == "accept", do: "accepted", else: "abandoned"

    send_op(http, %{"op" => op, "proposal" => trf}, f, false, fn a ->
      name(a["proposal"], a["title"]) <> " #{said} at #{a["version"]}\n" <> abandoned(a["abandoned"]) <> attention(a["attention"])
    end)
  end

  defp send_op(http, op, f, dry_run, render) do
    case http.(:post, "/changes", Map.put(op, "dry_run", dry_run)) do
      {:ok, 200, answer} when is_map_key(f, :json) -> {0, JSON.encode!(answer) <> "\n"}
      {:ok, 200, %{"dry_run" => true}} -> {0, "The change would be applied; nothing was written.\n"}
      {:ok, 200, answer} -> {0, render.(answer)}
      {:ok, 409, %{"refused" => refusals}} -> {1, refused(refusals)}
      {:ok, 400, %{"malformed" => problems}} -> {1, malformed(problems)}
      other -> failed(other)
    end
  end

  defp abandoned(nil), do: ""
  defp abandoned([]), do: ""
  defp abandoned(ids), do: "Abandoned: " <> Enum.join(ids, ", ") <> "\n"

  defp attention(nil), do: ""
  defp attention([]), do: ""

  defp attention(items) do
    "Now needs attention:\n" <>
      Enum.map_join(items, "", fn o ->
        "  " <> name(o["id"], o["title"]) <> " (#{o["status"]})\n" <>
          Enum.map_join(o["records"], "", fn r ->
            at = if r["part"], do: ", at #{r["part"]}", else: ""
            rel = if r["rel"] == "BELONGS_TO", do: "belongs to", else: String.downcase(r["rel"])
            "    " <> name(r["id"], r["title"]) <> at <> ", #{rel} it\n"
          end) <>
          Enum.map_join(o["proposals"], "", &("    " <> name(&1["id"], &1["title"]) <> "\n"))
      end)
  end
```

Update `@usage`: `accept TRF-N | abandon TRF-N`.

**Step 4:** Run: `mix test` — Expected: 29 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Accept or abandon a proposal from recs-db

UC-20261205-h9yd: Agree to a proposal and UC-20261204-h6dt: Abandon a
proposal. recs-db sends the proposal's identifier and prints its
name, the version, the records abandoned and what now needs
attention.
EOF
```

### Task 31: retire is a proposal of one retirement

**Records:** `rework.org` ("`retire ID --reason SENTENCE` stays, making a proposal of that one retirement"); `BR-20261204-69jk §1, §2: A proposal has a title`; `ADR-20261204-3ayh §Consequences`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — replace "retire sends its reason" by:

```elixir
  test "retire proposes one retirement, with its reason, under its title" do
    answer = %{"version" => "V", "proposal" => "TRF-15", "title" => "Stop serving over HTTP", "ids" => %{}}
    {0, out} = CLI.run(["retire", "ADR-4", "--reason", "No longer holds.", "--title", "Stop serving over HTTP"], fake([{{:post, "/changes"}, {200, answer}}]))

    assert_received {:request, :post, "/changes",
                     %{"op" => "propose", "title" => "Stop serving over HTTP", "records" => [],
                       "retires" => [%{"id" => "ADR-4", "reason" => "No longer holds."}]}}

    assert out == "TRF-15: Stop serving over HTTP proposed at V\n"
  end

  test "retire under no title is refused before sending" do
    assert {2, out} = CLI.run(["retire", "ADR-4", "--reason", "No longer holds."], fake([]))
    assert out =~ "--title"
    refute_received {:request, _, _, _}
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:**

```elixir
  defp command(["retire", id], %{reason: reason, title: title} = f, http) do
    send_op(http, %{"op" => "propose", "title" => title, "records" => [], "retires" => [%{"id" => id, "reason" => reason}]}, f, false, &proposed/1)
  end

  defp command(["retire", _], _f, _http), do: {2, "retire needs --reason SENTENCE and --title TITLE\n"}

  defp proposed(a), do: name(a["proposal"], a["title"]) <> " proposed at #{a["version"]}\n"
```

Add `title: :string` to the `OptionParser` switches; `@usage`: `retire ID --reason SENTENCE --title TITLE`.

**Step 4:** Run: `mix test` — Expected: 30 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Retire a record by proposing its retirement

BR-20261204-69jk: A proposal has a title. recs-db retire sends a
proposal of one retirement, with its reason and title, and refuses to
send without a title.
EOF
```

### Task 32: proposals and proposal

**Records:** `UC-20261204-h940 §1: Review a proposal`; `ADR-20261204-15qf §Consequences`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests**

```elixir
  test "proposals lists each open proposal by name, with what it proposes and retires" do
    rows = [%{"id" => "TRF-14", "title" => "Define a quote", "records" => 2, "retires" => 1}]
    {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, rows}}]))
    assert out == "TRF-14: Define a quote (proposes 2, retires 1)\n"
  end

  test "no open proposal is said so" do
    {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, []}}]))
    assert out == "No open proposals.\n"
  end

  test "proposal shows its status, its records and retirements by record name, with no text" do
    p = %{"id" => "TRF-14", "title" => "Define a quote", "status" => nil, "history" => [],
          "records" => [%{"id" => "UL-36", "title" => "Quote", "kind" => "UL", "status" => "Proposed"}],
          "retires" => [%{"id" => "ADR-4", "title" => "Serve over HTTP", "reason" => "Gone."}]}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Define a quote\nOpen\nProposes:\n  UL-36: Quote\nRetires:\n  ADR-4: Serve over HTTP, because Gone.\n"
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:**

```elixir
  defp command(["proposals"], f, http) do
    get(http, "/proposals", f, [], fn
      [] -> "No open proposals.\n"
      rows -> lines(rows, &(name(&1["id"], &1["title"]) <> " (proposes #{&1["records"]}, retires #{&1["retires"]})"))
    end)
  end

  defp command(["proposal", trf], f, http) when not is_map_key(f, :file),
    do: get(http, "/proposals/#{seg(trf)}", f, [], &proposal/1)

  defp proposal(p) do
    last = List.last(p["history"]) || %{}
    status = if p["status"], do: "#{p["status"]} at #{last["at"]}", else: "Open"

    [
      name(p["id"], p["title"]),
      status,
      if(p["records"] != [], do: ["Proposes:" | for(r <- p["records"], do: "  " <> name(r["id"], r["title"]) <> status_note(r["status"] |> then(&if(&1 == "Proposed", do: nil, else: &1))))], else: []),
      if(p["retires"] != [], do: ["Retires:" | for(r <- p["retires"], do: "  " <> name(r["id"], r["title"]) <> ", because " <> r["reason"])], else: [])
    ]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end
```

`@usage` gains `proposals` and `proposal TRF-N`.

**Step 4:** Run: `mix test` — Expected: 33 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
List the open proposals and show one by name

UC-20261204-h940: Review a proposal, step 1. Each record and
retirement by record name; no record text passes through the agent.
EOF
```

### Task 33: A renumbered record, and a read the service refuses

**Records:** `ADR-20261202-2ay3 §Consequences`; `ADR-20261204-15qf §Consequences`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests**

```elixir
  test "show of an old identifier says the record was renumbered" do
    shown = Map.put(put_in(@term, ["record", "id"], "UL-30"), "renumbered_from", "UL-20261015-jvrn")
    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([]) |> always(200, shown))
    assert out =~ "UL-20261015-jvrn was renumbered UL-30.\nUL-30: Term\n"
  end

  test "a read the service refuses prints the service's reason" do
    {1, out} = CLI.run(["projection", "UL", "--proposed", "--as-of", "V"], fake([]) |> always(400, %{"error" => "proposals are read only as they are now"}))
    assert out == "proposals are read only as they are now\n"
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:** In `show/1`, prepend `"#{s["renumbered_from"]} was renumbered #{r["id"]}."` when `s["renumbered_from"]` is set; add `defp failed({:ok, 400, %{"error" => message}}), do: {1, message <> "\n"}` before the general clause; in `show/1` print each of `s["proposals"]` as `"Proposed by " | "Would be retired by "` and its name, with its status where it has one.

**Step 4:** Run: `mix test` — Expected: 35 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Say when a record was renumbered, and why a read was refused

ADR-20261202-2ay3: Migrate the records once; the old identifier
stays findable. A read of proposals as of a version is refused, as
ADR-20261204-15qf says, and recs-db prints the service's reason.
EOF
```

### Tasks 34, 35 and 36: moved to Part 5c

Rewritten to the I/O format spoke, and split into Tasks 62–76 around them, in Part 5c, which lands after Part 5b.

---

## Part 5b — The move of an edge

Lands after Task 33 and before Part 5c (Tasks 62–76 and 34–36), which comes before Task 37, in this plan's worktree, but for Task 56 (waits on Gate E), which lands whenever its gate opens, before Task 57 if it can. Task 53 is folded into Part 5c (Tasks 71 and 75), and the review-file half of Task 55 into Task 76: both read or write a file whose reader Part 5c builds. Read "The move of an edge (extension of 2026-12-05)" first.

The worked case every service test of this part starts from, on a fresh store (a made-up library, as the records' examples are):

```elixir
  # in RecsService.RelateCase, added by Task 45
  def library!(writer) do
    standing!(writer, [
      draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. The library refuses a reserved book.\n",
                              "parts" => [%{"kind" => "Step", "key" => "4", "text" => "The library refuses a reserved book."}]}),
      draft("UC", "?return", %{"title" => "Return a book", "text" => "2. A reserved book is refused, as [[?renew §4]] says.\n",
                               "parts" => [%{"kind" => "Step", "key" => "2", "text" => "A reserved book is refused, as [[?renew §4]] says."}],
                               "cites" => [%{"to" => "?renew", "sections" => ["4"], "from" => "2"}]})
    ])
  end

  def renew_successor(overrides \\ %{}) do
    draft("UC", "?renew2", Map.merge(%{"title" => "Renew a loan", "supersedes" => ["UC-1"], "text" => "5. The library refuses a reserved book.\n",
                                       "parts" => [%{"kind" => "Step", "key" => "5", "text" => "The library refuses a reserved book."}]}, overrides))
  end

  def return_move(overrides \\ %{}) do
    Map.merge(%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
                "successor" => "?renew2", "sections" => ["5"]}, overrides)
  end
```

`library!/1` gives `UC-1: Renew a loan` (step 4) and `UC-2: Return a book`, whose step 2 cites `UC-1 §4` in its edges and, in double brackets, in its text, both standing under `TRF-1`. `renew_successor/1` is the draft of `UC-1`'s successor, which refuses a reserved book at its step 5; `return_move/1` the move of `UC-2`'s edge to it.

### Task 44: Parse the edges a proposal moves

**Records:** `IO-20261205-1dbe: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves` (the `moves` member, its `move` and `edge`, "absent, none", a BELONGS_TO edge with no sections and no from); `DD-20261205-sm8f §v1, §v2: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`; `DD-20261205-4a3p §v6, §v7: A proposal is its title, the records it proposes, the records it would retire and the edges it moves`; `IO-20261205-qk7r: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` (a move in a revision names its successor by identifier, or by handle where the revision adds it).

**Files:** Modify `service/lib/recs_service/change.ex`, `service/test/recs_service/change_test.exs`.

**Step 1: Write the failing tests** (append to `RecsService.ChangeTest`)

```elixir
  defp succ(handle, supersedes), do: Map.merge(draft(handle), %{"kind" => "UC", "supersedes" => supersedes})
  defp mv(overrides \\ %{}),
    do: Map.merge(%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "2"}, "successor" => "?n", "sections" => ["5"]}, overrides)
  defp moving(moves, records \\ [succ("?n", ["UC-1"])]),
    do: Change.parse_op(%{"op" => "propose", "title" => "t", "records" => records, "moves" => moves})

  test "a proposal's moves are parsed in order, the edge's kind CITES where absent" do
    assert {:ok, %{moves: [%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
                             "successor" => "?n", "sections" => ["5"]}]}} = moving([mv()])
  end

  test "a proposal with no moves member moves no edge" do
    assert {:ok, %{moves: []}} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft("?q")]})
  end

  test "an edge that names a handle is malformed" do
    assert {:malformed, [%{at: "change.moves[0].edge.to"}]} = moving([mv(%{"edge" => %{"to" => "?n", "sections" => ["4"]}})])
  end

  test "a supersession is no edge that moves" do
    assert {:malformed, [%{at: "change.moves[0].edge.rel"}]} = moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "SUPERSEDES"}})])
  end

  test "an edge moved twice is malformed" do
    assert {:malformed, [%{at: "change.moves[1]"}]} = moving([mv(), mv(%{"sections" => ["6"]})])
  end

  test "a move to a record of the proposal that does not supersede the record the edge names is malformed" do
    assert {:malformed, [%{at: "change.moves[0].successor"}]} = moving([mv()], [succ("?n", ["UC-7"])])
    assert {:malformed, [%{at: "change.moves[0].successor"}]} = moving([mv(%{"successor" => "?absent"})])
  end

  test "a BELONGS_TO edge has no sections and no part" do
    assert {:malformed, [%{at: "change.moves[0].edge"}]} =
             moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "BELONGS_TO", "sections" => ["1"]}})])
  end

  test "a revision's moves name their successor by identifier or by a handle it adds" do
    assert {:ok, %{op: :revise, moves: [%{"successor" => "UC-3"}]}} =
             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => "UC-3"})]})
  end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/change_test.exs` — Expected: FAIL (no `moves` key; `moves` read as an unknown member).

**Step 3:** In `Change.parse_op/1`, read `moves` for `propose` and `revise` (absent, `[]`): each an object of `record` (an identifier), `edge` (an object of `to`, an identifier; `rel`, one of `CITES`, `USES`, `CALLS`, `IMPORTS`, `BELONGS_TO`, default `CITES`; `sections`, default `[]`; `from`, default `nil`; `BELONGS_TO` with neither `sections` nor `from`), `successor` and `sections` (default `[]`). Each problem at its path, as the other members' are. For `propose`, the successor is a handle that heads one of the records, and that record's `supersedes` holds `edge.to` (`§v6`); for `revise`, it is an identifier or a handle the revision's records add, and `§v6` is checked by the writer against the proposal as revised (Task 46). No two moves share `record` and `edge` (`§v7`), the later one malformed.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 179 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/change.ex service/test/recs_service/change_test.exs
git commit -F - <<'EOF'
Parse the edges a proposal moves

IO-20261205-1dbe: A proposal is sent to the service as one JSON
object of its title, its records, its retirements and the edges it
moves, under DD-20261205-sm8f and DD-20261205-4a3p.
EOF
```

### Task 45: Make a proposal that holds the edges it moves

**Records:** `DD-20261205-4a3p §v6: A proposal is its title, the records it proposes, the records it would retire and the edges it moves`; `DD-20261205-sm8f: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`; `ADR-20261205-rpn5 §Decision, §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place` (moved at the acceptance, as the proposal holds it; a withdrawn record's edges never moved); `UC-20261205-yjez §1, §2: Send a proposal`; `BR-20261203-fkvg: No citation joins a missing record or section`; `IO-20261204-gcr3: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` (a dry run writes nothing).

**Files:** Modify `service/lib/recs_service/proposals.ex`, `service/test/support/relate_case.ex` (the three helpers above; `propose/3` sends `"moves" => Keyword.get(opts, :moves, [])`); create `service/test/recs_service/edge_moves_propose_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.EdgeMovesProposeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  defp held(c, p),
    do: rows!(c, """
        MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
        RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
               m.successor AS successor, m.sections AS sections ORDER BY h.order
        """, %{p: p})

  test "the proposal holds each move, its successor by the identifier drawn", %{writer: w, conn: c} do
    _ = library!(w)
    assert {:ok, %{proposal: "TRF-2", ids: %{"?renew2" => "UC-3"}}} = propose(w, renew_successor(), moves: [return_move()])
    assert [%{"record" => "UC-2", "rel" => "CITES", "from" => "2", "to" => "UC-1", "edge_sections" => ["4"],
              "successor" => "UC-3", "sections" => ["5"]}] = held(c, "TRF-2")
  end

  test "nothing moves while the proposal is open", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    assert [%{"to" => "UC-1", "sections" => ["4"]}] = Reads.cites(c, "UC-2")
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"}}} = Reads.show(c, "UC-2")
  end

  test "a move of an edge the record does not hold is malformed", %{writer: w} do
    _ = library!(w)
    assert {:malformed, [%{at: "change.moves[0].edge"}]} =
             propose(w, renew_successor(), moves: [return_move(%{"edge" => %{"to" => "UC-1", "sections" => ["3"], "from" => "2"}})])
  end

  test "a move of an edge of a record that does not stand is malformed", %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, draft("UC", "?lend", %{"parts" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                                 "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "1"}]}))
    assert {:malformed, [%{at: "change.moves[0].record"}]} =
             propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "1"}})])
  end

  test "a move of an edge of a record the same proposal supersedes is malformed", %{writer: w} do
    _ = library!(w)
    assert {:malformed, [%{at: "change.moves[0].record"}]} =
             propose(w, [renew_successor(), draft("UC", "?return2", %{"supersedes" => ["UC-2"]})], moves: [return_move()])
  end

  test "a move to a section its successor lacks is refused", %{writer: w} do
    _ = library!(w)
    assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "UC-2", "referenced" => "UC-3", "section" => "9"}]}]} =
             propose(w, renew_successor(), moves: [return_move(%{"sections" => ["9"]})])
  end

  test "a dry run holds no move", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, %{dry_run: true}} = propose(w, renew_successor(), moves: [return_move()], dry_run: true)
    assert [] = rows!(c, "MATCH (m:EdgeMove) RETURN m", %{})
  end
end
```

**Step 2:** Run the file — Expected: FAIL (`moves` not written; no `EdgeMove`).

**Step 3:** In `Proposals.propose`, after handles are drawn and before the write rules run, inside the change's transaction:
- for each move, in order, read the record: refuse it as malformed at `change.moves[i].record` unless its latest status change is `Accepted` and no record of the proposal supersedes it and the proposal does not retire it; then match the edge — `(r:Record {id: $record})-[:HAS_PART*0..1]->(src)-[e]->(t:Record {id: $to})` with `type(e) = $rel`, `src` the record where `from` is null and its `Part {key: from}` otherwise, and `e.sections` equal to `edge_sections` as sets — malformed at `change.moves[i].edge` where none matches;
- write `(p)-[:MOVES {order: i}]->(:EdgeMove {...})` with the successor's drawn identifier;
- pass each move to the write rules as a citation, `%{from: record, to: successor, sections: sections}`, appended to `$cites`.
Nothing is written on a dry run, as for the records.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 186 tests, 0 failures.

**Step 5: Commit** — subject "Hold each edge a proposal moves on the proposal", body citing `DD-20261205-4a3p` and `ADR-20261205-rpn5 §Consequences` (a proposal holds each edge it moves).

### Task 46: Revise the edges a proposal moves

**Records:** `IO-20261205-qk7r: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` (a move replaces every move the proposal holds of that record's edges, or is added; a removal of a record whose edges it moves removes those moves); `UC-20261205-75td §4, §4c: Revise a proposal`; `BR-20261204-66qx: A record a revision removes from its proposal is abandoned`; `DD-20261205-4a3p §v6`.

**Files:** Modify `service/lib/recs_service/proposals.ex`; create `service/test/recs_service/edge_moves_revise_test.exs`.

**Step 1: Write the failing tests** (`held/2` as in Task 45)

```elixir
  setup %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    :ok
  end

  test "a move replaces every move the proposal holds of that record's edges", %{writer: w, conn: c} do
    {:ok, _} = revise(w, "TRF-2", %{"records" => [renew_successor(%{"handle" => nil, "id" => "UC-3", "parts" => [
                 %{"kind" => "Step", "key" => "5", "text" => "a"}, %{"kind" => "Step", "key" => "6", "text" => "b"}]}) |> Map.delete("handle")],
               "moves" => [return_move(%{"successor" => "UC-3", "sections" => ["6"]})]})
    assert [%{"record" => "UC-2", "successor" => "UC-3", "sections" => ["6"]}] = held(c, "TRF-2")
  end

  test "a move of another record's edges is added", %{writer: w, conn: c} do
    _ = standing!(w, draft("UC", "?lend", %{"parts" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                            "cites" => [%{"to" => "UC-1", "from" => "1"}]}))
    {:ok, _} = revise(w, "TRF-2", %{"moves" => [%{"record" => "UC-4", "edge" => %{"to" => "UC-1", "from" => "1"}, "successor" => "UC-3"}]})
    assert ["UC-2", "UC-4"] = held(c, "TRF-2") |> Enum.map(& &1["record"])
  end

  test "removing a record whose edges the proposal moves removes those moves, and abandons no record", %{writer: w, conn: c} do
    {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-2"]})
    assert [] = held(c, "TRF-2")
    assert {:ok, %{status: "Accepted"}} = RecsService.Reads.show(c, "UC-2")
    assert {:ok, %{status: "Proposed"}} = RecsService.Reads.show(c, "UC-3")
  end

  test "removing the successor a held move goes to is malformed", %{writer: w} do
    assert {:malformed, [%{at: "change.moves[0].successor"}]} = revise(w, "TRF-2", %{"remove" => ["UC-3"]})
  end

  test "a revision of the title alone keeps the moves", %{writer: w, conn: c} do
    {:ok, _} = revise(w, "TRF-2", %{"title" => "Renew loans for a fixed period"})
    assert [%{"record" => "UC-2"}] = held(c, "TRF-2")
  end
```

(The first test's record replacement follows the form Task 11 gives a replaced record; adjust the literal to it, keeping what it asserts.)

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** In `Proposals.revise`: a revision's `moves` are grouped by `record`; each group deletes every `MOVES` of the proposal whose `EdgeMove.record` is that record and writes the group's moves after the proposal's last `order`, each checked as in Task 45. An identifier in `remove` that names no record of the proposal and no retirement, but the record of held moves, deletes those `EdgeMove` nodes and abandons nothing. After the revision, every held move's successor is a record of the proposal that supersedes the record its edge names, or the revision is malformed at the move's path (`§v6`).

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 191 tests, 0 failures.

**Step 5: Commit** — subject "Revise the edges a proposal moves", body citing `IO-20261205-qk7r` and `UC-20261205-75td`.

### Task 47: Rewrite a record's text where it cites the edge that moves

**Records:** `ADR-20261205-rpn5 §Decision` (rewrite the record's text where it cites that edge); `IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets` (the `cited` grammar; the service rewrites its name and sections wherever the text cites it); `IO-20261203-tjhx: A block is read whole, from its begin line to its end line`; `ADR-20261205-s1v8 §Consequences: Every change to what an accepted record says supersedes it`.

**Files:** Create `service/lib/recs_service/edge_moves.ex`, `service/test/recs_service/edge_moves_test.exs` (pure; no Relate).

`EdgeMoves.rewrite(record, move, holders)` takes `%{text: t, parts: [%{"key" => k, "text" => s}], fields: %{name => s}}`, a move (`"from"`, `"to"`, `"edge_sections"`, `"successor"`, `"sections"`), and the keys of the parts that hold an edge of their own to `"to"`, and returns `{record, places}`, each place `%{key, offset, cited}` as "Names in code" gives.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.EdgeMovesTest do
  use ExUnit.Case, async: true

  alias RecsService.EdgeMoves

  @move %{"from" => "2", "to" => "UC-1", "edge_sections" => ["4"], "successor" => "UC-3", "sections" => ["5"]}
  defp rec(parts, fields \\ %{}), do: %{text: Enum.map_join(parts, "", fn {k, s} -> "#{k}. #{s}\n" end),
                                        parts: Enum.map(parts, fn {k, s} -> %{"key" => k, "text" => s} end), fields: fields}

  test "the edge is rewritten where the part that holds it cites it, in the text and the part" do
    {r, [%{key: "", offset: 34, cited: "[[UC-1 §4]]"}, %{key: "part:2", offset: 31, cited: "[[UC-1 §4]]"}]} =
      EdgeMoves.rewrite(rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}]), @move, ["2"])
    assert r.text == "2. A reserved book is refused, as [[UC-3 §5]] says.\n"
    assert [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}] = r.parts
  end

  test "each place the part cites it is rewritten" do
    {r, places} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]] and again [[UC-1 §4]]"}]), @move, ["2"])
    assert r.text == "2. [[UC-3 §5]] and again [[UC-3 §5]]\n"
    assert length(places) == 4
  end

  test "another part's edge to the same record is left" do
    {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), @move, ["2", "3"])
    assert r.text == "2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
  end

  test "an edge the whole record holds is rewritten outside the parts that hold their own" do
    {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), %{@move | "from" => nil}, ["2"])
    assert r.text == "2. [[UC-1 §4]]\n3. [[UC-3 §5]]\n"
  end

  test "an edge inside a block is no edge, and is left" do
    text = "#+begin_src lean\n[[UC-1 §4]]\n#+end_src\n"
    {r, []} = EdgeMoves.rewrite(%{text: text, parts: [], fields: %{}}, %{@move | "from" => nil}, [])
    assert r.text == text
  end

  test "the edge is matched by its sections, in any order, and only by them" do
    move = %{@move | "edge_sections" => ["4", "5"], "from" => nil}
    {r, _} = EdgeMoves.rewrite(%{text: "[[UC-1 §5, §4]] [[UC-1 §4]]", parts: [], fields: %{}}, move, [])
    assert r.text == "[[UC-3 §5]] [[UC-1 §4]]"
  end

  test "a field whose text holds the rewritten edge is rewritten with it" do
    text = "** Success guarantee\nAs [[UC-1 §4]] says.\n"
    {r, places} = EdgeMoves.rewrite(%{text: text, parts: [], fields: %{"success_guarantee" => "As [[UC-1 §4]] says."}}, %{@move | "from" => nil}, [])
    assert r.fields["success_guarantee"] == "As [[UC-3 §5]] says."
    assert Enum.any?(places, &(&1.key == "field:success_guarantee"))
  end

  test "a text that does not cite the edge is unchanged, with no place" do
    r = rec([{"2", "Nothing cited."}])
    assert {^r, []} = EdgeMoves.rewrite(r, @move, ["2"])
  end
end
```

**Step 2:** Run the file — Expected: FAIL (module undefined).

**Step 3:** Write `rewrite/3`: find the spans of the parts in the text, in order, each searched from the end of the one before; the block lines (a `#+begin_` line to its `#+end_` line, case ignored) are skipped; each `[[NAME( §SECTION(, §SECTION)*)?]]` naming `"to"` with `"edge_sections"` as a set is the edge's where it lies in the span of `"from"`'s part, or, for `"from"` nil, in no span of a part in `holders`. Build the new form, `[[` successor, then ` §` and each of `"sections"` joined by `, §` where there are any, `]]`; rewrite from the last place to the first; give each place's offset in the text after the rewrite. A part's and a field's places are their own offsets in their own text.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 199 tests, 0 failures.

**Step 5: Commit** — subject "Rewrite a record's text where it cites an edge that moves", body citing `ADR-20261205-rpn5 §Decision` and `IO-20261205-azj6`.

### Task 48: Undo the moves of edges made after a version

**Records:** `ADR-20261205-70qm §Decision, §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge` (a read as of an earlier point undoes each move of an edge made after it, latest first; a read of the standing records follows each edge as it stands); `ADR-20261205-rpn5 §Consequences` (a record's text names what its edges name, as of any version).

**Files:** Modify `service/lib/recs_service/edge_moves.ex`, `service/test/recs_service/edge_moves_test.exs`.

`EdgeMoves.undo(edges, record, moves, p)` takes a record's edges as `Reads.cites/3` gives them (`"to"`, `"rel"`, `"sections"`, `"from"`), its `%{text, parts, fields}`, and its history moves (`at`, `order` and the properties of "Names in code"), and gives back both as they stood at `p`: each move with `at` after `p`, latest `at` first and, within one `at`, highest `order` first, has its edge turned back to `to` and `edge_sections`, and each of its places turned back to `cited`, from the highest offset down.

**Step 1: Write the failing tests** (append)

```elixir
  defp hist(at, order, to, es, succ, s, places \\ []),
    do: %{"at" => at, "order" => order, "rel" => "CITES", "from" => "2", "to" => to, "edge_sections" => es, "successor" => succ, "sections" => s,
          "keys" => Enum.map(places, & &1.key), "offsets" => Enum.map(places, & &1.offset), "cited" => Enum.map(places, & &1.cited)}
  @edge %{"to" => "UC-3", "rel" => "CITES", "sections" => ["5"], "from" => "2"}
  @plain %{text: "", parts: [], fields: %{}}

  test "read as of before the move, the edge names what it named" do
    {[e], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-06T00:00:00Z")
    assert %{"to" => "UC-1", "sections" => ["4"]} = e
  end

  test "a move at or before the version read is kept" do
    {[e], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-07T10:00:00Z")
    assert e == @edge
  end

  test "two moves of one edge are undone latest first" do
    moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"]), hist("2026-12-08T10:00:00Z", 0, "UC-3", ["5"], "UC-5", ["2"])]
    edge = %{@edge | "to" => "UC-5", "sections" => ["2"]}
    assert {[%{"to" => "UC-3"}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-07T12:00:00Z")
    assert {[%{"to" => "UC-1"}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-06T00:00:00Z")
  end

  test "the text is turned back where the move rewrote it" do
    before = rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}])
    {now, places} = EdgeMoves.rewrite(before, @move, ["2"])
    {_, back} = EdgeMoves.undo([@edge], now, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], places)], "2026-12-06T00:00:00Z")
    assert back == before
  end

  test "two moves at one version are undone in reverse order" do
    before = rec([{"2", "[[UC-1 §4]] [[UC-2 §1]]"}])
    m2 = %{@move | "to" => "UC-2", "edge_sections" => ["1"], "successor" => "UC-4", "sections" => []}
    {mid, p1} = EdgeMoves.rewrite(before, @move, ["2"])
    {now, p2} = EdgeMoves.rewrite(mid, m2, ["2"])
    moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], p1), hist("2026-12-07T10:00:00Z", 1, "UC-2", ["1"], "UC-4", [], p2)]
    assert {_, ^before} = EdgeMoves.undo([], now, moves, "2026-12-06T00:00:00Z")
  end

  test "an edge no move touches is as it stands" do
    other = %{@edge | "to" => "UC-9"}
    assert {[^other], _} = EdgeMoves.undo([other], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-06T00:00:00Z")
  end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** Write `undo/4` as described; an edge is the move's where its `rel`, `from`, `to` (the successor) and `sections` match the move's `rel`, `from`, `successor` and `sections`. Versions compare as `DateTime`s, through `RecsService.Stamp`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 205 tests, 0 failures.

**Step 5: Commit** — subject "Undo the moves of edges made after a version", body citing `ADR-20261205-70qm §Consequences`.

### Task 49: Agreeing moves each edge the proposal holds

**Records:** `ADR-20261205-rpn5 §Decision, §Consequences`; `ADR-20261205-70qm §Decision`; `UC-20261205-h9yd §5, §6: Agree to a proposal` and its success guarantee ("each edge it moves is moved … in one record change"); `UC-20261204-h6dt: Abandon a proposal`; `BR-20261205-712e §1, §3: An updated edge goes to the successor and sections that carry what its record rests on`; `BR-20261203-5x6q §4: A proposal's records rest only on standing records and on one another` (an edge of a record of an open proposal stays where it was written).

**Files:** Modify `service/lib/recs_service/proposals.ex`; create `service/test/recs_service/edge_moves_agree_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.EdgeMovesAgreeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    :ok
  end

  test "agreeing moves the edge to the successor's sections", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-3", "sections" => ["5"], "from" => "2", "rel" => "CITES"}] = Reads.cites(c, "UC-2")
  end

  test "agreeing rewrites the text where it cites the edge", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-3 §5]] says.\n"},
                   parts: [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}]}} = Reads.show(c, "UC-2")
  end

  test "the move is kept on a node joined to the record, at the agreement's version", %{writer: w, conn: c} do
    {:ok, %{version: v}} = agree(w, "TRF-2")
    assert [%{"to" => "UC-1", "edge_sections" => ["4"], "successor" => "UC-3", "sections" => ["5"], "at" => at,
              "cited" => ["[[UC-1 §4]]", "[[UC-1 §4]]"]}] =
             rows!(c, "MATCH (:Record {id: 'UC-2'})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m {.*, at: toString(m.at)} AS m", %{})
             |> Enum.map(& &1["m"])
    assert RecsService.Stamp.nine(at) == v
  end

  test "the record whose edge moved takes no successor, and check citations no longer lists it", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-2")
    assert [] = Reads.check_citations(c)
  end

  test "what now needs attention leaves out the moved edge", %{writer: w} do
    assert {:ok, %{attention: []}} = agree(w, "TRF-2")
  end

  test "an edge of a record of another open proposal is not moved", %{writer: w, conn: c} do
    {:ok, _} = propose(w, draft("UC", "?lend", %{"parts" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                                 "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "1"}]}))
    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-4")
  end

  test "a term's edge to its bounded context moves to the bounded context's successor", %{writer: w, conn: c} do
    _ = standing!(w, [draft("BC", "?bc"), draft("UL", "?loan", %{"cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]})])
    {:ok, %{proposal: p}} = propose(w, draft("BC", "?bc2", %{"supersedes" => ["BC-1"]}),
                                     moves: [%{"record" => "UL-1", "edge" => %{"to" => "BC-1", "rel" => "BELONGS_TO"}, "successor" => "?bc2"}])
    {:ok, _} = agree(w, p)
    assert [%{"to" => "BC-2", "rel" => "BELONGS_TO"}] = Reads.cites(c, "UL-1")
  end

  test "abandoning the proposal moves nothing", %{writer: w, conn: c} do
    {:ok, _} = abandon(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-2")
  end
end
```

(The attention test follows the answer Task 25 gives; `attention: []` is its form for nothing needing attention. Where the `BELONGS_TO` test's records must carry the bounded-context rules of Part 3, give them as those tests do.)

**Step 2:** Run the file — Expected: FAIL (the edge stays on `UC-1`).

**Step 3:** In `Proposals.agree`, in the agreement's transaction, after the status changes and before the write rules: for each `MOVES` of the proposal, by `order`, match the edge as Task 45 did; delete it and create the same kind of relationship from the same `src` to the successor with `sections: move.sections`; read the record's `text`, its parts and its fields (the record's properties but `id`, `kind`, `title`, `text`, `recorded_at` and `former_id`), with the keys of its parts that hold an edge of their own to `to`, and pass them to `EdgeMoves.rewrite/3`; write back what changed; create `(r)-[:EDGE_MOVE]->(:EdgeMove {... , at: datetime($version), order: i, keys, offsets, cited})`. A held move whose record no longer stands is refused before any move is made, by Task 50's rule.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 213 tests, 0 failures.

**Step 5: Commit** — subject "Move each edge a proposal holds when it is agreed to", body citing `ADR-20261205-rpn5 §Decision`, `ADR-20261205-70qm §Decision` and `UC-20261205-h9yd`.

### Task 50: The first agreed to wins: a held move of an edge of a record that no longer stands refuses the acceptance

**Records:** `ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` ("Two open proposals may act on one accepted record; the first agreed to wins, and the other is refused at its agreement": a move of an edge acts on the accepted record that holds the edge); `UC-20261205-h9yd §5, §5a: Agree to a proposal` (the acceptance refused, back to 4, the proposal revised); `ADR-20261205-rpn5 §Decision` (the edges of a withdrawn record are never moved); `UI-20261203-4prr: The reply that tells the record keeper a record no longer stands` (the record, the change that took it out of standing by its version, and each successor or the word retired, with the reason).

**Files:** Create `service/priv/rules/a_move_of_an_edge_acts_on_a_standing_record.cypher`; modify `service/lib/recs_service/proposals.ex` (pass the proposal's held moves to the rules at agreement); modify `service/test/recs_service/edge_moves_agree_test.exs`.

The rule file is named after `ADR-20261204-15qf §Consequences`, no business rule holding this refusal (see "Also open"); the name is an implementation name, for the record keeper to confirm with the others.

**Step 1: Write the failing tests** (append to `RecsService.EdgeMovesAgreeTest`, whose setup holds `TRF-2`, the move of `UC-2`'s edge)

```elixir
  @rule "a_move_of_an_edge_acts_on_a_standing_record"

  test "Mara's successor of the record agreed first: the acceptance is refused, naming it, and nothing is written", %{writer: w, conn: c} do
    {:ok, %{proposal: mara}} =
      propose(w, draft("UC", "?return2", %{"title" => "Return a book", "supersedes" => ["UC-2"],
                                           "parts" => [%{"kind" => "Step", "key" => "2", "text" => "x"}],
                                           "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}]}))
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "UC-2", "status" => "Superseded", "version" => ^v, "successors" => [_]}]}]} =
             agree(w, "TRF-2")
    assert {:ok, %{status: "Accepted"}} = RecsService.Reads.show(c, "UC-1")
    assert [] = rows!(c, "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN m", %{})
  end

  test "the record retired first: the acceptance is refused, naming the retirement and its reason", %{writer: w} do
    :ok = retire!(w, "UC-2", "Returns are taken at the desk.")
    assert {:refused, [%{rule: @rule, rows: [%{"record" => "UC-2", "status" => "Retired", "reason" => "Returns are taken at the desk."}]}]} =
             agree(w, "TRF-2")
  end
```

**Step 2:** Run the file — Expected: FAIL (the acceptance goes through).

**Step 3:** The rule, run at agreement over `$moves` (each held move's `record`), as `a_proposal_retires_only_a_standing_record.cypher` (Task 19) is run over the retirements, and returning the same columns:

```cypher
UNWIND $moves AS m
MATCH (r:Record {id: m.record})
CALL (r) {
  MATCH (r)-[:STATUS_CHANGE]->(s:StatusChange)
  RETURN s ORDER BY s.at DESC LIMIT 1
}
WITH r, s WHERE s.status <> 'Accepted'
OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(r)
WITH r, s, n ORDER BY n.id
RETURN r.id AS record, s.status AS status, toString(s.at) AS version, s.reason AS reason,
       [x IN collect(n.id) WHERE x IS NOT NULL] AS successors
ORDER BY record
```

The writer passes `moves: [%{record: ...}]` at agreement (empty at proposing and revising, where Task 45's check already refuses such a move as malformed), and returns the version as the other refusals do (through `RecsService.Stamp.nine/1`). The rules run before the moves are made, so a refused agreement writes nothing.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 215 tests, 0 failures.

**Step 5: Commit** — subject "Refuse an agreement whose move acts on a withdrawn record", body citing `ADR-20261204-15qf §Consequences` and `UC-20261205-h9yd §5a`.

### Task 51: Read the records as of a version through the moves of edges

**Records:** `ADR-20261205-70qm §Consequences`; `ADR-20261205-rpn5 §Consequences` (only a read as of an earlier version pays for it); `IO-20261205-azj6` ("the text as it stood at the version read").

**Files:** Modify `service/lib/recs_service/reads.ex`; create `service/test/recs_service/edge_moves_reads_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.EdgeMovesReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, %{version: made}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, %{version: agreed}} = agree(w, "TRF-2")
    %{made: made, agreed: agreed}
  end

  test "show as of before the agreement gives the edge and the text as they stood", %{conn: c, made: made} do
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"},
                   parts: [%{"text" => "A reserved book is refused, as [[UC-1 §4]] says."}],
                   cites: [%{"to" => "UC-1", "sections" => ["4"], "title" => "Renew a loan"}]}} = Reads.show(c, "UC-2", as_of: made)
  end

  test "show now gives the moved edge", %{conn: c} do
    assert {:ok, %{cites: [%{"to" => "UC-3", "sections" => ["5"]}]}} = Reads.show(c, "UC-2")
  end

  test "cited-by follows the edge as it stood", %{conn: c, made: made} do
    assert [%{"from" => "UC-2"}] = Reads.cited_by(c, "UC-1", as_of: made)
    assert [] = Reads.cited_by(c, "UC-1", all: true)
    assert [] = Reads.cited_by(c, "UC-3", as_of: made, all: true)
    assert [%{"from" => "UC-2", "sections" => ["5"]}] = Reads.cited_by(c, "UC-3")
  end

  test "check citations as of the agreement lists nothing for the moved edge", %{conn: c, agreed: agreed} do
    assert [] = Reads.check_citations(c, as_of: agreed)
  end

  test "context as of before the agreement shows the record the edge named then", %{conn: c, made: made} do
    assert {:ok, %{cited: [%{"id" => "UC-1"}]}} = Reads.context(c, "UC-2", as_of: made)
  end

  test "a read as of a version after every move reads no move", %{conn: c, agreed: agreed} do
    assert {:ok, %{cites: [%{"to" => "UC-3"}]}} = Reads.show(c, "UC-2", as_of: agreed)
  end
end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** In `Reads`: where `opts` carries `:as_of`, read the `EDGE_MOVE` nodes with `at` after it — of the record read for `show`, `cites` and `context`; every one for `cited_by` and `check_citations` — and, where there are any, turn the edges (and for `show` the text, parts and fields) back through `EdgeMoves.undo/4`. For `cited_by(id)` the records looked at are those with an edge to `id` now and those holding a move after the version whose `to` or `successor` is `id`; for `check_citations`, every record holding a move after the version. A read with no `:as_of`, or with no move after it, issues no other query than today's. Titles and statuses of the records the edges name are read as of the version, as now.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 221 tests, 0 failures.

**Step 5: Commit** — subject "Read the records as of a version through the moves of edges", body citing `ADR-20261205-70qm §Consequences`.

### Task 52: A proposal read gives the edges it moves

**Records:** `UI-20261205-fkzc: The reply that shows a proposal` ("Moved edges": the record name of the record that holds each edge, the edge's kind, the citation of the record it names, the citation of the record and sections it moves to); `IO-20261205-3y5e`; `ADR-20261204-15qf §Consequences` (an Accepted or Abandoned proposal keeps what it held).

**Files:** Modify `service/lib/recs_service/reads.ex`; modify `service/test/recs_service/proposal_reads_test.exs`, `service/test/recs_service/web_test.exs`.

**Step 1: Write the failing tests**

```elixir
  test "one proposal gives each edge it moves, by the records' names", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    assert {:ok, %{"moves" => [%{"record" => "UC-2", "title" => "Return a book", "rel" => "CITES", "from" => "2",
                                 "to" => "UC-1", "to_title" => "Renew a loan", "edge_sections" => ["4"],
                                 "successor" => "UC-3", "successor_title" => "Renew a loan", "sections" => ["5"]}]}} = Reads.proposal(c, "TRF-2")
  end

  test "an accepted proposal still gives the edges it moved", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, "TRF-2")
    assert {:ok, %{"moves" => [%{"record" => "UC-2", "to" => "UC-1"}]}} = Reads.proposal(c, "TRF-2")
  end
```

and in `web_test.exs`, `GET /proposals/TRF-2` answers 200 with the same `moves`.

**Step 2:** Run — Expected: FAIL.

**Step 3:** `Reads.proposal/3` adds `"moves"`, from the proposal's `MOVES` by `order`, each with the titles of the three records; `"moves" => []` where it holds none. `Reads.proposals/1` adds a count, `"moves"`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 224 tests, 0 failures.

**Step 5: Commit** — subject "Give the edges a proposal moves when it is read", body citing `UI-20261205-fkzc`.

### Task 53: Read a move of an edge from a proposal file and a revision file

Folded into Part 5c: the proposal file's `Move` headings are Task 71, the revision file's Task 75, and the check of a moved record's title against the records database Task 72. Nothing lands under this number.

### Task 54: Show each edge in a record's text with the record name of the record it names

**Records:** `ADR-20261205-fpbt §Decision, §Consequences: A record's text cites each of its edges without the record name of the record it names`; `IO-20261205-azj6` (recs-db, wherever it shows a record's text, in show, the review file and context, writes each edge where the text cites it with the citation of the record it names as its description, the text as it stood at the version read; reads no edge inside a block).

**Files:** Create `recs_db/lib/recs_db/record_text.ex`; modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`; modify `service/lib/recs_service/reads.ex` and `service/test/recs_service/reads_test.exs` (context gives each cited record's own edges, `"cites"`, with titles, so its text can be shown).

**Step 1: Write the failing tests**

```elixir
  # recs_db
  test "show writes each edge in the text with the citation of the record it names" do
    s = shown("A reserved book is refused, as [[EX-12 §2]] says.\n", [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
  end

  test "an edge with no sections is shown with the record name alone" do
    # [[EX-7]] → [[EX-7][EX-7: Loan]]
  end

  test "text inside a block is shown as it is" do
    # "#+begin_src lean\n[[EX-12 §2]]\n#+end_src\n" unchanged
  end

  test "show --as-of fills in from the edges the service gave as of that version" do
    # the fake answers GET /records/EX-5?as_of=V with the text and cites as of V; the shown description is the one of that answer
  end
```

(`shown/2` builds the service's show answer with that text and those cites, as the existing show tests do.) In the service: `Reads.context/3` gives each `cited` entry its `"cites"` as `Reads.cites/3` gives them, as of the version read; recs-db's `context` fills in each cited record's text from them.

**Step 2:** Run both suites — Expected: FAIL.

**Step 3:** `fill/2`, public in a new module `RecsDb.RecordText`, over a text and the edges of its record: outside block lines, each `[[NAME( §S(, §S)*)?]]` whose `NAME` is the `to` of an edge becomes `[[NAME …][NAME …: TITLE]]`, the sections written as the text wrote them. `show` and `context` pass every text they print through it. It finds the block lines with `block_spans/1` and `in_block?/2` of the same module, which Part 5c reuses to read and write files (see Part 5c, "Where the reading of the forms lives"); a begin line with no end line is, for `fill/2`, a block running to the end of the text:

```elixir
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i

  def block_spans(lines) do
    lines
    |> Enum.with_index()
    |> Enum.reduce({[], nil}, fn
      {line, i}, {spans, nil} ->
        case Regex.run(@begin, line) do
          [_, name] -> {spans, {String.downcase(name), i}}
          nil -> {spans, nil}
        end

      {line, i}, {spans, {name, b}} ->
        if String.downcase(String.trim_trailing(line)) == "#+end_" <> name,
          do: {[{b, i} | spans], nil},
          else: {spans, {name, b}}
    end)
    |> case do
      {spans, nil} -> {:ok, Enum.reverse(spans)}
      {_, {_, b}} -> {:unclosed, b}
    end
  end

  def in_block?(spans, i), do: Enum.any?(spans, fn {a, b} -> i >= a and i <= b end)
```

The executor adds the citation line `IO-20261203-tjhx: A block is read whole, from its begin line to its end line` above `block_spans/1`.

**Step 4:** Run: service `RECS_RELATE_BIN=$RB mix test` — Expected: 225 tests, 0 failures; `cd $W/recs_db && mix test` — Expected: previous count + 4, 0 failures.

**Step 5: Commit** — subject "Show each edge in a record's text with its record name", body citing `ADR-20261205-fpbt §Decision` and `IO-20261205-azj6`.

### Task 55: proposal gives the edges a proposal moves

**Records:** `UI-20261205-fkzc: The reply that shows a proposal` ("Moved edges", filled from what recs-db prints). The review file's half of this task, `IO-20261205-3y5e`'s `moved`, is Task 76 in Part 5c, after the review file is written (Task 36).

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing test**

```elixir
  test "proposal prints the edges it moves" do
    # "Moves:\n  EX-5: Return a book cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan\n"
  end
```

Fill it from the proposal answer of Task 52 with one move, exactly; the line is recs-db's own (no UI record holds recs-db's printed lines, "Also open" of this plan), giving the agent every name `UI-20261205-fkzc`'s "Moved edges" line needs.

**Step 2–4:** Fail, build, run `mix test` — Expected: previous count + 1, 0 failures.

**Step 5: Commit** — subject "Print the edges a proposal moves", body citing `UI-20261205-fkzc`.

### Task 56: The text of an imports edge that moves (waits on Gate E)

**Records:** `ADR-20261205-rpn5 §Decision`; `IO-20261205-azj6`; `IO-20261203-tjhx`; `IO-20261203-t2t9: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`; and the record the record keeper's answer gives.

**Files:** Modify `service/lib/recs_service/edge_moves.ex`, `service/test/recs_service/edge_moves_test.exs`.

**Step 1: Write the failing tests** — a data description `DD-2` whose text is `#+begin_src lean\nimport «DD-1»\n…\n#+end_src\n`, with an imports edge to `DD-1`, and a move of it to `DD-3`. Under the answer:
- the import is rewritten: `rewrite/3` gives `import «DD-3»` and a place for it; `undo/4` gives `import «DD-1»` back as of before the move;
- the import is kept: `rewrite/3` gives the text unchanged and no place; the edge moves all the same (Task 49's agreement test, with an `IMPORTS` move, asserts the edge on `DD-3` and the text unchanged).

**Step 2–4:** Fail, build, run: Expected: the count it lands at plus 2.

**Step 5: Commit** — citing the record the answer gives.

---

## Part 5c — The proposal file, the revision file and the review file

Lands after Part 5b (Tasks 44–55, but for Task 56) and before Task 37, in this order: Tasks 62–72, 34, 73, 74, 75, 35, 36, 76. Gate A is open. Tasks 34, 35 and 36 keep their numbers for what they still name; they were written before the I/O format spoke stood, and are rewritten here to it, split into the tasks around them.

### Reading List for Part 5c

Read with `cd recs_db && ./recs-db show ID`, in this order:

1. `IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves` — the proposal file, what recs-db refuses, and what it writes back.
2. `IO-20261205-qk7r: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`.
3. `IO-20261205-3y5e: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`.
4. `IO-20261205-5j1p: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`; `IO-20261203-c0yv: A record is named in a file by its handle or its identifier`.
5. `IO-20261203-tjhx: A block is read whole, from its begin line to its end line`; `IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets`.
6. The forms fields and parts are read out of: `IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines`; `IO-20261205-b6ym: A business rule's text opens with its rule and numbers its examples`; `IO-20261205-nka4: An architectural decision's text holds its context, decision and consequences, in that order`; `IO-20261203-t2t9: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`.
7. `IO-20261205-1dbe: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves`; `IO-20261204-gcr3: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`.
8. `UC-20261205-yjez §1, §2: Send a proposal`, which `UC-20261205-1hf3 §6: Create a proposal` and `UC-20261205-75td §4: Revise a proposal` call; `UC-20261204-h940 §3: Review a proposal`; `UI-20261205-fkzc: The reply that shows a proposal`.

### Where the reading of the forms lives

No module of the service or of the migration reads fields, parts or blocks out of a record's text in the spoke's forms. The service takes fields and parts as they are sent (`Change.parse_op/1`, Task 5); the migration (Tasks 37–39, 59–61) and the move of an edge (Task 47) skip block spans only to rewrite where a text names a record, in the service (`Migration.cite_as_edges/3`, `RecsService.EdgeMoves`); the org loader that read `docs/` went with Task 16. The spoke puts the reading in recs-db ("sends the text as the file holds it, blocks and all, with the fields and parts it reads out of it", `IO-20261205-5j1p`), and recs-db is a Mix project of its own, which shares no module with the service. So it is written once, in recs-db, and shared there:

- `RecsDb.RecordText` (`recs_db/lib/recs_db/record_text.ex`, created by Task 54): the blocks of a text (`block_spans/1`, `in_block?/2`), Task 54's `fill/2`, and `form/3`, the fields and parts of a text by its category (Tasks 62, 65–69).
- `RecsDb.RecordInFile` (`recs_db/lib/recs_db/record_in_file.ex`): a file split at its headings, and a record in a file read to the members `IO-20261205-1dbe` gives it (Tasks 62–64).
- `RecsDb.ProposalFile` (`recs_db/lib/recs_db/proposal_file.ex`): the proposal file and the revision file read to their payloads, the pairs written back, the review file written (Tasks 70–76, 34–36), both readers over `RecordInFile`.

Each name is an implementation name built from the records' words, and no term.

### How the plan reads what the spoke leaves to the build

- A refusal by recs-db is one line, `PATH:LINE: what is wrong`, its line counted from 1, as `IO-20261205-5j1p` points one; recs-db exits 2 and sends nothing. The first fault in the file's order is the one given. The words after the colon are recs-db's own (no UI record holds recs-db's printed lines, "Also open").
- A record's text and a retirement's reason are sent without their trailing blank lines, ending in one line break: `IO-20261205-1dbe`'s first example sends `IO-20261205-825k`'s first proposal with the text "…valid until its expiry date.\n", which the file follows with a blank line.
- A blank line is read wherever the forms read a line: `IO-20261205-t426`'s example ends each section's body with one.
- A line before a file's first heading that is neither blank nor a keyword, and a line of a use case's or an architectural decision's text before its first section, are refused: the grammars (`keywords 1*(…)`, `1*section`, `adr-text`) hold none.
- `IO-20261205-qk7r` names the faults of `IO-20261203-ptjt` and `IO-20261203-cv30`, both superseded since; their successors that stand are `IO-20261205-5j1p` and `IO-20261205-825k`, which `qk7r`'s own edges cite (Task 61 reads such a place the same way). So a revision file is refused for the faults of `5j1p` and `825k`, but for what `qk7r`'s "Each part" allows: a record headed by an identifier, and a move to an identifier.
- The title of each record a file retires or moves is read through the service's `GET /records/ID` before anything is sent (`IO-20261205-825k`: "refuses the whole file, and sends nothing, where … a retirement or a move whose title is not the one the records database holds for its identifier"); a record the service does not hold is refused the same way.

### Task 62: Read a record in a file: its heading, its edges and its text

**Records:** `IO-20261205-5j1p: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` (the grammar; the value each edge takes; the text up to the next h1 line outside a block; edge names read in any case, edges in any order; IDENTIFIER written by recs-db); `IO-20261203-c0yv: A record is named in a file by its handle or its identifier`; `IO-20261203-tjhx: A block is read whole, from its begin line to its end line` (no line of a block is a heading); `IO-20261205-1dbe: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves` (each member of a record: `cites` with `rel`, `sections` without their §, `from`; `supersedes`; no member not listed).

**Files:**
- Create: `recs_db/lib/recs_db/record_in_file.ex`, `recs_db/test/recs_db/record_in_file_test.exs`
- Modify: `recs_db/lib/recs_db/record_text.ex` (add `form/3`)

**Step 1: Write the failing tests**

```elixir
defmodule RecsDb.RecordInFileTest do
  use ExUnit.Case, async: true

  alias RecsDb.RecordInFile

  defp read(text) do
    {:ok, _preamble, [chunk]} = RecordInFile.split(String.split(text, "\n"), "f.org")
    RecordInFile.read(chunk, "f.org")
  end

  defp refused(text) do
    assert {:error, message} = read(text)
    message
  end

  test "a heading names the record by its handle, then its title" do
    {:ok, r} = read("* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:END:\nThe last day.\n")
    assert %{"handle" => "?expiry", "title" => "Expiry date", "kind" => "UL", "text" => "The last day.\n"} = r
    refute Map.has_key?(r, "id")
    assert r.line == 1
  end

  test "a heading names a record the records database holds by its identifier" do
    {:ok, r} = read("* EX-36 Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n")
    assert %{"id" => "EX-36", "title" => "Quote"} = r
    refute Map.has_key?(r, "handle")
  end

  test "each edge becomes the record's cites and supersedes, sections without their §, the part after from" do
    {:ok, r} =
      read("* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UI\n:SUPERSEDES: EX-3, EX-4\n:CITES: EX-12 §1, §3 from 3a1\n:USES: EX-7; ?loan\n:END:\n")

    assert r["supersedes"] == ["EX-3", "EX-4"]

    assert r["cites"] == [
             %{"to" => "EX-12", "rel" => "CITES", "sections" => ["1", "3"], "from" => "3a1"},
             %{"to" => "EX-7", "rel" => "USES"},
             %{"to" => "?loan", "rel" => "USES"}
           ]
  end

  test "a term's bounded context is a BELONGS_TO edge" do
    {:ok, r} = read("* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:END:\nA price.\n")
    assert r["cites"] == [%{"to" => "EX-2", "rel" => "BELONGS_TO"}]
  end

  test "edge names are read in any case, and the identifier drawn is kept but not as a member" do
    {:ok, r} = read("* ?q Quote\n:Properties:\n:Kind: UL\n:identifier: UL-36\n:end:\nA price.\n")
    assert r["kind"] == "UL"
    assert r.identifier == "UL-36"
    refute Map.has_key?(r, "identifier")
  end

  test "the text runs to the next heading outside a block, its trailing blank lines left out" do
    text =
      "* ?screen The review screen\n:PROPERTIES:\n:KIND: UI\n:END:\nIt lists:\n#+begin_src html\n* not a heading\n#+end_src\n\n" <>
        "* ?next Next\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n"

    {:ok, _, [first, _second]} = RecordInFile.split(String.split(text, "\n"), "f.org")
    {:ok, r} = RecordInFile.read(first, "f.org")
    assert r["text"] == "It lists:\n#+begin_src html\n* not a heading\n#+end_src\n"
  end

  test "a record of a category with no form for fields and parts has none" do
    {:ok, r} = read("* ?q Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n")
    assert {r["fields"], r["parts"]} == {%{}, []}
  end

  test "payload/1 gives only the members a record is sent with" do
    {:ok, r} = read("* ?q Quote\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-36\n:END:\nA price.\n")

    assert RecordInFile.payload(r) ==
             %{"handle" => "?q", "kind" => "UL", "title" => "Quote", "text" => "A price.\n",
               "fields" => %{}, "parts" => [], "cites" => [], "supersedes" => []}
  end

  test "an edge whose value is no citation is refused at its line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: UL\n:USES: EX-1 2\n:END:\n") == "f.org:4: USES holds a citation recs-db cannot read"
  end
end
```

**Step 2:** Run: `cd $W/recs_db && mix test test/recs_db/record_in_file_test.exs` — Expected: FAIL, `RecsDb.RecordInFile.split/2 is undefined`.

**Step 3: Write the minimal implementation**

Add to `RecsDb.RecordText`:

```elixir
  def form(_kind, _lines, _cites), do: {:ok, %{}, []}
```

Create `RecsDb.RecordInFile`:

```elixir
defmodule RecsDb.RecordInFile do
  alias RecsDb.RecordText

  @rels ~w(CITES USES CALLS IMPORTS)
  @handle ~r/^\?[a-z0-9-]+$/
  @identifier ~r/^[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4})$/

  def handle?(name), do: name =~ @handle
  def identifier?(name), do: name =~ @identifier

  def split(lines, path) do
    case RecordText.block_spans(lines) do
      {:unclosed, i} ->
        {:error, "#{path}:#{i + 1}: this block has no end line"}

      {:ok, spans} ->
        {preamble, chunks} =
          lines
          |> Enum.with_index()
          |> Enum.reduce({[], []}, fn {line, i}, {pre, chunks} ->
            cond do
              String.starts_with?(line, "* ") and not RecordText.in_block?(spans, i) ->
                {pre, [%{at: i, heading: line, lines: []} | chunks]}

              chunks == [] ->
                {[{line, i} | pre], chunks}

              true ->
                [c | rest] = chunks
                {pre, [%{c | lines: [{line, i} | c.lines]} | rest]}
            end
          end)

        {:ok, Enum.reverse(preamble), chunks |> Enum.reverse() |> Enum.map(&%{&1 | lines: Enum.reverse(&1.lines)})}
    end
  end

  def read(%{at: at, heading: "* " <> heading, lines: lines}, path) do
    {name, title} =
      case String.split(heading, " ", parts: 2) do
        [n, t] -> {n, t}
        [n] -> {n, ""}
      end

    with {:ok, edges, text_lines} <- drawer(lines, path),
         {:ok, kind} <- kind(edges, at, path),
         {:ok, cites, supersedes} <- cites(edges, path),
         {:ok, fields, parts} <- form(kind, text_lines, cites, at, path) do
      named = if handle?(name), do: %{"handle" => name}, else: %{"id" => name}

      {:ok,
       Map.merge(named, %{
         "kind" => kind,
         "title" => title,
         "text" => text(text_lines),
         "fields" => fields,
         "parts" => parts,
         "cites" => cites,
         "supersedes" => supersedes,
         :name => name,
         :line => at + 1,
         :identifier => value(edges, "IDENTIFIER"),
         :edges => edges,
         :text_lines => text_lines
       })}
    end
  end

  def payload(record), do: Map.reject(record, fn {k, _} -> is_atom(k) end)

  def citation(value) do
    {main, from} =
      case String.split(value, " from ", parts: 2) do
        [m, f] -> {m, f}
        [m] -> {m, nil}
      end

    case String.split(main, " ", parts: 2) do
      [name] ->
        {:ok, cite(name, [], from)}

      [name, sections] ->
        sections = String.split(sections, ", ")

        if Enum.all?(sections, &(&1 =~ ~r/^§[^,\s]+$/)),
          do: {:ok, cite(name, Enum.map(sections, &String.trim_leading(&1, "§")), from)},
          else: :error
    end
  end

  defp cite(name, sections, from) do
    %{"to" => name}
    |> then(&if(sections == [], do: &1, else: Map.put(&1, "sections", sections)))
    |> then(&if(from, do: Map.put(&1, "from", from), else: &1))
  end

  defp drawer([{first, _} | rest] = lines, path) do
    if String.upcase(first) == ":PROPERTIES:" do
      {inside, after_end} = Enum.split_while(rest, fn {l, _} -> String.upcase(l) != ":END:" end)

      with {:ok, edges} <- edge_lines(inside, path), do: {:ok, edges, Enum.drop(after_end, 1)}
    else
      {:ok, [], lines}
    end
  end

  defp drawer([], _path), do: {:ok, [], []}

  defp edge_lines(inside, _path) do
    {:ok,
     for {line, i} <- inside,
         [_, name, value] <- [Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line)],
         do: %{name: String.upcase(name), value: String.trim(value), line: i + 1}}
  end

  defp kind(edges, _at, _path), do: {:ok, value(edges, "KIND")}

  defp value(edges, name), do: Enum.find_value(edges, &(&1.name == name && &1.value))

  defp cites(edges, path) do
    Enum.reduce_while(edges, {:ok, [], []}, fn
      %{name: "SUPERSEDES", value: v}, {:ok, c, _} ->
        {:cont, {:ok, c, String.split(v, ", ")}}

      %{name: "BELONGS_TO", value: v}, {:ok, c, s} ->
        {:cont, {:ok, c ++ [%{"to" => v, "rel" => "BELONGS_TO"}], s}}

      %{name: rel, value: v, line: line}, {:ok, c, s} when rel in @rels ->
        v
        |> String.split("; ")
        |> Enum.map(&citation/1)
        |> then(fn list ->
          if :error in list,
            do: {:halt, {:error, "#{path}:#{line}: #{rel} holds a citation recs-db cannot read"}},
            else: {:cont, {:ok, c ++ Enum.map(list, fn {:ok, ci} -> Map.put(ci, "rel", rel) end), s}}
        end)

      _, acc ->
        {:cont, acc}
    end)
  end

  defp text(lines) do
    lines
    |> Enum.map(&elem(&1, 0))
    |> Enum.reverse()
    |> Enum.drop_while(&(String.trim(&1) == ""))
    |> Enum.reverse()
    |> case do
      [] -> ""
      ls -> Enum.join(ls, "\n") <> "\n"
    end
  end

  defp form(kind, text_lines, cites, at, path) do
    case RecordText.form(kind, Enum.map(text_lines, &elem(&1, 0)), cites) do
      {:ok, fields, parts} ->
        {:ok, fields, parts}

      {:error, i, message} ->
        line = case Enum.at(text_lines, i) do
          {_, n} -> n + 1
          nil -> at + 1
        end

        {:error, "#{path}:#{line}: #{message}"}
    end
  end
end
```

The executor adds the citation lines: `IO-20261205-5j1p: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` above the module; `IO-20261203-tjhx: A block is read whole, from its begin line to its end line` above `split/2`; `IO-20261205-1dbe: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves` above `payload/1`.

**Step 4:** Run: `cd $W/recs_db && mix test` — Expected: previous count + 9, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_in_file.ex recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_in_file_test.exs
git commit -F - <<'EOF'
Read a record in a file: its heading, its edges and its text

IO-20261205-5j1p: A record in a file is a heading of its handle or
identifier and its title, its kind and edges, and its text. Each
record is read to the members IO-20261205-1dbe sends it with.
EOF
```

### Task 63: Refuse a record whose edges recs-db does not read

**Records:** `IO-20261205-5j1p: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` (refuses an edge name it does not read, no KIND, a KIND that is no category's prefix, an edge name twice, a line in its edges that is no edge, and KIND F or UW at its :KIND: line); `ADR-20261203-tjg9 §Decision: Each term and each bounded context is a record of its own` (BC is a category).

**Files:** Modify `recs_db/lib/recs_db/record_in_file.ex`, `recs_db/test/recs_db/record_in_file_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  test "an edge name recs-db does not read is refused at its line" do
    assert refused("* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USE: ?quote\n:END:\n") == "f.org:4: USE is no edge name recs-db reads"
  end

  test "an edge name written twice is refused at its second line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: UL\n:USES: EX-1\n:uses: EX-2\n:END:\n") == "f.org:5: USES is written twice in this record"
  end

  test "a line in the edges that is no edge is refused at its line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: UL\nUSES EX-1\n:END:\n") == "f.org:4: this line is no edge"
  end

  test "a record with no KIND is refused at its heading" do
    assert refused("* ?q Q\n:PROPERTIES:\n:USES: EX-1\n:END:\n") == "f.org:1: this record has no KIND"
    assert refused("* ?q Q\nNo edges.\n") == "f.org:1: this record has no KIND"
  end

  test "a KIND that is no category's prefix is refused at its line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: XX\n:END:\n") == "f.org:3: XX is no category's prefix"
  end

  test "a feature or a user workflow is refused at its KIND line" do
    assert refused("* ?export Export takes a saved filter\n:PROPERTIES:\n:KIND: F\n:END:\n") == "f.org:3: a record of KIND F is no longer drafted"
    assert refused("* ?w W\n:PROPERTIES:\n:KIND: UW\n:END:\n") == "f.org:3: a record of KIND UW is no longer drafted"
  end
```

**Step 2:** Run the file — Expected: FAIL (6 tests).

**Step 3:** Replace `edge_lines/2` and `kind/3`; the prefixes are the categories the service takes (`RecsService.Change`'s `@kinds`), F and UW refused apart:

```elixir
  @edge_names ~w(KIND SUPERSEDES BELONGS_TO CITES USES CALLS IMPORTS IDENTIFIER)
  @kinds ~w(UC BR DD IO UI PERF SG UL ADR MSG BC)

  defp edge_lines(inside, path) do
    Enum.reduce_while(inside, {:ok, []}, fn {line, i}, {:ok, acc} ->
      case Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line) do
        [_, name, value] ->
          name = String.upcase(name)

          cond do
            name not in @edge_names -> {:halt, {:error, "#{path}:#{i + 1}: #{name} is no edge name recs-db reads"}}
            Enum.any?(acc, &(&1.name == name)) -> {:halt, {:error, "#{path}:#{i + 1}: #{name} is written twice in this record"}}
            true -> {:cont, {:ok, acc ++ [%{name: name, value: String.trim(value), line: i + 1}]}}
          end

        nil ->
          {:halt, {:error, "#{path}:#{i + 1}: this line is no edge"}}
      end
    end)
  end

  defp kind(edges, at, path) do
    case Enum.find(edges, &(&1.name == "KIND")) do
      nil -> {:error, "#{path}:#{at + 1}: this record has no KIND"}
      %{value: k, line: line} when k in ~w(F UW) -> {:error, "#{path}:#{line}: a record of KIND #{k} is no longer drafted"}
      %{value: k} when k in @kinds -> {:ok, k}
      %{value: k, line: line} -> {:error, "#{path}:#{line}: #{k} is no category's prefix"}
    end
  end
```

**Step 4:** Run: `mix test` — Expected: previous count + 6, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_in_file.ex recs_db/test/recs_db/record_in_file_test.exs
git commit -F - <<'EOF'
Refuse a record whose edges recs-db does not read

IO-20261205-5j1p: recs-db refuses an edge name it does not read, no
KIND, a KIND that is no category's prefix, an edge name twice, a line
in the edges that is no edge, and a feature or a user workflow,
pointing at the line.
EOF
```

### Task 64: Refuse a handle that heads no record of the file, or heads two

**Records:** `IO-20261205-5j1p` (refuses where two records are headed by one handle, and where a handle in an edge or a text heads no record of the file); `IO-20261203-c0yv: A record is named in a file by its handle or its identifier` (the handle's form); `IO-20261203-tjhx` (no line of a block is read).

**Files:** Modify `recs_db/lib/recs_db/record_in_file.ex`, `recs_db/test/recs_db/record_in_file_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  defp records(text) do
    {:ok, _, chunks} = RecordInFile.split(String.split(text, "\n"), "f.org")
    Enum.map(chunks, fn c -> {:ok, r} = RecordInFile.read(c, "f.org"); r end)
  end

  test "a handle in an edge or in the text that heads a record of the file is read" do
    rs = records("* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nThe last day on which a ?quote can be accepted.\n")
    assert :ok = RecordInFile.check_handles(rs, "f.org")
  end

  test "a handle in an edge that heads no record of the file is refused at the edge's line" do
    rs = records("* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nx\n")
    assert {:error, "f.org:4: ?quote heads no record of this file"} = RecordInFile.check_handles(rs, "f.org")
  end

  test "a handle in the text that heads no record of the file is refused at its line, but not inside a block" do
    rs = records("* ?e E\n:PROPERTIES:\n:KIND: UI\n:END:\n#+begin_src html\n<a href=\"?q\">\n#+end_src\nSee [[?quote]].\n")
    assert {:error, "f.org:8: ?quote heads no record of this file"} = RecordInFile.check_handles(rs, "f.org")
  end

  test "two records headed by one handle are refused at the second" do
    rs = records("* ?q A\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n* ?q B\n:PROPERTIES:\n:KIND: UL\n:END:\ny\n")
    assert {:error, "f.org:6: ?q already heads a record of this file"} = RecordInFile.check_handles(rs, "f.org")
  end
```

**Step 2:** Run the file — Expected: FAIL, `check_handles/2 is undefined`.

**Step 3:**

```elixir
  @in_text ~r/(?<![\w?-])\?[a-z0-9-]+(?![\w-])/

  def check_handles(records, path) do
    with :ok <- headed_once(records, path) do
      headed = for r <- records, r["handle"], into: MapSet.new(), do: r["handle"]

      case Enum.find_value(records, &unheaded(&1, headed)) do
        nil -> :ok
        {handle, line} -> {:error, "#{path}:#{line}: #{handle} heads no record of this file"}
      end
    end
  end

  defp headed_once(records, path) do
    records
    |> Enum.filter(& &1["handle"])
    |> Enum.reduce_while(MapSet.new(), fn r, seen ->
      if MapSet.member?(seen, r["handle"]),
        do: {:halt, {:error, "#{path}:#{r.line}: #{r["handle"]} already heads a record of this file"}},
        else: {:cont, MapSet.put(seen, r["handle"])}
    end)
    |> case do
      {:error, _} = e -> e
      _ -> :ok
    end
  end

  defp unheaded(r, headed) do
    in_edges =
      for %{name: n, value: v, line: line} <- r.edges, n in ~w(BELONGS_TO CITES USES CALLS IMPORTS),
          [h] <- Regex.scan(~r/\?[a-z0-9-]+/, v), not MapSet.member?(headed, h), do: {h, line}

    {:ok, spans} = RecordText.block_spans(Enum.map(r.text_lines, &elem(&1, 0)))

    in_text =
      for {{line, i}, j} <- Enum.with_index(r.text_lines), not RecordText.in_block?(spans, j),
          [h] <- Regex.scan(@in_text, line), not MapSet.member?(headed, h), do: {h, i + 1}

    List.first(in_edges ++ in_text)
  end
```

**Step 4:** Run: `mix test` — Expected: previous count + 4, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_in_file.ex recs_db/test/recs_db/record_in_file_test.exs
git commit -F - <<'EOF'
Refuse a handle that heads no record of the file, or heads two

IO-20261205-5j1p: a handle in an edge or a text names a record the
file heads, and one handle heads one record. No line of a block is
read for it, as IO-20261203-tjhx gives.
EOF
```

### Task 65: Read a use case's fields and parts out of its text

**Records:** `IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines` (the sections; each field the body of its section, its lines joined by a space and its backquotes taken out; each part, Interest, Step, Extension and Variation, an extension's text without its final colon, a variation's key "var" and the key after it; sections read in any order; no line of a block read); `IO-20261205-5j1p` (a use case's fields and parts read from its text as `t426` gives).

**Files:** Modify `recs_db/lib/recs_db/record_text.ex`, `recs_db/test/recs_db/record_in_file_test.exs`; create `recs_db/test/recs_db/record_text_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsDb.RecordTextTest do
  use ExUnit.Case, async: true

  alias RecsDb.RecordText

  defp form(kind, text, cites \\ []), do: RecordText.form(kind, String.split(text, "\n"), cites)

  @uc """
  ** Primary actor
  Record keeper

  ** Scope
  The recs files

  ** Level
  User goal

  ** Trigger
  A record keeper sends a proposal for review.

  ** Main success scenario
  1. The record keeper asks the agent for a proposal.
  2. The agent shows the record keeper the proposal.

  ** Extensions
  2a. The proposal does not stand:
      2a1. The agent says so; the use case fails.
  """

  test "a use case's fields are the bodies of their sections" do
    assert {:ok, fields, _} = form("UC", @uc)

    assert fields == %{"actor" => "Record keeper", "scope" => "The recs files", "level" => "User goal",
                       "trigger" => "A record keeper sends a proposal for review."}
  end

  test "a use case's steps and extensions are its parts, an extension's text without its final colon" do
    assert {:ok, _, parts} = form("UC", @uc)

    assert parts == [
             %{"kind" => "Step", "key" => "1", "text" => "The record keeper asks the agent for a proposal."},
             %{"kind" => "Step", "key" => "2", "text" => "The agent shows the record keeper the proposal."},
             %{"kind" => "Extension", "key" => "2a", "text" => "The proposal does not stand"},
             %{"kind" => "Step", "key" => "2a1", "text" => "The agent says so; the use case fails."}
           ]
  end

  test "an interest gives its key, its stakeholder and its text; a variation its key after var" do
    text =
      "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Stakeholders and interests\n- i1. Record keeper – wants the records to hold.\n" <>
        "** Main success scenario\n1. x\n** Technology and data variations\nvar 1a. Over HTTP.\n"

    assert {:ok, _, [interest, _step, variation]} = form("UC", text)
    assert interest == %{"kind" => "Interest", "key" => "i1", "stakeholder" => "Record keeper", "text" => "wants the records to hold."}
    assert variation == %{"kind" => "Variation", "key" => "var 1a", "text" => "Over HTTP."}
  end

  test "a field's lines are joined by a space, its backquotes taken out" do
    text = "** Primary actor\nRecord\nkeeper\n** Scope\n`The recs files`\n** Level\nL\n** Main success scenario\n1. x\n"
    assert {:ok, %{"actor" => "Record keeper", "scope" => "The recs files"}, _} = form("UC", text)
  end

  test "no line of a block is read as a part" do
    text = "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\n1. x\n#+begin_example\n2. not a step\n#+end_example\n"
    assert {:ok, _, [%{"key" => "1"}]} = form("UC", text)
  end
end
```

and in `RecsDb.RecordInFileTest`:

```elixir
  test "a use case in a file is sent with the fields and parts read out of its text" do
    {:ok, r} =
      read("* ?uc Renew a loan\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Main success scenario\n1. The borrower renews.\n")

    assert r["fields"] == %{"actor" => "Borrower", "scope" => "The library", "level" => "User goal"}
    assert r["parts"] == [%{"kind" => "Step", "key" => "1", "text" => "The borrower renews."}]
  end
```

**Step 2:** Run: `mix test test/recs_db/record_text_test.exs test/recs_db/record_in_file_test.exs` — Expected: FAIL (6 tests).

**Step 3:** Add to `RecsDb.RecordText`. Here and in Tasks 66–69, every `form/3` clause stays beside the others, the default last, with the module attributes above them and the helpers below them, so the compiler sees the clauses grouped:

```elixir
  @uc_fields [{"Primary actor", "actor"}, {"Scope", "scope"}, {"Level", "level"}, {"Precondition", "precondition"},
              {"Trigger", "trigger"}, {"Minimal guarantee", "minimal_guarantee"}, {"Success guarantee", "success_guarantee"}]
  @uc_lines %{
    "Stakeholders and interests" => [:interest],
    "Main success scenario" => [:step],
    "Extensions" => [:step, :extension],
    "Technology and data variations" => [:variation]
  }
  @step ~r/^ *(\d+(?:[a-z]+\d+)*)\. (.*)$/
  @extension ~r/^ *(\d+(?:[a-z]+\d+)*[a-z]+)\. (.*)$/
  @interest ~r/^- (i\d+)\. (.+?) – (.*)$/u
  @variation ~r/^var (\d+[a-z]*'*)\. (.*)$/

  def form("UC", lines, _cites) do
    with {:ok, sections} <- h2_sections(lines),
         {:ok, parts} <- uc_parts(sections) do
      fields =
        Enum.flat_map(@uc_fields, fn {heading, field} ->
          case Enum.find(sections, &(&1.name == heading)) do
            nil -> []
            s -> [{field, s.body |> Enum.map(&elem(&1, 0)) |> Enum.reject(&(String.trim(&1) == "")) |> Enum.map_join(" ", &String.trim/1) |> String.replace("`", "")}]
          end
        end)
        |> Map.new()

      {:ok, fields, parts}
    end
  end

  def h2_sections(lines) do
    spans = spans(lines)

    lines
    |> Enum.with_index()
    |> Enum.reduce_while({:ok, []}, fn {line, i}, {:ok, acc} ->
      block = in_block?(spans, i)

      cond do
        String.starts_with?(line, "** ") and not block ->
          {:cont, {:ok, [%{name: String.trim(String.slice(line, 3..-1//1)), at: i, body: []} | acc]}}

        acc == [] ->
          {:cont, {:ok, acc}}

        true ->
          [s | rest] = acc
          {:cont, {:ok, [%{s | body: [{line, i, block} | s.body]} | rest]}}
      end
    end)
    |> case do
      {:ok, acc} -> {:ok, acc |> Enum.reverse() |> Enum.map(&%{&1 | body: Enum.reverse(&1.body)})}
      error -> error
    end
  end

  defp spans(lines) do
    case block_spans(lines) do
      {:ok, s} -> s
      {:unclosed, i} -> [{i, length(lines) - 1}]
    end
  end

  defp uc_parts(sections) do
    sections
    |> Enum.filter(&Map.has_key?(@uc_lines, &1.name))
    |> Enum.flat_map(fn s -> for {line, i, false} <- s.body, String.trim(line) != "", do: {line, i, @uc_lines[s.name]} end)
    |> Enum.reduce_while({:ok, []}, fn {line, _i, kinds}, {:ok, acc} ->
      case Enum.find_value(kinds, &uc_line(&1, line)) do
        nil -> {:cont, {:ok, acc}}
        part -> {:cont, {:ok, acc ++ [part]}}
      end
    end)
  end

  defp uc_line(:step, line) do
    case Regex.run(@step, line) do
      [_, k, t] -> %{"kind" => "Step", "key" => k, "text" => t}
      nil -> nil
    end
  end

  defp uc_line(:extension, line) do
    case Regex.run(@extension, line) do
      [_, k, t] -> %{"kind" => "Extension", "key" => k, "text" => String.replace_suffix(t, ":", "")}
      nil -> nil
    end
  end

  defp uc_line(:interest, line) do
    case Regex.run(@interest, line) do
      [_, k, s, t] -> %{"kind" => "Interest", "key" => k, "stakeholder" => s, "text" => t}
      nil -> nil
    end
  end

  defp uc_line(:variation, line) do
    case Regex.run(@variation, line) do
      [_, k, t] -> %{"kind" => "Variation", "key" => "var " <> k, "text" => t}
      nil -> nil
    end
  end
```

The executor adds the citation line `IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines` above `form("UC", …)`.

**Step 4:** Run: `mix test` — Expected: previous count + 6, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_text_test.exs recs_db/test/recs_db/record_in_file_test.exs
git commit -F - <<'EOF'
Read a use case's fields and parts out of its text

IO-20261205-t426: A use case's text gives its fields and parts by its
section headings and the keys of its lines. recs-db sends them with
the text, as IO-20261205-5j1p says.
EOF
```

### Task 66: Refuse a use case whose text is not in its form

**Records:** `IO-20261205-t426` (refuses a use case with no "Primary actor", "Scope", "Level" or "Main success scenario"; a section of a name it does not read, or one section twice; a line of "Main success scenario", "Extensions", "Stakeholders and interests" or "Technology and data variations" that is none of the lines that section holds; pointing at the line; `uc-text = 1*section`); `IO-20261205-5j1p` (each refusal pointed at its place in the file).

**Files:** Modify `recs_db/lib/recs_db/record_text.ex`, `recs_db/test/recs_db/record_text_test.exs`, `recs_db/test/recs_db/record_in_file_test.exs`.

**Step 1: Write the failing tests** (append to `RecsDb.RecordTextTest`)

```elixir
  test "a use case with no Primary actor, Scope, Level or Main success scenario is refused" do
    assert {:error, 0, "this use case has no Level"} = form("UC", "** Primary actor\nA\n** Scope\nS\n** Main success scenario\n1. x\n")
  end

  test "a section of a name a use case does not have is refused at its heading" do
    assert {:error, 6, "Notes is no section of a use case"} =
             form("UC", "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Notes\nx\n** Main success scenario\n1. x\n")
  end

  test "a section written twice is refused at the second" do
    assert {:error, 4, "Scope is written twice"} =
             form("UC", "** Primary actor\nA\n** Scope\nS\n** Scope\nT\n** Level\nL\n** Main success scenario\n1. x\n")
  end

  test "a line of the main success scenario that is no step is refused at its line" do
    assert {:error, 7, "this line is none of the lines its section holds"} =
             form("UC", "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\nThe agent drafts.\n")
  end

  test "a line before the first section is refused" do
    assert {:error, 0, "this line is in no section"} =
             form("UC", "Intro.\n** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\n1. x\n")
  end
```

and in `RecsDb.RecordInFileTest`:

```elixir
  test "a refusal of the text's form points at its line in the file" do
    assert refused("* ?uc U\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Notes\nx\n** Main success scenario\n1. x\n") ==
             "f.org:11: Notes is no section of a use case"
  end
```

**Step 2:** Run both files — Expected: FAIL (6 tests).

**Step 3:** In `h2_sections/1`, before `acc == [] -> {:cont, {:ok, acc}}`, add:

```elixir
        acc == [] and String.trim(line) != "" ->
          {:halt, {:error, i, "this line is in no section"}}
```

In `uc_parts/1`, the `nil` branch becomes `nil -> {:halt, {:error, i, "this line is none of the lines its section holds"}}` (bind `i` in the head). In `form("UC", …)`, between `h2_sections` and `uc_parts`:

```elixir
         :ok <- uc_names(sections),
         :ok <- uc_required(sections),
```

```elixir
  @uc_sections Enum.map(@uc_fields, &elem(&1, 0)) ++
                 ["Stakeholders and interests", "Main success scenario", "Extensions", "Technology and data variations", "Business rules"]

  defp uc_names(sections) do
    case named_once(sections, @uc_sections, "a use case") do
      nil -> :ok
      error -> error
    end
  end

  def named_once(sections, names, what) do
    sections
    |> Enum.with_index()
    |> Enum.find_value(fn {s, i} ->
      cond do
        s.name not in names -> {:error, s.at, "#{s.name} is no section of #{what}"}
        Enum.any?(Enum.take(sections, i), &(&1.name == s.name)) -> {:error, s.at, "#{s.name} is written twice"}
        true -> nil
      end
    end)
  end

  defp uc_required(sections) do
    case Enum.find(["Primary actor", "Scope", "Level", "Main success scenario"], fn n -> not Enum.any?(sections, &(&1.name == n)) end) do
      nil -> :ok
      missing -> {:error, 0, "this use case has no #{missing}"}
    end
  end
```

**Step 4:** Run: `mix test` — Expected: previous count + 6, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_text_test.exs recs_db/test/recs_db/record_in_file_test.exs
git commit -F - <<'EOF'
Refuse a use case whose text is not in its form

IO-20261205-t426: recs-db refuses a use case missing a section it
needs, with a section of another name or twice, or with a line its
section does not hold, pointing at the line.
EOF
```

### Task 67: Read a business rule's examples out of its text

**Records:** `IO-20261205-b6ym: A business rule's text opens with its rule and numbers its examples` (each Example: its key its number, its text from "The one where" to its last line; no fields; refuses a text that does not open with "Rule: ", or two examples of one number, pointing at the line; no line of a block read).

**Files:** Modify `recs_db/lib/recs_db/record_text.ex`, `recs_db/test/recs_db/record_text_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  @br "Rule: Each term belongs to exactly one bounded context.\n\n1. The one where Ola proposes a term in no bounded context\nGiven the bounded context \"Sales\" stands\nWhen Ola proposes the term \"Quote\" in no bounded context\nThen the recs files refuse the proposal, naming \"Quote\"\n"

  test "a business rule's examples are its parts, from The one where to their last line" do
    assert {:ok, %{}, [%{"kind" => "Example", "key" => "1", "text" => text}]} = form("BR", @br)

    assert text ==
             "The one where Ola proposes a term in no bounded context\nGiven the bounded context \"Sales\" stands\nWhen Ola proposes the term \"Quote\" in no bounded context\nThen the recs files refuse the proposal, naming \"Quote\""
  end

  test "a business rule whose text does not open with Rule is refused at its first line" do
    assert {:error, 0, "a business rule's text opens with \"Rule: \""} = form("BR", "Each term belongs.\n")
  end

  test "two examples of one number are refused at the second" do
    assert {:error, 5, "example 1 is numbered twice"} = form("BR", "Rule: R.\n\n1. The one where a\nx\n\n1. The one where b\ny\n")
  end
```

**Step 2:** Run the file — Expected: FAIL (3 tests).

**Step 3:** Add before the `form/3` default:

```elixir
  def form("BR", ["Rule: " <> _ | rest] = lines, _cites) do
    spans = spans(lines)

    rest
    |> Enum.with_index(1)
    |> Enum.chunk_while(
      [],
      fn {line, i}, acc ->
        if String.trim(line) == "" and not in_block?(spans, i),
          do: {:cont, Enum.reverse(acc), []},
          else: {:cont, [{line, i} | acc]}
      end,
      fn acc -> {:cont, Enum.reverse(acc), []} end
    )
    |> Enum.reject(&(&1 == []))
    |> Enum.reduce_while({:ok, []}, fn [{first, i} | more], {:ok, acc} ->
      case Regex.run(~r/^(\d+)\. (The one where .*)$/, first) do
        [_, key, head] ->
          if Enum.any?(acc, &(&1["key"] == key)),
            do: {:halt, {:error, i, "example #{key} is numbered twice"}},
            else: {:cont, {:ok, acc ++ [%{"kind" => "Example", "key" => key, "text" => Enum.join([head | Enum.map(more, &elem(&1, 0))], "\n")}]}}

        nil ->
          {:cont, {:ok, acc}}
      end
    end)
    |> case do
      {:ok, parts} -> {:ok, %{}, parts}
      error -> error
    end
  end

  def form("BR", _lines, _cites), do: {:error, 0, "a business rule's text opens with \"Rule: \""}
```

The executor adds the citation line `IO-20261205-b6ym: A business rule's text opens with its rule and numbers its examples` above it.

**Step 4:** Run: `mix test` — Expected: previous count + 3, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_text_test.exs
git commit -F - <<'EOF'
Read a business rule's examples out of its text

IO-20261205-b6ym: A business rule's text opens with its rule and
numbers its examples. Each example is a part; a text with no rule, or
two examples of one number, is refused.
EOF
```

### Task 68: Read an architectural decision's sections out of its text

**Records:** `IO-20261205-nka4: An architectural decision's text holds its context, decision and consequences, in that order` (each Section, its key the heading's word, its text the body; refuses a section missing, out of order, written twice, or of another name; pointing at the line).

**Files:** Modify `recs_db/lib/recs_db/record_text.ex`, `recs_db/test/recs_db/record_text_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  @adr "** Context\nOne shared queue lets one provider's outage hold up every other provider's retries.\n** Decision\nWe will retry each provider's failed jobs from one queue of its own.\n** Consequences\nA provider's outage holds up only its own retries.\n"

  test "an architectural decision's three sections are its parts, keyed by their heading's word" do
    assert {:ok, %{}, parts} = form("ADR", @adr)

    assert parts == [
             %{"kind" => "Section", "key" => "Context", "text" => "One shared queue lets one provider's outage hold up every other provider's retries."},
             %{"kind" => "Section", "key" => "Decision", "text" => "We will retry each provider's failed jobs from one queue of its own."},
             %{"kind" => "Section", "key" => "Consequences", "text" => "A provider's outage holds up only its own retries."}
           ]
  end

  test "a section missing is refused" do
    assert {:error, 0, "this architectural decision has no Decision"} = form("ADR", "** Context\nx\n** Consequences\ny\n")
  end

  test "sections out of order are refused at the first out of place" do
    assert {:error, 0, "Decision is out of order: Context, Decision, Consequences"} =
             form("ADR", "** Decision\nx\n** Context\ny\n** Consequences\nz\n")
  end

  test "a section of another name is refused at its heading" do
    assert {:error, 2, "Options is no section of an architectural decision"} =
             form("ADR", "** Context\nx\n** Options\ny\n** Decision\nz\n** Consequences\nw\n")
  end

  test "an architectural decision's section written twice is refused at the second" do
    assert {:error, 2, "Context is written twice"} = form("ADR", "** Context\nx\n** Context\ny\n** Decision\nz\n** Consequences\nw\n")
  end
```

**Step 2:** Run the file — Expected: FAIL (5 tests).

**Step 3:** Add before the `form/3` default:

```elixir
  @adr ["Context", "Decision", "Consequences"]

  def form("ADR", lines, _cites) do
    with {:ok, sections} <- h2_sections(lines),
         nil <- named_once(sections, @adr, "an architectural decision") do
      names = Enum.map(sections, & &1.name)

      cond do
        names == @adr ->
          {:ok, %{}, Enum.map(sections, &%{"kind" => "Section", "key" => &1.name, "text" => body_text(&1.body)})}

        missing = Enum.find(@adr, &(&1 not in names)) ->
          {:error, 0, "this architectural decision has no #{missing}"}

        true ->
          {s, _} = Enum.find(Enum.zip(sections, @adr), fn {s, n} -> s.name != n end)
          {:error, s.at, "#{s.name} is out of order: Context, Decision, Consequences"}
      end
    end
  end

  defp body_text(body) do
    body
    |> Enum.map(&elem(&1, 0))
    |> Enum.drop_while(&(String.trim(&1) == ""))
    |> Enum.reverse()
    |> Enum.drop_while(&(String.trim(&1) == ""))
    |> Enum.reverse()
    |> Enum.join("\n")
  end
```

The executor adds the citation line `IO-20261205-nka4: An architectural decision's text holds its context, decision and consequences, in that order` above it.

**Step 4:** Run: `mix test` — Expected: previous count + 5, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_text_test.exs
git commit -F - <<'EOF'
Read an architectural decision's sections out of its text

IO-20261205-nka4: An architectural decision's text holds its context,
decision and consequences, in that order. Each is a part; one
missing, out of order, twice or of another name is refused.
EOF
```

### Task 69: Read a data description's invariants out of its Lean block

**Records:** `IO-20261203-t2t9: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` (each Violation: its key the field's name, v and a number, its text the docstring; no fields; recs-db reads the block's import lines and invariants and nothing else of the Lean; refuses a text with anything outside its one lean block, imports and IMPORTS edges that do not name the same records, or invariants not numbered 1, 2, 3… in order; pointing at the line); `IO-20261203-tjhx` (where the text form of the record's category reads inside a block).

**Files:** Modify `recs_db/lib/recs_db/record_text.ex`, `recs_db/test/recs_db/record_text_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  @dd "#+begin_src lean\nimport «?identifier»\n\n/-- A retirement is a record a proposal would retire, with the reason the proposal gives. -/\nstructure Retirement where\n  /-- The identifier of the record to retire. -/\n  record : Identifier\n  /-- Why the proposal retires the record. -/\n  reason : String\n  /-- The reason is not empty. -/\n  v1 : reason ≠ \"\"\n#+end_src\n"
  @imports [%{"to" => "?identifier", "rel" => "IMPORTS"}]

  test "a data description's invariants are its parts, each keyed by its field" do
    assert {:ok, %{}, [%{"kind" => "Violation", "key" => "v1", "text" => "The reason is not empty."}]} = form("DD", @dd, @imports)
  end

  test "a data description with anything outside its lean block is refused at that line" do
    assert {:error, 0, "a data description's text holds nothing outside its lean block"} = form("DD", "Retirement.\n" <> @dd, @imports)
  end

  test "imports that do not name the records its IMPORTS edges name are refused at the block's begin line" do
    assert {:error, 0, "the imports and the IMPORTS edges do not name the same records"} = form("DD", @dd, [])
  end

  test "invariants not numbered 1, 2, 3 in order are refused at the first out of order" do
    assert {:error, 10, "v2 is not numbered v1"} = form("DD", String.replace(@dd, "v1 : reason", "v2 : reason"), @imports)
  end
```

**Step 2:** Run the file — Expected: FAIL (4 tests).

**Step 3:** Add before the `form/3` default:

```elixir
  def form("DD", lines, cites) do
    spans = spans(lines)
    outside = for {line, i} <- Enum.with_index(lines), not in_block?(spans, i), String.trim(line) != "", do: i

    case {spans, outside} do
      {[{b, e}], []} ->
        if String.downcase(String.trim(Enum.at(lines, b))) == "#+begin_src lean",
          do: lean(Enum.slice(lines, (b + 1)..(e - 1)//1), b, cites),
          else: {:error, b, "a data description's text is one lean block"}

      {[], _} ->
        {:error, 0, "a data description's text is one lean block"}

      {[_, {b2, _} | _], _} ->
        {:error, b2, "a data description's text is one lean block"}

      {_, [i | _]} ->
        {:error, i, "a data description's text holds nothing outside its lean block"}
    end
  end

  defp lean(inner, b, cites) do
    indexed = Enum.with_index(inner, b + 1)
    imports = for {line, _} <- indexed, [_, n] <- [Regex.run(~r/^import «(.+)»$/u, line)], do: n
    imported = for c <- cites, c["rel"] == "IMPORTS", do: c["to"]

    invariants =
      for {{doc, _}, {line, i}} <- Enum.zip(indexed, Enum.drop(indexed, 1)),
          [_, text] <- [Regex.run(~r/^  \/-- (.*) -\/$/u, doc)],
          [_, n] <- [Regex.run(~r/^  v(\d+) : /, line)],
          do: {n, text, i}

    cond do
      Enum.sort(imports) != Enum.sort(imported) ->
        {:error, b, "the imports and the IMPORTS edges do not name the same records"}

      bad = Enum.find(Enum.with_index(invariants, 1), fn {{n, _, _}, k} -> n != Integer.to_string(k) end) ->
        {{n, _, i}, k} = bad
        {:error, i, "v#{n} is not numbered v#{k}"}

      true ->
        {:ok, %{}, for({n, text, _} <- invariants, do: %{"kind" => "Violation", "key" => "v" <> n, "text" => text})}
    end
  end
```

The executor adds the citation line `IO-20261203-t2t9: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` above it.

**Step 4:** Run: `mix test` — Expected: previous count + 4, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_text_test.exs
git commit -F - <<'EOF'
Read a data description's invariants out of its Lean block

IO-20261203-t2t9: each invariant is a part; a text with anything
outside its one lean block, imports its IMPORTS edges do not name, or
invariants out of their order is refused.
EOF
```

### Task 70: Read a proposal file: its title, its records and its retirements

**Records:** `IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves` (the grammar; keyword names read in any case, the word Retire as written; sends the title, each record and each retirement in the order the file holds them; refuses the whole file, and sends nothing, where it has no title, a keyword it does not read, a proposal keyword already, a record headed by an identifier, or a retirement with no reason; pointing at the line; the examples "once the service has answered" and "a file sent twice, refused"); `IO-20261205-1dbe: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves` (its first example, the same proposal as sent); `IO-20261205-5j1p` (two records under one handle, a handle that heads no record).

**Files:**
- Create: `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/test/recs_db/proposal_file_test.exs`
- Create: `recs_db/test/fixtures/define-a-quote`, `recs_db/test/fixtures/sent-twice`

`recs_db/test/fixtures/define-a-quote` is `IO-20261205-825k`'s first example as the writer leaves it, before the service answers (without its `#+PROPOSAL:` and `:IDENTIFIER:` lines), ending in a line break:

```org
#+TITLE: Define a quote

* ?quote Quote
:PROPERTIES:
:KIND: UL
:BELONGS_TO: EX-2
:END:
The price offered for a set of line items, valid until its expiry date.

* Retire EX-4 Use pub/sub for job notifications
Job notifications are sent by email,
and no broker carries them.
```

`recs_db/test/fixtures/sent-twice` is its second example, as the record gives it:

```org
#+TITLE: Renew loans for a fixed period
#+PROPOSAL: TRF-9

* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
:SUPERSEDES: EX-3
:END:
```

**Step 1: Write the failing tests**

```elixir
defmodule RecsDb.ProposalFileTest do
  use ExUnit.Case, async: true

  alias RecsDb.ProposalFile

  defp file(text) do
    path = Path.join(System.tmp_dir!(), "proposal-#{System.unique_integer([:positive])}")
    File.write!(path, text)
    path
  end

  test "a proposal file is read as the propose payload: its title, each record and each retirement, in order" do
    assert {:ok, %{payload: payload}} = ProposalFile.read("test/fixtures/define-a-quote")

    assert payload == %{
             "op" => "propose",
             "title" => "Define a quote",
             "records" => [
               %{"handle" => "?quote", "kind" => "UL", "title" => "Quote",
                 "text" => "The price offered for a set of line items, valid until its expiry date.\n",
                 "fields" => %{}, "parts" => [], "cites" => [%{"to" => "EX-2", "rel" => "BELONGS_TO"}], "supersedes" => []}
             ],
             "retires" => [%{"id" => "EX-4", "reason" => "Job notifications are sent by email,\nand no broker carries them.\n"}],
             "moves" => []
           }
  end

  test "each retired record's title is given for checking, and each heading's line" do
    assert {:ok, %{titles: titles, headings: headings}} = ProposalFile.read("test/fixtures/define-a-quote")
    assert titles == [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 10}]
    assert headings == %{"?quote" => 3, "EX-4" => 10}
  end

  test "a file with no title is refused at its first line" do
    p = file("* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:1: this file has no #+TITLE"} == ProposalFile.read(p)
  end

  test "a keyword the file does not read is refused at its line" do
    p = file("#+AUTHOR: Ola\n#+TITLE: T\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:1: AUTHOR is no keyword this file reads"} == ProposalFile.read(p)
  end

  test "a file that carries a proposal keyword was sent already, and is refused at that line" do
    assert {:error, "test/fixtures/sent-twice:2: this file was sent already, as TRF-9; a change to TRF-9 goes in a revision file"} ==
             ProposalFile.read("test/fixtures/sent-twice")
  end

  test "a record headed by an identifier is refused at its heading" do
    p = file("#+TITLE: T\n\n* EX-36 Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:3: a record of a proposal file is headed by a handle"} == ProposalFile.read(p)
  end

  test "a retirement with no reason is refused at its heading" do
    p = file("#+TITLE: T\n\n* Retire EX-4 Use pub/sub for job notifications\n\n")
    assert {:error, "#{p}:3: the retirement of EX-4 gives no reason"} == ProposalFile.read(p)
  end

  test "a handle that heads no record of the file is refused" do
    p = file("#+TITLE: T\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nx\n")
    assert {:error, "#{p}:6: ?quote heads no record of this file"} == ProposalFile.read(p)
  end
end
```

**Step 2:** Run: `mix test test/recs_db/proposal_file_test.exs` — Expected: FAIL, `RecsDb.ProposalFile.read/1 is undefined`.

**Step 3:**

```elixir
defmodule RecsDb.ProposalFile do
  alias RecsDb.RecordInFile

  def read(path) do
    with {:ok, lines} <- lines(path),
         {:ok, preamble, chunks} <- RecordInFile.split(lines, path),
         {:ok, keywords} <- keywords(preamble, ~w(TITLE PROPOSAL), path),
         :ok <- not_sent(keywords, path),
         {:ok, title} <- title(keywords, path),
         {:ok, items} <- items(chunks, path, :propose),
         :ok <- RecordInFile.check_handles(for({:record, r} <- items, do: r), path) do
      {:ok, read_of(%{"op" => "propose", "title" => title}, items)}
    end
  end

  defp lines(path) do
    case File.read(path) do
      {:ok, contents} -> {:ok, String.split(contents, "\n")}
      {:error, reason} -> {:error, "cannot read #{path}: #{:file.format_error(reason)}"}
    end
  end

  defp keywords(preamble, allowed, path) do
    Enum.reduce_while(preamble, {:ok, %{}}, fn {line, i}, {:ok, acc} ->
      case Regex.run(~r/^#\+([A-Za-z_]+):\s?(.*)$/, line) do
        [_, name, value] ->
          name = String.upcase(name)

          if name in allowed,
            do: {:cont, {:ok, Map.put(acc, name, %{value: String.trim(value), line: i + 1})}},
            else: {:halt, {:error, "#{path}:#{i + 1}: #{name} is no keyword this file reads"}}

        nil ->
          if String.trim(line) == "",
            do: {:cont, {:ok, acc}},
            else: {:halt, {:error, "#{path}:#{i + 1}: this line is no keyword"}}
      end
    end)
  end

  defp not_sent(%{"PROPOSAL" => %{value: p, line: line}}, path),
    do: {:error, "#{path}:#{line}: this file was sent already, as #{p}; a change to #{p} goes in a revision file"}

  defp not_sent(_, _), do: :ok

  defp title(%{"TITLE" => %{value: t}}, _path) when t != "", do: {:ok, t}
  defp title(_, path), do: {:error, "#{path}:1: this file has no #+TITLE"}

  defp items(chunks, path, op) do
    Enum.reduce_while(chunks, {:ok, []}, fn chunk, {:ok, acc} ->
      case item(chunk, path, op) do
        {:ok, item} -> {:cont, {:ok, acc ++ [item]}}
        error -> {:halt, error}
      end
    end)
  end

  defp item(%{heading: "* Retire " <> rest} = c, path, _op), do: retirement(c, rest, path)

  defp item(c, path, op) do
    with {:ok, r} <- RecordInFile.read(c, path) do
      if op == :propose and not RecordInFile.handle?(r.name),
        do: {:error, "#{path}:#{r.line}: a record of a proposal file is headed by a handle"},
        else: {:ok, {:record, r}}
    end
  end

  defp retirement(%{at: at, lines: lines}, rest, path) do
    [id | title] = String.split(rest, " ", parts: 2)

    reason =
      lines
      |> Enum.map(&elem(&1, 0))
      |> Enum.reverse()
      |> Enum.drop_while(&(String.trim(&1) == ""))
      |> Enum.reverse()

    if reason == [],
      do: {:error, "#{path}:#{at + 1}: the retirement of #{id} gives no reason"},
      else: {:ok, {:retire, %{id: id, name: id, title: List.first(title, ""), reason: Enum.join(reason, "\n") <> "\n", line: at + 1}}}
  end

  defp read_of(base, items) do
    %{
      payload:
        Map.merge(base, %{
          "records" => for({:record, r} <- items, do: RecordInFile.payload(r)),
          "retires" => for({:retire, r} <- items, do: %{"id" => r.id, "reason" => r.reason}),
          "moves" => []
        }),
      titles: for({kind, r} <- items, kind in [:retire, :move], do: %{id: r.id, title: r.title, line: r.line}),
      headings: Map.new(for({kind, r} <- items, kind in [:record, :retire], do: {r.name, r.line}))
    }
  end
end
```

The executor adds the citation line `IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves` above `read/1`.

**Step 4:** Run: `mix test` — Expected: previous count + 8, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs recs_db/test/fixtures/define-a-quote recs_db/test/fixtures/sent-twice
git commit -F - <<'EOF'
Read a proposal file: its title, its records and its retirements

IO-20261205-825k: A proposal file holds the proposal's title, each
record it proposes under a handle and each retirement with its
reason; it reads as the payload of IO-20261205-1dbe, or is refused
whole, pointing at the line.
EOF
```

### Task 71: Read the edges a proposal moves from its Move headings

This task takes the proposal-file half of Task 53.

**Records:** `IO-20261205-825k` (the `move` rule: under the name of each edge's kind, BELONGS_TO, CITES, USES, CALLS or IMPORTS, each edge as it stands, a citation naming the record the proposal supersedes, then "to" and the record of the file and the sections it moves to; sends each move in the order the file holds them; refuses a move under another edge name, or a move to a name that heads no record of the file; the example "a successor and an edge it moves"); `IO-20261205-5j1p` (`edge-name`, `citation`, `section`); `IO-20261205-1dbe` (the `moves` member: `record`, `edge`, `successor`, `sections` without their §).

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/test/recs_db/proposal_file_test.exs`; create `recs_db/test/fixtures/move-proposal`.

`recs_db/test/fixtures/move-proposal` is `IO-20261205-825k`'s example "a successor and an edge it moves", with the text the record leaves out written in `IO-20261205-t426`'s form, ending in a line break:

```org
#+TITLE: Renew loans for a fixed period

* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
:SUPERSEDES: EX-3
:END:
** Primary actor
Borrower
** Scope
The library
** Level
User goal
** Main success scenario
5. The library refuses a reserved book.

* Move EX-5 Return a book
:PROPERTIES:
:CITES: EX-3 §4 from 2 to ?renew §5
:END:
```

**Step 1: Write the failing tests** (append)

```elixir
  defp moving(line), do: file(String.replace(File.read!("test/fixtures/move-proposal"), ":CITES: EX-3 §4 from 2 to ?renew §5", line))

  test "a Move heading is sent as the moves of its record's edges" do
    assert {:ok, %{payload: %{"moves" => moves}}} = ProposalFile.read("test/fixtures/move-proposal")

    assert moves == [
             %{"record" => "EX-5", "edge" => %{"to" => "EX-3", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
               "successor" => "?renew", "sections" => ["5"]}
           ]
  end

  test "several edges of one kind under one Move are each a move" do
    assert {:ok, %{payload: %{"moves" => [a, b]}}} = ProposalFile.read(moving(":USES: EX-2 to ?renew; EX-4 to ?renew"))
    assert {a["edge"], b["edge"]} == {%{"to" => "EX-2", "rel" => "USES"}, %{"to" => "EX-4", "rel" => "USES"}}
    assert {a["sections"], b["sections"]} == {[], []}
  end

  test "a Move under an edge name it does not read is refused at the line" do
    p = moving(":SUPERSEDES: EX-3 to ?renew")
    assert {:error, "#{p}:19: SUPERSEDES is no edge a move moves"} == ProposalFile.read(p)
  end

  test "a Move to a name that heads no record of the file is refused at the line" do
    p = moving(":CITES: EX-3 §4 from 2 to ?absent §5")
    assert {:error, "#{p}:19: ?absent heads no record of this file"} == ProposalFile.read(p)
  end

  test "a moved record's title is given for checking" do
    assert {:ok, %{titles: [%{id: "EX-5", title: "Return a book", line: 17}]}} = ProposalFile.read("test/fixtures/move-proposal")
  end
```

**Step 2:** Run the file — Expected: FAIL (5 tests).

**Step 3:** In `ProposalFile`: add the clause `defp item(%{heading: "* Move " <> rest} = c, path, _op), do: move(c, rest, path)` after the `Retire` clause; in `read/1`, after `check_handles`, add `:ok <- moves_to(items, path, :propose)`; in `read_of/2`, `"moves" => for({:move, m} <- items, mv <- m.moves, do: Map.delete(mv, :line))`.

```elixir
  @moved ~w(BELONGS_TO CITES USES CALLS IMPORTS)

  defp move(%{at: at, lines: lines}, rest, path) do
    [id | title] = String.split(rest, " ", parts: 2)

    lines
    |> Enum.drop_while(fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
    |> Enum.drop(1)
    |> Enum.take_while(fn {l, _} -> String.upcase(l) != ":END:" end)
    |> Enum.reduce_while({:ok, []}, fn {line, i}, {:ok, acc} ->
      with [_, name, value] <- Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line),
           rel = String.upcase(name),
           true <- rel in @moved || {:not_moved, rel},
           {:ok, moves} <- moved(value, id, rel) do
        {:cont, {:ok, acc ++ Enum.map(moves, &Map.put(&1, :line, i + 1))}}
      else
        {:not_moved, rel} -> {:halt, {:error, "#{path}:#{i + 1}: #{rel} is no edge a move moves"}}
        _ -> {:halt, {:error, "#{path}:#{i + 1}: this line is no move of an edge"}}
      end
    end)
    |> case do
      {:ok, moves} -> {:ok, {:move, %{id: id, name: id, title: List.first(title, ""), line: at + 1, moves: moves}}}
      error -> error
    end
  end

  defp moved(value, record, rel) do
    value
    |> String.split("; ")
    |> Enum.reduce_while({:ok, []}, fn one, {:ok, acc} ->
      with [edge, to] <- String.split(one, " to ", parts: 2),
           {:ok, e} <- RecordInFile.citation(edge),
           {:ok, s} <- RecordInFile.citation(to),
           false <- Map.has_key?(s, "from") do
        {:cont, {:ok, acc ++ [%{"record" => record, "edge" => Map.put(e, "rel", rel), "successor" => s["to"], "sections" => Map.get(s, "sections", [])}]}}
      else
        _ -> {:halt, :error}
      end
    end)
  end

  defp moves_to(items, path, op) do
    headed = for {:record, r} <- items, r["handle"], into: MapSet.new(), do: r["handle"]

    bad =
      for {:move, m} <- items, mv <- m.moves,
          not (MapSet.member?(headed, mv["successor"]) or (op == :revise and RecordInFile.identifier?(mv["successor"]))),
          do: mv

    case bad do
      [] -> :ok
      [mv | _] -> {:error, "#{path}:#{mv.line}: #{mv["successor"]} heads no record of this file"}
    end
  end
```

**Step 4:** Run: `mix test` — Expected: previous count + 5, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs recs_db/test/fixtures/move-proposal
git commit -F - <<'EOF'
Read the edges a proposal moves from its Move headings

IO-20261205-825k: each edge a proposal moves, under its kind, as it
stands, to the record of the file and the sections it moves to;
sent as the moves IO-20261205-1dbe gives.
EOF
```

### Task 72: Check each retired and moved record's title against the records database

**Records:** `IO-20261205-825k` (refuses the whole file, and sends nothing, where a retirement or a move has a title that is not the one the records database holds for its identifier, pointing at the line; the writer writes those titles as the records database holds them, for the person who reads the file).

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/test/recs_db/proposal_file_test.exs`.

`check_titles(titles, path, lookup)` takes the `titles` a read gives and a function from an identifier to `{:ok, title}`, `:none` (the records database holds no such record) or `{:failed, answer}` (the service did not answer it); the CLI builds the function over `GET /records/ID` (Task 34).

**Step 1: Write the failing tests** (append)

```elixir
  @titles [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 10}]

  test "a title the records database holds passes" do
    assert :ok = ProposalFile.check_titles(@titles, "f.org", fn "EX-4" -> {:ok, "Use pub/sub for job notifications"} end)
  end

  test "a title the records database does not hold for its identifier is refused at its heading" do
    assert {:error, "f.org:10: the records database holds EX-4 as Serve over HTTP"} =
             ProposalFile.check_titles(@titles, "f.org", fn "EX-4" -> {:ok, "Serve over HTTP"} end)
  end

  test "an identifier the records database does not hold is refused at its heading" do
    assert {:error, "f.org:10: the records database holds no EX-4"} = ProposalFile.check_titles(@titles, "f.org", fn _ -> :none end)
  end
```

**Step 2:** Run the file — Expected: FAIL, `check_titles/3 is undefined`.

**Step 3:**

```elixir
  def check_titles(titles, path, lookup) do
    Enum.reduce_while(titles, :ok, fn %{id: id, title: title, line: line}, :ok ->
      case lookup.(id) do
        {:ok, ^title} -> {:cont, :ok}
        {:ok, held} -> {:halt, {:error, "#{path}:#{line}: the records database holds #{id} as #{held}"}}
        :none -> {:halt, {:error, "#{path}:#{line}: the records database holds no #{id}"}}
        {:failed, _} = failed -> {:halt, failed}
      end
    end)
  end
```

**Step 4:** Run: `mix test` — Expected: previous count + 3, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs
git commit -F - <<'EOF'
Check each retired and moved record's title before sending

IO-20261205-825k: a retirement or a move whose title is not the one
the records database holds for its identifier is refused, and
nothing is sent.
EOF
```

### Task 34: propose, supersede and check form from a proposal file

**Records:** `IO-20261205-825k` (recs-db sends the title, each record, each retirement and each move, in the order the file holds them; refuses the whole file, and sends nothing, pointing at the line); `IO-20261205-1dbe` (the body of the POST to `/changes`, `dry_run` true for a check); `IO-20261204-gcr3: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`; `ADR-20261204-3ayh §Decision: Send each record change as its smallest unique representation`; `UC-20261205-1hf3 §6: Create a proposal`, which calls `UC-20261205-yjez §1, §2: Send a proposal`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — delete "propose sends the records in a file as one record change", "supersede refuses a record that names nothing it supersedes, before sending" and "check form sends the change as a dry run", and add:

```elixir
  @ex4 {{:get, "/records/EX-4"}, {200, %{"record" => %{"id" => "EX-4", "title" => "Use pub/sub for job notifications"}}}}

  defp copy(fixture) do
    path = Path.join(System.tmp_dir!(), "#{fixture}-#{System.unique_integer([:positive])}")
    File.cp!(Path.join("test/fixtures", fixture), path)
    path
  end

  test "propose sends the proposal file as one propose operation and prints its name and version" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    {0, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}]))
    assert out == "TRF-7: Define a quote proposed at V\n"

    assert_received {:request, :post, "/changes",
                     %{"op" => "propose", "title" => "Define a quote", "dry_run" => false,
                       "records" => [%{"handle" => "?quote"}], "retires" => [%{"id" => "EX-4"}], "moves" => []}}
  end

  test "a file recs-db refuses is not sent, and the refusal points at its line" do
    path = copy("define-a-quote")
    File.write!(path, String.replace(File.read!(path), ":KIND: UL", ":KIND: F"))
    assert {2, "#{path}:5: a record of KIND F is no longer drafted\n"} == CLI.run(["propose", path], fake([]))
    refute_received {:request, :post, _, _}
  end

  test "a retired record whose title the records database does not hold is refused before sending" do
    path = copy("define-a-quote")
    held = {{:get, "/records/EX-4"}, {200, %{"record" => %{"id" => "EX-4", "title" => "Serve over HTTP"}}}}
    assert {2, "#{path}:10: the records database holds EX-4 as Serve over HTTP\n"} == CLI.run(["propose", path], fake([held]))
    refute_received {:request, :post, _, _}
  end

  test "supersede refuses a record that names nothing it supersedes, before sending" do
    path = copy("define-a-quote")
    assert {2, "#{path}:3: ?quote names nothing it supersedes\n"} == CLI.run(["supersede", path], fake([@ex4]))
    refute_received {:request, :post, _, _}
  end

  test "check form sends the proposal file as a dry run" do
    path = copy("define-a-quote")
    {0, out} = CLI.run(["check", "form", path], fake([@ex4, {{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert out == "The change would be applied; nothing was written.\n"
    assert_received {:request, :post, "/changes", %{"op" => "propose", "dry_run" => true}}
  end
```

**Step 2:** Run: `mix test` — Expected: FAIL.

**Step 3:** In `cli.ex`, replace the `propose`, `supersede` and `check form` commands (leave `revise` on `send_records/6` until Task 35):

```elixir
  defp command([cmd, file], f, http) when cmd in ~w(propose supersede),
    do: send_proposal_file(file, f, http, false, cmd == "supersede")

  defp command(["check", "form", file], f, http), do: send_proposal_file(file, f, http, true, false)

  defp send_proposal_file(file, f, http, dry_run, superseding) do
    with {:ok, read} <- ProposalFile.read(file),
         :ok <- names_what_it_supersedes(read, file, superseding),
         :ok <- ProposalFile.check_titles(read.titles, file, lookup(http)) do
      send_op(http, read.payload, f, dry_run, &proposed/1)
    else
      {:error, message} -> {2, message <> "\n"}
      {:failed, other} -> failed(other)
    end
  end

  defp names_what_it_supersedes(_read, _file, false), do: :ok

  defp names_what_it_supersedes(read, file, true) do
    case Enum.find(read.payload["records"], &(&1["supersedes"] == [])) do
      nil -> :ok
      r -> {:error, "#{file}:#{read.headings[r["handle"]]}: #{r["handle"]} names nothing it supersedes"}
    end
  end

  defp lookup(http) do
    fn id ->
      case http.(:get, "/records/#{seg(id)}", nil) do
        {:ok, 200, %{"record" => %{"title" => title}}} -> {:ok, title}
        {:ok, 404, _} -> :none
        other -> {:failed, other}
      end
    end
  end
```

Add `alias RecsDb.ProposalFile` at the top. `@usage`: `propose FILE        a proposal file`, `supersede FILE      as propose; each record names what it supersedes`, `check form FILE     the proposal file propose would send, as a dry run`.

The executor adds the citation lines `IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves` and `UC-20261205-yjez §1: Send a proposal` above `send_proposal_file/5`.

**Step 4:** Run: `mix test` — Expected: previous count + 2, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Propose, supersede and check form from a proposal file

IO-20261205-825k: recs-db sends the proposal file as the payload of
IO-20261205-1dbe, or refuses it whole and sends nothing, pointing at
the line. The proposal's text passes from the file to the service
without the agent.
EOF
```

### Task 73: Write the proposal's identifier and each record's identifier back into the proposal file

**Records:** `IO-20261205-825k` (once the service answers, writes the proposal keyword under the title, and into each record's edges an IDENTIFIER, the identifier drawn for its handle, and changes nothing else in the file; the example "once the service has answered"); `IO-20261204-gcr3` (only a 200 without dry_run makes a proposal; on any other answer recs-db changes nothing in the file); `IO-20261203-tjhx` (no line of a block is a heading or an edge).

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/proposal_file_test.exs`, `recs_db/test/recs_db/cli_test.exs`.

`write_pairs(path, proposal, ids)` writes `#+PROPOSAL: ` and `proposal` under the title, where `proposal` is not nil, and `:IDENTIFIER: ` and the drawn identifier as the last edge of each record whose handle `ids` holds.

**Step 1: Write the failing tests**

In `RecsDb.CLITest`:

```elixir
  test "propose writes the proposal keyword under the title and each record's identifier into its edges" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}]))

    assert File.read!(path) ==
             "#+TITLE: Define a quote\n#+PROPOSAL: TRF-7\n\n* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:IDENTIFIER: UL-36\n:END:\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n"
  end

  test "a refused proposal changes nothing in the file" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
    {1, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote")
  end
```

In `RecsDb.ProposalFileTest`:

```elixir
  test "write_pairs writes nothing into a block or into a Move's edges" do
    p = file("#+TITLE: T\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\n#+begin_src org\n* ?a inside\n:END:\n#+end_src\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to ?a\n:END:\n")
    assert :ok = ProposalFile.write_pairs(p, "TRF-2", %{"?a" => "UI-4"})

    assert File.read!(p) ==
             "#+TITLE: T\n#+PROPOSAL: TRF-2\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:IDENTIFIER: UI-4\n:END:\n#+begin_src org\n* ?a inside\n:END:\n#+end_src\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to ?a\n:END:\n"
  end
```

**Step 2:** Run: `mix test` — Expected: FAIL (3 tests).

**Step 3:** In `ProposalFile`:

```elixir
  def write_pairs(path, proposal, ids) do
    with {:ok, contents} <- File.read(path),
         lines = String.split(contents, "\n"),
         {:ok, spans} <- RecsDb.RecordText.block_spans(lines),
         {out, _} = Enum.flat_map_reduce(Enum.with_index(lines), %{titled: proposal == nil, record: nil}, &pair_line(&1, &2, proposal, ids, spans)),
         :ok <- File.write(path, Enum.join(out, "\n")) do
      :ok
    else
      {:error, reason} -> {:error, "cannot write #{path}: #{:file.format_error(reason)}"}
      {:unclosed, _} -> {:error, "cannot write #{path}: a block has no end line"}
    end
  end

  defp pair_line({line, i}, st, proposal, ids, spans) do
    block = RecsDb.RecordText.in_block?(spans, i)

    cond do
      block ->
        {[line], st}

      not st.titled and line =~ ~r/^#\+title:/i ->
        {[line, "#+PROPOSAL: #{proposal}"], %{st | titled: true}}

      String.starts_with?(line, "* ") ->
        {[line], %{st | record: line |> String.split(" ") |> Enum.at(1)}}

      String.upcase(line) == ":END:" and Map.has_key?(ids, st.record) ->
        {[":IDENTIFIER: #{ids[st.record]}", line], %{st | record: nil}}

      String.upcase(line) == ":END:" ->
        {[line], %{st | record: nil}}

      true ->
        {[line], st}
    end
  end
```

In `cli.ex`, give `send_op/5` a sixth argument, `opts` (default `[]`), whose `:done` is called with each 200 answer that is not a dry run before it is printed:

```elixir
  defp send_op(http, op, f, dry_run, render, opts \\ []) do
    done = Keyword.get(opts, :done, fn _ -> :ok end)

    case http.(:post, "/changes", Map.put(op, "dry_run", dry_run)) do
      {:ok, 200, %{"dry_run" => true} = answer} ->
        {0, if(is_map_key(f, :json), do: JSON.encode!(answer) <> "\n", else: "The change would be applied; nothing was written.\n")}

      {:ok, 200, answer} ->
        out = if is_map_key(f, :json), do: JSON.encode!(answer) <> "\n", else: render.(answer)

        case done.(answer) do
          :ok -> {0, out}
          {:error, message} -> {1, out <> message <> "\n"}
        end

      {:ok, 409, %{"refused" => refusals}} -> {1, refused(refusals)}
      {:ok, 400, %{"malformed" => problems}} -> {1, malformed(problems)}
      other -> failed(other)
    end
  end
```

and in `send_proposal_file/5`, `send_op(http, read.payload, f, dry_run, &proposed/1, done: &ProposalFile.write_pairs(file, &1["proposal"], &1["ids"] || %{}))`.

The executor adds the citation line `IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves` above `write_pairs/3`.

**Step 4:** Run: `mix test` — Expected: previous count + 3, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/proposal_file_test.exs recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Write the drawn identifiers back into the proposal file

IO-20261205-825k: once the service answers, recs-db writes the
proposal keyword under the title and an IDENTIFIER into each
record's edges, and changes nothing else; a refused proposal leaves
the file as it was, as IO-20261204-gcr3 says.
EOF
```

### Task 74: Point a service refusal that names a handle or a retired record at its heading

**Records:** `IO-20261205-825k` ("A refusal of the service that names a handle, or a retired record's identifier, recs-db points at the line of that record's heading"); `IO-20261204-gcr3` (409, each row an object of the rule's own columns); `UC-20261205-yjez §2b1: Send a proposal` (the agent tells the record keeper each rule that refused it and what it found).

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests**

```elixir
  test "a refusal that names a retired record points at its heading's line" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record",
                                "rows" => [%{"proposal" => "TRF-7", "retired" => "EX-4", "status" => "Retired"}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    proposal: TRF-7, retired: EX-4, status: Retired\n      #{path}:10\n"
  end

  test "a refusal that names a handle points at the line of its record's heading" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "cited_section_exists", "rows" => [%{"record" => "?quote", "referenced" => "EX-2"}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    record: ?quote, referenced: EX-2\n      #{path}:3\n"
  end
```

**Step 2:** Run — Expected: FAIL (2 tests).

**Step 3:** `send_op/6` passes `Keyword.get(opts, :file)` and `Keyword.get(opts, :headings, %{})` to `refused/3`; `send_proposal_file/5` passes `file: file, headings: read.headings`:

```elixir
  defp refused(refusals, file \\ nil, headings \\ %{}) do
    "The service refused the change:\n" <>
      Enum.map_join(refusals, "", fn %{"rule" => rule, "rows" => rows} ->
        "  #{rule}\n" <>
          Enum.map_join(rows, "", fn row ->
            "    " <> Enum.map_join(Enum.sort(row), ", ", fn {k, v} -> "#{k}: #{field(v || "none")}" end) <> "\n" <>
              Enum.map_join(Enum.sort(row), "", fn {_, v} ->
                if is_binary(v) and Map.has_key?(headings, v), do: "      #{file}:#{headings[v]}\n", else: ""
              end)
          end)
      end)
  end
```

**Step 4:** Run: `mix test` — Expected: previous count + 2, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Point a refusal at the heading of the record it names

IO-20261205-825k: a refusal of the service that names a handle, or a
retired record's identifier, is pointed at the line of that record's
heading.
EOF
```

### Task 75: Read a revision file

This task takes the revision-file half of Task 53.

**Records:** `IO-20261205-qk7r: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` (the grammar; revises; title, absent the title stays; a record headed by an identifier replaces, one headed by a handle is added; a retirement added or its reason reworded; a move replaces every move of that record's edges or is added, naming the record it moves to by identifier, or by handle where the file adds it; a removal; sends each in the order the file holds them; refuses no revises, a keyword it does not read, a removal with text under it, one identifier named twice, and the faults of a record in a file and of a proposal file; its three examples); `IO-20261205-825k` and `IO-20261205-5j1p` (the faults it names, read as "How the plan reads what the spoke leaves to the build" says); `ADR-20261204-3ayh §Consequences: Send each record change as its smallest unique representation` (a revision sends only what it changes).

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/test/recs_db/proposal_file_test.exs`; create `recs_db/test/fixtures/revision-replace`, `recs_db/test/fixtures/revision-retitle`, `recs_db/test/fixtures/move-revision`, each one of `IO-20261205-qk7r`'s three examples as the record gives it, in its order, ending in a line break:

```org
#+REVISES: TRF-7

* EX-36 Quote
:PROPERTIES:
:KIND: UL
:BELONGS_TO: EX-2
:END:
The price offered for a set of line items, valid for thirty days.

* Remove EX-4 Use pub/sub for job notifications
```

```org
#+REVISES: TRF-7
#+TITLE: Define a quote and stop the broker

* Retire EX-4 Use pub/sub for job notifications
Job notifications are sent by email.
The broker is switched off on 1 March.
```

```org
#+REVISES: TRF-9

* Move EX-5 Return a book
:PROPERTIES:
:CITES: EX-3 §4 from 2 to EX-13 §6
:END:
```

**Step 1: Write the failing tests** (append)

```elixir
  test "a revision replaces a record by its identifier and removes a retirement, and keeps the title" do
    assert {:ok, %{payload: payload}} = ProposalFile.read_revision("test/fixtures/revision-replace")

    assert payload == %{
             "op" => "revise",
             "proposal" => "TRF-7",
             "records" => [
               %{"id" => "EX-36", "kind" => "UL", "title" => "Quote",
                 "text" => "The price offered for a set of line items, valid for thirty days.\n",
                 "fields" => %{}, "parts" => [], "cites" => [%{"to" => "EX-2", "rel" => "BELONGS_TO"}], "supersedes" => []}
             ],
             "retires" => [],
             "moves" => [],
             "remove" => ["EX-4"]
           }
  end

  test "a revision gives a new title and rewords a retirement's reason" do
    assert {:ok, %{payload: payload, titles: titles}} = ProposalFile.read_revision("test/fixtures/revision-retitle")
    assert payload["title"] == "Define a quote and stop the broker"
    assert payload["retires"] == [%{"id" => "EX-4", "reason" => "Job notifications are sent by email.\nThe broker is switched off on 1 March.\n"}]
    assert titles == [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 4}]
  end

  test "a revision's Move names its successor by identifier" do
    assert {:ok, %{payload: %{"proposal" => "TRF-9", "moves" => [move]}}} = ProposalFile.read_revision("test/fixtures/move-revision")
    assert move == %{"record" => "EX-5", "edge" => %{"to" => "EX-3", "rel" => "CITES", "sections" => ["4"], "from" => "2"}, "successor" => "EX-13", "sections" => ["6"]}
  end

  test "a revision file with no revises is refused at its first line" do
    p = file("#+TITLE: T\n\n* Remove EX-4\n")
    assert {:error, "#{p}:1: this file has no #+REVISES"} == ProposalFile.read_revision(p)
  end

  test "a removal with text under it is refused at that line" do
    p = file("#+REVISES: TRF-7\n\n* Remove EX-4 Use pub/sub for job notifications\nBecause.\n")
    assert {:error, "#{p}:4: a removal has no text under it"} == ProposalFile.read_revision(p)
  end

  test "one identifier named twice is refused at the second" do
    p = file("#+REVISES: TRF-7\n\n* Remove EX-4\n* Retire EX-4 Use pub/sub for job notifications\nGone.\n")
    assert {:error, "#{p}:4: EX-4 is named twice in this file"} == ProposalFile.read_revision(p)
  end

  test "a Move to a handle the file does not add is refused at the line" do
    p = file(String.replace(File.read!("test/fixtures/move-revision"), "EX-13 §6", "?absent §6"))
    assert {:error, "#{p}:5: ?absent heads no record of this file"} == ProposalFile.read_revision(p)
  end
```

**Step 2:** Run the file — Expected: FAIL, `read_revision/1 is undefined`.

**Step 3:**

```elixir
  def read_revision(path) do
    with {:ok, lines} <- lines(path),
         {:ok, preamble, chunks} <- RecordInFile.split(lines, path),
         {:ok, keywords} <- keywords(preamble, ~w(REVISES TITLE), path),
         {:ok, revises} <- revises(keywords, path),
         {:ok, items} <- items(chunks, path, :revise),
         :ok <- named_once(items, path),
         :ok <- RecordInFile.check_handles(for({:record, r} <- items, do: r), path),
         :ok <- moves_to(items, path, :revise) do
      base =
        case keywords["TITLE"] do
          %{value: t} when t != "" -> %{"op" => "revise", "proposal" => revises, "title" => t}
          _ -> %{"op" => "revise", "proposal" => revises}
        end

      read = read_of(base, items)
      {:ok, put_in(read, [:payload, "remove"], for({:remove, r} <- items, do: r.id))}
    end
  end

  defp revises(%{"REVISES" => %{value: p}}, _path) when p != "", do: {:ok, p}
  defp revises(_, path), do: {:error, "#{path}:1: this file has no #+REVISES"}

  defp named_once(items, path) do
    items
    |> Enum.flat_map(fn
      {:record, r} -> if r["id"], do: [{r["id"], r.line}], else: []
      {_, r} -> [{r.id, r.line}]
    end)
    |> Enum.reduce_while(MapSet.new(), fn {id, line}, seen ->
      if MapSet.member?(seen, id),
        do: {:halt, {:error, "#{path}:#{line}: #{id} is named twice in this file"}},
        else: {:cont, MapSet.put(seen, id)}
    end)
    |> case do
      {:error, _} = e -> e
      _ -> :ok
    end
  end
```

and, before the generic `item/3` clause:

```elixir
  defp item(%{heading: "* Remove " <> rest, at: at, lines: lines}, path, :revise) do
    [id | _] = String.split(rest, " ", parts: 2)

    case Enum.find(lines, fn {l, _} -> String.trim(l) != "" end) do
      nil -> {:ok, {:remove, %{id: id, name: id, line: at + 1}}}
      {_, i} -> {:error, "#{path}:#{i + 1}: a removal has no text under it"}
    end
  end
```

The executor adds the citation line `IO-20261205-qk7r: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` above `read_revision/1`.

**Step 4:** Run: `mix test` — Expected: previous count + 7, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs recs_db/test/fixtures/revision-replace recs_db/test/fixtures/revision-retitle recs_db/test/fixtures/move-revision
git commit -F - <<'EOF'
Read a revision file

IO-20261205-qk7r: A revision file names its proposal and holds only
the records, retirements and moves of edges it replaces, adds or
removes; it reads as the revise payload, or is refused whole.
EOF
```

### Task 35: revise a proposal from a revision file

**Records:** `IO-20261205-qk7r` (sends revises, the title where there is one, and each record, retirement, move and removal; once the service answers, writes into each added record's edges an IDENTIFIER, as in a proposal file, and changes nothing else); `UC-20261205-75td §4, §4c: Revise a proposal`; `ADR-20261204-3ayh §Consequences` (a revision sends only what it changes); `IO-20261204-gcr3`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — delete "revise sends the records in a file as one record change of revisions" and "revise --dry-run sends the revision as a dry run", and add:

```elixir
  test "revise sends the revision file as one revise operation and prints its name, version and what it abandoned" do
    path = copy("revision-replace")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}
    {0, out} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out == "TRF-7: Define a quote revised at V\n"

    assert_received {:request, :post, "/changes",
                     %{"op" => "revise", "proposal" => "TRF-7", "records" => [%{"id" => "EX-36"}], "remove" => ["EX-4"], "dry_run" => false}}
  end

  test "revise --dry-run sends the revision as a dry run and writes nothing into the file" do
    path = copy("revision-replace")
    {0, out} = CLI.run(["revise", path, "--dry-run"], fake([{{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert out =~ "nothing was written"
    assert_received {:request, :post, "/changes", %{"op" => "revise", "dry_run" => true}}
    assert File.read!(path) == File.read!("test/fixtures/revision-replace")
  end

  test "revise writes the identifier drawn for each record it adds into its edges, and no proposal keyword" do
    path = Path.join(System.tmp_dir!(), "revision-#{System.unique_integer([:positive])}")
    File.write!(path, "#+REVISES: TRF-7\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:END:\nThe last day.\n")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?expiry" => "UL-37"}, "abandoned" => []}
    {0, _} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert File.read!(path) == "#+REVISES: TRF-7\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-37\n:END:\nThe last day.\n"
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:** Replace the `revise` command, and delete `send_records/6`, `read_file/1`, `decode/1` and `change/4`, which nothing calls now:

```elixir
  defp command(["revise", file], f, http) do
    with {:ok, read} <- ProposalFile.read_revision(file),
         :ok <- ProposalFile.check_titles(read.titles, file, lookup(http)) do
      send_op(http, read.payload, f, Map.get(f, :dry_run, false), &revised/1,
        done: &ProposalFile.write_pairs(file, nil, &1["ids"] || %{}), file: file, headings: read.headings)
    else
      {:error, message} -> {2, message <> "\n"}
      {:failed, other} -> failed(other)
    end
  end

  defp revised(a), do: name(a["proposal"], a["title"]) <> " revised at #{a["version"]}\n" <> abandoned(a["abandoned"])
```

`@usage`: `revise FILE [--dry-run]  a revision file`.

The executor adds the citation line `UC-20261205-75td §4, §4c: Revise a proposal` above the command.

**Step 4:** Run: `mix test` — Expected: previous count + 1, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Revise a proposal from a revision file

IO-20261205-qk7r and UC-20261205-75td: Revise a proposal. recs-db
sends only what the revision changes, names each record it abandoned,
and writes the identifier drawn for each record it adds into the file.
EOF
```

### Task 36: Write the review file

**Records:** `IO-20261205-3y5e: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` (the grammar `keywords *entry *retired *moved`; name; status "open" while the proposal is neither accepted nor abandoned; each entry by its record name, in identifier order, its text as the records database holds it, each edge it cites shown as `IO-20261205-azj6` gives; each retired by its record name with its reason; recs-db writes the file whole at the path it is asked; the examples "an open proposal", "an accepted proposal that only retires" and "an abandoned proposal"); `IO-20261205-azj6` (each edge where the text cites it, with the citation of the record it names as its description); `UI-20261205-fkzc: The reply that shows a proposal` (the path of the file recs-db wrote); `UC-20261204-h940 §3: Review a proposal`.

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/proposal_file_test.exs`, `recs_db/test/recs_db/cli_test.exs`.

The service gives the records in identifier order, each with its `text` and its `cites` with their titles, and the retirements in identifier order (`Reads.proposal/3` with `text: true`, Task 26).

**Step 1: Write the failing tests**

In `RecsDb.CLITest`:

```elixir
  test "proposal --file writes the review file and prints its path" do
    path = Path.join(System.tmp_dir!(), "review-#{System.unique_integer([:positive])}")

    p = %{"id" => "TRF-7", "title" => "Define a quote", "status" => nil, "history" => [],
          "records" => [%{"id" => "EX-36", "title" => "Quote", "kind" => "UL", "status" => "Proposed",
                          "text" => "The price offered for a set of line items, valid until its expiry date.\n", "parts" => [], "cites" => []}],
          "retires" => [%{"id" => "EX-4", "title" => "Use pub/sub for job notifications", "reason" => "Job notifications are sent by email,\nand no broker carries them.\n"}],
          "moves" => []}

    {0, out} = CLI.run(["proposal", "TRF-7", "--file", path], fake([{{:get, "/proposals/TRF-7?text=true"}, {200, p}}]))
    assert out == path <> "\n"

    assert File.read!(path) ==
             "#+TITLE: TRF-7: Define a quote\n#+STATUS: open\n\n* EX-36 Quote\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n"
  end
```

In `RecsDb.ProposalFileTest`:

```elixir
  defp review(p) do
    path = Path.join(System.tmp_dir!(), "review-#{System.unique_integer([:positive])}")
    :ok = ProposalFile.write_review(path, Map.merge(%{"records" => [], "retires" => [], "moves" => []}, p))
    File.read!(path)
  end

  test "an accepted proposal that only retires has no entry" do
    assert review(%{"id" => "TRF-8", "title" => "Stop promising nightly backups", "status" => "Accepted",
                    "retires" => [%{"id" => "EX-9", "title" => "Back up the records every night", "reason" => "The records database is copied on every write.\n"}]}) ==
             "#+TITLE: TRF-8: Stop promising nightly backups\n#+STATUS: Accepted\n\n* Retire EX-9 Back up the records every night\nThe records database is copied on every write.\n"
  end

  test "an abandoned proposal still shows what it proposed" do
    assert review(%{"id" => "TRF-10", "title" => "Renew loans for a fixed period", "status" => "Abandoned",
                    "records" => [%{"id" => "EX-13", "title" => "Renew a loan", "text" => "** Primary actor\nBorrower\n", "cites" => []}]}) ==
             "#+TITLE: TRF-10: Renew loans for a fixed period\n#+STATUS: Abandoned\n\n* EX-13 Renew a loan\n** Primary actor\nBorrower\n"
  end

  test "each entry's text shows each edge with the citation of the record it names" do
    out = review(%{"id" => "TRF-9", "title" => "T", "status" => nil,
                   "records" => [%{"id" => "EX-5", "title" => "Return a book", "text" => "A reserved book is refused, as [[EX-12 §2]] says.\n",
                                   "cites" => [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}]}]})

    assert out =~ "A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says.\n"
  end
```

**Step 2:** Run — Expected: FAIL (4 tests).

**Step 3:** In `ProposalFile`:

```elixir
  def write_review(path, p) do
    head = "#+TITLE: #{p["id"]}: #{p["title"]}\n#+STATUS: #{p["status"] || "open"}\n"
    entries = for r <- p["records"], do: "* #{r["id"]} #{r["title"]}\n" <> ends(RecsDb.RecordText.fill(r["text"], r["cites"] || []))
    retired = for r <- p["retires"], do: "* Retire #{r["id"]} #{r["title"]}\n" <> ends(r["reason"])

    case File.write(path, Enum.join([head | entries ++ retired], "\n")) do
      :ok -> :ok
      {:error, reason} -> {:error, "cannot write #{path}: #{:file.format_error(reason)}"}
    end
  end

  defp ends(""), do: ""
  defp ends(text), do: if(String.ends_with?(text, "\n"), do: text, else: text <> "\n")
```

In `cli.ex`, add `file: :string` to the switches, and beside the `proposal` command:

```elixir
  defp command(["proposal", trf], %{file: path}, http) do
    case http.(:get, "/proposals/#{seg(trf)}?text=true", nil) do
      {:ok, 200, p} ->
        case ProposalFile.write_review(path, p) do
          :ok -> {0, path <> "\n"}
          {:error, message} -> {1, message <> "\n"}
        end

      other ->
        failed(other)
    end
  end
```

`@usage`: `proposal TRF-N --file PATH  writes the proposal, each record's text, to PATH`.

The executor adds the citation lines `IO-20261205-3y5e: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` above `write_review/2`, and `UC-20261204-h940 §3: Review a proposal` above the command.

**Step 4:** Run: `mix test` — Expected: previous count + 4, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/proposal_file_test.exs recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Write a proposal to the review file the record keeper opens

IO-20261205-3y5e: the proposal's name and status, each record's text
with each edge shown by its record name, and each retirement's
reason. UI-20261205-fkzc: The reply that shows a proposal gives the
path recs-db prints.
EOF
```

### Task 76: The review file gives the edges a proposal moves

This task takes the review-file half of Task 55.

**Records:** `IO-20261205-3y5e` (`moved`, after `retired`: each standing record whose edges the proposal moves, by its record name, in identifier order, with each edge as it stands and the record and sections it moves to, by their identifiers; none where the proposal moves no edge; the example "an open proposal that moves an edge"); `UI-20261205-fkzc` ("Moved edges").

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/test/recs_db/proposal_file_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  @move5 %{"record" => "EX-5", "title" => "Return a book", "rel" => "CITES", "from" => "2", "to" => "EX-3", "to_title" => "Renew a loan",
           "edge_sections" => ["4"], "successor" => "EX-13", "successor_title" => "Renew a loan", "sections" => ["5"]}

  test "the review file gives each edge the proposal moves, under the record that holds it" do
    assert review(%{"id" => "TRF-9", "title" => "Renew loans for a fixed period", "status" => nil,
                    "records" => [%{"id" => "EX-13", "title" => "Renew a loan", "text" => "** Primary actor\nBorrower\n", "cites" => []}],
                    "moves" => [@move5]}) ==
             "#+TITLE: TRF-9: Renew loans for a fixed period\n#+STATUS: open\n\n* EX-13 Renew a loan\n** Primary actor\nBorrower\n\n* Move EX-5 Return a book\n- CITES EX-3 §4 from 2 to EX-13 §5\n"
  end

  test "the records whose edges move come after the retirements, in identifier order" do
    move12 = %{@move5 | "record" => "EX-12", "title" => "Lend a book", "rel" => "USES", "from" => nil, "edge_sections" => [], "sections" => []}

    out = review(%{"id" => "TRF-9", "title" => "T", "status" => nil,
                   "retires" => [%{"id" => "EX-4", "title" => "Old", "reason" => "Gone.\n"}],
                   "moves" => [move12, @move5]})

    assert out =~ "* Retire EX-4 Old\nGone.\n\n* Move EX-5 Return a book\n- CITES EX-3 §4 from 2 to EX-13 §5\n\n* Move EX-12 Lend a book\n- USES EX-3 to EX-13\n"
  end
```

**Step 2:** Run the file — Expected: FAIL (2 tests).

**Step 3:** In `write_review/2`, write `[head | entries ++ retired ++ moved(p["moves"] || [])]`, and:

```elixir
  defp moved(moves) do
    moves
    |> Enum.group_by(& &1["record"])
    |> Enum.sort_by(fn {id, _} -> identifier_order(id) end)
    |> Enum.map(fn {id, [first | _] = ms} ->
      "* Move #{id} #{first["title"]}\n" <>
        Enum.map_join(ms, "", fn m ->
          from = if m["from"], do: " from #{m["from"]}", else: ""
          "- #{m["rel"]} #{m["to"]}#{sections(m["edge_sections"])}#{from} to #{m["successor"]}#{sections(m["sections"])}\n"
        end)
    end)
  end

  defp sections(s) when s in [nil, []], do: ""
  defp sections(s), do: " " <> Enum.map_join(s, ", ", &("§" <> &1))

  defp identifier_order(id) do
    [prefix, number] = String.split(id, "-", parts: 2)
    {n, rest} = Integer.parse(number)
    {prefix, n, rest}
  end
```

**Step 4:** Run: `mix test` — Expected: previous count + 2, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs
git commit -F - <<'EOF'
Give the edges a proposal moves in the review file

IO-20261205-3y5e: after its retirements, each standing record whose
edges the proposal moves, in identifier order, each edge as it stands
and the record and sections it moves to.
EOF
```

---

## Part 6 — The migration

`ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`. Measured on the standing store on 2026-12-02 (after the proposal-node change was accepted): 166 records (ADR 36, BC 3, BR 22, F 27, UC 18, UI 10, UL 41, UW 9); 83 groups proposed at one version each; one retirement written directly (`ADR-20261015-p3cx`, at 2026-11-28T21:08:24.606156560Z, with its reason); no `Proposal` or `Sequence` node; 32 standing terms, 6 linked to a bounded context (`Accepted` and `Abandoned` of the proposal context, `Proposal`, `Version`, `Record change`, `Agent`), 26 not; the clock at 2026-12-02T23:16:44.565801554Z; `check citations` 21 lines. So the migration writes 84 proposals, TRF-1 to TRF-84.

`ADR-20261205-w0s5: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`, the last of its successors (it supersedes `ADR-20261204-19gr`, which superseded `ADR-20261203-s2t3`, which superseded the decision above), adds the edit list and, since 2026-12-05, the rewrite of each citation in the records' text as an edge in double brackets (Tasks 59–61): each standing record's edges are brought, in place, into the categories its category points to, with no loop, as `rework-material/drafts/edge-direction-repair/edge-edits.json` lists them (made by `edge-edits-generator.py` beside it; accepted with `edge-direction-repair.md`, 2026-12-03). Each entry is one edge of one record dropped or added, or one field removed, with the text of the record that changes with it (old and new, exactly). The list was drawn on the store of 2026-12-03, before two accepted proposals superseded records it names (`rework-material/drafts/io-block/io-block.md`, `rework-material/drafts/ul-four-terms/ul-four-terms.md`), whose successors carry those entries. The migration does not take a hand list of them: it reads the store's `SUPERSEDES` edges and statuses and, entry by entry, leaves out an entry whose record no longer stands, and points an add whose record stands, at a record that no longer does, at that record's one standing successor. Measured on the standing store on 2026-12-03 (after the four-term proposal), of the 90 entries (indexed from 0, as the two drafts do): 85 are left out, the 17 `io-block.md` lists and the 68 `ul-four-terms.md` lists, the same entries; none is retargeted, since the 14 adds `io-block.md` gives for retargeting all sit on records the four-term proposal has superseded since; 5 are applied, entry 83 (`UL-20261202-vjda: Version` drops its USES of `UL-20261202-x1rd: Record change`, with its definition) and entries 86–89 (the three bounded contexts drop their USES of terms, with their descriptions).

### Task 37: Plan the migration from the store's rows

**Records:** `ADR-20261202-2ay3 §Decision, §Consequences`; `ADR-20261205-w0s5 §Decision, §Consequences` (the edit list); `ADR-20261203-tjg9 §Decision`; `rework.org` (2026-12-02, Q16's placement: `Proposal` and `Invalidated sentence` in the proposal context; `Record change`, `Agent`, `Abandoned` (a record's) and `Recs files` in Record management).

**Files:** Create `service/lib/recs_service/migration.ex`, `service/test/recs_service/migration_plan_test.exs`.

**Step 1: Write the failing tests** (pure; no Relate)

```elixir
defmodule RecsService.MigrationPlanTest do
  use ExUnit.Case, async: true

  alias RecsService.Migration

  @rows %{
    records: [
      %{"id" => "UL-20261015-bbbb", "kind" => "UL"},
      %{"id" => "UL-20261015-aaaa", "kind" => "UL"},
      %{"id" => "ADR-20261015-cccc", "kind" => "ADR"},
      %{"id" => "BC-20261202-rngh", "kind" => "BC", "title" => "Record management"}
    ],
    statuses: [
      %{"id" => "UL-20261015-aaaa", "status" => "Proposed", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Proposed", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-aaaa", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Proposed", "at" => "2026-11-28T00:00:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Accepted", "at" => "2026-11-28T00:30:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Retired", "at" => "2026-11-28T03:00:00.000000000Z", "reason" => "Gone."},
      %{"id" => "BC-20261202-rngh", "status" => "Proposed", "at" => "2026-11-28T00:00:00.000000000Z", "reason" => nil},
      %{"id" => "BC-20261202-rngh", "status" => "Accepted", "at" => "2026-11-28T00:30:00.000000000Z", "reason" => nil}
    ],
    belongs: []
  }

  @grouping [%{"heading" => "Record management", "term" => "UL-20261015-aaaa"}, %{"heading" => "Record management", "term" => "UL-20261015-bbbb"}]
  @titles %{"2026-11-28T00:00:00.000000000Z" => "First", "2026-11-28T01:00:00.000000000Z" => "Two terms", "2026-11-28T03:00:00.000000000Z" => "Retire it"}

  test "records are numbered within each kind in the order of their old identifiers" do
    {:ok, plan} = Migration.plan(@rows, @grouping, @titles, %{})
    assert plan.numbers == %{"UL-20261015-aaaa" => "UL-1", "UL-20261015-bbbb" => "UL-2", "ADR-20261015-cccc" => "ADR-1", "BC-20261202-rngh" => "BC-1"}
  end

  test "each group proposed at one version and accepted whole is a proposal, numbered in the order of its versions; a direct retirement is one too" do
    {:ok, plan} = Migration.plan(@rows, @grouping, @titles, %{})

    assert [
             %{id: "TRF-1", title: "First", made_at: "2026-11-28T00:00:00.000000000Z", agreed_at: "2026-11-28T00:30:00.000000000Z", records: ["ADR-1", "BC-1"], retires: []},
             %{id: "TRF-2", title: "Two terms", records: ["UL-1", "UL-2"]},
             %{id: "TRF-3", title: "Retire it", made_at: "2026-11-28T03:00:00.000000000Z", agreed_at: "2026-11-28T03:00:00.000000000Z", records: [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}]}
           ] = plan.proposals
  end

  test "a group not accepted whole at one version stops the plan" do
    statuses = Enum.map(@rows.statuses, fn
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted"} = s -> %{s | "at" => "2026-11-28T02:30:00.000000000Z"}
      s -> s
    end)

    assert {:stop, [%{problem: :not_accepted_whole, at: "2026-11-28T01:00:00.000000000Z"}]} =
             Migration.plan(%{@rows | statuses: statuses}, @grouping, @titles, %{})
  end

  test "a proposal with no agreed title stops the plan" do
    assert {:stop, [%{problem: :no_title, at: "2026-11-28T03:00:00.000000000Z"}]} =
             Migration.plan(@rows, @grouping, Map.delete(@titles, "2026-11-28T03:00:00.000000000Z"), %{})
  end

  test "each standing term with no bounded context is linked, from the grouping or as placed; sequences end at each kind's count" do
    {:ok, plan} = Migration.plan(@rows, [hd(@grouping)], @titles, %{"UL-20261015-bbbb" => "Record management"})
    assert plan.links == [%{"term" => "UL-1", "bc" => "BC-1"}, %{"term" => "UL-2", "bc" => "BC-1"}]
    assert plan.sequences == %{"ADR" => 1, "BC" => 1, "UL" => 2, "TRF" => 3}
  end

  test "repointing replaces each mapped old identifier and leaves any other" do
    assert "UL-1 and BR-20261202-zz9q" == Migration.repoint("UL-20261015-aaaa and BR-20261202-zz9q", %{"UL-20261015-aaaa" => "UL-1"})
  end

  @edit_rows %{
    records: [%{"id" => "UL-20261015-aaaa", "kind" => "UL"}, %{"id" => "UL-20261015-bbbb", "kind" => "UL"}, %{"id" => "UL-20261015-cccc", "kind" => "UL"}],
    statuses: [
      %{"id" => "UL-20261015-aaaa", "status" => "Accepted", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-aaaa", "status" => "Superseded", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-cccc", "status" => "Accepted", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil}
    ],
    supersedes: [%{"new" => "UL-20261015-bbbb", "old" => "UL-20261015-aaaa"}]
  }
  @edit_numbers %{"UL-20261015-aaaa" => "UL-1", "UL-20261015-bbbb" => "UL-2", "UL-20261015-cccc" => "UL-3"}

  test "an edit-list entry whose record no longer stands is left out, naming the record's standing successors" do
    e = %{"record" => "UL-20261015-aaaa", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-cccc", "sections" => [], "from" => nil}
    assert %{edits: [], left_out: [%{entry: 0, record: "UL-1", status: "Superseded", successors: ["UL-2"]}], retargeted: [], problems: []} =
             Migration.edit_list([e], @edit_rows, @edit_numbers)
  end

  test "an add from a standing record to one superseded since points at its standing successor, renumbered, its text repointed" do
    e = %{"record" => "UL-20261015-cccc", "action" => "add", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil,
          "text" => [%{"old" => "A UL-20261015-aaaa.", "new" => "A UL-20261015-bbbb."}]}
    assert %{edits: [%{"entry" => 0, "record" => "UL-3", "to" => "UL-2", "text" => [%{"old" => "A UL-1.", "new" => "A UL-2."}]}],
             retargeted: [%{entry: 0, record: "UL-3", from: "UL-1", to: "UL-2"}], left_out: [], problems: []} =
             Migration.edit_list([e], @edit_rows, @edit_numbers)
  end

  test "an add that points at a record with no one standing successor stops the plan" do
    rows = %{@edit_rows | supersedes: []}
    e = %{"record" => "UL-20261015-cccc", "action" => "add", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}
    assert %{problems: [%{problem: :no_single_successor, entry: 0, to: "UL-1", successors: []}]} = Migration.edit_list([e], rows, @edit_numbers)
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/migration_plan_test.exs` — Expected: FAIL.

**Step 3: Write the implementation**

```elixir
defmodule RecsService.Migration do
  @dated ~r/\b[A-Z]+-\d{8}-[0-9a-z]{4}\b/

  @placed %{
    "UL-20261128-yyb8" => "Proposal context",
    "UL-20261128-h0vf" => "Record management",
    "UL-20261128-x9mt" => "Record management"
  }

  def placed, do: @placed

  def repoint(text, numbers) when is_binary(text),
    do: Regex.replace(@dated, text, fn old -> Map.get(numbers, old, old) end)

  def repoint(list, numbers) when is_list(list), do: Enum.map(list, &repoint(&1, numbers))
  def repoint(other, _numbers), do: other

  def plan(rows, grouping, titles, placed, edits \\ []) do
    numbers = numbers(rows.records)
    by_record = Enum.group_by(rows.statuses, & &1["id"])
    latest = Map.new(by_record, fn {id, ss} -> {id, List.last(Enum.sort_by(ss, & &1["at"]))["status"]} end)

    {groups, group_problems} = groups(rows.statuses, by_record)
    retirements = for s <- rows.statuses, s["status"] == "Retired", do: s

    entries =
      Enum.map(groups, fn {made, agreed, ids} -> %{made_at: made, agreed_at: agreed, records: Enum.sort(Enum.map(ids, &numbers[&1])), retires: []} end) ++
        Enum.map(retirements, fn s -> %{made_at: s["at"], agreed_at: s["at"], records: [], retires: [%{"id" => numbers[s["id"]], "reason" => s["reason"]}]} end)

    proposals =
      entries
      |> Enum.sort_by(& &1.made_at)
      |> Enum.with_index(1)
      |> Enum.map(fn {e, n} -> Map.merge(e, %{id: "TRF-#{n}", title: titles[e.made_at]}) end)

    title_problems = for p <- proposals, p.title in [nil, ""], do: %{problem: :no_title, at: p.made_at}

    {links, link_problems} = links(rows, grouping, Map.merge(@placed, placed), numbers, latest)

    sequences =
      rows.records
      |> Enum.frequencies_by(& &1["kind"])
      |> Map.put("TRF", length(proposals))

    edit_list = edit_list(edits, rows, numbers)

    case group_problems ++ title_problems ++ link_problems ++ edit_list.problems do
      [] ->
        {:ok, %{numbers: numbers, proposals: proposals, links: links, sequences: sequences,
                edits: edit_list.edits, left_out: edit_list.left_out, retargeted: edit_list.retargeted}}

      problems ->
        {:stop, problems}
    end
  end

  def edit_list(edits, rows, numbers) do
    latest = rows.statuses |> Enum.group_by(& &1["id"]) |> Map.new(fn {id, ss} -> {id, List.last(Enum.sort_by(ss, & &1["at"]))["status"]} end)
    successors = Enum.group_by(Map.get(rows, :supersedes, []), & &1["old"], & &1["new"])

    edits
    |> Enum.with_index()
    |> Enum.flat_map(fn {e, i} -> edit(e, i, &standing(&1, successors, latest), numbers, latest) end)
    |> Enum.reduce(%{edits: [], left_out: [], retargeted: [], problems: []}, fn {key, x}, acc -> Map.update!(acc, key, &(&1 ++ [x])) end)
  end

  defp edit(e, i, standing, numbers, latest) do
    cond do
      not Map.has_key?(numbers, e["record"]) or (e["to"] != nil and not Map.has_key?(numbers, e["to"])) ->
        [problems: %{problem: :unknown_record, entry: i}]

      latest[e["record"]] != "Accepted" ->
        [left_out: %{entry: i, record: numbers[e["record"]], status: latest[e["record"]], successors: Enum.map(standing.(e["record"]), &numbers[&1])}]

      e["action"] == "add" and latest[e["to"]] != "Accepted" ->
        case standing.(e["to"]) do
          [to] -> [retargeted: %{entry: i, record: numbers[e["record"]], from: numbers[e["to"]], to: numbers[to]}, edits: renumber(%{e | "to" => to}, i, numbers)]
          many -> [problems: %{problem: :no_single_successor, entry: i, to: numbers[e["to"]], successors: Enum.map(many, &numbers[&1])}]
        end

      true ->
        [edits: renumber(e, i, numbers)]
    end
  end

  defp standing(id, successors, latest) do
    case latest[id] do
      "Accepted" -> [id]
      "Superseded" -> successors |> Map.get(id, []) |> Enum.flat_map(&standing(&1, successors, latest)) |> Enum.uniq()
      _ -> []
    end
  end

  defp renumber(e, i, numbers) do
    e
    |> Map.put("entry", i)
    |> Map.update!("record", &numbers[&1])
    |> Map.update("to", nil, &(&1 && numbers[&1]))
    |> Map.update("text", [], fn ts -> Enum.map(ts, &%{"old" => repoint(&1["old"], numbers), "new" => repoint(&1["new"], numbers)}) end)
  end

  defp numbers(records) do
    records
    |> Enum.group_by(& &1["kind"])
    |> Enum.flat_map(fn {kind, rs} ->
      rs |> Enum.map(& &1["id"]) |> Enum.sort() |> Enum.with_index(1) |> Enum.map(fn {old, n} -> {old, "#{kind}-#{n}"} end)
    end)
    |> Map.new()
  end

  defp groups(statuses, by_record) do
    statuses
    |> Enum.filter(&(&1["status"] == "Proposed"))
    |> Enum.group_by(& &1["at"], & &1["id"])
    |> Enum.map(fn {made, ids} ->
      agreed = ids |> Enum.map(fn id -> Enum.find(by_record[id], &(&1["status"] == "Accepted")) end) |> Enum.map(&(&1 && &1["at"])) |> Enum.uniq()

      case agreed do
        [at] when is_binary(at) -> {:ok, {made, at, ids}}
        _ -> {:error, %{problem: :not_accepted_whole, at: made}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, g}, {gs, ps} -> {[g | gs], ps}
      {:error, p}, {gs, ps} -> {gs, [p | ps]}
    end)
  end

  defp links(rows, grouping, placed, numbers, latest) do
    linked = MapSet.new(rows.belongs, & &1["term"])
    bc_by_title = for r <- rows.records, r["kind"] == "BC", latest[r["id"]] == "Accepted", into: %{}, do: {r["title"], r["id"]}
    heading = Map.new(grouping, &{&1["term"], &1["heading"]}) |> Map.merge(placed)

    rows.records
    |> Enum.filter(&(&1["kind"] == "UL" and latest[&1["id"]] == "Accepted" and &1["id"] not in linked))
    |> Enum.sort_by(& &1["id"])
    |> Enum.map(fn t ->
      case bc_by_title[heading[t["id"]]] do
        nil -> {:error, %{problem: :no_bounded_context, term: t["id"]}}
        bc -> {:ok, %{"term" => numbers[t["id"]], "bc" => numbers[bc]}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, l}, {ls, ps} -> {ls ++ [l], ps}
      {:error, p}, {ls, ps} -> {ls, ps ++ [p]}
    end)
  end
end
```

(The test's records carry `"title"` only where a bounded context needs one; `read/1` in Task 38 gives every record its title.) Citation lines: `ADR-20261202-2ay3 §Decision` above `plan/5`; `ADR-20261202-2ay3 §Consequences` above `numbers/1`; `ADR-20261205-w0s5 §Decision, §Consequences` above `edit_list/3`.

`edit_list/3` reads the store's rows, not a list of the entries the two later proposals carry: an entry is left out where its record no longer stands, whatever superseded it, and an add is pointed at a successor only where its record stands and the record it adds an edge to does not. Every identifier in an entry, its texts included, is renumbered, since the migration applies the list after it repoints the records' text.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 234 tests, 0 failures (171 + 54 of Part 5b + 9).

**Step 5: Commit**

```bash
git add service/lib/recs_service/migration.ex service/test/recs_service/migration_plan_test.exs
git commit -F - <<'EOF'
Plan the migration from the store's records and statuses

ADR-20261202-2ay3: Migrate the records once. Records numbered within
each kind in the order of their old identifiers; each past proposal
and the direct retirement numbered TRF in the order of their
versions; each standing term linked as docs/ grouped it or as the
record keeper placed it.

ADR-20261205-w0s5: the edit list is planned from the store's rows:
an entry whose record no longer stands is left out, and an add that
points at a superseded record points at its one standing successor.
EOF
```

### Task 38: Write the migration in one transaction

**Records:** `ADR-20261202-2ay3 §Decision, §Consequences` (in place; versions outside the clock node; no status change of a record written; the clock node stays where it was; the old identifier kept); `ADR-20261205-w0s5 §Decision, §Consequences` (each edge the edit list names dropped or written, in place, with the text that changes with it; a feature's and a user workflow's left as they are); `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to` and `BR-20261203-6c5x: No chain of edges leads back to the record it starts from` (what the store holds after it, but for the features and user workflows).

**Files:** Modify `service/lib/recs_service/migration.ex`; create `service/test/recs_service/migration_run_test.exs`.

**Step 1: Write the failing tests** — seed a dated store with raw Cypher (the writer refuses dated identifiers now):

```elixir
defmodule RecsService.MigrationRunTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Migration, Reads}

  defp seed!(c) do
    rows!(c, """
    CREATE (bc:Record:BC {id: 'BC-20261202-rngh', kind: 'BC', title: 'Record management', text: 'The bounded context of record changes.', recorded_at: datetime('2026-11-28T00:00:00.000000000Z')})
    CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T00:00:00.000000000Z')})
    CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T00:30:00.000000000Z')})
    CREATE (t:Record:UL {id: 'UL-20261015-aaaa', kind: 'UL', title: 'Term', text: 'A word.', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    CREATE (a:Record:ADR {id: 'ADR-20261015-cccc', kind: 'ADR', title: 'Old', text: 'Uses UL-20261015-aaaa, not BR-20261202-zz9q.', used_by: 'UL-20261015-aaaa §1', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime('2026-11-28T03:00:00.000000000Z'), reason: 'Gone.'})
    CREATE (a)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: 'Context', text: 'See UL-20261015-aaaa.', order: 0})
    CREATE (a)-[:USES {sections: []}]->(t)
    """)
  end

  @titles %{"2026-11-28T00:00:00.000000000Z" => "Name Record management", "2026-11-28T01:00:00.000000000Z" => "Define a term", "2026-11-28T03:00:00.000000000Z" => "Retire the old decision"}
  @grouping [%{"heading" => "Record management", "term" => "UL-20261015-aaaa"}]

  defp migrate!(c) do
    rows = Migration.read(c)
    {:ok, plan} = Migration.plan(rows, @grouping, @titles, %{})
    Migration.run(c, plan)
  end

  test "every record is renumbered in place, its old identifier kept, its text, parts and fields repointed", %{conn: c} do
    seed!(c)
    assert {:ok, _counts} = migrate!(c)
    assert {:ok, %{record: r, parts: [p]}} = Reads.show(c, "ADR-1")
    assert r["former_id"] == "ADR-20261015-cccc"
    assert r["text"] == "Uses UL-1, not BR-20261202-zz9q."
    assert r["used_by"] == "UL-1 §1"
    assert p["text"] == "See UL-1."
  end

  test "each past proposal is a node at its own versions, outside the clock", %{conn: c} do
    seed!(c)
    [%{"last" => clock}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
    {:ok, _} = migrate!(c)
    assert {:ok, %{"title" => "Define a term", "status" => "Accepted", "recorded_at" => "2026-11-28T01:00:00.000000000Z", "records" => [%{"id" => "ADR-1"}, %{"id" => "UL-1"}]}} = Reads.proposal(c, "TRF-2")
    assert {:ok, %{"retires" => [%{"id" => "ADR-1", "reason" => "Gone."}], "history" => [%{"at" => "2026-11-28T03:00:00.000000000Z"}]}} = Reads.proposal(c, "TRF-3")
    assert [%{"last" => ^clock}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
  end

  test "every standing term belongs to its bounded context, and the sequences go on from the last number", %{conn: c, writer: w} do
    seed!(c)
    {:ok, _} = migrate!(c)
    assert [%{"bc" => "BC-1"}] = rows!(c, "MATCH (:Record {id: 'UL-1'})-[:BELONGS_TO]->(b) RETURN b.id AS bc")
    assert {:ok, %{proposal: "TRF-4", ids: %{"?n" => "UL-2"}}} = propose(w, draft("UL", "?n", %{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}))
  end

  test "a store that already has a proposal or a sequence is not migrated again", %{conn: c} do
    seed!(c)
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{})
    {:ok, _} = Migration.run(c, plan)
    assert {:stop, :already_migrated} = Migration.run(c, plan)
  end

  test "the edit list is applied in place, after the renumbering; an entry whose record no longer stands is left out", %{conn: c} do
    seed!(c)
    rows!(c, """
    MATCH (bc:Record {id: 'BC-20261202-rngh'}), (t:Record {id: 'UL-20261015-aaaa'})
    CREATE (bc)-[:USES {sections: []}]->(t)
    CREATE (u:Record:UL {id: 'UL-20261015-dddd', kind: 'UL', title: 'Word', text: 'A unit of speech.', used_by: 'UL-20261015-aaaa', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (u)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (u)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    """)

    edits = [
      %{"record" => "BC-20261202-rngh", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil,
        "text" => [%{"old" => "The bounded context of record changes.", "new" => "Keeps what a project has decided written down."}]},
      %{"record" => "UL-20261015-aaaa", "action" => "add", "rel" => "USES", "to" => "UL-20261015-dddd", "sections" => [], "from" => nil},
      %{"record" => "UL-20261015-dddd", "action" => "remove-field", "field" => "used_by"},
      %{"record" => "ADR-20261015-cccc", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}
    ]

    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{"UL-20261015-dddd" => "Record management"}, edits)
    assert [%{entry: 3, record: "ADR-1", status: "Retired"}] = plan.left_out
    assert {:ok, _} = Migration.run(c, plan)
    assert [] = rows!(c, "MATCH (:Record {id: 'BC-1'})-[e:USES]->() RETURN type(e) AS t")
    assert [%{"text" => "Keeps what a project has decided written down."}] = rows!(c, "MATCH (b:Record {id: 'BC-1'}) RETURN b.text AS text")
    assert [%{"t" => "UL-2"}] = rows!(c, "MATCH (:Record {id: 'UL-1'})-[:USES]->(t) RETURN t.id AS t")
    assert [%{"f" => nil}] = rows!(c, "MATCH (u:Record {id: 'UL-2'}) RETURN u.used_by AS f")
    assert [%{"n" => 1}] = rows!(c, "MATCH (:Record {id: 'ADR-1'})-[e:USES]->() RETURN count(e) AS n")
  end

  test "an edit-list entry naming an edge that does not stand stops the migration, and nothing is written", %{conn: c} do
    seed!(c)
    edits = [%{"record" => "BC-20261202-rngh", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}]
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{}, edits)
    assert {:stop, {:edit_list, 0, :edge_not_found}} = Migration.run(c, plan)
    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Proposal) RETURN count(p) AS n")
    assert [%{"id" => "BC-20261202-rngh"}] = rows!(c, "MATCH (b:Record:BC) RETURN b.id AS id")
  end
end
```

(`run/2` refuses before it writes anything, whatever plan it is given.)

**Step 2:** Run the file — Expected: FAIL.

**Step 3: Write the implementation** (in `RecsService.Migration`)

```elixir
  alias RecsService.{Relate, Stamp}

  def read(conn) do
    q = fn cypher -> {:ok, rows} = Relate.query(conn, cypher); rows end

    %{
      records: q.("MATCH (r:Record) RETURN r.id AS id, r.kind AS kind, r.title AS title ORDER BY id"),
      statuses:
        q.("MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) RETURN r.id AS id, s.status AS status, toString(s.at) AS at, s.reason AS reason ORDER BY s.at")
        |> Enum.map(&Map.update!(&1, "at", fn at -> Stamp.nine(at) end)),
      belongs: q.("MATCH (t:Record)-[:BELONGS_TO]->(b:Record) RETURN t.id AS term, b.id AS bc"),
      supersedes: q.("MATCH (n:Record)-[:SUPERSEDES]->(o:Record) RETURN n.id AS new, o.id AS old")
    }
  end

  def run(conn, plan) do
    Relate.transaction(conn, fn tx ->
      [%{"n" => n}] = Relate.query!(tx, "MATCH (x) WHERE x:Proposal OR x:Sequence RETURN count(x) AS n")
      if n > 0, do: Relate.rollback(tx, :already_migrated)

      [%{"last" => clock}] = Relate.query!(tx, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last")
      pairs = Enum.map(plan.numbers, fn {old, new} -> %{"old" => old, "new" => new} end)

      Relate.query!(tx, "UNWIND $pairs AS x MATCH (r:Record {id: x.old}) SET r.id = x.new, r.former_id = x.old", %{pairs: pairs})
      repoint_records(tx, plan.numbers)
      repoint_parts(tx, plan.numbers)
      repoint_reasons(tx, plan.numbers)
      apply_edits(tx, plan.edits)

      Relate.query!(tx, """
      UNWIND $ps AS p
      CREATE (n:Proposal {id: p.id, title: p.title, recorded_at: datetime(p.made_at)})
      CREATE (n)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime(p.agreed_at)})
      """, %{ps: Enum.map(plan.proposals, &Map.take(&1, [:id, :title, :made_at, :agreed_at]))})

      Relate.query!(tx, """
      UNWIND $ps AS p
      UNWIND p.records AS rid
      MATCH (n:Proposal {id: p.id}), (r:Record {id: rid})
      CREATE (n)-[:PROPOSES]->(r)
      """, %{ps: Enum.map(plan.proposals, &Map.take(&1, [:id, :records]))})

      Relate.query!(tx, """
      UNWIND $ps AS p
      UNWIND p.retires AS x
      MATCH (n:Proposal {id: p.id}), (r:Record {id: x.id})
      CREATE (n)-[:RETIRES {reason: x.reason}]->(r)
      """, %{ps: Enum.map(plan.proposals, &Map.take(&1, [:id, :retires]))})

      Relate.query!(tx, """
      UNWIND $links AS l
      MATCH (t:Record {id: l.term}), (b:Record {id: l.bc})
      CREATE (t)-[:BELONGS_TO {sections: []}]->(b)
      """, %{links: plan.links})

      Relate.query!(tx, "UNWIND $s AS s CREATE (:Sequence {prefix: s.prefix, last: s.last})",
        %{s: Enum.map(plan.sequences, fn {k, v} -> %{"prefix" => k, "last" => v} end)})

      case problems_after(tx, plan, clock) do
        [] -> counts(tx)
        problems -> Relate.rollback(tx, {:after, problems})
      end
    end)
    |> case do
      {:ok, counts} -> {:ok, counts}
      {:error, :already_migrated} -> {:stop, :already_migrated}
      {:error, other} -> {:stop, other}
    end
  end
```

`repoint_records/2` reads every record's properties (`MATCH (r:Record) RETURN r.id AS id, properties(r) AS props`), computes `repoint/2` over every string or list-of-strings property except `id` and `former_id`, and writes back only the changed ones with `MATCH (r:Record {id: $id}) SET r += $changed`. `repoint_parts/2` does the same for each part (`MATCH (r:Record)-[:HAS_PART]->(p:Part) RETURN r.id AS id, p.kind AS kind, p.key AS key, p.order AS ord, p.text AS text`, written back by `MATCH (:Record {id: $id})-[:HAS_PART]->(p:Part {kind: $kind, key: $key, order: $ord}) SET p.text = $text`). `repoint_reasons/2` does it for each status change reason (`MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.reason IS NOT NULL RETURN r.id AS id, toString(s.at) AS at, s.reason AS reason`, written back by `MATCH (:Record {id: $id})-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.at = datetime($at) SET s.reason = $reason`, matching on the new identifier, since the renumbering runs first).

`apply_edits/2` applies each entry of `plan.edits` in the list's order, after the repointing, so every identifier in it is already the new one. An entry that does not apply exactly rolls the transaction back with `{:edit_list, entry, reason}`, and nothing is written:
- `drop`: the one edge of type `rel` from the record (or from its part of key `from`) to `to` whose `sections` equal the entry's is deleted: `MATCH (r:Record {id: $record})-[:HAS_PART*0..1]->(src)-[e]->(:Record {id: $to}) WHERE type(e) = $rel AND coalesce(e.sections, []) = $sections AND ((src:Part AND src.key = $from) OR (src = r AND $from IS NULL))`; no such edge, or more than one, is `:edge_not_found`.
- `add`: an edge of type `rel` with `sections` is written from the record, or from its part of key `from`, to `to`, the type checked against `CITES`, `USES`, `CALLS`, `IMPORTS`, `BELONGS_TO` before it is written into the statement, as the writer writes an edge; a missing part is `:part_not_found`.
- `remove-field`: the record's property `field` is removed, the name checked against `^[a-z_]+$` before it is written into the statement; a record without it is `:field_not_found`.
- `text`, on any entry: each `old` must occur exactly once in the record's text, else `:text_not_found_once`; it is replaced by `new` there and in each of the record's parts whose text holds it.

`problems_after/3` returns a problem for each of:
- a record whose `id` still matches the dated form;
- a record with no incoming `PROPOSES`, or more than one;
- a standing term with no `BELONGS_TO`, or more than one;
- a record or part text still holding an old identifier the plan maps;
- the clock's `last` other than before;
- an edge of a standing record other than a feature or a user workflow to a category its category does not point to (the table of Task 23, held in `RecsService.Migration` as a map of each kind to the kinds it points to);
- a loop among standing records that holds a record other than a feature or a user workflow, found over the standing records' edges (`MATCH (a:Record)-[:HAS_PART*0..1]->()-[e:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(b:Record)`, both standing) with `:digraph` and `:digraph_utils.cyclic_strong_components/1`.

`counts/1` returns the counts Task 41 checks: records by kind, proposals, `PROPOSES`, `RETIRES`, `BELONGS_TO`, sequences, the edit-list entries applied, and the edges and loops the features and user workflows keep that break the two rules.

Citation lines: `ADR-20261202-2ay3 §Decision` above `run/2`; `ADR-20261202-2ay3 §Consequences` above `problems_after/3`; `ADR-20261205-w0s5 §Decision` above `apply_edits/2`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to` above the table; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from` above the loop check.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 240 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/migration.ex service/test/recs_service/migration_run_test.exs
git commit -F - <<'EOF'
Write the migration in one transaction, checked before it commits

ADR-20261202-2ay3: Migrate the records once: renumber each record in
place, and write a node for each past proposal at its own versions.
The clock node stays where it was, no record's status changes, every
standing term is linked, and a store already migrated is refused.

ADR-20261205-w0s5: the edit list is applied in place in the same
transaction, entry by entry, each exactly or not at all; afterwards
only features and user workflows keep edges that break
BR-20261203-5ybq or BR-20261203-6c5x.
EOF
```

### Task 39: mix recs.migrate, the pairs file and the candidate titles

**Records:** `ADR-20261202-2ay3 §Consequences` (the pairs of old and new identifiers are written to a file, so that a sweep outside the records reads them without the service); `ADR-20261205-w0s5 §Consequences` (the edit list the migration reads, as it reads the titles of the past proposals).

**Files:** Create `service/lib/mix/tasks/recs.migrate.ex`, `service/test/mix/tasks/recs.migrate_test.exs`.

The task:

```
mix recs.migrate --store PATH --docs DOCS_DIR --draft-titles OUT
mix recs.migrate --store PATH --docs DOCS_DIR --titles TITLES --edits EDITS --pairs OUT
```

- It starts its own `relate serve` on `--store` (as the removed `recs.load_org` did: `RecsService.RelateProcess.start_link`, a free port, `RecsService.Relate` and `RecsService.Schema.ensure`). A store a running service holds refuses it with `storage locked`; the task names that and stops.
- It refuses a store inside the repository, and a store that does not exist.
- The grouping is read from `DOCS_DIR/ubiquitous-language.org`: each `* HEADING` line, then each `- UL-… ::` line under it gives `%{"heading" => HEADING, "term" => ID}`.
- `--draft-titles OUT` writes a TSV, one line per proposal the plan finds, `version<TAB>candidate title<TAB>record names`: the candidate is the record's title for a group of one record, `Retire ` and the record's title for a retirement, and empty for a group of several; it writes nothing to the store. (It plans with an empty titles map and reports `:no_title` problems as the lines to fill, not as a stop.)
- `--titles TITLES` reads that TSV back (first two columns); `--pairs OUT` writes `old<TAB>new`, one pair to a line, sorted by old, after the migration commits. The pairs file is written only on success.
- `--edits EDITS` reads the edit list (JSON, a list of entries, with `JSON.decode!/1`); the migration takes it whole, and `--draft-titles` ignores it. Before it migrates, the task prints one line for each entry the plan leaves out, `left out <entry> <record> <action> <rel> <to>: <status>, carried by <successors>`, and one for each add it points at a successor, `retargeted <entry> <record> add <rel> <old to> → <new to>`, every identifier the new one, then `applying <n> entries`. A plan that stops on the edit list prints each problem with its entry and writes nothing.
- It prints the counts `Migration.run/2` returns.

**Step 1: Write the failing tests** — `recs.migrate_test.exs`: a store inside the repository is refused; `--draft-titles` on a seeded throwaway store (Task 38's seed, written through a `relate serve` the test starts and stops) writes three lines (the bounded context's proposal, the two-record proposal with an empty candidate, the retirement) and leaves the store with no `Proposal`; `--titles`, `--edits` and `--pairs` migrate it with an edit list of one entry on the seed's retired decision, print that entry as left out, and write three pairs (the seed's bounded context, term and decision).

**Step 2:** Run — Expected: FAIL.

**Step 3:** Write the task as above.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 243 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/mix/tasks/recs.migrate.ex service/test/mix/tasks/recs.migrate_test.exs
git commit -F - <<'EOF'
Run the migration from mix, with its titles and its pairs file

ADR-20261202-2ay3: Migrate the records once. The task drafts
candidate titles for the record keeper, migrates a stopped store
once, and writes the pairs of old and new identifiers for the sweeps
outside the records.

ADR-20261205-w0s5: the task reads the edit list and prints each entry
it leaves out or points at a successor before it migrates.
EOF
```

### Task 59: Rewrite a citation in a record's text as an edge in double brackets (lands after Task 39)

**Records:** `ADR-20261205-w0s5 §Decision, §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` (each citation in the records' text rewritten as an edge in double brackets that holds no record name; read as of a point before the migration, a record shows its repointed text, and its text as it held the old identifiers and record names is not kept); `ADR-20261205-fpbt §Decision: A record's text cites each of its edges without the record name of the record it names`; `IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets` (the `cited` grammar); `IO-20261203-tjhx: A block is read whole, from its begin line to its end line` (no edge inside a block).

Measured on the standing store on 2026-12-05 (367 records): outside blocks, 588 places in the text of 132 records name, by an old identifier, a record the record has an edge to (90 in 27 standing records, 498 in 105 withdrawn ones); 163 places name a record it has no edge to (Task 61); 41 places inside a block (Lean imports) name a record, which renumbering alone changes. The forms they are written in: a record name in backticks, `` `ID: Title` `` or `` `ID §S, §S: Title` ``, its title often wrapped over lines; an org link, `[[./path.org][ID: Title]]` or `[[./path.org][ID §S: Title]]`; an identifier in backticks alone; and a bare identifier, once followed by ` §S`.

**Files:** Modify `service/lib/recs_service/migration.ex`, `service/test/recs_service/migration_plan_test.exs`.

`Migration.cite_as_edges(text, edges, numbers)` takes a record's text, the old identifiers of the records it has an edge to (of any kind, the supersede edge included), and the plan's numbers, and returns `{text, rewritten, left}`: the text with each place that names one of those records rewritten, the count rewritten, and each place left (an old identifier of a record it has no edge to, outside a block, with its offset).

**Step 1: Write the failing tests** (append; pure)

```elixir
  @numbers %{"UC-20261205-h9yd" => "UC-7", "BR-20261203-8rrx" => "BR-3", "ADR-20261205-fpbt" => "ADR-12"}
  defp cite(text, edges \\ ["UC-20261205-h9yd", "BR-20261203-8rrx", "ADR-20261205-fpbt"]), do: Migration.cite_as_edges(text, edges, @numbers)

  test "a record name in backticks becomes the edge, with its sections and no title" do
    assert {"- 5a1: [[BR-3]]; [[UC-7 §5, §6]]\n", 2, []} =
             cite("- 5a1: `BR-20261203-8rrx: A successor replaces only a standing record`; `UC-20261205-h9yd §5, §6: Agree to a proposal`\n")
  end

  test "a record name wrapped over two lines is one citation" do
    assert {"as [[ADR-12]] found.", 1, []} = cite("as `ADR-20261205-fpbt: A record refers to another\nrecord by an org link to its file` found.")
  end

  test "an org link becomes the edge" do
    assert {"as [[ADR-12]] says", 1, []} = cite("as [[./adr-x.org][ADR-20261205-fpbt: A record's text cites each of its edges without the record name of the record it names]] says")
  end

  test "a bare identifier, and one in backticks alone, become the edge" do
    assert {"as [[UC-7 §2b]] gives; [[BR-3]]", 2, []} = cite("as UC-20261205-h9yd §2b gives; `BR-20261203-8rrx`")
  end

  test "a place inside a block is left to renumbering" do
    text = "#+begin_src lean\nimport «BR-20261203-8rrx»\n#+end_src\n"
    assert {^text, 0, []} = cite(text)
  end

  test "a place naming a record the record has no edge to is left, and listed" do
    assert {"as IO-20261203-ptjt gives", 0, [%{id: "IO-20261203-ptjt", offset: 3}]} = cite("as IO-20261203-ptjt gives")
  end

  test "a text that names no record is unchanged" do
    assert {"Nothing cited.", 0, []} = cite("Nothing cited.")
  end
```

**Step 2:** Run the file — Expected: FAIL (`cite_as_edges/3` undefined).

**Step 3:** Write `cite_as_edges/3`: skip block spans (as `EdgeMoves.rewrite/3` does, Task 47); match, longest first, an org link whose description begins with an old identifier, a backticked record name (backtick, identifier, optional ` §S(, §S)*`, `: `, title up to the closing backtick, across lines), a backticked identifier with optional sections, and a bare identifier with an optional ` §S` that is a part key (letters, digits, `.`); for an identifier in `edges`, write `[[` its number, then ` §` and the sections joined by `, §`, `]]`; for any other, leave the place and list it.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 250 tests, 0 failures.

**Step 5: Commit** — subject "Rewrite a citation as an edge in double brackets", body citing `ADR-20261205-w0s5 §Decision`.

### Task 60: The migration rewrites every record's citations as edges in double brackets (lands after Task 59)

**Records:** `ADR-20261205-w0s5 §Decision, §Consequences`; `ADR-20261205-fpbt §Decision`.

**Files:** Modify `service/lib/recs_service/migration.ex`, `service/lib/mix/tasks/recs.migrate.ex`, `service/test/recs_service/migration_run_test.exs`, `service/test/mix/tasks/recs.migrate_test.exs`.

**Step 1: Write the failing tests**

- `migration_run_test.exs`, on Task 38's seed grown by a record whose text cites the seed's term as `` `UL-20261015-aaaa: Term` `` with a `USES` edge to it, and whose part's text does too:
  - "each citation is rewritten as an edge in double brackets, in the text and in its parts": its text and its part's text hold `[[UL-n]]`, the term's new identifier;
  - "read as of a point before the migration, the record shows the rewritten text": `Reads.show(c, id, as_of: <a version before the migration>)` gives `[[UL-n]]`;
  - "the counts give the citations rewritten and the places left": `Migration.run/2` returns `cited_as_edges: 2` (the text and the part) and `left: 0`.
- `recs.migrate_test.exs`: the task prints `cited as edges <n>` and `left <n>`, and one line per place left, `left <record> <old identifier>`, every identifier the new one where it has one.

**Step 2:** Run both files — Expected: FAIL.

**Step 3:** In `Migration.run`, after renumbering and before the moves of Task 57, for every record (withdrawn ones too: `ADR-20261205-w0s5 §Consequences`), pass its text, each part's text and each field's text through `cite_as_edges/3` with the old identifiers of every record it has an edge to (from the rows the plan read, before renumbering), write the results in place, and sum the counts. A place left is left as renumbering wrote it, until Task 61.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 254 tests, 0 failures.

**Step 5: Commit** — subject "Rewrite every record's citations as edges in the migration", body citing `ADR-20261205-w0s5 §Decision`.

**In Task 41's dry run:** expected `cited as edges` near 588 places of the text, more with the parts and fields (measured on 2026-12-05; the foreman re-measures on the clone), and the `left` lines of Task 61. A read of a standing record shows `[[…]]` where it cited a record by name: `$R show <new of UC-20261205-h9yd>` gives `[[BR-…]]` under "Business rules".

### Task 61: A place in a standing record's text that names a record it has no edge to gets an edge to the successor that stands (lands after Task 60)

**Records:** `ADR-20261205-w0s5 §Decision`; `ADR-20261205-fpbt §Decision, §Consequences`; `ADR-20261205-rpn5 §Decision, §Consequences` (an edge moves to the one successor, to the sections that carry what the record rests on; two or more successors, or a successor of a category the record's category does not point to, are not moved); `BR-20261205-712e §1, §2: An updated edge goes to the successor and sections that carry what its record rests on`; `rework.org`, line 60, the record keeper's answer of 2026-12-05 (commit 3cc3c1b): "Where the migration finds a place in a standing record's text that names a record it has no edge to, it writes the edge to the successor that stands, as if the edge had been there and moved, the agent asking the record keeper where a split or a successor that no longer carries what the record rested on leaves it unclear; a made-up identifier stays as text".

Measured on the standing store on 2026-12-05, outside blocks: 54 such places in 10 standing records. For 33, each record the place names leads, one successor at each step, to one standing record (`IO-20261205-1dbe` names `DD-20261203-v66m`, whose successor that stands is `DD-20261205-4a3p`; `IO-20261205-825k` names `IO-20261203-ptjt`, whose successor that stands is `IO-20261205-5j1p`; and so on). For 18, all in `F-20261028-1mkt` naming `F-20261027-v2mt`, the chain splits. The other 3, `BR-20261202-zz9q` in `BR-20261203-fkvg: No citation joins a missing record or section`, name no record. Withdrawn records hold 109 more places; the answer says nothing of them, so they stay as Task 60 leaves them, unchanged and listed ("Also open").

Whether a successor carries what the record rested on, and at which sections, is the agent's judgement (`UC-20261205-wa17 §8: Find what a proposal changes`), never the migration's: the migration proposes, the agent vets each place into a resolutions file, the foreman brings each unclear place to the record keeper, and the migration writes only what the file says.

**Files:** Modify `service/lib/recs_service/migration.ex`, `service/lib/mix/tasks/recs.migrate.ex`, `service/test/recs_service/migration_plan_test.exs`, `service/test/recs_service/migration_run_test.exs`, `service/test/mix/tasks/recs.migrate_test.exs`.

`Migration.unedged(places, rows, numbers)` takes the places `cite_as_edges/3` left (Task 59), each with its record, and gives each one of:
- `{:edge, successor}` — the record is standing; the record the place names leads, one successor at each step, to one standing record (itself if it stands), of a category the record's category points to (the table of Task 38). Its new identifier;
- `{:ask, reason}` — the record is standing; the chain splits (`"two or more successors"`), ends in a retired record (`"retired"`), or reaches a category the record's category does not point to (`"category"`);
- `:text` — the identifier names no record;
- `:left` — the record is withdrawn.

The resolutions file (JSON, a list) gives, for each standing place the agent has vetted, `{"record", "id", "offset", "successor", "sections"}` in the old identifiers: the record, the identifier named, its offset in the text, the successor that stands the agent found carrying what the record rested on, and its sections (`[]`, the whole record).

**Step 1: Write the failing tests**

`migration_plan_test.exs` (pure), with `@rows` grown by `IO-20261203-pppp` superseded by `IO-20261204-gggg`, superseded in turn by the standing `IO-20261205-jjjj`; `ADR-20261015-dddd` superseded by both `ADR-20261128-eeee` and `ADR-20261128-hhhh`; and the standing `IO-20261205-kkkk`:

```elixir
  test "a standing record's place leads, one successor at a step, to the successor that stands" do
    assert [{:edge, "IO-3"}] = Migration.unedged([%{record: "IO-20261205-kkkk", id: "IO-20261203-pppp", offset: 3}], @rows, @numbers)
  end

  test "a chain that splits is asked about" do
    assert [{:ask, "two or more successors"}] = Migration.unedged([%{record: "IO-20261205-kkkk", id: "ADR-20261015-dddd", offset: 3}], @rows, @numbers)
  end

  test "a successor of a category the record's category does not point to is asked about" do
    assert [{:ask, "category"}] = Migration.unedged([%{record: "IO-20261205-kkkk", id: "UC-20261015-aaaa", offset: 3}], @rows, @numbers)
  end

  test "a made-up identifier stays as text" do
    assert [:text] = Migration.unedged([%{record: "IO-20261205-kkkk", id: "BR-20261202-zz9q", offset: 3}], @rows, @numbers)
  end

  test "a withdrawn record's place is left" do
    assert [:left] = Migration.unedged([%{record: "IO-20261203-pppp", id: "IO-20261204-gggg", offset: 3}], @rows, @numbers)
  end
```

(`@numbers` maps the grown rows' identifiers; `IO-20261205-jjjj` is `IO-3`; the use case `UC-20261015-aaaa` stands and an I/O record does not point to a use case, by Task 38's table.)

`migration_run_test.exs`, on Task 38's seed grown by a standing record whose step 2 reads "as IO-20261203-pppp gives it", with no edge to it, and the chain above:

```elixir
  test "a vetted place is written as the edge to the successor that stands, from the part that holds it", %{conn: c} do
    resolutions = [%{"record" => "UC-20261015-rrrr", "id" => "IO-20261203-pppp", "offset" => 6, "successor" => "IO-20261205-jjjj", "sections" => []}]
    {:ok, _} = Migration.run(c, plan_with(resolutions))
    assert {:ok, %{record: %{"text" => "2. as [[IO-3]] gives it\n"}}} = Reads.show(c, "UC-1")
    assert [%{"to" => "IO-3", "rel" => "CITES", "from" => "2"}] = Reads.cites(c, "UC-1")
  end

  test "a standing record's place with no resolution stops the migration, and nothing is written", %{conn: c} do
    assert {:error, [%{unresolved: %{record: "UC-20261015-rrrr", id: "IO-20261203-pppp"}}]} = Migration.run(c, plan_with([]))
    assert [] = rows!(c, "MATCH (p:Proposal) RETURN p", %{})
  end
```

(`plan_with/1` builds the run's plan from the grown seed with those resolutions, as Task 38's tests build theirs.)

`recs.migrate_test.exs`: `--draft-unedged OUT` writes, for each standing place, one line `edge <record> <old id> <new successor>`, `ask <record> <old id>: <reason>` or `text <record> <old id>`, every identifier the new one, and writes nothing to the store; `--unedged FILE` migrates the grown seed and prints `unedged edges <n>`.

**Step 2:** Run the three files — Expected: FAIL.

**Step 3:** Write `unedged/3` as above. In `Migration.run`, after Task 60's rewrite and before the moves of Task 57: every standing place `{:edge, _}` or `{:ask, _}` needs a resolution of the same record, identifier and offset, or the run stops listing each unresolved place and writes nothing; for each resolution, rewrite the place as `[[` the new successor and its sections `]]` (Task 59's form, the old record name dropped with it) and write a `CITES` edge with those sections, from the part whose span holds the place (Task 47's spans), or from the record where none does; a `:text` place and a `:left` place stay as they are, and are counted. `recs.migrate` takes `--draft-unedged OUT` and `--unedged FILE` and prints `unedged edges <n>`, `unedged text <n>`, `unedged left <n>`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 262 tests, 0 failures.

**Step 5: Commit** — subject "Give a standing record's unedged citation an edge", body citing `ADR-20261205-w0s5 §Decision` and the record keeper's answer of 2026-12-05 in `rework.org`.

**Before Task 41 (foreman):** run `--draft-unedged` on the clone; an agent vets each `edge` line (whether that successor carries what the record rested on, and at which sections, `UC-20261205-wa17 §8`), moves to `ask` any it cannot tell, and writes `rework-material/migration/unedged.json`; the foreman brings every `ask` line to the record keeper (measured on 2026-12-05: the 18 places of `F-20261028-1mkt` naming `F-20261027-v2mt`, which splits, and any the category check or the agent adds) and writes each answer into the file. Nothing is guessed: a place left without a resolution stops the migration. Task 41 and Task 42 add `--unedged ../rework-material/migration/unedged.json`.

### Task 57: The migration moves the edges a past proposal moved, at the version that accepted it (lands after Task 60)

**Records:** `ADR-20261205-w0s5 §Decision, §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` (each past proposal at its original versions, outside the clock node); `ADR-20261205-rpn5 §Decision` (each edge moved as the proposal holds it, at the version that accepts it); `ADR-20261205-70qm §Decision`; `DD-20261205-4a3p §v6, §v7`.

`rework-material/drafts/edge-move/moves.json` lists 37 edges of 20 standing records, each `{"record", "part", "rel", "from": {"to", "sections"}, "to": {"to", "sections"}}` in the dated identifiers: the edge, by the part that holds it (`null`, the whole record), and the successor and sections it moves to. Every successor it names is a record of the edge-move proposal (`UC-20261205-yjez` and 27 others), which the migration's plan finds as the group proposed at 2026-12-05T22:11:10.013638978Z and accepted at 2026-12-05T22:11:12.719318239Z.

**Files:** Modify `service/lib/recs_service/migration.ex`, `service/lib/mix/tasks/recs.migrate.ex`, `service/test/recs_service/migration_plan_test.exs`, `service/test/recs_service/migration_run_test.exs`, `service/test/mix/tasks/recs.migrate_test.exs`.

**Step 1: Write the failing tests**

- `migration_plan_test.exs` (pure), with `@rows` grown by a decision `ADR-20261015-dddd` superseded by `ADR-20261128-eeee` (both of one past proposal) and a record `ADR-20261015-ffff` whose `Context` cites `ADR-20261015-dddd §Decision`, and `Migration.plan/5` taking the moves as a fifth argument:
  - "each move is held by the past proposal whose record it moves to, in the new identifiers": the plan's proposal holding `ADR-20261128-eeee` carries `moves: [%{"record" => <new of ffff>, "rel" => "CITES", "from" => "Context", "to" => <new of dddd>, "edge_sections" => ["Decision"], "successor" => <new of eeee>, "sections" => ["Decision"]}]`;
  - "a move to a record no past proposal holds, or that does not supersede the record the edge names, stops the plan", one problem per move, `{:error, [%{move: 0, problem: _}]}`;
  - "an edge moved twice stops the plan" (`§v7`).
- `migration_run_test.exs` (Relate), on Task 38's seed grown the same way, with the edge written as a `CITES {sections: ['Decision']}` from `ffff`'s `Context` part:
  - "the edge is moved at the version that accepted its proposal, with its node": `Reads.cites` of the renumbered `ffff` names the renumbered `eeee` at `Decision`, and its `EDGE_MOVE` node has `at` equal to that proposal's `agreed_at`;
  - "the past proposal holds the move": `Reads.proposal` of it gives the move under `"moves"`;
  - "read as of before that version, the edge names the record it named": `Reads.cites(c, <new of ffff>, as_of: <its made_at>)` names the renumbered `dddd`.
- `recs.migrate_test.exs`: `--moves PATH` with a file of the one move above migrates the seed and prints `moving 1 edges`; without `--moves` nothing moves.

**Step 2:** Run the three files — Expected: FAIL.

**Step 3:** `Migration.plan/5` reads each move, maps every identifier through the plan's numbers, finds the past proposal whose records hold the successor, and checks that the successor supersedes the record the edge names and that no edge is moved twice, else stops with the move's index. `Migration.run` writes, for each past proposal with moves, its `MOVES` and `EdgeMove` nodes beside its `PROPOSES`, and, after the renumbering, Task 60's rewrite of citations as edges in double brackets and Task 61's edges, moves each edge with the move of Task 49 at the proposal's `agreed_at`, in the same transaction: the same match, `EdgeMoves.rewrite/3` and `EDGE_MOVE` node, its version given, not drawn, and the clock node left where it was. `recs.migrate` takes `--moves PATH` (JSON, with `JSON.decode!/1`), prints `moving <n> edges` before it migrates, and each problem with its move's index where the plan stops on one.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 268 tests, 0 failures (Task 61's 262 and 6), plus 2 for Task 56 if it has landed.

**Step 5: Commit** — subject "Move the edges a past proposal moved, in the migration", body citing `ADR-20261205-w0s5 §Decision` and `ADR-20261205-rpn5 §Decision`.

### Task 40: Bring the candidate titles to the record keeper (foreman; opens Gate C)

**Records:** `BR-20261204-69jk: A proposal has a title`; `ADR-20261202-2ay3 §Consequences`.

**Step 1:** Clone the standing store to the scratchpad (cloning while the service writes holds one committed state: knowledge base, `relate-clone-taken-while-relate-serve-writes-holds-one-committed-state.org`):

```bash
S=/tmp/claude-1000/<scratchpad>/migration-titles
mkdir -p $S
/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate clone /home/stag/.local/share/recs/store $S/store
cd $W/service && RECS_RELATE_BIN=$RB mix recs.migrate --store $S/store --docs ../docs --draft-titles $S/proposal-titles.tsv
wc -l $S/proposal-titles.tsv
```

Expected: 84 lines.

**Step 2:** Copy it to `$W/rework-material/migration/proposal-titles.tsv`. Bring it to the record keeper: each of the 84 proposals by version and record names, its candidate title marked "(candidate)", the multi-record ones blank for them to name. They agree each title or give their own.

**Step 3:** Commit the agreed file alone:

```bash
git add rework-material/migration/proposal-titles.tsv
git commit -F - <<'EOF'
Record the titles of the 84 past proposals, as agreed

BR-20261204-69jk: A proposal has a title. The migration writes each
past proposal under the title the record keeper agreed.
EOF
```

### Task 41: Dry run on a throwaway clone (foreman shows the result; opens Gate D)

**Records:** `ADR-20261202-2ay3`; `ADR-20261205-w0s5` (the edit list); `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`.

**Step 1:** A fresh clone, then the migration:

```bash
S=/tmp/claude-1000/<scratchpad>/migration-dry-run
rm -rf $S && mkdir -p $S
/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate clone /home/stag/.local/share/recs/store $S/store
cd $W/service && RECS_RELATE_BIN=$RB mix recs.migrate --store $S/store --docs ../docs --titles ../rework-material/migration/proposal-titles.tsv --edits ../rework-material/drafts/edge-direction-repair/edge-edits.json --pairs $S/renumbering.tsv | tee $S/migrate.txt
```

Expected edit list lines, as measured on 2026-12-03 (Part 6): 85 `left out` lines, each `Superseded, carried by` the successor that carries it: entries 0, 2, 4, 6, 9, 11, 13, 15, 17, 19, 21, 56–59, 84 and 85 by the successors `rework-material/drafts/io-block/io-block.md` lists, and the 68 entries `rework-material/drafts/ul-four-terms/ul-four-terms.md` lists by the successors it gives; no `retargeted` line; `applying 5 entries` (83, 86, 87, 88, 89). Check each `left out` line against the draft that lists its entry, by the pairs file; an entry left out that neither draft lists, a `retargeted` line, or a count other than these stops the dry run and goes to the record keeper with the line. Expected after the edit list: 12 edges that break `A record has edges only to its own category and the categories its category points to`, all from features and user workflows, and 1 loop, `UW-20261014-q1yj` and `UW-20261014-wewg` (by their new identifiers), as Part 3 lists them.

Expected counts: records ADR 36, BC 3, BR 22, F 27, UC 18, UI 10, UL 41, UW 9 (166); proposals 84; `PROPOSES` 166; `RETIRES` 1; `BELONGS_TO` 32; sequences ADR 36, BC 3, BR 22, F 27, UC 18, UI 10, UL 41, UW 9, TRF 84. `wc -l $S/renumbering.tsv` gives 166.

**Step 2:** Serve the clone on the new code, and read it:

```bash
cd $W/service && RECS_RELATE_BIN=$RB RECS_STORE=$S/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 nohup mix run --no-halt </dev/null >$S/service.log 2>&1 &
echo $! > $S/service.pid
# wait about 20 seconds
cd $W/recs_db && mix escript.build
R="env RECS_SERVICE=http://127.0.0.1:4797 ./recs-db"
$R projection ADR | head -3          # ADR-1 … in the order the dated identifiers had
$R show ADR-20261202-00dr | head -2  # "ADR-20261202-00dr was renumbered ADR-…", then the record
$R lineage ADR-20261026-77gd         # superseded by the renumbered 00dr
$R proposals                          # No open proposals.
$R proposal TRF-84                    # the proposal-node change: Accepted at 2026-12-02T23:16:44.565801554Z, 45 records
$R check citations | wc -l            # 7, with --moves (Task 58)
$R show BC-20261202-rngh             # "Keeps what a project has decided, defined and required written down and current, …", no uses
$R show UL-20261202-vjda             # "The time a set of record and status changes is written together.", no use of Record change
$R read "MATCH (r:Record) WHERE r.text =~ '(?s).*[A-Z]+-2026[0-9]{4}-[0-9a-z]{4}.*' RETURN r.id AS id, r.title AS t"
```

The last read lists only records whose text holds a dated identifier the plan does not map (the fictitious ones the proposal-node draft keeps: `BR-20261202-zz9q`, `BR-20261203-k7qd`, `ADR-20261203-m3vt`, `UI-20261203-r7tw`); check each hit is one of those. The `check citations` lines name the same citations as before with the new identifiers (compare through the pairs file).

**Step 3:** Stop the service by its pid and its `relate serve` (it outlives a killed service: `rework-material/parked/`): `kill $(cat $S/service.pid)`; `pgrep -af "relate serve --database $S/store"` and kill that pid. Nothing is left running on the clone.

**Step 4:** The foreman shows the record keeper the counts, the edit list lines of `$S/migrate.txt` (each entry left out with the successor that carries it, each retargeted with its old and new record, the entries applied), the reads and the pairs file, and asks for the go (Gate D). Nothing is committed in this task.

### Task 42: Back up the store, then migrate it (foreman; waits on Gates C and D)

**Records:** `ADR-20261202-2ay3`; `ADR-20261205-w0s5`.

**Step 1:** Stop the standing service (port 4790) by its pid, and its `relate serve` on `/home/stag/.local/share/recs/store`:

```bash
pgrep -af "mix run --no-halt"; pgrep -af "relate serve --database /home/stag/.local/share/recs/store"
kill <mix run pid>; kill <relate serve pid>
```

**Step 2:** Back up the store, and check the backup opens and reads as the store did:

```bash
B=/home/stag/.local/share/recs/store-before-migration-20261202
/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate clone /home/stag/.local/share/recs/store $B
```

Serve `$B` on port 4798 from the main tree's `service/`, which still holds the code from before this plan — `cd /home/stag/src/workbench/recs-files-relatedb/service && RECS_RELATE_BIN=$RB RECS_STORE=$B RECS_PORT=4798 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17698 nohup mix run --no-halt ...` — and check `curl -s 127.0.0.1:4798/projections/ADR` lists 26 records and `curl -s 127.0.0.1:4798/checks/citations` 21 rows. Stop it by its pid and its `relate serve`.

**Step 3:** Migrate the store:

```bash
cd $W/service && RECS_RELATE_BIN=$RB mix recs.migrate --store /home/stag/.local/share/recs/store --docs ../docs --titles ../rework-material/migration/proposal-titles.tsv --edits ../rework-material/drafts/edge-direction-repair/edge-edits.json --pairs ../rework-material/renumbering.tsv
```

Expected: the edit list lines and the counts of Task 41.

**Step 4:** Merge the branch (`recs-finishing-a-development-branch`), restart the service from the main tree's `service/` on the merged code, rebuild `recs_db/recs-db`, and repeat Task 41's reads against port 4790.

**Step 5:** Commit the pairs file alone:

```bash
git add rework-material/renumbering.tsv
git commit -F - <<'EOF'
Record the pairs of old and new identifiers of the migration

ADR-20261202-2ay3: Migrate the records once. The pairs are for the
sweeps of old identifiers outside the records, at the record
keeper's direction.
EOF
```

---

## Part 7 — After the migration

Task 43, then Tasks 23 and 24 (written in Part 3), in Task 43's worktree.

### Task 43: Refuse a term with no bounded context (waits on Gate B and Task 42)

**Records:** the business rule of Task 2 (cite it by its record name once it stands); `ADR-20261203-tjg9 §Decision`; `rework.org` (2026-12-02: "A term that belongs to no bounded context is refused"; switched on once the migration has linked every standing term, which Task 42 did).

**Files:**
- Create: `service/priv/rules/<snake case of the business rule's title>.cypher`
- Create: its test under `service/test/rules/`
- Modify: `service/test/rules/a_term_belongs_to_one_bounded_context_test.exs` ("takes a term with no bounded context" becomes its refusal)
- Modify: every test that proposes a `UL` draft with no `BELONGS_TO`: give the draft a `BELONGS_TO` edge to a `BC` draft proposed by handle in the same proposal, or to a `BC` record already standing in the test's store. No test relies on the service placing a term.

**Step 1: Write the failing tests**

```elixir
  test "refuses a term proposed with no bounded context", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: [%{"record" => "UL-1"}]}]} = propose(w, draft("UL", "?quote"))
  end

  test "refuses a term revised to belong to no bounded context", %{writer: w} do
    {:ok, _} = propose(w, [draft("BC", "?bc"), draft("UL", "?quote", %{"cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]})])
    assert @rule in broken_rules(revise(w, "TRF-1", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "A price."}]}))
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:** The rule, over the terms written at the version:

```cypher
MATCH (t:Record:UL)
WHERE t.recorded_at = datetime($version)
OPTIONAL MATCH (t)-[b:BELONGS_TO]->(:Record)
WITH t, count(b) AS n WHERE n = 0
RETURN t.id AS record
ORDER BY record
```

The service writes no `BELONGS_TO` edge of its own; the rule refuses every term sent without one, whether or not a Core domain stands.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 270 tests, 0 failures (Task 57's 268 + 2), plus 2 for Task 56 once landed.

**Step 5: Commit** with a message citing the business rule's record name and `ADR-20261203-tjg9`.

---

## Part 8 — The one-time pass of the moves of edges

### Task 58: The 37 edges of moves.json, moved on the standing store (foreman; with Tasks 41 and 42)

**Records:** `ADR-20261205-rpn5 §Decision, §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place`; `ADR-20261205-w0s5 §Decision`; `ADR-20261205-70qm §Consequences`.

Measured on the standing store (port 4790) on 2026-12-05, after the edge-move proposal was accepted: `check citations` lists 44 lines; 37 are exactly the edges of `rework-material/drafts/edge-move/moves.json` (each an edge of a standing record to a record that proposal superseded); the other 7 are user workflows' edges to user workflows superseded by use cases, which no move reaches (`ADR-20261205-rpn5 §Consequences`: a successor of a category the record's category does not point to; `ADR-20261205-w0s5 §Decision`: a user workflow's citations are left as they are):

```
UW-20261014-q1yj: Clarify a record, at 4a, cites UW-20261014-wewg: Supersede a record
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-8c8f: Create a record
UW-20261015-nkb5: Realize a change to the system, at 3, cites UW-20261014-wewg: Supersede a record
UW-20261015-nkb5: Realize a change to the system, at 5b, cites UW-20261014-8c8f: Create a record
UW-20261015-nqdn: Start a project's records from its realization, at 5, cites UW-20261014-8c8f: Create a record
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-8c8f: Create a record
UW-20261028-838j: Answer a question the agent raises, at 7a, cites UW-20261014-wewg: Supersede a record
```

**Step 1 (in Task 41's dry run):** add `--moves ../rework-material/drafts/edge-move/moves.json` to the `recs.migrate` command. Expected, beside Task 41's lines: `moving 37 edges`; and, served on port 4797:

```bash
$R check citations | wc -l                       # 7: the seven lines above, in the new identifiers (compare through the pairs file)
$R read "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN count(m) AS n, collect(DISTINCT toString(m.at)) AS at"
                                                 # n 37; at ["2026-12-05T22:11:12.719318239Z"]
$R cites <new of ADR-20261203-t91j>              # Context cites the new of ADR-20261205-s1v8 §Consequences and of ADR-20261205-70qm §Decision
$R cites <new of ADR-20261203-t91j> --as-of 2026-12-05T22:11:10.013638978Z
                                                 # Context cites the new of ADR-20261203-m6dh §Consequences and of ADR-20261203-w8q6 §Decision
$R proposal <TRF of the edge-move proposal>      # Accepted at 2026-12-05T22:11:12.719318239Z, 28 records, 37 moves
```

Task 61's edges go to successors that stand, so they add no line. A count other than 37 moved or 7 lines, or a line that is not one of the seven, stops the dry run and goes to the record keeper with the line. Where a proposal was accepted on the standing store after 2026-12-05 (see "Also open"), the foreman measures `check citations` on the clone before the migration, and the expected count is that measure less 37.

**Step 2 (in Task 42):** add the same `--moves` to Task 42's Step 3. Expected: `moving 37 edges` and the lines and counts of Step 1.

**Step 3:** After Task 42's Step 4, against port 4790:

```bash
cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db check citations | wc -l    # 7
```

**Step 4:** The foreman shows the record keeper the seven lines and the count of moved edges. Nothing is committed in this task.

---

## Verification before completion

Before saying this plan is done (`recs-verification-before-completion`):

```bash
cd $W/service && RECS_RELATE_BIN=$RB mix test     # 268 after Task 57 (270, 273 and 276 after Tasks 43, 23 and 24), plus 2 for Task 56, 0 failures
cd $W/recs_db && mix test                          # 51, 0 failures
cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db check citations | wc -l   # 7 after Task 42 (Task 58)
./recs-db proposals                                # No open proposals.
```
