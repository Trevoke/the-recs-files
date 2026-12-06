defmodule RecsService.EdgeMovesReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, %{version: made}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, %{version: agreed}} = agree(w, "TRF-2")
    %{made: made, agreed: agreed}
  end

  # IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets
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

defmodule RecsService.EdgeMovesStaleReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    standing!(w, [draft("UC", "?hold", %{"title" => "Hold a book"})])

    standing!(w, [
      draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. The library refuses a reserved book.\n",
                              "parts" => [%{"kind" => "Step", "key" => "4", "text" => "The library refuses a reserved book."}]}),
      draft("UC", "?return", %{"title" => "Return a book", "text" => "2. A reserved book is refused, as [[?renew §4]] says.\n",
                               "parts" => [%{"kind" => "Step", "key" => "2", "text" => "A reserved book is refused, as [[?renew §4]] says."}],
                               "cites" => [%{"to" => "?renew", "sections" => ["4"], "from" => "2"}, %{"to" => "UC-1", "from" => "2"}]})
    ])

    retire!(w, "UC-1", "No longer held")
    {:ok, %{version: made}} = propose(w, renew_successor(%{"supersedes" => ["UC-2"]}), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-2", "rel" => "CITES", "sections" => ["4"], "from" => "2"}})])
    {:ok, %{version: agreed}} = agree(w, "TRF-4")
    %{made: made, agreed: agreed}
  end

  # ADR-20261205-70qm §Consequences: Keep the history of the records as the time each record was written and a node for each status change and each move of an edge
  test "check citations as of before the agreement lists the unmoved stale edge once and not the moved one", %{conn: c, made: made, agreed: agreed} do
    assert [%{"from" => "UC-3", "to" => "UC-1", "to_title" => "Hold a book", "status" => "Retired", "successors" => []}] =
             rows = Reads.check_citations(c, as_of: made)

    assert rows == Reads.check_citations(c, as_of: agreed)
  end
end
