# Change 1: successors to ADR-20261015-0v6s, and the service records (draft, not proposed)

One change: both successors of 0v6s must be written in the same change, since the service refuses a successor to a record no longer Accepted.

The projection question is settled (record keeper, 2026-11-28, option (a)): a projection is a read the service answers and no projection is kept as a file. `ADR-20261128-1kjw` carries the knowledge base alone.

The projection is not an architectural decision (record keeper, 2026-11-28): it is a feature of the system, and the architectural decision is that the records are stored in the graph (`ADR-20261128-0x9q`). The draft `ADR-20261128-vmdx: Answer a projection as a read of the service, and keep none as a file` is removed from this change, in this file and in the `.json`. Its behaviour lands in the use case and spokes outlined in the report (a use case for reading a category's records, and its UI record); nothing of that is drafted yet, since the form of a use case is not agreed. The sentences the projection decision falsifies are kept further down this file, and now fall to that projection feature, not to any record of this change. This change is four records: `0x9q`, `1kjw`, `dpfk`, `2r7w`.

Revised 2026-11-28 after the record keeper read the change:
- `0x9q` no longer decides where a project keeps its records database or how it saves it; it recommends keeping it apart from the repository. Its context is the graph the records and their citations form, and the trade-off of storing it in Relate rather than in plain text.
- `1kjw`'s context is that an entry holds code, which org's source blocks hold and run, writing the result into the file. The skills being in markdown is gone: it is not a consequence of this decision.
- `dpfk` is renamed to the record keeper's candidate with "ship" (a word `rework.org` already uses: "Two things ship", "recs-db ships with the skills"). Its context is concurrent access by a team to one graph. "Applies record changes one at a time" is replaced by each record change applied as one transaction, however many records it writes. Whether a change names the point of the records it is based on is not decided; it is the open question at the end of this file.
- `2r7w`'s context is that the service must manage concurrency and parallelism, which OTP builds in.
- Each draft now has its list of falsified sentences, below the projection feature's list. `0x9q`'s was never written.

A reference to another record inside a record's text is carried by an edge, and the text describes the record rather than naming it, as the earlier drafts did: how a record's text writes a reference is open (`rework-material/todo.md`, "References inside a record's text, now that records have no file").

## ADR-20261128-0x9q: Store the graph of the records in a Relate database

Supersedes: ADR-20261015-0v6s

Status on proposal: Proposed

```org
* ADR-20261128-0x9q Store the graph of the records in a Relate database
** Context
Records cite one another, and a citation can name a section of the record it
cites, such as a step, an extension or a requirement. A record carries fields
beside its prose, such as its status and the records it supersedes. The
records and their citations form a graph. The recs files have kept that graph
in plain text: each record an org file, each citation a link in its text.
Plain text opens in any editor and diffs in git; what cites a record, or a
section of it, is found there by searching text for its identifier. Relate is
a property graph database: its nodes and edges carry properties, and Cypher
reads and writes them.
** Decision
We will store the graph of the records in a Relate database, the records
database: each record a node with its fields as properties, each section a
node of its own linked from its record, each citation an edge that names the
sections it cites, and an edge from each successor to each record it
supersedes. Where a project keeps its records database, and how it saves it,
is the project's to decide; we will recommend keeping it apart from the
repository.
** Consequences
What cites a record, or a section of it, is found by following edges. A
record is read from the records database; no editor or diff shows it. A
records database kept in a repository is copied into each checkout, and git
cannot merge two copies of it. The skills, the knowledge base and AGENTS.md
are not records, and are not in the records database. A project that adopts
the recs files keeps its records in a records database too.
```

Edges:

- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-aycy (Citation)
- from §Context: uses UL-20261027-1z2h (Section)
- from §Decision: uses UL-20261015-0twc (Record)
- from §Decision: uses UL-20261015-aycy (Citation)
- from §Decision: uses UL-20261027-1z2h (Section)
- from §Decision: uses UL-20261015-5wrg (Successor)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261027-1z2h (Section)

What changed from the last draft:
- Title: was "Store the records in a Relate database of their own, apart from the repository"; the decision is that the graph is stored in Relate, not where the database is kept.
- Context: was the fields, the team and how branches meet in a repository. Now the graph the records and their citations form, and what plain text gives and costs beside what Relate is. The team moved out: concurrent access is `dpfk`'s context.
- Decision: "We will keep the records database apart from the project's repository and from any checkout, saved and backed up in its own way, not through git. Git holds no records." is gone; a project decides where and how, and we recommend apart. "Each part a node" is now "each section a node" (`Section` is the UL word for a part a citation reaches), and the supersedes edge is named.
- Consequences: "Two branches' record changes meet only where both write into the one records database" and "Nothing backs up the records database for now" are gone with the decision they followed from. "No editor, diff or checkout" is now "no editor or diff". Added: the reason for the recommendation (a copy in each checkout, which git cannot merge).
- Edges: dropped §Context uses UL-20261015-4pyj (Record change), no longer in the text; added §Decision uses UL-20261015-5wrg (Successor) and the §Consequences edges. The text describes the earlier plain-text storage without naming `ADR-20261015-0v6s`; the `:SUPERSEDES:` edge links them, and a CITES edge to it would be listed by `check citations` once it is Superseded.

## ADR-20261128-1kjw: Write the knowledge base in org

Supersedes: ADR-20261015-0v6s

Status on proposal: Proposed

```org
* ADR-20261128-1kjw Write the knowledge base in org
** Context
The knowledge base holds what the project has established about its subject
and its tools, each entry under a heading that says what it establishes, and
is cited by that heading. An entry often holds code, or parts of code, that
show what it establishes, with the output a run of that code produced. Its
entries are files in the repository. Org has source blocks, each holding code
in a named language; org-babel, in Emacs, runs a source block and writes its
result into the file under the block. An org file is plain text, which any
editor opens.
** Decision
We will write the knowledge base in org, with an entry's code in source
blocks.
** Consequences
An entry's code is run where it stands, and its output is written beside it
in the same file. Running it takes Emacs; reading it takes any editor. Views
that render only markdown show org less well. Org ends a heading, a property,
a table row and a keyword line at the end of the line, and breaks a link's
target at a line break, so each is written on one line however long it runs.
```

Edges:

- from §Context: uses UL-20261015-aycy (Citation)

What changed from the last draft:
- Context: added that an entry holds code and its output, and what org's source blocks do with it: the reason for the decision. "Its entries stay files in the repository" is now "Its entries are files in the repository".
- Decision: adds "with an entry's code in source blocks".
- Consequences: "The skills stay in markdown, which the skill format requires" is gone; it is no consequence of this decision. Added: the code runs where it stands, and running it takes Emacs.
- Edges: unchanged.

## ADR-20261128-dpfk: Concurrent access to the records is managed by a service we ship

Status on proposal: Proposed

```org
* ADR-20261128-dpfk Concurrent access to the records is managed by a service we ship
** Context
The records are for a team: teammates and their agents read the one graph of
the records and propose record changes to it at the same time, and a record
change can write several records at once. Relate lets one connection open a
store for writing and refuses a second with =storage locked=. =relate serve=
serves one store over Bolt, MCP and HTTP. Two transactions that write one
node conflict, and one must retry; a long write beside a steady stream of
short ones keeps losing. A rule that every client must remember to apply is
one some client forgets.
** Decision
We will run =relate serve --bolt= as the one writer of the records database,
and put a service in front of it as its only client, shipped with the recs
files. The service applies each record change, however many records it
writes, as one transaction, and holds the write rules and the reads, so every
client that sends it a request meets the same ones. recs-db reaches the
records only through the service.
** Consequences
A record change is written whole or not at all. Conflicts between record
changes sent at the same time are the service's to manage, and no client
retries. A record change is checked against the records as they stand when
the service applies it. Every client meets the same write rules and the same
reads, so no one has to remember them. The service is one more process to
run, and no one reads or changes the records while it is down. recs-db holds
no rule of its own, so a rule changes in the service alone.
```

Edges:

- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: uses UL-20261015-3h0t (Agent)
- from §Context: cites ADR-20261128-0x9q §Decision
- from §Decision: uses UL-20261015-0twc (Record)
- from §Decision: uses UL-20261015-4pyj (Record change)
- from §Consequences: uses UL-20261015-0twc (Record)
- from §Consequences: uses UL-20261015-4pyj (Record change)

What changed from the last draft:
- Title: was "One service owns the records database, and every read and write goes through it". The record keeper's candidates were "a service we provide" and "a service we ship"; "ship" is the word `rework.org` already uses.
- Context: re-checked against the true context, concurrent access by a team to one graph: "read the records and propose record changes at the same time" now reads "read the one graph of the records and propose record changes to it at the same time", and adds that a record change can write several records at once. "Two writers that write one node" is now "Two transactions that write one node", which is what conflicts.
- Decision: "applies record changes one at a time" is now "applies each record change, however many records it writes, as one transaction". The service is shipped with the recs files.
- Consequences: "Record changes are applied in order, each tracked, and no writer retries against another" rested on one at a time; it is now "A record change is written whole or not at all" and "Conflicts between record changes sent at the same time are the service's to manage, and no client retries". Added "A record change is checked against the records as they stand when the service applies it": what holds today, and what the open question below asks about. Nothing about a change naming the point it is based on is decided here.
- Edges: added §Context uses UL-20261015-3h0t (Agent) ("their agents"), §Context cites `ADR-20261128-0x9q` §Decision (the records database and the one graph), §Decision uses UL-20261015-0twc and UL-20261015-4pyj, and the §Consequences edges.

Kept from the earlier cut (where the behaviour taken out of this ADR goes):
- "refuses a change that breaks a write rule whatever client sent it": an extension at the step that sends the change, in the use case successors of `UW-20261014-8c8f: Create a record`, `UW-20261014-wewg: Supersede a record` and `UW-20261014-zb7e: Retire a record`; each write rule (`service/priv/rules/`) is a business rule those extensions cite, and the text a person reads on the refusal is a UI record.
- "answers every read, applying \"Accepted, as of P\" itself": "Accepted, as of P" goes to a business rule (the one that defines the records as of a point, cut from `ADR-20261128-szsy` in change 2), cited by the steps of the read use case.
- "for every command, read or write, it sends a request to the service and shows the answer": a sequence, and what recs-db prints is a UI record. What stays is that recs-db reaches the records only through the service.

## ADR-20261128-2r7w: Write the records service in Elixir

Status on proposal: Proposed

```org
* ADR-20261128-2r7w Write the records service in Elixir
** Context
The service manages concurrent access to the records: it applies record
changes from several clients, each as one transaction, while it answers
reads beside them. Concurrency and parallelism are hard to get right. Elixir
runs on the Erlang virtual machine and uses OTP, which builds them into the
runtime and its tooling: lightweight processes that share nothing and pass
messages, supervisors that restart a failed process, and patterns such as
the GenServer.
** Decision
We will write the service as a small web server in Elixir, on OTP.
** Consequences
The service's concurrency and parallelism are built from OTP's processes,
supervisors and GenServers. Whoever changes the service works in Elixir.
```

Edges:

- from §Context: uses UL-20261015-0twc (Record)
- from §Context: uses UL-20261015-4pyj (Record change)
- from §Context: cites ADR-20261128-dpfk §Decision

What changed from the last draft:
- Context: was "queues record changes from several clients and applies them one at a time, while it answers reads beside them". Now the need (manage concurrency and parallelism) and what OTP gives for it: the reason for the decision.
- Decision: adds "on OTP".
- Consequences: "queues and applies changes with Elixir's primitives for concurrency and parallelism, and answers reads beside them" is now what the service's concurrency is built from.
- Edges: added §Context uses UL-20261015-0twc; the cite of `ADR-20261128-dpfk` now names §Decision.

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

Attribution: `ADR-20261128-0x9q` no longer decides that git holds no records, so it falsifies only what says a record is a file, an org heading or drawer, or an org link, or is read from disk. What says a record change is a commit falls to change 2, whose `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own` supersedes `ADR-20261015-70tz: A record change is one commit of its own`; those sentences are listed last, under change 2, and are not replaced when this change is accepted.

Counts: `0x9q` 31 items (21 in `AGENTS.md`, 10 records under `docs/`; 39 sentences or examples in all), 3 of them with no replacement yet (items 7, 12, 22); `1kjw` 0; `dpfk` 2; `2r7w` 0; change 2 (`qd7w`) 3, plus one sentence of `qd7w` itself.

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

### `ADR-20261128-dpfk: Concurrent access to the records is managed by a service we ship`

1. `AGENTS.md`, line 41:

```
This project uses an embedded property-graph database powered by Relate (`.relate_recs.rl`) for fast queriability, native Lucene full-text search, and local vector embeddings.
```

Replacement (`rework.org`: a project's `AGENTS.md` says only where its service is; the address is recs-db's default):

```
This project's records are in a records database served by the records service at `http://127.0.0.1:4790`; recs-db reaches them only through the service.
```

2. `AGENTS.md`, lines 43-48, the command list of `bin/recs-db` (`search`, `blast-radius`, `context`, `lineage`, `stale-citations`), which reads the embedded store:

```
The CLI tool `bin/recs-db` (and `skills/scripts/recs-db`) provides:
```

Replacement: the commands of the recs-db that is the service's client, as its usage text in `recs_db/lib/recs_db/cli.ex` gives them; what each does is recs-db's own use cases' to say (`rework.org`, "recs-db"), not this change's, so the wording waits on them. (Line 49, `sync`, is `0x9q`'s, item 1.)

Checked and not falsified: nothing under `docs/` names how the records are reached.

### `ADR-20261128-2r7w: Write the records service in Elixir`

None. No record or line of `AGENTS.md` names the language of the service. (`bin/recs-db` is the Python tool `dpfk`'s item 2 covers; 2r7w decides the service, not recs-db.)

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

Run 2026-11-28 on a throwaway store, never the standing one. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` (no refusals); the service ran against it with `RECS_STORE=<scratch>/store RECS_PORT=4791 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17688 mix run --no-halt`; `rework-material/drafts/ul-abandoned.json` was proposed and accepted into it first (`UL-20261128-x9mt: Abandoned`, applied at 2026-11-28T18:36:31.201543191Z and 18:36:31.384728213Z). Each check ran from `recs_db/` with `./recs-db --service http://127.0.0.1:4791 check form <file>`.

```
== change 1 alone
The change would be applied; nothing was written.
exit 0
== change 1 + change 2 + create-a-record.json (22 records)
The change would be applied; nothing was written.
exit 0
```

A control, change 1 with `dpfk`'s cite of `0x9q` naming a section `Nope`, was refused by `cited_section_exists`, so the rules were live. The service was stopped by its pid, and no `relate serve` is left.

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

