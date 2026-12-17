defmodule RecsService.Rules.ARecordHasEdgesOnlyToItsOwnCategoryAndTheCategoriesItsCategoryPointsToTest do
  use RecsService.RelateCase, async: false

  @rule "a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to"

  defp rule_rows_of({:refused, refusals}), do: Enum.find(refusals, &(&1.rule == @rule)).rows

  defp renew_a_loan,
    do: draft("UC", "?renew", %{"title" => "Renew a loan", "sections" => [%{"kind" => "Step", "key" => "3", "text" => "The borrower renews."}]})

  setup %{writer: w} do
    _ = standing!(w, renew_a_loan())
    screen = draft("UI", "?screen", %{"title" => "The renewal screen"})
    _ = standing!(w, [screen | use_case_leading_to([screen])])
    :ok
  end

  # BR-66 §1: A record has edges only to its own category and the categories its category points to
  test "the one where a use case step cites the screen it shows", %{writer: w} do
    successor = Map.merge(renew_a_loan(), %{"handle" => "?renew2", "supersedes" => ["UC-1"],
                                             "cites" => [%{"from" => "3", "to" => "UI-1", "rel" => "CITES", "sections" => []}]})
    assert {:ok, _} = propose(w, successor)
  end

  # BR-66 §2: A record has edges only to its own category and the categories its category points to
  test "the one where a user interface cites the step it serves", %{writer: w} do
    successor = draft("UI", "?screen2", %{"title" => "The renewal screen", "supersedes" => ["UI-1"],
                                         "cites" => [%{"from" => nil, "to" => "UC-1", "rel" => "CITES", "sections" => ["3"]}]})
    assert [%{"record" => "?screen2", "section" => nil, "rel" => "CITES", "cited" => "UC-1", "kind" => "UI", "cited_kind" => "UC"}] =
             rule_rows_of(propose(w, successor, moves: [leading_move("UC-2", "UI-1", "?screen2")]))
  end

  # BR-66 §3: A record has edges only to its own category and the categories its category points to
  test "the one where an architectural decision cites another", %{writer: w} do
    http = draft("ADR", "?http", %{"title" => "Serve the catalogue over HTTP"})
    _ = standing!(w, [http | use_case_leading_to([http])])
    next = draft("ADR", "?next", %{"cites" => [%{"from" => nil, "to" => "ADR-1", "rel" => "CITES", "sections" => []}]})
    assert {:ok, _} = propose(w, [next | use_case_leading_to([next])])
  end

  # BR-66 §1: A record has edges only to its own category and the categories its category points to
  test "the rule's table is the migration's table" do
    source = File.read!(Path.join(RecsService.Rules.dir(), @rule <> ".cypher"))
    [_, body] = Regex.run(~r/\{(UC: .*?BC: \[\])\} AS points_to/s, source)

    table =
      Map.new(Regex.scan(~r/(\w+): \[([^\]]*)\]/, body), fn [_, kind, list] ->
        {kind, list |> String.split(~r/[^A-Z]+/, trim: true)}
      end)

    assert table == RecsService.Migration.points_to()
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    for id <- ~w(UL-10 IO-12 UL-9 BR-11 SG-10 UC-13 SG-9), do: seed_standing(c, id)
    cites = for r <- ~w(UL-10 IO-12 UL-9 BR-11), t <- ~w(SG-10 UC-13 SG-9), do: %{"from" => r, "to" => t, "rel" => "CITES", "section" => nil}

    rows = rule_rows(c, @rule, %{"cites" => cites, "supersedes" => []})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["cited"]}) == for(r <- ~w(UL-9 UL-10 BR-11 IO-12), t <- ~w(UC-13 SG-9 SG-10), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, BR-11 and IO-12, then by the cited record, UC-13, SG-9 and SG-10"
  end
end
