# The form records for UI, IO, PERF, UL, BC and SG: a plan for the drafts

Read-only analysis, 2026-12-09 (the store as it stands after TRF-150). Every
record named here was opened with `./recs-db show`; incoming edges counted
with `cited-by`. Sources: `rework.org` ("How to write each kind of record
becomes records", 2026-12-08, and everything under it; "Form questions,
rulings 2026-12-09", rulings (1) to (33) and each "Done: TRF-n"),
`rework-material/gap-answers-best-guess.md` (the 33 answers the rulings
number), `rework-material/skills-analysis/record-forms-survey.md`, the
research in `rework-material/form-research/` and the knowledge base entries
on forms. Nothing here is a record change; every wording offered is a
candidate.

"Ruled" means a ruling or a Done entry settles it; "open" means only the
sources or a best guess answer it, and the record keeper decides.

---

## 0. What holds for all six drafts

The records the six drafts stand on:

- `IO-94: A business rule's text opens with its rule and numbers its examples`,
  `IO-95: An architectural decision's text holds its context, decision and consequences, in that order`,
  `IO-99: A use case's text gives its fields and sections by its section headings and the keys of its lines`
  and `IO-90: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`:
  the four standing form records. Each is an I/O record: an opening line
  naming the notation, an ABNF grammar, "Each section:" (and for a use case
  "Each field"), "The writer", one or more examples. None carries a refused
  example, and none points to an attachment.
- `UC-133: Draft a record in its category's form`
  - §1: the system gives the agent the template and the examples for the record's category, whose form one of the four gives
  - §var 2': the record is a use case, a business rule, a data description, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form (I/O, performance and bounded context are not named)
- `ADR-132 §Consequences: Ship the system as skills`: each category's
  template and examples are files in the knowledge base, each an attachment
  of the record that gives the category's form, which points to it.
- `UL-88: Attachment` (Record management)
- `BR-66: A record has edges only to its own category and the categories its category points to`:
  an I/O record points only to I/O records, data descriptions, architectural
  decisions and terms.
- `BR-89: A record cites another record rather than restate it` and
  `BR-90: A record's title is short and tells a reader of its category why and when to open it`
- `IO-91: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`:
  its "text" entry names the four forms and says "a record of any other
  category has no fields and no sections".
- `BR-93: A file or object not wholly in its form is refused whole`: lists
  every I/O record whose form recs-db holds a file to.

What follows for every draft:

| # | Point | Ruled / open | Settled by |
|---|---|---|---|
| 0.1 | Each form record is an I/O record | ruled | rework.org 2026-12-08 ("business rules or I/O records (they are like schema: templates)"); ruling (7) "An I/O record holds the form and nothing else"; ruling (9) "'Each section:' for a category's form"; the four standing form records |
| 0.2 | It holds the form and nothing else: no sentence on who writes or reads it, nothing a reader does with it | ruled | ruling (7); "Reader lists (option (b))" and "On the I/O reader-rules draft" (2026-12-09); Done: TRF-141 |
| 0.3 | What the grammar cannot say stays, in "The writer:" | ruled | "Writer lists (record keeper, 2026-12-09, option (a))"; `IO-90`'s writer list is the precedent for content rules (what a docstring opens with) |
| 0.4 | A form record cites no business rule, use case, UI or style guide record: the rules that already govern a category's text (`BR-75`, `BR-82`, `BR-86`, `BR-87`, `BR-89`, `BR-90`) are left out of it, neither cited nor restated; a business rule may cite the form record | ruled | `BR-66`; `BR-89` |
| 0.5 | Its title is a name; its text opens with a sentence stating the decision, then the notation, as `IO-85: Exit statuses and streams of recs-db` does | ruled | titles ruling, 2026-12-09, option (b) ("a name for a style guide, UI, I/O and data description record, whose text's first sentence states the decision"); "Exit status edge cases" (2026-12-09: "The I/O record opens with its decision sentence, then 'Format:'") |
| 0.6 | Its examples name only made-up records, by the prefix EX; a format's own made-up identifier keeps its real prefix | ruled | rework.org 2026-12-03 (survey §3, "Examples in a record name only made-up records"); every standing I/O example |
| 0.7 | Each form record takes one refused example | ruled for the four standing ones; open for the six | ruling (8). Recommendation: the six take one too, for the same reason (what the eval and the drafting agent learn the border from) |
| 0.8 | How the form record points to its attachments | open | `ADR-132 §Consequences` says it does; no edge kind in `DD-38: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports` names a file, `IO-91` has no such edge, and no template file exists yet for any category. Rework.org, open from TRF-133: "no record says how a decision cites the knowledge base". Recommendation: draft the six without attachments; one later proposal, after a ruling on citing the knowledge base, gives all ten form records their attachments at once |
| 0.9 | "Why it is there" for each part | open | rework.org 2026-12-08 asks each form record to say "what its content is and why it is there"; ruling (7) keeps an I/O record to the form. Recommendation: the why lives in the attachments and the knowledge base entries the form was drawn from, not in the record (rework.org 2026-11-27: "Nothing is recorded just to say why") |
| 0.10 | Each draft carries a successor of `UC-133` adding its form to §1 (and its category to §var 2') | open | Each new form makes §1's list untrue for its category, which `BR-102: A sentence is invalidated only by a record change that applies where it does` reaches. Recommendation: one `UC-133` successor in each proposal (4 moves each: `UC-119 §4`, `UC-134 §2`, `UC-137 §3, §3a1`), so the drafts are accepted one after another; the alternative, one successor at the end, leaves §1 invalidated in between |
| 0.11 | A form that gives its category sections takes `IO-91` and `BR-93` successors in the same proposal | ruled for IO and UI | rulings (4), (11), (12); TRF-139 open item ("Ruling (4) waits on a UI text form (an I/O record), an IO-84 successor and the service reading UI sections"). `IO-91` has 10 citers, `BR-93` 3; both are moved twice if IO and UI are separate proposals |

The rules for any record's text that the 2026-12-08 item also lists ("brief,
defining, one reason to change, a headline title, one decision per proposal,
cite rather than restate") are outside the six drafts: `BR-89` and `BR-90`
stand; the rest are not drafted.

---

## 1. IO: the form of an I/O record

### 1.1 What it must say

| Point | Ruled / open | Settled by, or rests on |
|---|---|---|
| Opens with a sentence stating the record's decision, before the notation | ruled | 0.5 |
| Then one line naming the notation and its standard; for a text, the grammar indented four spaces | ruled that the opening words are fixed in this record; the words open | ruling (9) ("The opening lines of an I/O record take fixed words, set in the I/O form record; each record takes them at its next change") |
| The list of entries opens with the notation's own word: "Each rule:" for an ABNF grammar (also for keyword and edge names, as rules of the grammar), "Each member:" for JSON, "Each section:" for a category's form; "Part" goes | ruled | "The words (record keeper, 2026-12-09, option (b))"; "On the I/O reader-rules draft" (2026-12-09); Done: TRF-141. `IO-85`'s "Each exit status:" (POSIX's heading) is the same rule |
| Each entry: its name, what it is in one sentence, its default ("It has no default." / "Absent, …") | open (all standing entries do it) | gap answer IO 5; `io.md` §6 |
| An I/O record's entries are sections; its examples are not | ruled | ruling (11) |
| recs-db reads the I/O form itself | ruled | ruling (12) |
| "The writer:" for what the grammar cannot say | ruled | 0.3 |
| "Example:" / "Example, <what it shows>:", a block, then one sentence that reads it | ruled | ruling (9) words: "'Example:' / 'Example, <what it shows>:' and 'The writer:' stand as the records have them" |
| A refused example | ruled for the four form records; open for other I/O records | ruling (8); 0.7 |
| No who-writes, who-reads, change promise, reader list | ruled | 0.2 |
| Plain verbs, no RFC 2119 capitals | open | `io.md` Q6; every standing I/O record |

### 1.2 What already stands, to cite

- `IO-86: A block is read whole, from its begin line to its end line`
  (blocks, and VCHAR for every grammar that cites it).
- `IO-98: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`.
- `IO-92: A record is named in a file by its handle or its identifier`.
- `IO-91` for the record's heading, edges and text around it.
- Not cited, as 0.4 gives: `BR-93` and `BR-94: A file or object is read in any case or order only where this rule says`
  (strict reading, case and order), `BR-95` to `BR-101`.

### 1.3 Open questions

1. **The opening words.** Eleven records open "Grammar (ABNF, RFC 5234), for …"
   (three of them "Grammar (ABNF, RFC 5234)." with no "for"); `IO-85`,
   `IO-87` and `IO-97` open "Format: …". Sources: `io.md` §6 gives both;
   gap answer IO 3 leaves the words to the record keeper. Recommendation:
   "Format:" and the notation with its standard for every record ("Format:
   ABNF (RFC 5234), for …", "Format: JSON (RFC 8259): …"), after the
   decision sentence, since one word then covers a grammar, a JSON object and
   POSIX streams, and `IO-85` already sets it beside the decision sentence.
2. **The word for a category's fields.** `IO-99` writes "Each field, the body
   of its section …"; ruling (9) names no word for fields. Recommendation:
   "Each field:", beside "Each section:".
3. **How a citation names an entry as a section.** Ruling (11) makes entries
   sections; no record gives their key. Gap answer IO 5: the entry's name,
   as `X-8 §barcode`. Recommendation: the rule's, member's or section's name
   as written in the list (`§KIND`, `§title`, `§Example`).
4. **A refused example in every I/O record a reader refuses, or only in the
   four form records.** Sources: every format specification gives one where
   the reader refuses (knowledge base, `Published format specifications give the grammar, what each field means, what a reader must do with it, and examples`).
   Recommendation: required wherever the business rules on reading name a
   refusal of that form; each record takes it at its next change.
5. **A single-sentence writer.** Five records write "The writer writes …" as
   a sentence, five as a list under "The writer:". Recommendation: both
   stand, as ruling (9)'s "as the records have them" reads.

### 1.4 Title form

Ruled: a name, its text's first sentence the decision (titles ruling,
option (b)). `IO-85: Exit statuses and streams of recs-db` is the one standing
I/O title in that form. Candidate for the form record itself: "The text of an
I/O record" (candidate).

### 1.5 Standing I/O records that would take a successor

14 stand. 13 would take one for the title (all but `IO-85`; "IO-72 keeps its
title for now", 2026-12-09, now `IO-86`), each moving its title's sentence
into the text's first line. The main deviations besides the title:

- No decision sentence first: 13 (all but `IO-85`).
- Opening words, per question 1: 11 open "Grammar (…)".
- No refused example (ruling (8)): `IO-90`, `IO-94`, `IO-95`, `IO-99`
  (logged in rework.org: "IO-74, IO-75, IO-76 and IO-82 have no refused
  example (ruling (8)); at their next change").
- Lead words outside ruling (9): `IO-97` ("Each member, and what it spells of
  the proposal, …", "Each member of a record:"), `IO-99` ("Each field, the
  body of …").
- `IO-89`: "gives,;" (rework.org, found 2026-12-10); `IO-97` keeps
  `IO-80`'s sentence on the source (rework.org open item).
- `IO-91`: its list of the forms with sections, which the IO and UI drafts
  change in any case.

Moves are heavy: `IO-86` 10, `IO-89` 10, `IO-91` 10, `IO-92` 9, `IO-98` 8
citers.

---

## 2. BC: the form of a bounded context record

### 2.1 What it must say

| Point | Ruled / open | Settled by |
|---|---|---|
| Title: the context's name, the word | ruled | titles ruling, option (b) ("the word for a term and a bounded context") |
| No fixed suffix | ruled | ruling (23) ("A bounded context's name takes no fixed suffix (not important)") |
| Text: its purpose, one sentence, naming whom the context serves | ruled | ruling (23) ("Its purpose names whom the context serves … The purpose is one sentence") |
| Whom: "the people who decide what a project holds true", `BC-1`'s words | ruled for the standing three | "On the bounded-contexts draft" (2026-12-09); Done: TRF-143 |
| The part of the work it serves, in words no term defines; it uses no term | ruled | rework.org 2026-12-03 ("A bounded context is described by its purpose … in words no term defines, so it uses no term") |
| No relationships to other contexts, for now | ruled | ruling (23) |
| No edges, no sections, no fields | ruled | `BR-66` (a bounded context points to no other category); `IO-91` |
| Opens "Gives …" | open | all three standing records do; nothing rules it |

### 2.2 What already stands, to cite

- `ADR-115 §Decision: Each term and each bounded context is a record of its own`.
- `IO-91` (KIND; no BELONGS_TO on a bounded context).
- `DD-44: A record is of one category, named by its prefix`.

### 2.3 Open questions

1. **Whether the purpose opens on a fixed verb ("Gives the people who …").**
   Sources: `bc.md` §6 asks only that it open on what the context does.
   Recommendation: not fixed; the grammar is one sentence, and the writer's
   list says it names whom it serves.
2. **Whether a context's name may be used in other records uncited** (`bc.md`
   Q2). Sources: Evans makes the name part of the language; `BR-66` gives
   only a term an edge to a bounded context. Recommendation: leave it out of
   the form; it is a question for the records that would use the name.

Neither blocks the draft.

### 2.4 Title form

Ruled: the word. All three match.

### 2.5 Standing records that would take a successor

3 stand (`BC-1`, `BC-5`, `BC-6`); none deviates since TRF-143. 0
successors.

---

## 3. UL: the form of a ubiquitous language record

### 3.1 What it must say

| Point | Ruled / open | Settled by |
|---|---|---|
| Title: the term, the word as its context spells it | ruled | titles ruling, option (b) |
| One BELONGS_TO edge, never named in the text | ruled | `BR-75: A term belongs to one bounded context` (not cited, 0.4); rework.org 2026-12-02 ("a UL record names its bounded context") |
| The definition says what the thing is; a sentence on where or how the thing is written or shown comes out | ruled | ruling (16); Done: TRF-142 |
| The definition substitutes for its term; an adjective term is defined by a participle phrase | ruled | ruling (17); "Status terms (record keeper, 2026-12-09, option (a))"; Done: TRF-138 |
| No definition by a list | ruled | ruling (18); Done: TRF-142 |
| No field for the words refused for it | ruled | ruling (19) |
| A second sentence is allowed, in general | ruled | ruling (20); gap answer UL 5 bounds it: "a fact every instance carries, unless another record holds that fact" (open as a bound) |
| No behaviour in the definition | ruled | rework.org 2026-12-08 ("UL-58, UL-59 and UL-67 without behaviour"); Done: TRF-129 |
| A sentence restating a decision the term cannot cite comes out | ruled | `BR-89` example 3 (not cited, 0.4) |
| Each term the text uses is cited in double brackets, with the words its sentence says | ruled | `BR-86` (not cited); `IO-98` (cited) |
| The genus first, then what sets it apart | open | knowledge base, `Published glossary entries name the kind a term is and what sets it apart and keep usage and behaviour out`; followed by every TRF-142 successor, never ruled |
| No example of an instance | open | `ul.md` Q4 |

### 3.2 What already stands, to cite

- `IO-91` (BELONGS_TO, USES, KIND UL; its first example is a term).
- `IO-98` (a term's citation with the words its sentence says).
- `ADR-115 §Decision`.
- `DD-38` (the belongs-to edge).

### 3.3 Open questions

1. **Which word forms a term covers.** Open item (rework.org, 2026-12-09): "a
   verb that cites a status term does not pass the substitution test. The
   sources match a definition to its term's part of speech and give a word
   with two senses two labelled definitions (git "commit": "As a noun: …",
   "As a verb: …")". Recommendation: the form says a citation's words may be
   an inflected form only where the definition reads in its place; the
   record keeper decides separately between a labelled second sense and a
   verb of its own. This is the question most likely to change the form.
2. **May a term use a term of another bounded context?** Open from TRF-131
   (`UL-91: Quote` (Record management) uses `UL-75: Retirement` (Proposal
   context)). Sources: the canvas keeps a context's language inside it;
   Evans translates at a context's border. Recommendation: allowed, cited
   with its context, since `UL-91` already does it and a successor would
   have no other word.
3. **Genus first, as a fixed part of the form** (3.1). Recommendation: yes,
   in "The writer:", as TRF-142 already followed it.
4. **No example** (3.1). Recommendation: none, as ruling (19) keeps the
   record to the definition and `ADR-132 §Context` asks for only what the work
   needs.

### 3.4 Title form

Ruled: the word. All 39 match (1 to 2 words, none over 20 characters).

### 3.5 Standing terms that would take a successor

39 stand. About 6 deviate, most already logged in rework.org:

- `UL-51: Withdrawn`: a noun phrase, not a participle phrase (logged:
  "UL-51 Withdrawn takes a participle phrase … in a proposal of its own").
- `UL-106: Citation`: reaches a knowledge-base heading while its genus,
  Reference, is "a mention of a record" (logged, found 2026-12-09).
- `UL-66: Record name` and `UL-101: Identifier`: each defined by the other
  (logged, found 2026-12-09); `UL-66` also carries a purpose ("what bounds
  what is said to that record") in its difference.
- `UL-74: Agent`: behaviour in the definition ("drafts record changes and
  sends them at the record keeper's direction") and "The LLM agent" as its
  genus.
- `UL-15: Term`: uses "ubiquitous language" and "bounded context",
  which no term defines, uncited.
- `UL-105: Edge`'s second sentence ("An edge may name sections of the
  record it names") is allowed by ruling (20) only if no other record holds
  it; `DD-38` gives each edge its sections. To check.

Each is a small successor, but a term has many users (`BC-5` alone has 29
belongs-to edges; a term's users take only a move, as TRF-142 moved 502
edges).

---

## 4. SG: the form of a style guide record

### 4.1 What it must say

| Point | Ruled / open | Settled by |
|---|---|---|
| Title: a name, the headword | ruled | titles ruling, option (b); `BR-90` example 2 ("Date") |
| "Where it applies" is required, in the first sentence | ruled | ruling (13); "Where SG-2 applies" (2026-12-09); Done: TRF-144 |
| The first sentence states the rule (with where it applies) | ruled | titles ruling, option (b) ("whose text's first sentence states the decision") |
| One component, one reason to change; a section becomes a record of its own only when something besides that component cites it | ruled | rework.org 2026-12-08 ("A style guide record is one component with one reason to change …") |
| Its border falls where one decision likely to change is held in one place | ruled | rework.org 2026-12-09 ("by Parnas's wording") |
| A style guide record with one citer stands, for now | ruled | rework.org 2026-12-09 |
| Base rules and elements are one form | ruled | ruling (15) |
| No rule on slots: an element's words as a slot, an example or both | ruled | ruling (14) |
| A variation is a record of its own that cites the record it varies | ruled | rework.org 2026-11-27 ("No override"); ruling (2); Done: TRF-144 (`SG-10: A record name in a reply recs-db gives` cites `SG-9`) |
| An element built from another cites it in one line ("Each citation in it is written as … gives.") | open | `SG-6`, `SG-8`, `SG-10`, `SG-11` do; `sg-css-patterns.md` §6 item 3 |
| "Recommended:" then "Not recommended:", whole samples on the prefix EX | open | all eight standing records; knowledge base, `Published style guide entries state one rule under a headword, in a sentence or two, with an example`; gap answer SG 3 |
| Edges only to terms and style guide records | ruled | `BR-66` |

### 4.2 What already stands, to cite

- `IO-91` (KIND SG; no sections), `IO-98`.
- Nothing else: the rules on style guide records stand in rework.org, not in
  records the form can cite.

### 4.3 Open questions

1. **How a "Not recommended" sample says what makes it wrong.** `SG-4` and
   `SG-5` put one trailing line after all the samples; `SG-6` to `SG-11` give
   a clause after each sample (", for …"). Sources: `sg-design-systems.md` §6
   item 9 and `sg-tokens-content.md` §6 item 8 give the trailing line.
   Recommendation: the clause after each sample, as six of the eight do; it
   keeps each reason beside its sample.
2. **Are the samples sections, and does recs-db read the form?** Sources:
   `sg-tokens-content.md` Q9 asks; nothing cites a sample today, and every
   citer cites a style guide record whole. Recommendation: no sections and
   no reading, so `IO-91`'s "no fields and no sections" stands for style guide
   records and the draft takes no `IO-91` successor.
3. **Must the headword be a term?** Precedent: "Question card", "Candidate
   mark" and "Quote" became terms with their records (rework.org 2026-12-09;
   Done: TRF-131); "Reference to a record" and "A proposed record's section"
   are built from terms. Recommendation: the headword is a term or built
   from terms, and a new word waits on agreement (`BR-64`).
4. **A "when not to use" part.** The design systems give one
   (`sg-design-systems.md` §6 item 3). Recommendation: no; "Not recommended"
   holds it.

### 4.4 Title form

Ruled: a name. Open item in rework.org: "SG-9's title is its whole rule as a
sentence, where BR-90 gives a style guide record a name; with the title
successors."

### 4.5 Standing records that would take a successor

8 stand. 3 deviate:

- `SG-9: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`:
  the title (124 characters, a sentence). 11 citers to move.
- `SG-4: Question card` ("Present the example the record keeper decides from
  …") and `SG-5: Candidate mark` ("Mark a rule the agent gives …") do not say
  where they apply in the first sentence (ruling (13)). 1 and 3 citers.
- Question 1, if ruled for the clause: `SG-4` and `SG-5` again.

---

## 5. UI: the form of a UI record

### 5.1 What it must say

| Point | Ruled / open | Settled by |
|---|---|---|
| Title: a name; the text's first sentence states the decision | ruled | titles ruling, option (b) |
| Each condition is a section with a key | ruled | ruling (4) |
| One example to each condition that has words of its own | ruled | ruling (5) |
| The words a person reads are given as `Say '…'`, slots in square brackets named by what fills them | open | all ten standing records; `ui.md` §6 item 4; ruling (14) leaves slots free for style guide records only |
| A command's exit status and streams are not in the UI record: it cites `IO-85` ("The reply's exit status and stream are as IO-85 gives.") | ruled | ruling (1); Done: TRF-140 |
| Lines shared by several replies are held once, in a UI record the others cite | ruled | ruling (3); Done: TRF-139 (`UI-49: The end of a reply that refuses a change`) |
| Each style guide record it follows is cited, by an edge, in one line ("Each citation in it is written as … gives."), and never restated | ruled | rework.org 2026-12-08 ("each UI record cites the style guide records it follows"); `BR-89` |
| A listing that finds nothing says so in a sentence; its words are in the listing's UI record | ruled | "Empty listings (record keeper, 2026-12-09, option (b))" |
| It names no use case step it serves | ruled | rework.org 2026-12-03 ("a UI record names no step it serves"); `BR-66` |
| A sub-screen is a screen: a reusable part of replies is a UI record, not a style guide record | ruled | rework.org 2026-11-27, "Placement between UI and SG"; ruling (3) |
| recs-db reads the UI form (needed for the sections of ruling (4)) | ruled in effect | TRF-139 open item ("Ruling (4) waits on a UI text form (an I/O record), an IO-84 successor and the service reading UI sections"); 0.11 |
| It says whose reply it gives, the agent's or recs-db's | open | remedy logged under the SG-2 finding (rework.org, 2026-12-09): "each UI record names whose reply it gives, the agent's or recs-db's" |

### 5.2 What already stands, to cite

- `IO-85` for the exit statuses and streams of recs-db replies (in each UI
  record, not in the form: the form names the line).
- `IO-86` for a block holding a screen's HTML, CSS or diagram source (`IO-91`'s
  last example is a UI record).
- `IO-98`, `IO-91`.
- Not cited, as 0.4 gives: `SG-9`, `SG-10`, `SG-11`, `UI-49`. The form says
  that a UI record cites the style guide records it follows; the records it
  names are each UI record's own edges.

### 5.3 Open questions

1. **The key of a condition's section, and whether the unconditional part
   has one.** `UI-49` keys its lines 1 to 5; the other nine write "Where …"
   paragraphs. Sources: `ui.md` §6 item 5 (one presentation to each
   condition); gap answer UI 4. Recommendation: number the conditions from
   1, as `UI-49` and a business rule's examples are numbered; the opening,
   which holds in every condition, is unkeyed and cited by the record whole.
2. **Whose reply.** Recommendation: the first sentence names it ("The reply
   recs-db gives …", "The agent's reply …"), which also says where the record
   applies, as `BR-102` reads a record's first sentence. This was the cause
   of the SG-2 misreading (rework-material/analysis/sg-2-context-missed.md).
3. **Is `Say '…'` the fixed way to give words?** Recommendation: yes, for a
   UI record (the eval asserts the words); ruling (14)'s freedom stays with
   style guide records.
4. **The title.** All ten are "The reply that …" or "The end of a reply that
   …": noun phrases that name the reply by its situation, which the sources
   give for error messages (`ui.md`); five run over 65 characters (`UI-46`
   90, `UI-51` 84, `UI-59` 78, `UI-52` 72, `UI-57` 66). The sources' view
   names are 1 to 3 words. Recommendation: keep "The reply …" as the UI
   name form and shorten the five, rather than 1-to-3-word names, which
   would not tell a reader when to open the record (`BR-90`).
5. **One form for an agent's reply, a command's output and a future
   screen** (survey Q7). Recommendation: one form now; a screen's artifacts
   go in blocks, as `IO-86` gives.

### 5.4 Title form

Ruled: a name (titles ruling); rework.org: "The standing UI, I/O, data
description and style guide titles take their category's form through
successors". Which name form is open (question 4).

### 5.5 Standing UI records that would take a successor

10 stand; all 10 take one once the form gives keyed sections (ruling (4)).
The main deviations:

- Conditions not keyed as sections: all 10 (`UI-49`'s keys are not sections
  in the store; its citers name them in words, "gives at 1, 3 and 5").
- No example for a condition with words of its own (ruling (5)): `UI-50`
  (retired), `UI-57` ("No open proposals."), `UI-59` ("No [category] is
  proposed."), `UI-60` (the answer to a question about no situation).
- Not saying whose reply: `UI-46`, `UI-47`, `UI-49`, `UI-50`, `UI-51`, `UI-52`.
- Titles over 65 characters: `UI-46`, `UI-51`, `UI-52`, `UI-57`, `UI-59`.
- Logged in rework.org: `UI-49` to `UI-52` say "change" for `UL-103: Record change`;
  `UI-52` writes a description on a cites edge; `UI-46`, `UI-47`, `UI-49`,
  `UI-50`, `UI-52` lack edges to `SG-6` and `SG-11`; `UI-51` has no "Back
  to …" line; BR-69 and BR-73 examples cite the wrong closing line.
- Found here: `UI-59: The reply that lists a projection's records, in the order of their identifiers`
  has no citer, so no use case reaches it.

Moves: `UI-52` has 34 citers, `UI-60` 10, `UI-50` 7.

---

## 6. PERF: the form of a performance record

### 6.1 What it must say

| Point | Ruled / open | Settled by |
|---|---|---|
| Cockburn is the source of its shape and its title | ruled | ruling (24) |
| The rest waits for the first performance record | ruled | ruling (24); rework.org 2026-12-03 (the data description form drawn from the first data description) |
| A target for how long one use case takes to deliver its goal, or how often it happens; a timeout is an extension, not a performance record | ruled | rework.org, "Placement tests" (Cockburn's narrow sense) |
| Edges only to terms; the use case cites it | ruled | `BR-66` |
| Cockburn's shape: the time the use case takes ("Performance Target") and how often it happens ("Frequency"), with its peak (1997 paper), hung on one use case | ruled as the source; the parts open | knowledge base, `Cockburn's performance requirement is a time and frequency target on one use case` |

### 6.2 What already stands, to cite

- `DD-44` ("A performance record, prefix PERF").
- `IO-91`, `IO-98`.

### 6.3 Open questions (each waits for the first record, by ruling (24))

1. **The title.** Cockburn hangs the target on the use case's name; a
   performance record cannot cite its use case (`BR-66`). Recommendation:
   the goal in the words the use case's title gives, since that is
   Cockburn's key and tells a reader of performance records which goal the
   target is on (`BR-90`).
2. **One record to a use case (Cockburn's time and frequency together), or
   one to a target** (`perf.md` Q3). Recommendation: one to a use case, as
   Cockburn's two fields are, so the title in question 1 stays unique.
3. **Whether a share of occurrences is required** (`perf.md` Q5; the
   published sources give one, Cockburn does not). Recommendation: decide
   with the first record's number.

### 6.4 Title form

Ruled: Cockburn's (ruling (24)); what that is in this store is open
(question 1).

### 6.5 Standing records

None stands. 0 successors.

---

## 7. The order of the six drafts

| Order | Draft | Records in the proposal | Moves | Open questions to settle before or with it |
|---|---|---|---|---|
| 1 | IO | the I/O form record; successors of `IO-91`, `BR-93`, `UC-133` | about 17 (`IO-91` 10, `BR-93` 3, `UC-133` 4) | 1.3 q1 (opening words), q2, q3; 0.8, 0.10 |
| 2 | BC | the bounded context form record; a `UC-133` successor | 4 | none blocking |
| 3 | UL | the term form record; a `UC-133` successor | 4 | 3.3 q1 (word forms) |
| 4 | SG | the style guide form record; a `UC-133` successor | 4 | 4.3 q1, q2 |
| 5 | UI | the UI form record; successors of `IO-91`, `BR-93`, `UC-133` | about 17 | 5.3 q1, q2, q4 |
| 6 | PERF | none now | 0 | waits for the first performance record (ruling (24)) |

Why this order:

- **IO first**: every form record is an I/O record (0.1), so the I/O form
  fixes the opening words, the decision sentence and the list words the
  other five are written in; drafted first, none of the five needs a later
  successor for its own shape (ruling (9) would otherwise owe one at each
  next change). It also makes the first `IO-91` and `BR-93` successors.
- **BC, then UL**: almost wholly ruled (rulings (16) to (23), TRF-138,
  TRF-142, TRF-143), no sections, nothing for recs-db to read; small drafts
  that try the I/O form. BC has nothing open.
- **SG before UI**: a UI record cites the style guide records it follows,
  so where a style guide record applies and how it is named are settled
  before the UI form says how a UI record cites them.
- **UI last of the five**: the most open questions, the only other form that
  changes `IO-91` and `BR-93` (so after IO's successors stand), and the one
  whose standing records' successors are heaviest (`UI-52`'s 34 citers).
- **PERF waits**: ruling (24).

The drafts may be written in parallel, but if each carries its `UC-133`
successor (0.10) they are accepted one after another, each re-drafted on the
`UC-133` successor before it; IO and UI also share `IO-91` and `BR-93`.

After the six, the successors of section 5 of each (title and form): IO
about 13 records, UI 10, SG 3, UL about 6, BC 0, PERF 0; then the
attachments for all ten form records (0.8).
