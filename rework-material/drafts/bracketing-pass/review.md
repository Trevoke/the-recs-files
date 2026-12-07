# The bracketing pass: review

Draft of 2026-12-07 for rework.org's item "A record's text cites a term in brackets", its remaining part: the bracketing pass, one proposal, drafted by a script, as TRF-101 was. `generator.py` reads the live store (recs-db read commands only) and writes `proposal.org` and `gen.json`; this file is written from `gen.json` by `review.py`; `verify.py` checks the proposal.

Checks:
- `./recs-db check form proposal.org`: "The change would be applied; nothing was written." (4,050 lines, 125 records, about a second; nothing in its size broke.) A copy with one bracket naming a record it has no edge to is refused by `a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to`, so the dry run does apply BR-59.
- `verify.py`: no bracket outside a block names a record its record has no edge to; every uses and calls edge is bracketed, in the text of the part that holds it, except those listed under "Held terms not found"; with the brackets taken out, each text is the text that stands, but for the underlines of the calls, UC-74's repair and UC-87's added citation.
- The edges added close no loop (BR-28); those that would are listed with the doubtful ones.

## Counts

- Successors: 123, by category: ADR 28, BR 21, DD 8, IO 13, UC 12, UI 7, UL 34; and the new business rule, `?edge-cited`. 28 of the successors are records that held no uses or calls edge and take one here: ADR-4, ADR-7, ADR-8, ADR-10, ADR-11, ADR-14, UL-1, UL-3, UL-6, UL-7, UL-8, UL-10, UL-11, UL-13, UL-14, UL-17, UL-18, UL-19, UL-20, UL-22, UL-23, UL-25, UL-26, UL-27, UL-28, UL-33, UL-35, UL-48.
- Uses edges cited where the record already held them: 909 (ADR 285, BR 96, DD 50, IO 107, UC 292, UI 43, UL 36). A part that holds two edges to one term is one bracket.
- Calls edges cited, the underlined phrase as the words: 32, in 8 use cases. No underline is left.
- Uses edges added, each cited: 285. Doubtful uses not added: 174. Held edges not found in their text: 66.
- Moves: 1 edge of 1 standing record outside the proposal (`F-19: The agent cites a record`); every other edge into a superseded record is held by a record that itself takes a successor, whose edge names the successor's handle (BR-57 example 4).
- Standing records outside the proposal, the features and user workflows aside: `ADR-9`, `UL-29` (each read; every use found is doubtful), and the three bounded contexts.

How a bracket is placed: one bracket per edge, at the first use of the term in the part that holds the edge (in the whole text for an edge the record holds), preferring prose to quotes and fields, the noun to a verb form, and, for the two Accepted and the two Abandoned, a word whose sentence is about a record or a proposal as the edge says. A data description cites its uses in its citation line, after its cites and before its imports, with the word its docstrings say (IO-69). A bracket that would have spanned a line break joins the two lines (4 places).

## The new business rule

`?edge-cited`: "A proposed record's text cites in double brackets each term it uses and each use case it calls". A new business rule, not a successor to `BR-59: A proposed record's text cites in double brackets only records it has an edge to`: the two refuse different proposals for different reasons to change. BR-59 refuses a bracket with no edge; this refuses an edge with no bracket. Which brackets count as an edge (a citation inside a block does not, BR-59 §5) and which edges need a bracket (uses and calls; cites and imports could be added later) change apart, and one record holding both would have two reasons to change. UC-87's successor adds it to step 2b1's Business rules line, with a cites edge from 2b1:

```
- 2b1: [[?br-50]]; [[?br-51]]; [[?br-54]]; [[?br-46]]; [[?br-48]]; [[?br-56]]; [[?br-27]]; [[?br-28]]; [[?br-59]]; [[?edge-cited]]
```

Its text, as the proposal holds it:

```
Rule: A [[?ul-40][proposal]] is made, or revised, only while the text of each [[?ul-1][record]] it proposes cites in double brackets, outside a block, each record that record uses or calls, in the text of the part that holds the [[?ul-46][edge]] where a part holds it.

1. The one where the [[UL-15][term]] used is cited
Given the term "Quote" stands
When Ola proposes the term "Expiry date", which uses "Quote", and whose text cites "Quote" in double brackets with the word quote
Then the [[?ul-31][recs files]] propose it

2. The one where the term used is not cited
Given the term "Quote" stands
When Ola proposes the term "Expiry date", which uses "Quote", and whose text says quote with no double brackets
Then the recs files refuse the proposal, naming "Expiry date" and "Quote", as [[?ui-25]] gives

3. The one where the step that calls a use case does not cite it
Given the use case "Renew a loan" stands
When Ola proposes the use case "Return a book", whose step 3 calls "Renew a loan" and says renews the loan with no double brackets
Then the recs files refuse the proposal, naming "Return a book", its step 3 and "Renew a loan", as [[?ui-25]] gives

4. The one where another part cites the term
Given the term "Loan" stands
When Ola proposes the use case "Return a book", whose step 2 uses "Loan", and whose text cites "Loan" in double brackets at its step 1 only
Then the recs files refuse the proposal, naming "Return a book", its step 2 and "Loan", as [[?ui-25]] gives

5. The one where the [[?ul-48][citation]] is inside a block
Given the term "Quote" stands
When Ola proposes the UI record "The quote screen", which uses "Quote", and whose text cites "Quote" in double brackets only inside a block
Then the recs files refuse the proposal, naming "The quote screen" and "Quote", as [[?ui-25]] gives

6. The one where a revision adds the edge
Given Ola's open proposal holds the term "Expiry date", which uses "Quote" and cites it in double brackets
When Ola revises "Expiry date" so that it also uses the term "Loan period", and its text does not cite "Loan period" in double brackets
Then the recs files refuse the revision, naming "Expiry date" and "Loan period", as [[?ui-25]] gives

7. The one where a [[?ul-10][standing record]] uses a term it does not cite
Given the standing use case "Return a book" uses the term "Loan", and its text does not cite "Loan" in double brackets
When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
Then the recs files propose it
```

It is the proposal's source record (`#+SOURCE_RECORD: ?edge-cited`). Its code comes after the agreement.

## UC-74's repair

`?uc-74` writes its Business rules line `- 7, 8: [[?br-58]]`: BR-45's bracket repaired to BR-58, which this proposal also supersedes, so the handle. Its cites edges from 7 and 8 already name BR-58.

## Every added edge

Each a uses edge the record did not hold, for a word its sentence uses in the term's meaning, cited at that word. Use cases and decisions hold it from the part the word is in; other categories from the whole record, as they hold their uses edges now. "n" counts the uses of the term the edge covers there.

### `ADR-4: A plan keeps the citations it was written with`
- `UL-1: Record`, at Context, "records" (n=2): A plan is the work as planned against the records standing when it was
- `UL-13: Sweep`, at Context, "sweep" (n=1): written. A sweep repoints the citations of a superseded record, removes
- `UL-48: Citation`, at Context, "citations" (n=1): written. A sweep repoints the citations of a superseded record, removes
- `UL-19: Superseded`, at Context, "superseded" (n=1): written. A sweep repoints the citations of a superseded record, removes
- `UL-20: Retired`, at Context, "retired" (n=1): those of a retired one, and replaces a renamed or redefined term.
- `UL-15: Term`, at Context, "term" (n=1): those of a retired one, and replaces a renamed or redefined term.
- `UL-48: Citation`, at Decision, "citation" (n=1): We will leave every word and every citation in a plan as written when a
- `UL-13: Sweep`, at Decision, "sweep" (n=1): sweep runs.
- `UL-8: Withdrawn`, at Consequences, "withdrawn" (n=2): followed. A plan may cite a withdrawn record or use a word since renamed;
- `UL-1: Record`, at Consequences, "record" (n=2): followed. A plan may cite a withdrawn record or use a word since renamed;
- `UL-7: Successor`, at Consequences, "successor" (n=1): its reader follows the withdrawn record's status to its successor. Every
- `UL-13: Sweep`, at Consequences, "sweep" (n=1): sweep skips plans.

### `ADR-7: The agent speaks in the ubiquitous language`
- `UL-6: Record keeper`, at Context, "record keeper" (n=2): The record keeper and the system meet through the agent. A word the agent
- `UL-41: Agent`, at Context, "agent" (n=2): The record keeper and the system meet through the agent. A word the agent
- `UL-1: Record`, at Context, "record" (n=1): and no record defines.
- `UL-41: Agent`, at Decision, "agent" (n=1): We will have the skills tell the agent to speak in the ubiquitous
- `UL-6: Record keeper`, at Decision, "record keeper" (n=1): language: in what it says to the record keeper, in what it writes into
- `UL-1: Record`, at Decision, "records" (n=1): records, and in the names it gives in the system.
- `UL-6: Record keeper`, at Consequences, "record keeper" (n=1): the record keeper and the system, through the agent. A word the agent
- `UL-41: Agent`, at Consequences, "agent" (n=2): the record keeper and the system, through the agent. A word the agent

### `ADR-8: The recs files live apart from any project that uses them`
- `UL-1: Record`, at Context, "records" (n=1): Each project that adopts them has its own records, its own words and its
- `UL-31: Recs files`, at Decision, "recs files" (n=1): We will keep the recs files in a repository of their own, and keep each
- `UL-1: Record`, at Consequences, "records" (n=1): vocabulary. The skills cite no project's records, this repository's

### `ADR-10: Keep the order of the skills in a skill flow beside them`
- `UL-1: Record`, at Consequences, "records" (n=1): records on disk. Orchestrators read the order from the skill flow.

### `ADR-11: The code realization skills are a prototype adapted from superpowers`
- `UL-1: Record`, at Context, "records" (n=2): Realizing a project's records in code needed a flow from brainstorming to a
- `UL-18: Realization`, at Context, "realization" (n=1): checked realization before the records said how that flow should go.
- `UL-1: Record`, at Decision, "records" (n=1): We will realize records in code with skills adapted from superpowers, as a
- `UL-1: Record`, at Consequences, "record" (n=1): serves them stands in no record, and changes without a record change. A part
- `UL-39: Record change`, at Consequences, "record change" (n=2): serves them stands in no record, and changes without a record change. A part

### `ADR-14: Keep the evals' questions in a repository of their own, beside the project`
- `UL-6: Record keeper`, at Context, "record keeper" (n=1): An eval's question is what the record keeper asks the agent in a case. The
- `UL-41: Agent`, at Context, "agent" (n=3): An eval's question is what the record keeper asks the agent in a case. The
- `UL-1: Record`, at Context, "records" (n=1): that has read the questions fits them rather than the records. An
- `UL-41: Agent`, at Decision, "agent" (n=3): fixtures stay in the project. The agent that writes skill text is refused
- `UL-41: Agent`, at Consequences, "agent" (n=4): An agent working in the project's tree comes across no question. A run

### `ADR-47: Store the graph of the records in a Relate database`
- `UL-31: Recs files`, at Context, "recs files" (n=1): The recs files have kept this graph in plain text: each record an org file,
- `UL-31: Recs files`, at Consequences, "recs files" (n=1): at all. Every project that adopts the recs files keeps its records in a Relate

### `ADR-69: Ship the recs files as skills`
- `UL-31: Recs files`, at Context, "recs files" (n=1): What the recs files do could ship as written guidance the record keeper

### `ADR-72: Manage concurrent access to the records through a service we ship`
- `UL-31: Recs files`, at Decision, "recs files" (n=1): We will put a service, shipped with the recs files, in front of the writing
- `UL-31: Recs files`, at Consequences, "recs files" (n=1): adopts the recs files runs the service.

### `ADR-74: Hold the write rules in the records service`
- `UL-1: Record`, at Consequences, "records" (n=1): records by other means meets none of them, which is its own affair. recs-db holds no rule of its own, so a rule changes

### `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`
- `UL-17: Proposed`, at Context, "proposed" (n=3): they were proposed at, and an acceptance or an abandonment named any set of
- `UL-1: Record`, at Consequences, "record" (n=18): At an agreement's version the proposal is Accepted, every record it proposes

### `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`
- `UL-17: Proposed`, at Consequences, "proposed" (n=1): identifier order lists its records in the order they were proposed.

### `ADR-80: Send each record change as its smallest unique representation`
- `UL-36: Accepted`, at Context, "accepted" (n=1): proposal's text runs long: the 28 records of one accepted proposal ran to
- `UL-1: Record`, at Consequences, "record" (n=2): what it changes, the retirement of one record is its identifier and its
- `UL-27: Title`, at Consequences, "titles" (n=1): What need pass through the agent is identifiers, titles, versions and

### `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`
- `UL-10: Standing record`, at Context, "standing records" (n=7): joined standing records. 55 joined a record to a category its category does
- `UL-48: Citation`, at Context, "citation" (n=6): contexts, and the records database kept no grouping. Each citation in a
- `UL-19: Superseded`, at Context, "superseded" (n=3): the identifier it was written with; every record could be superseded by a
- `UL-3: Category`, at Context, "category" (n=5): joined standing records. 55 joined a record to a category its category does
- `UL-48: Citation`, at Decision, "citation" (n=3): citation in the records' text as an edge in double brackets that holds no
- `UL-10: Standing record`, at Decision, "standing record's" (n=3): and brings each standing record's citations, uses, calls, imports and
- `UL-23: Projection`, at Decision, "projection" (n=1): record name, as [[ADR-86 §Decision]] decides, gives each standing term in place an edge to the bounded context that projection grouped it
- `UL-6: Record keeper`, at Decision, "record keeper" (n=1): under, as [[ADR-87 §Decision, §Consequences]] decides, gives the six terms written since their edges, as the record keeper placed
- `UL-3: Category`, at Decision, "categories" (n=3): belongings into the categories its category points to, with no loop, in

### `ADR-84: Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through`
- `UL-7: Successor`, at Consequences, "successor" (n=1): takes a successor of this decision, and each edge more adds a stage to every

### `ADR-85: Every change to what an accepted record says supersedes it`
- `UL-19: Superseded`, at Context, "superseded" (n=2): never edited; a superseded one stays, and points at its successor. A

### `ADR-86: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`
- `UL-40: Proposal`, at Context, "proposal" (n=1): proposal against the standing records. Held as an edge alone, a use names
- `UL-10: Standing record`, at Context, "standing records" (n=2): proposal against the standing records. Held as an edge alone, a use names

### `ADR-87: Each term and each bounded context is a record of its own`
- `UL-19: Superseded`, at Context, "superseded" (n=2): could not be superseded. A term is defined within one bounded context, and
- `UL-19: Superseded`, at Consequences, "superseded" (n=3): is superseded like any other record. A term's bounded context is read by

### `BR-3: Only standing records count in a decision`
- `UL-1: Record`, whole record, "record" (n=6): 1. The one where the record stands

### `BR-10: Defined words are not offered as candidates`
- `UL-1: Record`, whole record, "record" (n=7): And Ola's record needs a word for the history of one record's status

### `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`
- `UL-1: Record`, whole record, "record" (n=9): Rule: No sentence in a withdrawn or abandoned record, or in a plan, is invalidated by a record change.
- `UL-17: Proposed`, whole record, "proposed" (n=8): When Ola proposes the term "Abandoned" for a proposed record that is not accepted
- `UL-15: Term`, whole record, "term" (n=4): When Ola proposes the term "Abandoned" for a proposed record that is not accepted
- `UL-22: Accepted`, whole record, "accepted" (n=5): When Ola proposes the term "Abandoned" for a proposed record that is not accepted

### `BR-27: A record has edges only to its own category and the categories its category points to`
- `UL-7: Successor`, whole record, "successor" (n=2): When Ola proposes a successor of "Renew a loan" whose step 3 cites "The renewal screen"

### `BR-28: No chain of edges leads back to the record it starts from`
- `UL-7: Successor`, whole record, "successor" (n=2): When Ola proposes a successor of "The date format" that cites "The loan export"

### `BR-46: A proposed record belongs to one proposal`
- `UL-1: Record`, whole record, "record" (n=4): Rule: Each proposed record is proposed by one proposal only.
- `UL-31: Recs files`, whole record, "recs files" (n=1): Then the recs files refuse the revision, naming Mara's proposal, as [[UI-25]] gives

### `BR-47: A proposal is accepted or abandoned once`
- `UL-22: Accepted`, whole record, "Accepted" (n=3): Given Ola's proposal "Serve the records service over MCP" is Accepted
- `UL-33: Abandoned`, whole record, "Abandoned" (n=3): Given Ola's proposal "Serve the records service over MCP" is Abandoned
- `UL-31: Recs files`, whole record, "recs files" (n=3): Then the recs files refuse, naming the change that accepted it, as [[UI-17]] gives

### `BR-48: A proposal's records rest only on standing records and on one another`
- `UL-1: Record`, whole record, "record" (n=12): Rule: Leaving out each edge from a record to a record it supersedes, a record of a proposal has edges only to standing records and records of its own proposal.
- `UL-31: Recs files`, whole record, "recs files" (n=7): Then the recs files propose it
- `UL-36: Accepted`, whole record, "accepted" (n=5): And Ola's successor to "Proposal" has since been accepted

### `BR-49: A successor replaces only a standing record`
- `UL-1: Record`, whole record, "record" (n=8): 1. The one where the record stands
- `UL-22: Accepted`, whole record, "accepted" (n=5): 2. The one where Mara's successor is accepted first
- `UL-31: Recs files`, whole record, "recs files" (n=4): Then the recs files refuse the proposal, naming Mara's successor, as [[UI-15]] gives

### `BR-50: No citation joins a missing record or section`
- `UL-31: Recs files`, whole record, "recs files" (n=4): Then the recs files propose it
- `UL-40: Proposal`, whole record, "proposal" (n=3): Then the recs files refuse the proposal, naming step 7, as [[UI-25]] gives

### `BR-51: Only a proposed or an accepted record changes status`
- `UL-1: Record`, whole record, "record's" (n=9): Rule: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired.
- `UL-31: Recs files`, whole record, "recs files" (n=2): Then the recs files refuse the move, as [[UI-25]] gives

### `BR-52: A proposal retires only a standing record`
- `UL-1: Record`, whole record, "record" (n=7): 1. The one where the record stands
- `UL-31: Recs files`, whole record, "recs files" (n=3): Then the recs files refuse to accept it, naming Mara's retirement, as [[UI-15]] gives
- `UL-22: Accepted`, whole record, "accepted" (n=4): 3. The one where Mara's successor is accepted before Ola agrees

### `BR-53: A term belongs to one bounded context`
- `UL-31: Recs files`, whole record, "recs files" (n=5): Then the recs files make the proposal, and "Quote" belongs to "Sales"

### `BR-54: One status change per record per record change`
- `UL-1: Record`, whole record, "record" (n=4): Rule: A record takes at most one status change in a record change.
- `UL-31: Recs files`, whole record, "recs files" (n=1): Then the recs files refuse the record change, as [[UI-25]] gives

### `BR-55: A record a revision removes from its proposal is abandoned`
- `UL-1: Record`, whole record, "record" (n=6): Rule: A revision that removes a record from its proposal abandons that record.

### `BR-56: A proposal has a title`
- `UL-31: Recs files`, whole record, "recs files" (n=2): Then the recs files make the proposal, and its name carries "Stop serving the records over HTTP"

### `BR-57: A proposal moves each edge of a standing record to a record it supersedes`
- `UL-1: Record`, whole record, "record" (n=3): Rule: Leaving out the edges of each record the proposal supersedes, a proposal is accepted only while it holds a move of each edge of a standing record to a record it supersedes.
- `UL-36: Accepted`, whole record, "accepted" (n=1): Rule: Leaving out the edges of each record the proposal supersedes, a proposal is accepted only while it holds a move of each edge of a standing record to a record it supersedes.
- `UL-31: Recs files`, whole record, "recs files" (n=2): Then the recs files refuse to accept it, naming "Return a book", the edge at its step 2, and "Renew a loan", as [[UI-25]] gives
- `UL-22: Accepted`, whole record, "accepted" (n=4): 3. The one where Mara's use case is accepted after Ola proposed

### `BR-58: An updated edge goes to the successor and sections that carry what its record rests on`
- `UL-41: Agent`, whole record, "agent" (n=5): When the agent finds what Ola's proposal changes
- `UL-15: Term`, whole record, "term" (n=3): 3. The one where the used term is superseded

### `BR-59: A proposed record's text cites in double brackets only records it has an edge to`
- `UL-48: Citation`, whole record, "citation" (n=14): 4. The one where a revision adds the citation
- `UL-31: Recs files`, whole record, "recs files" (n=6): Then the recs files propose it

### `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`
- `UL-6: Record keeper`, whole record, "record keeper" (n=1): The record keeper abandoned TRF-10, and EX-13 with it; the file still shows what it proposed.

### `IO-50: A business rule's text opens with its rule and numbers its examples`
- `UL-46: Edge`, whole record, "edges" (n=1): Grammar (ABNF, RFC 5234), for the text of a record whose KIND is BR. A block is as [[IO-32]] gives it, and no line inside one is read by this grammar. A citation in the text is one of the record's edges, written as [[IO-68]] gives it.

### `IO-51: An architectural decision's text holds its context, decision and consequences, in that order`
- `UL-46: Edge`, whole record, "edges" (n=1): Grammar (ABNF, RFC 5234), for the text of a record whose KIND is ADR. h2 is "** ". A block is as [[IO-32]] gives it, and no line inside one is read by this grammar. A citation in the text is one of the record's edges, written as [[IO-68]] gives it.

### `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`
- `UL-39: Record change`, whole record, "record change" (n=1): - version: the version of the record change, as [[ADR-70 §Decision]] gives it: a time in UTC, RFC 3339, to the nanosecond, e.g. "2026-12-03T14:24:27.171941374Z".

### `IO-66: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`
- `UL-15: Term`, whole record, "term" (n=1): The proposal TRF-7, Define a quote, proposes the term UL-36, Quote, drafted as ?quote, its source record, and retires EX-4 for a reason written over two lines.

### `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
- `UL-17: Proposed`, whole record, "proposed" (n=3): - records: each proposed record, [[DD-31]], in the proposal's order. Absent, none.
- `UL-7: Successor`, whole record, "successor" (n=2): - moves: each edge of a standing record the proposal moves, [[DD-34]]: record, the identifier of the record that holds the edge; edge, the edge as it stands, its members as a record's cites gives them; successor, the handle of the record of the proposal the edge moves to; sections, each section of that record the edge moves to, without its §, absent none, for the whole record. Absent, none.

### `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`
- `UL-7: Successor`, whole record, "successor" (n=2): The description stays lent. Had the successor renamed the term, the sentence would be an invalidated sentence, and the record that holds it would take a successor in that proposal.

### `IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`
- `UL-25: Identifier`, whole record, "identifier" (n=5): A data description's Lean file, as lean-file gives it, is an import line for each of the record's IMPORTS edges, naming the record the edge names by its identifier, in the order the line before the block cites them, then the Lean of its block.
- `UL-40: Proposal`, whole record, "proposal" (n=1): The line before the block cites EX-31, the term its docstrings say proposal for, the record's one USES edge, and ?identifier, its one IMPORTS edge; the docstrings hold no edge.

### `UC-48: Change the standing records`
- `UL-6: Record keeper`, whole record, "record keepers" (n=3): Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UL-10: Standing record`, whole record, "standing records" (n=4): Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UL-1: Record`, at i1, "records" (n=1): - i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- `UL-6: Record keeper`, at i2, "record keeper's" (n=2): - i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.
- `UL-1: Record`, at i2, "records" (n=1): - i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.
- `UL-6: Record keeper`, at 2, "record keeper" (n=1): 2. The record keeper _reviews the proposal_.
- `UL-6: Record keeper`, at 2b1, "record keeper" (n=1): 2b1. The record keeper _agrees to the proposal_ in a sitting of its own.

### `UC-74: Find what a proposal changes`
- `UL-40: Proposal`, at 8c1, "proposal" (n=1): 8c1. The agent shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors.

### `UC-76: Draft a record in its category's form`
- `UL-1: Record`, at 1, "record's" (n=1): 1. The recs files give the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-69]] gives.
- `UL-1: Record`, at 2a, "record" (n=1): 2a. The record needs a term the ubiquitous language does not define:
- `UL-15: Term`, at 2a1, "terms" (n=1): 2a1. The agent offers candidate words, built from terms the ubiquitous language already defines.
- `UL-6: Record keeper`, at 2a2, "record keeper" (n=1): 2a2. The record keeper agrees to one.
- `UL-1: Record`, at 2a3, "record" (n=1): 2a3. The agent drafts its ubiquitous language record into the proposal; continue at 2.
- `UL-1: Record`, at 2b, "record" (n=1): 2b. The record is a data description whose Lean, as [[IO-69]] gives it, does not compile:
- `UL-6: Record keeper`, at 2b1, "record keeper" (n=1): 2b1. The agent shows the record keeper each record that does not compile; back to 2.
- `UL-1: Record`, at 2b1, "record" (n=1): 2b1. The agent shows the record keeper each record that does not compile; back to 2.
- `UL-1: Record`, at var 2', "record" (n=4): var 2'. The record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form.

### `UC-77: Abandon a proposal`
- `UL-40: Proposal`, whole record, "proposal" (n=2): The proposal is open.
- `UL-1: Record`, whole record, "record" (n=2): The proposal and every record it proposes are Abandoned; every record it would retire still stands.
- `UL-40: Proposal`, at i1, "proposal" (n=1): - i1. Record keeper – wants a proposal they will not agree to closed, so that it never stands.
- `UL-1: Record`, at 2, "record" (n=1): 2. The recs files mark the proposal and every record it proposes Abandoned.
- `UL-6: Record keeper`, at 2a, "record keeper" (n=1): 2a. A write rule refuses it: the agent tells the record keeper each rule that refused it and what it found, as [[UI-17]] gives; the use case fails.

### `UC-78: Review a proposal`
- `UL-6: Record keeper`, whole record, "record keepers" (n=3): Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UL-40: Proposal`, whole record, "proposal" (n=2): The proposal is open.
- `UL-10: Standing record`, whole record, "standing records" (n=3): Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UL-1: Record`, whole record, "records" (n=1): The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand.
- `UL-40: Proposal`, at i1, "proposal" (n=1): - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UL-1: Record`, at i1, "records" (n=1): - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UL-40: Proposal`, at i2, "proposal" (n=1): - i2. Record keeper – wants to read the proposal at the level of detail they choose.
- `UL-6: Record keeper`, at 3, "record keeper" (n=1): 3. The agent shows the record keeper the proposal, as [[UI-30]] and [[IO-46]] give, with each sentence it invalidates and its replacement.
- `UL-6: Record keeper`, at 4, "record keeper" (n=1): 4. The record keeper _agrees to the proposal_.
- `UL-6: Record keeper`, at 2a, "record keeper" (n=1): 2a. The proposal does not hold against the standing records: the agent shows the record keeper what it found; continue at 3.
- `UL-6: Record keeper`, at 3a, "record keeper" (n=1): 3a. The record keeper asks for a record's second-order effects:
- `UL-6: Record keeper`, at 3a2, "record keeper" (n=1): 3a2. The agent shows the record keeper what changes because of it, and what changes because of that; continue at 4.
- `UL-6: Record keeper`, at 4a, "record keeper" (n=1): 4a. The record keeper _revises the proposal_; back to 2.
- `UL-6: Record keeper`, at 4b, "record keeper" (n=1): 4b. The record keeper _abandons the proposal_; the use case succeeds.
- `UL-6: Record keeper`, at 4c, "record keeper" (n=1): 4c. The record keeper defers: the use case succeeds; the proposal stays open.

### `UC-79: Create a proposal`
- `UL-10: Standing record`, whole record, "standing records" (n=2): The standing records are as they were.
- `UL-40: Proposal`, whole record, "proposal" (n=1): The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-1: Record`, whole record, "record" (n=2): The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-7: Successor`, whole record, "successor" (n=1): The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-46: Edge`, whole record, "edge" (n=1): The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-1: Record`, at i1, "record" (n=1): - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UL-3: Category`, at i1, "category's" (n=1): - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UL-6: Record keeper`, at i2, "record keeper's" (n=2): - i2. Record keeper – wants no other record keeper's change lost or overwritten.
- `UL-3: Category`, at 2a, "category" (n=1): 2a. The placement tests do not settle the category:
- `UL-6: Record keeper`, at 2a1, "record keeper" (n=1): 2a1. The agent shows the record keeper what each test found.
- `UL-6: Record keeper`, at 2a2, "record keeper" (n=1): 2a2. The record keeper picks the category; continue at 3.
- `UL-1: Record`, at 6a, "record" (n=1): 6a. The proposal is refused because a record it supersedes no longer stands: back to 3.
- `UL-40: Proposal`, at 6b, "proposal" (n=1): 6b. A write rule refuses the proposal: back to 4.

### `UC-80: Validate a proposal against the standing records`
- `UL-40: Proposal`, whole record, "proposal" (n=1): The proposal is open.
- `UL-1: Record`, at 1, "record" (n=1): 1. The agent validates that each record the proposal supersedes or retires still stands.
- `UL-1: Record`, at 1a, "record" (n=1): 1a. A record the proposal supersedes or retires no longer stands:
- `UL-40: Proposal`, at 1a, "proposal" (n=1): 1a. A record the proposal supersedes or retires no longer stands:
- `UL-1: Record`, at 1a1, "record" (n=1): 1a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives.
- `UL-40: Proposal`, at 1a2, "proposal" (n=1): 1a2. The agent validates that no standing record already decides what the proposal records; the use case fails.
- `UL-1: Record`, at 1a2, "records" (n=1): 1a2. The agent validates that no standing record already decides what the proposal records; the use case fails.
- `UL-40: Proposal`, at 2a1, "proposal" (n=1): 2a1. The agent names the record it would succeed, and each sentence the proposal invalidates in that record, as [[UI-23]] gives; the use case fails.

### `UC-81: Retire an accepted record`
- `UL-10: Standing record`, whole record, "standing records" (n=2): The standing records are as they were.
- `UL-40: Proposal`, whole record, "proposal" (n=1): The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UL-1: Record`, whole record, "record's" (n=2): The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UL-43: Retirement`, whole record, "retirement" (n=1): The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UL-7: Successor`, whole record, "successor" (n=1): The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UL-46: Edge`, whole record, "edge" (n=1): The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UL-10: Standing record`, at i1, "standing record" (n=4): - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UL-43: Retirement`, at i1, "retirement" (n=1): - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UL-6: Record keeper`, at i2, "record keeper's" (n=2): - i2. Record keeper – wants no other record keeper's change lost or overwritten.
- `UL-1: Record`, at 2, "record" (n=1): 2. The agent validates that the record still stands.
- `UL-40: Proposal`, at 5b, "proposal" (n=1): 5b. A write rule refuses the proposal: back to 4.

### `UC-82: Supersede an accepted record`
- `UL-10: Standing record`, whole record, "standing records" (n=2): The standing records are as they were.
- `UL-40: Proposal`, whole record, "proposal" (n=1): The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-7: Successor`, whole record, "successor" (n=2): The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-1: Record`, whole record, "record" (n=1): The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-46: Edge`, whole record, "edge" (n=1): The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UL-10: Standing record`, at i1, "standing record" (n=2): - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UL-7: Successor`, at i1, "successor" (n=1): - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UL-6: Record keeper`, at i2, "record keeper's" (n=2): - i2. Record keeper – wants no other record keeper's change lost or overwritten.
- `UL-1: Record`, at 2, "record" (n=1): 2. The agent validates that the record still stands.
- `UL-40: Proposal`, at 5b, "proposal" (n=1): 5b. A write rule refuses the proposal: back to 3.

### `UC-85: Revise a proposal`
- `UL-40: Proposal`, whole record, "proposal" (n=2): The proposal is open.
- `UL-10: Standing record`, whole record, "standing records" (n=2): The standing records are as they were.
- `UL-1: Record`, whole record, "records" (n=2): The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UL-7: Successor`, whole record, "successor" (n=1): The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UL-46: Edge`, whole record, "edge" (n=1): The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UL-40: Proposal`, at i1, "proposal" (n=1): - i1. Record keeper – wants the proposal to say what they now mean before anyone agrees to it.
- `UL-6: Record keeper`, at 2, "record keeper" (n=1): 2. The agent _drafts a record in its category's form_ for each record the record keeper changes.
- `UL-6: Record keeper`, at 4, "record keeper" (n=1): 4. The agent _sends the proposal_, revised, and gives the record keeper recs-db's reply, as [[UI-28]] gives.
- `UL-1: Record`, at 4a, "record" (n=1): 4a. The revision is refused because a record the proposal supersedes or retires no longer stands:
- `UL-40: Proposal`, at 4a, "proposal" (n=1): 4a. The revision is refused because a record the proposal supersedes or retires no longer stands:

### `UC-86: Agree to a proposal`
- `UL-6: Record keeper`, whole record, "record keepers" (n=2): Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UL-40: Proposal`, whole record, "proposal" (n=2): The proposal is open.
- `UL-10: Standing record`, whole record, "standing records" (n=3): Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UL-1: Record`, whole record, "record" (n=3): The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UL-46: Edge`, whole record, "edge" (n=1): The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UL-39: Record change`, whole record, "record change" (n=1): The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UL-40: Proposal`, at i1, "proposal" (n=1): - i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- `UL-1: Record`, at i2, "records" (n=1): - i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.
- `UL-6: Record keeper`, at 2, "record keeper" (n=1): 2. The agent shows the record keeper the proposal, as [[UI-30]] gives, with each sentence it invalidates and its replacement.
- `UL-6: Record keeper`, at 3, "record keeper" (n=1): 3. The record keeper agrees.
- `UL-1: Record`, at 6, "record" (n=2): 6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.
- `UL-6: Record keeper`, at 3a, "record keeper" (n=1): 3a. The record keeper _revises the proposal_; back to 2.
- `UL-6: Record keeper`, at 3b, "record keeper" (n=1): 3b. The record keeper _abandons the proposal_; the use case fails.
- `UL-6: Record keeper`, at 3c, "record keeper" (n=1): 3c. The record keeper defers: the use case fails; the proposal stays open.
- `UL-6: Record keeper`, at 4a1, "record keeper" (n=1): 4a1. The record keeper _revises the proposal_; back to 2.
- `UL-6: Record keeper`, at 4a2, "record keeper" (n=1): 4a2. The record keeper agrees to accept the proposal; continue at 5.
- `UL-1: Record`, at 5a, "record" (n=1): 5a. A record the proposal supersedes or retires no longer stands:
- `UL-40: Proposal`, at 5a, "proposal" (n=1): 5a. A record the proposal supersedes or retires no longer stands:
- `UL-6: Record keeper`, at 5b1, "record keeper" (n=1): 5b1. The agent tells the record keeper each rule that refused it and what it found, as [[UI-25]] gives.
- `UL-6: Record keeper`, at 5b2, "record keeper" (n=1): 5b2. The record keeper _revises the proposal_; back to 2.
- `UL-6: Record keeper`, at 5c3, "record keeper" (n=1): 5c3. The record keeper _revises the proposal_; back to 2.
- `UL-10: Standing record`, at 6a, "standing record" (n=2): 6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.
- `UL-1: Record`, at 6a, "record" (n=2): 6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.

### `UC-87: Send a proposal`
- `UL-10: Standing record`, whole record, "standing records" (n=2): The standing records are as they were.
- `UL-40: Proposal`, whole record, "proposal" (n=1): The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UL-1: Record`, whole record, "record" (n=1): The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UL-43: Retirement`, whole record, "retirement" (n=1): The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UL-7: Successor`, whole record, "successor" (n=1): The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UL-46: Edge`, whole record, "edge" (n=1): The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.

### `UI-15: The reply that tells the record keeper a record no longer stands`
- `UL-1: Record`, whole record, "record" (n=4): The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
- `UL-6: Record keeper`, whole record, "record keeper's" (n=2): The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
- `UL-17: Proposed`, whole record, "proposed" (n=4): The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'

### `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`
- `UL-1: Record`, whole record, "records" (n=2): The reply names the proposal by its name, says which of the two it is, and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'

### `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`
- `UL-1: Record`, whole record, "record" (n=16): The reply names the record that holds the invalidated sentence, by the citation of its record, and quotes the sentence exactly in a code block. Say 'This proposal invalidates a sentence of [citation of its record], and holds no successor for it:', then the sentence, then 'Revise the proposal to add its replacement.'

### `UI-25: The reply that tells the record keeper why a write rule refused a change`
- `UL-1: Record`, whole record, "record" (n=4): The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. It names a record the refused change proposes under a handle by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.
- `UL-26: Section`, whole record, "section" (n=3): The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. It names a record the refused change proposes under a handle by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.
- `UL-40: Proposal`, whole record, "proposal" (n=4): It then says what became of the change, and ends with the step the work goes back to, by its citation. Where the change was a proposal being made, say 'The records are as they were. Back to [citation of the step].' Where it was a revision or an acceptance, say 'The change is left as it was proposed. Back to [citation of the step].'

### `UI-29: The reply that lists the open proposals, each by its source record`
- `UL-15: Term`, whole record, "term" (n=1): Example, two open proposals, one that proposes a term and one that only retires a decision:

### `UI-30: The reply that shows a proposal`
- `UL-27: Title`, whole record, "title" (n=1): - marks a title or a word not yet agreed by '(candidate)' after it;

### `UL-1: Record`
- `UL-25: Identifier`, whole record, "identifier" (n=1): A short statement of one truth about a system, with an identifier and a
- `UL-27: Title`, whole record, "title" (n=1): title that states its substance. Every record belongs to one category.
- `UL-3: Category`, whole record, "category" (n=1): title that states its substance. Every record belongs to one category.

### `UL-3: Category`
- `UL-25: Identifier`, whole record, "identifier" (n=1): identifier.

### `UL-6: Record keeper`
- `UL-39: Record change`, whole record, "record changes" (n=1): The person or team who directs a project's record changes.

### `UL-7: Successor`
- `UL-1: Record`, whole record, "record" (n=2): A record that replaces one or more superseded records.
- `UL-19: Superseded`, whole record, "superseded" (n=1): A record that replaces one or more superseded records.

### `UL-8: Withdrawn`
- `UL-22: Accepted`, whole record, "accepted" (n=1): An accepted record that no longer holds.
- `UL-1: Record`, whole record, "record" (n=1): An accepted record that no longer holds.

### `UL-10: Standing record`
- `UL-22: Accepted`, whole record, "accepted" (n=1): An accepted record that is not withdrawn.
- `UL-1: Record`, whole record, "record" (n=1): An accepted record that is not withdrawn.
- `UL-8: Withdrawn`, whole record, "withdrawn" (n=1): An accepted record that is not withdrawn.

### `UL-11: Placement tests`
- `UL-1: Record`, whole record, "record's" (n=1): The two questions that settle a record's category: whether describing it
- `UL-3: Category`, whole record, "category" (n=1): The two questions that settle a record's category: whether describing it
- `UL-18: Realization`, whole record, "realization" (n=1): would survive a change of realization.

### `UL-13: Sweep`
- `UL-15: Term`, whole record, "term" (n=1): One pass through a project that carries an agreed change to a term, or to
- `UL-1: Record`, whole record, "record's" (n=1): a record's citations, into every sentence it reaches.
- `UL-48: Citation`, whole record, "citations" (n=1): a record's citations, into every sentence it reaches.

### `UL-14: Realization modality`
- `UL-18: Realization`, whole record, "realization" (n=1): The form a project's realization takes: code, skill text, or other work.

### `UL-17: Proposed`
- `UL-1: Record`, whole record, "record" (n=1): The status of a record written for the record keeper's agreement, before

### `UL-18: Realization`
- `UL-1: Record`, whole record, "records" (n=1): records say.

### `UL-19: Superseded`
- `UL-8: Withdrawn`, whole record, "withdrawn" (n=1): The status of a withdrawn record that one or more successors replace. Its
- `UL-1: Record`, whole record, "record" (n=1): The status of a withdrawn record that one or more successors replace. Its

### `UL-20: Retired`
- `UL-8: Withdrawn`, whole record, "withdrawn" (n=1): The status of a withdrawn record that nothing replaces. Its text stands as
- `UL-1: Record`, whole record, "record" (n=1): The status of a withdrawn record that nothing replaces. Its text stands as

### `UL-22: Accepted`
- `UL-1: Record`, whole record, "record" (n=1): The status of a record the record keeper has agreed to.

### `UL-23: Projection`
- `UL-17: Proposed`, whole record, "proposed" (n=1): The listing of every standing or proposed record in one category, in
- `UL-1: Record`, whole record, "record" (n=1): The listing of every standing or proposed record in one category, in
- `UL-3: Category`, whole record, "category" (n=2): The listing of every standing or proposed record in one category, in
- `UL-25: Identifier`, whole record, "identifier" (n=1): identifier order, named after the category.

### `UL-25: Identifier`
- `UL-29: Record name`, whole record, "record name" (n=1): The part of a record name that tells one record from every other: its
- `UL-48: Citation`, whole record, "citation" (n=1): file, heading, projection line and every citation of it carry it.

### `UL-26: Section`
- `UL-1: Record`, whole record, "record" (n=1): A part of a record that a citation can refer to.
- `UL-48: Citation`, whole record, "citation" (n=1): A part of a record that a citation can refer to.

### `UL-27: Title`
- `UL-25: Identifier`, whole record, "identifier" (n=1): after its identifier.

### `UL-28: Reference`
- `UL-1: Record`, whole record, "record" (n=1): A mention of a record in what is said: by its record name, its identifier,
- `UL-29: Record name`, whole record, "record name" (n=1): A mention of a record in what is said: by its record name, its identifier,
- `UL-25: Identifier`, whole record, "identifier" (n=1): A mention of a record in what is said: by its record name, its identifier,
- `UL-27: Title`, whole record, "title" (n=1): its title, or a description of it.

### `UL-33: Abandoned`
- `UL-17: Proposed`, whole record, "proposed" (n=1): The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
- `UL-1: Record`, whole record, "record" (n=1): The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
- `UL-22: Accepted`, whole record, "accepted" (n=1): The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
- `UL-25: Identifier`, whole record, "identifier" (n=1): The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.

### `UL-35: Invalidated sentence`
- `UL-39: Record change`, whole record, "record change" (n=1): A sentence that a record change makes untrue.

### `UL-36: Accepted`
- `UL-1: Record`, whole record, "record" (n=1): The status of a proposal the record keeper has agreed to, every record it proposes accepted with it.

### `UL-37: Abandoned`
- `UL-1: Record`, whole record, "record" (n=1): The status of a proposal that was not agreed to, every record it proposes abandoned with it.

### `UL-48: Citation`
- `UL-29: Record name`, whole record, "record name" (n=1): A reference to a record by its record name, with any sections it means

## Held terms not found

An edge the record holds whose term no word of the part (or text) says, in any form, outside brackets, blocks and code. Not forced: the edge may be wrong, or the word may be one the records do not own. Left unbracketed in the proposal.

### No form of the word in the part (13)
- `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`, at Consequences: `UL-39: Record change`
- `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`, at Consequences: `UL-40: Proposal`
- `ADR-80: Send each record change as its smallest unique representation`, at Consequences: `UL-20: Retired`
- `ADR-80: Send each record change as its smallest unique representation`, at Consequences: `UL-31: Recs files`
- `ADR-80: Send each record change as its smallest unique representation`, at Context: `UL-20: Retired`
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`, at Decision: `UL-20: Retired`
- `ADR-87: Each term and each bounded context is a record of its own`, at Context: `UL-7: Successor`
- `ADR-87: Each term and each bounded context is a record of its own`, at Decision: `UL-3: Category`
- `UC-79: Create a proposal`, at 5: `UL-35: Invalidated sentence`
- `UC-79: Create a proposal`, at 6: `UL-17: Proposed`
- `UC-81: Retire an accepted record`, at 5: `UL-17: Proposed`
- `UC-82: Supersede an accepted record`, at 5: `UL-17: Proposed`
- `UC-85: Revise a proposal`, at 3: `UL-35: Invalidated sentence`

### No form of the word in the text (6)
- `BR-47: A proposal is accepted or abandoned once`, whole record: `UL-39: Record change`
- `BR-56: A proposal has a title`, whole record: `UL-25: Identifier`
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`, whole record: `UL-43: Retirement`
- `IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`, whole record: `UL-44: Handle`
- `UI-15: The reply that tells the record keeper a record no longer stands`, whole record: `UL-40: Proposal`
- `UI-29: The reply that lists the open proposals, each by its source record`, whole record: `UL-27: Title`

### No form of the word in the docstrings (3)
- `DD-34: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`, whole record: `UL-7: Successor`
- `DD-35: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`, whole record: `UL-7: Successor`
- `DD-35: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`, whole record: `UL-43: Retirement`

### Only inside a block, code, a citation or a heading (1)
- `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`, whole record: `UL-10: Standing record` (words found: standing, standing records, stood)

### Only inside the underlined phrase of a call (31)
- `UC-48: Change the standing records`, at 1: `UL-40: Proposal` (words found: proposal)
- `UC-48: Change the standing records`, at 2: `UL-40: Proposal` (words found: proposal)
- `UC-48: Change the standing records`, at 2b1: `UL-40: Proposal` (words found: proposal)
- `UC-48: Change the standing records`, at var 1: `UL-22: Accepted` (words found: accepted)
- `UC-78: Review a proposal`, at 2: `UL-10: Standing record` (words found: standing, standing records)
- `UC-78: Review a proposal`, at 3a1: `UL-40: Proposal` (words found: proposal)
- `UC-78: Review a proposal`, at 4: `UL-40: Proposal` (words found: proposal)
- `UC-78: Review a proposal`, at 4a: `UL-40: Proposal` (words found: proposal)
- `UC-78: Review a proposal`, at 4b: `UL-40: Proposal` (words found: proposal)
- `UC-79: Create a proposal`, at 3a2: `UL-1: Record` (words found: record)
- `UC-79: Create a proposal`, at 3a2: `UL-22: Accepted` (words found: accepted)
- `UC-79: Create a proposal`, at 4: `UL-1: Record` (words found: record)
- `UC-79: Create a proposal`, at 4: `UL-3: Category` (words found: category's)
- `UC-79: Create a proposal`, at 5: `UL-40: Proposal` (words found: proposal)
- `UC-81: Retire an accepted record`, at 3a2: `UL-1: Record` (words found: record)
- `UC-81: Retire an accepted record`, at 3a2: `UL-22: Accepted` (words found: accepted)
- `UC-81: Retire an accepted record`, at 4: `UL-40: Proposal` (words found: proposal)
- `UC-82: Supersede an accepted record`, at 3: `UL-3: Category` (words found: category's)
- `UC-82: Supersede an accepted record`, at 3: `UL-7: Successor` (words found: successor)
- `UC-82: Supersede an accepted record`, at 3a1: `UL-3: Category` (words found: category's)
- `UC-82: Supersede an accepted record`, at 3a1: `UL-7: Successor` (words found: successor)
- `UC-82: Supersede an accepted record`, at 4: `UL-40: Proposal` (words found: proposal)
- `UC-85: Revise a proposal`, at 2: `UL-3: Category` (words found: category's)
- `UC-85: Revise a proposal`, at 3: `UL-40: Proposal` (words found: proposal)
- `UC-85: Revise a proposal`, at 4a1: `UL-10: Standing record` (words found: standing, standing records)
- `UC-85: Revise a proposal`, at 4a1: `UL-40: Proposal` (words found: proposal)
- `UC-86: Agree to a proposal`, at 3a: `UL-40: Proposal` (words found: proposal)
- `UC-86: Agree to a proposal`, at 3b: `UL-40: Proposal` (words found: proposal)
- `UC-86: Agree to a proposal`, at 4: `UL-10: Standing record` (words found: standing, standing records)
- `UC-86: Agree to a proposal`, at 4a1: `UL-40: Proposal` (words found: proposal)
- `UC-86: Agree to a proposal`, at 5c3: `UL-40: Proposal` (words found: proposal)

### Only inside quotes, or in a use case's actor, scope or level, or a stakeholder's name (9)
- `UC-48: Change the standing records`, whole record: `UL-31: Recs files` (words found: recs files)
- `UC-78: Review a proposal`, whole record: `UL-31: Recs files` (words found: recs files)
- `UC-79: Create a proposal`, whole record: `UL-31: Recs files` (words found: recs files)
- `UC-80: Validate a proposal against the standing records`, whole record: `UL-31: Recs files` (words found: recs files)
- `UC-81: Retire an accepted record`, whole record: `UL-31: Recs files` (words found: recs files)
- `UC-82: Supersede an accepted record`, whole record: `UL-31: Recs files` (words found: recs files)
- `UI-15: The reply that tells the record keeper a record no longer stands`, whole record: `UL-7: Successor` (words found: successor)
- `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`, whole record: `UL-37: Abandoned` (words found: abandoned)
- `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`, whole record: `UL-36: Accepted` (words found: accepted)

### Its only word is cited for the other term of that word (1)
- `UC-77: Abandon a proposal`, at 2: `UL-37: Abandoned` (words found: Abandoned)

### Only inside the longer term UL-6 (2)
- `UC-81: Retire an accepted record`, at 1: `UL-1: Record` (words found: record)
- `UC-87: Send a proposal`, at 2b1: `UL-1: Record` (words found: record)

## Edges whose word reads as the other status

The record holds the edge to one Accepted or Abandoned, but the only word for it reads as the other one's: a record's status (UL-22, UL-33) or a proposal's (UL-36, UL-37). Bracketed as the edge says; the edge may be wrong.

- `BR-55: A record a revision removes from its proposal is abandoned`, whole record: `UL-33: Abandoned`, "Abandoned"
- `UC-48: Change the standing records`, at 2a: `UL-33: Abandoned`, "abandoned"
- `UC-48: Change the standing records`, at 2b1a: `UL-33: Abandoned`, "abandoned"
- `UC-77: Abandon a proposal`, whole record: `UL-37: Abandoned`, "Abandoned"
- `UC-77: Abandon a proposal`, whole record: `UL-33: Abandoned`, "abandon"
- `UC-86: Agree to a proposal`, at 5: `UL-22: Accepted`, "accept"
- `UL-39: Record change`, whole record: `UL-33: Abandoned`, "abandoning"
- `UL-39: Record change`, whole record: `UL-22: Accepted`, "accepting"

## Held edges cited at a verb, or in a field

Cited at a verb form of the term, the only form the part says: Retired 19, Standing record 19, Superseded 16, Invalidated sentence 9, Citation 8, Accepted 3, Abandoned 2, Identifier 1, Proposed 1.

Cited in a use case's scope, or inside quotes, the only place the text says it:

## Doubtful uses, not added

### The verb, not the status (64)
- `ADR-47: Store the graph of the records in a Relate database`, at Context: `UL-19: Superseded`, "supersedes": supersedes one or more records. The records and their citations form a graph.
- `ADR-47: Store the graph of the records in a Relate database`, at Decision: `UL-19: Superseded`, "supersedes": supersedes.
- `ADR-47: Store the graph of the records in a Relate database`, at Consequences: `UL-19: Superseded`, "supersedes": A record's status and the records it supersedes are a property and edges,
- `ADR-47: Store the graph of the records in a Relate database`, at Consequences: `UL-22: Accepted`, "accept": editor, diff or git history shows it, a cost we accept. Relate keeps no
- `ADR-66: Keep a node for each move of an edge, with what the edge named before and the text it rewrote`, at Context: `UL-19: Superseded`, "supersedes": When a proposal that supersedes a record is accepted, each edge of a
- `ADR-68: Write the knowledge base in org`, at Consequences: `UL-22: Accepted`, "accept": accept. Org ends a heading, a property, a table row and a keyword line at the
- `ADR-69: Ship the recs files as skills`, at Consequences: `UL-22: Accepted`, "accept": record keeper, reading the change, can catch it, a risk we accept.
- `ADR-71: Take each record change's version from Relate's clock, through one clock node`, at Consequences: `UL-22: Accepted`, "accept": made as the host's clock is to the time, which we accept.
- `ADR-72: Manage concurrent access to the records through a service we ship`, at Context: `UL-17: Proposed`, "propose": of the records, as [[ADR-47 §Decision]] gives, and propose record changes to it at the same time, and a record
- `ADR-72: Manage concurrent access to the records through a service we ship`, at Consequences: `UL-22: Accepted`, "accept": while it is down, a cost we accept for one service a team shares. Every project that
- `ADR-73: Serve the records service over HTTP`, at Consequences: `UL-22: Accepted`, "accept": TLS for now, a risk we accept while it is reached only from inside the
- `ADR-74: Hold the write rules in the records service`, at Consequences: `UL-22: Accepted`, "accept": of one needs the service running, a cost we accept.
- `ADR-75: Write each record change to the records database under a version of its own`, at Consequences: `UL-22: Accepted`, "accept": nowhere, which we accept.
- `ADR-75: Write each record change to the records database under a version of its own`, at Consequences: `UL-37: Abandoned`, "abandoned": or abandoned, as they name a pull request, and a proposal's title and its
- `ADR-77: Write the records service in Elixir`, at Consequences: `UL-22: Accepted`, "accept": accept. The embedding model runs in the service's own process through
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`, at Decision: `UL-17: Proposed`, "proposes": proposes and an edge, carrying the reason, to each accepted record it would
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`, at Decision: `UL-20: Retired`, "retire": retire, and agree to it or abandon it whole, under one version.
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`, at Decision: `UL-33: Abandoned`, "abandon": retire, and agree to it or abandon it whole, under one version.
- `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`, at Consequences: `UL-22: Accepted`, "accept": already carry one clock on, which we accept. The identifier keeps Nygard's
- `ADR-80: Send each record change as its smallest unique representation`, at Consequences: `UL-22: Accepted`, "accept": representation of its own to keep, a cost we accept. The agent still reads
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`, at Context: `UL-17: Proposed`, "proposed": identified by the date it was drafted and four random characters, and no proposal node of [[ADR-78 §Decision]]. Each of 82 groups of records proposed at one version had been
- `ADR-85: Every change to what an accepted record says supersedes it`, at Decision: `UL-19: Superseded`, "supersedes": its wording included, as a new record that supersedes it, and never edit
- `ADR-85: Every change to what an accepted record says supersedes it`, at Consequences: `UL-19: Superseded`, "supersede": record, so one record change can supersede many records.
- `BR-27: A record has edges only to its own category and the categories its category points to`, whole record: `UL-17: Proposed`, "proposes": When Ola proposes a successor of "Renew a loan" whose step 3 cites "The renewal screen"
- `BR-28: No chain of edges leads back to the record it starts from`, whole record: `UL-17: Proposed`, "proposes": When Ola proposes a successor of "The date format" that cites "The loan export"
- `BR-48: A proposal's records rest only on standing records and on one another`, whole record: `UL-17: Proposed`, "proposes": When Mara proposes a use case whose step 3 cites it
- `BR-50: No citation joins a missing record or section`, whole record: `UL-17: Proposed`, "proposes": When Ola proposes a UI record that cites its step 5
- `BR-53: A term belongs to one bounded context`, whole record: `UL-17: Proposed`, "proposes": 1. The one where Ola proposes a term in one bounded context
- `BR-55: A record a revision removes from its proposal is abandoned`, whole record: `UL-20: Retired`, "retire": Given Ola's open proposal would retire "Serve the records service over HTTP"
- `BR-56: A proposal has a title`, whole record: `UL-17: Proposed`, "proposes": 1. The one where Ola proposes with a title
- `BR-57: A proposal moves each edge of a standing record to a record it supersedes`, whole record: `UL-17: Proposed`, "proposed": 3. The one where Mara's use case is accepted after Ola proposed
- `BR-59: A proposed record's text cites in double brackets only records it has an edge to`, whole record: `UL-17: Proposed`, "proposes": Rule: A proposal is made, or revised, only while the text of each record it proposes cites in double brackets, outside a block, only records that record has an edge to.
- `IO-13: A record is named in a file by its handle or its identifier`, whole record: `UL-17: Proposed`, "proposes": - handle: names a record the file proposes, until the service draws its identifier.
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`, whole record: `UL-17: Proposed`, "proposes": - entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it, each edge it cites shown as [[IO-68]] gives.
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`, whole record: `UL-33: Abandoned`, "abandoned": The record keeper abandoned TRF-10, and EX-13 with it; the file still shows what it proposed.
- `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`, whole record: `UL-20: Retired`, "retire": The proposal would retire EX-4, which another change retired under that version, for that reason; nothing was written.
- `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`, whole record: `UL-19: Superseded`, "superseded": The use case drafted as ?renew would cite, at its step 3, EX-12, which another change superseded by EX-15 under that version; the row names the use case by its handle, and recs-db points at its heading in the proposal file, as [[IO-66]] gives; nothing was written.
- `IO-61: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`, whole record: `UL-17: Proposed`, "proposes": TRF-9 now moves the edge by which step 2 of EX-5 cites step 4 of EX-3 to step 6 of EX-13, the record it proposes; its other moves of edges of EX-5, if any, are gone.
- `IO-66: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`, whole record: `UL-17: Proposed`, "proposes": - record: each record the proposal proposes, headed by its handle.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`, whole record: `UL-20: Retired`, "retires": - source: the proposal's source record: the handle of one of its records, or the identifier of a record it retires. It has no default.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`, whole record: `UL-19: Superseded`, "supersedes": - supersedes: the identifier each supersession edge names. Absent, none.
- `UC-74: Find what a proposal changes`, at 8c1: `UL-19: Superseded`, "supersedes": 8c1. The agent shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors.
- `UC-77: Abandon a proposal`, whole record: `UL-17: Proposed`, "proposes": The proposal and every record it proposes are Abandoned; every record it would retire still stands.
- `UC-77: Abandon a proposal`, at 2: `UL-17: Proposed`, "proposes": 2. The recs files mark the proposal and every record it proposes Abandoned.
- `UC-79: Create a proposal`, whole record: `UL-17: Proposed`, "proposed": The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-79: Create a proposal`, at 6a: `UL-19: Superseded`, "supersedes": 6a. The proposal is refused because a record it supersedes no longer stands: back to 3.
- `UC-80: Validate a proposal against the standing records`, at 1: `UL-19: Superseded`, "supersedes": 1. The agent validates that each record the proposal supersedes or retires still stands.
- `UC-80: Validate a proposal against the standing records`, at 1a: `UL-19: Superseded`, "supersedes": 1a. A record the proposal supersedes or retires no longer stands:
- `UC-81: Retire an accepted record`, whole record: `UL-17: Proposed`, "proposed": The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UC-82: Supersede an accepted record`, whole record: `UL-17: Proposed`, "proposed": The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-85: Revise a proposal`, whole record: `UL-17: Proposed`, "proposed": The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UC-85: Revise a proposal`, at 4a: `UL-19: Superseded`, "supersedes": 4a. The revision is refused because a record the proposal supersedes or retires no longer stands:
- `UC-86: Agree to a proposal`, whole record: `UL-17: Proposed`, "proposes": The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`, whole record: `UL-20: Retired`, "retires": Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names the record the proposal supersedes or retires and the record whose edge names it, each by its record name, and the edge by its kind. Say 'This proposal [supersedes or retires] [record name of the record it supersedes or retires], and holds no successor for [record name of the record whose edge names it], which [cites, uses, calls, imports or belongs to] it.', then 'Revise the proposal to add a successor that updates the edge.'
- `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`, whole record: `UL-19: Superseded`, "supersedes": Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names the record the proposal supersedes or retires and the record whose edge names it, each by its record name, and the edge by its kind. Say 'This proposal [supersedes or retires] [record name of the record it supersedes or retires], and holds no successor for [record name of the record whose edge names it], which [cites, uses, calls, imports or belongs to] it.', then 'Revise the proposal to add a successor that updates the edge.'
- `UI-25: The reply that tells the record keeper why a write rule refused a change`, whole record: `UL-17: Proposed`, "proposes": The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. It names a record the refused change proposes under a handle by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.
- `UI-29: The reply that lists the open proposals, each by its source record`, whole record: `UL-17: Proposed`, "proposes": recs-db lists the open proposals, one to a line, in the order of their identifiers: the proposal's record name, the record name of its source record, and how many records it proposes and retires. Say '[record name of the proposal], for [record name of its source record] (proposes [number of records it proposes], retires [number of records it retires])'. Where no proposal is open, it says so. Say 'No open proposals.'
- `UI-29: The reply that lists the open proposals, each by its source record`, whole record: `UL-20: Retired`, "retires": recs-db lists the open proposals, one to a line, in the order of their identifiers: the proposal's record name, the record name of its source record, and how many records it proposes and retires. Say '[record name of the proposal], for [record name of its source record] (proposes [number of records it proposes], retires [number of records it retires])'. Where no proposal is open, it says so. Say 'No open proposals.'
- `UL-36: Accepted`, whole record: `UL-17: Proposed`, "proposes": The status of a proposal the record keeper has agreed to, every record it proposes accepted with it.
- `UL-37: Abandoned`, whole record: `UL-17: Proposed`, "proposes": The status of a proposal that was not agreed to, every record it proposes abandoned with it.
- `UL-44: Handle`, whole record: `UL-17: Proposed`, "proposes": The name a proposal gives a record it proposes, until the record has an identifier.
- `UL-46: Edge`, whole record: `UL-17: Proposed`, "proposes": What the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it names.
- `UL-47: Source record`, whole record: `UL-17: Proposed`, "proposes": The one record, among those a proposal proposes or retires, whose change is the decision the proposal is made for.
- `UL-47: Source record`, whole record: `UL-20: Retired`, "retires": The one record, among those a proposal proposes or retires, whose change is the decision the proposal is made for.

### Inside quotes, or in a use case's actor, scope or level, or a stakeholder's name (41)
- `BR-10: Defined words are not offered as candidates`, whole record: `UL-23: Projection`, "Projection": Given the ubiquitous language defines "Projection"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`, whole record: `UL-19: Superseded`, "Supersede": Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`, whole record: `UL-41: Agent`, "Agent": Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`, whole record: `UL-7: Successor`, "successor": Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`, whole record: `UL-37: Abandoned`, "Abandoned": When Ola proposes the term "Abandoned" for a proposed record that is not accepted
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`, whole record: `UL-36: Accepted`, "accepts": Given the withdrawn architectural decision "A record change is one commit of its own" reads "before the one that accepts or rejects it"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`, whole record: `UL-40: Proposal`, "proposal": Given an abandoned business rule reads "A declined proposal is rejected"
- `BR-47: A proposal is accepted or abandoned once`, whole record: `UL-1: Record`, "records": Given Ola's proposal "Serve the records service over MCP" is open
- `BR-48: A proposal's records rest only on standing records and on one another`, whole record: `UL-22: Accepted`, "accepted": Given "Only standing records count in a decision" is superseded by "Only accepted records count in a decision"
- `BR-50: No citation joins a missing record or section`, whole record: `UL-15: Term`, "term": Given the user workflow "Rename a term" has steps 1 to 6
- `BR-56: A proposal has a title`, whole record: `UL-1: Record`, "records": Given the architectural decision "Serve the records service over HTTP" stands
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines`, whole record: `UL-6: Record keeper`, "record keeper": The fields actor, scope, level and trigger, "A record keeper sends a proposal for review."; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines`, whole record: `UL-40: Proposal`, "proposal": The fields actor, scope, level and trigger, "A record keeper sends a proposal for review."; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines`, whole record: `UL-10: Standing record`, "stand": The fields actor, scope, level and trigger, "A record keeper sends a proposal for review."; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
- `UC-48: Change the standing records`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- `UC-74: Find what a proposal changes`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-76: Draft a record in its category's form`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-77: Abandon a proposal`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-77: Abandon a proposal`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants a proposal they will not agree to closed, so that it never stands.
- `UC-78: Review a proposal`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UC-78: Review a proposal`, at i2: `UL-6: Record keeper`, "Record keeper": - i2. Record keeper – wants to read the proposal at the level of detail they choose.
- `UC-79: Create a proposal`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-79: Create a proposal`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UC-80: Validate a proposal against the standing records`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-81: Retire an accepted record`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-81: Retire an accepted record`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UC-82: Supersede an accepted record`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-82: Supersede an accepted record`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UC-85: Revise a proposal`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-85: Revise a proposal`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants the proposal to say what they now mean before anyone agrees to it.
- `UC-86: Agree to a proposal`, at i1: `UL-6: Record keeper`, "Record keeper": - i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- `UC-86: Agree to a proposal`, at i2: `UL-6: Record keeper`, "Record keeper": - i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.
- `UC-87: Send a proposal`, whole record: `UL-6: Record keeper`, "Record keeper": Record keeper
- `UI-15: The reply that tells the record keeper a record no longer stands`, whole record: `UL-19: Superseded`, "superseded": The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
- `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`, whole record: `UL-22: Accepted`, "accepted": The reply names the proposal by its name, says which of the two it is, and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
- `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`, whole record: `UL-33: Abandoned`, "abandoned": The reply names the proposal by its name, says which of the two it is, and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
- `UI-28: The reply recs-db gives when a proposal is revised`, whole record: `UL-37: Abandoned`, "Abandoned": recs-db replies to a revision the service has made with the proposal's record name and the version the revision was made at, then, where the revision abandoned records, the record name of each record it abandoned, one to a line, under 'Abandoned:'. Say '[record name of the proposal] revised at [version]', and, where it abandoned records, 'Abandoned:' and, for each, '  [record name of the record]'.
- `UI-30: The reply that shows a proposal`, whole record: `UL-10: Standing record`, "standing records": - where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records.'
- `UI-30: The reply that shows a proposal`, whole record: `UL-19: Superseded`, "supersedes": - then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'
- `UI-30: The reply that shows a proposal`, whole record: `UL-37: Abandoned`, "abandon": - ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'
- `UI-30: The reply that shows a proposal`, whole record: `UL-33: Abandoned`, "abandon": - ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'

### A verb form of the term (37)
- `ADR-4: A plan keeps the citations it was written with`, at Context: `UL-10: Standing record`, "standing": A plan is the work as planned against the records standing when it was
- `ADR-4: A plan keeps the citations it was written with`, at Consequences: `UL-48: Citation`, "cite": followed. A plan may cite a withdrawn record or use a word since renamed;
- `ADR-8: The recs files live apart from any project that uses them`, at Consequences: `UL-48: Citation`, "cite": vocabulary. The skills cite no project's records, this repository's
- `ADR-10: Keep the order of the skills in a skill flow beside them`, at Decision: `UL-48: Citation`, "cites": load, a hand off or a delegate, and cites the user workflow step or
- `ADR-11: The code realization skills are a prototype adapted from superpowers`, at Consequences: `UL-10: Standing record`, "stands": serves them stands in no record, and changes without a record change. A part
- `ADR-47: Store the graph of the records in a Relate database`, at Consequences: `UL-48: Citation`, "cites": What cites a record, or a section of it, is found by following edges, to as
- `ADR-65: Keep the history of the records as the time each record was written and a node for each status change`, at Context: `UL-48: Citation`, "cites": status, and where its edges point, with its text where it cites them, are
- `ADR-66: Keep a node for each move of an edge, with what the edge named before and the text it rewrote`, at Context: `UL-48: Citation`, "cites": is rewritten where it cites the edge, in place, as
- `ADR-66: Keep a node for each move of an edge, with what the edge named before and the text it rewrote`, at Decision: `UL-48: Citation`, "cites": that was rewritten where the record cites the edge, and the time of the
- `ADR-68: Write the knowledge base in org`, at Consequences: `UL-10: Standing record`, "stands": An entry's code is run where it stands, in whichever of its languages, and its
- `ADR-69: Ship the recs files as skills`, at Context: `UL-10: Standing record`, "stands": each before it stands, and may reword a draft, ask a question back, or
- `ADR-72: Manage concurrent access to the records through a service we ship`, at Consequences: `UL-10: Standing record`, "stand": retries. A record change is checked against the records as they stand when the
- `ADR-84: Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through`, at Context: `UL-48: Citation`, "cites": seconds for a proposal of one record that cites fifty, since Relate walks
- `ADR-84: Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through`, at Consequences: `UL-48: Citation`, "cites": it cites. A chain of twelve edges or more that leads back to the record it
- `ADR-85: Every change to what an accepted record says supersedes it`, at Consequences: `UL-48: Citation`, "cites": text cites them too, are the only things about it that change once it is
- `BR-27: A record has edges only to its own category and the categories its category points to`, whole record: `UL-10: Standing record`, "stand": Given the use case "Renew a loan" and the user interface "The renewal screen" stand
- `BR-28: No chain of edges leads back to the record it starts from`, whole record: `UL-10: Standing record`, "stand": Given the I/O format "The loan export" cites the I/O format "The date format", and both stand
- `BR-53: A term belongs to one bounded context`, whole record: `UL-10: Standing record`, "stands": Given the bounded context "Sales" stands
- `BR-57: A proposal moves each edge of a standing record to a record it supersedes`, whole record: `UL-48: Citation`, "cites": Given step 2 of the use case "Return a book" cites step 4 of "Renew a loan"
- `IO-32: A block is read whole, from its begin line to its end line`, whole record: `UL-48: Citation`, "cites": VCHAR, here and in each grammar that cites this record, is any character but a line break and a space. Block names are read in any case, as org reads them: =#+BEGIN_SRC= is =#+begin_src=.
- `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`, whole record: `UL-48: Citation`, "cite": The use case drafted as ?renew would cite, at its step 3, EX-12, which another change superseded by EX-15 under that version; the row names the use case by its handle, and recs-db points at its heading in the proposal file, as [[IO-66]] gives; nothing was written.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`, whole record: `UL-48: Citation`, "cites": - moves: each edge of a standing record the proposal moves, [[DD-34]]: record, the identifier of the record that holds the edge; edge, the edge as it stands, its members as a record's cites gives them; successor, the handle of the record of the proposal the edge moves to; sections, each section of that record the edge moves to, without its §, absent none, for the whole record. Absent, none.
- `UC-48: Change the standing records`, at i2: `UL-10: Standing record`, "stand": - i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.
- `UC-78: Review a proposal`, whole record: `UL-35: Invalidated sentence`, "invalidates": The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand.
- `UC-78: Review a proposal`, at i1: `UL-10: Standing record`, "stand": - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UC-79: Create a proposal`, at i1: `UL-35: Invalidated sentence`, "invalidates": - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UC-80: Validate a proposal against the standing records`, at 1a1: `UL-10: Standing record`, "standing": 1a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives.
- `UC-81: Retire an accepted record`, at i1: `UL-35: Invalidated sentence`, "invalidates": - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UC-81: Retire an accepted record`, at 2a1: `UL-10: Standing record`, "standing": 2a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives; the use case fails.
- `UC-82: Supersede an accepted record`, at i1: `UL-35: Invalidated sentence`, "invalidates": - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UC-82: Supersede an accepted record`, at 2a1: `UL-10: Standing record`, "standing": 2a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives; the use case fails.
- `UC-86: Agree to a proposal`, at i1: `UL-10: Standing record`, "stand": - i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- `UC-86: Agree to a proposal`, at i2: `UL-10: Standing record`, "stand": - i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.
- `UL-19: Superseded`, whole record: `UL-10: Standing record`, "stands": text stands as written.
- `UL-20: Retired`, whole record: `UL-10: Standing record`, "stands": The status of a withdrawn record that nothing replaces. Its text stands as
- `UL-23: Projection`, whole record: `UL-10: Standing record`, "standing": The listing of every standing or proposed record in one category, in
- `UL-33: Abandoned`, whole record: `UL-10: Standing record`, "stands": The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.

### Would close a loop of edges, which BR-28 refuses (15)
- `UL-3: Category`, whole record: `UL-1: Record`, "record": The kind a record is. It gives the record its form and the prefix of its — UL-3 → UL-1 → UL-3
- `UL-17: Proposed`, whole record: `UL-6: Record keeper`, "record keeper's": The status of a record written for the record keeper's agreement, before — UL-17 → UL-6 → UL-39 → UL-17
- `UL-19: Superseded`, whole record: `UL-7: Successor`, "successors": The status of a withdrawn record that one or more successors replace. Its — UL-19 → UL-7 → UL-19
- `UL-22: Accepted`, whole record: `UL-6: Record keeper`, "record keeper": The status of a record the record keeper has agreed to. — UL-22 → UL-6 → UL-39 → UL-22
- `UL-25: Identifier`, whole record: `UL-1: Record`, "record": The part of a record name that tells one record from every other: its — UL-25 → UL-1 → UL-25
- `UL-25: Identifier`, whole record: `UL-3: Category`, "category's": category's prefix, then what is unique to it in that category. A record's — UL-25 → UL-3 → UL-25
- `UL-25: Identifier`, whole record: `UL-23: Projection`, "projection": file, heading, projection line and every citation of it carry it. — UL-25 → UL-23 → UL-25
- `UL-27: Title`, whole record: `UL-1: Record`, "record": The words that state what a record is about, which its heading carries — UL-27 → UL-1 → UL-27
- `UL-48: Citation`, whole record: `UL-28: Reference`, "reference": A reference to a record by its record name, with any sections it means — UL-48 → UL-28 → UL-25 → UL-48
- `UL-48: Citation`, whole record: `UL-1: Record`, "record": A reference to a record by its record name, with any sections it means — UL-48 → UL-1 → UL-25 → UL-48
- `UL-48: Citation`, whole record: `UL-26: Section`, "sections": A reference to a record by its record name, with any sections it means — UL-48 → UL-26 → UL-48
- `UL-48: Citation`, whole record: `UL-25: Identifier`, "identifier": written after its identifier, or by its identifier and the words a sentence — UL-48 → UL-25 → UL-48
- `UL-29: Record name`, whole record: `UL-1: Record`, "record's": A record's identifier and its title, together: what bounds what is said to — UL-29 → UL-1 → UL-25 → UL-29
- `UL-29: Record name`, whole record: `UL-25: Identifier`, "identifier": A record's identifier and its title, together: what bounds what is said to — UL-29 → UL-25 → UL-29
- `UL-29: Record name`, whole record: `UL-27: Title`, "title": A record's identifier and its title, together: what bounds what is said to — UL-29 → UL-27 → UL-25 → UL-29

### A version of the file's form, not a version of the records (3)
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`, whole record: `UL-38: Version`, "version": The review file is written by recs-db, in org mode, for a person to read, and recs-db never reads it. Its form may change from one release of recs-db to the next, and it carries no version of its form.
- `IO-61: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`, whole record: `UL-38: Version`, "version": The revision file is read by recs-db, and written by the agent or the record keeper. Like the proposal file, it carries no version of its form.
- `IO-66: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`, whole record: `UL-38: Version`, "version": The proposal file is read by recs-db, and written by the agent or the record keeper. It carries no version of its form: its form is this record's, and a change to it is this record's successor.

### A proposal's title; the term is a record's title (2)
- `ADR-75: Write each record change to the records database under a version of its own`, at Consequences: `UL-27: Title`, "title": or abandoned, as they name a pull request, and a proposal's title and its
- `BR-56: A proposal has a title`, whole record: `UL-27: Title`, "title": Rule: Every proposal has a title, as [[DD-35 §v1]] gives.

### A word proposed, not a record (1)
- `ADR-7: The agent speaks in the ubiquitous language`, at Consequences: `UL-17: Proposed`, "proposed": needs and the ubiquitous language lacks is proposed before it is used.

### The edges of the skill flow, not of the records database (1)
- `ADR-10: Keep the order of the skills in a skill flow beside them`, at Decision: `UL-46: Edge`, "edge": nodes are the skills and the prompt templates they delegate. Each edge is a

### The skill flow's edges, not of the records database (1)
- `ADR-10: Keep the order of the skills in a skill flow beside them`, at Consequences: `UL-46: Edge`, "edges": against the skill flow's edges, and every edge's citation against the

### The citation of a skill flow's edge, not of a record (1)
- `ADR-10: Keep the order of the skills in a skill flow beside them`, at Consequences: `UL-48: Citation`, "citation": against the skill flow's edges, and every edge's citation against the

### Part of the name 'records database' or 'records service' (1)
- `ADR-67: Run relate serve as the one writer of the records database`, at Decision: `UL-1: Record`, "records": We will run =relate serve --bolt= as the one writer of the records database.

### The version of the skills a teammate installed, not a version of the records (1)
- `ADR-74: Hold the write rules in the records service`, at Context: `UL-38: Version`, "version": version that teammate installed, and may be sent by hand.

### A library's version, not a version of the records (1)
- `ADR-77: Write the records service in Elixir`, at Consequences: `UL-38: Version`, "version": service reaches Relate through boltx, a library at version 0.0.6, a risk we

### The titles of past proposals; the term is a record's title (1)
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`, at Consequences: `UL-27: Title`, "titles": titles of the past proposals. A feature or a user workflow keeps citations

### The word could mean either status, a record's or a proposal's (1)
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`, whole record: `UL-22: Accepted`, "accepted": TRF-8 was accepted; it proposed no record and retired EX-9.

### A section of the text under a heading, not a part a citation refers to (1)
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines`, whole record: `UL-26: Section`, "section": Each field, the body of its section with its lines joined by a space and its backquotes taken out:

### 'an agent on another' means any harness's agent, not the one the recs files instruct (1)
- `ADR-9: Render each harness's package from capability markers and a harness profile`, at Context: `UL-41: Agent`, "agent": misleads an agent on another, and skill text worded for none degrades the

### 'in its own terms' is not the ubiquitous language's term (1)
- `ADR-9: Render each harness's package from capability markers and a harness profile`, at Consequences: `UL-15: Term`, "terms": Each harness reads the skill text in its own terms, and a new harness is a

## Questions

- One bracket per edge, at the first use in the part that holds it, as this draft does; or a bracket at every sentence that uses the term? `ADR-86: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` says "each uses edge where a sentence uses the term", which reads either way.
- A term used only inside a call's phrase (31 uses edges, under "Held terms not found"): IO-68's description takes no bracket, so the term cannot be cited inside the call's. Keep the edge unbracketed, drop it, or let the new rule count the call's bracket as citing it?
- The 35 other held edges not found (no form of the word in the part, or only inside a longer term or a block): drop each edge, or keep it unbracketed?
- The edges whose word reads as the other status (UL-22/UL-36, UL-33/UL-37): move each to the other term?
- Definitions in a circle: 15 uses between terms are left out because each would close a loop that BR-28 refuses (Record and Identifier, Record and Title, Successor and Superseded, Citation and Reference...). Which direction does the record keeper keep, or does a term's definition not count as a use?
- A use case's primary actor "Record keeper" and each stakeholder's name are left unbracketed (doubtful): bracket them, which puts a bracket in the actor field and the stakeholder's name, or not?
- Verb forms (stands, cites, supersedes, invalidates...) are cited where the record already holds the edge and they are its only word, but never added where it does not (listed as doubtful). Is a verb a use of a status or of Standing record, Citation, Invalidated sentence?
- The source record is the new business rule, `?edge-cited`, the one record whose change is a decision; the rest carry out `ADR-86` (itself taking a successor here). Agreed?
- The belongs-to edge stays uncited (the foreman's reading, not yet ruled).

## Ten records, before and after

### `UC-74: Find what a proposal changes`

Before:
```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Main success scenario
1. Leaving out each edge from a record to a record it supersedes, the recs files give the agent each record that has an edge to a record the proposal supersedes or retires, and each record that has an edge to those.
2. The recs files give the agent a list of standing records found to be related to the proposal.
3. The agent vets that list, keeping each record that bears on the proposal.
4. The agent examines each record given and kept, and follows the edges on past a record that needs no change of its own.
5. The agent finds each sentence in the records examined that the proposal invalidates.
6. The agent drafts the wording that replaces each invalidated sentence.
7. Leaving out each edge from a record to a record it supersedes, and each record the proposal retires, the agent drafts a successor for each record that holds an invalidated sentence, and for each record that has an edge to a record the proposal retires, without that edge.
8. For each edge of a standing record to a record the proposal supersedes, the agent gives the successor and the sections of it that the edge moves to: those that carry what the record rests on.

** Extensions
5a. The proposal invalidates no sentence: continue at 7.
8a. Two or more records of the proposal supersede the record the edge names:
    8a1. The agent says which of them, and which of their sections, carry what the record rests on: none, one or several.
    8a2. The agent drafts a successor for the record, with an edge to each of them that carries it; back to 8.
8b. The successor is of a category the record's category does not point to, or none of its sections carries what the record rests on:
    8b1. The agent drafts a successor for the record; back to 8.
8c. The agent cannot tell which successor, or which of its sections, carries what a record rests on:
    8c1. The agent shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors.
    8c2. The record keeper says which successor and sections carry it, or that none does; back to 8.

** Business rules
- 5: [[BR-22]]
- 7, 8: [[BR-45]]
```
After:
```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Main success scenario
1. Leaving out each [[?ul-46][edge]] from a [[?ul-1][record]] to a record it [[?ul-19][supersedes]], the [[?ul-31][recs files]] give the [[?ul-41][agent]] each record that has an edge to a record the [[?ul-40][proposal]] supersedes or [[?ul-20][retires]], and each record that has an edge to those.
2. The recs files give the [[?ul-41][agent]] a list of [[?ul-10][standing records]] found to be related to the [[?ul-40][proposal]].
3. The [[?ul-41][agent]] vets that list, keeping each [[?ul-1][record]] that bears on the [[?ul-40][proposal]].
4. The [[?ul-41][agent]] examines each [[?ul-1][record]] given and kept, and follows the [[?ul-46][edges]] on past a record that needs no change of its own.
5. The [[?ul-41][agent]] finds each sentence in the [[?ul-1][records]] examined that the [[?ul-40][proposal]] [[?ul-35][invalidates]].
6. The [[?ul-41][agent]] drafts the wording that replaces each [[?ul-35][invalidated sentence]].
7. Leaving out each [[?ul-46][edge]] from a [[?ul-1][record]] to a record it [[?ul-19][supersedes]], and each record the [[?ul-40][proposal]] [[?ul-20][retires]], the [[?ul-41][agent]] drafts a [[?ul-7][successor]] for each record that holds an [[?ul-35][invalidated sentence]], and for each record that has an edge to a record the proposal retires, without that edge.
8. For each [[?ul-46][edge]] of a [[?ul-10][standing record]] to a [[?ul-1][record]] the [[?ul-40][proposal]] [[?ul-19][supersedes]], the [[?ul-41][agent]] gives the [[?ul-7][successor]] and the [[?ul-26][sections]] of it that the edge moves to: those that carry what the record rests on.

** Extensions
5a. The [[?ul-40][proposal]] [[?ul-35][invalidates]] no sentence: continue at 7.
8a. Two or more [[?ul-1][records]] of the [[?ul-40][proposal]] [[?ul-19][supersede]] the record the [[?ul-46][edge]] names:
    8a1. The [[?ul-41][agent]] says which of them, and which of their [[?ul-26][sections]], carry what the [[?ul-1][record]] rests on: none, one or several.
    8a2. The [[?ul-41][agent]] drafts a [[?ul-7][successor]] for the [[?ul-1][record]], with an [[?ul-46][edge]] to each of them that carries it; back to 8.
8b. The [[?ul-7][successor]] is of a [[?ul-3][category]] the [[?ul-1][record's]] category does not point to, or none of its [[?ul-26][sections]] carries what the record rests on:
    8b1. The [[?ul-41][agent]] drafts a [[?ul-7][successor]] for the [[?ul-1][record]]; back to 8.
8c. The [[?ul-41][agent]] cannot tell which [[?ul-7][successor]], or which of its [[?ul-26][sections]], carries what a [[?ul-1][record]] rests on:
    8c1. The [[?ul-41][agent]] shows the [[?ul-6][record keeper]] the [[?ul-1][record's]] [[?ul-48][citation]] of the record the [[?ul-40][proposal]] supersedes, with each of its [[?ul-7][successors]].
    8c2. The [[?ul-6][record keeper]] says which [[?ul-7][successor]] and [[?ul-26][sections]] carry it, or that none does; back to 8.

** Business rules
- 5: [[?br-22]]
- 7, 8: [[?br-58]]
```

### `UC-48: Change the standing records`

Before:
```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Summary

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
The standing records hold what the record keepers agreed to.

** Stakeholders and interests
- i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.

** Main success scenario
1. The record keeper _creates a proposal_.
2. The record keeper _reviews the proposal_.

** Extensions
2a. The proposal is abandoned: the use case fails.
2b. The proposal is deferred:
    2b1. The record keeper _agrees to the proposal_ in a sitting of its own.
    2b1a. The proposal is abandoned: the use case fails.
    2b1b. The proposal is deferred again: back to 2b1.

** Technology and data variations
var 1. The proposal adds a record, _supersedes an accepted record_ or _retires an accepted record_.
```
After:
```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Summary

** Minimal guarantee
Whatever the outcome, the [[?ul-10][standing records]] are exactly those the [[?ul-6][record keepers]] agreed to.

** Success guarantee
The standing records hold what the record keepers agreed to.

** Stakeholders and interests
- i1. Record keeper – wants the [[?ul-1][records]] to hold what they agreed to, and nothing that contradicts it.
- i2. Record keeper – wants no other [[?ul-6][record keeper's]] change lost or overwritten, and nothing to stand that was agreed against [[?ul-1][records]] that no longer stand.

** Main success scenario
1. The [[?ul-6][record keeper]] [[?uc-79][creates a proposal]].
2. The [[?ul-6][record keeper]] [[?uc-78][reviews the proposal]].

** Extensions
2a. The [[?ul-40][proposal]] is [[?ul-33][abandoned]]: the use case fails.
2b. The [[?ul-40][proposal]] is deferred:
    2b1. The [[?ul-6][record keeper]] [[?uc-86][agrees to the proposal]] in a sitting of its own.
    2b1a. The [[?ul-40][proposal]] is [[?ul-33][abandoned]]: the use case fails.
    2b1b. The [[?ul-40][proposal]] is deferred again: back to 2b1.

** Technology and data variations
var 1. The [[?ul-40][proposal]] adds a [[?ul-1][record]], [[?uc-82][supersedes an accepted record]] or [[?uc-81][retires an accepted record]].
```

### `ADR-86: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`

Before:
```
** Context
A record refers to other records in its text: a use case's step to the
business rule it follows, a decision to the decisions it rests on. Each such
citation is one of the record's edges, written where the text cites it. A
citation written with its record name holds the title the cited record had
when it was written. Written as plain text, a record name wrapped across two
lines is found by no search for it, and a title holds commas. In org mode,
text in double brackets ends where its brackets close, and a link may carry
a description after its target.

A record's sentences also use terms, each use one of its uses edges, and a
sentence says a term in whatever form it needs: lend, lent, a loan. A use
case's step calls another use case in a phrase of its own: validates the
proposal against the standing records. Held as an edge alone, a use names
no sentence that makes it, and a sentence that still says a renamed term's
old word reads as if it said the new one; a call marked by underlining the
step's phrase names no use case in the text.

The text could hold each citation's record name as it was written; or it
could hold each edge without a record name, the record name filled in from
the record the edge names wherever the text is shown. A term's uses could be
held as edges alone, and a call marked by an underlined phrase; or each
could be cited where its sentence uses the term or calls the use case, with
the words the sentence says.
** Decision
We will write each edge in a record's text, where the text cites it, in
double brackets, with the identifier of the record it names and the sections
it means, and no title, and recs-db will fill in the record name of that
record wherever it shows the text. We will write each uses edge where a
sentence uses the term, and each calls edge where a step calls the use case,
in double brackets, with the identifier of the record it names and, as its
description, the words the sentence says for it, and recs-db will show those
words. A record that uses a term has a uses edge to it. What a record's text
cites in double brackets is one of the record's edges.
** Consequences
The text a reader is shown names each record it cites by its record name,
and each term it uses and each use case it calls by the words its sentence
says. A search of the stored text for a record's title finds no citation of
it; a search for its identifier finds each citation of it, each sentence
that uses it and each step that calls it. An edge the text cites is an edge
the record has, so the text and the edges cannot part.

An edge moved to a successor keeps its words. A sentence that still says a
renamed term's old word is an invalidated sentence, replaced by a successor
of the record that holds it, in the proposal that renames the term, as
[[ADR-85 §Consequences]] gives.
```
After:
```
** Context
A [[?ul-1][record]] refers to other records in its text: a use case's step to the
business rule it follows, a decision to the decisions it rests on. Each such
[[?ul-48][citation]] is one of the record's [[?ul-46][edges]], written where the text cites it. A
citation written with its [[UL-29][record name]] holds the [[?ul-27][title]] the cited record had
when it was written. Written as plain text, a record name wrapped across two
lines is found by no search for it, and a title holds commas. In org mode,
text in double brackets ends where its brackets close, and a link may carry
a description after its target.

A record's sentences also use [[UL-15][terms]], each use one of its uses edges, and a
sentence says a term in whatever form it needs: lend, lent, a loan. A use
case's step calls another use case in a phrase of its own: validates the
[[?ul-40][proposal]] against the [[?ul-10][standing records]]. Held as an edge alone, a use names
no sentence that makes it, and a sentence that still says a renamed term's
old word reads as if it said the new one; a call marked by underlining the
step's phrase names no use case in the text.

The text could hold each citation's record name as it was written; or it
could hold each edge without a record name, the record name filled in from
the record the edge names wherever the text is shown. A term's uses could be
held as edges alone, and a call marked by an underlined phrase; or each
could be cited where its sentence uses the term or calls the use case, with
the words the sentence says.
** Decision
We will write each [[?ul-46][edge]] in a [[?ul-1][record's]] text, where the text [[?ul-48][cites]] it, in
double brackets, with the [[?ul-25][identifier]] of the record it names and the [[?ul-26][sections]]
it means, and no [[?ul-27][title]], and recs-db will fill in the [[UL-29][record name]] of that
record wherever it shows the text. We will write each uses edge where a
sentence uses the [[UL-15][term]], and each calls edge where a step calls the use case,
in double brackets, with the identifier of the record it names and, as its
description, the words the sentence says for it, and recs-db will show those
words. A record that uses a term has a uses edge to it. What a record's text
cites in double brackets is one of the record's edges.
** Consequences
The text a reader is shown names each [[?ul-1][record]] it cites by its [[UL-29][record name]],
and each [[UL-15][term]] it uses and each use case it calls by the words its sentence
says. A search of the stored text for a record's [[?ul-27][title]] finds no [[?ul-48][citation]] of
it; a search for its [[?ul-25][identifier]] finds each citation of it, each sentence
that uses it and each step that calls it. An [[?ul-46][edge]] the text cites is an edge
the record has, so the text and the edges cannot part.

An edge moved to a [[?ul-7][successor]] keeps its words. A sentence that still says a
renamed term's old word is an [[?ul-35][invalidated sentence]], replaced by a successor
of the record that holds it, in the [[?ul-40][proposal]] that renames the term, as
[[?adr-85 §Consequences]] gives.
```

### `ADR-4: A plan keeps the citations it was written with`

Before:
```
** Context
A plan is the work as planned against the records standing when it was
written. A sweep repoints the citations of a superseded record, removes
those of a retired one, and replaces a renamed or redefined term.
** Decision
We will leave every word and every citation in a plan as written when a
sweep runs.
** Consequences
A plan reads later as it read when it was made, so its reasoning can be
followed. A plan may cite a withdrawn record or use a word since renamed;
its reader follows the withdrawn record's status to its successor. Every
sweep skips plans.
```
After:
```
** Context
A plan is the work as planned against the [[?ul-1][records]] standing when it was
written. A [[?ul-13][sweep]] repoints the [[?ul-48][citations]] of a [[?ul-19][superseded]] record, removes
those of a [[?ul-20][retired]] one, and replaces a renamed or redefined [[UL-15][term]].
** Decision
We will leave every word and every [[?ul-48][citation]] in a plan as written when a
[[?ul-13][sweep]] runs.
** Consequences
A plan reads later as it read when it was made, so its reasoning can be
followed. A plan may cite a [[?ul-8][withdrawn]] [[?ul-1][record]] or use a word since renamed;
its reader follows the withdrawn record's status to its [[?ul-7][successor]]. Every
[[?ul-13][sweep]] skips plans.
```

### `BR-59: A proposed record's text cites in double brackets only records it has an edge to`

Before:
```
Rule: A proposal is made, or revised, only while the text of each record it proposes cites in double brackets, outside a block, only records that record has an edge to.

1. The one where the term cited is one of the record's edges
Given the term "Quote" stands
When Ola proposes the term "Expiry date", whose text cites "Quote" in double brackets with the word quote, and which uses "Quote"
Then the recs files propose it

2. The one where the record holds no edge to the term its text cites
Given the term "Quote" stands
When Ola proposes the term "Expiry date", whose text cites "Quote" in double brackets with the word quote, and which holds no edge to "Quote"
Then the recs files refuse the proposal, naming "Expiry date" and "Quote", as [[UI-25]] gives

3. The one where the cited record is of the same proposal
Given no term "Quote" stands
When Ola proposes the terms "Quote" and "Expiry date", whose text cites "Quote" by its handle in double brackets, and which holds no edge to it
Then the recs files refuse the proposal, naming "Expiry date" and "Quote" by their handles, as [[UI-25]] gives

4. The one where a revision adds the citation
Given Ola's open proposal holds the term "Expiry date", which uses "Quote"
When Ola revises "Expiry date" so that its text also cites the term "Loan period" in double brackets, and holds no edge to "Loan period"
Then the recs files refuse the revision, naming "Expiry date" and "Loan period", as [[UI-25]] gives

5. The one where the citation is inside a block
Given the term "Quote" stands
When Ola proposes the UI record "The quote screen", whose text shows a citation of "Quote" in double brackets inside a block, and which holds no edge to "Quote"
Then the recs files propose it

6. The one where a standing record's text cites a record it has no edge to
Given the standing use case "Return a book" cites "Renew a loan" in double brackets in its text, and holds no edge to it
When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
Then the recs files propose it
```
After:
```
Rule: A [[?ul-40][proposal]] is made, or revised, only while the text of each [[?ul-1][record]] it proposes cites in double brackets, outside a block, only records that record has an [[?ul-46][edge]] to.

1. The one where the [[UL-15][term]] cited is one of the record's edges
Given the term "Quote" stands
When Ola proposes the term "Expiry date", whose text cites "Quote" in double brackets with the word quote, and which uses "Quote"
Then the [[?ul-31][recs files]] propose it

2. The one where the record holds no edge to the term its text cites
Given the term "Quote" stands
When Ola proposes the term "Expiry date", whose text cites "Quote" in double brackets with the word quote, and which holds no edge to "Quote"
Then the recs files refuse the proposal, naming "Expiry date" and "Quote", as [[?ui-25]] gives

3. The one where the cited record is of the same proposal
Given no term "Quote" stands
When Ola proposes the terms "Quote" and "Expiry date", whose text cites "Quote" by its [[?ul-44][handle]] in double brackets, and which holds no edge to it
Then the recs files refuse the proposal, naming "Expiry date" and "Quote" by their handles, as [[?ui-25]] gives

4. The one where a revision adds the [[?ul-48][citation]]
Given Ola's open proposal holds the term "Expiry date", which uses "Quote"
When Ola revises "Expiry date" so that its text also cites the term "Loan period" in double brackets, and holds no edge to "Loan period"
Then the recs files refuse the revision, naming "Expiry date" and "Loan period", as [[?ui-25]] gives

5. The one where the citation is inside a block
Given the term "Quote" stands
When Ola proposes the UI record "The quote screen", whose text shows a citation of "Quote" in double brackets inside a block, and which holds no edge to "Quote"
Then the recs files propose it

6. The one where a [[?ul-10][standing record's]] text cites a record it has no edge to
Given the standing use case "Return a book" cites "Renew a loan" in double brackets in its text, and holds no edge to it
When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
Then the recs files propose it
```

### `DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`

Before:
```
[[ADR-87 §Decision]], [[DD-25]], [[DD-32]]
#+begin_src lean
/-- An edge of a proposed record links it to a record it names: a record of the same proposal, by its handle, or a record the records database holds, by its identifier. -/
inductive Edge where
  /-- The proposed record supersedes the record it names. -/
  | supersedes (record : Identifier)
  /-- The proposed term belongs to the bounded context it names. -/
  | belongsTo (context : Handle ⊕ Identifier)
  /-- The proposed record cites the record it names, at the sections listed, from the part of its own whose key is given. -/
  | cites (record : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed record uses the term it names, at the sections listed, from the part of its own whose key is given. -/
  | uses (term : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed use case calls the use case it names, at the sections listed, from the part of its own whose key is given. -/
  | calls (useCase : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed data description imports the data description it names, at the sections listed, from the part of its own whose key is given. -/
  | imports (description : Handle ⊕ Identifier) (sections : List String) (part : Option String)

/-- The record an edge names. -/
def Edge.target : Edge → Handle ⊕ Identifier
  | .supersedes r => .inr r
  | .belongsTo c => c
  | .cites r _ _ => r
  | .uses t _ _ => t
  | .calls u _ _ => u
  | .imports d _ _ => d

/-- Whether an edge is a term's link to its bounded context. -/
def Edge.isBelongsTo : Edge → Bool
  | .belongsTo _ => true
  | _ => false
#+end_src
```
After:
```
[[?adr-87 §Decision]], [[?ul-1][record]], [[UL-15][term]], [[?ul-17][proposed]], [[?ul-19][supersedes]], [[?ul-25][identifier]], [[?ul-26][sections]], [[?ul-40][proposal]], [[?ul-44][handle]], [[?ul-46][edge]], [[?ul-48][cites]], [[?dd-25]], [[?dd-32]]
#+begin_src lean
/-- An edge of a proposed record links it to a record it names: a record of the same proposal, by its handle, or a record the records database holds, by its identifier. -/
inductive Edge where
  /-- The proposed record supersedes the record it names. -/
  | supersedes (record : Identifier)
  /-- The proposed term belongs to the bounded context it names. -/
  | belongsTo (context : Handle ⊕ Identifier)
  /-- The proposed record cites the record it names, at the sections listed, from the part of its own whose key is given. -/
  | cites (record : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed record uses the term it names, at the sections listed, from the part of its own whose key is given. -/
  | uses (term : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed use case calls the use case it names, at the sections listed, from the part of its own whose key is given. -/
  | calls (useCase : Handle ⊕ Identifier) (sections : List String) (part : Option String)
  /-- The proposed data description imports the data description it names, at the sections listed, from the part of its own whose key is given. -/
  | imports (description : Handle ⊕ Identifier) (sections : List String) (part : Option String)

/-- The record an edge names. -/
def Edge.target : Edge → Handle ⊕ Identifier
  | .supersedes r => .inr r
  | .belongsTo c => c
  | .cites r _ _ => r
  | .uses t _ _ => t
  | .calls u _ _ => u
  | .imports d _ _ => d

/-- Whether an edge is a term's link to its bounded context. -/
def Edge.isBelongsTo : Edge → Bool
  | .belongsTo _ => true
  | _ => false
#+end_src
```

### `IO-61: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`

Before:
```
Grammar (ABNF, RFC 5234). record and h1 are as [[IO-70]] gives them, identifier as [[IO-13]] gives it, retirement as [[IO-66]] gives it, move as [[IO-66]] gives it.

    revision-file = keywords 1*(record / retirement / move / removal)
    removal       = h1 "Remove" SP identifier [SP title] LF
    keywords      = "#+REVISES: " identifier LF ["#+TITLE: " title LF]

Each part:
- revises: the identifier of the open proposal the file revises. It has no default.
- title: the proposal's new title. Absent, the title stays.
- record headed by an identifier: replaces that record of the proposal whole.
- record headed by a handle: added to the proposal.
- retirement: added to the proposal, or, where the proposal already retires that record, its reason reworded.
- move: replaces every move the proposal holds of that record's edges, or, where it holds none, is added; it names the record it moves to by its identifier, or, where the file adds that record, by its handle.
- removal: removes that record from the proposal, or, where the proposal retires that record, that retirement, or, where it moves edges of that record, those moves.
What the file does not name stays as the proposal holds it, as [[ADR-80 §Context, §Consequences]] gives.

The revision file is read by recs-db, and written by the agent or the record keeper. Like the proposal file, it carries no version of its form.

The writer writes a removal with no text under it, and names a record once in the file.

recs-db, reading:
- reads keyword names in any case, and the words Retire, Move and Remove as written;
- sends revises, the title where there is one, and each record, retirement, move and removal, in the order the file holds them;
- refuses the whole file, and sends nothing, where it has no revises, a revises or a removal whose name is no identifier, a keyword it does not read, a removal with text under it, one identifier named twice, or any of the faults [[IO-70]] and [[IO-66]] refuse; pointing at the line;
- refuses the whole file, and sends nothing, where a record headed by a handle carries an IDENTIFIER, pointing at its :IDENTIFIER: line;
- once the service answers, writes into each added record's edges an IDENTIFIER, as in a proposal file, and changes nothing else.

Example:

    #+REVISES: TRF-7

    * EX-36 Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :END:
    The price offered for a set of line items, valid for thirty days.

    * Remove EX-4 Use pub/sub for job notifications

TRF-7 keeps its title, EX-36 takes the new wording, and the proposal no longer retires EX-4.

Example, a new title and a reworded reason:

    #+REVISES: TRF-7
    #+TITLE: Define a quote and stop the broker

    * Retire EX-4 Use pub/sub for job notifications
    Job notifications are sent by email.
    The broker is switched off on 1 March.

TRF-7 takes the new title, and its retirement of EX-4 the new reason, over two lines; its records stay as they were.

Example, a move to other sections:

    #+REVISES: TRF-9

    * Move EX-5 Return a book
    :PROPERTIES:
    :CITES: EX-3 §4 from 2 to EX-13 §6
    :END:

TRF-9 now moves the edge by which step 2 of EX-5 cites step 4 of EX-3 to step 6 of EX-13, the record it proposes; its other moves of edges of EX-5, if any, are gone.

Example, refused:

    #+REVISES: TRF-7

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :IDENTIFIER: EX-37
    :END:
    The last day on which a quote can be accepted.

?expiry carries the IDENTIFIER recs-db wrote when the file was sent, so the file was sent once already; recs-db refuses it, pointing at the line of :IDENTIFIER:, rather than add the record to TRF-7 a second time.
```
After:
```
Grammar (ABNF, RFC 5234). [[?ul-1][record]] and h1 are as [[?io-70]] gives them, [[?ul-25][identifier]] as [[?io-13]] gives it, [[?ul-43][retirement]] as [[?io-66]] gives it, move as [[?io-66]] gives it.

    revision-file = keywords 1*(record / retirement / move / removal)
    removal       = h1 "Remove" SP identifier [SP title] LF
    keywords      = "#+REVISES: " identifier LF ["#+TITLE: " title LF]

Each part:
- revises: the identifier of the open [[?ul-40][proposal]] the file revises. It has no default.
- [[?ul-27][title]]: the proposal's new title. Absent, the title stays.
- record headed by an identifier: replaces that record of the proposal whole.
- record headed by a [[?ul-44][handle]]: added to the proposal.
- retirement: added to the proposal, or, where the proposal already [[?ul-20][retires]] that record, its reason reworded.
- move: replaces every move the proposal holds of that record's [[?ul-46][edges]], or, where it holds none, is added; it names the record it moves to by its identifier, or, where the file adds that record, by its handle.
- removal: removes that record from the proposal, or, where the proposal retires that record, that retirement, or, where it moves edges of that record, those moves.
What the file does not name stays as the proposal holds it, as [[?adr-80 §Context, §Consequences]] gives.

The revision file is read by recs-db, and written by the [[?ul-41][agent]] or the [[?ul-6][record keeper]]. Like the proposal file, it carries no version of its form.

The writer writes a removal with no text under it, and names a record once in the file.

recs-db, reading:
- reads keyword names in any case, and the words Retire, Move and Remove as written;
- sends revises, the title where there is one, and each record, retirement, move and removal, in the order the file holds them;
- refuses the whole file, and sends nothing, where it has no revises, a revises or a removal whose name is no identifier, a keyword it does not read, a removal with text under it, one identifier named twice, or any of the faults [[?io-70]] and [[?io-66]] refuse; pointing at the line;
- refuses the whole file, and sends nothing, where a record headed by a handle carries an IDENTIFIER, pointing at its :IDENTIFIER: line;
- once the service answers, writes into each added record's edges an IDENTIFIER, as in a proposal file, and changes nothing else.

Example:

    #+REVISES: TRF-7

    * EX-36 Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :END:
    The price offered for a set of line items, valid for thirty days.

    * Remove EX-4 Use pub/sub for job notifications

TRF-7 keeps its title, EX-36 takes the new wording, and the proposal no longer retires EX-4.

Example, a new title and a reworded reason:

    #+REVISES: TRF-7
    #+TITLE: Define a quote and stop the broker

    * Retire EX-4 Use pub/sub for job notifications
    Job notifications are sent by email.
    The broker is switched off on 1 March.

TRF-7 takes the new title, and its retirement of EX-4 the new reason, over two lines; its records stay as they were.

Example, a move to other [[?ul-26][sections]]:

    #+REVISES: TRF-9

    * Move EX-5 Return a book
    :PROPERTIES:
    :CITES: EX-3 §4 from 2 to EX-13 §6
    :END:

TRF-9 now moves the edge by which step 2 of EX-5 [[?ul-48][cites]] step 4 of EX-3 to step 6 of EX-13, the record it proposes; its other moves of edges of EX-5, if any, are gone.

Example, refused:

    #+REVISES: TRF-7

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :IDENTIFIER: EX-37
    :END:
    The last day on which a quote can be accepted.

?expiry carries the IDENTIFIER recs-db wrote when the file was sent, so the file was sent once already; recs-db refuses it, pointing at the line of :IDENTIFIER:, rather than add the record to TRF-7 a second time.
```

### `UI-15: The reply that tells the record keeper a record no longer stands`

Before:
```
The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'

Both end with the step the work goes back to, by its citation. Say 'Back to [citation of the step].'

Each citation in it is written as `EX-1 §2: A loan is renewed at most twice` is.

Example, where the change was being proposed:

    `EX-2: Serve the catalogue over HTTP` was superseded by `EX-3: Serve the catalogue over HTTP and gRPC` in the change of 2026-12-03T09:58:01.204117350Z. The records are as they were.

    Back to `EX-4 §3: Renew a loan`.
```
After:
```
The reply names the [[?ul-1][record]] that no longer [[?ul-10][stands]], by its [[UL-29][record name]], and the change that took it out of standing, by its [[?ul-38][version]], with the record name of each record that change wrote in its place, or the word [[?ul-20][retired]]. It makes plain that the cause is that other change, and what became of the [[?ul-6][record keeper's]] own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being [[?ul-17][proposed]], then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'

Both end with the step the work goes back to, by its [[?ul-48][citation]]. Say 'Back to [citation of the step].'

Each citation in it is written as `EX-1 §2: A loan is renewed at most twice` is.

Example, where the change was being proposed:

    `EX-2: Serve the catalogue over HTTP` was superseded by `EX-3: Serve the catalogue over HTTP and gRPC` in the change of 2026-12-03T09:58:01.204117350Z. The records are as they were.

    Back to `EX-4 §3: Renew a loan`.
```

### `UL-1: Record`

Before:
```
A short statement of one truth about a system, with an identifier and a
title that states its substance. Every record belongs to one category.
```
After:
```
A short statement of one truth about a system, with an [[?ul-25][identifier]] and a
[[?ul-27][title]] that states its substance. Every record belongs to one [[?ul-3][category]].
```

### `UL-39: Record change`

Before:
```
Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one version.
```
After:
```
[[?ul-17][Proposing]], revising, [[?ul-22][accepting]], [[?ul-33][abandoning]], [[?ul-19][superseding]] or [[?ul-20][retiring]] a [[?ul-1][record]], written under one [[?ul-38][version]].
```

