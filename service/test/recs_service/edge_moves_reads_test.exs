defmodule RecsService.EdgeMovesReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, %{version: made}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, %{version: agreed}} = agree(w, "TRF-2")
    %{made: made, agreed: agreed}
  end

  # ADR-20261205-70qm §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge
  test "show as of before the agreement gives the edge and the text as they stood", %{conn: c, made: made} do
    assert {:ok,
            %{
              record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"},
              parts: [%{"text" => "A reserved book is refused, as [[UC-1 §4]] says."}],
              cites: [%{"to" => "UC-1", "sections" => ["4"], "title" => "Renew a loan"}]
            }} = Reads.show(c, "UC-2", as_of: made)
  end

  # ADR-20261205-rpn5 §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "show now gives the moved edge", %{conn: c} do
    assert {:ok, %{cites: [%{"to" => "UC-3", "sections" => ["5"]}]}} = Reads.show(c, "UC-2")
  end

  # ADR-20261205-70qm §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge
  test "cited-by follows the edge as it stood", %{conn: c, made: made} do
    assert [%{"from" => "UC-2"}] = Reads.cited_by(c, "UC-1", as_of: made)
    assert [] = Reads.cited_by(c, "UC-1", all: true)
    assert [] = Reads.cited_by(c, "UC-3", as_of: made, all: true)
    assert [%{"from" => "UC-2", "sections" => ["5"]}] = Reads.cited_by(c, "UC-3")
  end

  # ADR-20261205-70qm §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge
  test "check citations as of the agreement lists nothing for the moved edge", %{conn: c, agreed: agreed} do
    assert [] = Reads.check_citations(c, as_of: agreed)
  end

  # ADR-20261205-70qm §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge
  test "context as of before the agreement shows the record the edge named then", %{conn: c, made: made} do
    assert {:ok, %{cited: [%{"id" => "UC-1"}]}} = Reads.context(c, "UC-2", as_of: made)
  end

  # ADR-20261205-70qm §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge
  test "a read as of a version after every move reads no move", %{conn: c, agreed: agreed} do
    assert {:ok, %{cites: [%{"to" => "UC-3"}]}} = Reads.show(c, "UC-2", as_of: agreed)
  end
end
