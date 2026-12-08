# The spelling write rule Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-subagent-driven-development (or recs-executing-plans) to implement this plan task-by-task.

**Goal:** Realize `BR-82: No two terms of one bounded context are spelled alike` as a write rule of the records service, checked when a proposal is made or revised (`UC-101 §2b1: Send a proposal`) and when it is accepted (`UC-109 §5b1: Agree to a proposal`).

**Architecture:** One Cypher file under `service/priv/rules/`, loaded and run by `RecsService.Rules` inside the writer's transaction after the write, like every write rule. It starts from the terms the proposal holds, follows each to its bounded context, and returns a row for each one whose lowercased title equals that of another term there that would stand once the proposal is accepted. Nothing in Elixir changes.

**Tech Stack:** Elixir (Mix), Boltx against relate 1.2.0 (`relate serve`, Cypher), ExUnit. Service tests start a real `relate serve` per test (`RecsService.RelateCase`).

Design: `/home/stag/src/workbench/recs-files-relatedb/rework-material/plans/spelling-rule-design.md`. Settled in `rework.org`, "Categories and identifiers", the UW-4 sub-items (2026-12-07) and the open code to-do "the write rule refusing a term spelled like a standing term of the same bounded context".

---

## Before you start (preamble)

The work happens in the worktree the foreman names; below it is `$WT`. Fast-forward it to `congruence` first:

```bash
git -C $WT merge --ff-only congruence
git -C $WT log --oneline -1
```
Expected: `6a2623b TRF-123 accepted: ...` or later.

This plan lives untracked in the main tree at `/home/stag/src/workbench/recs-files-relatedb/rework-material/plans/spelling-rule.md`; read it there.

Every `mix test` in `service/` needs the relate binary from the main tree:

```bash
export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
```

Records are read only with recs-db from the **main tree**, against the live service:

```bash
cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show BR-82
```

If `curl -s 127.0.0.1:4790/projections/ADR` answers nothing, start the service as `AGENTS.md` says. Never run `propose`, `revise`, `accept`, `abandon`, `retire` or `supersede`. Never touch `records/store` or the live service's process.

Baseline, before Task 1:

```bash
cd $WT/service && mix test
cd $WT/recs_db && mix test
```
Expected: both green. If either is red, stop and report; do not plan around it.

Only one agent at a time runs `git add`/`git commit` in this worktree.

---

## How to Speak

The ubiquitous language is in the records store (`./recs-db projection UL`). This plan's work touches these defined terms:

- **Term** (`UL-15: Term`): a word, or a few words, that the ubiquitous language defines within one bounded context. In the graph, a `:Record:UL` node; its spelling is its `title`.
- **Standing record** (`UL-52: Standing record`): an accepted record that is not withdrawn. In the graph, a record whose latest status change at `$version` is Accepted.
- **Successor** (`UL-50: Successor`): a record that replaces one or more superseded records. In the graph, a `SUPERSEDES` edge.
- **Proposed** (`UL-56: Proposed`): the status of a record written for the record keeper's agreement, before they have given it.
- **Accepted** (`UL-69: Accepted`): the status of a proposal the record keeper has agreed to, every record it proposes accepted with it.
- **Proposal** (`UL-73: Proposal`): one or more record changes submitted together for the record keeper's agreement.
- **Retirement** (`UL-75: Retirement`): an accepted record a proposal would retire, with the reason the proposal gives.
- **Handle** (`UL-76: Handle`): the name a proposal gives a record it proposes, until the record has an identifier.
- **Section** (`UL-63: Section`): a part of a record that a citation can refer to. Each example of a business rule is a section of it (`BR-82 §2`). Never write "part" for it.

"Bounded context" is the `BC` category (`ADR-115 §Decision: Each term and each bounded context is a record of its own`). "Write rule" is the code's word for a `priv/rules/*.cypher` file. "Spelled alike" is `BR-82`'s own phrase; the row key `spelled_alike` is built from it.

Use them exactly, in code, tests, test names and commit messages. Coin nothing.

## Do Not Modify

- The records store and every record in it (read only, through recs-db). `records/store` and the live service.
- `/home/stag/src/workbench/recs-files-relatedb/rework.org` (the foreman ticks its to-do).
- `service/lib/` and `recs_db/` (nothing in either changes for this rule).
- Every other file under `service/priv/rules/` and `service/test/rules/`.

If any task seems to need a change to one of these, or an existing test turns red under the new rule, STOP and report it to the foreman with the test and the rows. The plan does not proceed around it.

## Reading List

Read before executing any task, in this order (`./recs-db show ID` from the main tree's `recs_db/`):

1. `UC-101: Send a proposal`: §2b, §2b1, where a write rule refuses the proposal; §2b1 names `BR-82`.
2. `UC-109: Agree to a proposal`: §5b, §5b1, where a write rule refuses the acceptance; §5b1 names `BR-82`.
3. `BR-82: No two terms of one bounded context are spelled alike`: the rule; its examples 1 to 7 are the tests.
4. `BR-75: A term belongs to one bounded context`: how a term reaches its bounded context; its rule file `service/priv/rules/a_term_belongs_to_one_bounded_context.cypher`.
5. `ADR-115: Each term and each bounded context is a record of its own`: §Decision, the `BELONGS_TO` edge.
6. `UI-34: The reply that tells the record keeper why a write rule refused a change`: what the agent makes of the rule's rows.

Code to read: `service/lib/recs_service/writer.ex` (rules run after the write, in its transaction), `service/lib/recs_service/proposals.ex` (`write/3` for propose, revise, agree; `params/7`), `service/lib/recs_service/rules.ex` (a row's id becomes its handle where the op drew it), `service/priv/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another.cypher` (the status pattern this rule follows), `service/test/support/relate_case.ex` (helpers), `service/test/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs` (test form, citation per example).

## Cataloged-Text Ordering

No task touches cataloged text: the rule returns rows, and `UI-34`'s reply is written by the agent from them; recs-db prints them unchanged.

## The comment rule

A comment is a citation of a record by its record name, or a pointer to a heading of `docs/knowledge-base/`, and nothing else: no prose. The rule file's comments are exactly the four citation lines Task 2 gives (Task 5 adds none). Each test is preceded by the citation of the `BR-82` example it plays out, written `# BR-82 §2: No two terms of one bounded context are spelled alike`; a test of no example cites the record its claim rests on, as given. The snippets below carry those lines because they are citations.

## Row shape

Each row the rule returns: `"record"` (the term of the proposal that clashes; the writer spells it as its handle where this op drew the identifier), `"title"` (its spelling as written), `"bounded_context"` (the bounded context's identifier), `"spelled_alike"` (the identifiers of the terms it clashes with, in identifier order; handles where this op drew them). Rows in identifier order of `"record"`.

---

### Task 1: Knowledge base entry on relate's `toLower`

**Records:** none; `AGENTS.md`, "add to it when a fact costs you a run to establish".

**Files:**
- Create: `docs/knowledge-base/relate-1-2-0-tolower-lowercases-each-letter-unicode-included-and-folds-no-letter-to-two.org`

**Step 1: Run the facts on a scratch store**

From a scratch directory (never `records/store`):

```bash
R=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
D=$(mktemp -d)
$R -d $D/store --jsonl "RETURN toLower('Offer') AS a, toLower('ÉCU Straße') AS b, toLower(null) AS c"
$R -d $D/store --jsonl "RETURN toUpper('straße') AS u"
rm -rf $D
```
Expected (run 2026-12-07, relate 1.2.0):
```
{"a":"offer","b":"écu straße","c":null}
{"u":"STRASSE"}
```
If the output differs, stop and report it.

**Step 2: Write the entry**

In the form of `docs/knowledge-base/relate-tostring-on-a-datetime-drops-trailing-zeros-of-the-fraction.org`: `#+TITLE:` saying what it establishes; *What it establishes.* (relate 1.2.0's `toLower` lowercases letter by letter, Unicode included, and maps `null` to `null`; `toUpper('straße')` is `STRASSE`, so `toLower` of "Straße" and of "STRASSE" differ); *On the sources.* (the run, its date, relate version, Linux); one heading with the commands and the output as Step 1 gives them.

**Step 3: Commit**

```bash
git -C $WT add docs/knowledge-base/relate-1-2-0-tolower-lowercases-each-letter-unicode-included-and-folds-no-letter-to-two.org
git -C $WT commit -F - <<'EOF'
docs: relate's toLower lowercases letter by letter

The write rule of `BR-82: No two terms of one bounded context are
spelled alike` compares spellings through toLower; the run that showed
what it does is kept in the knowledge base.
EOF
```

---

### Task 2: The rule refuses a term spelled like a standing term or a term of its own proposal

**Records:** `BR-82: No two terms of one bounded context are spelled alike` §3, §4, §7; `UC-101 §2b1: Send a proposal`; `ADR-115 §Decision: Each term and each bounded context is a record of its own`

**Files:**
- Create: `service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
- Create: `service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher`

**Step 1: Write the failing tests**

```elixir
# BR-82: No two terms of one bounded context are spelled alike
defmodule RecsService.Rules.NoTwoTermsOfOneBoundedContextAreSpelledAlikeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "no_two_terms_of_one_bounded_context_are_spelled_alike"

  setup %{writer: w} do
    %{"?sales" => "BC-1", "?shipping" => "BC-2"} =
      standing!(w, [draft("BC", "?sales", %{"title" => "Sales"}), draft("BC", "?shipping", %{"title" => "Shipping"})])

    :ok
  end

  defp term_in(handle, title, bc, overrides \\ %{}),
    do: draft("UL", handle, Map.merge(%{"title" => title, "cites" => [%{"to" => bc, "rel" => "BELONGS_TO"}]}, overrides))

  defp revised_term(id, title, bc, overrides \\ %{}),
    do:
      Map.merge(
        %{"id" => id, "kind" => "UL", "title" => title, "text" => "Text of #{id}",
          "cites" => [%{"to" => bc, "rel" => "BELONGS_TO"}]},
        overrides
      )

  defp row(record, title, alike, bc \\ "BC-1"),
    do: %{"record" => record, "title" => title, "bounded_context" => bc, "spelled_alike" => alike}

  # BR-82 §4: No two terms of one bounded context are spelled alike
  test "the one where Ola proposes a new term spelled like a term of its bounded context", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} = propose(w, term_in("?new", "Offer", "BC-1"))
    assert rows == [row("?new", "Offer", ["UL-1"])]
  end

  # BR-82 §7: No two terms of one bounded context are spelled alike
  test "the one where the spelling differs only in case", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} = propose(w, term_in("?new", "offer", "BC-1"))
    assert rows == [row("?new", "offer", ["UL-1"])]
  end

  # BR-82: No two terms of one bounded context are spelled alike
  test "refuses two terms of one proposal spelled alike in one bounded context", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: rows}]} =
             propose(w, [term_in("?a", "Offer", "BC-1"), term_in("?b", "OFFER", "BC-1")])

    assert rows == [row("?a", "Offer", ["?b"]), row("?b", "OFFER", ["?a"])]
  end

  # BR-82 §3: No two terms of one bounded context are spelled alike
  test "the one where another bounded context has the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")])

    assert {:ok, _} = propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))
  end

  # BR-82: No two terms of one bounded context are spelled alike
  test "a clash already in the store that the proposal has no term in refuses nothing", %{writer: w, conn: c} do
    for id <- ["UL-90", "UL-91"] do
      rows!(
        c,
        """
        MATCH (bc:Record {id: 'BC-1'})
        CREATE (:Record:UL {id: $id, kind: 'UL', title: 'Offer', text: 't', recorded_at: datetime($at)})-[:BELONGS_TO]->(bc)
        """,
        %{"id" => id, "at" => stamp(1)}
      )

      seed_status(c, id, "Accepted", 1)
    end

    assert {:ok, _} = propose(w, term_in("?bid", "Bid", "BC-1"))
  end
end
```

`alias RecsService.Reads` and `revised_term/4` are used from Task 3 on; if the compiler warns that they are unused now, that is expected until then.

**Step 2: Run the tests to see them fail**

Run: `cd $WT/service && mix test test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
Expected: the §4, §7 and "two terms of one proposal" tests FAIL (`{:ok, ...}` where `{:refused, ...}` was matched); the §3 and "clash already in the store" tests pass.

**Step 3: Write the rule**

`service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher`:

```cypher
// BR-82: No two terms of one bounded context are spelled alike
// ADR-115 §Decision: Each term and each bounded context is a record of its own
// UC-101 §2b1: Send a proposal
MATCH (p:Proposal {id: $proposal})
CALL (p) {
  OPTIONAL MATCH (p)-[:PROPOSES]->(n:Record)
  CALL (n) {
    OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(x:StatusChange)
    WHERE x.at <= datetime($version)
    RETURN x.status AS s
    ORDER BY x.at DESC
    LIMIT 1
  }
  WITH n, s WHERE s = 'Proposed'
  RETURN collect(n.id) AS live
}
MATCH (t:Record:UL)-[:BELONGS_TO]->(bc:Record)
WHERE t.id IN live
MATCH (o:Record:UL)-[:BELONGS_TO]->(bc)
WHERE o <> t AND toLower(o.title) = toLower(t.title)
CALL (o) {
  OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at <= datetime($version)
  RETURN y.status AS now
  ORDER BY y.at DESC
  LIMIT 1
}
WITH t, bc, o WHERE o.id IN live OR now = 'Accepted'
WITH t, bc, o ORDER BY split(o.id, '-')[0], toInteger(split(o.id, '-')[1])
WITH t, bc, collect(o.id) AS spelled_alike
RETURN t.id AS record, t.title AS title, bc.id AS bounded_context, spelled_alike
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1])
```

**Step 4: Run the tests to see them pass**

Run: `cd $WT/service && mix test test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
Expected: 5 tests, 0 failures.

**Step 5: Run the whole service suite**

Run: `cd $WT/service && mix test`
Expected: green. A red test elsewhere means an existing test proposes two terms spelled alike in one bounded context: STOP and report it (see Do Not Modify).

**Step 6: Commit**

```bash
git -C $WT add service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs
git -C $WT commit -F - <<'EOF'
feat: refuse a term spelled like one of its bounded context

`BR-82: No two terms of one bounded context are spelled alike`, as
`UC-101 §2b1: Send a proposal` runs it: a proposed term clashes with
a standing term, or one of its own proposal, whatever the case.
EOF
```

---

### Task 3: A successor or a retirement frees the spelling

**Records:** `BR-82: No two terms of one bounded context are spelled alike` §1, §2, §5; `UC-101 §2b1: Send a proposal`

**Files:**
- Modify: `service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs` (add tests before the final `end`)
- Modify: `service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher`

**Step 1: Write the failing tests**

```elixir
  # BR-82 §1: No two terms of one bounded context are spelled alike
  test "the one where Ola renames a term to a spelling its bounded context does not have", %{writer: w} do
    %{"?quote" => "UL-1"} = standing!(w, term_in("?quote", "Quote", "BC-1"))

    assert {:ok, _} = propose(w, term_in("?offer", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))
  end

  # BR-82 §2: No two terms of one bounded context are spelled alike
  test "the one where Ola renames a term to a spelling its bounded context already has", %{writer: w, conn: c} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert rows == [row("?new", "Offer", ["UL-2"])]
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UL-1")
  end

  # BR-82 §5: No two terms of one bounded context are spelled alike
  test "the one where the same proposal supersedes the term that has the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    assert {:ok, _} =
             propose(w, [
               term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-2"]}),
               term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})
             ])
  end

  # BR-82: No two terms of one bounded context are spelled alike
  test "a proposal that retires the term with the spelling may take it", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))

    assert {:ok, _} =
             propose(w, term_in("?new", "Offer", "BC-1"), retires: [%{"id" => "UL-1", "reason" => "Offer is redefined."}])
  end
```

**Step 2: Run the tests to see them fail**

Run: `cd $WT/service && mix test test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
Expected: the §5 test and the retirement test FAIL (refused by `@rule`, the standing "Offer" still counted); §1 and §2 pass.

**Step 3: Count out what the proposal supersedes or retires**

In the rule, after the `CALL (p) { ... RETURN collect(n.id) AS live }` block, add:

```cypher
CALL (live) {
  OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(old:Record)
  WHERE n.id IN live
  RETURN collect(old.id) AS replaced
}
CALL (p) {
  OPTIONAL MATCH (p)-[:RETIRES]->(r:Record)
  RETURN collect(r.id) AS retired
}
```

and change the filter line

```cypher
WITH t, bc, o WHERE o.id IN live OR now = 'Accepted'
```

to

```cypher
WITH t, bc, o WHERE o.id IN live OR (now = 'Accepted' AND NOT o.id IN replaced + retired)
```

`replaced` is built from the live records only, so a successor a revision removed (Abandoned) no longer frees the spelling; Task 4 tests that.

**Step 4: Run the tests to see them pass**

Run: `cd $WT/service && mix test test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
Expected: 9 tests, 0 failures.

**Step 5: Commit**

```bash
git -C $WT add service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs
git -C $WT commit -F - <<'EOF'
feat: a proposal may take a spelling it supersedes

`BR-82: No two terms of one bounded context are spelled alike` §5: a
term the proposal supersedes or retires will not stand, so it holds
no spelling against the proposal's own terms.
EOF
```

---

### Task 4: The rule at revision

**Records:** `BR-82: No two terms of one bounded context are spelled alike` §1, §2, §3, §4, §5, §7; `UC-101 §2b1: Send a proposal`; `UC-97: Revise a proposal`

The rule reads the graph after the write, so these tests are expected to pass on arrival; they pin the revision path, where a replaced record is rewritten whole and a removed one is Abandoned. If one fails, use @recs-systematic-debugging before changing the rule.

**Files:**
- Modify: `service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`

**Step 1: Write the tests**

A revised record is sent whole: its `"supersedes"` and its `BELONGS_TO` edge are sent again (`RecordWrites.replace/3` drops and rewrites them).

```elixir
  # BR-82 §1: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a rename to a spelling its bounded context does not have", %{writer: w} do
    %{"?quote" => "UL-1"} = standing!(w, term_in("?quote", "Quote", "BC-1"))
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-2", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})
  end

  # BR-82 §2: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a rename to a spelling its bounded context already has", %{writer: w, conn: c} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-3", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})

    assert rows == [row("UL-3", "Offer", ["UL-2"])]
    assert {:ok, %{record: %{"title" => "Bid"}, status: "Proposed"}} = Reads.show(c, "UL-3")
  end

  # BR-82 §3: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a rename to a spelling another bounded context has", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")])

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-3", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})
  end

  # BR-82 §4: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a new term to a spelling of its bounded context", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-2", "Offer", "BC-1")]})

    assert rows == [row("UL-2", "Offer", ["UL-1"])]
  end

  # BR-82 §5: No two terms of one bounded context are spelled alike
  test "the one where a revision adds the rename after the successor of the term with the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-2"]}))

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})
  end

  # BR-82 §5: No two terms of one bounded context are spelled alike
  test "the one where a revision removes the successor of the term with the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    {:ok, %{proposal: "TRF-3", ids: %{"?bid" => "UL-3", "?new" => "UL-4"}}} =
      propose(w, [
        term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-2"]}),
        term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})
      ])

    assert {:refused, [%{rule: @rule, rows: rows}]} = revise(w, "TRF-3", %{"remove" => ["UL-3"]})
    assert rows == [row("UL-4", "Offer", ["UL-2"])]
  end

  # BR-82 §7: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a term to a spelling that differs only in case", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-2", "OFFER", "BC-1")]})

    assert rows == [row("UL-2", "OFFER", ["UL-1"])]
  end
```

**Step 2: Run the tests**

Run: `cd $WT/service && mix test test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
Expected: 16 tests, 0 failures. Before trusting a pass, break the rule once to see the revision tests can fail: change `toLower(o.title) = toLower(t.title)` to `o.title = t.title`, run, see the §7 revision test fail, and restore the line.

**Step 3: Commit**

```bash
git -C $WT add service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs
git -C $WT commit -F - <<'EOF'
test: the spelling rule at revision

`BR-82: No two terms of one bounded context are spelled alike` runs
when a proposal is revised, as `UC-101 §2b1: Send a proposal` gives;
these tests play its examples on the revision path.
EOF
```

---

### Task 5: The rule at acceptance

**Records:** `BR-82: No two terms of one bounded context are spelled alike` §1, §3, §5, §6, §7; `UC-109 §5b1: Agree to a proposal`

**Files:**
- Modify: `service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
- Modify: `service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher`

**Step 1: Write the failing tests**

```elixir
  # BR-82 §6: No two terms of one bounded context are spelled alike
  test "the one where two open proposals each propose the spelling", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-2", ids: %{"?offer" => "UL-1"}}} = propose(w, term_in("?offer", "Offer", "BC-1"), title: "Ola's")
    {:ok, %{proposal: "TRF-3", ids: %{"?offer" => "UL-2"}}} = propose(w, term_in("?offer", "Offer", "BC-1"), title: "Mara's")

    assert {:ok, _} = agree(w, "TRF-2")
    assert {:refused, [%{rule: @rule, rows: rows}]} = agree(w, "TRF-3")
    assert rows == [row("UL-2", "Offer", ["UL-1"])]
    assert {:ok, %{status: "Proposed"}} = Reads.show(c, "UL-2")
  end

  # BR-82 §6: No two terms of one bounded context are spelled alike
  test "the one where Mara revises her proposal after Ola's is accepted", %{writer: w} do
    {:ok, %{proposal: "TRF-2"}} = propose(w, term_in("?offer", "Offer", "BC-1"), title: "Ola's")
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?offer", "Offer", "BC-1"), title: "Mara's")
    {:ok, _} = agree(w, "TRF-2")

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-2", "Offer", "BC-1")]})

    assert rows == [row("UL-2", "Offer", ["UL-1"])]
  end

  # BR-82 §7: No two terms of one bounded context are spelled alike
  test "the one where two open proposals propose spellings that differ only in case", %{writer: w} do
    {:ok, %{proposal: "TRF-2"}} = propose(w, term_in("?offer", "Offer", "BC-1"), title: "Ola's")
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?offer", "offer", "BC-1"), title: "Mara's")

    assert {:ok, _} = agree(w, "TRF-2")
    assert {:refused, [%{rule: @rule, rows: rows}]} = agree(w, "TRF-3")
    assert rows == [row("UL-2", "offer", ["UL-1"])]
  end

  # BR-82 §1: No two terms of one bounded context are spelled alike
  test "the one where Ola's rename to a spelling its bounded context does not have is accepted", %{writer: w, conn: c} do
    %{"?quote" => "UL-1"} = standing!(w, term_in("?quote", "Quote", "BC-1"))
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?offer", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert {:ok, _} = agree(w, "TRF-3")
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UL-1")
  end

  # BR-82 §3: No two terms of one bounded context are spelled alike
  test "the one where a rename to a spelling another bounded context has is accepted", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")])

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))
    assert {:ok, _} = agree(w, "TRF-3")
  end

  # BR-82 §5: No two terms of one bounded context are spelled alike
  test "the one where the proposal that supersedes the term with the spelling is accepted", %{writer: w, conn: c} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    {:ok, %{proposal: "TRF-3"}} =
      propose(w, [
        term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-2"]}),
        term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})
      ])

    assert {:ok, _} = agree(w, "TRF-3")
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UL-2")
  end

  # UC-91: Abandon a proposal
  test "a proposal refused at acceptance can be abandoned", %{writer: w} do
    {:ok, %{proposal: "TRF-2"}} = propose(w, term_in("?offer", "Offer", "BC-1"), title: "Ola's")
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?offer", "Offer", "BC-1"), title: "Mara's")
    {:ok, _} = agree(w, "TRF-2")
    {:refused, _} = agree(w, "TRF-3")

    assert {:ok, _} = abandon(w, "TRF-3")
  end
```

**Step 2: Run the tests to see them fail**

Run: `cd $WT/service && mix test test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
Expected: the two §6/§7 acceptance tests FAIL (`{:ok, ...}` where `{:refused, ...}` was matched: at acceptance the proposal's records are already Accepted, so the rule finds none of them live) and so does the abandon test (its `{:refused, _} = agree(...)` does not match). The rest pass.

**Step 3: Count the proposal's records live at acceptance**

In the rule, change

```cypher
  WITH n, s WHERE s = 'Proposed'
```

to

```cypher
  WITH n, s WHERE s = 'Proposed' OR (s = 'Accepted' AND $op = 'agree')
```

and add the fourth citation line after the third at the top of the file:

```cypher
// UC-109 §5b1: Agree to a proposal
```

**Step 4: Run the tests to see them pass**

Run: `cd $WT/service && mix test test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs`
Expected: 23 tests, 0 failures.

**Step 5: Commit**

```bash
git -C $WT add service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs
git -C $WT commit -F - <<'EOF'
feat: check spellings when a proposal is accepted

`BR-82: No two terms of one bounded context are spelled alike` §6: of
two open proposals taking one spelling, the second is refused when it
is accepted, as `UC-109 §5b1: Agree to a proposal` gives.
EOF
```

---

### Task 6: Verify

**Records:** `BR-82: No two terms of one bounded context are spelled alike`

Use @recs-verification-before-completion.

**Step 1: The whole service suite**

Run: `cd $WT/service && mix test`
Expected: green. A red test elsewhere: STOP and report it with its rows.

**Step 2: recs-db's suite**

Run: `cd $WT/recs_db && mix test`
Expected: green.

**Step 3: The rule file says nothing but citations**

Run: `grep -n '//' $WT/service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher`
Expected: exactly the four citation lines (`BR-82`, `ADR-115 §Decision`, `UC-101 §2b1`, `UC-109 §5b1`), each a record name and nothing more. And `grep -n '#' $WT/service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs` shows only citation lines. Neither file says "part" for a section.

**Step 4: Report** to the foreman: the commits, the test counts, and that `rework.org`'s to-do "the write rule refusing a term spelled like a standing term of the same bounded context" is ready for the foreman to tick.
