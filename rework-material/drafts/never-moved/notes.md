# Notes: a proposal holding a move of a never-moved edge is refused

One proposal, `proposal.org`, source record `?br-119`: one successor (BR-119)
and the move of 1 edge of 1 standing record (UC-146). There is no DD-58
successor (see below). Nothing is retired. No term is new.

Direction: the record keeper, 2026-12-10 (`rework.org`, "Never-moved edges"):
(a), a proposal holding a move of an edge BR-119 says is never moved is
refused, naming the move, as a moved supersede edge is (DD-58 v2); DD-58 gains
an invariant beside v2, and BR-119 says such a proposal is refused.

## DD-58 (Edge move): no invariant can be stated over the type

BR-119 names four kinds of edge that are never moved. DD-58's type,
`EdgeMove`, holds `record : Identifier`, `edge : Edge`, `successor : Handle`
and `sections`; DD-62 (`Proposal`) holds its moves as `List EdgeMove`.

- A supersede edge: v2 already refuses it (`edge ≠ .supersedes i`).
- A proposal's edges (ADR-167 §Decision: an edge to each record it proposes,
  and one to each record it would retire): the type cannot hold one at all.
  `record` is an `Identifier` (DD-57), whose `category` is a DD-54
  `Category`, which has no case for a proposal; and DD-61's `Edge` has no case
  for a proposal's edges. An invariant would refuse what the type cannot
  hold.
- The edges of a withdrawn record, and of a record of an open proposal: a
  record's status, and the proposal a record is of, are in neither
  `EdgeMove` nor `Proposal`; `record` is an identifier only. An invariant
  cannot state them without a new field, which changes more than the ruling
  asks.

So the refusal is held in BR-119's successor only, and DD-58 takes no
successor. This departs from the ruling's "DD-58 gains an invariant beside
v2": the first open question.

## BR-119's successor

Title kept: it still states the rule's main half (BR-117: short, tells a
reader of business rules when to open it).

The rule's last sentence now reads: "A supersede edge, a proposal's edges, as
ADR-167 §Decision gives them, and the edges of a withdrawn record or of a
record of an open proposal are never moved: a proposal that holds a move of
one is refused, naming the move."

New example 9, breaking the rule (Ola, no pronoun; the withdrawn use case
"Lend a reference book" of example 6):

    9. The one where the edge of a withdrawn use case is moved
    Given step 2 of the withdrawn use case "Lend a reference book" cites step 4 of "Renew a loan"
      And Ola's proposal supersedes "Renew a loan", and moves that edge to step 5 of its successor
    When Ola agrees to Ola's proposal
    Then the system refuses to accept it, naming the move of the edge at step 2 of "Lend a reference book" to step 5 of the successor, as UI-64 gives

The reply cited is UI-64 (`The reply that says why a write rule refused a
record change`), as examples 2, 3 and 5 cite it, and as UC-146 §5b1 gives it
where a write rule, BR-119 among them, refuses the acceptance. UI-64 is
standing (no successor). It gives the reply's form ("[rule] refuses this
change:" and each finding); no record gives the words of a finding that names
a move, and none is invented here.

Edges carried as BR-119 holds them, plus `CITES UI-64 from 9`.

## Moves

`form-io/check-moves.py`: superseded BR-119; needed 1, held 1, missing 0,
extra 0.

- UC-146: cites BR-119 from 5b1.

`./recs-db check form`: "The change would be applied; nothing was written."

## Where the service checks moves (listed, not changed)

- IO-139 (`A proposal file`) §move: a move holds "each standing record whose
  edges the proposal moves", under BELONGS_TO, CITES, USES, CALLS or IMPORTS.
  Its text leaves out SUPERSEDES, yet its grammar's `edge-name` is IO-126's,
  which holds SUPERSEDES: a moved supersede edge is out of the form by the
  text and in it by the grammar.
- IO-138 (`A proposal as sent to the service`) §moves: "each edge of a
  standing record"; its `rel` holds no SUPERSEDES. Neither IO record says
  what the service answers to a move of a withdrawn record's edge, or of an
  edge of a record of an open proposal.
- BR-131 (`recs-db refuses a file that shows it would break an invariant`)
  lists DD-62 §v3, §v5, §v6, §v8 only; with no new invariant it gains
  nothing.
- UI-65 (`The reply that says a proposal lacks a successor or a move`) §2
  gives the words for a missing move, not for a move of an edge never moved.
- No record names the refusal's words for a move of a never-moved edge.

## Open questions

1. The ruling says DD-58 gains an invariant beside v2. Over its type none can
   be stated for a withdrawn record's edges or an open proposal's record's
   edges (status is not in the type), and a proposal's edges cannot be held
   by the type at all. Is the refusal in BR-119 alone the ruling's meaning,
   or does EdgeMove (or Proposal) gain what it would need (a change beyond
   the ruling)?
2. When is such a proposal refused: at its acceptance only, as BR-119's "a
   proposal is accepted only while" and UC-146 §5b1 give (this draft), or
   also when it is sent (UC-132, UC-139), as IO-139 §move and IO-138 §moves
   already say a move is of a standing record's edge?
3. UI-64 gives a finding's form, not how a finding names a move. Does a
   successor of UI-64 (or a UI record of its own) give those words?

## Other faults, listed, not fixed

- BR-119's uses edges are all held from no section, though the examples
  bracket terms (UL-50 in 1, UL-130 and UL-131 in 3, UL-134 in 6); carried as
  they stand.
- IO-139 §move's edge names against its grammar's `edge-name` (above).
