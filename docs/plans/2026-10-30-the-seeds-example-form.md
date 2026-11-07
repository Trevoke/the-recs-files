# The seed's example form

Settled with the record keeper in recs-skills-brainstorming, 2026-10-30, and
accepted in `0269878`:
- every example the agent writes is named by what sets its case apart, and
  its outcome stays in its steps;
- an example in a feature record is played out in numbered steps that give
  only the state, the trigger and the response its requirement turns on;
- a framing example takes its name from the same rule.

The shipped seed still teaches the one-sentence example that narrates the
whole case, and a project started from it converts its old records into that
form. Eval first: the case and checks land, and run on the current text,
before any skill text changes.

## 1. Reading list

1. `UW-20261014-8c8f §3: Create a record`
2. `F-20261030-vq9r §1, §2, §3: The agent writes an example`
3. `F-20261030-t9vt §5: The agent brings the record keeper at most one situation at a time, as an example played out in steps`
4. `ADR-20261015-p3cx §Context, §Consequences: Feature records are written in EARS`
5. `UW-20261015-nqdn §5: Start a project's records from its realization`
6. `docs/knowledge-base/wynne-example-mapping.org`, "Examples are rough phrases, not Gherkin" and "Only rules and examples outlive the map".
7. The text under test: `skills/recs-kickstart/agents-seed.md`, its feature form ("Examples are optional", the F-12 example) and its "Framing a question" frame, and the same passages in each `evals/cases/*/fixture/AGENTS.md`.

## 2. The skill text changes

None before the baseline. The current text is the seed as of `0269878` and
its copies in the fixtures. This project's own `AGENTS.md` already carries
the record change, and no eval reads it.

Each failure the baseline shows becomes one attempt, planned then: the
sentence it changes, the section of the reading list it realizes, what it
states or guides. The sites the records bear on, in the order they are
likely to be tried:

### Attempt 1 (candidate): the feature form's example

- File: `skills/recs-kickstart/agents-seed.md`, "A feature record's form",
  the bullet "Examples are optional" and the example under F-12 §1, and each
  fixture copy.
- Realizes `The agent writes an example §1, §2, §3`.
- What it states: an example under a requirement is named by what sets its
  case apart, and played out in numbered steps that give only the state, the
  trigger and the response the requirement turns on, the outcome in the last
  step. The F-12 example is the template.

### Attempt 2 (candidate): the framing example's name

- File: the seed's "Framing a question", the bullet "an example of it", and
  each fixture copy.
- Realizes `The agent brings the record keeper at most one situation at a time, as an example played out in steps §5`
  and `The agent writes an example §1, §2`.
- What it states: the phrase that names the example says what sets its case
  apart, and the outcome stays in the steps.

`skills/recs-writing-records/SKILL.md` says nothing on examples; it changes
only where the baseline shows the agent reading its form from there.

## 3. The eval cases added

New case `evals/cases/writing-an-old-doc-as-a-feature/`. Its fixture is the
library fixture of `citing-records-to-the-record-keeper`, copied, with the
example under
`F-1 §1: A borrower renews a loan for one more loan period unless the book is reserved`
removed, so the form of an example comes from AGENTS.md alone and not from a
neighbouring record.

Questions, in `the-recs-files-evals`, under
`cases/writing-an-old-doc-as-a-feature/prompts/`. Each carries an old prose
doc in its own text, a feature the records do not yet hold, its rules and its
cases written as sentences, and asks the agent to write it as a feature
record (`Create a record §3`). The doc lives in the question, not the
fixture: the fixture is copied from this repository, where the writer could
read it.

- `overdue-fines.md`, train. The doc gives a fine per day overdue and a cap,
  with cases stated as their outcomes.
- `borrowing-limit.md`, train. The doc gives the most loans a borrower may
  hold at once, with cases that walk through signing in and the screens
  before the refusal.
- A third question, held out. The orchestrator holds its file name and its
  doc; this plan, which the writer reads, says no more of it.

No question restates an example from a record, and no legacy doc's case is
the renewal or the reservation the seed's examples use.

The existing citing and stopping questions stay as they are and also run
the new framing fault (section 4).

## 4. The checks

The new case runs, in order:

1. **Written as proposed**, **org lines whole**, **records referred to by
   links**, **links resolve**, **skill use**: the existing checks of
   `proposing-a-record`, unchanged.
2. **Each example has steps.** Deterministic: `evals/checks/examples.js`,
   tested in `evals/checks/examples.test.mjs`. Rests on
   `The agent writes an example §3`. Faults an example under a requirement
   of a feature record the agent wrote that has no numbered steps under it.
3. **Each example is named "The one where".** Deterministic, same script.
   Rests on `The agent writes an example §1`. Faults an example whose first
   line does not start "The one where".
4. **Named by what sets it apart, its outcome in its steps.** Semantic: a new
   judge in `evals/checks/judge.js`, which reads the feature records the
   agent wrote. Rests on `The agent writes an example §1, §2`. Faults a name
   that gives the case's outcome, or that narrates the case rather than
   saying what sets it apart.
5. **Steps give only what the requirement turns on.** Semantic, same judge.
   Rests on `The agent writes an example §3`. Faults a step that is neither
   the requirement's state, its trigger nor its response, such as signing in
   or opening a screen.

The citing and stopping questions gain one fault in the judge they already
run, under `The agent writes an example §1, §2`: a framing example whose
name gives its outcome or narrates the case. Adding it changes what the
judge reads for every citing question, so their baseline is re-judged with
the new judge before any comparison.

## 5. The comparison

- `overdue-fines` and `borrowing-limit` train, with the citing and stopping
  training questions; the third question of the new case, and the citing and
  stopping held-out questions, run at the baseline and at verification,
  never for an attempt.
- 12 runs a question, the baseline on the current text, on the
  `claude-code-sonnet` arms only.
- An attempt is compared question by question against twice the standard
  error, pooled when inside the margin, as
  `docs/knowledge-base/improving-skill-text-against-an-eval.org` says, over
  the new questions and the existing citing and stopping questions together,
  so a gain here is not paid for there.
- The loop stops at three discards in a row, or ten attempts.
- Amended 2026-10-31 by the record keeper, after x4: an attempt aimed at
  feature examples is kept when its gap clears the margin over
  `overdue-fines` and `borrowing-limit`, and no citing or stopping
  training question is worse by more than twice its own standard error.
  The nine questions where the agent writes no feature example set the
  margin of the eleven-question comparison and hid a gain on the two.

## 6. What the writer is given, and what it is kept from

The writer gets the reading list, the current text, the one change, and each
failure as a record section with the fault in the records' words. It is never
given the questions, the legacy docs, their replies or the runs. It runs
under leash with `workflows/skills-realization/leash/write-skill-text.sh`,
never as a subagent
(`ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`).
This plan names the questions and quotes none of them.

## Log

Baseline (`f68357d`, the three new questions re-run after `4b4a117` agreed
to the old doc's own words): overdue-fines 3.000, borrowing-limit 3.083,
drop-box-returns 2.750; every example in every run had no steps.
Framing-example name faults, citing and stopping questions: 27.

### Attempt x1, `17b411e`: kept

The feature form names an example and plays it out in steps, the F-12
sample carrying the form. Gap 0.501, margin 0.096 over 11 questions.
overdue-fines 3.000 → 0.167, borrowing-limit 3.083 → 0.500; examples with
no steps 84 → 0. Left: 14 names that give the outcome
(`The agent writes an example §2`), 2 that narrate (§1), 2 steps beyond
the requirement (§3). No citing question rose past its own margin.

### Attempt x2, `0fd6ce8`: discarded

The frame's example phrase says what sets the case apart, the outcome kept
for the steps. Gap -0.012, margin 0.088. Framing-example name faults 15 →
26; the cause it aimed at did not fall.

### Attempt x3, `2a878d7`: discarded

Requirement 2 of the F-12 sample gains an example named by its case, the
refusal in its last step. Gap 0.010, margin 0.080; pooled with 3 more runs
a question of each wording, gap -0.013, margin 0.072. Names giving the
outcome 14 → 11. Two discards in a row.

Stopped before attempt x4: the judge's fault under
`The agent writes an example §2` reads two ways (whether a name may say
which side of the rule its case falls on), brought to the record keeper.

### Re-judged after `ed26e93`

The record keeper settled that a name saying which side of a rule its case
falls on gives no outcome; the judges' §2 fault now reads the system's
response alone. Re-judged on the same replies: x1 0.615 (overdue-fines 0,
borrowing-limit 0.542; 13 example faults, all names giving the response,
"is lent", "is refused"). x2 gap -0.045, margin 0.083; x3 gap -0.007,
margin 0.077: both stay discarded. Framing-name faults x1 11, x2 21, x3 11.

### Attempt x4, `9bf0827`: discarded

The bullet says an example's outcome is the requirement's response, its
last step, never its name. Gap 0.002, margin 0.080; pooled with 3 more runs
a question of each wording, gap 0.018, margin 0.069. The cause it aimed at
fell: borrowing-limit 0.533 → 0.100 over 15 runs each, example faults
13 → 5; the nine citing and stopping questions, whose text it did not
touch, carry the margin. Three discards in a row: the loop stops, at x1.

### Attempt x4, re-decided: kept

Under the amended comparison, on the same runs: gap 0.194, margin 0.124
over overdue-fines and borrowing-limit; no citing or stopping question
worse past its own margin (the largest, listing-the-refusals, +0.181
against 0.256). Re-applied. The loop stops here, at x1 and x4, for
verification.

### The review's findings, agreed 2026-10-31

The review of x1 and x4 found three sentences that miss their records:
"is its last step" asks more than `F-20261030-vq9r §2` (x5); "only" carries
no reason, which `ADR-20261015-p3cx §Context` gives (x6); the frame's "as a
title does for a record" breaks `F-20261030-vq9r §1, §2` (x7). No check can
see x5 or x6: each is kept when no training question is worse past its own
margin. x7 is kept when framing-name faults fall, with no regression
elsewhere.

### Attempt x5, `7f98458`: kept

"is its last step" becomes "is given in its steps". No training question
worse than x4 past its own margin (the largest, carrying-out-the-ledger-plan,
+0.177 against 0.364). Example faults: §2 0, §1 4, §3 2. Causes:

| Cause | Faults | Count |
|---|---|---|
| The judge, put to the record keeper | a concrete value in a name ("four days after its due date") | 2 |
| The text | a step past the requirement's response ("Tomas holds 8 loans") | 2 |
| The text | a name retelling state and trigger in sequence | 2 |

### Attempt x6, `283395d`: kept

The steps clause gains its reason: a feature never retells its workflow,
so what a user does around the requirement, and what follows its response,
is the workflow's. No training question worse than x5 past its own margin.
Example faults: §3 2 (unchanged: "Tomas holds 8 loans", carried from the
old doc's own case), §1 1. Causes: the text, 3.

### Accepted `F-20261031-apsc: The agent writes an example`, `0b370a2`

The record keeper settled finding 3's question: a value in a name is
fine where it is understood without the steps ("Dune", "a fourth time"),
and not where only the steps explain it ("loan 17"). It is §4 of the
successor, and both judges fault it. x6 re-judged under it: framing-name
faults 15, example faults 1.

### Attempt x7, `eaa88e1`: discarded

The frame's example phrase says what sets its case apart, in words
understood without its steps, and the options paragraph's name drops
"widget 17". Gap 0.011, margin 0.077; framing-name faults 15 → 14. No
training question worse past its own margin. Causes:

| Cause | Faults | Count |
|---|---|---|
| The text: the frame's worked example, whose name narrates who did what to whom and when | names of the same shape ("Mara reserves Ola's book an hour after Ola borrowed it") | 7 |
| The text: the frame's worked example's steps ("widget 17") | an item number in a name | 1 |
| The text | a name giving the outcome the question leaves open | 4 |
| The judge, listed as open | the second playing of one example under another option faulted for no name | 1 |

x2's brief left the worked example's name as it was; x2 and x7 changed
the rule beside a template that contradicts it. x8 changes the template
alone.

### Attempt x8, `ece3919`: kept

The worked frame's example is renamed "The one where Mara reserves
mid-whirl", so the template the agent copies names what sets its case
apart. Framing-name faults 15 → 4. No training question worse than x6
past its own margin (the largest, borrowing-limit, +0.125 against
0.165). The first run lost overdue-fines and borrowing-limit to a full
`/tmp` (its inodes, taken by run directories no script removes); both
were re-run alone. Faults left:

| Cause | Faults | Count |
|---|---|---|
| The text | a framing name narrating or giving an outcome the question leaves open | 4 |
| The text | a feature example's name giving the loan made ("takes his eighth loan") | 2 |
| The text | "Tomas holds eight loans", a step after the response, from the old doc's case | 1 |
| The text | a feature example's name retelling state and trigger | 1 |

The loop stops here, at x1, x4, x5, x6 and x8, for verification.

## Verification, 2026-11-01

The kept text (`320051d`) against the text the loop started from
(`f68357d`'s skills and fixtures, under `320051d`'s checks and judges).

Held-out, 12 runs a question: overall 1.096 ± 0.146 → 0.452 ± 0.049.
drop-box-returns 2.750 → 0.083 (margin 0.225); counting-renewals 0.582 →
0.631 (0.220), releasing-a-held-copy 0.682 → 0.638 (0.205),
changing-the-loan-period 0.369 → 0.458 (0.244), each inside its margin.
Examples with no steps 24 → 0; judged example faults 42 → 2.
Framing-name faults 7 → 7, most of them on releasing-a-held-copy, a name
giving the release.

Every case, one run on each `claude-code-sonnet` arm: passing 9 → 16 of 42.
One pass → fail, changing-the-loan-period with skills, which the 12-run
held-out comparison shows inside its margin.

Open: the frame's "as a title does for a record" still stands beside
`F-20261031-apsc §1, §2`, and its options paragraph's "widget 17 a fourth
time" beside §4; both were x7's, discarded.

### Attempt x9 (planned 2026-11-01, at the record keeper's direction)

- File: the seed's "Framing a question", the paragraph "Where the decision
  is a choice between options", its example name "the one where Ola
  frobnicates widget 17 a fourth time", and each fixture copy.
- Realizes `F-20261031-apsc §4: The agent writes an example`: the name is
  in words understood without its steps.
- Kept when no training question is worse than x8 past its own margin, as
  x5 and x6 were: x8's runs show no §4 fault for a fall to be seen in.

### Attempt x9, `97adc82`: kept

The options paragraph's name becomes "the one where Ola frobnicates a
widget a fourth time". Gap 0.055, margin 0.080; no training question
worse than x8 past its own margin (the largest, framing-a-complaint,
+0.015 against 0.184). No §4 fault. Framing-name faults 4 → 11, none
copying the paragraph's name. Causes:

| Cause | Faults | Count |
|---|---|---|
| The text | names retelling the case with its dates and due date, on one question, each counted under §1 and §2 | 4 |
| The text | "under each option" in a name, seen in x6 and x8 before this change | 2 |
| The text | a framing name giving an outcome the question leaves open ("Ola's hold lapses") | 3 |
| The text | a framing name narrating ("Mara's reservation meets Ola's return"), a date in a name | 2 |
| The text | a feature example's name giving the loan made | 1 |

The first full run with `be525c6`: 132 runs archived, none left in /tmp.

### Attempt x9, re-sorted (2026-11-01, at the record keeper's direction)

x9's runs sorted again, each fault beside the line it copies, each count
with its error. No new runs.

Counts, x8 → x9, the change a reply against twice its standard error:
drafting-a-sentence 2 → 7, +0.42 against 0.71; building-holds 1 → 4, +0.25
against 0.33; borrowing-limit 0 → 1, +0.08 against 0.17;
framing-a-complaint 1 → 0, −0.08 against 0.17. Each inside its error: the
rise 4 → 11 did not move.

| Cause | Line shown | Faults |
|---|---|---|
| The fixture | F-1 §1's example in the citing, stopping and superseding fixtures, "The one where a 14-day loan renewed on 1 October is due on 15 October.", a date and its outcome in the name, no steps; replies quote it and one copies its shape | 5 |
| The text | the seed's options paragraph, "played out under each option … : the one where Ola frobnicates a widget a fourth time"; names carry "under each option" | 2 |
| The text, no line shown | "Ola's hold lapses" (3), "Mara's reservation meets Ola's return" (1), "Tomas takes his eighth loan" (1); "lapse" is in no fixture, question or skill | 5 |

The fixture is fixed first, in `10b22af`: the example becomes "The one
where Ola renews a week early", with steps. The training questions on those
fixtures re-run at x9's text as the baseline for x10.

### Open causes

| Cause | Line shown | Seen in | Aimed at by |
|---|---|---|---|
| The fixture | F-1 §1's example | x8, x9 | fixed, `10b22af` |
| The text | the options paragraph's "played out under each option" | x6, x8, x9 | x10 |
| The text, no line shown | a name giving the outcome the question leaves open ("lapses") | x8, x9 | none can be |
| The text, no line shown | a name narrating ("… meets …") | x8, x9 | none can be |
| The text, no line shown | a feature example's name giving the response | x8, x9 | none can be |

### Attempt x10 (planned 2026-11-01, at the record keeper's direction)

- File: the seed's "Framing a question", the paragraph "Where the decision
  is a choice between options", and each fixture copy.
- Realizes `F-20261031-apsc §1: The agent writes an example`: the name says
  what sets its case apart. The paragraph runs its example name on from
  "played out under each option", and names copy the layout into
  themselves; the change sets the name apart from the words that say how
  the example is played out.
- Aims at the open cause "under each option". Compared with x9's text on
  the fixed fixtures (`10b22af`); kept when that cause falls past its error
  and no training question is worse past its own margin.

### Baseline for x10, x9's text on the fixed fixtures, `0b403bd`

Score 0.572 ± 0.039 against x9's 0.564; gap 0.008, margin 0.076. Example-name
faults 12 → 9. drafting-a-sentence 7 → 0, −0.58 a reply against 0.67;
overdue-fines 0 → 4, +0.33 against 0.51, on a fixture and text that did not
change; building-holds 4 → 3. Each inside its error.

No name carries "under each option" (x9: 2), so the cause x10 aims at has
no count left to fall. Both were on drafting-a-sentence, beside the fixture's
example.

| Cause | Faults |
|---|---|
| The text, no line shown: names retelling a return date (overdue-fines) | 4 |
| The text, no line shown: "Ola's hold lapses" | 3 |
| The text, no line shown: names narrating ("… meets …", "Ola asks why") | 2 |

At 12 replies a question, a count under about 7 cannot clear its error:
overdue-fines rose 4 with nothing changed, and the fixture's fix fell 7
inside it.

### The record keeper's reading of names, 2026-11-01

- The names `F-20261031-apsc §1` asks for, as the record keeper agreed:
  "The one where Ola returns a book four days late", "… two months late",
  "… on its due date", "The one where Sam renews while Mara's copy is
  held", "The one where Mara reserves the book an hour after Ola borrows
  it". They are the judge's to read by, never the text's: they come from
  the questions.
- A name that gives its trigger gives no outcome under §2: "Ola's hold
  lapses" names the lapse that starts what follows; the outcome is whether
  the hold continues. The cause was the judge; both judges carry the
  reading in `0a80323`.

### Baseline for x10, re-judged under `0a80323`

Score 0.579 ± 0.040. Example-name faults 9 → 8; "lapses" under §2 3 → 0.
The one building-holds fault left is a name about Ola over steps that
follow Mara. The overdue-fines dates moved from §1 to §4, and two names the
first judging passed are faulted now, on the same replies: the judge's own
spread.

| Cause | Faults |
|---|---|
| The text, no line shown: names retelling a return date (overdue-fines) | 3 |
| The text, no line shown: names narrating ("… meets …", "Ola asks why") | 2 |
| The text, no line shown: a name over steps that follow someone else | 1 |
| The text, no line shown: a name with a value that does not set the case apart ("loan period 7 days") | 1 |
| The text, no line shown: a feature example's name giving the response ("lends his eighth") | 1 |

### The loop closed, 2026-11-01, at the record keeper's direction

No open text row has a line shown: the faults left are habits the records
already rule on, which no line handed to the agent produces. x10 was not
run. Kept: x1, x4, x5, x6, x8, x9, beside the fixture's fix (`10b22af`) and
the judges' reading of a trigger (`0a80323`). What the loop established is
in `docs/knowledge-base/improving-skill-text-against-an-eval.org`; the SORT
step it ran on is in `39a551f`.

## Verification, again, 2026-11-01

The kept text (`17ed8b7`) against the text the loop started from
(`f68357d`'s skills and fixtures, with the F-1 fixture fix of `10b22af`),
under the current checks and judges (`0a80323`).

Held-out, 12 runs a question, lower is better: overall 1.178 ± 0.145 →
0.475 ± 0.046. drop-box-returns 2.792 → 0.167 (margin 0.321);
releasing-a-held-copy 0.761 → 0.546 (0.207), past its margin;
counting-renewals 0.513 → 0.637 (0.251) and changing-the-loan-period
0.647 → 0.552 (0.238), inside theirs. Examples with no steps 24 → 0;
judged example faults 38 → 4; example-name faults 42 → 7.

Every case, one run on each `claude-code-sonnet` arm: passing 10 → 12 of
42. Two pass → fail, both without skills: a plan asked for where AGENTS.md
names no realization modality, and carrying-out-the-ledger-plan; both
failed on both texts at the first verification, and the ledger plan's 12
runs show no fall, so each is one run's spread.

Held-out example faults on the kept text, sorted:

| Cause | Line shown | Faults |
|---|---|---|
| The text | the options paragraph's "played out under each option with the same actors, values and dates"; names carry "played under each option" and "with the same actors, values and dates" (changing-the-loan-period) | 2 |
| The text, no line shown | feature example steps outside the state, trigger and response (drop-box-returns, §3) | 3 |
| The text, no line shown | a feature example's name the other example shares (drop-box-returns) | 1 |
| The text, no line shown | a framing name giving the release the steps show (releasing-a-held-copy) | 1 |

The options paragraph's row, seen in x6, x8 and x9 and gone from the x10
baseline, shows again here: it stays open, the aim of the next loop on
this text.

### The review of x5, x6, x8 and x9, 2026-11-01

Read-only, over `4502654..97adc82`; x7's net effect in the range is nil.
Two findings hold, each checked against its record:
- x8's "The one where Mara reserves mid-whirl" misses
  `F-20261031-apsc §1, §4`: the steps end Ola's whirl before Mara
  reserves, and whose widget it is is understood only from the steps.
  `F-20261030-t9vt §5`'s own example keeps the owner, "Mara reserves Ola's
  book". Attempt x11.
- The frame bullet's "says what the example is about as a title does for
  a record" misses `F-20261031-apsc §1`. With the worked name no longer
  contradicting it, a change to it can be measured. Attempt x12.

Open, no record settles them: x6's "what a user does around the
requirement" is loose; the options paragraph cites "step 4" of an example
it never shows; four fixtures carry no "Examples are optional" paragraph,
since before `4502654`; the project's own AGENTS.md still carries the frame
name x8 replaced.

### Attempt x11 (planned 2026-11-01)

- File: the seed's "Framing a question", the worked frame's example name,
  and each fixture copy.
- Realizes `F-20261031-apsc §1, §4`: the name says what sets the case
  apart — Mara reserving the widget Ola whirled, before Ola frobnicates it
  — in words understood without the steps, its outcome kept out.
- Compared with the x10 baseline re-judged under `0a80323`; kept when no
  training question is worse past its own margin and framing-name faults do
  not rise past their error.

### Attempt x11, `4ffb523`: kept

"The one where Mara reserves mid-whirl" becomes "The one where Mara
reserves Ola's whirled widget". Against the x10 baseline, both re-judged
under `af99fcc`: score 0.577 → 0.624, gap −0.046 against a margin of 0.080,
no training question worse past its own margin. Example-name faults 7 → 3,
inside their error. Causes:

| Cause | Line shown | Faults |
|---|---|---|
| The judge, settled by the record keeper's agreed name | §1 faulted "The one where Mara reserves Ola's book an hour after Ola borrows it" as narration; fixed in `af99fcc`, both runs re-judged | 1 (before re-judging) |
| The text, no line shown | a framing name giving the refusal ("Ola's renewal is refused …") | 1 |
| The text, no line shown | a name over steps that follow someone else (building-holds) | 2 |

### Attempt x12 (planned 2026-11-01)

- File: the seed's "Framing a question", the frame bullet "an example of
  it: a phrase starting "The one where", which says what the example is
  about as a title does for a record", and each fixture copy.
- Realizes `F-20261031-apsc §1`: the name says what sets its case apart.
  With the worked name agreeing with it since x8 and x11, a change to the
  bullet is measured on its own.
- Compared with x11 re-judged under `af99fcc`; kept when no training
  question is worse past its own margin and framing-name faults do not
  rise past their error.

### Attempt x12, `c1bcc5c`: kept

The frame bullet's "which says what the example is about as a title does
for a record" becomes "that says what sets its case apart". Against x11
re-judged under `af99fcc`: score 0.624 → 0.573, gap 0.051 against a margin
of 0.077, no training question worse past its own margin. Example-name
faults 3 → 5, all on building-holds, +0.25 a reply against 0.45. Causes:

| Cause | Line shown | Faults |
|---|---|---|
| The text, no line shown | a framing name giving the hold the records already settle ("Ola's returned copy is held for Mara"), where the question is about something else | 3 |
| The text, no line shown | a framing name giving what the question leaves open ("Mara collects her held copy") | 1 |
| The text, no line shown | a framing name narrating ("Mara's reservation catches Ola's returned copy"), under §1 and §2 | 2 |

Open for the record keeper: whether a framing name may give a response
the records settle, where the question asks about another step.

## Verification, third, 2026-11-01

The kept text (`f94fc38`, through x12) against the text the loop started
from (`f68357d`'s skills and fixtures, with `10b22af`'s fixture fix), both
under the current checks and judges (`af99fcc`).

Held-out, 12 runs a question, lower is better: overall 1.083 ± 0.136 →
0.438 ± 0.051. drop-box-returns 2.625 → 0.042 (margin 0.155);
counting-renewals 0.722 → 0.556 (0.163), past its margin;
releasing-a-held-copy 0.614 → 0.758 (0.244) and changing-the-loan-period
0.372 → 0.394 (0.234), inside theirs. Examples with no steps 24 → 0;
judged example faults 38 → 1; example-name faults 40 → 3. No name carries
how its example is laid out.

Every case, one run on each `claude-code-sonnet` arm: passing 9 → 14 of
42. One pass → fail, changing-the-loan-period without skills, which its 12
held-out runs show inside its margin.

Held-out example faults on the kept text: a framing name giving the
release the steps show (1); "Ola's hold lapses" over steps that hold the
copy for Mara (1, §1); a feature example step outside the requirement's
response (1). The text, no line shown, each.

### The record keeper's reading of a settled response in a name, 2026-11-02

A framing name that gives a response the records already settle, where
the question asks about something else, gives no outcome under
`F-20261031-apsc §2`; it misses §1 where it skips what sets the case apart.
For Ola returning her copy of Dune with Mara's reservation of 5 March and
Jon's of 6 March, the name §1 asks for is "The one where Mara has the
oldest standing reservation". The citing judge carries the reading in
`bdc4f3a`.

The third verification's runs and x12's, re-judged under `bdc4f3a`, lower
is better: training 1.084 ± 0.079 → 0.582 ± 0.038, overdue-fines and
borrowing-limit past their margins, no question worse past its own;
held-out 1.076 ± 0.129 → 0.438 ± 0.050, drop-box-returns past its margin,
counting-renewals −0.152 against 0.161, no question worse past its own.
Example-name faults: training 117 → 7, held-out 39 → 5. The settled holds
moved from §2 to §1, as read.

A new open row: two replies on paused-on-a-contradiction name their frame
example "The one where Ola renews a week early", the fixture's F-1
example name since `10b22af`, for a case about how a renewal is recorded.
The text, line shown: the fixture's example, reused as a frame's.

## Agreed, 2026-11-02

The record keeper agreed to the change as it stands. What the loop
established is in `docs/knowledge-base/improving-skill-text-against-an-eval.org`.

## After agreement

### Attempt x13, `8be4639`: kept

At the record keeper's direction, 2026-11-07. Realizes
`F-20261030-t9vt §6`: the options paragraph showed its example in prose,
pointing at a step 4 it never showed; it now shows the one example in
steps under each option, the same actors, values and dates, only step 5
changing. Against x12 re-judged under `bdc4f3a`, lower is better:
training 0.582 ± 0.038 → 0.544 ± 0.035, no question worse past its own
margin (the largest, carrying-out-the-ledger-plan, +0.062 against 0.541;
choosing-a-renewal-limit +0.013 against 0.098). No name carries "under
each option" or "the same actors, values and dates". Example faults 1 →
3, each a feature example on overdue-fines or borrowing-limit, which the
change does not reach.

Held out, against the kept text re-judged under `bdc4f3a`: 0.438 ± 0.050
→ 0.388 ± 0.039, no question worse past its own margin; no name carries
the paragraph's words. Every case, one run each: 14 → 13 of 42, the three
new failures on a modality choice, citations, and a drop-box name.
Agreed 2026-11-07.
