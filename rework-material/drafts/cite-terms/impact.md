# Cite each term where a sentence uses it: impact

Draft of 2026-12-06 for rework.org's three lines starting "A record's text cites a term in brackets" (3b0ab8f). `proposal.org` beside this file passes `./recs-db check form` ("The change would be applied; nothing was written."). Measured against the live store at 127.0.0.1:4790, GET reads only.

## (a) Sentences the ruling falsifies, and their replacements

### `ADR-61: A record's text cites each of its edges without the record name of the record it names` -> `?adr-61` (source record)

No standing record says outright that uses edges stay out of the text. ADR-61 says each edge is written "where the text cites it", which leaves a term's uses out. TRF-101 then brought only CITES edges into the text (`cite-each-edge/generator.py` checks `rel == 'CITES'` alone). That practice is what leaves uses edges out. The successor's title gains ", and a term with the word its sentence says".

- Context, before: "In org mode, text in double brackets ends where its brackets close."
  after: "In org mode, text in double brackets ends where its brackets close, and a link may carry a description after its target."
- Context, added: "A record's sentences also use terms, each use one of its uses edges, and a sentence says a term in whatever form it needs: lend, lent, a loan. Held as an edge alone, a use names no sentence that makes it, and a sentence that still says a renamed term's old word reads as if it said the new one."
- Context, options, added: "A term's uses could be held as edges alone; or each could be cited where its sentence uses it, with the word the sentence says."
- Decision, added: "We will write each uses edge where a sentence uses the term, in double brackets, with the term's identifier and, as its description, the word as the sentence says it, and recs-db will show that word. A record that uses a term has a uses edge to it."
- Consequences, before: "The text a reader is shown names each record it cites by its record name. ... a search for its identifier finds each citation of it."
  after: "The text a reader is shown names each record it cites by its record name, and each term it uses by the word its sentence says. ... a search for its identifier finds each citation of it, and each sentence that uses it."
- Consequences, added (ruling 2): "A uses edge moved to a term's successor keeps its word. A sentence that still says a renamed term's old word is an invalidated sentence, replaced by a successor of the record that holds it, in the proposal that renames the term, as [[ADR-85 §Consequences]] gives."

### `IO-65: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets` -> `?io-65`

- Grammar: gains `used = "[[" name "][" word "]]"` and `word = 1*((VCHAR except "[" and "]") / SP)`. Parts gain "word: in a uses edge, the term as the sentence says it, in whatever form the sentence needs. It has no default."
- Writer, before: "writes no record name, title or description in it."
  after: "writes each uses edge where a sentence uses the term, as used gives, on one line, and a uses edge to each term a sentence uses ...; writes no record name, title or description in an edge written as cited gives."
- recs-db, before: "the service replaces a handle in it with the identifier it draws for that handle;"
  after: "... and leaves a word as it is;"
- recs-db, before: "writes each edge where the text cites it with the citation of the record it names as its description"
  after: "writes each edge written as cited gives with the citation of the record it names as its description, and each written as used gives as the text holds it"
- Service, before: "rewrites its name and sections, wherever the text cites it, to the record and sections the edge moves to, as [[ADR-81]] gives."
  after: "... as [[ADR-81]] gives, and never rewrites a word." (ruling 2)
- Examples: a new one, `The library [[EX-13][lent]] the book to Ola on 1 October.`, shown after the edge moves to `EX-21: Lend` with the word unchanged. The proposal-file example becomes `A [[?loan][loan]] lasts as long as [[?loan-period]] says.`
- The edge to ADR-61 §Decision now names `?adr-61 §Decision`.

### `IO-56: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` -> `?io-56`

- Example "a new term", before: `The last day on which a ?quote can be accepted.` / "Its text and its USES name the term its file heads ?quote; the service replaces both with the identifier it draws for ?quote."
  after: `The last day on which a [[?quote][quote]] can be accepted.` / "Its text cites the term its file heads ?quote where its sentence uses it, with the word quote, and its USES names it; the service replaces the handle in both with the identifier it draws for ?quote, and leaves the word as it is."
- The example is now wrapped in `#+begin_example`. Outside a block, `[[?quote][quote]]` would be read as an edge to a handle that heads no record of the file. Once recs-db reads the used form, it would refuse the file for that.
- Its two citations of IO-65 become `?io-65`. Nothing else changes.

### Moves in the proposal (the edges only, no successor)

The edges of `ADR-81` (Context) and `ADR-83` (Decision) to ADR-61 §Decision move to `?adr-61 §Decision`. The edges of IO-46, IO-50, IO-51, IO-53 and IO-64 to IO-65 move to `?io-65`. The edges of IO-46, IO-61, IO-66 and IO-67 to IO-56 move to `?io-56`.

### Read and found standing (not falsified)

- `ADR-81: Move each edge that says what a record rests on to the successor of the record it names, in place`: it rewrites "the record's text where it cites that edge". It says nothing about a word, and "A record whose edges only move takes no successor" still holds. The rename case is ADR-85's.
- `ADR-85: Every change to what an accepted record says supersedes it`: its Consequences already carry ruling 2 ("where its edges point, wherever its text cites them too, are the only things about it that change"; "An invalidated sentence held in an accepted record is replaced by a successor").
- `BR-45: An updated edge goes to the successor and sections that carry what its record rests on`, example 3: the successor is `EX-13: Loan`, which keeps the word, so moving the edge with no successor is right under the ruling.
- `UC-74: Find what a proposal changes` §5-§7 and `UC-82: Supersede an accepted record`: the ruling rests on them as they stand. UC-74 §3 is raised under questions.
- `DD-29: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`: it says nothing about text.
- `UL-15: Term` and `UL-46: Edge`: not falsified.
- `IO-67`'s refused example: its text "A price offered." does not cite its uses of `?expiry`, but the example shows a refusal for another reason and says nothing about text. Left alone.

### Candidates left out pending a question (see (d))

- `ADR-76: Each term and each bounded context is a record of its own`, Consequences: "A term is cited by its record name." This is falsified if a bracketed term use is a citation (Q1). The replacement would be: "A term is cited by its record name, and a record's text cites it where a sentence uses it, with the word the sentence says."
- `IO-64: A data description's text is a line citing its edges ...`: "one line before it that cites each of its CITES and IMPORTS edges". A data description's sentences are docstrings inside its Lean block, and no edge is read there (Q2).

## (b) Size of the bracketing pass

Standing records: 137. Of them, 94 hold uses edges, 955 uses edges in all: 576 held by a part and 379 by the whole record. That is 620 distinct record-term pairs over 34 terms. None is cited in brackets today.

| Kind | Records with uses edges | Uses edges |
|---|---|---|
| ADR | 22 of 29 | 286 |
| BR | 20 of 20 | 91 |
| DD | 8 of 8 | 53 |
| IO | 13 of 13 | 107 |
| UC | 12 of 12 | 337 |
| UI | 7 of 7 | 45 |
| UL | 12 of 36 | 36 |

43 standing records hold no uses edge: 7 ADR, 24 UL, 3 BC, 5 F and 4 UW. Whether any of them uses a term without an edge ("a record that uses a term without an edge gets one") cannot be measured without reading each one. Most-used terms: Record (121), Proposal (112), Agent (85), Standing record (53), Edge (50), Record keeper (41), Successor (38), Retired (36).

Each of the 94 records takes a successor in the pass, every edge into them moves, and each pair needs at least one place in the text, possibly several.

## (c) What the service and recs-db would need (for a later plan)

- recs-db `RecordText` `@edge`/`edge_names` and `@cites_line` (`recs_db/lib/recs_db/record_text.ex`): read `[[name][word]]` as an edge. Today the regex misses it, so `check_handles` (`record_in_file.ex:159`) never checks a handle in that form.
- recs-db `fill_line` (`record_text.ex`): leave a used edge as the text holds it. It does so today only because the regex misses the form, so a test is needed.
- Service `Handles` `@edge` (`service/lib/recs_service/handles.ex:3`): replace a handle in `[[?h][word]]` with its drawn identifier and keep the word.
- Service `EdgeMoves` `@cited` (`service/lib/recs_service/edge_moves.ex:8`), `rewrite` and `undo`/`turn_text`: rewrite the identifier of a moved uses edge in `[[UL-n][word]]` and never the word. An as-of read must undo the move the same way. Today a move would leave the text naming the superseded term.
- No write rule checks that a record's edges and its text's bracketed edges agree, in either direction, so uses edges are not exempted anywhere. `service/priv/rules/` has no such rule, and `change.ex` `check_cites` checks only the edges' shape. The one check was offline, in TRF-101's generator, and covered CITES only. Candidate check: each USES edge held by a part, or by the record, has a bracketed citation of its target in that part's text, and each bracketed identifier is an edge of the record. Whether it is a write rule (ADR-74) or a recs-db check is the record keeper's call.
- The migration's `@edge_types` and the loop and unmoved-edge rules already treat USES like the other edges. No change there.
- The bracketing pass itself needs a generator like `cite-each-edge/generator.py` that places each pair in its sentence.

## (d) Questions

1. `UL-9: Citation` is "a reference to a record by its record name". A bracketed term use is shown as a word, not as the term's record name. Is a term use in brackets a citation, which would need a successor to UL-9, or a reference (`UL-28: Reference`)? The answer decides whether ADR-76's "A term is cited by its record name" is falsified, and whether "cites" is the right verb in `?adr-61`.
2. `IO-64` data descriptions: 8 standing data descriptions hold 53 uses edges, and their sentences are docstrings inside the Lean block, where no edge is read (`IO-32`, `IO-65`). Should the line before the block also cite each USES edge, should docstrings bracket terms (narrowing the block rule), or should data descriptions hold no uses edges?
3. The ruling says "as it cites every other edge". Calls edges are not bracketed today: UC-82 §3-§5 marks a called use case by an underlined phrase and the edge. A term's BELONGS_TO is not cited in its text either. Do calls and belongs-to edges come under the same rule, or stay as they are?
4. Should this proposal's own successors already bracket their term uses? They are drafted without brackets, like every standing record until the pass. Until the service changes in (c), a bracketed handle would not be replaced and a bracketed identifier would not move.
5. `UC-74 §3: Find what a proposal changes` reads "The agent vets that list, keeping each record that bears on the proposal". Ruling 3 makes what is related the record keeper's to determine. Is §3 invalidated (the record keeper vets), or does the record keeper's determination come when they review the proposal?
6. `BR-45` holds no example of a renamed term. Is one wanted ("The one where the used term is renamed": the using record takes a successor)? Adding it supersedes BR-45, and the case belongs to UC-74 §5-§7 rather than to BR-45's rule about edges.
7. The bracketing pass: should it be one proposal of 94 successors, as TRF-101 was? Are the standing features and user workflows (9 records, no uses edges) in it, given they are no longer drafted?

Also open: `UW-4: Rename a term` still stands, while a rename is now an ordinary proposal by ruling 2, as UW-2 became one.
