---
name: recs-skills-test-driven-development
description: Use for each attempt at this project's skill text — the eval case or check is written first and seen to fail on the current text, then the text changes, then the two are compared; for the recs-* skills under skills/, not shipped.
---

# The eval-first loop for skill text

Carries `UW-20261015-nkb5 §5, 5a: Realize a change to the system`: each step
is checked against the records it cites, the check comes first, and the cause
of each fault is found before the text changes again.

**Core principle:** if the check did not fail on the current text, it does
not check the change. A check reads a record section; a score is what the
check counts.

## The loop

```
RED:     write or change the case or check; run it on the current text;
         see it fail, and count how
GREEN:   the writer changes the text, once
COMPARE: run the training questions; compare question by question
SORT:    put each fault under its cause; fix what is not the text's; write
         what the run established
```

**RED — the eval first.**
- A check rests on one record section, cited in the comment above it in
  `evals/promptfooconfig.yaml`. A check that faults what that section does
  not is wrong, whatever the text does; fix it, with the record keeper where
  the section reads two ways, before any text changes.
- A deterministic check is a script under `evals/checks/`, with a test of its
  own in `evals/checks/*.test.mjs` that shows what it faults and what it
  lets stand. A semantic check is a fault the judge in `evals/checks/judge.js`
  reads for its meaning, named there by its section.
- A case's question puts the agent in a situation the cited sections settle.
  It never restates an example in a record, and no record's example is
  written from a question. Several questions run on one fixture: some
  train, some are held out, and the plan names which.
- Run the case on the current text, as CONTRIBUTING.md says to run the
  evals. The failure is the baseline: its score with its error, and the
  count of each fault.

**GREEN — the text.** The writer, run with `leash/write-skill-text.sh` and
never as a subagent
(`ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`),
makes the one change the plan names, from the records, not from the failure. A template shapes a reply better than a
prohibition; naming a situation in the text brings that situation on.

**COMPARE.** The training questions, the same number of runs as the
baseline. The gap is the mean over questions of the difference in their
means; the margin is twice its standard error. Keep the attempt when the gap
clears the margin; where the gap is positive and inside it, run both wordings
more and judge the pooled replies; otherwise revert. Each cause the attempt
aimed at falls past its error, and no open row rises past its own, beside the score. The held-out questions
run only at verification.

**SORT — after each verdict, kept or reverted, before the next attempt.**
The system is one whole: a change to any sentence can move any measurement,
so every check is sorted after every change, not only the ones aimed at.
- Read the failing replies in full for each check the plan says it cares
  about. For every other check, read the replies of each question whose
  count moved past its error. A count says where to read, never why.
- Put each fault under the cause that produced it, and beside the cause the
  line that produced it: for the text, the sentence the reply copies the
  shape or words of, quoted, or the record section no sentence carries; for
  a check, the judge or a question, its line; for the fixture, the record
  and its line. A text fault with no line shown is written "the text, no
  line shown".

| Cause | What it means | Its fix |
|---|---|---|
| The text | The skill text led the agent there | An attempt |
| A check | A script faults more or less than its record says | Fix the check, with the record keeper where the record reads two ways |
| The judge | The judge reads a section differently from the record keeper | Settle the reading with the record keeper, then re-judge the stored replies |
| The question | The question stops the agent before what it measures, or lets it skip it | Change the question and re-run its baseline |
| The fixture | The fixture's records contradict the house form or the case | Fix the fixture, and re-run the baseline on its questions |
| The comparison | The verdict is set by questions the cause never appears in | Amend the plan's comparison with the record keeper |
| The brief | The brief asks for more or less than the record | Rewrite the brief from the record |

- Count each cause a question, with its error: the mean over the question's
  replies and twice its standard error. A count moved when it clears its
  error; inside it, it did not move, whatever the direction. A small count
  rarely clears it, so the line shown, not the count, says what the cause is.
- Every cause but the text is fixed first; the next attempt waits for it.
  A fault under the judge or a check re-judges the verdicts it touched. The
  judge's faults spread from one judging of the same replies to the next, so
  a re-judged count is read against its error too.
- The table of causes goes in the attempt log. The plan keeps one table of
  open causes, a row to a line: the cause, its line, the attempts it was
  seen in, and the attempt aimed at it. A row closes when its count falls
  past its error, or when its fix outside the text is made.
- The next attempt aims at the open text row with a line shown that was
  seen in the most attempts. A row the plan's changes do not reach goes to
  the record keeper before any attempt.
- The loop stops when no open text row has a line shown. Each row left is
  said to the record keeper as open, a sentence each.
- What a run established, at the cost of a run, goes in
  `docs/knowledge-base/improving-skill-text-against-an-eval.org` under a
  heading that says it, with the commits and runs it rests on.

## Never

- change the text and the check in one attempt;
- run the writer as a subagent; under leash it is refused the questions,
  the replies and the runs, and nothing else refuses it;
- hand a writer a question, a reply, or a run;
- keep an attempt the margin does not clear;
- choose the next attempt from fault counts alone, before the faults are sorted;
- aim an attempt at a text fault with no line shown.
