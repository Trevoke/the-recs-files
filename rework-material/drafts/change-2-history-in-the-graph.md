# Change 2: successor to ADR-20261015-70tz, its companions, and a successor to ADR-20261015-nz3v (draft, not proposed)

Narrowed 2026-11-28: `zvqv` and the Context of `qd7w` speak of accepted records only (every record is immutable except a proposed one). Re-checked 2026-11-28 against the record keeper's ruling on the projection (behaviour is not an architectural decision: if describing the record names a verb, an argument or a sequence of events, it is behaviour, which goes to a use case and its spokes). `zvqv`, `qd7w` and `szsy` stay, each cut back to its pattern and its why; each section shows the after, the before and where each cut sentence goes. `hqcr` fails as a whole and is removed from the `.json` (OPEN). This change is three records now.

## ADR-20261128-zvqv: Every change to an accepted record supersedes it

Supersedes: ADR-20261015-nz3v

Status on proposal: Proposed

Narrowed 2026-11-28 by the record keeper's decision: every record is immutable except a proposed one, which is revised freely, its `recorded_at` becoming the stamp of the revision and no earlier wording kept; once accepted, any change supersedes it. A proposed record is a decision still being shaped, not yet in the system.

After (narrowed to accepted records, record keeper's decision of 2026-11-28: every record is immutable except a proposed one):

```org
* ADR-20261128-zvqv Every change to an accepted record supersedes it
** Context
An accepted record's text is what the record keeper agreed to, and records,
code and plans cite it. An edit in place changes what each citation meant
without anyone agreeing to the new meaning, and loses what the record once
decided. Some changes only bring an accepted record's wording closer to its
intent. Nygard's accepted records are never edited; a superseded one stays,
and points at its successor. A proposed record is a decision still being
shaped, and no decision rests on it.
** Decision
We will make every change to an accepted record, its title and its wording
included, as a new record that supersedes the old. We will never edit an
accepted record.
** Consequences
Every accepted record the project has had stays readable, beside what
replaced it, and an accepted record's status is the only thing about it that
changes. A change that only brings wording closer to its intent is a
supersede, and there is no clarification.
```

Edges:

- from §Context: uses UL-20261015-5dhq
- from §Context: uses UL-20261015-aycy
- from §Context: uses UL-20261015-5wrg
- from §Context: uses UL-20261015-qzvs
- from §Decision: uses UL-20261015-0twc
- from §Decision: uses UL-20261015-x3nr
- from §Decision: uses UL-20261028-chtt
- from §Consequences: uses UL-20261015-5wrg
- from §Consequences: uses UL-20261015-yr9q

Before this decision (the draft as it stood, 2026-11-28 earlier):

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
as a new record that supersedes the old. We will never edit a record once it
is written.
** Consequences
Every record the project has had stays readable, beside what replaced it,
and a record's status is the only thing about it that changes. A change that
only brings wording closer to its intent is a supersede, and there is no
clarification.
```

Edges:

- from §Context: uses UL-20261015-5dhq
- from §Context: uses UL-20261015-aycy
- from §Context: uses UL-20261015-5wrg
- from §Decision: uses UL-20261015-0twc
- from §Decision: uses UL-20261028-chtt
- from §Consequences: uses UL-20261015-5wrg
- from §Consequences: uses UL-20261015-yr9q

Before:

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

Cut, and where each piece goes:

- §Decision, "and never reuse a record's identifier": a rule with no actor and no occasion (triage Q7). It is already said in the Consequences of `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters` and in `UL-20261015-fdb5: Rejected` ("its identifier stays taken"); "cite, never restate" gives it one home. `dissolve/map.md` sends `F-20261026-tacr` §5 here (to `nz3v`'s successor); that destination now falls to the 77gd Consequences and `Rejected` alone, and whether "never reuse" is itself a business rule rather than an ADR consequence is the same test applied to 77gd (not in this change; listed as open in the report).
- §Consequences, "A supersede sweeps the old record's citations to its successors": a step. It is step 5 of `UW-20261014-wewg: Supersede a record` already ("sweeps the old record's citations"), and goes to that step of its use case successor. **dup**.
- §Consequences, "The record keeper no longer decides whether an edit keeps a record's intent, and the agent no longer assesses it": actors and what they do, a sequence. It is the falsified-sentence list of this ADR, not its text: extension 1a of `Supersede a record` (1a1-1a3) goes in that use case's successor, and `UW-20261014-q1yj: Clarify a record` is retired. "There is no clarification" stays as the consequence.

Kept: the pattern (a record is never edited; a change is a new record that supersedes it) and its why (Context). Edges dropped: §Decision uses UL-20261026-3m08 (Identifier); §Consequences uses UL-20261015-hw61 (Sweep), UL-20261015-5dhq (Record keeper), UL-20261015-3h0t (Agent).

## ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own

Supersedes: ADR-20261015-70tz

Status on proposal: Proposed

After (the ruling's test applied, 2026-11-28):

```org
* ADR-20261128-qd7w Write each record change to the records database under one stamp of its own
** Context
A record change writes one or more records and the status changes it makes,
often with successors to the records whose sentences it falsifies. An
accepted record never changes once written; only its status does. Git holds no records, so
no commit marks when the truth changed. Other work, such as code, skill text
or a plan, goes on in the repository at the same time.
** Decision
We will write each record change to the records database as one change under
one stamp. Every record it writes carries the stamp as =recorded_at=; every
status change it makes is a status-change node of its own, linked from its
record, at the stamp. Edges carry no time. A change is everything recorded
at its stamp.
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
- from §Context: cites ADR-20261128-zvqv §Decision

Before:

```org
* ADR-20261128-qd7w Write each record change to the records database under one stamp of its own
** Context
A record change writes one or more records and the status changes it makes,
often with successors to the records whose sentences it falsifies. An
accepted record never changes once written; only its status does. Git holds no records, so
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

Cut, and where it goes:

- §Decision, "We will write a proposal in a change of its own, before the change that accepts or rejects it": a sequence of events. Two homes: the order is the steps of the use case successors of `Create a record` (step 3 writes the record as proposed, step 6 marks it accepted, with steps 4-5 between) and of `Supersede a record` (steps 2 and 5); the constraint the service enforces is a business rule with no actor and no occasion, candidate title *A record takes at most one status change in a change* (candidate, not agreed), realized by `service/priv/rules/one_status_change_per_change.cypher`, with `status_move.cypher`'s order (Proposed before Accepted, Rejected or Withdrawn) as the rule it rests on. A change that breaks it is refused at the step that sends it: an extension.

Kept: one change, one stamp; what carries the stamp; edges carry no time; a change is everything recorded at its stamp. Edges dropped: §Decision uses UL-20261015-qzvs (Proposed) and UL-20261015-x3nr (Accepted), which only the cut sentence used.

## ADR-20261128-szsy: Take the point of the records from Relate's clock, to the nanosecond, as a string

Status on proposal: Proposed

After (the ruling's test applied, 2026-11-28):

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
the records, kept to the nanosecond and passed as a string.
** Consequences
Stamps strictly increase even when the wall clock steps back. Every change
writes the clock node, so two changes written at once conflict, and stamp
order follows commit order. A point passed through a client that keeps only
microseconds would lose its last three digits, so it is passed as a string.
```

Edges:

- from §Context: uses UL-20261015-4pyj
- from §Context: uses UL-20261015-0twc
- from §Context: uses UL-20261015-rj8e
- from §Decision: cites ADR-20261128-qd7w §Decision

Before:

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

Cut, and where each piece goes:

- §Consequences, "The records as of a point P are the records recorded by P whose latest status change at or before P is Accepted, with their edges to records recorded by P.": what a read gives, stated in general with no actor and no occasion: a business rule (triage Q7; as Stone's rule that defines "due" is cited by its trigger). Candidate title *The records as of a point are those Accepted at it* (candidate, not agreed). The read use case's steps cite it (see the report's outline), and so does the step that checks a realization against the records.
- §Decision, the example "as =2026-11-26T10:14:07.512309826Z=": the spelling of a point where it crosses the boundary (`--as-of`, a commit that names it) is an input/output format (triage Q3). Candidate IO title *A point of the records is written as a UTC timestamp to the nanosecond* (candidate, not agreed). The ADR keeps the choice to keep nanoseconds and pass the point as a string, with its why (Python's =datetime= keeps microseconds).

Kept: the stamp from =datetime.statement()= through one clock node, once per change; the stamp is the point. Edges dropped: §Consequences uses UL-20261015-0twc (Record) and UL-20261015-x3nr (Accepted), which only the cut sentence used.

## ADR-20261128-hqcr: Name the point of the records on the commit that brings the code up to it

Status on proposal: not proposed; removed from this change (OPEN, see the report)

Before (kept for the record keeper; not in the `.json`):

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

Every sentence fails the test, so nothing is left for an ADR and the record is removed from the `.json`. Whether any architectural decision remains is OPEN (the question framed in the report).

- §Decision, "name the point of the records that code in git matches on the top-level merge, rebase or squash commit that brings the code up to it": an actor doing something on an occasion. A step of the use case successor of `UW-20261015-nkb5: Realize a change to the system`, after step 7 (the record keeper agrees), which has no such step today.
- §Context, "How it names that point depends on its realization modality": the same step done in different ways, with what is done unchanged: a variation of that step (triage Q10), one entry per realization modality, code in git the first.
- §Consequences, "The commits in between name no point, and a reader takes the point from the commit that brought the code up to it": a constraint with no actor (business rule, Q7) or part of the step; which, is in the OPEN question.
- §Consequences, "Which records the code matches is read from the records database as of that point": a step of the use case that checks a realization against its records (`Realize a change to the system` step 5, "checking each step against the records it cites"), citing the rule cut from `ADR-20261128-szsy`.
- §Consequences, the PLACEHOLDER on how the point is written on the commit: an input/output format (Q3), the same IO record as the spelling of a point, or one of its own for the commit line.
