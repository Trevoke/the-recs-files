# The code after the bracketing pass: design

Source: `TRF-116: Cite in double brackets each term a record uses and each use case it calls`, accepted 2026-12-07T17:25:18Z; `rework.org`, "[ ] Code after the bracketing pass" and the sub-items of "A record's text cites a term in brackets". Records read from the live store with `recs-db show|proposal|lineage|cited-by` on 2026-12-07. Code read on branch `congruence` at 50c676c. Nothing here is a record; no record change is proposed.

Status: open questions Q1-Q5 below are the record keeper's. The design names the default each task would take and marks where it waits on one.

---

## What the records make the code do

| Record | What the code must do |
|---|---|
| `BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls` (cited by `UC-99 §2b1: Send a proposal`, whose reply is `UI-34: The reply that tells the record keeper why a write rule refused a change`) | A new write rule: a propose or a revise is refused while a record it writes has a uses or calls edge that its text does not cite. Examples 1-9 are its tests. |
| `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` | A record's member `"parts"` is `"sections"` (same items: kind, key, text, stakeholder). Service reads it, recs-db sends it. |
| `IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` | A refusal row's column `"part"` is `"section"`. Rules return it; recs-db reads it to name a section of a handle (`?renew §3: Renew a loan`, `UI-34`). |
| `IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text` | Grammar rule `section-key` for `part-key`. Nothing in recs-db names it: `RecordInFile.citation/1` splits on `" from "`. No change. |
| `DD-38: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports` | Lean field `fromSection` for `part`. No Lean is compiled; `rework-material/lean/` has no `part : Option String`. No change. |
| `BR-81: A proposed record's text cites in double brackets only records it has an edge to` | Same rule as `BR-59` had; its rule file only changes its citation. Its `$brackets` parameter is the precedent `BR-60` extends. |

### `BR-60`, read rule by rule

Its rule, as the store holds it (brackets taken out): a proposal is made, or revised, only while the text of each record it proposes cites in double brackets, outside a block, each term and each use case that record has a uses or calls edge to: in the section the edge goes from, or anywhere in its text where the edge goes from the whole record. A term counts as cited where the words of a call's double brackets in that section say it, and where a use case's field says it.

- Only records the change writes are read: a propose's records, a revise's added and replaced records (example 6). A standing record is never read (example 7); an agree or an abandon writes none.
- Only USES and CALLS edges. BELONGS_TO, CITES, IMPORTS, SUPERSEDES are not this rule's (rework.org 2026-12-07: a belongs-to edge is not cited).
- Edge from a section (a `Part` node with key k): a bracket naming the target inside that section's text, outside a block (examples 3, 4). Edge from the whole record: a bracket anywhere in the text outside a block (examples 1, 2, 5).
- A call's words: a bracket `[[UC-n][words]]` in the same scope, where the scope also holds a CALLS edge to UC-n, whose words say the term (example 8). Only uses edges can be covered this way.
- A field: one of `IO-76`'s seven fields (actor, scope, level, precondition, trigger, minimal_guarantee, success_guarantee) says the term (example 9). An interest's stakeholder name does not count (rework.org 2026-12-07); the service never reads it for this rule.
- Refusal row: `record`, `section` (null for a whole-record edge), `rel`, `cited`; the examples name the record, its step and the term or use case.

## Approaches weighed

1. **Elixir extracts the facts, a Cypher rule file decides** (chosen). `BR-59`'s precedent: `EdgeMoves.names/1` reads the brackets, `Proposals.params/7` passes them as `$brackets`, `priv/rules/*.cypher` decides against the edges in the graph. The new rule needs three facts the graph does not hold: each bracket's section, each bracket's words, and what the fields say. The params carry them; the edges and titles come from the graph. Every write rule stays one file under `priv/rules/`, refused as `IO-77` gives.
2. Compute the uncited edges in Elixir and hand Cypher a ready list. The rule file would be a pass-through, and the decision would leave `priv/rules/`, where `ADR-104: Hold the write rules in the records service` and every other rule put it.
3. Write each bracket into the graph as a node at write time and match it. A schema change for one rule; nothing else reads them. Rejected (YAGNI).

## Design

### Bracket facts (service, `EdgeMoves`)

A function beside `names/1` gives, for one written record, each bracket outside a block as `%{"record", "cited", "section", "words"}`:
- one scan of the whole text gives each bracket with `section` nil;
- one scan of each section's text (`record["parts"]` today, `"sections"` after Task 2) gives each bracket with `section` its key;
- `words` is the bracket's description, lowercased, every run of non-letters made one space, padded with a space each side (`" renews the loan "`); nil for a bracket with no words.
Fields: each of the record's `fields` values normalised the same way, as `%{"record", "words"}`.
Both use the same `@cited` regex and `blocks/1` `names/1` uses, and the same identifier/handle filter.

`Proposals.params/7` passes them in `"brackets"` (each entry gaining `section` and `words`) and a new `"fields"` entry. `BR-81`'s rule takes `DISTINCT r.id, b.cited` so its rows do not repeat now that one name can come back once per scope.

### The rule (`priv/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher`)

For each `r` whose id is in `$ids + $revised`: each edge `e` of type USES or CALLS from `r` (scope: whole) or from `(r)-[:HAS_PART]->(p)` (scope: p.key) to `t`. It is cited when any of:
- a `$brackets` entry for `r`, cited `t.id`, whose `section` is `p.key` (section scope) or any value (whole scope);
- `e` is USES, and a `$brackets` entry for `r` in the same scope has `words` containing `' ' + toLower(t.title) + ' '` and names a record the same scope has a CALLS edge to (Q1 decides the match);
- `e` is USES, and a `$fields` entry for `r` has `words` containing the same (Q2 decides for a section-held edge).
Uncited edges return `record, section, rel, cited`, in the identifier order the other rules use. Rows are spelled back to handles by `Rules.spell/2` as now.

### The JSON members (`IO-80`, `IO-77`)

- Service `Change`: reads `"sections"` where it read `"parts"`; a malformed path is `change.records[i].sections[j]`. Its problem texts "a part is an object" and "parts are a list" are reply wording (Q4).
- Service rules: `AS part` becomes `AS section` (and the ORDER BY) in `a_proposals_records_rest_only_on_standing_records_and_on_one_another`, `a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes`, `a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to`, `citing_part_exists`.
- recs-db: `RecordInFile` sends `"sections"`; `CLI.titled/4` reads `row["section"]`.
- Internal names (`:Part` label, `HAS_PART`, `"part"` in a normalised cite, `record.parts` in `EdgeMoves`, the rule name `citing_part_exists`) and the read replies (show, context, search, cited-by, the agree answer's `attention`) are held by no IO record; they stay (Q5).

## Tasks

1. **Repoint the code's citations.** 305 comment citations in `service/` and `recs_db/` (lib, test, priv/rules); every one names a record no longer standing. 303 name 48 records `TRF-116` superseded (most: `IO-68`→`IO-81` 26, `ADR-78`→`ADR-107` 24, `IO-53`→`IO-76` 19, `ADR-83`→`ADR-111` 18, `ADR-66`→`ADR-96` 17, `ADR-81`→`ADR-110` 17); 2 name records superseded twice: `BR-40` (`priv/rules/a_term_belongs_to_one_bounded_context.cypher`) → `BR-75`, `UC-83 §5a` (`priv/rules/a_move_of_an_edge_acts_on_a_standing_record.cypher`) → `UC-98 §5a`. Section keys checked unchanged for every cited BR, UC and DD pair; titles change for some (`ADR-79`→`ADR-108` "kind"→"category", `ADR-69`→`ADR-99`, `IO-53`→`IO-76`, `IO-70`→`IO-83`), so each line is rewritten with the successor's record name and each site's claim checked against the successor's section, as `0b583b5` did for `TRF-114`. Mapping: for each record `recs-db proposal TRF-116` lists, the "Supersedes" line of `recs-db show`.
2. **`"parts"` → `"sections"` in the proposal JSON** (`IO-80`): `Change`, `RecordInFile`, both suites' drafts (about 60 test lines), `relate_case.ex` helpers.
3. **`"part"` → `"section"` in a refusal row** (`IO-77`): four rule files, `CLI.titled/4`, the tests asserting `"part"` in rows.
4. **Bracket facts**: the `EdgeMoves` function and its unit tests; `params/7`; `BR-81`'s `DISTINCT`.
5. **The `BR-60` rule** with one test per example 1-9 under `service/test/rules/`, each cited `BR-60 §n` above it; plus a whole-record call-words case.
6. **Fixtures** (same commit as 5, so the suite never goes red on main): see below.
7. **Item 3 check**: nothing to change for `section-key` or `fromSection`; recorded here.

## Test fixtures the new rule would refuse

Every writer test runs every rule, so a fixture that proposes a uses or calls edge with no bracket is refused. Read statically (not run), 14 tests in 5 files:
- `service/test/recs_service/reads_test.exs`: 10. `seed/1` (7 tests) makes `?rule` use `UL-1` with text "Text of ?rule"; three `check_citations` tests (lines 195, 203, 211) make `?rule` use `@t1` with no text.
- `service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs`: 1, "a term Mara's use case uses is superseded first" (`uc_citing("UL-1", "USES", "2")`, step text "x"). The CALLS case already expects a refusal and finds its own rule's rows, so it passes.
- `service/test/recs_service/proposals_test.exs`: 1, "an agreement answers each use case that calls what it superseded" (CALLS from step 2, text "x"); a second, "handles are replaced in text, parts and edges", if a bare `[[?term]]` does not count (Q3).
- `service/test/recs_service/web_test.exs`: 1, "named reads answer by path".
- `service/test/recs_service/writer_test.exs`: 1, "a citation may be a use of a term, a call or an import".
Not affected: the `BR-81` tests, `edge_moves_agree_test.exs` (its texts bracket their edges), migration tests (no rules run), recs-db tests (no service).

The design gives each such fixture a text that cites its edge (`[[UL-1][term]]` in the section or record that holds it), so fixtures conform to `BR-60`; no rule is switched off in tests. Task 5's first step runs the suite with the rule in place and lists the refused tests, confirming or correcting this count.

## Open questions (for the record keeper)

- **Q1.** How do a call's words, or a field, "say" a term? `BR-60` example 8 has "renews the loan" say "Loan", example 9 "Borrower" say "Borrower". Candidates: the term's title, case ignored, as whole words; or also its inflected forms ("loans", "borrowers"), which rework.org's `[[EX-13][lend]]` suggests a sentence uses. No record settles it.
- **Q2.** Does a use case's field count for a uses edge held by a section (a step), or only for a whole-record edge? The rule sentence names no scope for the field; example 9 is a whole-record edge.
- **Q3.** Does a bracket with no words (`[[UL-1]]`) cite a term? `IO-81` writes a term with words; `BR-60` asks only that the text cite it in double brackets.
- **Q4.** The malformed reply's problem texts that say "part" ("a part is an object", "parts are a list"): the foreman drafts their wording for agreement (rework.org 2026-12-06); candidate "a section is an object", "sections are a list".
- **Q5.** Do the read replies' `"parts"`/`"part"` members, the agree answer's `attention` `"part"`, the `:Part` label and the rule name `citing_part_exists` follow the rename? No IO record holds them; rework.org leaves whether a rename reaches the code to `UW-4: Rename a term`'s open question.
