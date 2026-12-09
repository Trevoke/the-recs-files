# Best-guess answers to the open form questions

Read-only analysis, 2026-12-09, of the questions in section 3 of
`rework-material/open-items-2026-12-09.md`, with the detail behind each in
`rework-material/form-research/gap.md`. Each record named here was opened
with `./recs-db show`, its edges read with `cites`, `cited-by` and
`lineage`, on the store as it stands after TRF-134. Record numbers are the
current ones: gap.md's `IO-83` is now `IO-84`, `DD-36` is `DD-44`, `DD-40`
is `DD-45`, `ADR-128` is `ADR-132`.

Left out as settled: everything section 3 marks settled; the question on
`ADR-124` (ruled on 2026-12-09: it and the old records stand as history);
and the DD question, since TRF-134 accepted `DD-44: A record is of one
category, named by its prefix`, which holds no F, UW or MSG.

The sources, in the order they decide:

- The vision (`docs/vision.org`): "Every record keeper holds the whole truth
  of their system in records that never contradict one another, each one
  short enough to read, and the system they get back says what the records
  say."
- The standing records, chiefly:
  - `BR-89: A record cites another record rather than restate it`
    - Rule: a record's text does not restate what another record says, and
      cites that record where it rests on it.
    - §3: a term that restates a decision it cannot cite loses that sentence.
  - `BR-90: A record's title is short and tells a reader of its category why and when to open it`
  - `BR-66: A record has edges only to its own category and the categories its category points to`
    - Rule: an I/O format points only to data descriptions, architectural
      decisions and terms; a style guide, a performance requirement and an
      architectural decision only to terms; a term only to bounded contexts;
      a user interface to style guides, I/O formats, data descriptions,
      architectural decisions and terms.
  - `ADR-132: Ship the system as skills`
    - §Context: the agent performs best with only what the work needs in its
      context.
    - §Consequences: each category's template and examples are files in the
      knowledge base, each an attachment of the record that gives the
      category's form.
  - `ADR-126: Make each change to the system in one record, and find what it affects through the graph`
- The rulings in `rework.org`, the most recent first: the Parnas ruling
  (2026-12-09, "each decision likely to change is held in one place"), the
  titles ruling (2026-12-09, option (b)), the placement and granularity
  rulings of 2026-11-27, and "a record with no use case that needs it has no
  reason to exist".
- The research files in `rework-material/form-research/` and
  `docs/knowledge-base/`.

Confidence: **high** where a record or ruling decides it; **medium** where
the sources lean one way and a ruling supports it; **low** where nothing
settles it and the record keeper's preference decides.

---

## UI

### 1. Is a command's stream and exit status part of the UI record, or an I/O record of its own?

**Answer.** An I/O record of its own: one for recs-db's streams and exit
statuses, which `UI-35: The reply recs-db gives when a proposal is revised`
and `UI-36: The reply that lists the open proposals, each by its source record`
cite.

**Why.**
- The knowledge base entry `Published CLI output guidance puts the result on
  stdout and each diagnostic on stderr, gives each failure its exit status,
  and keeps a stable format for scripts apart from the one for people`: the
  exit status is read by scripts, and what scripts read is the stable,
  machine form, described field by field. That is a format between systems,
  the I/O category's ground (rework.org, 2026-12-03: "BR → IO added, for a
  format between systems that no UI shows").
- The UI placement test (rework.org, "Placement tests"): would it change if
  the same steps were presented differently? Rewording a reply leaves the
  exit status alone.
- `BR-66` lets a user interface cite an I/O format, so the UI records can
  point at it; one convention for every command is one decision, held in
  one place (Parnas ruling).

**Confidence.** Medium. The placement is well grounded; the values
themselves (which status for which outcome) are the record keeper's.

**Unblocks.** `UI-35`, `UI-36`, and a new I/O record.

### 2. Is the plain-text record name a style guide record of its own?

**Answer.** Yes. One style guide record for how recs-db writes a record
name, in plain text, citing `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
as the record it varies from. `UI-35` and `UI-36` cite it in place of
their sentence "Each record name in it is written in plain text, as TRF-7:
Define a quote is."

**Why.**
- That sentence stands in both UI records, word for word, with no record
  to cite: one decision in two places, which the Parnas ruling and
  `A record cites another record rather than restate it` forbid.
- rework.org, "No override" (2026-11-27): "A variation is a record of its
  own that points to the record it varies from."
- `sg-tokens-content.md` Q4 and `sg-css-patterns.md` Q8 reach the same
  record from the sources' side (a fixed rendering for each of the
  product's own nouns).

**Confidence.** High.

**Unblocks.** `UI-35`, `UI-36`, and a new style guide record.

### 3. Do the shared words become style guide records, and which wording of "left as it was proposed" holds?

**Answer.** The shared words go into one place, but as a UI record, not a
style guide record: the ending a reply gives when a change does not go
through ("The records are as they were.", "The change is left as it was
proposed.", "Back to [citation of the step].") is a sub-screen that
`UI-39: The reply that tells the record keeper a record no longer stands`,
`UI-40: The reply that tells the record keeper the proposal is already accepted or abandoned`
and `UI-45: The reply that tells the record keeper why a write rule refused a change`
cite. For the wording, "The change is left as it was proposed."

**Why.**
- One place: the three phrases are restated across the three records, and
  the two wordings of "left as it was proposed" have already drifted, the
  failure the Parnas ruling and `A record cites another record rather than
  restate it` exist to stop.
- UI, not style guide: rework.org, "Placement between UI and SG"
  (2026-11-27): "a sub-screen is a screen, used once or by many, and reuse
  does not make it SG"; a style guide record is "a building block that is
  not a screen". These lines tell the record keeper what became of their
  change and where the work goes back to: something the person reads and
  acts on, so a screen. `BR-66` lets a UI record cite a UI record.
- The wording: the record keepers are a team (rework.org, "Actors",
  2026-11-28), and a change refused at acceptance may be a teammate's, so
  "The change" fits every case and "Your change" does not.

**Confidence.** Medium that it is a UI sub-screen (rework.org also says
"When a component becomes SG has no hard rule … the record keeper's
judgement"); low on the wording, which is the record keeper's.

**Unblocks.** `UI-39`, `UI-40`, `UI-45`, and a new UI record.

### 4. Is each condition a section with a key?

**Answer.** Yes. Each "Where …" condition of a UI record becomes a section
with a key, so a business rule example cites the one message a person sees.

**Why.**
- rework.org, "Cite, never restate" (2026-11-27): "A business rule example
  cites the UI record that holds the message a person sees. A change to the
  message reaches the rule." Today `BR-75: A term belongs to one bounded context`
  §2, §3, §5 and `BR-86: A proposed record's text cites in double brackets each term it uses and each use case it calls`
  §2 to §6 cite `UI-45` whole, so a change to any of its messages reaches
  all of them.
- rework.org (2026-11-26): "An edge names the sections it cites, so a
  change to one section travels only from what cites that section"; and
  (2026-11-27) a record "points as cleanly as it can to the information it
  rests on".
- The other forms already make their parts sections: `IO-74: A business rule's text opens with its rule and numbers its examples`
  (examples), `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines`
  (steps, extensions), `IO-82` (invariants).

**Confidence.** Medium. The rulings point one way; it needs recs-db to read
a UI form, which the form record for UI (not yet written, `UC-108` waits on
it) would give.

**Unblocks.** All eight UI records; the business rule examples that cite
`UI-45` and `UI-40`.

### 5. One example to each condition: required, or the writer's choice?

**Answer.** Required for each condition that has words of its own (a `Say`
line of its own); not required where a condition only fills a slot
differently.

**Why.**
- `ui.md` section 6, item 9, from GOV.UK and Cockburn: "one to each
  condition that has words of its own".
- rework.org, "The user interface in the skills": "NO FAILING TEST ABOUT
  THE USER INTERFACE WITHOUT THE UI RECORD IT ASSERTS". The example is what
  the eval and the reifying agent copy; a condition with no example is the
  one most likely to drift (vision: "the system they get back says what the
  records say").
- Against it: `ADR-132 §Context` (only what the work needs) and `BR-90`'s
  shortness. The bound "words of its own" keeps the cost to the conditions
  that need it.

**Confidence.** Low. No record settles it; it trades length against a check.

**Unblocks.** `UI-39` (four conditions, one example), `UI-45` (examples for
a proposal only), `UI-36` (no example of "No open proposals.").

### 6. Does `UI-36` keep a reason to exist with no use case citing it?

**Answer.** It keeps it, and a use case cites it: an extension of step 1 of
`UC-109: Agree to a proposal` (and of `UC-92: Review a proposal`), where the
record keeper does not name the proposal and the agent lists the open ones,
as `UI-36` gives.

**Why.**
- rework.org (2026-11-27): "a record with no use case that needs it has no
  reason to exist". The need is there: `UC-109 §1, §3c: Agree to a proposal`
  - §1: the record keeper asks the agent for a proposal to agree to
  - §3c: the record keeper defers; the proposal stays open

  and `UC-88 §2b1: Change the standing records` agrees "in a sitting of its
  own". A deferred proposal has to be found again; that is what listing the
  open proposals serves. The fault is the missing edge, not the record.
- TRF-109 made the listing on the record keeper's direction (rework.org,
  "recs-db", 2026-12-06).

**Confidence.** Medium. Which use case and step cite it is the drafter's
judgement.

**Unblocks.** `UI-36`; a successor of `UC-109` (and perhaps `UC-92`).

---

## IO

### 1. Is the paragraph on who writes, who reads and whether the form may change required in every I/O record?

**Answer.** The sentence naming who writes and who reads, yes, in every
I/O record. The promise about change, no: only where the format itself
carries something about change (a version, or a stability promise to an
outside reader).

**Why.**
- Who reads a format is who breaks when it changes. The vision's need
  "Changing their mind safely, where a change leaves an older sentence
  untrue and nobody sees it" is served by saying so in the record. The
  knowledge base entry `Published format specifications give the grammar,
  what each field means, what a reader must do with it, and examples` gives
  it in every source.
- The change promise of `IO-79` ("a change to it is this record's
  successor") is true of every accepted record by `ADR-113: Every change to what an accepted record says supersedes it`;
  writing it into nine more records would restate that decision, which
  `A record cites another record rather than restate it` forbids.
- Every standing I/O record is read by a program (recs-db or the service),
  so "only where a program reads it" (`io.md` Q4) comes to the same set.

**Confidence.** Medium.

**Unblocks.** `IO-71`, `IO-72`, `IO-74`, `IO-75`, `IO-76`, `IO-77`,
`IO-81`, `IO-82`, `IO-84`. `IO-80` takes no change promise.

### 2. Do the four form records take a reader's list and a refused example?

**Answer.** Yes, a refused example each, and a reader's list where the
record refuses more than one thing.

**Why.**
- recs-db already refuses texts of all four kinds. A refused example is
  what the eval checks and what the drafting agent learns the boundary
  from (vision: "the system they get back says what the records say").
- The format-specification knowledge base entry gives a reader's duties and
  examples as standard. `IO-79` already writes a "recs-db, reading:" list,
  so the four form records are the odd ones out.
- The four records are the forms `UC-108: Draft a record in its category's form`
  hands the agent with the template and examples; under `ADR-132
  §Consequences`, the examples themselves are attachments, so the record
  needs only one refused example, not a gallery.

**Confidence.** Medium.

**Unblocks.** `IO-74`, `IO-75`, `IO-76`, `IO-82`.

### 3. One spelling for the lead lines?

**Answer.** Yes. The I/O form record (still to be written) fixes one
spelling for each kind of list, and each I/O record takes it the next time
it changes, not in a proposal of its own.

**Why.**
- Five spellings for one kind of line ("Each part of a name:", "Each
  member:", "Each member of a record:", "Each part:", "recs-db:", "The
  service:") is the drift the token and content sources warn of
  (`sg-tokens-content.md` section 3), and a lead line's spelling is the I/O
  form's decision, held in one place (Parnas ruling), which is the form
  record and its template.
- The spelling alone does not make a sentence untrue, so it does not need a
  successor before something else changes the record.

**Confidence.** Medium that it is fixed; low on the words. Candidate shapes
from `io.md`: "Each [member | field | part]:" for entries, "[reader],
reading:" for a reader's duties. The words are the record keeper's.

**Unblocks.** `IO-71`, `IO-77`, `IO-80`, `IO-81`, `IO-84` (when each next
changes).

### 4. Is strict reading stated once, in a business rule each I/O record cites?

**Answer.** Once, yes, but as an architectural decision, not a business
rule: an I/O record cannot cite a business rule.

**Why.**
- `BR-66`: an I/O format points to data descriptions, architectural
  decisions and terms; no edge to a business rule is allowed.
- Reading strictly (refuse whatever the grammar does not read, and send
  nothing) is a technical choice with forces against the alternative
  (lenient reading), which is what `IO-75`'s context, decision and
  consequences hold; `IO-79` already cites decisions (`ADR-108`, `ADR-129`).
- Stated in each record today, it is one decision in many places (Parnas
  ruling; `A record cites another record rather than restate it`).

**Confidence.** High that it is stated once; medium that it is an
architectural decision (the record keeper could also call it a write rule,
but then no I/O record can cite it).

**Unblocks.** A new architectural decision, and a successor of each I/O
record that reads (taken with question 1 or 2, in one proposal).

### 5. Are entries and examples sections?

**Answer.** Yes. Each entry is a section keyed by its name (as `X-8
§barcode`) and each example by its number.

**Why.** The same rulings as UI question 4: an edge names the sections it
cites, so a change travels only from what cites that section; and the
other forms already do it (`IO-74` examples, `IO-76` steps, `IO-82`
invariants). A use case today cites `IO-79` whole for one field.

**Confidence.** Medium.

**Unblocks.** All thirteen I/O records.

### 6. Does recs-db read the I/O form itself?

**Answer.** Yes, if entries and examples are sections (question 5): the
service can only hold a section that recs-db read out of the text.

**Why.** rework.org (2026-12-03): "A record's fields and parts are written
once, in its text; recs-db reads them out of the text by its kind's form."
It does so for the four forms now (`IO-74`, `IO-76`, `IO-82`, `IO-75`).

**Confidence.** Medium; it follows from question 5.

**Unblocks.** No successor; the I/O form record, and recs-db's reading of it
in the reification.

---

## SG

### 1. Is "where it applies" required?

**Answer.** Yes. The first sentence of a style guide record says where it
applies. `SG-2` takes a successor that opens "In a reply to the record
keeper, …", as `SG-6: Reference to a record`, `SG-7: Quote` and
`SG-8: A proposed record's section` already do.

**Why.**
- The titles ruling (rework.org, 2026-12-09, option (b)) and
  `A record's title is short and tells a reader of its category why and
  when to open it`: a style guide record is titled by a name, "whose text's
  first sentence states the decision"; the knowledge base entry `Style
  guides and design systems head an entry with a headword that names what
  it governs, and say when to use it in the first sentence`.
- It ends the overlap with `ADR-131: A comment in code or a test is a citation and nothing else`:
  `SG-2` governs what the system shows people; the code reification's
  comments are `ADR-131`'s. A UI record is a screen (rework.org,
  2026-11-27); a code comment is no screen. And recs-db's plain-text record
  name (UI question 2) is the variation that needs `SG-2`'s scope stated.

**Confidence.** High.

**Unblocks.** `SG-2` (whose successor also takes a name for its title,
under `BR-90`).

### 2. Does the form carry slots?

**Answer.** Where an element has fixed words, yes, as a `Say '…'` line with
slots, the UI records' own spelling; no separate "Form:" section, and none
where the element has no fixed words (a citation's form is a pattern, not
words).

**Why.**
- The question card has fixed words ("The one where", "Rule:", "Given",
  "When", "Then", "(a) … | (b) …") and the candidate mark has one
  ("(candidate)"); `SG-4: Question card` and `SG-5: Candidate mark` give
  them only inside prose and filled samples. A slot line is what an eval
  asserts and what the UI records already use.
- A separate "Form:" section beside the prose would say the anatomy twice
  in one record (`sg-css-patterns.md` Q2 leaves it open).

**Confidence.** Low. The sources split (`sg-css-patterns.md` gives slots,
the design systems give filled examples), and no ruling covers it.

**Unblocks.** The six style guide records, in the style guide form record.

### 3. Are the base rules and the elements one form or two?

**Answer.** One form: a name, a first sentence that says where it applies
and states the rule, then "Recommended:" and "Not recommended:".

**Why.**
- Since TRF-131 each style guide record is "one component with one reason
  to change" (rework.org, 2026-12-08) and each holds one decision (Parnas
  ruling, 2026-12-09). `SG-4` and `SG-5` (elements) and `SG-2`, `SG-6`,
  `SG-7`, `SG-8` (rules) now all have that shape; what differs is
  content (an element lists its pieces in order), not form.
- The titles ruling gives every style guide record one title form, a name.
- Two forms would mean two form records and two templates for one
  category, against `UC-108`'s one form to a category.

**Confidence.** Medium.

**Unblocks.** `SG-2`, `SG-4`, `SG-5`, `SG-6`, `SG-7`, `SG-8`, through the
style guide form record.

### 4. Do the variations and the shared words of the UI records become style guide records?

See UI questions 2 and 3: the plain-text record name becomes a style guide
record; the shared endings become a UI sub-screen.

(Not a question: "No message ends in a period" and recs-db's renderings of a
section list and a status are missing records. They wait on what the
record keeper wants recs-db to print; the plain-text record name of UI
question 2 is the first of them.)

---

## UL

### 1. Where do the layout sentences go?

**Answer.** Out of the terms, and nowhere new where another record already
holds them: `UL-62: Identifier` and `UL-64: Title` lose what `IO-84: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`
gives, `UL-80: Citation` what `SG-2` gives, `UL-77: Invariant` what `IO-82`
gives. `UL-61: Projection`'s "in identifier order", which no other record
holds, goes into a UI record for recs-db's projection listing.

**Why.**
- `BR-89 §3: A record cites another record rather than restate it`:
  - §3: a term that restates a decision it cannot cite loses that
    sentence, as a term has edges only to bounded contexts.

  The same holds for an I/O or style guide record a term cannot cite
  (`BR-66`).
- The order of a listing is how the projection is presented to a person:
  a screen, so a UI record (rework.org, "Placement between UI and SG").

**Confidence.** High for taking them out; medium for where `UL-61`'s order
lands.

**Unblocks.** `UL-61`, `UL-62`, `UL-64`, `UL-77`, `UL-80`; one new UI record.

### 2. Must a definition substitute for its term?

**Answer.** Yes, as the test of a definition. The seven status terms take
successors whose definitions read in place of the adjective ("agreed to by
the record keeper", not "The status of a record …"), in the same change as
the status-term work rework.org already asks for.

**Why.**
- `ul.md`, from ISO 10241 §4.1.1 d): the definition must replace the term
  in context; "an accepted record" read as "a the-status-of-a-record …
  record" fails.
- The knowledge base entry `Published glossary entries name the kind a
  term is and what sets it apart, and keep usage and behaviour out`: genus
  and difference; the status terms have no common genus.
- rework.org, "Improve the status terms, after the bracketing pass"
  (2026-12-07), already wants them reworded (`UL-69: Accepted`, Proposal
  context, "should not be a status"); one change covers both.

**Confidence.** Medium. The test is the sources'; the words, and whether the
term becomes a noun ("Accepted status") or the definition a participle, are
the record keeper's (`ul.md` departure 4).

**Unblocks.** `UL-56: Proposed`, `UL-60`, `UL-69: Accepted`,
`UL-70: Abandoned`, `UL-85: Superseded`, `UL-86: Retired`, `UL-87`
(gap.md's UL-58, UL-59 and UL-67 are now UL-85, UL-86 and UL-87); every
record that uses them takes only a move of its edge.

### 3. Is a definition by list allowed?

**Answer.** No where another record holds the list: `UL-78: Edge` drops its
list of edge kinds, which `DD-38` defines. For `UL-72: Record change`, a
closed list the record keeper wrote themselves, it may stay.

**Why.**
- `UL-78`'s list restates `DD-38`, which a term cannot cite (`BR-66`), so
  `BR-89 §3` takes it out.
- The record keeper defined a record change as a list (rework.org,
  2026-11-28: "A record change is proposing, revising, accepting,
  abandoning, superseding or retiring a record"); no other record holds
  that list, so it restates nothing. ISO 10241 allows a short, closed
  extensional definition (`ul.md` departure 5); the cost is that a new act
  supersedes the term.

**Confidence.** Medium for `UL-78`; low for `UL-72`, which is the record
keeper's own wording.

**Unblocks.** `UL-78`; `UL-72` only if the record keeper wants it by genus.

### 4. Does a term keep its refused words, and under what label?

**Answer.** No field and no label. A renamed term's old word is already
kept in its lineage; a synonym that was never a term is handled by the
2026-12-09 ruling that no record says it.

**Why.**
- `./recs-db lineage UL-68` shows `UL-21: Falsified sentence` and
  `UL-35`; `lineage UL-81` shows `UL-18` and `UL-57: Realization`. The
  superseded records are the history (ruling of 2026-12-09, option (a):
  the store keeps superseded records as history).
- rework.org, "Open" (2026-12-09): "a definition may explain a category as
  'a kind of record' (`UL-49` stands), but a record never says 'a kind'
  where it means a category."
- `ADR-132 §Context`: a word in every read of a term that the work does not
  need lowers the agent's accuracy, most of all a word that resembles what
  the work needs, which a refused synonym is.

**Confidence.** Medium.

**Unblocks.** Nothing to change: `UL-49: Category`, `UL-68: Invalidated sentence`
and `UL-81: Reification` stand.

### 5. May a term carry a second sentence?

**Answer.** Yes, one sentence of a fact every instance carries, unless
another record holds that fact. For `UL-1: Record`, "Every record belongs
to one category" comes out: `DD-44` now holds it.

**Why.**
- The glossary knowledge base entry: "A second sentence, where there is
  one, is a fact the term always carries ('Every cluster has at least one
  worker node')". The record keeper let `UL-49: Category`'s second
  sentence stand (2026-12-09).
- `DD-44: A record is of one category, named by its prefix` (TRF-134) holds
  the fact; `UL-1` cannot cite it (`BR-66`), so `BR-89 §3` takes the
  sentence out.

**Confidence.** Medium (high for the general answer, medium for `UL-1`).

**Unblocks.** `UL-1`. Its uncited "identifier", "title" and "category" stay
uncited either way, as `BR-67` refuses the loop.

---

## BC

### 1. Does `BC-2` drop its sweep clause now?

**Answer.** Yes, now: one successor of `BC-2: Record management` without
"and carries a changed word into every place that uses it".

**Why.** rework.org (2026-12-08, done by TRF-127): "Sweep goes away, as a
term and as a concept: a sweep is a reification that only brings citations
and words in line". Carrying a word into the code is `BC-4`'s work; within
the records it is a proposal's successors, which `BC-1` and `BC-2` already
cover. The clause now says something no other record says, which the vision
forbids ("records that never contradict one another").

**Confidence.** High.

**Unblocks.** A successor of `BC-2`; its terms' edges move to it in place,
with no successors.

### 2. Does `BC-4` wait for the bounded contexts for reification?

**Answer.** No. Reword "working software" now, in words that hold for any
reification modality; splitting reification into contexts is a decision of
its own, later.

**Why.**
- rework.org (2026-12-09, on the question card's context): "Record
  reification covers every modality". `BC-4: Record reification` says
  "Takes a project from first ideas to working software", which a project
  whose modality is skill text or documentation contradicts.
- The split (rework.org, "Reification", 2026-12-08) is "a direction, not
  yet drafted", and in group 2; the wording fix is a gap successor, group 1
  (the record keeper's order of 2026-12-09). Parnas: two decisions, two
  changes.
- A bounded context uses no term (rework.org, 2026-12-03), so the new words
  avoid "reification" and "modality".

**Confidence.** Medium. Fixing now and splitting later is two changes where
waiting is one; the record keeper may prefer one.

**Unblocks.** A successor of `BC-4`.

### 3. The name suffix; people or a project; one to three sentences; relationships

**Answer.**
- **Suffix:** no fixed rule; a context is named by the part of the work it
  serves, and keeps "context" only where its bare name would read as one of
  its terms. `BC-1: Proposal context` stands ("Proposal" alone is
  `UL-73`).
- **Who is served:** people, as `BC-1` names them ("the people who decide
  what a project holds true"); `BC-2` and `BC-4` take that in the
  successors above.
- **Length:** one sentence.
- **Relationships:** not in a bounded context record now; the uses edges of
  terms across contexts show them, and this waits on the open item from
  TRF-131 (whether a term may use a term of another bounded context).

**Why.**
- Suffix: the titles ruling gives a bounded context "the word", and
  `A concept goes by one term` with the 2026-12-09 ruling ("terms exist for
  unambiguity") argues against a context spelled like a term.
- People: rework.org (2026-12-03): "A bounded context is described by its
  purpose, the part of the work it serves and for whom". A project is what
  is served on, not whom.
- Length: all three stand at one sentence; `BR-90` and `ADR-132 §Context`
  ask for short; the canvas's longer purpose carries sections this project
  left out on purpose (`bc.md` section 5).
- Relationships: `BR-66` lets a bounded context point to no other category;
  the context map is a reading of the graph, not a record.

**Confidence.** Low for the suffix and the length (the record keeper's
taste); medium for people and for relationships.

**Unblocks.** `BC-2`, `BC-4` (with the two successors above); `BC-1` only
if the record keeper wants the suffix gone.

---

## PERF

### 1. The form of the first performance record, and its title form

**Answer.** The form waits for the first performance record and is drawn
from it, as the data description form was. Best guess at that form:
`perf.md`'s candidate (a required "Target" sentence with the bound, the
clock's start and stop and the share; optional peak, conditions and
examples; one target to a record). Its title is the target as one sentence,
as a business rule's is.

**Why.**
- rework.org (2026-12-03): the data description form was "drawn from [the
  first data description], over inventing a data description form before
  any data description exists". Nothing has changed that would make PERF
  different, and `./recs-db projection PERF` is empty.
- rework.org, "Placement tests": PERF is "Cockburn's narrow sense: a
  target for how long one use case takes to deliver its goal, or how often
  it happens"; the knowledge base entry `Cockburn's performance requirement
  is a time and frequency target on one use case`.
- Title: the titles ruling says each category takes its sources' form, and
  the performance sources split (Planguage's tag, Cockburn's use case name,
  Volere's sentence with a number; `titles.md` section 2). A performance
  record points only to terms (`BR-66`), so a title naming its use case
  would restate the edge the use case holds; the sentence form is the one
  that tells a reader of the category why and when to open it (`BR-90`),
  and the knowledge base entry `Business rule and performance sources head
  a requirement by its one-sentence statement, or by a short name beside
  it`.
- `perf.md`'s "Why" section would cite a stakeholder interest, which `BR-66`
  does not allow and no record says how a record cites the knowledge base
  (open from TRF-133); leave it out of the first form.

**Confidence.** High that the form waits; medium for the title as a
sentence.

**Unblocks.** The first performance record, and with it the PERF form
record and template.

---

## UC

### 1. One line to a party?

**Answer.** No. Keep one line to an interest, each keyed, several to a
party where its wants differ; `IO-76` keeps its keys.

**Why.**
- An interest is a section of its use case, linked to its stakeholder
  (rework.org, 2026-11-26, done by 6d66d69), and the records cite one by
  its key: rework.org cites "`Agree to a proposal §5c`, i2". Merging lines
  would make every edge to one want an edge to all of them, against "an
  edge names the sections it cites" (2026-11-26).
- rework.org, "Evals": "Every record reaches the vision through at least
  one stakeholder interest", a check that needs each interest on its own.
- Against it: every published use case gives one line to a party
  (knowledge base, `Published use cases name the scope in a word, write a
  step as one clause, and keep rules out of the steps`). The project's
  tracing to the vision is a need the published examples do not have.

**Confidence.** Medium.

**Unblocks.** Nothing to change: `IO-76`, `UC-88`, `UC-92`, `UC-96`,
`UC-104`, `UC-106`, `UC-107`, `UC-109`, `UC-116` and `UC-117` (gap.md's
`UC-115`) keep their lines.

### 2. Does a subfunction carry stakeholders and a trigger?

**Answer.** Optional, as `IO-76` already allows: a subfunction carries
them where its interests or its start differ from its callers'. `UC-104`
keeps both.

**Why.**
- `UC-104: Answer a question the agent raises` is not only called: its
  trigger includes "or the record keeper asks about one", a start no caller
  gives. Its interests (§i3, §i4) are the ones `UI-48` and the style guide
  records serve; since a UI record has no edge to a use case (`BR-66`),
  they reach the vision only through `UC-104`'s interests (the vision-reach
  check of rework.org, "Evals").
- The published subfunctions carry neither (knowledge base, published use
  cases entry), so for most subfunctions the answer stays "leave them out".

**Confidence.** Medium.

**Unblocks.** Nothing to change: `UC-104` stands.

### 3. Is a two-step scenario allowed?

**Answer.** Yes. The form sets no bound on steps.

**Why.**
- Cockburn's "3 to 9" is guidance he states three ways (3-9, 3-10, 3-11;
  knowledge base, `Cockburn Use Cases — Reference`), and his own summary
  use case Handle a Claim ends in two steps (published use cases entry).
- The shared-subfunction ruling (rework.org, 2026-12-04) moves
  shared steps into the callee, so callers get short: `UC-88: Change the standing records`
  is a summary of two user goals; `UC-91: Abandon a proposal` is a request
  and a write. Padding them would put steps where nothing happens.

**Confidence.** High.

**Unblocks.** Nothing to change: `UC-88`, `UC-91`, `UC-94`, `UC-101`,
`UC-108` stand.

### 4. Does the form gain an open-issues field?

**Answer.** No.

**Why.**
- Records are immutable (`ADR-113`): an open issue closed would supersede
  the use case and move every edge to it, a change to the records for
  bookkeeping.
- rework.org (2026-11-27): "What prompted a change enters the records only
  as content they need in their own right … Nothing is recorded just to say
  why." An open question is not a truth of the system; the vision's records
  hold "the whole truth", not what is undecided.
- The project has a flow for open matters: `UC-104` brings the question,
  and rework.org holds it until the record keeper rules.

**Confidence.** High.

**Unblocks.** Nothing to change: `IO-76` stands.

---

## BR

### 1. Is a list of conditions one rule?

**Answer.** Yes, where the list is the values of one decision. `BR-66`
stays one rule; so does `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`.

**Why.**
- The Parnas ruling (2026-12-09) draws the border at one decision likely to
  change, not at one sentence. `BR-66`'s table is one decision, which
  categories point to which; the record keeper made it and revised it as
  one ("the direction table", rework.org, 2026-12-03), and the service
  checks it as one rule. Nine records would hold one reason nine times.
- `BR-80`'s two cases are one decision (where an updated edge goes) with
  its exception, which the published sources put in the same entry
  (gap.md, check A).
- Against it: EU-Rent reads "a list of conditions" as several rules
  (gap.md, BR), and both run long (about 110 and 100 words). The examples,
  not a split, carry the precision (rework.org, 2026-11-26: "the examples
  carry the precision").

**Confidence.** Medium.

**Unblocks.** Nothing to change: `BR-66`, `BR-80` and `BR-86` stand.

### 2. Does a business rule that only repeats a data description's invariant stand?

**Answer.** It stands. `BR-75` and `BR-78: A proposal has a title` cite
their invariant, and exist for what the invariant does not hold: the
examples, and the refusal a use case and the service name.

**Why.**
- `A record cites another record rather than restate it` is met: each
  rule's line says "as `DD-45 §v3` gives" and "as `DD-43 §v1` gives", with
  the edge.
- A different reason to exist is not a restatement (rework.org,
  2026-12-08, on business rule examples beside the question card). The
  invariant says what the data is; the business rule says what the system
  does with a proposal that breaks it, with examples that cite
  `UI-45`, and is what a use case's "Business rules" field and the
  service's write rule point at.
- Without it, a use case would have to cite a data description invariant
  as its business rule, and the refusal's examples would have no home.

**Confidence.** Medium.

**Unblocks.** Nothing to change: `BR-75`, `BR-78` stand.

### 3. Does `IO-74` fix the Given, When and Then lines?

**Answer.** No. `IO-74` keeps an example as free lines after its name; the
Given/When/Then shape lives in the business rule template and examples, as
attachments.

**Why.**
- rework.org (2026-12-07): "a business rule's own examples stay as `IO-74`
  has them (over a successor of `IO-74` and over a new I/O record for an
  example's form)".
- `ADR-132 §Consequences`: the template and its examples are attachments of
  the record that gives the form, so the shape the agent copies is held
  there, in one place.
- Line 46's "Gherkin is constrained to ubiquitous-language verbs" is a
  separate open item and needs its own ruling first.

**Confidence.** High.

**Unblocks.** Nothing to change: `IO-74` stands; line 46 stays open.

---

## ADR

### 1. Does a procedure-shaped decision stand?

**Answer.** It stands. `ADR-110: Move each edge that says what a record rests on to the successor of the record it names, in place`
holds one choice, moving the edge in place, over the two alternatives its
context names; "when … we will" is that choice's condition. It takes a
successor only for its title, under `BR-90`.

**Why.**
- The knowledge base entries `ADR guidance gives the context, the forces,
  the decision, one active choice, and the consequences all that follows`
  and `Published ADRs state the forces a decision answers, the one choice
  made, and what that choice brings`: one choice, stated in the decision.
  `ADR-110`'s context names three options and its decision picks one.
- Its length is in the consequences, which Nygard allows (one or two pages
  for the record).
- rework.org (2026-12-09): "long architectural decision titles are
  shortened (49 of 88 titles are over 65 characters)"; `ADR-110`'s is one.

**Confidence.** Medium.

**Unblocks.** `ADR-110` for its title only.

### 2. Do "harness capability" and "harness profile" become terms, or leave `ADR-9`?

**Answer.** They leave `ADR-9`, if it stands at all: no record and no part
of the reification uses them, so they need no term. But first the record
keeper should say whether `ADR-9: Render each harness's package from capability markers and a harness profile`
still holds: the reification does not carry it.

**Why.**
- `./recs-db search capability` finds the words only in `ADR-9` (and
  "capability" loosely in `ADR-120`). `skills/` has no `{{trf: …}}` marker,
  and `packaging/build.mjs` builds each harness's package with no harness
  profile.
- rework.org (2026-12-09): "Terms exist for unambiguity"; and a term is
  ubiquitous "because it stands in both" the records and the code
  (2026-12-07). Words used in one record and nowhere in the reification
  carry no ambiguity to settle.
- A successor of `ADR-9` is owed either way: its title is long (`BR-90`),
  and it has no edges, predating `BR-86`.

**Confidence.** Low. Whether `ADR-9` still stands, is retired, or comes back
into the reification is the record keeper's.

**Unblocks.** A successor or a retirement of `ADR-9`.

---

## The questions only the record keeper can decide

Nothing in the sources settles these; the answers above are guesses at a
preference:

1. UI 3: which wording of "left as it was proposed" holds, and whether the
   shared ending is a UI sub-screen or a style guide record
   ("the record keeper's judgement", rework.org, 2026-11-27).
2. UI 5: whether one example to each condition with words of its own is
   required.
3. UI 1 (in part): which exit status recs-db gives for which outcome.
4. IO 3: the words of the lead lines.
5. SG 2: whether a style guide record carries slots.
6. UL 2: whether a status term becomes a noun or its definition a
   participle, and the words.
7. UL 3: whether `UL-72: Record change` keeps its list, the record keeper's
   own wording.
8. BC 2 and 3: fix `BC-4` now or with the reification split; the suffix;
   the length of a purpose.
9. ADR 2: whether `ADR-9` still stands, since nothing in the reification
   carries it.

The rest lean on a ruling or a record (`BR-89`, `BR-66`, the Parnas ruling,
the titles ruling, the placement rulings, the data description precedent),
and the record keeper may confirm them as a batch.
