# Notes: A record's title is short and tells a reader why and when to open the record

## What is proposed

From rework.org, the ruling "A record's title (record keeper, 2026-12-09)" and
the ruling under it, option (b). Sources: `rework-material/form-research/titles.md`
and the six knowledge base entries of commit 2ca5f66 it cites. One proposal,
`proposal.org`, source record `?title-rule`: one new business rule. No
successor, no move, no retirement.

Every record named below was opened with `./recs-db show` before it was cited.

## The rule

`?title-rule: A record's title is short and tells a reader of its category why and when to open it`,
in the form of `IO-74: A business rule's text opens with its rule and numbers its examples`.

    Rule: A record's title is short and tells a reader of its category why and when to open it.

The title is the rule's sentence, as the standing business rules have it
(`BR-78: A proposal has a title`, `BR-85: A record cites another record rather than restate it`).
"A reader" is the ruling's plain word; no term is coined.

Five examples, named "The one where …":
1. a use case titled by its goal, "Renew a loan": holds;
2. a style guide record titled by its headword, "Date": holds;
3. a business rule titled by its rule, "A loan is renewed at most twice": holds;
4. a title that carries its record's reason: breaks the rule, not short;
5. a use case titled "Loans": breaks the rule, a reader cannot tell which goal it holds.

The examples say nothing of a category's title form (a goal, a headword, a
sentence) beyond showing one title of each; the forms are each category's
own decision, by the Parnas ruling, and are left out.

Words: the rule's sentence is 18 words, 84 characters; the whole text, five
examples included, is 325 words.

## Edges, and why

- Uses `UL-1: Record`, `UL-64: Title`, `UL-49: Category` (Record management):
  the rule's sentence says each.
- Uses `UL-61: Projection` (Record management), cited in example 1: the
  examples show the title read where a reader of a category meets it.
- No cites edge. The rule's reason (a title is read away from its text, and
  the reader decides from it alone whether to open the record) is held by
  the knowledge base, not by a record, and a record cannot cite the knowledge
  base. `UC-104 §i3: Answer a question the agent raises` ("wants each record
  referred to by its title: by its identifier alone, one record is impossible
  to tell from another") bears, but
  `BR-66: A record has edges only to its own category and the categories its category points to`
  gives a business rule no edge to a use case.

## What standing records already say of a title (`./recs-db search title`)

Cited rather than restated: none of them is restated in the rule.
- `UL-64: Title`: "The words that state what a record is about, which its
  heading carries after its identifier." Agrees with the rule.
- `UL-1: Record`: "A short statement of one truth about a system, with an
  identifier and a title that states its substance." See the contradiction
  below.
- `UL-66: Record name`, `UL-65: Reference`: a title with its identifier bounds
  what is said to a record; a reference may be by title. Agree.
- `ADR-113 §Decision: Every change to what an accepted record says supersedes it`:
  a title change is a successor. So bringing a standing title under the rule
  takes a successor each.
- `IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`:
  `title = 1*(VCHAR / SP)`, and the writer "writes each heading … on one
  line, however long it runs". A layout rule, not a length allowance; no
  contradiction, but it is the one place a title's form is written for every
  category.
- `DD-40 §v1: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`:
  the title is not empty. Agrees.
- `SG-5: Candidate mark`, `SG-6: Reference to a record`, `SG-8: A proposed record's section`:
  how a title is written in a reply. Agree.
- `A proposal has a title`, and the proposal file's and the proposal's own I/O and data description records: a proposal's title, not a record's.

## Contradiction found

`UL-1: Record` says a record's title "states its substance". Read as "names
what the record is about", it agrees; read as "states the decision", it
contradicts the ruling's name form for style guide, UI, I/O and data
description records, and the standing `SG-4: Question card` to
`SG-8: A proposed record's section` already break it. It does not contradict
this rule's sentence, so the proposal leaves it out; a successor of `Record`
would move the edges of its 243 citers. A choice for the record keeper (below).

## Where each category's title form could be held

| Category | Title form the ruling gives | Standing record holding the category's form, which could carry it |
|---|---|---|
| Use case (UC) | a goal | `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines` (the text's form only) |
| Business rule (BR) | a sentence | `IO-74: A business rule's text opens with its rule and numbers its examples` (the text's form only) |
| Architectural decision (ADR) | a sentence | `IO-75: An architectural decision's text holds its context, decision and consequences, in that order` (the text's form only) |
| Data description (DD) | a name; the text's first sentence states the decision | `IO-82: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` (the text's form only) |
| UI | a name; the text's first sentence states the decision | no form record yet |
| Style guide (SG) | a name; the text's first sentence states the decision | no form record yet |
| I/O (IO) | a name; the text's first sentence states the decision | no form record yet |
| Performance (PERF) | the ruling gives none | no form record yet (no standing PERF record) |
| Term (UL) | the word | no form record yet |
| Bounded context (BC) | the word | no form record yet |

Each of the four that exists governs the text, and says nothing of the
title, which `A record in a file is a heading …` places in the heading. None is drafted here.
`UC-108 §1: Draft a record in its category's form` names the same four, and
`ADR-127 §Consequences: Ship the system as skills` hangs each category's
template and examples, as attachments, on "the record that gives the
category's form".

## For the record keeper to decide

1. Where each category's title form goes: (a) a successor of each of the four
   text-form records above adding a title line, and a new form record
   for each of the other six; (b) a new record per category for its title
   alone, apart from its text's form; (c) `A record in a file is a heading …`, which already holds the
   title for every category, though that holds ten decisions in one place.
2. The ruling gives no title form for a performance record (titles.md:
   Planguage's tag, Cockburn's use case name, or Volere's sentence).
3. `Record` (Record management) "a title that states its substance": keep it, read as
   "names what it is about", or a successor (243 citers' edges move).
4. "Short" carries no number. The sources give GOV.UK's 65 characters and
   per-category word ranges; a number would be per category, in its form.
   The rule's own title is 84 characters, against a business rule median of
   52; a shorter one loses a part of the ruling (e.g. "A record's title
   tells a reader of its category why and when to open it", 72, drops "short").
5. No record holds the rule's reason (a title is read away from its text,
   and the reader decides from it alone whether to open it). It could be an
   architectural decision the rule cites, as `A record cites another record rather than restate it` cites
   `ADR-126: Make each change to the system in one record, and find what it affects through the graph`.
6. The standing titles that break the rule (49 of 88 over 65 characters,
   titles.md §3) take successors, the open item in rework.org; not here.

## check form

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/title-rule/proposal.org`:
```
The change would be applied; nothing was written.
```
