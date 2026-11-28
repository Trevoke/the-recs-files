# Change 2: successor to ADR-20261015-70tz, its companions, and a successor to ADR-20261015-nz3v (draft, not proposed)

## ADR-20261128-zvqv: Every change to a record supersedes it

Supersedes: ADR-20261015-nz3v

Status on proposal: Proposed

```org
* ADR-20261128-zvqv Every change to a record supersedes it
** Context
A record's text is what the record keeper agreed to, and records, code and
plans cite it. An edit in place changes what each citation meant without
anyone agreeing to the new meaning, and loses what the record once decided.
Some changes only bring a record's wording closer to its intent. Nygard's
records are never edited; a superseded one stays, and points at its
successor.
** Decision
We will make every change to a record, its title and its wording included,
as a new record that supersedes the old, and never reuse a record's
identifier. We will never edit a record once it is written.
** Consequences
Every record the project has had stays readable, beside what replaced it,
and a record's status is the only thing about it that changes. A supersede
sweeps the old record's citations to its successors. A change that only
brings wording closer to its intent is a supersede, and there is no
clarification. The record keeper no longer decides whether an edit keeps a
record's intent, and the agent no longer assesses it.
```

Edges:

- from §Context: uses UL-20261015-5dhq
- from §Context: uses UL-20261015-aycy
- from §Context: uses UL-20261015-5wrg
- from §Decision: uses UL-20261015-0twc
- from §Decision: uses UL-20261026-3m08
- from §Decision: uses UL-20261028-chtt
- from §Consequences: uses UL-20261015-hw61
- from §Consequences: uses UL-20261015-5wrg
- from §Consequences: uses UL-20261015-yr9q
- from §Consequences: uses UL-20261015-5dhq
- from §Consequences: uses UL-20261015-3h0t

## ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own

Supersedes: ADR-20261015-70tz

Status on proposal: Proposed

```org
* ADR-20261128-qd7w Write each record change to the records database under one stamp of its own
** Context
A record change writes one or more records and the status changes it makes,
often with successors to the records whose sentences it falsifies. A record
never changes once written; only its status does. Git holds no records, so
no commit marks when the truth changed. Other work, such as code, skill text
or a plan, goes on in the repository at the same time.
** Decision
We will write each record change to the records database as one change under
one stamp. Every record it writes carries the stamp as =recorded_at=; every
status change it makes is a status-change node of its own, linked from its
record, at the stamp. Edges carry no time. A change is everything recorded
at its stamp. We will write a proposal in a change of its own, before the
change that accepts or rejects it.
** Consequences
Every change to the truth has a single point in time, found by its stamp,
and the records can be read as they stood at any stamp. Records changed
together share one stamp, so no change node and no second numbering is
needed. A record change never rides along with code. The history of the
records is in the records database alone, and is lost with it.
```

Edges:

- from §Context: uses UL-20261015-4pyj
- from §Context: uses UL-20261015-0twc
- from §Context: uses UL-20261015-5wrg
- from §Context: uses UL-20261015-wsw6
- from §Decision: uses UL-20261015-4pyj
- from §Decision: uses UL-20261015-0twc
- from §Decision: uses UL-20261015-qzvs
- from §Decision: uses UL-20261015-x3nr
- from §Context: cites ADR-20261128-zvqv §Decision

## ADR-20261128-szsy: Take the point of the records from Relate's clock, to the nanosecond, as a string

Status on proposal: Proposed

```org
* ADR-20261128-szsy Take the point of the records from Relate's clock, to the nanosecond, as a string
** Context
A record change needs a stamp that orders it among all the others, and the
records need a point a realization can name. Relate numbers each committed
write =relate:<n>=; the number has gaps, only a committed write returns it,
no procedure reads it, and a copied store forks it. Relate's
=datetime.statement()= reads one wall-clock instant, pinned when the
statement starts, to the nanosecond. A wall clock can step back. Python's
=datetime= carries only microseconds.
** Decision
We will take each change's stamp from =datetime.statement()=, through one
clock node that holds the last stamp: the change takes the clock's reading,
or the last stamp plus one nanosecond where the reading has not passed it,
and sets it on the clock node, once per change. That stamp is the point of
the records, carried as a string to the nanosecond, as
=2026-11-26T10:14:07.512309826Z=.
** Consequences
Stamps strictly increase even when the wall clock steps back. Every change
writes the clock node, so two changes written at once conflict, and stamp
order follows commit order. A point passed through a client that keeps only
microseconds would lose its last three digits, so it is passed as a string.
The records as of a point P are the records recorded by P whose latest
status change at or before P is Accepted, with their edges to records
recorded by P.
```

Edges:

- from §Context: uses UL-20261015-4pyj
- from §Context: uses UL-20261015-0twc
- from §Context: uses UL-20261015-rj8e
- from §Consequences: uses UL-20261015-0twc
- from §Consequences: uses UL-20261015-x3nr
- from §Decision: cites ADR-20261128-qd7w §Decision

## ADR-20261128-hqcr: Name the point of the records on the commit that brings the code up to it

Status on proposal: Proposed

```org
* ADR-20261128-hqcr Name the point of the records on the commit that brings the code up to it
** Context
A realization matches the records as of a point. How it names that point
depends on its realization modality. With code in git, the commits that
bring the code up to a point may each move only part of the way.
** Decision
We will name the point of the records that code in git matches on the
top-level merge, rebase or squash commit that brings the code up to it.
** Consequences
The commits in between name no point, and a reader takes the point from the
commit that brought the code up to it. Which records the code matches is
read from the records database as of that point. [PLACEHOLDER: how the point
is written on the commit; rework.org gives a squash commit's =Records:= line
as an example only.]
```

Edges:

- from §Context: uses UL-20261015-rj8e
- from §Context: uses UL-20261015-jekq
- from §Context: cites ADR-20261128-szsy §Decision
