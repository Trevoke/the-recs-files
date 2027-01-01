# BR-323 §12: A proposal moves each standing record's edge to what it supersedes
defmodule RecsService.EdgeHeldOnceTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @said "A reserved book is refused, as [[UC-1 §3]] and [[UC-1 §4]] say."

  setup %{writer: w} do
    said = String.replace(@said, "UC-1", "?renew")

    ids =
      standing!(w, [
        use_case("?renew", "Renew a loan", [{"3", "The library finds the book reserved."}, {"4", "The library refuses a reserved book."}]),
        Map.put(use_case("?return", "Return a book", [{"2", said}]), "cites", [
          %{"to" => "?renew", "sections" => ["3"], "from" => "2"},
          %{"to" => "?renew", "sections" => ["4"], "from" => "2"}
        ])
      ])

    assert %{"?renew" => "UC-1", "?return" => "UC-2"} = ids
    :ok
  end

  defp use_case(handle, title, steps, overrides \\ %{}) do
    draft("UC", handle, Map.merge(%{"title" => title, "text" => Enum.map_join(steps, fn {k, t} -> "#{k}. #{t}\n" end),
                                    "sections" => for({k, t} <- steps, do: %{"kind" => "Step", "key" => k, "text" => t})}, overrides))
  end

  defp move(to, sections, successor, moved_to, overrides \\ %{}) do
    edge = Map.merge(%{"to" => to, "rel" => "CITES", "sections" => sections, "from" => "2"}, overrides)
    %{"record" => "UC-2", "edge" => edge, "successor" => successor, "sections" => moved_to}
  end

  defp become_one!(w, moves \\ [move("UC-1", ["3"], "?renew2", ["5"]), move("UC-1", ["4"], "?renew2", ["5"])]) do
    steps = [{"5", "The library refuses a reserved book."}, {"6", "The library tells the borrower."}]
    {:ok, %{proposal: p, version: made, ids: %{"?renew2" => "UC-3"}}} = propose(w, use_case("?renew2", "Renew a loan", steps, %{"supersedes" => ["UC-1"]}), moves: moves)
    {:ok, %{version: agreed}} = agree(w, p)
    %{made: made, agreed: agreed}
  end

  defp move_on!(w) do
    successor = use_case("?renew3", "Renew a loan", [{"1", "The library refuses a reserved book."}], %{"supersedes" => ["UC-3"]})
    {:ok, %{proposal: p, ids: %{"?renew3" => "UC-4"}}} = propose(w, successor, moves: [move("UC-3", ["5"], "?renew3", ["1"])])
    {:ok, %{version: agreed}} = agree(w, p)
    agreed
  end

  defp held(conn, opts \\ []), do: for(e <- Reads.cites(conn, "UC-2", opts), do: {e["from"], e["rel"], e["to"], e["sections"]})

  defp both, do: [{"2", "CITES", "UC-1", ["3"]}, {"2", "CITES", "UC-1", ["4"]}]

  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
  test "two edges moved to one section are held once, and the text is rewritten where it cites each", %{writer: w, conn: c} do
    assert held(c) == both()
    become_one!(w)
    assert held(c) == [{"2", "CITES", "UC-3", ["5"]}], "step 2 holds one edge to UC-3 §5"

    # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-3 §5]] and [[UC-3 §5]] say.\n"},
                   sections: [%{"text" => "A reserved book is refused, as [[UC-3 §5]] and [[UC-3 §5]] say."}]}} = Reads.show(c, "UC-2")

    # ADR-191 §Decision: Keep a node for each move of an edge
    assert_match [%{"was" => ["3"]}, %{"was" => ["4"]}] =
             rows!(c, "MATCH (:Record {id: 'UC-2'})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m.edge_sections AS was ORDER BY m.order"),
           "each move is kept on a node of its own"
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  # BR-316 §8: A file or object is read in any case or order only where this rule says
  test "two edges moved to the same two sections, given in two orders, are held once", %{writer: w, conn: c} do
    become_one!(w, [move("UC-1", ["3"], "?renew2", ["5", "6"]), move("UC-1", ["4"], "?renew2", ["6", "5"])])
    assert held(c) == [{"2", "CITES", "UC-3", ["5", "6"]}]
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  # DD-67: Edge
  test "two edges moved to two sections of one record are two edges", %{writer: w, conn: c} do
    become_one!(w, [move("UC-1", ["3"], "?renew2", ["6"]), move("UC-1", ["4"], "?renew2", ["5"])])
    assert held(c) == [{"2", "CITES", "UC-3", ["5"]}, {"2", "CITES", "UC-3", ["6"]}]
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "the edges of one step to two UL terms that one UL term supersedes are held once, and both are read as of before", %{writer: w, conn: c} do
    seed_bounded_context(c)
    said = "The library ends the [[?loan][loan]] or the [[?lending][lending]]."
    uses = for to <- ["?loan", "?lending"], do: %{"to" => to, "rel" => "USES", "from" => "1"}
    drafts = [term("?loan", %{"title" => "Loan"}), term("?lending", %{"title" => "Lending"}), Map.put(use_case("?end", "End a loan", [{"1", said}]), "cites", uses)]
    %{"?loan" => loan, "?lending" => lending, "?end" => ending} = standing!(w, drafts)

    moves = for to <- [loan, lending], do: %{"record" => ending, "edge" => %{"to" => to, "rel" => "USES", "sections" => [], "from" => "1"}, "successor" => "?one", "sections" => []}
    {:ok, %{proposal: p, version: made, ids: %{"?one" => one}}} = propose(w, term("?one", %{"title" => "Loan", "supersedes" => [loan, lending]}), moves: moves)
    {:ok, _} = agree(w, p)

    assert [%{"to" => ^one, "from" => "1", "rel" => "USES"}] = Reads.cites(c, ending)
    assert [%{"to" => ^loan}, %{"to" => ^lending}] = Reads.cites(c, ending, as_of: made)
    assert [%{"from" => ^ending}] = Reads.uses(c, lending, as_of: made)
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "as of before the acceptance each read gives both edges, and the text, as they stood", %{writer: w, conn: c} do
    before = %{cites: Reads.cites(c, "UC-2"), cited_by: Reads.cited_by(c, "UC-1"), context: Reads.context(c, "UC-2"), led: Reads.led_to_by(c, "UC-1")}
    %{made: made, agreed: agreed} = become_one!(w)

    assert Reads.cites(c, "UC-2", as_of: made) == before.cites
    assert Reads.cited_by(c, "UC-1", as_of: made) == before.cited_by
    assert Reads.cited_by(c, "UC-1", as_of: made, all: true) == before.cited_by
    assert Reads.cited_by(c, "UC-3", as_of: made, all: true) == []
    assert Reads.context(c, "UC-2", as_of: made) == before.context
    assert Reads.led_to_by(c, "UC-1", as_of: made) == before.led
    assert {:ok, %{record: %{"text" => text}, cites: cites}} = Reads.show(c, "UC-2", as_of: made)
    assert {text, cites} == {"2. " <> @said <> "\n", before.cites}
    assert held(c, as_of: agreed) == [{"2", "CITES", "UC-3", ["5"]}]
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  # UI-178: The reply that says what a check of the citations finds
  test "check citations as of before the acceptance names both edges to a record that no longer stood", %{writer: w, conn: c} do
    %{made: made} = become_one!(w)
    rows!(c, "MATCH (:Record {id: 'UC-1'})-[:STATUS_CHANGE]->(s:StatusChange {status: 'Superseded'}) SET s.at = datetime($at)", %{at: made})
    assert [%{"to" => "UC-1", "sections" => ["3"]}, %{"to" => "UC-1", "sections" => ["4"]}] = Reads.check_citations(c, as_of: made)
  end

  # BR-322 §2: A read with Cypher finds only records that stand, unless asked for all
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "a read with Cypher as of before the acceptance finds both edges, of all the records too, and now finds one", %{writer: w, conn: c} do
    %{made: made} = become_one!(w)
    asked = "MATCH (:Record {id: 'UC-2'})-[:HAS_SECTION]->(s:Section)-[e:CITES]->(t:Record) RETURN t.id AS to, e.sections AS sections, s.text AS text ORDER BY to, sections"
    stood = {:ok, for(section <- ["3", "4"], do: %{"to" => "UC-1", "sections" => [section], "text" => @said})}

    assert Reads.read(c, asked, %{}, as_of: made) == stood
    assert Reads.read(c, asked, %{}, as_of: made, all: true) == stood
    assert {:ok, [%{"to" => "UC-3", "sections" => ["5"]}]} = Reads.read(c, asked)
    assert_match {:ok, [%{"to" => "UC-3", "sections" => ["5"]}]} = Reads.read(c, asked), "a read leaves the edge held once"
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "the one edge is moved on by one move, and as of before each acceptance the edges are as they stood", %{writer: w, conn: c} do
    %{made: made, agreed: agreed} = become_one!(w)
    on = move_on!(w)

    assert held(c) == [{"2", "CITES", "UC-4", ["1"]}]
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-4 §1]] and [[UC-4 §1]] say.\n"}}} = Reads.show(c, "UC-2")
    assert held(c, as_of: on) == held(c)
    assert held(c, as_of: agreed) == [{"2", "CITES", "UC-3", ["5"]}]
    assert held(c, as_of: made) == both()

    for {version, said} <- [{agreed, "2. A reserved book is refused, as [[UC-3 §5]] and [[UC-3 §5]] say.\n"}, {made, "2. " <> @said <> "\n"}] do
      assert {:ok, %{record: %{"text" => ^said}}} = Reads.show(c, "UC-2", as_of: version)
      asked = "MATCH (r:Record {id: 'UC-2'})-[:HAS_SECTION]->()-[e:CITES]->(:Record) RETURN r.text AS text, count(e) AS edges"
      assert Reads.read(c, asked, %{}, as_of: version) == {:ok, [%{"text" => said, "edges" => length(held(c, as_of: version))}]}
    end
  end
end
