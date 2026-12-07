# The code after the bracketing pass Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-executing-plans (or recs-subagent-driven-development) to implement this plan task-by-task.

**Goal:** Realize `TRF-116: Cite in double brackets each term a record uses and each use case it calls` in the service and in recs-db: the new write rule of `BR-60`, the JSON members `"sections"`/`"section"`, every "part" in the code that means a section renamed "section", and a one-off migration of the live store's labels.

**Architecture:** Elixir reads the facts the graph does not hold (each bracket's section and whether it has words; whether a use case has a field) and passes them to the write rules as parameters; a Cypher rule file under `service/priv/rules/` decides against the edges in the graph, as every write rule does. The store's `:Part` nodes and `HAS_PART` edges become `:Section` and `HAS_SECTION` in one migration (`RecsService.SectionMigration`, run by `mix recs.migrate_sections`), and every reader and writer moves to the new names in the same commit.

**Tech Stack:** Elixir (Mix), Boltx against relate 1.2 (`relate serve`, Cypher), ExUnit. Service tests in `service/` and recs-db tests in `recs_db/`, each `mix test`; the service tests start a real `relate serve` per test (`RecsService.RelateCase`).

Source: `rework-material/plans/edge-cited-code-design.md` (design), as settled by the record keeper in `rework.org`, sub-items of "[ ] Code after the bracketing pass" (2026-12-07). Where this plan and the design differ, this plan carries the settlement:

- The service matches no words. Whether a call's words or a field say a term is the agent's judgement. A uses or calls edge passes where its own bracket, with words, stands in the section it goes from, or anywhere in the text for an edge from the whole record. A uses edge also passes where it goes from a section in which a call's bracket (with words, naming a record that same section calls) stands, or where it goes from the whole record of a use case with a field (`BR-60`: a term counts as cited so). A calls edge passes only on its own bracket. Otherwise it is refused.
- A bracket without words (`[[UL-1]]`) is no citation of a term or a called use case (`IO-81`).
- The malformed-reply texts say "a section is an object" and "sections are a list".
- Every "part" in the code that means a section follows the rename, and the live store is migrated.

---

## Before you start (preamble)

The work happens in the worktree `/home/stag/src/workbench/recs-files-relatedb/.worktrees/after-migration` (branch `after-migration`). It stands at `1a0d35d`, an ancestor of `congruence`. Fast-forward it first:

```bash
git -C /home/stag/src/workbench/recs-files-relatedb/.worktrees/after-migration merge --ff-only congruence
git -C /home/stag/src/workbench/recs-files-relatedb/.worktrees/after-migration log --oneline -1
```
Expected: `258aa77 rework.org: every part in the code becomes section, the store migrated` (or later, if `congruence` moved).

This plan file lives untracked in the main tree at `/home/stag/src/workbench/recs-files-relatedb/rework-material/plans/edge-cited-code.md`; read it from there.

The worktree has no `.relate/` of its own. Every `mix test` in `service/` needs the binary from the main tree:

```bash
export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
```

Below, `$WT` is `/home/stag/src/workbench/recs-files-relatedb/.worktrees/after-migration`. Records are read only with recs-db from the **main tree**, against the live service:

```bash
cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show BR-60
```

If `curl -s 127.0.0.1:4790/projections/ADR` answers nothing, start the service as `AGENTS.md` says. Never run `propose`, `revise`, `accept`, `abandon`, `retire` or `supersede`.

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

- **Section** (`UL-63: Section`): a part of a record that a citation can refer to. In the code, everything that was a "part" of a record is a section: the `:Section` node, the `HAS_SECTION` edge, the `"sections"` JSON member, the `"section"` column.
- **Edge** (`UL-78: Edge`): what the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports, and the rest. An edge may name sections of the record it names.
- **Citation** (`UL-80: Citation`): a reference to a record by its record name, with any sections it means.
- **Term** (`UL-15: Term`): a word, or a few words, that the ubiquitous language defines within one bounded context.
- **Handle** (`UL-76: Handle`): the name a proposal gives a record it proposes, until the record has an identifier.
- **Proposal** (`UL-73: Proposal`): one or more record changes submitted together for the record keeper's agreement.
- **Standing record** (`UL-52: Standing record`): an accepted record that is not withdrawn.

Code words already in the code and kept: "bracket" (an edge written in double brackets in a record's text, `IO-81`'s `cited` or `described` form), "described" (a bracket written with words, `IO-81`'s `described`), "field" (a use case's field, `IO-76`), "write rule" (`ADR-104`).

Use them exactly, in code, tests, test names and commit messages. Coin nothing. Where a name below is new code (`SectionMigration`, `recs.migrate_sections`, `brackets/1`, the `"described"` key, the `"fields"` parameter), it is built from those words and from no new one.

## Do Not Modify

- The records store and every record in it (read only, through recs-db).
- `/home/stag/src/workbench/recs-files-relatedb/rework.org` and everything under `docs/`.
- The one-off migration of `ADR-111` and its fixtures: `service/lib/recs_service/migration.ex`, `service/lib/mix/tasks/recs.migrate.ex`, `service/test/support/migration_store.ex`. They read and write the store in the shape it had before this migration (`:Part`, `HAS_PART`, `"part:"` keys), and keep it (settled, 2026-12-07). Their tests change only where Tasks 1, 4 and 6 say (comments, the chained `SectionMigration.run/1`, the read replies' members).
- `recs_db/test/fixtures/` (proposal files: nothing in them says "part").

If any task seems to need a change to one of these, STOP and raise it with the foreman. The plan does not proceed around it.

## Reading List

Read before executing any task, in this order (`./recs-db show ID` from the main tree's `recs_db/`):

1. `UC-99: Send a proposal`: §2b, §2b1, where a write rule refuses the proposal and the agent tells the record keeper why.
2. `BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls`: the rule Task 9 builds; its examples 1 to 9 are Task 9's tests.
3. `IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`: the `cited` and `described` forms of a bracket.
4. `IO-72: A block is read whole, from its begin line to its end line`: no bracket inside a block counts.
5. `BR-81: A proposed record's text cites in double brackets only records it has an edge to`: the rule whose `$brackets` parameter Task 8 extends.
6. `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`: a record's member `"sections"` (Task 2).
7. `IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`: a refusal row's column `"section"` (Task 3), the malformed reply (Task 2).
8. `UI-34: The reply that tells the record keeper why a write rule refused a change`: names a section of a handle as `?renew §3: Renew a loan` (Task 3).
9. `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines`: the fields Task 8 passes; its "section headings" are the h2 headings `record_text.ex` reads (Task 7).
10. `ADR-104: Hold the write rules in the records service`: every write rule is one Cypher file under `priv/rules/`.
11. `ADR-96: Keep a node for each move of an edge, with what the edge named before and the text it rewrote`: the `EdgeMove` nodes whose `keys` Task 4 migrates.
12. `ADR-95: Keep the history of the records as the time each record was written and a node for each status change`: why a read as of an earlier version reads the same section nodes (Task 4).
13. `IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text` and `DD-38: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports`: Task 10 confirms nothing in the code changes for them.

Knowledge base entries the migration rests on (`docs/knowledge-base/`): `relate-numbers-each-committed-write-and-keeps-no-history-of-a-store.org`, `relate-lets-one-connection-open-a-store-for-writing.org`, `relate-serve-is-a-foreground-process-with-one-writer-per-store.org`, `a-copy-of-a-relate-store-is-whole-when-the-writer-takes-it-or-the-store-is-a-directory.org`.

## Cataloged-Text Ordering

Task 2 touches the malformed reply's problem texts (`IO-77`'s `malformed` member; no UI or MSG record holds their wording):

1. "a section is an object" and "sections are a list" are settled (record keeper, 2026-12-07, rework.org).
2. "from is the key of a section of the record that holds the edge" and "from is the key of a section of the citing record" are settled: every "part" meaning a section follows the rename (record keeper, 2026-12-07).
3. The failing test asserts the settled text character for character before the code emits it.

Task 9's refusal rows are rule rows (`IO-77`'s `refused` member), not cataloged text.

## Comments in the code

`AGENTS.md`'s rule: a comment is a citation of a record by its record name, or of a heading of `docs/knowledge-base/`, and nothing else. The snippets below carry no comments; where a task says a site cites a record, the executor writes that citation line, as the store gives the record name, above the site. `RecsService.SectionMigration` and `mix recs.migrate_sections` carry no comment: no record holds the store's labels.

---

## Task 0: Fast-forward and baseline

Run the preamble above. No commit.

---

## Task 1: Repoint the code's comment citations

**Records:** every record in the table below, opened with `show`.

**Files:** every file under `$WT/service/lib`, `$WT/service/test`, `$WT/service/priv`, `$WT/recs_db/lib`, `$WT/recs_db/test` that holds a comment line `# ID…: Title` or `// ID…: Title` (305 lines in all; 303 name records `TRF-116` superseded, 2 name records superseded twice).

Each such line names a record no longer standing. Rewrite each with its standing successor's record name, keeping the sections it cites.

| Cited | Successor (record name as the store gives it) |
|---|---|
| ADR-65 | ADR-95: Keep the history of the records as the time each record was written and a node for each status change |
| ADR-66 | ADR-96: Keep a node for each move of an edge, with what the edge named before and the text it rewrote |
| ADR-70 | ADR-100: Pass each version between the service and its clients as a string, to the nanosecond |
| ADR-78 | ADR-107: Hold each proposal as a node that links the records it proposes and the accepted records it would retire |
| ADR-79 | ADR-108: Number each category of record, and proposals, from a sequence of its own that the service draws |
| ADR-80 | ADR-109: Send each record change as its smallest unique representation |
| ADR-81 | ADR-110: Move each edge that says what a record rests on to the successor of the record it names, in place |
| ADR-83 | ADR-111: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions |
| ADR-85 | ADR-113: Every change to what an accepted record says supersedes it |
| ADR-86 | ADR-114: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says |
| ADR-87 | ADR-115: Each term and each bounded context is a record of its own |
| BR-27 | BR-66: A record has edges only to its own category and the categories its category points to |
| BR-28 | BR-67: No chain of edges leads back to the record it starts from |
| BR-40 | BR-75: A term belongs to one bounded context (superseded twice, through BR-53) |
| BR-46 | BR-68: A proposed record belongs to one proposal |
| BR-47 | BR-69: A proposal is accepted or abandoned once |
| BR-48 | BR-70: A proposal's records rest only on standing records and on one another |
| BR-49 | BR-71: A successor replaces only a standing record |
| BR-52 | BR-74: A proposal retires only a standing record |
| BR-55 | BR-77: A record a revision removes from its proposal is abandoned |
| BR-56 | BR-78: A proposal has a title |
| BR-57 | BR-79: A proposal moves each edge of a standing record to a record it supersedes |
| BR-58 | BR-80: An updated edge goes to the successor and sections that carry what its record rests on |
| BR-59 | BR-81: A proposed record's text cites in double brackets only records it has an edge to |
| DD-30 | DD-39: A retirement is the identifier of a record a proposal would retire, and the reason |
| DD-34 | DD-42: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to |
| DD-35 | DD-43: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves |
| IO-13 | IO-71: A record is named in a file by its handle or its identifier |
| IO-32 | IO-72: A block is read whole, from its begin line to its end line |
| IO-46 | IO-73: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves |
| IO-50 | IO-74: A business rule's text opens with its rule and numbers its examples |
| IO-51 | IO-75: An architectural decision's text holds its context, decision and consequences, in that order |
| IO-53 | IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines |
| IO-60 | IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle |
| IO-61 | IO-78: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes |
| IO-66 | IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves |
| IO-67 | IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves |
| IO-68 | IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets |
| IO-69 | IO-82: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered |
| IO-70 | IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text |
| UC-77 | UC-91: Abandon a proposal |
| UC-78 | UC-92: Review a proposal |
| UC-83 | UC-98: Agree to a proposal (superseded twice, through UC-86) |
| UC-85 | UC-97: Revise a proposal |
| UC-86 | UC-98: Agree to a proposal |
| UC-87 | UC-99: Send a proposal |
| UI-25 | UI-34: The reply that tells the record keeper why a write rule refused a change |
| UI-29 | UI-36: The reply that lists the open proposals, each by its source record |
| UI-30 | UI-37: The reply that shows a proposal |
| UL-48 | UL-80: Citation |

The table was read from `./recs-db lineage ID` on 2026-12-07. Before Step 2, re-run that for each row; if a successor differs, use the store's and tell the foreman.

**Step 1: Write the failing check.** Save it outside the repository (your session scratchpad), as `check_citations.sh`:

```bash
#!/usr/bin/env bash
# usage: check_citations.sh WORKTREE
set -u
wt=$1
recs=/home/stag/src/workbench/recs-files-relatedb/recs_db
bad=0
grep -rnE "^\s*(#|//) [A-Z]{1,4}-[0-9]+( §[^:]+)?: " "$wt/service/lib" "$wt/service/test" "$wt/service/priv" "$wt/recs_db/lib" "$wt/recs_db/test" |
while IFS= read -r line; do
  cite=$(printf '%s' "$line" | sed -E 's/^[^:]+:[0-9]+:\s*(#|\/\/) //')
  id=$(printf '%s' "$cite" | grep -oE '^[A-Z]{1,4}-[0-9]+')
  secs=$(printf '%s' "$cite" | sed -nE 's/^[A-Z]{1,4}-[0-9]+ (§[^:]+): .*/\1/p')
  title=$(printf '%s' "$cite" | sed -E 's/^[^:]+: //')
  shown=$(cd "$recs" && ./recs-db show "$id")
  head=$(printf '%s\n' "$shown" | sed -n 1p)
  status=$(printf '%s\n' "$shown" | sed -n 2p)
  [ "$head" = "$id: $title" ] || { echo "TITLE  $line"; bad=1; }
  case "$status" in Accepted*) ;; *) echo "STATUS $line ($status)";; esac
  for s in $(printf '%s' "$secs" | tr -d '§' | tr ',' ' '); do
    printf '%s\n' "$shown" | grep -qE "^[A-Za-z]+ $s( \(|:)" || echo "SECTION §$s  $line"
  done
done
```

**Step 2: Run it to see it fail.**
`bash check_citations.sh $WT | wc -l`
Expected: about 305 lines, every one `STATUS` (each names a superseded record), some also `TITLE`.

**Step 3: Rewrite the lines.** For each table row, one perl substitution over the five directories, keeping the sections:

```bash
cd $WT
files=$(grep -rlE "^\s*(#|//) [A-Z]{1,4}-[0-9]+" service/lib service/test service/priv recs_db/lib recs_db/test)
sub() { perl -pi -e "s{^(\s*(?:#|//) )$1((?: §[^:]+)?): .*\$}{\${1}$2\${2}: $3}" $files; }
sub 'ADR-65' 'ADR-95' 'Keep the history of the records as the time each record was written and a node for each status change'
sub 'ADR-66' 'ADR-96' 'Keep a node for each move of an edge, with what the edge named before and the text it rewrote'
# ... one line per row of the table, the title exactly as in the table
```

Write the remaining `sub` lines from the table yourself, one per row. Pass a title holding `'` (`ADR-114`, `BR-70`, `IO-76`, `IO-79`, `IO-80`, `IO-81`, `IO-83`) in double quotes; no title holds `$`, `@`, `{` or `}`. The pattern needs ` §` or `:` right after the number, so `BR-5` never matches `BR-55`.

**Step 4: Check each site's claim.** Re-run the check: `bash check_citations.sh $WT`. Expected: no output. For each `SECTION` line, open the successor and find the section that carries what the old one did; if none does, stop and tell the foreman (do not guess). Then read each rewritten site against the successor's section it cites, as `0b583b5` did for `TRF-114`: the citation must still carry what the code rests on.

**Step 5: Run both suites.** `cd $WT/service && mix test`; `cd $WT/recs_db && mix test`. Expected: green (comments only).

**Step 6: Commit.**
```bash
cd $WT && git add -u service recs_db && git commit -F - <<'EOF'
Repoint the code's citations to their standing successors

TRF-116 superseded 48 of the records the code cites, and BR-40 and
UC-83 were superseded twice. Each comment now names the standing
record and the section that carries what its site rests on.
EOF
```

---

## Task 2: A record's sections are sent and read as `"sections"`

**Records:** `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`; `IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` (the malformed reply).

**Files:**
- Modify: `$WT/service/lib/recs_service/change.ex` (`normalize/1`, `check_parts/3`, the `"parts"` reads, the four problem texts)
- Modify: `$WT/service/lib/recs_service/record_writes.ex` (`fill/3`: `record["parts"]` → `record["sections"]`)
- Modify: `$WT/service/lib/recs_service/handles.ex:49` (`Map.update!("parts", …)` → `"sections"`)
- Modify: `$WT/service/lib/recs_service/proposals/moves.ex`, `$WT/service/lib/recs_service/proposals.ex` wherever they read a written record's `"parts"`
- Modify: `$WT/recs_db/lib/recs_db/record_in_file.ex:67` (`"parts" => parts` → `"sections" => sections`)
- Test: `$WT/service/test/recs_service/change_test.exs`, `$WT/service/test/support/relate_case.ex` (`library!/1`, `renew_successor/1`), every service test draft with `"parts" =>` (grep below), `$WT/recs_db/test/recs_db/record_in_file_test.exs`, `$WT/recs_db/test/recs_db/proposal_file_test.exs`, `$WT/recs_db/test/recs_db/cli_test.exs` wherever a sent payload holds `"parts"`.

**Step 1: Write the failing tests.** In `change_test.exs` add:

```elixir
test "a record's sections are a list" do
  assert {:malformed, problems} =
           RecsService.Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
             "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "A", "text" => "a", "sections" => "x"}]})

  assert %{at: "change.records[0].sections", problem: "sections are a list"} in problems
end

test "a section is an object" do
  assert {:malformed, problems} =
           RecsService.Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
             "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "A", "text" => "a", "sections" => ["x"]}]})

  assert %{at: "change.records[0].sections[0]", problem: "a section is an object"} in problems
end

test "an edge's from is the key of a section" do
  assert {:malformed, problems} =
           RecsService.Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
             "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "A", "text" => "a", "cites" => [%{"to" => "UL-1", "from" => ""}]}]})

  assert %{at: "change.records[0].cites[0].from", problem: "from is the key of a section of the citing record"} in problems
end

test "a record's sections are read from \"sections\"" do
  {:ok, change} =
    RecsService.Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
      "records" => [%{"handle" => "?a", "kind" => "UC", "title" => "A", "text" => "1. a\n",
                      "sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}]}]})

  assert [%{"sections" => [%{"key" => "1", "kind" => "Step", "order" => 0}]}] = change.records
end
```

Check how `parse_op/1` returns a proposal (`{:ok, %{records: …}}`) by reading `change.ex`'s `proposal_op/2` and adjust the pattern to it; keep the assertion on `"sections"`.

Then rename the member in every test draft and in recs-db's tests:

```bash
cd $WT
grep -rln '"parts" =>' service/test recs_db/test
perl -pi -e 's/"parts" =>/"sections" =>/g' $(grep -rln '"parts" =>' service/test recs_db/test)
```

Leave alone, in those files, any `"parts"` that is a **read reply** member (`shown.parts`, `parts:` patterns on `Reads.show`/`Reads.context`, a search hit's `"parts"`, a cli_test reply fixture `"parts" => […]` for show/context/search): Task 6 renames those. Go through the grep hits and revert those by hand. Also leave `migration_run_test.exs`, `migration_plan_test.exs`, `recs.migrate_test.exs` alone.

**Step 2: Run to see it fail.**
`cd $WT/service && mix test test/recs_service/change_test.exs` — Expected: the three new tests FAIL (problem texts say "parts"; no `"sections"` key).
`cd $WT/service && mix test` — Expected: many failures (records sent with `"sections"` are refused as an unknown member or lose their sections).
`cd $WT/recs_db && mix test` — Expected: payload assertions FAIL.

**Step 3: Implement.** In `change.ex`: `normalize/1` writes `"sections" => Enum.with_index(Map.get(record, "sections", []), &normalize_part/2)`; `check_parts/3` reads `Map.get(record, "sections", [])`, builds paths `"#{at}.sections[#{i}]"`, and its problem texts are `"a section is an object"` and `"sections are a list"`; the two `from` texts (around lines 219 and 479) are `"from is the key of a section of the record that holds the edge"` and `"from is the key of a section of the citing record"`; wherever the change refuses an unknown record member, `"sections"` is the known one and `"parts"` is not. `record_writes.ex` `fill/3`: `record["sections"]` (both reads). `handles.ex`: `Map.update!("sections", …)`. In `proposals/` grep `\"parts\"` and move each read of a written record to `"sections"`. In recs-db `record_in_file.ex`: `"sections" => parts` (the local name changes in Task 7).

**Step 4: Run.** Both suites. Expected: green.

**Step 5: Commit.**
```bash
cd $WT && git add -u service recs_db && git commit -F - <<'EOF'
Send and read a record's sections as "sections"

IO-80 names a proposed record's member "sections"; recs-db sends it,
the service reads it, and the malformed reply says "a section is an
object" and "sections are a list" (IO-77).
EOF
```

---

## Task 3: A refusal row names a section as `"section"`

**Records:** `IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`; `UI-34: The reply that tells the record keeper why a write rule refused a change`; `BR-72: No citation joins a missing record or section` (the rule `citing_part_exists` holds).

**Files:**
- Modify: `$WT/service/lib/recs_service/change.ex` `normalize_cite/2`: `"part" => cite["from"]` → `"section" => cite["from"]`
- Modify: `$WT/service/lib/recs_service/record_writes.ex` `cite/2`: `c.part` → `c.section` (two places)
- Modify (`AS part` → `AS section`, and in `ORDER BY`; `c.part` → `c.section`):
  - `$WT/service/priv/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another.cypher` (lines 36, 38)
  - `$WT/service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher` (lines 29, 31)
  - `$WT/service/priv/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to.cypher` (lines 17, 18)
- Rename: `$WT/service/priv/rules/citing_part_exists.cypher` → `citing_section_exists.cypher` (`git mv`), its `c.part` → `c.section`, `AS part` → `AS section`, `ORDER BY record, section`; add the citation line of `BR-72` above it. (Its `HAS_PART`/`:Part` change in Task 4.)
- Modify: `$WT/recs_db/lib/recs_db/cli.ex` `titled/4` (line ~435): `row["part"]` → `row["section"]`
- Test: `$WT/service/test/recs_service/handles_test.exs` (lines 32, 48: `"part" => nil` → `"section" => nil`); `$WT/service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs` (lines 21, 27, 41, 48); `$WT/service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs` (line 28); `$WT/service/test/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs` (lines 26, 42); `$WT/service/test/recs_service/edge_moves_agree_test.exs` (line 270); `$WT/recs_db/test/recs_db/cli_test.exs` (line 319, the refusal row); a new rule test file `$WT/service/test/rules/citing_section_exists_test.exs`.

**Step 1: Write the failing tests.** In each listed test, a refusal row's `"part" =>` becomes `"section" =>`. Do not touch `"part"` in `proposals_test.exs` lines 178/185, `reads_test.exs` line 77, or `cli_test.exs` lines 160, 164, 397, 413, 472: those are read replies (Task 6). New `citing_section_exists_test.exs`, with the citation line of `BR-72` above the test:

```elixir
defmodule RecsService.Rules.CitingSectionExistsTest do
  use RecsService.RelateCase, async: false

  @rule "citing_section_exists"

  setup %{conn: c}, do: seed_bounded_context(c)

  test "an edge from a section the record does not have is refused, naming the section", %{writer: w} do
    renew = standing!(w, draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "1. The library renews the loan.\n",
                                                 "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The library renews the loan."}]}))["?renew"]

    assert {:refused, refusals} =
             propose(w, draft("UC", "?return", %{"title" => "Return a book", "text" => "1. The borrower returns the book.\n",
                                                 "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The borrower returns the book."}],
                                                 "cites" => [%{"to" => renew, "from" => "9"}]}))

    assert [%{"record" => "?return", "section" => "9", "referenced" => ^renew}] =
             for(%{rule: @rule, rows: rows} <- refusals, row <- rows, do: row)
  end
end
```

In `cli_test.exs` line 319, the fixture row is `%{"record" => "?renew", "section" => "5", "rel" => "CITES", "cited" => "EX-12"}`; the expected output's sorted keys move `section` after `rel`, and the record still reads `?renew §5: <title>`. Update the expected text accordingly.

**Step 2: Run to see it fail.** `cd $WT/service && mix test test/rules test/recs_service/handles_test.exs test/recs_service/edge_moves_agree_test.exs` — Expected: FAIL (rows hold `"part"`; `citing_section_exists` is no rule's name). `cd $WT/recs_db && mix test test/recs_db/cli_test.exs` — Expected: FAIL (no `§5`).

**Step 3: Implement** the file changes listed above.

**Step 4: Run.** Both suites. Expected: green.

**Step 5: Commit.**
```bash
cd $WT && git add -A service/priv/rules && git add -u service recs_db && git commit -F - <<'EOF'
Name a section in a refusal row as "section"

IO-77's refusal rows give the section of the record the edge goes
from as "section"; recs-db reads it to write ?renew §3 (UI-34). The
rule that BR-72 holds is citing_section_exists.
EOF
```

---

## Task 4: The store holds sections as `:Section` and `HAS_SECTION`, and a migration brings a store there

**Records:** `ADR-96: Keep a node for each move of an edge, with what the edge named before and the text it rewrote` (`EdgeMove.keys`); `ADR-95: Keep the history of the records as the time each record was written and a node for each status change` (sections are not versioned; a read as of a version undoes the edge moves after it by their keys).

What the migration must carry: relate keeps no history of a store (knowledge base, `relate-numbers-each-committed-write-and-keeps-no-history-of-a-store.org`). A section node has no version of its own; `Reads.show(…, as_of: v)` reads today's section nodes and undoes each `EdgeMove` after `v`, finding the section by the key `"part:<key>"` in the move's `keys`. So the migration relabels the nodes and edges **and** rewrites each `"part:<key>"` key to `"section:<key>"`, in the same change as the code that reads `"section:"`.

**Files:**
- Create: `$WT/service/lib/recs_service/section_migration.ex`
- Test: `$WT/service/test/recs_service/section_migration_test.exs`
- Modify (every `HAS_PART` → `HAS_SECTION`, every `:Part` → `:Section`, `src:Part` → `src:Section`, `partSearch` → `sectionSearch`):
  - `$WT/service/lib/recs_service/schema.ex` (the index statement: `"CREATE FULLTEXT INDEX sectionSearch IF NOT EXISTS FOR (n:Section) ON EACH [n.key, n.text]"`)
  - `$WT/service/lib/recs_service/record_writes.ex` (`replace/3`, `fill/3`: `CREATE (r)-[:HAS_SECTION]->(:Section:#{kind} {…})`, the interests `MATCH`, `cite/2`)
  - `$WT/service/lib/recs_service/reads.ex` (every query; `search/3`'s `queryNodes('sectionSearch', $q)`)
  - `$WT/service/lib/recs_service/proposals/moves.ex` (lines ~59–61, 213–214, 237, 245, 273)
  - `$WT/service/priv/rules/*.cypher` (every file grep finds: `a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to`, `citing_section_exists`, `cited_section_exists`, `a_proposals_records_rest_only_on_standing_records_and_on_one_another`, `a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes`, `no_chain_of_edges_leads_back_to_the_record_it_starts_from`)
  - `$WT/service/lib/recs_service/edge_moves.ex`: the place key prefix `"part:" <> k` → `"section:" <> k` in `rewrite/4`, and `turn_place(record, "part:" <> key, …)` → `"section:" <> key`
- Modify tests: every raw Cypher in `service/test` outside the old migration's files that says `HAS_PART`/`:Part` (e.g. `a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs` §6); `edge_moves_test.exs` expected keys `"part:2"` → `"section:2"`; and in `migration_run_test.exs`, chain the section migration (Step 1).
- Not modified: `migration.ex`, `recs.migrate.ex`, `migration_store.ex` (see Do Not Modify).

Facts checked against relate 1.2 on 2026-12-07 (in-memory store): `SET p:Section REMOVE p:Part` relabels; `CREATE (r)-[:HAS_SECTION]->(p) DELETE h` moves an edge; a list comprehension rewrites `keys`; `DROP INDEX partSearch IF EXISTS` and a new `sectionSearch` index answer `db.index.fulltext.queryNodes`; `CREATE (:Section:Section …)` gives one label. A section of kind `Section` (an ADR's) was `:Part:Section` and becomes `:Section`; every section carries `:Section`, and its `kind` property tells an ADR's apart (settled, 2026-12-07). The test "an architectural decision's section reads by its key once migrated" holds this.

**Step 1: Write the failing tests.** `section_migration_test.exs`:

```elixir
defmodule RecsService.SectionMigrationTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Reads, SectionMigration}

  setup %{conn: c}, do: seed_bounded_context(c)

  @unmigrate [
    "MATCH (p:Section) WHERE p.kind <> 'Section' REMOVE p:Section SET p:Part",
    "MATCH (p:Section) WHERE p.kind = 'Section' SET p:Part",
    "MATCH (r)-[h:HAS_SECTION]->(p) CREATE (r)-[:HAS_PART]->(p) DELETE h",
    "MATCH (m:EdgeMove) WHERE m.keys IS NOT NULL SET m.keys = [k IN m.keys | CASE WHEN k STARTS WITH 'section:' THEN 'part:' + substring(k, 8) ELSE k END]",
    "DROP INDEX sectionSearch IF EXISTS",
    "CREATE FULLTEXT INDEX partSearch IF NOT EXISTS FOR (n:Part) ON EACH [n.key, n.text]"
  ]

  defp unmigrate!(c), do: Enum.each(@unmigrate, &rows!(c, &1))

  defp moved!(w) do
    library!(w)
    {:ok, %{proposal: p, version: before}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    before
  end

  defp reads(c, before) do
    {:ok, now} = Reads.show(c, "UC-2")
    {:ok, then} = Reads.show(c, "UC-2", as_of: before)
    {Map.delete(now, :proposals), then, Reads.search(c, "reserved"), Reads.cited_by(c, "UC-3"), Reads.cites(c, "UC-2", as_of: before)}
  end

  test "a store of parts reads as it did once its parts are migrated to sections", %{writer: w, conn: c} do
    before = moved!(w)
    expected = reads(c, before)
    unmigrate!(c)

    assert {:ok, %{sections: s, has_section: h, edge_moves: m}} = SectionMigration.run(c)
    assert s > 0 and h > 0 and m > 0
    assert reads(c, before) == expected
    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Part) RETURN count(p) AS n")
    assert [%{"n" => 0}] = rows!(c, "MATCH ()-[h:HAS_PART]->() RETURN count(h) AS n")
  end

  test "a read as of a version before a move gives the section's text as it stood", %{writer: w, conn: c} do
    before = moved!(w)
    unmigrate!(c)
    {:ok, _} = SectionMigration.run(c)

    {:ok, then} = Reads.show(c, "UC-2", as_of: before)
    assert then.record["text"] =~ "[[UC-1 §4]]"
  end

  test "an architectural decision's section reads by its key once migrated", %{writer: w, conn: c} do
    %{"?adr" => adr} =
      standing!(w, draft("ADR", "?adr", %{"title" => "Decide", "text" => "** Context\nThe context.\n",
                                          "sections" => [%{"kind" => "Section", "key" => "Context", "text" => "The context."}]}))

    expected = Reads.show(c, adr)
    unmigrate!(c)
    assert [%{"l" => labels}] = rows!(c, "MATCH (:Record {id: $id})-[:HAS_PART]->(p {key: 'Context'}) RETURN labels(p) AS l", %{"id" => adr})
    assert Enum.sort(labels) == ["Part", "Section"]

    {:ok, _} = SectionMigration.run(c)

    assert Reads.show(c, adr) == expected
    assert [%{"l" => ["Section"], "k" => "Section"}] =
             rows!(c, "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section {key: 'Context'}) RETURN labels(p) AS l, p.kind AS k", %{"id" => adr})
  end

  test "a property named part is renamed section", %{conn: c} do
    rows!(c, "CREATE (:Probe {part: 'Context'})")
    {:ok, %{properties: 1}} = SectionMigration.run(c)
    assert [%{"s" => "Context", "p" => nil}] = rows!(c, "MATCH (n:Probe) RETURN n.section AS s, n.part AS p")
  end

  test "a migrated store is left as it is", %{writer: w, conn: c} do
    moved!(w)
    assert {:ok, %{sections: 0, has_section: 0, edge_moves: 0, properties: 0}} = SectionMigration.run(c)
  end
end
```

`propose/3` must return the version: check `RecsService.Writer`'s answer (`Map.put(done.answer, :version, version)`); it does. The `reads/2` tuple's `then` keeps its `:proposals`-free shape since `as_of` reads carry none. Until Task 6, `Reads.show` answers `parts:`; compare whole maps, so the test holds across Task 6.

In `migration_run_test.exs`, add after `migrate!/1`:

```elixir
defp run(c, plan) do
  case Migration.run(c, plan) do
    {:ok, _} = done -> {:ok, _} = RecsService.SectionMigration.run(c); done
    other -> other
  end
end
```

and make `migrate!/1` and every `Migration.run(c, …)` in that file call `run(c, …)` (`perl -pi -e 's/\bMigration\.run\(c, /run(c, /g'` on that file, then fix `migrate!/1`'s own call and keep `defp run` itself calling `Migration.run`). A store the `ADR-111` migration writes is in the shape before this one; the reads in those tests read the shape after.

Then the graph renames in the tests listed under Files.

**Step 2: Run to see it fail.** `cd $WT/service && mix test test/recs_service/section_migration_test.exs` — Expected: FAIL, `RecsService.SectionMigration.run/1 is undefined`. `mix test` — Expected: the raw-Cypher tests and `edge_moves_test.exs` key assertions FAIL.

**Step 3: Implement.** `section_migration.ex`:

```elixir
defmodule RecsService.SectionMigration do
  alias RecsService.{Relate, Schema}

  @steps [
    sections: "MATCH (p:Part) SET p:Section REMOVE p:Part RETURN count(p) AS n",
    has_section: "MATCH (r)-[h:HAS_PART]->(p) CREATE (r)-[:HAS_SECTION]->(p) DELETE h RETURN count(*) AS n",
    edge_moves: """
    MATCH (m:EdgeMove) WHERE any(k IN coalesce(m.keys, []) WHERE k STARTS WITH 'part:')
    SET m.keys = [k IN m.keys | CASE WHEN k STARTS WITH 'part:' THEN 'section:' + substring(k, 5) ELSE k END]
    RETURN count(m) AS n
    """,
    properties: "MATCH (n) WHERE n.part IS NOT NULL SET n.section = n.part REMOVE n.part RETURN count(n) AS n",
    edge_properties: "MATCH ()-[e]->() WHERE e.part IS NOT NULL SET e.section = e.part REMOVE e.part RETURN count(e) AS n"
  ]

  def run(conn) do
    with {:ok, counts} <- relabel(conn),
         {:ok, _} <- Relate.query(conn, "DROP INDEX partSearch IF EXISTS"),
         {:ok, _} <- Relate.query(conn, "DROP INDEX sectionSearch IF EXISTS"),
         :ok <- Schema.ensure(conn) do
      {:ok, counts}
    end
  end

  defp relabel(conn) do
    Relate.transaction(conn, fn tx ->
      Map.new(@steps, fn {name, cypher} -> {name, n(Relate.query!(tx, cypher))} end)
    end)
  end

  defp n([%{"n" => n}]), do: n
  defp n([]), do: 0
end
```

The test's `%{properties: 1}` and `%{…, properties: 0}` patterns match a map that also holds `edge_properties`. If `Schema.ensure/1` answers `{:error, …}`, `run/1` returns it. Dropping `sectionSearch` before `Schema.ensure/1` rebuilds the index over the relabelled nodes.

Then the code renames listed under Files (a `perl -pi -e 's/HAS_PART/HAS_SECTION/g; s/:Part\b/:Section/g; s/partSearch/sectionSearch/g'` over the listed lib and rule files, then read every hit; `edge_moves.ex` by hand).

**Step 4: Run.** `cd $WT/service && mix test`. Expected: green. `cd $WT/recs_db && mix test`. Expected: green.

**Step 5: Commit.**
```bash
cd $WT && git add service/lib/recs_service/section_migration.ex service/test/recs_service/section_migration_test.exs && git add -A service/priv && git add -u service && git commit -F - <<'EOF'
Hold a record's sections as :Section nodes on HAS_SECTION edges

Every part in the code for a section follows the rename (record
keeper, 2026-12-07). SectionMigration relabels a store's parts,
moves HAS_PART to HAS_SECTION, rewrites each edge move's "part:" key
(ADR-96), and rebuilds the search index, so a read as of an earlier
version still finds each section.
EOF
```

---

## Task 5: `mix recs.migrate_sections` runs the migration on a stopped store

**Records:** none beyond Task 4's. Knowledge base: `relate-lets-one-connection-open-a-store-for-writing.org`, `relate-serve-is-a-foreground-process-with-one-writer-per-store.org`.

**Files:**
- Create: `$WT/service/lib/mix/tasks/recs.migrate_sections.ex`
- Test: `$WT/service/test/mix/tasks/recs.migrate_sections_test.exs`

**Step 1: Write the failing test.**

```elixir
defmodule Mix.Tasks.Recs.MigrateSectionsTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  alias RecsService.Relate
  import RecsService.MigrationStore, only: [with_store: 2]

  setup do
    dir = Path.join(System.tmp_dir!(), "recs-sections-#{Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf(dir) end)
    %{store: Path.join(dir, "store")}
  end

  @parts """
  CREATE (a:Record:ADR {id: 'ADR-1', kind: 'ADR', title: 'Decide', text: 'Context here.', recorded_at: datetime('2026-11-28T00:00:00Z')})
  CREATE (a)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: 'Context', text: 'Context here.', order: 0})
  CREATE (a)-[:EDGE_MOVE]->(:EdgeMove {keys: ['', 'part:Context'], offsets: [0, 0], cited: ['x', 'x']})
  """

  defp count(store, cypher), do: with_store(store, fn conn -> {:ok, [%{"n" => n}]} = Relate.query(conn, cypher); n end)

  test "a store inside the repository is refused" do
    store = Path.expand("../../../tmp-store", __DIR__)
    assert_raise Mix.Error, ~r/inside the repository/, fn -> Mix.Tasks.Recs.MigrateSections.run(["--store", store]) end
    refute File.exists?(store)
  end

  test "a store that does not exist is refused", %{store: store} do
    assert_raise Mix.Error, ~r/does not exist/, fn -> Mix.Tasks.Recs.MigrateSections.run(["--store", store]) end
  end

  test "a store of parts is migrated to sections, and a second run changes nothing", %{store: store} do
    with_store(store, fn conn -> {:ok, _} = Relate.query(conn, @parts) end)

    out = capture_io(fn -> Mix.Tasks.Recs.MigrateSections.run(["--store", store]) end)
    assert out =~ "sections: 1"

    assert count(store, "MATCH (:Record {id: 'ADR-1'})-[:HAS_SECTION]->(:Section {key: 'Context'}) RETURN count(*) AS n") == 1
    assert count(store, "MATCH (m:EdgeMove) WHERE 'section:Context' IN m.keys RETURN count(m) AS n") == 1

    out = capture_io(fn -> Mix.Tasks.Recs.MigrateSections.run(["--store", store]) end)
    assert out =~ "sections: 0"
  end
end
```

**Step 2: Run to see it fail.** `cd $WT/service && mix test test/mix/tasks/recs.migrate_sections_test.exs` — Expected: FAIL, module `Mix.Tasks.Recs.MigrateSections` is not available.

**Step 3: Implement** `recs.migrate_sections.ex`, its store checks and `with_store/2` the same as `recs.migrate.ex`'s (read that file: `options/1`'s `@repo` check and `File.dir?` check, and `with_store/2` at lines 268–296 with `free_port/0` and `not_started/2`). Copy those three private functions; do not call into `Mix.Tasks.Recs.Migrate`.

```elixir
defmodule Mix.Tasks.Recs.MigrateSections do
  use Mix.Task

  alias RecsService.{Relate, RelateProcess, SectionMigration}

  @shortdoc "Migrates a stopped store's parts to sections"

  @repo Path.expand("../../../..", __DIR__)

  @impl true
  def run(args) do
    {opts, []} = OptionParser.parse!(args, strict: [store: :string])
    store = opts |> Keyword.get_lazy(:store, fn -> Mix.raise("--store is required") end) |> Path.expand()

    if String.starts_with?(store <> "/", @repo <> "/"),
      do: Mix.raise("#{store} is inside the repository; a store lives outside it")

    unless File.dir?(store), do: Mix.raise("#{store} does not exist; the migration reads a store that holds the records")

    Application.put_env(:recs_service, :start, false)
    Mix.Task.run("app.start")

    with_store(store, fn conn ->
      case SectionMigration.run(conn) do
        {:ok, counts} -> Enum.each(Enum.sort(counts), fn {k, n} -> Mix.shell().info("#{k}: #{n}") end)
        {:error, reason} -> Mix.raise("the migration did not run: #{inspect(reason)}")
      end
    end)
  end

  # with_store/2, free_port/0, not_started/2: copied from recs.migrate.ex
end
```

Replace the last line by the three copied functions (no comment line). `Mix.shell().info/1` prints to stdout, which `capture_io/1` reads.

**Step 4: Run.** `cd $WT/service && mix test`. Expected: green.

**Step 5: Commit.**
```bash
cd $WT && git add service/lib/mix/tasks/recs.migrate_sections.ex service/test/mix/tasks/recs.migrate_sections_test.exs && git commit -F - <<'EOF'
Add mix recs.migrate_sections to migrate a stopped store

The live store is migrated once, after merge, by the foreman, on a
stopped store with a copy taken first (record keeper, 2026-12-07).
EOF
```

---

## Task 6: The read replies say `"sections"` and `"section"`

**Records:** none holds these members (rework.org, 2026-12-07: they follow the rename). Their callers' output is `UI-37: The reply that shows a proposal` and the read commands; nothing printed changes.

**Files:**
- Modify: `$WT/service/lib/recs_service/reads.ex`:
  - `show/3`: the reply's `parts:` → `sections:` (and the local `parts`)
  - `context/3`: the reply's `parts: shown.parts` → `sections: shown.sections`; `target.parts` → `target.sections`
  - `search/3`: each hit's `"parts"` → `"sections"`, the query column `AS part` → `AS section`, `Map.delete("part")` → `Map.delete("section")`
  - `citing/4`, `stood_citing/5`, `current_citing/5`: `"part"`/`AS part` → `"section"`/`AS section`, and the sort key
  - `check_citations/2`, `stood_stale/3`, `stale_edges/3`: same
  - `attention/2`: `"part" => &1["part"]` → `"section" => &1["section"]`
  - `proposal/3` with `text: true`: `"parts" => s.parts` → `"sections" => s.sections`
- Modify: `$WT/recs_db/lib/recs_db/cli.ex`: line 53 `h["parts"]` → `h["sections"]`; lines 249, 298, 310 `r["part"]` → `r["section"]`; line 364 `s["parts"]` → `s["sections"]`; line 411 `c["parts"]` → `c["sections"]`
- Test: `$WT/service/test/recs_service/reads_test.exs` (line 77 and every `shown.parts`/`parts:`), `proposals_test.exs` (lines 178, 185), `proposal_reads_test.exs`, `edge_moves_reads_test.exs`, `web_test.exs`, `migration_run_test.exs` (`parts:` patterns on `Reads.show`, lines 20, 112, 163, 222), and `$WT/recs_db/test/recs_db/cli_test.exs` reply fixtures (lines 160, 164, 397, 413, 472, and every show/context/search fixture with `"parts"`).

**Step 1: Write the failing tests.** Rename the members in the tests listed. Rename test names that say "parts" for these replies (e.g. `reads_test.exs` "show gives a record with its status, history, parts and citations" → "…, sections and citations").

**Step 2: Run to see it fail.** Both suites. Expected: the renamed assertions FAIL (`KeyError :sections`, no match on `"section"`), and recs-db's CLI tests print no sections and no `, at 2`.

**Step 3: Implement** the renames listed.

**Step 4: Run.** Both suites. Expected: green.

**Step 5: Commit.**
```bash
cd $WT && git add -u service recs_db && git commit -F - <<'EOF'
Answer the reads with "sections" and "section"

Every part in the code for a section follows the rename (record
keeper, 2026-12-07): show, context, search, cited-by, the stale
citations and the agree answer's attention rows.
EOF
```

---

## Task 7: No name in the code says "part" for a section

**Records:** `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines` (the h2 headings `record_text.ex` reads are its "section headings").

**Files:**
- `$WT/service/lib/recs_service/edge_moves.ex`: the record shape `%{text, parts, fields}` → `%{text, sections, fields}` (`rewrite/4`, `turn_place/5`), `part_spans/1` → `section_spans/1`, the error text "a part is a verbatim span of the record's text" → "a section is a verbatim span of the record's text", the locals `part`, `parts`, `part_places`
- `$WT/service/lib/recs_service/reads.ex`: `stood/2` builds `%{text, sections, fields}`; `state/2`; `show/3`'s `back.parts`
- `$WT/service/lib/recs_service/proposals/moves.ex`: lines 234–273, the record shape and `rewritten.parts`
- `$WT/service/lib/recs_service/change.ex`: `@part_kinds` → `@section_kinds`, `part_kinds/0` → `section_kinds/0` (no caller outside the module; grep), `check_parts/3` → `check_sections/3`, `normalize_part/2` → `normalize_section/2`, locals `part`, `parts`, `pat`
- `$WT/recs_db/lib/recs_db/record_in_file.ex`: locals `parts` → `sections` (lines 58, 67, 256, 257)
- `$WT/recs_db/lib/recs_db/record_text.ex`: in `form("UC", …)` the h2 local `sections` → `headings` first (and in `uc_names/1`, `uc_required/1` if they name it so), then `parts` → `sections`, `uc_parts/1` → `uc_sections/1`, `part` → `section`; `form("BR", …)`'s `{:ok, parts}` → `{:ok, sections}`
- `$WT/recs_db/lib/recs_db/cli.ex`: `parts_hit/1` → `sections_hit/1`, `part/2` → `section/2` (it shows one section)
- Tests: `edge_moves_test.exs` (`rec/2` builds `sections:`; `r.parts` → `r.sections`), `edge_moves_*_test.exs`, and test names that say "part" for a section (e.g. "the edge is rewritten where the part that holds it cites it…" → "…the section that holds it…").

**Step 1: Write the failing check.**

```bash
cd $WT
grep -rnE "\bparts?\b|_parts?\b|\bparts?_|\"part:|partSearch|HAS_PART|:Part\b" service/lib service/priv service/test recs_db/lib recs_db/test \
  | grep -vE "binary_part|parts: [0-9]|section_migration|recs\.migrate_sections|/migration\.ex:|/recs\.migrate\.ex:|migration_store\.ex|migration_run_test|migration_plan_test|recs\.migrate_test"
```
Expected now: many hits. The test changes in the Files list come first: `mix test` in both apps — Expected: FAIL (`KeyError :sections` in `edge_moves_test.exs`).

**Step 2: Implement** the renames. `section_migration.ex`, its test and `recs.migrate_sections_test.exs` name `:Part`, `HAS_PART`, `partSearch` and `"part:"` because they migrate them; the ADR-111 migration's files keep its names; `String.split(…, parts: n)` is Elixir's option. Those are the grep's exceptions and no others.

**Step 3: Run.** The grep: Expected: no output. Both suites: Expected: green.

**Step 4: Commit.**
```bash
cd $WT && git add -u service recs_db && git commit -F - <<'EOF'
Name each section in the code a section

Every part in the code for a section follows the rename (record
keeper, 2026-12-07); IO-76's section headings are the headings
record_text reads.
EOF
```

---

## Task 8: The write rules get each bracket's section and whether it has words, and each use case's fields

**Records:** `IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`; `IO-72: A block is read whole, from its begin line to its end line`; `BR-81: A proposed record's text cites in double brackets only records it has an edge to`; `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines`.

**Files:**
- Modify: `$WT/service/lib/recs_service/edge_moves.ex`: replace `names/1` by `brackets/1`
- Modify: `$WT/service/lib/recs_service/proposals.ex` `params/7`: `"brackets"` from `brackets/1`, a new `"fields"`
- Modify: `$WT/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher`: `RETURN DISTINCT`
- Test: `$WT/service/test/recs_service/edge_moves_test.exs` (port the two `names/1` tests at lines ~328, 334; add the tests below); `$WT/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs` (one test below)

**Step 1: Write the failing tests.** In `edge_moves_test.exs`, with the citation lines of `IO-81` and `IO-72` above them:

```elixir
test "each bracket outside a block is given with the section that holds it and whether it has words" do
  record = %{"id" => "UC-5", "text" => "1. Ola [[UC-1][renews the loan]].\n2. See [[UL-3]].\n#+begin_example\n[[UL-4][x]]\n#+end_example\n",
             "sections" => [%{"key" => "1", "text" => "Ola [[UC-1][renews the loan]]."}, %{"key" => "2", "text" => "See [[UL-3]]."}]}

  assert EdgeMoves.brackets(record) == [
           %{"record" => "UC-5", "cited" => "UC-1", "section" => nil, "described" => true},
           %{"record" => "UC-5", "cited" => "UL-3", "section" => nil, "described" => false},
           %{"record" => "UC-5", "cited" => "UC-1", "section" => "1", "described" => true},
           %{"record" => "UC-5", "cited" => "UL-3", "section" => "2", "described" => false}
         ]
end

test "a bracket inside a section's block is not given for that section" do
  record = %{"id" => "UI-2", "text" => "t", "sections" => [%{"key" => "Context", "text" => "#+begin_src\n[[UL-4][x]]\n#+end_src\n"}]}
  assert EdgeMoves.brackets(record) == []
end

test "a bracket naming no record or handle is not given" do
  record = %{"id" => "UL-9", "text" => "Read [[file:docs/x.org::*H][the heading]] and [[?quote][a quote]].\n", "sections" => []}
  assert [%{"cited" => "?quote", "described" => true}] = EdgeMoves.brackets(record)
end
```

Port the two `names/1` tests to `brackets/1` by mapping: `assert [...] == record |> EdgeMoves.brackets() |> Enum.map(& &1["cited"]) |> Enum.uniq()` with `%{"id" => "X-1", "text" => text, "sections" => []}`.

In the `BR-81` rule test, with the citation line of `BR-81` above it:

```elixir
test "the one where a record cites the same record in its text and its section is named once", %{writer: w} do
  q = quote!(w)

  assert {:refused, [%{rule: @rule, rows: [%{"record" => "?screen", "cited" => ^q}]}]} =
           propose(w, draft("UC", "?screen", %{"title" => "Quote", "text" => "1. A [[#{q}][quote]].\n",
                                               "sections" => [%{"kind" => "Step", "key" => "1", "text" => "A [[#{q}][quote]]."}]}))
end
```

**Step 2: Run to see it fail.** `cd $WT/service && mix test test/recs_service/edge_moves_test.exs test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs` — Expected: `brackets/1` undefined. (The rule test passes until `params/7` sends one row per scope; it is the guard for Step 3's `DISTINCT`.)

**Step 3: Implement.** In `edge_moves.ex`, replace `names/1`:

```elixir
@name ~r/^(\?[a-z0-9-]+|[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4}))$/

def brackets(%{"id" => id} = record) do
  whole = for {name, described} <- scan(record["text"] || ""), do: bracket(id, name, nil, described)

  held =
    for %{"key" => key} = section <- record["sections"] || [],
        {name, described} <- scan(section["text"] || ""),
        do: bracket(id, name, key, described)

  Enum.uniq(whole ++ held)
end

defp bracket(id, name, section, described),
  do: %{"record" => id, "cited" => name, "section" => section, "described" => described}

defp scan(text) do
  ranges = blocks(text)

  @cited
  |> Regex.scan(text, return: :index)
  |> Enum.reject(fn [{at, _} | _] -> in_ranges?(ranges, at) end)
  |> Enum.map(fn
    [_, {n, nl} | _] when n >= 0 -> {binary_part(text, n, nl), false}
    [_, _, _, {n, nl} | _] -> {binary_part(text, n, nl), true}
  end)
  |> Enum.filter(fn {name, _} -> Regex.match?(@name, name) end)
end
```

The citation lines `names/1` carried (`IO-81`, `IO-72`, after Task 1) go above `brackets/1`.

In `proposals.ex` `params/7`:

```elixir
"brackets" => Enum.flat_map(written, &EdgeMoves.brackets/1),
"fields" =>
  for(r <- written, {name, value} <- r["fields"] || %{}, value not in ["", []],
      do: %{"record" => r["id"], "field" => name}),
```

In the `BR-81` rule file: `RETURN DISTINCT r.id AS record, b.cited AS cited`.

**Step 4: Run.** `cd $WT/service && mix test`. Expected: green.

**Step 5: Commit.**
```bash
cd $WT && git add -u service && git commit -F - <<'EOF'
Give the write rules each bracket's section and words, and the fields

BR-60 needs, for each bracket outside a block, the section that holds
it and whether it is written with words (IO-81), and whether a use
case has a field. BR-81's rule now names each cited record once.
EOF
```

---

## Task 9: The write rule of `BR-60`, and the fixtures it would refuse

**Records:** `BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls`; `UC-99 §2b1: Send a proposal`; `IO-81` (a bracket without words cites no term or called use case); `IO-77` (the row).

The rule, as the record keeper settled it: for each record the change writes (a propose's records; a revise's added and replaced ones), each USES or CALLS edge from the record (whole) or from one of its sections passes where

1. a bracket with words naming the edge's record stands in the section the edge goes from, or anywhere in the text for an edge from the whole record; or
2. the edge is USES, it goes from a section, and a bracket with words naming a record that section calls (a CALLS edge from that same section) stands in that section; or
3. the edge is USES, it goes from the whole record, the record is a use case (`UC`), and it has a field.

Otherwise the rule refuses, one row per edge: `record`, `section` (null for the whole record), `rel`, `cited`. Rows are in identifier order, as the other rules give them.

The design's matching of words in titles is gone: the agent judges words (rework.org, 2026-12-07).

**Files:**
- Create: `$WT/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher`
- Create: `$WT/service/test/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls_test.exs`
- Modify (fixtures the rule refuses; the count was read, not run, so Step 2 confirms it):
  - `$WT/service/test/recs_service/reads_test.exs`: `seed/1`'s `?rule` (USES `UL-1`, text "Text of ?rule") and the three `check_citations` tests at ~195, 203, 211 (`?rule` USES `@t1`, no text)
  - `$WT/service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs`: "a term Mara's use case uses is superseded first" (USES `UL-1` from step 2, text "x")
  - `$WT/service/test/recs_service/proposals_test.exs`: "an agreement answers each use case that calls what it superseded" (CALLS from step 2, text "x"), and "handles are replaced in text, parts and edges" (now "…sections…", a bare `[[?term]]` for a USES edge)
  - `$WT/service/test/recs_service/web_test.exs`: "named reads answer by path" (`?rule` USES `UL-1`)
  - `$WT/service/test/recs_service/writer_test.exs`: "a citation may be a use of a term, a call or an import" (`?new` USES `UL-1`, CALLS `UC-1`)

**Step 1: Write the failing tests.** The test file; above each test the citation line of the `BR-60` section it is (`BR-60 §1` … `BR-60 §9`), and above each of the last five the citation line of `BR-60` (the rule sentence):

```elixir
defmodule RecsService.Rules.AProposedRecordsTextCitesInDoubleBracketsEachTermItUsesAndEachUseCaseItCallsTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls"

  setup %{conn: c}, do: seed_bounded_context(c)

  defp standing_term!(w, handle, title), do: standing!(w, term(handle, %{"title" => title}))[handle]

  defp renew!(w),
    do: standing!(w, draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "1. The library renews the loan.\n",
                                             "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The library renews the loan."}]}))["?renew"]

  defp return_book(steps, cites, extra \\ %{}) do
    draft("UC", "?return", Map.merge(%{"title" => "Return a book",
                                       "text" => Enum.map_join(steps, "", fn {k, s} -> "#{k}. #{s}\n" end),
                                       "sections" => Enum.map(steps, fn {k, s} -> %{"kind" => "Step", "key" => k, "text" => s} end),
                                       "cites" => cites}, extra))
  end

  defp revised(id, extra),
    do: Map.merge(%{"id" => id, "kind" => hd(String.split(id, "-")), "title" => "Title of #{id}", "text" => "Text of #{id}"}, extra)

  defp rows({:refused, refusals}), do: for(%{rule: @rule, rows: rows} <- refusals, row <- rows, do: row)
  defp rows(_), do: []

  test "the one where the term used is cited", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    assert {:ok, _} =
             propose(w, term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}][quote]] can be accepted.\n",
                                          "cites" => [%{"to" => q, "rel" => "USES"}]}))
  end

  test "the one where the term used is not cited", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    assert [%{"record" => "?expiry", "section" => nil, "rel" => "USES", "cited" => ^q}] =
             rows(propose(w, term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a quote can be accepted.\n",
                                               "cites" => [%{"to" => q, "rel" => "USES"}]})))
  end

  test "the one where the step that calls a use case does not cite it", %{writer: w} do
    renew = renew!(w)

    assert [%{"record" => "?return", "section" => "3", "rel" => "CALLS", "cited" => ^renew}] =
             rows(propose(w, return_book([{"3", "The borrower renews the loan."}], [%{"to" => renew, "rel" => "CALLS", "from" => "3"}])))
  end

  test "the one where another section cites the term", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")

    assert [%{"record" => "?return", "section" => "2", "rel" => "USES", "cited" => ^l}] =
             rows(propose(w, return_book([{"1", "The borrower brings the [[#{l}][loan]] back."}, {"2", "The library closes the loan."}],
                                         [%{"to" => l, "rel" => "USES", "from" => "2"}])))
  end

  test "the one where the citation is inside a block", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    assert [%{"record" => "?screen", "section" => nil, "rel" => "USES", "cited" => ^q}] =
             rows(propose(w, draft("UI", "?screen", %{"title" => "The quote screen", "text" => "#+begin_example\nA [[#{q}][quote]].\n#+end_example\n",
                                                      "cites" => [%{"to" => q, "rel" => "USES"}]})))
  end

  test "the one where a revision adds the edge", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")
    period = standing_term!(w, "?period", "Loan period")

    {:ok, %{proposal: ola, ids: %{"?expiry" => expiry}}} =
      propose(w, term("?expiry", %{"title" => "Expiry date", "text" => "A [[#{q}][quote]].\n", "cites" => [%{"to" => q, "rel" => "USES"}]}))

    uses = [%{"to" => "BC-99", "rel" => "BELONGS_TO"}, %{"to" => q, "rel" => "USES"}, %{"to" => period, "rel" => "USES"}]

    assert [%{"record" => ^expiry, "section" => nil, "rel" => "USES", "cited" => ^period}] =
             rows(revise(w, ola, %{"records" => [revised(expiry, %{"title" => "Expiry date", "text" => "A [[#{q}][quote]], within the loan period.\n", "cites" => uses})]}))
  end

  test "the one where a standing record uses a term it does not cite", %{writer: w, conn: c} do
    l = standing_term!(w, "?loan", "Loan")
    return = standing!(w, return_book([{"1", "The borrower brings the book back."}], []))["?return"]
    rows!(c, "MATCH (r:Record {id: $r}), (l:Record {id: $l}) CREATE (r)-[:USES {sections: []}]->(l)", %{"r" => return, "l" => l})

    assert {:ok, _} =
             propose(w, draft("UC", "?fine", %{"title" => "Pay a fine", "text" => "3. Ola [[#{return}][returns the book]].\n",
                                               "sections" => [%{"kind" => "Step", "key" => "3", "text" => "Ola [[#{return}][returns the book]]."}],
                                               "cites" => [%{"to" => return, "rel" => "CALLS", "from" => "3"}]}))
  end

  test "the one where the term is said inside a call's double brackets", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")
    renew = renew!(w)

    assert {:ok, _} =
             propose(w, return_book([{"3", "The borrower [[#{renew}][renews the loan]]."}],
                                    [%{"to" => l, "rel" => "USES", "from" => "3"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}]))
  end

  test "the one where a use case's field says the term", %{writer: w} do
    b = standing_term!(w, "?borrower", "Borrower")

    assert {:ok, _} =
             propose(w, return_book([{"1", "The borrower brings the book back."}], [%{"to" => b, "rel" => "USES"}], %{"fields" => %{"actor" => "Borrower"}}))
  end

  test "a field does not cite a term used from a section", %{writer: w} do
    b = standing_term!(w, "?borrower", "Borrower")

    assert [%{"record" => "?return", "section" => "1", "rel" => "USES", "cited" => ^b}] =
             rows(propose(w, return_book([{"1", "The borrower brings the book back."}], [%{"to" => b, "rel" => "USES", "from" => "1"}],
                                         %{"fields" => %{"actor" => "Borrower"}})))
  end

  test "a call's double brackets do not cite a term the whole use case uses", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")
    renew = renew!(w)

    assert [%{"record" => "?return", "section" => nil, "rel" => "USES", "cited" => ^l}] =
             rows(propose(w, return_book([{"3", "The borrower [[#{renew}][renews the loan]]."}],
                                         [%{"to" => l, "rel" => "USES"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}])))
  end

  test "another call's double brackets in the same step do not cite a called use case", %{writer: w} do
    renew = renew!(w)
    fine = standing!(w, draft("UC", "?fine", %{"title" => "Pay a fine", "text" => "1. The borrower pays.\n",
                                                "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The borrower pays."}]}))["?fine"]

    assert [%{"record" => "?return", "section" => "3", "rel" => "CALLS", "cited" => ^fine}] =
             rows(propose(w, return_book([{"3", "The borrower [[#{renew}][renews the loan and pays its fine]]."}],
                                         [%{"to" => renew, "rel" => "CALLS", "from" => "3"}, %{"to" => fine, "rel" => "CALLS", "from" => "3"}])))
  end

  test "a use case's field does not cite a use case it calls", %{writer: w} do
    renew = renew!(w)

    assert [%{"record" => "?return", "section" => nil, "rel" => "CALLS", "cited" => ^renew}] =
             rows(propose(w, return_book([{"1", "The borrower brings the book back."}], [%{"to" => renew, "rel" => "CALLS"}],
                                         %{"fields" => %{"actor" => "Borrower", "trigger" => "The borrower renews the loan"}})))
  end

  test "a call's double brackets in another section do not cite a called use case", %{writer: w} do
    renew = renew!(w)
    fine = standing!(w, draft("UC", "?fine", %{"title" => "Pay a fine", "text" => "1. The borrower pays.\n",
                                                "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The borrower pays."}]}))["?fine"]

    assert [%{"record" => "?return", "section" => "2", "rel" => "CALLS", "cited" => ^fine}] =
             rows(propose(w, return_book([{"2", "The borrower pays the fine."}, {"3", "The borrower [[#{renew}][renews the loan]]."}],
                                         [%{"to" => fine, "rel" => "CALLS", "from" => "2"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}])))
  end

  test "a call's double brackets in another section do not cite the term", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")
    renew = renew!(w)

    assert [%{"record" => "?return", "section" => "2", "rel" => "USES", "cited" => ^l}] =
             rows(propose(w, return_book([{"2", "The library closes the loan."}, {"3", "The borrower [[#{renew}][renews the loan]]."}],
                                         [%{"to" => l, "rel" => "USES", "from" => "2"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}])))
  end

  test "double brackets without words do not cite a term", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    assert [%{"record" => "?expiry", "section" => nil, "rel" => "USES", "cited" => ^q}] =
             rows(propose(w, term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}]] can be accepted.\n",
                                               "cites" => [%{"to" => q, "rel" => "USES"}]})))
  end

  test "double brackets without words do not cite a called use case", %{writer: w} do
    renew = renew!(w)

    assert [%{"record" => "?return", "section" => "3", "rel" => "CALLS", "cited" => ^renew}] =
             rows(propose(w, return_book([{"3", "The borrower renews, as [[#{renew}]] says."}], [%{"to" => renew, "rel" => "CALLS", "from" => "3"}])))
  end
end
```

Notes for the executor: in the `§7` test, `?return` is made standing with no edges (nothing for the rule to read), and its USES edge is added afterwards by raw Cypher, as `BR-81`'s `§6` test does. In the `§6` test, the replaced record keeps its identifier, so the row names `expiry` (`Rules.spell/2` spells only drawn handles).

**Step 2: Run to see it fail.** `cd $WT/service && mix test test/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls_test.exs` — Expected: every refusal test FAILS (`rows/1` gives `[]`); the `{:ok, _}` tests pass.

**Step 3: Write the rule.** With the citation lines of `BR-60` and `UC-99 §2b1` at its head, as `//` lines (the form the other rule files use):

```cypher
MATCH (r:Record) WHERE r.id IN $ids + $revised
MATCH (r)-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record)
WHERE type(e) IN ['USES', 'CALLS']
WITH r, src, type(e) AS rel, t, CASE WHEN src:Section THEN src.key ELSE null END AS section
OPTIONAL MATCH (src)-[:CALLS]->(c:Record)
WITH r, rel, t, section, collect(c.id) AS called
WITH r, rel, t, section, called,
     [b IN $brackets WHERE b.record = r.id AND b.described AND (section IS NULL OR b.section = section)] AS said
WHERE NOT any(b IN said WHERE b.cited = t.id)
  AND NOT (rel = 'USES' AND section IS NOT NULL AND any(b IN said WHERE b.cited IN called))
  AND NOT (rel = 'USES' AND section IS NULL AND r.kind = 'UC' AND any(f IN $fields WHERE f.record = r.id))
RETURN r.id AS record, section, rel, t.id AS cited
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), section, split(cited, '-')[0], toInteger(split(cited, '-')[1])
```

This query, with the parameters inlined, was run against relate 1.2 on 2026-12-07 on a use case whose step 3 uses a term and calls a use case with a described bracket, whose step 2 uses the term with no bracket, and which uses a second and a third term from the whole record with a field: it gave one row, step 2's. `called` holds only the calls from the edge's own section; it and the fields stand only for a USES edge.

Run the whole suite: `cd $WT/service && mix test`. Expected: the new file green; the fixtures listed under Files FAIL with this rule's refusal. Compare the failing tests with that list; tell the foreman of any difference.

**Step 4: Fix the fixtures.** Give each refused fixture a text that cites its edge with words, in the section or the text that holds the edge, so it conforms to `BR-60`; switch no rule off. For example `reads_test.exs` `seed/1`'s `?rule`: `"text" => "Text of ?rule, about a [[UL-1][term]]."`; the `check_citations` tests' `?rule`: `"text" => "A [[#{@t1}][term]]."`; a step `"x"` holding a USES `UL-1` edge from step 2: step text and record text `"The [[UL-1][term]] is renamed."` (record text `"2. The [[UL-1][term]] is renamed.\n"`); a CALLS edge from step 2: `"Ola [[UC-1][agrees]]."`; `writer_test.exs`'s `?new`: `"text" => "Ola [[UC-1][renames]] the [[UL-1][term]]; see [[DD-1]]."`; the handles test's `[[?term]]` for a USES edge: `[[?term][term]]`, and its assertions on the replaced text follow (handles replace the name and leave the words, `IO-81`). Keep each test asserting what it asserted.

**Step 5: Run.** Both suites. Expected: green.

**Step 6: Commit** (rule, its tests and the fixtures together, so no commit is red):
```bash
cd $WT && git add service/priv/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher service/test/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls_test.exs && git add -u service && git commit -F - <<'EOF'
Refuse a proposal whose text leaves a use or a call uncited

BR-60: each uses and calls edge of a record the change writes is
cited with words in its section, or anywhere for the whole record; a
call's double brackets in that same section stand for a term used
from it, and a use case's field for a term the whole use case uses.
A call is cited only by its own brackets. The agent judges the words.
EOF
```

---

## Task 10: Verify, and hand the live migration to the foreman

**Step 1:** `cd $WT/service && mix test` and `cd $WT/recs_db && mix test`. Expected: green. `bash check_citations.sh $WT`: no output. Task 7's grep: no output.

**Step 2:** `IO-83` and `DD-38`: confirm nothing in the code names `part-key` or a `part` field of an edge (`grep -rn "part-key\|part :" $WT/recs_db/lib $WT/service/lib` — Expected: nothing). `RecordInFile.citation/1` splits on `" from "` and is unchanged; `rework-material/lean/` holds no `part : Option String`. No change, no commit.

**Step 3:** Report to the foreman the runbook for the live store, which the foreman runs after merge (not the executor):

1. Stop the service (its pid; `relate serve` holds the store's one writer).
2. Take a copy: `/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate clone` of the live store (`${XDG_DATA_HOME:-~/.local/share}/recs/store`, or `$RECS_STORE`) to a path outside the repository (knowledge base: `a-copy-of-a-relate-store-is-whole-when-the-writer-takes-it-or-the-store-is-a-directory.org`).
3. From the merged `service/`: `RECS_RELATE_BIN=$PWD/../.relate/bin/relate mix recs.migrate_sections --store <live store>`; expect `sections:`, `has_section:`, `edge_moves:` counts above 0.
4. Run it again: every count 0.
5. Start the service; `./recs-db show UC-99` shows its steps; `./recs-db search reserved` finds sections; `./recs-db show ADR-110` with recs-db's as-of option at an earlier version reads.
