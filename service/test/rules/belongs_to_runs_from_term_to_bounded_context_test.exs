defmodule RecsService.Rules.BelongsToRunsFromTermToBoundedContextTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  defp belongs(to), do: %{"cites" => [%{"to" => to, "rel" => "BELONGS_TO"}]}

  test "takes a bounded context record and a term that belongs to it", %{writer: w} do
    assert {:ok, _} = propose(w, [draft("BC", "?bc"), draft("UL", "?ul", belongs("?bc")) | use_case_leading_to([draft("UL", "?ul")])])
  end

  test "shows a term's bounded context by its edge", %{writer: w, conn: c} do
    %{"?bc" => "BC-1", "?ul" => "UL-1"} =
      standing!(w, [draft("BC", "?bc"), draft("UL", "?ul", belongs("?bc")) | use_case_leading_to([draft("UL", "?ul")])])

    assert {:ok, %{cites: [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}} = Reads.show(c, "UL-1")
    assert [%{"from" => "UL-1", "rel" => "BELONGS_TO"}] = Reads.cited_by(c, "BC-1")
  end

  test "refuses a belongs-to edge from a record that is not a term", %{writer: w} do
    assert ["belongs_to_runs_from_term_to_bounded_context"] ==
             broken_rules(propose(w, [draft("BC", "?bc"), draft("BC", "?other", belongs("?bc")) | use_case_leading_to([draft("BC", "?bc"), draft("BC", "?other")])]))
  end

  test "refuses a belongs-to edge to a record that is not a bounded context", %{writer: w} do
    assert ["belongs_to_runs_from_term_to_bounded_context"] ==
             broken_rules(propose(w, [draft("BC", "?bc"), draft("UL", "?other", belongs("?bc")), draft("UL", "?ul", belongs("?other")) | use_case_leading_to([draft("UL", "?other"), draft("UL", "?ul")])]))
  end

  test "revising a term replaces its belongs-to edge", %{writer: w, conn: c} do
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
end
