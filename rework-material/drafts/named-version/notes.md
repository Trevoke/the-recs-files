# Notes: a named version moves up to the latest where the records change during the work

One proposal, `proposal.org`, source record `?uc-209`: a successor of
`UC-209: Bring the reification up to the standing records` with one new
extension, 5b. Nothing is new besides, nothing is retired, no term is new,
no edge moves.

The direction: rework.org, "On the recs-finding-the-change review", (2),
2026-12-12: where the record keeper named a version and changes the standing
records during the work, the version brought up to moves up to the new
latest, and the agent says so.

## ?uc-209, the lines added

After 5a1, every other line word for word:

    5b. The record keeper, having named a version at 1a, changes the standing records while the agent reifies the change:
        5b1. The agent takes the latest version of the records in place of the one named at 6, and tells the record keeper so; continue at 6.

New edges, uses only: 5b uses UL-71, UL-110, UL-133, UL-137, UL-144; 5b1
uses UL-71, UL-110, UL-141, UL-144. "changes the standing records" carries
no calls edge to `UC-188`: the change is made inside `UC-207`, which already
calls it (§3a1a2, §8b1a2, §11a1); 5b only names that it happened.

## Why an extension of 5, continuing at 6

The record keeper changes the standing records only inside step 5, through
`UC-207`'s ways back: §3a1a2 and §8b1a2 ("back to 1, keeping the steps
already carried out") and §11a1 ("back to 1, the change now holding what
differs, and keeping the steps already carried out"). Each goes back to
`UC-207`'s own step 1, so `UC-207` itself takes the new record change into
the change and reifies it before it ends. Step 5 of `UC-209` ends with the
reification following the records at the new latest version; only the
version kept at 6 is still the one named, by 1a1 ("in place of the latest at
3 and 6"). 5b1 undoes that for 6 alone, and the agent says so.

Back to 3 instead would find the records of the change again and call
`UC-207` a second time for records it already reified, beside `UC-207`'s
own way back to 1.

Where no version was named, 6 already keeps the latest version, as it stands
at 6, so nothing needs saying there.

## The moves

None: no record has an edge to `UC-209` (`check-moves.py`: needed 0 held 0
missing 0 extra 0).

## Reached from a use case

`?uc-209` is of level User goal and leads to itself; its edges are
`UC-209`'s, whole, plus the new uses edges, so nothing is cut off.

## The file

No `#+PROPOSAL` line and no `:IDENTIFIER:` lines: the proposal is not yet
sent.
