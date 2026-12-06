defmodule RecsService.EdgeMovesProposeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  defp held(c, p),
    do: rows!(c, """
        MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
        RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
               m.successor AS successor, m.sections AS sections ORDER BY h.order
        """, %{p: p})

  test "the proposal holds each move, its successor by the identifier drawn", %{writer: w, conn: c} do
    _ = library!(w)
    assert {:ok, %{proposal: "TRF-2", ids: %{"?renew2" => "UC-3"}}} = propose(w, renew_successor(), moves: [return_move()])
    assert [%{"record" => "UC-2", "rel" => "CITES", "from" => "2", "to" => "UC-1", "edge_sections" => ["4"],
              "successor" => "UC-3", "sections" => ["5"]}] = held(c, "TRF-2")
  end

  test "nothing moves while the proposal is open", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    assert [%{"to" => "UC-1", "sections" => ["4"]}] = Reads.cites(c, "UC-2")
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"}}} = Reads.show(c, "UC-2")
  end

  test "a move of an edge the record does not hold is malformed", %{writer: w} do
    _ = library!(w)
    assert {:malformed, [%{at: "change.moves[0].edge"}]} =
             propose(w, renew_successor(), moves: [return_move(%{"edge" => %{"to" => "UC-1", "sections" => ["3"], "from" => "2"}})])
  end

  test "a move of an edge of a record that does not stand is malformed", %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, draft("UC", "?lend", %{"parts" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                                 "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "1"}]}))
    assert {:malformed, [%{at: "change.moves[0].record"}]} =
             propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "1"}})])
  end

  test "a move of an edge of a record the same proposal supersedes is malformed", %{writer: w} do
    _ = library!(w)
    assert {:malformed, [%{at: "change.moves[0].record"}]} =
             propose(w, [renew_successor(), draft("UC", "?return2", %{"supersedes" => ["UC-2"]})], moves: [return_move()])
  end

  test "a move to a section its successor lacks is refused", %{writer: w} do
    _ = library!(w)
    assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "UC-2", "referenced" => "UC-3", "section" => "9"}]}]} =
             propose(w, renew_successor(), moves: [return_move(%{"sections" => ["9"]})])
  end

  test "a dry run holds no move", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, %{dry_run: true}} = propose(w, renew_successor(), moves: [return_move()], dry_run: true)
    assert [] = rows!(c, "MATCH (m:EdgeMove) RETURN m", %{})
  end
end
