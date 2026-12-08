# The candidate text of each record in the split of `SG-1` and `SG-3`

The records below are the records A to G proposed in `sg-split.md` section 2, each
written out in full. Every title is a candidate. Read with `./recs-db show`:
`SG-1`, `SG-2`, `SG-3`, `UI-42`, `UI-43`, `UI-44`, `BR-85`, `ADR-126`, `ADR-89`,
`BR-66`, `UL-1`, and the terms `UL-6`, `UL-15`, `UL-62` to `UL-65`, `UL-80`;
`cited-by SG-1` and `cited-by SG-3`.

The records it rests on:
- `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
- `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
- `BR-66: A record has edges only to its own category and the categories its category points to`
  - a style guide record has edges only to style guide records and terms; a user interface record has edges to style guide records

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

## A. `?sg-card`: A question card plays out one named case of the rule as its name, a Rule line, Given, When and Then, in that order (candidate)

Supersedes `SG-1`.

Edges:
- uses `UL-6: Record keeper` (Record management): the card is what the record keeper decides from.
- uses `UL-1: Record` (Record management): "where no record holds it".
- cites `?sg-case-name` (B): the card's name is written as B gives.
- cites `?sg-candidate` (D): the Rule line given in the agent's own words is marked as D gives.

Changes from the `SG-1` text it copies:
- The name's line now cites B in place of the name's rule, which moves to B.
- The Rule line drops "in the words the records have for it" and cites D in place of "marked "(candidate)"".
- "the illustration of the rule in the situation" is dropped.
- The options sentences move to C; "Keep the card clear, compact and complete, in that order." is dropped.
- The examples are new: the `SG-1` card offers options, so it moves to C, and its "Not recommended" names move to B.
- "agent" stays without double brackets, as in `SG-1`. `UL-74: Agent` stands; bracketing it would be a change the record keeper directs.

~~~~
A question card plays out one named case of the rule as its name, a Rule line, Given, When and Then, in that order

Present the example the [[UL-6][record keeper]] decides from as one card, in this order:
- its name, as [[?sg-case-name]] gives;
- a "Rule:" line: the rule the agent takes the case to turn on, or, where no [[UL-1][record]] holds it, that rule in its own words, marked as [[?sg-candidate]] gives;
- "Given", then "And" for each further fact: the state the case starts from, the facts that hold before its When, or the artifact it works on, shown as it stands;
- "When": the one thing an actor or the system does;
- "Then", then "And" for each further outcome: the outcome, which nothing else on the card gives.

Give only what the rule turns on, with concrete actors, values and dates.

Recommended:

    The one where Ola renews Dune a fourth time
    Rule: A loan is renewed at most three times (candidate).
    Given Ola's loan of Dune was renewed on 3, 4 and 5 March
    When Ola renews Dune on 6 March at 10:00
    Then the library refuses the renewal

Not recommended:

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

The first has no Rule line and gives a fact the rule does not turn on; the second gives no concrete values or dates.
~~~~

If D is not kept (question 3 of `sg-split.md`), A cites no `?sg-candidate`,
and its Rule line reads:

~~~~
- a "Rule:" line: the rule the agent takes the case to turn on, or, where no [[UL-1][record]] holds it, that rule in its own words, marked "(candidate)";
~~~~

Cited after the split by:
- `UI-44: The reply that brings the record keeper a question`, in place of its edge to `SG-1`:
  - "then gives the example that illustrates the rule in the situation, as [[?sg-card]] gives, with its options as [[?sg-options]] gives where the record keeper chooses between options;"

---

## B. `?sg-case-name`: A case's name starts "The one where" and says what sets the case apart, never its outcome (candidate)

New.

Edges:
- None. It uses no term the ubiquitous language defines ("case", "card" and
  "outcome" are not terms), and cites no record.

Changes from the `SG-1` text it copies:
- The name's line of `SG-1` becomes a sentence of its own: "its name: a
  phrase that starts …" becomes "Name a case by a phrase that starts …".
- The "Recommended" name is the name of the `SG-1` card.
- The "Not recommended" names and the sentence under them are `SG-1`'s, verbatim.

~~~~
A case's name starts "The one where" and says what sets the case apart, never its outcome

Name a case by a phrase that starts "The one where" and says what sets its case apart, in words understood without the rest of the card, and never its outcome.

Recommended:

    The one where Ola renews Dune a fourth time

Not recommended:

    The one where Ola's fourth renewal is refused
    The one where loan 17 is renewed

The first gives its outcome in its name; the second is not understood without the card.
~~~~

Cited after the split by:
- `?sg-card` (A): "- its name, as [[?sg-case-name]] gives;"
- No standing record. The business rule examples also open "The one where"
  (`BR-66` and `BR-85` both do), but `BR-66` gives a business rule no edge
  to a style guide record.

---

## C. `?sg-options`: A question card that offers options labels them in the Given and plays out the Then under each (candidate)

New.

Edges:
- uses `UL-6: Record keeper` (Record management): the record keeper chooses between the options.
- uses `UL-1: Record` (Record management): "no record settles the outcome".
- cites `?sg-card` (A): the card it varies.

Changes from the `SG-1` text it copies:
- `SG-1`'s two sentences on options become one: "Write an outcome no record
  settles as labelled options" becomes the clause "or no record settles the
  outcome", and "never as a bare question mark" becomes "never write the
  outcome as a bare question mark".
- "put the options in the Given" becomes "put the options in the Given of the card [[?sg-card]] gives".
- The "Recommended" card is `SG-1`'s, verbatim. The "Not recommended" cards are new.

~~~~
A question card that offers options labels them in the Given and plays out the Then under each

Where the [[UL-6][record keeper]] chooses between options, or no [[UL-1][record]] settles the outcome, put the options in the Given of the card [[?sg-card]] gives, labelled (a), (b) and on, and play out the Then under each, written "(a) … | (b) …", with the same actors, values and dates, so that only the option and its outcome change; never write the outcome as a bare question mark.

Recommended:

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

The first leaves the outcome as a bare question mark; the second changes the actor and the date as well as the option.
~~~~

Cited after the split by:
- `UI-44: The reply that brings the record keeper a question`, a new edge, in the same sentence as A:
  - "then gives the example that illustrates the rule in the situation, as [[?sg-card]] gives, with its options as [[?sg-options]] gives where the record keeper chooses between options;"

---

## D. `?sg-candidate`: A rule, a title or a word not yet agreed is marked "(candidate)" after it (candidate)

New. Optional: question 3 of `sg-split.md`.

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
- `?sg-card` (A): "- a "Rule:" line: the rule the agent takes the case to turn on, or, where no [[UL-1][record]] holds it, that rule in its own words, marked as [[?sg-candidate]] gives;"
- `UI-43: The reply that shows a proposal`, a new edge, in place of its restatement:
  - "- marks a [[UL-64][title]] or a word not yet agreed as [[?sg-candidate]] gives;"
- `UI-44: The reply that brings the record keeper a question`, a new edge, in place of its restatement:
  - "Where no standing business rule holds the situation, it gives the rule the agent takes the situation to need, in its own words, marked as [[?sg-candidate]] gives."

---

## E. `?sg-reference`: A reply cites a record and each of its sections the first time it refers to them, and after that never by the identifier alone (candidate)

Supersedes `SG-3`.

Edges:
- uses `UL-6: Record keeper` (Record management): the reply is to the record keeper.
- uses `UL-65: Reference` (Record management): "refers"; the rule is about each reference.
- uses `UL-1: Record` (Record management): what is referred to.
- uses `UL-80: Citation` (Record management): what the first reference gives.
- uses `UL-63: Section` (Record management): a part of a record referred to.
- uses `UL-64: Title` (Record management): one way to refer again.
- uses `UL-62: Identifier` (Record management): never referred to alone.
- cites `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`: each citation is written as it gives (kept from `SG-3`).
- cites `?sg-section-gloss` (F): what is set under the line that first cites a section.

Changes from the `SG-3` text it copies:
- The second item keeps "the first time it refers to a section of a record,
  give that section in a citation", and its rest, "and set directly under
  that line, for each section it refers to, either a list item of its own
  giving § and the section's key, then what that section says, or a quote of
  that section", moves to F; here it becomes "and set under that line what
  each section says, as [[?sg-section-gloss]] gives".
- The fifth item, on quoting a record's own words, moves to G.
- Everything else, the examples included, is `SG-3`'s, verbatim.

~~~~
A reply cites a record and each of its sections the first time it refers to them, and after that never by the identifier alone

In a reply to the [[UL-6][record keeper]]:
- the first time the reply [[UL-65][refers]] to a [[UL-1][record]], other than in the words the record keeper used for it, give its [[UL-80][citation]];
- the first time it refers to a [[UL-63][section]] of a record, give that section in a citation, and set under that line what each section says, as [[?sg-section-gloss]] gives;
- refer again to a record the reply has cited by its citation, its [[UL-64][title]] or a description of it, and to a section it has cited by its citation, its record's title followed by the section, or a description of it; never by the [[UL-62][identifier]] alone;
- where a record spoken of is not yet in the records database, refer to its sections by what they say, without numbers.

Each citation is written as [[SG-2][SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line]] gives.

Recommended:

    I'll open `EX-8: Frobnicate the widgets`.

    `EX-8 §2: Frobnicate the widgets` has no test yet.
    - §2: refuses a reserved widget

    `Frobnicate the widgets §2` is the one refusal the frobnication rule holds.

Not recommended:

    `EX-8` gets a successor, as the reply's first reference to the record
    `EX-8 §2` has no test yet, after the reply cited `EX-8 §2: Frobnicate the widgets`
~~~~

Cited after the split by:
- No standing record, if the moves of `sg-split.md` section 3 are made as
  they stand: today's three edges to `SG-3` move to F and G, and no
  standing record cites E. Today `UC-104: Answer a question the agent raises`
  reaches `SG-3` through `UI-44`, and its interests i3 and i4 are the reasons
  `SG-3` exists. If the record keeper wants that path kept, `UI-44` would
  carry it in its closing sentence (not in `sg-split.md`):
  - "Each citation in it is written as [[SG-2][SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line]] gives, and each record and section is referred to as [[?sg-reference]] gives."

---

## F. `?sg-section-gloss`: Under the line that first cites a section, a reply says what each section says (candidate)

New.

Edges:
- uses `UL-63: Section` (Record management): what is said under the line.
- uses `UL-1: Record` (Record management): the record the section is part of.
- uses `UL-80: Citation` (Record management): the line that first gives the section.
- cites `?sg-quote` (G): a quote of the section is written as G gives.

Changes from the `SG-3` text it copies:
- "the first time it refers to a section of a record, give that section in a
  citation, and set directly under that line" becomes "Directly under the
  line of a reply that first gives a section of a record in a citation, set".
- "or a quote of that section" gains ", as [[?sg-quote]] gives".
- The examples are new. The first list item is from the `SG-3` example.

~~~~
Under the line that first cites a section, a reply says what each section says

Directly under the line of a reply that first gives a [[UL-63][section]] of a [[UL-1][record]] in a [[UL-80][citation]], set, for each section it refers to, either a list item of its own giving § and the section's key, then what that section says, or a quote of that section, as [[?sg-quote]] gives.

Recommended:

    `EX-8 §2, §3: Frobnicate the widgets` has no test yet.
    - §2: refuses a reserved widget
    - §3: frobnicates a whirled widget

    `EX-8 §2: Frobnicate the widgets` has no test yet.
    ```
    A reserved widget is refused.
    ```

Not recommended:

    `EX-8 §2, §3: Frobnicate the widgets` has no test yet.
    - refuses a reserved widget and frobnicates a whirled widget

    `EX-8 §2: Frobnicate the widgets` has no test yet; it refuses a reserved widget.
~~~~

Cited after the split by:
- `?sg-reference` (E): "- the first time it refers to a [[UL-63][section]] of a record, give that section in a citation, and set under that line what each section says, as [[?sg-section-gloss]] gives;"
- `UI-44: The reply that brings the record keeper a question`, in place of its edge to `SG-3`:
  - "- then gives each use case the situation is in, by the [[UL-80][citation]] of its step or extension, with what that step or extension says under it, as [[?sg-section-gloss]] gives, and says what in the vision makes the situation a question."
- `UI-44`, a new edge, in place of its restatement:
  - "- then, as far as they matter, gives each I/O, UI and data description [[UL-1][record]] that bears, by its citation with the sections that bear, each with what it says under it, as [[?sg-section-gloss]] gives;"

---

## G. `?sg-quote`: A reply quotes a record's own words exactly, in a code block, under the line that refers to them (candidate)

New.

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
- `?sg-section-gloss` (F): "Directly under the line of a reply that first gives a [[UL-63][section]] of a [[UL-1][record]] in a [[UL-80][citation]], set, for each section it refers to, either a list item of its own giving § and the section's key, then what that section says, or a quote of that section, as [[?sg-quote]] gives."
- `UI-42: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`, in place of its edge to `SG-3`:
  - "The reply names the [[UL-1][record]] that holds the [[UL-68][invalidated sentence]], by the [[UL-80][citation]] of its record, and quotes the sentence as [[?sg-quote]] gives."
- `UI-43: The reply that shows a proposal`, in place of its edge to `SG-3`:
  - "- then, under 'Invalidated sentences', gives each [[UL-68][invalidated sentence]]: the [[UL-80][citation]] of its record, the sentence and the wording that replaces it, each quoted as [[?sg-quote]] gives, and the record name of the [[UL-50][successor]] that holds it;"

---

## What of `SG-1` and `SG-3` is dropped, and why

Every other sentence of `SG-1` and `SG-3` is in A to G, verbatim or changed as
each record's "Changes" list says.

From `SG-1`:
- "the illustration of the rule in the situation" (from "Present the example
  the record keeper decides from as one card, the illustration of the rule in
  the situation, in this order:"): it repeats the title of `SG-1`.
- "in the words the [[UL-1][records]] have for it" (from the "Rule:" line):
  it restates `ADR-89 §Decision: The agent speaks in the ubiquitous language`,
  which `BR-66` gives a style guide record no edge to.
  - §Decision: "We will have the skills tell the agent to speak in the ubiquitous language: in what it says to the record keeper, in what it writes into records, and in the names it gives in the system."
- "Write an outcome no record settles as labelled options, never as a bare
  question mark.": not dropped in substance; C holds it as "or no record
  settles the outcome" and "never write the outcome as a bare question mark".
  The sentence itself goes, as it repeated the options sentence before it.
- "Keep the card clear, compact and complete, in that order.": it states no
  rule an eval can check (`gap.md`, check B).
- The title, "A question card illustrates the rule in the situation as a named
  case played out in Given, When and Then": replaced by A's title.

From `SG-3`:
- "directly" is not dropped; it moves with the rest of the second item to F.
- The title, "A reply cites a record and each of its sections the first time
  it refers to them, and refers to them again in words that make plain which
  is meant": replaced by E's title. "in words that make plain which is meant"
  becomes "never by the identifier alone", which the third item already says.

Nothing else is dropped. Every example of `SG-1` and `SG-3` is kept: the
`SG-1` card in C, its two "Not recommended" names and the sentence under them
in B, and the `SG-3` examples in E.

## Word counts

Counted with `wc -w` on each fenced text, title included. "Before examples"
is the rule text, title excluded, up to "Recommended:"; the entries the
sources give run 15 to 80 words there.

| Record | Handle | Before examples | Whole text |
|---|---|---|---|
| `SG-1` (standing) | | 230 | 363 |
| `SG-3` (standing) | | 209 | 302 |
| A | `?sg-card` | 122 | 300 |
| B | `?sg-case-name` | 31 | 91 |
| C | `?sg-options` | 67 | 318 |
| D | `?sg-candidate` | 28 | 128 |
| E | `?sg-reference` | 159 | 247 |
| F | `?sg-section-gloss` | 52 | 142 |
| G | `?sg-quote` | 32 | 120 |
