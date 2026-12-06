# A refusal names a record of the refused proposal by its handle, and agreement is refused while a standing record's edge stays on a record the proposal supersedes: Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-executing-plans (or recs-subagent-driven-development) to implement this plan task-by-task.

**Goal:** The service writes each identifier it drew for a handle of the refused proposal as that handle in a refusal's rows, and recs-db names that record by its handle and its title, and a section of it by the handle, the section and the title, pointing at its heading in the proposal file; then, once the record keeper answers the questions below, recs-db gives the whole reply `UI-25: The reply that tells the record keeper why a write rule refused a change` gives. Part 3: the service refuses to accept a proposal while a standing record keeps an edge to a record the proposal supersedes and the proposal holds no move of it (`BR-57: A proposal moves each edge of a standing record to a record it supersedes`).

**Architecture:** `RecsService.Writer` already holds, after `Proposals.write`, the identifiers drawn for the change's handles (`done.answer.ids`). It hands their inverse to `RecsService.Rules.check`, which writes every string value of a row, and every member of a list value, that is one of those identifiers as its handle. recs-db's `ProposalFile` returns each handle's title beside each heading's line, and `CLI.refused/3` writes a handle with its title. The rest of `UI-25`'s reply (the rule by its business rule's record name, one sentence per finding, the closing line) is Part 2, gated on the questions. Part 3 adds one write rule, a Cypher file in `service/priv/rules/` run on every record change and finding rows only when `$op = 'agree'`; it runs after `Proposals.write` has made the agreement's moves (`proposals.ex:96-146`), so a held move has already put its edge on the successor.

**Tech Stack:** Elixir 1.19 / OTP 28, ExUnit; the records service (`service/`, Boltx over Bolt to `relate serve`, Relate 1.2.0); recs-db, an escript (`recs_db/`).

Source: Parts A and B of `rework-material/drafts/agree-unmoved-edges/design.md`; Part B's records were agreed and accepted as `TRF-107: Refuse agreement to a proposal that leaves a standing record's edge on a record it supersedes` (2026-12-06T15:19:34Z). Code read in `.worktrees/after-migration` at 4b69121. Records read from the live store with `recs-db show|cites|cited-by` on 2026-12-06.

---

## How to Speak

The ubiquitous language is in the records database, read with `cd recs_db && ./recs-db show ID`. This plan's work touches these defined terms (as the store holds them on 2026-12-06):

- **Record** (`UL-1: Record`) — a short statement of one truth about a system, with an identifier and a title that states its substance.
- **Proposal** (`UL-40: Proposal`) — one or more record changes submitted together for the record keeper's agreement.
- **Record change** (`UL-39: Record change`).
- **Handle** (`UL-44: Handle`) — the name a proposal gives a record it proposes, until the record has an identifier.
- **Identifier** (`UL-25: Identifier`) — the part of a record name that tells one record from every other: its category's prefix, then what is unique to it in that category.
- **Title** (`UL-27: Title`) — the words that state what a record is about, which its heading carries after its identifier.
- **Record name** (`UL-29: Record name`) — a record's identifier and its title, together.
- **Section** (`UL-26: Section`) — a part of a record that a citation can refer to.
- **Citation** (`UL-9: Citation`) — a reference to a record by its record name, with any sections it means written after its identifier.
- **Version** (`UL-38: Version`) — the time a set of record and status changes is written together.
- **Edge** (`UL-46: Edge`) — what the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it names.
- **Superseded** (`UL-19: Superseded`); **Successor** (`UL-7: Successor`), **Standing record** (`UL-10: Standing record`), **Agent** (`UL-41: Agent`), **Record keeper** (`UL-6: Record keeper`).

Words the accepted records use as they use them, and no term: **write rule** (`ADR-74: Hold the write rules in the records service`), **business rule**, **refusal**, **refused**, **row** (`IO-60`'s `rows`), **drawn** (an identifier the service drew for a handle, `ADR-79`); **move of an edge**, **held** move, **moves** (`IO-55`, `BR-57`).

Names in code this plan introduces, each an implementation name and no term: the fourth argument of `Rules.check/4`, `handles` (identifier to handle); the key `handle_titles` of `ProposalFile.read/1` and `ProposalFile.read_revision/1` (handle to title); the rule file `a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher`, named after `BR-57`'s title in snake case as the other rule files named after a business rule are, and its columns `record`, `part`, `rel`, `superseded`, `sections`, `successors` (each already a column of another rule or a member of `IO-55`).

Use them exactly, in code, tests and commit messages. Coin nothing; where a task seems to need a word not listed here, stop and ask.

## Do Not Modify

- The records database at `/home/stag/.local/share/recs/store`, and the service running on port 4790 against it. No task restarts that service on this plan's code. Read records only with `cd recs_db && ./recs-db show|cites|cited-by|uses|lineage ID` in the main tree; never `propose`, `supersede`, `revise`, `accept`, `abandon` or `retire`.
- `rework.org`, `docs/`, `AGENTS.md`, `CONTRIBUTING.md`, `skills/`, `.claude/skills/`, `evals/`.
- `rework-material/drafts/`, this design included.
- `service/priv/rules/*.cypher`: no existing rule's query changes; only how its rows are written does (Task 1). Task 7 adds one file.

No record is written by an executor. If any task seems to require changing a record, STOP and raise it with the record keeper. The plan does not proceed around it.

## Reading List

Read before executing any task, in this order, with `cd recs_db && ./recs-db show ID`:

1. `UC-84 §2b1: Send a proposal` — a write rule refuses the proposal; the agent tells the record keeper each rule that refused it and what it found, as `UI-25` gives. Its callers: `UC-79 §6, §6b: Create a proposal`, `UC-81 §5, §5b: Retire an accepted record`, `UC-82 §5, §5b: Supersede an accepted record`, `UC-85 §4, §4b: Revise a proposal`.
2. `UC-86 §5b, §5b1, §5b2: Agree to a proposal` — a write rule refuses the acceptance; the reply as `UI-25` gives.
3. `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` — `refused`: "rows, what it found, each row an object of the rule's own columns, each value in it that is an identifier the service drew for a handle of the proposal written as that handle"; its last example, `"record": "?renew", "part": "3"`.
4. `UI-25: The reply that tells the record keeper why a write rule refused a change` — the whole reply; a record of the refused change named "by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written".
5. `IO-57: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves` — "A refusal of the service that names a handle, or a retired record's identifier, recs-db points at the line of that record's heading."
6. `IO-55: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves` — handles in what recs-db sends.
7. `ADR-79 §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws` — the service draws each number; a draft names each new record by a handle; a refused change draws no number.
8. `ADR-74 §Decision, §Consequences: Hold the write rules in the records service` — every rule runs in the service; recs-db holds none.
9. `ADR-70 §Consequences: Pass each version between the service and its clients as a string, to the nanosecond` — what `spell/1` already does to `version` and `at`.
10. `BR-48: A proposal's records rest only on standing records and on one another` and `BR-50: No citation joins a missing record or section` — the business rules of `UI-25`'s two examples.
11. `UI-28: The reply recs-db gives when a proposal is revised` — the one UI record that says "the reply recs-db gives" (see Question 1).
12. `rework.org` line 134 (record keeper, 2026-12-06): "A write rule's refusal names a record of the refused proposal by its handle, not by the identifier the service drew for it, so recs-db points at its heading in the proposal file."

For Part 3 (Task 7), also:

13. `UC-86 §4, §4a2, §5, §5b1, §6: Agree to a proposal` — the successor `TRF-107` accepted; its §5b1 now cites `BR-57`. §4a2 lets the record keeper agree past the agent's validation; the service's rules still bind at §5.
14. `BR-57: A proposal moves each edge of a standing record to a record it supersedes` — the rule and its four examples, one test each.
15. `ADR-81 §Decision, §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place` — which edges move, at the agreeing version.
16. `DD-28: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to` — a move is of a standing record's edge, so a record of the proposal itself takes none.
17. `BR-48: A proposal's records rest only on standing records and on one another` — the neighbouring rule whose query the new one follows (statuses before and at `$version`).

## Cataloged-Text Ordering

Tasks 4–6 write text a UI record holds (`UI-25: The reply that tells the record keeper why a write rule refused a change`). For each:

1. `UI-25`'s wording stands (accepted 2026-12-06T14:26:17Z); what it leaves open is settled first, at the record keeper's direction (Questions 1–4), by a record change through `recs-writing-records` where the answer changes a record.
2. The failing test asserts `UI-25`'s exact text, character for character, as its example gives it, with the example's identifiers and titles served by the test's fake service.
3. Only then is the implementation written to emit it.

Tasks 1–3 write no text a UI record holds: Task 1 changes the service's rows (`IO-60`); Tasks 2 and 3 keep recs-db's present row lines, which no record holds (see "Also open"), and write a handle in them as `UI-25` names one.

## Gates

- **Gate Q — the questions below.** Tasks 4, 5 and 6 wait on the record keeper's answers to Questions 1–4. Tasks 1–3 and 7 do not.

Order: Task 1, then Task 7 (service; its expected rows and counts assume Task 1), then Tasks 2 and 3 (recs-db, independent of the service's code: the fake service in recs-db's tests sends handles already); Tasks 4–6 in order once Gate Q opens, after Task 3. Task 7 is numbered last because it was added last; it runs second.

## Questions (Gate Q; not decided by this plan)

1. **Who gives `UI-25`'s reply.** `UC-84 §2b1: Send a proposal` and `UC-86 §5b1: Agree to a proposal` say "The agent tells the record keeper each rule that refused it and what it found, as `UI-25` gives". `UI-28: The reply recs-db gives when a proposal is revised` is the one UI record that is recs-db's own. No record says recs-db prints `UI-25`'s reply. Does recs-db print it whole, for the agent to pass on, or does recs-db give the rows and the agent write the reply?
2. **The rule by the record name of the business rule it holds.** `IO-60` gives a refusal's rule as "its name", the rule file's name. Of the 19 files in `service/priv/rules/`, 8 are named after a business rule's title in snake case; 11 are not (`identifier_form`, `identifier_unique`, `cited_section_exists`, `citing_part_exists`, `referenced_record_exists`, `supersedes_standing`, `status_move`, `one_status_change_per_change`, `revise_only_proposed`, `retirement_gives_reason`, `belongs_to_runs_from_term_to_bounded_context`, `a_move_of_an_edge_acts_on_a_standing_record`), and several hold no business rule at all (`identifier_form` cites `ADR-79`, `a_move_of_an_edge_acts_on_a_standing_record` cites `UC-83 §5a`, superseded by `UC-86: Agree to a proposal`). Which business rule does each rule hold, and where does recs-db learn its record name: the service sends it (a successor of `IO-60`), recs-db matches the name to a business rule's title, or otherwise? And what does the reply say for a rule that holds no business rule?
3. **One sentence per finding, for each rule.** `UI-25` gives two: `` `EX-8: The loan screen` cites `EX-9 §7: Lend a book`, which has no step 7. `` and `` `?renew §3: Renew a loan` cites `EX-12: Renew a loan`, which `EX-15: Renew a loan for a fixed period` superseded. ``. No record gives the sentence for the other rows: `BR-48` with a cited record in another open proposal (its example 2, "naming Ola's proposal"), retired (example 6, "the reason the rule was retired"), used or called rather than cited (examples 5, 7); `BR-57` (its example 2: "naming 'Return a book', the edge at its step 2, and 'Renew a loan'"), `BR-52`, `BR-47`, `BR-27`, `BR-28` (a chain), `BR-46`, `BR-49`, `BR-51`, `BR-54`, `BR-56`, and the unnamed rules of Question 2. Which sentence does each give?
4. **The step the reply goes back to.** `UI-25` ends with "Back to [citation of the step]". The step is the calling use case's: `UC-79 §6b: Create a proposal` back to 4, `UC-81 §5b: Retire an accepted record` back to 4, `UC-82 §5b: Supersede an accepted record` back to 3, `UC-85 §4b: Revise a proposal` back to 2, `UC-86 §5b2: Agree to a proposal` back to 2 (§5b1, which cites `UI-25`, has none). recs-db's `propose` serves the first three alike, and `UI-25`'s second example goes back to `EX-4 §2: Send a proposal`, a step of the subfunction rather than of its caller. Which step does the reply name, for `propose`, `supersede`, `retire`, `check form`, `revise` and `accept`?

The one where Mara's use case cites a superseded rule, for Questions 2–4:
The proposal file `renew.org` holds `?renew Renew a loan` at line 3, whose step 3 cites EX-12; EX-12 was superseded by EX-15 at 2026-11-30T09:12:00Z.
1. Mara runs `recs-db propose renew.org` on 2026-12-06.
2. The service refuses with rule `a_proposals_records_rest_only_on_standing_records_and_on_one_another`, row `{"record": "?renew", "part": "3", "rel": "CITES", "cited": "EX-12", "status": "Superseded", "successors": ["EX-15"], ...}` (after Task 1).
3. recs-db prints `` `EX-26: A proposal's records rest only on standing records and on one another` refuses this change: ``, then `` - `?renew §3: Renew a loan` cites `EX-12: Renew a loan`, which `EX-15: Renew a loan for a fixed period` superseded. `` and the line `renew.org:3`, then `The records are as they were. Back to ...`.
Open at step 3: where `EX-26` comes from (Q2), the sentence for a row whose `cited` is Retired instead (Q3), and the step after "Back to" (Q4) — and, before all, whether recs-db or the agent writes step 3 (Q1).

## Also open (one line each; not framed)

- recs-db's present refusal lines (`The service refused the change:`, the rule file's name, each row as `key: value` pairs) have no UI record; Tasks 2–3 keep them until Tasks 4–6 replace them.
- `UI-25` speaks of a proposal being made, a revision and an acceptance; a refused abandonment (`a_proposal_is_accepted_or_abandoned_once`) and a refused `check form` (a dry run) have no closing line of their own.
- With `BR-57`, an agreement that supersedes a record leaves no standing record outside the proposal with an edge to it; `UC-86 §6: Agree to a proposal` still gives each standing record that has one, which now can only be a record of the agreed proposal itself (or, for a retirement, any standing record). Task 7 rewrites the tests of §6 and of `check citations` that reached the old state through two agreements; whether §6 should say so is the record keeper's.
- `service/lib/recs_service/proposals.ex`, `recs_db/lib/recs_db/cli.ex`, `service/test/` and `service/priv/rules/a_move_of_an_edge_acts_on_a_standing_record.cypher` cite `UC-83: Agree to a proposal`, superseded by `UC-86: Agree to a proposal` (`TRF-107`); a sweep, not this plan's.
- `service/priv/rules/a_term_belongs_to_one_bounded_context.cypher` cites `BR-40`, superseded by `BR-53: A term belongs to one bounded context`; `service/lib/recs_service/proposals.ex` and `recs_db/lib/recs_db/cli.ex` cite `UC-70`, superseded by `UC-85: Revise a proposal`; a sweep, not this plan's.

## Conventions for every task

- Work in the worktree the foreman names (`recs-using-git-worktrees`), on the code of `.worktrees/after-migration` at 4b69121 or later. `W` below is its root.
- `.relate` is not in the worktree. Every service test run sets `RECS_RELATE_BIN`:
  `export RB=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate`
- Service tests: `cd $W/service && RECS_RELATE_BIN=$RB mix test [FILE]`. recs-db tests: `cd $W/recs_db && mix test [FILE]`.
- Each task ends with the full suites green. A task that ends at a count other than its "Expected" stops and reports the difference; it does not adjust tests to reach the number. `test/recs_service/reads_test.exs` logs Boltx rollback errors on a green run; they are not failures.
- Code comments: only a citation line, as AGENTS.md says. Each task names, in prose, which record the code it adds realizes; the executor writes the citation comment against the code once it exists.
- Commit each task alone: `git add` the task's files, then `git commit -F -` with the message given. End every commit message with:
  ```
  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_015f8R6iapiJ8jVAtgLDD5uk
  ```
- Do not rebuild or run `recs_db/recs-db` in the main tree.

## Test counts

Service: 383 at the start; 384 after Task 1; 390 after Task 7. recs-db: 179 at the start. Each task gives the count it ends at.

---

## Part 1 — Handles in a refusal

### Task 1: The service writes each identifier it drew for a handle as that handle in a refusal's rows

**Records:** `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` (`refused`); `ADR-79 §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`; `ADR-74 §Decision: Hold the write rules in the records service`; `rework.org` line 134.

**Files:**
- Modify: `service/lib/recs_service/rules.ex:14-27` (`check/3`, `spell/1`)
- Modify: `service/lib/recs_service/writer.ex:43` (the call of `Rules.check`)
- Test: `service/test/rules/cited_section_exists_test.exs` (one new test, one changed)
- Test, changed assertions only: `service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs:19-29`, `service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs:25`, `service/test/rules/referenced_record_exists_test.exs:4`, `service/test/rules/a_term_belongs_to_one_bounded_context_test.exs:44`, `service/test/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from_test.exs:10, 18, 50, 67`, `service/test/rules/supersedes_standing_test.exs:4`, `service/test/recs_service/edge_moves_propose_test.exs:47`

What it changes: a proposal or a revision refused by a write rule names each record it proposes under a handle by that handle, in every column and in every member of a list column (`successors`, `chain`). An agreement and an abandonment draw nothing, so their rows keep identifiers: `the one where Ola's successor is agreed to before Mara's use case` (`a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs`) already asserts `"record" => "UC-1"` at agreement and stays as it is.

**Step 1: Write the failing tests.**

Add to `service/test/rules/cited_section_exists_test.exs`, before its last `end`:

```elixir
  test "a revision refused for a record it adds names that record by its handle", %{writer: w} do
    {:ok, %{proposal: trf}} = propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"]}]}))

    assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "?more", "referenced" => "BR-1", "section" => "2"}]}]} =
             revise(w, trf, %{"records" => [draft("UC", "?more", %{"cites" => [%{"to" => "BR-1", "sections" => ["2"]}]})]})
  end
```

Change these assertions of a proposal being made, each identifier the service drew for a handle to that handle (measured on 4b69121 with the change applied in a throwaway copy: these twelve, and no other, fail):

| File:line | From | To |
|---|---|---|
| `a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs:19` (`the one where the cited record is in another proposal`) | `"record" => "UC-1"` | `"record" => "?uc"` |
| same file `:25` (`the one where the called use case is in another proposal`) | `"record" => "UC-2"` | `"record" => "?uc"` |
| `a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs:25` (`the one where a user interface cites the step it serves`) | `"record" => "UI-2"` | `"record" => "?screen2"` |
| `cited_section_exists_test.exs:21` (`refuses a citation of a section the cited record lacks`) | `"record" => "UC-1"` | `"record" => "?uc"` |
| `referenced_record_exists_test.exs:4` | `"record" => "UC-1"` | `"record" => "?uc"` |
| `a_term_belongs_to_one_bounded_context_test.exs:44` | `"record" => "UL-1"` | `"record" => "?quote"` |
| `supersedes_standing_test.exs:4` | `"record" => "F-2"` | `"record" => "?new"` |
| `edge_moves_propose_test.exs:47` (`a move to a section its successor lacks is refused`) | `"referenced" => "UC-3"` | `"referenced" => "?renew2"` (`"record" => "UC-2"` stays: a standing record) |
| `no_chain_of_edges_leads_back_to_the_record_it_starts_from_test.exs:10` | `"record" => "IO-3", "chain" => ["IO-3", "IO-2", "IO-1"]` | `"record" => "?date2", "chain" => ["?date2", "IO-2", "IO-1"]` |
| same file `:18` | `"record" => "ADR-4", "chain" => ["ADR-4", "ADR-3", "ADR-2", "ADR-1"]` | `"record" => "?db2", "chain" => ["?db2", "ADR-3", "ADR-2", "ADR-1"]` |
| same file `:50` | `"record" => "ADR-3", "chain" => ["ADR-3", "ADR-2", "ADR-1"]` | `"record" => "?db2", "chain" => ["?db2", "ADR-2", "ADR-1"]` |
| same file `:67` | `%{"record" => "ADR-5", "chain" => ["ADR-5", "ADR-4", "ADR-6", "ADR-3", "ADR-1"]}, %{"record" => "ADR-6", "chain" => ["ADR-6", "ADR-3", "ADR-5", "ADR-4", "ADR-2"]}` | `%{"record" => "?s2", "chain" => ["?s2", "ADR-4", "?s3", "ADR-3", "ADR-1"]}, %{"record" => "?s3", "chain" => ["?s3", "ADR-3", "?s2", "ADR-4", "ADR-2"]}` |

**Step 2: Run them to see them fail.**

Run: `cd $W/service && RECS_RELATE_BIN=$RB mix test`
Expected: 384 tests, 13 failures — the twelve above and the new revision test, each with the drawn identifier where the test now asserts the handle.

**Step 3: Write the minimal implementation.**

`service/lib/recs_service/rules.ex`, replacing `check/3` and `spell/1`:

```elixir
  def check(tx, rules, params, handles \\ %{}) do
    for {name, cypher} <- rules,
        rows = Relate.query!(tx, cypher, params),
        rows != [],
        do: %{rule: name, rows: Enum.map(rows, &spell(&1, handles))}
  end

  defp spell(row, handles) do
    Map.new(row, fn
      {k, v} when k in ["version", "at"] and is_binary(v) -> {k, RecsService.Stamp.nine(v)}
      {k, v} when is_binary(v) -> {k, Map.get(handles, v, v)}
      {k, v} when is_list(v) -> {k, Enum.map(v, &handle(&1, handles))}
      kv -> kv
    end)
  end

  defp handle(v, handles) when is_binary(v), do: Map.get(handles, v, v)
  defp handle(v, _handles), do: v
```

Keep the existing `ADR-70 §Consequences` citation above `spell`; the executor adds the citation line `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` above it too.

`service/lib/recs_service/writer.ex:43`:

```elixir
        handles = Map.new(done.answer.ids, fn {handle, id} -> {id, handle} end)

        case Rules.check(tx, state.rules, params, handles) do
```

(`Proposals.write` gives `ids: %{}` for `agree` and `abandon`, `proposals.ex:143, 155`, so they pass no handle.)

**Step 4: Run the tests and see them pass.**

Run: `cd $W/service && RECS_RELATE_BIN=$RB mix test`
Expected: 384 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/rules.ex service/lib/recs_service/writer.ex service/test/rules service/test/recs_service/edge_moves_propose_test.exs
git commit -F - <<'EOF'
Name a refused proposal's records by their handles

IO-60: The service answers a proposal with its version, its identifier
and title, and the identifier it drew for each handle. A write rule's
rows now give each identifier drawn for a handle of the refused proposal
as that handle, so recs-db can point at its heading.
EOF
```

### Task 2: The proposal file gives each handle's title

**Records:** `UI-25: The reply that tells the record keeper why a write rule refused a change` (a record of the refused change named "by its handle and its title"); `IO-57: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves`; `IO-61: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`.

**Files:**
- Modify: `recs_db/lib/recs_db/proposal_file.ex:383-399` (`read_of/2`)
- Test: `recs_db/test/recs_db/proposal_file_test.exs`

**Step 1: Write the failing tests.** Add after `each retired record's title is given for checking, and each heading's line` (line 40):

```elixir
  test "each handle's title is given" do
    assert {:ok, %{handle_titles: %{"?quote" => "Quote"}}} = ProposalFile.read("test/fixtures/define-a-quote")
  end

  test "each handle a revision file adds is given with its title" do
    p = file("#+REVISES: TRF-7\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:END:\nThe last day.\n")
    assert {:ok, %{handle_titles: %{"?expiry" => "Expiry date"}}} = ProposalFile.read_revision(p)
  end
```

**Step 2:** Run: `cd $W/recs_db && mix test test/recs_db/proposal_file_test.exs` — Expected: 2 failures (no `handle_titles` key).

**Step 3:** In `read_of/2`, beside `headings:`:

```elixir
      handle_titles: Map.new(for({:record, r} <- items, String.starts_with?(r.name, "?"), do: {r.name, r["title"]})),
```

**Step 4:** Run: `cd $W/recs_db && mix test` — Expected: 181 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs
git commit -F - <<'EOF'
Give each handle's title from a proposal or revision file

UI-25: The reply that tells the record keeper why a write rule refused
a change names a record of the refused change by its handle and its
title; the file is where recs-db finds the title.
EOF
```

### Task 3: recs-db names a handle in a refusal by its handle and title, and a section of it by the handle, the section and the title

**Records:** `UI-25: The reply that tells the record keeper why a write rule refused a change` ("by its handle and its title, and a section of it by that handle, the section and the title, as `?renew §3: Renew a loan` is written"); `IO-57: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves` (the line of the heading); `IO-60: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` (its last example: `"record": "?renew", "part": "3"`).

**Files:**
- Modify: `recs_db/lib/recs_db/cli.ex:87-98` (`revise`), `:163-172` (`send_proposal_file/5`), `:208-226` (`send_op/6`), `:415-425` (`refused/3`)
- Test: `recs_db/test/recs_db/cli_test.exs:295-301` (changed), and one new test

The row lines stay as they are but for the handle (see "Also open"): a handle value is written with its title; in the `record` column, where the row has a `part`, with `§` and the part's key between them. The `file:line` line is unchanged.

**Step 1: Write the failing tests.** Change `a refusal that names a handle points at the line of its record's heading` (line 295):

```elixir
  test "a refusal that names a handle names it by its handle and title, and points at the line of its heading" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "cited_section_exists", "rows" => [%{"record" => "?quote", "referenced" => "EX-2"}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    record: ?quote: Quote, referenced: EX-2\n      #{path}:3\n"
  end
```

and add after it:

```elixir
  test "a refusal that names a section of a handle names it by the handle, the section and the title" do
    path = copy("move-proposal")
    ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
    refused = %{"refused" => [%{"rule" => "a_proposals_records_rest_only_on_standing_records_and_on_one_another",
                                "rows" => [%{"record" => "?renew", "part" => "5", "rel" => "CITES", "cited" => "EX-12"}]}]}
    {1, out} = CLI.run(["propose", path], fake([ex5, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    cited: EX-12, part: 5, record: ?renew §5: Renew a loan, rel: CITES\n      #{path}:3\n"
  end
```

**Step 2:** Run: `cd $W/recs_db && mix test test/recs_db/cli_test.exs` — Expected: 2 failures (the handle printed bare).

**Step 3: Write the minimal implementation.**

Pass the titles where the headings are passed, in `revise` and `send_proposal_file/5`:

```elixir
        file: file,
        headings: read.headings,
        handle_titles: read.handle_titles
```

In `send_op/6`, the 409 clause:

```elixir
      {:ok, 409, %{"refused" => refusals}} ->
        {1, refused(refusals, Keyword.get(opts, :file), Keyword.get(opts, :headings, %{}), Keyword.get(opts, :handle_titles, %{}))}
```

`refused/3` becomes `refused/4`:

```elixir
  defp refused(refusals, file, headings, titles) do
    "The service refused the change:\n" <>
      Enum.map_join(refusals, "", fn %{"rule" => rule, "rows" => rows} ->
        "  #{rule}\n" <>
          Enum.map_join(rows, "", fn row ->
            "    " <> Enum.map_join(Enum.sort(row), ", ", fn {k, v} -> "#{k}: #{field(titled(k, v, row, titles) || "none")}" end) <> "\n" <>
              Enum.map_join(Enum.sort(row), "", fn {_, v} ->
                if is_binary(v) and Map.has_key?(headings, v), do: "      #{file}:#{headings[v]}\n", else: ""
              end)
          end)
      end)
  end

  defp titled(k, v, row, titles) when is_binary(v) and is_map_key(titles, v) do
    section = if k == "record" and row["part"], do: " §#{row["part"]}", else: ""
    "#{v}#{section}: #{titles[v]}"
  end

  defp titled(_k, v, _row, titles) when is_list(v), do: Enum.map(v, &titled(nil, &1, %{}, titles))
  defp titled(_k, v, _row, _titles), do: v
```

The executor keeps the `IO-57` citation above `refused/4` and adds `UI-25: The reply that tells the record keeper why a write rule refused a change` beneath it.

**Step 4:** Run: `cd $W/recs_db && mix test` — Expected: 182 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Name a refused proposal's handle by its title and section

UI-25: The reply that tells the record keeper why a write rule refused
a change names a record of the refused change by its handle and title,
and a section of it by the handle, the section and the title. IO-57
keeps the pointer at the line of its heading.
EOF
```

---

## Part 2 — The reply `UI-25` gives (waits on Gate Q)

Each task below replaces part of recs-db's present refusal lines with `UI-25`'s reply. The tests are `UI-25`'s examples, exact; the code is written once the answers say where the business rule's record name, each finding's sentence and the step come from. Task 3's handle naming and `file:line` pointer carry over: the pointer line sits under the finding that names the handle (as `IO-57` asks), unless the answer to Question 1 says otherwise.

### Task 4: The rule by the record name of the business rule it holds (waits on Questions 1, 2)

**Records:** `UI-25: The reply that tells the record keeper why a write rule refused a change` ("the rule by the record name of the business rule it holds"; "Say '[record name of the business rule] refuses this change:'"); `IO-60` (`rule`, its name); the record or successor the answer to Question 2 brings.

**Files:** `recs_db/lib/recs_db/cli.ex` (`refused/4`), `recs_db/test/recs_db/cli_test.exs`; under the answer to Question 2 where the service sends the business rule, also `service/lib/recs_service/rules.ex` and `service/test/`.

**Step 1: Write the failing test** — the refusal of `UI-25`'s second example, its first line exact:

The fake service serves EX-26's record name as the answer to Question 2 says it reaches recs-db; `ex5`, `ex26` and `refused_renew/0` (the refusal of `UI-25`'s second example, its row as `IO-60`'s last example gives it) are written with the answer.

```elixir
  test "a refusal names each rule by the record name of the business rule it holds" do
    path = copy("move-proposal")
    {1, out} = CLI.run(["propose", path], fake([ex5, ex26, {{:post, "/changes"}, {409, refused_renew()}}]))
    assert out =~ "`EX-26: A proposal's records rest only on standing records and on one another` refuses this change:\n"
  end
```

**Steps 2–5:** run to see it fail; implement to the answer; run (Expected: recs-db 182 + the tests this task adds, 0 failures; service unchanged or + its tests); commit citing `UI-25` and the record the answer brought.

### Task 5: One line per finding (waits on Questions 1, 2, 3)

**Records:** `UI-25` ("each thing it found, one to a line, each record by its record name and each section by its citation"; "for each finding, '- [what the rule found]'"); `BR-48: A proposal's records rest only on standing records and on one another`; `BR-50: No citation joins a missing record or section`; the sentences the answer to Question 3 gives.

**Files:** `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

recs-db fetches each identifier's title with `GET /records/ID` (the `lookup/1` it already has, `cli.ex:198-206`), so each record is named by its record name.

**Step 1: Write the failing tests** — `UI-25`'s two findings, exact:

The fake service serves `EX-12` as "Renew a loan" and `EX-15` as "Renew a loan for a fixed period", and `EX-8` as "The loan screen" and `EX-9` as "Lend a book"; the proposal file is `move-proposal`, whose `?renew` is "Renew a loan". Each test's `out` comes from `CLI.run(["propose", path], ...)` as in Task 4.

```elixir
  test "a finding of a record of the refused change that cites a superseded record" do
    assert out =~ "- `?renew §3: Renew a loan` cites `EX-12: Renew a loan`, which `EX-15: Renew a loan for a fixed period` superseded.\n"
  end

  test "a finding of a citation of a step that does not exist" do
    assert out =~ "- `EX-8: The loan screen` cites `EX-9 §7: Lend a book`, which has no step 7.\n"
  end
```

and one test per sentence the answer to Question 3 gives.

**Steps 2–5:** as Task 4.

### Task 6: What became of the change, and the step the work goes back to (waits on Questions 1, 4)

**Records:** `UI-25` ("Where the change was a proposal being made, say 'The records are as they were. Back to [citation of the step].' Where it was a revision or an acceptance, say 'The change is left as it was proposed. Back to [citation of the step].'"); `UC-79 §6b: Create a proposal`; `UC-81 §5b: Retire an accepted record`; `UC-82 §5b: Supersede an accepted record`; `UC-85 §4b: Revise a proposal`; `UC-86 §5b1, §5b2: Agree to a proposal`.

**Files:** `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — `UI-25`'s first sentence of each closing line, exact, and the step the answer to Question 4 gives for each command (`propose`, `supersede`, `retire`, `check form`, `revise`, `accept`):

```elixir
  test "a refused proposal ends with the records as they were and the step to go back to" do
    assert out =~ "The records are as they were. Back to "
  end

  test "a refused revision or acceptance ends with the change left as it was proposed" do
    assert out =~ "The change is left as it was proposed. Back to "
  end
```

**Steps 2–5:** as Task 4. Replace "The service refused the change:" and the rule file's name, which nothing then prints; delete `field/1`'s use in `refused/4` if no row line remains.

---

## Part 3 — Agreement refused while a standing record's edge stays on a record the proposal supersedes

### Task 7: Refuse to accept a proposal that holds no move of a standing record's edge to a record it supersedes

**Records:** `BR-57: A proposal moves each edge of a standing record to a record it supersedes` (the rule and its examples 1–4); `UC-86 §5, §5b1: Agree to a proposal` (a write rule refuses the acceptance; §5b1 cites `BR-57`); `ADR-81 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place`; `DD-28: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`; `ADR-74 §Decision: Hold the write rules in the records service`.

**Files:**
- Create: `service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher`
- Create: `service/test/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs`
- Modify (test set-up only): `service/test/recs_service/reads_test.exs:178-188, 194-201, 203-210, 212-220, 222-226`; `service/test/recs_service/proposals_test.exs:170-181, 183-191, 193-200, 202-209, 232-239`
- Modify (expected refusals): `service/test/recs_service/edge_moves_agree_test.exs:169-191`

How the plan reads `BR-57`: a **standing record** is one Accepted before the agreement's version and still Accepted at it. So a record the agreed proposal itself proposes (Proposed before) needs no move, which `DD-28` would not let it hold; a record the proposal also supersedes or retires drops out (`BR-57` example 4); a record of another open proposal (Proposed) drops out. The edges are those `ADR-81` moves, `CITES`, `USES`, `CALLS`, `IMPORTS`, `BELONGS_TO`, from the record or one of its parts, as `BR-48`'s rule reads them. The rule runs after `Moves.agree` (`proposals.ex:115`), so a held move's edge is already on the successor and is not found.

Measured on 4b69121 in a throwaway copy, with Task 1 applied: with the rule, the six new tests pass, and eleven existing tests fail because they reach, through two agreements, a state the rule now refuses (a standing record outside the proposal keeping an edge to a record an agreement supersedes). Ten of them test a read of that state (`check citations`, and the answer of `UC-86 §6`); their set-up is rewritten to reach it through one proposal that holds both the successor and the record with the edge, which `BR-57` lets stand (see "Also open"). The eleventh, `edge_moves_agree_test.exs:169`, is `BR-57`'s example 3 in another guise and now expects both refusals.

**Step 1: Write the failing tests.**

Create `service/test/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs` (`library!/1` stands `UC-1` Renew a loan, and `UC-2` Return a book whose step 2 cites `UC-1 §4`; `renew_successor/1` is `?renew2`, superseding `UC-1`, with a step 5; `return_move/1` moves `UC-2`'s edge to `?renew2 §5`):

```elixir
defmodule RecsService.Rules.AProposalMovesEachEdgeOfAStandingRecordToARecordItSupersedesTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes"

  setup %{writer: w} do
    _ = library!(w)
    :ok
  end

  test "the one where the move is held", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor(), moves: [return_move()])
    assert {:ok, _} = agree(w, ola)
    assert [%{"to" => "UC-3", "sections" => ["5"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  test "the one where the move is missing", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor())

    assert {:refused,
            [%{rule: @rule, rows: [%{"record" => "UC-2", "part" => "2", "rel" => "CITES", "superseded" => "UC-1", "sections" => ["4"], "successors" => ["UC-3"]}]}]} =
             agree(w, ola)

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-1")
    assert [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  test "the one where Mara's use case is accepted after Ola proposed", %{writer: w} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor(), moves: [return_move()])

    %{"?fine" => "UC-4"} =
      standing!(w, draft("UC", "?fine", %{"title" => "Pay a fine", "parts" => [%{"kind" => "Step", "key" => "3", "text" => "x"}],
                                          "cites" => [%{"to" => "UC-1", "from" => "3"}]}), title: "Mara's")

    assert {:refused,
            [%{rule: @rule, rows: [%{"record" => "UC-4", "part" => "3", "rel" => "CITES", "superseded" => "UC-1", "sections" => [], "successors" => ["UC-3"]}]}]} =
             agree(w, ola)
  end

  test "the one where the record takes a successor in the proposal", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} =
      propose(w, [renew_successor(), draft("UC", "?return2", %{"title" => "Return a book", "supersedes" => ["UC-2"]})])

    assert {:ok, _} = agree(w, ola)
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UC-1")
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UC-2")
  end

  test "a record of the proposal that cites the record it supersedes needs no move", %{writer: w} do
    {:ok, %{proposal: ola}} =
      propose(w, renew_successor(%{"cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "5"}]}), moves: [return_move()])

    assert {:ok, _} = agree(w, ola)
  end

  test "a proposal being made holds no move and is not refused by this rule", %{writer: w} do
    assert {:ok, _} = propose(w, renew_successor())
  end
end
```

The executor adds the citation line `BR-57: A proposal moves each edge of a standing record to a record it supersedes` above the module, and `BR-57 §1` … `§4` above the four tests named after its examples (`ADR-81 §Decision`, `DD-28` above the fifth; `UC-86 §5: Agree to a proposal` above the sixth).

Change `service/test/recs_service/edge_moves_agree_test.exs:183-184` (`Mara's successor of the record agreed first: ...`): Mara's `?return2` (`UC-4`), standing, cites `UC-1 §4` from its step 2, and `TRF-2` holds no move of it, so `BR-57` refuses too:

```elixir
    assert {:refused,
            [
              %{rule: @rule, rows: [%{"record" => "UC-2", "status" => "Superseded", "version" => ^v, "successors" => [_]}]},
              %{rule: "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes",
                rows: [%{"record" => "UC-4", "part" => "2", "rel" => "CITES", "superseded" => "UC-1", "sections" => ["4"], "successors" => ["UC-3"]}]}
            ]} = agree(w, "TRF-2")
```

Rewrite these set-ups so one proposal holds the successor and the record with the edge (assertions unchanged but where noted):

`service/test/recs_service/reads_test.exs`:
- `check_citations finds standing records that cite a record no longer standing` (178): replace the second and third `standing!` with
  `standing!(w, [draft("UI", "?new", %{"supersedes" => ["UI-1"]}), draft("UC", "?uc", %{"cites" => [%{"to" => "UI-1"}]})])`
- `a use of a superseded term with a standing successor is stale` (194), `a use of a term superseded twice is stale` (203), `a use of a term whose successor is retired is stale` (212): replace the `standing!` of `?rule` and the `standing!` of `?t2` with
  `standing!(w, [term("?t2", %{"supersedes" => [@t1]}), draft("BR", "?rule", %{"cites" => [%{"to" => @t1, "rel" => "USES"}]})])`
- `a citation of a superseded term is still stale` (222): the same, with `"rel" => "CITES"`.

`service/test/recs_service/proposals_test.exs`:
- `an agreement answers each standing record and open proposal that rests on what it superseded` (170): drop the `standing!` of `?uc`; propose `?other` as before; then
  `{:ok, %{proposal: p}} = propose(w, [draft("BR", "?new", %{"supersedes" => ["BR-1"]}), draft("UC", "?uc", %{"parts" => [%{"kind" => "Step", "key" => "3", "text" => "x"}], "cites" => [%{"to" => "BR-1", "from" => "3"}]})])`;
  the last assertion's `"id" => "UC-1"` becomes `"id" => "UC-2"` (`?other` draws `UC-1` first).
- `an agreement answers each use case that calls what it superseded` (183): drop the `standing!` of `?caller`;
  `{:ok, %{proposal: p}} = propose(w, [draft("UC", "?caller", %{"parts" => [%{"kind" => "Step", "key" => "2", "text" => "x"}], "cites" => [%{"to" => "UC-1", "from" => "2", "rel" => "CALLS"}]}), draft("UC", "?new", %{"supersedes" => ["UC-1"]})])`
- `an agreement answers each I/O format that imports what it superseded` (193): drop the `standing!` of `?importer`;
  `{:ok, %{proposal: p}} = propose(w, [draft("IO", "?importer", %{"cites" => [%{"to" => "IO-1", "rel" => "IMPORTS"}]}), draft("IO", "?new", %{"supersedes" => ["IO-1"]})])`
- `an agreement answers each term that belongs to a bounded context it superseded` (202): drop the `standing!` of `?term`;
  `{:ok, %{proposal: p}} = propose(w, [draft("UL", "?term", %{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}), draft("BC", "?new", %{"supersedes" => ["BC-1"]})])`
- `an agreement answers its withdrawn records in identifier order` (232): drop the `standing!` of `?uc`;
  `{:ok, %{proposal: p}} = propose(w, [draft("BR", "?new", %{"supersedes" => ["BR-2", "BR-1"]}), draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1"}, %{"to" => "BR-2"}]})])`

In this order the identifiers each test asserts are unchanged but the one noted (measured).

**Step 2: Run them to see them fail.**

Run: `cd $W/service && RECS_RELATE_BIN=$RB mix test`
Expected: 390 tests, 3 failures — `the one where the move is missing` and `the one where Mara's use case is accepted after Ola proposed` (each agreement accepted), and `Mara's successor of the record agreed first` (one refusal where two are expected). The rewritten set-ups pass before and after the rule.

**Step 3: Write the minimal implementation.** Create `service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher`:

```cypher
UNWIND CASE WHEN $op = 'agree' THEN $supersedes ELSE [] END AS s
MATCH (old:Record {id: s.old})
MATCH (r:Record)-[:HAS_PART*0..1]->(src)-[e]->(old)
WHERE type(e) IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
WITH DISTINCT r, src, e, old
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at < datetime($version)
  RETURN x.status AS before
  ORDER BY x.at DESC
  LIMIT 1
}
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at <= datetime($version)
  RETURN y.status AS now
  ORDER BY y.at DESC
  LIMIT 1
}
WITH r, src, e, old WHERE before = 'Accepted' AND now = 'Accepted'
CALL (old) {
  OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(old)
  WHERE n.id IN [p IN $supersedes WHERE p.old = old.id | p.new]
  WITH n ORDER BY split(n.id, '-')[0], toInteger(split(n.id, '-')[1])
  RETURN [s IN collect(n.id) WHERE s IS NOT NULL] AS successors
}
RETURN r.id AS record, CASE WHEN src:Part THEN src.key ELSE null END AS part, type(e) AS rel,
       old.id AS superseded, e.sections AS sections, successors
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), part, split(superseded, '-')[0], toInteger(split(superseded, '-')[1])
```

`$supersedes` is the agreement's `{new, old}` pairs (`proposals.ex:132-141`, passed at `:144`). The executor writes the citation lines `BR-57: A proposal moves each edge of a standing record to a record it supersedes` and `UC-86 §5b1: Agree to a proposal` at the top of the file, as the other rule files carry theirs.

**Step 4: Run the tests and see them pass.**

Run: `cd $W/service && RECS_RELATE_BIN=$RB mix test`
Expected: 390 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher service/test/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs service/test/recs_service/reads_test.exs service/test/recs_service/proposals_test.exs service/test/recs_service/edge_moves_agree_test.exs
git commit -F - <<'EOF'
Refuse agreement that leaves a standing record's edge behind

BR-57: A proposal moves each edge of a standing record to a record it
supersedes, cited at UC-86 §5b1: Agree to a proposal. A write rule run
at agreement, after the held moves are made, finds each standing
record's edge still on a record the proposal supersedes.
EOF
```
