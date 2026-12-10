# Notes: System, a term; project swept to system, and this system to the recs files

One proposal, `proposal.org`, source record `?ul-system`: a new term
`?ul-system: System` (Record management), and 20 successors, each changing
only the words below and adding a USES edge to `?ul-system` where the
sentence uses the term; 202 moved edges of 93 standing records. Nothing is
retired. The one new term is System; its definition is a candidate (below).

Direction: the record keeper's ruling, rework.org, "Project and system"
(2026-12-10): "the 'project' is the 'system' - it's 'their system'", one
concept, the vision's word; and "the recs files" where a record means this
system (the recs skills, the service, recs-db). The vision, `docs/vision.org`:
"Every record keeper holds the whole truth of their system in records that
never contradict one another". And, from the coordinator, the dogfooding
problem: these records describe the recs files, which are themselves a
system whose records are kept with the recs files; in each sentence, the
question is whether it means any system the recs files serve (the term) or
this one (the recs files). Where a sentence reads either way, it is a
question below.

Opened before use (`./recs-db show`, or the service's read routes): IO-103,
IO-117, IO-118, IO-123, IO-126, BR-111, BR-67, BR-89, ADR-89, ADR-162,
ADR-168, SG-18, BC-1, BC-5, BC-6, every standing term, UL-31 (retired), and
each of the 20 records the proposal supersedes. Every standing record's
title and text (176 records) was grepped for project/projects/project's
(not projection), system and "recs files".

## 1. The term

`?ul-system: System` (Record management), drafted as:

> A whole that people build and keep to serve a purpose.

Candidate, for the record keeper to agree at the draft. In the form
`IO-103: The text of a ubiquitous language record` gives: what it is in
general (a whole), then what sets it apart (built and kept by people, for
a purpose); it reads in place of the term ("their system" reads "their
whole that people build and keep to serve a purpose"; "a system's record
changes" reads "a whole that people build...'s record changes"); no list,
nothing on use. It has no USES edge, and no edge but its BELONGS_TO to
`?bc-5`.

Why no edge: the brief's wording, "the thing a record keeper's records
describe and its reification makes", would use `UL-6: Record keeper`,
`UL-99: Record` and `UL-111: Reification` (Record reification).
`BR-67: No chain of edges leads back to the record it starts from` forbids
each:

- `UL-6: Record keeper` takes a successor here, `?ul-6`, whose definition
  now uses System ("directs a system's record changes"): System using
  Record keeper closes a loop.
- `UL-99: Record` ("A short statement of one truth about a system") and
  `UL-111: Reification` ("The work that makes a system do what its records
  say") already say "system" in the term's sense, with no edge (question 5).
  Once they take their USES edge to System, a System that uses them closes
  a loop. Today it would not (neither is superseded here); it would block
  their next change.
- Nearly every other term uses Record, so none can carry the tie either.

So the tie between a system and its records lives in the terms that point
at System (Record, Record keeper, Reification), not in System's own
definition.

Other candidates for the record keeper:
- (b) "The software, and the ways of working around it, that a team builds
  and keeps for one purpose." Closer to what the vision gets back, but it
  leans toward a list (software, ways of working), which IO-103 refuses.
- (c) "A whole made to do a job." Shorter, broader: a house is one.

## 2. "The recs files": a term or not

It was a term, and was retired. `UL-31: Recs files` (Record management,
proposed by TRF-83, accepted 2026-11-29): "The set of the skills, recs-db
and the records service that a project keeps its records with." Retired by
TRF-116 on 2026-12-07, reason: "Recs files is the name of the system the
records describe, not a term." `ADR-168 §Decision: Migrate the records once,
in place` still says the migration gave "Recs files" an edge to Record
management (true of the migration, which ran before TRF-116 retired it).
No successor; `./recs-db lineage UL-31`: "Nothing supersedes it, and it
supersedes nothing."

In the draft, "the recs files" is plain words, no edge, as the use cases'
scope line writes it ("The recs files", `IO-118: The text of a use case`).

Question: is "the recs files" a term?
- (a) No: a name, as TRF-116 retired it; written as plain words, as drafted.
- (b) A term again, in Record management, defined from System (e.g. "The
  system that keeps these records and serves every other system's"), and
  each "the recs files" in the sweep and in each use case's scope line
  takes a USES edge to it. A scope line is a field (IO-118), whose edges
  are held by the whole record.
- (c) A name, but held as a record of another category (an architectural
  decision naming the system), not a term.

## 3. The sweep

Calls: **system** (the term, a USES edge to `?ul-system` where a sentence
uses it); **recs files** (this one); **stays** (not this concept, or held
back by a question). Where a section holds the word more than once, the
first is the edge, as the standing records do.

### "project" (every hit, standing records)

| Record | Old phrase | New, or why it stays |
|---|---|---|
| `BC-1: Proposal context` | what a project holds true | what a system holds true; plain word, no edge: a bounded context has edges to no other category (`BR-111: A record has edges only to its category and those it points to`) |
| `BC-5: Record management` | what a project holds true | what a system holds true; no edge, as BC-1 |
| `BC-6: Record reification` | what a project holds true | what a system holds true; no edge, as BC-1. Its "a system that does what they have agreed to" was already there |
| `UL-6: Record keeper` | a project's record changes | a [[?ul-system][system's]] record changes |
| `UL-112: Reification modality` | a project's reification | a [[?ul-system][system's]] reification |
| `UL-117: Records store` | a project's records | a [[?ul-system][system's]] records |
| `ADR-104: Hold the write rules in the records service` §Consequences | A project that writes the records by other means | A [[?ul-system][system]] that writes the records by other means (question 4) |
| `ADR-106: Write the records service in Elixir` §Context | This project's recs-db so far is Python | The recs files' recs-db so far is Python |
| `ADR-122: The system lives apart from any project that uses it` (title) | The system lives apart from any project that uses it | The recs files live apart from any system that uses them |
| ADR-122 §Context | one project, Stone, ... any project can use ... Each project that adopts them | one [[?ul-system][system]], Stone, ... any system can use ... Each system that adopts them (question 3, Stone) |
| ADR-122 §Decision | keep the system in a repository of its own, and keep each project's facts in that project's AGENTS.md | keep the recs files in a repository of their own, and keep each [[?ul-system][system's]] facts in that system's AGENTS.md |
| ADR-122 §Consequences | A project adopts the skills without inheriting another project's vocabulary ... A rule one project needs ... that project's AGENTS.md | A [[?ul-system][system]] adopts ... another system's ... one system needs ... that system's AGENTS.md |
| `ADR-131: A comment in code or a test is a citation and nothing else` §Context | what the project has established (the knowledge base) | what the [[?ul-system][system]] has established (question 2) |
| ADR-131 §Decision | the code reification of any project | of any [[?ul-system][system]] |
| `ADR-132: Ship the system as skills` §Consequences | A project's records hold far more | A [[?ul-system][system's]] records hold far more |
| `ADR-139: Write the knowledge base in org` §Context | what the project has established (the knowledge base) | what the [[?ul-system][system]] has established (question 2) |
| `ADR-141: Manage concurrent access to the records through a service we ship` §Consequences | so a project may read the records by other means ... the project's own affair ... Every project that adopts the system | so a [[?ul-system][system]] may read ... the system's own affair ... Every system that adopts the recs files (question 4) |
| `ADR-146: Every change to what an accepted record says supersedes it` §Consequences | Every accepted record the project has had | the [[?ul-system][system]] has had (question 2) |
| `ADR-149: Keep the evals' questions in a repository of their own` | this project's skill text ... the project's tree ... beside the project ... the project's tree ... stay in the project ... the project's tree ... the project's history | recs files, each: the recs files' skill text, tree, history; beside the recs files; stay in the recs files. =the-recs-files-evals= (a repository's name) stays |
| `ADR-154: Code reification skills are a prototype adapted from superpowers` §Context | Reifying a project's records | Reifying a [[?ul-system][system's]] records |
| `ADR-156: Keep the skills' and AGENTS.md's citations in a reification map` §Decision | any project's AGENTS.md | any [[?ul-system][system's]] AGENTS.md |
| `ADR-165: Store the graph of the records in a Relate database` §Context | this project's recs-db builds | the recs files' recs-db builds |
| ADR-165 §Consequences | Every project that adopts the system | Every [[?ul-system][system]] that adopts the recs files |
| `UC-123: Start a project's records from its reification` (title) | Start a project's records from its reification | Start a system's records from its reification |
| UC-123 Trigger, Success guarantee (fields) | A project has ...; The project's vision | A system has ...; The system's vision; plain words, the edge held by the whole record, as UC-123's other field edges are |
| UC-123 §1, §2, §3, §4, §6, §7, §2a | the project's records / what the project holds / the project's reification modalities / vision / AGENTS.md | the [[?ul-system][system's]] ..., what the [[?ul-system][system]] holds |
| `UC-145: Reify a change to the system` §2, §6, §2a, §2a2 | the project's reification modalities / AGENTS.md | the [[?ul-system][system's]] ... |

Not this concept: "projection" (UL-100 and every record using it, UI-74,
BR-114, BR-117, ADR-160, ADR-162, ADR-168), the only other matches of
"project" in the store.

### "system" (every hit, standing records)

| Record | Old phrase | Call |
|---|---|---|
| ADR-122 title, §Decision | The system lives apart / keep the system in a repository | recs files (above) |
| `ADR-132: Ship the system as skills` (title) | Ship the system as skills | recs files: Ship the recs files as skills (question 6) |
| ADR-132 §Context, §Decision | What the system does could ship / We will ship what the system does as skills | What the recs files do / what the recs files do |
| ADR-132 §Consequences | the system for what the write rules enforce and the reads they answer (what the use cases call their actor) | stays: question 1 |
| ADR-141 §Decision | shipped with the system | shipped with the recs files |
| ADR-141 §Consequences, ADR-165 §Consequences | adopts the system | adopts the recs files |
| ADR-165 §Context | The system has kept this graph in plain text | The recs files have kept this graph |
| UC-123 §i1 | what their system does | system: takes its USES edge, as UC-123 is in this pass |
| UC-145 title, Trigger, §1 | Reify a change to the system; wants the system to do; what the system should do | system: §1 takes the edge, the Trigger a whole-record edge; a title holds no edge |
| `UL-99: Record` | one truth about a system | system, but not in this pass: question 5 |
| `UL-111: Reification` (Record reification) | makes a system do | system, not in this pass: question 5 |
| `BR-89: A record cites another record rather than restate it` | a change to the system is made in one record | system (any system's records), not in this pass: question 5 |
| `ADR-89: The agent speaks in the ubiquitous language` §Context, §Decision, §Consequences | The record keeper and the system meet through the agent; the names it gives in the system; between the record keeper and the system | ambiguous: question 5 |
| `SG-18: Question card` | the one thing an actor or the system does | ambiguous: the system a card is about (the term) or the use case actor word: question 1 |
| UC-127, UC-129, UC-132, UC-134, UC-146, UC-148 steps; BR-73, BR-76, BR-78, BR-84, BR-115, BR-116, BR-119, BR-127, BR-128, BR-133, BR-134, BR-135, BR-137, BR-140 Then lines | The system marks / gives / makes / refuses ... | stays: question 1 |
| BR-103, BR-125 (example steps of EX-50, EX-51, EX-70, EX-71) | "The system emails the borrower ..." / "The system says so" | stays: quoted steps of example use cases, the library's system; follows question 1 |
| `IO-122: The text of a business rule`, `IO-126: A record in a file` (examples in blocks) | Then the system refuses ... / The screen the system shows a reviewer | stays: example text; follows question 1 |
| `UI-70: The reply that brings the record keeper a question` (three examples) | "Every record keeper holds the whole truth of their system ..." | stays: a quote of the vision |
| ADR-154 §Decision | systematic debugging | not this concept |

### "the recs files" (already written)

The Scope line of UC-88, UC-119, UC-123, UC-124, UC-127, UC-129, UC-132,
UC-134 to UC-139, UC-145 to UC-148, and IO-118's examples: "The recs files".
Stays; follows question on section 2.

## Titles that change

- `ADR-122: The system lives apart from any project that uses it` becomes
  "The recs files live apart from any system that uses them".
- `ADR-132: Ship the system as skills` becomes "Ship the recs files as skills".
- `UC-123: Start a project's records from its reification` becomes "Start a
  system's records from its reification".

## Edges

Among the proposal's records, each edge to a superseded record is written
to its successor by handle, in the properties and in the text (e.g.
`?adr-132` cites `?adr-104 §Decision`; `?ul-6` belongs to `?bc-5`;
`?uc-123` cites `?adr-122 §Decision`).

Moves: 93 standing records, 202 edges, generated from the service's
cited-by for each superseded record. `form-io/check-moves.py`:

    needed 202 held 202 missing 0 extra 0

The bulk is `UL-6: Record keeper` (USES, from 54 records), `BC-5: Record
management` (BELONGS_TO, every term of it), `UL-117: Records store`, `BC-1`,
`BC-6`, and the ADRs' citations among themselves.

`./recs-db check form proposal.org`:

    The change would be applied; nothing was written.

## Questions

1. The use case actor "the system". In the recs files' use cases a step
   says "The system marks the proposal Abandoned", and a business rule's
   Then line "the system refuses the proposal": there the system is the one
   the scope line names, the recs files. ADR-132 §Consequences names it so
   ("the system for what the write rules enforce"), and SG-18's "When" line
   says "an actor or the system". Options: (a) keep "the system" as the use
   case's word for the system its scope line names, in the term's sense,
   each such step and Then line taking a USES edge to System at its next
   change; (b) write "the recs files" in each (UC-127, UC-129, UC-132,
   UC-134, UC-146, UC-148; BR-73, BR-76, BR-78, BR-84, BR-115, BR-116,
   BR-119, BR-127, BR-128, BR-133 to BR-135, BR-137, BR-140; ADR-132), in
   this pass; (c) keep "the system" as plain words, no edge, a use case
   form convention. The draft follows (c) for now, changing none of them.
2. Dogfooding, the knowledge base. ADR-131 §Context and ADR-139 §Context
   say the knowledge base holds "what the project has established about its
   subject and its tools". ADR-131 decides for "any project", so the
   knowledge base reads as each system's; ADR-139 says the knowledge base
   "and the records ... have been written in org", and "Its entries are
   files in the repository", which reads as this one's. Options: (a) any
   system's: "what the system has established", as drafted, in both; (b)
   this one's in ADR-139: "what the recs files have established about their
   subject and their tools", and any system's in ADR-131. ADR-146
   §Consequences ("Every accepted record the project has had stays
   readable") reads either way too: any system's records, or the records
   kept here; drafted as any system's.
3. Stone. ADR-122 §Context: "The skills were written for one project,
   Stone". Drafted "one system, Stone", Stone being a record keeper's
   system. Or Stone is named as a codebase, and the sentence keeps
   "project", which would leave the word "project" standing in one record.
4. A system that reads or writes. ADR-104 §Consequences and ADR-141
   §Consequences make a system the one that writes or reads the records
   "by other means" and whose "own affair" that is; with "project" that
   meant the people working on it. Drafted as swept, word for word. Is "a
   system" right there, or is it the record keeper ("A record keeper who
   writes the records by other means")? The latter changes more than the
   word, so it is not drafted.
5. Records that already say "system" in the term's sense, with no edge:
   UL-99, UL-111, BR-89, ADR-89 (and SG-18 under question 1). Once System
   stands, `IO-117: An edge in a record's text` ("a uses edge to each term a
   sentence uses") holds each out of form. Options: (a) each takes a
   successor with the edge in this pass: UL-99 alone moves 260 edges from
   147 records, and System's definition can then never use Record or
   Reification (section 1); (b) each at its next change, as the Quote
   handles were (rework.org). Drafted as (b). ADR-89 is also a dogfooding
   question: "The record keeper and the system meet through the agent" and
   "the names it gives in the system" read as the record keeper's own
   system (the term) or as the recs files.
6. ADR-132's title. "Ship the recs files as skills" is the word-for-word
   sweep; the recs files also ship a service (ADR-141), so the Decision's
   "ship what the recs files do as skills" is the closer title: "Ship what
   the recs files do as skills". Which?
7. Also open: whether the term's candidate definition is agreed (section 1),
   and "the recs files" as a term (section 2).

## Records whose whole text reads either way (dogfooding)

- `ADR-139: Write the knowledge base in org`: this repository's knowledge
  base, or every system's.
- `ADR-146: Every change to what an accepted record says supersedes it`:
  every system's records, or the records the recs files keep.
- `ADR-165: Store the graph of the records in a Relate database`: its
  Context is the recs files' own history (org files, `sync`, Stone's
  corpus); its Decision and Consequences hold for every system ("Every
  system that adopts the recs files keeps its records in a Relate
  database").
- `ADR-89: The agent speaks in the ubiquitous language`: question 5.

## Reification (listed, not edited)

- AGENTS.md says "project" at lines 1, 3, 10, 17, 35, 36, 181, 189 ("How to
  work with this project", "This project's reification modality",
  "This project keeps its store in the repository", "what this project has
  established", "This project's development flow"): each means the recs
  files; the people "working on the project" (line 10) are this one's.
- skills/: 140 lines say project(s)/project's across 19 files, most in
  recs-using-git-worktrees/SKILL.md (25), recs-writing-plans/SKILL.md (12),
  recs-brainstorming/SKILL.md (10), recs-kickstart/agents-seed.md (10); every
  skill description ends "for projects that keep records as their source
  of truth".

## Other faults (listed, not fixed)

- `UL-6: Record keeper` says "record changes" with no USES edge to
  `UL-103: Record change`, which IO-117 asks for. Left as it stands; only
  the System edge is added.
- UC-123 and UC-145 hold the edges of their fields (Trigger, guarantees)
  as whole-record edges with the words unbracketed; the draft follows that
  for "system" in their fields. IO-117 asks for a bracket where a sentence
  uses a term; whether a field's sentence is held to it is not said.
- `ADR-168: Migrate the records once, in place` §Decision names "Recs files"
  among the terms the migration placed, a term since retired (UL-31); a
  record of the past, left as it is.
- rework.org's open item "'Project' is a word no term holds" is answered by
  this proposal once accepted.
