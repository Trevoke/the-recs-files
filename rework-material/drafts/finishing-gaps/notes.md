# Notes: the merge and the merged result; reviewed front matter; the owed term

One proposal, `proposal.org`, source record `?plans`: successors of
`IO-174: The files of a change's plans and inferences` and
`UC-216: Reify a change in the system's reification modalities`; `UI-107: The report that tells the record keeper a change is reified`; the
new term `?reification-check` "Reification check" (BC-9); 1 moved edge of 1
record. Nothing retired.

The direction: rework.org "On step 4's open questions" (record keeper,
2026-12-15), (2) and (4); "On the code reification draft" (2) (2026-12-11:
the checks are "reification checks"); the owed item "[ ] Reification check
is an agreed word ... with no term record yet".

## (2) ?uc-216

Two extensions, after 8d1 and before 11a, in the form of 4a to 7a (an
extension that only continues elsewhere says so on its own line, with no
step of its own):

    9a. The merge fails: continue at 8a1.
    10a. A check on the merged result fails: continue at 8a1.

8a1 is "The agent finds the cause before changing the reification; back to
8." Neither line uses a term ("merge", "check" are no terms), so neither
takes an edge. The brief said "each with one step continuing at 8a1"; 4a to
7a, the use case's other extensions that continue elsewhere, have no step
of their own, and a step 9a1 "continue at 8a1" would hold no act. Where the
record keeper wants a step, it reads "9a1. The agent finds the cause before
changing the reification; continue at 8a1." — but that restates 8a1.

The only other change: the six bare cites `[[IO-174]]` (3a1, 4, 5, 6, 7,
8b1) name `[[?plans]]`, as the edges move with the successor. Every other
character is UC-216's raw text, word for word; edges as the store holds
them, IO-174 → ?plans.

## (4) ?plans, the lines changed (before → after)

- First sentence: "one for each [[UL-148][epic's]] [[UL-149][user stories]], one for each user story's [[UL-150][tasks]], one for each task's plan, which says ..." → "one for each [[UL-148][epic's]] [[UL-149][user stories]] and one for each user story's [[UL-150][tasks]], each of which says at its top whether its [[UL-152][reification review]] has found nothing, one for each task's plan, which says ..."
- Format: "and for the text of a task's plan." → "and for the text of an epic's, a user story's and a task's plan."
- Grammar, three rules added before `task-plan`, and one after it:

      epic-plan  = reviewed plan
      story-plan = reviewed plan
      task-plan  = done plan
      reviewed   = "---" LF "reviewed: " ("false" / revision) LF "---" LF

- Each rule, added before done: "- reviewed: the front matter that says whether the [[UL-152][reification review]] of the epic's or the user story's work has found nothing: false where it has not yet, else the revision at which it found nothing. It has no default."
- revision: "at which the task was carried out, as the version control names it," → "at which the task was carried out, or at which the reification review found nothing, as the version control names it,"
- plan: "the task's plan, its steps." → "the plan the file holds: an epic's user stories, a user story's tasks, or a task's steps."
- The writer, added before the moved-version item: "- writes reviewed, with false, at the top of an epic's or a user story's file when the [[UL-110][agent]] writes it, and replaces false with the revision once its [[UL-152][reification review]] finds nothing, leaving the rest of the file as written;"
- Example added, before "the version moved":

      Example, a user story's file once its reification review found nothing:

          ---
          reviewed: 9c3e1b7a2f4d6e8a0b1c3d5e7f9a2b4c6d8e0f13
          ---
          1. Serve each book of the catalogue over gRPC, for `EX-34: Serve the catalogue over HTTP and gRPC`.
          2. Answer a lookup of a book that is not in the catalogue, for `EX-34: Serve the catalogue over HTTP and gRPC`.

      The reification review of the user story's work, both its tasks', found nothing at the revision whose SHA is 9c3e1b7a2f4d6e8a0b1c3d5e7f9a2b4c6d8e0f13; until then the front matter read reviewed: false, and the tasks listed below it are as written.

Edges: IO-174's as they stand, plus uses `UL-152: Reification review`.
Made-up records only (ADR-200); the SHA is made up.

## Moves (1 edge, 1 record)

- UC-214: calls UC-216 from 5 → `?uc-216` (1)

UC-216's six cites of IO-174 are carried by ?uc-216's own edges.

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/finishing-gaps/proposal.org
    superseded: {'IO-174': '?plans', 'UC-216': '?uc-216', 'UI-107': '?ui-107'}
    needed 1 held 1 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/finishing-gaps/proposal.org
    The change would be applied; nothing was written.

## Revision: "On the finishing-gaps draft" (record keeper, 2026-12-15)

Agreed but for the reification check: (1) defined by its purpose, not by
who runs it; (2) (a) an agent other than the planner writes an epic's and a
user story's reification checks, from its records alone, without reading the
plans, into a file of its own beside the epic's or user story's; (3) another
agent runs them; they are there for the record keeper as well.

### (1) ?reification-check, in full

    * ?reification-check Reification check
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-9
    :USES: UL-148; UL-149; UL-137; UL-141
    :END:
    The steps gone through to make sure an [[UL-148][epic's]] or a [[UL-149][user story's]] [[UL-137][reification]] works as its [[UL-141][records]] say.

The ruling's words, unchanged but for the links (IO-166: a noun phrase that
reads in place of the term; a uses edge to each term it says). UL-144 drops
out of its edges.

### (2) ?uc-216, §4 and §5, before → after

- §4: "...which [[UL-137][reify]] the change and bring each place found up to date, each with the [[?reification-check][reification checks]] that verify it is reified correctly." → "...which [[UL-137][reify]] the change and bring each place found up to date; another [[UL-110][agent]] writes each epic's [[?reification-check][reification checks]] from its [[UL-141][records]] alone, reading none of the plans, kept as [[?plans]] gives."
- §5: "...kept as [[?plans]] gives, in order, each with the [[?reification-check][reification checks]] that verify it is [[UL-137][reified]] correctly." → "...kept as [[?plans]] gives, in order; another [[UL-110][agent]] writes each user story's [[?reification-check][reification checks]] from its [[UL-141][records]] alone, reading none of the plans, kept as [[?plans]] gives."

The smallest change: the writing of the checks joins the step that plans
what they check, so no step is renumbered (a new step would renumber 5 to
11, every extension and edge from them, and the business rules list).
"Another agent" says "agent" (UL-110) and no new word. Edges: uses UL-141
from 4 and 5 added; UL-137 from 5 gone (§5 no longer says "reified"); the
cites of ?plans from 4 and 5 now carry the checks file too.

### ?plans, the lines changed (on top of the first draft's)

- First sentence: "...whether the task is carried out, and one for the inferences." → "...whether the task is carried out, one for each epic's and one for each user story's [[?reification-check][reification checks]], and one for the inferences."
- Grammar: `trf-file   = epics / epic / story / task / inferences` → `trf-file   = epics / epic / story / task / epic-checks / story-checks / inferences`; added `epic-checks  = "epic-" n "-checks.md"`, `story-checks = "epic-" n "-story-" m "-checks.md"`.
- Each rule, added: "- epic-checks: the file that holds the [[?reification-check][reification checks]] of the nth [[UL-148][epic]]. It has no default." and "- story-checks: the file that holds the [[?reification-check][reification checks]] of the mth [[UL-149][user story]] of that epic. It has no default."
- The writer, added: "- writes an epic's checks file once the epics are planned, and a user story's once its epic's user stories are planned, each written by an [[UL-110][agent]] other than the one that writes the plans, from the [[UL-141][records]] the epic or user story reifies alone, reading none of the plans; and leaves it as written, with no front matter;"
- Example added, before "the version moved": "Example, an epic's checks file, epic-1-checks.md:" with two checks of EX-34 and its reading paragraph.
- Edges: uses ?reification-check added.

No front matter on a checks file: the front matter of the plan files marks
the work's progress (carried out, reviewed) so the work can be picked up
again; a checks file is written once, before the work it checks, and the
work changes nothing in it; what the checks found is the report's
(UI-107). Recommended as drafted; were the record keeper to want a check
file to say when it was last run, it would take front matter like the
others.

### (3) ?uc-216 §10, §11, 10a, 10b, 11a; ?ui-107

Ruled (c) (rework.org "On a failing reification check", 2026-12-15): the
agent runs the reification checks before the report (10 and 11 swap); a
failing one goes to finding the cause (8a1), and where the cause is a
decision no record settles, to 8b1; the record keeper's own 11a1 stays for
a check they run themselves.

?uc-216, before → after:

- 10: "10. The [[UL-110][agent]] gives the [[UL-144][record keeper]] a report ... and the [[?reification-check][reification checks]] the record keeper runs, as [[UI-107]] gives." → "10. An [[UL-110][agent]] other than the one that carried out the plans runs the [[?reification-check][reification checks]] on the merged [[UL-137][reification]]."
- 11: "11. The [[UL-144][record keeper]] runs the [[?reification-check][reification checks]]." → "11. The [[UL-110][agent]] gives the [[UL-144][record keeper]] a report of the [[UL-137][reification]] and how it was checked, listing each inference it made, with the [[UL-141][records]] it put together to make it, and each [[?reification-check][reification check]] with what it found, as [[?ui-107]] gives."
- 10a unchanged: "A check on the merged result fails: continue at 8a1." It now hangs on the step that runs the reification checks on the merged reification, which are checks on the merged result, and still covers any other check run on it; it reads right.
- 10b, new: "The cause of a failing check on the merged result is a decision no one [[UL-141][record]] holds: continue at 8b1."
- 11a: "A [[?reification-check][reification check]] finds the [[UL-137][reification]] wrong:" → "The [[UL-144][record keeper]] runs a [[?reification-check][reification check]] that finds the [[UL-137][reification]] wrong:"; 11a1 word for word (it hangs on the report step, after which the record keeper may run the checks kept for them).
- Business rules: "- 8, 10: [[BR-241]]" → "- 8, 11: [[BR-241]]".

"Another agent" is written "An agent other than the one that carried out
the plans", as the ruling's "another agent" and the checks' writer at 4
and 5 ("another agent ... reading none of the plans").

Edges moved within ?uc-216: from 10 to 11, the cites BR-241 and ?ui-107 and
the uses UL-110, UL-137, UL-141, UL-144, ?reification-check (the report);
the new 10 uses UL-110, UL-137, ?reification-check; 10b uses UL-141; 11a
uses UL-144, UL-137, ?reification-check (UL-144 from the old 11 goes with
the old step). 11a1's edges and its call of UC-188 are unchanged.

?ui-107, before → after (rest word for word):

- "...; and the [[?reification-check][reification checks]], for the record keeper to run." → "...; and each [[?reification-check][reification check]] with what it found when the agent ran it, and where the reification checks are kept, for the record keeper."
- "then 'For you to check:' and each [[?reification-check][reification check]], one to a line." → "then 'Reification checks, as run:' and each [[?reification-check][reification check]] with what it found, one to a line, then 'Kept for you in: [the folder of the checks files].'"
- Both examples: "For you to check:" and its lines → "Reification checks, as run:" with each check ending "Found so.", then "Kept for you in: docs/trf/2026-12-11T22:30:10.735039770Z/".

## Questions

None. Open, not asked: the report gives only checks that passed, as a
failing one goes back to 8a1 or 8b1; no line form is given for a check
that failed and was then fixed (its new result is the one given).
