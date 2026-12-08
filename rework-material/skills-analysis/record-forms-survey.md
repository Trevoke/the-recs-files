# How to write each category of record: what stands, what exists elsewhere, and what to propose

Survey only, 2026-12-08. Nothing was changed outside this file, and nothing was
proposed to the store. Read against the store as `recs-db` served it on
2026-12-08 (TRF-128 the latest accepted proposal), `rework.org`, `AGENTS.md`,
`rework-material/` and `docs/knowledge-base/`.

The ruling (rework.org, "Open items from the skills analysis, 2026-12-08"):
how to write each category of record becomes records, in Record management,
as business rules or I/O records ("they are like schema: templates"), with the
templates and examples the project now keeps outside the records. Each says
how a record of its category looks, what its content is, and why it is there.
The flow uses them whenever the agent or the record keeper writes a record. It
covers the six categories with no form record (UI, SG, IO, PERF, UL, BC) and
the rules for writing a record's text.

Words. "Form" is the word `UL-49: Category` (Record management) uses ("It
gives the record its form") and `UC-108` has in its title, but it is no term of
its own. "Form record", "text form" and "template" are used in rework.org,
`IO-72` and `UC-108 §1` with no ubiquitous language record. No word names
"the rules for writing a record's text" as a set. I use these words as the
records and rework.org use them, and coin none; see question Q8.

## 1. What stands

### 1a. The forms, category by category

| Category | Standing record giving its form | What that record holds | What it lacks against the ruling |
|---|---|---|---|
| UC | `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines` | ABNF grammar, each field and section, "The writer" (section order, indentation), what recs-db refuses, one example | What each field's content is and why (scope a word, a step one clause, black-box steps, the agent for judgement and the system for what write rules enforce, rules out of the steps): all in rework.org "Actors" and the knowledge base, none in a record |
| BR | `IO-74: A business rule's text opens with its rule and numbers its examples` | Grammar, the Example section, numbering, refusal, one example | The rule line as Wynne's plain short statement and not RuleSpeak (rework.org, "Business rules", 2026-11-26); examples clear, concise, exhaustive, unique, unambiguous (rework.org, TRF-85, TRF-98); why |
| ADR | `IO-75: An architectural decision's text holds its context, decision and consequences, in that order` | Grammar, three sections, order, refusal, one example | What each section carries (context the forces as facts, decision one active choice "We will…", consequences everything that follows, the trade-off) and why: only in the knowledge base |
| DD | `IO-82: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` | Grammar, Violation sections, a writer's list that already says content (one type, docstring opens "A retirement is …" in the indicative, one sentence per field), refusals, four examples | Why. Closest of the four to the ruling |
| UI | none | | Every part |
| SG | none | | Every part |
| IO | none (no IO record gives the form of an IO record) | | Every part |
| PERF | none, and no PERF record stands | | Every part, and an instance to draw it from |
| UL | none | | Every part |
| BC | none | | Every part |

The six categories without a form record still have a shape that the standing
records follow and no record states:

- UI (`UI-31` to `UI-38`): "The reply:" or "When …, the reply …", bullets in
  order, each wording given as `Say '…'` with slots in brackets, citations as
  `SG-2` gives, then "Example, for …:" blocks on the made-up prefix EX.
  Followed on purpose by the uw-2 and uw-9 drafts ("Form after UI-26 … `Say
  '...'` templates": `rework-material/drafts/uw-9-conversion/notes.md` L34).
- SG (`SG-1` to `SG-3`): one rule in the imperative, a sentence or a short
  paragraph, then "Recommended:" and "Not recommended:" blocks and a line on
  why the bad one is bad. The uw-9 notes (L35, L121) say outright that no I/O
  record gives this form and that the drafts followed the knowledge base entry
  instead.
- IO (`IO-71` to `IO-83`): "Grammar (ABNF, RFC 5234), for …", the parts or
  sections each with its default, "The writer:", "recs-db, reading:" or "The
  service:", then "Example:" blocks, a refused example where it refuses.
- UL (`UL-1` to `UL-84`): one or two sentences, genus first ("One or more
  record changes submitted together …"), a `BELONGS_TO` edge, terms cited in
  double brackets.
- BC (`BC-1`, `BC-2`, `BC-4`): one sentence of purpose, the part of the work
  it serves and for whom, using no term (rework.org line 72, 2026-12-03:
  "A bounded context is described by its purpose … in words no term defines,
  so it uses no term").
- PERF: nothing to read.

recs-db reads a form only for UC, BR, ADR and DD
(`recs_db/lib/recs_db/record_text.ex`, `form/3` clauses), as
`IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`
gives: "a record of any other category has no fields and no sections".

### 1b. The use cases that would use the forms

`UC-108 §1, §2, §var 2, §var 2': Draft a record in its category's form`
- §1: the system gives the agent the template and the examples for the record's category, whose form `IO-76`, `IO-74`, `IO-75` or `IO-82` gives
- §2: the agent drafts the record in its category's form from them
- §var 2: the record keeper drafts it by hand, from the same template and examples
- §var 2': the record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form

`Draft a record in its category's form §1` cites four forms; §var 2' lists
seven categories and leaves out I/O formats, performance targets and bounded
contexts. It is called from `UC-106 §4: Create a proposal`, `UC-96 §3, §3a1:
Supersede an accepted record` and `UC-97 §2: Revise a proposal`. `UC-88:
Change the standing records` reaches it only through those.

`ADR-99 §Consequences: Ship the system as skills`
- §Consequences: "Each category's template ships in a skill's `assets/` and its examples in that skill's `references/`, loaded when needed."

The ruling moves the templates and examples into the records, so `Ship the
system as skills §Consequences` holds a sentence the ruling invalidates, unless
the skill's `assets/` is read as the reification of the form records (Q2).

`ADR-121 §Decision: The skills and AGENTS.md keep their citations in a reification map`
and `ADR-122 §Consequences: The system lives apart from any project that uses it`
- §Decision (ADR-121): the skills and AGENTS.md cite no record; their citations are kept in a reification map
- §Consequences (ADR-122): every example in the skills is invented, and they cite no record

An adopting project's store holds its own records, not the recs files'. The
form records would stand in this repository's store, in Record management, and
an agent drafting in an adopting project cannot read them with that project's
`recs-db`. The skills therefore still carry the forms, as the reification of
the form records, linked to them in the reification map. This fits the ruling
("the records hold the forms and the skills carry the text the agent acts on").

### 1c. Rules that already govern a record's text

| Record | What it governs |
|---|---|
| `BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls` | edges written into the text |
| `BR-81: A proposed record's text cites in double brackets only records it has an edge to` | edges written into the text |
| `BR-84: No citation joins a missing record or section` | citations |
| `BR-66: A record has edges only to its own category and the categories its category points to`, `BR-67: No chain of edges leads back to the record it starts from` | what a record may cite |
| `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`, `BR-75: A term belongs to one bounded context`, `BR-82: No two terms of one bounded context are spelled alike`, `BR-83: Words their bounded context already has are not offered as candidates` | the words a record uses |
| `BR-78: A proposal has a title` | a proposal, not a record |
| `ADR-113: Every change to what an accepted record says supersedes it`, `ADR-114: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` | changing and citing |
| `IO-72`, `IO-81`, `IO-83` | blocks, edges in double brackets, a record in a file |
| `UL-1: Record` (Record management): "A short statement of one truth about a system, with an identifier and a title that states its substance." | brevity, one truth, a title that states the substance, held in a definition, not as a rule |
| `UL-64: Title` (Record management): "The words that state what a record is about" | weaker than "a headline" |

None of these says: define by defining; one reason to change (except as "one
truth" in `Record`); the title is a headline; one decision to a proposal; cite
rather than restate; examples in a record name only made-up records.

## 2. What exists outside the records

Kind: form (the rules), template (the skeleton), example. Shape: whether it
matches the current hub and spokes (use case, ten categories, store, double
brackets, no F, UW or MSG).

| Where | Serves | Form, template or example | Current shape? |
|---|---|---|---|
| `skills/recs-writing-records/SKILL.md` L16-27 "The Categories" | all | form, one line each | No: Features/EARS, User workflows, Message catalog; vision with domain and bounded contexts |
| same, L38-44 "Writing Rules" | all | form | Partly: "Define by defining", "Be brief" hold; "Address by record name" is `SG-2`'s; "Match the category's form. Read two neighbouring records" is the only template advice; no `assets/` or `references/` |
| `skills/recs-kickstart/agents-seed.md` L15-31, L52-105, L107-201, L234-248 | all; F | form and examples | No: borrowed-forms list names Features and User workflows; a whole feature form (EARS) with "Where each thing about a feature is held". Its L52-105 (brief, define by defining, one reason to change, headline title, with Good/Bad examples) is current in substance |
| `skills/recs-kickstart/SKILL.md` L24 | all | form (one line: "a title is a headline") | Shape of the flow is old (features, message catalog) |
| `rework-material/agents-md-moved.md` L12-38 "The record kinds" | all ten | index: prefix to knowledge-base source | Yes, but for "F and UW are kinds being converted" and "kind" for category |
| same, L42-103 "Making a record change" | all | form with Good/Bad examples | Yes in substance; uses `X-1`, where rework.org (2026-12-03) wants a made-up prefix such as EX; carries this project's commit facts |
| same, L107-127 "Which category a record belongs in" | all ten, vision | form (one line per category) and the placement tests | Yes, "realization" to read "reification" |
| same, L131-154 "Where each thing about a use case is held" | UC and spokes | form (placement table) | Yes |
| same, L178-195 "Edges between records" | all | copy of `BR-66` | Yes, but a copy; filed "drop" |
| `rework-material/cockburn-spokes/ui.md`, `perf.md` | UI, PERF | source research (what Cockburn means) | Research, not a form; feeds the knowledge base entries |
| `rework-material/cockburn-spokes/triage.md` | placement | form draft: 12-question triage | Draft, "to be redone" (rework.org "Placement tests") |
| `rework-material/req-forms/report.md` | BR, PERF, IO, UC | research: Cockburn gave no form for BR, PERF or IO, only placement | Research |
| `rework-material/reshape/` (brief, examples-analysis, timing-analysis, JSON) | UC, BR, PERF | worked examples of the Stone reshape | Prototype shape (pre-store identifiers); examples, not forms |
| `rework-material/stone-trial/stone-cockburn-draft.md` | UC | example | Prototype |
| `rework-material/drafts/*/proposal.org` (uw-9, uw-2, reification-rename, uc-103-callers, cite-each-edge, bracketing-pass…) | every category | examples of records in a proposal file | Yes for the accepted ones; real identifiers, so as examples they would break the made-up-prefix ruling |
| `rework-material/drafts/uw-9-conversion/notes.md` L34-35, L121 | UI, SG | form notes: the convention the drafts followed, and that no I/O record gives it | Yes |
| `rework-material/drafts/dd-proposal/dd-proposal.md` | DD | how the DD form was drawn from the first DD; L718 calls the IO record "the data description's template" | Accepted (became `IO-82`) |
| `docs/knowledge-base/cockburn-use-cases.org`, `published-use-cases-…` | UC | source of the form, "what the examples share", measures this project's drafts | Source |
| `wynne-example-mapping.org`, `published-business-rules-…` | BR | source, measures the ten BR drafts | Source |
| `ears-over-gherkin.org`, `mavin-ears.org` | F (EARS) | source | Old shape; rework.org says ears-over-gherkin is to be redone |
| `cockburns-ui-spoke-…`, `published-ui-specifications-…` | UI | source; measures two UI drafts | Source |
| `published-cli-output-guidance-…` L400-460 "Three UI records for an invented library CLI" | UI | examples, invented | Partly: each opens "Presents `UC-3 §2, §2a: …`", which rework.org (2026-12-03) refuses ("a UI record names no use case step it serves: the edges and `cited-by` give both") |
| `one-org-text-carries-a-ui-records-prose-css-html-…` | UI | what one org text can carry | Source |
| `published-style-guide-entries-…` | SG | source of the rule-plus-Recommended form | Source |
| `design-system-decision-records-…`, `requirements-methods-keep-look-and-feel-rules-out-…` | SG, UI | why there is no interface decision record | Source |
| `published-format-specifications-…` | IO | source of the grammar-meaning-handling-example form the IO records follow | Source |
| `published-data-descriptions-…` | DD | source; "what this bears on here" | Source |
| `cockburns-performance-requirement-…`, `published-performance-requirements-…` | PERF | source: one use case, a share, a bound, the clock's start and stop, conditions | Source |
| `evans-ubiquitous-language.org`, `published-glossary-entries-…` | UL | source: genus and difference, usage and behaviour out; measures a sample of UL records | Source |
| `published-bounded-context-descriptions-…` | BC | source; measures this project's bounded contexts | Source |
| `nygard-architecture-decision-records.org`, `adr-guidance-…`, `published-adrs-…` | ADR | source; measures two change-1 drafts | Source |
| `published-product-visions-…`, `product-vision-guidance-…` | vision | source of the three-part vision template | Source; the vision is no record |
| `evals/cases/*/fixture/docs/` | UL, ADR, F, UW, MSG | examples | No: one org file per record, dated or short identifiers, F/UW/MSG. Not usable as examples of the current forms |
| The store itself (`UI-31`…`UI-38`, `SG-1`…`SG-3`, `IO-71`…`IO-83`, `UL-*`, `BC-*`) | six categories without a form | de facto examples | Yes, but real records: an example in a form record names only made-up records |

In short: every category has a knowledge base source, and each source ends with
"what the examples share", which is the nearest thing to the "what and why"
the ruling asks for. Templates, as skeletons, exist nowhere: `IO-74`, `IO-75`,
`IO-76` and `IO-82` give grammars, and their examples serve as filled-in
skeletons. The skills hold no `assets/` or `references/` at all.

## 3. The rules for writing a record's text: where each lives now

| Rule | AGENTS.md as cut | `agents-md-moved.md` | Skills | rework.org | Standing record |
|---|---|---|---|---|---|
| Be brief | no | L44 | writing-records L41; agents-seed L54 | no ruling | `UL-1` "a short statement" (a definition) |
| Define by defining | no | L44-56, Good/Bad | writing-records L40; agents-seed L54-64 | no ruling | none |
| One reason to change | no | L58-77, Good/Bad | agents-seed L66-78 | UI granularity (2026-11-27), for UI records only | `UL-1` "one truth" (a definition) |
| A title is a headline | no | L79-91, Good/Bad | agents-seed L87-99; kickstart SKILL L24 | no ruling | `UL-1` "a title that states its substance"; `UL-64` weaker |
| One decision to a proposal, with its consequences and the new decisions it requires | no | no | no | line 72, 2026-12-03 | none; `UL-73: Proposal` (Proposal context) says nothing of it |
| Cite rather than restate | no (only the code comment rule, now `ADR-125`) | no for records | writing-records analysis finding 2 | "Cite, never restate" (2026-11-27, "No interface decision records"); "A copy falling out of step is a failure of record management" ("Change, supersession, citation") | none for records; `ADR-125` for code |
| Examples in a record name only made-up records, by a made-up prefix; a format's made-up identifier takes the real prefix | no | no | no | line 72, 2026-12-03 | none; followed by every UI, SG, IO example |
| A use case step says what an actor does, not how | no | no | no | line 72, 2026-12-02 | none |
| A business rule's rule line is Wynne's plain short statement | no | no | no | "Business rules", 2026-11-26 | none (`IO-74` gives only "Rule: ") |

## 4. rework.org rulings that bear on forms

- "Business rules": example mapping as Wynne describes it (TRF-85, TRF-98); the rule line Wynne's plain short statement, the examples carrying the precision (2026-11-26).
- "Placement tests": the triage flow draft; PERF is Cockburn's narrow sense (a target on one use case's goal, or a frequency; internal timeouts are extensions); UI is Cockburn's whole interface spoke.
- "Actors": the steps name the agent for judgement and the recs files for what write rules enforce; "The recs files provide templates and references for each category's form, so that the agent drafts decent records; the record keeper may also draft by hand" (2026-11-29); "The use cases say 'template and examples'; the skill format's `assets/` and `references/` are named only in the architectural decision" (2026-11-29).
- "Framing a question": "how it is presented is a UI matter …, not an I/O record, which holds a schema" (2026-12-07). The record keeper's own line between I/O and presentation.
- Line 72 (2026-12-02 to 2026-12-05): a UL record names its bounded context; a use case step says what, not how; the proposal file and review file are I/O spokes; a record's fields and parts are written once, in its text, read by recs-db "by its kind's form"; a use case may hold a Trigger; the DD form drawn from the first DD "over inventing a data description form before any data description exists"; a block is an I/O record of its own that each text form cites, and the record-in-a-file record cites each text form, never the reverse; one decision to a proposal; a UI record names no step it serves; examples name made-up records; a bounded context is its purpose and uses no term; an I/O record for a request names no answer.
- "No interface decision records" (2026-11-27): UI and SG placement, UI granularity (one reason to change), a UI record cites steps by a list of keys, cites the DD and BR it shows; SG holds the rules every message follows; cite, never restate; no override, a variation is a record of its own.
- "The vision" (2026-11-29): the three-part vision template, "Remaining: the template as reference advice in the skills". The vision is no record, so the 2026-12-08 ruling does not reach it.
- "Kickstart": drafting use case by use case, the spokes beside the step that names them.

## 5. Proposal

### Questions the record keeper settles first

Q1. **I/O record or business rule for a category's form.** What stands: four
forms are I/O records, each a grammar with "The writer" and examples, and
`IO-82` already carries content ("opens the type's docstring with what the
type is, in the indicative"). rework.org (2026-12-07) calls an I/O record "a
schema". `A record has edges only to its own category and the categories its
category points to` lets a business rule cite an I/O record and not the
reverse, and lets a use case cite both. My reading: the shape (sections,
fields, grammar, the skeleton and the filled-in examples) is an I/O record for
each category, as the four are; each rule for writing a record's text that
holds across categories is a business rule. Open: does "what its content is"
for one category (the ADR's context as forces, the BR's rule line as one plain
sentence) go into that category's I/O record, as `IO-82` does, or into
business rules of their own that cite it?

Q2. **Is the template a record, or a skill asset.** `Ship the system as skills
§Consequences` puts it in `assets/`. The ruling puts it in the records. Under
`The skills and AGENTS.md keep their citations in a reification map` and
`The system lives apart from any project that uses it`, the skills must carry a
copy anyway, since an adopting project's store does not hold the recs files'
records. My reading: the form record holds the template and examples; the
skill's `assets/` and `references/` reify them. Either way `Ship the system as
skills` takes a successor whose §Consequences says which.

Q3. **Where the examples live.** Inside the form record, as every I/O record's
"Example:" and every SG record's "Recommended:" do, or in records apart. An
I/O record's examples are not sections and cannot be cited; a business rule's
are (§1, §2). For a writing rule as a business rule, its examples are its
numbered sections.

Q4. **Advice or enforced.** Does recs-db read the six new forms, refusing a
record that breaks one, as it does for UC, BR, ADR and DD? If so, `IO-83`
("a record of any other category has no fields and no sections") and recs-db
change. If the new forms are advice only, the record says so, and `IO-83`
stands.

Q5. **The rules already in `Record`.** "Short", "one truth" and "a title that
states its substance" are in `UL-1: Record`'s definition. A business rule
"a record has one reason to change" restates part of a definition, which the
"cite, never restate" ruling refuses. Does each rule cite `Record` and say only
what it adds, or does `Record` take a successor that keeps the definition and
leaves the rules to the business rules?

Q6. **PERF with no instance.** No PERF record stands. The DD form was drawn
from the first DD "over inventing a data description form before any data
description exists" (2026-12-03). Is the PERF form written now from the
knowledge base, or with the first performance target?

Q7. **One UI form, or one per platform.** A UI record may be a web screen, an
Emacs buffer, a CLI command's output, or an agent's reply (2026-11-27). Every
standing UI record is a reply. Is the UI form one record, with the reply as its
example, or does it wait on a second platform?

Q8. **Words.** "In Record management": only terms belong to a bounded context;
does the ruling mean the form records use Record management's terms, or that a
new term (such as one for the record giving a category's form) joins Record
management? And the missing words: no term names the record that gives a
category's form, the template, or the rules for writing a record's text as a
set. No candidate is offered here; one is needed only if a record must refer to
the set as a whole (for instance `UC-108 §1` "the rules for writing a record's
text"), and that wording may be enough.

Also open: the vision template stays a skill asset (the vision is no record);
`UC-115 §7` shows a citation of `ADR-90 §Decision` under the title of its
successor, which `check citations` may want to look at.

### The proposals, in order, one decision each

Precedent for splitting: rework.org line 72 (2026-12-03) has "each also its
own (over one proposal for all three)".

1. **Where a category's form lives.** A successor of `Ship the system as skills`
   whose §Consequences says the records hold each category's form, template
   and examples, and the skills carry them as their reification (Q2). First,
   because every later proposal writes into the records what this one says the
   records hold, and because it settles what `UC-108 §1` "the system gives"
   means.
2. **The rules for writing a record's text**, one business rule each, each its
   own proposal, citing `Record` for what it already says (Q5):
   a. a record has one reason to change (with the UI granularity ruling as an
      example);
   b. a record's title is a headline;
   c. a record cites another rather than restating it;
   d. a record is brief;
   e. a definition says what the thing is (define by defining); this may
      belong in the UL form instead, as it is about definitions (Q1);
   f. examples in a record name only made-up records, by a made-up prefix,
      and a format's made-up identifier keeps its real prefix;
   g. a proposal holds one decision, with its consequences and the new
      decisions it requires (its terms are Proposal context's).
   Second, because the forms are records too, and are drafted under them.
   Within the list, (a) to (c) first: they decide how the forms themselves are
   split and cited.
3. **The ubiquitous language record's form**, an I/O record. Then **the
   bounded context's form**. First of the six because every record uses
   terms, the most records stand in UL, and the BC ruling (2026-12-03) is
   already written.
4. **The style guide record's form.** Three records and a written convention
   (uw-9 notes) to draw from.
5. **The UI record's form** (Q7). Cites the SG form's place, since a UI record
   cites SG records.
6. **The I/O record's form.** Fourteen records to draw from; its own text
   follows itself.
7. **Successors of `IO-74`, `IO-75`, `IO-76` and `IO-82`**, one proposal
   each, adding what each part's content is and why, if Q1 puts that in the
   I/O record. `IO-83` takes the moved edges, and a successor too if Q4 makes
   recs-db read the new forms.
8. **The performance target's form**, now or with the first PERF record (Q6).
   Last, having no instance.
9. **`Draft a record in its category's form` succeeded**: §1 cites each
   category's form and the rules for writing a record's text, §var 2' names
   all ten categories. Last, because `A proposal's records rest only on
   standing records and on one another` lets it cite only forms that stand.
   Alternative: each form's proposal supersedes `UC-108` in turn, adding its
   citation, at the cost of seven successors.

After these, outside the records: the skills reify the forms (each category's
template in `recs-writing-records`' `assets/`, its examples in `references/`,
the rules in its text, linked in the reification map); `agents-seed.md` drops
its record kinds, feature form and writing rules; the eval fixtures move to
the current shape (rework.org "Evals").
