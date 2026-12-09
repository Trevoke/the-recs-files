# What makes a good component, as a checklist, and the four records of the split measured against it

The record keeper asked how interface designers judge a component and where
one component ends and the next begins, to guide how this project's style
guide records are organised. The findings are five knowledge base entries,
which quote the sources:

- [KB-admit] `docs/knowledge-base/design-systems-admit-a-component-that-many-teams-need-and-nothing-in-the-system-already-gives-and-publish-it-once-it-reuses-what-exists-and-serves-a-range-of-cases.org`
- [KB-border] `docs/knowledge-base/a-components-border-encloses-one-concern-and-martins-one-reason-to-change-means-one-group-of-people-who-ask-for-its-changes.org`
- [KB-variant] `docs/knowledge-base/a-variant-changes-how-a-component-meets-the-same-need-and-a-change-to-most-of-it-or-to-its-need-makes-a-new-component.org`
- [KB-compose] `docs/knowledge-base/a-larger-component-is-built-from-smaller-ones-by-naming-them-and-a-copy-of-a-component-stops-following-it.org`
- [KB-hasty] `docs/knowledge-base/writers-on-components-warn-against-sharing-a-component-before-its-cases-are-known-and-read-a-growing-list-of-parameters-and-conditions-as-the-wrong-abstraction.org`

This file applies them. It writes no new term: the names of the criteria
below are the sources' own words (GOV.UK's "useful", "unique", "consistent",
"versatile", "usable"), given to keep them apart, and none is proposed for
the ubiquitous language. The four records measured are the candidate texts in
`sg-split-texts.md`, cited by their handles there: `?sg-card`,
`?sg-candidate`, `?sg-reference`, `?sg-quote`.

Read with `./recs-db show`, before this file refers to them: `SG-1`, `SG-2`,
`SG-3`, `BR-66`, `BR-85`, `ADR-126`, `ADR-89`, `IO-74`, `UI-39` to `UI-44`;
and `cited-by` for `SG-1`, `SG-2`, `SG-3`.

The records it rests on:

- `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
- `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
- `BR-66: A record has edges only to its own category and the categories its category points to`
  - a style guide record has edges only to records of its own category and to terms; a user interface record has edges to style guide records
- `BR-85: A record cites another record rather than restate it`
- `ADR-126 §Decision: Make each change to the system in one record, and find what it affects through the graph`
  - §Decision: "We will state each truth in one record, make a change to it in that record, and find what the change affects by following edges."
- `UI-41: The reply that tells the record keeper why a write rule refused a change`
- `UI-42: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`
- `UI-43: The reply that shows a proposal`
- `UI-44: The reply that brings the record keeper a question`

---

## 1. The checklist

Each criterion is a question about one component, with the sources that set
it. "Pass" means the component answers yes.

1. **Useful to many.** Is it needed in more than one place, with evidence
   that it is used there? GOV.UK: "useful for many teams or services";
   Carbon: "useful to many teams"; Paragon: "it's not enough to have one use
   case". [KB-admit]
2. **Unique.** Does it replicate nothing the system already holds, and, where
   it overlaps something, replace it? GOV.UK: "It does not replicate
   something already in the Design System"; USWDS: "How is this different
   from existing USWDS components?" [KB-admit]
3. **Stated in one sentence, one concern.** Can it be said in one sentence,
   and does it do one thing? USWDS: "Describe the component in one
   sentence"; React: "a component should ideally only be concerned with one
   thing"; Frost: "do one thing and do it well". [KB-admit, KB-border]
4. **One reason to change.** Do all its parts change for the same reason, and
   does nothing outside it change for that reason? Martin: "Gather together
   the things that change for the same reasons. Separate those things that
   change for different reasons." Martin's reason is a person or group who
   asks for changes; Parnas's, as Martin quotes him, is "design decisions
   which are likely to change", one hidden in each module. [KB-border]
5. **One user need.** Does it meet one need, the one it was made for? GOV.UK
   forks a component that "does not meet the original user need".
   [KB-border, KB-variant]
6. **Independent.** Does it work wherever it is placed, and is it named for
   what it is, not how it looks? BEM's block, OOCSS's object, Frost's
   "content-agnostic, and context-agnostic". [KB-border]
7. **Parts that cannot stand alone stay inside.** Is each part that nothing
   else uses kept inside it, and each part used elsewhere a component of its
   own? BEM: "Create an element: If a section of code can't be used
   separately without the parent entity"; Curtis's subcomponent, "intended
   for use only within a specific parent component or context". [KB-border,
   KB-variant]
8. **Variants keep the need.** Does each variant change look, behaviour or
   state for the same need, and is a change to most of it, its structure or
   its need made a new component instead? GOV.UK's three tests for a
   modifier; BEM: "not replace it"; Paragon: "create a variant based on
   behavior". [KB-variant]
9. **Few options.** Does it keep at its top level only what is its identity,
   with no option added for one case and no condition choosing between
   options? Curtis: "Esoteric props start to conflict and grow into a
   ridiculously long list"; "Make the very common configurable. Make the
   uncommon composable." Metz: "If you find yourself passing parameters and
   adding conditional paths through shared code, the abstraction is
   incorrect." [KB-variant, KB-hasty]
10. **Its cases known.** Was it shared once its cases were known, not before?
    Dodds: "until you feel pretty confident that you know the use cases";
    Frost: a recipe moves into the system once "widely used or needed".
    [KB-hasty]
11. **Consistent: composes by naming, never by copying.** Does it name each
    component it is built from, add only its own part, and follow the style
    guide itself? GOV.UK: "It reuses existing styles and components";
    Frost's recipe: "All of those components are coming from the design
    system"; GOV.UK on a fork: "you will not receive any future updates from
    the original component". [KB-admit, KB-compose]
12. **Usable.** Has it been shown to work with the people who use it? GOV.UK:
    "tested in user research". In this project the skill text is checked by
    the evals under `evals/`; no eval was run for this file, so this
    criterion is not measured below.

What the sources do not give: a size for a component, or a count of uses
that makes one. Published style guide entries run 15 to 80 words before their
examples (the knowledge base entry on style guide entries), but no component
criterion sets a length; Dodds calls a count of uses "dogmatic".

One reading matters for the record keeper's instinct. Martin's test asks who
requests a change, and in this project every request comes from one record
keeper, so the people test alone cannot tell two style guide records apart.
Parnas's form and Martin's second wording still can: one decision likely to
change, held in one record; gather what changes together, separate what
changes apart. `ADR-126 §Decision: Make each change to the system in one record, and find what it affects through the graph`
says the same of a truth: "state each truth in one record". The record
keeper's ruling of 2026-12-08, that a section becomes a record of its own
"only when something besides that component cites it", is criterion 7 with
criterion 1's evidence: BEM makes a block of what "might be reused"; the
ruling waits until it is cited, as GOV.UK, Frost and Dodds wait for use.

---

## 2. The four records against the checklist

The table gives the verdict; the notes under it give the reasons and, for
each failure or unclear point, what it would suggest changing.

| # | Criterion | `?sg-card` | `?sg-candidate` | `?sg-reference` | `?sg-quote` |
|---|---|---|---|---|---|
| 1 | Useful to many | unclear: one citer | pass: three citers | unclear: one citer, every reply follows it | pass: three citers |
| 2 | Unique | pass | pass | unclear: `UI-41` decides its fourth item otherwise | unclear: `UI-43` keeps a quote rule of its own |
| 3 | One sentence, one concern | pass | pass | pass, four items | pass |
| 4 | One reason to change | pass | pass | fails on its fourth item | pass |
| 5 | One user need | pass | pass | pass | pass |
| 6 | Independent | pass | pass | pass | pass |
| 7 | Parts stay inside | pass | pass | pass | pass |
| 8 | Variants keep the need | pass | n/a | pass | n/a |
| 9 | Few options | pass | pass | pass | pass |
| 10 | Its cases known | pass | pass | pass | pass |
| 11 | Composes by naming | pass | pass | pass | pass |

### `?sg-card`: A question card plays out one named case of the rule as its name, a Rule line, Given, When and Then, in that order (candidate)

- **1, useful to many: unclear.** One record cites it after the split, as one
  cites `SG-1` now (`cited-by SG-1`: `UI-44: The reply that brings the record keeper a question`).
  The business rule examples also open "The one where", but
  `sg-split-texts.md` records the record keeper's ruling that they follow
  example mapping and state their own naming, so they are not citers. By
  GOV.UK's and Paragon's test, a component with one consumer is not yet
  shown useful to many; by Frost's, it is a part that lives where it is used.
  What it would suggest: either the record keeper holds that a style guide
  record may have one citer when its form changes apart from the reply that
  shows it (the card's form changes when the way the record keeper decides
  from an example changes; the reply's order changes when the question's
  layers change), or the card's text moves into `UI-44`. The first keeps the
  card where a second reply could cite it; the second is what criterion 1
  alone would give.
- **2, unique: pass.** It replicates no standing style guide record. Its
  overlap with the business rule examples (`IO-74: A business rule's text opens with its rule and numbers its examples`,
  whose example names its case "The one where Ola proposes a term in no
  bounded context") is ruled a different reason to exist.
- **3, 5: pass.** One sentence; one need: the example the record keeper
  decides from.
- **4, one reason to change: pass.** Its parts (the name, the Rule line,
  Given, When and Then, the options) change together when the card changes.
  The part most likely to change apart is the options form, "(a) … | (b) …",
  since `UI-44` points its question at it ("Question: at the Then, [the
  question]?"); that is an edge from the reply to the card, which changes
  with it, not a second reason inside the card.
- **7, parts stay inside: pass.** The name and the options are cited by
  nothing else, so they stay in the card, as the ruling and BEM's element
  both give.
- **8, variants: pass.** The card with options and the card without are one
  component in two variants, for the same need; the record shows both under
  "Recommended" and does not make two records.
- **9, few options: pass.** One variant (options or none). It is long, 208
  words before its examples and six "Not recommended" cards, but no
  component criterion sets a length.
- **11, composes by naming: pass.** It cites `?sg-candidate` for the mark on
  the Rule line rather than restating it, as
  `BR-85: A record cites another record rather than restate it` gives, and
  drops the clause that restated
  `ADR-89 §Decision: The agent speaks in the ubiquitous language`, to which
  a style guide record has no edge.

### `?sg-candidate`: A rule, a title or a word not yet agreed is marked "(candidate)" after it (candidate)

- **1, useful to many: pass.** Three records cite it after the split:
  `?sg-card`, `UI-43: The reply that shows a proposal` and `UI-44`. It is
  the strongest case of the four: the mark is restated today in `SG-1`,
  `UI-43` ("marks a [[UL-64][title]] or a word not yet agreed by
  '(candidate)' after it") and `UI-44` ("in its own words, marked
  '(candidate)'").
- **2, unique: pass.** It replaces three restatements with one record.
- **3, 4: pass.** It marks three kinds of thing (a rule no record holds, a
  title, a word), but one concept: not yet agreed. `UI-44`'s own example
  shows it, marking a rule as a title not yet agreed:
  "`EX-8 §1: A loan is renewed at most a set number of times` (candidate)".
  If the record keeper ever wants a rule marked apart from a title, it
  splits; nothing now asks for that.
- **6, 9, 10, 11: pass.** 28 words, no options, no dependency.

### `?sg-reference`: A reply cites a record and each of its sections the first time it refers to them, and after that never by the identifier alone (candidate)

- **1, useful to many: unclear.** In the store, after the split, only `UI-44`
  cites it: `UI-42: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`
  and `UI-43` move their edge to `?sg-quote`. Yet its rule is about every
  reply ("In a reply to the record keeper: the first time the reply refers
  to a record …"), and the other replies that cite `SG-2` refer to records
  by record name or citation, as it gives, while citing only `SG-2`:
  `UI-39: The reply that tells the record keeper a record no longer stands`,
  `UI-40: The reply that tells the record keeper the proposal is already accepted or abandoned`,
  `UI-41: The reply that tells the record keeper why a write rule refused a change`,
  `UI-42` and `UI-43`. The citers in the store and the
  replies that follow the rule differ. What it would suggest: a question for
  the record keeper, whether each UI record whose reply refers to records
  rests on it and so cites it, as `BR-85` gives; or whether a reply-wide
  rule is followed without an edge from each reply. Criterion 1 measured by
  edges reads it as one-citer; measured by use, as the most used of the
  four.
- **2, unique: unclear.** It cites `SG-2` for the form of a citation and
  `?sg-quote` for a quote, and restates neither; but its fourth item and
  `UI-41` both decide how a section of a proposed record is named (below).
- **3, one concern: pass.** How a reply refers to a record, in four items:
  the first reference, the first reference to a section with what it says
  under it, later references, and records not yet in the store.
- **4, one reason to change: fails, on its fourth item.** "where a record
  spoken of is not yet in the records database, refer to its sections by
  what they say, without numbers" changes with how proposed records are
  named before they stand (the handles of a proposal), a decision of the
  proposal flow. If that naming changes, this item changes and the other
  three do not. And `UI-41` already decides it otherwise: it names a section
  of a proposed record "by that handle, the section and the title, as
  `?renew §3: Renew a loan` is written", a number where this item says
  "without numbers". Two records hold the same decision, differently. What
  it would suggest: a question for the record keeper, which form holds; and,
  since `UI-41` needs the decision too, the item becomes a record of its own
  that both cite, as the ruling gives once something besides this record
  needs a section of it.
- **8, variants: pass.** What a cited section says is set under its line in
  one of two variants, a list item or a quote; the quote variant is
  `?sg-quote`, cited.
- **9, 10, 11: pass.**

### `?sg-quote`: A reply quotes a record's own words exactly, in a code block, under the line that refers to them (candidate)

- **1, useful to many: pass.** Three records cite it after the split:
  `?sg-reference`, `UI-42` and `UI-43`. Two of them quote an invalidated
  sentence, not a cited section, so it serves more than `?sg-reference`'s
  list-or-quote variant: Curtis's subcomponent, which stays inside its
  parent, would not fit; it is a component of its own.
- **2, unique: unclear.** `UI-43` keeps a second quote rule for a
  retirement's reason: "then its reason quoted exactly in a code block".
  A retirement's reason is not a record's own words, so `?sg-quote`, scoped
  to "a record's own words", does not cover it, and the two rules say the
  same thing about two kinds of text. What it would suggest: a question for
  the record keeper, whether `?sg-quote`'s scope widens to the words the
  store holds (a record's text, a retirement's reason), so that `UI-43`
  cites it for both, or whether the two stay apart because they change
  apart.
- **3, 4, 5, 6, 9, 10, 11: pass.** One sentence, 32 words; one decision (how
  a record's words are set in a reply); no options; no dependency.

---

## 3. What the measure shows

- `?sg-candidate` and `?sg-quote` pass every criterion measured, each with
  three citers; the one open point is `UI-43`'s quote of a retirement's
  reason.
- `?sg-card` and `?sg-reference` are each cited by one record after the
  split. For the card that is its real use; for `?sg-reference` it is a gap
  between the replies that follow it and the replies that cite it. Both are
  questions for the record keeper, not changes this file makes.
- One failure on boundary: `?sg-reference`'s fourth item, on referring to a
  section of a record not yet in the store, is a second decision, one that
  changes with the proposal flow, and `UI-41` already holds it in another
  form. The other three records each hold one decision, their variants keep
  one need, and each cites rather than copies what another holds.
- `SG-2` is the comparison: cited by `SG-3` and six UI records
  (`UI-39` to `UI-44`), the component every reply uses.

## Sources

The knowledge base entries above, each with its own sources and URLs, read
2026-12-08. The records named, read with `./recs-db show` and
`./recs-db cited-by` the same day.
