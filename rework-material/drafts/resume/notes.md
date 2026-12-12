# Notes: a task's plan marked carried out; a moved version's own folder

One proposal, `proposal.org`, source record `?plans`: a successor of
`IO-172: The files of a change's plans and inferences`, and 6 moved edges of
1 record (UC-212). Nothing new, nothing retired, no new term.

The direction: rework.org, "On picking the work up again" (record keeper,
2026-12-12), (1) and (2).

## The lines changed, before → after

- First sentence: "one for each task's plan, and one for the inferences." →
  "one for each task's plan, which says at its top once the task is carried
  out, and one for the inferences."
- Format: "... from the root of the system's repository." → "... from the
  root of the system's repository, and for the text of a task's plan."
- Grammar, four rules added after `place`:

      task-plan  = [done] plan
      done       = "---" LF "carried-out: " revision LF "---" LF
      revision   = 1*VCHAR
      plan       = *(*(VCHAR / SP) LF)

- Each rule, three entries added after k:
  - done: the front matter that says the task is carried out. Absent, the
    task is not yet carried out.
  - revision: the revision of the system's version control at which the task
    was carried out, as the version control names it. It has no default.
  - plan: the task's plan, its steps. It has no default.
- "The writer adds each inference to inferences.md as the agent makes it,
  after those kept before." → a list of four: that line; done written at the
  top once the task is carried out, the rest left as written; where the
  version brought up to moves, the new folder's own epics.md for what remains
  and its own inferences.md, the earlier folders left as they are; the
  report's inferences taken from the inferences.md of each folder the change
  passed through.
- Two examples added after the first: a task's plan carried out (front matter
  `carried-out: 4f2a9c1`), and the version moved during the work (two
  folders, 2026-12-11T22:30:10.735039770Z and
  2026-12-12T09:15:02.118400311Z). Made-up records only (ADR-200): EX-34,
  EX-13, EX-12, and Ola as the record keeper, as BR-234 names them.

Every other line is IO-172's, word for word.

## The front matter's form, and why

Three lines, `---`, `carried-out: <revision>`, `---`: the YAML-style front
matter Markdown tools already read, holding one key, so the grammar needs no
YAML beyond it. Absence is the "not yet" state, so no second value (no
`carried-out: no`) is needed and a plan written at §7 is already in the form.
The key says what it marks; "revision" is version control's own word for one
state of the repository, named "as the version control names it" (a commit
hash in git, a revision number in others), so the record names no tool, as
UC-212 §9 says only "the system's version control". `revision = 1*VCHAR`
takes any such name.

The revision named is the one the task's changes are in: the front matter is
written after, so it cannot name the revision that holds itself.

## When it is written: no UC-212 successor

The front matter is written once UC-212 §8 has carried out the task, before
going back to 7, 6 or 5. The I/O record's writer says when, as it already
says when an inference is added. UC-212 already leads to IO-172 (cited at
3a1, 4, 5, 6, 7, 8b1), and those edges move to `?plans`, so the successor is
reached and governed without a successor of UC-212
(recs-writing-records, step 6). Question 1 offers the alternative.

## UI-107: no successor

`UI-107: The report that tells the record keeper a change is reified` gives
"each inference the agent made", with no word of where the agent reads them
from; gathering them from every folder is the file layout's, and `?plans`
says it. Nothing in UI-107 is said otherwise of.

## Moves (6 edges, 1 record)

- UC-212: cites IO-172 from 3a1, 4, 5, 6, 7, 8b1 → `?plans` (6)

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/resume/proposal.org
    superseded: {'IO-172': '?plans'}
    needed 6 held 6 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/resume/proposal.org
    The change would be applied; nothing was written.

## Questions

1. Whether UC-212 §8 says that the agent marks the task's plan carried out.
   (a) No: the I/O record's writer says it, as it says when an inference is
   added; UC-212 is unchanged. (b) A successor of UC-212 whose §8 reads
   "... checking each step against the records it cites, and marks the
   task's plan carried out, as [[?plans]] gives; back to 7 ...", so the step
   holds the act and cites the record there. Recommended: (a), the smaller
   change; (b) if the record keeper wants each write of a plan file visible
   in the use case's steps (§4–§7 already cite the record for theirs).
