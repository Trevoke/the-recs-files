# The bracketing pass: review

Draft of 2026-12-07, revised with the record keeper's rulings of 2026-12-06 and 2026-12-07 (rework.org, "A record's text cites a term in brackets") and unsaid-terms.md's verdicts. `generator.py` reads the live store (read commands only) and writes `proposal.org` and `gen.json`; `review.py` writes this file; `verify.py` checks the proposal.

## Checks

- `./recs-db check form proposal.org`: "The change would be applied; nothing was written."
- `verify.py`: no bracket outside a block names a record its record has no edge to; no bracket or edge names `UL-31`; each uses and calls edge is cited in the section it goes from (anywhere in the text for a whole-record edge), or counted by a call's bracket or a field, or listed below; no term is bracketed twice in one section; with the brackets taken out, each text is the standing text with the rewordings listed below applied.

## Counts

- Successors: 121 (ADR 28, BR 21, DD 8, IO 13, UC 12, UI 7, UL 32), the new business rule `?edge-cited`, and the retirement of `UL-31: Recs files`.
- Held uses edges cited: 917 (of them 20 by a rewording's bracket). Calls edges cited: 32.
- Held uses edges counted, with no bracket of their own (ruling 2, 3): 31 by a call's bracket, 2 by a field.
- Uses edges added: 365 — 226 for a noun, 81 for a verb (ruling 7), 58 for a field (ruling 3, no bracket); and 5 for a rewording's term.
- Edges dropped: 29 (17 to `UL-31`, 12 by unsaid-terms.md). Edges moved to another term: 6.
- Rewordings beyond adding brackets: 114 (ruling 10: 17, ruling 10b: 8, ruling 10c: 6, ruling 4: 10, ruling 4, 6: 1, ruling 4, 9: 2, ruling 5: 3, ruling 6: 11, ruling 6b: 52, ruling 9: 4).
- Doubtful uses, not added: 69 (11 of them for BR-28 or ruling 8). Held edges not found: 0.
- Moves of edges of standing records outside the proposal: `F-19: The agent cites a record`: ADR-85 from 2 to ?adr-85.

## The new business rule

`?edge-cited: A proposed record's text cites in double brackets each term it uses and each use case it calls`, the proposal's source record. `UC-87 §2b1: Propose a record change` cites it beside `BR-59`:
```
- 2b1: [[?br-50]]; [[?br-51]]; [[?br-54]]; [[?br-46]]; [[?br-48]]; [[?br-56]]; [[?br-27]]; [[?br-28]]; [[?br-59]]; [[?edge-cited]]
```
```
Rule: A [[?ul-40][proposal]] is made, or revised, only while the text of each [[UL-1][record]] it [[?ul-17][proposes]] [[?ul-48][cites]] in double brackets, outside a block, each [[UL-15][term]] and each use case that record has a uses or calls [[?ul-46][edge]] to: in the [[?ul-26][section]] the edge goes from, or anywhere in its text where the edge goes from the whole record. A term counts as cited where the words of a call's double brackets in that section say it, and where a use case's field says it.

1. The one where the term used is cited
Given the term "Quote" [[?ul-10][stands]]
When Ola proposes the term "Expiry date", which uses "Quote", and whose text cites "Quote" in double brackets with the word quote
Then the system proposes it

2. The one where the term used is not cited
Given the term "Quote" stands
When Ola proposes the term "Expiry date", which uses "Quote", and whose text says quote with no double brackets
Then the system refuses the proposal, naming "Expiry date" and "Quote", as [[?ui-25]] gives

3. The one where the step that calls a use case does not cite it
Given the use case "Renew a loan" stands
When Ola proposes the use case "Return a book", whose step 3 calls "Renew a loan" and says renews the loan with no double brackets
Then the system refuses the proposal, naming "Return a book", its step 3 and "Renew a loan", as [[?ui-25]] gives

4. The one where another section cites the term
Given the term "Loan" stands
When Ola proposes the use case "Return a book", whose step 2 has a uses edge to "Loan", and whose text cites "Loan" in double brackets at its step 1 only
Then the system refuses the proposal, naming "Return a book", its step 2 and "Loan", as [[?ui-25]] gives

5. The one where the citation is inside a block
Given the term "Quote" stands
When Ola proposes the UI record "The quote screen", which uses "Quote", and whose text cites "Quote" in double brackets only inside a block
Then the system refuses the proposal, naming "The quote screen" and "Quote", as [[?ui-25]] gives

6. The one where a revision adds the edge
Given Ola's open proposal holds the term "Expiry date", which uses "Quote" and cites it in double brackets
When Ola revises "Expiry date" so that it also uses the term "Loan period", and its text does not cite "Loan period" in double brackets
Then the system refuses the revision, naming "Expiry date" and "Loan period", as [[?ui-25]] gives

7. The one where a standing record uses a term it does not cite
Given the standing use case "Return a book" uses the term "Loan", and its text does not cite "Loan" in double brackets
When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
Then the system proposes it

8. The one where the term is said inside a call's double brackets
Given the term "Loan" and the use case "Renew a loan" stand
When Ola proposes the use case "Return a book", whose step 3 has a uses edge to "Loan" and a calls edge to "Renew a loan", cites "Renew a loan" in double brackets with the words renews the loan, and says loan nowhere else
Then the system proposes it

9. The one where a use case's field says the term
Given the term "Borrower" stands
When Ola proposes the use case "Return a book", which uses "Borrower", whose primary actor is Borrower, and whose text cites "Borrower" in no double brackets
Then the system proposes it
```

## Rewordings, by ruling

### Ruling 10: a record says "section", never "part" (17)

`ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`
```
- records, in 54 parts of 24 records and in the fields of 3; edges join nodes,
+ records, in 54 sections of 24 records and in the fields of 3; edges join nodes,
```
`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- /-- The proposed data description imports the data description it names, at the sections listed, from the part of its own whose key is given. -/
+ /-- The proposed data description imports the data description it names, at the sections listed, from the section of its own whose key is given. -/
```
`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- /-- The proposed use case calls the use case it names, at the sections listed, from the part of its own whose key is given. -/
+ /-- The proposed use case calls the use case it names, at the sections listed, from the section of its own whose key is given. -/
```
`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- /-- The proposed record uses the term it names, at the sections listed, from the part of its own whose key is given. -/
+ /-- The proposed record uses the term it names, at the sections listed, from the section of its own whose key is given. -/
```
`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- /-- The proposed record cites the record it names, at the sections listed, from the part of its own whose key is given. -/
+ /-- The proposed record cites the record it names, at the sections listed, from the section of its own whose key is given. -/
```
`IO-32: A block is read whole, from its begin line to its end line`
```
- - reads no line of a block as a heading, an edge or a part of the record, whatever it begins with, but where the text form of the record's category reads inside a block;
+ - reads no line of a block as a heading, an edge or a section of the record, whatever it begins with, but where the text form of the record's category reads inside a block;
```
`IO-50: A business rule's text opens with its rule and numbers its examples`
```
- Each part:
+ Each [[UL-26][section]]:
```
`IO-51: An architectural decision's text holds its context, decision and consequences, in that order`
```
- Each part:
+ Each [[UL-26][section]]:
```
`IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines`, its title
```
- A use case's text gives its fields and parts by its section headings and the keys of its lines
+ A use case's text gives its fields and sections by its section headings and the keys of its lines
```
`IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines`
```
- Each part:
+ Within its sections, a use case's text has a section of its own for each interest, step, extension and variation:
```
`IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
```
- - fields and parts: what recs-db reads out of the text by the record's category, as [[IO-70]] gives; a part with its kind (Interest, Step, Extension, Variation, Example, Section or Violation), its key, its text, and an interest's stakeholder. They are no part of the proposal: the text holds them. Absent, none.
+ - fields and parts: what recs-db reads out of the text by the record's category, as [[IO-70]] gives; a section with its kind (Interest, Step, Extension, Variation, Example, Section or Violation), its key, its text, and an interest's stakeholder. They are no part of the proposal: the text holds them. Absent, none.
```
`IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`
```
- Each part:
+ Each [[UL-26][section]]:
```
`IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`
```
- A data description has no fields; one with no invariant has no parts.
+ A data description has no fields; one with no invariant has no sections.
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- - citation: the record cited, then each section of it the edge means, then, where one part of the citing record holds the edge, "from" and that part's key. Without sections it means the whole record; without "from" the whole citing record holds it.
+ - citation: the record cited, then each section of it the edge means, then, where one section of the citing record holds the edge, "from" and that section's key. Without sections it means the whole record; without "from" the whole citing record holds it.
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- - text: the record in its category's form, each citation in it one of its edges, written as [[IO-68]] gives it. A use case's fields and parts are read from it as [[IO-53]] gives, a business rule's parts as [[IO-50]] gives, an architectural decision's as [[IO-51]] gives, a data description's as [[IO-69]] gives; a record of any other category has no fields and no parts. It has no default.
+ - text: the record in its category's form, each citation in it one of its edges, written as [[IO-68]] gives it. A use case's fields and sections are read from it as [[IO-53]] gives, a business rule's parts as [[IO-50]] gives, an architectural decision's as [[IO-51]] gives, a data description's as [[IO-69]] gives; a record of any other category has no fields and no parts. It has no default.
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- - text: the record in its category's form, each citation in it one of its edges, written as [[IO-68]] gives it. A use case's fields and sections are read from it as [[IO-53]] gives, a business rule's parts as [[IO-50]] gives, an architectural decision's as [[IO-51]] gives, a data description's as [[IO-69]] gives; a record of any other category has no fields and no parts. It has no default.
+ - text: the record in its category's form, each citation in it one of its edges, written as [[IO-68]] gives it. A use case's fields and sections are read from it as [[IO-53]] gives, a business rule's sections as [[IO-50]] gives, an architectural decision's as [[IO-51]] gives, a data description's as [[IO-69]] gives; a record of any other category has no fields and no parts. It has no default.
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- - sends the text as the file holds it, blocks and all, with the fields and parts it reads out of it;
+ - sends the text as the file holds it, blocks and all, with the fields and sections it reads out of it;
```

### Ruling 10b: the Lean field, the grammar's rule and the sections left say "section" (2026-12-07) (8)

`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- | imports (description : Handle ⊕ Identifier) (sections : List String) (part : Option String)
+ | imports (description : Handle ⊕ Identifier) (sections : List String) (fromSection : Option String)
```
`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- | calls (useCase : Handle ⊕ Identifier) (sections : List String) (part : Option String)
+ | calls (useCase : Handle ⊕ Identifier) (sections : List String) (fromSection : Option String)
```
`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- | uses (term : Handle ⊕ Identifier) (sections : List String) (part : Option String)
+ | uses (term : Handle ⊕ Identifier) (sections : List String) (fromSection : Option String)
```
`DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`
```
- | cites (record : Handle ⊕ Identifier) (sections : List String) (part : Option String)
+ | cites (record : Handle ⊕ Identifier) (sections : List String) (fromSection : Option String)
```
`IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
```
- - cites: each of the record's edges, [[DD-29]], but a supersession: to, the record the edge names; rel, the edge's kind, absent CITES; sections, each section the edge means, without its §, absent none, for the whole record; from, the key of the record's own part that holds the edge, absent, the whole record. A BELONGS_TO edge has no sections and no from. Absent, the record has no such edge.
+ - cites: each of the record's edges, [[DD-29]], but a supersession: to, the record the edge names; rel, the edge's kind, absent CITES; sections, each section the edge means, without its §, absent none, for the whole record; from, the key of the record's own section the edge goes from, absent, the whole record. A BELONGS_TO edge has no sections and no from. Absent, the record has no such edge.
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- citation     = name [SP section *(", " section)] [SP "from" SP part-key]
+ citation     = name [SP section *(", " section)] [SP "from" SP section-key]
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- part-key     = 1*VCHAR
+ section-key  = 1*VCHAR
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- - text: the record in its category's form, each citation in it one of its edges, written as [[IO-68]] gives it. A use case's fields and sections are read from it as [[IO-53]] gives, a business rule's sections as [[IO-50]] gives, an architectural decision's as [[IO-51]] gives, a data description's as [[IO-69]] gives; a record of any other category has no fields and no parts. It has no default.
+ - text: the record in its category's form, each citation in it one of its edges, written as [[IO-68]] gives it. A use case's fields and sections are read from it as [[IO-53]] gives, a business rule's sections as [[IO-50]] gives, an architectural decision's as [[IO-51]] gives, a data description's as [[IO-69]] gives; a record of any other category has no fields and no sections. It has no default.
```

### Ruling 10c: the JSON members say "sections" and "section" (2026-12-07) (6)

`IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`
```
- "rows": [{"record": "?renew", "part": "3", "rel": "CITES", "cited": "EX-12", "status": "Superseded", "version": "2026-11-30T09:12:00.000000000Z", "reason": null, "successors": ["EX-15"], "proposal": null}]}]}
+ "rows": [{"record": "?renew", "section": "3", "rel": "CITES", "cited": "EX-12", "status": "Superseded", "version": "2026-11-30T09:12:00.000000000Z", "reason": null, "successors": ["EX-15"], "proposal": null}]}]}
```
`IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
```
- "parts": [..., {"kind": "Step", "key": "3a1", "text": "The library refuses the renewal."}],
+ "sections": [..., {"kind": "Step", "key": "3a1", "text": "The library refuses the renewal."}],
```
`IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
```
- "fields": {}, "parts": [],
+ "fields": {}, "sections": [],
```
`IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
```
- "parts": [{"kind": string, "key": string, "text": string, "stakeholder": string}, ...],
+ "sections": [{"kind": string, "key": string, "text": string, "stakeholder": string}, ...],
```
`IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
```
- - fields and parts: what recs-db reads out of the text by the record's category, as [[IO-70]] gives; a section with its kind (Interest, Step, Extension, Variation, Example, Section or Violation), its key, its text, and an interest's stakeholder. They are no part of the proposal: the text holds them. Absent, none.
+ - fields and sections: what recs-db reads out of the text by the record's category, as [[IO-70]] gives; a section with its kind (Interest, Step, Extension, Variation, Example, Section or Violation), its key, its text, and an interest's stakeholder. They are no part of the proposal: the text holds them. Absent, none.
```
`IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`
```
- ?renew supersedes EX-3; its step 3a1 cites examples 1 and 3 of EX-12, the first edge's rel being CITES by default, and the use case as a whole uses EX-7. The edge by which step 2 of EX-5 cites step 4 of EX-3 moves to step 5 of ?renew. With no retires and no dry_run, it retires nothing and the service writes it. The rest of its text, fields and parts is left out here.
+ ?renew supersedes EX-3; its step 3a1 cites examples 1 and 3 of EX-12, the first edge's rel being CITES by default, and the use case as a whole uses EX-7. The edge by which step 2 of EX-5 cites step 4 of EX-3 moves to step 5 of ?renew. With no retires and no dry_run, it retires nothing and the service writes it. The rest of its text, fields and sections is left out here.
```

### Ruling 4: unsaid-terms.md, REWORD and BRACKET AS IS (10)

`ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`
```
- A refused change draws no number, and an abandoned record keeps its number,
+ A refused [[UL-39][change]] draws no number, and an abandoned record keeps its number,
```
`ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`
```
- proposal, and one for the direct retirement, at their original versions and
+ proposal, and one for the record [[UL-20][retired]] directly, at their original versions and
```
`ADR-87: Each term and each bounded context is a record of its own`
```
- record is a new record that supersedes it, as [[ADR-85 §Decision]] gives, and a term without an identifier
+ record is a [[UL-7][successor]] of it, as [[ADR-85 §Decision]] gives, and a term without an identifier
```
`BR-47: A proposal is accepted or abandoned once`
```
- Then the recs files refuse, naming the change that accepted it, as [[UI-17]] gives
+ Then the recs files refuse, naming the [[UL-39][change]] that accepted it, as [[UI-17]] gives
```
`DD-34: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`
```
- /-- The handle of the record of the proposal that the edge moves to. -/
+ /-- The handle of the successor that the edge moves to. -/
```
`DD-35: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`
```
- /-- Each record the proposal would retire, in the order it was written. -/
+ /-- Each retirement of the proposal, in the order it was written. -/
```
`IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`
```
- - retired: each record the proposal retires, by its record name, in identifier order, with the reason.
+ - retired: each [[UL-43][retirement]] of the proposal: the record it retires, by its record name, in identifier order, with the reason.
```
`IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`
```
- One type, Retirement, built from the data description drafted as ?identifier, which the line before the block cites as the record's one IMPORTS edge; one Violation, key v1, "The reason is not empty.", cited as §v1.
+ One type, Retirement, built from the data description whose [[UL-44][handle]] is ?identifier, which the line before the block cites as the record's one IMPORTS edge; one Violation, key v1, "The reason is not empty.", cited as §v1.
```
`UI-15: The reply that tells the record keeper a record no longer stands`
```
- The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
+ The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
```
`UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`
```
- The reply names the proposal by its name, says which of the two it is, and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
+ The reply names the proposal by its name, says whether it is [[UL-36][accepted]] or [[UL-37][abandoned]], and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
```

### Ruling 4, 6: unsaid-terms.md, and the system for the recs files (1)

`UC-77: Abandon a proposal`
```
- 2. The recs files mark the proposal and every record it proposes Abandoned.
+ 2. The system marks the proposal [[UL-37][Abandoned]], and every record it proposes [[UL-33][Abandoned]].
```

### Ruling 4, 9: unsaid-terms.md, and the term for its synonym (2)

`ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`
```
- service knows the next number, so a draft cannot know its records' numbers:
+ service knows the next number, so a [[UL-40][proposal]] cannot know its records' numbers:
```
`ADR-87: Each term and each bounded context is a record of its own`
```
- context as a record of its own kind, prefix BC, and link each term to its
+ context as a record of its own [[UL-3][category]], prefix BC, and link each term to its
```

### Ruling 5: UI-15 says the proposal (3)

`UI-15: The reply that tells the record keeper a record no longer stands`
```
- The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
+ The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change makes a [[UL-40][proposal]], then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
```
`UI-15: The reply that tells the record keeper a record no longer stands`
```
- The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change makes a [[UL-40][proposal]], then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'
+ The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change makes a [[UL-40][proposal]], then say 'The records are as they were.' Where the proposal is open, then say 'Your change is left as it was proposed.'
```
`UI-15: The reply that tells the record keeper a record no longer stands`
```
- Example, where the change was being proposed:
+ Example, where the change makes a proposal:
```

### Ruling 6: a use case's steps say "the system" (11)

`UC-74: Find what a proposal changes`
```
- 1. Leaving out each edge from a record to a record it supersedes, the recs files give the agent each record that has an edge to a record the proposal supersedes or retires, and each record that has an edge to those.
+ 1. Leaving out each edge from a record to a record it supersedes, the system gives the agent each record that has an edge to a record the proposal supersedes or retires, and each record that has an edge to those.
```
`UC-74: Find what a proposal changes`
```
- 2. The recs files give the agent a list of standing records found to be related to the proposal.
+ 2. The system gives the agent a list of standing records found to be related to the proposal.
```
`UC-76: Draft a record in its category's form`
```
- 1. The recs files give the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-69]] gives.
+ 1. The system gives the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-69]] gives.
```
`UC-76: Draft a record in its category's form`
```
- var 2b. The recs files compile the Lean, or the record keeper compiles it on their side, the agent helping.
+ var 2b. The system compiles the Lean, or the record keeper compiles it on their side, the agent helping.
```
`UC-85: Revise a proposal`
```
- 4c. The revision removes a record from the proposal: the recs files mark that record Abandoned; the use case succeeds.
+ 4c. The revision removes a record from the proposal: the system marks that record Abandoned; the use case succeeds.
```
`UC-86: Agree to a proposal`
```
- 5. The recs files accept the proposal whole, as [[ADR-75 §Decision]] gives.
+ 5. The system accepts the proposal whole, as [[ADR-75 §Decision]] gives.
```
`UC-86: Agree to a proposal`
```
- 6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.
+ 6. The system gives the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.
```
`UC-86: Agree to a proposal`
```
- 5a1. The recs files refuse the acceptance; back to 4.
+ 5a1. The system refuses the acceptance; back to 4.
```
`UC-86: Agree to a proposal`
```
- 5c1. The recs files refuse the acceptance.
+ 5c1. The system refuses the acceptance.
```
`UC-87: Send a proposal`
```
- 2. The recs files make the proposal, or revise it.
+ 2. The system makes the proposal, or revises it.
```
`UC-87: Send a proposal`
```
- 2a1. The recs files refuse the proposal.
+ 2a1. The system refuses the proposal.
```

### Ruling 6b: every other record says "the system" for the recs files (2026-12-07) (52)

`ADR-8: The recs files live apart from any project that uses them`
```
- We will keep the recs files in a repository of their own, and keep each
+ We will keep the system in a repository of its own, and keep each
```
`ADR-8: The recs files live apart from any project that uses them`, its title
```
- The recs files live apart from any project that uses them
+ The system lives apart from any project that uses it
```
`ADR-47: Store the graph of the records in a Relate database`
```
- The recs files have kept this graph in plain text: each record an org file,
+ The system has kept this graph in plain text: each record an org file,
```
`ADR-47: Store the graph of the records in a Relate database`
```
- at all. Every project that adopts the recs files keeps its records in a Relate
+ at all. Every project that adopts the system keeps its records in a Relate
```
`ADR-69: Ship the recs files as skills`
```
- What the recs files do could ship as written guidance the record keeper
+ What the system does could ship as written guidance the record keeper
```
`ADR-69: Ship the recs files as skills`
```
- We will ship what the recs files do as skills.
+ We will ship what the system does as skills.
```
`ADR-69: Ship the recs files as skills`
```
- their primary actor, the agent for the work the skills instruct, and the
recs files for what the write rules enforce and the reads they answer. We
+ their primary actor, the agent for the work the skills instruct, and the system for what the write rules enforce and the reads they answer. We
```
`ADR-69: Ship the recs files as skills`, its title
```
- Ship the recs files as skills
+ Ship the system as skills
```
`ADR-72: Manage concurrent access to the records through a service we ship`
```
- We will put a service, shipped with the recs files, in front of the writing
+ We will put a service, shipped with the system, in front of the writing
```
`ADR-72: Manage concurrent access to the records through a service we ship`
```
- adopts the recs files runs the service.
+ adopts the system runs the service.
```
`BR-46: A proposed record belongs to one proposal`
```
- Then the recs files refuse the revision, naming Mara's proposal, as [[UI-25]] gives
+ Then the system refuses the revision, naming Mara's proposal, as [[UI-25]] gives
```
`BR-47: A proposal is accepted or abandoned once`
```
- Then the recs files refuse the revision, as [[UI-25]] gives
+ Then the system refuses the revision, as [[UI-25]] gives
```
`BR-47: A proposal is accepted or abandoned once`
```
- Then the recs files refuse, naming the change that abandoned it, as [[UI-17]] gives
+ Then the system refuses, naming the change that abandoned it, as [[UI-17]] gives
```
`BR-47: A proposal is accepted or abandoned once`
```
- Then the recs files refuse, naming the [[UL-39][change]] that accepted it, as [[UI-17]] gives
+ Then the system refuses, naming the [[UL-39][change]] that accepted it, as [[UI-17]] gives
```
`BR-48: A proposal's records rest only on standing records and on one another`
```
- Then the recs files refuse the proposal, naming Ola's proposal, as [[UI-25]] gives
+ Then the system refuses the proposal, naming Ola's proposal, as [[UI-25]] gives
```
`BR-48: A proposal's records rest only on standing records and on one another`
```
- Then the recs files refuse to accept it, naming the citation at step 3 and the reason the rule was retired
+ Then the system refuses to accept it, naming the citation at step 3 and the reason the rule was retired
```
`BR-48: A proposal's records rest only on standing records and on one another`
```
- Then the recs files refuse to accept it, naming the use of "Proposal" at step 2 and Ola's successor
+ Then the system refuses to accept it, naming the use of "Proposal" at step 2 and Ola's successor
```
`BR-48: A proposal's records rest only on standing records and on one another`
```
- Then the recs files refuse to accept it, naming the citation at step 3 and "Only accepted records count in a decision"
+ Then the system refuses to accept it, naming the citation at step 3 and "Only accepted records count in a decision"
```
`BR-48: A proposal's records rest only on standing records and on one another`
```
- Then the recs files refuse the proposal, naming "Only accepted records count in a decision", as [[UI-25]] gives
+ Then the system refuses the proposal, naming "Only accepted records count in a decision", as [[UI-25]] gives
```
`BR-48: A proposal's records rest only on standing records and on one another`
```
- Then the recs files refuse the proposal, naming Ola's proposal, as [[UI-25]] gives
+ Then the system refuses the proposal, naming Ola's proposal, as [[UI-25]] gives
```
`BR-48: A proposal's records rest only on standing records and on one another`
```
- Then the recs files propose it
+ Then the system proposes it
```
`BR-49: A successor replaces only a standing record`
```
- Then the recs files refuse to accept it, naming Mara's retirement and its reason, as [[UI-15]] gives
+ Then the system refuses to accept it, naming Mara's retirement and its reason, as [[UI-15]] gives
```
`BR-49: A successor replaces only a standing record`
```
- Then the recs files refuse the proposal, as [[UI-25]] gives
+ Then the system refuses the proposal, as [[UI-25]] gives
```
`BR-49: A successor replaces only a standing record`
```
- Then the recs files refuse to accept it, naming Mara's successor, as [[UI-15]] gives
+ Then the system refuses to accept it, naming Mara's successor, as [[UI-15]] gives
```
`BR-49: A successor replaces only a standing record`
```
- Then the recs files refuse the proposal, naming Mara's successor, as [[UI-15]] gives
+ Then the system refuses the proposal, naming Mara's successor, as [[UI-15]] gives
```
`BR-50: No citation joins a missing record or section`
```
- Then the recs files refuse the proposal, naming step 7, as [[UI-25]] gives
+ Then the system refuses the proposal, naming step 7, as [[UI-25]] gives
```
`BR-50: No citation joins a missing record or section`
```
- Then the recs files refuse the proposal, naming BR-20261202-zz9q, as [[UI-25]] gives
+ Then the system refuses the proposal, naming BR-20261202-zz9q, as [[UI-25]] gives
```
`BR-50: No citation joins a missing record or section`
```
- Then the recs files refuse the proposal, naming step 7, as [[UI-25]] gives
+ Then the system refuses the proposal, naming step 7, as [[UI-25]] gives
```
`BR-50: No citation joins a missing record or section`
```
- Then the recs files propose it
+ Then the system proposes it
```
`BR-51: Only a proposed or an accepted record changes status`
```
- Then the recs files refuse the move, as [[UI-25]] gives
+ Then the system refuses the move, as [[UI-25]] gives
```
`BR-51: Only a proposed or an accepted record changes status`
```
- Then the recs files refuse the move, as [[UI-25]] gives
+ Then the system refuses the move, as [[UI-25]] gives
```
`BR-52: A proposal retires only a standing record`
```
- Then the recs files refuse the proposal, as [[UI-25]] gives
+ Then the system refuses the proposal, as [[UI-25]] gives
```
`BR-52: A proposal retires only a standing record`
```
- Then the recs files refuse to accept it, naming Mara's successor, as [[UI-15]] gives
+ Then the system refuses to accept it, naming Mara's successor, as [[UI-15]] gives
```
`BR-52: A proposal retires only a standing record`
```
- Then the recs files refuse to accept it, naming Mara's retirement, as [[UI-15]] gives
+ Then the system refuses to accept it, naming Mara's retirement, as [[UI-15]] gives
```
`BR-53: A term belongs to one bounded context`
```
- Then the recs files refuse the revision, naming "Quote", as [[UI-25]] gives
+ Then the system refuses the revision, naming "Quote", as [[UI-25]] gives
```
`BR-53: A term belongs to one bounded context`
```
- Then the recs files refuse the proposal, naming "Quote", as [[UI-25]] gives
+ Then the system refuses the proposal, naming "Quote", as [[UI-25]] gives
```
`BR-53: A term belongs to one bounded context`
```
- Then the recs files refuse the proposal, naming "Quote", as [[UI-25]] gives
+ Then the system refuses the proposal, naming "Quote", as [[UI-25]] gives
```
`BR-53: A term belongs to one bounded context`
```
- Then the recs files make the proposal, and the two terms "Quote" each belong to their own bounded context
+ Then the system makes the proposal, and the two terms "Quote" each belong to their own bounded context
```
`BR-53: A term belongs to one bounded context`
```
- Then the recs files make the proposal, and "Quote" belongs to "Sales"
+ Then the system makes the proposal, and "Quote" belongs to "Sales"
```
`BR-54: One status change per record per record change`
```
- Then the recs files refuse the record change, as [[UI-25]] gives
+ Then the system refuses the record change, as [[UI-25]] gives
```
`BR-56: A proposal has a title`
```
- Then the recs files refuse the proposal, as [[UI-25]] gives
+ Then the system refuses the proposal, as [[UI-25]] gives
```
`BR-56: A proposal has a title`
```
- Then the recs files make the proposal, and its name carries "Stop serving the records over HTTP"
+ Then the system makes the proposal, and its name carries "Stop serving the records over HTTP"
```
`BR-57: A proposal moves each edge of a standing record to a record it supersedes`
```
- Then the recs files refuse to accept it, naming "Pay a fine", the edge at its step 3, and "Renew a loan", as [[UI-25]] gives
+ Then the system refuses to accept it, naming "Pay a fine", the edge at its step 3, and "Renew a loan", as [[UI-25]] gives
```
`BR-57: A proposal moves each edge of a standing record to a record it supersedes`
```
- Then the recs files refuse to accept it, naming "Return a book", the edge at its step 2, and "Renew a loan", as [[UI-25]] gives
+ Then the system refuses to accept it, naming "Return a book", the edge at its step 2, and "Renew a loan", as [[UI-25]] gives
```
`BR-59: A proposed record's text cites in double brackets only records it has an edge to`
```
- Then the recs files refuse the revision, naming "Expiry date" and "Loan period", as [[UI-25]] gives
+ Then the system refuses the revision, naming "Expiry date" and "Loan period", as [[UI-25]] gives
```
`BR-59: A proposed record's text cites in double brackets only records it has an edge to`
```
- Then the recs files refuse the proposal, naming "Expiry date" and "Quote" by their handles, as [[UI-25]] gives
+ Then the system refuses the proposal, naming "Expiry date" and "Quote" by their handles, as [[UI-25]] gives
```
`BR-59: A proposed record's text cites in double brackets only records it has an edge to`
```
- Then the recs files refuse the proposal, naming "Expiry date" and "Quote", as [[UI-25]] gives
+ Then the system refuses the proposal, naming "Expiry date" and "Quote", as [[UI-25]] gives
```
`BR-59: A proposed record's text cites in double brackets only records it has an edge to`
```
- Then the recs files propose it
+ Then the system proposes it
```
`BR-59: A proposed record's text cites in double brackets only records it has an edge to`
```
- Then the recs files propose it
+ Then the system proposes it
```
`BR-59: A proposed record's text cites in double brackets only records it has an edge to`
```
- Then the recs files propose it
+ Then the system proposes it
```
`IO-50: A business rule's text opens with its rule and numbers its examples`
```
- Then the recs files refuse the proposal, naming "Quote"
+ Then the system refuses the proposal, naming "Quote"
```
`UL-41: Agent`
```
- The LLM agent that the record keeper runs and the recs files instruct, which drafts record changes and sends them at the record keeper's direction.
+ The LLM agent that the record keeper runs and the system instructs, which drafts record changes and sends them at the record keeper's direction.
```

### Ruling 9: a record says "category", never "kind" (4)

`ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`, its title
```
- Number each kind of record, and proposals, from a sequence of its own that the service draws
+ Number each category of record, and proposals, from a sequence of its own that the service draws
```
`ADR-87: Each term and each bounded context is a record of its own`
```
- property on each term, naming it; or a record of its own kind, to which each
+ property on each term, naming it; or a record of its own [[UL-3][category]], to which each
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`, its title
```
- A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text
+ A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text
```
`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
```
- recs-db refuses the file, pointing at the line of :KIND: F: a feature is no longer drafted, and what it would say goes into records of other kinds.
+ recs-db refuses the file, pointing at the line of :KIND: F: a feature is no longer drafted, and what it would say goes into records of other categories.
```

Not reworded, read as not a synonym: UL-3 "The kind a record is" and DD-5 (they define Category); ADR-80 "kind of record change", ADR-9, IO-66, IO-67, UI-30 (an edge's kind, a JSON member); ADR-69 "draft" (the agent drafts). "Part" kept where it is not a record's section: UL-26's definition, IO-13, IO-46, IO-61, IO-66, IO-68, IO-70 "Each part of a record:" (parts of a name, a file, an edge), ADR-11, ADR-78, ADR-86, UC-82 3a/3a1, UI-30, UL-25, the Lean field `part` and the grammar's `part-key`.

## Retired: `UL-31: Recs files`

Reason: "Recs files is the name of the system the records describe, not a term." Each use case's Scope keeps "The recs files", with no bracket and no edge. No standing record outside the proposal holds an edge to it (0).

## Edges dropped

- `ADR-69: Ship the recs files as skills` from Decision to `UL-31: Recs files`: ruling 6: Recs files is retired
- `ADR-69: Ship the recs files as skills` from Consequences to `UL-31: Recs files`: ruling 6: Recs files is retired
- `ADR-80: Send each record change as its smallest unique representation` from Consequences to `UL-31: Recs files`: ruling 6: Recs files is retired
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Decision to `UL-31: Recs files`: ruling 6: Recs files is retired
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from the whole record to `UL-43: Retirement`: ruling 4: rewording ADR-83 §Decision as unsaid-terms.md gives leaves no retirement: the record retired directly is no retirement a proposal holds
- `BR-56: A proposal has a title` from the whole record to `UL-25: Identifier`: ruling 4: unsaid-terms.md, DROP
- `DD-35: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves` from the whole record to `UL-7: Successor`: ruling 4: unsaid-terms.md, DROP
- `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` from the whole record to `UL-10: Standing record`: ruling 4: unsaid-terms.md, DROP
- `UC-48: Change the standing records` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-74: Find what a proposal changes` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-76: Draft a record in its category's form` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-77: Abandon a proposal` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-78: Review a proposal` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-79: Create a proposal` from 6 to `UL-17: Proposed`: ruling 4: unsaid-terms.md, DROP
- `UC-79: Create a proposal` from 5 to `UL-35: Invalidated sentence`: ruling 4: unsaid-terms.md, DROP
- `UC-79: Create a proposal` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-80: Validate a proposal against the standing records` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-81: Retire an accepted record` from 1 to `UL-1: Record`: ruling 4: unsaid-terms.md, DROP
- `UC-81: Retire an accepted record` from 5 to `UL-17: Proposed`: ruling 4: unsaid-terms.md, DROP
- `UC-81: Retire an accepted record` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-82: Supersede an accepted record` from 5 to `UL-17: Proposed`: ruling 4: unsaid-terms.md, DROP
- `UC-82: Supersede an accepted record` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-85: Revise a proposal` from 3 to `UL-35: Invalidated sentence`: ruling 4: unsaid-terms.md, DROP
- `UC-85: Revise a proposal` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-86: Agree to a proposal` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UC-87: Send a proposal` from 2b1 to `UL-1: Record`: ruling 4: unsaid-terms.md, DROP
- `UC-87: Send a proposal` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired
- `UI-29: The reply that lists the open proposals, each by its source record` from the whole record to `UL-27: Title`: ruling 4: unsaid-terms.md, DROP
- `UL-41: Agent` from the whole record to `UL-31: Recs files`: ruling 6: Recs files is retired

## Edges moved to the term the sentence means

- `ADR-80: Send each record change as its smallest unique representation` from Context: `UL-20: Retired` → `UL-43: Retirement`
- `ADR-80: Send each record change as its smallest unique representation` from Consequences: `UL-20: Retired` → `UL-43: Retirement`
- `UC-48: Change the standing records` from 2b1a: `UL-33: Abandoned` → `UL-37: Abandoned`
- `UC-48: Change the standing records` from 2a: `UL-33: Abandoned` → `UL-37: Abandoned`
- `UC-86: Agree to a proposal` from 5: `UL-22: Accepted` → `UL-36: Accepted`
- `UC-86: Agree to a proposal` from 4a2: `UL-22: Accepted` → `UL-36: Accepted`

## Edges added for a rewording's term

- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Context to `UL-26: Section`
- `ADR-87: Each term and each bounded context is a record of its own` from Context to `UL-3: Category`
- `IO-32: A block is read whole, from its begin line to its end line` from the whole record to `UL-26: Section`
- `IO-50: A business rule's text opens with its rule and numbers its examples` from the whole record to `UL-26: Section`
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines` from the whole record to `UL-26: Section`

## Edges added for a verb (ruling 7)

- `ADR-4: A plan keeps the citations it was written with` from Context to `UL-10: Standing record`, "standing": A plan is the work as planned against the records standing when it was
- `ADR-4: A plan keeps the citations it was written with` from Consequences to `UL-48: Citation`, "cite": followed. A plan may cite a withdrawn record or use a word since renamed;
- `ADR-8: The recs files live apart from any project that uses them` from Consequences to `UL-48: Citation`, "cite": vocabulary. The skills cite no project's records, this repository's
- `ADR-10: Keep the order of the skills in a skill flow beside them` from Decision to `UL-48: Citation`, "cites": load, a hand off or a delegate, and cites the user workflow step or
- `ADR-47: Store the graph of the records in a Relate database` from Context to `UL-19: Superseded`, "supersedes": supersedes one or more records. The records and their citations form a graph.
- `ADR-47: Store the graph of the records in a Relate database` from Decision to `UL-19: Superseded`, "supersedes": supersedes.
- `ADR-47: Store the graph of the records in a Relate database` from Consequences to `UL-48: Citation`, "cites": What cites a record, or a section of it, is found by following edges, to as
- `ADR-47: Store the graph of the records in a Relate database` from Consequences to `UL-19: Superseded`, "supersedes": A record's status and the records it supersedes are a property and edges,
- `ADR-65: Keep the history of the records as the time each record was written and a node for each status change` from Context to `UL-48: Citation`, "cites": status, and where its edges point, with its text where it cites them, are
- `ADR-66: Keep a node for each move of an edge, with what the edge named before and the text it rewrote` from Context to `UL-19: Superseded`, "supersedes": When a proposal that supersedes a record is accepted, each edge of a
- `ADR-66: Keep a node for each move of an edge, with what the edge named before and the text it rewrote` from Context to `UL-48: Citation`, "cites": is rewritten where it cites the edge, in place, as
- `ADR-66: Keep a node for each move of an edge, with what the edge named before and the text it rewrote` from Decision to `UL-48: Citation`, "cites": that was rewritten where the record cites the edge, and the time of the
- `ADR-69: Ship the recs files as skills` from Context to `UL-10: Standing record`, "stands": each before it stands, and may reword a draft, ask a question back, or
- `ADR-72: Manage concurrent access to the records through a service we ship` from Context to `UL-17: Proposed`, "propose": of the records, as [[ADR-47 §Decision]] gives, and propose record changes to it at the same time, and a record
- `ADR-72: Manage concurrent access to the records through a service we ship` from Consequences to `UL-10: Standing record`, "stand": retries. A record change is checked against the records as they stand when the
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` from Decision to `UL-17: Proposed`, "proposes": proposes and an edge, carrying the reason, to each accepted record it would
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` from Decision to `UL-20: Retired`, "retire": retire, and agree to it or abandon it whole, under one version.
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` from Decision to `UL-33: Abandoned`, "abandon": retire, and agree to it or abandon it whole, under one version.
- `ADR-81: Move each edge that says what a record rests on to the successor of the record it names, in place` from Decision to `UL-36: Accepted`, "accepts": it cites that edge, in place, at the version that accepts the proposal. That version records where
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Context to `UL-19: Superseded`, "supersedes": record's text held the record name it was written with. Every change to what an accepted record says supersedes it, as [[ADR-85 §Decision]] gives, and every version comes through the clock node, as [[ADR-71 §Decision]] gives.
- `ADR-84: Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through` from Context to `UL-48: Citation`, "cites": seconds for a proposal of one record that cites fifty, since Relate walks
- `ADR-84: Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through` from Consequences to `UL-48: Citation`, "cites": it cites. A chain of twelve edges or more that leads back to the record it
- `ADR-85: Every change to what an accepted record says supersedes it` from Decision to `UL-19: Superseded`, "supersedes": its wording included, as a new record that supersedes it, and never edit
- `ADR-85: Every change to what an accepted record says supersedes it` from Consequences to `UL-48: Citation`, "cites": text cites them too, are the only things about it that change once it is
- `ADR-85: Every change to what an accepted record says supersedes it` from Consequences to `UL-19: Superseded`, "supersede": record, so one record change can supersede many records.
- `ADR-87: Each term and each bounded context is a record of its own` from Consequences to `UL-19: Superseded`, "supersedes": A redefinition supersedes the term's record like any other record, with no
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-17: Proposed`, "proposes": When Ola proposes the term "Abandoned" for a proposed record that is not accepted
- `BR-27: A record has edges only to its own category and the categories its category points to` from the whole record to `UL-10: Standing record`, "stand": Given the use case "Renew a loan" and the user interface "The renewal screen" stand
- `BR-27: A record has edges only to its own category and the categories its category points to` from the whole record to `UL-17: Proposed`, "proposes": When Ola proposes a successor of "Renew a loan" whose step 3 cites "The renewal screen"
- `BR-28: No chain of edges leads back to the record it starts from` from the whole record to `UL-17: Proposed`, "proposes": When Ola proposes a successor of "The date format" that cites "The loan export"
- `BR-47: A proposal is accepted or abandoned once` from the whole record to `UL-33: Abandoned`, "abandons": When Mara abandons it
- `BR-48: A proposal's records rest only on standing records and on one another` from the whole record to `UL-17: Proposed`, "proposes": When Mara proposes a use case whose step 3 cites it
- `BR-48: A proposal's records rest only on standing records and on one another` from the whole record to `UL-36: Accepted`, "accept": Then the system refuses to accept it, naming the citation at step 3 and "Only accepted records count in a decision"
- `BR-49: A successor replaces only a standing record` from the whole record to `UL-36: Accepted`, "accept": Then the system refuses to accept it, naming Mara's successor, as [[UI-15]] gives
- `BR-50: No citation joins a missing record or section` from the whole record to `UL-17: Proposed`, "proposes": When Ola proposes a UI record that cites its step 5
- `BR-52: A proposal retires only a standing record` from the whole record to `UL-36: Accepted`, "accept": Then the system refuses to accept it, naming Mara's retirement, as [[UI-15]] gives
- `BR-53: A term belongs to one bounded context` from the whole record to `UL-17: Proposed`, "proposes": 1. The one where Ola proposes a term in one bounded context
- `BR-53: A term belongs to one bounded context` from the whole record to `UL-10: Standing record`, "stands": Given the bounded context "Sales" stands
- `BR-55: A record a revision removes from its proposal is abandoned` from the whole record to `UL-20: Retired`, "retire": Given Ola's open proposal would retire "Serve the records service over HTTP"
- `BR-56: A proposal has a title` from the whole record to `UL-17: Proposed`, "proposes": 1. The one where Ola proposes with a title
- `BR-57: A proposal moves each edge of a standing record to a record it supersedes` from the whole record to `UL-48: Citation`, "cites": Given step 2 of the use case "Return a book" cites step 4 of "Renew a loan"
- `BR-59: A proposed record's text cites in double brackets only records it has an edge to` from the whole record to `UL-17: Proposed`, "proposes": Rule: A proposal is made, or revised, only while the text of each record it proposes cites in double brackets, outside a block, only records that record has an edge to.
- `BR-59: A proposed record's text cites in double brackets only records it has an edge to` from the whole record to `UL-48: Citation`, "cites": Rule: A proposal is made, or revised, only while the text of each record it proposes cites in double brackets, outside a block, only records that record has an edge to.
- `IO-13: A record is named in a file by its handle or its identifier` from the whole record to `UL-17: Proposed`, "proposes": - handle: names a record the file proposes, until the service draws its identifier.
- `IO-32: A block is read whole, from its begin line to its end line` from the whole record to `UL-48: Citation`, "cites": VCHAR, here and in each grammar that cites this record, is any character but a line break and a space. Block names are read in any case, as org reads them: =#+BEGIN_SRC= is =#+begin_src=.
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` from the whole record to `UL-17: Proposed`, "proposes": - entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it, each edge it cites shown as [[IO-68]] gives.
- `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` from the whole record to `UL-20: Retired`, "retire": The proposal would retire EX-4, which another change retired under that version, for that reason; nothing was written.
- `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` from the whole record to `UL-48: Citation`, "cite": The use case drafted as ?renew would cite, at its step 3, EX-12, which another change superseded by EX-15 under that version; the row names the use case by its handle, and recs-db points at its heading in the proposal file, as [[IO-66]] gives; nothing was written.
- `IO-61: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` from the whole record to `UL-17: Proposed`, "proposes": TRF-9 now moves the edge by which step 2 of EX-5 cites step 4 of EX-3 to step 6 of EX-13, the record it proposes; its other moves of edges of EX-5, if any, are gone.
- `IO-66: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves` from the whole record to `UL-17: Proposed`, "proposes": - record: each record the proposal proposes, headed by its handle.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` from the whole record to `UL-20: Retired`, "retires": - source: the proposal's source record: the handle of one of its records, or the identifier of a record it retires. It has no default.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` from the whole record to `UL-48: Citation`, "cites": - moves: each edge of a standing record the proposal moves, [[DD-34]]: record, the identifier of the record that holds the edge; edge, the edge as it stands, its members as a record's cites gives them; successor, the handle of the record of the proposal the edge moves to; sections, each section of that record the edge moves to, without its §, absent none, for the whole record. Absent, none.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` from the whole record to `UL-19: Superseded`, "supersedes": - supersedes: the identifier each supersession edge names. Absent, none.
- `UC-48: Change the standing records` from i2 to `UL-10: Standing record`, "stand": - i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.
- `UC-74: Find what a proposal changes` from 8c1 to `UL-19: Superseded`, "supersedes": 8c1. The agent shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors.
- `UC-77: Abandon a proposal` from 2 to `UL-17: Proposed`, "proposes": 2. The system marks the proposal [[UL-37][Abandoned]], and every record it proposes [[UL-33][Abandoned]].
- `UC-78: Review a proposal` from i1 to `UL-10: Standing record`, "stand": - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UC-79: Create a proposal` from i1 to `UL-35: Invalidated sentence`, "invalidates": - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UC-79: Create a proposal` from 6a to `UL-19: Superseded`, "supersedes": 6a. The proposal is refused because a record it supersedes no longer stands: back to 3.
- `UC-80: Validate a proposal against the standing records` from 1 to `UL-19: Superseded`, "supersedes": 1. The agent validates that each record the proposal supersedes or retires still stands.
- `UC-80: Validate a proposal against the standing records` from 1a to `UL-19: Superseded`, "supersedes": 1a. A record the proposal supersedes or retires no longer stands:
- `UC-80: Validate a proposal against the standing records` from 1a1 to `UL-10: Standing record`, "standing": 1a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives.
- `UC-81: Retire an accepted record` from i1 to `UL-35: Invalidated sentence`, "invalidates": - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UC-81: Retire an accepted record` from 2a1 to `UL-10: Standing record`, "standing": 2a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives; the use case fails.
- `UC-82: Supersede an accepted record` from i1 to `UL-35: Invalidated sentence`, "invalidates": - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UC-82: Supersede an accepted record` from 2a1 to `UL-10: Standing record`, "standing": 2a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives; the use case fails.
- `UC-85: Revise a proposal` from 4a to `UL-19: Superseded`, "supersedes": 4a. The revision is refused because a record the proposal supersedes or retires no longer stands:
- `UC-86: Agree to a proposal` from i1 to `UL-10: Standing record`, "stand": - i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- `UC-86: Agree to a proposal` from i2 to `UL-10: Standing record`, "stand": - i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.
- `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` from the whole record to `UL-20: Retired`, "retires": Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names the record the proposal supersedes or retires and the record whose edge names it, each by its record name, and the edge by its kind. Say 'This proposal [supersedes or retires] [record name of the record it supersedes or retires], and holds no successor for [record name of the record whose edge names it], which [cites, uses, calls, imports or belongs to] it.', then 'Revise the proposal to add a successor that updates the edge.'
- `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` from the whole record to `UL-19: Superseded`, "supersedes": Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names the record the proposal supersedes or retires and the record whose edge names it, each by its record name, and the edge by its kind. Say 'This proposal [supersedes or retires] [record name of the record it supersedes or retires], and holds no successor for [record name of the record whose edge names it], which [cites, uses, calls, imports or belongs to] it.', then 'Revise the proposal to add a successor that updates the edge.'
- `UI-25: The reply that tells the record keeper why a write rule refused a change` from the whole record to `UL-17: Proposed`, "proposes": The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. It names a record the refused change proposes under a handle by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.
- `UI-29: The reply that lists the open proposals, each by its source record` from the whole record to `UL-17: Proposed`, "proposes": recs-db lists the open proposals, one to a line, in the order of their identifiers: the proposal's record name, the record name of its source record, and how many records it proposes and retires. Say '[record name of the proposal], for [record name of its source record] (proposes [number of records it proposes], retires [number of records it retires])'. Where no proposal is open, it says so. Say 'No open proposals.'
- `UI-29: The reply that lists the open proposals, each by its source record` from the whole record to `UL-20: Retired`, "retires": recs-db lists the open proposals, one to a line, in the order of their identifiers: the proposal's record name, the record name of its source record, and how many records it proposes and retires. Say '[record name of the proposal], for [record name of its source record] (proposes [number of records it proposes], retires [number of records it retires])'. Where no proposal is open, it says so. Say 'No open proposals.'
- `UL-23: Projection` from the whole record to `UL-10: Standing record`, "standing": The listing of every standing or proposed record in one category, in
- `UL-36: Accepted` from the whole record to `UL-17: Proposed`, "proposes": The status of a proposal the record keeper has agreed to, every record it proposes accepted with it.
- `UL-37: Abandoned` from the whole record to `UL-17: Proposed`, "proposes": The status of a proposal that was not agreed to, every record it proposes abandoned with it.
- `UL-44: Handle` from the whole record to `UL-17: Proposed`, "proposes": The name a proposal gives a record it proposes, until the record has an identifier.
- `UL-46: Edge` from the whole record to `UL-17: Proposed`, "proposes": What the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it names.
- `UL-47: Source record` from the whole record to `UL-17: Proposed`, "proposes": The one record, among those a proposal proposes or retires, whose change is the decision the proposal is made for.
- `UL-47: Source record` from the whole record to `UL-20: Retired`, "retires": The one record, among those a proposal proposes or retires, whose change is the decision the proposal is made for.

## Edges added for a noun

- `ADR-4: A plan keeps the citations it was written with` from Context to `UL-1: Record`, "records": A plan is the work as planned against the records standing when it was
- `ADR-4: A plan keeps the citations it was written with` from Context to `UL-13: Sweep`, "sweep": written. A sweep repoints the citations of a superseded record, removes
- `ADR-4: A plan keeps the citations it was written with` from Context to `UL-48: Citation`, "citations": written. A sweep repoints the citations of a superseded record, removes
- `ADR-4: A plan keeps the citations it was written with` from Context to `UL-19: Superseded`, "superseded": written. A sweep repoints the citations of a superseded record, removes
- `ADR-4: A plan keeps the citations it was written with` from Context to `UL-20: Retired`, "retired": those of a retired one, and replaces a renamed or redefined term.
- `ADR-4: A plan keeps the citations it was written with` from Context to `UL-15: Term`, "term": those of a retired one, and replaces a renamed or redefined term.
- `ADR-4: A plan keeps the citations it was written with` from Decision to `UL-48: Citation`, "citation": We will leave every word and every citation in a plan as written when a
- `ADR-4: A plan keeps the citations it was written with` from Decision to `UL-13: Sweep`, "sweep": sweep runs.
- `ADR-4: A plan keeps the citations it was written with` from Consequences to `UL-8: Withdrawn`, "withdrawn": followed. A plan may cite a withdrawn record or use a word since renamed;
- `ADR-4: A plan keeps the citations it was written with` from Consequences to `UL-1: Record`, "record": followed. A plan may cite a withdrawn record or use a word since renamed;
- `ADR-4: A plan keeps the citations it was written with` from Consequences to `UL-7: Successor`, "successor": its reader follows the withdrawn record's status to its successor. Every
- `ADR-4: A plan keeps the citations it was written with` from Consequences to `UL-13: Sweep`, "sweep": sweep skips plans.
- `ADR-7: The agent speaks in the ubiquitous language` from Context to `UL-6: Record keeper`, "record keeper": The record keeper and the system meet through the agent. A word the agent
- `ADR-7: The agent speaks in the ubiquitous language` from Context to `UL-41: Agent`, "agent": The record keeper and the system meet through the agent. A word the agent
- `ADR-7: The agent speaks in the ubiquitous language` from Context to `UL-1: Record`, "record": and no record defines.
- `ADR-7: The agent speaks in the ubiquitous language` from Decision to `UL-41: Agent`, "agent": We will have the skills tell the agent to speak in the ubiquitous
- `ADR-7: The agent speaks in the ubiquitous language` from Decision to `UL-6: Record keeper`, "record keeper": language: in what it says to the record keeper, in what it writes into
- `ADR-7: The agent speaks in the ubiquitous language` from Decision to `UL-1: Record`, "records": records, and in the names it gives in the system.
- `ADR-7: The agent speaks in the ubiquitous language` from Consequences to `UL-6: Record keeper`, "record keeper": the record keeper and the system, through the agent. A word the agent
- `ADR-7: The agent speaks in the ubiquitous language` from Consequences to `UL-41: Agent`, "agent": the record keeper and the system, through the agent. A word the agent
- `ADR-8: The recs files live apart from any project that uses them` from Context to `UL-1: Record`, "records": Each project that adopts them has its own records, its own words and its
- `ADR-8: The recs files live apart from any project that uses them` from Consequences to `UL-1: Record`, "records": vocabulary. The skills cite no project's records, this repository's
- `ADR-10: Keep the order of the skills in a skill flow beside them` from Consequences to `UL-1: Record`, "records": records on disk. Orchestrators read the order from the skill flow.
- `ADR-11: The code realization skills are a prototype adapted from superpowers` from Context to `UL-1: Record`, "records": Realizing a project's records in code needed a flow from brainstorming to a
- `ADR-11: The code realization skills are a prototype adapted from superpowers` from Context to `UL-18: Realization`, "realization": checked realization before the records said how that flow should go.
- `ADR-11: The code realization skills are a prototype adapted from superpowers` from Decision to `UL-1: Record`, "records": We will realize records in code with skills adapted from superpowers, as a
- `ADR-11: The code realization skills are a prototype adapted from superpowers` from Consequences to `UL-1: Record`, "record": serves them stands in no record, and changes without a record change. A part
- `ADR-11: The code realization skills are a prototype adapted from superpowers` from Consequences to `UL-39: Record change`, "record change": serves them stands in no record, and changes without a record change. A part
- `ADR-14: Keep the evals' questions in a repository of their own, beside the project` from Context to `UL-6: Record keeper`, "record keeper": An eval's question is what the record keeper asks the agent in a case. The
- `ADR-14: Keep the evals' questions in a repository of their own, beside the project` from Context to `UL-41: Agent`, "agent": An eval's question is what the record keeper asks the agent in a case. The
- `ADR-14: Keep the evals' questions in a repository of their own, beside the project` from Context to `UL-1: Record`, "records": that has read the questions fits them rather than the records. An
- `ADR-14: Keep the evals' questions in a repository of their own, beside the project` from Decision to `UL-41: Agent`, "agent": fixtures stay in the project. The agent that writes skill text is refused
- `ADR-14: Keep the evals' questions in a repository of their own, beside the project` from Consequences to `UL-41: Agent`, "agent": An agent working in the project's tree comes across no question. A run
- `ADR-74: Hold the write rules in the records service` from Consequences to `UL-1: Record`, "records": records by other means meets none of them, which is its own affair. recs-db holds no rule of its own, so a rule changes
- `ADR-75: Write each record change to the records database under a version of its own` from Consequences to `UL-37: Abandoned`, "abandoned": or abandoned, as they name a pull request, and a proposal's title and its
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` from Context to `UL-17: Proposed`, "proposed": they were proposed at, and an acceptance or an abandonment named any set of
- `ADR-78: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` from Consequences to `UL-1: Record`, "record": At an agreement's version the proposal is Accepted, every record it proposes
- `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws` from Consequences to `UL-17: Proposed`, "proposed": identifier order lists its records in the order they were proposed.
- `ADR-80: Send each record change as its smallest unique representation` from Context to `UL-36: Accepted`, "accepted": proposal's text runs long: the 28 records of one accepted proposal ran to
- `ADR-80: Send each record change as its smallest unique representation` from Consequences to `UL-1: Record`, "record": what it changes, the retirement of one record is its identifier and its
- `ADR-80: Send each record change as its smallest unique representation` from Consequences to `UL-27: Title`, "titles": What need pass through the agent is identifiers, titles, versions and
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Context to `UL-17: Proposed`, "proposed": identified by the date it was drafted and four random characters, and no proposal node of [[ADR-78 §Decision]]. Each of 82 groups of records proposed at one version had been
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Context to `UL-48: Citation`, "citation": contexts, and the records database kept no grouping. Each citation in a
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Context to `UL-3: Category`, "category": joined standing records. 55 joined a record to a category its category does
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Decision to `UL-48: Citation`, "citation": citation in the records' text as an edge in double brackets that holds no
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Decision to `UL-10: Standing record`, "standing record's": and brings each standing record's citations, uses, calls, imports and
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Decision to `UL-23: Projection`, "projection": record name, as [[ADR-86 §Decision]] decides, gives each standing term in place an edge to the bounded context that projection grouped it
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Decision to `UL-6: Record keeper`, "record keeper": under, as [[ADR-87 §Decision, §Consequences]] decides, gives the six terms written since their edges, as the record keeper placed
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Decision to `UL-3: Category`, "categories": belongings into the categories its category points to, with no loop, in
- `ADR-84: Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through` from Consequences to `UL-7: Successor`, "successor": takes a successor of this decision, and each edge more adds a stage to every
- `ADR-85: Every change to what an accepted record says supersedes it` from Context to `UL-19: Superseded`, "superseded": never edited; a superseded one stays, and points at its successor. A
- `ADR-86: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` from Context to `UL-40: Proposal`, "proposal": proposal against the standing records. Held as an edge alone, a use names
- `ADR-86: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` from Context to `UL-10: Standing record`, "standing records": proposal against the standing records. Held as an edge alone, a use names
- `ADR-87: Each term and each bounded context is a record of its own` from Context to `UL-19: Superseded`, "superseded": could not be superseded. A term is defined within one bounded context, and
- `BR-3: Only standing records count in a decision` from the whole record to `UL-1: Record`, "record": 1. The one where the record stands
- `BR-10: Defined words are not offered as candidates` from the whole record to `UL-1: Record`, "record": And Ola's record needs a word for the history of one record's status
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-1: Record`, "record": Rule: No sentence in a withdrawn or abandoned record, or in a plan, is invalidated by a record change.
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-15: Term`, "term": When Ola proposes the term "Abandoned" for a proposed record that is not accepted
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-22: Accepted`, "accepted": When Ola proposes the term "Abandoned" for a proposed record that is not accepted
- `BR-27: A record has edges only to its own category and the categories its category points to` from the whole record to `UL-7: Successor`, "successor": When Ola proposes a successor of "Renew a loan" whose step 3 cites "The renewal screen"
- `BR-28: No chain of edges leads back to the record it starts from` from the whole record to `UL-7: Successor`, "successor": When Ola proposes a successor of "The date format" that cites "The loan export"
- `BR-46: A proposed record belongs to one proposal` from the whole record to `UL-1: Record`, "record": Rule: Each proposed record is proposed by one proposal only.
- `BR-47: A proposal is accepted or abandoned once` from the whole record to `UL-22: Accepted`, "Accepted": Given Ola's proposal "Serve the records service over MCP" is Accepted
- `BR-48: A proposal's records rest only on standing records and on one another` from the whole record to `UL-1: Record`, "record": Rule: Leaving out each edge from a record to a record it supersedes, a record of a proposal has edges only to standing records and records of its own proposal.
- `BR-49: A successor replaces only a standing record` from the whole record to `UL-1: Record`, "record": 1. The one where the record stands
- `BR-49: A successor replaces only a standing record` from the whole record to `UL-22: Accepted`, "accepted": 2. The one where Mara's successor is accepted first
- `BR-50: No citation joins a missing record or section` from the whole record to `UL-40: Proposal`, "proposal": Then the system refuses the proposal, naming step 7, as [[UI-25]] gives
- `BR-51: Only a proposed or an accepted record changes status` from the whole record to `UL-1: Record`, "record's": Rule: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired.
- `BR-52: A proposal retires only a standing record` from the whole record to `UL-1: Record`, "record": 1. The one where the record stands
- `BR-52: A proposal retires only a standing record` from the whole record to `UL-22: Accepted`, "accepted": 3. The one where Mara's successor is accepted before Ola agrees
- `BR-54: One status change per record per record change` from the whole record to `UL-1: Record`, "record": Rule: A record takes at most one status change in a record change.
- `BR-55: A record a revision removes from its proposal is abandoned` from the whole record to `UL-1: Record`, "record": Rule: A revision that removes a record from its proposal abandons that record.
- `BR-57: A proposal moves each edge of a standing record to a record it supersedes` from the whole record to `UL-1: Record`, "record": Rule: Leaving out the edges of each record the proposal supersedes, a proposal is accepted only while it holds a move of each edge of a standing record to a record it supersedes.
- `BR-57: A proposal moves each edge of a standing record to a record it supersedes` from the whole record to `UL-36: Accepted`, "accepted": Rule: Leaving out the edges of each record the proposal supersedes, a proposal is accepted only while it holds a move of each edge of a standing record to a record it supersedes.
- `BR-57: A proposal moves each edge of a standing record to a record it supersedes` from the whole record to `UL-22: Accepted`, "accepted": 3. The one where Mara's use case is accepted after Ola proposed
- `BR-57: A proposal moves each edge of a standing record to a record it supersedes` from the whole record to `UL-17: Proposed`, "proposed": 3. The one where Mara's use case is accepted after Ola proposed
- `BR-58: An updated edge goes to the successor and sections that carry what its record rests on` from the whole record to `UL-41: Agent`, "agent": When the agent finds what Ola's proposal changes
- `BR-58: An updated edge goes to the successor and sections that carry what its record rests on` from the whole record to `UL-15: Term`, "term": 3. The one where the used term is superseded
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` from the whole record to `UL-6: Record keeper`, "record keeper": The record keeper abandoned TRF-10, and EX-13 with it; the file still shows what it proposed.
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` from the whole record to `UL-33: Abandoned`, "abandoned": The record keeper abandoned TRF-10, and EX-13 with it; the file still shows what it proposed.
- `IO-50: A business rule's text opens with its rule and numbers its examples` from the whole record to `UL-46: Edge`, "edges": Grammar (ABNF, RFC 5234), for the text of a record whose KIND is BR. A block is as [[IO-32]] gives it, and no line inside one is read by this grammar. A citation in the text is one of the record's edges, written as [[IO-68]] gives it.
- `IO-51: An architectural decision's text holds its context, decision and consequences, in that order` from the whole record to `UL-46: Edge`, "edges": Grammar (ABNF, RFC 5234), for the text of a record whose KIND is ADR. h2 is "** ". A block is as [[IO-32]] gives it, and no line inside one is read by this grammar. A citation in the text is one of the record's edges, written as [[IO-68]] gives it.
- `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` from the whole record to `UL-39: Record change`, "record change": - version: the version of the record change, as [[ADR-70 §Decision]] gives it: a time in UTC, RFC 3339, to the nanosecond, e.g. "2026-12-03T14:24:27.171941374Z".
- `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` from the whole record to `UL-19: Superseded`, "superseded": The use case drafted as ?renew would cite, at its step 3, EX-12, which another change superseded by EX-15 under that version; the row names the use case by its handle, and recs-db points at its heading in the proposal file, as [[IO-66]] gives; nothing was written.
- `IO-66: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves` from the whole record to `UL-15: Term`, "term": The proposal TRF-7, Define a quote, proposes the term UL-36, Quote, drafted as ?quote, its source record, and retires EX-4 for a reason written over two lines.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` from the whole record to `UL-17: Proposed`, "proposed": - records: each proposed record, [[DD-31]], in the proposal's order. Absent, none.
- `IO-67: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` from the whole record to `UL-7: Successor`, "successor": - moves: each edge of a standing record the proposal moves, [[DD-34]]: record, the identifier of the record that holds the edge; edge, the edge as it stands, its members as a record's cites gives them; successor, the handle of the record of the proposal the edge moves to; sections, each section of that record the edge moves to, without its §, absent none, for the whole record. Absent, none.
- `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` from the whole record to `UL-7: Successor`, "successor": The description stays lent. Had the successor renamed the term, the sentence would be an invalidated sentence, and the record that holds it would take a successor in that proposal.
- `IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` from the whole record to `UL-25: Identifier`, "identifier": A data description's Lean file, as lean-file gives it, is an import line for each of the record's IMPORTS edges, naming the record the edge names by its identifier, in the order the line before the block cites them, then the Lean of its block.
- `IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` from the whole record to `UL-40: Proposal`, "proposal": The line before the block cites EX-31, the term its docstrings say proposal for, the record's one USES edge, and ?identifier, its one IMPORTS edge; the docstrings hold no edge.
- `UC-48: Change the standing records` from i1 to `UL-1: Record`, "records": - i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- `UC-48: Change the standing records` from i2 to `UL-6: Record keeper`, "record keeper's": - i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.
- `UC-48: Change the standing records` from i2 to `UL-1: Record`, "records": - i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.
- `UC-48: Change the standing records` from 2 to `UL-6: Record keeper`, "record keeper": 2. The record keeper _reviews the proposal_.
- `UC-48: Change the standing records` from 2b1 to `UL-6: Record keeper`, "record keeper": 2b1. The record keeper _agrees to the proposal_ in a sitting of its own.
- `UC-74: Find what a proposal changes` from 8c1 to `UL-40: Proposal`, "proposal": 8c1. The agent shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors.
- `UC-76: Draft a record in its category's form` from 1 to `UL-1: Record`, "record's": 1. The system gives the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-69]] gives.
- `UC-76: Draft a record in its category's form` from 2a to `UL-1: Record`, "record": 2a. The record needs a term the ubiquitous language does not define:
- `UC-76: Draft a record in its category's form` from 2a1 to `UL-15: Term`, "terms": 2a1. The agent offers candidate words, built from terms the ubiquitous language already defines.
- `UC-76: Draft a record in its category's form` from 2a2 to `UL-6: Record keeper`, "record keeper": 2a2. The record keeper agrees to one.
- `UC-76: Draft a record in its category's form` from 2a3 to `UL-1: Record`, "record": 2a3. The agent drafts its ubiquitous language record into the proposal; continue at 2.
- `UC-76: Draft a record in its category's form` from 2b to `UL-1: Record`, "record": 2b. The record is a data description whose Lean, as [[IO-69]] gives it, does not compile:
- `UC-76: Draft a record in its category's form` from 2b1 to `UL-6: Record keeper`, "record keeper": 2b1. The agent shows the record keeper each record that does not compile; back to 2.
- `UC-76: Draft a record in its category's form` from 2b1 to `UL-1: Record`, "record": 2b1. The agent shows the record keeper each record that does not compile; back to 2.
- `UC-76: Draft a record in its category's form` from var 2' to `UL-1: Record`, "record": var 2'. The record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form.
- `UC-77: Abandon a proposal` from i1 to `UL-40: Proposal`, "proposal": - i1. Record keeper – wants a proposal they will not agree to closed, so that it never stands.
- `UC-77: Abandon a proposal` from 2 to `UL-1: Record`, "record": 2. The system marks the proposal [[UL-37][Abandoned]], and every record it proposes [[UL-33][Abandoned]].
- `UC-77: Abandon a proposal` from 2a to `UL-6: Record keeper`, "record keeper": 2a. A write rule refuses it: the agent tells the record keeper each rule that refused it and what it found, as [[UI-17]] gives; the use case fails.
- `UC-78: Review a proposal` from i1 to `UL-40: Proposal`, "proposal": - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UC-78: Review a proposal` from i1 to `UL-1: Record`, "records": - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UC-78: Review a proposal` from i2 to `UL-40: Proposal`, "proposal": - i2. Record keeper – wants to read the proposal at the level of detail they choose.
- `UC-78: Review a proposal` from 3 to `UL-6: Record keeper`, "record keeper": 3. The agent shows the record keeper the proposal, as [[UI-30]] and [[IO-46]] give, with each sentence it invalidates and its replacement.
- `UC-78: Review a proposal` from 4 to `UL-6: Record keeper`, "record keeper": 4. The record keeper _agrees to the proposal_.
- `UC-78: Review a proposal` from 2a to `UL-6: Record keeper`, "record keeper": 2a. The proposal does not hold against the standing records: the agent shows the record keeper what it found; continue at 3.
- `UC-78: Review a proposal` from 3a to `UL-6: Record keeper`, "record keeper": 3a. The record keeper asks for a record's second-order effects:
- `UC-78: Review a proposal` from 3a2 to `UL-6: Record keeper`, "record keeper": 3a2. The agent shows the record keeper what changes because of it, and what changes because of that; continue at 4.
- `UC-78: Review a proposal` from 4a to `UL-6: Record keeper`, "record keeper": 4a. The record keeper _revises the proposal_; back to 2.
- `UC-78: Review a proposal` from 4b to `UL-6: Record keeper`, "record keeper": 4b. The record keeper _abandons the proposal_; the use case succeeds.
- `UC-78: Review a proposal` from 4c to `UL-6: Record keeper`, "record keeper": 4c. The record keeper defers: the use case succeeds; the proposal stays open.
- `UC-79: Create a proposal` from i1 to `UL-1: Record`, "record": - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UC-79: Create a proposal` from i1 to `UL-3: Category`, "category's": - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UC-79: Create a proposal` from i2 to `UL-6: Record keeper`, "record keeper's": - i2. Record keeper – wants no other record keeper's change lost or overwritten.
- `UC-79: Create a proposal` from 2a to `UL-3: Category`, "category": 2a. The placement tests do not settle the category:
- `UC-79: Create a proposal` from 2a1 to `UL-6: Record keeper`, "record keeper": 2a1. The agent shows the record keeper what each test found.
- `UC-79: Create a proposal` from 2a2 to `UL-6: Record keeper`, "record keeper": 2a2. The record keeper picks the category; continue at 3.
- `UC-79: Create a proposal` from 6a to `UL-1: Record`, "record": 6a. The proposal is refused because a record it supersedes no longer stands: back to 3.
- `UC-79: Create a proposal` from 6b to `UL-40: Proposal`, "proposal": 6b. A write rule refuses the proposal: back to 4.
- `UC-80: Validate a proposal against the standing records` from 1 to `UL-1: Record`, "record": 1. The agent validates that each record the proposal supersedes or retires still stands.
- `UC-80: Validate a proposal against the standing records` from 1a to `UL-1: Record`, "record": 1a. A record the proposal supersedes or retires no longer stands:
- `UC-80: Validate a proposal against the standing records` from 1a to `UL-40: Proposal`, "proposal": 1a. A record the proposal supersedes or retires no longer stands:
- `UC-80: Validate a proposal against the standing records` from 1a1 to `UL-1: Record`, "record": 1a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives.
- `UC-80: Validate a proposal against the standing records` from 1a2 to `UL-40: Proposal`, "proposal": 1a2. The agent validates that no standing record already decides what the proposal records; the use case fails.
- `UC-80: Validate a proposal against the standing records` from 1a2 to `UL-1: Record`, "records": 1a2. The agent validates that no standing record already decides what the proposal records; the use case fails.
- `UC-80: Validate a proposal against the standing records` from 2a1 to `UL-40: Proposal`, "proposal": 2a1. The agent names the record it would succeed, and each sentence the proposal invalidates in that record, as [[UI-23]] gives; the use case fails.
- `UC-81: Retire an accepted record` from i1 to `UL-10: Standing record`, "standing record": - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UC-81: Retire an accepted record` from i1 to `UL-43: Retirement`, "retirement": - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UC-81: Retire an accepted record` from i2 to `UL-6: Record keeper`, "record keeper's": - i2. Record keeper – wants no other record keeper's change lost or overwritten.
- `UC-81: Retire an accepted record` from 2 to `UL-1: Record`, "record": 2. The agent validates that the record still stands.
- `UC-81: Retire an accepted record` from 5b to `UL-40: Proposal`, "proposal": 5b. A write rule refuses the proposal: back to 4.
- `UC-82: Supersede an accepted record` from i1 to `UL-10: Standing record`, "standing record": - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UC-82: Supersede an accepted record` from i1 to `UL-7: Successor`, "successor": - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UC-82: Supersede an accepted record` from i2 to `UL-6: Record keeper`, "record keeper's": - i2. Record keeper – wants no other record keeper's change lost or overwritten.
- `UC-82: Supersede an accepted record` from 2 to `UL-1: Record`, "record": 2. The agent validates that the record still stands.
- `UC-82: Supersede an accepted record` from 5b to `UL-40: Proposal`, "proposal": 5b. A write rule refuses the proposal: back to 3.
- `UC-85: Revise a proposal` from i1 to `UL-40: Proposal`, "proposal": - i1. Record keeper – wants the proposal to say what they now mean before anyone agrees to it.
- `UC-85: Revise a proposal` from 2 to `UL-6: Record keeper`, "record keeper": 2. The agent _drafts a record in its category's form_ for each record the record keeper changes.
- `UC-85: Revise a proposal` from 4 to `UL-6: Record keeper`, "record keeper": 4. The agent _sends the proposal_, revised, and gives the record keeper recs-db's reply, as [[UI-28]] gives.
- `UC-85: Revise a proposal` from 4a to `UL-1: Record`, "record": 4a. The revision is refused because a record the proposal supersedes or retires no longer stands:
- `UC-85: Revise a proposal` from 4a to `UL-40: Proposal`, "proposal": 4a. The revision is refused because a record the proposal supersedes or retires no longer stands:
- `UC-86: Agree to a proposal` from i1 to `UL-40: Proposal`, "proposal": - i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- `UC-86: Agree to a proposal` from i2 to `UL-1: Record`, "records": - i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.
- `UC-86: Agree to a proposal` from 2 to `UL-6: Record keeper`, "record keeper": 2. The agent shows the record keeper the proposal, as [[UI-30]] gives, with each sentence it invalidates and its replacement.
- `UC-86: Agree to a proposal` from 3 to `UL-6: Record keeper`, "record keeper": 3. The record keeper agrees.
- `UC-86: Agree to a proposal` from 6 to `UL-1: Record`, "record": 6. The system gives the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.
- `UC-86: Agree to a proposal` from 3a to `UL-6: Record keeper`, "record keeper": 3a. The record keeper _revises the proposal_; back to 2.
- `UC-86: Agree to a proposal` from 3b to `UL-6: Record keeper`, "record keeper": 3b. The record keeper _abandons the proposal_; the use case fails.
- `UC-86: Agree to a proposal` from 3c to `UL-6: Record keeper`, "record keeper": 3c. The record keeper defers: the use case fails; the proposal stays open.
- `UC-86: Agree to a proposal` from 4a1 to `UL-6: Record keeper`, "record keeper": 4a1. The record keeper _revises the proposal_; back to 2.
- `UC-86: Agree to a proposal` from 4a2 to `UL-6: Record keeper`, "record keeper": 4a2. The record keeper agrees to accept the proposal; continue at 5.
- `UC-86: Agree to a proposal` from 5a to `UL-1: Record`, "record": 5a. A record the proposal supersedes or retires no longer stands:
- `UC-86: Agree to a proposal` from 5a to `UL-40: Proposal`, "proposal": 5a. A record the proposal supersedes or retires no longer stands:
- `UC-86: Agree to a proposal` from 5b1 to `UL-6: Record keeper`, "record keeper": 5b1. The agent tells the record keeper each rule that refused it and what it found, as [[UI-25]] gives.
- `UC-86: Agree to a proposal` from 5b2 to `UL-6: Record keeper`, "record keeper": 5b2. The record keeper _revises the proposal_; back to 2.
- `UC-86: Agree to a proposal` from 5c3 to `UL-6: Record keeper`, "record keeper": 5c3. The record keeper _revises the proposal_; back to 2.
- `UC-86: Agree to a proposal` from 6a to `UL-10: Standing record`, "standing record": 6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.
- `UC-86: Agree to a proposal` from 6a to `UL-1: Record`, "record": 6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.
- `UI-15: The reply that tells the record keeper a record no longer stands` from the whole record to `UL-1: Record`, "record": The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change makes a [[UL-40][proposal]], then say 'The records are as they were.' Where the proposal is open, then say 'Your change is left as it was proposed.'
- `UI-15: The reply that tells the record keeper a record no longer stands` from the whole record to `UL-6: Record keeper`, "record keeper's": The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change makes a [[UL-40][proposal]], then say 'The records are as they were.' Where the proposal is open, then say 'Your change is left as it was proposed.'
- `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned` from the whole record to `UL-1: Record`, "records": The reply names the proposal by its name, says whether it is [[UL-36][accepted]] or [[UL-37][abandoned]], and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
- `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` from the whole record to `UL-1: Record`, "record": The reply names the record that holds the invalidated sentence, by the citation of its record, and quotes the sentence exactly in a code block. Say 'This proposal invalidates a sentence of [citation of its record], and holds no successor for it:', then the sentence, then 'Revise the proposal to add its replacement.'
- `UI-25: The reply that tells the record keeper why a write rule refused a change` from the whole record to `UL-1: Record`, "record": The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. It names a record the refused change proposes under a handle by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.
- `UI-25: The reply that tells the record keeper why a write rule refused a change` from the whole record to `UL-26: Section`, "section": The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. It names a record the refused change proposes under a handle by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.
- `UI-25: The reply that tells the record keeper why a write rule refused a change` from the whole record to `UL-40: Proposal`, "proposal": It then says what became of the change, and ends with the step the work goes back to, by its citation. Where the change was a proposal being made, say 'The records are as they were. Back to [citation of the step].' Where it was a revision or an acceptance, say 'The change is left as it was proposed. Back to [citation of the step].'
- `UI-29: The reply that lists the open proposals, each by its source record` from the whole record to `UL-15: Term`, "term": Example, two open proposals, one that proposes a term and one that only retires a decision:
- `UI-30: The reply that shows a proposal` from the whole record to `UL-27: Title`, "title": - marks a title or a word not yet agreed by '(candidate)' after it;
- `UL-3: Category` from the whole record to `UL-1: Record`, "record": The kind a record is. It gives the record its form and the prefix of its
- `UL-7: Successor` from the whole record to `UL-1: Record`, "record": A record that replaces one or more superseded records.
- `UL-7: Successor` from the whole record to `UL-19: Superseded`, "superseded": A record that replaces one or more superseded records.
- `UL-8: Withdrawn` from the whole record to `UL-22: Accepted`, "accepted": An accepted record that no longer holds.
- `UL-8: Withdrawn` from the whole record to `UL-1: Record`, "record": An accepted record that no longer holds.
- `UL-10: Standing record` from the whole record to `UL-22: Accepted`, "accepted": An accepted record that is not withdrawn.
- `UL-10: Standing record` from the whole record to `UL-1: Record`, "record": An accepted record that is not withdrawn.
- `UL-10: Standing record` from the whole record to `UL-8: Withdrawn`, "withdrawn": An accepted record that is not withdrawn.
- `UL-11: Placement tests` from the whole record to `UL-1: Record`, "record's": The two questions that settle a record's category: whether describing it
- `UL-11: Placement tests` from the whole record to `UL-3: Category`, "category": The two questions that settle a record's category: whether describing it
- `UL-11: Placement tests` from the whole record to `UL-18: Realization`, "realization": would survive a change of realization.
- `UL-13: Sweep` from the whole record to `UL-15: Term`, "term": One pass through a project that carries an agreed change to a term, or to
- `UL-13: Sweep` from the whole record to `UL-1: Record`, "record's": a record's citations, into every sentence it reaches.
- `UL-13: Sweep` from the whole record to `UL-48: Citation`, "citations": a record's citations, into every sentence it reaches.
- `UL-14: Realization modality` from the whole record to `UL-18: Realization`, "realization": The form a project's realization takes: code, skill text, or other work.
- `UL-17: Proposed` from the whole record to `UL-1: Record`, "record": The status of a record written for the record keeper's agreement, before
- `UL-17: Proposed` from the whole record to `UL-6: Record keeper`, "record keeper's": The status of a record written for the record keeper's agreement, before
- `UL-18: Realization` from the whole record to `UL-1: Record`, "records": records say.
- `UL-19: Superseded` from the whole record to `UL-8: Withdrawn`, "withdrawn": The status of a withdrawn record that one or more successors replace. Its
- `UL-19: Superseded` from the whole record to `UL-1: Record`, "record": The status of a withdrawn record that one or more successors replace. Its
- `UL-20: Retired` from the whole record to `UL-8: Withdrawn`, "withdrawn": The status of a withdrawn record that nothing replaces. Its text stands as
- `UL-20: Retired` from the whole record to `UL-1: Record`, "record": The status of a withdrawn record that nothing replaces. Its text stands as
- `UL-22: Accepted` from the whole record to `UL-1: Record`, "record": The status of a record the record keeper has agreed to.
- `UL-22: Accepted` from the whole record to `UL-6: Record keeper`, "record keeper": The status of a record the record keeper has agreed to.
- `UL-23: Projection` from the whole record to `UL-17: Proposed`, "proposed": The listing of every standing or proposed record in one category, in
- `UL-23: Projection` from the whole record to `UL-1: Record`, "record": The listing of every standing or proposed record in one category, in
- `UL-23: Projection` from the whole record to `UL-3: Category`, "category": The listing of every standing or proposed record in one category, in
- `UL-23: Projection` from the whole record to `UL-25: Identifier`, "identifier": identifier order, named after the category.
- `UL-25: Identifier` from the whole record to `UL-29: Record name`, "record name": The part of a record name that tells one record from every other: its
- `UL-25: Identifier` from the whole record to `UL-1: Record`, "record": The part of a record name that tells one record from every other: its
- `UL-25: Identifier` from the whole record to `UL-3: Category`, "category's": category's prefix, then what is unique to it in that category. A record's
- `UL-26: Section` from the whole record to `UL-1: Record`, "record": A part of a record that a citation can refer to.
- `UL-27: Title` from the whole record to `UL-1: Record`, "record": The words that state what a record is about, which its heading carries
- `UL-27: Title` from the whole record to `UL-25: Identifier`, "identifier": after its identifier.
- `UL-28: Reference` from the whole record to `UL-1: Record`, "record": A mention of a record in what is said: by its record name, its identifier,
- `UL-28: Reference` from the whole record to `UL-29: Record name`, "record name": A mention of a record in what is said: by its record name, its identifier,
- `UL-28: Reference` from the whole record to `UL-25: Identifier`, "identifier": A mention of a record in what is said: by its record name, its identifier,
- `UL-28: Reference` from the whole record to `UL-27: Title`, "title": its title, or a description of it.
- `UL-29: Record name` from the whole record to `UL-1: Record`, "record's": A record's identifier and its title, together: what bounds what is said to
- `UL-33: Abandoned` from the whole record to `UL-17: Proposed`, "proposed": The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
- `UL-33: Abandoned` from the whole record to `UL-1: Record`, "record": The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
- `UL-33: Abandoned` from the whole record to `UL-22: Accepted`, "accepted": The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
- `UL-33: Abandoned` from the whole record to `UL-25: Identifier`, "identifier": The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.
- `UL-35: Invalidated sentence` from the whole record to `UL-39: Record change`, "record change": A sentence that a record change makes untrue.
- `UL-36: Accepted` from the whole record to `UL-1: Record`, "record": The status of a proposal the record keeper has agreed to, every record it proposes accepted with it.
- `UL-37: Abandoned` from the whole record to `UL-1: Record`, "record": The status of a proposal that was not agreed to, every record it proposes abandoned with it.
- `UL-48: Citation` from the whole record to `UL-28: Reference`, "reference": A reference to a record by its record name, with any sections it means
- `UL-48: Citation` from the whole record to `UL-1: Record`, "record": A reference to a record by its record name, with any sections it means
- `UL-48: Citation` from the whole record to `UL-29: Record name`, "record name": A reference to a record by its record name, with any sections it means
- `UL-48: Citation` from the whole record to `UL-26: Section`, "sections": A reference to a record by its record name, with any sections it means
- `UL-48: Citation` from the whole record to `UL-25: Identifier`, "identifier": written after its identifier, or by its identifier and the words a sentence

## Edges added for a field, with no bracket (ruling 3)

- `UC-48: Change the standing records` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-48: Change the standing records` from the whole record to `UL-10: Standing record`, "standing records": Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UC-74: Find what a proposal changes` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-76: Draft a record in its category's form` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-77: Abandon a proposal` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-77: Abandon a proposal` from the whole record to `UL-40: Proposal`, "proposal": The proposal is open.
- `UC-77: Abandon a proposal` from the whole record to `UL-1: Record`, "record": The proposal and every record it proposes are Abandoned; every record it would retire still stands.
- `UC-77: Abandon a proposal` from the whole record to `UL-17: Proposed`, "proposes": The proposal and every record it proposes are Abandoned; every record it would retire still stands.
- `UC-78: Review a proposal` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-78: Review a proposal` from the whole record to `UL-40: Proposal`, "proposal": The proposal is open.
- `UC-78: Review a proposal` from the whole record to `UL-10: Standing record`, "standing records": Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UC-78: Review a proposal` from the whole record to `UL-35: Invalidated sentence`, "invalidates": The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand.
- `UC-78: Review a proposal` from the whole record to `UL-1: Record`, "records": The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand.
- `UC-79: Create a proposal` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-79: Create a proposal` from the whole record to `UL-10: Standing record`, "standing records": The standing records are as they were.
- `UC-79: Create a proposal` from the whole record to `UL-40: Proposal`, "proposal": The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-79: Create a proposal` from the whole record to `UL-1: Record`, "record": The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-79: Create a proposal` from the whole record to `UL-17: Proposed`, "proposed": The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-79: Create a proposal` from the whole record to `UL-7: Successor`, "successor": The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-79: Create a proposal` from the whole record to `UL-46: Edge`, "edge": The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-80: Validate a proposal against the standing records` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-80: Validate a proposal against the standing records` from the whole record to `UL-40: Proposal`, "proposal": The proposal is open.
- `UC-81: Retire an accepted record` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-81: Retire an accepted record` from the whole record to `UL-10: Standing record`, "standing records": The standing records are as they were.
- `UC-81: Retire an accepted record` from the whole record to `UL-40: Proposal`, "proposal": The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UC-81: Retire an accepted record` from the whole record to `UL-1: Record`, "record's": The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UC-81: Retire an accepted record` from the whole record to `UL-43: Retirement`, "retirement": The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UC-81: Retire an accepted record` from the whole record to `UL-17: Proposed`, "proposed": The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UC-81: Retire an accepted record` from the whole record to `UL-7: Successor`, "successor": The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UC-81: Retire an accepted record` from the whole record to `UL-46: Edge`, "edge": The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves.
- `UC-82: Supersede an accepted record` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-82: Supersede an accepted record` from the whole record to `UL-10: Standing record`, "standing records": The standing records are as they were.
- `UC-82: Supersede an accepted record` from the whole record to `UL-40: Proposal`, "proposal": The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-82: Supersede an accepted record` from the whole record to `UL-7: Successor`, "successor": The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-82: Supersede an accepted record` from the whole record to `UL-17: Proposed`, "proposed": The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-82: Supersede an accepted record` from the whole record to `UL-1: Record`, "record": The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-82: Supersede an accepted record` from the whole record to `UL-46: Edge`, "edge": The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves.
- `UC-85: Revise a proposal` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-85: Revise a proposal` from the whole record to `UL-40: Proposal`, "proposal": The proposal is open.
- `UC-85: Revise a proposal` from the whole record to `UL-10: Standing record`, "standing records": The standing records are as they were.
- `UC-85: Revise a proposal` from the whole record to `UL-1: Record`, "records": The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UC-85: Revise a proposal` from the whole record to `UL-7: Successor`, "successor": The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UC-85: Revise a proposal` from the whole record to `UL-17: Proposed`, "proposed": The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UC-85: Revise a proposal` from the whole record to `UL-46: Edge`, "edge": The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
- `UC-86: Agree to a proposal` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-86: Agree to a proposal` from the whole record to `UL-40: Proposal`, "proposal": The proposal is open.
- `UC-86: Agree to a proposal` from the whole record to `UL-10: Standing record`, "standing records": Whatever the outcome, the standing records are exactly those the record keepers agreed to.
- `UC-86: Agree to a proposal` from the whole record to `UL-1: Record`, "record": The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UC-86: Agree to a proposal` from the whole record to `UL-17: Proposed`, "proposes": The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UC-86: Agree to a proposal` from the whole record to `UL-46: Edge`, "edge": The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UC-86: Agree to a proposal` from the whole record to `UL-39: Record change`, "record change": The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change.
- `UC-87: Send a proposal` from the whole record to `UL-6: Record keeper`, "Record keeper": Record keeper
- `UC-87: Send a proposal` from the whole record to `UL-10: Standing record`, "standing records": The standing records are as they were.
- `UC-87: Send a proposal` from the whole record to `UL-40: Proposal`, "proposal": The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UC-87: Send a proposal` from the whole record to `UL-1: Record`, "record": The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UC-87: Send a proposal` from the whole record to `UL-43: Retirement`, "retirement": The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UC-87: Send a proposal` from the whole record to `UL-7: Successor`, "successor": The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.
- `UC-87: Send a proposal` from the whole record to `UL-46: Edge`, "edge": The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.

## Held edges counted with no bracket of their own (rulings 2, 3)

- `UC-48: Change the standing records` from 1 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-48: Change the standing records` from 2 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-48: Change the standing records` from 2b1 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-48: Change the standing records` from var 1 to `UL-22: Accepted`: by a call's bracket, "accepted"
- `UC-77: Abandon a proposal` from the whole record to `UL-20: Retired`: by a field, "retire"
- `UC-77: Abandon a proposal` from the whole record to `UL-10: Standing record`: by a field, "standing records"
- `UC-78: Review a proposal` from 2 to `UL-10: Standing record`: by a call's bracket, "standing records"
- `UC-78: Review a proposal` from 3a1 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-78: Review a proposal` from 4 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-78: Review a proposal` from 4a to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-78: Review a proposal` from 4b to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-79: Create a proposal` from 3a2 to `UL-1: Record`: by a call's bracket, "record"
- `UC-79: Create a proposal` from 3a2 to `UL-22: Accepted`: by a call's bracket, "accepted"
- `UC-79: Create a proposal` from 4 to `UL-1: Record`: by a call's bracket, "record"
- `UC-79: Create a proposal` from 4 to `UL-3: Category`: by a call's bracket, "category's"
- `UC-79: Create a proposal` from 5 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-81: Retire an accepted record` from 3a2 to `UL-1: Record`: by a call's bracket, "record"
- `UC-81: Retire an accepted record` from 3a2 to `UL-22: Accepted`: by a call's bracket, "accepted"
- `UC-81: Retire an accepted record` from 4 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-82: Supersede an accepted record` from 3 to `UL-3: Category`: by a call's bracket, "category's"
- `UC-82: Supersede an accepted record` from 3 to `UL-7: Successor`: by a call's bracket, "successor"
- `UC-82: Supersede an accepted record` from 3a1 to `UL-3: Category`: by a call's bracket, "category's"
- `UC-82: Supersede an accepted record` from 3a1 to `UL-7: Successor`: by a call's bracket, "successor"
- `UC-82: Supersede an accepted record` from 4 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-85: Revise a proposal` from 2 to `UL-3: Category`: by a call's bracket, "category's"
- `UC-85: Revise a proposal` from 3 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-85: Revise a proposal` from 4a1 to `UL-10: Standing record`: by a call's bracket, "standing records"
- `UC-85: Revise a proposal` from 4a1 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-86: Agree to a proposal` from 3a to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-86: Agree to a proposal` from 3b to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-86: Agree to a proposal` from 4 to `UL-10: Standing record`: by a call's bracket, "standing records"
- `UC-86: Agree to a proposal` from 4a1 to `UL-40: Proposal`: by a call's bracket, "proposal"
- `UC-86: Agree to a proposal` from 5c3 to `UL-40: Proposal`: by a call's bracket, "proposal"

## A stakeholder's name that says a term, with no edge from the interest (2026-12-07: it does not count as citing a term)

No edge is added for these; each is listed rather than left out silently.
- `UC-48: Change the standing records` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- `UC-77: Abandon a proposal` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants a proposal they will not agree to closed, so that it never stands.
- `UC-78: Review a proposal` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- `UC-78: Review a proposal` from i2, `UL-6: Record keeper`: - i2. Record keeper – wants to read the proposal at the level of detail they choose.
- `UC-79: Create a proposal` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- `UC-81: Retire an accepted record` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- `UC-82: Supersede an accepted record` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- `UC-85: Revise a proposal` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants the proposal to say what they now mean before anyone agrees to it.
- `UC-86: Agree to a proposal` from i1, `UL-6: Record keeper`: - i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- `UC-86: Agree to a proposal` from i2, `UL-6: Record keeper`: - i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.

## Held edges not found


## Uses between terms left out: BR-28 and ruling 8

- `UL-3: Category` to `UL-25: Identifier`, "identifier": ruling 8: the narrower term uses the broader, so UL-3 has no edge to UL-25
- `UL-19: Superseded` to `UL-7: Successor`, "successors": ruling 8: the narrower term uses the broader, so UL-19 has no edge to UL-7
- `UL-25: Identifier` to `UL-23: Projection`, "projection": ruling 8: the narrower term uses the broader, so UL-25 has no edge to UL-23
- `UL-25: Identifier` to `UL-48: Citation`, "citation": ruling 8: the narrower term uses the broader, so UL-25 has no edge to UL-48
- `UL-26: Section` to `UL-48: Citation`, "citation": ruling 8: the narrower term uses the broader, so UL-26 has no edge to UL-48
- `UL-29: Record name` to `UL-25: Identifier`, "identifier": ruling 8: the narrower term uses the broader, so UL-29 has no edge to UL-25
- `UL-29: Record name` to `UL-27: Title`, "title": ruling 8: the narrower term uses the broader, so UL-29 has no edge to UL-27
- `UL-1: Record` to `UL-25: Identifier`, "identifier": ruling 8: the narrower term uses the broader, so UL-1 has no edge to UL-25
- `UL-1: Record` to `UL-27: Title`, "title": ruling 8: the narrower term uses the broader, so UL-1 has no edge to UL-27
- `UL-1: Record` to `UL-3: Category`, "category": ruling 8: the narrower term uses the broader, so UL-1 has no edge to UL-3
- `UL-6: Record keeper` to `UL-39: Record change`, "record changes": ruling 8: the narrower term uses the broader, so UL-6 has no edge to UL-39

## Doubtful uses, not added

- `ADR-7: The agent speaks in the ubiquitous language` from Consequences to `UL-17: Proposed`, "proposed": a word proposed, not a record — needs and the ubiquitous language lacks is proposed before it is used.
- `ADR-9: Render each harness's package from capability markers and a harness profile` from Context to `UL-41: Agent`, "agent": 'an agent on another' means any harness's agent, not the one the recs files instruct — misleads an agent on another, and skill text worded for none degrades the
- `ADR-9: Render each harness's package from capability markers and a harness profile` from Consequences to `UL-15: Term`, "terms": 'in its own terms' is not the ubiquitous language's term — Each harness reads the skill text in its own terms, and a new harness is a
- `ADR-10: Keep the order of the skills in a skill flow beside them` from Decision to `UL-46: Edge`, "edge": the edges of the skill flow, not of the records database — nodes are the skills and the prompt templates they delegate. Each edge is a
- `ADR-10: Keep the order of the skills in a skill flow beside them` from Consequences to `UL-46: Edge`, "edges": the skill flow's edges, not of the records database — against the skill flow's edges, and every edge's citation against the
- `ADR-10: Keep the order of the skills in a skill flow beside them` from Consequences to `UL-48: Citation`, "citation": the citation of a skill flow's edge, not of a record — against the skill flow's edges, and every edge's citation against the
- `ADR-11: The code realization skills are a prototype adapted from superpowers` from Consequences to `UL-10: Standing record`, "stands": the verb does not carry the term's meaning — serves them stands in no record, and changes without a record change. A part
- `ADR-47: Store the graph of the records in a Relate database` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — editor, diff or git history shows it, a cost we accept. Relate keeps no
- `ADR-67: Run relate serve as the one writer of the records database` from Decision to `UL-1: Record`, "records": part of the name 'records database' or 'records service' — We will run =relate serve --bolt= as the one writer of the records database.
- `ADR-68: Write the knowledge base in org` from Consequences to `UL-10: Standing record`, "stands": the verb does not carry the term's meaning — An entry's code is run where it stands, in whichever of its languages, and its
- `ADR-68: Write the knowledge base in org` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — accept. Org ends a heading, a property, a table row and a keyword line at the
- `ADR-69: Ship the recs files as skills` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — record keeper, reading the change, can catch it, a risk we accept.
- `ADR-71: Take each record change's version from Relate's clock, through one clock node` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — made as the host's clock is to the time, which we accept.
- `ADR-72: Manage concurrent access to the records through a service we ship` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — while it is down, a cost we accept for one service a team shares. Every project that
- `ADR-73: Serve the records service over HTTP` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — TLS for now, a risk we accept while it is reached only from inside the
- `ADR-74: Hold the write rules in the records service` from Context to `UL-38: Version`, "version": the version of the skills a teammate installed, not a version of the records — version that teammate installed, and may be sent by hand.
- `ADR-74: Hold the write rules in the records service` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — of one needs the service running, a cost we accept.
- `ADR-75: Write each record change to the records database under a version of its own` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — nowhere, which we accept.
- `ADR-75: Write each record change to the records database under a version of its own` from Consequences to `UL-27: Title`, "title": a proposal's title; the term is a record's title — or abandoned, as they name a pull request, and a proposal's title and its
- `ADR-77: Write the records service in Elixir` from Consequences to `UL-38: Version`, "version": a library's version, not a version of the records — service reaches Relate through boltx, a library at version 0.0.6, a risk we
- `ADR-77: Write the records service in Elixir` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — accept. The embedding model runs in the service's own process through
- `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — already carry one clock on, which we accept. The identifier keeps Nygard's
- `ADR-80: Send each record change as its smallest unique representation` from Consequences to `UL-22: Accepted`, "accept": the verb does not carry the term's meaning — representation of its own to keep, a cost we accept. The agent still reads
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Context to `UL-10: Standing record`, "stood": 'Old identifiers stood in the text': stood is not a record standing — its reason on its status change. Old identifiers stood in the text of 36
- `ADR-83: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions` from Consequences to `UL-27: Title`, "titles": the titles of past proposals; the term is a record's title — titles of the past proposals. A feature or a user workflow keeps citations
- `BR-10: Defined words are not offered as candidates` from the whole record to `UL-23: Projection`, "Projection": inside quotes — Given the ubiquitous language defines "Projection"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-19: Superseded`, "Supersede": inside quotes — Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-41: Agent`, "Agent": inside quotes — Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-7: Successor`, "successor": inside quotes — Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-37: Abandoned`, "Abandoned": inside quotes — When Ola proposes the term "Abandoned" for a proposed record that is not accepted
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-36: Accepted`, "accepts": inside quotes — Given the withdrawn architectural decision "A record change is one commit of its own" reads "before the one that accepts or rejects it"
- `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence` from the whole record to `UL-40: Proposal`, "proposal": inside quotes — Given an abandoned business rule reads "A declined proposal is rejected"
- `BR-28: No chain of edges leads back to the record it starts from` from the whole record to `UL-10: Standing record`, "stand": the verb does not carry the term's meaning — Given the I/O format "The loan export" cites the I/O format "The date format", and both stand
- `BR-47: A proposal is accepted or abandoned once` from the whole record to `UL-1: Record`, "records": inside quotes — Given Ola's proposal "Serve the records service over MCP" is open
- `BR-48: A proposal's records rest only on standing records and on one another` from the whole record to `UL-22: Accepted`, "accepted": inside quotes — Given "Only standing records count in a decision" is superseded by "Only accepted records count in a decision"
- `BR-50: No citation joins a missing record or section` from the whole record to `UL-15: Term`, "term": inside quotes — Given the user workflow "Rename a term" has steps 1 to 6
- `BR-56: A proposal has a title` from the whole record to `UL-27: Title`, "title": a proposal's title; the term is a record's title — Rule: Every proposal has a title, as [[DD-35 §v1]] gives.
- `BR-56: A proposal has a title` from the whole record to `UL-1: Record`, "records": inside quotes — Given the architectural decision "Serve the records service over HTTP" stands
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` from the whole record to `UL-38: Version`, "version": a version of the file's form, not a version of the records — The review file is written by recs-db, in org mode, for a person to read, and recs-db never reads it. Its form may change from one release of recs-db to the next, and it carries no version of its form.
- `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` from the whole record to `UL-22: Accepted`, "accepted": the word could mean either status, a record's or a proposal's — TRF-8 was accepted; it proposed no record and retired EX-9.
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines` from the whole record to `UL-6: Record keeper`, "record keeper": inside quotes — The fields actor, scope, level and trigger, "A record keeper sends a proposal for review."; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines` from the whole record to `UL-40: Proposal`, "proposal": inside quotes — The fields actor, scope, level and trigger, "A record keeper sends a proposal for review."; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
- `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines` from the whole record to `UL-10: Standing record`, "stand": inside quotes — The fields actor, scope, level and trigger, "A record keeper sends a proposal for review."; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
- `IO-61: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` from the whole record to `UL-38: Version`, "version": a version of the file's form, not a version of the records — The revision file is read by recs-db, and written by the agent or the record keeper. Like the proposal file, it carries no version of its form.
- `IO-66: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves` from the whole record to `UL-38: Version`, "version": a version of the file's form, not a version of the records — The proposal file is read by recs-db, and written by the agent or the record keeper. It carries no version of its form: its form is this record's, and a change to it is this record's successor.
- `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` from the whole record to `UL-10: Standing record`, "stood": the verb does not carry the term's meaning — - wherever it shows a record's text, in show, the review file and context, writes each edge written as cited gives with the citation of the record it names as its description, and each written as described gives as the text holds it, the text as it stood at the version read;
- `UI-15: The reply that tells the record keeper a record no longer stands` from the whole record to `UL-19: Superseded`, "superseded": inside quotes — The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change makes a [[UL-40][proposal]], then say 'The records are as they were.' Where the proposal is open, then say 'Your change is left as it was proposed.'
- `UI-15: The reply that tells the record keeper a record no longer stands` from the whole record to `UL-17: Proposed`, "proposed": inside quotes — The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' Where the record keeper's change makes a [[UL-40][proposal]], then say 'The records are as they were.' Where the proposal is open, then say 'Your change is left as it was proposed.'
- `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned` from the whole record to `UL-22: Accepted`, "accepted": inside quotes — The reply names the proposal by its name, says whether it is [[UL-36][accepted]] or [[UL-37][abandoned]], and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
- `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned` from the whole record to `UL-33: Abandoned`, "abandoned": inside quotes — The reply names the proposal by its name, says whether it is [[UL-36][accepted]] or [[UL-37][abandoned]], and names the change that made it so, by its version, then says what became of the records. Say '[name of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
- `UI-28: The reply recs-db gives when a proposal is revised` from the whole record to `UL-37: Abandoned`, "Abandoned": inside quotes — recs-db replies to a revision the service has made with the proposal's record name and the version the revision was made at, then, where the revision abandoned records, the record name of each record it abandoned, one to a line, under 'Abandoned:'. Say '[record name of the proposal] revised at [version]', and, where it abandoned records, 'Abandoned:' and, for each, '  [record name of the record]'.
- `UI-30: The reply that shows a proposal` from the whole record to `UL-10: Standing record`, "standing records": inside quotes — - where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records.'
- `UI-30: The reply that shows a proposal` from the whole record to `UL-19: Superseded`, "supersedes": inside quotes — - then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'
- `UI-30: The reply that shows a proposal` from the whole record to `UL-37: Abandoned`, "abandon": inside quotes — - ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'
- `UI-30: The reply that shows a proposal` from the whole record to `UL-33: Abandoned`, "abandon": inside quotes — - ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'
- `UL-19: Superseded` from the whole record to `UL-10: Standing record`, "stands": the verb does not carry the term's meaning — text stands as written.
- `UL-20: Retired` from the whole record to `UL-10: Standing record`, "stands": the verb does not carry the term's meaning — The status of a withdrawn record that nothing replaces. Its text stands as
- `UL-33: Abandoned` from the whole record to `UL-10: Standing record`, "stands": the verb does not carry the term's meaning — The status of a proposed record that was not accepted. Its text stands as written and its identifier stays taken.

## Questions

- `ADR-83 §Context` names the past term "Recs files" among those the migration moved to Record management; left as it is, since it names the term rather than the system.
- `IO-53`'s example keeps "The recs files" as its Scope, as a use case's Scope does.

