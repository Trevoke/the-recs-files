# Why the foreman read IO-98, ADR-131 and recs-db's output as contradicting SG-2

The question (rework.org, Style guide, 2026-12-09): why did the foreman's
search show three records as contradictions of
`SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
when they are other contexts? And what would let an agent tell, from the
store, what SG-2 is for and where it applies?

Read-only. Every command was run from `recs_db/` against the service on
2026-12-09, as the store stood after TRF-143.

## Short answer

The three records share one term, `UL-106: Citation` (Record management),
and nothing else. The foreman matched them on that term and checked
nothing else. The store has nothing that says which context a style guide
record, an I/O record or an architectural decision belongs to:

- SG-2's text and title say nothing about where it applies.
- No category but a term can have an edge to a bounded context.
- No recs-db command walks from a record up to the use cases that reach it.
- The one statement of what SG-2 is for, in `UC-104: Answer a question the agent raises`, its interests i3 and i4, was superseded on the day of the review, and no standing record holds it now.
- The writing-records skill says that any "sentence elsewhere that says otherwise is falsified", and never asks whether that sentence is about the same place.

Some of this was already in the store and rework.org but was not used (see
"What existed but was not used"). The upward walk could have been done by
hand, and the three records split cleanly when it is done.

## 1. What each command shows (and does not show)

**`./recs-db show SG-2`.** The text opens with "Write a [[UL-106][citation]] as…". It says nothing about who writes the citation, for whom, or where. Its edges are seven `uses` edges, all to terms: Term, Section, Record name, Record, Identifier, Title, Citation. Nothing in the text says what SG-2 is for or where it applies. The title is a rule about every citation.

Compare SG-2's three neighbours in `projection SG`. Each opens with where it applies:
- `SG-6: Reference to a record`: "In a reply to the [[UL-6][record keeper]], cite a record…"
- `SG-7: Quote`: "In a reply to the [[UL-6][record keeper]], give a quote…"
- `SG-8: A proposed record's section`: "In a reply to the [[UL-6][record keeper]], refer to a section…"

SG-2 is the only one of the four that does not.

**`./recs-db cited-by SG-2`.** This answer does carry the context, but only as a pattern the reader has to spot:
```
SG-6: Reference to a record
SG-8: A proposed record's section
UI-46: The reply that tells the record keeper a proposal lacks a successor or the move of an edge
UI-47: The reply that shows a proposal
UI-48: The reply that brings the record keeper a question
UI-49: The end of a reply that refuses a change
UI-50: The reply that tells the record keeper a record no longer stands
UI-51: The reply that tells the record keeper the proposal is already accepted or abandoned
UI-52: The reply that tells the record keeper why a write rule refused a change
```
Every record that cites SG-2 is a reply to the record keeper, or a style guide record that opens "In a reply to the record keeper". None is about a record's text, a code comment or a file. The answer does not say who gives each reply, the agent or recs-db and the service, and the UI records do not say either. `UI-52` gives the service's refusal, for example. So recs-db's output does reach SG-2 today, through the UI records. The ruling of 2026-12-09 now sorts these UI records.

**`uses SG-2`** prints nothing. **`cites SG-2`** prints SG-2's own edges (the same seven terms). **`lineage SG-2`** prints "Nothing supersedes it, and it supersedes nothing." None of these says anything about context.

**`./recs-db context UC-118`** (`UC-118: Answer a question the agent raises`, which reaches SG-2 through `UI-48: The reply that brings the record keeper a question`). It expands only one step down from the use case. It shows UI-48 whole, along with the line "Each citation in it is written as [[SG-2]…] gives", but it does not open SG-2. UC-118 has no interests (it is a subfunction since TRF-136), so this answer carries no reason for citing at all. `context` only works downward from a use case. Nothing goes upward from SG-2.

**`./recs-db search citation`.** It returns a flat list ranked by match, with categories mixed together: BR-84, UL-106, ADR-131, SG-2, UC-122, BR-87, ADR-123, ADR-133, BR-66, … It is not grouped by category, bounded context or use case. `IO-98` is not among the first twenty. To this search, SG-2 and ADR-131 look like the same kind of hit.

**`./recs-db show UL-106`** (Citation):
```
A [[UL-65][reference]] to a [[UL-99][record]] by its [[UL-101][identifier]], and to any [[UL-63][sections]] of it a sentence means; or to a heading of the knowledge base.

belongs_to BC-5: Record management
```
The term covers every citation: one in a record's text, one in a comment, one in a reply, and one to a knowledge base heading. `cited-by UL-106` lists 70 lines: ADRs, BRs, DD-38, IO-86 to IO-98, SG-2, SG-6, SG-8, UCs and UI-46 to UI-52. That is the whole set the foreman went through. Its only shared feature is the term.

**`./recs-db show IO-98`**. The title itself places it: "An edge is written **in a record's text** as … in double brackets". Its `cited-by` lists only BR-93, BR-96 and IO-90 to IO-96, which are the forms and reading rules of record files.

**`./recs-db show ADR-131`**. Here too the title places it: "A comment **in code or a test** is a citation and nothing else". Its Decision reads "each comment in the code reification of any project". `cited-by ADR-131` prints nothing at all. It does not even say that nothing cites the record (the open "empty listings" item in rework.org).

**`./recs-db projection BC`**: there are three bounded contexts. Only terms belong to them.
```
BC-1: Proposal context
BC-5: Record management
BC-6: Record reification
```

## 2. What the records say about context

- `BR-66: A record has edges only to its own category and the categories its category points to`: "a style guide, a performance requirement and an architectural decision [point] to terms; a term to bounded contexts". A style guide record, an I/O record and an architectural decision therefore cannot have an edge to a bounded context. The only ways to learn a record's context are its terms and the records that cite it.
- `DD-38: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`: `belongsTo` is "The proposed term belongs to the bounded context it names". `Edge.isBelongsTo` is "a term's link to its bounded context".
- So the only bounded context SG-2 reaches is BC-5, through UL-106. IO-98 and ADR-131 reach the same one through the same term. In the store, all three records sit in one bounded context.
- `DD-44: A record is of one category, named by its prefix`: the category says what form a record has, not where it applies.
- The way from SG-2 to the vision runs upward: SG-2 ← UI ← UC/BR. Followed by hand, two steps (`cited-by` on each UI record that cites SG-2):
  - UI-46 ← UC-94; UI-47 ← UC-92, UC-121; UI-48 ← UC-118; UI-50 ← UC-101, UC-120, UC-94, UC-96, BR-71, BR-74; UI-51 ← UC-91, BR-69; UI-52 ← 14 BRs, UC-101, UC-121.
  - All of these are use cases of the record keeper working on proposals, and the business rules that refuse their changes.
  - IO-98's path goes only to BRs on how recs-db reads a file. rework.org already notes "No use case cites the business rules on how recs-db reads and writes a file … no path to the vision".
  - ADR-131 has no path at all.
  - The three sets of records reached do not overlap. A tool that showed these paths would have shown three separate contexts.
- What SG-2 is for was written down once, as the record keeper's interests in `UC-104: Answer a question the agent raises` (now superseded):
  - i3: "wants each record referred to by its title: by its identifier alone, one record is impossible to tell from another"
  - i4: "wants to be taken from each citation to the record and every section it carries"

  TRF-136 superseded UC-104 with UC-118, which has no interests (rework.org ruling (26)). The detail "lives in UI-48 and the style guide records", but rework.org records as open: "UC-104's i4 … is held by no style guide record". UC-118's callers got only "wants each question the work raises brought to them answerable from their own records". No standing record says why SG-2 exists.

Rulings in rework.org that bear on this:
- (13) "Where it applies" is required in a style guide record's first sentence. This was ruled on 2026-12-09 and has not been carried out on SG-2.
- Placement between UI and SG (2026-11-27): a style guide record is "a building block that is not a screen, that screens are made with".
- "Everything starts from the use case": "a record with no use case that needs it has no reason to exist."
- Open since 2026-12-08: "How the graph tells decisions about one kind of reification … from those about another". There is also the item for bounded contexts for reification. Both are close to this gap, but are framed only for reification.
- Line 288 (2026-11-27) describes style guide records as "the rules that apply to every message ('cite a record by its title')". Read alone, that sentence supports the unscoped reading.

## 3. What the knowledge base says

- `Style guides and design systems head an entry with a headword that names what it governs, and say when to use it in the first sentence`: "The rule and the situation it applies to come in the entry's first sentence, not in its heading." GOV.UK's first heading on a component page is "When to use this component". "None of the sources read heads an entry with the rule as a sentence." SG-2 falls short on both counts: the rule is in its title, and its first sentence says nothing about where it applies.
- `A component's border encloses one concern…` (Frost): "Design system components are … context-agnostic". A component does not carry its own context; it gets it from the screens that use it. That is why a style guide record needs either its "where it applies" sentence or a way to walk up to the screens that use it.
- `Cockburn links from the use case to the spoke and leaves the link back to a tool`: Cockburn wants the back links from a spoke to the use cases that reach it from a tool ("automated back links"), never written by hand. In this project that tool is missing. `cited-by` goes back one step only, and `context` goes downward only.
- `Published bounded context descriptions state the part of the business a context serves…`: a bounded context holds its language. In the store, membership in a bounded context belongs only to terms, so all of a shared term's uses share one context.

## 4. The gaps

| # | Gap | Evidence | Missing, or existed but not used |
|---|-----|----------|------------------|
| G1 | SG-2 does not say where it applies, and its title is a rule about every citation | `show SG-2`; SG-6, SG-7 and SG-8 open "In a reply to the record keeper"; ruling (13); the headword KB entry; `BR-90: A record's title is short and tells a reader of its category why and when to open it`, example 2 (a style guide record titled by its headword) | Missing from the record. The ruling exists but has not been carried out |
| G2 | No command goes from a record up to the use cases, their interests and the vision | `context` expands downward one step; `cited-by` goes back one step; the two-step walk above had to be done by hand; Cockburn KB entry | Missing (recs-db) |
| G3 | No standing record says what SG-2 is for | UC-104 i3 and i4, superseded by TRF-136; rework.org "i4 … is held by no style guide record" | Lost on 2026-12-09 |
| G4 | Only a term can belong to a bounded context, so one shared term merges every context that uses it | BR-66, DD-38, UL-106 belongs to BC-5; all three "contradicting" records reach BC-5 only | Missing, by rule. Already open for reification |
| G5 | The UI records do not say whose reply they give, the agent's or recs-db's and the service's | UI-46 to UI-52 say "The reply…"; UC-97 §4 has the agent pass on recs-db's reply | Missing. The ruling to sort them came after the fact |
| G6 | The skill's falsification step is not bounded by context, and its search step returns a flat list | recs-writing-records step 5: "whatever it decides, a sentence elsewhere that says otherwise is falsified"; step 1: `search "<intent or phrase>"`; `search citation` output above | Missing from the skill. The same skill also names commands that do not exist (`blast-radius`, `sync`, `stale-citations`) |
| G7 | AGENTS.md says "Open each record that bears" but not how to tell whether a record bears through its path to a use case | AGENTS.md, "Records are read through recs-db" | Missing from the instructions |
| G8 | Empty listings print nothing | `cited-by ADR-131` printed nothing | Known: the empty-listing ruling, owed in recs-db |

### What existed but was not used

- **`cited-by SG-2`.** All nine records that cite SG-2 are replies to the record keeper. That was enough to see SG-2's context.
- **The titles of IO-98 and ADR-131.** They name their own places: "in a record's text" and "in code or a test". Two rules for two different places do not contradict each other. A contradiction needs two records that say different things about the same place, and the foreman did not check for one.
- **SG-6, SG-7 and SG-8.** Their opening words ("In a reply to the record keeper") showed where SG-2's neighbours apply.
- **Sources already cited in draft A's notes.** The foreman opened these, so they were in front of it: `gap-answers-best-guess.md`, SG 1 ("SG-2 takes a successor that opens 'In a reply to the record keeper, …'"), and ruling (13).
- **rework.org's placement rulings.** A style guide record is a building block that screens are made with, and everything starts from the use case.

## 5. Remedies, ranked by how much each would have prevented this

1. **SG-2's successor says where it applies in its first sentence, and is titled by its headword.** This is a records change, for the record keeper to agree. It was ruled on 2026-12-09 and is now drafted. The where-it-applies sentence would have answered the question on the first `show`. Every style guide record should follow it, as ruling (13) says. Writing it into the style guide form record lets `check form` enforce it.
2. **A recs-db command that walks from a record up to every use case that reaches it, with the step or extension, the use case's interests, and the bounded context of each term on the path.** This is reification (recs-db and the service), in the spirit of Cockburn's "automated back links". A query that compares the paths of two records would let an agent check "same context?" before it says "contradicts". Candidate names, all (candidate): `reached-by ID`, `path-to-vision ID`, `context-of ID`. The walk can already be written by hand with `read CYPHER`. An unbounded `MATCH (u)-[*1..6]->(SG-2)` returned superseded use cases as well, so the command must keep to standing records and must not follow supersedes edges.
3. **Restore SG-2's purpose to a standing record.** This is a records change. UC-104 i3 and i4 need a home: in SG-2's successor ("so the record keeper is taken from each citation to the record"), or as interests of the calling use cases. The open item from TRF-136 already names this.
4. **Bound the falsification and contradiction check by context, in the skills and AGENTS.md.** This is reification (skill text, checked by evals). In recs-writing-records step 5, and in the brainstorming skill's "contradicts", add this: a sentence elsewhere is falsified only if it speaks of the same place, meaning the same use case step, the same where-it-applies, or the same reader and writer. Otherwise it is another context and is not raised. Add to AGENTS.md: before calling two records contradictory, show the use case each one is reached from. Remove the commands that do not exist from that skill. An eval case can be written from this incident.
5. **The UI records say who gives the reply (the agent, or recs-db and the service).** This is a records change and has already been ruled ("each UI record that cites SG-2 is sorted").
6. **A context edge for categories other than terms.** This is a records change to BR-66 and DD-38, for the record keeper to weigh. An example would be an edge from a style guide, I/O or architectural decision record to a bounded context, or a scope (candidate) section in their forms. It overlaps the open bounded-contexts-for-reification item. Remedy 2 gives most of the same information without changing the rule.
7. **Group `search` results by category, and empty listings say so.** This is reification. Grouping would have shown SG-2 next to the other style guide records rather than next to ADR-131. The empty-listing fix is already ruled.

What kind of change each remedy is:
- Records changes: 1, 3, 5, 6.
- Reification: 2 and 7 (recs-db and the service), and 4 (skills and AGENTS.md).
- Just practice: before asserting a contradiction, read `cited-by` on each record and the opening sentence of each; compare where each applies.
