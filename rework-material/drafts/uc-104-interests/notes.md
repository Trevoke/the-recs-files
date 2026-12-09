# Notes: Answer a question the agent raises holds no trigger and no interests, and each use case that calls it holds one interest in how a question is brought

One proposal, `proposal.org`, source record `?uc-104`: six successors and
four moves (7 edges). Nothing is retired, no term is new. One decision (where
the interests of a subfunction live), so one proposal. The rulings are
rework.org, "Form questions, rulings 2026-12-09", items (25) and (26) and the
ruling on option (a) under them.

Every record named here was opened with `./recs-db show` before it was used:
UC-104, UC-105, UC-106, UC-107, UC-108, UC-109, UC-116, UC-117, UI-48, BR-66,
BR-89, BR-90, IO-76, IO-84, BR-92, ADR-134, BR-80, SG-2, SG-6; and
`./recs-db cited-by` for each record superseded. Each successor's text is the
stored text (`--json show`) with only the changes below, and its edges are the
stored edges with only the changes below; the file was generated from the
store by script so that nothing else moves.

## The successors

1. `?uc-104` succeeds `UC-104: Answer a question the agent raises` (title kept).
   - Dropped: the "Trigger" section ("The agent's work comes to a situation
     that needs the record keeper's decision, and the agent stops; or the
     record keeper asks about one."), so the trigger field goes too
     (`IO-76`: absent, the use case has none).
   - Dropped: the "Stakeholders and interests" section, i1 to i4, and their
     edges: USES UL-1, UL-63, UL-74 from i1; UL-74 from i2; UL-1, UL-62,
     UL-64, UL-65 from i3; UL-1, UL-63, UL-80 from i4.
   - Kept as it is: actor, scope, level, both guarantees, every step and
     extension, the business rules, and the whole-record USES of UL-1, UL-6,
     UL-63, UL-74, UL-80 (the guarantees say records, sections, cited, agent
     and record keeper).
2. `?uc-106` succeeds `UC-106: Create a proposal`; adds i3.
3. `?uc-107` succeeds `UC-107: Retire an accepted record`; adds i3.
4. `?uc-109` succeeds `UC-109: Agree to a proposal`; adds i3.
5. `?uc-116` succeeds `UC-116: Reify a change to the system`; adds i4 (it
   holds i1 to i3).
6. `?uc-117` succeeds `UC-117: Start a project's records from its reification`; adds i3.

In 2 to 6 each `[[UC-104][asks the record keeper]]` in the text reads
`[[?uc-104][asks the record keeper]]`, and each CALLS edge to UC-104 names
`?uc-104` at the same step; the new interest adds USES UL-1 from its key.
Nothing else changes.

## The new interest

The same line in all five, after the last interest:

    - iN. Record keeper – wants each question the work raises brought to them answerable from their own [[UL-1][records]].

It keeps the ruling's words; "brought" is the word `UI-48` uses ("The reply
that brings the record keeper a question"). It names no layer, title or
citation: that detail is `UI-48`'s and the style guide records' (`BR-89`).

Alternatives for the record keeper:

- (b) One word to a goal, where "the work" reads loose: UC-106 "each question
  drafting the proposal raises"; UC-107 "each question the
  [[UL-75][retirement]] raises"; UC-109 "each question agreeing to the
  [[UL-73][proposal]] raises"; UC-116 "each question the change raises";
  UC-117 "each question starting the [[UL-1][records]] raises". I kept "the
  work": every caller's goal is one piece of work, and a single line reads
  the same in all five.
- (c) Nearer the old i1, still without its detail: "Record keeper – wants to
  answer each question the work raises from their own [[UL-1][records]],
  without working out which records it means." It says what "answerable"
  means, at the cost of a clause that leans toward UI-48's detail.

None of the three cites `UI-48`; no interest in the records cites a record.
If the record keeper wants the interest to be the path from the vision to
`UI-48` by an edge, a citation `as [[UI-48]] gives` is allowed (`BR-66`: a
use case points to user interfaces), but the ruling's wording has none.

## What removing the trigger touches

The trigger held two starts: the work stops on a situation, and "or the
record keeper asks about one". Every caller's step is the first start (the
agent asks the record keeper). Nothing in `?uc-104` was rewritten; these
lean on the second start and are now reached by no caller:

- 1b, 1b1: "The agent came to the situation while answering a question of
  the record keeper's that is about no situation, and the work does not stop
  on it: lists it as open; the use case fails." Only the dropped start brings
  the agent into UC-104 while answering the record keeper's question.
- 1c1, in part: "takes the one the record keeper's question is about, or,
  where it is about none of them, the one the work stops on". Its first
  branch leans on the dropped start; the second still holds.
- 9d ("picks a situation listed as open") still holds: the situations listed
  open in 1c1 come from the work.
- Outside the record: `UI-48`'s paragraph "When the agent answers a question
  of the record keeper's that is about no situation, the reply gives what was
  asked for, then lists each situation found as open" rests on the same
  start; and AGENTS.md "Framing a question" ("or the record keeper asks about
  one") is reification that, once accepted, no use case holds.

Removing the trigger forces none of these to change in form: the text is
well formed and `check form` passes. Whether they stay, go, or move to a use
case that holds the record keeper asking is open question 1.

## The other subfunctions

`UC-105: Find what a proposal changes` and `UC-108: Draft a record in its category's form`
carry neither a trigger nor stakeholders and interests. Not changed.

## Moves

Checked by script against `./recs-db --json cited-by` for UC-104, UC-106,
UC-107, UC-109, UC-116 and UC-117, leaving out edges from records the
proposal supersedes (`BR-92`): 7 edges needed, 7 held, none missing, none
extra. UC-116 and UC-117 have no edge from a standing record. Each moves to
the same key of the successor, which carries the same step (`BR-80`), as
`ADR-134 §Decision` gives:

- UC-88, CALLS UC-106 from 1, to `?uc-106`
- UC-88, CALLS UC-107 from var 1, to `?uc-107`
- UC-88, CALLS UC-109 from 2b1, to `?uc-109`
- UC-92, CALLS UC-109 from 4, to `?uc-109`
- UC-105, CALLS UC-104 from 8c1, to `?uc-104`
- UC-108, CALLS UC-104 from 2a1, to `?uc-104`
- UC-108, CALLS UC-104 from 2c1, to `?uc-104`

The CALLS edges of the five callers to UC-104 (10 edges) are not moves: they
are written in the successors, naming `?uc-104`.

`./recs-db check form proposal.org`: "The change would be applied; nothing
was written."

## Titles

No title changes. The six titles are short (`BR-90`); none needs a note.

## Open questions

1. Already open in rework.org under (26): without the trigger, no use case
   holds the record keeper asking about a situation outside any work. 1b and
   the first branch of 1c1 in `?uc-104`, `UI-48`'s paragraph on a question
   about no situation, and AGENTS.md "Framing a question" rest on it. Stay as
   they are until a use case holds it, or go?
2. The new interest's wording: (a), (b) or (c) above.

## Found, not fixed

- `UC-104`'s old i4 ("taken from each citation to the record and every
  section it carries") is held in `SG-6` only as the list item or quote under
  a cited section; no style guide record says the citation takes the reader
  to the record itself. Whether the ruling's "lives in UI-48 and the style
  guide records" covers it is the record keeper's to judge.
