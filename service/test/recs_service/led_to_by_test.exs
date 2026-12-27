defmodule RecsService.LedToByTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{conn: c}, do: seed_bounded_context(c)

  defp lending!(w) do
    standing!(
      w,
      [
        draft("UC", "?lend", %{"title" => "Lend a book", "text" => "1. The librarian [[?check][checks the card]].\n",
                               "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The librarian [[?check][checks the card]]."}],
                               "cites" => [%{"to" => "?check", "rel" => "CALLS", "from" => "1"}]}),
        draft("UC", "?check", %{"title" => "Check a card", "text" => "A card is as [[?rule]] gives.", "fields" => %{"level" => "Subfunction"}, "cites" => [%{"to" => "?rule"}]}),
        draft("BR", "?rule", %{"title" => "A card lasts a year", "text" => "Rule: A [[?card][card]] lasts a year, as [[?dates]] gives.",
                               "cites" => [%{"to" => "?dates"}, %{"to" => "?card", "rel" => "USES"}]}),
        draft("ADR", "?dates", %{"title" => "Count a year in days"}),
        term("?card", %{"title" => "Card"})
      ],
      source: "?lend"
    )
  end

  defp leading(c, id, opts \\ []), do: for(u <- Reads.led_to_by(c, id, opts), do: {u["title"], u["edges"]})

  test "each use case from which a chain of edges leads to a record is given with the edges of the shortest, the nearest first", %{writer: w, conn: c} do
    ids = lending!(w)

    for {handle, use_cases} <- [
          {"?rule", [{"Check a card", 1}, {"Lend a book", 2}]},
          {"?dates", [{"Check a card", 2}, {"Lend a book", 3}]},
          {"?card", [{"Check a card", 2}, {"Lend a book", 3}]},
          {"?check", [{"Lend a book", 1}]},
          {"?lend", []}
        ] do
      # UI-160 §6: The reply that shows a record
      # BR-274 §1: A use case leads to each record a proposal adds or would cut off
      assert leading(c, ids[handle]) == use_cases, "of #{handle}"
    end
  end

  test "of two chains the shorter counts, and use cases as near come in the order of their identifiers", %{writer: w, conn: c} do
    ids = lending!(w)
    standing!(w, [draft("UC", "?fine", %{"title" => "Fine a late book", "text" => "As [[#{ids["?dates"]}]] and [[#{ids["?rule"]}]] give.",
                                         "cites" => [%{"to" => ids["?dates"]}, %{"to" => ids["?rule"]}]})])

    # UI-160: The reply that shows a record
    # DD-63: Identifier
    assert {leading(c, ids["?dates"]), leading(c, ids["?rule"])} ==
             {[{"Fine a late book", 1}, {"Check a card", 2}, {"Lend a book", 3}], [{"Check a card", 1}, {"Fine a late book", 1}, {"Lend a book", 2}]},
           "Fine a late book leads to the decision by its own edge, and is as near to the rule as Check a card"
  end

  test "a record is led to by the use cases that led to it at the version asked for, and by none where it did not stand", %{writer: w, conn: c} do
    ids = lending!(w)
    [%{"at" => before}] = Enum.filter(elem(Reads.show(c, ids["?rule"]), 1).history, &(&1["status"] == "Accepted"))

    new = draft("BR", "?new", %{"title" => "A card lasts two years", "text" => "Rule: A card lasts two years.", "supersedes" => [ids["?rule"]]})
    move = %{"record" => ids["?check"], "edge" => %{"to" => ids["?rule"], "rel" => "CITES"}, "successor" => "?new", "sections" => []}
    keep = draft("UC", "?keep", %{"title" => "Keep a card", "text" => "A [[#{ids["?card"]}][card]], as [[#{ids["?dates"]}]] gives.",
                                  "cites" => [%{"to" => ids["?card"], "rel" => "USES"}, %{"to" => ids["?dates"]}]})
    %{"?new" => new_id} = standing!(w, [new, keep], moves: [move], source: "?new")

    # UI-160 §8: The reply that shows a record
    # ADR-191 §Consequences: Keep a node for each move of an edge
    assert {leading(c, ids["?rule"]), leading(c, new_id), leading(c, ids["?rule"], as_of: before), leading(c, new_id, as_of: before)} ==
             {[], [{"Check a card", 1}, {"Lend a book", 2}], [{"Check a card", 1}, {"Lend a book", 2}], []},
           "the edge that moved leads to the successor now, and to the rule it superseded before"

    # UI-160: The reply that shows a record
    assert leading(c, ids["?dates"]) == [{"Keep a card", 1}], "the superseded rule's edges lead nowhere"
  end

  test "a standing record no use case leads to is named, and a use case only where it is of no user's goal and none calls it", %{writer: w, conn: c} do
    ids = lending!(w)
    before = Reads.not_led_to(c)

    for {id, kind, n} <- [{"ADR-90", "ADR", 90}, {"UC-90", "UC", 91}, {"UL-90", "UL", 92}] do
      seed_record(c, id, kind, n)
      seed_status(c, id, "Accepted", n)
    end

    # UI-161 §4: The reply that says what a check of the citations finds
    # BR-274 §2: A use case leads to each record a proposal adds or would cut off
    assert Enum.map(Reads.not_led_to(c), & &1["id"]) -- Enum.map(before, & &1["id"]) == ["UL-90", "UC-90", "ADR-90"], "in the order of their identifiers"

    # UI-161: The reply that says what a check of the citations finds
    assert Enum.map(before, & &1["id"]) -- Map.values(ids) == Enum.map(before, & &1["id"]), "every record of the lending is led to"
  end
end
