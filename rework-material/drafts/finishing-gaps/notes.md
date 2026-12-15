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

## The term "Reification check" (agreed to add, 2026-12-15)

Standing records that say "reification check(s)" (the raw text of all 214
standing records read): UC-216 at 4, 5, 10, 11, 11a; and
`UI-107: The report that tells the record keeper a change is reified`, twice:
"and the reification checks, for the record keeper to run." and "then 'For
you to check:' and each reification check, one to a line." Giving the uses
edges needs a successor of UI-107 as well as UC-216's, and the record keeper
agreed to both (9a and 10a stay one line each). UI-107's only citer is UC-216 §10, which ?uc-216 would
carry.

The term, in Record reification (BC-9), IO-166's form:

    * ?reification-check Reification check
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-9
    :USES: UL-148; UL-149; UL-141; UL-137; UL-144
    :END:
    A check of an [[UL-148][epic]] or a [[UL-149][user story]] against the [[UL-141][records]] it [[UL-137][reifies]], given with it in its plan, for the [[UL-144][record keeper]].

(UC-216 §4, §5: "each with the reification checks that verify it is reified
correctly"; §10, §11: the record keeper runs them; §11a: one finds the
reification wrong. IO-166 keeps what is done with it out of the definition,
so "which the record keeper runs" becomes "for the record keeper".)

## The term's edges

- ?uc-216: `[[?reification-check][reification checks]]` at 4, 5, 10, 11, and
  `[[?reification-check][reification check]]` at 11a, each a uses edge from
  its step; §10's cite `[[UI-107]]` → `[[?ui-107]]`.
- ?ui-107: word for word but "and the [[?reification-check][reification
  checks]], for the record keeper to run." and "and each
  [[?reification-check][reification check]], one to a line."; edges as they
  stand plus uses ?reification-check.

UI-107's only citer, UC-216 §10, is superseded here, so no Move for it; the
one Move stays UC-214's call (needed 1 held 1).

## Questions

None.
