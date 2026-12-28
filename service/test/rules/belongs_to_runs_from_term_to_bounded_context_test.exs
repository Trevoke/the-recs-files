defmodule RecsService.Rules.BelongsToRunsFromTermToBoundedContextTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  defp belongs(to), do: %{"cites" => [%{"to" => to, "rel" => "BELONGS_TO"}]}

  # BR-308: A record has edges only to its category and those it points to
  # ADR-222 §Decision: Each UL term and each bounded context is a record of its own
  test "takes a bounded context record and a UL term that belongs to it", %{writer: w} do
    assert {:ok, _} = propose(w, [draft("BC", "?bc"), draft("UL", "?ul", belongs("?bc")) | use_case_leading_to([draft("UL", "?ul")])])
  end

  # ADR-222 §Consequences: Each UL term and each bounded context is a record of its own
  test "shows a UL term's bounded context by its edge", %{writer: w, conn: c} do
    %{"?bc" => "BC-1", "?ul" => "UL-1"} =
      standing!(w, [draft("BC", "?bc"), draft("UL", "?ul", belongs("?bc")) | use_case_leading_to([draft("UL", "?ul")])])

    assert {:ok, %{cites: [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}} = Reads.show(c, "UL-1")
    # UI-148: The reply that lists the records with an edge to a record
    assert [%{"from" => "UL-1", "rel" => "BELONGS_TO"}] = Reads.cited_by(c, "BC-1")
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # DD-67: Edge
  test "refuses a belongs-to edge from a record that is not a UL term", %{writer: w} do
    assert ["belongs_to_runs_from_term_to_bounded_context"] ==
             broken_rules(propose(w, [draft("BC", "?bc"), draft("BC", "?other", belongs("?bc")) | use_case_leading_to([draft("BC", "?bc"), draft("BC", "?other")])]))
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # DD-67: Edge
  test "refuses a belongs-to edge to a record that is not a bounded context", %{writer: w} do
    assert ["belongs_to_runs_from_term_to_bounded_context"] ==
             broken_rules(propose(w, [draft("BC", "?bc"), draft("UL", "?other", belongs("?bc")), draft("UL", "?ul", belongs("?other")) | use_case_leading_to([draft("UL", "?other"), draft("UL", "?ul")])]))
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "revising a UL term replaces its belongs-to edge", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-1"}} =
      propose(w, [draft("BC", "?bc1"), draft("BC", "?bc2"), draft("UL", "?ul", belongs("?bc1")) | use_case_leading_to([draft("UL", "?ul"), draft("BC", "?bc1"), draft("BC", "?bc2")])])

    revised =
      Map.merge(
        %{"id" => "UL-1", "kind" => "UL", "title" => "Title of UL-1", "text" => "Text of UL-1"},
        belongs("BC-2")
      )

    {:ok, _} = revise(w, "TRF-1", %{"records" => [revised]})

    assert [%{"to" => "BC-2"}] =
             rows!(c, "MATCH (:Record {id:'UL-1'})-[:BELONGS_TO]->(t) RETURN t.id AS to")
  end

  test "the rows come in the order of their records' identifiers, then of those they belong to", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)
    for id <- ~w(UL-20 BR-14 UL-8 UC-13), do: seed_standing(c, id)

    rows = rule_rows(c, "belongs_to_runs_from_term_to_bounded_context", %{"cites" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"from" => r, "to" => t, "rel" => "BELONGS_TO"})})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["belongs_to"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the one it belongs to, UL-8, UL-20, UC-13 and BR-14"
  end
end
