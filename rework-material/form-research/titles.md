# A record's title: what the sources give for each category, against this project's standing titles

Research for the record keeper's question of 2026-12-09 (`rework.org`, under
the style guide records): what a record's title should be, and whether a
style guide record is titled by a headword ("The question card"). Every
title below is a candidate; nothing here is a record change.

The sources are in six knowledge base entries, written for this question:

- [KB-for] `docs/knowledge-base/a-title-stands-in-for-its-text-and-a-reader-decides-from-it-alone-whether-to-open-the-text.org`
- [KB-UC] `docs/knowledge-base/use-case-sources-name-a-use-case-by-the-primary-actors-goal-as-a-short-active-verb-phrase.org`
- [KB-ADR] `docs/knowledge-base/adr-sources-title-a-decision-by-a-short-phrase-that-names-the-choice-and-madr-asks-it-to-carry-both-problem-and-solution.org`
- [KB-BR] `docs/knowledge-base/business-rule-and-performance-sources-head-a-requirement-by-its-one-sentence-statement-or-by-a-short-name-beside-it.org`
- [KB-name] `docs/knowledge-base/sources-name-a-term-a-bounded-context-a-data-item-and-a-format-by-the-word-for-the-thing-and-say-what-it-is-under-the-name.org`
- [KB-SG] `docs/knowledge-base/style-guides-and-design-systems-head-an-entry-with-a-headword-that-names-what-it-governs-and-say-when-to-use-it-in-the-first-sentence.org`

They build on entries already there, which they cite rather than redo:
`Published style guide entries state one rule under a headword, in a sentence or two, with an example`,
`Nygard Architecture Decision Records — Reference`,
`Published ADRs state the forces a decision answers, the one choice made, and what that choice brings`,
`Published business rules are one short sentence in the domain's words, and their examples sit either side of the rule`,
`Cockburn Use Cases — Reference`, and the form research in this folder
(`ui.md`, `bc.md`, `ul.md`, `sg-css-patterns.md`, `sg-tokens-content.md`).

The terms the title is spoken of with:
- `UL-64: Title` (Record management): "The words that state what a record is about, which its heading carries after its identifier."
- `UL-1: Record` (Record management): "A short statement of one truth about a system, with an identifier and a title that states its substance."
- `UL-66: Record name` (Record management): "A record's identifier and its title, together"

## 1. What a title is for

[KB-for]: a title is read away from its text, in a list, a search result or
a table of contents, and the reader decides from it alone whether the text
holds what they need (information scent). So the sources ask it to make
sense on its own, to be specific, to put its meaning-carrying words first,
to be short (GOV.UK: 65 characters; NN/g: 40 to 60 for a page title), to be
unique beside its neighbours, and not to name its own category. A name
describes; an identifier stays (Ambler, Constantine and Lockwood, Gilb). The
sources part on one point: NN/g's better headline states a fact ("Birds Heal
PTSD"), while documentation guides name the task or topic ("How to dispose
of hazardous waste"). MADR asks an ADR's title for both the problem and the
answer.

In this project the projection is the list a title is read in: `./recs-db
projection KIND` prints the record names of a category, and each citation
carries the title. The record keeper's view (a headline, one sentence for
the record's one decision, short, saying why and when to open the record)
is the fact-headline side of that split, and the business rule and ADR
sources' side; the term, context, data, format, style guide and interface
sources take the name side.

## 2. The title form per category

Sampled with `./recs-db projection KIND` on 2026-12-09, standing records
only (no category has proposed records). Words are counted on the title
after `ID: `, split at spaces; characters likewise.

| Category | The title form its sources give | Sources | Standing titles: count; words min / median / max; characters median; over 65 characters | How they compare |
|---|---|---|---|---|
| Use case | The primary actor's goal as a short active verb phrase, verb and direct object, 2 to 6 words | [KB-UC]: Cockburn, Constantine and Lockwood, Jacobson | 15; 3 / 4 / 7; 27; 0 | Match: every title is a verb and its object |
| Business rule | The rule's one-sentence statement (Gherkin `Rule:`, SBVR, Ambler's summary), or a short name beside it (SBVR's optional Name, Ambler's Name) | [KB-BR]; `Published business rules are one short sentence …` | 24; 5 / 9 / 18; 52; 8 | Match: each title is the rule as a sentence; the longest run past Ambler's 15 words |
| UI | A view named by the task it serves or the contents it holds, in the domain's words; a component by a noun; 1 to 3 words | [KB-SG]: Constantine and Lockwood, GOV.UK Design System; `ui.md` | 8; 6 / 12 / 18; 65; 4 | Partly: a noun phrase that names the view by its situation ("The reply that …"), but four times the sources' length |
| Style guide | A headword of 1 to 3 words naming what is governed; the rule and when to use it in the first sentence of the text | [KB-SG]; `Published style guide entries state one rule under a headword …` | 3; 20 / 21 / 30; 124; 3 | Depart: each title is the whole rule as a sentence; its subject is the headword |
| I/O | The name of the item or format (IEEE 830's "Name of item"; RFC titles of 5 to 7 words; ABNF rule names), its purpose in a separate description | [KB-name]: IEEE 830, RFC 7322, RFC 5234 | 13; 12 / 20 / 40; 117; 11 | Depart: each title is a sentence stating the format's content |
| Data description | The name of the type or data item, a noun; the sentence of what it is under the name | [KB-name]: IEEE 830, Lean, Constantine and Lockwood | 8; 13 / 18.5 / 23; 99; 7 | Depart: each title is the definition as a sentence |
| Performance | A tag from the general to the particular with the purpose in its own line (Planguage); or the use case's name it is keyed to (Cockburn); or a one-sentence requirement with a number (Volere) | [KB-BR]; `Cockburn's performance requirement is a time and frequency target on one use case` | 0 | No standing record |
| Ubiquitous language term | The term itself, as the context spells it; one sentence of what it is under it | [KB-name]: Kubernetes glossary, Volere, Evans; `ul.md` | 36; 1 / 1 / 2; 9; 0 | Match |
| Bounded context | The context's name, a noun phrase that joins the ubiquitous language; its purpose in a few sentences under it | [KB-name]: Evans, the bounded context canvas; `bc.md` | 3; 2 / 2 / 2; 17; 0 | Match |
| ADR | A short phrase naming the choice: a noun phrase (Nygard) or an imperative stating the answer (MADR, published records), 2 to 7 words; MADR asks for problem and solution both | [KB-ADR]; `Nygard Architecture Decision Records — Reference` | 32; 5 / 11.5 / 39; 65.5; 16 | Form matches for 23 imperatives; 9 are declarative statements; length runs past every published example |

### Notes per category

**Use cases.** `UC-101: Send a proposal` (3 words) to
`UC-94: Validate a proposal against the standing records` (7). Each is Cockburn's
"<verb> <direct object>" in the present tense; the object is qualified, as
Constantine and Lockwood ask, where a bare noun would fit more than one
thing ("an accepted record" in `UC-96: Supersede an accepted record` and
`UC-107: Retire an accepted record`).

**Business rules.** `BR-78: A proposal has a title` (5) to
`BR-86: A proposed record's text cites in double brackets each term it uses and each use case it calls` (18).
Fourteen of the 24 open "A"; each is a declarative sentence, the
`Rule:` line's substance. `A proposal has a title` and its `Rule:` line
("Every proposal has a title, as … gives") differ only by the citation; the
title is Gherkin's `Rule:` line and Ambler's Name at once.

**UI.** `UI-43: The reply that shows a proposal` (6) to
`UI-42: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` (18).
All eight are "The reply …", a noun and a clause naming the situation the
reply serves. The sources' view names are shorter and name the task or
contents ("Review/Modify Dialog"); a reply named by its situation is closer
to GOV.UK's error message headings, measured in `ui.md`.

**Style guide.** `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then` (20),
`SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` (21),
`SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant` (30).
Each opens on its headword ("A question card", "A citation", "A reply") and
goes on to state the whole rule; no source read does that (section 3).

**I/O.** `IO-74: A business rule's text opens with its rule and numbers its examples` (12) to
`IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` (40, 204 characters).
Each is a statement of what the format holds; the sources title a format by
what it is and where it is used ("Problem Details for HTTP APIs") and name
each part by a noun.

**Data descriptions.** `DD-36: A category is one of the kinds of record, named by its prefix` (13) to
`DD-42: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to` (23).
Each is the definition, "A [thing] is …"; the sources put that sentence
under a name ("Name of item; Description of purpose"; a Lean type and its
docstring).

**Terms and bounded contexts.** `UL-15: Term` to `UL-84: Reification map`
(1 to 2 words); `BC-1: Proposal context`, `BC-2: Record management`,
`BC-4: Record reification` (2 words each). Both match the sources: the
title is the name; the text is the sentence of what it is or what it serves.

**ADRs.** `ADR-127: Ship the system as skills` (5) to
`ADR-124: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` (39, 226 characters).
Twenty-three open on an imperative, MADR's form (`ADR-98: Write the knowledge base in org`).
Nine are declarative statements, which no ADR source gives as a title form:
`ADR-89: The agent speaks in the ubiquitous language`,
`ADR-113: Every change to what an accepted record says supersedes it`,
`ADR-114: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`,
`ADR-115: Each term and each bounded context is a record of its own`,
`ADR-119: The code reification skills are a prototype adapted from superpowers`,
`ADR-121: The skills and AGENTS.md keep their citations in a reification map`,
`ADR-122: The system lives apart from any project that uses it`,
`ADR-123: A plan keeps the citations it was written with` and
`ADR-125: A comment in code or a test is a citation and nothing else`.
`Migrate the records once …` names four actions after its colon; every
published title names one choice.

## 3. Where the sources part, for the record keeper's question

- **A sentence or a name.** The record keeper's headline (one sentence for
  the one decision) is what NN/g asks of a headline, and what business rule
  sources (Gherkin, SBVR, Ambler) and MADR's imperative titles give. Term,
  context, data, format, style guide and interface sources give a name of
  one to seven words, and put the sentence in the text's first line.
- **Why and when to open.** In the name form, the first sentence of the text
  says when to use the thing (GOV.UK's "When to use this component"), and
  the reader reads the heading and that sentence together. In the sentence
  form the title carries the rule, and a reader may need nothing more
  (NN/g: the headline is "often … the ONLY thing people read").
- **Length.** Every source asks for short. Published examples: use cases 2
  to 6 words, ADRs 2 to 7, business rule names up to 15, style guide
  headwords 1 to 3, format titles 5 to 7. GOV.UK's cap is 65 characters:
  49 of the 88 standing titles in the business rule, UI, style guide, I/O,
  data description and ADR categories run over it; none of the 54 use case,
  term and bounded context titles does.
- **The headword as the subject.** Every standing style guide title already
  opens on its headword ("A question card …"), so the headword form and the
  sentence form differ by whether the rest of the sentence stays in the
  title.

## 4. Candidate titles for the five style guide records

The five records are the four in `sg-split-texts.md` and the fifth that
`rework.org` added on 2026-12-09 ("A section of a record a proposal proposes
is referred to by its handle, its section and its title"; the quoting
record also covers a retirement's reason, by the ruling of the same day).
Each gets a headword form and a sentence form. Every title here is a
candidate.

Words are checked against `./recs-db projection UL` (36 terms). A word
marked † is not a term of the ubiquitous language and needs the record
keeper's agreement before it goes into a title. The terms used:
- `UL-1: Record` (Record management)
- `UL-56: Proposed` (Record management)
- `UL-62: Identifier` (Record management)
- `UL-63: Section` (Record management)
- `UL-64: Title` (Record management)
- `UL-65: Reference` (Record management), for "refers" and "referred to"
- `UL-80: Citation` (Record management), for "cites" and "cited"
- `UL-75: Retirement` (Proposal context), whose text holds "the reason the proposal gives"
- `UL-76: Handle` (Proposal context)

"Rule" is the word of the business rule category, not a term; "(candidate)"
is the mark the second record defines, not a term.

### 1. The question card (succeeds `A question card illustrates the rule in the situation as a named case played out in Given, When and Then`)

| Form | Title (candidate) | Words | Needs agreement |
|---|---|---|---|
| Headword | Question card† | 2 | "question card"† |
| Sentence | A question card† is one named† case† in Given†, When† and Then† | 12 | "question card", "named case", "Given, When and Then" |
| Sentence, from `sg-split-texts.md` | A question card plays out one named case of the rule as its name, a Rule line, Given, When and Then, in that order | 24 | as above, and "Rule line" |

"Question card" is in the title of the standing record and in `UI-44: The reply that brings the record keeper a question`
("the example that illustrates the rule in the situation, as … gives"), but
the ubiquitous language does not define it. "Given, When and Then" are
Gherkin's keywords as the card writes them.

### 2. The "(candidate)" mark (new)

| Form | Title (candidate) | Words | Needs agreement |
|---|---|---|---|
| Headword | The candidate† mark† | 3 | "candidate mark"† |
| Sentence | A title or a word† not yet agreed† is marked† "(candidate)" | 11 | "word", "agreed", "marked" |
| Sentence, from `sg-split-texts.md` | A rule, a title or a word not yet agreed is marked "(candidate)" after it | 15 | as above, and "rule" |

"Agreed" is the plain word the record keeper's direction uses
(`UL-73: Proposal` (Proposal context) says "submitted together for the record keeper's
agreement"); "Accepted" is the term for a record's status, and a word is not
a record.

### 3. Referring to a record (succeeds `A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`)

| Form | Title (candidate) | Words | Needs agreement |
|---|---|---|---|
| Headword | Reference to a record | 4 | none |
| Sentence | A record is cited the first time it is referred to, and never by its identifier alone | 17 | none |
| Sentence, shorter | A record is cited at its first reference | 8 | none |
| Sentence, from `sg-split-texts.md` | A reply† cites a record and each of its sections the first time it refers to them, and after that never by the identifier alone | 25 | "reply"† |

Every word of the first three is a term or a plain function word. The
shorter sentence drops what the record says of later references; the
longer keeps it.

### 4. Quoting a record's words or a retirement's reason (new)

| Form | Title (candidate) | Words | Needs agreement |
|---|---|---|---|
| Headword | Quote† of a record or a retirement's reason | 8 | "quote"† |
| Sentence | A record's words† and a retirement's reason are quoted† exactly, in a code block† | 14 | "words", "quoted", "code block" |
| Sentence, from `sg-split-texts.md` | A reply quotes a record's own words exactly, in a code block, under the line that refers to them | 19 | "reply", "quotes", "words", "code block", "line" |

"A retirement's reason" uses `Retirement` (Proposal context), whose text is
"An accepted record a proposal would retire, with the reason the proposal
gives".

### 5. A section of a proposed record (new, by the ruling of 2026-12-09)

| Form | Title (candidate) | Words | Needs agreement |
|---|---|---|---|
| Headword | A proposed record's section | 4 | none |
| Sentence | A section of a proposed record is referred to by its handle, the section and its title | 17 | none |

`UI-41: The reply that tells the record keeper why a write rule refused a change`
already writes the form ("a section of it by that handle, the section and
the title, as `?renew §3: Renew a loan` is written"); the record would hold
it once, for every reply that cites it.

### The candidates against the sources

- The headword forms are 2 to 8 words, inside the style guide sources'
  1 to 3 only for "Question card" and "The candidate mark"; the others need
  a preposition to stay inside the terms.
- The sentence forms built only from terms (records 3 and 5) run 8 to 17
  words, against 20 to 30 for the standing style guide titles.
- Records 1, 2 and 4 cannot be titled in the terms alone: each names a
  thing the ubiquitous language does not define (the card, the mark, the
  quote).

## 5. Open for the record keeper

- Whether a style guide record's title is its headword, as every style guide
  and design system source has it, or the rule as a sentence, as the
  standing ones are.
- Whether one form holds for every category (the record keeper's headline),
  or each category takes its sources' form (a name for terms, contexts,
  data, formats, style guide entries and interface views; a sentence for
  business rules; an imperative for ADRs; a verb phrase for use cases).
- Whether "question card", "candidate mark", "quote", "reply", "words" and
  "code block" are agreed as words for titles.
