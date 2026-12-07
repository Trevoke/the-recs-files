defmodule RecsService.EdgeMovesReviseTest do
  use RecsService.RelateCase, async: false

  defp held(c, p),
    do: rows!(c, """
        MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
        RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
               m.successor AS successor, m.sections AS sections ORDER BY h.order
        """, %{p: p})

  setup %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    :ok
  end

  test "a move replaces every move the proposal holds of that record's edges", %{writer: w, conn: c} do
    {:ok, _} = revise(w, "TRF-2", %{"records" => [renew_successor(%{"handle" => nil, "id" => "UC-3", "sections" => [
                 %{"kind" => "Step", "key" => "5", "text" => "a"}, %{"kind" => "Step", "key" => "6", "text" => "b"}]}) |> Map.delete("handle")],
               "moves" => [return_move(%{"successor" => "UC-3", "sections" => ["6"]})]})
    assert [%{"record" => "UC-2", "successor" => "UC-3", "sections" => ["6"]}] = held(c, "TRF-2")
  end

  test "a move of another record's edges is added", %{writer: w, conn: c} do
    _ = standing!(w, draft("UC", "?lend", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                            "cites" => [%{"to" => "UC-1", "from" => "1"}]}))
    {:ok, _} = revise(w, "TRF-2", %{"moves" => [%{"record" => "UC-4", "edge" => %{"to" => "UC-1", "from" => "1"}, "successor" => "UC-3"}]})
    assert ["UC-2", "UC-4"] = held(c, "TRF-2") |> Enum.map(& &1["record"])
  end

  test "removing a record whose edges the proposal moves removes those moves, and abandons no record", %{writer: w, conn: c} do
    {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-2"]})
    assert [] = held(c, "TRF-2")
    assert {:ok, %{status: "Accepted"}} = RecsService.Reads.show(c, "UC-2")
    assert {:ok, %{status: "Proposed"}} = RecsService.Reads.show(c, "UC-3")
  end

  test "removing the successor a held move goes to is malformed", %{writer: w} do
    assert {:malformed, [%{at: "proposal.moves[0].successor"}]} = revise(w, "TRF-2", %{"remove" => ["UC-3"]})
  end

  test "a fault in a move the revision sends is reported at its place in the revision", %{writer: w} do
    lend = fn h -> draft("UC", h, %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}], "cites" => [%{"to" => "UC-1", "from" => "1"}]}) end
    _ = standing!(w, [lend.("?lend"), lend.("?lend2")])
    {:ok, _} = revise(w, "TRF-2", %{"moves" => [%{"record" => "UC-4", "edge" => %{"to" => "UC-1", "from" => "1"}, "successor" => "UC-3"}]})

    assert {:malformed, [%{at: "change.moves[0].edge"}]} =
             revise(w, "TRF-2", %{"moves" => [%{"record" => "UC-5", "edge" => %{"to" => "UC-1", "from" => "9"}, "successor" => "UC-3"}]})
  end

  test "an abandoned record withdraws nothing, so removing the successor faults the held move at its successor only", %{writer: w} do
    {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-2"]})
    {:ok, _} = revise(w, "TRF-2", %{"records" => [draft("UC", "?r", %{"supersedes" => ["UC-2"]})]})
    assert {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-4"], "moves" => [return_move(%{"successor" => "UC-3"})]})
    assert {:malformed, [%{at: "proposal.moves[0].successor"}]} = revise(w, "TRF-2", %{"remove" => ["UC-3"]})
  end

  test "a held move whose record the revision now withdraws is reported at its place in the proposal", %{writer: w} do
    assert {:malformed, [%{at: "proposal.moves[0].record"}]} =
             revise(w, "TRF-2", %{"records" => [draft("UC", "?r", %{"supersedes" => ["UC-2"]})]})
  end

  test "a revision of the title alone keeps the moves", %{writer: w, conn: c} do
    {:ok, _} = revise(w, "TRF-2", %{"title" => "Renew loans for a fixed period"})
    assert [%{"record" => "UC-2"}] = held(c, "TRF-2")
  end
end
