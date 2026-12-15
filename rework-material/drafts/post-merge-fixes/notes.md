# Notes: fixes after the merge; the record keeper's own check split

One proposal, `proposal.org`, source record `?uc-217`: successors of
`UC-217: Reify a change in the system's reification modalities`,
`IO-175: The files of a change's plans and inferences` and
`UC-214: Bring the reification up to the standing records`; no Move (every
edge into the three comes from one of them). Nothing new, nothing retired,
no new term.

The direction: rework.org "On the version file and fixes after the merge"
(record keeper, 2026-12-15), (1) (c) and (3); "On the post-merge-fixes draft"
(2026-12-15), (1) (a), (2), (3): all three questions agreed as recommended.

## ?uc-217, the lines changed (before → after)

Every other character is UC-217's raw text, word for word (bare cites).

- 9a: "9a. The merge fails: continue at 8a1." →
  "9a. The merge fails:" and
  "    9a1. The [[UL-110][agent]] finds the cause before changing the [[UL-137][reification]]; back to 7 for a [[UL-150][task]] that fixes it, and from 8 back to 9."
- 10a: "...: continue at 8a1." → "...: continue at 9a1."
- 10b: "...: continue at 8b1." → "...: continue at 3a1." (agreed)
- The six cites `[[IO-175]]` (3a1, 4, 5, 6, 7, 8b1) → `[[?plans]]`, with their edges.
- 11a: "11a. The [[UL-144][record keeper]] runs a [[UL-153][reification check]] that finds the [[UL-137][reification]] wrong:" → "11a. The [[UL-144][record keeper]] runs a [[UL-153][reification check]] that finds the [[UL-137][reification]] wrong, the [[UL-141][records]] having said other than they meant:"; 11a1 word for word.
- 11b, new, after 11a1: "11b. The [[UL-144][record keeper]] runs a [[UL-153][reification check]] that shows the [[UL-137][reification]] does not do what the [[UL-141][records]] say: continue at 9a1."

Why this wording: 9a1 is the one fix path the four ways in share (9a,
10a, 11b directly; 10b through 3a1). It finds the cause first, as 8a1 does
(ruling (1): "goes to finding the cause"), then sends the fix through §7
(its own task's plan, BR-240, 7a, kept as IO-175 gives) and §8 (carried
out, checked, and reviewed, BR-243), and "from 8 back to 9" overrides §8's
"back to 7, 6 or 5" for that task only, so the fix is merged again, checked
again at 10 and reported again at 11. 11a keeps its key and 11a1, as
ruled ("§11a1 as now"); the new branch takes 11b.

Edges: UC-217's as the store holds them, plus uses UL-110, UL-137, UL-150
from 9a1; UL-141 from 11a; UL-144, UL-153, UL-137, UL-141 from 11b.

## ?plans, the lines changed (before → after)

Every other character is IO-175's raw text, word for word; edges as they
stand (UL-148, UL-149, UL-150 already among them).

- The writer, new item after the reviewed line: "- writes a [[UL-150][task]] that fixes a fault found after the merge as the next task of the [[UL-149][user story]] whose work holds the fault's cause, and sets that user story's and its [[UL-148][epic's]] reviewed back to false, so that their reification reviews are made again;"
- Example added, before "the version moved":

      Example, a fix after the merge:

          docs/trf/2026-12-11T22:30:10.735039770Z/epic-2-story-1-task-3.md

      The merged reification refused a renewal that `EX-13: Renew a loan` grants, and the cause lies in the work of the second epic's first user story, the borrower renews at the desk, whose tasks were two: the fix is its third task, and epic-2-story-1.md and epic-2.md read reviewed: false again until their reification reviews find nothing.

## ?uc-214, the lines changed (before → after)

Every other character is UC-214's raw text, word for word.

- 5: "[[UC-217][reifies the change]]" → "[[?uc-217][reifies the change]]".
- New extension after 5b1:

      6a. The [[UL-144][record keeper]] runs a [[UL-153][reification check]] that shows the [[UL-137][reification]] does not do what the [[UL-141][records]] say:
          6a1. The [[UL-110][agent]] [[?uc-217][reifies the fix]], as [[?uc-217 §11b]] gives; back to 6.

Edges: UC-214's as they stand, the call from 5 to ?uc-217; added calls
?uc-217 from 6a1, cites ?uc-217 §11b from 6a1, uses UL-144, UL-153, UL-137,
UL-141 from 6a and UL-110 from 6a1.

## Moves (0 edges, 0 records)

UC-214 has no citer; IO-175's six citers and UC-217's one (UC-214 §5) are
superseded in this proposal and carried by the successors' own edges.

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/post-merge-fixes/proposal.org
    superseded: {'UC-217': '?uc-217', 'IO-175': '?plans', 'UC-214': '?uc-214'}
    needed 0 held 0 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/post-merge-fixes/proposal.org
    The change would be applied; nothing was written.

## Questions

None. Open, not asked: 6a1 reaches 11b, whose 9a1 goes back to 7 for the
fix, then 8, 9, 10, 11; UC-217 ends at 11 and UC-214 goes back to 6,
keeping the version again.
