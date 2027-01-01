defmodule RecsService.WriterTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  alias RecsService.Writer

  defp set_last_version(conn, version),
    do: rows!(conn, "MATCH (k:Clock {id: 'recs'}) SET k.last = datetime($version)", %{version: version})

  defp last_version(conn) do
    [%{"last" => last}] = rows!(conn, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last")
    RecsService.Stamp.nine(last)
  end

  defp clock_reading(conn) do
    [%{"reading" => reading}] = rows!(conn, "RETURN toString(datetime.statement()) AS reading")
    reading
  end

  defp nanoseconds_between(conn, from, to) do
    [%{"n" => n}] =
      rows!(
        conn,
        """
        WITH datetime($from) AS a, datetime($to) AS b
        RETURN (b.epochSeconds - a.epochSeconds) * 1000000000 + b.nanosecond - a.nanosecond AS n
        """,
        %{from: from, to: to}
      )

    n
  end

  defp next_version(writer, n) do
    {:ok, %{version: version}} = propose(writer, [term("?term#{n}") | use_case_leading_to([term("?term#{n}")])])
    version
  end

  # ADR-196 §Decision: Keep the history of the records as times and status-change nodes
  # ADR-204 §Decision: Write each record change under a version of its own
  test "a proposed record is recorded with its stamp and a Proposed status change", %{
    writer: w,
    conn: c
  } do
    {:ok, %{version: stamp}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])

    assert [
             %{
               "at" => true,
               "status" => "Proposed",
               "recorded_at" => true,
               "title" => "Title of " <> _
             }
           ] =
             rows!(
               c,
               """
               MATCH (r:Record:UL {id: 'UL-1'})-[:STATUS_CHANGE]->(s:StatusChange)
               RETURN r.recorded_at = datetime($stamp) AS recorded_at, r.title AS title, s.status AS status, s.at = datetime($stamp) AS at
               """,
               %{stamp: stamp}
             )
  end

  # ADR-151 §Decision: Pass each version as a string, to the nanosecond
  # IO-197: The service's answer to a record change
  test "the stamp carries nanoseconds as a string", %{writer: w} do
    {:ok, %{version: stamp}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
    assert stamp =~ ~r/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{9}Z$/
  end

  # ADR-204 §Decision: Write each record change under a version of its own
  test "every record and status change in one change shares one stamp", %{writer: w, conn: c} do
    {:ok, %{version: stamp}} = propose(w, [term("?a"), term("?b") | use_case_leading_to([term("?a"), term("?b")])])

    assert [%{"n" => 1, "same" => true}] =
             rows!(
               c,
               """
               MATCH (r:Record)-[:STATUS_CHANGE]->(s) WHERE r.id <> 'BC-99' WITH collect(DISTINCT r.recorded_at) + collect(DISTINCT s.at) AS ats
               UNWIND ats AS at WITH DISTINCT at RETURN count(at) AS n, collect(at)[0] = datetime($stamp) AS same
               """,
               %{stamp: stamp}
             )
  end

  # ADR-205 §Consequences: Take each record change's version from Relate's clock
  test "stamps strictly increase from change to change", %{writer: w} do
    stamps =
      for n <- 1..5 do
        {:ok, %{version: s}} = propose(w, [term("?term#{n}") | use_case_leading_to([term("?term#{n}")])])
        s
      end

    assert stamps == Enum.sort(stamps)
    assert stamps == Enum.uniq(stamps)
  end

  # ADR-205 §Decision, §Consequences: Take each record change's version from Relate's clock
  test "while the clock is behind the last version, each version is a random step of one nanosecond to one second past the last", %{writer: w, conn: c} do
    last = "2999-01-01T00:00:00.000000000Z"
    set_last_version(c, last)

    versions = for n <- 1..5, do: next_version(w, n)
    steps = [last | versions] |> Enum.zip(versions) |> Enum.map(fn {from, to} -> nanoseconds_between(c, from, to) end)

    # ADR-205 §Decision: Take each record change's version from Relate's clock
    assert Enum.all?(steps, &(&1 in 1..1_000_000_000)), "each version is one nanosecond to one second past the last: #{inspect(steps)}"
    # ADR-205 §Decision: Take each record change's version from Relate's clock
    assert length(Enum.uniq(steps)) > 1, "the steps are not all alike: #{inspect(steps)}"
    # ADR-205 §Decision: Take each record change's version from Relate's clock
    assert last_version(c) == List.last(versions), "the clock node holds the last version"
  end

  # ADR-205 §Decision, §Consequences: Take each record change's version from Relate's clock
  test "two records stores that hold one last version, ahead of the clock, give their next record changes different versions", ctx do
    other = start_records_store!(&{&1, :other})
    seed_bounded_context(other.conn)
    stores = [ctx, other]
    for %{conn: c} <- stores, do: set_last_version(c, "2999-01-01T00:00:00.000000000Z")

    [version, other_version] = for %{writer: w} <- stores, do: next_version(w, 1)

    # ADR-205 §Consequences: Take each record change's version from Relate's clock
    assert version != other_version, "the two records stores give their next record changes different versions"
  end

  # ADR-205 §Decision: Take each record change's version from Relate's clock
  test "once the clock has passed the last version, a record change takes the clock's reading", %{writer: w, conn: c} do
    set_last_version(c, "2026-01-01T00:00:00.000000000Z")

    before = clock_reading(c)
    version = next_version(w, 1)
    later = clock_reading(c)

    # ADR-205 §Decision: Take each record change's version from Relate's clock
    assert nanoseconds_between(c, before, version) >= 0, "the version is no earlier than the clock's reading before the change"
    # ADR-205 §Decision: Take each record change's version from Relate's clock
    assert nanoseconds_between(c, version, later) >= 0, "the version is no later than the clock's reading after the change"
    # ADR-205 §Decision: Take each record change's version from Relate's clock
    assert last_version(c) == version, "the clock node holds the version"
  end

  # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
  test "changes sent at once are applied one at a time, each with its own stamp", %{writer: w} do
    results =
      1..8
      |> Enum.map(fn n -> Task.async(fn -> propose(w, [term("?term#{n}") | use_case_leading_to([term("?term#{n}")])]) end) end)
      |> Enum.map(&Task.await(&1, 30_000))

    stamps = for {:ok, %{version: s}} <- results, do: s
    assert length(stamps) == 8
    # ADR-204 §Consequences: Write each record change under a version of its own
    assert length(Enum.uniq(stamps)) == 8
  end

  # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
  test "a change that breaks a write rule leaves the store unchanged", %{writer: w, conn: c} do
    [%{"last" => before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
    # BR-223 §3: No citation joins a missing record or section
    assert {:refused, _} = propose(w, [term("?a"), term("?b", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a"), term("?b")])])
    assert [%{"n" => 1}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
    assert [%{"last" => ^before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
  end

  # IO-197: The service's answer to a record change
  # BR-223 §3: No citation joins a missing record or section
  test "a refusal names each broken rule and what broke it", %{writer: w} do
    assert {:refused, [%{rule: "referenced_record_exists", rows: [%{"referenced" => "BR-404"}]}]} =
             propose(w, [term("?a", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a")])])
  end

  test "a dry run reports what the change would do and writes nothing", %{writer: w, conn: c} do
    before = last_version(c)
    # IO-230 §dry_run: A proposal as sent to the service
    # IO-197 §dry_run: The service's answer to a record change
    assert {:ok, %{version: _, dry_run: true}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])], dry_run: true)
    assert [%{"n" => 1}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
    # ADR-205 §Decision: Take each record change's version from Relate's clock
    assert last_version(c) == before, "a dry run leaves the clock node as it was"
  end

  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  test "a malformed change is refused", %{writer: w} do
    assert {:malformed, [_ | _]} = Writer.apply_change(w, %{"op" => "frobnicate"})
    # BR-309: A file or object not wholly in its form is refused whole
    assert {:malformed, [_ | _]} = propose(w, term("?term", %{"kind" => "Nope"}))
    assert {:malformed, [_ | _]} = Writer.apply_change(w, [])
  end

  # ADR-180 §Decision: Store the graph of the records in a Relate database
  # IO-230: A proposal as sent to the service
  test "a record's sections are written with it, under their kind", %{writer: w, conn: c} do
    {:ok, _} =
      propose(
        w,
        draft("UC", "?uc", %{
          "sections" => [
            %{"kind" => "Step", "key" => "1", "text" => "Record keeper names the term"},
            %{"kind" => "Extension", "key" => "2a", "text" => "The spelling is taken"}
          ]
        })
      )

    assert [
             %{"key" => "1", "l" => ["Section", "Step"]},
             %{"key" => "2a", "l" => ["Extension", "Section"]}
           ] =
             rows!(
               c,
               """
               MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section)
               WITH p, labels(p) AS l UNWIND l AS x WITH p, x ORDER BY x
               RETURN p.key AS key, collect(x) AS l ORDER BY key
               """,
               %{id: "UC-1"}
             )
  end

  # ADR-180 §Decision: Store the graph of the records in a Relate database
  # IO-230: A proposal as sent to the service
  test "an interest is linked to a stakeholder shared across records", %{writer: w, conn: c} do
    sections = fn text ->
      [
        %{
          "kind" => "Interest",
          "key" => "Record keeper",
          "stakeholder" => "Record keeper",
          "text" => text
        }
      ]
    end

    {:ok, _} =
      propose(w, [
        draft("UC", "?a", %{"sections" => sections.("wants one spelling")}),
        draft("UC", "?b", %{"sections" => sections.("wants nothing lost")})
      ])

    assert [%{"n" => 1, "interests" => 2}] =
             rows!(c, """
             MATCH (i:Interest)-[:HELD_BY]->(s:Stakeholder {name:'Record keeper'})
             RETURN count(DISTINCT s) AS n, count(i) AS interests
             """)
  end

  # ADR-180 §Decision: Store the graph of the records in a Relate database
  # DD-67: Edge
  test "a citation names the sections it cites, from the section that cites them", %{
    writer: w,
    conn: c
  } do
    br = draft("BR", "?br", %{"sections" => [%{"kind" => "Example", "key" => "1", "text" => "The one where"}]})
    %{"?br" => "BR-1"} = standing!(w, [br | use_case_leading_to([br])])

    {:ok, _} =
      propose(
        w,
        draft("UC", "?uc", %{
          "sections" => [%{"kind" => "Step", "key" => "3", "text" => "Agent checks"}],
          "cites" => [%{"to" => "BR-1", "from" => "3", "sections" => ["1"]}]
        })
      )

    assert [%{"key" => "3", "sections" => ["1"]}] =
             rows!(c, """
             MATCH (:Record {id: 'UC-2'})-[:HAS_SECTION]->(p:Step)-[e:CITES]->(:Record {id: 'BR-1'})
             RETURN p.key AS key, e.sections AS sections
             """)
  end

  # IO-230: A proposal as sent to the service
  test "a citation may be a use of a UL term, a call or an import", %{writer: w, conn: c} do
    %{"?ul" => "UL-1", "?uc" => "UC-1", "?dd" => "DD-1"} =
      standing!(w, [term("?ul"), draft("UC", "?uc"), draft("DD", "?dd") | use_case_leading_to([term("?ul"), draft("DD", "?dd")])])

    {:ok, _} =
      propose(
        w,
        draft("UC", "?new", %{
          "text" => "Ola [[UC-1][renames]] the [[UL-1][term]]; see [[DD-1]].",
          "cites" => [
            %{"to" => "UL-1", "rel" => "USES"},
            %{"to" => "UC-1", "rel" => "CALLS"},
            %{"to" => "DD-1", "rel" => "IMPORTS"}
          ]
        })
      )

    assert [%{"t" => ["CALLS", "IMPORTS", "USES"]}] =
             rows!(
               c,
               "MATCH (:Record {id: 'UC-3'})-[e]->(:Record) WITH type(e) AS t ORDER BY t RETURN collect(t) AS t"
             )

    # BR-309: A file or object not wholly in its form is refused whole
    assert {:malformed, _} =
             propose(
               w,
               draft("UC", "?bad", %{"cites" => [%{"to" => "UL-1", "rel" => "DELETE"}]})
             )
  end

  # BR-209 §1: A successor replaces only a standing record
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "agreeing to a successor supersedes what it supersedes, under the same stamp", %{
    writer: w,
    conn: c
  } do
    old = draft("ADR", "?old")
    %{"?old" => "ADR-1"} = standing!(w, [old | use_case_leading_to([old])])
    {:ok, %{proposal: p}} = propose(w, draft("ADR", "?new", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?new")])
    {:ok, %{version: stamp}} = agree(w, p)

    assert [%{"status" => "Superseded", "at" => true}] =
             rows!(
               c,
               """
               MATCH (r:Record {id: 'ADR-1'})-[:STATUS_CHANGE]->(s) WITH s ORDER BY s.at DESC LIMIT 1
               RETURN s.status AS status, s.at = datetime($stamp) AS at
               """,
               %{stamp: stamp}
             )
  end

  # ADR-192 §Decision, §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "a retirement carries its reason", %{writer: w, conn: c} do
    term = term("?term")
    %{"?term" => "UL-1"} = standing!(w, [term | use_case_leading_to([term, "BC-99"])])
    :ok = retire!(w, "UL-1", "Nothing uses it.")

    assert [%{"reason" => "Nothing uses it."}] =
             rows!(
               c,
               "MATCH (:Record {id: 'UL-1'})-[:STATUS_CHANGE]->(s {status: 'Retired'}) RETURN s.reason AS reason"
             )
  end
end
