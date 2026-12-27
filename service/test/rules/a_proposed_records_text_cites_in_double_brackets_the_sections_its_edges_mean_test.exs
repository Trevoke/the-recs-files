# BR-279: A proposed record's text cites the sections its edges mean
defmodule RecsService.Rules.AProposedRecordsTextCitesInDoubleBracketsTheSectionsItsEdgesMeanTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{EdgeMoves, Reads}

  @rule "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean"
  @title "A proposed record's text cites the sections its edges mean"

  setup %{writer: w} do
    http = decision("?http", %{"title" => "Serve the catalogue over HTTP"})
    %{"?http" => "ADR-1"} = standing!(w, [http | use_case_leading_to([http])])
    :ok
  end

  defp decision(handle, overrides) do
    sections = [%{"kind" => "Section", "key" => "Decision", "text" => "We will."}, %{"kind" => "Section", "key" => "Consequences", "text" => "It is."}]
    draft("ADR", handle, Map.merge(%{"text" => "** Decision\nWe will.\n** Consequences\nIt is.\n", "sections" => sections}, overrides))
  end

  defp screen(text, cites, overrides \\ %{}),
    do: draft("UI", "?screen", Map.merge(%{"title" => "The loan screen", "text" => text, "cites" => cites}, overrides))

  defp led(record), do: [record | use_case_leading_to([record])]

  defp steps(handle, texts, cites, outside \\ "") do
    sections = for {text, n} <- Enum.with_index(texts, 1), do: %{"kind" => "Step", "key" => "#{n}", "text" => text}
    draft("UC", handle, %{"title" => "Return a book", "text" => Enum.map_join(sections, &"#{&1["key"]}. #{&1["text"]}\n") <> outside, "sections" => sections, "cites" => cites})
  end

  defp refused(rows), do: {:refused, [%{rule: @rule, title: @title, rows: rows}]}
  defp row(record, section, cited_sections), do: %{"record" => record, "section" => section, "cited" => "ADR-1", "cited_sections" => cited_sections}

  test "the one where the text cites the section the edge means", %{writer: w} do
    # BR-279 §1: A proposed record's text cites the sections its edges mean
    assert match?({:ok, _}, propose(w, led(screen("As [[ADR-1 §Decision]] gives.\n", [%{"to" => "ADR-1", "sections" => ["Decision"]}])))),
           "the proposal of the UI record citing the section its edge means is made"
  end

  test "the one where the edge means a section and the text cites the whole record", %{writer: w} do
    # BR-279 §2: A proposed record's text cites the sections its edges mean
    assert propose(w, led(screen("As [[ADR-1]] gives.\n", [%{"to" => "ADR-1", "sections" => ["Decision"]}]))) == refused([row("?screen", nil, [])]),
           "the proposal is refused, naming ?screen and ADR-1 with no section"
  end

  test "the one where the edge means the whole record and the text cites a section", %{writer: w} do
    # BR-279 §3: A proposed record's text cites the sections its edges mean
    assert propose(w, led(screen("As [[ADR-1 §Decision]] gives.\n", [%{"to" => "ADR-1"}]))) == refused([row("?screen", nil, ["Decision"])]),
           "the proposal is refused, naming ?screen and the section Decision of ADR-1"
  end

  test "the one where the edge means two sections and the text cites one", %{writer: w} do
    # BR-279 §4: A proposed record's text cites the sections its edges mean
    assert propose(w, led(screen("As [[ADR-1 §Decision]] gives.\n", [%{"to" => "ADR-1", "sections" => ["Decision", "Consequences"]}]))) ==
             refused([row("?screen", nil, ["Decision"])]),
           "the proposal is refused, naming ?screen and the section Decision of ADR-1"
  end

  test "the one where another step has the edge", %{writer: w} do
    steps = ["Ola hands it in.", "The library takes it, as [[ADR-1 §Decision]] gives.", "It is shown, as [[ADR-1 §Decision]] gives."]

    # BR-279 §5: A proposed record's text cites the sections its edges mean
    assert propose(w, steps("?return", steps, [%{"to" => "ADR-1", "sections" => ["Decision"], "from" => "2"}])) == refused([row("?return", "3", ["Decision"])]),
           "the proposal is refused, naming step 3 of ?return and the section Decision of ADR-1"
  end

  test "the one where a section cites what the whole record's edge means", %{writer: w} do
    text = "It is served, as [[ADR-1 §Decision]] gives."
    held = %{"sections" => [%{"kind" => "Section", "key" => "1", "text" => text}]}

    # BR-279 §6: A proposed record's text cites the sections its edges mean
    assert match?({:ok, _}, propose(w, led(screen("1. #{text}\n", [%{"to" => "ADR-1", "sections" => ["Decision"]}], held)))),
           "the proposal of the UI record whose section 1 cites what the whole record's edge means is made"
  end

  test "the one where the business rules of a use case cite what a step's edge means", %{writer: w} do
    twice = draft("BR", "?twice", %{"title" => "A loan renews twice"})
    %{"?twice" => "BR-1"} = standing!(w, led(twice))

    # BR-279 §7: A proposed record's text cites the sections its edges mean
    assert match?({:ok, _}, propose(w, steps("?renew", ["Ola asks.", "The library renews, as [[BR-1]] says."], [%{"to" => "BR-1", "from" => "2"}], "- 2: [[BR-1]]\n"))),
           "the proposal of the use case whose list of business rules cites what its step 2's edge means is made"
  end

  test "the one where a revision changes the citation alone", %{writer: w} do
    cites = [%{"to" => "ADR-1", "sections" => ["Decision"]}]
    {:ok, %{proposal: ola, ids: %{"?screen" => "UI-1"}}} = propose(w, led(screen("As [[ADR-1 §Decision]] gives.\n", cites)))
    revised = "As [[ADR-1]] gives.\n" |> screen(cites) |> Map.delete("handle") |> Map.put("id", "UI-1")

    # BR-279 §8: A proposed record's text cites the sections its edges mean
    assert revise(w, ola, %{"records" => [revised]}) == refused([row("UI-1", nil, [])]),
           "the revision is refused, naming UI-1 and ADR-1 with no section"
  end

  test "the one where a standing record's text cites other sections than its edge means", %{writer: w, conn: c} do
    cites = [%{"to" => "ADR-1", "sections" => ["Decision"]}]
    %{"?screen" => "UI-1"} = standing!(w, led(screen("As [[ADR-1 §Decision]] gives.\n", cites)))
    rows!(c, "MATCH (r:Record {id: 'UI-1'}) SET r.text = 'As [[ADR-1]] gives.\n'")

    # BR-279 §9: A proposed record's text cites the sections its edges mean
    assert match?({:ok, _}, propose(w, led(screen("As [[ADR-1 §Decision]] gives.\n", cites, %{"title" => "The renewal screen"})))),
           "the proposal of another UI record, whose text cites the section its edge means, is made"
  end

  # IO-164: An edge in a record's text
  test "a citation gives the sections of one edge, in any order", %{writer: w} do
    cites = [%{"to" => "ADR-1", "sections" => ["Decision", "Consequences"]}, %{"to" => "ADR-1"}]

    # BR-279: A proposed record's text cites the sections its edges mean
    assert match?({:ok, _}, propose(w, led(screen("As [[ADR-1 §Consequences, §Decision]] and [[ADR-1]] give.\n", cites)))),
           "the proposal citing both sections of one edge, the last first, and the whole record another edge means, is made"

    # BR-279: A proposed record's text cites the sections its edges mean
    assert propose(w, led(screen("As [[ADR-1 §Decision]] and [[ADR-1 §Consequences]] give.\n", cites))) ==
             refused([row("?screen", nil, ["Consequences"]), row("?screen", nil, ["Decision"])]),
           "the proposal citing the two sections one edge means apart is refused for each citation"
  end

  test "a section with an edge of its own, and the text outside every section, cite what the nearest edge means", %{writer: w} do
    cites = [%{"to" => "ADR-1", "sections" => ["Decision"]}, %{"to" => "ADR-1", "sections" => ["Consequences"], "from" => "1"}]

    # BR-279: A proposed record's text cites the sections its edges mean
    assert propose(w, steps("?return", ["As [[ADR-1 §Decision]] gives."], cites, "- 1: [[ADR-1 §Consequences]]\n")) ==
             refused([row("?return", "1", ["Decision"]), row("?return", nil, ["Consequences"])]),
           "the proposal is refused for step 1, which has an edge of its own to other sections, and for the text outside it, as the whole record has one"
  end

  # BR-224: A proposed record's text cites only records it has an edge to
  test "a citation of a record with no edge to it, and one inside a block, break no rule here", %{writer: w} do
    # BR-279: A proposed record's text cites the sections its edges mean
    assert {:refused, [%{title: "A proposed record's text cites only records it has an edge to"}]} = propose(w, led(screen("As [[ADR-1 §Decision]] gives.\n", [])))

    text = "As [[ADR-1 §Decision]] gives.\n#+begin_example\n[[ADR-1]]\n#+end_example\n"

    # BR-279: A proposed record's text cites the sections its edges mean
    assert match?({:ok, _}, propose(w, led(screen(text, [%{"to" => "ADR-1", "sections" => ["Decision"]}])))),
           "the proposal whose text cites the whole of ADR-1 inside a block alone is made"
  end

  test "each citation the rule lets through is rewritten as its edge moves, and still gives the sections its edge means", %{writer: w, conn: c} do
    whole = %{"to" => "ADR-1", "sections" => ["Decision"]}
    first = steps("?first", ["As [[ADR-1 §Decision]] gives.", "As [[ADR-1 §Consequences, §Decision]] and [[ADR-1]] give."],
                  [whole, %{"to" => "ADR-1", "sections" => ["Decision", "Consequences"], "from" => "2"}, %{"to" => "ADR-1", "from" => "2"}], "- 1: [[ADR-1 §Decision]]\n")
    second = steps("?second", ["As [[ADR-1 §Decision]] gives.", "As [[ADR-1]] gives."],
                   [Map.put(whole, "from", "1"), %{"to" => "ADR-1", "from" => "2"}], "- 1: [[ADR-1 §Decision]]\n- 2: [[ADR-1]]\n")
    ids = standing!(w, [first, second])

    move = fn record, edge_sections, from, sections ->
      %{"record" => record, "edge" => %{"to" => "ADR-1", "rel" => "CITES", "sections" => edge_sections, "from" => from}, "successor" => "?socket", "sections" => sections}
    end

    moves = [
      %{"record" => "UC-1", "edge" => %{"to" => "ADR-1", "rel" => "CITES", "sections" => [], "from" => "1"}, "successor" => "?socket", "sections" => []},
      move.(ids["?first"], ["Decision"], nil, ["Consequences"]),
      move.(ids["?first"], ["Decision", "Consequences"], "2", ["Decision"]),
      move.(ids["?first"], [], "2", ["Decision", "Consequences"]),
      move.(ids["?second"], ["Decision"], "1", []),
      move.(ids["?second"], [], "2", ["Decision"])
    ]

    %{"?socket" => "ADR-2"} = standing!(w, decision("?socket", %{"title" => "Serve it over a socket", "supersedes" => ["ADR-1"]}), moves: moves)

    texts = for handle <- ["?first", "?second"] do
      {:ok, %{record: record, sections: sections}} = Reads.show(c, ids[handle])
      {record["text"], EdgeMoves.brackets(Map.put(record, "sections", sections))}
    end

    # ADR-195 §Consequences: Move an edge to a superseded record's successor, in place
    assert Enum.map(texts, &elem(&1, 0)) == [
             "1. As [[ADR-2 §Consequences]] gives.\n2. As [[ADR-2 §Decision]] and [[ADR-2 §Decision, §Consequences]] give.\n- 1: [[ADR-2 §Consequences]]\n",
             "1. As [[ADR-2]] gives.\n2. As [[ADR-2 §Decision]] gives.\n- 1: [[ADR-2]]\n- 2: [[ADR-2 §Decision]]\n"
           ],
           "each citation of ADR-1 is one of ADR-2, with the sections its edge moved to"

    # BR-279: A proposed record's text cites the sections its edges mean
    assert rule_rows(c, @rule, %{"brackets" => Enum.flat_map(texts, &elem(&1, 1))}) == [], "the rule finds nothing in the texts as the moves left them"
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11 UL-20 BR-14 UL-8 UC-13), do: seed_standing(c, id)
    rows!(c, "MATCH (r:Record), (t:Record) WHERE r.id IN ['UL-10', 'BR-12', 'UL-9', 'UC-11'] AND t.id IN ['UL-20', 'BR-14', 'UL-8', 'UC-13'] CREATE (r)-[:CITES {sections: []}]->(t)")

    rows = rule_rows(c, @rule, %{"brackets" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"record" => r, "section" => nil, "cited" => t, "described" => false, "cited_sections" => ["1"]})})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["cited"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
  end
end
