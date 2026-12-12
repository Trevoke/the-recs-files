# Notes: a named version moves up to the latest where the records change during the work

One proposal, `proposal.org`, source record `?uc-209`: a successor of
`UC-209: Bring the reification up to the standing records` with one new
extension, 5b, and a successor of `UC-207: Reify a change in the system's
reification modalities` whose §3a1a2 and §8b1a2 say the change now holds the
record keeper's record change. Nothing else is new, nothing is retired, no
term is new, no edge of a standing record moves.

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

## ?uc-207, the lines changed

The record keeper's ruling, rework.org "On the named-version draft": as
§11a1 says "the change now holding what differs".

- 3a1a2: "...with the answer; back to 1, keeping the steps already carried
  out." → "...with the answer; back to 1, the change now holding that
  [[UL-103][record change]], and keeping the steps already carried out."
- 8b1a2: the same.

New edges: uses UL-103 (Record change) from 3a1a2 and from 8b1a2. Every
other line and edge is `UC-207`'s, word for word.

`?uc-209` §5 now calls `?uc-207` (`[[?uc-207][reifies the change]]`, and
`:CALLS: ?uc-207 from 5`): its only caller among the records is `UC-209`,
superseded in this proposal (`/records/UC-207/cited-by`).

## The moves

None: no record has an edge to `UC-209`, and the one edge into `UC-207`,
`UC-209 §5`'s call, is carried by `?uc-209` (`check-moves.py`: needed 0 held
0 missing 0 extra 0).

## Reached from a use case

`?uc-209` is of level User goal and leads to itself; its edges are
`UC-209`'s, whole, plus the new uses edges, its §5 calling `?uc-207`, whose
edges are `UC-207`'s, whole, plus two uses edges; nothing is cut off.

## The file

No `#+PROPOSAL` line and no `:IDENTIFIER:` lines: the proposal is not yet
sent.
