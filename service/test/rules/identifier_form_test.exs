defmodule RecsService.Rules.IdentifierFormTest do
  use RecsService.RelateCase, async: false

  defp kind(id), do: id |> String.split("-") |> hd()

  test "takes an identifier of its kind's prefix, a date and four characters", %{conn: c} do
    ids = ~w(UC-20261128-ab12 BR-20261128-zz00 PERF-20261128-0v6s SG-20261128-77gd ADR-20261015-p3cx)

    for {id, n} <- Enum.with_index(ids, 1) do
      seed_record(c, id, kind(id), n)
      assert [] == rule_rows(c, "identifier_form", %{"stamp" => stamp(n)}), id
    end
  end

  test "refuses an identifier out of form", %{conn: c} do
    ids = ~w(BR-0 UL-2026101-jvrn UL-20261015-JVRN UL-20261015-jvri UL-20261015-jvrnn)

    for {id, n} <- Enum.with_index(ids, 1) do
      seed_record(c, id, kind(id), n)
      assert [%{"record" => ^id}] = rule_rows(c, "identifier_form", %{"stamp" => stamp(n)})
    end
  end

  test "refuses a prefix that is not the record's kind", %{conn: c} do
    seed_record(c, "BR-20261128-aaaa", "UC", 1)

    assert [%{"record" => "BR-20261128-aaaa", "kind" => "UC"}] =
             rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
  end

  test "takes an identifier of its kind's prefix and a number", %{conn: c} do
    seed_record(c, "UL-12", "UL", 1)
    assert [] == rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
  end
end
