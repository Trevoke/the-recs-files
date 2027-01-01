defmodule RecsService.ChangeTest do
  use ExUnit.Case, async: true

  import RecsService.RelateCase, only: [assert_match: 2]

  alias RecsService.Change

  defp draft(handle), do: %{"handle" => handle, "kind" => "UL", "title" => "Quote", "text" => "A price offered."}

  # IO-230: A proposal as sent to the service
  test "a proposal is parsed with its title, records by handle and retirements" do
    assert {:ok, %{op: :propose, title: "Define a quote", records: [r], retires: [%{"id" => "ADR-4", "reason" => "Gone."}]}} =
             Change.parse_op(%{"op" => "propose", "title" => "Define a quote", "source" => "?q", "records" => [draft("?q")],
                               "retires" => [%{"id" => "ADR-4", "reason" => "Gone."}]})

    assert r["handle"] == "?q"
    assert r["id"] == nil
  end

  # IO-230: A proposal as sent to the service
  test "a proposal is parsed with its source record, a handle of its records or the identifier of a retirement" do
    assert {:ok, %{source: "?q"}} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [draft("?q")]})

    assert {:ok, %{source: "ADR-4"}} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "ADR-4", "retires" => [%{"id" => "ADR-4", "reason" => "Gone."}]})
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  test "a proposal under no source record is malformed" do
    assert {:malformed, [%{at: "change.source"}]} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft("?q")]})
    assert {:malformed, [%{at: "change.source"}]} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "", "records" => [draft("?q")]})
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v8: Proposal
  test "a source record that is none of the proposal's is malformed" do
    assert {:malformed, [%{at: "change.source"}]} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "EX-5", "retires" => [%{"id" => "ADR-4", "reason" => "Gone."}]})

    assert {:malformed, [%{at: "change.source"}]} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?other", "records" => [draft("?q")]})
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # BR-211: A proposal has a title
  # IO-197: The service's answer to a record change
  test "a proposal under no title is malformed" do
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "source" => "?q", "records" => [draft("?q")]})
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "title" => "  ", "source" => "?q", "records" => [draft("?q")]})
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  # IO-197: The service's answer to a record change
  test "a new record is named by a handle, not an identifier" do
    assert {:malformed, problems} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [Map.put(draft(nil), "id", "UL-3")]})

    assert Enum.any?(problems, &(&1.at == "change.records[0].handle"))
    assert {:malformed, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [draft("UL-3")]})
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  # DD-55 §v1: Handle
  # IO-197: The service's answer to a record change
  test "a handle is a question mark and lowercase letters, digits and hyphens" do
    assert {:ok, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?quote-2", "records" => [draft("?quote-2")]})

    for bad <- ["quote", "?", "?Quote", "?a_b", "?a b"] do
      assert {:malformed, problems} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => bad, "records" => [draft(bad)]})
      assert Enum.any?(problems, &(&1.at == "change.records[0].handle"))
    end
  end

  test "a proposed record of F, UW or MSG is malformed at its kind, as a record of a prefix that is no category's" do
    for prefix <- ~w(F UW MSG XYZ) do
      record = Map.put(draft("?q"), "kind", prefix)

      # DD-54: Category
      # IO-230: A proposal as sent to the service
      # IO-197: The service's answer to a record change
      # BR-309: A file or object not wholly in its form is refused whole
      assert_match {:malformed, [%{at: "change.records[0].kind"}]} =
               Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [record]}),
             "a proposed record of #{prefix} is malformed at change.records[0].kind and nowhere else"
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # DD-65: Retirement
  # IO-197: The service's answer to a record change
  test "a retirement gives a reason" do
    assert {:malformed, [%{at: "change.retires[0]"}]} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "ADR-4", "retires" => [%{"id" => "ADR-4"}]})
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v2: Proposal
  # IO-197: The service's answer to a record change
  test "a proposal proposes or retires at least one record" do
    assert {:malformed, problems} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q"})
    assert Enum.any?(problems, &(&1.at == "change"))
  end

  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  # IO-192: An agreement or an abandonment as sent to the service
  test "an agreement and an abandonment name the proposal" do
    assert {:ok, %{op: :agree, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "agree", "proposal" => "TRF-2"})
    assert {:ok, %{op: :abandon, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "abandon", "proposal" => "TRF-2"})
    assert {:malformed, [%{at: "change.proposal"}]} = Change.parse_op(%{"op" => "agree"})
  end

  # IO-203: A revision file
  # IO-191: A revision as sent to the service
  test "a revision names records by identifier or handle, and what it removes" do
    assert {:ok, %{op: :revise, proposal: "TRF-2", title: nil, records: [a, b], remove: ["UL-9"]}} =
             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2",
                               "records" => [Map.put(draft(nil), "id", "UL-3"), draft("?n")],
                               "remove" => ["UL-9"]})

    assert {a["id"], b["handle"]} == {"UL-3", "?n"}
    # ADR-185 §Consequences: Send each record change as its smallest unique representation
    assert {:malformed, [%{at: "change.op"}]} = Change.parse_op(%{"op" => "accept", "id" => "UL-3"})
  end

  test "a revision that names a record twice, in what it replaces, retires, moves an edge of and removes, is out of its form at the second" do
    loan = Map.put(draft(nil), "id", "UL-3")
    retirement = %{"id" => "UL-3", "reason" => "No longer said."}
    move = %{"record" => "UL-3", "edge" => %{"to" => "UL-9", "rel" => "USES"}, "successor" => "?n"}

    for {op, at} <- [
          {%{"records" => [loan], "remove" => ["UL-4", "UL-3"]}, "change.remove[1]"},
          {%{"records" => [loan, loan]}, "change.records[1]"},
          {%{"records" => [loan], "retires" => [retirement]}, "change.retires[0]"},
          {%{"retires" => [retirement], "remove" => ["UL-3"]}, "change.remove[0]"},
          {%{"records" => [Map.put(draft("?n"), "supersedes", ["UL-9"])], "moves" => [move], "remove" => ["UL-3"]}, "change.remove[0]"},
          {%{"remove" => ["UL-3", "UL-3"]}, "change.remove[1]"}
        ] do
      # IO-203: A revision file
      # IO-191: A revision as sent to the service
      # BR-309: A file or object not wholly in its form is refused whole
      assert Change.parse_op(Map.merge(%{"op" => "revise", "proposal" => "TRF-2"}, op)) ==
               {:malformed, [%{at: at, problem: "a revision names a record once"}]},
             "#{inspect(Map.keys(op))} is refused at #{at}, and nowhere else"
    end
  end

  test "a revision moves several edges of one record" do
    move = &%{"record" => "UL-3", "edge" => %{"to" => &1, "rel" => "USES"}, "successor" => "?n"}

    # IO-203: A revision file
    # IO-191: A revision as sent to the service
    assert_match {:ok, %{moves: [_, _]}} =
             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "records" => [Map.put(draft("?n"), "supersedes", ["UL-8", "UL-9"])], "moves" => [move.("UL-8"), move.("UL-9")]}),
           "the two moves of edges of UL-3 name it once"
  end

  defp succ(handle, supersedes), do: Map.merge(draft(handle), %{"kind" => "UC", "supersedes" => supersedes})

  defp mv(overrides \\ %{}),
    do: Map.merge(%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "2"}, "successor" => "?n", "sections" => ["5"]}, overrides)

  defp moving(moves, records \\ [succ("?n", ["UC-1"])]),
    do: Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?n", "records" => records, "moves" => moves})

  # IO-230: A proposal as sent to the service
  test "a proposal's moves are parsed in order, the edge's kind CITES where absent" do
    assert {:ok, %{moves: [%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
                             "successor" => "?n", "sections" => ["5"]}]}} = moving([mv()])

    {:ok, %{moves: moves}} = moving([mv(%{"record" => "UC-5"}), mv()])
    records = Enum.map(moves, & &1["record"])

    # DD-64: Proposal
    assert records == ["UC-5", "UC-2"], "the moves come in the order they were sent, of UC-5 and then of UC-2, and not of #{inspect(records)}"
  end

  # IO-230: A proposal as sent to the service
  test "a proposal with no moves member moves no edge" do
    assert {:ok, %{moves: []}} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [draft("?q")]})
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-58 §v1: Edge move
  # IO-197: The service's answer to a record change
  test "an edge that names a handle is malformed" do
    assert {:malformed, [%{at: "change.moves[0].edge.to"}]} = moving([mv(%{"edge" => %{"to" => "?n", "sections" => ["4"]}})])
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-58 §v2: Edge move
  # IO-197: The service's answer to a record change
  test "a supersession is no edge that moves" do
    assert {:malformed, [%{at: "change.moves[0].edge.rel"}]} = moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "SUPERSEDES"}})])
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v7: Proposal
  # IO-197: The service's answer to a record change
  test "an edge moved twice is malformed" do
    assert {:malformed, [%{at: "change.moves[1]"}]} = moving([mv(), mv(%{"sections" => ["6"]})])
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v6: Proposal
  # IO-197: The service's answer to a record change
  test "a move to a record of the proposal that does not supersede the record the edge names is malformed" do
    assert {:malformed, [%{at: "change.moves[0].successor"}]} = moving([mv()], [succ("?n", ["UC-7"])])
    assert {:malformed, [%{at: "change.moves[0].successor"}]} = moving([mv(%{"successor" => "?absent"})])
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  test "a moved edge's from is the key of a section of the record the edge goes from" do
    assert {:malformed, problems} = moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "CITES", "from" => ""}})])

    assert %{at: "change.moves[0].edge.from", problem: "from is the key of a section of the record the edge goes from"} in problems
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  # IO-197: The service's answer to a record change
  test "a BELONGS_TO edge with sections and no from is malformed" do
    assert {:malformed, [%{at: "change.moves[0].edge"}]} =
             moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "BELONGS_TO", "sections" => ["1"]}})])
  end

  # IO-203: A revision file
  test "a revision's moves name their successor by identifier or by a handle it adds" do
    assert {:ok, %{op: :revise, moves: [%{"successor" => "UC-3"}]}} =
             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => "UC-3"})]})

    revised = Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "records" => [succ("?n", ["UC-1"])], "moves" => [mv()]})

    assert match?({:ok, %{op: :revise, moves: [%{"successor" => "?n"}]}}, revised),
           "the revision is parsed with its move to ?n, the handle of the record it adds, and not as #{inspect(revised)}"
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v7: Proposal
  # IO-197: The service's answer to a record change
  test "a duplicate is reported at its place in the list, whatever came before it" do
    bad = mv(%{"edge" => %{"to" => "?n"}})
    assert {:malformed, errors} = moving([bad, mv(), mv(%{"sections" => ["6"]})])
    assert "change.moves[2]" in Enum.map(errors, & &1.at)
    refute "change.moves[1]" in Enum.map(errors, & &1.at)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  # IO-197: The service's answer to a record change
  test "a move to a malformed record of the proposal has only the record's errors" do
    broken = Map.delete(succ("?n", ["UC-1"]), "title")
    assert {:malformed, [%{at: "change.records[0].title"}]} = moving([mv()], [broken])
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203: A revision file
  # IO-231: A handle or an identifier in a file
  # IO-197: The service's answer to a record change
  test "a revision's successor that is neither an identifier nor a handle is malformed" do
    for successor <- ["uc-3", "UC-20261205-h9yd"] do
      assert {:malformed, [%{at: "change.moves[0].successor"}]} =
               Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => successor})]})
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-231: A handle or an identifier in a file
  # IO-230: A proposal as sent to the service
  # IO-191: A revision as sent to the service
  # IO-197: The service's answer to a record change
  test "a name that is no identifier, and in an edge no handle either, is malformed at each place a change names a record" do
    proposing = fn change -> Change.parse_op(Map.merge(%{"op" => "propose", "title" => "T", "source" => "?q"}, change)) end
    revising = fn change -> Change.parse_op(Map.merge(%{"op" => "revise", "proposal" => "TRF-2"}, change)) end
    drafted = fn overrides -> proposing.(%{"records" => [Map.merge(draft("?q"), overrides)]}) end

    for name <- ["UL-20261015-jvrn", "ul-3"] do
      assert {:malformed, [%{at: "change.records[0].cites[0].to"}]} = drafted.(%{"cites" => [%{"to" => name}]})
      assert {:malformed, [%{at: "change.records[0].supersedes[1]"}]} = drafted.(%{"supersedes" => ["UL-1", name]})
      assert {:malformed, [%{at: "change.retires[0].id"}]} = proposing.(%{"source" => name, "retires" => [%{"id" => name, "reason" => "Gone."}]})
      assert {:malformed, [%{at: "change.retires[0].id"}]} = revising.(%{"retires" => [%{"id" => name, "reason" => "Gone."}]})
      assert {:malformed, [%{at: "change.remove[0]"}]} = revising.(%{"remove" => [name]})
      assert {:malformed, [%{at: "change.records[0].id"}]} = revising.(%{"records" => [draft(nil) |> Map.delete("handle") |> Map.put("id", name)]})
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  # IO-197: The service's answer to a record change
  test "a BELONGS_TO edge with a from and no sections is malformed" do
    assert {:malformed, [%{at: "change.moves[0].edge"}]} =
             moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "BELONGS_TO", "from" => "2"}})])
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  # IO-197: The service's answer to a record change
  test "a move whose record is no identifier is malformed" do
    assert {:malformed, [%{at: "change.moves[0].record"}]} = moving([mv(%{"record" => "UC-abc"})])
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  test "a record's sections are a list" do
    assert {:malformed, problems} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
               "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "A", "text" => "a", "sections" => "x"}]})

    assert %{at: "change.records[0].sections", problem: "sections are a list"} in problems
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  test "a section is an object" do
    assert {:malformed, problems} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
               "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "A", "text" => "a", "sections" => ["x"]}]})

    assert %{at: "change.records[0].sections[0]", problem: "a section is an object"} in problems
  end

  for kind <- ~w(Trigger Requirement Chapter) do
    test "a proposal holding a section of kind #{kind} is malformed at that section's kind and nowhere else" do
      record = Map.merge(draft("?a"), %{"kind" => "UC", "sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}, %{"kind" => unquote(kind), "key" => "2", "text" => "b"}]})

      # IO-230: A proposal as sent to the service
      # IO-197: The service's answer to a record change
      # BR-309: A file or object not wholly in its form is refused whole
      assert Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => [record]}) ==
               {:malformed, [%{at: "change.records[0].sections[1].kind", problem: "one of Step, Extension, Variation, Interest, Example, Violation, Section"}]},
             "a proposed section of kind #{unquote(kind)} is malformed at change.records[0].sections[1].kind and nowhere else"
    end

    test "a revision holding a section of kind #{kind} is malformed at that section's kind and nowhere else" do
      record = Map.merge(draft(nil), %{"id" => "UC-3", "kind" => "UC", "sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}, %{"kind" => unquote(kind), "key" => "2", "text" => "b"}]})

      # IO-230: A proposal as sent to the service
      # IO-197: The service's answer to a record change
      # BR-309: A file or object not wholly in its form is refused whole
      assert Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "records" => [record]}) ==
               {:malformed, [%{at: "change.records[0].sections[1].kind", problem: "one of Step, Extension, Variation, Interest, Example, Violation, Section"}]},
             "a revised section of kind #{unquote(kind)} is malformed at change.records[0].sections[1].kind and nowhere else"
    end
  end

  test "a section of each kind a section is of is parsed" do
    for {prefix, kind} <- [{"UC", "Interest"}, {"UC", "Step"}, {"UC", "Extension"}, {"UC", "Variation"}, {"BR", "Example"}, {"ADR", "Section"}, {"DD", "Violation"}] do
      section = Map.merge(%{"kind" => kind, "key" => "1", "text" => "a"}, if(kind == "Interest", do: %{"stakeholder" => "Borrower"}, else: %{}))
      record = Map.merge(draft("?a"), %{"kind" => prefix, "sections" => [section]})

      # IO-230: A proposal as sent to the service
      # BR-309: A file or object not wholly in its form is refused whole
      assert_match {:ok, %{records: [%{"sections" => [parsed]}]}} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => [record]}),
             "a proposed section of kind #{kind} is parsed"

      # IO-230: A proposal as sent to the service
      assert Map.take(parsed, Map.keys(section)) == section, "the section of kind #{kind} is parsed with the members it was sent with"
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  test "an edge's from is the key of a section" do
    assert {:malformed, problems} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
               "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "A", "text" => "a", "cites" => [%{"to" => "UL-1", "from" => ""}]}]})

    assert %{at: "change.records[0].cites[0].from", problem: "from is the key of a section of the citing record"} in problems
  end

  # IO-230: A proposal as sent to the service
  test "a record's sections are read from \"sections\"" do
    {:ok, change} =
      Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a",
        "records" => [%{"handle" => "?a", "kind" => "UC", "title" => "A", "text" => "1. a\n",
                        "sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}]}]})

    assert [%{"sections" => [%{"key" => "1", "kind" => "Step", "order" => 0}]}] = change.records
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-68 §v4: Proposed record
  # IO-197 §malformed: The service's answer to a record change
  test "an edge a proposed record holds twice is malformed, in a proposal and in a revision, at its second place" do
    step = %{"to" => "UC-1", "sections" => ["4"], "from" => "2"}

    for {edges, at} <- [
          {%{"cites" => [step, step]}, "cites[1]"},
          {%{"cites" => [step, %{"to" => "UL-1", "rel" => "USES"}, Map.put(step, "rel", "CITES")]}, "cites[2]"},
          {%{"cites" => [%{"to" => "UL-1", "rel" => "USES"}, %{"to" => "UL-1", "rel" => "USES", "sections" => []}]}, "cites[1]"},
          {%{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}, %{"to" => "BC-1", "rel" => "BELONGS_TO"}]}, "cites[1]"},
          {%{"supersedes" => ["UC-3", "UC-3"]}, "supersedes[1]"},
          # BR-316 §8: A file or object is read in any case or order only where this rule says
          {%{"cites" => [%{step | "sections" => ["3", "4"]}, %{step | "sections" => ["4", "3"]}]}, "cites[1]"}
        ] do
      proposal = %{"op" => "propose", "title" => "t", "source" => "?n", "records" => [draft("?m"), Map.merge(draft("?n"), edges)]}
      revision = %{"op" => "revise", "proposal" => "TRF-1", "records" => [draft("?m"), draft("UC-2") |> Map.delete("handle") |> Map.put("id", "UC-2") |> Map.merge(edges)]}

      for op <- [proposal, revision] do
        assert Change.parse_op(op) == {:malformed, [%{at: "change.records[1].#{at}", problem: "no edge is held twice"}]},
               "#{op["op"]} names the second of #{inspect(edges)}"
      end
    end
  end

  # DD-67: Edge
  # DD-68 §v4: Proposed record
  test "two edges that differ in their kind, their record, their sections or the section they are held from are two edges" do
    cites = [
      %{"to" => "UC-1", "sections" => ["4"], "from" => "2"},
      %{"to" => "UC-1", "sections" => ["4"], "from" => "3"},
      %{"to" => "UC-1", "sections" => ["4"]},
      %{"to" => "UC-1", "sections" => ["3", "4"], "from" => "2"},
      %{"to" => "UC-1", "from" => "2"},
      %{"to" => "UC-1", "rel" => "CALLS", "from" => "2"},
      %{"to" => "UC-3", "sections" => ["4"], "from" => "2"}
    ]

    twice_named = [Map.put(draft("?a"), "cites", cites), Map.put(draft("?b"), "cites", cites)]
    assert {:ok, %{records: [%{"cites" => held}, %{"cites" => held}]}} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => twice_named})
    assert length(held) == length(cites), "each of two records holds every one of them"
  end

  # BR-309 §7: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  test "a member the service does not read is refused in a record, a section, an edge, a retirement and a move" do
    record = Map.merge(draft("?n"), %{"kind" => "UC", "supersedes" => ["UC-1"], "note" => "x",
                                      "sections" => [%{"kind" => "Step", "key" => "1", "text" => "a", "note" => "x"}],
                                      "cites" => [%{"to" => "UL-1", "rel" => "USES", "note" => "x"}]})

    op = %{"op" => "propose", "title" => "t", "source" => "?n", "records" => [record],
           "retires" => [%{"id" => "ADR-4", "reason" => "Gone.", "note" => "x"}],
           "moves" => [mv(%{"note" => "x", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "2", "note" => "x"}})]}

    # BR-309 §7: A file or object not wholly in its form is refused whole
    # IO-197: The service's answer to a record change
    assert_match {:malformed, problems} = Change.parse_op(op), "the service refuses the whole object"

    # BR-309 §7: A file or object not wholly in its form is refused whole
    assert Enum.sort(for p <- problems, p.problem == "no member the service reads", do: p.at) ==
             Enum.sort(["change.records[0].note", "change.records[0].sections[0].note", "change.records[0].cites[0].note",
                        "change.retires[0].note", "change.moves[0].note", "change.moves[0].edge.note"]),
           "the service names each member it does not read, by its path"
  end
end
