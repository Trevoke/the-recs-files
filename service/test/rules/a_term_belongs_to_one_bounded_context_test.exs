defmodule RecsService.Rules.ATermBelongsToOneBoundedContextTest do
  use RecsService.RelateCase, async: false

  @bc1 "BC-20261202-aaaa"
  @bc2 "BC-20261202-bbbb"
  @ul "UL-20261202-aaaa"

  defp belongs(tos),
    do: %{"cites" => Enum.map(List.wrap(tos), &%{"to" => &1, "rel" => "BELONGS_TO"})}

  test "refuses a term that belongs to two bounded contexts in one change", %{writer: w} do
    assert ["a_term_belongs_to_one_bounded_context"] ==
             broken_rules(propose(w, [record(@bc1), record(@bc2), record(@ul, belongs([@bc1, @bc2]))]))
  end

  test "refuses a stored term revised to belong to two bounded contexts", %{writer: w} do
    {:ok, _} = propose(w, [record(@bc1), record(@bc2), record(@ul, belongs(@bc1))])

    assert ["a_term_belongs_to_one_bounded_context"] ==
             broken_rules(revise(w, record(@ul, belongs([@bc1, @bc2]))))
  end

  test "takes two terms with the same title in two bounded contexts", %{writer: w} do
    assert {:ok, _} =
             propose(w, [
               record(@bc1),
               record(@bc2),
               record(@ul, belongs(@bc1) |> Map.put("title", "Version")),
               record("UL-20261202-bbbb", belongs(@bc2) |> Map.put("title", "Version"))
             ])
  end

  test "takes a term with no bounded context", %{writer: w} do
    assert {:ok, _} = propose(w, [record(@ul)])
  end
end
