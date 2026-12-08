# The gap between each category's standing records and the form its sources recommend

Read-only analysis, 2026-12-08. Each record named here was opened with
`./recs-db show`; edges were read with `cites` and `cited-by`. The eight
research files in this folder give the sources and each candidate form. The
rulings are in `rework.org`, "Open items from the skills analysis,
2026-12-08", and "No interface decision records, 2026-11-27".

Two rulings carry most of the weight below:
- "The standing records of each category are brought in line with their
  sources (Cockburn, and the others), through successors."
- "A record that restates another instead of citing it is not good, and is
  fixed" (2026-12-08), and "Cite, never restate" (2026-11-27).

One limit shapes every fix: `BR-66: A record has edges only to its own
category and the categories its category points to`. A term, a style guide
record and an architectural decision may point only to terms (and to their
own category). Where such a record restates another category, the fix is to
take the sentence out, not to cite.

Verdicts at a glance:

| Category | How close | Successors now | More after rulings |
|---|---|---|---|
| UI | Close in substance; the citation form is restated, not cited | 6 | up to 3 |
| IO | Closest of all; three gaps the sources name | 0 | up to 13 |
| SG | Close in shape; long, bundled, and restated by the UI records | 0 | up to 3 |
| UL | Close in shape; about half the definitions break the sources' rules | 3 | up to 13 |
| BC | Matches the core; the sources' other sections are left out on purpose | 0 | 1 or 2 |
| PERF | No records | 0 | 0 |
| UC | Close; the form keys interests, and records split them | 0 | up to 10 |
| BR | Close; three long rules, two restate a decision | 2 | up to 3 |
| ADR | Close in form; four records stretch the decision | 1 | up to 4 |
| DD | Closest after IO; no form gap found | 0 | 0 |

"Successors now" counts records whose fault is a restatement, which the
record keeper has already ruled a fault. "More after rulings" counts records
that change only if an open question is answered one way.

---

## UI

### 1. How close

Close in substance. The eight records share one shape (`ui.md` section 5):
a title naming the situation, what is presented, in order, the words as
`Say '…'` with slots, one condition to each "Where …", and examples on the
EX prefix. No source gives exact words, conditions and an example together
as well as these do. GOV.UK alone comes near.

Departures:
- **The citation form is restated, not cited.** Five records end "Each
  citation in it is written as `EX-1 §2: A loan is renewed at most twice`
  is." and have no edge to `SG-2: A citation gives a record's record name,
  with every section a sentence means after its identifier, in backticks,
  on one line`:
  `UI-31: The reply that tells the record keeper a record no longer stands`,
  `UI-32: The reply that tells the record keeper the proposal is already accepted or abandoned`,
  `UI-33: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`,
  `UI-34: The reply that tells the record keeper why a write rule refused a change`,
  `UI-37: The reply that shows a proposal`.
  Only `UI-38: The reply that brings the record keeper a question` cites it.
  (`sg-css-patterns.md` says `UI-32` "says nothing of how its citations are
  written"; it does say it, in the same sentence as the others.)
- **The quoting rule is restated.** `UI-33` ("quotes the sentence exactly
  in a code block") and `UI-37` ("its reason quoted exactly in a code
  block") restate the fifth item of `SG-3: A reply cites a record and each
  of its sections the first time it refers to them, and refers to them
  again in words that make plain which is meant`, with no edge to it.
- **Behaviour of a use case in a UI record.** `UI-38` opens "the reply
  narrows its context layer by layer, from the vision down to the layer the
  question is about, and no further". That is `UC-104 §6: Answer a question
  the agent raises`, nearly word for word. Its "Where the question is about
  the vision, the reply goes from there to the question" restates
  `UC-104 §1a`; "Where the question is about what a term means …" restates
  `UC-104 §3a`; its paragraph "When the agent answers a question of the
  record keeper's that is about no situation …" restates `UC-104 §1b`.
  A UI record holds "only what [the steps] do not say" (rework.org,
  2026-11-27). `BR-66` gives a UI record no edge to a use case, so the fix
  is to take these sentences out.
- **No stream and no exit status** in `UI-35: The reply recs-db gives when
  a proposal is revised` and `UI-36: The reply that lists the open
  proposals, each by its source record`, which are recs-db's own output.
  Every command-line source puts both first.
- **Variations with no record of their own.** `UI-35` and `UI-36` write
  record names "in plain text"; `UI-34` writes a proposed record as
  `?renew §3: Renew a loan`. Each varies the citation of `SG-2` with no
  style guide record ("No override", rework.org 2026-11-27).
- **Shared words restated, and drifting.** "The records are as they were."
  is in `UI-31`, `UI-32` and `UI-34`. "Back to [citation of the step]." is in
  `UI-31` and `UI-34`. `UI-31` says "Your change is left as it was proposed."
  and `UI-34` says "The change is left as it was proposed.": the drift the
  token sources warn of. "(candidate)" is in `UI-37`, `UI-38` and
  `SG-1: A question card illustrates the rule in the situation as a named
  case played out in Given, When and Then`.
- **Not one example to each condition.** `UI-31` has four conditions and one
  example; `UI-34` has two endings (a proposal; a revision or an acceptance)
  and examples of one; `UI-36` gives no example of "No open proposals."
- **No sections.** A business rule example cites `UI-34` whole; it cannot
  cite the one line the person sees.
- **A record no use case cites.** `UI-36` is cited by nothing
  (`./recs-db cited-by UI-36` is empty). rework.org: "a record with no use
  case that needs it has no reason to exist".

### 2. The successors it would take

- Cite `SG-2` in place of the restated example: `UI-31`, `UI-32`, `UI-33`,
  `UI-34`, `UI-37`. (Five; each sentence becomes "Each citation in it is
  written as [[SG-2]…] gives.", as `UI-38` already writes it.)
- Cite `SG-3` for quoting in a code block: `UI-33`, `UI-37` (the same
  successors as above).
- Take out the steps of `UC-104: Answer a question the agent raises`:
  `UI-38`.

Six records in all, each one successor, all now.

### 3. What waits on a ruling

- Is a command's stream and exit status in the UI record, or an I/O record
  of its own? (`ui.md` Q1.) Touches `UI-35`, `UI-36`.
- Is the plain-text record name, and the handle form of `UI-34`, a style
  guide record of its own? (`ui.md` Q4, `sg-css-patterns.md` Q8,
  `sg-tokens-content.md` Q4.) Touches `UI-34`, `UI-35`, `UI-36`.
- Do the shared words ("The records are as they were.", "Back to …",
  "(candidate)") become style guide records? rework.org: "When a component
  becomes SG has no hard rule … the record keeper's judgement." Touches
  `UI-31`, `UI-32`, `UI-34`, `UI-37`, `UI-38`, `SG-1`. Which of the two
  wordings of "left as it was proposed" holds is the record keeper's too.
- Is each condition a section with a key? (`ui.md` Q2.)
- One example to each condition: required, or the writer's choice? Touches
  `UI-31`, `UI-34`, `UI-36`.
- Does `UI-36` keep a reason to exist with no use case citing it?

---

## IO

### 1. How close

Closest of all. The thirteen records follow the format-specification
tradition's order exactly: notation, rules borrowed by edge, grammar, one
line per entry with its default, writer's duties, reader's duties, examples
each read in a sentence (`io.md` section 5). No I/O record cites a use case;
the use case cites the I/O record, as Cockburn's hub has it.

Departures:
- **Who writes, who reads, and whether the form may change** is stated in
  four of thirteen: `IO-73: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`,
  `IO-78: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`,
  `IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`
  (all three say whether the form may change), and
  `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
  (its endpoint only). The other nine say neither.
- **The four form records are thinner.**
  `IO-74: A business rule's text opens with its rule and numbers its examples`,
  `IO-75: An architectural decision's text holds its context, decision and consequences, in that order`
  and `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines`
  give refusals in one sentence, not a reader's list; none of the four,
  `IO-82: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`
  included, has a refused example, though recs-db refuses texts of all four.
- **Lead lines vary**: "Each part of a name:" (`IO-71: A record is named in a file by its handle or its identifier`),
  "Each member:" (`IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`),
  "Each member of a record:" (`IO-80`), "recs-db:" and "The service:"
  (`IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`),
  "Each part of a record:" (`IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`).
- **Strict reading is restated in each record** that reads, never once.
- **No entry and no example is a section**, so a use case cites an I/O
  record whole.
- **A record no use case cites.** `IO-77` is cited by nothing.

### 2. The successors it would take

None now: no I/O record restates another. Every borrowed rule is an edge
("h1 is as [[IO-83]…] gives it").

### 3. What waits on a ruling

- Is the paragraph on who writes, who reads and whether the form may change
  required in every I/O record, or only where a program reads it? (`io.md`
  Q4.) If every one: nine successors, `IO-71`, `IO-72: A block is read whole, from its begin line to its end line`,
  `IO-74`, `IO-75`, `IO-76`, `IO-77`, `IO-81`, `IO-82`, `IO-83`; `IO-80`
  adds the change promise.
- Do the four form records take a reader's list and a refused example?
  (`io.md` Q8.) `IO-74`, `IO-75`, `IO-76`, `IO-82`.
- One spelling for the lead lines? (`io.md` Q5.) `IO-71`, `IO-77`, `IO-80`,
  `IO-81`, `IO-83`.
- Strict reading stated once, in a business rule each I/O record cites?
  (`io.md` Q7.)
- Entries and examples as sections? (`io.md` Q2, Q3.)
- Does recs-db read the I/O form itself? (`io.md` Q1.)

---

## SG

### 1. How close

Close in shape, and better than the sources at one thing: each
"Not recommended" is a whole text a writer would plausibly produce. All
three have a title stating the rule with the element as subject, the rule in
the imperative, terms in double brackets, and "Recommended:" then
"Not recommended:" on the EX prefix (`sg-design-systems.md`,
`sg-css-patterns.md`, `sg-tokens-content.md`, each section 5).

Departures:
- **Length and bundling.** Before their examples, `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
  runs 230 words, `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
  209 (the cited title of `SG-2` included), `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
  73. Published entries run 15 to about 80 (knowledge base, `Published style
  guide entries state one rule under a headword, in a sentence or two, with
  an example`). See checks A and B.
- **No scope in `SG-2`.** It does not say where a citation is written this
  way. `ADR-125: A comment in code or a test is a citation and nothing else`
  gives a second citation form ("by its record name and the section
  carrying the claim") for code comments; neither record says which binds
  where.
- **No form with slots.** The UI records carry slots; the style guide
  records give filled samples only.
- **Restated, not cited, by the UI records it governs** (see UI above).
- **Rules from other records in `SG-1`.** "in the words the records have
  for it" is `ADR-89 §Decision: The agent speaks in the ubiquitous language`;
  `BR-66` gives a style guide record no edge to a decision.
- **Two kinds in one projection.** `SG-2` and `SG-3` are rules every reply
  follows (SMACSS's base rules); `SG-1` is an element with an anatomy (a
  component page in small). No record marks the difference.
- **Missing records, not successors.** "No message ends in a period" (named
  in rework.org as a style guide example) and recs-db's renderings of a
  record name, a section list and a status are in no record.

### 2. The successors it would take

None now on the restatement ruling: no style guide record restates another;
`SG-3` cites `SG-2`. The sentence of `SG-1` that restates `ADR-89` is a
candidate for removal, but that is a judgement on length (check B), not a
ruled fault.

### 3. What waits on a ruling

- Does a style guide record hold one rule, or a family under one headword?
  (`sg-design-systems.md` Q1, `sg-tokens-content.md` Q3.) Touches `SG-3`
  (check A) and `SG-1`.
- Is "where it applies" required? (`sg-tokens-content.md` Q2.) Touches
  `SG-2`.
- Does the form carry slots? (`sg-css-patterns.md` Q2.)
- Are the base rules and the elements one form or two?
  (`sg-css-patterns.md` Q1.)
- Do the variations and the shared words of the UI section become style
  guide records?

---

## UL

### 1. How close

Close in shape. Every one of the 35 terms has the term as its title, one
`belongs_to` edge, a definition of one or two sentences that opens on its
genus, and a `uses` edge for each term it cites (`ul.md` section 5). That is
ISO 10241's entry and the context canvas's placement.

Departures (`ul.md` section 5, checked against the store):
- **Behaviour in the definition, restating decisions.** `UL-58: Superseded`
  and `UL-59: Retired` end "Its text stands as written", which is
  `ADR-113 §Decision: Every change to what an accepted record says supersedes it`.
  `UL-67: Abandoned` (Record management) adds "its identifier stays taken",
  which `ADR-108: Number each category of record, and proposals, from a sequence of its own that the service draws`
  decides and `BR-77: A record a revision removes from its proposal is abandoned`
  shows in its first example. No edge; `BR-66` allows a term none to a
  decision.
- **Layout and format in the definition, restating I/O and style guide
  records.** `UL-62: Identifier` ("A record's file, heading, projection line
  and every citation of it carry it"), `UL-64: Title` ("which its heading
  carries after its identifier") restate `IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`.
  `UL-80: Citation` ("with any sections it means written after its
  identifier") restates `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`.
  `UL-77: Invariant` ("each one a section of that data description")
  restates the Violation section of `IO-82: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`.
  `UL-61: Projection` ("in identifier order") gives an ordering no other
  record holds.
- **A definition by list, restating a data description.** `UL-78: Edge`
  lists the edge kinds that `DD-38: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
  defines. `UL-72: Record change` lists six acts.
- **The status terms fail the substitution test.** `UL-56: Proposed`,
  `UL-58`, `UL-59`, `UL-60: Accepted` (Record management), `UL-67`,
  `UL-69: Accepted` (Proposal context), `UL-70: Abandoned` (Proposal
  context): each is an adjective defined by a noun phrase ("The status of
  …").
- **No refused word is kept.** "kind" for `UL-49: Category`, "falsified
  sentence" for `UL-68: Invalidated sentence`, "realization" for
  `UL-81: Reification` live in rework.org and old titles only.
- **Uncited terms.** `UL-1: Record` uses "identifier", "title" and
  "category" uncited. It cannot cite them: `UL-62`, `UL-64` and `UL-49` each
  use `UL-1`, and `BR-67: No chain of edges leads back to the record it starts from`
  refuses the loop. `ul.md` says `UL-1` uses no other term; that is not so.

### 2. The successors it would take

- Take out the behaviour a decision holds: `UL-58`, `UL-59`, `UL-67`. Three
  successors, now (each restates a decision it cannot cite).

### 3. What waits on a ruling

- Where do the layout sentences go? (`ul.md` Q9.) `UL-61`, `UL-62`,
  `UL-64`, `UL-77`, `UL-80`. The restatement ruling says they go; where the
  content lands (an I/O record, a style guide record, nowhere) is open.
- Must a definition substitute for its term? (`ul.md` Q6.) Seven status
  terms: `UL-56`, `UL-58`, `UL-59`, `UL-60`, `UL-67`, `UL-69`, `UL-70`.
- Is a definition by list allowed? (`ul.md` Q8.) `UL-72`, `UL-78`.
- Does a term keep its refused words, and under what label? (`ul.md` Q1,
  Q10.) `UL-49`, `UL-68`, `UL-81`.
- May a term carry a second sentence (`UL-1`'s "Every record belongs to one
  category")? (`ul.md` Q3.)

At most thirteen distinct terms take a successor, several of them for more
than one reason in one successor.

---

## BC

### 1. How close

Matches the core. All three give a name and a purpose, one sentence opening
on a present-tense verb ("Gives", "Keeps", "Takes"), as the bounded context
canvas's purpose and Context Mapper's responsibilities do (`bc.md`
section 5). The canvas's other sections (classification, roles,
relationships, the boundary in team or code) are absent, as the candidate
leaves them out until ruled.

Departures:
- **Names.** `BC-1: Proposal context` ends in "context"; `BC-2: Record management`
  and `BC-4: Record reification` do not.
- **Who is served.** `BC-1` names people; `BC-2` and `BC-4` name "a
  project".
- **A ruled-out concept in a purpose.** `BC-2` "carries a changed word into
  every place that uses it": the sweep, which rework.org (2026-12-08) rules
  away as "a special case of reification, with no name of its own". That
  work is `BC-4`'s.
- **"working software" in `BC-4`**, where this project's reification
  modality is skill text.

### 2. The successors it would take

None on the restatement ruling.

### 3. What waits on a ruling

- Does `BC-2` drop the sweep clause now, under the 2026-12-08 ruling on the
  sweep? (One successor.)
- Does `BC-4` wait for the bounded contexts for reification (rework.org,
  Improvements)? (`bc.md` Q8.)
- The name suffix, people or project, one to three sentences, and
  relationships (`bc.md` Q1, Q3, Q5, Q6). Q1 touches `BC-1` or the other
  two.

---

## PERF

No standing records (`./recs-db projection PERF` is empty). Nothing to
measure. `perf.md` gives a candidate form for the first one.

---

## UC

### 1. How close

Close. `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines`
is Cockburn's fully dressed template: actor, scope, level, precondition,
trigger, both guarantees, stakeholders and interests, main success scenario,
extensions keyed by step, variations, and business rules in a field after
the scenario, keyed by step. That last is Register Loss's practice
(knowledge base, `Published use cases name the scope in a word, write a step
as one clause, and keep rules out of the steps`). All fifteen use cases
follow the section order; scope is "The recs files"; levels are one or two
words; no step cites a business rule; every rule is in the field.

Departures of the form from the sources:
- **Interests are keyed** (`i1`, `i2`), so one party may have many lines.
  Every published example gives one line to a party, and the knowledge base
  entry measured the drafts as merging them.
- **No field for open issues**, which Cockburn's template and Buy Something
  have; open matters go to rework.org.
- **A subfunction may have a trigger and stakeholders.** No published
  subfunction has either.
- **No bound on steps.** Cockburn gives 3 to 9.

Departures of the standing records:
- **One party split across lines**: `UC-88: Change the standing records`,
  `UC-92: Review a proposal`, `UC-96: Supersede an accepted record`,
  `UC-106: Create a proposal`, `UC-107: Retire an accepted record`,
  `UC-109: Agree to a proposal`, `UC-115: Start a project's records from its reification`
  (two lines each for the record keeper), `UC-116: Reify a change to the system`
  (three), `UC-104: Answer a question the agent raises` (four).
- **A subfunction with stakeholders and a trigger**: `UC-104`.
- **Two-step scenarios**, under Cockburn's three:
  `UC-88`, `UC-91: Abandon a proposal`,
  `UC-94: Validate a proposal against the standing records`,
  `UC-101: Send a proposal`, `UC-108: Draft a record in its category's form`.
- **A step restating the I/O record it cites.** `UC-101 §1` lists "each
  record, each retirement with its reason, each successor drafted and each
  move of an edge", which `IO-79` and `IO-78` give and it cites.
- **Forms for six categories missing.** `UC-108 §1` names four form
  records; UI, SG, IO, PERF, UL and BC have none (the open item in
  rework.org).

### 2. The successors it would take

None now on the restatement ruling. `UC-101 §1` restates but cites; it is
listed below.

### 3. What waits on a ruling

- One line to a party? If so, `IO-76` takes a successor (drop the key or
  keep it), and nine use cases merge their lines: `UC-88`, `UC-92`,
  `UC-96`, `UC-104`, `UC-106`, `UC-107`, `UC-109`, `UC-115`, `UC-116`.
  The keys are what let a reply cite one interest; that is the trade-off.
- Does a subfunction carry stakeholders and a trigger? `UC-104`.
- Is a two-step scenario allowed? `UC-88`, `UC-91`, `UC-94`, `UC-101`,
  `UC-108`.
- Does the form gain an open-issues field?
- `UC-108` gains six form records once they are written; one successor.

---

## BR

### 1. How close

Close. `IO-74: A business rule's text opens with its rule and numbers its examples`
gives the published shape: one rule, then examples named "The one where …"
(knowledge base, `Published business rules are one short sentence in the
domain's words, and their examples sit either side of the rule`). Twenty of
the twenty-three rules run 7 to 36 words with their citations; most have
examples on both sides of the rule; `BR-62: A concept goes by one term` has
none, which the sources allow.

Departures:
- **Three long rules.** `BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls`
  (about 70 words, two rules and a definition of "cited"),
  `BR-66: A record has edges only to its own category and the categories its category points to`
  (about 110, a list of nine conditions), `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`
  (about 100, two sentences, two cases). Published rules run 5 to 26 words,
  and "a list of conditions" is "several rules" (EU-Rent).
- **Rules restating a decision with no edge.** `ADR-114 §Decision: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`
  says "A record that uses a term has a uses edge to it. What a record's text
  cites in double brackets is one of the record's edges." `BR-60` and
  `BR-81: A proposed record's text cites in double brackets only records it has an edge to`
  hold those two rules and cite nothing of `ADR-114`
  (`./recs-db cited-by ADR-114` gives `ADR-110`, `ADR-115`, `ADR-124`,
  `IO-81`). A business rule may cite a decision.
- **Rules restating an invariant, with an edge.** `BR-75: A term belongs to one bounded context`
  restates `DD-40 §v4: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`;
  `BR-78: A proposal has a title` restates `DD-43 §v1: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`.
  Each cites its source, so a change reaches it.
- **The form does not fix Given, When and Then.** `IO-74`'s grammar reads
  the example as free lines after its name.

### 2. The successors it would take

- Cite `ADR-114 §Decision` for the rule it holds: `BR-60`, `BR-81`. Two
  successors, now.

### 3. What waits on a ruling

- Is a list of conditions one rule? If not, `BR-66` splits, and `BR-60`
  and `BR-80` may.
- Does a business rule that only repeats a data description's invariant
  stand (`BR-75`, `BR-78`), or does the invariant suffice?
- Does `IO-74` fix the Given, When and Then lines?

---

## ADR

### 1. How close

Close in form. `IO-75: An architectural decision's text holds its context, decision and consequences, in that order`
is Nygard's body; the title and status live in the store, as Nygard's do in
the file. Thirty of thirty-one decisions open "We will".

Departures of the standing records (knowledge base, `Published ADRs state the
forces a decision answers, the one choice made, and what that choice
brings`):
- **A decision that is a procedure.** `ADR-110: Move each edge that says what a record rests on to the successor of the record it names, in place`
  opens "When a proposal … is accepted, we will move …" and runs about 150
  words.
- **Several choices in one decision.** `ADR-124: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`
  (about 250 words: a migration, a renumbering, a citation rewrite, edges to
  contexts, a category fix).
- **A second decision in the consequences, and a decision referred to with
  no edge.** `ADR-99: Ship the system as skills` decides, in its
  consequences, that each category's template ships in a skill's `assets/`
  and its examples in `references/` (rework.org already slates its
  successor). It also names "the decision that the service draw each
  identifier's number", which is `ADR-108: Number each category of record, and proposals, from a sequence of its own that the service draws`,
  with no edge to it.
- **Definitions in a decision.** `ADR-9: Render each harness's package from capability markers and a harness profile`
  defines "harness capability" and "harness profile" in its decision; no
  term holds them. It has no edge at all: it predates the rule of
  `BR-60`.
- **Long consequences.** Several run 400 to 700 words (`ADR-107: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`,
  `ADR-110`, `ADR-124`); Nygard asks one or two pages for the whole record,
  which they meet.

### 2. The successors it would take

- Cite `ADR-108` where it is restated: `ADR-99`, in the successor
  rework.org already calls for. One successor, now.

### 3. What waits on a ruling

- Does a procedure-shaped decision stand (`ADR-110`)?
- Does a one-off migration hold several choices in one record (`ADR-124`)?
- Do "harness capability" and "harness profile" become terms, or leave
  `ADR-9`? Either is a successor of `ADR-9`.

---

## DD

### 1. How close

Closest after IO. `IO-82` asks what the Lean sources do: one type, an
indicative docstring on the type and on each field and case, the invariant
as a field of its own (knowledge base, `Published data descriptions name
each part, say in one indicative sentence what it is, and carry its
invariant as a part`). The eight records follow it; each cites its edges on
one line before the block.

No form departure found.

One content question, not a form one: `DD-36: A category is one of the kinds of record, named by its prefix`
lists feature, user workflow and a message catalog record (`msg`);
`BR-66` lists none of the three, and `DD-40 §v3` excludes feature and user
workflow but not `msg`.

### 2. The successors it would take

None.

### 3. What waits on a ruling

- Does `DD-36` still list a message catalog record?

---

## Check A: is `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant` one reusable element, or five?

The five items, under "In a reply to the record keeper":
1. The first reference to a record gives its citation, unless the record
   keeper's own words name it.
2. The first reference to a section gives a citation, with a line under it
   for each section: § and its key, then what it says, or a quote.
3. Later references use the citation, the title, or a description; never
   the identifier alone.
4. A record not yet stored is referred to by what its sections say, without
   numbers.
5. A record's own words are quoted exactly, in a code block, under the line
   that refers to them.

What the store shows about reuse:
- `UI-33: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`
  and `UI-37: The reply that shows a proposal` use item 5 alone (they quote
  in a code block) and restate it.
- `UI-38: The reply that brings the record keeper a question` cites `SG-3`
  for item 2 alone ("with what that step or extension says under it, as
  [SG-3] gives").
- `UI-35: The reply recs-db gives when a proposal is revised` and
  `UI-36: The reply that lists the open proposals, each by its source record`
  follow none of the five: they are recs-db's output, not a reply to the
  record keeper.

How it depends on the situation:
- In any agent reply that names a record, items 1 to 3 apply together,
  every time. They are one lifecycle of a reference: in full the first
  time, short after. A change to one (say, allowing the identifier alone
  after a citation) changes how the others read. They cannot change apart.
- Item 4 applies only while a proposal is drafted. It is an exception to
  items 1 and 2, and the sources put an exception after its rule, in the
  same entry.
- Item 5 applies only where a record's words are shown. It can change
  apart: quoting in a block quote instead of a code block touches none of
  items 1 to 4. Two UI records already use it without the rest.

What the research says about a family under one headword:
- Design systems: a component page is "a family of such rules under one
  headword, often thirty or more, grouped by element of the anatomy and by
  variant" (`sg-design-systems.md` section 3). The first knowledge base entry
  allows it too: "One rule to an entry; an entry may gather a family of
  them. 'Dates' holds several rules on one kind of text."
- Token sources split finer: one value to an entry, a group rule above
  (`sg-tokens-content.md` section 3).
- CSS methods: `SG-2` and `SG-3` are base rules in SMACSS's sense; a
  variation is a module of its own (`sg-css-patterns.md` sections 2, 5).
- `sg-tokens-content.md` proposes the test from the UI granularity ruling
  (rework.org, 2026-11-27): "a family of rules on one headword stays
  together only where they cannot change apart". `UL-1: Record` asks "a
  short statement of one truth".

Finding: by that test, `SG-3` is two elements, not one and not five.
Items 1 to 4 are one: how a reply refers to a record. Item 5 is another: how
a reply shows a record's own words. That is a reading of the test; whether
the test is the rule is open (`sg-design-systems.md` Q1,
`sg-tokens-content.md` Q3). If the record keeper keeps the family whole,
`UI-33` and `UI-37` still need an edge to `SG-3` for item 5.

---

## Check B: is the length of `SG-1` and `SG-3` warranted because an agent reads them?

Counts, before the examples: `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
230 words in ten sentences or items; `SG-3` 209 in seven, 28 of them the
title of `SG-2` it cites. Published entries: 15 to about 80.

Who reads them. The agent that replies does not read these records in each
reply. rework.org ("Two AGENTS.md", 2026-11-27) says the shipped AGENTS.md
"is a reification of the recs files' UI and style guide records for the
reply"; the knowledge base entry `Guidance for every reply goes where the
harness loads it every session` puts every-reply guidance there. This
repository's AGENTS.md carries both, in "Citing a record" and "Framing a
question". The record's readers are the record keeper, the agent that
writes the reification, and the eval that checks it. They need each
checkable rule stated once and exactly. No knowledge base entry establishes
that an agent follows a longer rule better; that claim is unproven here.

Per item, the length is in the published range. `SG-1`'s items run 11 to 47
words; `SG-3`'s 7 to 54. Each item is one rule. The records are long because
each bundles a family (an anatomy of five pieces in `SG-1`; five rules in
`SG-3`), as a design system's component page does. So the length comes
from the bundling, not from the reader.

`SG-1`, sentence by sentence:

| Sentence or item | Words | Verdict |
|---|---|---|
| "Present the example the record keeper decides from as one card, the illustration of the rule in the situation, in this order:" | 22 | Needed (one card, in order). "the illustration of the rule in the situation" repeats the title. |
| Name: "The one where", what sets the case apart, understood alone, never its outcome | 30 | Needed; each clause is checkable. |
| "Rule:" line, "in the words the records have for it", or "(candidate)" | 34 | Needed. "in the words the records have for it" restates `ADR-89 §Decision: The agent speaks in the ubiquitous language`, which `BR-66` lets no style guide record cite. "(candidate)" is restated in `UI-37` and `UI-38`. |
| "Given", "And": the state, the facts, or the artifact as it stands | 31 | Needed. |
| "When": the one thing an actor or the system does | 11 | Needed. |
| "Then", "And": the outcome nothing else on the card gives | 17 | Needed. |
| "Give only what the rule turns on, with concrete actors, values and dates." | 13 | Needed. |
| Options in the Given, labelled (a), (b); Then under each, same actors and values | 47 | Needed: the variant. |
| "Write an outcome no record settles as labelled options, never as a bare question mark." | 15 | Mostly restates the sentence before; only "never a bare question mark" is new. |
| "Keep the card clear, compact and complete, in that order." | 10 | No eval can assert it; it carries no rule an agent can check. |

About 40 words could go: the title repeated in the opening, the
`ADR-89` clause, the repeated options sentence (kept as a clause), and the
last sentence. That leaves about 190, still a family.

`SG-3`, sentence by sentence:

| Sentence or item | Words | Verdict |
|---|---|---|
| "In a reply to the record keeper:" | 7 | Needed: the scope. |
| First reference to a record gives its citation | 24 | Needed. |
| First reference to a section: citation, then a line under it | 54 | Needed. The longest item; it holds two rules (cite the section; gloss it under the line). |
| Later references: citation, title, description; never the identifier alone | 47 | Needed. It narrows `UL-65: Reference`; it does not restate it. |
| A record not yet stored: by what its sections say | 23 | Needed: an exception. |
| A record's words: exact, in a code block | 26 | Needed, and separable (check A). |
| "Each citation is written as [SG-2] gives." | 28 | Needed: the edge. Its length is `SG-2`'s title. |

`SG-3` restates no record and has almost nothing to cut. Its length is the
five rules it bundles.

Finding: the agent reader does not warrant the length. Each rule is short.
The length comes from holding a family in one record. `SG-1` has about 40
words that restate another record, repeat the record itself, or state no
checkable rule.

---

## Every place a standing record restates another

Found with `search`, `cites` and `cited-by`, and by reading every UI, SG, UL,
BC, IO, DD and BR record and the decisions of every ADR. A use case's
fields and steps were read for UC-104 and UC-101 and scanned for the rest.

### Restated with no edge (the ruled fault)

| Record that restates | What it restates | Record it restates | Can it cite? |
|---|---|---|---|
| `UI-31: The reply that tells the record keeper a record no longer stands` | the citation form, by example | `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` | Yes |
| `UI-32: The reply that tells the record keeper the proposal is already accepted or abandoned` | the citation form | `SG-2` | Yes |
| `UI-33: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` | the citation form; quoting in a code block | `SG-2`; the fifth item of `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant` | Yes |
| `UI-34: The reply that tells the record keeper why a write rule refused a change` | the citation form | `SG-2` | Yes |
| `UI-37: The reply that shows a proposal` | the citation form; quoting in a code block | `SG-2`; `SG-3` | Yes |
| `UI-38: The reply that brings the record keeper a question` | narrowing layer by layer; the vision case; the term case; the question about no situation | `UC-104 §1a, §1b, §3a, §6: Answer a question the agent raises` | No (`BR-66`): take out |
| `UL-58: Superseded`, `UL-59: Retired` (Record management) | "Its text stands as written" | `ADR-113 §Decision: Every change to what an accepted record says supersedes it` | No: take out |
| `UL-67: Abandoned` (Record management) | its text stands; "its identifier stays taken" | `ADR-113 §Decision`; `ADR-108: Number each category of record, and proposals, from a sequence of its own that the service draws` | No: take out |
| `UL-62: Identifier` (Record management) | the file, heading, projection line and citation carry it | `IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text` | No: take out |
| `UL-64: Title` (Record management) | the heading carries it after the identifier | `IO-83` | No: take out |
| `UL-80: Citation` (Record management) | sections written after the identifier | `SG-2` | No: take out |
| `UL-77: Invariant` (Record management) | each invariant is a section | `IO-82 §Violation: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` | No: take out |
| `UL-78: Edge` (Record management) | the list of edge kinds | `DD-38: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports` | No: take out, or ruled a definition by list |
| `BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls` | "A record that uses a term has a uses edge to it" | `ADR-114 §Decision: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` | Yes |
| `BR-81: A proposed record's text cites in double brackets only records it has an edge to` | "What a record's text cites in double brackets is one of the record's edges" | `ADR-114 §Decision` | Yes |
| `ADR-99: Ship the system as skills` | "the decision that the service draw each identifier's number" | `ADR-108` | Yes |
| `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then` | "in the words the records have for it" | `ADR-89 §Decision: The agent speaks in the ubiquitous language` | No: take out, or keep by ruling |

### Restated between records with no source of their own

These say one thing in several records, with no record to cite:
- "The records are as they were.": `UI-31`, `UI-32`, `UI-34`.
- "Back to [citation of the step].": `UI-31`, `UI-34`.
- "left as it was proposed", in two wordings: `UI-31` ("Your change …"),
  `UI-34` ("The change …").
- "(candidate)" after a title or word not yet agreed: `SG-1`, `UI-37`,
  `UI-38`.
- A record name in plain text: `UI-35: The reply recs-db gives when a proposal is revised`,
  `UI-36: The reply that lists the open proposals, each by its source record`.
- A citation's form for a code comment: `ADR-125: A comment in code or a
  test is a citation and nothing else`, beside `SG-2`, with no edge between
  (`BR-66` gives a decision none to a style guide record).

### Restated, with an edge to the source

The edge carries a change to the restating record, so these are not the
ruled fault; each still says a thing twice.
- `BR-75: A term belongs to one bounded context` restates `DD-40 §v4: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`.
- `BR-78: A proposal has a title` restates `DD-43 §v1: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`.
- `UC-101 §1: Send a proposal` lists what `IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`
  and `IO-78: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` hold.
- `UI-38` restates `SG-3`'s second item ("with what that step or extension
  says under it") and shows a card in `SG-1`'s form, and cites both.

### Outside the records

AGENTS.md's "Citing a record" and "Framing a question" restate `SG-1`,
`SG-2`, `SG-3` and `UI-38`, and its comment rule restates `ADR-125`. It is
no record. rework.org rules it a reification of them that cites none, so it
is not in the tally above.

---

## The size of the work

- **Now, on rulings already made: 12 successors.** `UI-31`, `UI-32`,
  `UI-33`, `UI-34`, `UI-37`, `UI-38`; `UL-58`, `UL-59`, `UL-67`; `BR-60`,
  `BR-81`; `ADR-99` (already slated). They fit in a few proposals grouped by
  change: one citing `SG-2` and `SG-3` (five UI records), one taking
  `UC-104: Answer a question the agent raises` out of `UI-38`, one taking
  behaviour out of three terms, one citing `ADR-114` (two rules), and the
  `ADR-99` successor.
- **After the open questions: up to about 45 more**, most of them in IO
  (up to 13), UL (up to 10 more), UC (up to 10) and the variations and
  shared words of UI and SG. Several answers would also add new style guide
  records, not successors.
