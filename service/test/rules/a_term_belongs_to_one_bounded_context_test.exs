defmodule RecsService.Rules.ATermBelongsToOneBoundedContextTest do
  use RecsService.RelateCase, async: false

  @rule "a_term_belongs_to_one_bounded_context"

  defp belongs(tos),
    do: %{"cites" => Enum.map(List.wrap(tos), &%{"to" => &1, "rel" => "BELONGS_TO"})}

  test "refuses a term that belongs to two bounded contexts in one change", %{writer: w} do
    assert [@rule] ==
             broken_rules(
               propose(w, [
                 draft("BC", "?bc1"),
                 draft("BC", "?bc2"),
                 draft("UL", "?ul", belongs(["?bc1", "?bc2"]))
                 | use_case_leading_to([draft("UL", "?ul")])
               ])
             )
  end

  test "refuses a stored term revised to belong to two bounded contexts", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} =
      propose(w, [draft("BC", "?bc1"), draft("BC", "?bc2"), draft("UL", "?ul", belongs("?bc1")) | use_case_leading_to([draft("UL", "?ul"), draft("BC", "?bc2")])])

    revised =
      Map.merge(
        %{"id" => "UL-1", "kind" => "UL", "title" => "Title of UL-1", "text" => "Text of UL-1"},
        belongs(["BC-1", "BC-2"])
      )

    assert [@rule] ==
             broken_rules(revise(w, "TRF-1", %{"records" => [revised]}))
  end

  test "takes two terms with the same title in two bounded contexts", %{writer: w} do
    assert {:ok, _} =
             propose(w, [
               draft("BC", "?bc1"),
               draft("BC", "?bc2"),
               draft("UL", "?ul1", belongs("?bc1") |> Map.put("title", "Version")),
               draft("UL", "?ul2", belongs("?bc2") |> Map.put("title", "Version"))
               | use_case_leading_to([draft("UL", "?ul1"), draft("UL", "?ul2")])
             ])
  end

  test "refuses a term proposed with no bounded context", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?quote"}]}]} =
             propose(w, [draft("UL", "?quote") | use_case_leading_to([draft("UL", "?quote")])])
  end

  test "refuses a term revised to belong to no bounded context", %{writer: w} do
    {:ok, _} = propose(w, [draft("BC", "?bc"), draft("UL", "?quote", belongs("?bc")) | use_case_leading_to([draft("UL", "?quote"), draft("BC", "?bc")])])

    assert [@rule] ==
             broken_rules(
               revise(w, "TRF-1", %{
                 "records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "A price."}]
               })
             )
  end
end
