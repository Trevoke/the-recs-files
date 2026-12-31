defmodule RecsService.EdgeMovesProposeTest do
  use RecsService.RelateCase, async: false

  @rule "a_move_of_an_edge_acts_on_a_standing_record"

  alias RecsService.Reads

  defp held(c, p),
    do: rows!(c, """
        MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
        RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
               m.successor AS successor, m.sections AS sections ORDER BY h.order
        """, %{p: p})

  # DD-64: Proposal
  # DD-58: Edge move
  test "the proposal holds each move, its successor by the identifier drawn", %{writer: w, conn: c} do
    _ = library!(w)
    # IO-197: The service's answer to a record change
    assert {:ok, %{proposal: "TRF-2", ids: %{"?renew2" => "UC-3"}}} = propose(w, renew_successor(), moves: [return_move()])
    # DD-55: Handle
    assert [%{"record" => "UC-2", "rel" => "CITES", "from" => "2", "to" => "UC-1", "edge_sections" => ["4"],
              "successor" => "UC-3", "sections" => ["5"]}] = held(c, "TRF-2")
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "nothing moves while the proposal is open", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    assert [%{"to" => "UC-1", "sections" => ["4"]}] = Reads.cites(c, "UC-2")
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"}}} = Reads.show(c, "UC-2")
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # DD-58: Edge move
  # IO-197: The service's answer to a record change
  test "a move of an edge the record does not hold is malformed", %{writer: w} do
    _ = library!(w)
    assert {:malformed, [%{at: "change.moves[0].edge"}]} =
             propose(w, renew_successor(), moves: [return_move(%{"edge" => %{"to" => "UC-1", "sections" => ["3"], "from" => "2"}})])
  end

  # BR-321: A proposal moves each standing record's edge to what it supersedes
  # UI-155 §2: The reply that says why a write rule refused a record change
  # IO-197 §refused: The service's answer to a record change
  test "a move of an edge of a record of an open proposal is refused, naming the edge and the move", %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, draft("UC", "?lend", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                                 "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "1"}]}))
    {answer, refusals} = propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "1"}})])
    assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"

    assert [%{rule: @rule, rows: [%{"record" => "UC-3", "section" => "1", "rel" => "CITES", "to" => "UC-1", "edge_sections" => ["4"],
                                    "successor" => "?renew2", "sections" => ["5"], "status" => "Proposed"}]}] = refusals
  end

  # BR-321 §10: A proposal moves each standing record's edge to what it supersedes
  # UI-155 §2: The reply that says why a write rule refused a record change
  test "a move of an edge of a withdrawn use case is refused, naming the edge and the move", %{writer: w} do
    _ = library!(w)
    %{"?return2" => mara} = standing!(w, draft("UC", "?return2", %{"supersedes" => ["UC-2"]}))

    {answer, refusals} = propose(w, renew_successor(), moves: [return_move()])
    assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"

    assert [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "rel" => "CITES", "to" => "UC-1", "edge_sections" => ["4"],
                                    "successor" => "?renew2", "sections" => ["5"], "status" => "Superseded", "successors" => [^mara]}]}] = refusals
  end

  # BR-321: A proposal moves each standing record's edge to what it supersedes
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  # IO-197: The service's answer to a record change
  test "a move of an edge of a record the same proposal supersedes is malformed", %{writer: w} do
    _ = library!(w)
    assert {:malformed, [%{at: "change.moves[0].record"}]} =
             propose(w, [renew_successor(), draft("UC", "?return2", %{"supersedes" => ["UC-2"]})], moves: [return_move()])
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-197 §malformed: The service's answer to a record change
  test "a move of an edge of a record the store lacks is malformed", %{writer: w} do
    _ = library!(w)
    assert {:malformed, [%{at: "change.moves[0].record"}]} = propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-99"})])
  end

  # BR-209 §2: A successor replaces only a standing record
  # UC-310 §2a, §2a1: Send a proposal
  # IO-197 §refused: The service's answer to a record change
  test "a proposal is refused where another superseded its record and moved the edge it moves, naming that successor", %{writer: w} do
    _ = library!(w)
    %{"?renew2" => mara} = standing!(w, renew_successor(), moves: [return_move()])

    {answer, refusals} = propose(w, renew_successor(), moves: [return_move()])
    assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"

    assert %{rows: [%{"record" => "?renew2", "superseded" => "UC-1", "status" => "Superseded", "successors" => [^mara]}]} =
             Enum.find(refusals, &(&1.rule == "supersedes_standing"))
  end

  # BR-209 §2: A successor replaces only a standing record
  # UC-310 §2a, §2a1: Send a proposal
  test "a proposal is refused where another superseded its record and the one whose edge it moves", %{writer: w} do
    _ = library!(w)
    return = draft("UC", "?return2", %{"supersedes" => ["UC-2"]})
    _ = standing!(w, [renew_successor(), return])

    {answer, refusals} = propose(w, renew_successor(), moves: [return_move()])
    assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"
    assert Enum.any?(refusals, &(&1.rule == "supersedes_standing")), "the refusal names the rule on a record that no longer stands"
  end

  # BR-223: No citation joins a missing record or section
  # IO-197: The service's answer to a record change
  # UI-170 §5: The reply recs-db gives when the service refuses a record change
  test "a move to a section its successor lacks is refused", %{writer: w} do
    _ = library!(w)
    assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "UC-2", "section" => "2", "referenced" => "?renew2", "referenced_section" => "9"}]}]} =
             propose(w, renew_successor(), moves: [return_move(%{"sections" => ["9"]})])
  end

  # UC-310 §var 2: Send a proposal
  test "a dry run holds no move", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, %{dry_run: true}} = propose(w, renew_successor(), moves: [return_move()], dry_run: true)
    # IO-197: The service's answer to a record change
    assert [] = rows!(c, "MATCH (m:EdgeMove) RETURN m", %{})
  end

  # IO-230: A proposal as sent to the service
  test "a move of an edge the whole record holds has no from", %{writer: w, conn: c} do
    _ = standing!(w, [
      draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. x\n", "sections" => [%{"kind" => "Step", "key" => "4", "text" => "x"}]}),
      draft("UC", "?return", %{"title" => "Return a book", "cites" => [%{"to" => "?renew", "sections" => ["4"]}]})
    ])

    move = return_move(%{"edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"]}})
    assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [move])
    assert [%{"record" => "UC-2", "from" => nil, "to" => "UC-1"}] = held(c, "TRF-2")
  end

  defp return_citing_two_steps!(w) do
    standing!(w, [
      draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "3. x\n4. y\n",
                              "sections" => [%{"kind" => "Step", "key" => "3", "text" => "x"}, %{"kind" => "Step", "key" => "4", "text" => "y"}]}),
      draft("UC", "?return", %{"title" => "Return a book", "text" => "2. z\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => "z"}],
                               "cites" => [%{"to" => "?renew", "sections" => ["3", "4"], "from" => "2"}]})
    ])
  end

  defp move_of_steps(sections),
    do: return_move(%{"edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => sections, "from" => "2"}})

  # BR-316 §8: A file or object is read in any case or order only where this rule says
  test "a move names the held edge's sections in any order", %{writer: w, conn: c} do
    _ = return_citing_two_steps!(w)
    assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [move_of_steps(["4", "3"])])
    assert [%{"edge_sections" => ["4", "3"]}] = held(c, "TRF-2")
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-68 §v4: Proposed record
  test "a proposal, or a revision, one of whose records holds an edge twice is malformed, and nothing is written", %{writer: w, conn: c} do
    library!(w)
    step = "A reserved book is refused, as [[UC-1 §4]] says."
    cite = %{"to" => "UC-1", "sections" => ["4"], "from" => "2"}
    held = draft("UC", "?hold", %{"title" => "Hold a book", "text" => "2. #{step}\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}], "cites" => [cite]})
    twice = %{"cites" => [cite, cite]}
    refused = {:malformed, [%{at: "change.records[0].cites[1]", problem: "no edge is held twice"}]}

    assert propose(w, Map.merge(held, twice)) == refused, "the proposal is refused"
    assert Reads.show(c, "UC-3") == :not_found, "no record is written"

    assert {:ok, %{proposal: "TRF-2", ids: %{"?hold" => "UC-3"}}} = propose(w, held), "the same record with the edge once is proposed"
    revised = held |> Map.delete("handle") |> Map.merge(%{"id" => "UC-3", "title" => "Reserve a book"}) |> Map.merge(twice)
    assert revise(w, "TRF-2", %{"records" => [revised]}) == refused, "the revision is refused"
    assert {:ok, %{record: %{"title" => "Hold a book"}, cites: [_]}} = Reads.show(c, "UC-3"), "the proposed record is as it was"
  end

  # BR-316 §9: A file or object is read in any case or order only where this rule says
  # DD-64 §v7: Proposal
  # IO-197: The service's answer to a record change
  test "two moves of one edge that name its sections in two orders are malformed, and nothing is written", %{writer: w, conn: c} do
    _ = return_citing_two_steps!(w)

    assert propose(w, renew_successor(), moves: [move_of_steps(["3", "4"]), move_of_steps(["4", "3"])]) ==
             {:malformed, [%{at: "change.moves[1]", problem: "no edge is moved twice"}]}

    assert rows!(c, "MATCH (p:Proposal {id: 'TRF-2'}) RETURN p.id AS id", %{}) == []
    assert Reads.show(c, "UC-3") == :not_found
  end

  # DD-64: Proposal
  test "two moves in one proposal are held in order", %{writer: w, conn: c} do
    _ = standing!(w, [
      draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. x\n", "sections" => [%{"kind" => "Step", "key" => "4", "text" => "x"}]}),
      draft("UC", "?return", %{"title" => "Return a book", "text" => "2. z\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => "z"}],
                               "cites" => [%{"to" => "?renew", "sections" => ["4"], "from" => "2"}]}),
      draft("UC", "?lend", %{"title" => "Lend a book", "text" => "1. z\n", "sections" => [%{"kind" => "Step", "key" => "1", "text" => "z"}],
                             "cites" => [%{"to" => "?renew", "sections" => ["4"], "from" => "1"}]})
    ])

    second = return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "1"}})
    assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [return_move(), second])
    assert [%{"record" => "UC-2"}, %{"record" => "UC-3"}] = held(c, "TRF-2")
  end
end
