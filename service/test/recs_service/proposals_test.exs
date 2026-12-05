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
