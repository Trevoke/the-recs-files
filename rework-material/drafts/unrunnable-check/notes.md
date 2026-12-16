# Notes: a check that cannot be run is a failure

One proposal, `proposal.org`, source record `?uc-218`: a successor of
`UC-218: Reify a change in the system's reification modalities`; 3 moved
edges of 1 record. Nothing new, nothing retired, no new term.

The direction: rework.org "On running the reification checks" (4) (record
keeper, 2026-12-15): a check that cannot be run is a failure, investigated
and remedied (find the cause, a task that fixes it); it may need the red
cord. The red cord needs no line of its own: 9a1 finds the cause, and where
the cause is a decision no record settles, 10b continues at 3a1, which asks
the record keeper where records put together do not settle it.

## The line changed, before → after

- before: `10a. A check on the merged result fails: continue at 9a1.`
- after: `10a. A check on the merged result fails, or cannot be run: continue at 9a1.`

Every other character is UC-218's raw text, word for word (bare cites);
its 158 edges as the store holds them.

## Moves (3 edges, 1 record)

- UC-219: calls UC-218 from 5 → `?uc-218`; calls UC-218 from 6a1 →
  `?uc-218`; cites UC-218 §11b from 6a1 → `?uc-218 §11b` (3)

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/unrunnable-check/proposal.org
    superseded: {'UC-218': '?uc-218'}
    needed 3 held 3 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/unrunnable-check/proposal.org
    The change would be applied; nothing was written.

## Questions

None.
