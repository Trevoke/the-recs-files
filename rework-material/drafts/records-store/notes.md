# Notes: the records store, a term, and its sweep

One proposal, `proposal.org`, source record `?ul-store`: one new term,
`?ul-store Records store` (Record management), 17 successors that say
"records store" where their record says "records database" or "the store"
for it, and 47 moved edges of 35 records. Nothing is retired; two titles
change (ADR-97, ADR-105).

Direction: rework.org, "Records store (record keeper, 2026-12-10)":
"records database" and "records store" are one concept, and "records store"
is the word; a term of Record management. RelateDB is the specific store, and
the sort of store it is is a graph database. Swept through the records in one
pass.

Opened with `./recs-db show` before use: IO-103, IO-111, IO-117, UL-52,
UL-99, UL-107, BC-5, BR-66, BR-102, and each record the searches below hit
(the whole text of each candidate, read from `--json show`).

## The term

`IO-103: The text of a ubiquitous language record`, the writer's lines, read
against the draft:

    * ?ul-store Records store       BELONGS_TO BC-5, USES UL-99
    The graph database that holds a project's [[UL-99][records]].

- in general: a graph database, the record keeper's words for the sort of store;
- what sets it apart: it holds a project's records. `UL-99: Record`
  (Record management), not `UL-52: Standing record` (Record management): the
  store holds every record, proposed, superseded, retired and abandoned
  ones too, so "records" and not "standing records";
- reads in place of the term: "run relate serve as the one writer of the
  records store" reads "… of the graph database that holds a project's records";
- no list, nothing on how it is written, read or used. "That holds" is the
  relation that sets it apart, kept as the ruling on the term successors
  draft read IO-103's "what it does" line (rework.org, "On the term successors
  draft", Question 1).
- RelateDB is not named: it stays in `ADR-94: Store the graph of the records
  in a Relate database`, as the ruling gives.
- "project" is no term of the ubiquitous language; UL-112 Reification
  modality says "a project's" the same way, uncited.

BR-66 (`A record has edges only to its own category and the categories its
category points to`): the term uses only UL-99, a term, and belongs to BC-5,
a bounded context; each successor is an ADR, BR, DD or IO record, each of
whose categories points to terms.

## Searches

`./recs-db search` on "records database", "records store", "the database",
"Relate database", "the store", "database", "store", "Relate", "RelateDB" and
"graph". Search matches words, not phrases, so each standing record (174, by
`projection` on every category) was dumped with `--json show` and its text
grepped for "database", "store", "Relate" and "graph" as well; and "hold",
"held", "kept", "keeps" were grepped in the use cases, business rules, UI,
I/O and data description records for a phrase that means the store without
naming it. No standing record says "records store" today.

## The sweep, record by record

| Record | Where | Old phrase | Call |
|---|---|---|---|
| ADR-94 | title | "…in a Relate database" | stays: names the specific store, RelateDB, which the ruling leaves to ADR-94 |
| ADR-94 | Context | "A Relate store re-parsed from those files" | stays: the second copy recs-db's `sync` built, not the records store |
| ADR-94 | Context | "A Relate database that holds the records themselves" | stays: the option weighed, Relate by name |
| ADR-94 | Decision | "in a Relate database, the records database:" | sweep: "…, the records store:" (the sentence names the Relate database as the records store; the line break inside the phrase goes, to keep the edge on one line) |
| ADR-94 | Consequences | "held once, in the records database" | sweep |
| ADR-94 | Consequences | "a client of the records database" | sweep |
| ADR-94 | Consequences | "Relate keeps no history of a store"; "open a store for writing" | stays: what Relate does with any store of its own |
| ADR-94 | Consequences | "keeps its records in a Relate database" | stays: RelateDB-specific, the decision itself |
| ADR-97 | title | "…the one writer of the records database" | sweep: "…the one writer of the records store" |
| ADR-97 | Context | "Relate lets one connection open a store for writing" | stays: Relate, any store |
| ADR-97 | Context | "hold the records database for writing" | sweep |
| ADR-97 | Context | "opens the store itself"; "opens the store in a process of its own" | sweep (doubtful, Question 2): the paragraph's subject is the openers of the records database |
| ADR-97 | Decision | "the one writer of the records database" | sweep |
| ADR-97 | Consequences | "holds the store" | sweep: the writing relate serve holds the records store |
| ADR-98 | Context | "the records move to the records database" | sweep |
| ADR-100, ADR-103, ADR-104 | Context, Consequences | "Relate's =toString()=", "=relate serve=", "a Relate extension" | stays: Relate itself, not the store |
| ADR-101 | Context | "a copied store carries on its source's sequence" | stays (doubtful, Question 2): how Relate numbers the commits of any copied store |
| ADR-101 | Consequences | "A copy of the store carries the clock node" | sweep: the clock node is in the records store |
| ADR-102 | Context | "the one graph of the records" | not the concept: the graph the records form, ADR-94 §Context |
| ADR-102 | Context | "the one writer of the records database" | sweep |
| ADR-102 | Consequences | "a read-only follower of the store" | sweep |
| ADR-105 | title | "…to the records database under a version of its own" | sweep: "…to the records store under a version of its own" |
| ADR-105 | Context | "now in the records database" | sweep |
| ADR-106 | Context | "reading an embedded store through the =relate= Python package" | stays (doubtful, Question 2): the earlier recs-db's re-parsed Relate store of ADR-94 §Context, embedded in-process |
| ADR-106 | Consequences | "reaches Relate through boltx" | stays: Relate itself |
| ADR-107 | Context | "The [[UL-99][records]] database held nothing" | sweep: "The records store held nothing" |
| ADR-108 | Consequences | "A copy of the store carries its sequences on" | sweep |
| ADR-112 | Context | "a copy of the store of 370 records" | sweep |
| ADR-112 | Context | "since Relate walks every path", "every path in Relate" | stays: Relate itself |
| ADR-113 | Context | "now in the records database" | sweep |
| ADR-113 | Context | "Relate keeps no history of a store" | stays: Relate, any store |
| ADR-114 | Consequences | "A search of the stored text" | not the concept |
| ADR-115 | Context | "which the records database does not keep" | sweep |
| ADR-118 | Context | "Relate keeps no history of a store … a read of a store" | stays: Relate, any store |
| ADR-118 | Context | "kept in the graph", "A graph's history" | not the concept |
| ADR-124 | Context | "the [[UL-99][records]] database held 121 records" | sweep |
| ADR-124 | Context | "the records database kept no grouping" | sweep |
| ADR-124 | Context | "which doubles the store" | sweep |
| ADR-126 | Context | "the purpose of the graph" | not the concept |
| ADR-136 | Decision | "a Graphviz graph" | not the concept |
| BR-67 | examples 1, 2 | "Run one database" | not the concept: an example decision's title |
| BR-108 | example 6 | "the records database does not hold"; "the records database holds EX-4" | sweep |
| DD-38 | docstring | "a record the records database holds" | sweep; the uses edge is on the line before the block, as IO-111 gives (no edge in a docstring) |
| IO-85 | text | "a record not held" | not swept: names no holder |
| IO-110 | writer | "as the records database holds it" | sweep |
| IO-112 | Each rule, identifier | "a record the records database holds" | sweep |
| IO-113 | Each rule, entry | "as the records database holds it" | sweep |
| IO-113 | example, in a block | "The records database is copied on every write." | sweep, as ruled (Question 1): "The records store is copied on every write.", with no edge, a block holding none |

Ruled 2026-12-10 (rework.org, "On the records store draft"): the draft is
agreed; IO-113's example line is swept, ADR-97's two "opens the store" are
swept as drafted, ADR-101's "a copied store" and ADR-106's "an embedded
store" stay, and "project" stays.

17 records swept: ADR-94, ADR-97, ADR-98, ADR-101, ADR-102, ADR-105,
ADR-107, ADR-108, ADR-112, ADR-113, ADR-115, ADR-124, BR-108, DD-38, IO-110,
IO-112, IO-113.

How each successor is written: its record's text as `--json show` gives it,
with each phrase above replaced by `[[?ul-store][records store]]` (plain
"records store" in DD-38's docstring), and each edge to a record of this
proposal written to its handle, in the text (`[[?adr-94 §Decision]]`, as
IO-117 gives) and in the properties. Every other edge is carried as it
stands, and each section that now says "records store" gains `USES ?ul-store`
from that section. Nothing else changes, but for two edges the sweep takes
with it: ADR-107 §Context and ADR-124 §Context each cited UL-99 Record only
in "the [[UL-99][records]] database", so neither section uses UL-99 any more,
and their `USES UL-99 from Context` edges go.

## Moves

Every edge of a standing record outside the proposal to a swept record, from
`./recs-db --json cited-by` on each: 47 edges of 35 records (ADR-100, ADR-103,
ADR-104, ADR-106, ADR-114, ADR-118, ADR-126, ADR-129, ADR-131, ADR-132,
ADR-134, BR-92, BR-94, BR-95, BR-97, BR-98, BR-99, BR-100, BR-101, DD-37,
DD-39, DD-41, DD-42, DD-43, DD-45, IO-106, IO-108, IO-109, IO-111, IO-116,
IO-117, UC-125, UC-132, UC-135, UI-66). Edges among the swept records are
written to the successors.

`rework-material/drafts/form-io/check-moves.py` failed on this file: its
pattern for a moved edge ended `to (\S+)$`, and a move to a record's sections
(`ADR-101 §Consequences from Context to ?adr-101 §Consequences`, as IO-110
gives) has sections after the name. At the record keeper's direction its end
is widened to `to (\S+)(?: §.*)?$` in this commit, nothing else changed. Run
from the repository root:

```
needed 47 held 47 missing 0 extra 0
```

On `ul-successors/proposal.org` it parses every move (held 259). Run as of
before TRF-159's acceptance (a /tmp copy passing `--as-of
2026-12-10T14:37:26Z` to `cited-by`): `needed 259 held 259 missing 0 extra 0`.
Run today, with TRF-159 accepted, it gives needed 0 held 259, then fails
sorting the extras, as the script did before this change (Other faults).

## Check

`./recs-db check form ../rework-material/drafts/records-store/proposal.org`:

```
The change would be applied; nothing was written.
```

## Questions for the record keeper (ruled 2026-12-10)

All three ruled (rework.org, "On the records store draft"): (1) the records
store, swept with no edge; (2) the line falls as drafted; (3) "project" stays
(logged in rework.org as a word no term holds).

1. IO-113's example "an accepted proposal that only retires" gives EX-9 "Back
   up the records every night" a reason, in a block: "The records database is
   copied on every write." If "the records" there are the example project's
   records in our sense, it is the records store and the line takes "records
   store" (with no edge, a block holding none); if they are the example
   library's own records, it is some other database and stays. Left as it
   stands. Which is it?
2. Where Relate's own behaviour is described, "a store" is Relate's word for
   any database it opens. I kept it where the sentence is about Relate and
   any store (ADR-94, ADR-97 "open a store for writing", ADR-113, ADR-118,
   ADR-101 "a copied store carries on its source's sequence", ADR-106 "an
   embedded store"), and swept it where "the store" is the records store
   named just before (ADR-97 "opens the store itself", "opens the store in a
   process of its own", "holds the store"; ADR-101, ADR-108, ADR-112 "a copy
   of the store"; ADR-102 "a follower of the store"; ADR-124 "doubles the
   store"). The doubtful ones are ADR-97's two "opens the store" (the openers
   described are Relate's, for any store) and ADR-101's "a copied store".
   Does the line fall where you want it?
3. The definition says "a project's records". "Project" is no term; UL-112
   uses the word the same way. Is it the word, or should the definition say
   whose records otherwise ("the records of one system")?

## Other faults (listed, not fixed)

- `check-moves.py` could not read a move that names the sections it moves
  to (fixed in this commit, above). It still fails printing the extras where
  a held move has no "from" section and another has one (sorting None
  against a string); not fixed.
- `./recs_db/recs-db`, run from the repository root, fails with an escript
  "corrupt atom table" error loading `recs_db_escript`; run from `recs_db/`
  as `./recs-db` it works.
- The older ADR records cite a record as `[[ADR-94 §Decision]]`, and the
  records written in the forms of IO-111 and IO-117's examples as
  `[[IO-107][IO-107: A block in a record's text]]`, a description IO-117's
  writer line says a cited edge does not carry; left as each stands.

## Reification (not edited)

No skill and no line of AGENTS.md says "records database". The word already
used there:

- `AGENTS.md:20`: "## The records store (`recs-db`)"
- `AGENTS.md:22`: "The records are kept in the records store, behind the service …"
- `AGENTS.md:55`: "cite the store" (the records store, shortened)
- `AGENTS.md`, "The records store" section: "This project keeps its store in
  the repository, at `records/store`"
- `skills/recs-kickstart/agents-seed.md:17, 38, 218`: "records store"
- `skills/recs-kickstart/agents-seed.md:231`: "Cite what the store says"

Seen in passing: `skills/recs-writing-records/SKILL.md:61`, step 7, "sync
the graph … move its line out from under the Proposed heading", the workflow
of records kept as files, from before the records store.
