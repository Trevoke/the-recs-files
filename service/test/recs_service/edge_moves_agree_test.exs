defmodule RecsService.EdgeMovesAgreeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    :ok
  end

  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "agreeing moves the edge to the successor's sections", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-3", "sections" => ["5"], "from" => "2", "rel" => "CITES"}] = Reads.cites(c, "UC-2")
  end

  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "agreeing rewrites the text where it cites the edge", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")

    assert {:ok,
            %{
              record: %{"text" => "2. A reserved book is refused, as [[UC-3 §5]] says.\n"},
              sections: [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}]
            }} = Reads.show(c, "UC-2")
  end

  # BR-225 §1: A proposal moves each standing record's edge to what it supersedes
  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
  # IO-164: An edge in a record's text
  # IO-107: A block in a record's text
  test "agreeing rewrites the text where it cites an edge whose section holds a tab", %{writer: w, conn: c} do
    step = "A reserved book is refused, as [[?lend §4\t]] says."

    drafts = [
      draft("UC", "?lend", %{"title" => "Lend a book", "text" => "4\t. x\n", "sections" => [%{"kind" => "Step", "key" => "4\t", "text" => "x"}]}),
      draft("UC", "?hold", %{"title" => "Hold a book", "text" => "2. #{step}\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}],
                             "cites" => [%{"to" => "?lend", "sections" => ["4\t"], "from" => "2"}]})
    ]

    %{"?lend" => lend, "?hold" => hold, "?use-case" => use_case} = standing!(w, drafts ++ use_case_leading_to(drafts))
    successor = draft("UC", "?lend2", %{"title" => "Lend a book", "supersedes" => [lend], "text" => "5. x\n", "sections" => [%{"kind" => "Step", "key" => "5", "text" => "x"}]})
    move = %{"record" => hold, "edge" => %{"to" => lend, "rel" => "CITES", "sections" => ["4\t"], "from" => "2"}, "successor" => "?lend2", "sections" => ["5"]}

    # UC-221 §2: Send a proposal
    assert {:ok, %{proposal: p, ids: %{"?lend2" => lend2}}} = propose(w, successor, moves: [move, leading_move(use_case, lend, "?lend2")]), "the service makes the proposal holding the move"
    # UC-194 §5: Agree to a proposal
    assert {:ok, _} = agree(w, p), "the service accepts the proposal"

    {:ok, %{record: %{"text" => text}, sections: [%{"text" => section}]}} = Reads.show(c, hold)
    # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
    # IO-164: An edge in a record's text
    assert text == "2. A reserved book is refused, as [[#{lend2} §5]] says.\n", "the record's text cites #{lend2} §5 in place of #{lend} §4 and its tab"
    # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
    # IO-164: An edge in a record's text
    assert section == "A reserved book is refused, as [[#{lend2} §5]] says.", "the step cites #{lend2} §5 in place of #{lend} §4 and its tab"
    # BR-225 §1: A proposal moves each standing record's edge to what it supersedes
    assert [%{"to" => ^lend2, "sections" => ["5"], "from" => "2"} | _] = Reads.cites(c, hold), "the edge names #{lend2} §5"
  end

  # ADR-96 §Decision: Keep a node for each move of an edge, with what the edge named before and the text it rewrote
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

  # ADR-110 §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "the record whose edge moved takes no successor, and check citations no longer lists it", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-2")
    assert [] = Reads.check_citations(c)
  end

  # UC-109 §6: Agree to a proposal
  test "what now needs attention leaves out the moved edge", %{writer: w} do
    assert {:ok, %{attention: []}} = agree(w, "TRF-2")
  end

  # BR-70 §4: A proposal's records rest only on standing records and on one another
  test "an edge of a record of another open proposal is not moved", %{writer: w, conn: c} do
    {:ok, _} =
      propose(
        w,
        draft("UC", "?lend", %{
          "sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
          "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "1"}]
        })
      )

    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-4")
  end

  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "a term's edge to its bounded context moves to the bounded context's successor", %{writer: w, conn: c} do
    loan = draft("UL", "?loan", %{"cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]})
    _ = standing!(w, [draft("BC", "?bc"), loan | use_case_leading_to([loan])])

    {:ok, %{proposal: p}} =
      propose(w, draft("BC", "?bc2", %{"supersedes" => ["BC-1"]}),
        moves: [%{"record" => "UL-1", "edge" => %{"to" => "BC-1", "rel" => "BELONGS_TO"}, "successor" => "?bc2"}]
      )

    {:ok, _} = agree(w, p)
    assert [%{"to" => "BC-2", "rel" => "BELONGS_TO"}] = Reads.cites(c, "UL-1")
  end

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # ADR-96 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote
  test "an imports edge moves to the successor, and its citation in the text with it", %{writer: w, conn: c} do
    ids = standing!(w, [draft("DD", "?base") | use_case_leading_to([draft("DD", "?base")])])
    base = ids["?base"]
    text = "[[#{base}]]\n#+begin_src lean\n/-- A. -/\nstructure A where\n  x : Nat\n#+end_src\n"
    importing = draft("DD", "?importer", %{"text" => text, "cites" => [%{"to" => base, "rel" => "IMPORTS"}]})
    importer = standing!(w, [importing | use_case_leading_to([importing])])["?importer"]

    {:ok, %{ids: new, version: made}} =
      propose(w, draft("DD", "?base2", %{"supersedes" => [base]}),
        moves: [%{"record" => importer, "edge" => %{"to" => base, "rel" => "IMPORTS"}, "successor" => "?base2"},
                leading_move(ids["?use-case"], base, "?base2")]
      )

    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?base2"]))
    base2 = new["?base2"]
    assert [%{"to" => ^base2, "rel" => "IMPORTS"}] = Reads.cites(c, importer)
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, importer)
    assert now == String.replace(text, "[[#{base}]]", "[[#{base2}]]")
    assert {:ok, %{record: %{"text" => ^text}}} = Reads.show(c, importer, as_of: made)
  end

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # ADR-96 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote
  test "a uses edge moves to the term's successor, and its citation in the text keeps its words", %{writer: w, conn: c} do
    bc = standing!(w, [draft("BC", "?bc") | use_case_leading_to([draft("BC", "?bc")])])["?bc"]
    belongs = [%{"to" => bc, "rel" => "BELONGS_TO"}]
    lending = draft("UL", "?lend", %{"title" => "Lend", "cites" => belongs})
    lent = standing!(w, [lending | use_case_leading_to([lending])])
    lend = lent["?lend"]
    text = "The library [[#{lend}][lent]] the book to Ola on 1 October.\n"
    loaning = draft("UL", "?loan", %{"title" => "Loan", "text" => text, "cites" => belongs ++ [%{"to" => lend, "rel" => "USES"}]})
    loan = standing!(w, [loaning | use_case_leading_to([loaning])])["?loan"]

    {:ok, %{ids: new, version: made}} =
      propose(w, draft("UL", "?lend2", %{"title" => "Lend", "supersedes" => [lend], "cites" => belongs}),
        moves: [%{"record" => loan, "edge" => %{"to" => lend, "rel" => "USES"}, "successor" => "?lend2"},
                leading_move(lent["?use-case"], lend, "?lend2")]
      )

    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?lend2"]))
    lend2 = new["?lend2"]
    assert [%{"to" => ^lend2, "rel" => "USES"}] = Enum.filter(Reads.cites(c, loan), &(&1["rel"] == "USES"))
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, loan)
    assert now == "The library [[#{lend2}][lent]] the book to Ola on 1 October.\n"
    assert {:ok, %{record: %{"text" => ^text}}} = Reads.show(c, loan, as_of: made)
  end

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text
  test "a proposed term's text keeps the words of a described edge to a term of the same proposal", %{writer: w, conn: c} do
    ids =
      standing!(w, [
        draft("BC", "?bc"),
        draft("UL", "?quote", %{"title" => "Quote", "cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]}),
        draft("UL", "?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[?quote][quote]] can be accepted.\n",
                                 "cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}, %{"to" => "?quote", "rel" => "USES"}]})
        | use_case_leading_to([draft("UL", "?expiry")])
      ])

    quote = ids["?quote"]
    assert {:ok, %{record: %{"text" => text}}} = Reads.show(c, ids["?expiry"])
    assert text == "The last day on which a [[#{quote}][quote]] can be accepted.\n"
  end

  # UC-91 §2: Abandon a proposal
  test "abandoning the proposal moves nothing", %{writer: w, conn: c} do
    {:ok, _} = abandon(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-2")
  end

  # UC-109 §5: Agree to a proposal
  test "an agreement whose held edge is gone is refused, and nothing is moved", %{writer: w, conn: c} do
    _ = rows!(c, "MATCH (:Record {id: 'UC-2'})-[:HAS_SECTION]->(:Section {key: '2'})-[e:CITES]->(:Record {id: 'UC-1'}) DELETE e")
    assert {:malformed, [%{at: "proposal.moves[0]"}]} = agree(w, "TRF-2")
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"}}} = Reads.show(c, "UC-2")
    assert [] = rows!(c, "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN m")
  end

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # ADR-96 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote
  test "a move rewrites the edge in the text outside the section that holds it, and a read before gives it as it stood", %{writer: w, conn: c} do
    ruled = standing!(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
    rule = ruled["?rule"]
    steps = [%{"kind" => "Step", "key" => "7", "text" => "The agent drafts."}, %{"kind" => "Step", "key" => "8", "text" => "The agent gives."}]
    text = "7. The agent drafts.\n8. The agent gives.\n\n** Business rules\n- 7, 8: [[#{rule}]]\n"
    cites = [%{"to" => rule, "from" => "7"}, %{"to" => rule, "from" => "8"}]
    holder = standing!(w, draft("UC", "?holder", %{"text" => text, "sections" => steps, "cites" => cites}))["?holder"]

    moves = for from <- ["7", "8"], do: %{"record" => holder, "edge" => %{"to" => rule, "rel" => "CITES", "from" => from}, "successor" => "?rule2"}
    moves = moves ++ [leading_move(ruled["?use-case"], rule, "?rule2")]
    {:ok, %{ids: new, version: made}} = propose(w, draft("BR", "?rule2", %{"supersedes" => [rule]}), moves: moves)
    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?rule2"]))

    rule2 = new["?rule2"]
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, holder)
    assert now == String.replace(text, "[[#{rule}]]", "[[#{rule2}]]")
    assert {:ok, %{record: %{"text" => ^text}}} = Reads.show(c, holder, as_of: made)
  end

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  test "a section's edge moved leaves the citation outside the sections where the record holds a whole-record edge of the same record", %{writer: w, conn: c} do
    ruled = standing!(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
    rule = ruled["?rule"]
    steps = [%{"kind" => "Step", "key" => "7", "text" => "The agent drafts."}]
    text = "7. The agent drafts.\n\n** Business rules\n- 7: [[#{rule}]]\n"
    cites = [%{"to" => rule, "from" => "7"}, %{"to" => rule}]
    holder = standing!(w, draft("UC", "?holder", %{"text" => text, "sections" => steps, "cites" => cites}))["?holder"]

    moves = [
      %{"record" => holder, "edge" => %{"to" => rule, "rel" => "CITES", "from" => "7"}, "successor" => "?rule2"},
      %{"record" => holder, "edge" => %{"to" => rule, "rel" => "CITES"}, "successor" => "?rule2"},
      leading_move(ruled["?use-case"], rule, "?rule2")
    ]

    {:ok, %{ids: new}} = propose(w, draft("BR", "?rule2", %{"supersedes" => [rule]}), moves: moves)
    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?rule2"]))

    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, holder)
    assert now == String.replace(text, "[[#{rule}]]", "[[#{new["?rule2"]}]]")

    assert [%{"from" => "7", "n" => 0}, %{"from" => nil, "n" => 1}] =
             rows!(c, "MATCH (:Record {id: $id})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m.from AS from, size(m.cited) AS n ORDER BY m.from", %{id: holder})
  end

  # ADR-96 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote
  test "two moves of one record in one agreement are made and undone", %{writer: w, conn: c} do
    ids =
      standing!(w, [
        draft("UC", "?a", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}]}),
        draft("UC", "?b", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "b"}]}),
        draft("UC", "?x", %{
          "text" => "1. See [[?a §1]].\n2. See [[?b §1]].\n",
          "sections" => [%{"kind" => "Step", "key" => "1", "text" => "See [[?a §1]]."}, %{"kind" => "Step", "key" => "2", "text" => "See [[?b §1]]."}],
          "cites" => [%{"to" => "?a", "sections" => ["1"], "from" => "1"}, %{"to" => "?b", "sections" => ["1"], "from" => "2"}]
        })
      ])

    {a, b, x} = {ids["?a"], ids["?b"], ids["?x"]}
    {:ok, %{ids: new}} = propose(w, [draft("UC", "?a2", %{"supersedes" => [a], "sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}]}),
                                      draft("UC", "?b2", %{"supersedes" => [b], "sections" => [%{"kind" => "Step", "key" => "1", "text" => "b"}]})],
                                 moves: [%{"record" => x, "edge" => %{"to" => a, "rel" => "CITES", "sections" => ["1"], "from" => "1"}, "successor" => "?a2", "sections" => ["1"]},
                                         %{"record" => x, "edge" => %{"to" => b, "rel" => "CITES", "sections" => ["1"], "from" => "2"}, "successor" => "?b2", "sections" => ["1"]}])

    {:ok, shown} = Reads.show(c, x)
    before = %{text: shown.record["text"], sections: shown.sections}
    edges_before = Reads.cites(c, x)
    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?a2"]))

    a2 = new["?a2"]
    b2 = new["?b2"]
    {:ok, now} = Reads.show(c, x)
    assert now.record["text"] == "1. See [[#{a2} §1]].\n2. See [[#{b2} §1]].\n"
    assert [%{"to" => ^a2, "from" => "1"}, %{"to" => ^b2, "from" => "2"}] = Reads.cites(c, x)

    moves =
      rows!(c, "MATCH (:Record {id: $id})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m {.*, at: toString(m.at)} AS m", %{id: x})
      |> Enum.map(& &1["m"])

    assert length(moves) == 2
    record = %{text: now.record["text"], sections: now.sections, fields: %{}}
    {edges, back} = RecsService.EdgeMoves.undo(Reads.cites(c, x), record, moves, "2000-01-01T00:00:00Z")
    assert back.text == before.text
    assert Enum.map(back.sections, & &1["text"]) == Enum.map(before.sections, & &1["text"])
    assert Enum.map(edges, &{&1["to"], &1["sections"], &1["from"]}) == Enum.map(edges_before, &{&1["to"], &1["sections"], &1["from"]})
  end

  @rule "a_move_of_an_edge_acts_on_a_standing_record"

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "Mara's successor of the record agreed first: the acceptance is refused, naming it, and nothing is written", %{writer: w, conn: c} do
    {:ok, %{proposal: mara}} =
      propose(
        w,
        draft("UC", "?return2", %{
          "title" => "Return a book",
          "supersedes" => ["UC-2"],
          "sections" => [%{"kind" => "Step", "key" => "2", "text" => "x"}],
          "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}]
        })
      )

    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused,
            [
              %{rule: @rule, rows: [%{"record" => "UC-2", "status" => "Superseded", "version" => ^v, "successors" => [_]}]},
              %{rule: "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes",
                rows: [%{"record" => "UC-4", "section" => "2", "rel" => "CITES", "superseded" => "UC-1", "sections" => ["4"], "successors" => ["UC-3"]}]}
            ]} = agree(w, "TRF-2")

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-1")
    assert [] = rows!(c, "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN m", %{})
    assert [%{"s" => "Proposed"}] = rows!(c, "MATCH (:Proposal {id: 'TRF-2'})-[:PROPOSES]->(:Record {id: 'UC-3'}) RETURN 'Proposed' AS s")
    assert [] = rows!(c, "MATCH (:Proposal {id: 'TRF-2'})-[:STATUS_CHANGE]->(s:StatusChange) RETURN s")
    assert [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  # UC-109 §5a: Agree to a proposal
  test "two proposals hold the move of one edge: the second agreed is refused by the rules, not malformed", %{writer: w} do
    {:ok, %{proposal: second}} = propose(w, renew_successor(%{"title" => "Renew a loan again"}) |> Map.put("handle", "?renew3"), moves: [return_move(%{"successor" => "?renew3"})])
    {:ok, %{version: v}} = agree(w, "TRF-2")

    assert {:refused, [%{rule: "supersedes_standing", rows: [%{"superseded" => "UC-1", "status" => "Superseded", "version" => ^v}]}]} =
             agree(w, second)
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "the record retired first: the acceptance is refused, naming the retirement and its reason", %{writer: w} do
    :ok = retire!(w, "UC-2", "Returns are taken at the desk.")

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "UC-2", "status" => "Retired", "reason" => "Returns are taken at the desk.", "successors" => []}]}]} =
             agree(w, "TRF-2")
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for {id, n} <- Enum.with_index(~w(UL-10 BR-12 UL-9 UC-11), 1), do: seed_record(c, id, id |> String.split("-") |> hd(), n)

    rows = rule_rows(c, @rule, %{"moves" => for(id <- ~w(UL-10 BR-12 UL-9 UC-11), do: %{"record" => id}), "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end

  test "a row lists the successors in the order of their identifiers", %{conn: c} do
    seed_record(c, "ADR-9", "ADR", 1)
    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

    rows = rule_rows(c, @rule, %{"moves" => [%{"record" => "ADR-9"}], "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["successors"]) == [~w(UL-9 UL-10 UC-11 BR-12)],
           "the row lists the successors UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end

  defp trf(c, record) do
    [%{"p" => p}] = rows!(c, "MATCH (q:Proposal)-[:PROPOSES]->(:Record {id: $id}) RETURN q.id AS p", %{id: record})
    String.trim_leading(p, "TRF-")
  end
end
