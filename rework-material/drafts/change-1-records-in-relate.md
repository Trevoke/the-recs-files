# Change 1: successors to ADR-20261015-0v6s, and the service records (draft, not proposed)

One change: both successors of 0v6s must be written in the same change, since the service refuses a successor to a record no longer Accepted.

The projection question is settled (record keeper, 2026-11-28, option (a)): a projection is a read the service answers and no projection is kept as a file. `ADR-20261128-1kjw` carries the knowledge base alone.

The projection is not an architectural decision (record keeper, 2026-11-28): it is a feature of the system, and the architectural decision is that the records are stored in the graph (`ADR-20261128-0x9q`). The draft `ADR-20261128-vmdx: Answer a projection as a read of the service, and keep none as a file` is removed from this change, in this file and in the `.json`. Its behaviour lands in the use case and spokes outlined in the report (a use case for reading a category's records, and its UI record); nothing of that is drafted yet, since the form of a use case is not agreed. The sentences the projection decision falsifies are kept at the end of this file, and now fall to that projection feature, not to any record of this change. This change is four records: `0x9q`, `1kjw`, `dpfk`, `2r7w`.

`ADR-20261128-dpfk` is cut back to its pattern and its why (see its section).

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

After (the ruling's test applied, 2026-11-28):

```org
* ADR-20261128-dpfk One service owns the records database, and every read and write goes through it
** Context
The records are for a team: teammates and their agents read the records and
propose record changes at the same time. Relate lets one connection open a
store for writing and refuses a second with =storage locked=. =relate serve=
serves one store over Bolt, MCP and HTTP. Two writers that write one node
conflict, and one must retry; a long write beside a steady stream of short
ones keeps losing. A rule that every client must remember to apply is one
some client forgets.
** Decision
We will run =relate serve --bolt= as the one writer of the records database,
and put one small service in front of it as its only client. The service
applies record changes one at a time, and holds the write rules and the
reads, so every client that sends it a request meets the same ones. recs-db
is the service's client and reaches the records only through it.
** Consequences
Record changes are applied in order, each tracked, and no writer retries
against another. Every client meets the same write rules and the same reads,
so no one has to remember them. The service is one more process to run, and
no one reads or changes the records while it is down. recs-db holds no rule
of its own, so a rule changes in the service alone.
```

Edges:

- from §Context: uses UL-20261015-0twc
- from §Context: uses UL-20261015-4pyj
- from §Decision: uses UL-20261015-4pyj

Before:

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

Cut, and where each piece goes (test: describing it names a verb, an argument or a sequence of events, so it is behaviour; in the new shape behaviour is a use case and its spokes):

- "refuses a change that breaks a write rule whatever client sent it": a refusal is an extension at the step that detects it (`rework.org`, "Shape of the Stone reshape"), so it goes to an extension at the step that sends the change, in the use case successors of `UW-20261014-8c8f: Create a record`, `UW-20261014-wewg: Supersede a record` and `UW-20261014-zb7e: Retire a record`; each write rule (`service/priv/rules/`) is a business rule those extensions cite, and the text a person reads on the refusal is a UI record. What stays in the ADR is where the rules are held: in the service, so every client meets the same ones.
- "answers every read, applying \"Accepted, as of P\" itself": what a read gives is behaviour. "Accepted, as of P" goes to a business rule (the one that defines the records as of a point, cut from `ADR-20261128-szsy` in change 2), cited by the steps of the read use case outlined in the report. What stays is that every read goes through the service.
- "for every command, read or write, it sends a request to the service and shows the answer": a sequence, and "shows the answer" is what recs-db prints, a UI record. What stays is that recs-db reaches the records only through the service.
- Context, "A filter that every client must remember to apply": "filter" named the cut behaviour; the why now reads "A rule that every client must remember to apply", which covers write rules and reads alike.
- Consequences, "reads through the same filter, so no one has to remember it": now "the same reads, so no one has to remember them".

Kept as pattern, a judgement for the record keeper to check: "applies record changes one at a time" names no actor outside the system (triage Q1: how the inside is built); its outside effect, one stamp per change, is in `ADR-20261128-qd7w`.

Edge dropped: §Decision uses UL-20261015-x3nr (Accepted), which only the cut sentence used.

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
