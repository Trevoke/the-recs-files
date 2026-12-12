# Notes: the tiers in Record reification; where a change's plans are kept; the knowledge base and §7a in UC-211

One proposal, `proposal.org`, source record `?uc-211`: successors of
`UC-211: Reify a change in the system's reification modalities`,
`UL-145: Epic`, `UL-146: User story` and `UL-147: Task`; one new I/O record,
`?plans` "The files of a change's plans and inferences" (candidate title);
15 moved edges of 7 records; `BC-10: Code reification` retired. No new term.

The direction: rework.org, "On the recs-writing-plans plan" (record keeper,
2026-12-12, ecf421e), (1) to (4); the plan
`rework-material/plans/skills-step-2-writing-plans.md`, Q1 to Q4.

## (1) Epic, User story, Task move to Record reification

`?epic`, `?user-story`, `?task`: each record's text word for word; the only
change is `BELONGS_TO: BC-9` in place of `BC-10`, and `?user-story` uses
`?epic`, `?task` uses `?user-story`. No definition says code: UL-145 says
"reification", UL-146 "the end user, or the record keeper", UL-147 "one
implementer"; nothing needed rewording. No term of BC-9 (Reification map,
Reification modality, Reification) is spelled like any of the three.

BR-237, BR-238, BR-239 (the rules only code needs) name none of the three
terms (their edges: UL-110, UL-118, UL-129, UL-133, UL-134, UL-135, UL-137,
UL-141), belong to no bounded context, and still hold: unchanged.
`BC-10: Code reification`'s text ("its code, built a piece at a time in the
order that spares rework, and a way to check each piece") is not said
otherwise of by the move: unchanged. But see question 1: no term is left in
it, and nothing else has an edge to it.

## (2) `?plans`, the new I/O record

In IO-143's form (decision, "Format:", grammar, "Each rule:", "The writer",
example), modelled on IO-170 and IO-171. The version is as IO-171 gives it;
the example's version is IO-171's own example, and its records are the
made-up EX-34 and EX-13 that BR-234 and BR-236 already use (ADR-200). No
refused example: no business rule refuses a path out of the form (IO-143).
"Starter layout, to be improved as it is used" is the ruling's, not the
record's: a record states what holds now; a later layout is a successor.

Cited from `?uc-211` at 4 (the plan for the whole change), 5 (an epic's
user stories), 6 (a user story's tasks), 7 (a task's plan), 3a1 and 8b1
(the inference kept for the report). Each cites the record whole: the
records service gives an I/O record no sections (IO-171 has `sections: []`;
`check form` refused `IO-171 §version` and `?plans §epics` under
cited_section_exists), though IO-143 §Section makes each entry-key a
section. That gap is the service's, not this draft's.

## (3) and (4), `?uc-211`

New extension, after 3a:

    3b. Working out the change takes a run to establish a fact about the [[UL-118][system's]] subject or its tools that no heading of the [[UL-122][knowledge base]] establishes:
        3b1. The [[UL-110][agent]] [[UC-151][adds the fact to the knowledge base]]; back to 3.

Built from 8a1a / 8a1a1 and 8c1a ("No heading of the knowledge base
establishes ..."), and UC-151 §1 ("establishes a fact about a system's
subject or its tools, by a run or from a source").

New extension, after 6a, worded as 4a, 5a, 6a:

    7a. Writing the plan for the [[UL-147][task]] turns up a decision no one [[UL-141][record]] holds: continue at 3a1.

(UL-145/146/147 links read `?epic`, `?user-story`, `?task` in the file.)

Changed lines, before → after (every other line is the store's, word for
word, the links to the three terms now naming their successors):

- 4: "writes the plan for the whole change: its epics" → "writes the plan
  for the whole change, kept as [[?plans][...]] gives: its epics"
- 5: "breaks it into user stories, in order," → "breaks it into user
  stories, kept as [[?plans][...]] gives, in order,"
- 6: "breaks it into tasks, in order." → "breaks it into tasks, kept as
  [[?plans][...]] gives, in order."
- 7: "writes a plan for the next task, each step" → "writes a plan for the
  next task, kept as [[?plans][...]] gives, each step"
- 3a1: "keeps the inference for its report; it goes on" → "keeps the
  inference for its report, as [[?plans][...]] gives; it goes on"
- 8b1: "keeps the inference for its report; back to 8." → "keeps the
  inference for its report, as [[?plans][...]] gives; back to 8."
- new 3b, 3b1, 7a, as above.

Edges: UC-211's 127, as the store holds them (checked against the store),
with UL-145/146/147 → `?epic`/`?user-story`/`?task`; added: calls UC-151
from 3b1; cites `?plans` from 3a1, 4, 5, 6, 7, 8b1; uses UL-118, UL-122
from 3b, UL-110 from 3b1, UL-141 and `?task` from 7a.

## Moves (15 edges, 7 records)

- BR-234: uses UL-145, UL-146 (2)
- BR-235: uses UL-145, UL-146, UL-147 (3)
- BR-236: uses UL-145, UL-146, UL-147 (3)
- BR-240: uses UL-147 (1)
- BR-241: uses UL-145, UL-146, UL-147 (3)
- UI-107: uses UL-145, UL-146 (2)
- UC-210: calls UC-211 from 5 (1)

UL-146's use of UL-145 and UL-147's of UL-146 are carried by the successors.
Reachability: UC-210 (User goal) calls `?uc-211` from 5, which cites
`?plans` and uses the three successors.

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/plan-tiers/proposal.org
    superseded: {'UC-211': '?uc-211', 'UL-145': '?epic', 'UL-146': '?user-story', 'UL-147': '?task'}
    needed 15 held 15 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/plan-tiers/proposal.org
    The change would be applied; nothing was written.

## Questions

1. `BC-10: Code reification` is left with no term and no edge into it. Its
   only citers are UL-145, UL-146, UL-147. `BR-222` by its words requires a
   use case to lead to "each standing record that a record the proposal
   supersedes ... has an edge to", which BC-10 is; the service let the draft
   pass (`check form`), so its check of BR-222 does not follow belongs_to
   to a bounded context. (a) Retire BC-10 in this proposal: no term belongs
   to it, and the rules only code needs belong to no bounded context; a
   code term to come brings a bounded context back. (b) Leave BC-10 standing
   with no term, as the ruling's "stay with Code reification" may mean,
   accepting a record no use case leads to, against BR-222's words.
   Recommended: (a). Ruled (a) (rework.org "On the plan-tiers draft",
   2026-12-12): the proposal retires BC-10. Its only citers are UL-145,
   UL-146, UL-147 (belongs_to), all superseded here by successors that
   belong to BC-9; BC-10 has no edges of its own, so its retirement cuts
   nothing off.
2. `UC-210 §5b1` moves the version brought up to while the work goes on;
   the plans already written sit under the old version's folder, and
   `UC-211` goes back to 1. (a) The new plans go under the new version's
   folder, the old ones kept as written (ADR-194, BR-200 §4); (b) the work
   stays in the folder of the version first brought up to. Recommended:
   (a), which the record as drafted already gives. Ruled (a), as drafted
   (rework.org "On the plan-tiers draft", 2026-12-12).

Also open: no record gives what each file holds beyond what UC-211's steps
write (its notation, .md, is the ruling's); "a changed record means a new
plan" (rework.org "Plans") still stands in no record.
