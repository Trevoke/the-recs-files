# A term or a called use case cited with the words its sentence says: Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-executing-plans (or recs-subagent-driven-development) to implement this plan task-by-task.

**Goal:** recs-db and the records service read, show, bind and move an edge written as `IO-68`'s `described` gives it (`[[EX-13][lent]]`) as they already do one written as `cited` gives it (`[[EX-12 §2]]`), keeping its description as written; and the code's citations of the eight records `TRF-114` superseded point at their successors.

**Architecture:** Two regular expressions and four functions read a record's text today, and each matches only the `cited` form, so a `described` edge passes through all of them as plain text. Each takes a second alternative for `described` (`[[name][description]]`, no sections): recs-db's `RecordText.@edge` (so `edge_names`, hence `RecordInFile.check_handles`, reads its handle, and `fill` leaves it as written) and `RecordText.@cites_line` (a data description's citation line); the service's `Handles.@edge` (a drawn identifier replaces the handle, the description stays) and `EdgeMoves.@cited` (a move rewrites the identifier, the description stays, and the as-of read puts the old identifier back the same way). No schema or HTTP shape changes; an `EdgeMove` node's `cited` already keeps the text it rewrote, from which the undo reads the description. One write rule is added (Task 7): the service reads the names each record a propose or a revise writes cites in double brackets, outside blocks, passes them to the rule as a parameter, and the rule refuses one that is none of that record's edges.

**Tech Stack:** Elixir 1.19 / OTP 28, ExUnit; the records service (`service/`, Plug + Bandit, Boltx to `relate serve`, Relate 1.2.0); recs-db, an escript (`recs_db/`).

Source: `TRF-114: Cite each term a sentence uses and each use case a step calls, with the words the sentence says`, accepted 2026-12-07T00:21:51Z; `rework.org`, the sub-items of "A record's text cites a term in brackets", among them the ruling of 2026-12-07 for a write rule (Task 7), drafted in `rework-material/drafts/bracket-has-edge/proposal.org` and not yet agreed; `rework-material/drafts/cite-terms/impact.md` (c). Code read on branch `congruence` at 36d5475. Records read from the live store with `recs-db show|proposal` on 2026-12-06. Test counts measured at 36d5475: service 392, recs-db 186.

---

## Design summary

### What TRF-114's records make the code do

`TRF-114` proposed eight successors. Read against the code, five say something the code must do, and three say nothing new to it:

| Successor | What the code must do |
|---|---|
| `ADR-86 §Decision, §Consequences: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` | recs-db shows a uses or calls edge's words (§Decision); an edge moved to a successor keeps its words (§Consequences). |
| `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` | The grammar's `described = "[[" name "][" description "]]"`, `description = 1*((VCHAR except "[" and "]") / SP)`. recs-db: sends the text as it holds each edge; "the service replaces a handle in it with the identifier it draws for that handle, and leaves a description as it is"; shows a `described` edge "as the text holds it"; reads no edge in a block. The service: moves an edge "and never rewrites a description". |
| `IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` | `cites = (cited / described) *(", " (cited / described)) LF`: recs-db accepts a `described` edge in the line before the block (its example `[[EX-31][proposal]], [[?identifier]]`). |
| `IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` | recs-db refuses a file "where a handle in an edge or a text heads no record of the file"; its example's text is `[[?quote][quote]]`, whose handle "the service replaces ... and leaves the word as it is". |
| `BR-58: An updated edge goes to the successor and sections that carry what its record rests on` | Examples 1-4 as `BR-45` had them; example 5 (a renamed term invalidates the sentence) is the agent's to find (`UC-74: Find what a proposal changes`), not the code's: the in-place move keeps the word, which Task 5 makes the code do. |
| `UL-48: Citation`, `ADR-87: Each term and each bounded context is a record of its own` | Nothing new for the code. |
| `UI-30: The reply that shows a proposal` | Its new 'Set aside' part is the agent's reply: the records set aside are the agent's judgement over related records (`UC-74 §3`), and no record has the store or the proposal file hold them (`IO-66`, `DD-35` unchanged). recs-db's `proposal` command keeps doing what `UI-26` had it do. Nothing new for the code; the skill text carries it, outside this plan. |

### What stays as it is

- `RecordText.fill` already leaves `[[EX-13][lent]]` as written, but only because `@edge` misses it (impact.md (c)). Task 2 makes it read the form and still leave it.
- A `described` edge with sections (`[[EX-12 §2][words]]`) is no edge of either form: the grammar gives `described` no sections. That is also the form recs-db shows a `cited` edge in (`[[EX-12 §2][EX-12 §2: Renew a loan]]`), so a shown edge with sections is never read back as an edge.
- `migration.ex`'s citation regexes ran once (`ADR-83`), and stay.
- No check that each uses or calls edge is cited in brackets: that direction comes with the bracketing pass (rework.org, 2026-12-07). The other direction, each bracket one of the record's edges, is Task 7's write rule.

### Approaches weighed

1. **One regular expression with two alternatives per site** (chosen). Each site keeps one scan, so block handling, offsets and the order of places are unchanged; the callback tells the forms apart by which groups matched (verified on Elixir 1.19: `Regex.scan(..., return: :index)` gives `{-1, 0}` for an unset group, `Regex.scan/2` drops trailing unset groups, `Regex.replace/3` passes `""` for an unset group).
2. A shared module for the edge grammar used by both projects. recs-db and the service are separate Mix projects with no shared dependency; adding one is more than this change needs.
3. A second scan for `described` edges at each site. Two passes over the same text would have to merge offsets in `EdgeMoves`, where order matters to `apply_places` and to the undo.

### What the later bracketing pass needs from this code

The pass (rework.org: one proposal, about 94 successors, drafted by script and reviewed as `TRF-101` was) needs, before it can be sent:
- recs-db to read `[[?h][words]]` as an edge, so a successor bracketing a term the same proposal drafts is checked for its handle (Task 2), and a data description's citation line with a USES edge is accepted (Task 3);
- the service to replace those handles and keep the words (Task 4);
- the agreement's moves to rewrite identifiers in `described` edges, keeping the words, and the as-of reads to undo them (Tasks 5, 6 and 8): once the pass is agreed, every later supersession of a term moves `described` edges;
- `rework-material/drafts/cite-terms/generator.py` reads texts and edges from the live store (GET only) and writes a proposal file; `cite-each-edge/verify.py` and `review.py` are the `TRF-101` precedents for checking a generated file. Task 7's write rule runs against the pass's file when it is sent, so the generator writes an edge for each bracket it writes.

---

## How to Speak

The ubiquitous language is in the records database, read with `cd recs_db && ./recs-db show ID`. This plan's work touches these defined terms (as the store holds them on 2026-12-06):

- **Edge** (`UL-46: Edge`) — what the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it names.
- **Citation** (`UL-48: Citation`) — a reference to a record by its record name, with any sections it means written after its identifier, or by its identifier and the words a sentence says for it; or to a heading of the knowledge base.
- **Term** (`UL-15: Term`) — a word, or a few words, that the ubiquitous language defines within one bounded context.
- **Handle** (`UL-44: Handle`) — the name a proposal gives a record it proposes, until the record has an identifier.
- **Identifier** (`UL-25: Identifier`) — the part of a record name that tells one record from every other.
- **Record name** (`UL-29: Record name`) — a record's identifier and its title, together.
- **Section** (`UL-26: Section`) — a part of a record that a citation can refer to.
- **Successor** (`UL-7: Successor`) — a record that replaces one or more superseded records.
- **Invalidated sentence** (`UL-35: Invalidated sentence`) — a sentence that a record change makes untrue.
- **Version** (`UL-38: Version`) — the time a set of record and status changes is written together.
- **Proposal** (`UL-40: Proposal`), **Record** (`UL-1: Record`), **Standing record** (`UL-10: Standing record`).

Words the accepted records use as they use them, and no term: **cited** and **described**, the two forms of an edge in `IO-68`'s grammar, and **description**, its part; **uses edge**, **calls edge**, **imports edge** (`ADR-86`, `IO-69`); **move** of an edge (`ADR-81`, `DD-28`); **block** (`IO-32`); **as of** a version (recs-db's `--as-of`).

Names in code this plan introduces, each an implementation name and no term: `EdgeMoves.names/1` and the rule parameter `"brackets"` (Task 7). The new regex alternative lives in the existing `@edge`, `@cited` and `@cites_line` attributes; `EdgeMoves.form/2` is a second arity of `form/1`.

Use them exactly, in code, tests and commit messages. Coin nothing; where a task seems to need a word not listed here, stop and ask.

## Do Not Modify

- The records database at `/home/stag/.local/share/recs/store`, and the service running on port 4790 against it. No task restarts that service on this plan's code. Read records only with `cd recs_db && ./recs-db show|cites|cited-by|uses|lineage|proposal ID` in the main tree; never `propose`, `supersede`, `revise`, `accept`, `abandon` or `retire`.
- `rework.org`, `docs/`, `AGENTS.md`, `CONTRIBUTING.md`, `skills/`, `.claude/skills/`, `evals/`.
- `rework-material/drafts/`, and this plan and its questions file.
- `service/priv/rules/*.cypher`: no query changes to an existing file. Task 1 changes one comment line in one file; Task 7 adds one file.
- `service/lib/recs_service/migration.ex` and `service/lib/mix/tasks/recs.migrate.ex`: Task 1 changes comment lines only.
- Test fixtures that hold a record identifier as data, not as a citation: `"[[ADR-76 §Decision]]"` in `recs_db/test/recs_db/record_text_test.exs:331-365`, `"UL-9"` in `service/test/recs_service/change_test.exs:80-83`. They are text a test feeds in; no sweep touches them.

No record is written by an executor. If any task seems to require changing a record, STOP and raise it with the record keeper. The plan does not proceed around it.

## Reading List

Read before executing any task, in this order, with `cd recs_db && ./recs-db show ID`:

1. `ADR-86 §Decision, §Consequences: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` — a uses and a calls edge written with the words its sentence says; recs-db shows those words; a moved edge keeps them.
2. `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` — the grammar (`cited`, `described`, `description`), what recs-db and the service each do, and its four examples. Tasks 2-8.
3. `IO-32: A block is read whole, from its begin line to its end line` — VCHAR is any character but a line break and a space; no edge is read in a block.
4. `IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` — the `cites` line and its third example. Task 3.
5. `IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` — "recs-db, reading" and the example "a new term". Task 2.
6. `ADR-81 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place` — which edges move, and the text rewritten in place, at the agreeing version.
7. `ADR-66 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote` — what the undo reads. Task 6.
8. `BR-58: An updated edge goes to the successor and sections that carry what its record rests on` — examples 3 and 5.
9. `UI-30: The reply that shows a proposal` and `UC-78 §3: Review a proposal` — Task 1's repointed sites, and why 'Set aside' is not code.
10. `ADR-87 §Decision: Each term and each bounded context is a record of its own`, `UL-48: Citation` — Task 1's repointed sites.
11. Once accepted, the records of `rework-material/drafts/bracket-has-edge/proposal.org`: the business rule `?bracket-edge` ("A proposed record's text cites in double brackets only records it has an edge to") and `?send`, the successor of `UC-84: Send a proposal` that cites it at 2b1 — Task 7. Also `ADR-74 §Decision: Hold the write rules in the records service` and `UL-46: Edge`.

## Cataloged-Text Ordering

No task writes text a message catalog or UI record holds. Task 2's refusal of a `described` edge whose handle heads no record of the file is the refusal `IO-70` already gives and recs-db already words ("?quote heads no record of this file"); the test asserts that existing wording.

Task 7's refusal is a write rule's, replied as `UI-25: The reply that tells the record keeper why a write rule refused a change` gives, which recs-db already renders for every rule; its rows carry `record` and `cited`, and no text is added.

---

## Where to run

Run in a worktree (`recs-using-git-worktrees`). recs-db: `cd <worktree>/recs_db && mix test`. The service: `cd <worktree>/service && RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate mix test` (each `RelateCase` test opens a store of its own; nothing touches port 4790). One agent at a time runs `git add` / `git commit` in the worktree.

---

### Task 1: Repoint the code's citations of the records TRF-114 superseded

**Records:** `TRF-114`'s eight successors; `ADR-86`, `IO-68`, `IO-69`, `IO-70`, `ADR-87`, `BR-58`, `UI-30` as each site cites them.

Each pair below was checked: the successor carries, at the sections given, what the citing site rests on. `ADR-61 §Decision`'s text is the first and last sentences of `ADR-86 §Decision`; `ADR-76 §Decision` is `ADR-87 §Decision` word for word; `BR-45`'s examples 1 and 2 are `BR-58`'s examples 1 and 2; `IO-65`, `IO-64`, `IO-56` and `UI-26` are whole-record citations whose successors keep every statement the sites rest on and add to them. `UL-9: Citation` has no citation in the code (`change_test.exs:80-83` holds `"UL-9"` as data).

**Files (32 comment lines):**

| Old citation | New citation | Sites |
|---|---|---|
| `ADR-61 §Decision: A record's text cites each of its edges without the record name of the record it names` | `ADR-86 §Decision: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` | `service/lib/recs_service/migration.ex:20` |
| `IO-65: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets` | `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` | `service/lib/recs_service/migration.ex:21`, `service/lib/recs_service/handles.ex:5`, `service/lib/recs_service/edge_moves.ex:3`, `service/test/recs_service/edge_moves_reads_test.exs:13`, `service/test/recs_service/edge_moves_agree_test.exs:89`, `service/test/recs_service/edge_moves_test.exs:218`, `service/test/recs_service/edge_moves_test.exs:235`, `recs_db/lib/recs_db/record_text.ex:57`, `recs_db/lib/recs_db/record_text.ex:62`, `recs_db/lib/recs_db/record_in_file.ex:118` |
| `ADR-76 §Decision: Each term and each bounded context is a record of its own` | `ADR-87 §Decision: Each term and each bounded context is a record of its own` | `service/lib/recs_service/migration.ex:245`, `service/priv/rules/a_term_belongs_to_one_bounded_context.cypher:2` (a `//` comment) |
| `BR-45 §1, §2: An updated edge goes to the successor and sections that carry what its record rests on` | `BR-58 §1, §2: An updated edge goes to the successor and sections that carry what its record rests on` | `service/lib/recs_service/migration.ex:286`, `service/test/recs_service/migration_run_test.exs:216` |
| `UI-26: The reply that shows a proposal` | `UI-30: The reply that shows a proposal` | `service/lib/recs_service/reads.ex:593`, `service/test/recs_service/proposal_reads_test.exs:65`, `service/test/recs_service/web_test.exs:171`, `recs_db/lib/recs_db/cli.ex:135`, `recs_db/lib/recs_db/cli.ex:321`, `recs_db/test/recs_db/cli_test.exs:572` |
| `IO-56: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` | `IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` | `recs_db/lib/recs_db/record_in_file.ex:1`, `recs_db/lib/recs_db/record_in_file.ex:117`, `recs_db/test/recs_db/record_in_file_test.exs:16`, `:101`, `:107`, `:222`, `:238` |
| `IO-64: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` | `IO-69: ` + the same title | `recs_db/lib/recs_db/record_text.ex:180`, `recs_db/test/recs_db/record_text_test.exs:312`, `:328`, `recs_db/test/recs_db/record_in_file_test.exs:245` |

**Step 1: Confirm the sites**

Run (from the worktree root):
```bash
grep -rnE "^\s*(#|//) *(ADR-61|UL-9|ADR-76|IO-65|IO-64|IO-56|UI-26|BR-45)\b" service/lib service/test service/priv recs_db/lib recs_db/test | wc -l
```
Expected: `32`.

**Step 2: Rewrite each comment line**

Replace each old citation with its new one, whole line for whole line, with a script confined to `service/lib service/test service/priv recs_db/lib recs_db/test` (never the repository root: `.worktrees/` holds other checkouts). Match the whole old citation text, not the identifier alone, so the fixtures in "Do Not Modify" are untouched.

**Step 3: Verify**

Run the Step 1 grep again. Expected: `0`.
Run: `git diff --stat` — expected 20 files, 32 lines changed, comment lines only (`git diff -U0 | grep '^[-+] ' | grep -vE '^[-+]\s*(#|//) '` prints nothing).
Run both suites. Expected: service `392 tests, 0 failures`; recs-db `186 tests, 0 failures`.

**Step 4: Commit**

```bash
git add service/lib service/test service/priv recs_db/lib recs_db/test
git commit -F - <<'EOF'
Repoint code citations to TRF-114's successors

TRF-114 superseded ADR-61, ADR-76, IO-65, IO-64, IO-56, UI-26 and
BR-45; each citing site now names ADR-86, ADR-87, IO-68, IO-69,
IO-70, UI-30 and BR-58, at the sections that carry what it rests on.
EOF
```

---

### Task 2: recs-db reads a described edge, checks its handle, and shows it as written

**Records:** `IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`; `IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`; `ADR-86 §Decision: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`.

**Files:**
- Modify: `recs_db/lib/recs_db/record_text.ex:4` (`@edge`), `:58` (`edge_names/1`), `:82-89` (`fill_line/2`)
- Test: `recs_db/test/recs_db/record_in_file_test.exs`, `recs_db/test/recs_db/cli_test.exs`

**Step 1: Write the failing tests**

In `record_in_file_test.exs`, after the test "a bare handle in the text, in prose or in a block, is plain text; ...", with the comment line citing `IO-70: A record in a file is ...` above the first and `IO-68: An edge is written ...` above both:

```elixir
  test "a handle in a described edge that heads a record of the file is read" do
    rs =
      records(
        "* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nThe last day on which a [[?quote][quote]] can be accepted.\n"
      )

    assert :ok = RecordInFile.check_handles(rs, "f.org")
  end

  test "a handle in a described edge that heads no record of the file is refused at its line, and a described edge with sections is no edge" do
    rs = records("* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\nThe last day on which a [[?quote][quote]] can be accepted.\n")

    assert {:error, "f.org:6: ?quote heads no record of this file"} =
             RecordInFile.check_handles(rs, "f.org")

    assert :ok = RecordInFile.check_handles(records("* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\nSee [[?quote §2][quote]].\n"), "f.org")
  end
```

In `cli_test.exs`, after "an edge with no sections is shown with the record name alone", with the comment lines citing `IO-68: An edge is written ...` and `ADR-86 §Decision: A record's text cites ...`:

```elixir
  test "a described edge is shown as the text holds it, beside a cited edge filled in" do
    s = shown("The library [[EX-13][lent]] the book, as [[EX-12 §2]] says.\n",
              [%{"to" => "EX-13", "title" => "Lend", "sections" => [], "rel" => "USES"},
               %{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "The library [[EX-13][lent]] the book, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
  end
```

**Step 2: Run to see them fail**

Run: `cd recs_db && mix test test/recs_db/record_in_file_test.exs test/recs_db/cli_test.exs`
Expected: the second `record_in_file_test` test FAILS (`check_handles` returns `:ok`: `edge_names` misses `[[?quote][quote]]`). The first passes (nothing to refuse) and the `cli_test` one passes (`fill` misses the form); both stay as guards of the change in Step 3.

**Step 3: Implement**

In `record_text.ex`, replace `@edge` and `edge_names/1` and `fill_line/2`:

```elixir
  @edge ~r/\[\[(?:([^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)|([^\s\[\]§]+)\]\[([^\[\]\r\n]+))\]\]/u
```

```elixir
  def edge_names(line) do
    for match <- Regex.scan(@edge, line) do
      case match do
        [_, "", "", name, _] -> name
        [_, name | _] -> name
      end
    end
  end
```

```elixir
  defp fill_line(line, titles) do
    Regex.replace(@edge, line, fn
      whole, "", "", _name, _description ->
        whole

      whole, name, sections, _, _ ->
        case titles do
          %{^name => title} -> "[[#{name}#{sections}][#{name}#{sections}: #{title}]]"
          _ -> whole
        end
    end)
  end
```

The comment above `edge_names/1` and `fill/2` stays the `IO-68` citation (Task 1); add `ADR-86 §Decision: ...` above `fill/2`.

**Step 4: Run the tests**

Run: `cd recs_db && mix test`
Expected: `189 tests, 0 failures`.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_in_file_test.exs recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
recs-db reads a described edge and shows it as written

IO-68 writes a uses or calls edge as [[name][description]]; IO-70
refuses a handle in the text that heads no record of the file, and
ADR-86 has recs-db show the description as the text holds it.
EOF
```

---

### Task 3: A data description's citation line accepts a described edge

**Records:** `IO-69: A data description's text is a line citing its edges, ...` (the `cites` rule and its third example); `IO-68: An edge is written ...`.

**Files:**
- Modify: `recs_db/lib/recs_db/record_text.ex:2` (`@cites_line`)
- Test: `recs_db/test/recs_db/record_text_test.exs` (after "a data description's line of citations before its block is accepted", line ~335)

**Step 1: Write the failing tests**

With the comment line citing `IO-69: A data description's text is ...` above each:

```elixir
  test "a data description's line of citations accepts a described edge, its words holding a comma" do
    assert {:ok, %{}, [%{"key" => "v1"}]} =
             form("DD", "[[EX-31][proposal]], [[?identifier]]\n" <> @dd, @imports)

    assert {:ok, %{}, [%{"key" => "v1"}]} =
             form("DD", "[[EX-12 §Decision]], [[EX-31][a proposal, revised]], [[DD-25]]\n" <> @dd, @imports)
  end

  test "a described edge with sections in the line of citations is refused at that line" do
    assert {:error, 0, "a data description's text holds nothing outside its lean block but one line of citations before it"} =
             form("DD", "[[EX-31 §1][proposal]]\n" <> @dd, @imports)
  end
```

**Step 2: Run to see them fail**

Run: `cd recs_db && mix test test/recs_db/record_text_test.exs`
Expected: the first FAILS (`{:error, 0, ...}`); the second passes, and guards Step 3.

**Step 3: Implement**

Replace `@cites_line` with:

```elixir
  @one_edge "(?:\\[\\[[^\\s\\[\\]§]+(?: §[^\\s,\\]]+(?:, §[^\\s,\\]]+)*)?\\]\\]|\\[\\[[^\\s\\[\\]§]+\\]\\[[^\\[\\]\\r\\n]+\\]\\])"
  @cites_line Regex.compile!("^#{@one_edge}(?:, #{@one_edge})*$", "u")
```

**Step 4: Run the tests**

Run: `cd recs_db && mix test`
Expected: `191 tests, 0 failures`.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_text_test.exs
git commit -F - <<'EOF'
Accept a described edge in a data description's citation line

IO-69 cites a data description's USES edges in the line before its
block, as IO-68's described form, with the words its docstrings say.
EOF
```

---

### Task 4: The service replaces a handle in a described edge and keeps its description

**Records:** `IO-68: An edge is written ...` ("the service replaces a handle in it with the identifier it draws for that handle, and leaves a description as it is"); `IO-70` (its example "a new term"); `ADR-79 §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`.

**Files:**
- Modify: `service/lib/recs_service/handles.ex:3` (`@edge`), `:25-32` (`edges_in/2`)
- Test: `service/test/recs_service/handles_test.exs`; `service/test/recs_service/edge_moves_agree_test.exs` (a `RelateCase` file whose tests take `%{writer: w, conn: c}` and alias `Reads`)

**Step 1: Write the failing tests**

In `handles_test.exs`, with the comment line citing `IO-68: An edge is written ...`:

```elixir
  test "a handle in a described edge is replaced and its description kept, a handle in the description and in a block left" do
    ids = %{"?quote" => "UL-36"}
    text = "A [[?quote][quote]] or [[?quote][the ?quote]], and [[?quote §2][quote]].\n#+begin_example\n[[?quote][quote]]\n#+end_example"

    assert "A [[UL-36][quote]] or [[UL-36][the ?quote]], and [[?quote §2][quote]].\n#+begin_example\n[[?quote][quote]]\n#+end_example" ==
             Handles.replace_edges(text, ids)
  end

  test "a described edge naming an identifier is left as written" do
    assert "[[UL-3][quote]]" == Handles.replace_edges("[[UL-3][quote]]", %{"?quote" => "UL-36"})
  end
```

In `edge_moves_agree_test.exs`, after "an imports edge moves to the successor, and its citation in the text with it", with comment lines citing `IO-68: An edge is written ...` and `IO-70: A record in a file is ...`:

```elixir
  test "a proposed term's text keeps the words of a described edge to a term of the same proposal", %{writer: w, conn: c} do
    ids =
      standing!(w, [
        draft("UL", "?quote", %{"title" => "Quote"}),
        draft("UL", "?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[?quote][quote]] can be accepted.\n",
                                 "cites" => [%{"to" => "?quote", "rel" => "USES"}]})
      ])

    quote = ids["?quote"]
    assert {:ok, %{record: %{"text" => text}}} = Reads.show(c, ids["?expiry"])
    assert text == "The last day on which a [[#{quote}][quote]] can be accepted.\n"
  end
```


**Step 2: Run to see them fail**

Run: `cd service && RECS_RELATE_BIN=... mix test test/recs_service/handles_test.exs test/recs_service/edge_moves_agree_test.exs`
Expected: the first `handles_test` test and the `edge_moves_agree_test` test FAIL (the handle stays `?quote`); the second `handles_test` test passes, and guards Step 3. (If the `edge_moves_agree_test` test is refused instead by `referenced_record_exists`, which reads edges and not text, read the refusal before changing anything: it would mean a write rule reads the text, which no rule did at 36d5475.)

**Step 3: Implement**

```elixir
  @edge ~r/\[\[(?:(\?[^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)|(\?[^\s\[\]§]+)\]\[([^\[\]\r\n]+))\]\]/u
```

```elixir
  defp edges_in(line, ids) do
    Regex.replace(@edge, line, fn
      whole, "", "", name, description ->
        case ids do
          %{^name => id} -> "[[#{id}][#{description}]]"
          _ -> whole
        end

      whole, name, sections, _, _ ->
        case ids do
          %{^name => id} -> "[[#{id}#{sections}]]"
          _ -> whole
        end
    end)
  end
```

**Step 4: Run the tests**

Run: `cd service && RECS_RELATE_BIN=... mix test`
Expected: `395 tests, 0 failures`.

**Step 5: Commit**

```bash
git add service/lib/recs_service/handles.ex service/test/recs_service/handles_test.exs service/test/recs_service/edge_moves_agree_test.exs
git commit -F - <<'EOF'
Replace a handle in a described edge, keeping its words

IO-68: the service replaces a handle with the identifier it draws
and leaves a description as it is; IO-70's new-term example.
EOF
```

---

### Task 5: A move rewrites a described edge's identifier and keeps its description

**Records:** `IO-68: An edge is written ...` ("rewrites its name and sections, wherever the text cites it, ... and never rewrites a description"); `ADR-86 §Consequences: A record's text cites ...` ("An edge moved to a successor keeps its words"); `ADR-81 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place`; `BR-58 §3: An updated edge goes to the successor and sections that carry what its record rests on`.

**Files:**
- Modify: `service/lib/recs_service/edge_moves.ex:8` (`@cited`), `:159-168` (`citations/2`), `:191-208` (`apply_places/4`), `:210-211` (`form/1`, beside which `form/2` goes)
- Test: `service/test/recs_service/edge_moves_test.exs` (at its end)

**Step 1: Write the failing tests**

With comment lines citing `IO-68: An edge is written ...`, `ADR-86 §Consequences: ...` and `BR-58 §3: ...`:

```elixir
  @uses %{"from" => nil, "rel" => "USES", "to" => "UL-13", "edge_sections" => [], "successor" => "UL-21", "sections" => []}

  test "a uses edge's described citation is rewritten to the successor, its words kept, beside a cited edge to the same record" do
    text = "The library [[UL-13][lent]] the book; a [[UL-13][loan]] lasts as [[UL-13]] says.\n"
    {r, places} = EdgeMoves.rewrite(%{text: text, parts: [], fields: %{}}, @uses, [])
    assert r.text == "The library [[UL-21][lent]] the book; a [[UL-21][loan]] lasts as [[UL-21]] says.\n"
    assert [%{cited: "[[UL-13][lent]]"}, %{cited: "[[UL-13][loan]]"}, %{cited: "[[UL-13]]"}] = places
  end

  test "a described citation is not the edge of a move that names sections" do
    text = "The library [[UL-13][lent]] it.\n"
    record = %{text: text, parts: [], fields: %{}}
    assert {^record, []} = EdgeMoves.rewrite(record, %{@uses | "edge_sections" => ["2"]}, [])
  end

  test "a calls edge's described citation in a step is rewritten in the text and the part" do
    move = %{"from" => "3", "rel" => "CALLS", "to" => "UC-30", "edge_sections" => [], "successor" => "UC-31", "sections" => []}
    {r, _} = EdgeMoves.rewrite(rec([{"3", "The agent [[UC-30][validates the proposal against the standing records]]."}]), move, ["3"])
    assert r.text == "3. The agent [[UC-31][validates the proposal against the standing records]].\n"
    assert [%{"text" => "The agent [[UC-31][validates the proposal against the standing records]]."}] = r.parts
  end
```

**Step 2: Run to see them fail**

Run: `cd service && mix test test/recs_service/edge_moves_test.exs` (pure unit tests; `RECS_RELATE_BIN` is still needed if `test_helper.exs` starts Relate — use the full command).
Expected: the first and third FAIL (the described citations are left); the second passes, and guards Step 3.

**Step 3: Implement**

```elixir
  @cited ~r/\[\[(?:([^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)|([^\s\[\]§]+)\]\[([^\[\]\r\n]+))\]\]/u
  @described ~r/^\[\[[^\s\[\]§]+\]\[([^\[\]\r\n]+)\]\]$/u
```

```elixir
  defp citations(s, move) do
    wanted = MapSet.new(move["edge_sections"])

    @cited
    |> Regex.scan(s, return: :index)
    |> Enum.flat_map(fn
      [{at, len}, {n, nl}, {sa, sl}] ->
        if binary_part(s, n, nl) == move["to"] and MapSet.new(sections(binary_part(s, sa, sl))) == wanted,
          do: [{at, len}],
          else: []

      [{at, len}, _, _, {n, nl}, _] ->
        if binary_part(s, n, nl) == move["to"] and MapSet.size(wanted) == 0, do: [{at, len}], else: []
    end)
  end
```

In `apply_places/4`, the replacement is computed per place from the text it replaces:

```elixir
  defp apply_places(s, key, found, move) do
    rewritten =
      found
      |> Enum.reverse()
      |> Enum.reduce(s, fn {at, len}, acc ->
        binary_part(acc, 0, at) <> form(move, binary_part(s, at, len)) <> binary_part(acc, at + len, byte_size(acc) - at - len)
      end)

    {places, _} =
      Enum.map_reduce(found, 0, fn {at, len}, delta ->
        cited = binary_part(s, at, len)
        place = %{key: key, offset: length(String.to_charlist(binary_part(rewritten, 0, at + delta))), cited: cited}
        {place, delta + byte_size(form(move, cited)) - len}
      end)

    {rewritten, places}
  end
```

```elixir
  defp form(move, cited) do
    case Regex.run(@described, cited) do
      [_, description] -> "[[" <> move["successor"] <> "][" <> description <> "]]"
      nil -> form(move)
    end
  end
```

(`form/1` stays as it is.)

**Step 4: Run the tests**

Run: `cd service && RECS_RELATE_BIN=... mix test`
Expected: `398 tests, 0 failures`.

**Step 5: Commit**

```bash
git add service/lib/recs_service/edge_moves.ex service/test/recs_service/edge_moves_test.exs
git commit -F - <<'EOF'
Move a described edge's identifier and keep its words

IO-68: a move rewrites the name wherever the text cites the edge and
never rewrites a description; ADR-86: a moved edge keeps its words.
EOF
```

---

### Task 6: An as-of read puts a described edge back as it stood

**Records:** `ADR-66 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote`; `IO-68: An edge is written ...` (recs-db shows the text "as it stood at the version read").

**Files:**
- Modify: `service/lib/recs_service/edge_moves.ex:69-76` (`turn_text/2`)
- Test: `service/test/recs_service/edge_moves_test.exs`

**Step 1: Write the failing test**

With comment lines citing `ADR-66 §Consequences: ...` and `IO-68: An edge is written ...`:

```elixir
  test "a described citation rewritten by a move is read as of before it as it was" do
    text = "The library [[UL-13][lent]] the book, as [[UL-13]] says.\n"
    before = %{text: text, parts: [], fields: %{}}
    {now, places} = EdgeMoves.rewrite(before, @uses, [])

    hist =
      Map.merge(@uses, %{"at" => "2026-12-07T10:00:00Z", "order" => 0, "keys" => Enum.map(places, & &1.key),
                         "offsets" => Enum.map(places, & &1.offset), "cited" => Enum.map(places, & &1.cited)})

    edge = %{"to" => "UL-21", "rel" => "USES", "sections" => [], "from" => nil}
    assert {[%{"to" => "UL-13"}], ^before} = EdgeMoves.undo([edge], now, [hist], "2026-12-06T00:00:00Z")
  end
```

**Step 2: Run to see it fail**

Expected: FAIL with `ArgumentError` "a rewritten edge stands at its offset" (`put_back` looks for `[[UL-21]]` where `[[UL-21][lent]]` stands).

**Step 3: Implement**

In `turn_text/2`, give each place the form it was rewritten to:

```elixir
    Enum.reduce(places, record, fn {key, offset, cited}, record -> turn_place(record, key, offset, cited, form(move, cited)) end)
```

**Step 4: Run the tests**

Run: `cd service && RECS_RELATE_BIN=... mix test`
Expected: `399 tests, 0 failures`.

**Step 5: Commit**

```bash
git add service/lib/recs_service/edge_moves.ex service/test/recs_service/edge_moves_test.exs
git commit -F - <<'EOF'
Read a moved described edge as of before its move

ADR-66 keeps the text a move rewrote; the undo now finds the
described form the move wrote, words and all.
EOF
```

---

### Task 7: A write rule refuses a proposed record whose text cites in double brackets a record it has no edge to

**Precondition:** the record keeper has agreed to `rework-material/drafts/bracket-has-edge/proposal.org` and it is accepted. It is not at the time of writing (rework.org, 2026-12-07: "A write rule of the service refuses a proposal whose record's text cites in double brackets a record it has no edge to"). Read the accepted records with `recs-db show`, and write `BR-59` and `UC-87` below as the identifiers the service drew for `?bracket-edge` and `?send`. If the draft is not accepted, or is accepted with other wording, STOP: this task is written against the draft. Tasks 2-6 come first: the rule reads both of `IO-68`'s forms through Task 5's `@cited`.

**Records:** `BR-59: A proposed record's text cites in double brackets only records it has an edge to` (the draft's `?bracket-edge`; its rule and examples 1-6); `UC-87 §2b1: Send a proposal` (the draft's `?send`, which cites it at 2b1); `ADR-86 §Decision, §Consequences: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` ("What a record's text cites in double brackets is one of the record's edges"; "the text and the edges cannot part"); `IO-68: An edge is written ...` (`cited` and `described`; "reads no edge inside a block"); `IO-32: A block is read whole, from its begin line to its end line`; `ADR-74 §Decision: Hold the write rules in the records service`; `UI-25: The reply that tells the record keeper why a write rule refused a change` (a record of the refused proposal named by its handle).

The other direction (each uses and calls edge cited in brackets) is not in this task: it comes with the bracketing pass (rework.org, 2026-12-07).

**How the service has the text and the edges at rule time.** `Proposals.write/3` (`service/lib/recs_service/proposals.ex:6-29` propose, `:32-80` revise) binds each handle in a record's text to its drawn identifier (`Handles.bind`, `:9`), writes the record with its text (`RecordWrites.create`, `record_writes.ex:8`, `Record.text`; a part's text is `Part.text`, `:71`) and its edges (`RecordWrites.cite`), all in one transaction, and returns `params/7` (`:228-262`); `Writer` then runs `Rules.check(tx, state.rules, params, handles)` (`writer.ex:45`) in that same transaction, so each rule sees the written text and edges, and `Rules.spell` (`rules.ex:22-30`) writes each drawn identifier in a row back as its handle. Relate's Cypher has `=~` (a `recs-db read` with `r.text =~ '(?s).*\\[\\[.*'` returned 213 records, 2026-12-07) but no function that returns each match, so the names each text cites in double brackets are read in Elixir, outside blocks, and passed to the rule as a parameter, as `references` is. A use case's, a business rule's and an architectural decision's parts are read out of the record's text (`IO-70: A record in a file is ...`, "text"), so the record's text alone is read.

**Where the rule must not fire.** Measured on the live store with a GET read on 2026-12-07 (`recs-db --json read` of each record's latest status, its text, and its edges from the record or a part, `SUPERSEDES` included; then a scan of each Accepted or Proposed text, outside blocks, for both forms): of 136 Accepted records and no Proposed one, one text cites in double brackets a record it has no edge to: `UC-74: Find what a proposal changes`, whose Business rules line reads `- 7, 8: [[BR-45]]` while its edges from steps 7 and 8 were moved to `BR-58` when `TRF-114` was agreed (each of those `EdgeMove` nodes has `cited: []`: the move rewrote nothing, since the line lies outside steps 7 and 8). So the rule reads only the texts of the records a propose or a revise writes: never a standing record's, never at agreement or abandonment (`params/7` is given no written records there, so the parameter is empty), and never at migration (`recs.migrate` writes through no rule). Example 6 of the business rule is this case. The `UC-74` text is listed as open in `cite-terms-code-questions.md`.

**Files:**
- Create: `service/priv/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher` (named from the agreed title, as the other rule files are)
- Modify: `service/lib/recs_service/edge_moves.ex` (a public `names/1` beside `blocks/1`); `service/lib/recs_service/proposals.ex:228-262` (`params/7`: a `"brackets"` key)
- Test: `service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs` (new); `service/test/recs_service/edge_moves_test.exs` (one test, at its end)

**Step 1: Write the failing tests**

In `edge_moves_test.exs`, with comment lines citing `IO-68: An edge is written ...` and `IO-32: A block is read whole, from its begin line to its end line`:

```elixir
  test "the names a text cites in double brackets, in either form, once each, and none inside a block" do
    text = "A [[UL-36][quote]] and [[UC-84 §2b1]], [[UL-36]] again.\n#+begin_example\n[[UL-99][x]]\n#+end_example\n"
    assert ["UL-36", "UC-84"] == EdgeMoves.names(text)
  end
```

The rule's test file is headed by a comment line citing `BR-59: A proposed record's text cites in double brackets only records it has an edge to`, with `use RecsService.RelateCase, async: false`, `@rule "a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to"`, `setup %{conn: c}, do: seed_bounded_context(c)`, and a private `revised/2` as `test/rules/revise_only_proposed_test.exs:6-11` writes it. Each test has the comment line `# BR-59 §k: A proposed record's text cites in double brackets only records it has an edge to` for its example k:

```elixir
  defp quote!(w), do: standing!(w, term("?quote", %{"title" => "Quote"}))["?quote"]

  test "the one where the term cited is one of the record's edges", %{writer: w} do
    q = quote!(w)

    assert {:ok, _} =
             propose(w, term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}][quote]] can be accepted.\n",
                                          "cites" => [%{"to" => q, "rel" => "USES"}]}))
  end

  test "the one where the record holds no edge to the term its text cites", %{writer: w} do
    q = quote!(w)

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?expiry", "cited" => ^q}]}]} =
             propose(w, term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}][quote]] can be accepted.\n"}))
  end

  test "the one where the cited record is of the same proposal", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?expiry", "cited" => "?quote"}]}]} =
             propose(w, [term("?quote", %{"title" => "Quote"}),
                         term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[?quote][quote]] can be accepted.\n"})])
  end

  test "the one where a revision adds the citation", %{writer: w} do
    q = quote!(w)
    period = standing!(w, term("?period", %{"title" => "Loan period"}))["?period"]
    uses = [%{"to" => "BC-99", "rel" => "BELONGS_TO"}, %{"to" => q, "rel" => "USES"}]

    {:ok, %{proposal: ola, ids: %{"?expiry" => expiry}}} =
      propose(w, term("?expiry", %{"title" => "Expiry date", "text" => "A [[#{q}][quote]].\n", "cites" => [%{"to" => q, "rel" => "USES"}]}))

    assert {:refused, [%{rule: @rule, rows: [%{"record" => ^expiry, "cited" => ^period}]}]} =
             revise(w, ola, %{"records" => [revised(expiry, %{"title" => "Expiry date", "text" => "A [[#{q}][quote]], within the [[#{period}][loan period]].\n", "cites" => uses})]})
  end

  test "the one where the citation is inside a block", %{writer: w} do
    q = quote!(w)

    assert {:ok, _} =
             propose(w, draft("UI", "?screen", %{"title" => "The quote screen", "text" => "#+begin_example\nA [[#{q}][quote]].\n#+end_example\n"}))
  end

  test "the one where a standing record's text cites a record it has no edge to", %{writer: w, conn: c} do
    %{"?renew" => renew, "?return" => return} = library!(w)
    rows!(c, "MATCH (r:Record {id: $id})-[:HAS_PART]->(:Part)-[e:CITES]->(:Record {id: $renew}) DELETE e", %{"id" => return, "renew" => renew})

    assert {:ok, _} =
             propose(w, draft("UC", "?fine", %{"title" => "Pay a fine", "text" => "3. Ola pays, as [[#{return}]] says.\n",
                                               "parts" => [%{"kind" => "Step", "key" => "3", "text" => "Ola pays, as [[#{return}]] says."}],
                                               "cites" => [%{"to" => return, "from" => "3"}]}))
  end
```

Example 6's setup removes the standing record's edge directly, as `seed_record` writes outside the writer, since no proposal can make such a record once the rule stands; `library!`'s `Return a book` keeps `[[?renew §4]]`, drawn, in its text. Read each `{:refused, ...}` in full on its first run: where another rule also refuses, the fixture is wrong, not the rule.

**Step 2: Run to see them fail**

Run: `cd service && RECS_RELATE_BIN=... mix test test/recs_service/edge_moves_test.exs test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs`
Expected: the `names/1` test fails (`undefined function`); the tests of examples 2, 3 and 4 fail (`{:ok, _}` where a refusal is asserted); examples 1, 5 and 6 pass, and guard Step 3.

**Step 3: Implement**

`edge_moves.ex`, beside `blocks/1`, with comment lines citing `IO-68: An edge is written ...` and `IO-32: A block is read whole, from its begin line to its end line`. `@cited` is Task 5's, whose name is group 1 in `cited` and group 3 in `described`:

```elixir
  def names(text) do
    ranges = blocks(text)

    @cited
    |> Regex.scan(text, return: :index)
    |> Enum.reject(fn [{at, _} | _] -> in_ranges?(ranges, at) end)
    |> Enum.map(fn
      [_, {n, nl} | _] when n >= 0 -> binary_part(text, n, nl)
      [_, _, _, {n, nl} | _] -> binary_part(text, n, nl)
    end)
    |> Enum.uniq()
  end
```

`proposals.ex`, `params/7`, one more key in the map it returns (with `EdgeMoves` added to the module's `alias RecsService.{...}` line):

```elixir
      "brackets" => for(r <- written, name <- EdgeMoves.names(r["text"]), do: %{"record" => r["id"], "cited" => name}),
```

Agreement and abandonment pass `written = []`, so the list is empty there.

The rule file:

```cypher
// BR-59: A proposed record's text cites in double brackets only records it has an edge to
// UC-87 §2b1: Send a proposal
UNWIND $brackets AS b
MATCH (r:Record {id: b.record})
WHERE NOT EXISTS {
  MATCH (r)-[:HAS_PART*0..1]->()-[e]->(:Record {id: b.cited})
  WHERE type(e) IN ['SUPERSEDES', 'CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
}
RETURN r.id AS record, b.cited AS cited
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), split(cited, '-')[0], toInteger(split(cited, '-')[1])
```

`SUPERSEDES` is among the edges, as `UL-46: Edge` defines one ("from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to"). A bracket naming a record that exists nowhere has no edge either, so this rule names it.

**Step 4: Run the tests**

Run: `cd service && RECS_RELATE_BIN=... mix test`
Expected: `406 tests, 0 failures`. Any other test that now fails sends a text citing in double brackets a record it holds no edge to (`test/recs_service/edge_moves_propose_test.exs`, `proposals_test.exs` and `edge_moves_agree_test.exs` hold bracketed texts): read it, and where the test asserts nothing about that bracket, give its fixture the edge, never weakening the rule; name each such fixture in the commit message. Tasks 4 and 8 already give each bracket they send its edge.

The live service on port 4790 runs this rule only once restarted on this code, which no task here does. Once it is, `cd recs_db && ./recs-db proposals` lists any open proposal whose texts it would refuse at its next revision (none was open on 2026-12-07), and the bracketing pass's file is first dry-run with `./recs-db check form FILE`.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher service/lib/recs_service/edge_moves.ex service/lib/recs_service/proposals.ex service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs service/test/recs_service/edge_moves_test.exs
git commit -F - <<'EOF'
Refuse a proposed record whose text cites a record it has no edge to

BR-59, cited by UC-87 §2b1: the service reads the names each written
record's text cites in double brackets, outside blocks, in both of
IO-68's forms, and refuses a propose or a revise where one is none
of that record's edges. Standing records' texts are not read.
EOF
```

---

### Task 8: Agreeing moves a term's uses edge, keeps its words, and reads as it stood before

**Records:** `ADR-81 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place`; `IO-68: An edge is written ...` (its example "a term used", shown after `EX-13: Lend` is superseded by `EX-21: Lend`); `BR-58 §3: An updated edge goes to the successor and sections that carry what its record rests on`.

**Files:**
- Test: `service/test/recs_service/edge_moves_agree_test.exs` (after "an imports edge moves to the successor, and its citation in the text with it")

**Step 1: Write the test**

With comment lines citing `IO-68: An edge is written ...`, `ADR-81 §Decision: ...` and `ADR-66 §Consequences: ...`:

```elixir
  test "a uses edge moves to the term's successor, and its citation in the text keeps its words", %{writer: w, conn: c} do
    lend = standing!(w, draft("UL", "?lend", %{"title" => "Lend"}))["?lend"]
    text = "The library [[#{lend}][lent]] the book to Ola on 1 October.\n"
    loan = standing!(w, draft("UL", "?loan", %{"title" => "Loan", "text" => text, "cites" => [%{"to" => lend, "rel" => "USES"}]}))["?loan"]

    {:ok, %{ids: new, version: made}} =
      propose(w, draft("UL", "?lend2", %{"title" => "Lend", "supersedes" => [lend]}),
        moves: [%{"record" => loan, "edge" => %{"to" => lend, "rel" => "USES"}, "successor" => "?lend2"}]
      )

    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?lend2"]))
    lend2 = new["?lend2"]
    assert [%{"to" => ^lend2, "rel" => "USES"}] = Reads.cites(c, loan)
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, loan)
    assert now == "The library [[#{lend2}][lent]] the book to Ola on 1 October.\n"
    assert {:ok, %{record: %{"text" => ^text}}} = Reads.show(c, loan, as_of: made)
  end
```

**Step 2: Run it**

Run: `cd service && RECS_RELATE_BIN=... mix test test/recs_service/edge_moves_agree_test.exs`
Expected: PASS on Tasks 5 and 6 (this test joins them through `Proposals` and `Reads`; on 36d5475 the text assertion fails, which `git stash` of Tasks 5-6's `edge_moves.ex` shows if the executor wants to see it fail first).

**Step 3: Run all suites**

Run: both suites.
Expected: service `407 tests, 0 failures`; recs-db `191 tests, 0 failures`.

**Step 4: Commit**

```bash
git add service/test/recs_service/edge_moves_agree_test.exs
git commit -F - <<'EOF'
Test that agreeing moves a uses edge and keeps its words

IO-68's example: after EX-13: Lend is superseded and the edge moved,
the sentence still says "lent", citing the successor; read as of
before the agreement, it cites the term it named then.
EOF
```

---

## Expected test counts

| After task | service | recs-db |
|---|---|---|
| start (36d5475) | 392 | 186 |
| 1 | 392 | 186 |
| 2 | 392 | 189 |
| 3 | 392 | 191 |
| 4 | 395 | 191 |
| 5 | 398 | 191 |
| 6 | 399 | 191 |
| 7 | 406 | 191 |
| 8 | 407 | 191 |

Final: service 407, recs-db 191.

## Not in this plan

- A check that each uses or calls edge is cited in brackets: it comes with the bracketing pass (rework.org, 2026-12-07).
- The text of `UC-74: Find what a proposal changes`, which still cites `BR-45` in its Business rules line, and the move that left it so: `cite-terms-code-questions.md`, "Also open".
- The bracketing pass itself (one proposal of about 94 successors).
- The writer's side of `IO-68` and `IO-69`, and the 'Set aside' part of `UI-30`, in the `recs-*` skill text.
- `skills/recs-writing-records/SKILL.md:23, :112` name `UL-9` as an old-numbering illustration (`UL-9: Deadline`), not as `UL-9: Citation`; skill text, outside this plan's modality.

### Task 9: A move rewrites an edge wherever the record's text cites it

**Defect** (found 2026-12-07): `IO-68` says a move rewrites the edge "wherever the text cites it". TRF-114 moved `UC-74`'s step 7 and 8 cites edges from `BR-45` to `BR-58`, yet `UC-74`'s Business rules line still reads `- 7, 8: [[BR-45]]`: the move nodes show nothing rewritten there. The rewrite reaches only the text of the part that holds the edge.

**Records:** `IO-68` (a move rewrites the identifier, and sections where it names them, wherever the text cites the edge; never a description); `ADR-81 §Decision` ("rewrite the record's text where it cites that edge, in place"); `ADR-86 §Consequences`.

1. Use `recs-systematic-debugging`: find where `EdgeMoves.rewrite` limits itself to the holding part's text; confirm against the UC-74 case.
2. RED: a test against Relate: a use case whose step 7 holds a cites edge to a business rule, and whose Business rules section (another part) also cites it in brackets; a proposal supersedes the rule; after agreement both places name the successor, and an as-of read before the move gives both as they stood.
3. GREEN: the minimal change; the move node records each text it rewrote, so `undo` puts each back.
4. Measure, read only (GET reads or recs-db, never a write to 4790): every standing record whose text cites in double brackets a record that is not standing (or not one of its edges). List them in the report, one line each. Do NOT repair the store: how stale texts are repaired is the record keeper's to decide.

**Expected:** service +1 test over Task 8's count.
