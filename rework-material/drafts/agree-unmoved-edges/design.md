# Design: refusals by handle, agreement with unmoved edges, proposals by source record

Records read from the live store (`recs_db/recs-db`, 2026-12-06). Code read in
`.worktrees/after-migration` at 4b69121. Nothing was proposed or committed.

## A. A refusal names a record of the refused proposal by its handle

Records that bear (agreed in `TRF-100: Name a record of a refused proposal by its handle`,
carried forward by TRF-101):

`IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`
(successor of IO-54, which superseded IO-42)
- refused: "each value in it that is an identifier the service drew for a handle of the proposal written as that handle"; the last example gives `"record": "?renew"`.

`UI-25: The reply that tells the record keeper why a write rule refused a change`
(successor of UI-11)
- names a record the refused change proposes under a handle "by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written".

`IO-57: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves`
- "A refusal of the service that names a handle, or a retired record's identifier, recs-db points at the line of that record's heading."

What the code does now:
- `service/lib/recs_service/writer.ex:43-47` hands `Rules.check`'s rows to the reply unchanged. `service/lib/recs_service/rules.ex:14-27` rewrites only `version`/`at` values (`spell/1`). The ids drawn for handles (`proposals.ex:8` for a proposal, `proposals.ex:34` for a revision, kept in `done.answer.ids`) never reach the rows, so a 409 names `UC-91`, not `?renew`.
- `recs_db/lib/recs_db/cli.ex:415-425` (`refused/3`) prints the rule's file name and each row as raw `key: value` pairs; it already adds `file:line` where a value is a key of `headings` (`proposal_file.ex:397`), which never fires today because the service sends no handles.

What changes:
1. Service: `Writer` passes the inverted `done.answer.ids` (identifier to handle) into `Rules.check`; `spell` writes each string value, and each member of a list value (`successors`), that is a drawn identifier as its handle. Agreement and abandonment draw nothing, so their rows are unchanged.
2. recs-db: `ProposalFile.read` also returns each handle's title (it already reads it, `proposal_file.ex:391-397`); `refused/3` writes a handle value as `?renew: Renew a loan`, or `?renew §3: Renew a loan` where the row carries a `part`, and keeps the `file:line` pointer.
3. Tests: a propose refused by `a_proposals_records_rest_only_on_standing_records_and_on_one_another` names `?renew` in its row (service/test/rules/..._test.exs); a recs-db test renders it with the handle, title and line.

Gap, not in this scope: UI-25 also gives the rule by the business rule's record name, one sentence per finding, and the closing "The records are as they were. Back to ..." line; recs-db prints none of these. Listed as open.

Drafts: none; the records are agreed.

## B. Agreement to a proposal checks for unmoved edges

rework.org, 2026-12-06: "Agreement to a proposal checks for unmoved edges: it is refused while a standing record has an edge to a record the proposal supersedes and the proposal holds no move of it."

Records that bear, and what they already say:

`UC-83 §4, §4a2, §5b, §5c: Agree to a proposal`
- §4: the agent validates the proposal against the standing records.
- §4a2: the record keeper may agree to accept a proposal that does not hold; continue at 5.
- §5b: a write rule refuses the acceptance; the agent replies as UI-25 gives.
- §5c: refuses an edge of a record *of the proposal* to a record that no longer stands; says nothing of a standing record's edge.

`UC-80 §2, §2b: Validate a proposal against the standing records`
- §2b: a move of an edge found at 2 is not in the proposal; the agent replies as UI-23 gives; the use case fails. This is the agent's validation, which §4a2 of `Agree to a proposal` lets the record keeper override.

`ADR-81 §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place`
- "a proposal that lacks one is refused at its validation" (the agent's), and "agreeing to the proposal is refused while one [record of an open proposal] names a record that no longer stands". Nothing says agreement is refused for a missing move.

`BR-45: An updated edge goes to the successor and sections that carry what its record rests on` says where a move goes, not that agreement needs one. `BR-48: A proposal's records rest only on standing records and on one another` covers only records of the proposal. `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` words the agent's reply; the service's refusal goes through `UI-25`.

So no record says it, and the code does not do it.

What the code does now: `service/lib/recs_service/proposals.ex:96-146` (agree) accepts the records, supersedes (`:113`), makes the held moves (`Moves.agree`, `:115`; `proposals/moves.ex:177-190`), retires, and hands `supersedes` and `held` to the rules (`:144`, `params` at `:232`). No rule in `service/priv/rules/` looks for a standing record's edge left on a record the proposal supersedes.

What changes:
1. Records (draft `proposal.org`, beside this file): a business rule `?unmoved-edge` "A proposal moves each edge of a standing record to a record it supersedes", and a successor of `Agree to a proposal` that cites it at 5b1; the calls of UC-48 §2b1 and UC-78 §4 move to it. No UI record changes: §5b already replies as UI-25 gives.
2. Service: one rule file, named from the agreed title, run when `$op = 'agree'`: for each `{new, old}` in `$supersedes`, each cites/uses/calls/imports/belongs_to edge (from the record or one of its parts) to `old` whose record is Accepted at `$version`. It runs after `Moves.agree`, so a held move has already shifted its edge; a record this proposal supersedes is Superseded at `$version` and a record of another open proposal is Proposed, so both drop out. Rows: record, part, rel, superseded, successor.
3. Tests: one per example of the business rule, in `service/test/rules/`.

Dry run of the draft:
```
$ ./recs-db check form ../rework-material/drafts/agree-unmoved-edges/proposal.org
The change would be applied; nothing was written.
```

## C. recs-db lists open proposals, each by its source record

rework.org, 2026-12-06, line 145: "recs-db lists open proposals, each by its source record: the one record that is the source of the proposal (record keeper, 2026-12-06, on the word "source record")". Line 147, the same day, says "The word for that record is not yet agreed"; line 145 reads as the later agreement.

Records that bear:
- `UC-83 §1: Agree to a proposal`: the record keeper asks the agent for a proposal to agree to.
- `UC-78 §1: Review a proposal`: the record keeper asks the agent for a proposal.
- `UL-40: Proposal`: one or more record changes submitted together for the record keeper's agreement.
- `DD-27: A proposal is its title, the records it proposes, the records it would retire and the edges it moves` and `IO-57` (above): neither names one record of a proposal as its source.
- No record says what `recs-db proposals` prints; the code cites `ADR-78 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`.

What the code does now: `recs_db/lib/recs_db/cli.ex:122-128` prints `TRF-7: Title (proposes N, retires M)` from `service/lib/recs_service/reads.ex:540-558` (`GET /proposals`, `web.ex:91-96`), which counts records, retirements and moves.

What changes: the term `Source record` (draft `../source-record/proposal.org`). Everything past it waits on which record is the source record: where it is named (IO-57, IO-55, DD-27 successors if the proposal file names it), how the service holds and returns it, and a UI record for the list.

Dry run of the draft:
```
$ ./recs-db check form ../rework-material/drafts/source-record/proposal.org
The change would be applied; nothing was written.
```

Question (framed in the report): which record of a proposal is its source record.
