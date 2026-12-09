# Notes: Record management and Record reification name whom they serve, without the sweep or working software

One proposal, `proposal.org`, source record `?bc-2`: two bounded context
successors and 32 moves (32 edges, every one a belongs-to edge). Nothing is
retired, no title changes, no term is new. The rulings are rework.org, "Form
questions, rulings 2026-12-09": Bounded contexts (21), (22), and "Rulings on
the questions discussed" (23); background in
`rework-material/gap-answers-best-guess.md`, "## BC" 1 to 3.

Opened with `./recs-db show` before use: BC-1, BC-2, BC-4, BR-66, BR-80,
BR-89, BR-90, BR-92, ADR-134, ADR-135, UL-81, UL-82, UL-83, UL-74, UL-6,
IO-89, IO-91, UC-122, UC-88; `./recs-db projection BC`, `./recs-db
projection UL`, `./recs-db search reification`, `./recs-db lineage UL-81`,
`./recs-db cited-by BC-2` and `BC-4`. Read: `docs/vision.org`, the knowledge
base entry
`docs/knowledge-base/published-bounded-context-descriptions-state-the-part-of-the-business-a-context-serves-and-hold-its-language-inside-the-context.org`
(the canvas: "a few sentences describing the why and what of the context in
business language. No technical details here. [...] you may also name key
actors for whom the bounded context provides value").

## The successors

| Context | Old purpose | New purpose |
|---|---|---|
| `BC-2: Record management` | Keeps what a project has decided, defined and required written down and current, and carries a changed word into every place that uses it. | Gives the people who decide what a project holds true what they have decided, defined and required, written down and kept current. |
| `BC-4: Record reification` | Takes a project from first ideas to working software, and checks that the software does what the project has written down. | Gives the people who decide what a project holds true a system that does what they have written down, from their first ideas on, and checks that it does. |

- (21): `BC-2` drops "and carries a changed word into every place that uses
  it"; TRF-127 retired the sweep.
- (22): `BC-4` says "a system" for "working software", the vision's word
  ("the system they get back says what the records say") and the word
  `UL-81: Reification` (Record reification) defines itself against ("The
  code, skill text, or other work that makes a system do what its records
  say."), so it holds for every reification modality: code, skill text,
  documentation (`UL-82: Reification modality` (Record reification);
  `ADR-135: Write the skill text once, in words no harness owns` is a
  decision about skill text, a reification that is not software). It
  keeps "first ideas" and "checks". Not split into reification contexts
  (logged for later, rework.org "Bounded contexts for reification").
- (23): each names whom it serves, in one sentence, with no relationships,
  and keeps its name.

## Who is served: BC-1's phrase

Both successors name the people served as `BC-1: Proposal context` does:
"the people who decide what a project holds true". Why that phrase and not
"the record keeper":

- `BR-66: A record has edges only to its own category and the categories its
  category points to`: "a bounded context to no other category". A bounded
  context cannot cite `UL-6: Record keeper` (Record management), so any
  people-word in its text is a plain word, not a citation. The same holds
  for "system", "project" and every other word in the two texts.
- The three contexts then name the one group of people in the same words,
  and none of them says a term of the ubiquitous language uncited (the
  gap answer's reading of rework.org 2026-12-03, "A bounded context uses
  no term"; `BC-2` and `BC-4` already avoided "record", "reification" and
  "modality").
- Every use case's primary actor is the record keeper (`UC-88: Change the
  standing records`, `UC-122: Reify a change to the system`), and the
  vision's "Who it serves" is the record keeper; BC-1's phrase is that
  person in plain words, so the two successors serve the record keeper,
  as BC-1 does.

See open question 1.

## BC-1 is left alone

`BC-1: Proposal context`: "Gives the people who decide what a project holds
true one place to put forward a set of changes to it, rework that set, and
approve or drop it whole." It names whom it serves, is one sentence, lists
no relationship, and its name stays under (23) (no fixed suffix). It meets
the rulings, so it takes no successor. Its terms' edges are untouched.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it
supersedes` names "each edge from a term to it as the term's bounded
context", moved as `ADR-134 §Decision: Move an edge to a superseded record's
successor, in place` gives. No earlier draft moved a belongs-to edge (TRF-124
superseded BC-3's two terms along with it). `IO-89` gives the form: under a
move, "under the name of each edge's kind, BELONGS_TO, CITES, USES, CALLS or
IMPORTS, each edge as it stands, a citation naming the record the proposal
supersedes, then "to" and the record of the file". So each move is:

```
* Move UL-6 Record keeper
:PROPERTIES:
:BELONGS_TO: BC-2 to ?bc-2
:END:
```

Generated by a script from `./recs-db --json cited-by BC-2` and `BC-4`,
ordered by identifier: 29 terms of `BC-2` (UL-6 to UL-106) and 3 of `BC-4`
(UL-81, UL-82, UL-84). Every edge into either context is a belongs-to edge
of an accepted term, with no sections. A bounded context has no edges out,
so the successors carry none but SUPERSEDES.

Completeness, by script against `./recs-db --json cited-by` (standing
records): needed 32, held 32, missing 0, extra 0. (`cited-by --all` lists
75 edges into BC-2: the 46 more are 42 belongs-to edges and one uses edge
of superseded records and 3 belongs-to edges of retired ones, none a
standing record's, so BR-92 moves none of them.)

`./recs-db check form proposal.org`: "The change would be applied; nothing
was written." (exit 0).

## Open questions

1. Who is served is said in BC-1's phrase, "the people who decide what a
   project holds true", not "the record keeper", the vision's and UL-6's
   word. No record or ruling says which: (23) asks for whom, and BR-66
   keeps either from being cited. If the record keeper prefers "the record
   keeper", the two successors say it, and BC-1 would take a successor to
   match.
2. BC-4 says "what they have written down", where the old text said "what
   the project has written down"; the agent writes the records at the
   record keeper's direction. I took "they" for the people who decide; the
   record keeper may prefer "what they have agreed to".

## Found, not fixed

- `./recs-db check form` does not check that a proposal holds a move of
  each edge BR-92 names: the proposal with the move of UL-84 taken out
  (scratch copy, not committed) also answered "The change would be applied;
  nothing was written." Completeness here rests on the script above; the
  missing move would be refused at acceptance only, if there.
