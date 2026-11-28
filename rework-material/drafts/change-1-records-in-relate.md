# Change 1: successors to ADR-20261015-0v6s, and the service records (draft, not proposed)

One change: both successors of 0v6s must be written in the same change, since the service refuses a successor to a record no longer Accepted.

## ADR-20261128-0x9q: Store the records in a Relate database of their own, apart from the repository

Supersedes: ADR-20261015-0v6s

Status on proposal: Proposed

```org
* ADR-20261128-0x9q Store the records in a Relate database of their own, apart from the repository
** Context
A record carries fields beside its prose, parts that citations reach, such
as a step, an extension or a section, and citations of other records. The
records are for a team: teammates and their agents read them and propose
record changes. In a repository, two branches' record changes meet only when
one is merged into the other, and each checkout holds a copy of the records.
Relate is a property graph database: its nodes and edges carry properties,
and Cypher reads and writes them.
** Decision
We will store the records in a Relate database, the records database: each
record a node with its fields as properties, each part a node of its own
linked from its record, and each citation an edge that names the sections it
cites. We will keep the records database apart from the project's repository
and from any checkout, saved and backed up in its own way, not through git.
Git holds no records.
** Consequences
Two branches' record changes meet only where both write into the one records
database. What cites a record, or a section of it, is found by following
edges, not by searching text. No editor, diff or checkout shows a record; a
record is read from the records database. Nothing backs up the records
database for now. The skills, the knowledge base and AGENTS.md stay files in
the repository. A project that adopts the recs files keeps its records in a
records database too.
```

Edges:

- from §Context: uses UL-20261015-0twc
- from §Context: uses UL-20261015-4pyj
- from §Context: uses UL-20261015-aycy
- from §Context: uses UL-20261027-1z2h
- from §Decision: uses UL-20261015-0twc
- from §Decision: uses UL-20261015-aycy
- from §Decision: uses UL-20261027-1z2h

## ADR-20261128-1kjw: Write the knowledge base in org

Supersedes: ADR-20261015-0v6s

Status on proposal: Proposed

```org
* ADR-20261128-1kjw Write the knowledge base in org
** Context
The knowledge base holds what the project has established about its subject
and its tools, each entry under a heading that says what it establishes, and
is cited by that heading. Its entries stay files in the repository.
[PLACEHOLDER: whether the projections are carried here too; see the question
on change 1.]
** Decision
We will write the knowledge base in org.
** Consequences
The skills stay in markdown, which the skill format requires. Views that
render only markdown show org less well. Org ends a heading, a property, a
table row and a keyword line at the end of the line, and breaks a link's
target at a line break, so each is written on one line however long it runs.
```

Edges:

- from §Context: uses UL-20261015-aycy

## ADR-20261128-dpfk: One service owns the records database, and every read and write goes through it

Status on proposal: Proposed

```org
* ADR-20261128-dpfk One service owns the records database, and every read and write goes through it
** Context
The records are for a team: teammates and their agents read the records and
propose record changes at the same time. Relate lets one connection open a
store for writing and refuses a second with =storage locked=. =relate serve=
serves one store over Bolt, MCP and HTTP. Two writers that write one node
conflict, and one must retry; a long write beside a steady stream of short
ones keeps losing. A filter that every client must remember to apply is one
some client forgets.
** Decision
We will run =relate serve --bolt= as the one writer of the records database,
and put one small service in front of it as its only client. The service
applies record changes one at a time, refuses a change that breaks a write
rule whatever client sent it, and answers every read, applying "Accepted, as
of P" itself. recs-db is the service's client: for every command, read or
write, it sends a request to the service and shows the answer.
** Consequences
Record changes are applied in order, each tracked, and no writer retries
against another. Every client meets the same write rules and reads through
the same filter, so no one has to remember it. The service is one more
process to run, and no one reads or changes the records while it is down.
recs-db holds no rule of its own, so a rule changes in the service alone.
```

Edges:

- from §Context: uses UL-20261015-0twc
- from §Context: uses UL-20261015-4pyj
- from §Decision: uses UL-20261015-4pyj
- from §Decision: uses UL-20261015-x3nr

## ADR-20261128-2r7w: Write the records service in Elixir

Status on proposal: Proposed

```org
* ADR-20261128-2r7w Write the records service in Elixir
** Context
The service in front of the records database queues record changes from
several clients and applies them one at a time, while it answers reads
beside them.
** Decision
We will write the service as a small web server in Elixir.
** Consequences
The service queues and applies changes with Elixir's primitives for
concurrency and parallelism, and answers reads beside them. Whoever changes
the service works in Elixir.
```

Edges:

- from §Context: uses UL-20261015-4pyj
- from §Context: cites ADR-20261128-dpfk
