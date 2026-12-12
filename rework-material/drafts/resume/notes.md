# Notes: a task's plan marked carried out; a moved version's own folder

One proposal, `proposal.org`, source record `?plans`: a successor of
`IO-172: The files of a change's plans and inferences`, and 6 moved edges of
1 record (UC-212). Nothing new, nothing retired, no new term.

The direction: rework.org, "On picking the work up again" (record keeper,
2026-12-12), (1) and (2).

## The lines changed, before → after

- First sentence: "one for each task's plan, and one for the inferences." →
  "one for each task's plan, which says at its top whether the task is
  carried out, and one for the inferences."
- Format: "... from the root of the system's repository." → "... from the
  root of the system's repository, and for the text of a task's plan."
- Grammar, four rules added after `place`:

      task-plan  = done plan
      done       = "---" LF "carried-out: " ("false" / revision) LF "---" LF
      revision   = 1*VCHAR
      plan       = *(*(VCHAR / SP) LF)

- Each rule, three entries added after k:
  - done: the front matter that says whether the task is carried out: false
    where it is not yet, else the revision it was carried out at. It has no
    default.
  - revision: the revision of the system's version control at which the task
    was carried out, as the version control names it, such as a commit's SHA
    where the version control names each revision by one; never false. It
    has no default.
  - plan: the task's plan, its steps. It has no default.
- "The writer adds each inference to inferences.md as the agent makes it,
  after those kept before." → a list of four: that line; done written with
  false at the top of a task's plan when the agent writes the plan, false
  replaced by the revision once the task is carried out, the rest of the
  plan left as written; where the version brought up to moves, the new
  folder's own epics.md for what remains and its own inferences.md, the
  earlier folders left as they are; the report's inferences taken from the
  inferences.md of each folder the change passed through.
- Three examples added after the first: a task's plan not yet carried out
  (`carried-out: false`), the same plan carried out (`carried-out:
  4f2a9c1e8b7d6a5f4e3d2c1b0a9f8e7d6c5b4a39`, a made-up SHA), and the version
  moved during the work (two folders, 2026-12-11T22:30:10.735039770Z and
  2026-12-12T09:15:02.118400311Z). Made-up records only (ADR-200): EX-34,
  EX-13, EX-12, and Ola as the record keeper, as BR-234 names them.

Every other line is IO-172's, word for word.

## The front matter's form, and why

Ruled (rework.org "On the resume draft", 2026-12-12): the front matter is
always present: `carried-out: false` from when the plan is written (UC-212
§7), then `carried-out: <revision>` once the task is carried out; a plan
with no front matter is out of the form. Three lines, `---`,
`carried-out: ...`, `---`: the YAML-style front matter Markdown tools
already read, holding one key. "revision" is named "as the version control
names it", a SHA where the version control names revisions by SHA, so the
record names no tool, as UC-212 §9 says only "the system's version control".
`revision = 1*VCHAR` takes any such name; the entry says it is never
"false", which the grammar alone does not exclude.

The revision named is the one the task's changes are in: the value is
replaced after, so it cannot name the revision that holds itself.

## When it is written: no UC-212 successor

Ruled: UC-212 stays as it is. The I/O record's writer says when: with false
when the plan is written, which UC-212 §7 does citing the record; the
revision once §8 has carried out the task. UC-212's edges to IO-172 (3a1, 4,
5, 6, 7, 8b1) move to `?plans`.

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

None open. Question 1 of the first pass (whether UC-212 §8 says the plan is
marked carried out) is settled: UC-212 stays as it is.
