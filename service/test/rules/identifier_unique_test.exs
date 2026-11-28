defmodule RecsService.Rules.IdentifierUniqueTest do
  use RecsService.RelateCase, async: false

  test "refuses a record whose identifier is already used", %{writer: w} do
    {:ok, _} = propose(w, record("UL-20261015-jvrn"))

    assert {:refused, [%{rule: "identifier_unique", rows: [%{"record" => "UL-20261015-jvrn"}]}]} =
             propose(w, record("UL-20261015-jvrn", %{"title" => "Another"}))
  end

  test "refuses two records with one identifier in one change", %{writer: w} do
    assert ["identifier_unique"] ==
             broken_rules(propose(w, [record("UL-20261015-jvrn"), record("UL-20261015-jvrn")]))
  end
end
