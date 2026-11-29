# Change 2: the history of the records in the graph (accepted)

Accepted (record keeper, 2026-11-28) into the records database: proposed at stamp 2026-11-28T21:03:16.397111051Z, accepted at stamp 2026-11-28T21:03:21.902715029Z, the five records in one change (`change-2-history-in-the-graph.json`; both splits stand). `ADR-20261015-nz3v` and `ADR-20261015-70tz` are Superseded at the accepting stamp.

The replacements are NOT written. The sentences each record invalidates stay listed in this file, with their wording, and the old records in `docs/` and `AGENTS.md` are replaced use case by use case (the old records) and in the skills phase (`AGENTS.md`), as `rework-material/todo.md` holds. Nothing in `docs/` or `AGENTS.md` changed with this acceptance.

Five records, for the record keeper to read: `ADR-20261128-zvqv` (supersedes `ADR-20261015-nz3v: A changed decision is a new record that supersedes the old`), `ADR-20261128-qd7w` (supersedes `ADR-20261015-70tz: A record change is one commit of its own`), `ADR-20261128-szsy`, and two candidate splits, `ADR-20261128-agq7` (from `qd7w`) and `ADR-20261128-4smt` (from `szsy`). The record keeper decides which splits stand.

Redrafted 2026-11-28 against the published examples, as change 1 was (`git show c154e57`, `7ed3d7b`; knowledge base, `Published ADRs state the forces a decision answers, the one choice made, and what that choice brings` and `ADR guidance gives the context the forces, the decision one active choice, and the consequences all that follows`):
- Each Context states the forces as facts and the options open, each described by what it does to those forces, with no praise of the option chosen.
- Each Decision is one choice, "We will …", with no argument in it.
- Each Consequences is what follows from that choice and would be false under another option, gains and costs, each cost said to be accepted, with the fact a later record of this change starts from stated first.
- Change 2 starts from change 1, accepted into the records database on 2026-11-28: `ADR-20261128-0x9q: Store the graph of the records in a Relate database` §Consequences ("no editor, diff or git history shows it"; "Relate keeps no history of a store, so the history of the records is kept in the graph or not at all"), `ADR-20261128-dpfk: Manage concurrent access to the records through a service we ship` §Decision (each record change as one transaction), `ADR-20261128-bt47: Run relate serve as the one writer of the records database` §Consequences (two transactions that write one node conflict), `ADR-20261128-jkhk: Serve the records service over HTTP` §Consequences and `ADR-20261128-2r7w: Write the records service in Elixir` §Decision. Each is an edge.

A reference to another record inside a record's text is carried by an edge, and the text describes the record rather than naming it, as change 1 does (`rework-material/todo.md`, "References inside a record's text, now that records have no file").

## Files

- `change-2-history-in-the-graph.json`: the five records, `zvqv`, `agq7`, `qd7w`, `szsy`, `4smt`, in the form `service/lib/recs_service/change.ex` accepts. Folding a split back means removing its record from the `.json` and putting its sentences back as the split section says.
- `docs/knowledge-base/elixir-datetime-keeps-six-digits-of-a-second-so-two-stamps-a-nanosecond-apart-parse-equal.org`: new, the run behind `4smt`'s "Elixir's =DateTime= … keep six digits of a second".

## The records of this change

| Record | Title | Supersedes | Modelled on |
|---|---|---|---|
| `ADR-20261128-zvqv` | Every change to an accepted record supersedes it | `ADR-20261015-nz3v` | Backstage 014 (Proper use of HTTP fetching libraries) |
| `ADR-20261128-agq7` (split from `qd7w`) | Keep the history of the records as the time each record was written and a node for each status change | | Arachne 003 (Datomic-based Configuration) |
| `ADR-20261128-qd7w` | Write each record change to the records database under one stamp of its own | `ADR-20261015-70tz` | Backstage 014 |
| `ADR-20261128-szsy` | Take each record change's stamp from Relate's clock, through one clock node | | Arachne 003 |
| `ADR-20261128-4smt` (split from `szsy`) | Pass each stamp between the service and its clients as a string, to the nanosecond | | adr-tools 0002 (Implement as shell scripts) |

New identifiers drawn for the splits: `agq7`, `4smt`, each checked unused under `docs/`, `rework-material/` and `rework.org`. `ADR-20261128-hqcr` stays out of the change (see its section).

## The record keeper's decisions this change holds

From `rework.org`:
- Line 56, every record is immutable except a proposed one: `zvqv` is narrowed to accepted records; its Context says why a proposed record is not.
- Line 57, editing a proposed record is revising it, its `recorded_at` becoming the stamp of the revision and no earlier wording kept: `agq7` §Consequences, as a cost accepted. The revising itself is behaviour (below).
- Line 58, a proposed record that is not accepted is Abandoned: no draft names a status; `agq7`'s "each status it takes" covers it, and the invalidated-sentence lists use the word.
- Line 152, records changed together share one stamp, and that stamp is the version; no change node and no second numbering: `qd7w`.
- Line 99, the point of the records is a stamp from Relate's clock, to the nanosecond, carried as a string: `szsy` and `4smt`, and `qd7w` §Consequences ("the point of the records is a stamp").
- Lines 97-99, the time sits on records and status changes, not on edges: `agq7`.
- Lines 73-74, where a project keeps its records database is the project's to decide: `qd7w`'s Context no longer says "Git holds no records"; it rests on `0x9q` §Consequences ("no … git history shows it") instead, which holds wherever the database is kept.
- Lines 138 and 167, no reason line on a record change: `qd7w` §Consequences ("who sent it, and why, is recorded nowhere").
- The "as of P" definition is a business rule (cut earlier from `szsy`, below) and stays out of every draft.

## The splits (candidates; the record keeper decides which stand)

- `ADR-20261128-agq7` (from `qd7w`'s "Every record it writes carries the stamp as =recorded_at=; every status change it makes is a status-change node of its own, linked from its record, at the stamp. Edges carry no time."): it has options of its own (snapshots, deltas, identity and state nodes, valid time; `rework.org` lines 96-98) and would hold with a time per write as well as with one stamp per change. Folded back, `qd7w` decides both the shape of the history and how a change is marked, and its Context carries Relate's missing history and the published options beside the commit it replaces.
- `ADR-20261128-4smt` (from `szsy`'s "kept to the nanosecond and passed as a string"): its forces are what the clients can hold (Elixir's and Python's six digits, HTTP's text, Relate's `toString()`), not where the stamp comes from, and it would hold for any nanosecond source. Folded back, `szsy` decides the clock and the wire form at once, and its Context carries the clients' datetimes beside Relate's clock.

Kept, not split:
- `szsy`'s clock node: the one structure the choice of the wall clock requires; without it the wall clock is the option read alone, which the Context sets aside.
- `zvqv`'s "its title and its wording included": the scope of the one choice.
- `qd7w`'s "A change is everything recorded at its stamp": it follows from one stamp per change, so it moves from the Decision to the Consequences.

## Dropped, and where each goes

- `zvqv`: that a proposed record is revised in place, its `recorded_at` becoming the revision's stamp. A verb and an occasion: behaviour. The step is `UC-20261128-4wsa: Agree to a record change` §2a1 in the Create draft (`rework-material/drafts/use-cases/create/create-a-record.md`); the rule is a business rule, candidate title *Only a proposed record is revised* (Create draft, "Also open"), realized by `service/priv/rules/revise_only_proposed.cypher`. `zvqv`'s Context keeps the fact that a proposed record is a decision still being shaped, as the reason for its scope; `agq7`'s Context and Consequences keep that a revised record carries the revision's time.
- `qd7w` §Context, "Git holds no records, so no commit marks when the truth changed": no record decides it now (`rework.org` lines 73-74). Replaced by `0x9q` §Consequences' "no … git history shows it" and `dpfk` §Decision's one transaction. Change 1's candidate wording ("The records are in the records database, so no commit marks when the truth changed") is not used: a project may commit its store to git, and a commit of it would mark something, though not when the truth changed.
- `qd7w` §Consequences, "A record change never rides along with code": it holds under `0x9q`, whatever `qd7w` decides. Not a consequence of this choice; no home is needed.
- `qd7w` §Consequences, "The history of the records is in the records database alone, and is lost with it": it restates `0x9q` §Consequences ("kept in the graph or not at all"). That nothing backs the database up is `rework.org` line 86 ("No backup, for now"), not a record.
- `szsy` §Context, "the records need a point a realization can name": how a realization names the point is the open question that removed `hqcr` (below). `qd7w` §Consequences now says the point of the records is a stamp.
- `szsy` §Decision, "That stamp is the point of the records": it follows from one stamp per change, so it is `qd7w` §Consequences.
- Kept from the earlier cuts (unchanged):
  - `zvqv` (from the first draft), "and never reuse a record's identifier": a rule with no actor and no occasion, already said in `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` §Consequences ("keeps his rule that a record's identity is never reused") and in `UL-20261128-x9mt: Abandoned` ("its identifier stays taken"). Whether "never reuse" is a business rule rather than an ADR consequence is open (`rework-material/todo.md`).
  - `zvqv`, "A supersede sweeps the old record's citations to its successors": step 5 of `UW-20261014-wewg: Supersede a record`, to its use case successor.
  - `zvqv`, "The record keeper no longer decides whether an edit keeps a record's intent, and the agent no longer assesses it": actors and what they do. It is the invalidated-sentence list of `zvqv` (below), not its text.
  - `qd7w`, "We will write a proposal in a change of its own, before the change that accepts or rejects it": a sequence. The order is the steps of the use case successors of `UW-20261014-8c8f: Create a record` and `Supersede a record`; the constraint is `BR-20261128-wppm: A record takes at most one status change in a change` in the Create draft, realized by `service/priv/rules/one_status_change_per_change.cypher`, with `BR-20261128-xzqx: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired` as the rule it rests on.
  - `szsy`, "The records as of a point P are the records recorded by P whose latest status change at or before P is Accepted, with their edges to records recorded by P": a business rule, candidate title *The records as of a point are those Accepted at it*. Not drafted.
  - `szsy`, the example "as =2026-11-26T10:14:07.512309826Z=": the spelling of a point where it crosses the boundary, an input/output format, candidate title *A point of the records is written as a UTC timestamp to the nanosecond*. Not drafted. `4smt` keeps the choice to keep nanoseconds and pass a string; the nine digits the service pads to (knowledge base, `Relate's toString on a datetime drops trailing zeros of the fraction, so a nanosecond stamp does not always have nine digits`) are that format's.

## ADR-20261128-zvqv: Every change to an accepted record supersedes it

Supersedes: ADR-20261015-nz3v

Status on proposal: Proposed

Modelled on: Backstage 014, "Proper use of HTTP fetching libraries": a successor whose Context opens on the record it replaces and the facts that have changed since. GOV.UK 0019 for the cost stated and said to be accepted.

```org
* ADR-20261128-zvqv Every change to an accepted record supersedes it
** Context
An accepted record's text is what the record keeper agreed to, and records,
code and plans cite it. The record this one replaces let an accepted record
be edited in place as a clarification, where the record keeper decided that
its intent was kept, and the earlier wording stayed in the git history of
the record's file. The records are now in the records database, which no git
history shows, and Relate keeps no history of a store, so an edit in place
leaves no earlier wording anywhere. Some changes only bring an accepted
record's wording, or its title, closer to its intent. Nygard's records are
never edited; a superseded one stays, and points at its successor. A
proposed record is a decision still being shaped, and no decision rests on
it.

An accepted record could still be edited in place where its intent is kept,
its earlier wording then lost; or every change to it could be a new record
that supersedes it, the old one kept beside it.
** Decision
We will make every change to an accepted record, its title and its wording
included, as a new record that supersedes it, and never edit an accepted
record.
** Consequences
An accepted record never changes once written, and its status is the only
thing about it that changes. Every accepted record the project has had stays
readable, beside what replaced it, and a citation of one reads as it did when
it was written.

There is no clarification. A change to an accepted record's wording alone, a
typo included, takes a new identifier, a cost we accept. A falsified sentence
or a citation the sweep repoints, held in an accepted record, is replaced by
a successor of that record, so one record change can supersede many records.
```

Edges:

- from §Context: uses UL-20261015-x3nr (Accepted)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-5dhq (Record keeper)
- from §Context: uses UL-20261015-aycy (Citation)
- from §Context: uses UL-20261015-yr9q (Clarification)
- from §Context: uses UL-20261028-chtt (Title)
- from §Context: uses UL-20261015-5wrg (Successor)
- from §Context: uses UL-20261015-qzvs (Proposed)
- from §Decision: uses UL-20261015-x3nr (Accepted)
- from §Decision: uses UL-20261015-0twc (Record)
- from §Decision: uses UL-20261028-chtt (Title)
- from §Consequences: uses UL-20261015-x3nr (Accepted)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-aycy (Citation)
- from §Consequences: uses UL-20261015-yr9q (Clarification)
- from §Consequences: uses UL-20261026-3m08 (Identifier)
- from §Consequences: uses UL-20261015-wsw6 (Invalidated sentence)
- from §Consequences: uses UL-20261015-hw61 (Sweep)
- from §Consequences: uses UL-20261015-5wrg (Successor)
- from §Consequences: uses UL-20261015-4pyj (Record change)
- from §Context: cites ADR-20261128-0x9q §Decision, §Consequences (Store the graph of the records in a Relate database)

What changed from the last draft:
- Context: opens on what the record it replaces allowed (an edit in place as a clarification, where the record keeper decided the intent was kept) and what has changed since: the earlier wording stayed in git, and now the records are in the records database, which no git history shows, and Relate keeps no history of a store, so an edit in place leaves nothing (`0x9q` §Consequences). The two options are stated by what they do: an edit in place where intent is kept, losing the earlier wording; a new record that supersedes, the old one kept. "Some changes only bring … wording closer to its intent" now names the title too.
- Decision: the two sentences are one.
- Consequences: opens on the fact `agq7` starts from (an accepted record never changes once written; only its status does). Added: a citation of an accepted record reads as it did when it was written (false under clarification); a wording change, a typo included, takes a new identifier, a cost accepted; a falsified sentence or a citation the sweep repoints, held in an accepted record, is replaced by a successor of that record, so one record change can supersede many (the fact `qd7w` starts from; `rework.org` line 178 decided it for UI records, and the Create draft's success guarantee carries it).
- Edges: added §Context uses UL-20261015-x3nr, UL-20261015-0twc, UL-20261015-yr9q, UL-20261028-chtt; §Context cites `0x9q` §Decision, §Consequences; §Consequences uses UL-20261015-x3nr, UL-20261015-0twc, UL-20261015-aycy, UL-20261026-3m08, UL-20261015-wsw6, UL-20261015-hw61, UL-20261015-5wrg, UL-20261015-4pyj. Dropped: none.

## ADR-20261128-agq7: Keep the history of the records as the time each record was written and a node for each status change

New: split from `qd7w`'s Decision.

Status on proposal: Proposed

Modelled on: Arachne 003, "Datomic-based Configuration": a store-shape choice whose Context opens on what the record before it implies, states the needs, and sets out the options by what each does to them, and whose Decision keeps the one structure the choice requires.

```org
* ADR-20261128-agq7 Keep the history of the records as the time each record was written and a node for each status change
** Context
Relate keeps no history of a store: it has no read of a store as it stood
at an earlier point, stamps no node with the commit that wrote it, and ships
no change feed. The history of the records is kept in the graph or not at
all. An accepted record never changes once written, and its status is the
only thing about it that changes. A record's edges come from its own text,
so each is written with its record and changes only with it. A proposed
record is revised in place, and no decision rests on it.

Finding what a record change affects needs the records before and after it,
checking a realization needs the records as they stood at a point, and
finding what brought a situation in needs the change that wrote each record
and each status.

A graph's history can be kept as a snapshot of the whole graph at each
change, which copies every record each time; as the difference each change
makes, from which a past state is rebuilt by replaying them; or as a node
for each thing and a node for each state it takes, with the time each state
was recorded. A time can be when a fact was recorded, when it held in the
world, or both.
** Decision
We will keep, on each record's node, the time the record was written, and,
for each status it takes, a status-change node linked from its record with
the status and the time it was made, added and never changed. Edges carry no
time.
** Consequences
The records as they stood at any point are read from the times on records
and status changes, and an accepted record and its statuses are read back
exactly as they stood. No snapshot or copy of a record is kept. A record's
status at a point is its latest status change at or before it, which every
read of the standing records works out. A revised proposed record carries
the time of its revision, and its earlier wordings are not kept, a cost we
accept, since no decision rests on them. Only the time a thing was recorded
is kept, so the records say nothing of when a decision held in the world
apart from when it was recorded.
```

Edges:

- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-x3nr (Accepted)
- from §Context: uses UL-20261015-qzvs (Proposed)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261015-rj8e (Realization)
- from §Decision: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-x3nr (Accepted)
- from §Consequences: uses UL-20261015-qzvs (Proposed)
- from §Consequences: uses UL-20261015-b7wy (Standing record)
- from §Context: cites ADR-20261128-0x9q §Consequences (Store the graph of the records in a Relate database)
- from §Context: cites ADR-20261128-zvqv §Consequences (Every change to an accepted record supersedes it)

What it carries:
- Context: `0x9q`'s last fact about Relate (no history of a store), with what that means from `Relate numbers each committed write and keeps no history of a store` (no "as of" read, no per-node commit stamp, no change feed); `zvqv`'s first consequence (only status changes); edges born with their record (`rework.org` line 97); proposed records revised (`rework.org` line 57). The needs are `rework.org` line 146 ("step 1 of second-order effects needs the record before and after; congruence needs the records as of a point; root conditions need to find which change brought a situation in"), in the records' words. The options are `rework.org` line 96's published practice (snapshot, delta, identity and state nodes, valid and transaction time), stated by what each does; that line says none was checked against a source on disk, so no option's merit is claimed.
- Decision: `qd7w`'s "Every record it writes carries the stamp as =recorded_at=; every status change it makes is a status-change node of its own, linked from its record … Edges carry no time.", with "the stamp" left to `qd7w`.
- Consequences: the records as they stood at any point read back, accepted records exactly; no snapshot kept; every read of the standing records works out a record's latest status change (a cost); a revised proposed record's earlier wordings are lost (`rework.org` line 57, a cost accepted); transaction time only, so no time in the world.

## ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own

Supersedes: ADR-20261015-70tz

Status on proposal: Proposed

Modelled on: Backstage 014, "Proper use of HTTP fetching libraries": a successor whose Context opens on the record it replaces and what has changed since.

```org
* ADR-20261128-qd7w Write each record change to the records database under one stamp of its own
** Context
The record this one replaces wrote each record change as one commit that
held nothing else, so every change to the truth had a single point in time,
found in the history by its commit. The records are now in the records
database, which no git history shows, and the service applies each record
change, however many records it writes, as one transaction. A record change
writes one or more records and the status changes it makes, often with
successors to the records that hold the sentences it falsifies. Each record
carries the time it was written, and each status change the time it was
made. Relate pins one instant for each statement, so two statements of one
transaction read two instants.

Each record and status change could carry the instant its own statement
read, so that one change carries several times and nothing groups them; a
change node could be written with each change, numbered and linked to all it
wrote; or every record and status change of one change could carry one
time, the same for all of them.
** Decision
We will write each record change under one stamp of its own, carried as the
time of every record it writes and of every status change it makes.
** Consequences
No two record changes share a stamp, and the stamps order the changes, so
each change needs a stamp no earlier change has. A change is everything
recorded at its stamp, and is found by it; the records before it are those
recorded before its stamp, and after it, those recorded at it or before. A
stamp is the version of the records, and the point of the records is a
stamp. No change node and no second numbering is kept, so a change carries
nothing of its own beyond its stamp: who sent it, and why, is recorded
nowhere, which we accept.
```

Edges:

- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-5wrg (Successor)
- from §Context: uses UL-20261015-wsw6 (Invalidated sentence)
- from §Decision: uses UL-20261015-4pyj (Record change)
- from §Decision: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-4pyj (Record change)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Context: cites ADR-20261128-0x9q §Consequences (Store the graph of the records in a Relate database)
- from §Context: cites ADR-20261128-dpfk §Decision (Manage concurrent access to the records through a service we ship)
- from §Context: cites ADR-20261128-zvqv §Consequences (Every change to an accepted record supersedes it)
- from §Context: cites ADR-20261128-agq7 §Decision (Keep the history of the records as the time each record was written and a node for each status change)

What changed from the last draft:
- Context: opens on what the record it replaces decided (one commit to a change) and what it gave (a single point in time for every change, found by its commit). "Git holds no records, so no commit marks when the truth changed" is gone (above); in its place, `0x9q` §Consequences (no git history shows a record) and `dpfk` §Decision (one transaction to a change). "An accepted record never changes once written; only its status does" moved to `zvqv` §Consequences, which `agq7` starts from; this Context now says what each record and status change carries (`agq7` §Decision). "Other work, such as code, skill text or a plan, goes on in the repository at the same time" is gone: it was the force behind "never rides along with code", which no longer follows from this choice. Added: Relate pins one instant per statement, so a change of several statements reads several (knowledge base, `Relate pins one wall-clock instant per statement, at nanosecond precision`); the three options by what each does (a time per write, a change node with a number, one stamp to a change).
- Decision: one choice. What carries the stamp stays (`recorded_at` is named by `agq7`); the shape of the history moved to `agq7`; "A change is everything recorded at its stamp" moved to the Consequences.
- Consequences: opens on the fact `szsy` starts from (each change needs a stamp no earlier change has). Kept: a change is everything recorded at its stamp; no change node and no second numbering. Added: the records before and after a change, by its stamp; the stamp is the version and the point of the records (from `szsy`'s Decision); a change records nothing beyond its stamp, so who sent it and why are recorded nowhere, a cost accepted (`rework.org` lines 138 and 167 decide no reason line; who sent a change is not decided, so this sentence is the record keeper's to keep or strike). Gone: "Every change to the truth has a single point in time" (now the Context's, of the old record), "A record change never rides along with code" and "The history … is lost with it" (above).
- Edges: added §Context cites `0x9q` §Consequences, `dpfk` §Decision, `zvqv` §Consequences, `agq7` §Decision; §Consequences uses UL-20261015-4pyj, UL-20261015-0twc. Dropped: §Context cites `zvqv` §Decision; the sentence it carried moved to `zvqv` §Consequences, which §Context now cites.

The Create draft's edge from `UC-20261128-4wsa §4` cites `qd7w` §Decision ("in one change"); the identifier and the section stand, so `create-a-record.json` is unchanged.

## ADR-20261128-szsy: Take each record change's stamp from Relate's clock, through one clock node

Status on proposal: Proposed

Was titled "Take the point of the records from Relate's clock, to the nanosecond, as a string": the point of the records is now `qd7w`'s consequence, and the string `4smt`'s.

Modelled on: Arachne 003, "Datomic-based Configuration": the needs drawn from the record before, then each option set beside them and ruled out by them.

```org
* ADR-20261128-szsy Take each record change's stamp from Relate's clock, through one clock node
** Context
Each record change needs a stamp no earlier change has, and the stamps
order the changes. Relate numbers each committed write =relate:<n>=; the
number has gaps, only a committed write returns it, so a change cannot carry
its own, no procedure reads it, and a copied store carries on its source's
sequence, so one number names a different commit in each copy. Relate's
=datetime.statement()= reads the host's wall clock, one instant pinned when
the statement starts, to the nanosecond. A wall clock can step back, and two
transactions can commit in the other order from the one their statements
started in. Two transactions that write one node conflict, and one must be
retried.

A stamp could be the commit number, which a change cannot write into its own
records; the wall clock read alone, which can go back and need not follow
commit order; or the wall clock read through one node that holds the last
stamp, which every change reads and sets.
** Decision
We will take each record change's stamp from =datetime.statement()= in the
change's own transaction, through one clock node that holds the last stamp:
the change takes the clock's reading, or the last stamp plus one nanosecond
where the reading has not passed it, and sets the clock node to it.
** Consequences
Each stamp is a UTC time to the nanosecond, and two stamps can differ in
their last digit alone. Stamps strictly increase even when the wall clock
steps back; while it is behind, each stamp is one nanosecond past the last.
Every change writes the clock node, so two changes written at once conflict,
and stamp order follows commit order. A point of the records reads as a date
and a time of day. A copy of the store carries the clock node, and its
stamps go on from the last. A stamp is as close to the time its change was
made as the host's clock is to the time, which we accept.
```

Edges:

- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261015-0twc (Record)
- from §Decision: uses UL-20261015-4pyj (Record change)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Context: cites ADR-20261128-qd7w §Consequences (Write each record change to the records database under one stamp of its own)
- from §Context: cites ADR-20261128-bt47 §Consequences (Run relate serve as the one writer of the records database)

What changed from the last draft:
- Context: opens on `qd7w`'s first consequence (a stamp no earlier change has, in order). Relate's bookmark, as before, with why a change cannot carry it (only a committed write returns it) and what a copy does to it (knowledge base, `Relate numbers each committed write and keeps no history of a store`). `datetime.statement()`, as before. Added: two transactions can commit in the other order from their statements; two that write one node conflict (`bt47` §Consequences). "Python's =datetime= carries only microseconds" moved to `4smt`. Added the three options by what each does.
- Decision: the clock node as before; "That stamp is the point of the records, kept to the nanosecond and passed as a string" is gone, to `qd7w` §Consequences and `4smt`.
- Consequences: opens on the fact `4smt` starts from (a UTC time to the nanosecond; stamps can differ in their last digit alone, which the one-nanosecond step makes happen: 199 of 24,613 stamps in the run with the clock held back; knowledge base, `A clock node in every write orders stamps by commit and makes concurrent writers conflict`). Kept: strictly increasing; conflict and commit order. Added: a point reads as a date and a time of day; a copy of the store carries the clock node (knowledge base, `relate clone taken while relate serve writes holds one committed state`, "A clone, served or restored, carries the clock node forward"); a stamp is as close to the time as the host's clock, a cost accepted. Gone to `4smt`: "A point passed through a client that keeps only microseconds would lose its last three digits, so it is passed as a string."
- Edges: added §Context uses UL-20261015-0twc; §Context cites `qd7w` §Consequences (the cite of `qd7w` was from §Decision to §Decision) and `bt47` §Consequences; §Decision uses UL-20261015-4pyj; §Consequences uses UL-20261015-0twc. Dropped: §Context uses UL-20261015-rj8e (Realization), with "a point a realization can name".

## ADR-20261128-4smt: Pass each stamp between the service and its clients as a string, to the nanosecond

New: split from `szsy`'s Decision and Consequences.

Status on proposal: Proposed

Modelled on: adr-tools 0002, "Implement as shell scripts": a few facts about what the thing must carry, one sentence of choice, and consequences that give something up.

```org
* ADR-20261128-4smt Pass each stamp between the service and its clients as a string, to the nanosecond
** Context
Each stamp is a time to the nanosecond, and two stamps can differ in their
last digit alone. A stamp leaves the service in its answers, and comes back
in a client's request, as the point of the records a read names. The service
is written in Elixir, and any HTTP client, =curl= included, reaches it.
Elixir's =DateTime= and Python's =datetime= each keep six digits of a
second, and an HTTP request and its answer carry text. Relate's =toString()=
on a datetime drops the trailing zeros of its fraction.

A stamp could be cut to microseconds, which Elixir and Python both hold as a
time, and which makes stamps that differ below a microsecond equal; or kept
to the nanosecond and passed as a string, which every client carries whole
and neither Elixir nor Python reads as a time.
** Decision
We will keep each stamp to the nanosecond, and pass it between the service
and its clients as a string.
** Consequences
A stamp goes out to a client and back to the service with every digit, and
stamps that differ below a microsecond stay apart. A client that reads a
stamp as an Elixir =DateTime= or a Python =datetime= loses its last three
digits, so a client compares stamps as strings of one spelling. Relate gives
one stamp more than one spelling, so the service gives every stamp it
returns one spelling, and compares stamps as datetimes in Cypher, not as
strings.
```

Edges:

- from §Context: uses UL-20261015-0twc (Record)
- from §Context: cites ADR-20261128-szsy §Consequences (Take each record change's stamp from Relate's clock, through one clock node)
- from §Context: cites ADR-20261128-2r7w §Decision (Write the records service in Elixir)
- from §Context: cites ADR-20261128-jkhk §Consequences (Serve the records service over HTTP)

What it carries:
- Context: `szsy`'s first consequence; where a stamp travels (out in answers, back in a read's point, `recs-db … --as-of STAMP` in `recs_db/lib/recs_db/cli.ex`); the service in Elixir (`2r7w` §Decision) and any HTTP client (`jkhk` §Consequences); Elixir's `DateTime` keeps six digits (knowledge base, new: `Elixir's DateTime keeps six digits of a second, so two stamps a nanosecond apart parse equal`), and Python's `datetime` too (`Relate pins one wall-clock instant per statement, at nanosecond precision`); Relate's `toString()` (`Relate's toString on a datetime drops trailing zeros of the fraction, …`). The two options by what each does.
- Decision: from `szsy`'s "kept to the nanosecond and passed as a string".
- Consequences: every digit kept; a client cannot read a stamp as its own datetime whole, so compares strings of one spelling (a cost); the service gives each stamp it returns one spelling and compares stamps in Cypher as datetimes (`service/lib/recs_service/stamp.ex`, and the knowledge-base entry on `toString()`). The spelling itself is the input/output format above, not drafted.

## ADR-20261128-hqcr: Name the point of the records on the commit that brings the code up to it

Status: not proposed; removed from this change (OPEN). Every sentence of it is behaviour or an input/output format (where each goes is in `git show 526376a:rework-material/drafts/change-2-history-in-the-graph.md`, unchanged: a step and a variation of the use case successor of `UW-20261015-nkb5: Realize a change to the system`, a business rule or part of that step, and an input/output format for the commit line). Whether any architectural decision remains is open (`rework-material/todo.md`, "How a commit names the point of the records", "Whether naming the point covers skill text in git").

## Sentences each record of this change invalidates, with their replacements

The quotes are exact, from the files under `docs/` and from `AGENTS.md` as they stand, with their lines. Standing records only: superseded records, plans under `docs/plans/` and knowledge-base entries are left as written. Under `zvqv` itself, a replacement in an accepted record is carried by a successor of that record, so each replacement below is what that successor says; where a use case or feature is being brought into the new shape (`rework-material/drafts/use-cases/`, `dissolve/map.md`), its successor there carries it. None is written before the change is accepted. Where change 1's list (`change-1-records-in-relate.md`) or the Create draft's list already replaces part of a sentence, the replacement here starts from that wording and says so.

Counts: `zvqv` 17 items (4 in `AGENTS.md`, 13 records under `docs/`; 3 of them whole records to retire), 1 with no replacement yet (item 13); `agq7` 0; `qd7w` 2 (both in `AGENTS.md`); `szsy` 0; `4smt` 0. `ADR-20261015-nz3v` and `ADR-20261015-70tz` are the records `zvqv` and `qd7w` supersede, and are not listed.

### `ADR-20261128-zvqv: Every change to an accepted record supersedes it`

1. `AGENTS.md`, lines 107-109 (change 1's item 4 makes it "A record carries its title once, and a clarification that gives a record a new title changes it there."):

```
end of the projection. A record's file, its line in the projection, and its
heading carry the same title, and a clarification that gives a record a new
title changes all three.
```

Replacement, from change 1's wording:

```
A record carries its title once, and a new title is a successor's.
```

2. `AGENTS.md`, lines 204-208:

```
- **Examples are optional.** An example sits under the one requirement it
  illustrates, written as `F-20261114-st19: The agent writes an example` has
  it. It decides nothing the requirement does not, so
  adding or rewording one changes the record without superseding it. Changing,
  adding or removing a requirement supersedes the record.
```

Replacement (the EARS form itself goes with change 3, so this stands only until then):

```
- **Examples are optional.** An example sits under the one requirement it
  illustrates, written as `F-20261114-st19: The agent writes an example` has
  it. It decides nothing the requirement does not. Adding, rewording or
  removing an example, like changing, adding or removing a requirement,
  supersedes the record.
```

3. `AGENTS.md`, line 406:

```
When the work — a plan, a feature, a brainstorm, a clarification — comes to a
```

Replacement:

```
When the work — a plan, a feature, a brainstorm — comes to a
```

4. `AGENTS.md`, lines 169-170 (the Create draft's item 5 replaces lines 165-170 whole; change 1's item 13 and `qd7w`'s item 1 take the other words):

```
marks it Accepted, moves its line out from under `* Proposed` and writes the
replacements, in a commit of its own.
```

"writes the replacements" is what `zvqv` invalidates: a replacement in an accepted record is a successor of it. Replacement: the Create draft's item 5, "accepts the record and its successors in one change", with "a successor for each record that holds a sentence it invalidates" in its first sentence.

5. `docs/ubiquitous-language/ul-20261015-4pyj-record-change.org`, line 5 (`UL-20261015-4pyj: Record change`):

```
Creating, superseding, retiring or clarifying a record.
```

Replacement, in its successor:

```
Creating, superseding or retiring a record.
```

Whether revising a proposed record is a record change is open (below).

6. `docs/ubiquitous-language/ul-20261015-yr9q-clarification.org`, lines 5-6 (`UL-20261015-yr9q: Clarification`), the whole record:

```
An in-place edit to a record's wording that keeps its intent, as the record
keeper decides.
```

Replacement: none; the record is retired, there being no clarification. The Create draft's item 11 holds the alternative, keeping the word for the revising of a proposed record; the agreed verb for that is "revise" (`rework.org` line 57), so the word would name nothing. Its line in `docs/ubiquitous-language.org` (line 24) goes with it.

7. `docs/user-workflows/uw-20261014-q1yj-clarify-a-record.org`, the whole record (`UW-20261014-q1yj: Clarify a record`), lines 1 and 8-10:

```
* UW-20261014-q1yj Clarify a record
```

```
** Trigger
The record keeper finds that a standing record's wording falls short of its
intent.
```

Replacement: none; the record is retired. A wording that falls short of its intent is a trigger of `Supersede a record`'s successor. Its line in `docs/user-workflows.org` (line 5) goes with it.

8. `docs/features/f-20261015-jgec-a-clarification-comes-with-an-assessment-of-the-records-intent.org`, the whole record (`F-20261015-jgec: A clarification comes with an assessment of the record's intent`), lines 1 and 5-7:

```
* F-20261015-jgec A clarification comes with an assessment of the record's intent
```

```
1. When the record keeper asks for an in-place edit of a record, the agent
   shall assess whether the record's intent is kept, and how it changes if
   not.
```

Replacement: none for §1, §3, §4, §5 and §6; `dissolve/map.md` (the situation framed under `jgec`) keeps §2, naming each citation that would read wrong, as the invalidated sentences that `Supersede a record` step 2 finds. Its line in `docs/features.org` (line 9) goes with it.

9. `docs/user-workflows/uw-20261014-wewg-supersede-a-record.org` (`UW-20261014-wewg: Supersede a record`), lines 13-15, the success guarantee:

```
The successor is written and listed in its projection; the old record's
status refers to its successor and is the only change to it; every citation of
the old record outside a plan points at the successor.
```

Replacement, in its use case successor (change 1's list takes "listed in its projection"):

```
The successor is written; the old record's status refers to its successor
and is the only change to it; every standing record outside a plan that
cited the old record is superseded by one that cites the successor.
```

Line 21, step 5:

```
*** 5. Agent marks the successor accepted, moves its line out from under the projection's Proposed heading, sets the old record's status, removes the old record's line from the projection, and sweeps the old record's citations
```

Replacement (change 1's list takes the projection's lines): "and sweeps the old record's citations" becomes "and sweeps the old record's citations, each citing record superseded by a successor that carries the repointed citation, in the same change".

Lines 23-26, extension 1a:

```
*** 1a. Record keeper asks for an in-place edit instead
**** 1a1. Agent assesses whether the record's intent is kept, and how it changes if not
**** 1a2. Record keeper decides the intent is kept: Clarify a record ([[./uw-20261014-q1yj-clarify-a-record.org][UW-20261014-q1yj: Clarify a record]]); the use case ends
**** 1a3. Record keeper decides the intent changes; continue at 2
```

Replacement: none; the extension goes.

10. `docs/user-workflows/uw-20261014-c2yr-redefine-a-term.org` (`UW-20261014-c2yr: Redefine a term`), lines 25-28:

```
*** 8. Agent supersedes the term's record, writes every replacement in one pass, and counts again
** Extensions
*** 1a. The meaning stays, and only the definition's wording falls short
**** 1a1. Clarify a record ([[./uw-20261014-q1yj-clarify-a-record.org][UW-20261014-q1yj: Clarify a record]]); the use case ends
```

Replacement: step 8 becomes "Agent supersedes the term's record, and each record that holds an invalidated sentence, in one change, and counts again"; extension 1a goes (a definition whose wording falls short is superseded like any other, from step 2).

11. `docs/user-workflows/uw-20261014-svb1-rename-a-term.org` (`UW-20261014-svb1: Rename a term`), line 22:

```
*** 6. Agent replaces every occurrence in one pass, and counts again
```

Replacement:

```
*** 6. Agent supersedes the term's record and each record that holds an occurrence, in one change, and counts again
```

`rework.org` line 122 plans to rename `UL-20261015-jvrn: Term` "a clarification of its title, through" this use case; under `zvqv` that rename is a successor (`rework-material/todo.md` lists the conflict).

12. `docs/architectural-decisions/adr-20261015-dytn-each-term-is-a-record-of-its-own.org` (`ADR-20261015-dytn: Each term is a record of its own`), line 21, §Consequences:

```
A rename that keeps a term's meaning is a clarification of its title. The
```

Replacement, in its successor: "A rename supersedes the term's record too. The".

13. `docs/architectural-decisions/adr-20261026-y9zt-a-record-refers-to-another-record-by-an-org-link-to-its-file.org` (`ADR-20261026-y9zt: A record refers to another record by an org link to its file`), lines 21-22, §Consequences:

```
refers to its successor by a link. A clarification that gives a record a new
title renames its file, and every link to it changes with its citations. A
```

Replacement: none yet. The sentence is also false under `0x9q` (a record has no file), and `y9zt` as a whole waits on how a record's text writes a reference (change 1's item 22).

14. `docs/features/f-20261027-v2mt-a-sweep-repoints-or-removes-citations-and-leaves-plans-as-written.org` (`F-20261027-v2mt: A sweep repoints or removes citations, and leaves plans as written`), lines 6-8, 12-16:

```
1. When a supersede is agreed, the agent shall repoint every citation of
   the old record outside a plan to the successor that carries what the
   citation meant.
```

```
3. When a retirement is agreed, the agent shall remove every citation of
   the record outside a plan, and reword the sentence that held it so that
   it still reads true.
4. When a clarification gives a record a new title, the agent shall carry
   the new title into every citation of the record outside a plan.
```

§1 and §3 edit the citing record in place, which `zvqv` rules out for an accepted one; §4 has no clarification to follow. Replacement, in the records that dissolve the feature (`dissolve/map.md`): §1 and §3 hold with "in a successor of each accepted record that holds it, in the same change" added; §4 goes.

15. `docs/features/f-20261114-18sq-the-agent-brings-the-record-keeper-at-most-one-situation-at-a-time-as-an-example-played-out-in-steps.org` (`F-20261114-18sq: The agent brings the record keeper at most one situation at a time, as an example played out in steps`), lines 10-16, the example under §1:

```
   - The one where the agent is unsure of a clarification's intent
     A clarification of a record is drafted.
     1. The agent is unsure whether a clarification keeps a record's
        intent.
     2. The agent cites the step of
        [[../user-workflows/uw-20261014-q1yj-clarify-a-record.org][UW-20261014-q1yj: Clarify a record]]
        where the record keeper decides it.
```

Replacement, in its successor (under `zvqv`, changing an example supersedes too):

```
   - The one where the agent is unsure what a successor should keep
     A successor of a record is drafted.
     1. The agent is unsure which of the record's sections the successor
        carries over.
     2. The agent cites the step of
        [[../user-workflows/uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]]
        where the record keeper agrees.
```

16. `docs/user-workflows/uw-20261028-838j-answer-a-question-the-agent-raises.org` (`UW-20261028-838j: Answer a question the agent raises`), line 19, the trigger:

```
The agent's work — a plan, a feature, a brainstorm, a clarification — comes
```

Replacement: "The agent's work — a plan, a feature, a brainstorm — comes".

Line 46, extension 7a1:

```
**** 7a1. Agent raises it as a record change ([[./uw-20261014-8c8f-create-a-record.org][UW-20261014-8c8f: Create a record]]; [[./uw-20261014-wewg-supersede-a-record.org][UW-20261014-wewg: Supersede a record]]; [[./uw-20261014-q1yj-clarify-a-record.org][UW-20261014-q1yj: Clarify a record]])
```

Replacement: the citation of `Clarify a record` goes (the Create draft's item 10 repoints the first).

17. `docs/user-workflows/uw-20261014-8c8f-create-a-record.org` (`UW-20261014-8c8f: Create a record`), line 22:

```
*** 6. Agent marks the record accepted, moves its line out from under the projection's Proposed heading, and writes the replacements
```

"writes the replacements" is `zvqv`'s, as in item 4. Replacement: the Create draft's `UC-20261128-4wsa: Agree to a record change` §4, which accepts every proposed record of the change and supersedes every record it supersedes, the successors of the records that hold an invalidated sentence included, in one change.

Checked and not invalidated: `UL-20261015-hw61: Sweep` ("One pass … that carries an agreed change … into every sentence it reaches": a sweep now writes successors, and is still one pass); `UL-20261015-sc9n: Superseded` ("Its text stands as written"); `UL-20261015-qzvs: Proposed` (a proposed record is revised, and is still written for the record keeper's agreement); `ADR-20261026-77gd` §Consequences (an identity never reused, which `zvqv` keeps); `UW-20261014-c2yr` and `UW-20261014-svb1` success guarantees (superseded records stay as written, which they already except); `docs/vision.org` (no word on how a record changes).

### `ADR-20261128-agq7: Keep the history of the records as the time each record was written and a node for each status change`

None. Nothing under `docs/` or in `AGENTS.md` says how a record's status or its history is kept, beyond the drawer that change 1's item 3 replaces with "A record's status is held in the records database, and a successor has an edge to each record it supersedes.", which holds under `agq7`.

### `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`

These were listed in change 1's `.md` under "Invalidated by change 2"; they are `qd7w`'s.

1. `AGENTS.md`, lines 165-166 and 169-170 (after change 1's item 13 and the projection feature's list; the Create draft's item 5 replaces lines 165-170 whole):

```
`* Proposed`, committed alone, and then shown to the record keeper with every
```

```
marks it Accepted, moves its line out from under `* Proposed` and writes the
replacements, in a commit of its own.
```

Replacement: "committed alone" goes, and "in a commit of its own" becomes "as a record change of its own". ("writes the replacements" is `zvqv`'s, item 4.)

2. `AGENTS.md`, lines 172-174:

```
A record change is committed on its own, and a proposal in a commit before the
one that accepts or rejects it (`ADR-20261015-70tz: A record change is one commit of its
own`).
```

Replacement:

```
A record change is written to the records database under one stamp of its own (`ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`).
```

The order, a proposal before the change that accepts it, is `BR-20261128-wppm: A record takes at most one status change in a change` in the Create draft. "or rejects it" goes with the sentence; "rejects" is `UL-20261128-x9mt: Abandoned`'s to replace, as the Create draft's item 6c does in `ADR-20261015-70tz`.

Checked and not invalidated: `ADR-20261026-77gd` §Consequences, lines 24-25 ("each dated by the commit that first added its file": what was done to the numbered records); `ADR-20261015-v56a`, `ADR-20261029-cfj8`, `ADR-20261019-71m6` (commits of the realization and the evals); `AGENTS.md` lines 538-560 (the git index, for the realization); `UW-20261014-c2yr` step 8 and `UW-20261014-svb1` step 6, "in one pass" (one record change under one stamp is one pass; `dissolve/map.md` sends "In one pass" to `qd7w`).

### `ADR-20261128-szsy: Take each record change's stamp from Relate's clock, through one clock node`

None. No record and no line of `AGENTS.md` says where a time or a point of the records comes from.

### `ADR-20261128-4smt: Pass each stamp between the service and its clients as a string, to the nanosecond`

None. No record and no line of `AGENTS.md` says how a point of the records is passed.

## Open: a record change and the point of the records it is based on

Moved here from change 1's `.md` on 2026-11-28: it bears on this change (a point of the records is a stamp, under `qd7w` and `szsy`). Not decided; no record says it (record keeper, 2026-11-28: "maybe").

We are in `UW-20261014-8c8f §5, §6: Create a record`.
- §5: the record keeper agrees
- §6: the agent marks the record accepted, moves its line out from under the projection's Proposed heading, and writes the replacements

`ADR-20261128-dpfk §Decision, §Consequences: Manage concurrent access to the records through a service we ship`
- §Decision: the service applies each record change, however many records it writes, as one transaction
- §Consequences: a record change is checked against the records as they stand when the service applies it

This change's drafts, not proposed and so given by what they say: a point of the records is the stamp of a change (`Write each record change to the records database under one stamp of its own`), taken from the clock node (`Take each record change's stamp from Relate's clock, through one clock node`).

What the service does today: each change takes its stamp from the clock node in its own transaction (`service/lib/recs_service/writer.ex`, the `@stamp` statement, lines 6-12: `datetime.statement()`, or the clock's `last` plus one nanosecond), and the write rules run against the records at that stamp. `service/priv/rules/supersedes_standing.cypher` refuses accepting a successor whose predecessor is no longer Accepted at the stamp. No rule looks at a record the change only cites, and no change says which point it was written against.

The situation: the record keeper agrees to a record change written against the records as they stood at one point, and by the time it reaches the records database another teammate's change has altered a record it rests on.

The one where Mara redefines Projection while Ola's successor waits
Ola has a proposed successor of `Create a record` whose step 3 uses `UL-20261015-xjgm: Projection`, written at 2026-12-01T09:10:04.118204551Z; she drafted it from the records as of that point. The clock node's `last` is 2026-12-01T09:10:04.118204551Z.

Under (a), a record change names no point:
1. Mara writes a successor of `Projection` that redefines it, and it is accepted at 2026-12-01T09:20:31.902114007Z.
2. Ola agrees to her successor of `Create a record` at 2026-12-01T09:45:12.330571240Z, and the acceptance is sent.
3. The service stamps the acceptance 2026-12-01T09:45:12.330571240Z and runs the write rules; `Create a record` is still Accepted, so `supersedes_standing` passes, and nothing looks at `Projection`.
4. Ola's successor stands, its step 3 using the `Projection` that Mara's successor replaced; `check citations` lists it later, and no one is told at step 3.

Under (b), a record change names the point it is based on, and the service flags it when the clock has moved past that point:
1. Mara writes a successor of `Projection` that redefines it, and it is accepted at 2026-12-01T09:20:31.902114007Z.
2. Ola agrees to her successor of `Create a record` at 2026-12-01T09:45:12.330571240Z, and the acceptance is sent naming 2026-12-01T09:10:04.118204551Z as the point it is based on.
3. The service reads the clock node's `last`, 2026-12-01T09:20:31.902114007Z, which is past 2026-12-01T09:10:04.118204551Z.
4. The service flags Ola's acceptance as possibly no longer appropriate, and it must be looked at before it stands.

Question: at step 3, does a record change name the point of the records it is based on, with the service flagging it when the clock has moved past that point (b), or is it checked against the records as they stand when the service applies it, as today (a)?

Also open:
- Under (b), whether any change since the point flags it, or only a change to a record the change rests on: in a team, the clock moves with every teammate's change.
- Under (b), what a flagged change becomes: refused, held for a look, or written and marked.
- Under (b), which point an acceptance names, when the proposal and the acceptance are two record changes.

## Also open

- Whether revising a proposed record is a record change (`zvqv`'s item 5: `UL-20261015-4pyj: Record change` lists creating, superseding and retiring).
- `qd7w` §Consequences, "who sent it, and why, is recorded nowhere, which we accept": no reason line is decided (`rework.org` lines 138, 167); who sent a change is not.
- `rework-material/todo.md` holds `zvqv` back ("Take it as a change of its own, after changes 1–3"); it stays in this file, and the record keeper decides whether it is proposed apart.
- Whether "a record is never edited" and "an identifier is never reused" are business rules rather than architectural decisions (`rework-material/todo.md`); it bears on `zvqv`.
- "Point of the records" as a UL term (`rework-material/todo.md`); `qd7w`, `szsy` and `4smt` use the words, with no UL record behind them, as `rework.org` does.

## Dry run

Run 2026-11-28 on a throwaway store in the session's scratchpad, never the standing one. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` (no refusals); the service ran against it with `RECS_STORE=<scratch>/store RECS_PORT=4791 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17688 mix run --no-halt`. `rework-material/drafts/ul-abandoned.json` was proposed and accepted into it, then `change-1-records-in-relate.json` proposed and its seven records accepted, each change exit 0. Each check ran from `recs_db/` with `./recs-db --service http://127.0.0.1:4791 check form <file>`; the second file joined change 2 and `use-cases/create/create-a-record.json` into one list.

```
== change 2 (5 records): change-2-history-in-the-graph.json
The change would be applied; nothing was written.
exit 0
== change 2 + create-a-record.json (20 records)
The change would be applied; nothing was written.
exit 0
== create-a-record.json alone
The service refused the change:
  referenced_record_exists
    record: UC-20261128-4wsa, referenced: ADR-20261128-qd7w
exit 1
```

The third run is expected: the Create draft cites `qd7w` §Decision, which is in change 2. No change-2 identifier the Create draft cites changed or went, so `create-a-record.json` is unchanged. A control, change 2 with `szsy` citing a `qd7w` §Rationale that does not exist, was refused by `cited_section_exists`, so the rules were live. The service was stopped by its pid, and no `relate serve` is left.
