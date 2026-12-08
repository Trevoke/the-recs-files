# The write rule of `BR-82: No two terms of one bounded context are spelled alike` — design

Source: `BR-82: No two terms of one bounded context are spelled alike` (examples 1 to 7), `UC-101 §2b1: Send a proposal`, `UC-109 §5b1: Agree to a proposal`, `UI-34: The reply that tells the record keeper why a write rule refused a change`, `ADR-115 §Decision: Each term and each bounded context is a record of its own`, and `rework.org`, "Categories and identifiers", the UW-4 sub-items (2026-12-07) and the code to-do "the write rule refusing a term spelled like a standing term of the same bounded context".

No record changes. Every decision below is implementation-level: the records settle what is refused and when.

## What the records settle

- Two terms spelled alike, whatever their case, never stand in one bounded context (`BR-82`, rule line; rework.org: "Offer" and "offer" clash).
- A new term and a successor of a term are the same refusal (`BR-82` §2, §4; rework.org: "a rename is a new term").
- Another bounded context may have the spelling (`BR-82` §3; `BR-75: A term belongs to one bounded context` §4).
- A proposal that supersedes the term holding the spelling may take the spelling (`BR-82` §5).
- Of two open proposals taking one spelling, the second is refused at acceptance (`BR-82` §6), so the rule runs when a proposal is sent (`UC-101 §2b1`, propose and revise) and when it is accepted (`UC-109 §5b1`).
- The refusal reaches the record keeper as `UI-34` gives; the service's part is the rule's rows, which recs-db already prints generically (`recs_db/lib/recs_db/cli.ex`, `refused/4`). No change to recs-db.

## What the code holds today (read 2026-12-07, `congruence` at 6a2623b)

- A term is a `:Record:UL` node; its spelling is its `title` (`UL-15: Term` is titled "Term"; `DD-40` gives a proposed record a title). Its bounded context is the `:Record:BC` its `BELONGS_TO` edge names (`ADR-115 §Decision`; `priv/rules/a_term_belongs_to_one_bounded_context.cypher`).
- A status is the latest `StatusChange` at or before `$version`: Proposed, then Accepted or Abandoned; a standing record later Superseded or Retired.
- `RecsService.Writer` writes the change, then runs every `priv/rules/*.cypher` in the same transaction with `Proposals.params/7` plus `version`/`stamp`; any row refuses and rolls back. Every rule runs on every op (`propose`, `revise`, `agree`, `abandon`).
- At `agree`, `Proposals.write/3` has already set the proposal's records Accepted, the records they supersede Superseded, the retired ones Retired, and applied the held moves of edges, all at `$version`, before the rules run.
- At `revise`, a removed record is set Abandoned at `$version`; its `SUPERSEDES` edge stays. A replaced record is rewritten whole (title, edges, supersedes) by `RecordWrites.replace/3`.
- `a_term_belongs_to_one_bounded_context` reads `$cites` (the edges this change writes) and the records recorded at `$version`; at `agree` it finds nothing, as rework.org says.

## Approaches

1. **Graph-wide, from the proposal's terms (chosen).** Start from the terms the proposal holds that are live (Proposed; or, at `agree`, Accepted), follow each to its bounded context, and look for any other term there whose lowercased title equals it and that would stand once the proposal is accepted. Reads the graph after the write, so one query serves propose, revise and agree alike. Never refuses over a clash the proposal has no term in.
2. From `$cites` only, like `BR-75`'s rule. Sees only what this op wrote: blind at `agree` (`BR-82` §6), and blind to a revision that only removes a record (the converse of §5). Rejected.
3. Elixir-side check in `Proposals`. Breaks the pattern that every write rule is a Cypher file under `priv/rules/` returning rows. Rejected.

## The rule

File: `service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher` (the business rule's title in snake case, as every rule file is named).

Runs on every op, as every rule does; at `abandon` the proposal has no live record, so it returns nothing, and a proposal that proposes no record (a retirement alone) gives nothing either (checked on the scratch store).

- **The proposal's live records**: the records `$proposal` proposes whose status at `$version` is Proposed, or Accepted when `$op` is `agree`.
- **Replaced**: the records the live records supersede. **Retired**: the records `$proposal` retires.
- **A term that would stand once the proposal is accepted**: a live record of the proposal, or a record Accepted at `$version` that is neither replaced nor retired. At `agree` the second half alone already holds (the write has applied everything); the same expression serves both.
- **Clash**: for each live term `t` of the proposal, each other term `o` with a `BELONGS_TO` edge to `t`'s bounded context, `toLower(o.title) = toLower(t.title)`, that would stand.
- **Row** (one per term of the proposal that clashes): `record` (its id; the writer spells it as its handle where the op drew it), `title` (its spelling as written, so §7 names "offer"), `bounded_context` (the bounded context's id), `spelled_alike` (the ids of the terms it clashes with, in identifier order). recs-db prints the row's keys; the agent writes the `UI-34` reply from it.

Two terms of one proposal spelled alike in one bounded context each get a row (each names the other).

The draft Cypher (in the plan, Tasks 2, 3 and 5) was run on a scratch store with relate 1.2.0 (2026-12-07): nested `CALL (n) { ... }` inside `CALL (p) { ... }`, `CALL (live) { ... }` importing a list, `collect`, and `toLower` all work; it found the clash of a successor "offer" with a standing "Offer", found none once the proposal also held a live successor of "Offer", and found it again once that successor was Abandoned.

## Case

`toLower` in relate 1.2.0 lowercases letter by letter, Unicode included: `toLower('ÉCU Straße')` is `écu straße`, while `toUpper('straße')` is `STRASSE`. So "Straße" and "STRASSE" are not spelled alike under `toLower`. `BR-82` §7 holds; whether "whatever their case" includes such full case folding is not settled (listed as open). The fact is new to the knowledge base, which has no entry on relate's string functions; the plan's Task 1 adds one.

## Known limit

A proposal that supersedes a bounded context and proposes a term in the successor holds the moves of the standing terms' `BELONGS_TO` edges until `agree`. At propose and revise those standing terms still point at the old bounded context, so a clash with them is found only at `agree` (where the moves are applied before the rules run). No example of `BR-82` covers it; the acceptance check keeps the rule whole.

## Comments

The rule file carries citations only: `BR-82: No two terms of one bounded context are spelled alike`, `ADR-115 §Decision: Each term and each bounded context is a record of its own`, `UC-101 §2b1: Send a proposal`, `UC-109 §5b1: Agree to a proposal`. Each test carries the citation of the `BR-82` example it plays out (`# BR-82 §2: No two terms of one bounded context are spelled alike`), as `a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs` does.

## Testing

`service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`, against a real `relate serve` (`RecsService.RelateCase`): each example 1 to 7 at propose, at revise, and at agree where the example's outcome can differ there; plus a retirement that frees the spelling, two alike terms in one proposal, an abandon after a clash, and a clash already in the store that the proposal has no term in.

## Open

- Whether "whatever their case" covers full case folding (ß and SS), which `toLower` does not.
