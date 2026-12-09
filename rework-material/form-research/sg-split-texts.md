# The candidate text of each record in the split of `SG-1` and `SG-3`

`SG-1` and `SG-3` split into four records, by the record keeper's ruling of
2026-12-08: a style guide record is one component with one reason to change,
and a section of it becomes a record of its own only when something besides
that component cites it. The four records below take in the records A to G
proposed in `sg-split.md` section 2: the question card holds A, B and C; the
"(candidate)" mark is D; referring to a record holds E and F; quoting a
record is G. Each is written out in full, and every title is a candidate.
Read with `./recs-db show`: `SG-1`, `SG-2`, `SG-3`, `UI-42`, `UI-43`,
`UI-44`, `BR-85`, `ADR-126`, `ADR-89`, `BR-66`, `UL-1`, and the terms `UL-6`,
`UL-62` to `UL-65`, `UL-74`, `UL-80`; `IO-74`; `cited-by SG-1` and `cited-by SG-3`.

The records it rests on:
- `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
- `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
- `BR-66: A record has edges only to its own category and the categories its category points to`
  - a style guide record has edges only to style guide records and terms; a user interface record has edges to style guide records
- `BR-85: A record cites another record rather than restate it`

How to read the texts:
- A standing record is cited as `[[SG-n][SG-n: Title]]`; a proposed one by its handle alone, `[[?handle]]`.
- A term is cited as `[[UL-n][word]]`.
- Each text is set in a `~~~~` fence, so the ``` of a code block inside an
  example is part of the record's text.
- `…` in `"(a) … | (b) …"` is in `SG-1` as the form of the written Then, not
  a cut in the text.
- Words that come from `SG-1` or `SG-3` are copied verbatim. Where a record
  changes a copied sentence, the change is named under the record.

---

## 1. `?sg-card`: A question card plays out one named case of the rule as its name, a Rule line, Given, When and Then, in that order (candidate)

Supersedes `SG-1`. It holds A, B and C of `sg-split.md`.

Edges:
- uses `UL-6: Record keeper` (Record management): the card is what the record keeper decides from, and the record keeper chooses between its options.
- uses `UL-1: Record` (Record management): "where no record holds it" and "no record settles the outcome".
- cites `?sg-candidate`: the Rule line given in the agent's own words is marked as `?sg-candidate` gives.

The edges A had to B and C had to A are gone with the merge; B had no other
edge, and C's two uses are A's.

Changes from the `SG-1` text it copies:
- "the illustration of the rule in the situation" is dropped.
- The name's line is `SG-1`'s, verbatim.
- The Rule line drops "in the words the [[UL-1][records]] have for it", and
  "or in its own words marked "(candidate)" where no record holds it" becomes
  "or, where no [[UL-1][record]] holds it, that rule in its own words, marked
  as [[?sg-candidate]] gives". The double brackets move from "records" in the
  dropped clause to "record".
- "Where the record keeper chooses between options, put the options in the
  Given" gains ", or no record settles the outcome" after "options".
- "so that only the option and its outcome change." becomes "so that only the
  option and its outcome change; never write the outcome as a bare question
  mark."
- "Write an outcome no record settles as labelled options, never as a bare
  question mark." is dropped; the two changes above hold what it says.
- "Keep the card clear, compact and complete, in that order." is dropped.
- The examples: `SG-1`'s card is the second "Recommended" card, verbatim; the
  first, with no options, is new. `SG-1`'s two "Not recommended" names are
  kept, verbatim; the four "Not recommended" cards are new. The sentence under
  them keeps `SG-1`'s two clauses and adds one for each new card.
- "agent" stays without double brackets, as in `SG-1`. `UL-74: Agent` stands;
  bracketing it would be a change the record keeper directs.

~~~~
A question card plays out one named case of the rule as its name, a Rule line, Given, When and Then, in that order

Present the example the [[UL-6][record keeper]] decides from as one card, in this order:
- its name: a phrase that starts "The one where" and says what sets its case apart, in words understood without the rest of the card, and never its outcome;
- a "Rule:" line: the rule the agent takes the case to turn on, or, where no [[UL-1][record]] holds it, that rule in its own words, marked as [[?sg-candidate]] gives;
- "Given", then "And" for each further fact: the state the case starts from, the facts that hold before its When, or the artifact it works on, shown as it stands;
- "When": the one thing an actor or the system does;
- "Then", then "And" for each further outcome: the outcome, which nothing else on the card gives.

Give only what the rule turns on, with concrete actors, values and dates. Where the record keeper chooses between options, or no record settles the outcome, put the options in the Given, labelled (a), (b) and on, and play out the Then under each, written "(a) … | (b) …", with the same actors, values and dates, so that only the option and its outcome change; never write the outcome as a bare question mark.

Recommended:

    The one where Ola renews Dune a fourth time
    Rule: A loan is renewed at most three times (candidate).
    Given Ola's loan of Dune was renewed on 3, 4 and 5 March
    When Ola renews Dune on 6 March at 10:00
    Then the library refuses the renewal

    The one where Ola renews Dune a fourth time
    Rule: A loan is renewed at most a set number of times (candidate).
    Given Ola's loan of Dune was renewed on 3, 4 and 5 March
      And the options are:
          (a) the limit is fixed at three renewals
          (b) the library sets the limit, at five
    When Ola renews Dune on 6 March at 10:00
    Then (a) the library refuses the renewal
       | (b) Dune is due on 20 March

Not recommended:

    The one where Ola's fourth renewal is refused
    The one where loan 17 is renewed

    The one where Ola renews Dune a fourth time
    Given Ola's loan of Dune was renewed on 3, 4 and 5 March
      And Ola lives in Oslo
    When Ola renews Dune on 6 March at 10:00
    Then the library refuses the renewal

    The one where Ola renews Dune a fourth time
    Rule: A loan is renewed at most three times (candidate).
    Given Ola's loan of Dune was renewed several times
    When Ola renews Dune
    Then the library refuses the renewal

    The one where Ola renews Dune a fourth time
    Rule: A loan is renewed at most a set number of times (candidate).
    Given Ola's loan of Dune was renewed on 3, 4 and 5 March
    When Ola renews Dune on 6 March at 10:00
    Then ?

    The one where Ola renews Dune a fourth time
    Rule: A loan is renewed at most a set number of times (candidate).
    Given Ola's loan of Dune was renewed on 3, 4 and 5 March
      And the options are:
          (a) the limit is fixed at three renewals
          (b) the library sets the limit, at five
    When Ola renews Dune on 6 March at 10:00
    Then (a) the library refuses the renewal
       | (b) Kari's loan of Dune is due on 21 March

The first gives its outcome in its name; the second is not understood without the card; the third has no Rule line and gives a fact the rule does not turn on; the fourth gives no concrete values or dates; the fifth leaves the outcome as a bare question mark; the sixth changes the actor and the date as well as the option.
~~~~

Cited after the split by:
- `UI-44: The reply that brings the record keeper a question`, in place of its edge to `SG-1`:
  - "- then gives the example that illustrates the rule in the situation, as [[?sg-card]] gives;"

The name's rule and the business rule examples: a business rule's examples
also open "The one where" (`BR-66` and `BR-85` both do, as
`IO-74: A business rule's text opens with its rule and numbers its examples` gives). They state their own naming
apart from the card, because they follow example mapping (record keeper,
2026-12-08): a different reason to exist, so the card's name's line is not a
restatement under `BR-85: A record cites another record rather than restate it`,
and no business rule cites the card.

---

## 2. `?sg-candidate`: A rule, a title or a word not yet agreed is marked "(candidate)" after it (candidate)

New. It is D of `sg-split.md`, unchanged.

Edges:
- uses `UL-1: Record` (Record management): "where no record holds it".
- uses `UL-64: Title` (Record management): a title not yet agreed.
- uses `UL-74: Agent` (Record management): the rule in the agent's own words.

Where its words come from: no single sentence of `SG-1` or `SG-3`. It
gathers the mark restated in three records:
- `SG-1`: "or in its own words marked "(candidate)" where no record holds it"
- `UI-43`: "marks a [[UL-64][title]] or a word not yet agreed by '(candidate)' after it"
- `UI-44`: "it gives the rule the agent takes the situation to need, in its own words, marked '(candidate)'"

The "Recommended" lines are from the `SG-1` card and the `UI-43` example. The
"Not recommended" lines are new.

~~~~
A rule, a title or a word not yet agreed is marked "(candidate)" after it

Mark a rule the [[UL-74][agent]] gives in its own words where no [[UL-1][record]] holds it, and a [[UL-64][title]] or a word not yet agreed, by "(candidate)" after it.

Recommended:

    Rule: A loan is renewed at most a set number of times (candidate).
    `EX-10: A withdrawn book names why it was withdrawn` (candidate)

Not recommended:

    Rule: A loan is renewed at most a set number of times.
    (candidate) `EX-10: A withdrawn book names why it was withdrawn`
    `EX-10: A withdrawn book names why it was withdrawn` (draft)

The first gives a rule no record holds with no mark; the second puts the mark before the title; the third marks the title with another word.
~~~~

Cited after the split by:
- `?sg-card`: "- a "Rule:" line: the rule the agent takes the case to turn on, or, where no [[UL-1][record]] holds it, that rule in its own words, marked as [[?sg-candidate]] gives;"
- `UI-43: The reply that shows a proposal`, a new edge, in place of its restatement:
  - "- marks a [[UL-64][title]] or a word not yet agreed as [[?sg-candidate]] gives;"
- `UI-44: The reply that brings the record keeper a question`, a new edge, in place of its restatement:
  - "Where no standing business rule holds the situation, it gives the rule the agent takes the situation to need, in its own words, marked as [[?sg-candidate]] gives."

---

## 3. `?sg-reference`: A reply cites a record and each of its sections the first time it refers to them, and after that never by the identifier alone (candidate)

Supersedes `SG-3`. It holds E and F of `sg-split.md`.

Edges:
- uses `UL-6: Record keeper` (Record management): the reply is to the record keeper.
- uses `UL-65: Reference` (Record management): "refers"; the rule is about each reference.
- uses `UL-1: Record` (Record management): what is referred to.
- uses `UL-80: Citation` (Record management): what the first reference gives, and the line what each section says is set under.
- uses `UL-63: Section` (Record management): a section of a record referred to, and said under its citation.
- uses `UL-64: Title` (Record management): one way to refer again.
- uses `UL-62: Identifier` (Record management): never referred to alone.
- cites `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`: each citation is written as it gives (kept from `SG-3`).
- cites `?sg-quote`: a quote of a section is written as `?sg-quote` gives (from F).

The edge E had to F is gone with the merge; F's three uses are E's.

Changes from the `SG-3` text it copies:
- The second item gains ", as [[?sg-quote]] gives" at its end.
- The fifth item, on quoting a record's own words, moves to `?sg-quote`.
- The examples: `SG-3`'s are kept, verbatim, each first under its heading.
  The second and third "Recommended" examples and the last two "Not
  recommended" examples are F's, new; F's first list item is from the `SG-3`
  example.
- Everything else is `SG-3`'s, verbatim.

~~~~
A reply cites a record and each of its sections the first time it refers to them, and after that never by the identifier alone

In a reply to the [[UL-6][record keeper]]:
- the first time the reply [[UL-65][refers]] to a [[UL-1][record]], other than in the words the record keeper used for it, give its [[UL-80][citation]];
- the first time it refers to a [[UL-63][section]] of a record, give that section in a citation, and set directly under that line, for each section it refers to, either a list item of its own giving § and the section's key, then what that section says, or a quote of that section, as [[?sg-quote]] gives;
- refer again to a record the reply has cited by its citation, its [[UL-64][title]] or a description of it, and to a section it has cited by its citation, its record's title followed by the section, or a description of it; never by the [[UL-62][identifier]] alone;
- where a record spoken of is not yet in the records database, refer to its sections by what they say, without numbers.

Each citation is written as [[SG-2][SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line]] gives.

Recommended:

    I'll open `EX-8: Frobnicate the widgets`.

    `EX-8 §2: Frobnicate the widgets` has no test yet.
    - §2: refuses a reserved widget

    `Frobnicate the widgets §2` is the one refusal the frobnication rule holds.

    `EX-8 §2, §3: Frobnicate the widgets` has no test yet.
    - §2: refuses a reserved widget
    - §3: frobnicates a whirled widget

    `EX-8 §2: Frobnicate the widgets` has no test yet.
    ```
    A reserved widget is refused.
    ```

Not recommended:

    `EX-8` gets a successor, as the reply's first reference to the record
    `EX-8 §2` has no test yet, after the reply cited `EX-8 §2: Frobnicate the widgets`

    `EX-8 §2, §3: Frobnicate the widgets` has no test yet.
    - refuses a reserved widget and frobnicates a whirled widget

    `EX-8 §2: Frobnicate the widgets` has no test yet; it refuses a reserved widget.
~~~~

Cited after the split by:
- `UI-44: The reply that brings the record keeper a question`, in place of its edge to `SG-3`:
  - "- then gives each use case the situation is in, by the [[UL-80][citation]] of its step or extension, with what that step or extension says under it, as [[?sg-reference]] gives, and says what in the vision makes the situation a question."
- `UI-44`, in a second sentence of the same edge, in place of its restatement:
  - "- then, as far as they matter, gives each I/O, UI and data description [[UL-1][record]] that bears, by its citation with the sections that bear, each with what it says under it, as [[?sg-reference]] gives;"

---

## 4. `?sg-quote`: A reply quotes a record's own words exactly, in a code block, under the line that refers to them (candidate)

New. It is G of `sg-split.md`, unchanged.

Edges:
- uses `UL-6: Record keeper` (Record management): the reply is to the record keeper.
- uses `UL-1: Record` (Record management): whose words are quoted.

Changes from the `SG-3` text it copies:
- "In a reply to the record keeper:" and the fifth item become one sentence:
  "In a reply to the [[UL-6][record keeper]], give a [[UL-1][record's]] own
  words …".
- The examples are new. The "Recommended" example is from the `UI-42` example.

~~~~
A reply quotes a record's own words exactly, in a code block, under the line that refers to them

In a reply to the [[UL-6][record keeper]], give a [[UL-1][record's]] own words exactly as the record holds them, set in a code block, under the line that refers to what it quotes.

Recommended:

    This proposal invalidates a sentence of `EX-5 §Context: Speak the library's language`, and holds no successor for it:
    ```
    Librarians and readers meet at the front desk.
    ```

Not recommended:

    `EX-5 §Context: Speak the library's language` says "Librarians and readers meet at the front desk.", with the sentence in the line
    `EX-5 §Context: Speak the library's language` says librarians and readers meet at the desk, for a quote
~~~~

Cited after the split by:
- `?sg-reference`: "- the first time it refers to a [[UL-63][section]] of a record, give that section in a citation, and set directly under that line, for each section it refers to, either a list item of its own giving § and the section's key, then what that section says, or a quote of that section, as [[?sg-quote]] gives;"
- `UI-42: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`, in place of its edge to `SG-3`:
  - "The reply names the [[UL-1][record]] that holds the [[UL-68][invalidated sentence]], by the [[UL-80][citation]] of its record, and quotes the sentence as [[?sg-quote]] gives."
- `UI-43: The reply that shows a proposal`, in place of its edge to `SG-3`:
  - "- then, under 'Invalidated sentences', gives each [[UL-68][invalidated sentence]]: the [[UL-80][citation]] of its record, the sentence and the wording that replaces it, each quoted as [[?sg-quote]] gives, and the record name of the [[UL-50][successor]] that holds it;"

---

## What of `SG-1` and `SG-3` is dropped, and why

Every other sentence of `SG-1` and `SG-3` is in the four records, verbatim or
changed as each record's "Changes" list says.

From `SG-1`:
- "the illustration of the rule in the situation" (from "Present the example
  the record keeper decides from as one card, the illustration of the rule in
  the situation, in this order:"): it repeats the title of `SG-1`.
- "in the words the [[UL-1][records]] have for it" (from the "Rule:" line):
  it restates `ADR-89 §Decision: The agent speaks in the ubiquitous language`,
  which `BR-66` gives a style guide record no edge to.
  - §Decision: "We will have the skills tell the agent to speak in the ubiquitous language: in what it says to the record keeper, in what it writes into records, and in the names it gives in the system."
- "Write an outcome no record settles as labelled options, never as a bare
  question mark.": not dropped in substance; `?sg-card` holds it as "or no
  record settles the outcome" and "never write the outcome as a bare question
  mark". The sentence itself goes, as it repeated the options sentence before it.
- "Keep the card clear, compact and complete, in that order.": it states no
  rule an eval can check (`gap.md`, check B).
- The title, "A question card illustrates the rule in the situation as a named
  case played out in Given, When and Then": replaced by the title of `?sg-card`.

From `SG-3`:
- The title, "A reply cites a record and each of its sections the first time
  it refers to them, and refers to them again in words that make plain which
  is meant": replaced by the title of `?sg-reference`. "in words that make
  plain which is meant" becomes "never by the identifier alone", which the
  third item already says.

Nothing else is dropped. Every example of `SG-1` and `SG-3` is kept: the
`SG-1` card, its two "Not recommended" names and the sentence under them in
`?sg-card`, and the `SG-3` examples in `?sg-reference`.

## Word counts

Counted with `wc -w` on each fenced text, title included. "Before examples"
is the rule text, title excluded, up to "Recommended:"; the entries the
sources give run 15 to 80 words there.

| Record | Handle | Before examples | Whole text |
|---|---|---|---|
| `SG-1` (standing) | | 230 | 363 |
| `SG-3` (standing) | | 209 | 302 |
| 1 | `?sg-card` | 208 | 647 |
| 2 | `?sg-candidate` | 28 | 128 |
| 3 | `?sg-reference` | 186 | 346 |
| 4 | `?sg-quote` | 32 | 120 |
