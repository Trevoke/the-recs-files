# recs-db since: Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-executing-plans (or recs-subagent-driven-development) to implement this plan task-by-task, with recs-test-driven-development for each task.

**Goal:** `recs-db since VERSION [--as-of VERSION]` gives the reply `UI-109: The reply that names each record standing at one version and not the other` gives, for `UC-209 §3: Bring the reification up to the standing records`.

**Architecture:** One epic, two user stories in the order `BR-234: Work no end user sees comes before the work the end user sees that rests on it` gives: first the service's read (`RecsService.Reads.since/3` and the route `GET /since?since=V[&as_of=W]` in `RecsService.Web`), then recs-db's command and reply (`RecsDb.CLI`). The service takes the later version from the clock node where none is given, gives both versions in one spelling and compares them as datetimes in Cypher; recs-db only writes the reply.

**Tech Stack:** Elixir 1.19, ExUnit; the records service (`service/`, Boltx to `relate serve`); recs-db, an escript (`recs_db/`).

Source: TRF-200 (accepted 2026-12-12T03:47:52.695830245Z) and `rework.org`, "On the recs-db read of the change since a version" (record keeper, 2026-12-12). Code read on branch `congruence` at aa3d013. The diff query of Task 1 was tried read-only against the live store through `POST /read` and gave sixteen records between 2026-12-11T22:30:10.735039770Z and 2026-12-12T03:47:52.695830245Z.

Records, read with `cd recs_db && ./recs-db show ID` before the task that cites them: `UI-109`, `UC-209`, `ADR-197`, `ADR-151`, `ADR-157`, `IO-147`, `IO-171`, `SG-31`, `UI-90` (the nearest reply), `BR-237`, `BR-238`, `BR-239`, `BR-241`.

Rules every task keeps:

- Tests never touch `records/store` nor the service on 127.0.0.1:4790. The service tests use `RecsService.RelateCase` (`service/test/support/relate_case.ex`), which starts its own `relate serve` on a free port over a store in a temporary directory; the recs-db tests use the fake HTTP functions `fake/1` and `always/3` in `recs_db/test/recs_db/cli_test.exs` (`BR-239: A test uses the tests' own fixtures and setup before adding its own`).
- No implementer stops, restarts or writes to the service on 4790. Task 6's last step, which needs the service restarted on the new code, is the foreman's.
- A comment in code or a test is one citation per line and nothing else (AGENTS.md, "How to work on the reification"); each task names the citations its code carries.
- No existing test is removed or made to assert less (`BR-238: A test is removed or loosened only where a record it cites was withdrawn`).
- A task is reported done only on tests run after its last change, with their output (`BR-241: Work is reported done only on checks run after its last change`).

Not in this plan: a version that is not a time (`datetime('nonsense')` fails in Relate, so the service answers 500 today for any read's `--as-of`); no UI record gives what recs-db shows then, so no test of it is written (`BR-237: No failing test of what the system shows without the UI record it asserts`). It is raised with the record keeper.

---

## User story 1: the service names each record standing at one version and not the other

### Task 1: `Reads.since/3` gives the later version and each record standing at one version and not the other

**Records:** `UC-209 §3: Bring the reification up to the standing records`; `UI-109: The reply that names each record standing at one version and not the other` (which records, in identifier order, whether each stands at the later version; the latest version where none is given); `ADR-197 §Consequences: Write each record change under a version of its own` (the version of the latest change is the version of the records; the records at a version are those recorded at it or before); `ADR-157 §Decision: Take each record change's version from Relate's clock` (the clock node holds the last version); `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` (one spelling for every version the service returns; compared as datetimes in Cypher).

**Files:**
- Modify: `service/lib/recs_service/reads.ex` (`status_of/2` at lines 9-19; add `since/3` after `projection/3`, line 276)
- Test: `service/test/recs_service/reads_test.exs`

**Step 1: Write the failing tests**

Add to `RecsService.ReadsTest`, after the projection tests. The setup's `seed_bounded_context/1` already makes BC-99 standing at `stamp(1)`, before every version below, so it stands at both and must not be named.

```elixir
  defp since_seed(w) do
    {:ok, %{proposal: first}} = propose(w, draft("F", "?old", %{"title" => "Older"}))
    {:ok, %{version: v1}} = agree(w, first)
    {:ok, %{proposal: second}} = propose(w, draft("F", "?new", %{"title" => "Newer", "supersedes" => [@old]}))
    {:ok, %{version: v2}} = agree(w, second)
    {:ok, %{version: v3}} = propose(w, draft("F", "?later", %{"title" => "Not yet"}))
    {v1, v2, v3}
  end

  # UI-109: The reply that names each record standing at one version and not the other
  # ADR-197 §Consequences: Write each record change under a version of its own
  test "since names each record standing at one version and not the other, against the latest version", %{writer: w, conn: c} do
    {v1, _v2, v3} = since_seed(w)

    assert {:ok,
            %{
              version: ^v3,
              since: ^v1,
              records: [
                %{"id" => @old, "title" => "Older", "stands" => false},
                %{"id" => @new, "title" => "Newer", "stands" => true}
              ]
            }} = Reads.since(c, v1)
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since against a later version given names the records as they stood at it", %{writer: w, conn: c} do
    {v1, v2, _v3} = since_seed(w)

    assert {:ok, %{version: ^v2, records: [%{"id" => @old, "stands" => false}, %{"id" => @new, "stands" => true}]}} =
             Reads.since(c, v1, as_of: v2)
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since names no record where none stands at one version and not the other", %{writer: w, conn: c} do
    {_v1, v2, v3} = since_seed(w)
    assert {:ok, %{version: ^v3, records: []}} = Reads.since(c, v2)
  end

  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  test "since gives each version with the nine digits of its fraction", %{conn: c} do
    assert {:ok, %{version: "2026-12-03T00:00:00.200000000Z", since: "2026-12-03T00:00:00.100000000Z", records: []}} =
             Reads.since(c, "2026-12-03T00:00:00.1Z", as_of: "2026-12-03T00:00:00.2Z")
  end
```

**Step 2: Run them to see them fail**

Run: `cd service && mix test test/recs_service/reads_test.exs`
Expected: the four new tests FAIL with `UndefinedFunctionError ... RecsService.Reads.since/2` (and `/3`); the rest pass.

**Step 3: Write the minimal implementation**

In `reads.ex`, give `status_of` the name of the parameter it reads, defaulting to the one every caller uses now:

```elixir
  defp status_of(var, as, at \\ "p") do
    """
    CALL (#{var}) {
      OPTIONAL MATCH (#{var})-[:STATUS_CHANGE]->(sc:StatusChange)
      WHERE sc.at <= datetime($#{at})
      RETURN sc.status AS #{as}
      ORDER BY sc.at DESC
      LIMIT 1
    }
    """
  end
```

After `projection/3`, add:

```elixir
  def since(conn, since, opts \\ []) do
    later = Keyword.get(opts, :as_of) || latest(conn)

    [%{"version" => version, "since" => since, "earlier" => earlier}] =
      rows(
        conn,
        "RETURN toString(datetime($later)) AS version, toString(datetime($since)) AS since, datetime($later) < datetime($since) AS earlier",
        %{later: later, since: since}
      )

    version = Stamp.nine(version)
    since = Stamp.nine(since)

    if earlier do
      {:earlier, %{version: version, since: since}}
    else
      records =
        rows(
          conn,
          """
          MATCH (r:Record) WHERE r.recorded_at <= datetime($p)
          #{status_of("r", "after")}
          #{status_of("r", "before", "since")}
          WITH r, coalesce(before, '') = 'Accepted' AS stood, coalesce(after, '') = 'Accepted' AS stands
          WHERE stood <> stands
          RETURN r.id AS id, r.title AS title, stands
          ORDER BY #{Ordering.cypher("r.id")}
          """,
          %{p: version, since: since}
        )

      {:ok, %{version: version, since: since, records: records}}
    end
  end

  defp latest(conn) do
    [%{"last" => last}] = rows(conn, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last", %{})
    last
  end
```

Citations the code carries, one to a line above the line they bear on: `ADR-197 §Consequences: Write each record change under a version of its own` above `latest/1`; `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` above the query that spells and compares the two versions; `UI-109: The reply that names each record standing at one version and not the other` above `since/3`.

**Step 4: Run the tests to see them pass**

Run: `cd service && mix test test/recs_service/reads_test.exs`
Expected: all pass, 0 failures. If the spelling test fails because Relate spells `datetime('2026-12-03T00:00:00.2Z')` otherwise than `2026-12-03T00:00:00.2Z` (it gave that spelling on the live store), find the cause (recs-systematic-debugging); do not loosen the test.

**Step 5: Commit**

```bash
git add service/lib/recs_service/reads.ex service/test/recs_service/reads_test.exs
git commit -F - <<'EOF'
Read each record standing at one version and not the other

UI-109 names each record that stands at one version of the records and
not at the other, against the latest version where none is given
(ADR-197 §Consequences); UC-209 §3 finds the change by it.
EOF
```

### Task 2: `Reads.since/3` refuses a later version earlier than the other

**Records:** `UI-109: The reply that names each record standing at one version and not the other` (its second case: the later version earlier than the other); `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` (compared as datetimes, not strings).

**Files:**
- Test: `service/test/recs_service/reads_test.exs`
- Modify: `service/lib/recs_service/reads.ex` only if the test fails for a cause Task 1 left

**Step 1: Write the test**

```elixir
  # UI-109: The reply that names each record standing at one version and not the other
  test "since refuses a later version earlier than the other, naming both", %{writer: w, conn: c} do
    {v1, v2, _v3} = since_seed(w)
    assert {:earlier, %{version: ^v1, since: ^v2}} = Reads.since(c, v2, as_of: v1)
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since against the same version names no record", %{writer: w, conn: c} do
    {v1, _v2, _v3} = since_seed(w)
    assert {:ok, %{version: ^v1, records: []}} = Reads.since(c, v1, as_of: v1)
  end
```

**Step 2: Run them**

Run: `cd service && mix test test/recs_service/reads_test.exs`
Expected: both pass on Task 1's code (its `earlier` branch). Make them fail once to see they can: change `<` to `>` in the comparison, run, see `since refuses ...` FAIL, change it back, run again: all pass.

**Step 3: Commit**

```bash
git add service/test/recs_service/reads_test.exs
git commit -F - <<'EOF'
Test the refusal of a later version earlier than the other

UI-109, its second case: where the later version is earlier than the
other, the reply names both and no record.
EOF
```

### Task 3: `GET /since` answers the read

**Records:** `UC-209 §3: Bring the reification up to the standing records`; `UI-109: The reply that names each record standing at one version and not the other`; `IO-147: Exit statuses and streams of recs-db` (the refusal is an answer of no, so recs-db must tell it from an answer).

**Files:**
- Modify: `service/lib/recs_service/web.ex` (a route after `GET /projections/:kind`, before `GET /checks/citations`)
- Test: `service/test/recs_service/web_test.exs`

**Step 1: Write the failing tests**

After the projection tests in `RecsService.WebTest`:

```elixir
  # UI-109: The reply that names each record standing at one version and not the other
  test "since answers the later version and each record standing at one version and not the other", ctx do
    {:ok, %{proposal: p}} = propose(ctx.writer, term("?term", %{"title" => "Term"}))
    {:ok, %{version: v}} = agree(ctx.writer, p)
    before = "2026-12-03T00:00:00.000000002Z"

    assert {200, %{"version" => ^v, "since" => ^before, "records" => [%{"id" => "UL-1", "title" => "Term", "stands" => true}]}} =
             call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}")

    assert {200, %{"version" => ^before, "records" => []}} =
             call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}&as_of=#{URI.encode_www_form(before)}")
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since refuses a later version earlier than the other with 422, naming both", ctx do
    assert {422, %{"version" => "2026-12-03T00:00:00.100000000Z", "since" => "2026-12-03T00:00:00.200000000Z"}} =
             call(ctx, :get, "/since?since=2026-12-03T00%3A00%3A00.2Z&as_of=2026-12-03T00%3A00%3A00.1Z")
  end

  test "since with no version is refused", ctx do
    assert {400, %{"error" => "since needs a version"}} = call(ctx, :get, "/since")
  end
```

**Step 2: Run them to see them fail**

Run: `cd service && mix test test/recs_service/web_test.exs`
Expected: the three new tests FAIL with `{404, %{"error" => "nothing at /since"}}`.

**Step 3: Write the minimal implementation**

In `web.ex`, after the `GET /projections/:kind` route:

```elixir
  defp route(conn, "GET", ["since"], o) do
    case conn.query_params["since"] do
      since when is_binary(since) and since != "" ->
        case Reads.since(o.relate, since, as_of: conn.query_params["as_of"]) do
          {:ok, answer} -> reply(conn, 200, answer)
          {:earlier, answer} -> reply(conn, 422, answer)
        end

      _ ->
        reply(conn, 400, %{"error" => "since needs a version"})
    end
  end
```

Citation above the route: `UC-209 §3: Bring the reification up to the standing records`.

**Step 4: Run the tests to see them pass**

Run: `cd service && mix test test/recs_service/web_test.exs test/recs_service/reads_test.exs`
Expected: all pass, 0 failures.

**Step 5: Commit**

```bash
git add service/lib/recs_service/web.ex service/test/recs_service/web_test.exs
git commit -F - <<'EOF'
Serve the read of the change since a version at GET /since

UC-209 §3 finds the records standing at one version and not the other;
a later version earlier than the other is answered 422, so recs-db can
tell it from an answer (IO-147).
EOF
```

## User story 2: recs-db since gives the reply

### Task 4: `recs-db since` writes the later version and each record, or that none differs

**Records:** `UI-109: The reply that names each record standing at one version and not the other` (the first line, each line `[record name], stands` or `[record name], no longer stands`, and its first case: `No record stands at one version and not the other.`); `SG-31: A record name in a reply recs-db gives`; `IO-171: A version file` (each version with nine digits, as the service gives it); `IO-147: Exit statuses and streams of recs-db` (0, standard output).

**Files:**
- Modify: `recs_db/lib/recs_db/cli.ex` (a `command(["since", version], f, http)` clause before the catch-all `command(_, _, _)`, line 189; a reply function beside `lineage/1`)
- Test: `recs_db/test/recs_db/cli_test.exs`

**Step 1: Write the failing tests**

UI-109's own example, served by the fake:

```elixir
  # UI-109: The reply that names each record standing at one version and not the other
  test "since names the later version, then each record standing at one version and not the other" do
    answer = %{
      "version" => "2026-12-11T22:30:10.735039770Z",
      "since" => "2026-12-01T09:14:02.118400310Z",
      "records" => [
        %{"id" => "EX-4", "title" => "Use pub/sub for overdue notices", "stands" => false},
        %{"id" => "EX-6", "title" => "A late book is fined", "stands" => true},
        %{"id" => "EX-29", "title" => "Serve the catalogue over HTTP", "stands" => false},
        %{"id" => "EX-34", "title" => "Serve the catalogue over HTTP and gRPC", "stands" => true}
      ]
    }

    assert {0, out} = CLI.run(["since", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(200, answer))

    assert out ==
             "2026-12-11T22:30:10.735039770Z\n" <>
               "EX-4: Use pub/sub for overdue notices, no longer stands\n" <>
               "EX-6: A late book is fined, stands\n" <>
               "EX-29: Serve the catalogue over HTTP, no longer stands\n" <>
               "EX-34: Serve the catalogue over HTTP and gRPC, stands\n"

    assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z", nil}
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since where no record stands at one version and not the other says so under the later version" do
    answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}

    assert {0, out} =
             CLI.run(["since", "2026-12-01T09:14:02.118400310Z", "--as-of", "2026-12-11T22:30:10.735039770Z"], fake([]) |> always(200, answer))

    assert out == "2026-12-11T22:30:10.735039770Z\nNo record stands at one version and not the other.\n"
    assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z&as_of=2026-12-11T22%3A30%3A10.735039770Z", nil}
  end
```

**Step 2: Run them to see them fail**

Run: `cd recs_db && mix test test/recs_db/cli_test.exs`
Expected: both FAIL: `since` falls to the catch-all and gives `{2, usage}`.

**Step 3: Write the minimal implementation**

In `cli.ex`, before `defp command(_, _, _)`:

```elixir
  defp command(["since", version], f, http) do
    q = [{"since", version}] ++ if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])
    get(http, "/since", f, q, &since/1)
  end
```

Beside `lineage/1`:

```elixir
  defp since(%{"version" => version, "records" => []}),
    do: version <> "\nNo record stands at one version and not the other.\n"

  defp since(%{"version" => version, "records" => records}),
    do: version <> "\n" <> lines(records, &(name(&1["id"], &1["title"]) <> if(&1["stands"], do: ", stands", else: ", no longer stands")))
```

Citations: `UC-209 §3: Bring the reification up to the standing records` above the `command` clause; `UI-109: The reply that names each record standing at one version and not the other` above the first `since/1` clause.

**Step 4: Run the tests to see them pass**

Run: `cd recs_db && mix test`
Expected: all pass, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
recs-db since: the reply of UI-109

The later version, then each record standing at one version and not the
other, by its record name, with whether it stands at the later version;
UC-209 §3 finds the change by it.
EOF
```

### Task 5: `recs-db since` says the later version is earlier than the other

**Records:** `UI-109: The reply that names each record standing at one version and not the other` (its second case: `[later version] is earlier than [earlier version].`); `IO-147: Exit statuses and streams of recs-db` (1, the answer is no, on standard output; the same under --json).

**Files:**
- Modify: `recs_db/lib/recs_db/cli.ex` (the `since` clause of Task 4)
- Test: `recs_db/test/recs_db/cli_test.exs`

**Step 1: Write the failing tests**

```elixir
  # UI-109: The reply that names each record standing at one version and not the other
  # IO-147: Exit statuses and streams of recs-db
  test "since where the later version is earlier than the other says only that, with status 1" do
    answer = %{"version" => "2026-12-01T09:14:02.118400310Z", "since" => "2026-12-11T22:30:10.735039770Z"}

    assert {1, out} =
             CLI.run(["since", "2026-12-11T22:30:10.735039770Z", "--as-of", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(422, answer))

    assert out == "2026-12-01T09:14:02.118400310Z is earlier than 2026-12-11T22:30:10.735039770Z.\n"
  end

  # IO-147: Exit statuses and streams of recs-db
  test "since with --json gives the service's answer, with the same status" do
    answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}
    assert {0, out} = CLI.run(["--json", "since", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(200, answer))
    assert JSON.decode!(out) == answer

    earlier = %{"version" => "2026-12-01T09:14:02.118400310Z", "since" => "2026-12-11T22:30:10.735039770Z"}
    assert {1, out} = CLI.run(["--json", "since", "2026-12-11T22:30:10.735039770Z", "--as-of", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(422, earlier))
    assert JSON.decode!(out) == earlier
  end
```

**Step 2: Run them to see them fail**

Run: `cd recs_db && mix test test/recs_db/cli_test.exs`
Expected: the refusal test FAILS with `{1, "the service answered 422: ..."}` from `failed/1`; the --json test FAILS at its second check the same way.

**Step 3: Write the minimal implementation**

Replace Task 4's `command(["since", version], ...)` with:

```elixir
  defp command(["since", version], f, http) do
    q = [{"since", version}] ++ if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])

    case http.(:get, path("/since", q), nil) do
      {:ok, status, answer} when status in [200, 422] and is_map_key(f, :json) ->
        {if(status == 200, do: 0, else: 1), JSON.encode!(answer) <> "\n"}

      {:ok, 200, answer} ->
        {0, since(answer)}

      {:ok, 422, %{"version" => later, "since" => earlier}} ->
        {1, "#{later} is earlier than #{earlier}.\n"}

      other ->
        failed(other)
    end
  end
```

Citations: as Task 4, and `IO-147: Exit statuses and streams of recs-db` above the 422 clause.

**Step 4: Run the tests to see them pass**

Run: `cd recs_db && mix test`
Expected: all pass, 0 failures.

**Step 5: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
git commit -F - <<'EOF'
recs-db since: say the later version is earlier than the other

UI-109, its second case, with status 1 on standard output, as IO-147 gives
for an answer of no, under --json as well.
EOF
```

### Task 6: the usage names since, and the whole change is checked

**Records:** `UC-209 §3: Bring the reification up to the standing records`; `BR-241: Work is reported done only on checks run after its last change`.

**Files:**
- Modify: `recs_db/lib/recs_db/cli.ex` (`@usage`, the `read:` block, after `context USE-CASE`)

**Step 1: Add the line to the usage**

```
    since VERSION [--as-of VERSION]
                        each record standing at one version and not the other
```

No test asserts the usage text beyond `"usage"` (`an unknown command prints the usage`); none is added, since no UI record gives it (`BR-237: No failing test of what the system shows without the UI record it asserts`).

**Step 2: Run every test**

Run: `cd service && mix test` then `cd recs_db && mix test`
Expected: both 0 failures. The service suite starts its own `relate serve` per test on a free port; it does not touch 4790.

**Step 3: Commit**

```bash
git add recs_db/lib/recs_db/cli.ex
git commit -F - <<'EOF'
recs-db usage: since VERSION [--as-of VERSION]

UC-209 §3 reads the change since a version with it.
EOF
```

**Step 4 (the foreman's, not the implementer's): try it against the live records**

After the branch is merged where the live service runs from: stop the running service by its pid, start it again from `service/` as AGENTS.md gives, wait until `curl -s 127.0.0.1:4790/projections/ADR` answers, then `cd recs_db && mix escript.build` and:

```
./recs-db since 2026-12-11T22:30:10.735039770Z --as-of 2026-12-12T03:47:52.695830245Z
```

Expected: `2026-12-12T03:47:52.695830245Z`, then the sixteen records the read-only query gave, ADR-201 first and UI-109 last, each `, stands` or `, no longer stands`; status 0. Then `./recs-db since 2026-12-12T03:47:52.695830245Z --as-of 2026-12-11T22:30:10.735039770Z; echo $?` gives `2026-12-11T22:30:10.735039770Z is earlier than 2026-12-12T03:47:52.695830245Z.` and `1`.
