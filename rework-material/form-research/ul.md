# The form of a ubiquitous language record: research

Research only, 2026-12-08. Nothing in the store or the repository changed but
this file. Read against the store as `recs-db` served it on 2026-12-08. It
builds on two knowledge-base entries and does not repeat them:

- `docs/knowledge-base/evans-ubiquitous-language.org` (cited below as [KB-Evans]):
  what Evans, Fowler and Vernon say the language is.
- `docs/knowledge-base/published-glossary-entries-name-the-kind-a-term-is-and-what-sets-it-apart-and-keep-usage-and-behaviour-out.org`
  ([KB-Gloss]): over thirty published definitions, which open on a genus and
  add one difference, and keep usage and behaviour out; and a first reading of
  twelve of this project's terms.

What this file adds: the terminology standards' *entry* (not only its
definition), with its normative status for synonyms and its domain label;
four published glossary formats that keep a refused word in the entry; Vernon's
and Brandolini's practice; the whole standing UL projection measured; and a
candidate form.

## 1. Sources

| Cite as | Source | How reached |
|---|---|---|
| [10241] | ISO 10241-1:2011, *Terminological entries in standards — Part 1: General requirements and examples of presentation*. Free sample (cl. 1 to 4.1, pp. 1–8): https://cdn.standards.iteh.ai/samples/40362/b2a26e88af46434e8ed7c08ed589aa36/ISO-10241-1-2011.pdf | Read first-hand, `pdftotext`. Clauses 6.1–6.9 (the drafting rules for each element of an entry) and Annex A are outside the sample: **not reached**. |
| [1087] | ISO 1087-1:2000, *Terminology work — Vocabulary* | **Secondhand only**: through the "[SOURCE: ISO 1087-1:2000, …]" lines of [10241], which quote and modify its entries. ISO 1087:2019 not reached (ANSI preview refused the download, HTTP 403). |
| [704] | ISO 704 (2000, 2009, 2022), *Terminology work — Principles and methods* | **Not reached**: ANSI previews 403, the university copy needs a login. Its contents are known only from tables of contents (web search): "principle of substitution", intensional definition by genus and differentia, circular definitions. The substitution principle is quoted here from [10241 §4.1.1 d)], which states it and refers to ISO 704. |
| [Ref] | Evans, *Domain-Driven Design Reference*, 2015, CC BY 4.0 | Through [KB-Evans] and [KB-Gloss]; not refetched. |
| [IDDD] | Vernon, *Implementing Domain-Driven Design*, 2013, ch. 1, InformIT excerpt: https://www.informit.com/articles/article.aspx?p=1944876&seqNum=3 | Fetched through a summarizing tool; quotes checked against [KB-Evans], which quotes the same lines. *DDD Distilled* **not reached**. |
| [IES] | Brandolini, *Introducing EventStorming*, Leanpub, © 2015–2021, free sample: https://s3.amazonaws.com/samples.leanpub.com/introducing_eventstorming-sample.pdf | Read first-hand, `pdftotext`, pp. 14–15. |
| [Brand] | "'I open Pandora's box' — An interview with Alberto Brandolini", codecentric blog: https://blog.codecentric.de/alberto-brandolini-domain-driven-design-eventstorming | Read first-hand (HTML). |
| [BCC] | ddd-crew, Bounded Context Canvas, CC BY 4.0: `README.md`, `tools/yaml-version/bounded-context-canvas.schema.json`, `tools/yaml-version/examples/payments.yaml`, https://github.com/ddd-crew/bounded-context-canvas | Read first-hand (raw files). |
| [ddd-ai] | ddd-crew, `ai-ddd-prompts-and-rules`, `rules/domain-terminology-mismatch/domain-terminology.mdc`, CC BY-SA 4.0 | Read first-hand. Its last line is an instruction addressed to coding assistants; it was read as data and not followed. |
| [MP-form] | Matt Pocock, `skills`, `skills/engineering/domain-modeling/GLOSSARY-FORMAT.md`, MIT: https://github.com/mattpocock/skills | Read first-hand (raw). |
| [MP-gloss] | same repository, `GLOSSARY.md` (the project's own glossary, written in that format) | Read first-hand. |
| [MP-post] | "The /domain-modeling Skill", aihero.dev: https://www.aihero.dev/skills-domain-modeling.md | Read first-hand. |
| [wai] | wai, "Ubiquitous Language": https://charly-vibes.github.io/wai/concepts/ubiquitous-language.html | Read first-hand (HTML). |
| [livt] | livt, `ubiquitous/*.md`, MIT: https://github.com/boykush/livt | Read first-hand (raw). Japanese; translations here are mine. |

Not reached as well: IEC Electropedia (the IEV, a large public vocabulary that
marks deprecated terms; HTTP 403 from both curl and the fetch tool); the
printed glossary of Evans 2003 (as in [KB-Gloss]).

## 2. What the sources give

### 2a. A terminological entry in a standard [10241]

ISO 10241-1 defines its own terms in the form it prescribes, so its clause 3
is a set of real entries. Whole, as printed (page furniture removed):

```
3.2.5
mixed order
mixed arrangement
order of terminological entries (3.1.2) according to the preference of the
standardizing body, grouped under headings reflecting the underlying concept
system (3.2.3)

[SOURCE: ISO 1087-1:2000, 3.7.12, modified — … In this part of ISO 10241,
"mixed order" is specified as the preferred term and "mixed arrangement" as
the admitted term.]
```

```
3.3.1
domain
subject field
field of special knowledge

Note 1 to entry: The borderlines of a domain are defined from a
purpose-related point of view.
…
Note 3 to entry: If a domain is subdivided, the result is again a domain
albeit at a higher level of detail.
…
[SOURCE: ISO 1087-1:2000, 3.1.2, modified — In this part of ISO 10241,
"domain" is specified as the preferred term and "subject field" as the
admitted term. Notes 2 to 4 to entry have been added.]
```

```
3.4.1.3.3
deprecated term
<terminology standardization> synonymous term (3.4.1.1.2) for a preferred
term (3.4.1.3.1), but rated as undesired by a standardizing body

Note 1 to entry: There can be more than one deprecated term. …
```

```
3.4.1.4
homograph
designation (3.4.1.1.1) having the same written form as another designation
representing a different concept (3.2.1)

EXAMPLE 1 The homographic term "die" as a noun represents different concepts
in the domains of manufacturing, integrated circuits and table-top games.
```

```
3.4.2.1
definition
representation of a concept (3.2.1) by a descriptive statement which serves
to differentiate it from related concepts
```

The principle the entries serve [10241 §4.1.1]:

> In terminology work, a basic principle is that one designation (i.e. term,
> symbol or appellation) corresponds to one concept and only one concept
> corresponds to one designation in a given domain or subject in a given
> language.

> a) every effort shall be made to avoid use of a single term for multiple
> concepts and multiple terms for a single concept, […]
> c) only the concepts relevant to the domain, subject or scope of the
> standard shall be defined, and
> d) the form of a definition shall be such that it can replace the term in
> context (i.e. principle of substitution).

And the normative status of a word [10241 §3.4.1.3, Note 1]: "The normative
status of a term is one of three types: preferred term, admitted term or
deprecated term."

### 2b. Evans: the definitions and the context map [Ref, via KB-Evans, KB-Gloss]

> ubiquitous language A language structured around the domain model and used
> by all team members within a bounded context to connect all the activities
> of the team with the software.

> bounded context A description of a boundary (typically a subsystem, or the
> work of a particular team) within which a particular model is defined and
> applicable.

Evans gives no entry form. He names the boundary in the language ("Name each
bounded context, and make the names part of the ubiquitous language", Context
Map, p. 29) and calls two words for one concept "duplicate concepts" and one
word for two "false cognates" (ch. 14).

### 2c. Vernon: the glossary keeps the words that lost [IDDD]

> Create a glossary of terms with simple definitions.
>
> List alternative terms including the ones that show promise and the ones
> that didn't work, and why.

> There is one Ubiquitous Language per Bounded Context.

His Table 1.5 sets three ways of saying one thing side by side, as a test of
the language: "Who cares? Just code it up." / "We give flu shots to
patients." / "Nurses administer flu vaccines to patients in standard doses."

### 2d. Brandolini: a definition is the precise meaning in one conversation [IES pp. 14–15; Brand]

> When new terms arise, and the discussion shows that they have an exact
> meaning in that context, I start capturing key term definitions on a special
> sticky note and place them just below the normal flow.
>
> It won't be a Wikipedia-ready definition: just the precise meaning of that
> term in that specific conversation.

> Some orange stickies are duplicated: probably somebody had the same idea,
> others look alike but with slightly different wordings. We keep them all, for
> the moment. We'll choose the perfect wording later, once we have some more
> information available.

> The language itself cannot be trusted: terms are ambiguous in their nature,
> different people will have a different interpretation for the same word.
> [Brand]

Brandolini gives no entry form either. He gives the moment a term is
written (when the discussion shows an exact meaning) and its scope (that
context).

### 2e. ddd-crew: the term inside its bounded context's canvas [BCC]

The canvas asks: "What are the key domain terms that exist within this
context, and what do they mean?" The YAML schema allows "a term with an
optional definition, or just a term": two fields, `term` and `definition`.
Its one worked example, the Payments context, whole:

```yaml
ubiquitous_language:
  - term: Payment Intent
    definition: The intention to collect a specific amount for one order, before the customer has authorized it.
  - term: Authorization
    definition: Funds reserved on the customer's payment method but not yet transferred.
  - term: Capture
    definition: Transfer of previously authorized funds to the merchant.
  - term: Chargeback
    definition: A payment reversed by the customer's bank after a dispute.
```

On the same canvas the rules are apart from the terms, under
`business_decisions`: "Payments are captured only when the order ships;
authorizations expire after 7 days." The term "Capture" does not say when a
capture happens.

### 2f. ddd-crew: a superseded term [ddd-ai]

```
<term-mapping>
    <old-term>Pineapple</old-term>
    <new-term>Ananas</new-term>
    <status>superseded</status>
    <description>The term "Pineapple" has been superseded by "Ananas" due to peer pressure online.
</term-mapping>
```

The refused word, the word that replaced it, a status, and the reason.

### 2g. A glossary format with refused words [MP-form, MP-gloss, MP-post]

The format, as given:

```md
**Invoice**:
A request for payment for an **Order**, sent to its **Customer** after delivery.
_Avoid_: Bill, payment request

**Customer**:
A person or organization that places an **Order**.
_Avoid_: Client, buyer, account
```

Its rules: "Be opinionated. When multiple words exist for the same concept,
pick the best one and list the others under `_Avoid_`." "Keep definitions
tight. One or two sentences max. Define what it IS, not what it does." "Bold
other glossary terms inside a definition. When a definition mentions another
term, write it as `**Order**`, and let the sentence around it say how the two
relate." "Only include terms specific to this project's context."

Real entries from the repository's own glossary:

```md
**Issue**:
A single tracked unit of work inside an **Issue tracker**: a bug, task, spec, or slice produced by `to-tickets`.
_Avoid_: ticket (use only when quoting external systems that call them tickets, or for a **Decision ticket**, see below)

**Triage role**:
A canonical state-machine label applied to an **Issue** during triage (e.g. `needs-triage`, `ready-for-afk`). Each role maps to a real label string in the **Issue tracker** via `docs/agents/triage-labels.md`.
```

and two sections after the terms:

```md
## Relationships

- An **Issue tracker** holds many **Issues**
- An **Issue** carries one **Triage role** at a time

## Flagged ambiguities

- "backlog" was previously used to mean both the *tool* hosting issues and the *body of work* inside it. Resolved: the tool is the **Issue tracker**; "backlog" is no longer used as a domain term.
```

The post reports the failure the format suffers in use: "Left unchecked,
models treat 'write to `GLOSSARY.md`' as permission to persist every answer
you give, and the file turns into a running spec. This is the most-reported
problem with the skill", and "an unreviewed, agent-authored glossary is worse
than none".

### 2h. One file per bounded context, with anti-terms and related terms [wai]

```md
# Orders Context
## Order
**Definition:** A customer's confirmed intent to purchase one or more items.
**Anti-terms:** Do not use "cart" or "basket" — those refer to the pre-checkout state, not a confirmed order.
**Related:** Line Item, Fulfillment, Cancellation
```

"Each file records the preferred term, a concise definition, discouraged
synonyms or anti-terms, and related terms."

### 2i. One file per term [livt]

```md
---
name: 定式化
---

[発見](livt://ubiquitous/bdd/discovery)で見つけた具体例を、誰が読んでも同じ振る舞いに読める文書にすること。…
具体例には、ルールの振る舞いを示すのに要ることだけを残し、画面の文言は入れない。BDD の Formulation にあたる。
```

My translation: "Formulation. Making the concrete examples found in
[Discovery] into a document that anyone reads as the same behaviour. … The
examples keep only what is needed to show the rule's behaviour, and no screen
wording. It corresponds to BDD's Formulation." The folder (`bdd/`, `usm/`)
groups terms by the method they come from; each file is one term, its name in
front matter, its definition the body, its neighbour linked.

## 3. What the examples share

| Section | What it holds | ISO [10241] | Vernon | ddd-crew canvas | Pocock | wai | Required? |
|---|---|---|---|---|---|---|---|
| The term | the preferred word, as spelled | preferred term, first | yes | `term` | bold heading | `## Order` | everywhere |
| Its bounded context | where the word means this | `<domain>` label before the definition, only when the entry's domain differs from the standard's | "one language per bounded context" | the canvas the term is on | the `GLOSSARY.md` the term is in | the context file | everywhere, but nearly always given by *where* the entry is, not in the entry |
| Definition | genus and difference, one statement | yes; must replace the term in context | "simple definitions" | `definition`, optional | "one or two sentences … what it IS" | `Definition:` | ISO, Pocock, wai: required; canvas: optional |
| Refused words | words for the same concept, not to be used | admitted and deprecated terms, in the entry, after the preferred term | "alternative terms … the ones that didn't work, and why" | none | `_Avoid_:` | `Anti-terms:` | none requires one; ISO, Vernon, Pocock, wai give a place for it |
| Why refused | the reason | in the SOURCE note | "and why" | — | in "Flagged ambiguities", once | inline ("those refer to the pre-checkout state") | optional where given |
| Edges to other terms | the other terms the definition uses | cross-reference numbers in brackets, "(3.1.2)" | — | — | bold, "let the sentence say how the two relate" | `Related:` list | ISO and Pocock: every term used is marked |
| Example | an instance | `EXAMPLE` | — | — | inline "(e.g. …)" | — | optional |
| Note | a fact about the concept, not part of the definition | `Note n to entry` | — | — | a second sentence | — | optional |
| Provenance | where the definition came from | `[SOURCE: …]` | — | — | — | — | ISO only |

Where the sources agree:

- **One statement of what the thing is**, genus first. [KB-Gloss] settles
  this; [10241]'s own entries ("field of special knowledge", "synonymous term
  for a preferred term, but rated as undesired") follow it.
- **The definition substitutes for the term** [10241 §4.1.1 d)]. This is
  a test the other sources do not state, and it decides the part of speech:
  "order of terminological entries according to …" can stand where "mixed
  order" stands.
- **The bounded context is where the entry sits**, not a sentence of it. ISO
  writes a `<domain>` label only for an entry whose domain differs from the
  rest; the canvas, Pocock and wai put the term in its context's file.
- **Each other term the definition uses is marked as a term** (ISO's
  "(3.1.2)", Pocock's bold, git's links in [KB-Gloss]).
- **Rules, behaviour and design are elsewhere.** The canvas keeps rules under
  "Business Decisions"; Pocock: "what it IS, not what it does", and his post
  reports the glossary decaying into a spec when this slips.

Where they disagree:

- **Refused words.** ISO keeps a synonym in the entry and grades it:
  *admitted* (may be used) or *deprecated* (should not be). Vernon, Pocock,
  wai and [ddd-ai] keep only the deprecated kind. The EventStorming glossary
  in [KB-Gloss] lists accepted synonyms ("A policy can also be named a
  reactor…"). This project's `BR-62: A concept goes by one term` ("Each
  concept has one term and no synonym") leaves only ISO's deprecated kind.
- **A refused word is not always a synonym.** wai's "cart" and "basket" are
  refused because they name *another* concept (the pre-checkout state); that
  is a different statement from Pocock's "Client, buyer" for Customer, which
  are the same concept by other names. ISO separates the two: a deprecated
  term is "synonymous"; a word for a neighbouring concept is that concept's
  own entry.
- **Relationships between terms.** Pocock writes them as a section of their
  own ("An Issue tracker holds many Issues"). ISO puts them in the concept
  system and the definitions. Those sentences state cardinality, a fact about
  data, not meaning.
- **Two sentences.** Pocock allows two; Kubernetes ([KB-Gloss]) keeps the
  second in a longer part; ISO puts it in a note to entry, outside the
  definition.

Where I disagree with [KB-Gloss]: its "What the examples share" lists
"synonyms within one context" among what is *left out of the definition*.
That holds for the definition sentence. But ISO, Vernon, Pocock and wai all
keep the refused synonym *in the entry*, beside the definition. Leaving it out
of the entry as well loses the one piece of the entry that tells a writer
which word not to use.

## 4. What a term's record is for, and what it keeps out

A term's record fixes one word to one concept in one bounded context, so that
every other record, the code and the speech can use the word without
translation [KB-Evans]. It says what the thing is, and nothing more.

It keeps out:

| What | Goes in | Source of the line |
|---|---|---|
| What may or must be done to the thing, when, by whom ("Its text stands as written"; "as the record keeper decides") | a business rule | canvas: terms apart from "Business Decisions"; Pocock "not what it does"; [KB-Gloss] OBO; rework.org "nothing about behaviour" |
| The fields of the thing, its type, its invariants as a checked condition, cardinality ("holds many", "one at a time") | a data description | Pocock's "Relationships" are this; `UL-77: Invariant` (Record management) places invariants in a data description |
| How the thing is written in a file or a line (layout, order, prefix, punctuation) | an I/O record | [KB-Gloss] Kubernetes longer part; `IO-83` holds a record's file form |
| How the thing is shown to a person | a UI record | — |
| Which code realizes it, and why a technical word was chosen | an architectural decision | `UL-83: Placement tests` (Record management) second question; [KB-Evans] analysis |
| What the bounded context is for | the bounded context's record | `ADR-115 §Decision: Each term and each bounded context is a record of its own` |
| How a goal is reached with it | a use case | — |
| Where the word came from, who proposed it | the store's own edges (`Proposed by TRF-…`, the supersede lineage) | ISO's SOURCE line has no place in a record's text here |

## 5. This project's standing terms, measured

`./recs-db projection UL` lists 35 standing terms; all 35 were opened with
`show`. Three bounded contexts stand: `BC-1: Proposal context`, `BC-2: Record
management`, `BC-4: Record reification`.

### The shape they already share, unwritten

- **The title is the term**, a word or a noun phrase, first letter capital
  ("Record keeper", "Invalidated sentence"). No other category has a title that
  is not a headline sentence. `BR-82: No two terms of one bounded context are
  spelled alike` reads the title as the spelling.
- **One `belongs_to` edge** to a bounded context, on every term, never in the
  text: ISO's and the canvas's placement exactly. Required by `BR-75: A term
  belongs to one bounded context`.
- **The text is the definition**, one sentence (28 of 35) or two (7), no
  heading, no key, no section.
- **The genus comes first**, and it is a term or a plain word, as in [10241]
  and [KB-Gloss]: "A record that replaces …" (`UL-50: Successor`), "An accepted
  record that is not withdrawn" (`UL-52: Standing record`).
- **Every other term the text uses is cited in double brackets** and has a
  `uses` edge, as `BR-60: A proposed record's text cites in double brackets
  each term it uses and each use case it calls` requires: ISO's "(3.1.2)" and
  Pocock's bold, made into edges. Three older terms (`UL-1: Record`, `UL-6:
  Record keeper`, `UL-15: Term`) predate the rule and cite nothing; `UL-15`'s
  text uses no other term in the store, `UL-1` none either.
- **Homographs across bounded contexts**, as [10241 §3.4.1.4] defines them:
  `UL-60: Accepted` (Record management) and `UL-69: Accepted` (Proposal
  context); `UL-67: Abandoned` (Record management) and `UL-70: Abandoned`
  (Proposal context). Each pair differs in its genus's object (a record, a
  proposal), which is what lets the two stand.
- **No refused word, no example, no note, no relationship section.**

### Where they depart from the sources

1. **No refused word is kept anywhere in the store.** `BR-62: A concept goes by
   one term` refuses synonyms, but the refused words live in `rework.org`
   (line 191: "kind" for category; line 230 "Falsified sentence" for
   Invalidated sentence) and in the superseded records' old titles (`UL-57:
   Realization` → `UL-81: Reification`). ISO, Vernon, Pocock, wai and [ddd-ai]
   keep the refused word in the entry; an agent reading `UL-49: Category`
   (Record management) today cannot learn that "kind" is refused. (A
   superseded term's old title is a record of a *rename*, not of a synonym
   refused while the term stood.)
2. **Behaviour in the definition.** `UL-58: Superseded`, `UL-59: Retired` and
   `UL-67: Abandoned` (Record management) carry "Its text stands as written";
   `UL-67` adds "its identifier stays taken". [KB-Gloss] found this; it still
   stands.
3. **Realization and layout in the definition.** `UL-62: Identifier`: "A
   record's file, heading, projection line and every citation of it carry
   it"; `UL-61: Projection`: "in identifier order"; `UL-64: Title`: "which its
   heading carries after its identifier". ISO would put each in a note or in
   another entry; in this project, in an I/O record.
4. **The substitution test fails on the status terms.** `UL-60: Accepted`
   (Record management) is "The status of a record the record keeper has agreed
   to". Substituted into "an accepted record", it reads "a the-status-of-a-record
   … record". The term is an adjective; its definition is a noun phrase.
   [10241 §4.1.1 d)] requires the definition to replace the term in context.
   The same holds for `UL-56: Proposed`, `UL-58: Superseded`, `UL-59: Retired`,
   `UL-67` and `UL-70: Abandoned`, `UL-69: Accepted`. `UL-51: Withdrawn` ("An
   accepted record that no longer holds") substitutes in "a withdrawn record"
   only by doubling "record". [KB-Gloss] saw that the family has no common
   genus; the substitution test says which way to mend it: either the term is
   the noun ("Accepted status") or the definition is a participle phrase
   ("agreed to by the record keeper"). This is the record keeper's to decide.
5. **Definitions by enumeration.** `UL-72: Record change` lists six acts;
   `UL-78: Edge` lists what an edge joins. ISO allows an extensional
   definition only where the list is closed and short; both lists have grown
   by supersession before (rework.org line 72: "An edge is any edge of the
   graph, a proposal's edges included"). Each new member is a successor of the
   term and of every record that uses it.
6. **The term's own word in its genus.** `UL-74: Agent`: "The LLM agent that
   …". OBO's circularity counter-example in [KB-Gloss]; here "LLM agent" is
   arguably a plain word outside the language, so it is a borderline case.
7. **Two concepts under one term joined by "or".** `UL-80: Citation` (from
   [KB-Gloss]); `UL-81: Reification` ("The code, skill text, or other work")
   is a closed genus with examples, not two concepts.
8. **Purpose in the difference.** `UL-66: Record name`: "what bounds what is
   said to that record and gives its context" ([KB-Gloss]).
9. **An invariant as a second sentence.** `UL-1: Record`: "Every record belongs
   to one category." Kubernetes and ISO both allow such a sentence, outside the
   definition (a longer part, a note). Whether this project allows it, or
   sends it to a business rule, is open (Q3).
10. **Inflected forms are cited as the term.** `UL-72: Record change` cites
    `UL-56: Proposed` with the word "Proposing" and `UL-60: Accepted` with
    "accepting"; `UL-84: Reification map` cites `UL-81: Reification` with
    "reifies". `BR-60` and `IO-81` allow "the words its sentence says". No
    record says which forms of a word a term covers; ISO treats each
    designation as one form.

`IO-83`'s worked example is already a term's text in the form the projection
shares: "The last day on which a [[?quote][quote]] can be accepted."

## 6. A candidate form

**A candidate. The record keeper decides every part of it.** The labels
`Refused:` and `Example:` below are placeholders for wording the record keeper
has not agreed to; see Q1 and Q4.

### Fields and edges, filled first

1. **Title: the term itself**, as the bounded context spells it, first letter
   capital, the rest as in running text. Required. It is the spelling
   `BR-82` and `BR-83` compare, so it holds nothing else. *Why:* every source
   heads the entry with the preferred term.
2. **`belongs_to`: one bounded context.** Required (`BR-75`). Never named in
   the text. *Why:* ISO, the canvas, Pocock and wai all place the context by
   where the entry sits.
3. **`uses`: each term the text cites.** Required where the text cites one
   (`BR-60`). Each must belong to the same bounded context or be reachable by
   `UL → UL` edges (the direction table, rework.org line 72).

### Text, in the order the writer fills it

4. **The definition.** Required. One sentence. It opens on the genus: a term of
   the bounded context, cited, or a plain word that is no term; then the one
   difference that sets this concept apart from its siblings, in a relative
   clause or a participle. It substitutes for the term in a sentence that
   uses it: an adjective term is defined by a participle or adjective
   phrase, a verb term by a verb phrase, a noun term by a noun phrase. It does
   not contain the term's own word. It states no behaviour, no rule, no
   layout, no realization, no purpose. *Why:* [10241 §4.1.1 d)], [KB-Gloss]
   throughout, Pocock "what it IS".
5. **A second sentence, only for a characteristic every instance has and the
   definition implies.** Optional, at most one. *Why:* ISO's note to entry and
   Kubernetes's invariant; kept only if Q3 allows it.
6. **`Refused:` the words refused for this concept**, each in double quotes,
   each with one clause saying why: either "the same concept" or the term it
   names instead, cited. Optional; written whenever a word was offered and
   refused for this concept, or a superseded spelling is still heard. *Why:*
   ISO's deprecated term; Vernon's "the ones that didn't work, and why";
   Pocock's `_Avoid_`; wai's anti-terms with a reason; and `BR-62` has nothing
   to point an agent at today.
7. **`Example:` one instance**, named with a made-up value. Optional; only
   where the genus is abstract enough that a reader cannot picture an
   instance. *Why:* ISO's `EXAMPLE`; OBO in [KB-Gloss] keeps examples out of the
   definition but in the entry.

What recs-db could refuse, if Q5 makes the form enforced: a text with no
sentence before `Refused:`; a refused word spelled like a standing term of the
same bounded context (it would contradict `BR-62` and `BR-82`); a refused word
spelled like the term's own title. The other checks (genus first, no
behaviour) are the writer's and the reviewer's, not recs-db's.

### Worked examples (invented domain: a tool-hire shop; invented prefixes)

The bounded context: `X-2: Hire desk`.

```org
* ?hire Hire
:PROPERTIES:
:KIND: UL
:BELONGS_TO: X-2
:USES: X-5
:END:
An agreement by which a [[X-5][customer]] takes one tool away for a set number of days.

Refused: "rental" (the same concept); "loan" (the same concept).
```

```org
* ?due Overdue
:PROPERTIES:
:KIND: UL
:BELONGS_TO: X-2
:USES: ?hire; X-9
:END:
Still out after the last day of its [[?hire][hire]].

Refused: "late" (the same concept); "lost" (a tool never returned, which [[X-9][written off]] names).
```

The second shows the adjective case: "an overdue drill" reads "a drill still
out after the last day of its hire". Its `Refused:` line names two kinds of
refusal, a synonym and a word for another concept, and cites the term for the
second, so its `uses` lists X-9 as well. Neither says when a hire becomes
overdue to the hour, or what happens to an overdue hire: those are business
rules that cite "Overdue".

## 7. Open questions for the record keeper

- Q1. Does a term's record keep the words refused for its concept, and under what label (`Refused:` here is a placeholder)?
- Q2. Is a word refused because it names a *different* concept (wai's "cart") written in the term's record, or only in that other concept's record?
- Q3. May a term's text carry one sentence beyond the definition, a characteristic every instance has, such as `UL-1: Record`'s "Every record belongs to one category"?
- Q4. May a term's record carry an example of an instance, and under what label?
- Q5. Does recs-db read and enforce the term's form, which changes `IO-83`'s "a record of any other category has no fields and no sections"?
- Q6. Must a term's definition substitute for the term in a sentence, which would give the status terms (`UL-56`, `UL-58`, `UL-59`, `UL-60`, `UL-67`, `UL-69`, `UL-70`) successors?
- Q7. Which forms of a word does a term cover: does `UL-56: Proposed` cover "propose" and "proposing", as `UL-72: Record change` cites it today?
- Q8. Is a definition by a list of members (`UL-72: Record change`, `UL-78: Edge`) allowed, given that each new member supersedes the term and every record that uses it?
- Q9. Where do the realization sentences now in `UL-62: Identifier`, `UL-61: Projection` and `UL-64: Title` go when those terms take successors: an I/O record each, or nowhere?
- Q10. The project has no word for a term's refused word (ISO's "deprecated term"); does it need one, or does a plain description do?
