# BR-323: A proposal moves each standing record's edge to what it supersedes
defmodule RecsService.Rules.AProposalMovesEachEdgeOfAStandingRecordToARecordItSupersedesTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes"

  setup %{writer: w} do
    _ = library!(w)
    :ok
  end

  # BR-323 §1: A proposal moves each standing record's edge to what it supersedes
  test "the one where the move is held", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor(), moves: [return_move()])
    assert {:ok, _} = agree(w, ola)
    assert [%{"to" => "UC-3", "sections" => ["5"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  # BR-323 §2: A proposal moves each standing record's edge to what it supersedes
  test "the one where the move is missing", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor())

    assert {:refused,
            [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "rel" => "CITES", "superseded" => "UC-1", "sections" => ["4"], "successors" => ["UC-3"]}]}]} =
             agree(w, ola)

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-1")
    assert [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  # BR-323 §3: A proposal moves each standing record's edge to what it supersedes
  test "the one where Mara's use case is accepted after Ola proposed", %{writer: w} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor(), moves: [return_move()])

    %{"?fine" => "UC-4"} =
      standing!(w, draft("UC", "?fine", %{"title" => "Pay a fine", "sections" => [%{"kind" => "Step", "key" => "3", "text" => "x"}],
                                          "cites" => [%{"to" => "UC-1", "from" => "3"}]}), title: "Mara's")

    assert {:refused,
            [%{rule: @rule, rows: [%{"record" => "UC-4", "section" => "3", "rel" => "CITES", "superseded" => "UC-1", "sections" => [], "successors" => ["UC-3"]}]}]} =
             agree(w, ola)
  end

  # BR-323 §4: A proposal moves each standing record's edge to what it supersedes
  test "the one where the record takes a successor in the proposal", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} =
      propose(w, [renew_successor(), draft("UC", "?return2", %{"title" => "Return a book", "supersedes" => ["UC-2"]})])

    assert {:ok, _} = agree(w, ola)
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UC-1")
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UC-2")
  end

  # BR-323 §11: A proposal moves each standing record's edge to what it supersedes
  test "the one where the proposal retires the record that holds the edge", %{writer: w, conn: c} do
    {:ok, %{proposal: ola}} = propose(w, renew_successor(), retires: [%{"id" => "UC-2", "reason" => "The library has no returns."}])

    assert match?({:ok, _}, agree(w, ola)), "the proposal is accepted, holding no move"
    assert {:ok, %{status: "Retired"}} = Reads.show(c, "UC-2")
    assert_match [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}] = Reads.cites(c, "UC-2"), "step 2 still cites step 4"
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  # DD-58: Edge move
  test "a record of the proposal that cites the record it supersedes needs no move", %{writer: w} do
    {:ok, %{proposal: ola}} =
      propose(w, renew_successor(%{"cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "5"}]}), moves: [return_move()])

    assert {:ok, _} = agree(w, ola)
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  test "a proposal being made holds no move and is not refused by this rule", %{writer: w} do
    assert {:ok, _} = propose(w, renew_successor())
  end

  test "the rows come in the order of their records' identifiers, then of the superseded records'", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)
    for id <- ~w(UL-20 BR-14 UL-8 UC-13), do: seed_standing(c, id)
    for r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: seed_edge(c, r, nil, "CITES", t)

    rows = rule_rows(c, @rule, %{"op" => "agree", "supersedes" => for(t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"old" => t, "new" => "ADR-9"}), "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["superseded"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the superseded record, UL-8, UL-20, UC-13 and BR-14"
  end

  test "a row lists the successors in the order of their identifiers", %{conn: c} do
    seed_standing(c, "ADR-9")
    seed_standing(c, "UC-20")
    seed_edge(c, "UC-20", nil, "CITES", "ADR-9")
    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

    rows = rule_rows(c, @rule, %{"op" => "agree", "supersedes" => for(id <- ~w(UL-10 BR-12 UL-9 UC-11), do: %{"old" => "ADR-9", "new" => id}), "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["successors"]) == [~w(UL-9 UL-10 UC-11 BR-12)],
           "the row lists the successors UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
