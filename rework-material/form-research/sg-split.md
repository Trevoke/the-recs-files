# Splitting `SG-1` and `SG-3`

Read with `./recs-db show`, `cites` and `cited-by`: `SG-1`, `SG-2`, `SG-3`,
`UI-39` to `UI-44`, `UC-104`, `ADR-89`, `ADR-113`, `ADR-126`, `BR-66`,
`BR-85`, `IO-74`, `UL-1`, `UL-65`, `UL-80`; `gap.md` checks A and B; the three
`sg-*.md` research files; AGENTS.md "Citing a record" and "Framing a question".

The records:
- `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
- `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
- `UL-1: Record` (Record management): "A short statement of one truth about a system"
- `BR-85: A record cites another record rather than restate it`
- `ADR-126 §Decision: Make each change to the system in one record, and find what it affects through the graph`
  - §Decision: "We will state each truth in one record, make a change to it in that record, and find what the change affects by following edges."

The test applied, from `sg-tokens-content.md` section 6 and the UI
granularity ruling: rules on one headword stay in one record only where they
cannot change apart. A record that varies another is its own record and cites
the one it varies (`sg-css-patterns.md`, SMACSS and Pattern Lab). Entries run
15 to 80 words before their examples.

## 0. The edges as they stand

`./recs-db cited-by SG-1` gives one record; `cited-by SG-3` gives three.

| Record | Edge | The sentence that holds it |
|---|---|---|
| `UI-44: The reply that brings the record keeper a question` | cites `SG-1` | "then gives the example that illustrates the rule in the situation, as SG-1 gives" |
| `UI-44: The reply that brings the record keeper a question` | cites `SG-3` | "gives each use case ... by the citation of its step or extension, with what that step or extension says under it, as SG-3 gives" |
| `UI-42: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` | cites `SG-3` | "quotes the sentence as SG-3 gives" |
| `UI-43: The reply that shows a proposal` | cites `SG-3` | "each quoted as SG-3 gives" |
| `SG-3` | cites `SG-2` | "Each citation is written as SG-2 gives." |

- `UI-39: The reply that tells the record keeper a record no longer stands`,
  `UI-40: The reply that tells the record keeper the proposal is already accepted or abandoned`
  and `UI-41: The reply that tells the record keeper why a write rule refused a change`
  cite `SG-2` only. They have no edge to `SG-1` or `SG-3`.
- `UC-104: Answer a question the agent raises` has no edge to `SG-1` or
  `SG-3`. It reaches them through `UI-44` (steps 6 to 8 and every
  extension that brings the question). Its interests i3 and i4 are the reasons
  `SG-3` exists:
  - i3: each record referred to by its title; by its identifier alone, one record is impossible to tell from another
  - i4: taken from each citation to the record and every section it carries

SG records have no sections. `show` lists none, and every edge to `SG-1` or
`SG-3` names the whole record, with no §. So a citing record cannot say which
truth of `SG-3` it means. The sentence that holds the edge says which.

## 1. The truths each holds, and who uses each alone

### `SG-1`

1. "Present the example the record keeper decides from as one card, the illustration of the rule in the situation, in this order"
2. Name: "a phrase that starts "The one where" and says what sets its case apart, in words understood without the rest of the card, and never its outcome"
3. "Rule:" line: "the rule the agent takes the case to turn on, in the words the records have for it, or in its own words marked "(candidate)" where no record holds it"
4. "Given", "And": "the state the case starts from, the facts that hold before its When, or the artifact it works on, shown as it stands"
5. "When": "the one thing an actor or the system does"
6. "Then", "And": "the outcome, which nothing else on the card gives"
7. "Give only what the rule turns on, with concrete actors, values and dates."
8. "Where the record keeper chooses between options, put the options in the Given, labelled (a), (b) and on, and play out the Then under each, written "(a) … | (b) …", with the same actors, values and dates, so that only the option and its outcome change."
9. "Write an outcome no record settles as labelled options, never as a bare question mark."
10. "Keep the card clear, compact and complete, in that order."

Who uses a truth alone:
- No record has an edge to one truth of `SG-1` alone. `UI-44` cites the whole card.
- Truth 3's "(candidate)" mark is restated with no edge. `UI-43` says "marks a
  title or a word not yet agreed by '(candidate)' after it". `UI-44` says
  "in its own words, marked '(candidate)'".
- Truth 2's "The one where" opens every business rule example, as `IO-74`
  gives ("example = example-key ". The one where " text"). The business rule
  examples also play out Given, When, Then. No edge joins them to `SG-1`.
  `BR-66` gives a business rule no edge to a style guide record.
- Truth 8 is used whenever `UI-44`'s question asks "at the Then, (a) or (b)?".
  A card with no options exists (one case, one outcome), so truth 8 is not
  used by every card.

What restates another record, or carries nothing:
- "in the words the records have for it" (truth 3) restates
  `ADR-89 §Decision: The agent speaks in the ubiquitous language`.
  - §Decision: "We will have the skills tell the agent to speak in the ubiquitous language: in what it says to the record keeper ..."
  `BR-66` gives a style guide record edges to terms only, so `SG-1` cannot cite
  `ADR-89`. The clause comes out. `UC-104` step 6 already cites `ADR-89` for the whole reply.
- "the illustration of the rule in the situation" (truth 1) repeats the title.
- Truth 9 repeats truth 8. Only "never as a bare question mark" is new.
- Truth 10 states no rule an eval can check (`gap.md`, check B).

### `SG-3`

1. "the first time the reply refers to a record, other than in the words the record keeper used for it, give its citation"
2. "the first time it refers to a section of a record, give that section in a citation"
3. "and set directly under that line, for each section it refers to, either a list item of its own giving § and the section's key, then what that section says, or a quote of that section"
4. "refer again to a record the reply has cited by its citation, its title or a description of it, and to a section it has cited by its citation, its record's title followed by the section, or a description of it; never by the identifier alone"
5. "where a record spoken of is not yet in the records database, refer to its sections by what they say, without numbers"
6. "give a record's own words exactly as the record holds them, set in a code block, under the line that refers to what it quotes"
7. "Each citation is written as SG-2 gives." (the edge to `SG-2`)

The source's item 2 holds two truths. Here they are 2 and 3.

Who uses a truth alone:
- Truth 3 alone: `UI-44`. It gives "with what that step or extension says
  under it, as SG-3 gives". Its line on I/O, UI and data description records
  ("each with what it says under it") uses truth 3 too, with no edge.
- Truth 6 alone: `UI-42` ("quotes the sentence") and `UI-43` ("each quoted").
  Both set a record's sentence in a code block.
- Truths 1, 2, 4 and 5: no record cites them alone. They hold `UC-104` i3
  and i4, through `UI-44`. `UI-39` to `UI-41` give citations in their replies
  but cite only `SG-2`.

`SG-3` restates no other record. It narrows `UL-65: Reference` (Record management); it does not repeat it.

## 2. The proposed split

Titles are candidates. Each is a headline sentence, as the standing titles are.

### From `SG-1`

A. Successor of `SG-1`: "A question card plays out one named case of the rule
   as its name, a Rule line, Given, When and Then, in that order" (candidate)
   - The truth: the example the record keeper decides from is one card. It holds a name, a "Rule:" line, "Given", "When" (one thing an actor or the system does) and "Then" (the outcome nothing else on the card gives), with only what the rule turns on, in concrete actors, values and dates.
   - It holds truths 1, 3 to 7. Truth 1 loses the repeated title. Truth 3 loses the `ADR-89` clause. Truth 10 goes.
   - It cites B for its name and D for "(candidate)".
   - Cited by `UI-44`.

B. "A case's name starts "The one where" and says what sets the case apart,
   never its outcome" (candidate)
   - The truth: a case is named by a phrase that starts "The one where", understood without the rest of the card, that never gives the outcome.
   - It holds truth 2 and `SG-1`'s two "Not recommended" names.
   - It can change apart from A: every "Not recommended" line of `SG-1` is about the name alone.
   - Cited by A.

C. "A question card that offers options labels them in the Given and plays out
   the Then under each" (candidate)
   - The truth: options go in the Given as (a), (b) and on. The Then is written "(a) … | (b) …", with the same actors, values and dates. An outcome no record settles is given as options, never as a bare question mark.
   - It holds truths 8 and 9 as one sentence. It cites A, the card it varies.
   - Cited by `UI-44`, where its question asks "at the Then, (a) or (b)?".

D. "A rule, a title or a word not yet agreed is marked "(candidate)" after it"
   (candidate)
   - The truth: the "(candidate)" mark, stated once.
   - Today it is restated in `SG-1`, `UI-43` and `UI-44`, which goes against `BR-85` and `ADR-126 §Decision`.
   - Cited by A, `UI-43` and `UI-44`.
   - This one is optional: see question 3.

### From `SG-3`

E. Successor of `SG-3`: "A reply cites a record and each of its sections the
   first time it refers to them, and after that never by the identifier alone"
   (candidate)
   - The truth: the first reference, unless it uses the record keeper's own words, gives the citation of the record and its sections. A later reference gives the citation, the title (with the section) or a description. A record not yet in the records database is referred to by what its sections say, without numbers.
   - It holds truths 1, 2, 4 and 5, and the edge to `SG-2` (truth 7). It cites F.
   - These truths cannot change apart. They are one reference, given in full and then short (`gap.md`, check A). Truth 5 is their exception and stays after them.

F. "Under the line that first cites a section, a reply says what each section
   says" (candidate)
   - The truth: for each section cited, a list item gives § and its key and then what the section says, or a quote of the section gives it.
   - It holds truth 3. It cites G for the quote.
   - It can change apart from E. Changing the list item's form touches no rule of reference.
   - Cited by E and `UI-44`.

G. "A reply quotes a record's own words exactly, in a code block, under the
   line that refers to them" (candidate)
   - It holds truth 6. It can change apart: `gap.md` check A shows two UI records use it alone.
   - Cited by F, `UI-42` and `UI-43`.

So `SG-1` becomes three records, or four with D. `SG-3` becomes three. If F
stays inside E, `SG-3` becomes two (question 2).

## 3. The moves

| Standing record | Edge now | Moves to | Section |
|---|---|---|---|
| `UI-44` | cites `SG-1` | A, and a new edge to C | none |
| `UI-44` | cites `SG-3` | F | none |
| `UI-42` | cites `SG-3` | G | none |
| `UI-43` | cites `SG-3` | G | none |
| `SG-3` (to its successor E) | cites `SG-2` | stays with E | none |
| `UI-39`, `UI-40`, `UI-41`, `UC-104` | no edge to `SG-1` or `SG-3` | nothing moves | — |

New edges that end a restatement (`BR-85`):
- `UI-43` and `UI-44` would cite D in place of restating "(candidate)".
- `UI-44`'s line on I/O, UI and data description records would cite F.

SG records have no sections. So each move names a whole record and no §.
The citing sentence picks which new record. Each citing UI record writes the
old title in its text inside double brackets. So the move changes what that
record says, and by `ADR-113: Every change to what an accepted record says supersedes it`
`UI-42`, `UI-43` and `UI-44` each take a successor.

## 4. Questions for the record keeper

1. Does a style guide record hold one truth, as `UL-1` says, even where a design system's component page keeps a family of rules on one page?
2. Is how a section is glossed under its citation (F) a record of its own, or does it stay with the rule of reference (E)?
3. Is the "(candidate)" mark (D) a style guide record that `UI-43`, `UI-44` and the card cite, or does each keep its own words?
4. Is a case's name (B) its own record, given that business rule examples open with "The one where" too and `BR-66` lets no business rule cite it?
5. Does the options card (C) cite the card it varies, and say only what differs?
6. Does `ADR-113` require a successor for `UI-42`, `UI-43` and `UI-44`, or is a move of the edge enough when the cited title in their text changes?
