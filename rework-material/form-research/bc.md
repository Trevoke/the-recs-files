# The form of a bounded context record: research

Research for the record keeper. Nothing here is decided. Retrieved 2026-12-08.

This builds on two knowledge base entries and does not repeat them:
`docs/knowledge-base/published-bounded-context-descriptions-state-the-part-of-the-business-a-context-serves-and-hold-its-language-inside-the-context.org`
(below: "the KB entry") and `docs/knowledge-base/evans-ubiquitous-language.org`.
The KB entry already quotes Evans's definitions, Vernon's definition, the
canvas's Name, Purpose and Ubiquitous Language sections with the Scoring and
Payments purposes, Context Mapper's insurance contexts, and Microsoft's guide.
What this file adds: the canvas's other sections, with both worked examples
quoted whole; the canvas's earlier version; Evans's context map and its
relationship patterns; how Context Mapper keeps relationships apart from the
contexts; one more published set of descriptions (Lakeside Mutual); and a
measure of the store as it stands today, which has changed since the KB entry.

## 1. Sources

| Cite as | Source | Reached |
|---|---|---|
| `[Ref p.N]` | Eric Evans, *Domain-Driven Design Reference*, March 2015, CC BY 4.0. https://www.domainlanguage.com/wp-content/uploads/2016/05/DDD_Reference_2015-03.pdf | Yes, PDF, text drawn with `pdftotext` |
| `[Evans 2003]` | Eric Evans, *Domain-Driven Design*, 2003, ch. 14 | **No.** Only secondhand, through Context Mapper's comments on its cargo sample (`[CM-cargo]`) |
| `[Vernon IDDD]` | Vaughn Vernon, *Implementing Domain-Driven Design*, 2013 | Front matter only, as in the KB entry. Ch. 2 is paywalled (O'Reilly answered 403) |
| `[Vernon DDDD]` | Vaughn Vernon, *Domain-Driven Design Distilled*, 2016 | **No.** The free sample holds ch. 1 only; ch. 2 is paywalled |
| `[Canvas]` | ddd-crew, "The Bounded Context Canvas", README (v5). https://github.com/ddd-crew/bounded-context-canvas | Yes |
| `[Canvas-ex]` | The same, `resources/BCCanvasExample.jpg`, the Scoring canvas | Yes, read from the image |
| `[Canvas-yaml]` | The same, `tools/yaml-version/examples/payments.yaml` | Yes |
| `[Canvas-v3]` | The same README at its first commit, `7c70c9e869`, 2020-05-04 (canvas v3) | Yes |
| `[CM-crew]` | ddd-crew, "Context Mapping", README. https://github.com/ddd-crew/context-mapping | Yes |
| `[CM-ins]` | Context Mapper, `context-mapper-examples`, `insurance-example/Insurance-Example-Stage-4.cml` | Yes |
| `[CM-cargo]` | The same, `ddd-sample/DDD-Sample-Stage-5.cml` (Evans's cargo sample in CML) | Yes |
| `[CM-canvas]` | The same, `bounded-context-canvas-example/Bounded-Context-Canvas-Example-Stage-1.cml` | Yes |
| `[CM-lm]` | The same, `lakeside-mutual/LakesideMutual.cml` | Yes |
| `[LM]` | Lakeside Mutual, README. https://github.com/Microservice-API-Patterns/LakesideMutual | Yes |
| `[Tune]` | Nick Tune, "Bounded Context Canvas V3: Simplifications and Additions", and his other Medium posts | **No.** Medium refused both `curl` and a web fetch (403). His position reaches this file only through the canvas he co-wrote, and secondhand through a search summary |

## 2. What the sources give

### The Scoring canvas, whole `[Canvas-ex]`

> Name: Scoring
>
> Purpose: Provide a fully automated, highly trustable and reliable assessment
> of the approvability of a credit application for retail mortgage loans.
>
> Strategic Classification: Domain: core. Business Model: compliance.
> Evolution: custom built.
>
> Domain Roles: execution context
>
> Inbound Communication: Application Entry → "Application submitted";
> Document Check → "Application marked as checked"; Real Estate Rating →
> "Real Estate ratios calculated"
>
> Ubiquitous Language: "Rule Cluster: Grouping of scoring rules (ko criteria &
> point based) into clusters that can be independently scored"; "Scoring
> Result: the scoring result is either green or red"
>
> Business Decisions: "KO Criteria"; "Point Based Rules"; "Scoring Result:
> 1 KO Criteria: red >= 120 points and no KO: green"
>
> Outbound Communication: "Pre Scoring Green", "Pre Scoring Red" → Document
> Check, Credit Decision; "Main Scoring Green", "Main Scoring Red" → Credit
> Decision; "Retrieve Account Balance" → Core Banking System; "Determine
> creditworthiness of applicant" → Credit Agency
>
> Assumptions: "Pre- and Main Scoring will run on the same rules for the
> forseeable future"; "We will only work with one credit-agency"; "There will be
> a high stability in the area of real estate ratios"
>
> Verification Metrics: "95% of changes will affect both pre- and main scoring
> and 90% only on rule cluster at a time."; "75% of changes to the application
> form will have no impact on Scoring"
>
> Open Questions: "Should there be a score color "yellow" for errors?"

(The canvas lays these out as sticky notes; the arrows and grouping are read
from the image. The section names and the note texts are verbatim.)

### The Payments canvas, the sections the KB entry left out `[Canvas-yaml]`

```yaml
strategic_classification:
  domain: supporting
  business_model: [revenue, compliance]
  evolution: product

domain_roles:
  - execution context
  - gateway context

inbound_communication:
  - collaborator: Checkout
    type: bounded context
    relationship: customer/supplier
    messages:
      - { type: command, name: Authorize Payment }
      - { type: query, name: Available Payment Methods }
  ...
outbound_communication:
  - collaborator: Order Fulfilment
    type: bounded context
    relationship: published language
    messages:
      - { type: event, name: Order Paid }
  ...
business_decisions:
  - Payments are captured only when the order ships; authorizations expire after 7 days.
  - Refunds above 500 EUR require approval by a support lead.
  - A failed capture is retried three times before the order is cancelled.

assumptions:
  - A single payment service provider is sufficient for all markets in the next 12 months.
  - Customers never split one order across multiple payment methods.

verification_metrics:
  - Number of changes to this context that also require changes in Checkout.
  - Share of refund requests that need manual intervention.

open_questions:
  - Who owns invoices, Payments or Finance?
  - Do we need to support partial captures?
```

Its name and purpose are quoted in the KB entry.

### What the canvas asks of each section `[Canvas]`

> Start with the name and description of the canvas to clarify its reason for
> existing and key responsibilities in a sentence or two. Then you can fill in
> the other sections of the canvas in any order.

> Business Decisions: What are the key business rules and policies within this
> context?

> Relationship Type: The relationship type between two bounded contexts
> indicates how the models and teams influence each other.

> Assumptions: [...] Most design happens based on assumptions and it is highly
> recommended to make them explicit.

> Open Questions: If you have questions that no one in the room can answer
> while running a workshop you can enter them into this section of the canvas.

The first version in the repository called the purpose "Description", and had
"Dependencies and Relationships" in place of the two communication sections
`[Canvas-v3]`:

> Description: A few sentences describing the why and what of the context in
> business language. No technical details heres.

> Dependencies and Relationships: [...] write the name of each dependency and a
> short explanation of why the dependency exists.

### Evans: the context map describes the points of contact `[Ref p.28–29]`

> bounded context: A description of a boundary (typically a subsystem, or the
> work of a particular team) within which a particular model is defined and
> applicable.

> upstream-downstream: A relationship between two groups in which the
> "upstream" group's actions affect project success of the "downstream" group,
> but the actions of the downstream do not significantly affect projects
> upstream.

> Identify each model in play on the project and define its bounded context.
> [...] Name each bounded context, and make the names part of the ubiquitous
> language. Describe the points of contact between the models, outlining
> explicit translation for any communication, highlighting any sharing,
> isolation mechanisms, and levels of influence. Map the existing terrain. Take
> up transformations later.

The patterns that follow (Partnership, Shared Kernel, Customer/Supplier,
Conformist, Anticorruption Layer, Open-host Service, Published Language,
Separate Ways, Big Ball of Mud) each describe a relationship between two
contexts, never one context alone. ddd-crew restates them, quoting Evans, and
adds three team relationships, "Mutually Dependent", "Upstream Downstream" and
"Free" `[CM-crew]`. It advises:

> Prefer small context maps for explicit questions

### Context Mapper: relationships live in the map, not in the context

The insurance map `[CM-ins]`:

```
ContextMap InsuranceContextMap {
	type = SYSTEM_LANDSCAPE
	state = TO_BE
	contains CustomerManagementContext
	...
	CustomerSelfServiceContext [D,C]<-[U,S] CustomerManagementContext
	CustomerManagementContext [D,ACL]<-[U,OHS,PL] PrintingContext
	RiskManagementContext [P]<->[P] PolicyManagementContext
	PolicyManagementContext [SK]<->[SK] DebtCollection
}
```

Evans's cargo sample, split into contexts `[CM-cargo]`:

```
/* As Evans mentions in his book (Bounded Context chapter): The voyage planning can be seen as
 * separated bounded context. However, it still shares code with the booking application (CargoBookingContext).
 * Thus, they are in a 'Shared-Kernel' relationship.
 */
CargoBookingContext [SK]<->[SK] VoyagePlanningContext
CargoBookingContext [D]<-[U,OHS,PL] LocationContext
```

The cargo contexts carry no purpose at all; each is a name and its model.

Context Mapper's rendering of a canvas `[CM-canvas]` puts the strategic
classification on the context and the vision statement on the subdomain it
implements:

```
Subdomain CustomerManagementDomain {
	type = CORE_DOMAIN
	domainVisionStatement = "Subdomain managing everything customer-related."
}
BoundedContext CustomerManagementContext implements CustomerManagementDomain {
    businessModel = "ENGAGEMENT"
    evolution = CUSTOM_BUILT
}
```

### Lakeside Mutual: a real code base's descriptions

The CML `[CM-lm]`:

```
BoundedContext ClaimsManagement implements ClaimsManagement {
	type FEATURE
	domainVisionStatement "This Bounded Context manages the processing of claims ..."
```

The project's README `[LM]` describes each service, which stands in for a
context:

> Customer Core: The Customer Core backend is a Spring Boot application that
> manages the personal data about individual customers. It provides this data
> to the other backend services through an HTTP resource API.

> Policy Management Frontend: The Policy Management frontend is a Vue.js
> application that allows Lakeside Mutual employees to view and manage the
> insurance policies of individual customers.

These mix the purpose ("manages the personal data about individual customers",
"allows ... employees to view and manage the insurance policies") with the
technology and the interface, which the canvas keeps out ("No technical details
here").

## 3. What the examples share

| Section | Canvas | Evans | Context Mapper | Lakeside | Required? |
|---|---|---|---|---|---|
| Name | yes | yes, and a word of the language | yes | yes | Required everywhere |
| Purpose | yes, "a sentence or two", business language | not per context (the Domain Vision Statement is for the core domain) | optional `domainVisionStatement` | yes, mixed with technology | Canvas: filled first. CML: optional; the cargo sample has none |
| Boundary (team, code base) | no | yes, "in terms of team organization, usage within specific parts of the application, and physical manifestations" | `type` FEATURE/APPLICATION/SYSTEM/TEAM | one service each | Evans only |
| Strategic classification | yes, three scales | Core Domain, a separate pattern | on the subdomain and the context | no | Optional |
| Domain roles | yes | no | no | no | Canvas only |
| Language (terms) | yes, inside | "within" the context | model nested inside | no | Each source holds them inside the context |
| Business decisions (rules) | yes | no (rules live in the model) | no | no | Canvas only |
| Communication, collaborators | yes, inbound and outbound | the context map | the context map | prose ("provides ... through an HTTP resource API") | Canvas inside; Evans and CML outside |
| Relationship pattern | a field on each collaborator | the context map | the context map | no | Never inside the context's own description in Evans or CML |
| Assumptions, metrics, open questions | yes | no | no | no | Canvas only, as workshop aids |

Where the sources agree: a name and a short purpose in business words; the
terms are held by the context. Where they disagree:

- **Relationships.** The canvas writes them on each context, one per
  collaborator. Evans and Context Mapper write them on a map, one per pair of
  contexts, apart from either context's definition. The canvas's own earlier
  version had a single "Dependencies and Relationships" section, "the name of
  each dependency and a short explanation of why" `[Canvas-v3]`.
- **Purpose.** The canvas requires it first. Context Mapper makes it optional,
  and its cargo sample has none. Evans does not ask for one per context.
- **Name.** The canvas's names are plain nouns ("Scoring", "Payments"). Context
  Mapper's and Vernon's add "Context" ("CustomerManagementContext", "Equities
  Context"). Evans asks that the name join the ubiquitous language.

## 4. What a bounded context record is for, and what it keeps out

A bounded context record says what part of the work a group of words serves
and for whom, so that a reader can tell which context a new word belongs in.
Everything else the canvas puts on a context already has a kind of record in
this project:

| Canvas section | Where this project holds it | So a BC record |
|---|---|---|
| Ubiquitous Language | each term is a UL record with a belongs-to edge to its context: `ADR-115 §Decision: Each term and each bounded context is a record of its own`, `BR-75: A term belongs to one bounded context` | leaves it out |
| Business Decisions | business rules (BR) | leaves it out |
| Inbound and Outbound Communication, messages | use cases (UC) for what actors ask; I/O records for formats | leaves it out |
| Assumptions | the Context section of an architectural decision (ADR) | leaves it out |
| Open Questions | `rework.org`, and the framed question to the record keeper | leaves it out |
| Verification Metrics | nearest is a performance requirement (PERF), but a metric of whether a boundary is right has no kind here | leaves it out (see Open questions) |
| Strategic Classification | no kind; `rework.org` line 72 mentions "Core domain" only as the bootstrap context's placeholder name, "not a domain's name" | open |
| Domain Roles | no kind | open |
| Boundary as team or code base | no kind; the reification map (`ADR-121`) says where records are reified, not where a context's boundary falls | open |
| Relationship to another context | no edge between two BC records stands; `BR-66: A record has edges only to its own category and the categories its category points to` allows one ("a record of its own category"), and DD-38 names no edge kind for it | open |

`BR-66` also says "a bounded context to no other category". A BC record that
wrote a term in double brackets would make an edge to a UL record, which that
rule refuses. So the record keeper's ruling of 2026-12-03 (`rework.org`
line 72: "A bounded context is described by its purpose, the part of the work
it serves and for whom, in words no term defines, so it uses no term") is
already enforced as an edge rule, if not as a check on the words.

The relationship between two contexts is already partly visible without any BC
edge. `UL-73: Proposal` (Proposal context) uses `UL-72: Record change` (Record
management); `UL-81: Reification` (Record reification) uses `UL-1: Record`
(Record management). Following the uses edges of terms across contexts shows
which context's words another context leans on, and in which direction: here,
Record management is upstream of both. What those edges do not show is the
pattern (conformist, shared kernel, translation).

## 5. This project's standing bounded context records

`./recs-db projection BC` on 2026-12-08:

```
BC-1: Proposal context
Gives the people who decide what a project holds true one place to put forward
a set of changes to it, rework that set, and approve or drop it whole.

BC-2: Record management
Keeps what a project has decided, defined and required written down and
current, and carries a changed word into every place that uses it.

BC-4: Record reification
Takes a project from first ideas to working software, and checks that the
software does what the project has written down.
```

None has an edge out. `BC-2` supersedes `UL-16: Record management`, from when a
context was a term; `BC-4` supersedes `BC-3: Record realization` and
`UL-2: Record realization`.

The shape they share, unwritten:

- The title is the name.
- The text is one sentence, opening on a present-tense verb with the context
  as its unwritten subject ("Gives", "Keeps", "Takes"). That matches the
  canvas's Scoring purpose ("Provide ...") and Context Mapper's
  responsibility statements ("manages", "provides").
- `BC-1` names who is served ("the people who decide what a project holds
  true"); `BC-2` and `BC-4` name "a project" as what is served, not a person.
  The canvas allows either ("you may also name key actors").
- No term is cited, as ruled.

Where they depart from the sources:

- **Names.** One name ends in "context" (`Proposal context`), two do not.
  Sources split on the suffix, but each source is consistent within itself.
- **Name not a term.** Evans asks that a context's name join the ubiquitous
  language `[Ref p.29]`. Here the names are titles of BC records, not UL
  records; when `UL-16` was superseded by `BC-2`, "Record management" stopped
  being a term. The KB entry notes the name is "the context's own, so it adds
  no edge"; that stands, but whether the name may be used as a word in other
  records' text, uncited, is not settled.
- **No relationships**, where every source but Lakeside writes them somewhere.
- **No boundary in team or code terms**, which Evans makes the core of the
  definition. This project's contexts are bounded by the language alone.
- **`BC-4` says "working software"**, while the project's own reification
  modality is skill text (AGENTS.md). `rework.org` line 328 and line 363 record
  the record keeper's direction toward one context for reification in general
  and one for each specific reification. Not a form question, but the next BC
  records will test the form on it.

**Where I disagree with the KB entry.** Its section "This project's bounded
contexts measured against them" quotes the store of 2026-12-03: texts opening
"The bounded context of ...", and uses edges to terms. Both have since changed;
the measure above replaces it. Its finding that "no source keeps a glossary
apart that points back at a context" stays true of the sources, and this
project departs from it on purpose (`ADR-115 §Decision`). Its claim that "no
source states a direction for a link between a term and its context" also
holds; I add that Context Mapper does state a direction for the edge between
two contexts (`[D]<-[U]`, upstream to downstream), and keeps that edge in the
map, not in either context.

## 6. A candidate form (the record keeper decides)

**Candidate.** A bounded context record's title is its name. Its text is its
purpose: one to three sentences, in present tense, opening on what the context
does, saying what part of the work it serves and for whom, in everyday words
that no term defines. It cites no term and no record of another kind. It has no
sections and no fields.

In the order a writer fills it:

1. **Name** (the title). Required. A noun phrase for the part of the work. Why:
   every source has one, and the UL projection groups terms under it.
2. **Purpose** (the text). Required. What the context does, for whom, and the
   outcome they get. Why: the canvas's first section and the only one every
   description of a context in the sources fills in after the name; and it is
   what a writer reads to decide where a new term goes.

Kept out, each with its home: terms (UL, by belongs-to), rules (BR),
what actors ask and receive (UC, IO), assumptions (ADR Context), open questions
(`rework.org`). Strategic classification, domain roles, the boundary as a team
or code base, and the relationship to another context are left out of the
candidate until the record keeper rules (section 7).

Grammar, in the manner of `IO-74`:

```
bc-text  = purpose LF
purpose  = sentence *2(SP sentence)
sentence = 1*(VCHAR / SP) "."
```

What recs-db would refuse: a text of no sentence, or of more than three; a
text with a double-bracket citation (already refused by `BR-66` as an edge to
another category, except one to a BC record, while that stays open).

**Worked example 1**, an invented lending library:

```
X-1: Lending
Lets members of the library take books home and bring them back, and tells
staff which books are out and when each is due.
```

**Worked example 2**, the same library:

```
X-2: Cataloguing
Records each book the library owns, where it sits on the shelves, and how
readers can find it.
```

A term such as "Loan" would belong to `X-1: Lending` by its own belongs-to
edge; "Shelf mark" to `X-2: Cataloguing`. Neither purpose uses them.

**If the record keeper wants relationships (variant).** A second paragraph,
one sentence per other context, naming the other context by its record and
saying which way words flow and how:

```
X-1: Lending
Lets members of the library take books home and bring them back, and tells
staff which books are out and when each is due.

Takes the books it lends from [[X-2][Cataloguing]], as Cataloguing names them.
```

That edge is between two BC records, which `BR-66` allows; DD-38 has no edge
kind for it yet. Context Mapper's practice argues instead for one record per
pair of contexts, of some other kind; the canvas's for one line per
collaborator on the context.

## 7. Open questions for the record keeper

1. Does a bounded context name end in "context", as `Proposal context` does, or not, as `Record management` and `Record reification` do?
2. Is a bounded context's name a word of the ubiquitous language, as Evans asks, and if so may other records use it uncited?
3. Does a bounded context record say how it relates to another bounded context, and if so on the context, on a record of its own per pair, or nowhere because the uses edges of terms across contexts already show it?
4. Does a bounded context record say how central it is to the project (the canvas's strategic classification), or does no record of this project hold that?
5. Does a bounded context record name who is served as people (`BC-1`) or allow "a project" as the one served (`BC-2`, `BC-4`)?
6. Is one to three sentences the bound for a purpose, or one sentence as all three standing records have?
7. The project has no word for the relationship between two bounded contexts (the sources say "context map" and "relationship"); is one needed, and which?
8. Does `BC-4`'s "working software" wait for the reification contexts of `rework.org` line 363, or does it bear on this form now?
