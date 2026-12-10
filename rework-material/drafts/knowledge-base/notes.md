# Notes: Knowledge base, a term; Citation, a genus of its own; Reify a change to the system reads and adds to the knowledge base

One proposal, `proposal.org`, source record `?ul-knowledge-base`: a new term
`?ul-knowledge-base: Knowledge base` (Record reification), and 6 successors:
`?ul-106` (Citation), `?adr-161`, `?adr-172`, `?adr-173`, `?adr-174` and
`?uc-150`. 79 edges of 61 standing records move. Nothing is retired. The one
new term is Knowledge base; its definition is a candidate (below).

Direction: the record keeper's rulings, rework.org, "Citation" and
"Knowledge base" (2026-12-10):

- Citation: "(c), Citation takes a genus of its own, a mention of a record
  and any sections a sentence means, by its identifier, or of a heading of
  the knowledge base, with no edge to Reference; Reference stays as it is."
- Knowledge base: "knowledge base should be a UL term - see how *we* are
  using it, maybe there should be a use case for that too, or maybe an
  extension of an existing one".

Opened before use (`./recs-db show`, or the service's read routes): UL-106,
UL-108, UL-99, UL-101, UL-63, UL-15, UL-107 to UL-121, IO-103, IO-118 (and
its lineage: it has no successor; it is the standing use case form), BR-67,
BR-103, BR-125, BC-8, BC-9, ADR-161, ADR-172, ADR-173, ADR-174, UC-147,
UC-148, UC-149, UC-150. Every record whose text holds "knowledge" was found
by a Cypher read over all record texts; of the 22, the standing ones are
UL-106, ADR-161, ADR-172, ADR-173 and ADR-174 (the rest are superseded).
No proposal is open. Read in the repository: AGENTS.md (the knowledge-base
paragraph and the comment rule), `docs/knowledge-base/` (71 entries), and
every skill file that mentions the knowledge base.

## 1. How the repository uses the knowledge base

- AGENTS.md, under "How to work on the reification": a comment cites a
  record or "a heading of `docs/knowledge-base/`, where the code performs a
  technical operation whose reason the code does not show"; and
  "`docs/knowledge-base/` holds what this project has established about its
  subject and its tools; an entry says what it establishes and where that
  came from, with the code that shows it and its output where it can be
  run. Read it before explaining a mechanism, and add to it when a fact
  costs you a run to establish."
- `docs/knowledge-base/`: one org file per entry, titled by a sentence that
  states what it establishes (e.g. "Relate lets one connection open a store
  for writing"), opening with "What it establishes." and "On the sources.",
  then headings, quotes of sources, source blocks and their output. Two
  sorts: facts about tools, established by runs (Relate, Elixir, org,
  harnesses), and what published sources say about the subject (Cockburn,
  Evans, Nygard, Wynne, the "published-..." entries on each category's
  form).
- `ADR-172 §Context, §Decision, §Consequences: A comment in code or a test
  is a citation and nothing else`:
  - §Context: the knowledge base holds what the system has established
    about its subject and its tools, each entry under a heading that says
    what it establishes, and is cited by that heading
  - §Decision: a comment cites a record, or a heading of the knowledge base
    where the code performs a technical operation whose reason the code
    does not show
  - §Consequences: a fact that took a run to establish goes into the
    knowledge base before code cites it
- `ADR-174 §Context, §Decision: Write the knowledge base in org`:
  - §Context: the same sentence on what it holds; an entry carries the code
    that shows what it establishes and the output a run produced
  - §Decision: the knowledge base is written in org, an entry's code in
    source blocks
- `ADR-161 §Context: Check for a chain of edges back to its start, up to
  eleven edges`:
  - §Context: "The knowledge base gives the runs under ..." (an architectural
    decision's context rests on a knowledge-base entry)
- `ADR-173 §Consequences: Ship the recs files as skills`:
  - §Consequences: each category's template and its examples are kept as
    files in the knowledge base, each an attachment of the record that
    gives the category's form (question 7)
- Skills: recs-brainstorming (a reason the code does not show goes into the
  knowledge base, and the comment cites its heading), recs-writing-records
  (an example comment citing a knowledge-base heading),
  recs-requesting-code-review/code-reviewer.md (move a reason to a
  knowledge-base heading), recs-kickstart and agents-seed.md (kickstart
  writes the knowledge base: copies of sourced entries for the borrowed
  forms). recs-systematic-debugging and the plan-executing skills do not
  mention it.

## 2. The term

`?ul-knowledge-base: Knowledge base` (Record reification), drafted as:

> The body of facts a [[UL-118][system]] has established about its subject
> and its tools, each with the source it rests on.

Candidate, for the record keeper to agree at the draft. In the form
`IO-103: The text of a ubiquitous language record` gives:

- what it is in general (a body of facts), then what sets it apart: about
  the system's subject and its tools, the words ADR-172 and ADR-174 already
  use, and each fact sourced, which AGENTS.md asks of an entry ("where that
  came from"); that sets it apart from the records, which hold what the
  record keeper decided, not what was found;
- it reads in place of the term: "a heading of the knowledge base" reads
  "a heading of the body of facts a system has established about its
  subject and its tools, each with the source it rests on";
- nothing on where or how it is written (docs/knowledge-base, org, headings,
  source blocks stay in ADR-174 and AGENTS.md) and nothing on what is done
  with it (cited by heading, read before explaining: ADR-172, UC-150).

Its one USES edge is to `UL-118: System`, which uses nothing. It does not use
Citation, so Citation can use it (section 3).

Why Record reification (`BC-9: Record reification`, "Gives the people who
decide what a system holds true a system that does what they have agreed
to, from their first ideas on, and checks that it does") and not Record
management (`BC-8: Record management`, "... what they have decided, defined
and required, written down and kept current"): what the knowledge base
holds is not decided, defined or required by the record keeper; it is found,
by a run or in a source, while making the system do what was agreed, and
AGENTS.md places it under "How to work on the reification". In a system
that adopts the recs files, its knowledge base is about that system's
subject and tools. The costs: Citation, a term of Record management, uses a
term of Record reification; and this repository's own entries on the
categories' forms serve drafting records (question 1).

## 3. Citation

`?ul-106: Citation` (Record management), succeeding `UL-106: Citation`:

> A mention of a [[UL-99][record]] and any [[UL-63][sections]] of it a
> sentence means, by its [[UL-101][identifier]], or of a heading of the
> [[?ul-knowledge-base][knowledge base]].

USES: Record, Section, Identifier, Knowledge base; no edge to
`UL-108: Reference`, which stays as it is ("A mention of a record in what
is said."). It reads in place of the term: "each citation in the
reification names a standing record" reads "each mention of a record and
any sections of it a sentence means, by its identifier, or of a heading of
the knowledge base, in the reification ...".

The ruling's rough wording had "in a record, a reply or the reification";
the draft leaves it out, as IO-103 has the writer write "nothing on where or
how the thing is written or shown", and Reference shares the genus
"a mention" without naming where (question 2).

BR-67 (`BR-67: No chain of edges leads back to the record it starts from`)
checked by hand: Citation uses Record (no edges), Section (uses Record),
Identifier (uses Record and Record name, which uses Record) and Knowledge
base (uses System, which uses nothing); no chain from these reaches
Citation. The successors' other edges are their predecessors' edges, and
UC-150's new edges are to ADR-172 and ADR-174, whose chains do not reach
UC-150; `check form` runs the write rule and passes.

## 4. The use case change

Where the agent reads or adds to the knowledge base, by the records: only
`UC-150: Reify a change to the system` holds it, at two places, each backed
by ADR-172 and AGENTS.md:

- `UC-150 §6a, §6a1: Reify a change to the system`:
  - §6a: a check fails
  - §6a1: the agent finds the cause before changing the reification; back
    to 6 (finding a cause is where a fact costs a run)
- `UC-150 §6: Reify a change to the system`:
  - §6: the agent carries out the plan in the system's reification
    modalities, checking each step against the records it cites (where code
    performing a technical operation cites a knowledge-base heading, as
    `ADR-172 §Decision` gives)

Checked and left out: `UC-147: Answer a question the agent raises` (no step
explains a mechanism), `UC-148: Draft a record in its category's form` and
`UC-88: Change the standing records` (no record says the agent establishes
a fact while drafting a record, though ADR-161's context rests on an
entry), `UC-149: Start a system's records from its reification` (the
kickstart skill writes the knowledge base; UC-149's text does not)
(question 6).

### Recommended: extensions of Reify a change to the system (drafted)

`?uc-150` succeeds UC-150; every other line is unchanged. New lines:

```
6a. A check fails:
    6a1. The agent finds the cause before changing the reification; back to 6.
        6a1a. Finding the cause takes a run to establish a fact about the system's subject or its tools:
            6a1a1. The agent adds the fact to the knowledge base, with where it came from and, where it can be run, the code that shows it and its output, as ADR-174 §Context gives; back to 6a1.
...
6c. A step of the plan has code perform a technical operation whose reason neither the code nor any record shows:
    6c1. The agent cites, where the code performs the operation, the heading of the knowledge base that establishes the reason, as ADR-172 §Decision gives; back to 6.
        6c1a. No heading of the knowledge base establishes the reason:
            6c1a1. The agent establishes it by a run, and adds it to the knowledge base, with where it came from and, where it can be run, the code that shows it and its output, as ADR-172 §Consequences and ADR-174 §Context give; back to 6c1.
```

(In the proposal each term and record is cited in double brackets: agent,
system's, record, knowledge base, and ADR-172 and ADR-174 by their handles.)

Why an extension: the behaviour is in one standing use case, so
`BR-103: Behaviour two or more use cases share is a subfunction each calls`
does not call for a subfunction; the two places share one action (adding a
fact) with no extension of its own, which BR-103 keeps as a step of each.

### Alternative: a subfunction

A use case of its own, level Subfunction, e.g. "Add a fact to the
knowledge base" (title a candidate), steps: the agent reads the knowledge
base for a heading that establishes the fact; the agent establishes it by a
run and adds the entry, with where it came from and its code and output;
extension: a heading already establishes it, the use case succeeds. UC-150
would call it from 6a1a and 6c1a; by `BR-125: A use case fails with a
called subfunction unless it says otherwise`, UC-150 would fail with it
where no run establishes the fact, unless 6a1a/6c1a say otherwise. It pays
once a second use case calls it (question 6: drafting an architectural
decision's context, kickstart). Not drafted.

## 5. The sweep

Each successor changes nothing but this, as the ruling asks:

| Successor | What changed |
|---|---|
| `?ul-106` Citation | new definition (section 3); USES Knowledge base, no USES Reference |
| `?adr-161` | §Context: "knowledge base" cited; USES `?ul-knowledge-base` from Context |
| `?adr-172` | §Context, §Decision, §Consequences: the first "knowledge base" of each cited; USES from each; its citations of UL-106 and of ADR-174 §Context go to `?ul-106` and `?adr-174 §Context` |
| `?adr-173` | §Consequences: "knowledge base" cited; USES from Consequences; its citations of UL-106 go to `?ul-106` |
| `?adr-174` | §Context, §Decision: "knowledge base" cited; USES from each; its citation of UL-106 goes to `?ul-106`; title unchanged |
| `?uc-150` | the four new lines above; USES and CITES from them; its citations of UL-106 go to `?ul-106` |

Each section cites the term at its first "knowledge base", as the standing
texts cite a term once in a section. ADR-174's title says "knowledge base"
and carries no edge, as a title cites nothing.

## 6. Moves

Every edge of a standing record to UL-106, ADR-173 or ADR-174 moves to its
successor (ADR-161, ADR-172 and UC-150 have none): 79 edges of 61 records,
one `* Move` entry each. Edges among records of this proposal are written
to the successor by handle (9 edges).

`rework-material/drafts/form-io/check-moves.py`:

```
needed 79 held 79 missing 0 extra 0
```

## 7. check form

```
$ ./recs-db check form ../rework-material/drafts/knowledge-base/proposal.org
The change would be applied; nothing was written.
```

## 8. What would change in the reification (not edited)

- AGENTS.md: "Read it before explaining a mechanism, and add to it when a
  fact costs you a run to establish" is what 6a1a and 6c1a reify; it would
  cite UC-150's successor in the reification map, and say "knowledge base"
  as the term; "this project" is the system sweep's.
- skills/recs-systematic-debugging: says nothing of the knowledge base;
  6a1a1 (a fact that took a run goes into the knowledge base) would be
  reified there.
- skills/recs-executing-plans, recs-subagent-driven-development,
  recs-test-driven-development: 6c, 6c1, 6c1a (cite the heading; where none
  establishes the reason, establish it by a run and add the entry).
- skills/recs-brainstorming (line 77), recs-writing-records (line 135),
  recs-requesting-code-review/code-reviewer.md (line 156): already say it;
  their citations would move to the successors.
- skills/recs-kickstart/SKILL.md and agents-seed.md: the knowledge-base
  paragraph seeded into an adopting system; unchanged unless question 6
  adds a step to UC-149.

## 9. Questions

1. Bounded context: Knowledge base drafted in Record reification (section 2).
   Or Record management, where Citation is, and where this repository's
   entries on the categories' forms serve drafting records?
2. Citation: the ruling's "in a record, a reply or the reification" is left
   out, as IO-103 has a definition say nothing on where the thing is
   written. Keep it out, or keep it in?
3. Knowledge base: "a system has established" follows ADR-172 and ADR-174;
   a system, as UL-118 defines it, is built by people and establishes
   nothing. "established for a system" instead? And is "each with the source
   it rests on" part of what a knowledge base is, or only of how an entry is
   written?
4. Who writes an entry, and does the record keeper agree it? The draft has
   the agent add it (AGENTS.md: "add to it when a fact costs you a run"); no
   record says the record keeper sees or agrees an entry, and step 7 shows
   only the reification. Is an entry part of what step 7 shows?
5. "Read it before explaining a mechanism": no use case step explains a
   mechanism to the record keeper. Does it belong in a use case (UC-147, or
   a reply's UI record), or stay in AGENTS.md alone?
6. Other use cases: does the agent establish facts while drafting an
   architectural decision's context (ADR-161 rests on an entry), and does
   kickstart (UC-149) copy entries into an adopting system's knowledge base,
   as the kickstart skill does? Either would make a second caller, and the
   subfunction (section 4) the better shape.
7. `ADR-173 §Consequences: Ship the recs files as skills` says each
   category's template and examples are kept as files in the knowledge base,
   as attachments of the record that gives the form. No such files are in
   `docs/knowledge-base/`, and a template is not an established fact. Are
   templates part of the knowledge base, or does ADR-173 take a successor?

## 10. Faults found (not fixed)

- `UC-149: Start a system's records from its reification`, extension 2a2a
  sits at four spaces under step 2a2, where IO-118 gives four spaces to
  each level (eight).
- ADR-173's templates in the knowledge base (question 7): the text and the
  repository disagree.
