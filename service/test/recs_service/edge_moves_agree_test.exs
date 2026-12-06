defmodule RecsService.EdgeMovesAgreeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    :ok
  end

  # ADR-20261205-rpn5 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "agreeing moves the edge to the successor's sections", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-3", "sections" => ["5"], "from" => "2", "rel" => "CITES"}] = Reads.cites(c, "UC-2")
  end

  # ADR-20261205-rpn5 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "agreeing rewrites the text where it cites the edge", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")

    assert {:ok,
            %{
              record: %{"text" => "2. A reserved book is refused, as [[UC-3 §5]] says.\n"},
              parts: [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}]
            }} = Reads.show(c, "UC-2")
  end

  # ADR-20261205-70qm §Decision: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge
  test "the move is kept on a node joined to the record, at the agreement's version", %{writer: w, conn: c} do
    {:ok, %{version: v}} = agree(w, "TRF-2")

    assert [
             %{
               "to" => "UC-1",
               "edge_sections" => ["4"],
               "successor" => "UC-3",
               "sections" => ["5"],
               "at" => at,
               "cited" => ["[[UC-1 §4]]", "[[UC-1 §4]]"]
             }
           ] =
             rows!(c, "MATCH (:Record {id: 'UC-2'})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m {.*, at: toString(m.at)} AS m", %{})
             |> Enum.map(& &1["m"])

    assert RecsService.Stamp.nine(at) == v
  end

  # ADR-20261205-rpn5 §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "the record whose edge moved takes no successor, and check citations no longer lists it", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-2")
    assert [] = Reads.check_citations(c)
  end

  # UC-20261205-h9yd §6: Agree to a proposal
  test "what now needs attention leaves out the moved edge", %{writer: w} do
    assert {:ok, %{attention: [%{"id" => "UC-1", "status" => "Superseded", "records" => [], "proposals" => []}]}} =
             agree(w, "TRF-2")
  end

  # BR-20261203-5x6q §4: A proposal's records rest only on standing records and on one another
  test "an edge of a record of another open proposal is not moved", %{writer: w, conn: c} do
    {:ok, _} =
      propose(
        w,
        draft("UC", "?lend", %{
          "parts" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
          "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "1"}]
        })
      )

    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-4")
  end

  # ADR-20261205-rpn5 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "a term's edge to its bounded context moves to the bounded context's successor", %{writer: w, conn: c} do
    _ = standing!(w, [draft("BC", "?bc"), draft("UL", "?loan", %{"cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]})])

    {:ok, %{proposal: p}} =
      propose(w, draft("BC", "?bc2", %{"supersedes" => ["BC-1"]}),
        moves: [%{"record" => "UL-1", "edge" => %{"to" => "BC-1", "rel" => "BELONGS_TO"}, "successor" => "?bc2"}]
      )

    {:ok, _} = agree(w, p)
    assert [%{"to" => "BC-2", "rel" => "BELONGS_TO"}] = Reads.cites(c, "UL-1")
  end

  # UC-20261204-h6dt §2: Abandon a proposal
  test "abandoning the proposal moves nothing", %{writer: w, conn: c} do
    {:ok, _} = abandon(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-2")
  end
end
