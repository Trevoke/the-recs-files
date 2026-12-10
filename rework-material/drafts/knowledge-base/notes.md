# Notes: Knowledge base, a term; Citation, a genus of its own; Add a fact to the knowledge base, a subfunction

One proposal, `proposal.org`, source record `?ul-knowledge-base`: a new term
`?ul-knowledge-base: Knowledge base` (Record management), a new use case
`?uc-add-fact: Add a fact to the knowledge base` (Subfunction), and 7
successors: `?ul-106` (Citation), `?adr-161`, `?adr-172`, `?adr-173`,
`?adr-174`, `?uc-148` and `?uc-150`. 83 edges of 62 standing records move.
Nothing is retired.

Direction: the record keeper's rulings, rework.org (2026-12-10):

- "Citation": "(c), Citation takes a genus of its own, a mention of a record
  and any sections a sentence means, by its identifier, or of a heading of
  the knowledge base, with no edge to Reference; Reference stays as it is."
- "Knowledge base": "knowledge base should be a UL term - see how *we* are
  using it, maybe there should be a use case for that too, or maybe an
  extension of an existing one".
- "On the knowledge base draft" (the first draft, commit 16f4bab): Knowledge
  base is a term of Record management, "The body of facts established about
  a system's subject and its tools, each with the source it rests on.";
  Citation leaves out where it is written; the agent writes an entry and
  the record keeper does not agree it, a fact resting on its source, not on
  a decision; a subfunction "Add a fact to the knowledge base", called from
  UC-150 (a failed check's cause, an operation's reason) and from where a
  record is drafted whose context rests on a source or a run; ADR-173's
  sentence keeping each category's template and examples in the knowledge
  base is invalidated by the form records (IO-100 to IO-105, IO-132), and
  its successor drops it. The coordinator's brief adds: the subfunction's
  scope is The recs files.
- "On the knowledge base redraft": agreed, with the subfunction's primary
  actor Record keeper, as every other use case's is; its steps still say
  what the agent does.

Opened before use (`./recs-db show`, or the service's read routes): UL-106,
UL-108, UL-99, UL-101, UL-63, UL-15, UL-107 to UL-121, IO-103, IO-118 (and
its lineage: no successor, it is the standing use case form), BR-67,
BR-103, BR-125, BC-8, BC-9, ADR-161, ADR-172, ADR-173, ADR-174, UC-147,
UC-148, UC-149, UC-150. Every record whose text holds "knowledge" was found
by a Cypher read over all record texts; of the 22, the standing ones are
UL-106, ADR-161, ADR-172, ADR-173 and ADR-174. No proposal is open. Read in
the repository: AGENTS.md (the knowledge-base paragraph and the comment
rule), `docs/knowledge-base/` (71 entries), and every skill file that
mentions the knowledge base.

## 1. How the repository uses the knowledge base

- AGENTS.md, under "How to work on the reification": a comment cites a
  record or "a heading of `docs/knowledge-base/`, where the code performs a
  technical operation whose reason the code does not show"; the knowledge
  base "holds what this project has established about its subject and its
  tools; an entry says what it establishes and where that came from, with
  the code that shows it and its output where it can be run. Read it before
  explaining a mechanism, and add to it when a fact costs you a run to
  establish."
- `docs/knowledge-base/`: one org file per entry, titled by a sentence that
  states what it establishes, opening with "What it establishes." and "On
  the sources.", then quotes of sources, source blocks and their output.
  Two sorts: facts about tools, established by runs (Relate, Elixir, org,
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
  - §Context: an entry carries the code that shows what it establishes and
    the output a run of that code produced
  - §Decision: the knowledge base is written in org, an entry's code in
    source blocks
- `ADR-161 §Context: Check for a chain of edges back to its start, up to
  eleven edges`:
  - §Context: "The knowledge base gives the runs under ..." (a record's
    context resting on an entry)
- `ADR-173 §Consequences: Ship the recs files as skills`: kept each
  category's template and examples as files in the knowledge base (ruled
  invalidated; section 6).

## 2. The term

`?ul-knowledge-base: Knowledge base` (Record management, BC-8), as ruled:

> The body of facts established about a [[UL-118][system's]] subject and its
> tools, each with the source it rests on.

In the form `IO-103: The text of a ubiquitous language record` gives: what
it is in general (a body of facts), then what sets it apart (about a
system's subject and its tools, each sourced); it reads in place of the
term ("a heading of the knowledge base" reads "a heading of the body of
facts established about a system's subject and its tools, ..."); nothing on
where it is written or what is done with it. Its one USES edge is to
`UL-118: System`, which uses nothing. Record management, as ruled: it mostly
backs record decisions (ADR-161's context rests on an entry), and Citation,
a term of Record management, uses it.

## 3. Citation

`?ul-106: Citation` (Record management), succeeding `UL-106: Citation`, as
drafted and ruled:

> A mention of a [[UL-99][record]] and any [[UL-63][sections]] of it a
> sentence means, by its [[UL-101][identifier]], or of a heading of the
> [[?ul-knowledge-base][knowledge base]].

USES: Record, Section, Identifier, Knowledge base; no edge to
`UL-108: Reference`, which is unchanged.

`BR-67: No chain of edges leads back to the record it starts from`, checked
by hand: Section and Identifier lead only to Record and Record name, which
lead only to Record, which uses nothing; Knowledge base leads only to
System, which uses nothing. No chain reaches Citation. The new use case
cites ADR-174 and is called by the successors of UC-148 and UC-150; no chain
from ADR-174 or ADR-172 reaches either use case. `check form` runs the
write rule and passes.

## 4. The subfunction

`?uc-add-fact: Add a fact to the knowledge base`, full text (in the
proposal each term and record is cited in double brackets):

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Main success scenario
1. The agent establishes a fact about a system's subject or its tools, by a run or from a source.
2. The agent adds the fact to the knowledge base, with where it came from and, where it can be run, the code that shows it and its output, as ADR-174 §Context gives.
```

- No step asks the record keeper, so nothing need say they do not agree an
  entry; a subfunction holds no guarantees (IO-118), where it could have
  been said.
- No extensions: no record says what can fail in establishing or adding a
  fact (a run that establishes nothing, a source that does not say it). By
  `BR-125: A use case fails with a called subfunction unless it says
  otherwise`, a caller fails with it, and neither caller says otherwise.
- ADR-172 §Consequences is cited at the caller (UC-150 6c1a1), where code
  is about to cite the fact; the subfunction serves callers that do not
  cite from code, so it cites ADR-174 §Context alone.

## 5. The callers

`?uc-150: Reify a change to the system`, new lines:

```
6a. A check fails:
    6a1. The agent finds the cause before changing the reification; back to 6.
        6a1a. Finding the cause takes a run to establish a fact about the system's subject or its tools:
            6a1a1. The agent adds the fact to the knowledge base [calls ?uc-add-fact]; back to 6a1.
...
6c. A step of the plan has code perform a technical operation whose reason neither the code nor any record shows:
    6c1. The agent cites, where the code performs the operation, the heading of the knowledge base that establishes the reason, as ADR-172 §Decision gives; back to 6.
        6c1a. No heading of the knowledge base establishes the reason:
            6c1a1. The agent adds the reason to the knowledge base [calls ?uc-add-fact], as ADR-172 §Consequences gives; back to 6c1.
```

`?uc-148: Draft a record in its category's form`, the use case where a
record is drafted, an architectural decision's context among them (it is
called from `UC-119: Create a proposal`, `UC-134: Revise a proposal` and
`UC-137: Supersede an accepted record`; no other use case drafts a record's
text), new lines:

```
2d. The record rests on a fact about the system's subject or its tools that no heading of the knowledge base establishes:
    2d1. The agent adds the fact to the knowledge base [calls ?uc-add-fact]; back to 2.
```

## 6. ADR-173

`?adr-173: Ship the recs files as skills` drops one sentence of
§Consequences and changes nothing else:

> Each category's template and its examples are kept as files in the
> knowledge base, each an attachment of the record that gives the
> category's form, which points to it; reification uses the attachments,
> and the skills carry what reification makes of them, loaded when needed.

That leaves §Consequences with no use of Category, Attachment or
Reification: its USES edges to UL-107, UL-114 and UL-111 from Consequences
are dropped (UL-107 is still used from Context; ADR-173 then uses UL-111
Reification nowhere; UL-114 Attachment is then used by no standing record,
question 2). Its
edges to UL-99 from Consequences stay (still cited earlier in the section).
It takes no edge to the knowledge base, which it no longer names.

## 7. The sweep

| Record | What changed |
|---|---|
| `?ul-106` Citation | new definition; USES Knowledge base, no USES Reference |
| `?adr-161` | §Context: "knowledge base" cited; USES `?ul-knowledge-base` from Context |
| `?adr-172` | §Context, §Decision, §Consequences: the first "knowledge base" of each cited; USES from each; citations of UL-106 and ADR-174 §Context go to `?ul-106`, `?adr-174 §Context` |
| `?adr-173` | the sentence in section 6 dropped, and three USES edges |
| `?adr-174` | §Context, §Decision: "knowledge base" cited; USES from each; its citation of UL-106 goes to `?ul-106`; title unchanged |
| `?uc-148` | 2d, 2d1; USES and CALLS from them |
| `?uc-150` | 6a1a, 6a1a1, 6c, 6c1, 6c1a, 6c1a1; USES, CITES and CALLS from them; citations of UL-106 go to `?ul-106` |

## 8. Moves

Every edge of a standing record to UL-106, ADR-173, ADR-174 or UC-148 moves
to its successor (ADR-161, ADR-172 and UC-150 have none): 83 edges of 62
records, one `* Move` entry each, among them the CALLS of UC-119, UC-134
and UC-137 to UC-148. Edges among records of this proposal are written to
the successor by handle.

`rework-material/drafts/form-io/check-moves.py`:

```
needed 83 held 83 missing 0 extra 0
```

## 9. check form

```
$ ./recs-db check form ../rework-material/drafts/knowledge-base/proposal.org
The change would be applied; nothing was written.
```

## 10. What would change in the reification (not edited)

- AGENTS.md: "add to it when a fact costs you a run to establish" is what
  `?uc-add-fact` and its callers reify; "Read it before explaining a
  mechanism" stays in AGENTS.md (ruled, below).
- skills/recs-systematic-debugging: says nothing of the knowledge base;
  UC-150 6a1a would be reified there.
- skills/recs-executing-plans, recs-subagent-driven-development,
  recs-test-driven-development: UC-150 6c to 6c1a1.
- skills/recs-writing-records: UC-148 2d (a record resting on an
  unestablished fact); its example comment citing a knowledge-base heading
  stays.
- skills/recs-brainstorming (line 77), recs-requesting-code-review/
  code-reviewer.md (line 156): already say it.
- Wherever the skills or AGENTS.md say each category's template and
  examples live in the knowledge base (ADR-173's dropped sentence): none
  found in the grep; the kickstart skill's "knowledge-base entries kept
  with the recs skills" are sourced entries, not templates.

## 11. Questions

Ruled (2026-12-10, "On the knowledge base draft"):

1. [X] Bounded context: Record management.
2. [X] Citation leaves out where it is written.
3. [X] Knowledge base: "established about a system's subject", "each with
   the source it rests on".
4. [X] The agent writes an entry; the record keeper does not agree it.
5. [X] "Read it before explaining a mechanism" stays in AGENTS.md for now
   (logged open in rework.org).
6. [X] A subfunction, called from UC-150 and from where a record is drafted.
7. [X] ADR-173's template sentence is invalidated by the form records and
   dropped.

Ruled (2026-12-10, "On the knowledge base redraft"):

1. [X] The subfunction's primary actor is Record keeper, as every other
   use case's is; its record-level USES edge is to UL-119 Record keeper,
   as the other use cases carry for their actor.
2. [X] `UL-114: Attachment` stays, used by no standing record (logged in
   rework.org).
3. [X] What the subfunction does when a run establishes nothing, or no
   source says the fact, is left; both callers fail with it (BR-125)
   (logged in rework.org).

## 12. Faults found (not fixed)

- (logged in rework.org) `UC-149: Start a system's records from its reification`, extension 2a2a
  sits at four spaces under step 2a2, where IO-118 gives four spaces to
  each level (eight).
