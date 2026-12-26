defmodule RecsService.EdgeMovesReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, %{version: made}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, %{version: agreed}} = agree(w, "TRF-2")
    %{made: made, agreed: agreed}
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "show as of before the agreement gives the edge and the text as they stood", %{conn: c, made: made} do
    assert {:ok,
            %{
              record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"},
              sections: [%{"text" => "A reserved book is refused, as [[UC-1 §4]] says."}],
              cites: [%{"to" => "UC-1", "sections" => ["4"], "title" => "Renew a loan"}]
            }} = Reads.show(c, "UC-2", as_of: made)
  end

  # BR-225 §1: A proposal moves each standing record's edge to what it supersedes
  # ADR-195 §Consequences: Move an edge to a superseded record's successor, in place
  test "show now gives the moved edge", %{conn: c} do
    assert {:ok, %{cites: [%{"to" => "UC-3", "sections" => ["5"]}]}} = Reads.show(c, "UC-2")
  end

  # BR-225 §1: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "cited-by follows the edge as it stood", %{conn: c, made: made} do
    assert [%{"from" => "UC-2"}] = Reads.cited_by(c, "UC-1", as_of: made)
    assert [] = Reads.cited_by(c, "UC-1", all: true)
    assert [] = Reads.cited_by(c, "UC-3", as_of: made, all: true)
    assert [%{"from" => "UC-2", "sections" => ["5"]}] = Reads.cited_by(c, "UC-3")
  end

  # BR-225 §1: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "check citations as of the agreement lists nothing for the moved edge", %{conn: c, agreed: agreed} do
    assert [] = Reads.check_citations(c, as_of: agreed)
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "context as of before the agreement shows the record the edge named then", %{conn: c, made: made} do
    assert {:ok, %{cited: [%{"id" => "UC-1"}]}} = Reads.context(c, "UC-2", as_of: made)
  end

  # BR-225 §1: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "a read as of a version after every move reads no move", %{conn: c, agreed: agreed} do
    assert {:ok, %{cites: [%{"to" => "UC-3"}]}} = Reads.show(c, "UC-2", as_of: agreed)
  end
end

defmodule RecsService.EdgeOrderReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @held [
    {"1a", "CITES", "BR-10"},
    {"10", "CITES", "ADR-1"},
    {"2", "CITES", "PERF-1"},
    {"2", "CITES", "ADR-1"},
    {nil, "CITES", "ADR-1"},
    {"2", "USES", "UL-1"},
    {"2", "CITES", "BR-10"},
    {"2", "CITES", "DD-1"},
    {"10", "CITES", "UI-1"},
    {"2", "CITES", "SG-1"},
    {"2", "CITES", "BR-9"},
    {nil, "CITES", "BR-9"},
    {"2", "CITES", "UC-3"},
    {"2", "CITES", "IO-1"},
    {"1a", "USES", "UL-1"},
    {"2", "CITES", "UI-1"},
    {"2", "CITES", "UL-1"},
    {"2", "CITES", "BC-99"},
    {nil, "USES", "UL-1"}
  ]

  setup %{writer: w, conn: c} do
    library!(w, [%{"kind" => "Step", "key" => "10", "text" => "The book is shelved."},
                 %{"kind" => "Extension", "key" => "1a", "text" => "The book is late."}])

    standing!(w, draft("UC", "?hold", %{"title" => "Hold a book"}))
    seed_bounded_context(c)
    for id <- ~w(PERF-1 ADR-1 BR-10 DD-1 UL-1 SG-1 BR-9 IO-1 UI-1), do: seed_standing(c, id)
    :ok
  end

  defp edge(from, rel, to, title \\ "t", sections \\ [], status \\ "Accepted"),
    do: %{"from" => from, "rel" => rel, "to" => to, "title" => title, "sections" => sections, "status" => status}

  defp return_edges(ucs) do
    [edge(nil, "USES", "UL-1"), edge(nil, "CITES", "BR-9"), edge(nil, "CITES", "ADR-1"),
     edge("2", "CITES", "BC-99"), edge("2", "CITES", "UL-1"), edge("2", "USES", "UL-1")] ++
      ucs ++
      [edge("2", "CITES", "BR-9"), edge("2", "CITES", "BR-10"), edge("2", "CITES", "UI-1"), edge("2", "CITES", "SG-1"),
       edge("2", "CITES", "IO-1"), edge("2", "CITES", "DD-1"), edge("2", "CITES", "ADR-1"), edge("2", "CITES", "PERF-1"),
       edge("10", "CITES", "UI-1"), edge("10", "CITES", "ADR-1"),
       edge("1a", "USES", "UL-1"), edge("1a", "CITES", "BR-10")]
  end

  test "a record's edges come the whole record's first, then each section's in the record's order, now and as of a version before a move", %{writer: w, conn: c} do
    for {section, rel, to} <- @held, do: seed_edge(c, "UC-2", section, rel, to)

    stood = return_edges([edge("2", "CITES", "UC-1", "Renew a loan", ["4"]), edge("2", "CITES", "UC-3", "Hold a book")])
    moved = return_edges([edge("2", "CITES", "UC-3", "Hold a book"), edge("2", "CITES", "UC-4", "Renew a loan", ["5"])])

    # UI-147: The reply that lists a record's edges
    assert Reads.cites(c, "UC-2") == stood,
           "cites gives the whole record's edges first, then each section's in the record's order, those of one by identifier"

    # UI-119: The reply that shows a record
    assert {:ok, %{cites: ^stood}} = Reads.show(c, "UC-2"), "show gives a record's edges in the order cites gives them"

    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, %{version: agreed}} = agree(w, p)

    # UI-147: The reply that lists a record's edges
    assert Reads.cites(c, "UC-2", as_of: made) == stood,
           "cites as of a version before a move gives the edges as they stood, in the order it gave them then"

    # UI-119: The reply that shows a record
    assert {:ok, %{cites: ^stood}} = Reads.show(c, "UC-2", as_of: made),
           "show as of a version before a move gives the edges in the order it gave them then"

    # UI-147: The reply that lists a record's edges
    assert Reads.cites(c, "UC-2") == moved, "cites gives the moved edge at the place of the record it now names"

    # UI-147: The reply that lists a record's edges
    assert Reads.cites(c, "UC-2", as_of: agreed) == moved, "cites as of the version of the move gives the same order"

    # UI-119: The reply that shows a record
    assert {:ok, %{cites: ^moved}} = Reads.show(c, "UC-2"), "show gives the moved edge at the place of the record it now names"
  end

  defp citing(from, section, rel, title \\ "t", sections \\ [], status \\ "Accepted"),
    do: %{"from" => from, "title" => title, "kind" => from |> String.split("-") |> hd(), "section" => section, "rel" => rel, "sections" => sections, "status" => status}

  @by_name for section <- ["10", "1a"], to <- ["BR-9", "BR-10"], rel <- ["CALLS", "CITES", "USES"], do: {section, rel, to}

  defp seed_by_name(conn) do
    for {section, to, rels} <- [
          {"10", "BR-10", ["USES", "CITES", "CALLS"]},
          {"10", "BR-9", ["CALLS", "CITES", "USES"]},
          {"1a", "BR-9", ["USES", "CITES", "CALLS"]},
          {"1a", "BR-10", ["CALLS", "CITES", "USES"]}
        ],
        rel <- rels,
        do: seed_edge(conn, "UC-2", section, rel, to)
  end

  # UI-147: The reply that lists a record's edges
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "edges of one section to one record come by the edge's name, now and as of a version before a move", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    seed_by_name(c)

    ordered = for {section, rel, to} <- @by_name, do: edge(section, rel, to)
    stood = [edge("2", "CITES", "UC-1", "Renew a loan", ["4"]) | ordered]
    cited = fn id -> for {section, rel, ^id} <- @by_name, do: citing("UC-2", section, rel, "Return a book") end

    assert Reads.cites(c, "UC-2") == [edge("2", "CITES", "UC-4", "Renew a loan", ["5"]) | ordered],
           "cites gives a section's edges to one record by the edge's name"

    assert Reads.cites(c, "UC-2", as_of: made) == stood,
           "cites as of a version before a move gives a section's edges to one record by the edge's name"

    # UI-119: The reply that shows a record
    assert {:ok, %{cites: ^stood}} = Reads.show(c, "UC-2", as_of: made),
           "show as of a version before a move gives a section's edges to one record by the edge's name"

    for id <- ["BR-9", "BR-10"] do
      # UI-148: The reply that lists the records with an edge to a record
      assert Reads.cited_by(c, id) == cited.(id), "cited-by gives a section's edges to one record by the edge's name"
    end
  end

  # UI-148: The reply that lists the records with an edge to a record
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "cited-by as of a version before a move gives a section's edges to one record by the edge's name, then by the sections they mean", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    for rel <- ["USES", "CITES", "CALLS"], sections <- [["3"], ["1", "2"], [], ["2"], ["1"]], do: seed_edge(c, "UC-2", "10", rel, "UC-1", sections)
    for rel <- ["CALLS", "CITES", "USES"], sections <- [["1"], ["2"], [], ["1", "2"], ["3"]], do: seed_edge(c, "UC-2", "1a", rel, "UC-1", sections)

    ordered =
      for section <- ["10", "1a"], rel <- ["CALLS", "CITES", "USES"], sections <- [[], ["1"], ["1", "2"], ["2"], ["3"]],
          do: citing("UC-2", section, rel, "Return a book", sections)

    assert Reads.cited_by(c, "UC-1", as_of: made) == [citing("UC-2", "2", "CITES", "Return a book", ["4"]) | ordered],
           "cited-by as of a version before a move gives edges to one record by name, then by the sections they mean"
  end

  # UI-147: The reply that lists a record's edges
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "edges of one section, to one record and of one name come by the sections they mean, now and as of a version before a move", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    for sections <- [["3"], ["1", "2"], [], ["2"], ["1"]], do: seed_edge(c, "UC-2", "10", "CITES", "BR-9", sections)

    ordered = for sections <- [[], ["1"], ["1", "2"], ["2"], ["3"]], do: edge("10", "CITES", "BR-9", "t", sections)
    stood = [edge("2", "CITES", "UC-1", "Renew a loan", ["4"]) | ordered]
    cited = for sections <- [[], ["1"], ["1", "2"], ["2"], ["3"]], do: citing("UC-2", "10", "CITES", "Return a book", sections)

    assert Reads.cites(c, "UC-2") == [edge("2", "CITES", "UC-4", "Renew a loan", ["5"]) | ordered],
           "cites gives edges alike but for the sections they mean by those sections"

    assert Reads.cites(c, "UC-2", as_of: made) == stood,
           "cites as of a version before a move gives edges alike but for the sections they mean by those sections"

    # UI-119: The reply that shows a record
    assert {:ok, %{cites: ^stood}} = Reads.show(c, "UC-2", as_of: made),
           "show as of a version before a move gives edges alike but for the sections they mean by those sections"

    # UI-148: The reply that lists the records with an edge to a record
    assert Reads.cited_by(c, "BR-9") == cited, "cited-by gives edges alike but for the sections they mean by those sections"
  end

  defp stale(section, rel, to, sections),
    do: %{"from" => "UC-2", "title" => "Return a book", "section" => section, "rel" => rel, "sections" => sections, "to" => to,
          "to_title" => "t", "status" => "Retired", "successors" => []}

  # UI-149: The reply that lists each edge to a record that no longer stands
  # DD-63: Identifier
  # ADR-191 §Consequences: Keep a node for each move of an edge
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "check citations gives a section's edges to one record by the edge's name, now and as of a version before a move", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    for id <- ["BR-9", "BR-10"], do: seed_status(c, id, "Retired", 2)
    seed_by_name(c)
    ordered = for {section, rel, to} <- @by_name, do: stale(section, rel, to, [])

    assert Reads.check_citations(c) == ordered, "check citations gives a section's edges to one record by the edge's name"

    assert Reads.check_citations(c, as_of: made) == ordered,
           "check citations as of a version before a move gives a section's edges to one record by the edge's name"
  end

  # UI-149: The reply that lists each edge to a record that no longer stands
  # ADR-191 §Consequences: Keep a node for each move of an edge
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "check citations gives edges alike but for the sections they mean by those sections, now and as of a version before a move", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    seed_status(c, "BR-9", "Retired", 2)
    for sections <- [["3"], ["1", "2"], [], ["2"], ["1"]], do: seed_edge(c, "UC-2", "10", "CITES", "BR-9", sections)
    ordered = for sections <- [[], ["1"], ["1", "2"], ["2"], ["3"]], do: stale("10", "CITES", "BR-9", sections)

    assert Reads.check_citations(c) == ordered, "check citations gives edges alike but for the sections they mean by those sections"

    assert Reads.check_citations(c, as_of: made) == ordered,
           "check citations as of a version before a move gives edges alike but for the sections they mean by those sections"
  end

  test "check citations names each record that superseded the one an edge names, one superseded since included, and none proposed or abandoned, now and as of a version before a move and before one was accepted", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, %{version: later}} = agree(w, p)
    seed_status(c, "BR-9", "Superseded", 2)
    seed_edge(c, "UC-2", "10", "CITES", "BR-9")
    seed_successors(c, "BR-9", ["BR-21"])

    for {id, statuses} <- [{"BR-22", ["Accepted", "Superseded"]}, {"BR-23", ["Proposed"]}, {"BR-24", ["Proposed", "Abandoned"]}] do
      seed_record(c, id, "BR", 1)
      for {status, at} <- Enum.with_index(statuses, 1), do: seed_status(c, id, status, at)
      seed_edge(c, id, nil, "SUPERSEDES", "BR-9")
    end

    seed_record(c, "BR-25", "BR", 1)
    rows!(c, "MATCH (r:Record {id: 'BR-25'}) CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime($at)})", %{"at" => later})
    seed_edge(c, "BR-25", nil, "SUPERSEDES", "BR-9")

    named = fn successors -> [%{stale("10", "CITES", "BR-9", []) | "status" => "Superseded", "successors" => successors}] end

    # UI-149: The reply that lists each edge to a record that no longer stands
    # UL-136: Superseded
    assert Reads.check_citations(c) == named.(["BR-21", "BR-22", "BR-25"]),
           "check citations names the three that superseded BR-9, and not the proposed or the abandoned one"

    # UI-149: The reply that lists each edge to a record that no longer stands
    # UL-136: Superseded
    assert Reads.check_citations(c, as_of: made) == named.(["BR-21", "BR-22"]),
           "check citations as of a version before a move names the two accepted by then"
  end

  test "the records with an edge to a record come by identifier, and one's edges in its own order, now and as of a version before a move", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)

    for {from, section, rel} <- [
          {"UC-2", "1a", "USES"},
          {"PERF-1", nil, "CITES"},
          {"ADR-1", nil, "USES"},
          {"BR-10", nil, "CITES"},
          {"UC-2", "10", "CITES"},
          {"DD-1", nil, "CITES"},
          {"UL-1", nil, "USES"},
          {"UC-2", "2", "USES"},
          {"IO-1", nil, "CITES"},
          {"UC-2", nil, "USES"},
          {"SG-1", nil, "CITES"},
          {"BR-9", nil, "USES"},
          {"UI-1", nil, "CITES"},
          {"BC-99", nil, "CITES"}
        ],
        do: seed_edge(c, from, section, rel, "UC-1")

    listed = fn moved ->
      [citing("BC-99", nil, "CITES"), citing("UL-1", nil, "USES"), citing("UC-2", nil, "USES", "Return a book")] ++
        moved ++
        [citing("UC-2", "2", "USES", "Return a book"), citing("UC-2", "10", "CITES", "Return a book"),
         citing("UC-2", "1a", "USES", "Return a book"), citing("BR-9", nil, "USES"), citing("BR-10", nil, "CITES"),
         citing("UI-1", nil, "CITES"), citing("SG-1", nil, "CITES"), citing("IO-1", nil, "CITES"),
         citing("DD-1", nil, "CITES"), citing("ADR-1", nil, "USES"), citing("PERF-1", nil, "CITES")]
    end

    stood = listed.([citing("UC-2", "2", "CITES", "Return a book", ["4"])])
    used = &Enum.filter(&1, fn row -> row["rel"] == "USES" end)

    # UI-148: The reply that lists the records with an edge to a record
    assert Reads.cited_by(c, "UC-1", as_of: made) == stood,
           "cited-by as of a version before a move gives the records by identifier, one's edges the whole record's first, then in its sections' order"

    # UI-148: The reply that lists the records with an edge to a record
    assert Reads.uses(c, "UC-1", as_of: made) == used.(stood),
           "uses as of a version before a move gives the records by identifier, one's edges in its own order"

    # UI-148: The reply that lists the records with an edge to a record
    assert Reads.cited_by(c, "UC-1") == listed.([]), "cited-by gives the records by identifier, one's edges in its own order, the moved edge gone"

    # UI-148: The reply that lists the records with an edge to a record
    assert Reads.uses(c, "UC-1") == used.(listed.([])), "uses gives the records by identifier, one's edges in its own order"
  end

  @by_status [{"BR-9", "Superseded"}, {"BR-10", "Retired"}, {"BR-11", "Proposed"}, {"BR-12", "Abandoned"}, {"BR-13", "Accepted"}]

  defp seed_by_status(conn) do
    for id <- ~w(BR-11 BR-12 BR-13) do
      seed_record(conn, id, "BR", 1)
      seed_status(conn, id, "Proposed", 1)
    end

    for {id, status} <- @by_status, status != "Proposed", do: seed_status(conn, id, status, 2)
  end

  test "cites gives each record an edge names with its own status, now and as of a version before a move", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    seed_by_status(c)
    for {id, _} <- @by_status, do: seed_edge(c, "UC-2", "10", "CITES", id)
    seed_edge(c, "UC-3", nil, "CITES", "UC-1")
    named = for {id, status} <- @by_status, do: edge("10", "CITES", id, "t", [], status)

    # UI-147: The reply that lists a record's edges
    assert Reads.cites(c, "UC-2") == [edge("2", "CITES", "UC-4", "Renew a loan", ["5"]) | named],
           "cites gives each record an edge names as Superseded, Retired, Proposed, Abandoned or Accepted, as it is"

    # UI-147: The reply that lists a record's edges
    assert Reads.cites(c, "UC-2", as_of: made) == [edge("2", "CITES", "UC-1", "Renew a loan", ["4"]) | named],
           "cites as of a version before a move gives each record an edge names with the status it had then"

    # UI-147 §2: The reply that lists a record's edges
    assert Reads.cites(c, "UC-3") == [edge(nil, "CITES", "UC-1", "Renew a loan", [], "Superseded")],
           "cites gives the record the moved edge named as Superseded, once its successor stands"
  end

  test "cited-by and uses of all give each record with an edge with its own status, now and as of a version before a move", %{writer: w, conn: c} do
    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    seed_by_status(c)
    for {id, _} <- @by_status, do: seed_edge(c, id, nil, "USES", "UC-1")
    having = for {id, status} <- @by_status, do: citing(id, nil, "USES", "t", [], status)

    for {read, given} <- [{"cited-by", &Reads.cited_by/3}, {"uses", &Reads.uses/3}] do
      # UI-148: The reply that lists the records with an edge to a record
      assert given.(c, "UC-1", all: true) == having,
             "#{read} of all gives each record with an edge as Superseded, Retired, Proposed, Abandoned or Accepted, as it is"

      # UI-148: The reply that lists the records with an edge to a record
      assert given.(c, "UC-1", []) == [citing("BR-13", nil, "USES")], "#{read} gives the standing record alone"
    end

    :ok = retire!(w, "UC-2", "Books are no longer returned.")
    :ok = retire!(w, "BR-13", "The rule is no longer followed.")

    # UI-148: The reply that lists the records with an edge to a record
    # ADR-191 §Consequences: Keep a node for each move of an edge
    # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
    assert Reads.cited_by(c, "UC-1", all: true, as_of: made) == [citing("UC-2", "2", "CITES", "Return a book", ["4"]) | having],
           "cited-by of all as of a version before a move gives each record with an edge with the status it had then"

    # UI-148: The reply that lists the records with an edge to a record
    # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
    assert Reads.uses(c, "UC-1", all: true, as_of: made) == having,
           "uses of all as of a version before a move gives each record with a uses edge with the status it had then"

    # UI-148 §2: The reply that lists the records with an edge to a record
    assert Reads.cited_by(c, "UC-4", all: true) == [citing("UC-2", "2", "CITES", "Return a book", ["5"], "Retired")],
           "cited-by of all gives the record with the moved edge as Retired, once it is retired"
  end

  # UI-149: The reply that lists each edge to a record that no longer stands
  test "the standing records that cite one no longer standing come in the order of identifiers, now and as of a version before a move", %{writer: w, conn: c} do
    for id <- ~w(UL-7 BR-7 ADR-7), do: seed_record(c, id, id |> String.split("-") |> hd(), 1)
    for id <- ~w(UL-7 BR-7 ADR-7), {status, n} <- [{"Accepted", 1}, {"Superseded", 2}], do: seed_status(c, id, status, n)
    for id <- ~w(ADR-1 UL-1 BR-9), do: seed_edge(c, id, nil, "SUPERSEDES", "BR-7")

    for {from, section, to} <- [
          {"UC-2", "1a", "BR-7"},
          {"ADR-1", nil, "BR-7"},
          {"UC-2", "10", "ADR-7"},
          {"BR-10", nil, "BR-7"},
          {"UC-2", "2", "UL-7"},
          {"UC-2", "2", "BR-7"},
          {"UC-2", "10", "UL-7"},
          {"UL-1", nil, "BR-7"},
          {"UC-2", nil, "BR-7"},
          {"BR-9", nil, "BR-7"}
        ],
        do: seed_edge(c, from, section, "CITES", to)

    stale = fn from, section, to, title, successors ->
      %{"from" => from, "title" => title, "section" => section, "rel" => "CITES", "sections" => [], "to" => to, "to_title" => "t",
        "status" => "Superseded", "successors" => successors}
    end

    after_rule = ~w(UL-1 BR-9 ADR-1)

    listed = [
      stale.("UL-1", nil, "BR-7", "t", after_rule),
      stale.("UC-2", nil, "BR-7", "Return a book", after_rule),
      stale.("UC-2", "2", "UL-7", "Return a book", []),
      stale.("UC-2", "2", "BR-7", "Return a book", after_rule),
      stale.("UC-2", "10", "UL-7", "Return a book", []),
      stale.("UC-2", "10", "ADR-7", "Return a book", []),
      stale.("UC-2", "1a", "BR-7", "Return a book", after_rule),
      stale.("BR-9", nil, "BR-7", "t", after_rule),
      stale.("BR-10", nil, "BR-7", "t", after_rule),
      stale.("ADR-1", nil, "BR-7", "t", after_rule)
    ]

    # DD-63: Identifier
    assert Reads.check_citations(c) == listed,
           "check citations gives the citing records by identifier, one's edges in its own order, and each successor by identifier"

    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)

    # DD-63: Identifier
    assert Reads.check_citations(c, as_of: made) == listed, "check citations as of a version before a move gives the same order"
  end
end

defmodule RecsService.EdgeMovesStaleReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    standing!(w, [draft("UC", "?hold", %{"title" => "Hold a book"})])

    standing!(w, [
      draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. The library refuses a reserved book.\n",
                              "sections" => [%{"kind" => "Step", "key" => "4", "text" => "The library refuses a reserved book."}]}),
      draft("UC", "?return", %{"title" => "Return a book", "text" => "2. A reserved book is refused, as [[?renew §4]] says.\n",
                               "sections" => [%{"kind" => "Step", "key" => "2", "text" => "A reserved book is refused, as [[?renew §4]] says."}],
                               "cites" => [%{"to" => "?renew", "sections" => ["4"], "from" => "2"}, %{"to" => "UC-1", "from" => "2"}]})
    ])

    retire!(w, "UC-1", "No longer held")
    {:ok, %{version: made}} = propose(w, renew_successor(%{"supersedes" => ["UC-2"]}), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-2", "rel" => "CITES", "sections" => ["4"], "from" => "2"}})])
    {:ok, %{version: agreed}} = agree(w, "TRF-4")
    %{made: made, agreed: agreed}
  end

  # BR-225 §1: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "check citations as of before the agreement lists the unmoved stale edge once and not the moved one", %{conn: c, made: made, agreed: agreed} do
    assert [%{"from" => "UC-3", "to" => "UC-1", "to_title" => "Hold a book", "status" => "Retired", "successors" => []}] =
             rows = Reads.check_citations(c, as_of: made)

    assert rows == Reads.check_citations(c, as_of: agreed)
  end
end
