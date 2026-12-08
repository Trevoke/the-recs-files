# BR-79: A proposal moves each edge of a standing record to a record it supersedes
defmodule RecsService.Rules.AProposalMovesEachEdgeOfAStandingRecordToARecordItSupersedesTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes"

  setup %{writer: w} do
    _ = library!(w)
    :ok
  end

  # BR-79 §1: A proposal moves each edge of a standing record to a record it supersedes
  test "the one where the move is held", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor(), moves: [return_move()])
    assert {:ok, _} = agree(w, ola)
    assert [%{"to" => "UC-3", "sections" => ["5"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  # BR-79 §2: A proposal moves each edge of a standing record to a record it supersedes
  test "the one where the move is missing", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor())

    assert {:refused,
            [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "rel" => "CITES", "superseded" => "UC-1", "sections" => ["4"], "successors" => ["UC-3"]}]}]} =
             agree(w, ola)

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-1")
    assert [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  # BR-79 §3: A proposal moves each edge of a standing record to a record it supersedes
  test "the one where Mara's use case is accepted after Ola proposed", %{writer: w} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor(), moves: [return_move()])

    %{"?fine" => "UC-4"} =
      standing!(w, draft("UC", "?fine", %{"title" => "Pay a fine", "sections" => [%{"kind" => "Step", "key" => "3", "text" => "x"}],
                                          "cites" => [%{"to" => "UC-1", "from" => "3"}]}), title: "Mara's")

    assert {:refused,
            [%{rule: @rule, rows: [%{"record" => "UC-4", "section" => "3", "rel" => "CITES", "superseded" => "UC-1", "sections" => [], "successors" => ["UC-3"]}]}]} =
             agree(w, ola)
  end

  # BR-79 §4: A proposal moves each edge of a standing record to a record it supersedes
  test "the one where the record takes a successor in the proposal", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} =
      propose(w, [renew_successor(), draft("UC", "?return2", %{"title" => "Return a book", "supersedes" => ["UC-2"]})])

    assert {:ok, _} = agree(w, ola)
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UC-1")
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UC-2")
  end

  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # DD-42: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to
  test "a record of the proposal that cites the record it supersedes needs no move", %{writer: w} do
    {:ok, %{proposal: ola}} =
      propose(w, renew_successor(%{"cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "5"}]}), moves: [return_move()])

    assert {:ok, _} = agree(w, ola)
  end

  # UC-109 §5: Agree to a proposal
  test "a proposal being made holds no move and is not refused by this rule", %{writer: w} do
    assert {:ok, _} = propose(w, renew_successor())
  end
end
