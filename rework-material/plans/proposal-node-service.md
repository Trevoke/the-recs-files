# The proposal node in the records service and recs-db, and the one-time migration: Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-executing-plans (or recs-subagent-driven-development) to implement this plan task-by-task.

**Goal:** Hold each proposal as a node the service numbers and agrees to whole, number every record from a sequence of its kind, send each record change as its smallest unique representation, and migrate the standing store once onto that shape.

**Architecture:** The service keeps one writer (`RecsService.Writer`) applying one record change at a time under one version. A record change becomes one proposal operation (`propose`, `revise`, `agree`, `abandon`) written by a new module, `RecsService.Proposals`, over the record writes moved out of the writer into `RecsService.RecordWrites`; numbers come from `Sequence` nodes drawn in the change's transaction; each write rule stays a named Cypher statement in `service/priv/rules/`. recs-db sends those operations and prints identifiers, titles, versions and refusals. A mix task, `recs.migrate`, renumbers the store in place, writes the past proposals at their own versions outside the clock node, and links every standing term to its bounded context, in one transaction.

**Tech Stack:** Elixir 1.19 / OTP 28, Bandit + Plug, Boltx over Bolt to `relate serve` (Relate 1.2.0), ExUnit; recs-db is an escript (`recs_db/`).

---

## How to Speak

The ubiquitous language is in the records database, read with `cd recs_db && ./recs-db show ID`. This plan's work touches these defined terms (definitions as the store holds them on 2026-12-02):

- **Proposal** (`UL-20261202-za86: Proposal`, in the proposal context) — one or more record changes submitted together for the record keeper's agreement.
- **Record change** (`UL-20261202-x1rd: Record change`) — proposing, revising, accepting, abandoning, superseding or retiring a record, written under one version.
- **Version** (`UL-20261202-vjda: Version`) — the time a record change is written, shared by every record and status change in it. The word is "version", never "stamp", in everything this plan adds; existing code that says `stamp` is left for its own sweep (see "Left out").
- **Accepted**, of a proposal (`UL-20261202-6rs9: Accepted`) — the status of a proposal the record keeper has agreed to, every record it proposes accepted with it.
- **Abandoned**, of a proposal (`UL-20261202-71v4: Abandoned`) — the status of a proposal that was not agreed to, every record it proposes abandoned with it.
- **Accepted**, of a record (`UL-20261015-x3nr: Accepted`) — the status of a record the record keeper has agreed to.
- **Abandoned**, of a record (`UL-20261128-x9mt: Abandoned`) — the status of a proposed record that was not accepted; its text stands as written and its identifier stays taken.
- **Proposed** (`UL-20261015-qzvs: Proposed`) — the status of a record written for the record keeper's agreement, before they have given it.
- **Superseded** (`UL-20261015-sc9n: Superseded`), **Retired** (`UL-20261015-t5vd: Retired`) — a withdrawn record that successors replace, or that nothing replaces.
- **Standing record** (`UL-20261015-b7wy: Standing record`) — an accepted record that is not withdrawn.
- **Successor** (`UL-20261015-5wrg: Successor`) — a record that replaces one or more superseded records.
- **Identifier** (`UL-20261026-3m08: Identifier`) — its category's prefix, then what is unique to it in that category: here, a number from that category's sequence (`UC-1`, `TRF-13`).
- **Record name** (`UL-20261028-wm45: Record name`) — a record's identifier and its title together. A proposal's identifier and title together are its name (`rework.org`, 2026-12-02).
- **Citation** (`UL-20261015-aycy: Citation`), **Section** (`UL-20261027-1z2h: Section`).
- **Term** (`UL-20261015-jvrn: Term`) — a word the ubiquitous language defines within one bounded context.
- **Bounded context** — a record of its own kind, prefix BC (`ADR-20261202-tce7: Each term and each bounded context is a record of its own`); a term is linked to its bounded context by a `BELONGS_TO` edge.
- Words agreed with the proposal-node draft (`rework.org`, 2026-12-02: "The proposal-node draft is agreed, its candidate words with it"): **handle** (the name a draft gives a new record before the service draws its number), **open** (a proposal with no status yet; a plain word, not a term), **what now needs attention**, **TRF** (the proposal's reserved prefix), `BELONGS_TO`.
- Names in code this plan introduces, from the design (`rework-material/drafts/service/proposal-node-design.md`), each an implementation name and no term: the label `Proposal`, the edges `PROPOSES` and `RETIRES {reason}`, the label `Sequence {prefix, last}`, the record property `former_id`, the operation names `propose`, `revise`, `agree`, `abandon`. Rule files are named after the business rule they hold, in snake case, as `a_term_belongs_to_one_bounded_context.cypher` is.

Use them exactly, in code, tests and commit messages. Coin nothing; where a task seems to need a word not listed here, stop and ask.

## Do Not Modify

- The records database at `/home/stag/.local/share/recs/store`, and the service running on port 4790 against it, until Task 40, which the foreman runs with the record keeper's go. No task before Task 40 restarts that service on this plan's code, and no record change is written to that store between the start of this plan and Task 40: a proposal written by the new code would create `Sequence` nodes, and the migration refuses a store that has them.
- `rework.org`, `docs/`, `AGENTS.md`, `CONTRIBUTING.md`, `skills/`, `.claude/skills/`, `evals/`.
- `rework-material/drafts/proposal-node/` and `rework-material/drafts/service/proposal-node-design.md`.

No record is written by an executor. Tasks 1, 2 and 38 are the foreman's, through `recs-writing-records`, at the record keeper's direction. If any task seems to require changing a record, STOP and raise it with the record keeper. The plan does not proceed around it.

## Reading List

Read before executing any task, in this order, with `cd recs_db && ./recs-db show ID` (the reading copy, identical in text, is `rework-material/drafts/proposal-node/proposal-node.md`):

1. `UC-20261202-gpn4: Change the standing records` — the summary use case this plan serves.
2. `UC-20261202-gwsw: Create a proposal`, `UC-20261202-htdx: Revise a proposal`, `UC-20261202-kcn4: Agree to a proposal`, `UC-20261202-n0rm: Abandon a proposal`, `UC-20261202-h0xd: Review a proposal` — the user goals whose "the recs files" steps the service realizes.
3. `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` — the node, agreement whole, retirement only at agreement, proposals independent, read only as they are now.
4. `ADR-20261202-00dr: Number each kind of record, and proposals, from a sequence of its own that the service draws` — sequences, TRF, handles.
5. `ADR-20261202-0hh9: Write each record change to the records database under a version of its own`; `ADR-20261202-3v8t: Take each record change's version from Relate's clock, through one clock node`; `ADR-20261202-3yct: Pass each version between the service and its clients as a string, to the nanosecond`.
6. `ADR-20261202-0v53: Send each record change as its smallest unique representation` — what recs-db sends.
7. `ADR-20261202-tce7: Each term and each bounded context is a record of its own` — the BC kind and the edge.
8. `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions` — the migration.
9. The business rules the write rules hold: `BR-20261202-73pr: A successor replaces only a standing record`, `BR-20261202-74at: A proposal retires only a standing record`, `BR-20261202-f4mf: A proposal is accepted or abandoned once`, `BR-20261202-fkdw: A record a revision removes from its proposal is abandoned`, `BR-20261202-g84g: A proposed record belongs to one proposal`, `BR-20261202-w20k: A proposal has a title`, `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another`, `BR-20261202-ar64: No citation joins a missing record or section`, `BR-20261202-dewm: Only a proposed or an accepted record changes status`, `BR-20261202-ew84: One status change per record per record change`.
10. The UI records whose replies the refusal rows must be able to fill: `UI-20261202-nw6q: The reply that tells the record keeper a record no longer stands`, `UI-20261202-q8av: The reply that tells the record keeper the proposal is already accepted or abandoned`, `UI-20261202-rce8: The reply that tells the record keeper why a write rule refused a change`, `UI-20261202-nw1z: The reply that shows a proposal`.
11. `rework.org`, "Actors", the paragraph after "Retiring goes through a proposal", to its end (the 2026-12-02 additions: one bounded context per term, a term with none refused, Core domain).
12. The design, `rework-material/drafts/service/proposal-node-design.md`, for the implementation-level choices; where it and `rework.org` disagree, `rework.org` wins.

## Cataloged-Text Ordering

No task writes text a UI record holds. The UI records above hold the agent's replies; the service and recs-db give the rows those replies are filled from (record names, versions, reasons, successors), and the tests assert those rows. recs-db's printed lines hold no UI record yet (see "Also open").

## Gates

Some tasks wait on the record keeper. Each gated task says so in its heading; do not start it until the gate is open.

- **Gate A — the I/O format spoke.** The form of the proposal file recs-db reads and writes, and of the review file it writes, is an I/O format spoke (`rework.org`, 2026-12-02), not yet drafted. Task 1 drafts it and brings it to the record keeper. Tasks 32, 33 and 34 wait on its acceptance.
- **Gate B — the bounded-context rules in the records.** "A term is never linked to two bounded contexts", "a term that belongs to no bounded context is refused" and "the recs files ship with a bounded context named Core domain" are decided in `rework.org` (2026-12-02) and held by no record; `a_term_belongs_to_one_bounded_context.cypher` (43a620b) was built without one. Task 2 drafts the record. Tasks 41 and 42 wait on it, and on Questions 1 and 2.
- **Gate C — the titles of the migrated proposals.** `A proposal has a title` holds for the 84 proposals the migration writes; no record gives their titles. Task 38 brings candidate titles to the record keeper; Task 40 waits on their agreement.
- **Gate D — the record keeper's go for the real migration** (Task 40), after the dry run (Task 39) is shown to them.

Order: Parts 1–4 in sequence; Tasks 28–31 after Task 27; Tasks 35–37 after Task 27; Tasks 38–40 after Task 37. Tasks 32–34 may land before or after Task 40, whenever Gate A opens; until then recs-db's `propose`, `supersede`, `revise` and `check form` still send the old body, which the service refuses after Task 16. Tasks 41–42 come after Task 40, in a worktree of their own.

## Questions for the record keeper (not decided here)

Brought back to the foreman; neither is decided by this plan. Tasks 41 and 42 wait on them.

### Question 1. Does the service write Core domain into an empty store, or does setting up the recs files propose it?

No use case holds it: setting up a project's recs files has no use case yet (`rework-material/todo.md`, "Later": "Setup use case").

`ADR-20261202-tce7 §Decision: Each term and each bounded context is a record of its own`
- §Decision: each bounded context is a record of its own kind, prefix BC; each term is linked to its bounded context by an edge

`ADR-20261202-09ta §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`
- §Decision: a proposal links the records it proposes, and is agreed to or abandoned whole, under one version

`UC-20261202-gpn4: Change the standing records`, its minimal guarantee:
```
Whatever the outcome, the standing records are exactly those the record keepers agreed to.
```

`rework.org` (2026-12-02): "To bootstrap, the recs files ship with a bounded context named Core domain, and terms go into it by default while the record keeper does not yet know their bounded contexts."

The situation: a term with no bounded context is refused, so an empty store needs a bounded context before its first term. No record says whether Core domain enters a new store as a record the service writes when it opens an empty store, or as a proposal that setting up the recs files makes and the record keeper agrees to.

```
The one where Ola starts the records of a new project
Rule: A term that belongs to no bounded context is refused.
Given Ola's new project has an empty records database
  And the options are:
      (a) the service writes BC-1 "Core domain", Accepted, the first time it opens an empty records database, with no proposal the record keeper agreed to
      (b) setting up the recs files proposes BC-1 "Core domain" as TRF-1, and Ola agrees to it
When Ola proposes her first term, "Quote", as TRF-2 on 3 December
Then (a) "Quote" joins BC-1; Core domain stands though no record keeper agreed to it
   | (b) "Quote" joins BC-1; Core domain stands since Ola agreed to TRF-1
```

Question: at the Given, (a) or (b)?

### Question 2. Does a term go into Core domain by default in the service, or does the agent write its edge?

We are in `UC-20261202-gwsw §6: Create a proposal`, and `UC-20261202-n4ej §2a3: Draft a record in its category's form`.
- §6: the agent proposes the record, with a successor for each record that holds an invalidated sentence
- §2a3: the agent drafts the term's ubiquitous language record into the proposal

`ADR-20261202-0v53 §Decision: Send each record change as its smallest unique representation`
- §Decision: recs-db sends each record change to the service as the smallest unique representation of that change

`ADR-20261202-3j3g §Consequences: Ship the recs files as skills`
- §Consequences: the skills recommend, and only the write rules bind

`rework.org` (2026-12-02): "A term that belongs to no bounded context is refused"; "terms go into it [Core domain] by default while the record keeper does not yet know their bounded contexts".

The situation: the default placement and the refusal meet on the same term. If the service places a term with no edge, the refusal reaches only a store with no Core domain; if the agent writes the edge, the refusal reaches every term sent without one.

```
The one where Ola's term names no bounded context
Rule: A term that belongs to no bounded context is refused.
Given BC-1 "Core domain" stands
  And Ola asks for the term "Quote" without saying where it belongs
  And the options are:
      (a) the service links a term sent with no BELONGS_TO edge to Core domain
      (b) the agent writes the term's edge to Core domain into the proposal file
When the agent proposes "Quote" in TRF-5
Then (a) the service links "Quote" to BC-1; a file with no edge is never refused while Core domain exists
   | (b) "Quote" is sent with its edge to BC-1; a file the record keeper wrote by hand with no edge is refused
```

Question: at the Given, (a) or (b)?

## Also open (one line each; not framed)

- `Agree to a proposal §6` read as written lists the agreed proposal's own successors among the standing records that supersede what it superseded; Task 23 builds it as written.
- recs-db's printed lines have no UI record, though `rework.org` ("Placement between UI and SG") makes a CLI command's output a screen; the plan keeps them to identifiers, titles, versions and rule rows.
- `retire` takes `--title` and refuses to send without one, as `A proposal has a title §2` refuses a proposal under no title; the design's default title ("Retire " and the record's title) is not built.
- The org loader (`mix recs.load_org`) writes the identifiers drafted in `docs/`, which `ADR-20261202-00dr §Decision` rules out; Task 16 removes it.
- The design's invariant rules `accepted_whole`, `abandoned_whole`, `removed_record_abandoned` and `number_drawn` check only what the writer itself writes; this plan tests that behaviour in the writer instead and builds no rule for them.

## Left out

- The sweep of "stamp" to "version" in the existing code (`RecsService.Stamp`, `$stamp` in the existing rule files, "stamp" in test names) goes through `recs-writing-records` at the record keeper's direction. This plan adds `version` beside it and passes both `stamp` and `version` to the rules.
- Sweeps of old identifiers outside the store (`ADR-20261202-2ay3 §Consequences`).
- Redrafting Supersede and Retire, the skills, and AGENTS.md.

## Conventions for every task

- Work in a worktree (`recs-using-git-worktrees`), under `.worktrees/`. `W` below is its root.
- `.relate` is not in the worktree. Every service test run sets `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate`. Written below as `$RB`:
  `export RB=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate`
- Service tests: `cd $W/service && RECS_RELATE_BIN=$RB mix test [FILE]`. recs-db tests: `cd $W/recs_db && mix test`.
- Each task ends with the full suites green. A task that ends at a count other than its "Expected" stops and reports the difference; it does not adjust tests to reach the number.
- Code comments: only a citation line, as AGENTS.md says. The plan names, in prose, which record each new module or rule realizes; the executor writes the citation comment against the code once it exists.
- Commit each task alone: `git add` the task's files, then `git commit -F -` with the message given. End every commit message with:
  ```
  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_015f8R6h9WupNrVXvbKgeu1P
  ```
- Do not rebuild or run `recs_db/recs-db` in the main tree. The escript in the worktree may be built for checks against a throwaway service only.

## Test counts

Service: 126 at the start. recs-db: 27 at the start. Each task gives the count it ends at.

---

## Part 0 — Records first

### Task 1: Draft the I/O format spoke for the proposal file and the review file (foreman; opens Gate A)

**Records:** `ADR-20261202-0v53: Send each record change as its smallest unique representation`; `ADR-20261202-00dr §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`; `UI-20261202-nw1z: The reply that shows a proposal`; `BR-20261202-w20k: A proposal has a title`.

Not an executor's task. The foreman runs `recs-writing-records` with the record keeper.

**Step 1:** Draft, under `rework-material/drafts/io-proposal-file/`, the IO record(s) that say:
- the form of a proposal file: its title; each new record by its handle, with kind, title, text, fields, parts, citations (to a handle or an identifier, with sections and the part that cites), and what it supersedes; each retirement by identifier and reason; how the handles are written in a record's text; and how recs-db writes the handle-to-identifier pairs back into the file after the service answers;
- the form of a revision file: the records it replaces (by identifier) or adds (by handle), each retirement added or reworded, each record or retirement removed, and a new title if any;
- the form of the review file recs-db writes for `proposal TRF-n --file PATH`: the proposal's name and status, each record by record name with its text, each retirement by record name with its reason.

The service side of this plan takes the payload of Task 5 whatever the file's form; the spoke decides only how recs-db maps a file to that payload and back.

**Step 2:** `check form` it against a throwaway store, as the proposal-node draft's "Dry run" did.

**Step 3:** Bring it to the record keeper with its invalidated sentences. On agreement, propose and accept it through the current service (before Task 40), or through the migrated one (after), as the foreman judges with the record keeper. Gate A opens when it stands.

### Task 2: Draft the bounded-context business rule (foreman; opens Gate B with Questions 1 and 2)

**Records:** `ADR-20261202-tce7: Each term and each bounded context is a record of its own`; `rework.org` (2026-12-02).

Not an executor's task. After the record keeper answers Questions 1 and 2, the foreman drafts with `recs-writing-records` the business rule(s) for: a term belongs to exactly one bounded context; a term with none is refused; Core domain, as the answers place it. Gate B opens when they stand.

---

## Part 1 — The service, beside what it does now

The record-level operations (`propose`/`revise` of a record by identifier, `accept`, `abandon`, `retire` by identifier) keep working until Task 16, so every existing test stays green while the proposal operations are built beside them.

### Task 3: Draw numbers from a sequence of each kind

**Records:** `ADR-20261202-00dr §Decision, §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`.

**Files:**
- Create: `service/lib/recs_service/sequence.ex`
- Create: `service/test/recs_service/sequence_test.exs`

**Step 1: Write the failing test**

```elixir
defmodule RecsService.SequenceTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Relate, Sequence}

  defp draw(conn, prefix) do
    {:ok, n} = Relate.transaction(conn, fn tx -> Sequence.draw(tx, prefix) end)
    n
  end

  test "each prefix draws 1, 2, 3 from a sequence of its own", %{conn: c} do
    assert [1, 2, 3] == for(_ <- 1..3, do: draw(c, "UL"))
    assert 1 == draw(c, "TRF")
    assert 4 == draw(c, "UL")
  end

  test "a number drawn in a rolled-back transaction is drawn again", %{conn: c} do
    assert 1 == draw(c, "BR")

    {:error, :undone} =
      Relate.transaction(c, fn tx ->
        2 = Sequence.draw(tx, "BR")
        Relate.rollback(tx, :undone)
      end)

    assert 2 == draw(c, "BR")
  end

  test "the last number drawn is kept on one node per prefix", %{conn: c} do
    draw(c, "ADR")
    draw(c, "ADR")

    assert [%{"prefix" => "ADR", "last" => 2}] ==
             rows!(c, "MATCH (s:Sequence) RETURN s.prefix AS prefix, s.last AS last")
  end
end
```

**Step 2: Run it to see it fail**

Run: `cd $W/service && RECS_RELATE_BIN=$RB mix test test/recs_service/sequence_test.exs`
Expected: FAIL, `RecsService.Sequence.draw/2 is undefined`.

**Step 3: Write the minimal implementation**

```elixir
defmodule RecsService.Sequence do
  alias RecsService.Relate

  @draw """
  MERGE (s:Sequence {prefix: $prefix}) ON CREATE SET s.last = 0
  SET s.last = s.last + 1
  RETURN s.last AS n
  """

  def draw(tx, prefix) do
    [%{"n" => n}] = Relate.query!(tx, @draw, %{prefix: prefix})
    n
  end
end
```

The executor adds the citation line of `ADR-20261202-00dr §Decision` above `draw/2`.

**Step 4: Run the tests**

Run: `RECS_RELATE_BIN=$RB mix test`
Expected: 129 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/sequence.ex service/test/recs_service/sequence_test.exs
git commit -F - <<'EOF'
Draw each record's and proposal's number from a sequence

ADR-20261202-00dr: Number each kind of record, and proposals, from a
sequence of its own that the service draws. One Sequence node per
prefix, read and set in the change's own transaction, so a refused
change draws nothing.
EOF
```

### Task 4: Take a numbered identifier beside the dated one

**Records:** `ADR-20261202-00dr §Decision`. Transitional: Task 17 drops the dated form.

**Files:**
- Modify: `service/priv/rules/identifier_form.cypher`
- Modify: `service/test/rules/identifier_form_test.exs`

**Step 1: Write the failing test** (append to the module)

```elixir
  test "takes an identifier of its kind's prefix and a number", %{conn: c} do
    {:ok, _} =
      RecsService.Relate.transaction(c, fn tx ->
        RecsService.Relate.query!(tx, """
        CREATE (:Record:UL {id: 'UL-12', kind: 'UL', title: 't', text: 't',
                            recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
        """)

        rows =
          RecsService.Relate.query!(
            tx,
            File.read!(Path.join(RecsService.Rules.dir(), "identifier_form.cypher")),
            %{"stamp" => "2026-12-03T00:00:00.000000001Z"}
          )

        RecsService.Relate.rollback(tx, rows)
      end)
    |> then(fn {:error, rows} -> assert rows == [] end)
  end
```

**Step 2: Run it to see it fail**

Run: `RECS_RELATE_BIN=$RB mix test test/rules/identifier_form_test.exs`
Expected: FAIL, the rule returns `[%{"record" => "UL-12", ...}]`.

**Step 3: Write the minimal implementation** — `service/priv/rules/identifier_form.cypher`:

```cypher
MATCH (r:Record)
WHERE r.recorded_at = datetime($stamp)
  AND NOT r.id =~ ('^' + r.kind + '-[0-9]{8}-[0-9a-hjkmnp-tv-z]{4}$')
  AND NOT r.id =~ ('^' + r.kind + '-[1-9][0-9]*$')
RETURN r.id AS record, r.kind AS kind
ORDER BY record
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 130 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/identifier_form.cypher service/test/rules/identifier_form_test.exs
git commit -F - <<'EOF'
Take a numbered identifier beside the dated one

ADR-20261202-00dr: Number each kind of record, and proposals, from a
sequence of its own that the service draws. The dated form stays
until every test sends proposals; a later change drops it.
EOF
```

### Task 5: Parse a record change as one proposal operation

**Records:** `ADR-20261202-0v53 §Decision, §Consequences: Send each record change as its smallest unique representation`; `ADR-20261202-09ta §Decision`; `BR-20261202-w20k §1, §2: A proposal has a title`; `UL-20261202-za86: Proposal` (one or more record changes).

The payload, which Task 1's spoke maps a file onto (a JSON object, one per record change):

```json
{"op": "propose", "title": "Define a quote",
 "records": [{"handle": "?quote", "kind": "UL", "title": "Quote", "text": "...",
              "fields": {}, "parts": [], "cites": [{"to": "BC-2", "rel": "BELONGS_TO"}],
              "supersedes": []}],
 "retires": [{"id": "ADR-4", "reason": "..."}]}
{"op": "revise", "proposal": "TRF-7", "title": "optional new title",
 "records": [{"id": "UL-36", ...}, {"handle": "?rule", ...}],
 "retires": [{"id": "ADR-4", "reason": "reworded"}],
 "remove": ["UL-37", "ADR-9"]}
{"op": "agree", "proposal": "TRF-7"}
{"op": "abandon", "proposal": "TRF-7"}
```

A record in `propose` is named by a handle; in `revise`, by its identifier (replaced) or a handle (added). A handle is any non-empty string that does not begin like an identifier (`^[A-Z]+-[0-9]`). `remove` names records of the proposal or records it retires.

**Files:**
- Modify: `service/lib/recs_service/change.ex`
- Create: `service/test/recs_service/change_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.ChangeTest do
  use ExUnit.Case, async: true

  alias RecsService.Change

  defp draft(handle), do: %{"handle" => handle, "kind" => "UL", "title" => "Quote", "text" => "A price offered."}

  test "a proposal is parsed with its title, records by handle and retirements" do
    assert {:ok, %{op: :propose, title: "Define a quote", records: [r], retires: [%{"id" => "ADR-4", "reason" => "Gone."}]}} =
             Change.parse_op(%{"op" => "propose", "title" => "Define a quote", "records" => [draft("?q")],
                               "retires" => [%{"id" => "ADR-4", "reason" => "Gone."}]})

    assert r["handle"] == "?q"
    assert r["id"] == nil
  end

  test "a proposal under no title is malformed" do
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "records" => [draft("?q")]})
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "title" => "  ", "records" => [draft("?q")]})
  end

  test "a new record is named by a handle, not an identifier" do
    assert {:malformed, problems} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [Map.put(draft(nil), "id", "UL-3")]})

    assert Enum.any?(problems, &(&1.at == "change.records[0].handle"))
    assert {:malformed, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft("UL-3")]})
  end

  test "a retirement gives a reason" do
    assert {:malformed, [%{at: "change.retires[0]"}]} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "retires" => [%{"id" => "ADR-4"}]})
  end

  test "a proposal proposes or retires at least one record" do
    assert {:malformed, [%{at: "change"}]} = Change.parse_op(%{"op" => "propose", "title" => "t"})
  end

  test "an agreement and an abandonment name the proposal" do
    assert {:ok, %{op: :agree, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "agree", "proposal" => "TRF-2"})
    assert {:ok, %{op: :abandon, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "abandon", "proposal" => "TRF-2"})
    assert {:malformed, [%{at: "change.proposal"}]} = Change.parse_op(%{"op" => "agree"})
  end

  test "a revision names records by identifier or handle, and what it removes" do
    assert {:ok, %{op: :revise, proposal: "TRF-2", title: nil, records: [a, b], remove: ["UL-9"]}} =
             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2",
                               "records" => [Map.put(draft(nil), "id", "UL-3"), draft("?n")],
                               "remove" => ["UL-9"]})

    assert {a["id"], b["handle"]} == {"UL-3", "?n"}
    assert {:malformed, [%{at: "change.op"}]} = Change.parse_op(%{"op" => "accept", "id" => "UL-3"})
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/change_test.exs` — Expected: FAIL, `parse_op/1 is undefined`.

**Step 3: Write the minimal implementation** — add to `RecsService.Change` (keep `parse/1` as it is until Task 16):

```elixir
  def parse_op(%{"op" => "propose"} = op), do: proposal_op(op, :propose)
  def parse_op(%{"op" => "revise"} = op), do: proposal_op(op, :revise)
  def parse_op(%{"op" => "agree"} = op), do: close_op(op, :agree)
  def parse_op(%{"op" => "abandon"} = op), do: close_op(op, :abandon)

  def parse_op(op) when is_map(op),
    do: {:malformed, [%{at: "change.op", problem: "a record change is propose, revise, agree or abandon"}]}

  def parse_op(_), do: {:malformed, [%{at: "change", problem: "a record change is an object"}]}

  defp close_op(op, tag) do
    case op["proposal"] do
      p when is_binary(p) and p != "" -> {:ok, %{op: tag, proposal: p}}
      _ -> {:malformed, [%{at: "change.proposal", problem: "the proposal is named by its identifier"}]}
    end
  end

  defp proposal_op(op, tag) do
    title = op["title"]

    title_errors =
      cond do
        tag == :revise and is_nil(title) -> []
        is_binary(title) and String.trim(title) != "" -> []
        true -> [%{at: "change.title", problem: "a proposal has a title"}]
      end

    proposal_errors =
      case {tag, op["proposal"]} do
        {:propose, nil} -> []
        {:revise, p} when is_binary(p) and p != "" -> []
        {:propose, _} -> [%{at: "change.proposal", problem: "a new proposal has no identifier yet"}]
        {:revise, _} -> [%{at: "change.proposal", problem: "the proposal is named by its identifier"}]
      end

    {records, record_errors} = listed(op, "records", &proposed_record(&1, &2, tag))
    {retires, retire_errors} = listed(op, "retires", &retirement/2)
    {remove, remove_errors} = listed(op, "remove", &removal(&1, &2, tag))

    empty =
      if tag == :propose and records == [] and retires == [] and record_errors == [] and retire_errors == [],
        do: [%{at: "change", problem: "a proposal proposes or retires at least one record"}],
        else: []

    case title_errors ++ proposal_errors ++ record_errors ++ retire_errors ++ remove_errors ++ empty do
      [] ->
        {:ok,
         %{op: tag, proposal: op["proposal"], title: title, records: records, retires: retires, remove: remove}}

      errors ->
        {:malformed, errors}
    end
  end

  defp listed(op, key, fun) do
    case Map.get(op, key, []) do
      items when is_list(items) ->
        items
        |> Enum.with_index()
        |> Enum.map(fn {item, i} -> fun.(item, "change.#{key}[#{i}]") end)
        |> Enum.reduce({[], []}, fn
          {:ok, v}, {vs, es} -> {vs ++ [v], es}
          {:error, e}, {vs, es} -> {vs, es ++ e}
        end)

      _ ->
        {[], [%{at: "change.#{key}", problem: "#{key} are a list"}]}
    end
  end

  defp retirement(%{"id" => id, "reason" => reason}, _at)
       when is_binary(id) and id != "" and is_binary(reason) and reason != "",
       do: {:ok, %{"id" => id, "reason" => reason}}

  defp retirement(_, at),
    do: {:error, [%{at: at, problem: "a retirement names a record and gives its reason"}]}

  defp removal(id, _at, :revise) when is_binary(id) and id != "", do: {:ok, id}
  defp removal(_, at, :revise), do: {:error, [%{at: at, problem: "an identifier is a non-empty string"}]}
  defp removal(_, at, :propose), do: {:error, [%{at: at, problem: "a new proposal removes nothing"}]}

  defp proposed_record(record, at, tag) when is_map(record) do
    name_errors =
      case {tag, record["handle"], record["id"]} do
        {_, h, nil} when is_binary(h) and h != "" ->
          if h =~ ~r/^[A-Z]+-[0-9]/,
            do: [%{at: "#{at}.handle", problem: "a handle is not an identifier"}],
            else: []

        {:revise, nil, id} when is_binary(id) and id != "" ->
          []

        {:propose, _, _} ->
          [%{at: "#{at}.handle", problem: "a new record is named by a handle"}]

        {:revise, _, _} ->
          [%{at: at, problem: "a record is named by its identifier, or by a handle if it is new"}]
      end

    case name_errors ++ body_errors(record, at) do
      [] -> {:ok, normalize(record) |> Map.put("handle", record["handle"])}
      errors -> {:error, errors}
    end
  end

  defp proposed_record(_, at, _), do: {:error, [%{at: at, problem: "a record is an object"}]}

  defp body_errors(record, at) do
    []
    |> need_string(record, "title", at)
    |> need_string(record, "text", at)
    |> need_member(record, "kind", @kinds, at)
    |> check_fields(record, at)
    |> check_parts(record, at)
    |> check_cites(record, at)
    |> check_supersedes(record, at)
    |> Enum.reverse()
  end

  defp normalize(record) do
    %{
      "id" => record["id"],
      "kind" => record["kind"],
      "title" => record["title"],
      "text" => record["text"],
      "fields" => Map.get(record, "fields", %{}),
      "parts" => Enum.with_index(Map.get(record, "parts", []), &normalize_part/2),
      "cites" => Enum.map(Map.get(record, "cites", []), &normalize_cite(&1, record["id"])),
      "supersedes" => Map.get(record, "supersedes", [])
    }
  end
```

Then make the existing `record/3` use them, so both paths share one check:

```elixir
  defp record(record, at, tag) when is_map(record) do
    case need_string([], record, "id", at) |> Enum.reverse() |> Kernel.++(body_errors(record, at)) do
      [] -> {:ok, {tag, normalize(record)}}
      errors -> {:error, errors}
    end
  end
```

The executor adds the citation lines: `ADR-20261202-0v53 §Decision` above `parse_op/1`; `BR-20261202-w20k: A proposal has a title` above the title check.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 137 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/change.ex service/test/recs_service/change_test.exs
git commit -F - <<'EOF'
Parse a record change as one proposal operation

ADR-20261202-0v53: Send each record change as its smallest unique
representation. A change makes, revises, agrees to or abandons one
proposal; new records are named by handles. A proposal under no
title is refused, as BR-20261202-w20k: A proposal has a title says.
EOF
```

### Task 6: Replace a draft's handles with the drawn identifiers

**Records:** `ADR-20261202-00dr §Consequences` (a draft names each new record by a handle of its own, which the service replaces, in the records' text and edges, with the number it draws).

**Files:**
- Create: `service/lib/recs_service/handles.ex`
- Create: `service/test/recs_service/handles_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.HandlesTest do
  use ExUnit.Case, async: true

  alias RecsService.Handles

  test "a handle is replaced wherever it stands whole in a text" do
    ids = %{"?1" => "UL-4", "?10" => "BR-2"}
    assert "UL-4 and BR-2, then (UL-4)." == Handles.replace("?1 and ?10, then (?1).", ids)
    assert "x?1y" == Handles.replace("x?1y", ids)
  end

  test "a record is bound: its identifier, text, fields, parts, citations and supersessions" do
    record = %{
      "handle" => "?r", "id" => nil, "kind" => "BR", "title" => "Uses ?t", "text" => "See ?t.",
      "fields" => %{"used_by" => "?t §2", "list" => ["?t"]},
      "parts" => [%{"kind" => "Example", "key" => "1", "text" => "?t here", "order" => 0, "stakeholder" => nil}],
      "cites" => [%{"from" => nil, "to" => "?t", "part" => nil, "rel" => "USES", "sections" => []}],
      "supersedes" => ["?t", "BR-1"]
    }

    bound = Handles.bind(record, %{"?r" => "BR-7", "?t" => "UL-3"})
    assert bound["id"] == "BR-7"
    assert bound["title"] == "Uses UL-3"
    assert bound["text"] == "See UL-3."
    assert bound["fields"] == %{"used_by" => "UL-3 §2", "list" => ["UL-3"]}
    assert [%{"text" => "UL-3 here"}] = bound["parts"]
    assert [%{"from" => "BR-7", "to" => "UL-3"}] = bound["cites"]
    assert bound["supersedes"] == ["UL-3", "BR-1"]
  end

  test "a record named by its identifier keeps it" do
    record = %{"handle" => nil, "id" => "UL-3", "title" => "t", "text" => "?n", "fields" => %{}, "parts" => [],
               "cites" => [%{"from" => "UL-3", "to" => "?n", "part" => nil, "rel" => "CITES", "sections" => []}],
               "supersedes" => []}

    bound = Handles.bind(record, %{"?n" => "UL-4"})
    assert {bound["id"], bound["text"], hd(bound["cites"])["to"]} == {"UL-3", "UL-4", "UL-4"}
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/handles_test.exs` — Expected: FAIL, module undefined.

**Step 3: Write the minimal implementation**

```elixir
defmodule RecsService.Handles do
  def replace(text, ids) when is_binary(text) do
    Enum.reduce(ids, text, fn {handle, id}, acc ->
      Regex.replace(Regex.compile!("(?<![\\w?-])" <> Regex.escape(handle) <> "(?!\\w)"), acc, id)
    end)
  end

  def replace(list, ids) when is_list(list), do: Enum.map(list, &replace(&1, ids))
  def replace(other, _ids), do: other

  def bind(record, ids) do
    id = record["id"] || Map.fetch!(ids, record["handle"])

    record
    |> Map.put("id", id)
    |> Map.update!("title", &replace(&1, ids))
    |> Map.update!("text", &replace(&1, ids))
    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, replace(v, ids)} end))
    |> Map.update!("parts", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace(t, ids) end) end))
    |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
    |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))
  end
end
```

The executor adds the citation line of `ADR-20261202-00dr §Consequences` above `bind/2`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 140 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/handles.ex service/test/recs_service/handles_test.exs
git commit -F - <<'EOF'
Replace a draft's handles with the identifiers drawn for them

ADR-20261202-00dr: Number each kind of record, and proposals, from a
sequence of its own that the service draws. A handle is replaced in a
record's title, text, fields, parts, citations and supersessions.
EOF
```

### Task 7: Move the record writes out of the writer

**Records:** none new; a refactor so that `RecsService.Proposals` (Task 8) and the writer share one way to write a record.

**Files:**
- Create: `service/lib/recs_service/record_writes.ex`
- Modify: `service/lib/recs_service/writer.ex`

**Step 1:** Move `propose/3`, `revise/3`, `fill/3`, `cite/2`, `status/3` and `supersede/3` from `RecsService.Writer` into `RecsService.RecordWrites` as public functions, renamed `create/3` (was `propose/3`), `replace/3` (was `revise/3`), `fill/3`, `cite/2`, `status/3`, `supersede/3`, bodies unchanged. In `Writer.write/3` call them through the alias.

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 140 tests, 0 failures.

**Step 3: Commit**

```bash
git add service/lib/recs_service/record_writes.ex service/lib/recs_service/writer.ex
git commit -F - <<'EOF'
Move the record writes out of the writer

The proposal operations write records the same way the writer does;
one module now holds those writes for both.
EOF
```

### Task 8: Make a proposal

**Records:** `ADR-20261202-09ta §Decision, §Consequences`; `ADR-20261202-00dr §Decision`; `ADR-20261202-0hh9 §Decision`; `UC-20261202-gwsw §6: Create a proposal`; `ADR-20261202-09ta §Consequences` (a retirement takes effect only when its proposal is agreed to).

**Files:**
- Create: `service/lib/recs_service/proposals.ex`
- Modify: `service/lib/recs_service/writer.ex`
- Modify: `service/priv/rules/referenced_record_exists.cypher`
- Create: `service/test/recs_service/proposals_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.ProposalsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Reads, Writer}

  defp make(w, records, retires \\ [], title \\ "Define a quote"),
    do: Writer.apply_change(w, %{"op" => "propose", "title" => title, "records" => records, "retires" => retires})

  defp draft(kind, handle, extra \\ %{}),
    do: Map.merge(%{"handle" => handle, "kind" => kind, "title" => "Title of #{handle}", "text" => "Text of #{handle}"}, extra)

  test "a proposal is a node with its title, made at the change's version, linked to what it proposes", %{writer: w, conn: c} do
    assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote", ids: %{"?q" => "UL-1"}}} =
             make(w, [draft("UL", "?q")])

    assert [%{"title" => "Define a quote", "at" => at, "proposes" => ["UL-1"]}] =
             rows!(c, """
             MATCH (p:Proposal {id: 'TRF-1'})-[:PROPOSES]->(r:Record)
             RETURN p.title AS title, toString(p.recorded_at) AS at, collect(r.id) AS proposes
             """)

    assert RecsService.Stamp.nine(at) == v
    assert {:ok, %{status: "Proposed"}} = Reads.show(c, "UL-1")
  end

  test "each record takes the next number of its kind's sequence", %{writer: w} do
    assert {:ok, %{proposal: "TRF-1", ids: %{"?a" => "UL-1", "?b" => "BR-1", "?c" => "UL-2"}}} =
             make(w, [draft("UL", "?a"), draft("BR", "?b"), draft("UL", "?c")])

    assert {:ok, %{proposal: "TRF-2", ids: %{"?d" => "UL-3"}}} = make(w, [draft("UL", "?d")])
  end

  test "handles are replaced in text, parts and edges", %{writer: w, conn: c} do
    {:ok, _} =
      make(w, [
        draft("UL", "?term"),
        draft("BR", "?rule", %{
          "text" => "Rule: ?term is used.",
          "parts" => [%{"kind" => "Example", "key" => "1", "text" => "The one where ?term is used"}],
          "cites" => [%{"to" => "?term", "rel" => "USES"}]
        })
      ])

    assert {:ok, shown} = Reads.show(c, "BR-1")
    assert shown.record["text"] == "Rule: UL-1 is used."
    assert [%{"text" => "The one where UL-1 is used"}] = shown.parts
    assert [%{"to" => "UL-1", "rel" => "USES"}] = shown.cites
  end

  test "a retirement is an edge with its reason, and the record still stands", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))

    assert {:ok, %{proposal: "TRF-1"}} =
             make(w, [], [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], "Stop serving over HTTP")

    assert [%{"reason" => "No longer holds."}] =
             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->(:Record {id: 'ADR-20261015-aaaa'}) RETURN e.reason AS reason")

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  test "a refused proposal draws no number", %{writer: w} do
    assert {:refused, [%{rule: "referenced_record_exists"}]} =
             make(w, [draft("UL", "?a", %{"cites" => [%{"to" => "BR-404"}]})])

    assert {:ok, %{proposal: "TRF-1", ids: %{"?b" => "UL-1"}}} = make(w, [draft("UL", "?b")])
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/proposals_test.exs` — Expected: FAIL (`apply_change` takes no map).

**Step 3: Write the minimal implementation**

`service/lib/recs_service/proposals.ex`:

```elixir
defmodule RecsService.Proposals do
  alias RecsService.{Handles, RecordWrites, Relate, Sequence}

  def write(tx, %{op: :propose} = c, version) do
    trf = "TRF-#{Sequence.draw(tx, "TRF")}"
    ids = draw(tx, c.records)
    records = Enum.map(c.records, &Handles.bind(&1, ids))

    Relate.query!(
      tx,
      "CREATE (:Proposal {id: $id, title: $title, recorded_at: datetime($t)})",
      %{id: trf, title: c.title, t: version}
    )

    Enum.each(records, &RecordWrites.create(tx, &1, version))
    Enum.each(records, &RecordWrites.cite(tx, &1))
    link(tx, trf, Enum.map(records, & &1["id"]))
    set_retires(tx, trf, c.retires)

    %{
      answer: %{proposal: trf, title: c.title, ids: ids, abandoned: []},
      params: params(trf, "propose", records, [], [], c.retires)
    }
  end

  defp draw(tx, records) do
    for r <- records, r["handle"] != nil, into: %{},
        do: {r["handle"], "#{r["kind"]}-#{Sequence.draw(tx, r["kind"])}"}
  end

  defp link(_tx, _trf, []), do: :ok

  defp link(tx, trf, ids) do
    Relate.query!(
      tx,
      """
      MATCH (p:Proposal {id: $id})
      UNWIND $ids AS rid
      MATCH (r:Record {id: rid})
      CREATE (p)-[:PROPOSES]->(r)
      """,
      %{id: trf, ids: ids}
    )
  end

  defp set_retires(_tx, _trf, []), do: :ok

  defp set_retires(tx, trf, retires) do
    Relate.query!(
      tx,
      """
      MATCH (p:Proposal {id: $id})
      UNWIND $retires AS x
      MATCH (o:Record {id: x.id})
      MERGE (p)-[e:RETIRES]->(o)
      SET e.reason = x.reason
      """,
      %{id: trf, retires: retires}
    )
  end

  def params(proposal, op, written, revised, removed, retires, supersedes \\ nil) do
    cites = Enum.flat_map(written, & &1["cites"])
    supersedes = supersedes || for r <- written, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old}
    new_ids = for r <- written, r["id"] not in revised, do: r["id"]

    %{
      "proposal" => proposal,
      "op" => op,
      "ids" => if(op == "propose", do: [proposal | new_ids], else: new_ids),
      "revised" => revised,
      "removed" => removed,
      "cites" => cites,
      "supersedes" => supersedes,
      "retires" => retires,
      "status" => [],
      "references" =>
        [%{"record" => proposal, "referenced" => proposal}] ++
          Enum.map(cites, &%{"record" => &1["from"], "referenced" => &1["to"]}) ++
          Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"]}) ++
          Enum.map(retires, &%{"record" => proposal, "referenced" => &1["id"]}) ++
          Enum.map(revised ++ removed, &%{"record" => proposal, "referenced" => &1})
    }
  end
end
```

In `RecsService.Writer`, add a clause for a map, beside the list one:

```elixir
  def apply_change(writer, op, opts) when is_map(op) do
    case Change.parse_op(op) do
      {:ok, change} -> GenServer.call(writer, {:apply_op, change, opts}, 120_000)
      malformed -> malformed
    end
  end

  @impl true
  def handle_call({:apply_op, change, opts}, _from, state) do
    dry_run = Keyword.get(opts, :dry_run, false)

    result =
      Relate.transaction(state.conn, fn tx ->
        [%{"t" => t}] = Relate.query!(tx, @stamp)
        version = RecsService.Stamp.nine(t)
        done = RecsService.Proposals.write(tx, change, version)
        params = Map.merge(done.params, %{"stamp" => version, "version" => version})

        case Rules.check(tx, state.rules, params) do
          [] when dry_run -> Relate.rollback(tx, {:dry_run, version})
          [] -> Map.put(done.answer, :version, version)
          refusals -> Relate.rollback(tx, {:refused, refusals})
        end
      end)

    reply =
      case result do
        {:ok, done} -> {:ok, done}
        {:error, {:dry_run, version}} -> {:ok, %{version: version, dry_run: true}}
        {:error, {:refused, refusals}} -> {:refused, refusals}
        {:error, other} -> {:error, other}
      end

    {:reply, reply, state}
  end
```

(`def apply_change(writer, ops, opts \\ [])` keeps its default in a function head above both clauses.)

`service/priv/rules/referenced_record_exists.cypher` — a proposal is referenced too:

```cypher
UNWIND $references AS ref
WITH DISTINCT ref.record AS record, ref.referenced AS referenced
OPTIONAL MATCH (t:Record {id: referenced})
OPTIONAL MATCH (q:Proposal {id: referenced})
WITH record, referenced, t, q
WHERE t IS NULL AND q IS NULL
RETURN record, referenced
ORDER BY record, referenced
```

Citation lines the executor writes: `ADR-20261202-09ta §Decision` above `Proposals.write/3`; `ADR-20261202-00dr §Decision` above `draw/2`; `ADR-20261202-09ta §Consequences` above `set_retires/3`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 145 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/lib/recs_service/writer.ex service/priv/rules/referenced_record_exists.cypher service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Make a proposal as a node with its records and retirements

ADR-20261202-09ta: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. The
service draws TRF-n and each record's number, replaces the handles,
and writes each retirement as an edge with its reason; the retired
record stands until the proposal is agreed to.
EOF
```

### Task 9: Agree to a proposal, whole, under one version

**Records:** `ADR-20261202-09ta §Decision, §Consequences`; `UC-20261202-kcn4 §5: Agree to a proposal` and its success guarantee; `UL-20261202-6rs9: Accepted`.

**Files:**
- Modify: `service/lib/recs_service/proposals.ex`
- Modify: `service/test/recs_service/proposals_test.exs`

**Step 1: Write the failing tests** (append)

```elixir
  defp agree(w, p), do: Writer.apply_change(w, %{"op" => "agree", "proposal" => p})

  defp statuses(c, id),
    do: rows!(c, "MATCH (n {id: $id})-[:STATUS_CHANGE]->(s) RETURN s.status AS status, toString(s.at) AS at ORDER BY s.at", %{"id" => id})

  test "agreeing accepts the proposal and every record it proposes, at one version", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a"), draft("BR", "?b")])
    assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote"}} = agree(w, "TRF-1")

    for id <- ["TRF-1", "UL-1", "BR-1"] do
      assert %{"status" => "Accepted", "at" => at} = List.last(statuses(c, id))
      assert RecsService.Stamp.nine(at) == v
    end
  end

  test "agreeing supersedes what the proposal's records supersede", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("ADR", "?n", %{"supersedes" => ["ADR-20261015-aaaa"]})])
    {:ok, %{version: v}} = agree(w, "TRF-1")
    assert %{"status" => "Superseded", "at" => at} = List.last(statuses(c, "ADR-20261015-aaaa"))
    assert RecsService.Stamp.nine(at) == v
  end

  test "agreeing retires what the proposal retires, with the reason", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [], [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], "Stop it")
    {:ok, _} = agree(w, "TRF-1")
    assert {:ok, %{status: "Retired", history: history}} = Reads.show(c, "ADR-20261015-aaaa")
    assert %{"status" => "Retired", "reason" => "No longer holds."} = List.last(history)
  end

  test "agreeing to a proposal that does not exist names it", %{writer: w} do
    assert {:refused, [%{rule: "referenced_record_exists", rows: [%{"referenced" => "TRF-9"}]}]} = agree(w, "TRF-9")
  end
```

**Step 2:** Run the file — Expected: FAIL (no `write/3` clause for `:agree`).

**Step 3: Write the minimal implementation** (in `RecsService.Proposals`)

```elixir
  @before """
  CALL (r) {
    OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
    WHERE x.at < datetime($t)
    RETURN x.status AS before
    ORDER BY x.at DESC
    LIMIT 1
  }
  """

  def write(tx, %{op: :agree, proposal: id}, version) do
    title = close(tx, id, "Accepted", version)

    accepted =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
        #{@before}
        WITH r, before WHERE before = 'Proposed'
        CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime($t)})
        RETURN r.id AS id ORDER BY id
        """,
        %{id: id, t: version}
      )
      |> Enum.map(& &1["id"])

    RecordWrites.supersede(tx, accepted, version)

    retires =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record)
        #{@before}
        WITH r, e, before
        FOREACH (_ IN CASE WHEN before = 'Accepted' THEN [1] ELSE [] END |
          CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime($t), reason: e.reason}))
        RETURN r.id AS id, e.reason AS reason ORDER BY id
        """,
        %{id: id, t: version}
      )

    supersedes =
      Relate.query!(
        tx,
        """
        UNWIND $ids AS nid
        MATCH (n:Record {id: nid})-[:SUPERSEDES]->(o:Record)
        RETURN n.id AS new, o.id AS old
        """,
        %{ids: accepted}
      )

    %{
      answer: %{proposal: id, title: title, ids: %{}, abandoned: []},
      params: params(id, "agree", [], [], [], retires, supersedes)
    }
  end

  defp close(tx, id, status, version) do
    case Relate.query!(
           tx,
           """
           MATCH (p:Proposal {id: $id})
           CREATE (p)-[:STATUS_CHANGE]->(:StatusChange {status: $status, at: datetime($t)})
           RETURN p.title AS title
           """,
           %{id: id, status: status, t: version}
         ) do
      [%{"title" => title}] -> title
      [] -> nil
    end
  end
```

If Relate refuses `FOREACH`, write the retirement as two statements: one `MATCH ... WITH r, e, before WHERE before = 'Accepted' CREATE ...`, one `MATCH ... RETURN r.id, e.reason` for the params. Record which one worked in the commit body.

The executor adds the citation lines `ADR-20261202-09ta §Consequences` above the `:agree` clause and `UC-20261202-kcn4 §5: Agree to a proposal` beside it.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 149 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Agree to a proposal whole, under one version

ADR-20261202-09ta: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. At the
agreement's version the proposal is Accepted, every record it
proposes is accepted, what they supersede is superseded, and what it
retires is retired with the reason its edge carries.
EOF
```

### Task 10: Abandon a proposal

**Records:** `UC-20261202-n0rm §2: Abandon a proposal` and its success guarantee; `UL-20261202-71v4: Abandoned`; `UL-20261128-x9mt: Abandoned` (its identifier stays taken).

**Files:** Modify `service/lib/recs_service/proposals.ex`, `service/test/recs_service/proposals_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  defp abandon(w, p), do: Writer.apply_change(w, %{"op" => "abandon", "proposal" => p})

  test "abandoning marks the proposal and every record it proposes Abandoned, and a retired record still stands", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("UL", "?a")], [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
    assert {:ok, %{proposal: "TRF-1", abandoned: ["UL-1"]}} = abandon(w, "TRF-1")
    assert %{"status" => "Abandoned"} = List.last(statuses(c, "TRF-1"))
    assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "UL-1")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  test "an abandoned record keeps its number", %{writer: w} do
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, _} = abandon(w, "TRF-1")
    assert {:ok, %{ids: %{"?b" => "UL-2"}}} = make(w, [draft("UL", "?b")])
  end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3: Write the minimal implementation**

```elixir
  def write(tx, %{op: :abandon, proposal: id}, version) do
    title = close(tx, id, "Abandoned", version)
    abandoned = abandon_records(tx, id, nil, version)

    %{
      answer: %{proposal: id, title: title, ids: %{}, abandoned: abandoned},
      params: params(id, "abandon", [], [], [], [], [])
    }
  end

  defp abandon_records(tx, id, only, version) do
    Relate.query!(
      tx,
      """
      MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
      WHERE $only IS NULL OR r.id IN $only
      #{@before}
      WITH r, before WHERE before = 'Proposed'
      CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Abandoned', at: datetime($t)})
      RETURN r.id AS id ORDER BY id
      """,
      %{id: id, only: only, t: version}
    )
    |> Enum.map(& &1["id"])
  end
```

Citation line: `UC-20261202-n0rm §2: Abandon a proposal` above the `:abandon` clause.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 151 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Abandon a proposal whole

UC-20261202-n0rm: Abandon a proposal. The proposal and every record
it proposes are Abandoned; every record it would retire still stands.
EOF
```

### Task 11: Revise a proposal by what changes

**Records:** `UC-20261202-htdx §4, §4c: Revise a proposal`; `BR-20261202-fkdw §1, §2, §3: A record a revision removes from its proposal is abandoned`; `ADR-20261202-0v53 §Consequences` (a revision sends only what it changes); `ADR-20261202-09ta §Consequences` (a revision replaces a proposed record whole and keeps no earlier wording).

**Files:** Modify `service/lib/recs_service/proposals.ex`, `service/test/recs_service/proposals_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  defp revise_p(w, p, changes), do: Writer.apply_change(w, Map.merge(%{"op" => "revise", "proposal" => p}, changes))

  test "a revision replaces a record by its identifier, wholesale, at its version", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, %{version: v}} = revise_p(w, "TRF-1", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "New."}]})
    assert {:ok, %{status: "Proposed", record: %{"title" => "Quote", "text" => "New.", "recorded_at" => ^v}}} = Reads.show(c, "UL-1")
  end

  test "a revision adds a record by handle, and a replaced record may cite it", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a")])

    assert {:ok, %{ids: %{"?b" => "BR-1"}}} =
             revise_p(w, "TRF-1", %{"records" => [
               draft("BR", "?b"),
               %{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "See ?b.", "cites" => [%{"to" => "?b"}]}
             ]})

    assert [%{"id" => "BR-1"}, %{"id" => "UL-1"}] =
             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[:PROPOSES]->(r) RETURN r.id AS id ORDER BY id")

    assert {:ok, %{record: %{"text" => "See BR-1."}}} = Reads.show(c, "UL-1")
  end

  test "a record a revision removes is Abandoned, and the agreement leaves it so", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a"), draft("BR", "?b")])
    assert {:ok, %{abandoned: ["BR-1"]}} = revise_p(w, "TRF-1", %{"remove" => ["BR-1"]})
    {:ok, _} = agree(w, "TRF-1")
    assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "BR-1")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UL-1")
  end

  test "a revision adds or rewords a retirement, on one edge", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, _} = revise_p(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "First."}]})
    {:ok, _} = revise_p(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "Second."}]})
    assert [%{"reason" => "Second."}] = rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e.reason AS reason")
  end

  test "a retirement a revision removes leaves the record standing, with no edge", %{writer: w, conn: c} do
    :ok = standing!(w, record("ADR-20261015-aaaa"))
    {:ok, _} = make(w, [draft("UL", "?a")], [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
    {:ok, _} = revise_p(w, "TRF-1", %{"remove" => ["ADR-20261015-aaaa"]})
    assert [] == rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e")
    {:ok, _} = agree(w, "TRF-1")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  test "a revision may give the proposal a new title", %{writer: w, conn: c} do
    {:ok, _} = make(w, [draft("UL", "?a")])
    {:ok, _} = revise_p(w, "TRF-1", %{"title" => "Define a price"})
    assert [%{"t" => "Define a price"}] = rows!(c, "MATCH (p:Proposal {id: 'TRF-1'}) RETURN p.title AS t")
  end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3: Write the minimal implementation**

```elixir
  def write(tx, %{op: :revise, proposal: id} = c, version) do
    {added, replaced} = Enum.split_with(c.records, &(&1["handle"] != nil))
    ids = draw(tx, added)
    added = Enum.map(added, &Handles.bind(&1, ids))
    replaced = Enum.map(replaced, &Handles.bind(&1, ids))

    if c.title,
      do: Relate.query!(tx, "MATCH (p:Proposal {id: $id}) SET p.title = $title", %{id: id, title: c.title})

    Enum.each(replaced, &RecordWrites.replace(tx, &1, version))
    Enum.each(added, &RecordWrites.create(tx, &1, version))
    Enum.each(added ++ replaced, &RecordWrites.cite(tx, &1))
    link(tx, id, Enum.map(added, & &1["id"]))

    abandoned = if c.remove == [], do: [], else: abandon_records(tx, id, c.remove, version)

    Relate.query!(
      tx,
      "MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record) WHERE r.id IN $remove DELETE e",
      %{id: id, remove: c.remove}
    )

    set_retires(tx, id, c.retires)

    [%{"title" => title}] =
      case Relate.query!(tx, "MATCH (p:Proposal {id: $id}) RETURN p.title AS title", %{id: id}) do
        [] -> [%{"title" => nil}]
        rows -> rows
      end

    %{
      answer: %{proposal: id, title: title, ids: ids, abandoned: abandoned},
      params: params(id, "revise", added ++ replaced, Enum.map(replaced, & &1["id"]), c.remove, c.retires)
    }
  end
```

Citation lines: `UC-20261202-htdx §4: Revise a proposal` above the clause; `BR-20261202-fkdw: A record a revision removes from its proposal is abandoned` above the `abandon_records` call.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 157 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/proposals.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Revise a proposal by what changes

UC-20261202-htdx: Revise a proposal. A revision replaces records by
identifier, adds them by handle, adds, rewords or removes a
retirement, and may retitle the proposal. A record it removes is
Abandoned, as BR-20261202-fkdw: A record a revision removes from its
proposal is abandoned says.
EOF
```

### Task 12: Take a proposal operation at POST /changes

**Records:** `ADR-20261202-0v53 §Decision`; `ADR-20261202-3yct §Decision` (the version passed as a string).

**Files:** Modify `service/lib/recs_service/web.ex`, `service/test/recs_service/web_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  test "a proposal operation is answered with its version, proposal and identifiers", ctx do
    assert {200, %{"version" => v, "proposal" => "TRF-1", "title" => "Define a quote", "ids" => %{"?q" => "UL-1"}}} =
             call(ctx, :post, "/changes", %{
               "op" => "propose", "title" => "Define a quote",
               "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Quote", "text" => "A price."}]
             })

    assert v =~ ~r/\.\d{9}Z$/
  end

  test "a malformed proposal operation says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "change.title"}]}} =
             call(ctx, :post, "/changes", %{"op" => "propose", "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Q", "text" => "Q"}]})
  end
```

**Step 2:** Run `test/recs_service/web_test.exs` — Expected: FAIL (400 "a record change is an object with ops").

**Step 3: Write the minimal implementation** — in `route(conn, "POST", ["changes"], o)`, before the `%{"ops" => ops}` clause:

```elixir
      %{"op" => _} = body ->
        op = Map.delete(body, "dry_run")

        case Writer.apply_change(o.writer, op, dry_run: body["dry_run"] == true) do
          {:ok, done} -> reply(conn, 200, done)
          {:refused, refusals} -> reply(conn, 409, %{"refused" => refusals})
          {:malformed, problems} -> reply(conn, 400, %{"malformed" => problems})
          {:error, error} -> reply(conn, 503, %{"error" => inspect(error)})
        end
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/web.ex service/test/recs_service/web_test.exs
git commit -F - <<'EOF'
Take a proposal operation at POST /changes

ADR-20261202-0v53: Send each record change as its smallest unique
representation. The body is the one operation; the answer carries the
version, the proposal and the identifiers drawn for each handle.
EOF
```

---

## Part 2 — Every test through proposals; the record-level operations go

### Task 13: Test helpers for proposals; port the writer and revise tests

**Records:** `ADR-20261202-00dr §Decision` (no client names a new record's identifier); `ADR-20261202-09ta §Decision`.

**Files:**
- Modify: `service/test/support/relate_case.ex`
- Modify: `service/test/recs_service/writer_test.exs`, `service/test/recs_service/revise_test.exs`, `service/test/recs_service/proposals_test.exs`

**Step 1:** Add to `RecsService.RelateCase` the helpers below. While Part 2 runs, `propose/3`, `revise/3` and `standing!/2` dispatch on their arguments: records carrying a `"handle"` (or a proposal identifier as `revise`'s second argument) go through the proposal operations; anything else through the old ones. Task 16 removes the old branches.

```elixir
  def draft(kind, handle, overrides \\ %{}) do
    Map.merge(
      %{"handle" => handle, "kind" => kind, "title" => "Title of #{handle}", "text" => "Text of #{handle}"},
      overrides
    )
  end

  defp handled?(records), do: Enum.all?(List.wrap(records), &Map.has_key?(&1, "handle"))

  def propose(writer, records, opts \\ []) do
    if handled?(records) and List.wrap(records) != [] or Keyword.has_key?(opts, :retires) do
      RecsService.Writer.apply_change(
        writer,
        %{
          "op" => "propose",
          "title" => Keyword.get(opts, :title, "A proposal"),
          "records" => List.wrap(records),
          "retires" => Keyword.get(opts, :retires, [])
        },
        Keyword.take(opts, [:dry_run])
      )
    else
      RecsService.Writer.apply_change(
        writer,
        Enum.map(List.wrap(records), &%{"op" => "propose", "record" => &1}),
        opts
      )
    end
  end

  def revise(writer, proposal, changes, opts) when is_binary(proposal),
    do: RecsService.Writer.apply_change(writer, Map.merge(%{"op" => "revise", "proposal" => proposal}, changes), opts)

  def revise(writer, proposal, changes) when is_binary(proposal), do: revise(writer, proposal, changes, [])

  def revise(writer, records, opts),
    do: RecsService.Writer.apply_change(writer, Enum.map(List.wrap(records), &%{"op" => "revise", "record" => &1}), opts)

  def revise(writer, records), do: revise(writer, records, [])

  def agree(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "agree", "proposal" => proposal})
  def abandon(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "abandon", "proposal" => proposal})

  def standing!(writer, records, opts \\ []) do
    if handled?(records) and List.wrap(records) != [] or Keyword.has_key?(opts, :retires) do
      {:ok, %{proposal: p, ids: ids}} = propose(writer, records, opts)
      {:ok, _} = agree(writer, p)
      ids
    else
      {:ok, _} = propose(writer, records)
      {:ok, _} = accept(writer, Enum.map(List.wrap(records), & &1["id"]))
      :ok
    end
  end

  def retire!(writer, id, reason) do
    {:ok, %{proposal: p}} = propose(writer, [], retires: [%{"id" => id, "reason" => reason}], title: "Retire #{id}")
    {:ok, _} = agree(writer, p)
    :ok
  end

  def rule_rows(conn, name, params) do
    {:ok, rows} =
      RecsService.Relate.query(conn, File.read!(Path.join(RecsService.Rules.dir(), name <> ".cypher")), params)

    rows
  end
```

Remove the local `make/4`, `draft/3`, `agree/2`, `abandon/2`, `revise_p/3` of `proposals_test.exs` and use these (`make(w, rs, ret, t)` becomes `propose(w, rs, retires: ret, title: t)`; `revise_p` becomes `revise`).

**Step 2:** Port `writer_test.exs` and `revise_test.exs`, test by test, by these rules:
- `record("UL-20261015-jvrn", extra)` becomes `draft("UL", "?term", extra)`; the record is then `"UL-1"` (each test runs on a fresh store, so the first record of a kind is number 1, in the order the records are listed). Assert the drawn identifier literally.
- `{:ok, %{stamp: s}} = propose(...)` becomes `{:ok, %{version: s}} = propose(...)`.
- `accept(w, ids)` becomes `agree(w, "TRF-n")`; `:ok = standing!(w, recs)` becomes `ids = standing!(w, recs)`.
- A record-level `retire` becomes `retire!(w, id, reason)`, or `propose(w, [], retires: [...])` and `agree`.
- `revise(w, record)` becomes `revise(w, "TRF-n", %{"records" => [record_with_its_id]})`.
- A test of a condition no proposal operation can produce any more (two status changes given to one record by one client, a client-chosen identifier) is kept by seeding the condition with `rows!/3` (raw Cypher, inside the test's store) and asserting `rule_rows/3` of the rule.
- `"a retirement carries its reason"` and `"accepting a successor supersedes what it supersedes, under the same stamp"` become the proposal forms of the same assertions.
- Keep each test's name, changed only where it names an operation that is gone ("stamp" stays in names until the sweep).

Worked example, `writer_test.exs` first test:

```elixir
  test "a proposed record is recorded with its stamp and a Proposed status change", %{writer: w, conn: c} do
    {:ok, %{version: version}} = propose(w, draft("UL", "?term"))

    assert [%{"at" => true, "status" => "Proposed", "recorded_at" => true, "title" => "Title of " <> _}] =
             rows!(
               c,
               """
               MATCH (r:Record:UL {id: 'UL-1'})-[:STATUS_CHANGE]->(s:StatusChange)
               RETURN r.recorded_at = datetime($v) AS recorded_at, r.title AS title, s.status AS status, s.at = datetime($v) AS at
               """,
               %{v: version}
             )
  end
```

**Step 3:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/writer_test.exs test/recs_service/revise_test.exs test/recs_service/proposals_test.exs` — Expected: all pass. Then `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 4: Commit**

```bash
git add service/test/support/relate_case.ex service/test/recs_service/writer_test.exs service/test/recs_service/revise_test.exs service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Send the writer's and revision's tests through proposals

ADR-20261202-00dr: Number each kind of record, and proposals, from a
sequence of its own that the service draws. Tests name new records
by handles and assert the numbers drawn.
EOF
```

### Task 14: Port the reads and web tests

**Records:** as Task 13.

**Files:** Modify `service/test/recs_service/reads_test.exs`, `service/test/recs_service/web_test.exs`.

**Step 1:** Port by Task 13's rules. In `reads_test.exs` the `seed/1` helper becomes one `standing!` per record, as now, each returning its ids; `@term`, `@rule`, `@uc`, `@old`, `@new` become the drawn identifiers (`"UL-1"`, `"BR-1"`, `"UC-1"`, `"F-1"`, `"F-2"`). In `web_test.exs`, `propose_op/2` becomes a proposal body:

```elixir
  defp propose_body(kind, handle, extra \\ %{}),
    do: %{"op" => "propose", "title" => "A proposal", "records" => [draft(kind, handle, extra)]}
```

The test `"a refused record change names each broken rule"` needs a refusal a proposal can still meet: cite a record that does not exist, and assert `"referenced_record_exists"`. The test `"a record change is applied and answered with its stamp"` asserts `"version"`.

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 3: Commit**

```bash
git add service/test/recs_service/reads_test.exs service/test/recs_service/web_test.exs
git commit -F - <<'EOF'
Send the reads' and web tests through proposals

ADR-20261202-09ta: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire.
EOF
```

### Task 15: Port the rules tests

**Records:** as Task 13.

**Files:** Modify every file under `service/test/rules/`.

**Step 1:** Port by Task 13's rules. Where a rule guards what only the writer writes now (`identifier_form`, `identifier_unique`, `one_status_change_per_change`, `status_move`, `retirement_gives_reason`'s blank reason), seed the condition with `rows!/3` and assert `rule_rows/3`. Worked example, `status_move_test.exs`, "refuses accepting a record twice":

```elixir
  test "refuses accepting a record twice", %{conn: c} do
    rows!(c, """
    CREATE (r:Record:UL {id: 'UL-1', kind: 'UL', title: 't', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-12-03T00:00:00.000000002Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-12-03T00:00:00.000000003Z')})
    """)

    assert [%{"record" => "UL-1", "before" => "Accepted", "status" => "Accepted"}] =
             rule_rows(c, "status_move", %{"stamp" => "2026-12-03T00:00:00.000000003Z"})
  end
```

"There is no reject operation" and "there is no withdraw operation" send `%{"op" => "reject", "proposal" => "TRF-1"}` and assert `{:malformed, _}`. The tests of the two bounded-context rules name the bounded contexts by handle (`draft("BC", "?bc1")`) and cite them by handle in the same proposal.

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 3: Commit**

```bash
git add service/test/rules
git commit -F - <<'EOF'
Send the rules' tests through proposals

Where a rule guards what only the writer writes now, its test seeds
the condition and reads the rule's rows.
EOF
```

### Task 16: Remove the record-level operations and the org loader

**Records:** `ADR-20261202-09ta §Context` (an acceptance or an abandonment named any set of records); `ADR-20261202-00dr §Decision` (the service draws each number; the org loader writes the identifiers drafted in `docs/`).

**Files:**
- Modify: `service/lib/recs_service/change.ex` (remove `parse/1`, `op/2`, `record/3`, `@moves`, `build/1`)
- Modify: `service/lib/recs_service/writer.ex` (remove the list clause of `apply_change`, `handle_call({:apply, ...})`, `write/3`, `accepted_supersedes/2`)
- Modify: `service/lib/recs_service/web.ex` (remove the `"ops"` clause; the fallback says `"a record change is an object with op"`)
- Modify: `service/test/support/relate_case.ex` (remove `record/2`, `accept/2`, and the old branches of `propose`, `revise`, `standing!`)
- Delete: `service/lib/recs_service/org_load.ex`, `service/lib/recs_service/org.ex`, `service/lib/mix/tasks/recs.load_org.ex`, `service/test/recs_service/org_load_test.exs`, `service/test/recs_service/org_test.exs`, `service/test/mix/tasks/recs.load_org_test.exs`, `service/test/fixtures/org/` (check first with `grep -rn fixtures/org service/test` that nothing else reads it)

**Step 1: Write the failing test** (append to `web_test.exs`)

```elixir
  test "a list of record-level operations is no record change", ctx do
    assert {400, %{"malformed" => [%{"at" => "body"}]}} =
             call(ctx, :post, "/changes", %{"ops" => [%{"op" => "accept", "id" => "UL-1"}]})
  end
```

**Step 2:** Run it — Expected: FAIL (the old path answers).

**Step 3:** Remove what the Files list names. `grep -rn "record(\"\|accept(\|\"ops\"" service/test service/lib` returns nothing.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 133 tests, 0 failures (159 + 1 − 12 − 12 − 3).

**Step 5: Commit**

```bash
git add -A service/lib service/test
git commit -F - <<'EOF'
Remove the record-level operations and the org loader

ADR-20261202-09ta: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. A
record change is one proposal operation; accept, abandon and retire
by record identifier are gone. The org loader wrote the identifiers
drafted in docs/, which ADR-20261202-00dr: Number each kind of
record, and proposals, from a sequence of its own that the service
draws rules out.
EOF
```

---

## Part 3 — The write rules

Each rule is a Cypher file in `service/priv/rules/` with its test in `service/test/rules/`, as now. New rule files read `$version` (Task 8 passes it beside `$stamp`).

### Task 17: Numbered identifiers only, proposals included

**Records:** `ADR-20261202-00dr §Decision`.

**Files:** Modify `service/priv/rules/identifier_form.cypher`, `service/priv/rules/identifier_unique.cypher`, `service/test/rules/identifier_form_test.exs`, `service/test/rules/identifier_unique_test.exs`.

**Step 1: Write the failing tests**

- `identifier_form_test.exs`: seed `UL-20261015-jvrn` recorded at version V and assert `rule_rows(c, "identifier_form", %{"stamp" => V})` names it; seed `(:Proposal {id: 'TRF-01', recorded_at: V})` and assert it is named with kind `"TRF"`. Replace the test "takes an identifier of its kind's prefix, a date and four characters" by the numbered one Task 4 added.
- `identifier_unique_test.exs`: seed `(:Record {id: 'UL-1'})` and `(:Proposal {id: 'UL-1'})` and assert `rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})` names `UL-1`.

**Step 2:** Run both files — Expected: FAIL.

**Step 3:**

`identifier_form.cypher`:

```cypher
MATCH (n)
WHERE (n:Record OR n:Proposal) AND n.recorded_at = datetime($stamp)
WITH n, CASE WHEN n:Proposal THEN 'TRF' ELSE n.kind END AS prefix
WHERE NOT n.id =~ ('^' + prefix + '-[1-9][0-9]*$')
RETURN n.id AS record, prefix AS kind
ORDER BY record
```

`identifier_unique.cypher`:

```cypher
UNWIND $ids AS id
WITH DISTINCT id
OPTIONAL MATCH (r:Record {id: id})
OPTIONAL MATCH (q:Proposal {id: id})
WITH id, count(DISTINCT r) + count(DISTINCT q) AS n
WHERE n > 1
RETURN id AS record, n
ORDER BY record
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 135 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/identifier_form.cypher service/priv/rules/identifier_unique.cypher service/test/rules/identifier_form_test.exs service/test/rules/identifier_unique_test.exs
git commit -F - <<'EOF'
Hold every identifier to its prefix and a number

ADR-20261202-00dr: Number each kind of record, and proposals, from a
sequence of its own that the service draws. The dated form is no
longer taken, and a proposal's identifier is TRF and a number.
EOF
```

### Task 18: A proposal is accepted or abandoned once

**Records:** `BR-20261202-f4mf §1, §2, §3, §4: A proposal is accepted or abandoned once`; `UI-20261202-q8av: The reply that tells the record keeper the proposal is already accepted or abandoned` (it names the proposal by its name, which of the two it is, and the change that made it so, by its version).

**Files:**
- Create: `service/priv/rules/a_proposal_is_accepted_or_abandoned_once.cypher`
- Create: `service/test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs`
- Modify: `service/lib/recs_service/rules.ex` (every `version` and `at` value of a row in one spelling)

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.Rules.AProposalIsAcceptedOrAbandonedOnceTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_is_accepted_or_abandoned_once"

  setup %{writer: w} do
    {:ok, _} = propose(w, draft("ADR", "?a"), title: "Serve the records service over MCP")
    :ok
  end

  test "an open proposal is agreed to", %{writer: w} do
    assert {:ok, %{proposal: "TRF-1"}} = agree(w, "TRF-1")
  end

  test "abandoning an accepted proposal is refused, naming the change that accepted it", %{writer: w} do
    {:ok, %{version: v}} = agree(w, "TRF-1")

    assert {:refused, [%{rule: @rule, rows: [%{"proposal" => "TRF-1", "title" => "Serve the records service over MCP", "status" => "Accepted", "version" => ^v}]}]} =
             abandon(w, "TRF-1")
  end

  test "agreeing to an abandoned proposal is refused, naming the change that abandoned it", %{writer: w} do
    {:ok, %{version: v}} = abandon(w, "TRF-1")
    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Abandoned", "version" => ^v}]}]} = agree(w, "TRF-1")
  end

  test "revising an accepted proposal is refused", %{writer: w} do
    {:ok, _} = agree(w, "TRF-1")
    assert @rule in broken_rules(revise(w, "TRF-1", %{"title" => "Other"}))
  end
end
```

**Step 2:** Run the file — Expected: FAIL (the second agreement goes through).

**Step 3:**

`a_proposal_is_accepted_or_abandoned_once.cypher`:

```cypher
MATCH (p:Proposal {id: $proposal})
CALL (p) {
  OPTIONAL MATCH (p)-[:STATUS_CHANGE]->(b:StatusChange)
  WHERE b.at < datetime($version)
  RETURN b.status AS status, b.at AS at
  ORDER BY b.at DESC
  LIMIT 1
}
WITH p, status, at WHERE status IS NOT NULL
RETURN p.id AS proposal, p.title AS title, status, toString(at) AS version
```

`RecsService.Rules.check/3` gives each row one spelling of its versions:

```elixir
  def check(tx, rules, params) do
    for {name, cypher} <- rules,
        rows = Relate.query!(tx, cypher, params),
        rows != [],
        do: %{rule: name, rows: Enum.map(rows, &spell/1)}
  end

  defp spell(row) do
    Map.new(row, fn
      {k, v} when k in ["version", "at"] and is_binary(v) -> {k, RecsService.Stamp.nine(v)}
      kv -> kv
    end)
  end
```

The executor adds the citation line of `BR-20261202-f4mf: A proposal is accepted or abandoned once` at the top of the rule file (as `//`), and `ADR-20261202-3yct §Consequences` above `spell/1`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 139 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposal_is_accepted_or_abandoned_once.cypher service/test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs service/lib/recs_service/rules.ex
git commit -F - <<'EOF'
Refuse a second status, or a revision, of a closed proposal

BR-20261202-f4mf: A proposal is accepted or abandoned once. The
refusal names the proposal, its status and the version of the change
that closed it, all UI-20261202-q8av needs.
EOF
```

### Task 19: Only a standing record is superseded or retired; the first agreed wins

**Records:** `BR-20261202-73pr §1, §2, §3, §4, §5: A successor replaces only a standing record`; `BR-20261202-74at §1, §2, §3, §4: A proposal retires only a standing record`; `UI-20261202-nw6q: The reply that tells the record keeper a record no longer stands` (the record, the change that took it out of standing by its version, and each successor or the word retired).

**Files:**
- Create: `service/priv/rules/a_proposal_retires_only_a_standing_record.cypher`
- Modify: `service/priv/rules/supersedes_standing.cypher`
- Create: `service/test/rules/a_proposal_retires_only_a_standing_record_test.exs`
- Modify: `service/test/rules/supersedes_standing_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_retires_only_a_standing_record"
  defp retiring(id, reason \\ "No longer holds."), do: [retires: [%{"id" => id, "reason" => reason}], title: "Retire it"]

  test "retiring a proposed record is refused at proposing", %{writer: w} do
    {:ok, _} = propose(w, draft("ADR", "?mcp"))
    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Proposed"}]}]} = propose(w, [], retiring("ADR-1"))
  end

  test "Mara's retirement agreed first: Ola's agreement is refused, naming it", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1", "Ola's reason."))
    {:ok, %{proposal: mara}} = propose(w, [], retiring("ADR-1", "Mara's reason."))
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Retired", "version" => ^v, "reason" => "Mara's reason."}]}]} =
             agree(w, ola)
  end

  test "Mara's successor accepted first: Ola's retirement is refused, naming the successor", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
    _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}))

    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Superseded", "successors" => ["ADR-2"]}]}]} = agree(w, ola)
  end
end
```

and in `supersedes_standing_test.exs`:

```elixir
  test "Mara's retirement agreed first: Ola's successor is refused at agreement, naming the retirement and its reason", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, draft("ADR", "?ola", %{"supersedes" => ["ADR-1"]}))
    :ok = retire!(w, "ADR-1", "Every service is reached over MCP.")

    assert {:refused, refusals} = agree(w, ola)
    assert %{rows: [%{"superseded" => "ADR-1", "status" => "Retired", "reason" => "Every service is reached over MCP."}]} =
             Enum.find(refusals, &(&1.rule == "supersedes_standing"))
  end
```

**Step 2:** Run both files — Expected: FAIL.

**Step 3:**

`a_proposal_retires_only_a_standing_record.cypher`:

```cypher
UNWIND $retires AS x
MATCH (o:Record {id: x.id})
CALL (o) {
  OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(s:StatusChange)
  WHERE s.at < datetime($version)
  RETURN s.status AS status, s.at AS at, s.reason AS reason
  ORDER BY s.at DESC
  LIMIT 1
}
WITH o, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(o)
CALL (n) {
  OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($version)
  RETURN y.status AS successor_status
  ORDER BY y.at DESC
  LIMIT 1
}
WITH o, status, at, reason, CASE WHEN successor_status = 'Accepted' THEN n.id END AS successor
RETURN $proposal AS proposal, o.id AS retired, status, toString(at) AS version, reason,
       [s IN collect(successor) WHERE s IS NOT NULL] AS successors
ORDER BY retired
```

`supersedes_standing.cypher` gains the same columns (`version`, `reason`, `successors`) after its `status` read, keeping `record`, `superseded`, `status`. If `CALL (n)` over a null `n` from the `OPTIONAL MATCH` fails in Relate, move the successor read into one `CALL (o) { OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(o) ... RETURN collect(...) AS successors }`.

Citation lines at the top of each file: `BR-20261202-74at: A proposal retires only a standing record`; `BR-20261202-73pr: A successor replaces only a standing record`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 143 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposal_retires_only_a_standing_record.cypher service/priv/rules/supersedes_standing.cypher service/test/rules/a_proposal_retires_only_a_standing_record_test.exs service/test/rules/supersedes_standing_test.exs
git commit -F - <<'EOF'
Retire or supersede only a standing record; the first agreed wins

BR-20261202-74at: A proposal retires only a standing record, and
BR-20261202-73pr: A successor replaces only a standing record, at
proposing, revising and agreeing. A refusal names the version of the
change that took the record out of standing, its successors or the
reason it was retired.
EOF
```

### Task 20: A proposed record belongs to one proposal

**Records:** `BR-20261202-g84g §1, §2: A proposed record belongs to one proposal`; `UC-20261202-htdx §4b1: Revise a proposal`.

**Files:**
- Create: `service/priv/rules/a_proposed_record_belongs_to_one_proposal.cypher`
- Create: `service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs`

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.Rules.AProposedRecordBelongsToOneProposalTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposed_record_belongs_to_one_proposal"

  test "Ola's own record is proposed by her proposal", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UL", "?quote"))
    assert [%{"p" => "TRF-1"}] = rows!(c, "MATCH (p:Proposal)-[:PROPOSES]->(:Record {id: 'UL-1'}) RETURN p.id AS p")
  end

  test "revising Mara's proposed record from Ola's proposal is refused, naming Mara's proposal", %{writer: w} do
    {:ok, _} = propose(w, draft("UL", "?quote"), title: "Mara's")
    {:ok, _} = propose(w, draft("BR", "?rule"), title: "Ola's")

    assert {:refused, refusals} =
             revise(w, "TRF-2", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "Mine."}]})

    assert %{rows: [%{"record" => "UL-1", "proposal" => "TRF-1", "title" => "Mara's"}]} = Enum.find(refusals, &(&1.rule == @rule))
  end

  test "removing a record of another proposal is refused", %{writer: w} do
    {:ok, _} = propose(w, draft("UL", "?quote"))
    {:ok, _} = propose(w, draft("BR", "?rule"))
    assert @rule in broken_rules(revise(w, "TRF-2", %{"remove" => ["UL-1"]}))
  end
end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** `a_proposed_record_belongs_to_one_proposal.cypher`:

```cypher
UNWIND $revised + $removed AS id
MATCH (r:Record {id: id})
OPTIONAL MATCH (own:Proposal {id: $proposal})-[:RETIRES]->(r)
WITH id, r, own WHERE own IS NULL
OPTIONAL MATCH (q:Proposal)-[:PROPOSES]->(r)
WITH id, q WHERE q IS NULL OR q.id <> $proposal
RETURN id AS record, q.id AS proposal, q.title AS title
ORDER BY record
```

Citation line at the top: `BR-20261202-g84g: A proposed record belongs to one proposal`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 146 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposed_record_belongs_to_one_proposal.cypher service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
git commit -F - <<'EOF'
Refuse a revision that touches another proposal's record

BR-20261202-g84g: A proposed record belongs to one proposal. A
revision replaces or removes only records its own proposal proposes,
or retirements it holds; a refusal names the other proposal.
EOF
```

### Task 21: A proposal's records rest only on standing records and on one another

**Records:** `BR-20261202-g8p7 §1, §2, §3, §4, §5, §6: A proposal's records rest only on standing records and on one another`; `UC-20261202-kcn4 §5c, §5c1, §5c2: Agree to a proposal`; `ADR-20261202-09ta §Consequences` (proposals are independent).

**Files:**
- Create: `service/priv/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another.cypher`
- Create: `service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs`

**Step 1: Write the failing tests** — one per example of the rule, with its name:

```elixir
defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAnotherTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposals_records_rest_only_on_standing_records_and_on_one_another"

  defp rule_rows_of(result), do: Enum.find(elem(result, 1), &(&1.rule == @rule)).rows

  defp uc_citing(id, rel \\ "CITES", key \\ "3"),
    do: draft("UC", "?uc", %{"parts" => [%{"kind" => "Step", "key" => key, "text" => "x"}],
                              "cites" => [%{"to" => id, "from" => key, "rel" => rel}]})

  test "the one where the cited record stands", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    assert {:ok, _} = propose(w, uc_citing("BR-1"))
  end

  test "the one where the cited record is in another proposal", %{writer: w} do
    {:ok, _} = propose(w, draft("BR", "?quote"), title: "Ola's")
    assert [%{"record" => "UC-1", "part" => "3", "cited" => "BR-1", "status" => "Proposed", "proposal" => "TRF-1"}] =
             rule_rows_of(propose(w, uc_citing("BR-1")))
  end

  test "the one where the cited record was superseded before Mara proposed", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    _ = standing!(w, draft("BR", "?accepted", %{"supersedes" => ["BR-1"]}))
    assert [%{"cited" => "BR-1", "status" => "Superseded", "successors" => ["BR-2"]}] = rule_rows_of(propose(w, uc_citing("BR-1")))
  end

  test "the one where Ola's successor is agreed to before Mara's use case", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    {:ok, %{proposal: mara}} = propose(w, uc_citing("BR-1"))
    _ = standing!(w, draft("BR", "?accepted", %{"supersedes" => ["BR-1"]}))
    assert [%{"record" => "UC-1", "part" => "3", "cited" => "BR-1", "successors" => ["BR-2"]}] = rule_rows_of(agree(w, mara))
  end

  test "the one where a term Mara's use case uses is superseded first", %{writer: w} do
    _ = standing!(w, draft("UL", "?proposal"))
    {:ok, %{proposal: mara}} = propose(w, uc_citing("UL-1", "USES", "2"))
    _ = standing!(w, draft("UL", "?successor", %{"supersedes" => ["UL-1"]}))
    assert [%{"part" => "2", "rel" => "USES", "cited" => "UL-1", "successors" => ["UL-2"]}] = rule_rows_of(agree(w, mara))
  end

  test "the one where the cited record is retired first", %{writer: w} do
    _ = standing!(w, draft("BR", "?standing"))
    {:ok, %{proposal: mara}} = propose(w, uc_citing("BR-1"))
    :ok = retire!(w, "BR-1", "Every decision rests on the standing records by their definition")
    assert [%{"cited" => "BR-1", "status" => "Retired", "reason" => "Every decision rests on the standing records by their definition"}] =
             rule_rows_of(agree(w, mara))
  end
end
```

If the two bounded-context rules (Task 41, later) are in force when this runs, give each `UL` draft its `BELONGS_TO` edge.

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** The rule:

```cypher
MATCH (p:Proposal {id: $proposal})-[:PROPOSES]->(r:Record)
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at <= datetime($version)
  RETURN x.status AS now
  ORDER BY x.at DESC
  LIMIT 1
}
WITH p, r WHERE now = 'Proposed' OR (now = 'Accepted' AND $op = 'agree')
MATCH (r)-[:HAS_PART*0..1]->(src)-[e]->(t:Record)
WHERE type(e) IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
OPTIONAL MATCH (p)-[own:PROPOSES]->(t)
WITH r, src, e, t WHERE own IS NULL
CALL (t) {
  OPTIONAL MATCH (t)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($version)
  RETURN y.status AS status, y.at AS at, y.reason AS reason
  ORDER BY y.at DESC
  LIMIT 1
}
WITH r, src, e, t, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
CALL (t) {
  OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t)
  CALL (n) {
    OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(z:StatusChange)
    WHERE z.at < datetime($version)
    RETURN z.status AS ns ORDER BY z.at DESC LIMIT 1
  }
  RETURN [s IN collect(CASE WHEN ns = 'Accepted' THEN n.id END) WHERE s IS NOT NULL] AS successors
}
CALL (t) {
  OPTIONAL MATCH (q:Proposal)-[:PROPOSES]->(t)
  RETURN q.id AS proposal LIMIT 1
}
RETURN r.id AS record, CASE WHEN src:Part THEN src.key ELSE null END AS part, type(e) AS rel,
       t.id AS cited, status, toString(at) AS version, reason, successors, proposal
ORDER BY record, part, cited
```

If Relate refuses the nested `CALL`, split the successors read into a `CALL (t) { OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t) OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(z) WHERE z.at < datetime($version) WITH n, z ORDER BY z.at DESC WITH n, head(collect(z.status)) AS ns RETURN ... }` and record which form ran in the commit body.

Citation line at the top: `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 152 tests, 0 failures. A test elsewhere that now fails because its proposal cites a record of another proposal is a test the rule rightly refuses: change the test's set-up to agree to the cited record first, and say so in the commit body.

**Step 5: Commit**

```bash
git add service/priv/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another.cypher service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs
git commit -F - <<'EOF'
Refuse a proposal whose records rest on what does not stand

BR-20261202-g8p7: A proposal's records rest only on standing records
and on one another, at proposing, revising and agreeing, uses of
terms included. A refusal names the citation, from which part, and
what the records now say of the record it names: its successors, the
reason it was retired, or the proposal that holds it.
EOF
```

### Task 22: A retirement gives its reason, on its edge

**Records:** `ADR-20261202-09ta §Decision` (an edge, carrying the reason, to each accepted record it would retire); `BR-20261202-dewm §3: Only a proposed or an accepted record changes status`.

**Files:** Modify `service/priv/rules/retirement_gives_reason.cypher`, `service/test/rules/retirement_gives_reason_test.exs`.

**Step 1: Write the failing test** (replace the file's one test)

```elixir
  test "refuses a retirement whose reason is blank", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    assert {:refused, [%{rule: "retirement_gives_reason", rows: [%{"record" => "ADR-1"}]}]} =
             propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "   "}], title: "Retire it")
  end
```

**Step 2:** Run it — Expected: FAIL (the blank reason passes parsing and no rule reads the edge).

**Step 3:**

```cypher
UNWIND $retires AS x
WITH x WHERE x.reason IS NULL OR trim(x.reason) = ''
RETURN x.id AS record
ORDER BY record
```

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 152 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/priv/rules/retirement_gives_reason.cypher service/test/rules/retirement_gives_reason_test.exs
git commit -F - <<'EOF'
Read a retirement's reason from its edge

ADR-20261202-09ta: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. The
reason is on the RETIRES edge from the proposal; a blank one is
refused when the retirement is proposed or reworded.
EOF
```

---

## Part 4 — Reads

### Task 23: An agreement answers what now needs attention

**Records:** `UC-20261202-kcn4 §6, §6a: Agree to a proposal`; `rework.org` (2026-12-02: "Agreeing to a proposal returns the records and open proposals that link to each record it supersedes or retires: what now needs attention").

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/lib/recs_service/writer.ex`, `service/test/recs_service/proposals_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  test "an agreement answers each standing record and open proposal that rests on what it superseded", %{writer: w} do
    _ = standing!(w, draft("BR", "?old"))
    _ = standing!(w, draft("UC", "?uc", %{"parts" => [%{"kind" => "Step", "key" => "3", "text" => "x"}],
                                          "cites" => [%{"to" => "BR-1", "from" => "3"}]}))
    {:ok, %{proposal: other}} = propose(w, draft("UI", "?ui", %{"cites" => [%{"to" => "BR-1"}]}), title: "Other")
    {:ok, %{proposal: p}} = propose(w, draft("BR", "?new", %{"supersedes" => ["BR-1"]}))

    assert {:ok, %{attention: [%{"id" => "BR-1", "status" => "Superseded", "records" => records, "proposals" => [%{"id" => ^other, "title" => "Other"}]}]}} =
             agree(w, p)

    assert %{"id" => "UC-1", "part" => "3", "rel" => "CITES"} in Enum.map(records, &Map.take(&1, ["id", "part", "rel"]))
  end

  test "an agreement that supersedes and retires nothing answers nothing to attend to", %{writer: w} do
    {:ok, %{proposal: p}} = propose(w, draft("UL", "?a"))
    assert {:ok, %{attention: []}} = agree(w, p)
  end

  test "an agreement answers what rests on a record it retired", %{writer: w} do
    _ = standing!(w, draft("BR", "?old"))
    _ = standing!(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1"}]}))
    {:ok, %{proposal: p}} = propose(w, [], retires: [%{"id" => "BR-1", "reason" => "Gone."}], title: "Retire")
    assert {:ok, %{attention: [%{"id" => "BR-1", "status" => "Retired", "records" => [%{"id" => "UC-1"}]}]}} = agree(w, p)
  end
```

(The test's `UI` proposal cites `BR-1` while `BR-1` stands, so `A proposal's records rest only on standing records and on one another` lets it be proposed.)

**Step 2:** Run the file — Expected: FAIL (no `attention` key).

**Step 3:** In `RecsService.Reads`:

```elixir
  def attention(conn, proposal) do
    withdrawn =
      rows(
        conn,
        """
        MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(a:StatusChange {status: 'Accepted'})
        MATCH (o:Record)-[:STATUS_CHANGE]->(s:StatusChange)
        WHERE s.at = a.at AND s.status IN ['Superseded', 'Retired']
        RETURN o.id AS id, o.title AS title, s.status AS status
        ORDER BY id
        """,
        %{id: proposal}
      )

    Enum.map(withdrawn, fn o ->
      records =
        cited_by(conn, o["id"])
        |> Enum.map(&%{"id" => &1["from"], "title" => &1["title"], "rel" => &1["rel"], "part" => &1["part"]})

      successors =
        rows(
          conn,
          """
          MATCH (n:Record)-[:SUPERSEDES]->(:Record {id: $id})
          #{status_of("n", "status")}
          WITH n, status WHERE status = 'Accepted'
          RETURN n.id AS id, n.title AS title, 'SUPERSEDES' AS rel, null AS part
          ORDER BY id
          """,
          %{id: o["id"], p: @end_of_time}
        )

      proposals =
        rows(
          conn,
          """
          MATCH (q:Proposal)
          CALL (q) { OPTIONAL MATCH (q)-[:STATUS_CHANGE]->(s:StatusChange) RETURN count(s) AS closed }
          WITH q WHERE closed = 0
          OPTIONAL MATCH (q)-[ret:RETIRES]->(:Record {id: $id})
          OPTIONAL MATCH (q)-[:PROPOSES]->(:Record)-[:HAS_PART*0..1]->()-[e]->(:Record {id: $id})
          WHERE type(e) IN $rels OR type(e) = 'SUPERSEDES'
          WITH q, count(ret) + count(e) AS links WHERE links > 0
          RETURN q.id AS id, q.title AS title
          ORDER BY toInteger(substring(q.id, 4))
          """,
          %{id: o["id"], rels: @citing}
        )

      Map.merge(o, %{"records" => records ++ successors, "proposals" => proposals})
    end)
  end
```

In `Writer.handle_call({:apply_op, ...})`, after a committed agreement:

```elixir
        {:ok, %{} = done} when change.op == :agree ->
          {:ok, Map.put(done, :attention, RecsService.Reads.attention(state.conn, change.proposal))}
```

(placed before the general `{:ok, done}` clause; a dry-run agreement committed nothing, so its list is empty).

Citation line above `attention/2`: `UC-20261202-kcn4 §6: Agree to a proposal`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 155 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/lib/recs_service/writer.ex service/test/recs_service/proposals_test.exs
git commit -F - <<'EOF'
Answer an agreement with what now needs attention

UC-20261202-kcn4: Agree to a proposal, step 6: each standing record
and each open proposal that cites, uses, supersedes or retires a
record the proposal superseded or retired.
EOF
```

### Task 24: Read proposals only as they are now

**Records:** `ADR-20261202-09ta §Consequences` (proposals are read only as they are now; a read of proposals as of an earlier point is refused; which proposal accepted a record, and when, stays readable); `UC-20261202-h0xd §1: Review a proposal`.

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/lib/recs_service/web.ex`; create `service/test/recs_service/proposal_reads_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.ProposalReadsTest do
  use RecsService.RelateCase, async: false
  import Plug.Test

  alias RecsService.{Reads, Web}

  defp get(ctx, path) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  test "the open proposals, each with how many records it proposes and retires", %{writer: w, conn: c} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, _} = propose(w, [draft("UL", "?a"), draft("UL", "?b")], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Define a quote")
    assert [%{"id" => "TRF-2", "title" => "Define a quote", "records" => 2, "retires" => 1}] = Reads.proposals(c)
  end

  test "one proposal: its status, its records by record name, its retirements with reasons", %{writer: w, conn: c} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, _} = propose(w, draft("UL", "?a", %{"title" => "Quote"}), retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Define a quote")

    assert {:ok, %{"id" => "TRF-2", "title" => "Define a quote", "status" => nil,
                   "records" => [%{"id" => "UL-1", "title" => "Quote", "status" => "Proposed"}],
                   "retires" => [%{"id" => "ADR-1", "reason" => "Gone."}]}} = Reads.proposal(c, "TRF-2")
  end

  test "one proposal with each record's text, for review", %{writer: w, conn: c} do
    {:ok, _} = propose(w, draft("UL", "?a", %{"text" => "A price offered."}))
    assert {:ok, %{"records" => [%{"id" => "UL-1", "text" => "A price offered.", "parts" => [], "cites" => []}]}} = Reads.proposal(c, "TRF-1", text: true)
  end

  test "a read of proposals as of a version is refused, and so is the proposed projection's", ctx do
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/proposals?as_of=2026-12-01T00:00:00.000000000Z")
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/proposals/TRF-1?as_of=2026-12-01T00:00:00.000000000Z")
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/projections/UL?proposed=true&as_of=2026-12-01T00:00:00.000000000Z")
  end
end
```

**Step 2:** Run the file — Expected: FAIL.

**Step 3:** In `RecsService.Reads`:

```elixir
  def proposals(conn) do
    rows(
      conn,
      """
      MATCH (p:Proposal)
      CALL (p) { OPTIONAL MATCH (p)-[:STATUS_CHANGE]->(s:StatusChange) RETURN count(s) AS closed }
      WITH p WHERE closed = 0
      OPTIONAL MATCH (p)-[:PROPOSES]->(r:Record)
      #{status_of("r", "rs")}
      WITH p, count(CASE WHEN rs = 'Proposed' THEN r END) AS records
      OPTIONAL MATCH (p)-[:RETIRES]->(o:Record)
      RETURN p.id AS id, p.title AS title, records, count(o) AS retires
      ORDER BY toInteger(substring(p.id, 4))
      """,
      %{p: @end_of_time}
    )
  end

  def proposal(conn, id, opts \\ []) do
    case rows(conn, "MATCH (p:Proposal {id: $id}) RETURN p.id AS id, p.title AS title, toString(p.recorded_at) AS recorded_at", %{id: id}) do
      [] ->
        :not_found

      [p] ->
        history =
          rows(conn, "MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(s) RETURN s.status AS status, toString(s.at) AS at ORDER BY s.at", %{id: id})
          |> Enum.map(&Map.update!(&1, "at", fn at -> Stamp.nine(at) end))

        records =
          rows(
            conn,
            """
            MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
            #{status_of("r", "status")}
            RETURN r.id AS id, r.title AS title, r.kind AS kind, status
            ORDER BY id
            """,
            %{id: id, p: @end_of_time}
          )

        records =
          if Keyword.get(opts, :text, false),
            do: Enum.map(records, fn r -> {:ok, s} = show(conn, r["id"]); Map.merge(r, %{"text" => s.record["text"], "parts" => s.parts, "cites" => s.cites}) end),
            else: records

        retires =
          rows(conn, "MATCH (:Proposal {id: $id})-[e:RETIRES]->(o:Record) RETURN o.id AS id, o.title AS title, e.reason AS reason ORDER BY id", %{id: id})

        last = List.last(history)

        {:ok,
         p
         |> Map.update!("recorded_at", &Stamp.nine/1)
         |> Map.merge(%{"status" => last && last["status"], "history" => history, "records" => records, "retires" => retires})}
    end
  end
```

In `RecsService.Web`:

```elixir
  @now_only %{"error" => "proposals are read only as they are now"}

  defp route(conn, "GET", ["proposals"], o) do
    if conn.query_params["as_of"], do: reply(conn, 400, @now_only), else: reply(conn, 200, Reads.proposals(o.relate))
  end

  defp route(conn, "GET", ["proposals", id], o) do
    cond do
      conn.query_params["as_of"] -> reply(conn, 400, @now_only)
      true ->
        case Reads.proposal(o.relate, id, text: conn.query_params["text"] in ~w(1 true)) do
          {:ok, p} -> reply(conn, 200, p)
          :not_found -> reply(conn, 404, %{"error" => "no proposal #{id}"})
        end
    end
  end
```

and in the projections route, before answering: `if proposed and conn.query_params["as_of"], do: reply(conn, 400, @now_only)`.

Citation line above `proposals/1` and the routes: `ADR-20261202-09ta §Consequences`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 159 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/lib/recs_service/web.ex service/test/recs_service/proposal_reads_test.exs
git commit -F - <<'EOF'
Read proposals only as they are now

ADR-20261202-09ta: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. The
open proposals, and one proposal with its records and retirements,
with each record's text for review; a read of proposals as of a
version is refused.
EOF
```

### Task 25: show names the proposals a record belongs to

**Records:** `ADR-20261202-09ta §Consequences` (which proposal accepted a record, and when, stays readable); `UC-20261202-n46e §1a1: Validate a proposal against the standing records` (the agent names the change that took a record out of standing).

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/test/recs_service/reads_test.exs`.

**Step 1: Write the failing tests** (append)

```elixir
  test "show names the proposal that proposed a record, and its status", %{writer: w, conn: c} do
    _ = standing!(w, draft("UL", "?a"), title: "Define a quote")
    assert {:ok, %{proposals: [%{"id" => "TRF-1", "title" => "Define a quote", "rel" => "PROPOSES", "status" => "Accepted"}]}} = Reads.show(c, "UL-1")
  end

  test "show names an open proposal that would retire a record, and gives none as of a version", %{writer: w, conn: c} do
    _ = standing!(w, draft("ADR", "?a"))
    {:ok, %{version: v}} = propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Retire it")
    assert {:ok, %{proposals: [_, %{"id" => "TRF-2", "rel" => "RETIRES", "status" => nil}]}} = Reads.show(c, "ADR-1")
    assert {:ok, shown} = Reads.show(c, "ADR-1", as_of: v)
    refute Map.has_key?(shown, :proposals)
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:** In `show/3`, after building the map, when `opts[:as_of]` is nil add:

```elixir
        proposals =
          rows(
            conn,
            """
            MATCH (q:Proposal)-[e:PROPOSES|RETIRES]->(:Record {id: $id})
            CALL (q) {
              OPTIONAL MATCH (q)-[:STATUS_CHANGE]->(s:StatusChange)
              RETURN s.status AS status ORDER BY s.at DESC LIMIT 1
            }
            RETURN q.id AS id, q.title AS title, type(e) AS rel, status
            ORDER BY toInteger(substring(q.id, 4))
            """,
            %{id: id}
          )
```

and put it under `:proposals`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 161 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/test/recs_service/reads_test.exs
git commit -F - <<'EOF'
Name in show the proposals a record belongs to

ADR-20261202-09ta: Hold each proposal as a node that links the
records it proposes and the accepted records it would retire. Which
proposal accepted a record, and an open one that would retire it, as
they are now.
EOF
```

### Task 26: A renumbered record is found by its old identifier

**Records:** `ADR-20261202-2ay3 §Consequences` (its old identifier stays findable).

**Files:** Modify `service/lib/recs_service/reads.ex`, `service/lib/recs_service/web.ex`, `service/lib/recs_service/schema.ex`; create `service/test/recs_service/former_id_test.exs`.

**Step 1: Write the failing tests**

```elixir
defmodule RecsService.FormerIdTest do
  use RecsService.RelateCase, async: false
  import Plug.Test

  alias RecsService.{Reads, Web}

  defp get(ctx, path) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  setup %{writer: w, conn: c} do
    _ = standing!(w, draft("UL", "?a", %{"title" => "Term"}))
    _ = standing!(w, draft("UL", "?b", %{"supersedes" => ["UL-1"]}))
    rows!(c, "MATCH (r:Record {id: 'UL-1'}) SET r.former_id = 'UL-20261015-jvrn'")
    :ok
  end

  test "show of an old identifier answers for the renumbered record, saying so", ctx do
    assert {200, %{"record" => %{"id" => "UL-1"}, "renumbered_from" => "UL-20261015-jvrn"}} = get(ctx, "/records/UL-20261015-jvrn")
  end

  test "lineage of an old identifier answers for the renumbered record", ctx do
    assert {200, %{"successors" => [%{"id" => "UL-2"}]}} = get(ctx, "/records/UL-20261015-jvrn/lineage")
  end

  test "search matches an old identifier", %{conn: c} do
    assert [%{"id" => "UL-1"} | _] = Reads.search(c, "UL-20261015-jvrn", all: true)
  end
end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:**

`Reads.resolve/2`:

```elixir
  def resolve(conn, id) do
    case rows(conn, "MATCH (r:Record) WHERE r.id = $id OR r.former_id = $id RETURN r.id AS id", %{id: id}) do
      [%{"id" => ^id}] -> {id, nil}
      [%{"id" => new}] -> {new, id}
      _ -> {id, nil}
    end
  end
```

In `RecsService.Web`, every `["records", id | _]` route first does `{id, former} = Reads.resolve(o.relate, id)`, and the show route adds `"renumbered_from" => former` when `former` is not nil. In `Reads.search/3`, prepend an exact hit:

```elixir
    former =
      rows(conn, """
      MATCH (r:Record {former_id: $q})
      #{status_of("r", "status")}
      RETURN r.id AS id, r.title AS title, r.kind AS kind, status, 1.0e9 AS score, null AS part
      """, params)
```

and add `former` to `records ++ parts`. In `RecsService.Schema` add `"CREATE RANGE INDEX record_former_id IF NOT EXISTS FOR (r:Record) ON (r.former_id)"`.

Citation line above `resolve/2`: `ADR-20261202-2ay3 §Consequences`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 164 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/lib/recs_service/web.ex service/lib/recs_service/schema.ex service/test/recs_service/former_id_test.exs
git commit -F - <<'EOF'
Find a renumbered record by its old identifier

ADR-20261202-2ay3: Migrate the records once. The old identifier stays
findable: every record read takes it and answers for the renumbered
record, show says so, and search matches it.
EOF
```

### Task 27: The web answers carry the new keys

**Records:** `ADR-20261202-3yct §Decision` (versions passed as strings).

**Files:** Modify `service/test/recs_service/web_test.exs`.

**Step 1: Write the tests** (append; they may pass at once, being the HTTP view of Tasks 23 and 25)

```elixir
  test "an agreement's answer carries what now needs attention", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "records" => [draft("UL", "?a")]})
    assert {200, %{"version" => _, "proposal" => ^p, "attention" => []}} = call(ctx, :post, "/changes", %{"op" => "agree", "proposal" => p})
  end

  test "an abandonment's answer names the records it abandoned", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "records" => [draft("UL", "?a")]})
    assert {200, %{"abandoned" => ["UL-1"]}} = call(ctx, :post, "/changes", %{"op" => "abandon", "proposal" => p})
  end

  test "a shown record names its proposals", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "records" => [draft("UL", "?a")]})
    assert {200, %{"proposals" => [%{"id" => ^p, "rel" => "PROPOSES"}]}} = call(ctx, :get, "/records/UL-1")
  end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 167 tests, 0 failures. Fix whatever key the JSON encoder drops (atom keys become strings through `Web.plain/1`).

**Step 3: Commit**

```bash
git add service/test/recs_service/web_test.exs
git commit -F - <<'EOF'
Check the web answers to agreeing, abandoning and showing

UC-20261202-kcn4: Agree to a proposal, step 6, over HTTP; the
abandoned records and a record's proposals likewise.
EOF
```

---

## Part 5 — recs-db

recs-db's tests use a fake HTTP function and need no service. Commands: `cd $W/recs_db && mix test`.

### Task 28: accept and abandon a proposal

**Records:** `UC-20261202-kcn4 §5, §6: Agree to a proposal`; `UC-20261202-n0rm §2: Abandon a proposal`; `ADR-20261202-0v53 §Consequences` (an agreement or an abandonment is the proposal's identifier); `rework.org` ("Any text an LLM produces for the user, recs-db output included, names a record by its title or record name").

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — replace "accept and abandon send one status change per identifier, in one record change" and "abandon sends one abandon operation per identifier" by:

```elixir
  test "accept sends the agreement of one proposal and prints its name and version" do
    answer = %{"version" => "2026-12-03T09:58:01.204117350Z", "proposal" => "TRF-14", "title" => "Define a quote", "attention" => []}
    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "agree", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote accepted at 2026-12-03T09:58:01.204117350Z\n"
  end

  test "accept prints what now needs attention, by record name" do
    answer = %{
      "version" => "V", "proposal" => "TRF-14", "title" => "Define a quote",
      "attention" => [%{"id" => "BR-3", "title" => "Old rule", "status" => "Superseded",
                        "records" => [%{"id" => "UC-2", "title" => "Agree", "rel" => "CITES", "part" => "5"}],
                        "proposals" => [%{"id" => "TRF-15", "title" => "Other"}]}]
    }

    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out =~ "Now needs attention:\n"
    assert out =~ "  BR-3: Old rule (Superseded)\n"
    assert out =~ "    UC-2: Agree, at 5, cites it\n"
    assert out =~ "    TRF-15: Other\n"
  end

  test "abandon sends the abandonment of one proposal and names each record abandoned" do
    answer = %{"version" => "V", "proposal" => "TRF-14", "title" => "Define a quote", "abandoned" => ["UL-36"]}
    {0, out} = CLI.run(["abandon", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "abandon", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote abandoned at V\nAbandoned: UL-36\n"
  end
```

**Step 2:** Run: `cd $W/recs_db && mix test` — Expected: FAIL.

**Step 3:** Replace the `[move | ids]` command with:

```elixir
  defp command([move, trf], f, http) when move in ~w(accept abandon) do
    op = if move == "accept", do: "agree", else: "abandon"
    said = if move == "accept", do: "accepted", else: "abandoned"

    send_op(http, %{"op" => op, "proposal" => trf}, f, false, fn a ->
      name(a["proposal"], a["title"]) <> " #{said} at #{a["version"]}\n" <> abandoned(a["abandoned"]) <> attention(a["attention"])
    end)
  end

  defp send_op(http, op, f, dry_run, render) do
    case http.(:post, "/changes", Map.put(op, "dry_run", dry_run)) do
      {:ok, 200, answer} when is_map_key(f, :json) -> {0, JSON.encode!(answer) <> "\n"}
      {:ok, 200, %{"dry_run" => true}} -> {0, "The change would be applied; nothing was written.\n"}
      {:ok, 200, answer} -> {0, render.(answer)}
      {:ok, 409, %{"refused" => refusals}} -> {1, refused(refusals)}
      {:ok, 400, %{"malformed" => problems}} -> {1, malformed(problems)}
      other -> failed(other)
    end
  end

  defp abandoned(nil), do: ""
  defp abandoned([]), do: ""
  defp abandoned(ids), do: "Abandoned: " <> Enum.join(ids, ", ") <> "\n"

  defp attention(nil), do: ""
  defp attention([]), do: ""

  defp attention(items) do
    "Now needs attention:\n" <>
      Enum.map_join(items, "", fn o ->
        "  " <> name(o["id"], o["title"]) <> " (#{o["status"]})\n" <>
          Enum.map_join(o["records"], "", fn r ->
            at = if r["part"], do: ", at #{r["part"]}", else: ""
            rel = if r["rel"] == "CITES", do: "cites", else: String.downcase(r["rel"])
            "    " <> name(r["id"], r["title"]) <> at <> ", #{rel} it\n"
          end) <>
          Enum.map_join(o["proposals"], "", &("    " <> name(&1["id"], &1["title"]) <> "\n"))
      end)
  end
```

Update `@usage`: `accept TRF-N | abandon TRF-N`.

**Step 4:** Run: `mix test` — Expected: 28 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Accept or abandon a proposal from recs-db

UC-20261202-kcn4: Agree to a proposal and UC-20261202-n0rm: Abandon a
proposal. recs-db sends the proposal's identifier and prints its
name, the version, the records abandoned and what now needs
attention.
EOF
```

### Task 29: retire is a proposal of one retirement

**Records:** `rework.org` ("`retire ID --reason SENTENCE` stays, making a proposal of that one retirement"); `BR-20261202-w20k §1, §2: A proposal has a title`; `ADR-20261202-0v53 §Consequences`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — replace "retire sends its reason" by:

```elixir
  test "retire proposes one retirement, with its reason, under its title" do
    answer = %{"version" => "V", "proposal" => "TRF-15", "title" => "Stop serving over HTTP", "ids" => %{}}
    {0, out} = CLI.run(["retire", "ADR-4", "--reason", "No longer holds.", "--title", "Stop serving over HTTP"], fake([{{:post, "/changes"}, {200, answer}}]))

    assert_received {:request, :post, "/changes",
                     %{"op" => "propose", "title" => "Stop serving over HTTP", "records" => [],
                       "retires" => [%{"id" => "ADR-4", "reason" => "No longer holds."}]}}

    assert out == "TRF-15: Stop serving over HTTP proposed at V\n"
  end

  test "retire under no title is refused before sending" do
    assert {2, out} = CLI.run(["retire", "ADR-4", "--reason", "No longer holds."], fake([]))
    assert out =~ "--title"
    refute_received {:request, _, _, _}
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:**

```elixir
  defp command(["retire", id], %{reason: reason, title: title} = f, http) do
    send_op(http, %{"op" => "propose", "title" => title, "records" => [], "retires" => [%{"id" => id, "reason" => reason}]}, f, false, &proposed/1)
  end

  defp command(["retire", _], _f, _http), do: {2, "retire needs --reason SENTENCE and --title TITLE\n"}

  defp proposed(a), do: name(a["proposal"], a["title"]) <> " proposed at #{a["version"]}\n"
```

Add `title: :string` to the `OptionParser` switches; `@usage`: `retire ID --reason SENTENCE --title TITLE`.

**Step 4:** Run: `mix test` — Expected: 29 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Retire a record by proposing its retirement

BR-20261202-w20k: A proposal has a title. recs-db retire sends a
proposal of one retirement, with its reason and title, and refuses to
send without a title.
EOF
```

### Task 30: proposals and proposal

**Records:** `UC-20261202-h0xd §1: Review a proposal`; `ADR-20261202-09ta §Consequences`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests**

```elixir
  test "proposals lists each open proposal by name, with what it proposes and retires" do
    rows = [%{"id" => "TRF-14", "title" => "Define a quote", "records" => 2, "retires" => 1}]
    {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, rows}}]))
    assert out == "TRF-14: Define a quote (proposes 2, retires 1)\n"
  end

  test "no open proposal is said so" do
    {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, []}}]))
    assert out == "No open proposals.\n"
  end

  test "proposal shows its status, its records and retirements by record name, with no text" do
    p = %{"id" => "TRF-14", "title" => "Define a quote", "status" => nil, "history" => [],
          "records" => [%{"id" => "UL-36", "title" => "Quote", "kind" => "UL", "status" => "Proposed"}],
          "retires" => [%{"id" => "ADR-4", "title" => "Serve over HTTP", "reason" => "Gone."}]}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Define a quote\nOpen\nProposes:\n  UL-36: Quote\nRetires:\n  ADR-4: Serve over HTTP, because Gone.\n"
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:**

```elixir
  defp command(["proposals"], f, http) do
    get(http, "/proposals", f, [], fn
      [] -> "No open proposals.\n"
      rows -> lines(rows, &(name(&1["id"], &1["title"]) <> " (proposes #{&1["records"]}, retires #{&1["retires"]})"))
    end)
  end

  defp command(["proposal", trf], f, http) when not is_map_key(f, :file),
    do: get(http, "/proposals/#{seg(trf)}", f, [], &proposal/1)

  defp proposal(p) do
    last = List.last(p["history"]) || %{}
    status = if p["status"], do: "#{p["status"]} at #{last["at"]}", else: "Open"

    [
      name(p["id"], p["title"]),
      status,
      if(p["records"] != [], do: ["Proposes:" | for(r <- p["records"], do: "  " <> name(r["id"], r["title"]) <> status_note(r["status"] |> then(&if(&1 == "Proposed", do: nil, else: &1))))], else: []),
      if(p["retires"] != [], do: ["Retires:" | for(r <- p["retires"], do: "  " <> name(r["id"], r["title"]) <> ", because " <> r["reason"])], else: [])
    ]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end
```

`@usage` gains `proposals` and `proposal TRF-N`.

**Step 4:** Run: `mix test` — Expected: 32 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
List the open proposals and show one by name

UC-20261202-h0xd: Review a proposal, step 1. Each record and
retirement by record name; no record text passes through the agent.
EOF
```

### Task 31: A renumbered record, and a read the service refuses

**Records:** `ADR-20261202-2ay3 §Consequences`; `ADR-20261202-09ta §Consequences`.

**Files:** Modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests**

```elixir
  test "show of an old identifier says the record was renumbered" do
    shown = Map.put(put_in(@term, ["record", "id"], "UL-30"), "renumbered_from", "UL-20261015-jvrn")
    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([]) |> always(200, shown))
    assert out =~ "UL-20261015-jvrn was renumbered UL-30.\nUL-30: Term\n"
  end

  test "a read the service refuses prints the service's reason" do
    {1, out} = CLI.run(["projection", "UL", "--proposed", "--as-of", "V"], fake([]) |> always(400, %{"error" => "proposals are read only as they are now"}))
    assert out == "proposals are read only as they are now\n"
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:** In `show/1`, prepend `"#{s["renumbered_from"]} was renumbered #{r["id"]}."` when `s["renumbered_from"]` is set; add `defp failed({:ok, 400, %{"error" => message}}), do: {1, message <> "\n"}` before the general clause; in `show/1` print each of `s["proposals"]` as `"Proposed by " | "Would be retired by "` and its name, with its status where it has one.

**Step 4:** Run: `mix test` — Expected: 34 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Say when a record was renumbered, and why a read was refused

ADR-20261202-2ay3: Migrate the records once; the old identifier
stays findable. A read of proposals as of a version is refused, as
ADR-20261202-09ta says, and recs-db prints the service's reason.
EOF
```

### Task 32: propose, supersede and check form from a proposal file (waits on Gate A)

**Records:** the I/O format spoke of Task 1 (cite it by its record name once it stands); `ADR-20261202-0v53 §Decision`; `ADR-20261202-00dr §Consequences`; `UC-20261202-gwsw §6: Create a proposal`.

**Files:** Create `recs_db/lib/recs_db/proposal_file.ex`; modify `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`; create `recs_db/test/fixtures/` files in the spoke's form.

`RecsDb.ProposalFile` has two functions, whose bodies follow the spoke:
- `read(path) :: {:ok, payload} | {:error, message}` — maps the file to the `propose` payload of Task 5.
- `write_pairs(path, ids) :: :ok | {:error, message}` — writes the handle-to-identifier pairs the service answered back into the file, as the spoke says.

**Step 1: Write the failing tests** — port "propose sends the records in a file as one record change", "supersede refuses a record that names nothing it supersedes, before sending", "check form sends the change as a dry run" and "a refused record change names each broken rule and what broke it" to a fixture in the spoke's form, asserting the payload of Task 5 is sent; add:

```elixir
  test "propose writes the identifiers drawn for each handle back into the file" do
    path = Path.join(System.tmp_dir!(), "proposal-#{System.unique_integer([:positive])}")
    File.cp!("test/fixtures/one-term-proposal", path)
    answer = %{"version" => "V", "proposal" => "TRF-14", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    {0, out} = CLI.run(["propose", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out == "TRF-14: Define a quote proposed at V\n"
    assert {:ok, %{"records" => [%{"id" => "UL-36"}]}} = RecsDb.ProposalFile.read(path)
  end
```

(the fixture name and the last assertion follow the spoke: what a file reads as once its pairs are written back).

**Step 2:** Run — Expected: FAIL.

**Step 3:** Write `RecsDb.ProposalFile` to the spoke; in `cli.ex`:

```elixir
  defp command([cmd, file], f, http) when cmd in ~w(propose supersede) do
    with {:ok, payload} <- RecsDb.ProposalFile.read(file),
         :ok <- names_what_it_supersedes(payload, cmd == "supersede") do
      case send_op(http, payload, f, false, &proposed/1) do
        {0, out} = done ->
          if is_map_key(f, :json), do: done, else: (pairs_back(file, http_answer(out)); done)
        other -> other
      end
    else
      {:error, message} -> {2, message <> "\n"}
    end
  end
```

Write it so that the answer's `ids` reach `RecsDb.ProposalFile.write_pairs/2` before printing (restructure `send_op/5` to return the decoded answer to a callback; the snippet above shows the order, not the final shape). `check form FILE` sends the same payload with `dry_run: true`. `names_what_it_supersedes/2` refuses, before sending, a record of a `supersede` file whose `supersedes` is empty, naming its handle.

**Step 4:** Run: `mix test` — Expected: 35 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/lib/recs_db/cli.ex recs_db/test
git commit -F - <<'EOF'
Propose from a proposal file and write the drawn identifiers back

ADR-20261202-0v53: Send each record change as its smallest unique
representation; the file's form is the I/O format spoke's. The
proposal's text passes from the file to the service without the
agent, and only the pairs come back into the file.
EOF
```

### Task 33: revise a proposal from a revision file (waits on Gate A)

**Records:** the I/O format spoke; `UC-20261202-htdx §4, §4c: Revise a proposal`; `ADR-20261202-0v53 §Consequences` (a revision sends only what it changes).

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing tests** — port "revise sends the records in a file as one record change of revisions" and "revise --dry-run sends the revision as a dry run" to `revise TRF-14 FILE`, asserting the `revise` payload of Task 5 (with `"proposal" => "TRF-14"`); the answer prints `TRF-14: TITLE revised at V` and `Abandoned: ...` for each record a revision removes.

**Step 2:** Run — Expected: FAIL.

**Step 3:** `RecsDb.ProposalFile.read_revision(path)` per the spoke; `command(["revise", trf, file], f, http)` sends it with `"proposal" => trf` and `--dry-run`, then writes the new pairs back.

**Step 4:** Run: `mix test` — Expected: 35 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Revise a proposal from a file of what changes

UC-20261202-htdx: Revise a proposal. recs-db sends only the records
replaced or added, the retirements added or reworded, and what is
removed, and names each record the revision abandoned.
EOF
```

### Task 34: Write the review file (waits on Gate A)

**Records:** the I/O format spoke; `UI-20261202-nw1z: The reply that shows a proposal` (the path of the file recs-db wrote with the proposal and each record's text); `UC-20261202-h0xd §3: Review a proposal`.

**Files:** Modify `recs_db/lib/recs_db/proposal_file.ex`, `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs`.

**Step 1: Write the failing test**

```elixir
  test "proposal --file writes the proposal with each record's text, and prints the path" do
    path = Path.join(System.tmp_dir!(), "review-#{System.unique_integer([:positive])}")
    p = %{"id" => "TRF-14", "title" => "Define a quote", "status" => nil, "history" => [],
          "records" => [%{"id" => "UL-36", "title" => "Quote", "kind" => "UL", "status" => "Proposed", "text" => "A price offered.", "parts" => [], "cites" => []}],
          "retires" => []}

    {0, out} = CLI.run(["proposal", "TRF-14", "--file", path], fake([{{:get, "/proposals/TRF-14?text=true"}, {200, p}}]))
    assert out == path <> "\n"
    assert File.read!(path) =~ "A price offered."
  end
```

(the last assertion grows to the spoke's form).

**Step 2:** Run — Expected: FAIL.

**Step 3:** `RecsDb.ProposalFile.write_review(path, proposal)` per the spoke; `command(["proposal", trf], %{file: path} = f, http)` reads `/proposals/TRF?text=true` and writes it. Add `file: :string` to the switches.

**Step 4:** Run: `mix test` — Expected: 36 tests, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/proposal_file.ex recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
Write a proposal to the review file the record keeper opens

UI-20261202-nw1z: The reply that shows a proposal gives the path of
the file recs-db wrote with the proposal and each record's text.
EOF
```

---

## Part 6 — The migration

`ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`. Measured on the standing store on 2026-12-02 (after the proposal-node change was accepted): 166 records (ADR 36, BC 3, BR 22, F 27, UC 18, UI 10, UL 41, UW 9); 83 groups proposed at one version each; one retirement written directly (`ADR-20261015-p3cx`, at 2026-11-28T21:08:24.606156560Z, with its reason); no `Proposal` or `Sequence` node; 32 standing terms, 6 linked to a bounded context (`Accepted` and `Abandoned` of the proposal context, `Proposal`, `Version`, `Record change`, `Agent`), 26 not; the clock at 2026-12-02T23:16:44.565801554Z; `check citations` 21 lines. So the migration writes 84 proposals, TRF-1 to TRF-84.

### Task 35: Plan the migration from the store's rows

**Records:** `ADR-20261202-2ay3 §Decision, §Consequences`; `ADR-20261202-tce7 §Decision`; `rework.org` (2026-12-02, Q16's placement: `Proposal` and `Invalidated sentence` in the proposal context; `Record change`, `Agent`, `Abandoned` (a record's) and `Recs files` in Record management).

**Files:** Create `service/lib/recs_service/migration.ex`, `service/test/recs_service/migration_plan_test.exs`.

**Step 1: Write the failing tests** (pure; no Relate)

```elixir
defmodule RecsService.MigrationPlanTest do
  use ExUnit.Case, async: true

  alias RecsService.Migration

  @rows %{
    records: [
      %{"id" => "UL-20261015-bbbb", "kind" => "UL"},
      %{"id" => "UL-20261015-aaaa", "kind" => "UL"},
      %{"id" => "ADR-20261015-cccc", "kind" => "ADR"},
      %{"id" => "BC-20261202-rngh", "kind" => "BC", "title" => "Record management"}
    ],
    statuses: [
      %{"id" => "UL-20261015-aaaa", "status" => "Proposed", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Proposed", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-aaaa", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Proposed", "at" => "2026-11-28T00:00:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Accepted", "at" => "2026-11-28T00:30:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Retired", "at" => "2026-11-28T03:00:00.000000000Z", "reason" => "Gone."},
      %{"id" => "BC-20261202-rngh", "status" => "Proposed", "at" => "2026-11-28T00:00:00.000000000Z", "reason" => nil},
      %{"id" => "BC-20261202-rngh", "status" => "Accepted", "at" => "2026-11-28T00:30:00.000000000Z", "reason" => nil}
    ],
    belongs: []
  }

  @grouping [%{"heading" => "Record management", "term" => "UL-20261015-aaaa"}, %{"heading" => "Record management", "term" => "UL-20261015-bbbb"}]
  @titles %{"2026-11-28T00:00:00.000000000Z" => "First", "2026-11-28T01:00:00.000000000Z" => "Two terms", "2026-11-28T03:00:00.000000000Z" => "Retire it"}

  test "records are numbered within each kind in the order of their old identifiers" do
    {:ok, plan} = Migration.plan(@rows, @grouping, @titles, %{})
    assert plan.numbers == %{"UL-20261015-aaaa" => "UL-1", "UL-20261015-bbbb" => "UL-2", "ADR-20261015-cccc" => "ADR-1", "BC-20261202-rngh" => "BC-1"}
  end

  test "each group proposed at one version and accepted whole is a proposal, numbered in the order of its versions; a direct retirement is one too" do
    {:ok, plan} = Migration.plan(@rows, @grouping, @titles, %{})

    assert [
             %{id: "TRF-1", title: "First", made_at: "2026-11-28T00:00:00.000000000Z", agreed_at: "2026-11-28T00:30:00.000000000Z", records: ["ADR-1", "BC-1"], retires: []},
             %{id: "TRF-2", title: "Two terms", records: ["UL-1", "UL-2"]},
             %{id: "TRF-3", title: "Retire it", made_at: "2026-11-28T03:00:00.000000000Z", agreed_at: "2026-11-28T03:00:00.000000000Z", records: [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}]}
           ] = plan.proposals
  end

  test "a group not accepted whole at one version stops the plan" do
    statuses = Enum.map(@rows.statuses, fn
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted"} = s -> %{s | "at" => "2026-11-28T02:30:00.000000000Z"}
      s -> s
    end)

    assert {:stop, [%{problem: :not_accepted_whole, at: "2026-11-28T01:00:00.000000000Z"}]} =
             Migration.plan(%{@rows | statuses: statuses}, @grouping, @titles, %{})
  end

  test "a proposal with no agreed title stops the plan" do
    assert {:stop, [%{problem: :no_title, at: "2026-11-28T03:00:00.000000000Z"}]} =
             Migration.plan(@rows, @grouping, Map.delete(@titles, "2026-11-28T03:00:00.000000000Z"), %{})
  end

  test "each standing term with no bounded context is linked, from the grouping or as placed; sequences end at each kind's count" do
    {:ok, plan} = Migration.plan(@rows, [hd(@grouping)], @titles, %{"UL-20261015-bbbb" => "Record management"})
    assert plan.links == [%{"term" => "UL-1", "bc" => "BC-1"}, %{"term" => "UL-2", "bc" => "BC-1"}]
    assert plan.sequences == %{"ADR" => 1, "BC" => 1, "UL" => 2, "TRF" => 3}
  end

  test "repointing replaces each mapped old identifier and leaves any other" do
    assert "UL-1 and BR-20261202-zz9q" == Migration.repoint("UL-20261015-aaaa and BR-20261202-zz9q", %{"UL-20261015-aaaa" => "UL-1"})
  end
end
```

**Step 2:** Run: `RECS_RELATE_BIN=$RB mix test test/recs_service/migration_plan_test.exs` — Expected: FAIL.

**Step 3: Write the implementation**

```elixir
defmodule RecsService.Migration do
  @dated ~r/\b[A-Z]+-\d{8}-[0-9a-z]{4}\b/

  @placed %{
    "UL-20261128-yyb8" => "Proposal context",
    "UL-20261128-h0vf" => "Record management",
    "UL-20261128-x9mt" => "Record management"
  }

  def placed, do: @placed

  def repoint(text, numbers) when is_binary(text),
    do: Regex.replace(@dated, text, fn old -> Map.get(numbers, old, old) end)

  def repoint(list, numbers) when is_list(list), do: Enum.map(list, &repoint(&1, numbers))
  def repoint(other, _numbers), do: other

  def plan(rows, grouping, titles, placed) do
    numbers = numbers(rows.records)
    by_record = Enum.group_by(rows.statuses, & &1["id"])
    latest = Map.new(by_record, fn {id, ss} -> {id, List.last(Enum.sort_by(ss, & &1["at"]))["status"]} end)

    {groups, group_problems} = groups(rows.statuses, by_record)
    retirements = for s <- rows.statuses, s["status"] == "Retired", do: s

    entries =
      Enum.map(groups, fn {made, agreed, ids} -> %{made_at: made, agreed_at: agreed, records: Enum.sort(Enum.map(ids, &numbers[&1])), retires: []} end) ++
        Enum.map(retirements, fn s -> %{made_at: s["at"], agreed_at: s["at"], records: [], retires: [%{"id" => numbers[s["id"]], "reason" => s["reason"]}]} end)

    proposals =
      entries
      |> Enum.sort_by(& &1.made_at)
      |> Enum.with_index(1)
      |> Enum.map(fn {e, n} -> Map.merge(e, %{id: "TRF-#{n}", title: titles[e.made_at]}) end)

    title_problems = for p <- proposals, p.title in [nil, ""], do: %{problem: :no_title, at: p.made_at}

    {links, link_problems} = links(rows, grouping, Map.merge(@placed, placed), numbers, latest)

    sequences =
      rows.records
      |> Enum.frequencies_by(& &1["kind"])
      |> Map.put("TRF", length(proposals))

    case group_problems ++ title_problems ++ link_problems do
      [] -> {:ok, %{numbers: numbers, proposals: proposals, links: links, sequences: sequences}}
      problems -> {:stop, problems}
    end
  end

  defp numbers(records) do
    records
    |> Enum.group_by(& &1["kind"])
    |> Enum.flat_map(fn {kind, rs} ->
      rs |> Enum.map(& &1["id"]) |> Enum.sort() |> Enum.with_index(1) |> Enum.map(fn {old, n} -> {old, "#{kind}-#{n}"} end)
    end)
    |> Map.new()
  end

  defp groups(statuses, by_record) do
    statuses
    |> Enum.filter(&(&1["status"] == "Proposed"))
    |> Enum.group_by(& &1["at"], & &1["id"])
    |> Enum.map(fn {made, ids} ->
      agreed = ids |> Enum.map(fn id -> Enum.find(by_record[id], &(&1["status"] == "Accepted")) end) |> Enum.map(&(&1 && &1["at"])) |> Enum.uniq()

      case agreed do
        [at] when is_binary(at) -> {:ok, {made, at, ids}}
        _ -> {:error, %{problem: :not_accepted_whole, at: made}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, g}, {gs, ps} -> {[g | gs], ps}
      {:error, p}, {gs, ps} -> {gs, [p | ps]}
    end)
  end

  defp links(rows, grouping, placed, numbers, latest) do
    linked = MapSet.new(rows.belongs, & &1["term"])
    bc_by_title = for r <- rows.records, r["kind"] == "BC", latest[r["id"]] == "Accepted", into: %{}, do: {r["title"], r["id"]}
    heading = Map.new(grouping, &{&1["term"], &1["heading"]}) |> Map.merge(placed)

    rows.records
    |> Enum.filter(&(&1["kind"] == "UL" and latest[&1["id"]] == "Accepted" and &1["id"] not in linked))
    |> Enum.sort_by(& &1["id"])
    |> Enum.map(fn t ->
      case bc_by_title[heading[t["id"]]] do
        nil -> {:error, %{problem: :no_bounded_context, term: t["id"]}}
        bc -> {:ok, %{"term" => numbers[t["id"]], "bc" => numbers[bc]}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, l}, {ls, ps} -> {ls ++ [l], ps}
      {:error, p}, {ls, ps} -> {ls, ps ++ [p]}
    end)
  end
end
```

(The test's records carry `"title"` only where a bounded context needs one; `read/1` in Task 36 gives every record its title.) Citation lines: `ADR-20261202-2ay3 §Decision` above `plan/4`; `ADR-20261202-2ay3 §Consequences` above `numbers/1`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 173 tests, 0 failures (167 + 6).

**Step 5: Commit**

```bash
git add service/lib/recs_service/migration.ex service/test/recs_service/migration_plan_test.exs
git commit -F - <<'EOF'
Plan the migration from the store's records and statuses

ADR-20261202-2ay3: Migrate the records once. Records numbered within
each kind in the order of their old identifiers; each past proposal
and the direct retirement numbered TRF in the order of their
versions; each standing term linked as docs/ grouped it or as the
record keeper placed it.
EOF
```

### Task 36: Write the migration in one transaction

**Records:** `ADR-20261202-2ay3 §Decision, §Consequences` (in place; versions outside the clock node; no status change of a record written; the clock node stays where it was; the old identifier kept).

**Files:** Modify `service/lib/recs_service/migration.ex`; create `service/test/recs_service/migration_run_test.exs`.

**Step 1: Write the failing tests** — seed a dated store with raw Cypher (the writer refuses dated identifiers now):

```elixir
defmodule RecsService.MigrationRunTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Migration, Reads}

  defp seed!(c) do
    rows!(c, """
    CREATE (bc:Record:BC {id: 'BC-20261202-rngh', kind: 'BC', title: 'Record management', text: 'The bounded context of record changes.', recorded_at: datetime('2026-11-28T00:00:00.000000000Z')})
    CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T00:00:00.000000000Z')})
    CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T00:30:00.000000000Z')})
    CREATE (t:Record:UL {id: 'UL-20261015-aaaa', kind: 'UL', title: 'Term', text: 'A word.', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    CREATE (a:Record:ADR {id: 'ADR-20261015-cccc', kind: 'ADR', title: 'Old', text: 'Uses UL-20261015-aaaa, not BR-20261202-zz9q.', used_by: 'UL-20261015-aaaa §1', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime('2026-11-28T03:00:00.000000000Z'), reason: 'Gone.'})
    CREATE (a)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: 'Context', text: 'See UL-20261015-aaaa.', order: 0})
    CREATE (a)-[:USES {sections: []}]->(t)
    """)
  end

  @titles %{"2026-11-28T00:00:00.000000000Z" => "Name Record management", "2026-11-28T01:00:00.000000000Z" => "Define a term", "2026-11-28T03:00:00.000000000Z" => "Retire the old decision"}
  @grouping [%{"heading" => "Record management", "term" => "UL-20261015-aaaa"}]

  defp migrate!(c) do
    rows = Migration.read(c)
    {:ok, plan} = Migration.plan(rows, @grouping, @titles, %{})
    Migration.run(c, plan)
  end

  test "every record is renumbered in place, its old identifier kept, its text, parts and fields repointed", %{conn: c} do
    seed!(c)
    assert {:ok, _counts} = migrate!(c)
    assert {:ok, %{record: r, parts: [p]}} = Reads.show(c, "ADR-1")
    assert r["former_id"] == "ADR-20261015-cccc"
    assert r["text"] == "Uses UL-1, not BR-20261202-zz9q."
    assert r["used_by"] == "UL-1 §1"
    assert p["text"] == "See UL-1."
  end

  test "each past proposal is a node at its own versions, outside the clock", %{conn: c} do
    seed!(c)
    [%{"last" => clock}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
    {:ok, _} = migrate!(c)
    assert {:ok, %{"title" => "Define a term", "status" => "Accepted", "recorded_at" => "2026-11-28T01:00:00.000000000Z", "records" => [%{"id" => "ADR-1"}, %{"id" => "UL-1"}]}} = Reads.proposal(c, "TRF-2")
    assert {:ok, %{"retires" => [%{"id" => "ADR-1", "reason" => "Gone."}], "history" => [%{"at" => "2026-11-28T03:00:00.000000000Z"}]}} = Reads.proposal(c, "TRF-3")
    assert [%{"last" => ^clock}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
  end

  test "every standing term belongs to its bounded context, and the sequences go on from the last number", %{conn: c, writer: w} do
    seed!(c)
    {:ok, _} = migrate!(c)
    assert [%{"bc" => "BC-1"}] = rows!(c, "MATCH (:Record {id: 'UL-1'})-[:BELONGS_TO]->(b) RETURN b.id AS bc")
    assert {:ok, %{proposal: "TRF-4", ids: %{"?n" => "UL-2"}}} = propose(w, draft("UL", "?n", %{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}))
  end

  test "a store that already has a proposal or a sequence is not migrated again", %{conn: c} do
    seed!(c)
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{})
    {:ok, _} = Migration.run(c, plan)
    assert {:stop, :already_migrated} = Migration.run(c, plan)
  end
end
```

(`run/2` refuses before it writes anything, whatever plan it is given.)

**Step 2:** Run the file — Expected: FAIL.

**Step 3: Write the implementation** (in `RecsService.Migration`)

```elixir
  alias RecsService.{Relate, Stamp}

  def read(conn) do
    q = fn cypher -> {:ok, rows} = Relate.query(conn, cypher); rows end

    %{
      records: q.("MATCH (r:Record) RETURN r.id AS id, r.kind AS kind, r.title AS title ORDER BY id"),
      statuses:
        q.("MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) RETURN r.id AS id, s.status AS status, toString(s.at) AS at, s.reason AS reason ORDER BY s.at")
        |> Enum.map(&Map.update!(&1, "at", fn at -> Stamp.nine(at) end)),
      belongs: q.("MATCH (t:Record)-[:BELONGS_TO]->(b:Record) RETURN t.id AS term, b.id AS bc")
    }
  end

  def run(conn, plan) do
    Relate.transaction(conn, fn tx ->
      [%{"n" => n}] = Relate.query!(tx, "MATCH (x) WHERE x:Proposal OR x:Sequence RETURN count(x) AS n")
      if n > 0, do: Relate.rollback(tx, :already_migrated)

      [%{"last" => clock}] = Relate.query!(tx, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last")
      pairs = Enum.map(plan.numbers, fn {old, new} -> %{"old" => old, "new" => new} end)

      Relate.query!(tx, "UNWIND $pairs AS x MATCH (r:Record {id: x.old}) SET r.id = x.new, r.former_id = x.old", %{pairs: pairs})
      repoint_records(tx, plan.numbers)
      repoint_parts(tx, plan.numbers)
      repoint_reasons(tx, plan.numbers)

      Relate.query!(tx, """
      UNWIND $ps AS p
      CREATE (n:Proposal {id: p.id, title: p.title, recorded_at: datetime(p.made_at)})
      CREATE (n)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime(p.agreed_at)})
      """, %{ps: Enum.map(plan.proposals, &Map.take(&1, [:id, :title, :made_at, :agreed_at]))})

      Relate.query!(tx, """
      UNWIND $ps AS p
      UNWIND p.records AS rid
      MATCH (n:Proposal {id: p.id}), (r:Record {id: rid})
      CREATE (n)-[:PROPOSES]->(r)
      """, %{ps: Enum.map(plan.proposals, &Map.take(&1, [:id, :records]))})

      Relate.query!(tx, """
      UNWIND $ps AS p
      UNWIND p.retires AS x
      MATCH (n:Proposal {id: p.id}), (r:Record {id: x.id})
      CREATE (n)-[:RETIRES {reason: x.reason}]->(r)
      """, %{ps: Enum.map(plan.proposals, &Map.take(&1, [:id, :retires]))})

      Relate.query!(tx, """
      UNWIND $links AS l
      MATCH (t:Record {id: l.term}), (b:Record {id: l.bc})
      CREATE (t)-[:BELONGS_TO {sections: []}]->(b)
      """, %{links: plan.links})

      Relate.query!(tx, "UNWIND $s AS s CREATE (:Sequence {prefix: s.prefix, last: s.last})",
        %{s: Enum.map(plan.sequences, fn {k, v} -> %{"prefix" => k, "last" => v} end)})

      case problems_after(tx, plan, clock) do
        [] -> counts(tx)
        problems -> Relate.rollback(tx, {:after, problems})
      end
    end)
    |> case do
      {:ok, counts} -> {:ok, counts}
      {:error, :already_migrated} -> {:stop, :already_migrated}
      {:error, other} -> {:stop, other}
    end
  end
```

`repoint_records/2` reads every record's properties (`MATCH (r:Record) RETURN r.id AS id, properties(r) AS props`), computes `repoint/2` over every string or list-of-strings property except `id` and `former_id`, and writes back only the changed ones with `MATCH (r:Record {id: $id}) SET r += $changed`. `repoint_parts/2` does the same for each part (`MATCH (r:Record)-[:HAS_PART]->(p:Part) RETURN r.id AS id, p.kind AS kind, p.key AS key, p.order AS ord, p.text AS text`, written back by `MATCH (:Record {id: $id})-[:HAS_PART]->(p:Part {kind: $kind, key: $key, order: $ord}) SET p.text = $text`). `repoint_reasons/2` does it for each status change reason (`MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.reason IS NOT NULL RETURN r.id AS id, toString(s.at) AS at, s.reason AS reason`, written back by `MATCH (:Record {id: $id})-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.at = datetime($at) SET s.reason = $reason`, matching on the new identifier, since the renumbering runs first).

`problems_after/3` returns a problem for each of:
- a record whose `id` still matches the dated form;
- a record with no incoming `PROPOSES`, or more than one;
- a standing term with no `BELONGS_TO`, or more than one;
- a record or part text still holding an old identifier the plan maps;
- the clock's `last` other than before.

`counts/1` returns the counts Task 39 checks: records by kind, proposals, `PROPOSES`, `RETIRES`, `BELONGS_TO`, sequences.

Citation lines: `ADR-20261202-2ay3 §Decision` above `run/2`; `ADR-20261202-2ay3 §Consequences` above `problems_after/3`.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 177 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/migration.ex service/test/recs_service/migration_run_test.exs
git commit -F - <<'EOF'
Write the migration in one transaction, checked before it commits

ADR-20261202-2ay3: Migrate the records once: renumber each record in
place, and write a node for each past proposal at its own versions.
The clock node stays where it was, no record's status changes, every
standing term is linked, and a store already migrated is refused.
EOF
```

### Task 37: mix recs.migrate, the pairs file and the candidate titles

**Records:** `ADR-20261202-2ay3 §Consequences` (the pairs of old and new identifiers are written to a file, so that a sweep outside the records reads them without the service).

**Files:** Create `service/lib/mix/tasks/recs.migrate.ex`, `service/test/mix/tasks/recs.migrate_test.exs`.

The task:

```
mix recs.migrate --store PATH --docs DOCS_DIR --draft-titles OUT
mix recs.migrate --store PATH --docs DOCS_DIR --titles TITLES --pairs OUT
```

- It starts its own `relate serve` on `--store` (as the removed `recs.load_org` did: `RecsService.RelateProcess.start_link`, a free port, `RecsService.Relate` and `RecsService.Schema.ensure`). A store a running service holds refuses it with `storage locked`; the task names that and stops.
- It refuses a store inside the repository, and a store that does not exist.
- The grouping is read from `DOCS_DIR/ubiquitous-language.org`: each `* HEADING` line, then each `- UL-… ::` line under it gives `%{"heading" => HEADING, "term" => ID}`.
- `--draft-titles OUT` writes a TSV, one line per proposal the plan finds, `version<TAB>candidate title<TAB>record names`: the candidate is the record's title for a group of one record, `Retire ` and the record's title for a retirement, and empty for a group of several; it writes nothing to the store. (It plans with an empty titles map and reports `:no_title` problems as the lines to fill, not as a stop.)
- `--titles TITLES` reads that TSV back (first two columns); `--pairs OUT` writes `old<TAB>new`, one pair to a line, sorted by old, after the migration commits. The pairs file is written only on success.
- It prints the counts `Migration.run/2` returns.

**Step 1: Write the failing tests** — `recs.migrate_test.exs`: a store inside the repository is refused; `--draft-titles` on a seeded throwaway store (Task 36's seed, written through a `relate serve` the test starts and stops) writes three lines (the bounded context's proposal, the two-record proposal with an empty candidate, the retirement) and leaves the store with no `Proposal`; `--titles` and `--pairs` migrate it and write three pairs (the seed's bounded context, term and decision).

**Step 2:** Run — Expected: FAIL.

**Step 3:** Write the task as above.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 180 tests, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/mix/tasks/recs.migrate.ex service/test/mix/tasks/recs.migrate_test.exs
git commit -F - <<'EOF'
Run the migration from mix, with its titles and its pairs file

ADR-20261202-2ay3: Migrate the records once. The task drafts
candidate titles for the record keeper, migrates a stopped store
once, and writes the pairs of old and new identifiers for the sweeps
outside the records.
EOF
```

### Task 38: Bring the candidate titles to the record keeper (foreman; opens Gate C)

**Records:** `BR-20261202-w20k: A proposal has a title`; `ADR-20261202-2ay3 §Consequences`.

**Step 1:** Clone the standing store to the scratchpad (cloning while the service writes holds one committed state: knowledge base, `relate-clone-taken-while-relate-serve-writes-holds-one-committed-state.org`):

```bash
S=/tmp/claude-1000/<scratchpad>/migration-titles
mkdir -p $S
/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate clone /home/stag/.local/share/recs/store $S/store
cd $W/service && RECS_RELATE_BIN=$RB mix recs.migrate --store $S/store --docs ../docs --draft-titles $S/proposal-titles.tsv
wc -l $S/proposal-titles.tsv
```

Expected: 84 lines.

**Step 2:** Copy it to `$W/rework-material/migration/proposal-titles.tsv`. Bring it to the record keeper: each of the 84 proposals by version and record names, its candidate title marked "(candidate)", the multi-record ones blank for them to name. They agree each title or give their own.

**Step 3:** Commit the agreed file alone:

```bash
git add rework-material/migration/proposal-titles.tsv
git commit -F - <<'EOF'
Record the titles of the 84 past proposals, as agreed

BR-20261202-w20k: A proposal has a title. The migration writes each
past proposal under the title the record keeper agreed.
EOF
```

### Task 39: Dry run on a throwaway clone (foreman shows the result; opens Gate D)

**Records:** `ADR-20261202-2ay3`.

**Step 1:** A fresh clone, then the migration:

```bash
S=/tmp/claude-1000/<scratchpad>/migration-dry-run
rm -rf $S && mkdir -p $S
/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate clone /home/stag/.local/share/recs/store $S/store
cd $W/service && RECS_RELATE_BIN=$RB mix recs.migrate --store $S/store --docs ../docs --titles ../rework-material/migration/proposal-titles.tsv --pairs $S/renumbering.tsv
```

Expected counts: records ADR 36, BC 3, BR 22, F 27, UC 18, UI 10, UL 41, UW 9 (166); proposals 84; `PROPOSES` 166; `RETIRES` 1; `BELONGS_TO` 32; sequences ADR 36, BC 3, BR 22, F 27, UC 18, UI 10, UL 41, UW 9, TRF 84. `wc -l $S/renumbering.tsv` gives 166.

**Step 2:** Serve the clone on the new code, and read it:

```bash
cd $W/service && RECS_RELATE_BIN=$RB RECS_STORE=$S/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 nohup mix run --no-halt </dev/null >$S/service.log 2>&1 &
echo $! > $S/service.pid
# wait about 20 seconds
cd $W/recs_db && mix escript.build
R="env RECS_SERVICE=http://127.0.0.1:4797 ./recs-db"
$R projection ADR | head -3          # ADR-1 … in the order the dated identifiers had
$R show ADR-20261202-00dr | head -2  # "ADR-20261202-00dr was renumbered ADR-…", then the record
$R lineage ADR-20261026-77gd         # superseded by the renumbered 00dr
$R proposals                          # No open proposals.
$R proposal TRF-84                    # the proposal-node change: Accepted at 2026-12-02T23:16:44.565801554Z, 45 records
$R check citations | wc -l            # 21, as before the migration
$R read "MATCH (r:Record) WHERE r.text =~ '(?s).*[A-Z]+-2026[0-9]{4}-[0-9a-z]{4}.*' RETURN r.id AS id, r.title AS t"
```

The last read lists only records whose text holds a dated identifier the plan does not map (the fictitious ones the proposal-node draft keeps: `BR-20261202-zz9q`, `BR-20261203-k7qd`, `ADR-20261203-m3vt`, `UI-20261203-r7tw`); check each hit is one of those. The `check citations` lines name the same citations as before with the new identifiers (compare through the pairs file).

**Step 3:** Stop the service by its pid and its `relate serve` (it outlives a killed service: `rework-material/parked/`): `kill $(cat $S/service.pid)`; `pgrep -af "relate serve --database $S/store"` and kill that pid. Nothing is left running on the clone.

**Step 4:** The foreman shows the record keeper the counts, the reads and the pairs file, and asks for the go (Gate D). Nothing is committed in this task.

### Task 40: Back up the store, then migrate it (foreman; waits on Gates C and D)

**Records:** `ADR-20261202-2ay3`.

**Step 1:** Stop the standing service (port 4790) by its pid, and its `relate serve` on `/home/stag/.local/share/recs/store`:

```bash
pgrep -af "mix run --no-halt"; pgrep -af "relate serve --database /home/stag/.local/share/recs/store"
kill <mix run pid>; kill <relate serve pid>
```

**Step 2:** Back up the store, and check the backup opens and reads as the store did:

```bash
B=/home/stag/.local/share/recs/store-before-migration-20261202
/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate clone /home/stag/.local/share/recs/store $B
```

Serve `$B` on port 4798 from the main tree's `service/`, which still holds the code from before this plan — `cd /home/stag/src/workbench/recs-files-relatedb/service && RECS_RELATE_BIN=$RB RECS_STORE=$B RECS_PORT=4798 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17698 nohup mix run --no-halt ...` — and check `curl -s 127.0.0.1:4798/projections/ADR` lists 26 records and `curl -s 127.0.0.1:4798/checks/citations` 21 rows. Stop it by its pid and its `relate serve`.

**Step 3:** Migrate the store:

```bash
cd $W/service && RECS_RELATE_BIN=$RB mix recs.migrate --store /home/stag/.local/share/recs/store --docs ../docs --titles ../rework-material/migration/proposal-titles.tsv --pairs ../rework-material/renumbering.tsv
```

Expected: the counts of Task 39.

**Step 4:** Merge the branch (`recs-finishing-a-development-branch`), restart the service from the main tree's `service/` on the merged code, rebuild `recs_db/recs-db`, and repeat Task 39's reads against port 4790.

**Step 5:** Commit the pairs file alone:

```bash
git add rework-material/renumbering.tsv
git commit -F - <<'EOF'
Record the pairs of old and new identifiers of the migration

ADR-20261202-2ay3: Migrate the records once. The pairs are for the
sweeps of old identifiers outside the records, at the record
keeper's direction.
EOF
```

---

## Part 7 — After the migration

### Task 41: Refuse a term with no bounded context (waits on Gate B, Questions 1 and 2)

**Records:** the business rule of Task 2 (cite it by its record name once it stands); `ADR-20261202-tce7 §Decision`; `rework.org` (2026-12-02: "A term that belongs to no bounded context is refused"; switched on once the migration has linked every standing term, which Task 40 did).

**Files:**
- Create: `service/priv/rules/<snake case of the business rule's title>.cypher`
- Create: its test under `service/test/rules/`
- Modify: `service/test/rules/a_term_belongs_to_one_bounded_context_test.exs` ("takes a term with no bounded context" becomes its refusal)
- Modify: every test that proposes a `UL` draft with no `BELONGS_TO`, as the answers to Questions 1 and 2 shape the fixture (a bounded context proposed in the same proposal, or Core domain present).

**Step 1: Write the failing tests**

```elixir
  test "refuses a term proposed with no bounded context", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: [%{"record" => "UL-1"}]}]} = propose(w, draft("UL", "?quote"))
  end

  test "refuses a term revised to belong to no bounded context", %{writer: w} do
    {:ok, _} = propose(w, [draft("BC", "?bc"), draft("UL", "?quote", %{"cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]})])
    assert @rule in broken_rules(revise(w, "TRF-1", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "A price."}]}))
  end
```

**Step 2:** Run — Expected: FAIL.

**Step 3:** The rule, over the terms written at the version:

```cypher
MATCH (t:Record:UL)
WHERE t.recorded_at = datetime($version)
OPTIONAL MATCH (t)-[b:BELONGS_TO]->(:Record)
WITH t, count(b) AS n WHERE n = 0
RETURN t.id AS record
ORDER BY record
```

If Question 2 is answered (a), the default placement is written by the service before the rules run, and the rule fires only where no Core domain stands; the test of the refusal then runs on a store with no Core domain.

**Step 4:** Run: `RECS_RELATE_BIN=$RB mix test` — Expected: 182 tests, 0 failures (180 + 2).

**Step 5: Commit** with a message citing the business rule's record name and `ADR-20261202-tce7`.

### Task 42: Core domain (waits on Gate B, Questions 1 and 2)

**Records:** the business rule of Task 2; the answers to Questions 1 and 2.

Planned once they are answered: under Question 1 (a), `RecsService.Schema.ensure/1` writes Core domain into an empty store, with its test on a fresh store; under (b), the setting-up of the recs files proposes it, and this task is the skills' (not this plan's). Under Question 2 (a), `RecsService.Proposals.write/3` links each `UL` record that carries no `BELONGS_TO` to the standing Core domain before the rules run; under (b), nothing in the service changes and the agent writes the edge.

---

## Verification before completion

Before saying this plan is done (`recs-verification-before-completion`):

```bash
cd $W/service && RECS_RELATE_BIN=$RB mix test     # 180 (182 with Task 41), 0 failures
cd $W/recs_db && mix test                          # 36, 0 failures
cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db check citations | wc -l   # 21 after Task 40
./recs-db proposals                                # No open proposals.
```
