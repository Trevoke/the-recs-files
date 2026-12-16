defmodule RecsService.WriterTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  alias RecsService.Writer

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

  test "the stamp carries nanoseconds as a string", %{writer: w} do
    {:ok, %{version: stamp}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
    assert stamp =~ ~r/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{9}Z$/
  end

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

  test "stamps strictly increase from change to change", %{writer: w} do
    stamps =
      for n <- 1..5 do
        {:ok, %{version: s}} = propose(w, [term("?term#{n}") | use_case_leading_to([term("?term#{n}")])])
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

    {:ok, %{version: stamp}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
    assert stamp == "2999-01-01T00:00:00.000000001Z"
  end

  test "changes sent at once are applied one at a time, each with its own stamp", %{writer: w} do
    results =
      1..8
      |> Enum.map(fn n -> Task.async(fn -> propose(w, [term("?term#{n}") | use_case_leading_to([term("?term#{n}")])]) end) end)
      |> Enum.map(&Task.await(&1, 30_000))

    stamps = for {:ok, %{version: s}} <- results, do: s
    assert length(stamps) == 8
    assert length(Enum.uniq(stamps)) == 8
  end

  test "a change that breaks a write rule leaves the store unchanged", %{writer: w, conn: c} do
    [%{"last" => before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
    assert {:refused, _} = propose(w, [term("?a"), term("?b", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a"), term("?b")])])
    assert [%{"n" => 1}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
    assert [%{"last" => ^before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
  end

  test "a refusal names each broken rule and what broke it", %{writer: w} do
    assert {:refused, [%{rule: "referenced_record_exists", rows: [%{"referenced" => "BR-404"}]}]} =
             propose(w, [term("?a", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a")])])
  end

  test "a dry run reports what the change would do and writes nothing", %{writer: w, conn: c} do
    assert {:ok, %{version: _, dry_run: true}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])], dry_run: true)
    assert [%{"n" => 1}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
  end

  test "a malformed change is refused before it reaches the store", %{writer: w} do
    assert {:malformed, [_ | _]} = Writer.apply_change(w, %{"op" => "frobnicate"})
    assert {:malformed, [_ | _]} = propose(w, term("?term", %{"kind" => "Nope"}))
    assert {:malformed, [_ | _]} = Writer.apply_change(w, [])
  end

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

  test "a citation may be a use of a term, a call or an import", %{writer: w, conn: c} do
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

    assert {:malformed, _} =
             propose(
               w,
               draft("UC", "?bad", %{"cites" => [%{"to" => "UL-1", "rel" => "DELETE"}]})
             )
  end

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

  test "a retirement carries its reason", %{writer: w, conn: c} do
    %{"?term" => "UL-1"} = standing!(w, [term("?term"), term("?kept") | use_case_leading_to([term("?term"), term("?kept")])])
    :ok = retire!(w, "UL-1", "Nothing uses it.")

    assert [%{"reason" => "Nothing uses it."}] =
             rows!(
               c,
               "MATCH (:Record {id: 'UL-1'})-[:STATUS_CHANGE]->(s {status: 'Retired'}) RETURN s.reason AS reason"
             )
  end
end
