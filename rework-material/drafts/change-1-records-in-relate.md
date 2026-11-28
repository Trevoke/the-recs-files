# Change 1: successors to ADR-20261015-0v6s, and the service records (draft, not proposed)

One change: both successors of 0v6s must be written in the same change, since the service refuses a successor to a record no longer Accepted.

The projection question is settled (record keeper, 2026-11-28, option (a)): a projection is a read the service answers and no projection is kept as a file. `ADR-20261128-1kjw` carries the knowledge base alone.

The projection is not an architectural decision (record keeper, 2026-11-28): it is a feature of the system, and the architectural decision is that the records are stored in the graph (`ADR-20261128-0x9q`). The draft `ADR-20261128-vmdx: Answer a projection as a read of the service, and keep none as a file` is removed from this change, in this file and in the `.json`. Its behaviour lands in the use case and spokes outlined in the report (a use case for reading a category's records, and its UI record); nothing of that is drafted yet, since the form of a use case is not agreed. The sentences the projection decision falsifies are kept further down this file, and now fall to that projection feature, not to any record of this change.

Revised 2026-11-28 after the record keeper read the change (kept in this redraft):
- `0x9q`'s context is that the records form a graph, and the trade-offs of where and how to store it: Relate, as opposed to plain text, the previous version having been a graph stored in plain text. Where a project keeps its records database is the project's to decide; the recs files only recommend keeping it apart (`rework.org`).
- `1kjw`'s reason is that an entry holds code, and org's source blocks run code and write the result into the file, like a notebook and more portable. The skills being in markdown stays out.
- `dpfk`'s context is concurrent access by a team to one graph, each record change applied as one transaction.
- `2r7w` keeps the record keeper's reason: concurrency and parallelism are tricky, and Erlang and Elixir build in patterns and tooling that make them close to trivial.

Redrafted 2026-11-28 against the published examples (knowledge base, `Published ADRs state the forces a decision answers, the one choice made, and what that choice brings`, last section, and `ADR guidance gives the context the forces, the decision one active choice, and the consequences all that follows`):
- Each Context states the forces as facts and the options open, each described by what it does to those forces, with no praise of the option chosen. Where the record keeper's own view is a reason (`2r7w`), it is stated as their view, as Reed asks.
- Each Decision is one choice, "We will …", with no argument in it.
- Each Consequences is what follows from that choice and would be false under another option, gains and costs, each cost said to be accepted. A fact a later record of this change starts from is stated first in the consequences of the record it follows from (Nygard: "The consequences of one ADR are very likely to become the context for subsequent ADRs").
- The separable choices in `0x9q`, `dpfk` and `2r7w` are split into candidate records of their own (below). The record keeper decides which splits stand.

A reference to another record inside a record's text is carried by an edge, and the text describes the record rather than naming it, as the earlier drafts did: how a record's text writes a reference is open (`rework-material/todo.md`, "References inside a record's text, now that records have no file").

## Files

- `change-1-records-in-relate.json`: the eight records both location options share, with `dpfk` under title option (a). It is change 1 under location option (b).
- `change-1-location-adr.json`: `ADR-20261128-81jq` alone. Change 1 under location option (a) is both files, proposed as one change.
- `change-1-dpfk-imperative-title.json`: `ADR-20261128-dpfk` under title option (b), to stand in for the `dpfk` of the first file. It differs from it in its title alone.

## The records of this change

| Record | Title | Supersedes | Modelled on |
|---|---|---|---|
| `ADR-20261128-0x9q` | Store the graph of the records in a Relate database | `ADR-20261015-0v6s` | Arachne 003 (Datomic-based Configuration) |
| `ADR-20261128-1kjw` | Write the knowledge base in org | `ADR-20261015-0v6s` | adr-tools 0004 (Markdown format) |
| `ADR-20261128-81jq` (location option (a) only) | Recommend that a project keep its records database apart from its repository | | GOV.UK 0023 (Use separate data repository) |
| `ADR-20261128-bt47` (split from `dpfk`) | Run relate serve as the one writer of the records database | | GOV.UK 0018 (Use RDS instead of provisioned EC2 databases) |
| `ADR-20261128-dpfk` | (title option (a) or (b), below) | | GOV.UK 0019 (Centralise MySQL Databases) |
| `ADR-20261128-dwfj` (split from `dpfk`) | Hold the write rules in the records service | | Arachne 003 |
| `ADR-20261128-gqnp` (split from `dpfk`) | Read the records only through the records service | | GOV.UK 0019 |
| `ADR-20261128-jkhk` (split from `2r7w`) | Serve the records service over HTTP | | adr-tools 0002 (Implement as shell scripts) |
| `ADR-20261128-2r7w` | Write the records service in Elixir | | adr-tools 0002 |

New identifiers drawn for the splits: `81jq`, `bt47`, `dwfj`, `gqnp`, `jkhk`, each checked unused under `docs/`, `rework-material/` and `rework.org`.

## The splits, for the record keeper to decide

Each split is a choice the draft it came from bundled. One line each: why it is a choice of its own, and what happens if it is folded back.

- `ADR-20261128-81jq` (from `0x9q`'s Decision, "where a project keeps its records database … we will recommend keeping it apart"): it has its own forces (a copy in each checkout that git cannot merge, a `.rl` copied under a writer failing to open, projects that run on one machine or a host of their own) and its own cost (each project arranges saving and backup). Folded back, `0x9q` decides two things, and its consequences carry the reason for a recommendation its context never prepares, as the measurement found. This is open point 1, below.
- `ADR-20261128-bt47` (from `dpfk`'s "We will run =relate serve --bolt= as the one writer"): it would hold with no service at all, every client writing to `relate serve` itself, and `rework.org` decided it apart ("The one writer: try =relate serve="). Folded back, `dpfk` decides both which process writes and what stands in front of it, and its context has to carry Relate's three openers beside the team's concurrency.
- `ADR-20261128-dwfj` (from `dpfk`'s "holds the write rules"): it has options of its own (each client, a Relate extension, the service) and a why `rework.org` gives apart ("The write rules live in the service, not in recs-db nor in a Relate extension"). Folded back, `dpfk`'s decision carries its own argument again ("so every client that sends it a request meets the same ones"), Reed's sign of a context short of a force.
- `ADR-20261128-gqnp` (from `dpfk`'s "holds … the reads" and "recs-db reaches the records only through the service"): it was decided apart in `rework.org` ("Every read goes through the service too … no read-only =relate serve --mcp= beside it"), against an option of its own, a read-only follower. Folded back, `dpfk`'s "only client" decides reads as well as writes, and its context never names the follower it rules out.
- `ADR-20261128-jkhk` (from `2r7w`'s "as a small web server"): it is the service's interface, which the measurement found the language record's context does not prepare, and it has options of its own (HTTP, MCP, Bolt). Folded back, `2r7w` decides the interface with no force for it. It could instead be dropped from this change while "Teammates and their agents reach it (probably through an MCP server)" (`rework.org`) stays open; then no record decides the interface yet.

Kept in the draft they came from, not split:
- `dpfk`'s "shipped with the recs files": it is in the title the record keeper chose ("a service we ship"); split off, the title would name a choice its record does not make.
- `dpfk`'s "each record change, however many records it writes, as one transaction": it is how the service manages concurrent access, the record keeper's own statement of `dpfk`.
- `0x9q`'s shape of the store (each record a node, each section a node, each citation an edge naming its sections, each successor an edge to what it supersedes): the one structure the choice requires, which Arachne 003 and GOV.UK 0018 keep in their decisions.

Dropped, as not architectural decisions: none beyond the earlier cut (the behaviour cut from `dpfk`, kept below under it).

## Open for the record keeper: two points, both options drafted

1. The location recommendation.
   - (a) A separate record, `ADR-20261128-81jq: Recommend that a project keep its records database apart from its repository`, proposed with this change (`change-1-records-in-relate.json` and `change-1-location-adr.json`).
   - (b) Dropped from the records of this change, left to documentation or to a UI record (what the recs files tell a person who sets up a records database); `change-1-records-in-relate.json` alone. Its reason (a copy in each checkout that git cannot merge) is then held by no record. Either way `0x9q` no longer carries it.
2. `dpfk`'s title.
   - (a) The record keeper's wording: "Concurrent access to the records is managed by a service we ship" (`change-1-records-in-relate.json`).
   - (b) An imperative, as the other titles are and Reed asks: "Manage concurrent access to the records through a service we ship" (`change-1-dpfk-imperative-title.json`).

Also open:
- `0x9q`'s Context names the options on disk (plain text, a store re-parsed from the files, a Relate database holding the records). A relational store or another graph store is not named: nothing on disk says either was weighed, and writing one in would be Zimmermann's "Dummy Alternative".
- `rework.org` decides that recs-db is written in Elixir too ("Two things ship, both built from this repository in Elixir"); no record of this change decides recs-db's language.
- `ADR-20261128-6w7y: Act through an LLM agent that the skills instruct` (the Create draft) says "the service holds the write rules"; if `dwfj` stands, that sentence rests on it, and the Create draft has no edge to it yet.

## ADR-20261128-0x9q: Store the graph of the records in a Relate database

Supersedes: ADR-20261015-0v6s

Status on proposal: Proposed

Modelled on: Arachne 003, "Datomic-based Configuration": a store choice whose context draws the need from what came before, states the options and what each does to the needs, keeps the one structure the store requires in the decision, and lists the dependency the choice imposes on every user. GOV.UK 0018 for describing the chosen option by what it changes rather than by its features.

```org
* ADR-20261128-0x9q Store the graph of the records in a Relate database
** Context
Records cite one another, a citation can name the sections of the record it
cites, such as a step, an extension or a requirement, and a successor
supersedes one or more records. The records and their citations form a graph.
What cites a record, or a section of it, and what cites that in turn, is asked
of the graph to find what a record change affects and what several questions
lead back to.

The recs files have kept this graph in plain text: each record an org file,
its status and the records it supersedes in a property drawer, each citation
an org link in its text. Plain text opens in any editor and diffs in git. What
cites a record is found there by searching the text for its identifier, one
search for each hop. Org reads a heading, a property and a link whole on one
line, so a record whose heading or property wraps loses its status.

A Relate store re-parsed from those files, as this project's recs-db builds
with its =sync= command, answers a query that follows citations, over a second
copy of every record that is out of step with the files from a file's change
until the next re-parse.

A Relate database that holds the records themselves answers what cites a
record, to as many hops as a query names, in one Cypher query, and holds each
record once; no editor or diff shows what it holds. The Stone prototype's
whole corpus, 883 nodes and 1,855 edges, was a 1.4 MB Relate file, and a
two-hop query from one record ran in 7 ms.
** Decision
We will store the graph of the records in a Relate database, the records
database: each record a node with its fields as properties, each section a
node of its own linked from its record, each citation an edge that names the
sections it cites, and an edge from each successor to each record it
supersedes.
** Consequences
What cites a record, or a section of it, is found by following edges, to as
many hops as a query asks. Each record is held once, in the records database.
A record's status and the records it supersedes are a property and edges,
which no line break in its text can lose.

A record is read and written through a client of the records database; no
editor, diff or git history shows it, a cost we accept. Relate keeps no
history of a store, so the history of the records is kept in the graph or not
at all. Every project that adopts the recs files keeps its records in a Relate
database, and takes Relate as a dependency. Relate lets one connection open a
store for writing and refuses a second with =storage locked=, so every write
to the records goes through one opener.
```

Edges:

- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-aycy (Citation)
- from §Context: uses UL-20261027-1z2h (Section)
- from §Context: uses UL-20261015-5wrg (Successor)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261026-3m08 (Identifier)
- from §Decision: uses UL-20261015-0twc (Record)
- from §Decision: uses UL-20261015-aycy (Citation)
- from §Decision: uses UL-20261027-1z2h (Section)
- from §Decision: uses UL-20261015-5wrg (Successor)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261027-1z2h (Section)

What changed from the last draft:
- Context: was the graph, how plain text holds it, and what Relate is. Now the need the store must meet (what cites a record or a section, hop after hop, for what a record change affects and what questions lead back to), plain text and what it does to that need (a search per hop; a wrapped heading or property loses a status), the store re-parsed from the files as this project's recs-db builds it (a second copy, out of step until the next re-parse), and a Relate database holding the records, described by what it does (one query to any number of hops, each record once, no editor or diff), with the Stone prototype's measured size and query time.
- Decision: "Where a project keeps its records database, and how it saves it, is the project's to decide; we will recommend keeping it apart from the repository." is gone: open point 1.
- Consequences: "A records database kept in a repository is copied into each checkout, and git cannot merge two copies of it" went with the location (to `81jq`'s Context under (a)). "The skills, the knowledge base and AGENTS.md are not records, and are not in the records database" is gone: it would hold under any option. Added: each record held once; a status no line break can lose; git history no longer shows a record, as a cost accepted; Relate keeps no history of a store, so the history of the records is in the graph or nowhere (the fact change 2's `qd7w` starts from); Relate as a dependency of every project that adopts the recs files; Relate's one writing connection (the fact `bt47` starts from).
- Edges: added §Context uses UL-20261015-5wrg (Successor), UL-20261015-4pyj (Record change) and UL-20261026-3m08 (Identifier), all now in the text. The §Consequences edges are unchanged.

## ADR-20261128-1kjw: Write the knowledge base in org

Supersedes: ADR-20261015-0v6s

Status on proposal: Proposed

Modelled on: adr-tools 0004, "Markdown format": a file-format choice whose context lists what the format must do and what pulls against it. Backstage 014 for opening on what changed since the record it replaces.

```org
* ADR-20261128-1kjw Write the knowledge base in org
** Context
The records, their projections and the knowledge base have been written in
org, and the records move to the records database. The knowledge base holds
what the project has established about its subject and its tools, each entry
under a heading that says what it establishes, and is cited by that heading.
Its entries are files in the repository.

An entry carries the code that shows what it establishes and the output a run
of that code produced, and the entries hold code in several languages: shell,
Python, Elixir and Cypher. An entry's output is the output of its code only
while the code is rerun whenever what it measures changes.

Org has source blocks, each holding code in a named language; org-babel, in
Emacs, runs a block in any language it is set up for and writes the result
into the file under the block. An org file is plain text, which any editor
opens. Markdown's fenced blocks hold code and output as text, and CommonMark
defines no way to run one. A Jupyter notebook runs its cells and keeps each
output with its cell, in a JSON file run by one kernel, and so in one
language; an editor shows it as JSON.
** Decision
We will write the knowledge base in org, with an entry's code in source
blocks.
** Consequences
An entry's code is run where it stands, in whichever of its languages, and its
output is written beside it in the same file. Running it takes Emacs with
org-babel; reading it takes any editor, and a reader without Emacs reruns the
code by hand. Views that render only markdown show org less well, a cost we
accept. Org ends a heading, a property, a table row and a keyword line at the
end of the line, and breaks a link's target at a line break, so each is
written on one line however long it runs.
```

Edges:

- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-xjgm (Projection)
- from §Context: uses UL-20261015-aycy (Citation)
- from §Context: cites ADR-20261128-0x9q §Decision (Store the graph of the records in a Relate database)

What changed from the last draft:
- Context: opens on what the record before it decided and what changes (the records move to the records database). The need is now stated as a need: an entry's output is its code's output only while the code is rerun, and the entries hold code in four languages. The options are stated by what they do to that need: org's source blocks run in any language org-babel is set up for and write the result into the file; markdown's fenced blocks hold code and output as text and CommonMark runs none; a Jupyter notebook runs and keeps output, one kernel and so one language to a notebook, and an editor shows it as JSON (the record keeper's "like a notebook, more portable").
- Decision: unchanged.
- Consequences: adds "in whichever of its languages", that a reader without Emacs reruns the code by hand, and that the markdown-only views are a cost accepted.
- Edges: added §Context uses UL-20261015-0twc (Record) and UL-20261015-xjgm (Projection), and §Context cites `ADR-20261128-0x9q` §Decision ("the records move to the records database").

## ADR-20261128-81jq: Recommend that a project keep its records database apart from its repository

Location option (a) only. New: split from `0x9q`'s Decision.

Status on proposal: Proposed

Modelled on: GOV.UK 0023, "Use separate data repository": where data is kept is a record of its own, its context the facts that bear on the place, its consequences the gain, the work created and the cost each build bears.

```org
* ADR-20261128-81jq Recommend that a project keep its records database apart from its repository
** Context
The records database is a Relate store, which is a single =.rl= file or a
directory. A store kept inside a project's repository is copied into every
checkout and worktree of it, and git, which merges text line by line, cannot
merge two copies of a store. A byte copy of a =.rl= file taken by another
process while the writer commits failed to open 36 times in 40; copies of a
directory store taken the same way opened 30 times in 30. This project's
earlier store, =.relate_recs.rl=, sits in the root of its checkout, and
=.gitignore= holds it.

Projects differ in where they run: one person may run everything on one
machine, and a team may run the store on a host of its own. Nothing in the
recs files saves or backs up the records database for now.

The recs files could fix one place for every project, apart from its
repository, and say how it is saved and backed up; they could say nothing of
where it is kept; or they could leave the place to each project and say where
they would keep it.
** Decision
We will leave where a project keeps its records database, and how it saves and
backs it up, to the project, and recommend keeping it apart from the project's
repository.
** Consequences
A project may keep its records database in its repository, and then holds a
copy of it in each checkout that git cannot merge, by its own choice. Each
project arranges how its records database is saved and backed up, and the recs
files ship nothing that does it, a cost we accept for now. The recommendation
is advice: no write rule checks where a records database is kept.
```

Edges:

- from §Context: cites ADR-20261128-0x9q §Decision (Store the graph of the records in a Relate database)

What it carries:
- Context: what a records database is (a `.rl` file or a directory), what a repository does to it (a copy in each checkout and worktree, which git cannot merge), what a copy taken under a writer does (36 failures in 40 for a `.rl`, 30 clean in 30 for a directory), this project's own store in its checkout and `.gitignore`, how projects differ, that nothing saves or backs up the records database for now, and the three options.
- Decision: the record keeper's direction (`rework.org`, 2026-11-28), as one choice.
- Consequences: a project that keeps it in its repository bears the copies; each project arranges saving and backup, a cost accepted; no write rule checks the place.
- Edges: §Context cites `ADR-20261128-0x9q` §Decision ("The records database").

## ADR-20261128-bt47: Run relate serve as the one writer of the records database

New: split from `dpfk`'s Decision.

Status on proposal: Proposed

Modelled on: GOV.UK 0018, "Use RDS instead of provisioned EC2 databases": the options described by what each would change, the choice in one sentence, and consequences that are work created and constraints taken on.

```org
* ADR-20261128-bt47 Run relate serve as the one writer of the records database
** Context
Relate lets one connection open a store for writing, whether the second opener
is another process or the same one, and the second fails at once with
=storage locked=. The record keeper may be a team, whose teammates and their
agents read the records and send record changes from more than one machine.

Three openers can hold the records database for writing. A process that opens
it in-process, through the =relate= Python package, writes for itself alone,
and others reach the records only through that process. =relate run=, which
runs a Relate extension, opens the store itself and drives it over MCP on
standard input and output, for the one extension it runs. =relate serve= opens
the store in a process of its own and serves it over Bolt, MCP and HTTP to any
client that reaches its address, behind one =--auth= credential; it runs in
the foreground until a signal, and Relate ships nothing that starts or
restarts it.
** Decision
We will run =relate serve --bolt= as the one writer of the records database.
** Consequences
Any client that reaches its address can read and write the records over Bolt,
from any machine. Several clients can hold write transactions at once, and two
transactions that write one node conflict: one fails with
=Neo.TransientError.Transaction.Outdated= and must be retried, and a long
transaction beside a steady stream of short ones keeps losing the conflict.
Whatever starts =relate serve= must also restart it. A Relate extension cannot
write beside it, since =relate run= is refused while a writing =relate serve=
holds the store.
```

Edges:

- from §Context: uses UL-20261015-5dhq (Record keeper)
- from §Context: uses UL-20261015-3h0t (Agent)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: cites ADR-20261128-0x9q §Consequences (Store the graph of the records in a Relate database)
- from §Consequences: uses UL-20261015-0twc (Record)

What it carries:
- Context: Relate's one writing connection, opening on `0x9q`'s last consequence; the team on more than one machine; the three openers Relate gives (the `relate` Python package in-process, `relate run` for an extension, `relate serve`), each by what it does to who can write and from where.
- Decision: `dpfk`'s first clause, alone.
- Consequences: any client can write over Bolt from any machine; so several can hold write transactions at once, and two that write one node conflict, a long one losing to short ones (the fact `dpfk` starts from); whatever starts `relate serve` restarts it; no Relate extension can write beside it (the fact `dwfj` starts from).

## ADR-20261128-dpfk: Concurrent access to the records is managed by a service we ship (title option (a))

Title: open point 2; the `.json` carries option (a), `change-1-dpfk-imperative-title.json` option (b).

Status on proposal: Proposed

Modelled on: GOV.UK 0019, "Centralise MySQL Databases": a service-boundary choice whose options are stated with what each does, and whose consequences state the risk and say it is accepted.

Under title option (b) the heading reads:

```org
* ADR-20261128-dpfk Manage concurrent access to the records through a service we ship
```

and nothing else changes.

```org
* ADR-20261128-dpfk Concurrent access to the records is managed by a service we ship
** Context
The record keeper may be a team: teammates and their agents read the one graph
of the records and propose record changes to it at the same time, and a record
change can write several records and status changes at once. =relate serve= is
the one writer of the records database, and two transactions that write one
node conflict, one failing and having to be retried. A long transaction beside
a steady stream of short writes kept losing the conflict, and committed only
once they stopped, 31 seconds in the longest run.

Each client of =relate serve= could send its own record changes, each as a
transaction, and retry its own conflicts; a long record change then retries
for as long as short ones keep committing, and every client carries its own
retry. A service in front of =relate serve= as its only client receives every
record change, and decides the order between those sent at the same time.
** Decision
We will put a service, shipped with the recs files, in front of the writing
=relate serve= as its only client, and have it apply each record change,
however many records it writes, as one transaction.
** Consequences
A record change is written whole or not at all. Conflicts between record
changes sent at the same time are the service's to manage, and no client
retries. A record change is checked against the records as they stand when the
service applies it. Every record change passes through the service.

The service is one more process to run, and no one changes the records while
it is down, a cost we accept for one service a team shares. Every project that
adopts the recs files runs the service.
```

Edges:

- from §Context: uses UL-20261015-5dhq (Record keeper)
- from §Context: uses UL-20261015-3h0t (Agent)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: cites ADR-20261128-0x9q §Decision (Store the graph of the records in a Relate database)
- from §Context: cites ADR-20261128-bt47 §Decision, §Consequences (Run relate serve as the one writer of the records database)
- from §Decision: uses UL-20261015-0twc (Record)
- from §Decision: uses UL-20261015-4pyj (Record change)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-4pyj (Record change)

What changed from the last draft:
- Context: the team and the one graph, unchanged. Relate's one writer is now `bt47`'s decision, and the conflict and the starved long write its consequences, with the measured 31 seconds. "A rule that every client must remember to apply is one some client forgets" is gone (an aphorism; the rules are `dwfj`'s). Added the two options: each client writing and retrying for itself, and a service in front as the only client, each by what it does to the conflicts.
- Decision: was five choices. Kept: a service, shipped with the recs files, as the only client of the writing `relate serve`, applying each record change as one transaction. Moved out: `relate serve` as the one writer (`bt47`), the write rules (`dwfj`), the reads and "recs-db reaches the records only through the service" (`gqnp`).
- Consequences: kept a change whole or not at all, conflicts the service's to manage, and a change checked against the records as they stand when applied (the open question below rests on it). "Every client meets the same write rules and the same reads, so no one has to remember them" and "recs-db holds no rule of its own" moved to `dwfj`. Added that every record change passes through the service (the fact `dwfj` starts from), that the cost of one more process is accepted for one service a team shares, and that every project that adopts the recs files runs the service.
- Edges: added §Context cites `ADR-20261128-bt47` §Decision, §Consequences. The rest unchanged.

Kept from the earlier cut (where the behaviour taken out of `dpfk` goes):
- "refuses a change that breaks a write rule whatever client sent it": an extension at the step that sends the change, in the use case successors of `UW-20261014-8c8f: Create a record`, `UW-20261014-wewg: Supersede a record` and `UW-20261014-zb7e: Retire a record`; each write rule (`service/priv/rules/`) is a business rule those extensions cite, and the text a person reads on the refusal is a UI record. That the rules are held in the service is now `dwfj`.
- "answers every read, applying \"Accepted, as of P\" itself": "Accepted, as of P" goes to a business rule (the one that defines the records as of a point, cut from `ADR-20261128-szsy` in change 2), cited by the steps of the read use case. That every read goes through the service is now `gqnp`.
- "for every command, read or write, it sends a request to the service and shows the answer": a sequence, and what recs-db prints is a UI record. What stays is that recs-db reaches the records only through the service, now `gqnp`'s last consequence.

## ADR-20261128-dwfj: Hold the write rules in the records service

New: split from `dpfk`'s Decision and Consequences.

Status on proposal: Proposed

Modelled on: Arachne 003: the need stated first, then each option set beside it and ruled out by it.

```org
* ADR-20261128-dwfj Hold the write rules in the records service
** Context
The write rules are what every record change must meet: that an identifier has
its category's form and is unique, that a citation names a record, and
sections of it, that exist, that a status moves only as the statuses allow,
and the like. Record changes come from each teammate's recs-db, at whatever
version that teammate installed, and may be sent by hand.

A rule could run in each client, where each teammate's copy applies the rule
its version holds and a change sent by hand meets none; in a Relate extension,
which cannot write beside the writing =relate serve=; or in the service, which
every record change passes through.
** Decision
We will hold the write rules in the service, and run them on every record
change it applies.
** Consequences
Every record change meets the same write rules, whatever client sent it, a
change sent by hand included. recs-db holds no rule of its own, so a rule
changes in the service alone, and no teammate's recs-db is updated for it. A
record change is checked only by sending it to the service, so even a dry run
of one needs the service running, a cost we accept.
```

Edges:

- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261026-3m08 (Identifier)
- from §Context: uses UL-20261015-3avc (Category)
- from §Context: uses UL-20261015-aycy (Citation)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261027-1z2h (Section)
- from §Context: cites ADR-20261128-bt47 §Consequences (Run relate serve as the one writer of the records database)
- from §Context: cites ADR-20261128-dpfk §Consequences (Concurrent access to the records is managed by a service we ship)
- from §Decision: uses UL-20261015-4pyj (Record change)
- from §Consequences: uses UL-20261015-4pyj (Record change)

What it carries:
- Context: what the write rules are (as `service/priv/rules/` holds them), where record changes come from (each teammate's recs-db at its own version, or by hand), and the three places a rule could run, each by what it does to that: each client, a Relate extension (which cannot write beside `relate serve`, `bt47`'s consequence), the service (which every change passes through, `dpfk`'s consequence).
- Decision: from `dpfk`'s "holds the write rules".
- Consequences: from `dpfk`'s "Every client meets the same write rules" and "recs-db holds no rule of its own, so a rule changes in the service alone", now with the case that would be false under rules in each client (a change sent by hand), and a cost accepted (a dry run needs the service).

## ADR-20261128-gqnp: Read the records only through the records service

New: split from `dpfk`'s Decision.

Status on proposal: Proposed

Modelled on: GOV.UK 0019: the options stated with what each does, and the risk the choice brings said to be accepted.

```org
* ADR-20261128-gqnp Read the records only through the records service
** Context
Teammates and their agents read the records: one record, what cites it, a
category's records, and records found by meaning. A read gives the standing
records unless it asks for others. Relate computes no vectors, so a search by
meaning needs its query embedded by the model that embedded the records, which
the service runs.

Reads could go to a read-only =relate serve= beside the writer, which follows
the writer's commits only on a directory store and offers Cypher over Bolt,
MCP and HTTP; each client then writes which records stand into its own Cypher,
and embeds its own query. Or they could go to the service, as record changes
do.
** Decision
We will have every client, recs-db included, read the records through the
service.
** Consequences
The service applies which records stand to every read it answers, so no client
writes that into a query of its own. A search by meaning embeds its query with
the model that embedded the records. The records database may be a single
=.rl= file, since no live follower reads it. Every read is a request to the
service, and no one reads the records while it is down. recs-db reaches the
records only through the service.
```

Edges:

- from §Context: uses UL-20261015-3h0t (Agent)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-3avc (Category)
- from §Context: uses UL-20261015-b7wy (Standing record)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: cites ADR-20261128-dpfk §Decision (Concurrent access to the records is managed by a service we ship)
- from §Decision: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-b7wy (Standing record)

What it carries:
- Context: what is read, that a read gives the standing records unless it asks for others, that Relate computes no vectors so a search by meaning needs the model that embedded the records, and the two options: a read-only `relate serve` beside the writer (a directory store only, each client filtering and embedding for itself) or the service.
- Decision: from `dpfk`'s "holds … the reads" and "recs-db reaches the records only through the service".
- Consequences: the service applies which records stand; one model embeds the records and the query; the store may be a `.rl` file, since no live follower reads it; no read while the service is down; recs-db reaches the records only through the service.

## ADR-20261128-jkhk: Serve the records service over HTTP

New: split from `2r7w`'s Decision.

Status on proposal: Proposed

Modelled on: adr-tools 0002, "Implement as shell scripts": two facts about what the thing must do, one sentence of choice, and consequences that give something up.

```org
* ADR-20261128-jkhk Serve the records service over HTTP
** Context
recs-db runs on each teammate's machine and finds the service at an address it
is configured with, and a team shares one service. The skills name recs-db's
commands, and an agent runs them.

The service could take requests over HTTP, which any HTTP client sends from
any machine that reaches it; over MCP, whose tools an agent's harness calls
itself, with no recs-db between; or over Bolt, which carries Cypher
statements, as =relate serve= does.
** Decision
We will serve the service's requests over HTTP.
** Consequences
recs-db is an HTTP client of the service, and any HTTP client, =curl=
included, reaches the service from any machine that reaches its address.
Nothing but the network fences it, since the service has no authentication or
TLS for now, a risk we accept while it is reached only from inside the
network. An agent reaches the records through recs-db's commands, and an MCP
surface would be one more to add.
```

Edges:

- from §Context: uses UL-20261015-3h0t (Agent)
- from §Context: cites ADR-20261128-dpfk §Decision (Concurrent access to the records is managed by a service we ship)
- from §Consequences: uses UL-20261015-3h0t (Agent)
- from §Consequences: uses UL-20261015-0twc (Record)

What it carries:
- Context: where recs-db runs and how it finds the service, one service to a team, the skills naming recs-db's commands, and the three surfaces (HTTP, MCP, Bolt), each by what it does to who reaches the service and how.
- Decision: from `2r7w`'s "as a small web server".
- Consequences: recs-db is an HTTP client, and any HTTP client reaches the service; nothing but the network fences it, since authentication and TLS are dropped for now (`rework.org`), a risk accepted; an agent reaches the records through recs-db, and MCP would be a surface to add.

## ADR-20261128-2r7w: Write the records service in Elixir

Status on proposal: Proposed

Modelled on: adr-tools 0002, "Implement as shell scripts": a runtime choice whose context states what the tool must do, and whose consequences give up a platform and name the cost every developer bears.

```org
* ADR-20261128-2r7w Write the records service in Elixir
** Context
The service is the only client of the writing =relate serve= and answers every
read: it applies record changes from several clients, each as one transaction,
while it answers reads beside them, and it starts and restarts =relate serve=
where it runs it. It embeds the records' text with the model its release pins,
runs on Linux first and macOS second, and ships, as recs-db does, as a single
binary per platform with nothing else installed to run it.

Concurrency and parallelism are tricky to get right. It is the record keeper's
view that Erlang and Elixir build in patterns and tooling that make them close
to trivial: processes that share nothing and pass messages, supervisors that
restart a failed process, and the GenServer.

This project's recs-db so far is Python, reading an embedded store through the
=relate= Python package, and the embedding models were measured in PyTorch.
Python reaches =relate serve= through the Neo4j Python driver, which refuses
the default Bolt greeting of =relate serve= unless =RELATE_IDENTITY= is set.
Elixir, on OTP, reaches =relate serve= over Bolt through boltx 0.0.6, and runs
an embedding model through Bumblebee with Nx on EXLA, or through Ortex.
** Decision
We will write the service in Elixir, on OTP.
** Consequences
The service starts =relate serve= under a supervisor, which restarts it when
it exits. Whoever changes the service works in Elixir. Every host that runs
the service runs the Erlang runtime, which a release can carry with it. The
service reaches Relate through boltx, a library at version 0.0.6, a risk we
accept. The embedding model runs in the service's own process through
Bumblebee with Nx on EXLA, which compiles its native code with g++ on first
install and runs natively on Linux and macOS only, so the service does not run
on Windows, which we accept for now.
```

Edges:

- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-5dhq (Record keeper)
- from §Context: cites ADR-20261128-dpfk §Decision (Concurrent access to the records is managed by a service we ship)
- from §Context: cites ADR-20261128-gqnp §Decision (Read the records only through the records service)

What changed from the last draft:
- Context: was what the service does, a general truth, and OTP's merits. Now the project's own forces: what the service must do at once (apply transactions, answer reads, start and restart `relate serve`), what else it does (embeds with a pinned model), its platforms and how it ships (a single binary per platform). The record keeper's reason is kept, stated as their view, as Reed asks of an opinion. The two languages on disk are stated by what they do: Python, which this project's recs-db and the embedding measurements use, and whose Neo4j driver refuses Relate's default Bolt greeting unless `RELATE_IDENTITY` is set; Elixir on OTP, which reaches `relate serve` through boltx 0.0.6 and runs an embedding model through Bumblebee or Ortex.
- Decision: "as a small web server" is gone, to `jkhk`.
- Consequences: "The service's concurrency and parallelism are built from OTP's processes, supervisors and GenServers" restated the decision, and is gone. Added: `relate serve` started under a supervisor that restarts it (which Relate ships nothing to do); the Erlang runtime on every host that runs the service; boltx at 0.0.6, a risk accepted; the embedding model in the service's process through Bumblebee with Nx on EXLA, which compiles with g++ on first install and runs natively on Linux and macOS only, so no Windows, accepted for now. "Whoever changes the service works in Elixir" is kept.
- Edges: §Context uses UL-20261015-5dhq (Record keeper) for "the record keeper's view", and cites `ADR-20261128-gqnp` §Decision ("answers every read"). The cite of `dpfk` §Decision is kept.

## Sentences the projection feature falsifies, with their replacements

These fall to the projection feature, not to this change. They were listed for the removed `ADR-20261128-vmdx`; no record of this change falsifies them now, and none is replaced when this change is accepted. Each is replaced in the change that brings in the projection feature's records (the read use case and its spokes), or in the successor that dissolves the feature or user workflow that holds it (see `dissolve/map.md`). The wording below stands as the candidate replacement, unchanged except where the two-tier UL read (record keeper, 2026-11-28) changes it.

Decision (record keeper, 2026-11-28, option (a)): a projection is a read the service answers, the record names of one category's standing records, or of its proposed records when asked for them; no projection is kept as a file. The quotes are exact, from the files under `docs/` and from `AGENTS.md` as they stand. A record that changes a requirement or a step is superseded (see change 2); the replacement wording below is what its successor carries, and the old file keeps its text. The replacements for the wording about a record being "a file" are the other items of this change's list (`ADR-20261128-0x9q`), not this one: they are left as the old text has them.

### `F-20261026-tacr: A record is written with its identifier and its line in its projection`

`docs/features/f-20261026-tacr-a-record-is-written-with-its-identifier-and-its-line-in-its-projection.org`, line 1:

```
* F-20261026-tacr A record is written with its identifier and its line in its projection
```

Replacement title: `A record is written with its identifier`

Lines 6-8, §1:

```
1. When the agent drafts a new record, the agent shall write it as
   proposed, in a file of its own, with its line under its projection's
   Proposed heading.
```

Replacement §1:

```
1. When the agent drafts a new record, the agent shall write it as
   proposed, in a file of its own.
```

Lines 20-21, §4:

```
4. The agent shall give a record's file, its heading and its line in the
   projection the same title.
```

Replacement §4:

```
4. The agent shall give a record's file and its heading the same title.
```

Lines 23-24, §6:

```
6. When a proposed record is accepted, the agent shall move its line out
   from under its projection's Proposed heading.
```

Replacement §6: none; the requirement goes. Nothing is moved when a record is accepted, and §7 below already marks it accepted.

Lines 27-28, §8:

```
8. When a record is rejected or withdrawn, the agent shall remove its line
   from its projection.
```

Replacement §8: none; the requirement goes. Abandoning or withdrawing a record sets its status, and a projection read no longer gives it.

The successor numbers from 1: §1 (above), §2 identifier, §3 draw again, §4 (above), §5 never reuse, §6 (old §7) mark the record accepted and write the replacements. The sweep repoints a citation of old §6 or §8 to nothing, and a citation of old §7 to the successor's §6.

### `UW-20261014-8c8f: Create a record`

`docs/user-workflows/uw-20261014-8c8f-create-a-record.org`, lines 13-15, success guarantee:

```
** Success guarantee
The record is written in a file of its own and listed in its category's
projection, and every sentence it falsifies is replaced.
```

Replacement:

```
** Success guarantee
The record is written in a file of its own, and every sentence it falsifies
is replaced.
```

Line 19, §3:

```
*** 3. Agent drafts the record in its category's form and writes it as proposed, with its line under the projection's Proposed heading, and finds every sentence the record falsifies, with the wording that replaces it
```

Replacement §3:

```
*** 3. Agent drafts the record in its category's form and writes it as proposed, and finds every sentence the record falsifies, with the wording that replaces it
```

Line 22, §6:

```
*** 6. Agent marks the record accepted, moves its line out from under the projection's Proposed heading, and writes the replacements
```

Replacement §6:

```
*** 6. Agent marks the record accepted and writes the replacements
```

Line 34, 4b1 (beyond the two sections named in the question; the decision falsifies it too):

```
**** 4b1. Agent marks the record rejected and removes its line from the projection; the use case ends
```

Replacement 4b1:

```
**** 4b1. Agent marks the record Abandoned; the use case ends
```

### `UW-20261014-wewg: Supersede a record`

`docs/user-workflows/uw-20261014-wewg-supersede-a-record.org`, lines 12-15, success guarantee (also falsified):

```
** Success guarantee
The successor is written and listed in its projection; the old record's
status refers to its successor and is the only change to it; every citation of
the old record outside a plan points at the successor.
```

Replacement:

```
** Success guarantee
The successor is written; the old record's status refers to its successor and
is the only change to it; every citation of the old record outside a plan
points at the successor.
```

Line 18, §2:

```
*** 2. Agent drafts the successor and writes it as proposed, with its line under the projection's Proposed heading, and finds every sentence the change falsifies, with the wording that replaces it
```

Replacement §2:

```
*** 2. Agent drafts the successor and writes it as proposed, and finds every sentence the change falsifies, with the wording that replaces it
```

Line 21, §5:

```
*** 5. Agent marks the successor accepted, moves its line out from under the projection's Proposed heading, sets the old record's status, removes the old record's line from the projection, and sweeps the old record's citations
```

Replacement §5:

```
*** 5. Agent marks the successor accepted, sets the old record's status, and sweeps the old record's citations
```

Line 37, 3b1 (also falsified):

```
**** 3b1. Agent marks the successor rejected and removes its line from the projection; the use case ends
```

Replacement 3b1:

```
**** 3b1. Agent marks the successor Abandoned; the use case ends
```

### `UW-20261014-zb7e: Retire a record`

`docs/user-workflows/uw-20261014-zb7e-retire-a-record.org`, lines 13-16, success guarantee (also falsified):

```
** Success guarantee
The record's status is Retired, with the reason in a sentence, and that is
the only change to it; its line is removed from its projection; every
citation of it outside a plan is removed.
```

Replacement:

```
** Success guarantee
The record's status is Retired, with the reason in a sentence, and that is
the only change to it; every citation of it outside a plan is removed.
```

Line 22, §5:

```
*** 5. Agent sets the record's status, removes its line from the projection and its citations, and writes the replacements
```

Replacement §5:

```
*** 5. Agent sets the record's status, removes its citations, and writes the replacements
```

### `UL-20261026-3m08: Identifier`

`docs/ubiquitous-language/ul-20261026-3m08-identifier.org`, lines 5-7:

```
The part of a record name that tells one record from every other: its
category's prefix, then what is unique to it in that category. A record's
file, heading, projection line and every citation of it carry it.
```

Replacement:

```
The part of a record name that tells one record from every other: its
category's prefix, then what is unique to it in that category. A record's
file, heading and every citation of it carry it.
```

### `UL-20261015-xjgm: Projection`

`docs/ubiquitous-language/ul-20261015-xjgm-projection.org`, lines 5-6:

```
The listing of every standing or proposed record in one category, in
identifier order, named after the category.
```

Replacement (revised 2026-11-28 after the ruling; the term stays). A UL record says what a word means and nothing about behaviour, and a word that would be retired by a change of realization is not ubiquitous language, so the earlier candidate ("The read the service answers with ...") put a mechanism and a flag into the definition. What the read takes and gives (proposed records on request, as of a point, the ubiquitous language in two tiers) belongs to the projection feature's use case. Candidate:

```
The listing of one category's standing records by their record names, named
after the category.
```

"In identifier order" is left out as the order the read gives, which is the projection feature's to say (its UI record); whether the definition keeps it is the record keeper's call.

### `AGENTS.md`

Lines 15-24:

```
## The projections

This project keeps these projections.

- **Vision** — `docs/vision.org`, a single file: no projection, no identifiers
- **Ubiquitous language** (UL) — `docs/ubiquitous-language.org`
- **Architectural decisions** (ADR) — `docs/architectural-decisions.org`
- **Features** (F) — `docs/features.org`
- **User workflows** (UW) — `docs/user-workflows.org`
- **Message catalog** (MSG) — `docs/message-catalog.org`
```

Replacement (the category list stays as project fact; each kind is the one the service takes):

```
## The projections

A projection is a read the service answers: `recs-db projection <KIND>` gives
the record names of one category's standing records, and `--proposed` gives its
proposed records. This project keeps these projections.

- **Vision** — `docs/vision.org`, a single file: no projection, no identifiers
- **Ubiquitous language** (UL) — `recs-db projection UL`
- **Architectural decisions** (ADR) — `recs-db projection ADR`
- **Features** (F) — `recs-db projection F`
- **User workflows** (UW) — `recs-db projection UW`
- **Message catalog** (MSG) — `recs-db projection MSG`
```

(The installed `recs_db/recs-db` escript predates the `projection` command in `recs_db/lib/recs_db/cli.ex`; it must be rebuilt before this wording is true of the binary.)

Lines 99-109:

```
A record lives in a file of its own under its category's directory —
`docs/features/f-20261026-kzx5-<slug>.org` — headed `* F-20261026-kzx5 <title>`, the slug made from
the title. The projection, `docs/features.org`, lists every standing or
proposed record as `- F-20261026-kzx5 :: [[./features/f-20261026-kzx5-<slug>.org][<title>]]`,
in identifier order, beside the projection's preamble and any section that belongs to
the projection rather than to one record. A record's status, and the records a
successor supersedes, are properties in its drawer, `:STATUS:` and
`:SUPERSEDES:`. A proposed record's line sits under a `* Proposed` heading at the
end of the projection. A record's file, its line in the projection, and its
heading carry the same title, and a clarification that gives a record a new
title changes all three.
```

Replacement (the "file" wording is left to `ADR-20261128-0x9q`'s list):

```
A record lives in a file of its own under its category's directory —
`docs/features/f-20261026-kzx5-<slug>.org` — headed `* F-20261026-kzx5 <title>`, the slug made from
the title. A record's status, and the records a successor supersedes, are
properties in its drawer, `:STATUS:` and `:SUPERSEDES:`. A record's file and
its heading carry the same title, and a clarification that gives a record a
new title changes both.
```

Line 111:

```
A heading, a property, a projection line, a table row and a `#+` keyword line
```

Replacement:

```
A heading, a property, a table row and a `#+` keyword line
```

Lines 129-131, the "Good" example of a projection line:

````
```org
- ADR-12 :: [[./architectural-decisions/adr-12-retry-each-providers-failed-jobs-from-one-queue-of-its-own.org][Retry each provider's failed jobs from one queue of its own]]
```
````

Replacement: the block goes, and with it the "Bad: a projection line wrapped" example, lines 159-163:

````
Bad: a projection line wrapped. The title no longer matches the heading:
```org
- ADR-12 :: [[./architectural-decisions/adr-12-retry-each-providers-failed-jobs-from-one-queue-of-its-own.org][Retry each
  provider's failed jobs from one queue of its own]]
```
````

Replacement: none.

Lines 165-170:

```
A new record is written to its file with `:STATUS: Proposed` and its line under
`* Proposed`, committed alone, and then shown to the record keeper with every
sentence it falsifies and the wording that replaces each: they agree to a file
that exists. Nothing stands before they agree. Accepting it, once they have,
marks it Accepted, moves its line out from under `* Proposed` and writes the
replacements, in a commit of its own.
```

Replacement (the "committed alone" wording belongs to change 2's list, left as it is):

```
A new record is written to its file with `:STATUS: Proposed`, committed alone,
and then shown to the record keeper with every
sentence it falsifies and the wording that replaces each: they agree to a file
that exists. Nothing stands before they agree. Accepting it, once they have,
marks it Accepted and writes the
replacements, in a commit of its own.
```

Lines 342-343:

```
record you are about to open, or have just opened, is cited the same way, by
the record name its projection line carries.
```

Replacement:

```
record you are about to open, or have just opened, is cited the same way, by
the record name its projection gives.
```

### Other sentences the decision falsifies

`docs/vision.org`, lines 5-7:

```
belongs to a category, and each category's records are read through a
projection named after it. A realization may be code, skill text, or other
```

The vision file is a single file with no record identifier, so its wording changes in place at the record keeper's direction. It stays true: a projection is a read of one category's records. Replacement: none needed; named so the record keeper sees it was checked.

`docs/architectural-decisions/adr-20261015-dytn-each-term-is-a-record-of-its-own.org`, lines 15-16, §Decision (`ADR-20261015-dytn: Each term is a record of its own`):

```
record with a UL identifier, in a file of its own and titled with the term. The
projection lists the terms grouped under their bounded contexts.
```

Replacement: none needed. The record keeper settled the grouping on 2026-11-28: the ubiquitous language projection is read in two tiers, the bounded contexts first, then one bounded context's UL terms, so "grouped under their bounded contexts" holds of the read. How a UL term belongs to its bounded context in the graph is open (see the report).

`docs/architectural-decisions/adr-20261026-77gd-identify-a-record-by-the-date-it-was-drafted-and-four-random-characters.org`, lines 20-22, §Consequences (`ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`):

```
A projection in identifier order lists its records by the date they were
drafted, and those of one day in the order of their characters. Two
```

Replacement: none; it holds under (a) (a projection read gives identifier order).

`docs/architectural-decisions/adr-20261026-y9zt-a-record-refers-to-another-record-by-an-org-link-to-its-file.org`, line 24, §Consequences (`ADR-20261026-y9zt: A record refers to another record by an org link to its file`):

```
its citations. A projection keeps its own line form.
```

Replacement: `its citations.` (a projection has no line form).

`docs/architectural-decisions/adr-20261015-70tz-a-record-change-is-one-commit-of-its-own.org`, lines 6 and 12: `A record change touches the record, its line in its projection, and every` and `We will commit each record change, with its projection's line and the`: superseded by `ADR-20261128-qd7w` in change 2; nothing further.

`docs/user-workflows/uw-20261015-nqdn-start-a-projects-records-from-its-realization.org`, lines 15-16 and 23:

```
development and the records they touch stand, and its AGENTS.md names its
projections and its realization modalities.
```

```
*** 6. Agent drafts the project's AGENTS.md, naming its projections and realization modalities, and shows every line it adds, changes or removes
```

Replacement: none; both hold under (a), since AGENTS.md still names the projections (the categories) of the project.

`docs/knowledge-base/evans-ubiquitous-language.org` (line 19 and the analysis from line 351, which treats the projection as a glossary file that goes out of date) and `docs/knowledge-base/ears-over-gherkin.org` line 46 ("Gherkin's ~Feature:~ is our projection's"): knowledge-base entries are sources and analysis, and are not rewritten by this change; named so the record keeper sees they were found.

Plans under `docs/plans/` are left as written (`ADR-20261015-engp`).

## Sentences each record of this change falsifies, with their replacements

The quotes are exact, from the files under `docs/` and from `AGENTS.md` as they stand, with their lines. Standing records only: superseded records, plans under `docs/plans/` (`ADR-20261015-engp`) and knowledge-base entries (sources and analysis) are left as written. A replacement in an accepted record is carried by its successor (see change 2); the old file keeps its text. Where the projection feature's list above already replaces part of a sentence, the replacement here starts from that wording and says so.

Attribution: `ADR-20261128-0x9q` no longer decides that git holds no records, so it falsifies only what says a record is a file, an org heading or drawer, or an org link, or is read from disk. What says the store is embedded falls to `ADR-20261128-bt47` (`relate serve` as the one writer); what lists the embedded recs-db's commands, which read the store themselves, falls to `ADR-20261128-gqnp` (every read through the service). Both were `dpfk`'s before the split, and `dpfk` itself now falsifies none. What says a record change is a commit falls to change 2, whose `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` supersedes `ADR-20261015-70tz: A record change is one commit of its own`; those sentences are listed last, under change 2, and are not replaced when this change is accepted.

Counts: `0x9q` 31 items (21 in `AGENTS.md`, 10 records under `docs/`; 39 sentences or examples in all), 3 of them with no replacement yet (items 7, 12, 22); `1kjw` 0; `81jq` 0 (location option (a) only); `bt47` 1; `dpfk` 0 (its 2 moved, one to `bt47`, one to `gqnp`); `dwfj` 0; `gqnp` 1; `jkhk` 0; `2r7w` 0; change 2 (`qd7w`) 3, plus one sentence of `qd7w` itself.

### `ADR-20261128-0x9q: Store the graph of the records in a Relate database`

#### `AGENTS.md`

1. Line 49:

```
- `recs-db sync`: Re-parses `docs/` and updates the Relate database and vector embeddings.
```

Replacement: none; the line goes. The records are in the records database, and `docs/` holds no records to parse.

2. Lines 99-101 (the projection feature's list keeps this wording, leaving it to this list):

```
A record lives in a file of its own under its category's directory —
`docs/features/f-20261026-kzx5-<slug>.org` — headed `* F-20261026-kzx5 <title>`, the slug made from
the title.
```

Replacement:

```
A record is a node of the records database, with its identifier, its title
and its text.
```

3. Lines 104-106:

```
A record's status, and the records a
successor supersedes, are properties in its drawer, `:STATUS:` and
`:SUPERSEDES:`.
```

Replacement:

```
A record's status is held in the records database, and a successor has an
edge to each record it supersedes.
```

4. Lines 107-109 (the projection feature's list makes it "A record's file and its heading carry the same title, and a clarification that gives a record a new title changes both."):

```
A record's file, its line in the projection, and its
heading carry the same title, and a clarification that gives a record a new
title changes all three.
```

Replacement (clarification itself goes with change 2's `ADR-20261128-zvqv: Every change to an accepted record supersedes it`, if accepted):

```
A record carries its title once, and a clarification that gives a record a
new title changes it there.
```

5. Lines 111-112 (the projection feature's list drops "a projection line"):

```
A heading, a property, a projection line, a table row and a `#+` keyword line
are each written on one line, however long it runs; prose may wrap.
```

Replacement (the rule holds for the knowledge base, `ADR-20261128-1kjw`'s Consequences):

```
In the knowledge base, a heading, a property, a table row and a `#+` keyword
line are each written on one line, however long it runs; prose may wrap.
```

6. Lines 112-113:

```
A record's
drawer holds each property once.
```

Replacement: none; the sentence goes. A record has no drawer.

7. Lines 113-114:

```
A record refers to another record by an org link to its file, its description the record name, and the link sits whole on
one line.
```

Replacement: none yet. A citation is an edge; how a record's text writes a reference is open (to-do, "References inside a record's text, now that records have no file"), and so is `ADR-20261026-y9zt` (item 22).

8. Lines 116-128, the "Good" org record example (heading, drawer with `:STATUS:` and `:SUPERSEDES:` links, a link in the Context): goes. The projection line example under it, lines 129-131, is already the projection feature's.

9. Lines 133-139, "Bad: the heading wrapped. Org reads "from one queue of its own" as body text, and the drawer as no longer the record's, so its status is lost:" and its block: goes.

10. Lines 141-145, "Bad: a property wrapped. Org rejects the whole drawer, status included:" and its block: goes.

11. Lines 147-151, "Bad: a property repeated. Org keeps only the last, and ADR-4 is lost:" and its block: goes.

12. Lines 153-157, "Bad: a record referred to in plain text, and wrapped. No search for the title finds it:" and its block: no replacement yet; it stands or goes with how a record's text writes a reference (item 7).

13. Lines 165-168 (the projection feature's list drops "and its line under `* Proposed`"; "committed alone" and "in a commit of its own" are change 2's, below):

```
A new record is written to its file with `:STATUS: Proposed` and its line under
`* Proposed`, committed alone, and then shown to the record keeper with every
sentence it falsifies and the wording that replaces each: they agree to a file
that exists.
```

Replacement (this list's words only; "committed alone" left for change 2):

```
A new record is written to the records database as Proposed, committed alone,
and then shown to the record keeper with every sentence it falsifies and the
wording that replaces each: they agree to a record that exists.
```

14. Lines 215-216:

```
A successor numbers its own
requirements from 1, and its `:SUPERSEDES:` line refers to each record it supersedes by a link:
`:SUPERSEDES: [[./f-12-a-borrower-can-renew-a-loan.org][F-12: A borrower can renew a loan]]`.
```

Replacement (the section goes whole when EARS is retired, change 3):

```
A successor numbers its own
requirements from 1, and has an edge to each record it supersedes.
```

The org links in the other examples (lines 121, 126, 202, 230, 233, 236, 390) are a record's text referring to another record: they stand or change with item 7.

15. Line 275:

```
## Records are read from disk
```

Replacement:

```
## Records are read from the records database
```

16. Line 277:

```
A record's text is in its own file, and is read from there.
```

Replacement:

```
A record's text is in the records database, and is read from there.
```

17. Line 279:

```
Open a record's file before you cite a section of it, measure code, a test, a
```

Replacement:

```
Read a record from the records database before you cite a section of it, measure code, a test, a
```

18. Lines 288-290:

```
A session that changes a record therefore carries a stale
copy of it from the moment it saves. Cite what the file on disk says
rather than what this one quotes.
```

Replacement:

```
A session that changes a record therefore carries a stale
copy of it from the moment the change is written. Cite what the records
database holds rather than what this one quotes.
```

19. Lines 338-339:

```
A record not yet on disk has no sections to number: refer to its
sections by what they say.
```

Replacement:

```
A record not yet in the records database has no sections to number: refer to
its sections by what they say.
```

20. Lines 339-340:

```
A quote of a record's text is a code block under the
line that refers to what it quotes, exactly as the file holds it.
```

Replacement:

```
A quote of a record's text is a code block under the
line that refers to what it quotes, exactly as the records database holds it.
```

21. Lines 488-489:

```
Never write a new term into any file — a record, a design document, a sketch, a
comment — before the record keeper has agreed to that specific word.
```

Replacement:

```
Never write a new term into a record or any file — a design document, a
sketch, a comment — before the record keeper has agreed to that specific word.
```

#### Records under `docs/`

22. `ADR-20261026-y9zt: A record refers to another record by an org link to its file`, `docs/architectural-decisions/adr-20261026-y9zt-a-record-refers-to-another-record-by-an-org-link-to-its-file.org`, lines 13-17, §Decision:

```
We will refer to a record, wherever another record refers to it, by an org link
to its file, relative to the referring record's file, the link's description its
identifier, the section where one is meant, and its title, as a citation
carries them:
```

and lines 19-24, §Consequences:

```
A successor's =:SUPERSEDES:= holds one link for each record it supersedes,
a comma and a space between links, on one line, and a superseded record's =:STATUS:=
refers to its successor by a link. A clarification that gives a record a new
title renames its file, and every link to it changes with its citations. A
sweep of a withdrawn record's identifier finds the links to it as it finds
its citations. A projection keeps its own line form.
```

Replacement: none yet. A record has no file, a citation is an edge, and a successor has an edge to each record it supersedes, so the decision is falsified whole; whether it is retired or superseded by a record on how a record's text writes a reference is open (item 7).

23. `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`, `docs/architectural-decisions/adr-20261026-77gd-identify-a-record-by-the-date-it-was-drafted-and-four-random-characters.org`, lines 17-18, §Decision:

```
command the agent runs. A record's file is named by its lowercased
identifier, a hyphen and its slug.
```

Replacement: `command the agent runs.`; the sentence goes.

Lines 23-24, §Consequences:

```
1,048,576 draws, and a draw that an existing record file
already carries is drawn again.
```

Replacement:

```
1,048,576 draws, and a draw that an existing record
already carries is drawn again.
```

Lines 24-25 ("This project's numbered records are re-identified, each dated by the commit that first added its file") tell what was done to the numbered records, and stay true.

24. `ADR-20261015-dytn: Each term is a record of its own`, `docs/architectural-decisions/adr-20261015-dytn-each-term-is-a-record-of-its-own.org`, lines 14-15, §Decision:

```
We will keep each term, and each bounded context, as a ubiquitous language
record with a UL identifier, in a file of its own and titled with the term.
```

Replacement:

```
We will keep each term, and each bounded context, as a ubiquitous language
record with a UL identifier, titled with the term.
```

Lines 21-22, §Consequences:

```
The
ubiquitous language takes as many files as it has terms.
```

Replacement:

```
The
ubiquitous language takes as many records as it has terms.
```

Line 6, §Context ("The ubiquitous language was kept as one file of terms without identifiers") tells what was, and stays true.

25. `ADR-20261019-bwyc: Keep the order of the skills in a skill flow beside them`, `docs/architectural-decisions/adr-20261019-bwyc-keep-the-order-of-the-skills-in-a-skill-flow-beside-them.org`, lines 20-22, §Consequences:

```
checks every load and delegate capability marker
against the skill flow's edges, and every edge's citation against the
records on disk.
```

Replacement:

```
checks every load and delegate capability marker
against the skill flow's edges, and every edge's citation against the
records database.
```

26. `F-20261026-tacr: A record is written with its identifier and its line in its projection`, `docs/features/f-20261026-tacr-a-record-is-written-with-its-identifier-and-its-line-in-its-projection.org` (the projection feature's list gives the successor's title and drops the projection wording of §1, §4, §6, §8):

Lines 6-8, §1 (after the projection feature's list: "...shall write it as proposed, in a file of its own."):

```
1. When the agent drafts a new record, the agent shall write it as
   proposed, in a file of its own, with its line under its projection's
   Proposed heading.
```

Replacement §1:

```
1. When the agent drafts a new record, the agent shall write it as
   proposed, in the records database.
```

Lines 18-19, §3:

```
3. If a record file in its category's directory already carries the drawn
   identifier, then the agent shall draw again.
```

Replacement §3:

```
3. If a record in the records database already carries the drawn
   identifier, then the agent shall draw again.
```

Lines 20-21, §4 (after the projection feature's list: "The agent shall give a record's file and its heading the same title."):

```
4. The agent shall give a record's file, its heading and its line in the
   projection the same title.
```

Replacement §4: none; the requirement goes. A record carries its title once. The successor then numbers §1 (above), §2 identifier, §3 (above), §4 never reuse, §5 mark the record accepted and write the replacements; the sweep repoints a citation of old §4, §6 or §8 to nothing.

27. `F-20261027-jtb9: A superseded record refers to its successor`, `docs/features/f-20261027-jtb9-a-superseded-record-refers-to-its-successor.org`, lines 6-7, §1:

```
1. When a supersede is agreed, the agent shall set the old record's status
   to refer to its successor by its record name.
```

Replacement §1:

```
1. When a supersede is agreed, the agent shall set the old record's status
   to Superseded.
```

Lines 8-9, §2:

```
2. When the agent drafts a successor, the agent shall refer, in its :SUPERSEDES: property, to every record it
   supersedes by its record name.
```

Replacement §2:

```
2. When the agent drafts a successor, the agent shall give it an edge to
   every record it supersedes.
```

28. `F-20261028-1mkt: The agent cites a record`, `docs/features/f-20261028-1mkt-the-agent-cites-a-record.org`, lines 6-8, §1:

```
1. When the agent first refers to a record in a reply to the record keeper,
   other than in the words the record keeper used for it, the agent shall
   cite it, giving its record name as the record's heading carries it.
```

Replacement §1:

```
1. When the agent first refers to a record in a reply to the record keeper,
   other than in the words the record keeper used for it, the agent shall
   cite it, giving its record name as the records database holds it.
```

Lines 110-111, §9, and its example, lines 113 and 121:

```
9. Where a record the agent speaks of is not yet on disk, the agent shall
   refer to its sections by what they say, without numbers.
```

```
     The successor the agent speaks of is not yet on disk.
```

```
      The second requirement of F-20261027-jtb9 is on disk.
```

Replacement: "on disk" becomes "in the records database" in each: `9. Where a record the agent speaks of is not yet in the records database, the agent shall`, `The successor the agent speaks of is not yet in the records database.`, `The second requirement of F-20261027-jtb9 is in the records database.`

Lines 117-119, §10:

```
10. When the agent presents text as a record's own words, the agent shall
    give it exactly as the file holds it, under the line that refers to what
    it quotes, set in a code block.
```

Replacement §10:

```
10. When the agent presents text as a record's own words, the agent shall
    give it exactly as the records database holds it, under the line that
    refers to what it quotes, set in a code block.
```

29. `UW-20261014-8c8f: Create a record`, `docs/user-workflows/uw-20261014-8c8f-create-a-record.org`, lines 14-15, success guarantee (after the projection feature's list: "The record is written in a file of its own, and every sentence it falsifies is replaced."):

```
The record is written in a file of its own and listed in its category's
projection, and every sentence it falsifies is replaced.
```

Replacement:

```
The record is written in the records database, and every sentence it
falsifies is replaced.
```

30. `UL-20261026-3m08: Identifier`, `docs/ubiquitous-language/ul-20261026-3m08-identifier.org`, lines 6-7 (after the projection feature's list: "A record's file, heading and every citation of it carry it."):

```
category's prefix, then what is unique to it in that category. A record's
file, heading, projection line and every citation of it carry it.
```

Replacement:

```
category's prefix, then what is unique to it in that category. A record and
every citation of it carry it.
```

31. `UL-20261028-chtt: Title`, `docs/ubiquitous-language/ul-20261028-chtt-title.org`, lines 5-6:

```
The words that state what a record is about, which its heading carries
after its identifier.
```

Replacement:

```
The words that state what a record is about, which its record name carries
after its identifier.
```

In `docs/`, the 10 records hold 18 places: `y9zt` 2, `77gd` 2, `dytn` 2, `bwyc` 1, `tacr` 3, `jtb9` 2, `1mkt` 3, `Create a record` 1, `Identifier` 1, `Title` 1.

Checked and not falsified: `docs/vision.org` (no word on how records are stored); `ADR-20261015-v56a`, `ADR-20261029-cfj8` and `ADR-20261019-71m6` (repositories and commits of the realization and the evals, not of records); `F-20261014-cjkm §3`, `F-20261015-gj2j`, `F-20261027-v2mt §6` and `F-20261014-0ymh §4` (searching records and code, which the records database also allows); `UL-20261015-aycy: Citation` ("a heading of the knowledge base", which stays org); `AGENTS.md` lines 495-535 (the knowledge base and comments) and 538-560 (the git index and worktrees, which are about the realization).

### `ADR-20261128-1kjw: Write the knowledge base in org`

None. The knowledge base was written in org under `ADR-20261015-0v6s` and still is; `AGENTS.md` lines 527-533 already say an entry carries the code that shows what it establishes and the output that code produced.

### `ADR-20261128-81jq: Recommend that a project keep its records database apart from its repository`

None (location option (a); under (b) there is no record). A recommendation leaves the place to the project, so nothing that names a place is falsified: `AGENTS.md` line 41 names `.relate_recs.rl`, a store in this project's checkout, which a project may keep. Its other words are `bt47`'s item 1.

### `ADR-20261128-bt47: Run relate serve as the one writer of the records database`

1. `AGENTS.md`, line 41 (was `dpfk`'s item 1):

```
This project uses an embedded property-graph database powered by Relate (`.relate_recs.rl`) for fast queriability, native Lucene full-text search, and local vector embeddings.
```

"Embedded" is what `relate serve` as the one writer falsifies: the store is opened by a process of its own, not inside recs-db. Replacement (`rework.org`: a project's `AGENTS.md` says only where its service is; the address is recs-db's default; "served by the records service" rests on `dpfk`, the HTTP address on `jkhk`, and "only through the service" on `gqnp`):

```
This project's records are in a records database served by the records service at `http://127.0.0.1:4790`; recs-db reaches them only through the service.
```

### `ADR-20261128-dpfk: Concurrent access to the records is managed by a service we ship`

None since the split: its two items moved to `bt47` (item 1) and `gqnp` (item 1). Checked and not falsified: nothing under `docs/` names how the records are reached, or by how many writers.

### `ADR-20261128-dwfj: Hold the write rules in the records service`

None. No record and no line of `AGENTS.md` says where a record change is checked; the rules of a record's form that `AGENTS.md` states (a drawer holds each property once, a heading on one line) are `0x9q`'s items 5, 6 and 8-11.

### `ADR-20261128-gqnp: Read the records only through the records service`

1. `AGENTS.md`, lines 43-48 (was `dpfk`'s item 2), the command list of `bin/recs-db` (`search`, `blast-radius`, `context`, `lineage`, `stale-citations`), a Python program (`tools/recs_relate.py`) that reads the embedded store itself:

```
The CLI tool `bin/recs-db` (and `skills/scripts/recs-db`) provides:
```

Replacement: the commands of the recs-db that is the service's client, as its usage text in `recs_db/lib/recs_db/cli.ex` gives them; what each does is recs-db's own use cases' to say (`rework.org`, "recs-db"), not this change's, so the wording waits on them. (Line 49, `sync`, is `0x9q`'s, item 1.)

### `ADR-20261128-jkhk: Serve the records service over HTTP`

None. No record or line of `AGENTS.md` names how the service is reached; the `http://` address in `bt47`'s replacement rests on this record.

### `ADR-20261128-2r7w: Write the records service in Elixir`

None. No record or line of `AGENTS.md` names the language of the service. (`bin/recs-db` is the Python tool `gqnp`'s item 1 covers; `2r7w` decides the service, not recs-db.)

### Falsified by change 2, not by this change

These are listed so the attribution is checked; they are replaced when change 2's `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` is accepted, not with this change.

1. `AGENTS.md`, lines 165-166 and 169-170 (after this change's item 13 and the projection feature's list):

```
`* Proposed`, committed alone, and then shown to the record keeper with every
```

```
marks it Accepted, moves its line out from under `* Proposed` and writes the
replacements, in a commit of its own.
```

Replacement: "committed alone" goes, and "in a commit of its own" becomes "as a record change of its own".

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

The order, a proposal before the change that accepts it, goes to the business rule `qd7w`'s cut sends it to (change 2).

3. `ADR-20261015-70tz: A record change is one commit of its own` is the record `qd7w` supersedes; nothing further.

Found in change 2 itself: `qd7w` §Context reads "Git holds no records, so no commit marks when the truth changed." That sentence rested on the earlier `0x9q`, which no longer decides it. Candidate wording for the record keeper, not written into the change 2 drafts:

```
The records are in the records database, so no commit marks when the truth
changed.
```

`rework.org` lines 71 ("Git holds no records.") and 73 ("The records database is a thing of its own, apart from the project's repository and any checkout: saved and backed up in its own way, not through git.") say what the record keeper's reading of 2026-11-28 now says otherwise; `rework.org` is left for the record keeper.

## Dry run

Run 2026-11-28 on a throwaway store in the session's scratchpad, never the standing one. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` (79 records in 154 changes, 37 edges, no refusals); the service ran against it with `RECS_STORE=<scratch>/store RECS_PORT=4791 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17688 mix run --no-halt`; `rework-material/drafts/ul-abandoned.json` was proposed and accepted into it first (`UL-20261128-x9mt: Abandoned`, applied at 2026-11-28T19:38:03.210144954Z and 19:38:19.774979423Z). Each check ran from `recs_db/` with `./recs-db --service http://127.0.0.1:4791 check form <file>`, on a list made by joining the files named.

```
== change 1, location (a), title (a): change-1-records-in-relate.json + change-1-location-adr.json (9 records)
The change would be applied; nothing was written.
exit 0
== change 1, location (b), title (a): change-1-records-in-relate.json (8 records)
The change would be applied; nothing was written.
exit 0
== change 1, location (a), title (b): as the first, with change-1-dpfk-imperative-title.json's dpfk (9 records)
The change would be applied; nothing was written.
exit 0
== change 1 (a) + change 2 + create-a-record.json (27 records)
The change would be applied; nothing was written.
exit 0
== change 1 (b) + change 2 + create-a-record.json (26 records)
The change would be applied; nothing was written.
exit 0
```

A control, change 1 (a) with `dwfj`'s cite of `bt47` naming a section `Nope`, was refused by `cited_section_exists` (`record: ADR-20261128-dwfj, referenced: ADR-20261128-bt47, section: Nope`), so the rules were live. The service was stopped by its pid, and no `relate serve` is left.

## Open: a record change and the point of the records it is based on

Not decided; no record of this change says it (record keeper, 2026-11-28: "maybe").

We are in `UW-20261014-8c8f §5, §6: Create a record`.
- §5: the record keeper agrees
- §6: the agent marks the record accepted, moves its line out from under the projection's Proposed heading, and writes the replacements

`ADR-20261128-dpfk: Concurrent access to the records is managed by a service we ship` is not yet in the records database, so its sections are given by what they say: the service applies each record change as one transaction, and a record change is checked against the records as they stand when the service applies it.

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

