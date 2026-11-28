defmodule RecsService.WriterTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Writer

  @ul "UL-20261015-jvrn"
  @ul2 "UL-20261015-3avc"

  test "a proposed record is recorded with its stamp and a Proposed status change", %{
    writer: w,
    conn: c
  } do
    {:ok, %{stamp: stamp}} = propose(w, record(@ul))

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
               MATCH (r:Record:UL {id:$id})-[:STATUS_CHANGE]->(s:StatusChange)
               RETURN r.recorded_at = datetime($stamp) AS recorded_at, r.title AS title, s.status AS status, s.at = datetime($stamp) AS at
               """,
               %{id: @ul, stamp: stamp}
             )
  end

  test "the stamp carries nanoseconds as a string", %{writer: w} do
    {:ok, %{stamp: stamp}} = propose(w, record(@ul))
    assert stamp =~ ~r/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{9}Z$/
  end

  test "every record and status change in one change shares one stamp", %{writer: w, conn: c} do
    {:ok, %{stamp: stamp}} = propose(w, [record(@ul), record(@ul2)])

    assert [%{"n" => 1, "same" => true}] =
             rows!(
               c,
               """
               MATCH (r:Record)-[:STATUS_CHANGE]->(s) WITH collect(DISTINCT r.recorded_at) + collect(DISTINCT s.at) AS ats
               UNWIND ats AS at WITH DISTINCT at RETURN count(at) AS n, collect(at)[0] = datetime($stamp) AS same
               """,
               %{stamp: stamp}
             )
  end

  test "stamps strictly increase from change to change", %{writer: w} do
    stamps =
      for n <- 1..5 do
        {:ok, %{stamp: s}} = propose(w, record("UL-2026101#{n}-jvrn"))
        s
      end

    assert stamps == Enum.sort(stamps)
    assert stamps == Enum.uniq(stamps)
  end

  test "a stamp moves past the clock node when the wall clock is behind it", %{writer: w, conn: c} do
    rows!(
      c,
      "MATCH (k:Clock {id:'recs'}) SET k.last = datetime('2999-01-01T00:00:00.000000000Z')"
    )

    {:ok, %{stamp: stamp}} = propose(w, record(@ul))
    assert stamp == "2999-01-01T00:00:00.000000001Z"
  end

  test "changes sent at once are applied one at a time, each with its own stamp", %{writer: w} do
    results =
      1..8
      |> Enum.map(fn n -> Task.async(fn -> propose(w, record("UL-2026102#{n}-jvrn")) end) end)
      |> Enum.map(&Task.await(&1, 30_000))

    stamps = for {:ok, %{stamp: s}} <- results, do: s
    assert length(stamps) == 8
    assert length(Enum.uniq(stamps)) == 8
  end

  test "a change that breaks a write rule leaves the store unchanged", %{writer: w, conn: c} do
    [%{"last" => before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
    assert {:refused, _} = propose(w, [record(@ul), record("UL-bad")])
    assert [%{"n" => 0}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
    assert [%{"last" => ^before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
  end

  test "a refusal names each broken rule and what broke it", %{writer: w} do
    assert {:refused, [%{rule: "identifier_form", rows: [%{"record" => "UL-bad"}]}]} =
             propose(w, record("UL-bad"))
  end

  test "a dry run reports what the change would do and writes nothing", %{writer: w, conn: c} do
    assert {:ok, %{stamp: _, dry_run: true}} = propose(w, record(@ul), dry_run: true)
    assert [%{"n" => 0}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
  end

  test "a malformed change is refused before it reaches the store", %{writer: w} do
    assert {:malformed, [_ | _]} = Writer.apply_change(w, [%{"op" => "frobnicate"}])
    assert {:malformed, [_ | _]} = propose(w, record(@ul, %{"kind" => "Nope"}))
    assert {:malformed, [_ | _]} = Writer.apply_change(w, [])
  end

  test "a record's parts are written with it, under their kind", %{writer: w, conn: c} do
    uw = "UW-20261014-svb1"

    {:ok, _} =
      propose(
        w,
        record(uw, %{
          "parts" => [
            %{"kind" => "Step", "key" => "1", "text" => "Record keeper names the term"},
            %{"kind" => "Extension", "key" => "2a", "text" => "The spelling is taken"}
          ]
        })
      )

    assert [
             %{"key" => "1", "l" => ["Part", "Step"]},
             %{"key" => "2a", "l" => ["Extension", "Part"]}
           ] =
             rows!(
               c,
               """
               MATCH (:Record {id:$id})-[:HAS_PART]->(p:Part)
               WITH p, labels(p) AS l UNWIND l AS x WITH p, x ORDER BY x
               RETURN p.key AS key, collect(x) AS l ORDER BY key
               """,
               %{id: uw}
             )
  end

  test "an interest is linked to a stakeholder shared across records", %{writer: w, conn: c} do
    parts = fn text ->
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
        record("UC-20261128-aaaa", %{"parts" => parts.("wants one spelling")}),
        record("UC-20261128-bbbb", %{"parts" => parts.("wants nothing lost")})
      ])

    assert [%{"n" => 1, "interests" => 2}] =
             rows!(c, """
             MATCH (i:Interest)-[:HELD_BY]->(s:Stakeholder {name:'Record keeper'})
             RETURN count(DISTINCT s) AS n, count(i) AS interests
             """)
  end

  test "a citation names the sections it cites, from the part that cites them", %{
    writer: w,
    conn: c
  } do
    :ok =
      standing!(
        w,
        record("BR-20261128-aaaa", %{
          "parts" => [%{"kind" => "Example", "key" => "1", "text" => "The one where"}]
        })
      )

    {:ok, _} =
      propose(
        w,
        record("UC-20261128-aaaa", %{
          "parts" => [%{"kind" => "Step", "key" => "3", "text" => "Agent checks"}],
          "cites" => [%{"to" => "BR-20261128-aaaa", "from" => "3", "sections" => ["1"]}]
        })
      )

    assert [%{"key" => "3", "sections" => ["1"]}] =
             rows!(c, """
             MATCH (:Record {id:'UC-20261128-aaaa'})-[:HAS_PART]->(p:Step)-[e:CITES]->(:Record {id:'BR-20261128-aaaa'})
             RETURN p.key AS key, e.sections AS sections
             """)
  end

  test "a citation may be a use of a term, a call or an import", %{writer: w, conn: c} do
    :ok = standing!(w, [record(@ul), record("UC-20261128-bbbb"), record("DD-20261128-cccc")])

    {:ok, _} =
      propose(
        w,
        record("UC-20261128-aaaa", %{
          "cites" => [
            %{"to" => @ul, "rel" => "USES"},
            %{"to" => "UC-20261128-bbbb", "rel" => "CALLS"},
            %{"to" => "DD-20261128-cccc", "rel" => "IMPORTS"}
          ]
        })
      )

    assert [%{"t" => ["CALLS", "IMPORTS", "USES"]}] =
             rows!(
               c,
               "MATCH (:Record {id:'UC-20261128-aaaa'})-[e]->(:Record) WITH type(e) AS t ORDER BY t RETURN collect(t) AS t"
             )

    assert {:malformed, _} =
             propose(
               w,
               record("UC-20261128-dddd", %{"cites" => [%{"to" => @ul, "rel" => "DELETE"}]})
             )
  end

  test "accepting a successor supersedes what it supersedes, under the same stamp", %{
    writer: w,
    conn: c
  } do
    old = "F-20261014-bhn8"
    new = "F-20261027-jtb9"
    :ok = standing!(w, record(old))
    {:ok, _} = propose(w, record(new, %{"supersedes" => [old]}))
    {:ok, %{stamp: stamp}} = accept(w, new)

    assert [%{"status" => "Superseded", "at" => true}] =
             rows!(
               c,
               """
               MATCH (r:Record {id:$id})-[:STATUS_CHANGE]->(s) WITH s ORDER BY s.at DESC LIMIT 1
               RETURN s.status AS status, s.at = datetime($stamp) AS at
               """,
               %{id: old, stamp: stamp}
             )
  end

  test "a retirement carries its reason", %{writer: w, conn: c} do
    :ok = standing!(w, record(@ul))

    {:ok, _} =
      Writer.apply_change(w, [%{"op" => "retire", "id" => @ul, "reason" => "Nothing uses it."}])

    assert [%{"reason" => "Nothing uses it."}] =
             rows!(
               c,
               "MATCH (:Record {id:$id})-[:STATUS_CHANGE]->(s {status:'Retired'}) RETURN s.reason AS reason",
               %{id: @ul}
             )
  end
end
