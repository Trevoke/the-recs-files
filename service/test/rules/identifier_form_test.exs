defmodule RecsService.Rules.IdentifierFormTest do
  use RecsService.RelateCase, async: false

  test "takes an identifier of its kind's prefix, a date and four characters", %{writer: w} do
    for id <-
          ~w(UC-20261128-ab12 BR-20261128-zz00 PERF-20261128-0v6s SG-20261128-77gd ADR-20261015-p3cx) do
      assert {:ok, _} = propose(w, record(id))
    end
  end

  test "refuses an identifier out of form", %{writer: w} do
    for id <- ~w(BR-1 UL-2026101-jvrn UL-20261015-JVRN UL-20261015-jvri UL-20261015-jvrnn) do
      assert ["identifier_form"] == broken_rules(propose(w, record(id))), id
    end
  end

  test "refuses a prefix that is not the record's kind", %{writer: w} do
    assert ["identifier_form"] ==
             broken_rules(propose(w, record("BR-20261128-aaaa", %{"kind" => "UC"})))
  end
end
