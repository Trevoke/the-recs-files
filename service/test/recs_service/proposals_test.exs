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
end
