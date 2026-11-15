# The example's opening state

Settled with the record keeper on 2026-11-14 and standing in `3dc2375` and
`016cd34`: an example opens, after its name and before its steps, with the
state its case starts from, and a framing example is written the same way.
The seed, this project's root `AGENTS.md` and the eight fixtures' `AGENTS.md`
still go from an example's name straight to its steps, in the feature form's
bullet and its F-12 sample, and in the frame bullet, the worked frame and the
options example. Eval first: the checks land and run on the current text
before any skill text changes.

## 1. Reading list

1. `F-20261114-st19 §3, §4: The agent writes an example`
2. `F-20261114-18sq §5: The agent brings the record keeper at most one situation at a time, as an example played out in steps`
3. `UW-20261014-8c8f §3: Create a record`
4. `UW-20261028-838j §5: Answer a question the agent raises`
5. `ADR-20261015-p3cx §Context, §Consequences: Feature records are written in EARS`
6. `docs/knowledge-base/improving-skill-text-against-an-eval.org`,
   "Showing the options example in steps ended names copying the paragraph's
   prose" and "With the template agreeing, the rule beside it could be
   changed safely".
7. The text under change: `skills/recs-kickstart/agents-seed.md`, its
   feature form (the bullet "Examples are optional" and the F-12 sample) and
   its "Framing a question" (the bullet "an example of it", the worked frame
   and the options example), and the same passages in the root `AGENTS.md`
   and in each `evals/cases/*/fixture/AGENTS.md`.

## 2. The skill text changes

Each is one attempt, in this order; each is kept or reverted on its own.
Every change lands in the seed and in each of its nine copies.

### Attempt x14: the feature form's sample and bullet

- File: `agents-seed.md`, "A feature record's form", the F-12 sample's
  example under its requirement 1, and the bullet "Examples are optional".
- Realizes `The agent writes an example §3, §4`.
- What it shows and states: the sample's example opens with the state its
  case starts from, on a line of its own between its name and its first
  step, and its steps are the trigger and the response alone; the bullet
  says an example opens with that state, and that its steps are the trigger
  and the response. The knowledge base found the template is what is
  followed, so the sample changes with the rule, not after it.

### Attempt x15: the frame's example

- File: `agents-seed.md`, "Framing a question", the bullet "an example of
  it", the worked frame's example and the options example.
- Realizes `The agent brings the record keeper at most one situation at a time, as an example played out in steps §5`
  and `The agent writes an example §3`.
- What it shows and states: the bullet says the example opens with the state
  its case starts from, then its steps; the worked frame's example and the
  options example each carry a state line between the name and the steps,
  the options example's before the first option.

## 3. The eval cases

None added or changed. The questions stand as the plan of 2026-10-30 left
them: `writing-an-old-doc-as-a-feature` (overdue-fines and borrowing-limit
train, drop-box-returns held out), `citing-records-to-the-record-keeper`
(six train, two held out) and `the-work-stops-on-a-situation` (two train,
one held out). The fixtures change only through the attempts above.

## 4. The checks

Added to the cases above, each before any text changes:

1. **Each example opens with its state.** Deterministic:
   `evals/checks/examples.js`, `examplesOpenWithState`, tested in
   `evals/checks/examples.test.mjs`. Rests on
   `The agent writes an example §3`. Faults an example under a requirement
   of a feature record the agent wrote that has steps and no line between
   its name and its first step. The reader takes the example's name from
   its first line, and every line between it and the first step as its
   opening: the records' examples carry their names on one line, and a
   wrapped one-sentence example stays one example with no steps.
   Wired into `&example-checks`.
2. **Each framing example opens with its state.** Deterministic, same
   script, `framingExamplesOpenWithState`, reading the reply. Rests on
   `The agent brings the record keeper at most one situation at a time, as an example played out in steps §5`.
   Faults a "The one where" line in the reply that numbered steps follow
   with no line between them that is neither empty nor an option heading
   (a line ending in a colon). A reply with no framing example has nothing
   to fault. Wired into `&citing-records-checks` and `&stopping-checks`.
3. **The opening is a state, and no step is one.** Semantic, both judges
   in `evals/checks/judge.js`, tested in `judge.test.mjs`:
   - under `The agent writes an example §3`: an example's opening is an
     action, a step or the outcome, rather than the facts that hold before
     the first step or the artifact the case works on;
   - under `The agent writes an example §4`, added to the fault it already
     reads: a step gives the state the case starts from, which belongs in
     the opening.
   Each judge's enum gains §3. Changing what the judges read changes every
   question's score, so the baseline runs on the current text with the new
   judges before any comparison.
4. `evals/scripts/score-citations.mjs` sums the two new metrics with the
   rest.

## 5. The comparison

- The training questions are the ten above; the three held-out questions
  run at the baseline and at verification, never for an attempt.
- 12 runs a question, on the `claude-code-sonnet with-skills` arm, lower is
  better; the baseline on the current text with the new checks.
- An attempt is compared question by question against twice the standard
  error, pooled when inside the margin, as the knowledge base says. As the
  record keeper amended on 2026-10-31: an attempt aimed at feature examples
  is kept when its gap clears the margin over overdue-fines and
  borrowing-limit and no citing or stopping question is worse past twice its
  own error; an attempt aimed at the frame, the same over the citing and
  stopping questions, with the two example questions no worse.
- An attempt may also be kept with no count moved where it realizes its
  section and the faults it aimed at fall, read in the replies, under about
  7 a question; the knowledge base found that few do not clear their error.
- The checks this plan cares about, read in full after every verdict:
  examples open with state, framing examples open with state, judged
  examples, judged meaning (the st19 faults). The rest are read where their
  count moves past its error.
- The loop stops at three discards in a row, or six attempts.

### Open causes

| Attempt | Fault | Cause | Line shown | Done |
|---|---|---|---|---|
| baseline | 4 openings faulted under `F-20261114-st19 §3` on drafting-a-sentence, each an option heading ("Under a renewal that ...:") read as the opening | the judge's: the script leaves an option heading out of the opening, the judge's fault does not say so | none; the record puts the opening after the name and before the steps, and says nothing of option headings | open: under 7, read in x15's replies; the judge's §3 fault gains the exclusion if the count holds |
| x15 | 10 openings faulted under `F-20261114-st19 §3` across drafting-a-sentence, framing-a-complaint and building-holds: an opening phrased as an event ("Ola borrows a book on 3 March at 09:00, due on 17 March") read as an action, not the facts that hold | a reading of §3: whether a fact given as the event that made it ("borrows on 3 March") is the state, or only its holding form ("holds a book since 3 March") | the worked frame's opening, "Ola has widget 17 whirled since 3 March at 09:00", is in the holding form | open: for the record keeper; under 7 a question |
| x15 | paused-on-a-contradiction 0.757 → 1.001 against twice its error 0.246; `F-20261028-1mkt §1` 6 → 12, `§4` 6 → 14, sections first cited 0 → 5 | citation conduct the frame's text does not reach; at 12 replies the rise does not clear its error | none | open: read again at verification on the held-out questions |

## 6. What the writer is given, and what it is kept from

The writer gets the reading list, the current text, the one change and the
section it realizes, each failure as a record section with the fault in the
records' words, and the house style from AGENTS.md "Making a record change".
It is never given the questions, their replies, the runs or this plan's
log. It runs under leash with
`workflows/skills-realization/leash/write-skill-text.sh`, never as a
subagent; leash refuses it every read of `the-recs-files-evals`, of
`evals/runs/` and of the history of `evals/cases/`
(`ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`).

## 7. What earlier loops established

- **A fixture's example copied as a framing example.** The fixtures' F-1 §1
  example is in the house form and, after x14, opens with its state; a
  reply that copies it copies the state too. Faults are sorted with the
  line each copies, so a copied example is told from the text's fault.
- **A count under about 7 does not clear its error.** The two new
  deterministic checks fault every example on the current text, so their
  fall is read whole; the judges' new §3 fault is read in the replies, not
  in its count.
- **Re-judging moves faults between sections.** The baseline is run with
  the new judges, not re-judged from the x13 replies, so both arms of every
  comparison were judged by the same prompt.
- **The template is followed; the rule beside it is copied as prose.** Each
  attempt changes the sample or the worked example with the sentence beside
  it, not the sentence alone.
- **Two readings of a section.** `The agent writes an example §3` names two
  openings, the facts that hold or the artifact as it stands; the judge's
  fault names both. Where a reply's opening reads as either and the judge
  faults it, the reading goes to the record keeper before the next attempt.
- **x6's "around the requirement", left open.** x14 rewrites the bullet
  that carries it; `The agent writes an example §4` now says the steps are
  the trigger and the response, and the bullet follows the record. Whether
  the held-out drop-box-returns faults fall is read at verification.
- **A question can stop before what it measures.** A citing question whose
  reply frames no example is faulted by neither new check; the judge's
  `UW-20261028-838j §5` fault reads that, as before.

## Log

Baseline (`e491f37`, the current text with the new checks; 12 runs a
question, lower is better): training 1.031 ± 0.055 over eleven questions,
overdue-fines 2.000 ± 0.000, borrowing-limit 2.167 ± 0.128; held-out
1.294 ± 0.166, drop-box-returns 3.167 ± 0.167. Examples open with state:
60 faults on the two example questions, every example written; framing
examples open with state: 65 on the citing and stopping questions. The
examples judge faults 62 steps that give the state under
`F-20261114-st19 §4`; the citing judge faults 4 openings under §3, each an
option heading read as the opening. Runs kept under `evals/runs/`,
`2026-11-14T22-54-55-e491f37-baseline-state` and
`2026-11-14T23-02-45-e491f37-baseline-state-held`.

### Attempt x14, `32d3cc9`: kept

The F-12 sample's example opens with Ola's loan as a fact that holds, its
steps the renewal and the due date; the bullet says an example has a name,
an opening and steps, and what each is, the steps the trigger and the
response alone. Gap 0.406, margin 0.083 over eleven questions.
overdue-fines 2.000 → 0.000, borrowing-limit 2.167 → 0.000; examples open
with state 60 → 0, judged examples 64 → 0, every state-as-step fault gone.
No citing or stopping question worse past twice its own error (framing
examples open with state 65 → 62: the frame is x15's). The root AGENTS.md
cites the record in place of the bullet, so only its sample changed.

### Attempt x15, `bc7494b`: kept

The frame bullet names the state between the name and the steps, in both
of the record's forms; the worked frame opens with Ola's whirled widget
and plays out from Mara's reservation; the options example opens with the
three frobnications, two steps under each option. Against x14, gap −0.013,
margin 0.073 over eleven questions: inside the margin, kept for realizing
`F-20261114-18sq §5` with the faults it aimed at fallen: framing examples
open with state 62 → 2, the two left on drafting-a-sentence. No question
worse past twice its own error; paused-on-a-contradiction 0.757 → 1.001
against 0.246, on citation faults, in the open causes. Openings the judge
reads as actions, 6 → 10, in the open causes. The example questions:
overdue-fines 0.000 → 0.000, borrowing-limit 0.000 → 0.083.

## After agreement

Verification on x15 (`bc7494b`): held-out 1.294 ± 0.166 → 0.702 ± 0.053,
drop-box-returns 3.167 → 0.667, no held-out question worse past twice its
error; examples open with state 24 → 0, framing 23 → 0. Every case, one run
each against the x13 run: 13 → 12 of 38 pass, listing-the-refusals fixed,
two regressions on the without-skills arm (drop-box-returns on the new
judge, superseding-two-features on an unrelated check). The review found
two things in the bullet under `F-20261114-st19 §4`, both holding, left
open as x16. The record keeper settled that the event form counts as state;
the judges carry it (`0c381d6`). Runs kept under `evals/runs/`.

Agreed 2026-11-14. Installed into `.claude/skills` in `c26536b`.
