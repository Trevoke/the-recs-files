# Notes: a change reified keeps the version the reification last followed

One proposal, `proposal.org`, source record `?uc-203`: one successor of
`UC-203: Reify a change to the system`. Nothing is new, nothing is retired, no
term is new. Its title is UC-203's.

The direction: rework.org, "On the skill flow" (1), record keeper 2026-12-11.

## The successor, each line changed

Added after step 4, word for word `UC-202 §5: Bring the reification up to the standing records`:

- (none) → `5. The [[UL-110][agent]] keeps the [[UL-71][version]] of the [[UL-141][records]] in the [[UL-118][system's]] AGENTS.md as the one the [[UL-137][reification]] last followed.`

Added after extension 3a, its condition built from `UC-202 §3a`'s wording:

- (none) → `5a. No [[UL-71][version]] is kept in the [[UL-118][system's]] AGENTS.md as the one the [[UL-137][reification]] last followed, or the one kept is not the latest version of the [[UL-141][records]] before the change's [[UL-103][record changes]]:`
- (none) → `    5a1. The [[UL-110][agent]] keeps no [[UL-71][version]]; the use case succeeds.`

Minimal guarantee, its last clause from UC-202's minimal guarantee, word for word:

- `No record change stands before the record keeper agrees to it, and no change to the reification rests on a record that does not stand.`
- → `No record change stands before the record keeper agrees to it, no change to the reification rests on a record that does not stand, and the version the reification last followed is unchanged until the reification follows each record accepted or withdrawn after it.`

The success guarantee is unchanged: at 5a the use case succeeds with no
version kept, so a success guarantee that named the kept version would not
hold there. Every other line is the store's, word for word.

## Edges

UC-203's as they stand, plus: `UL-110`, `UL-71`, `UL-141`, `UL-118`,
`UL-137` from 5 (UC-202 §5's); `UL-71`, `UL-118`, `UL-137`, `UL-141`,
`UL-103` from 5a; `UL-110`, `UL-71` from 5a1; `UL-71` and `UL-134` on the
record, for the minimal guarantee (as UC-202 holds them).

## The moves

None: no standing record holds an edge to UC-203 (`needed 0 held 0 missing 0
extra 0`). UC-202 is not superseded. Nothing is cut off: UC-203 is a Summary
use case, and its callees are unchanged.

## Why a step of UC-203, and no subfunction

`BR-216: Behaviour two or more use cases share is a subfunction each calls`:
"Behaviour they share as one step, with no extension of its own, stays a step
of each." What UC-202 and UC-203 share is one step, `UC-202 §5`, with no
extension in UC-202. Extension 5a is UC-203's alone: UC-202 reifies every
record since the kept version, so the kept version is always the one it
started from. A subfunction would also need a successor of UC-202 and a new
use case; the step is the smaller draft that holds.

## The file

No `#+PROPOSAL` line and no `:IDENTIFIER:` line: a draft.
