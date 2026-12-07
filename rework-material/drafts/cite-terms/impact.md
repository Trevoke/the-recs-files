# Cite each term a sentence uses and each use case a step calls: impact

Draft of 2026-12-06 for rework.org's item "A record's text cites a term in brackets" and its sub-items, committed up to 773800e. `proposal.org` is written by `generator.py`, which takes the texts and edges read from the live store (127.0.0.1:4790, GET reads only). `./recs-db check form proposal.org` reads "The change would be applied; nothing was written."

Order (record keeper): this change is agreed as drafted, with its own records unbracketed; then the code reads `[[id][words]]` and a move keeps the words; then the bracketing pass runs as one proposal.

## (a) Successors, each sentence falsified and its replacement

### `ADR-61: A record's text cites each of its edges without the record name of the record it names` -> `?adr-61` (source record)
New title: "A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says".
- Context, before: "In org mode, text in double brackets ends where its brackets close."
  after: "... ends where its brackets close, and a link may carry a description after its target."
- Context, added: "A record's sentences also use terms, each use one of its uses edges, and a sentence says a term in whatever form it needs: lend, lent, a loan. A use case's step calls another use case in a phrase of its own: validates the proposal against the standing records. Held as an edge alone, a use names no sentence that makes it, and a sentence that still says a renamed term's old word reads as if it said the new one; a call marked by underlining the step's phrase names no use case in the text."
- Context, options, added: "A term's uses could be held as edges alone, and a call marked by an underlined phrase; or each could be cited where its sentence uses the term or calls the use case, with the words the sentence says."
- Decision, added: "We will write each uses edge where a sentence uses the term, and each calls edge where a step calls the use case, in double brackets, with the identifier of the record it names and, as its description, the words the sentence says for it, and recs-db will show those words. A record that uses a term has a uses edge to it."
- Consequences, before: "The text a reader is shown names each record it cites by its record name. ... a search for its identifier finds each citation of it."
  after: "... by its record name, and each term it uses and each use case it calls by the words its sentence says. ... finds each citation of it, each sentence that uses it and each step that calls it."
- Consequences, added: "An edge moved to a successor keeps its words. A sentence that still says a renamed term's old word is an invalidated sentence, replaced by a successor of the record that holds it, in the proposal that renames the term, as [[ADR-85 §Consequences]] gives."

### `UL-9: Citation` -> `?ul-9`
- before: "A reference to a record by its record name, with any sections it means written after its identifier, or to a heading of the knowledge base."
- after: "A reference to a record by its record name, with any sections it means written after its identifier, or by its identifier and the words a sentence says for it; or to a heading of the knowledge base."

### `ADR-76: Each term and each bounded context is a record of its own` -> `?adr-76`
- Consequences, before: "A term is cited by its record name."
  after: "A term is cited by its record name, or, where a record's text uses it, by the words its sentence says, as [[?adr-61 §Decision]] gives."

### `IO-65: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets` -> `?io-65`
New title: "... and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets".
- Grammar: adds `described = "[[" name "][" description "]]"` and `description = 1*((VCHAR except "[" and "]") / SP)`. A new part reads "description: in a uses edge, the words the sentence says for the term it uses; in a calls edge, the words the step says for the use case it calls; each in whatever form the sentence needs. It has no default."
- Writer, before: "writes no record name, title or description in it."
  after: "writes each uses edge where a sentence uses the term, and each calls edge where a step calls the use case, as described gives, on one line, and a uses edge to each term a sentence uses ...; writes no record name, title or description in an edge written as cited gives."
- recs-db: the service "leaves a description as it is" when it replaces a handle. An edge written as described is shown as the text holds it.
- Service: "... as [[ADR-81]] gives, and never rewrites a description."
- Examples, added: `The library [[EX-13][lent]] the book to Ola on 1 October.`, then the same sentence after the edge moves to `EX-21: Lend`; a step `3. The agent [[EX-30][validates the proposal against the standing records]].`; and `A [[?loan][loan]] lasts as long as [[?loan-period]] says.`

### `IO-64: A data description's text is a line citing its edges, ...` -> `?io-64`
- Grammar, before: `cites = cited *(", " cited) LF`. After: `cites = (cited / described) *(", " (cited / described)) LF`.
- Writer, before: "where the record cites a record or imports a data description, one line before it that cites each of its CITES and IMPORTS edges, as [[IO-65]] gives;"
  after: "where the record cites a record, uses a term or imports a data description, one line before it that cites each of its CITES, USES and IMPORTS edges, as [[?io-65]] gives: a USES edge as described gives, with the words its docstrings say for the term, and no edge in a docstring;"
- Example, added: the line `[[EX-31][proposal]], [[?identifier]]` before the block.

### `IO-56: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` -> `?io-56`
- Example "a new term", before: `The last day on which a ?quote can be accepted.` and "Its text and its USES name the term ...; the service replaces both".
  after: `The last day on which a [[?quote][quote]] can be accepted.`, wrapped in `#+begin_example`, and "Its text cites the term its file heads ?quote where its sentence uses it, with the word quote, and its USES names it; the service replaces the handle in both ... and leaves the word as it is."
- The wrapping is still needed. Outside a block, `[[?quote][quote]]` will be read as an edge to a handle that heads no record of the file once recs-db reads the form.

### `UI-26: The reply that shows a proposal` -> `?ui-26` (the new item; UC-74 §3 stays)
- Added after the item about successors whose only change is their edge: "- then, under 'Set aside', gives each record the agent set aside from the records found to be related to the proposal, one to a line: its record name, and in one line why it was set aside, so the record keeper can bring it back by revising the proposal. Say '[record name of the record set aside]: [why it was set aside].' Where the agent set none aside, it gives neither;"
- First example: gains "Set aside" and `` `EX-18: Fine a late book`: it fines a loan, and a withdrawn book is on no loan. ``. Its lead-in now ends "that moves one edge and sets one record aside".

### `BR-45: An updated edge goes to the successor and sections that carry what its record rests on` -> `?br-45`
- The rule and examples 1-4 stand as they are. Added:
  ```
  5. The one where the used term is renamed
  Given step 1 of `EX-5: Return a book` says "loan", citing `EX-2: Loan`
    And Ola's proposal supersedes `EX-2: Loan` with `EX-13: Lending`
  When the agent finds what Ola's proposal changes
  Then the edge of step 1 of `EX-5: Return a book` moves to `EX-13: Lending`, the sentence of step 1 that says "loan" is invalidated, and `EX-5: Return a book` takes a successor whose step 1 says "lending", citing `EX-13: Lending`
  ```
- The example writes the citation as BR-45's other examples do, not as `[[EX-2][loan]]`. A bracket in BR-45's text, outside a block, would be read as an edge to a record that does not exist once recs-db reads the form.

### The underlined call form
No standing record defines it. It appears only in the knowledge base (`docs/knowledge-base/cockburn-use-cases.org`: Cockburn underlines or italicises a called use case's name), which records the source and stays. `IO-53` already says each citation in a use case's text is written as IO-65 gives, so it stands. The 32 underlined phrases in 8 use cases (UC-48, UC-78 to UC-82, UC-85, UC-86) are brought in by the bracketing pass.

### A belongs-to edge
The foreman's reading, not yet ruled: a belongs-to edge sits in no sentence, so it is left uncited. No record of this draft says so.

### Moves
27 standing records have 43 edges moved:
- 33 uses edges to UL-9 move to `?ul-9`.
- The cites edges of ADR-81 and ADR-83 to ADR-61 move to `?adr-61`.
- ADR-83 and DD-29 to ADR-76 move to `?adr-76`.
- IO-46, IO-50, IO-51 and IO-53 to IO-65 move to `?io-65`; IO-64's own edge to IO-65 becomes `?io-65` in its successor.
- IO-46, IO-61, IO-66 and IO-67 to IO-56 move to `?io-56`.
- UC-76 §1, §2b to IO-64 move to `?io-64`.
- UC-78 §3 and UC-86 §2 to UI-26 move to `?ui-26`.
- UC-74 §7, §8 to BR-45 move to `?br-45`.

Edges between records of the proposal name each other's handles.

### Read and found standing
`ADR-81`, `ADR-85`, `UC-74` (§3 stays, by ruling), `UC-82`, `DD-29`, `IO-53`, `UL-15`, `UL-46`.

## (b) Size of the bracketing pass (re-measured)

Of 137 standing records, 94 hold uses or calls edges: 955 uses edges (576 held by a part, 379 by the whole record; 620 record-term pairs over 34 terms) and 32 calls edges in 8 use cases, 987 in all. None is bracketed today. By kind, the uses edges are: ADR 286 in 22 records, BR 91 in 20, DD 53 in 8, IO 107 in 13, UC 337 in 12, UI 45 in 7, UL 36 in 12.

The pass leaves out the standing features and user workflows (9 records). The remaining 34 standing records with no uses edge (7 ADR, 24 UL, 3 BC) are read by a subagent for a term used with no edge, as the ruling directs. This draft's eight successors are in the pass too; `?ul-9` holds no uses edge, as UL-9 did not.

## (c) What the service and recs-db would need (for a later plan)

- recs-db `RecordText` (`recs_db/lib/recs_db/record_text.ex`): `@edge`/`edge_names` and `@cites_line` read `[[name][words]]`. With that, `check_handles` (`record_in_file.ex:159`) checks a handle in that form, and a data description's cites line accepts it.
- recs-db `fill_line`: leave an edge written as described as the text holds it. It does so today only because the regex misses the form.
- Service `Handles` `@edge` (`service/lib/recs_service/handles.ex:3`): replace a handle in `[[?h][words]]` and keep the words.
- Service `EdgeMoves` `@cited` (`edge_moves.ex:8`), `rewrite` and `undo`/`turn_text`: move the identifier, never the words. An as-of read undoes the move the same way.
- No rule checks that a record's edges and its text's brackets agree, in either direction. `service/priv/rules/` has none, and `change.ex` `check_cites` checks the edges' shape only. TRF-101's offline check covered CITES alone. Candidate check: each uses and calls edge is bracketed in the text of the part that holds it, and each bracketed identifier is one of the record's edges. Whether it is a write rule or a recs-db check is the record keeper's call.
- The bracketing pass needs a generator like `cite-each-edge/generator.py`, plus a subagent per record for terms used with no edge.

## (d) Questions

1. "Set aside" is the heading in `?ui-26`, from the ruling's own words; no term defines it. Is it the heading the record keeper wants?
2. `?ul-9` reads "by its identifier and the words a sentence says for it". Is that the wording, and should UL-9's successor take uses edges of its own now (Reference, Record name, Section, Identifier), or wait for the pass?
3. In `?io-65` and `?io-64` the grammar names the new form `described`, with a part `description`, which is org's word for a link's text and the word IO-65 already used. Agreed?
