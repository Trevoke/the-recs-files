defmodule RecsService.Rules.IdentifierFormTest do
  use RecsService.RelateCase, async: false

  defp kind(id), do: id |> String.split("-") |> hd()

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  # DD-63 §v1: Identifier
  test "refuses an identifier out of form", %{conn: c} do
    ids = ~w(BR-0 UL-2026101-jvrn UL-20261015-JVRN UL-20261015-jvri UL-20261015-jvrnn)

    for {id, n} <- Enum.with_index(ids, 1) do
      seed_record(c, id, kind(id), n)
      assert [%{"record" => ^id}] = rule_rows(c, "identifier_form", %{"stamp" => stamp(n)})
    end
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "refuses a prefix that is not the record's kind", %{conn: c} do
    seed_record(c, "BR-20261128-aaaa", "UC", 1)

    assert [%{"record" => "BR-20261128-aaaa", "kind" => "UC"}] =
             rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "takes an identifier of its kind's prefix and a number", %{conn: c} do
    seed_record(c, "UL-12", "UL", 1)
    assert [] == rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "refuses a dated identifier", %{conn: c} do
    seed_record(c, "UL-20261015-jvrn", "UL", 1)

    assert [%{"record" => "UL-20261015-jvrn"}] = rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "refuses a proposal whose identifier is not TRF and a number", %{conn: c} do
    rows!(c, "CREATE (:Proposal {id: 'TRF-01', recorded_at: datetime($at)})", %{"at" => stamp(1)})

    assert [%{"record" => "TRF-01", "kind" => "TRF"}] = rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for id <- ~w(UL-010 BR-012 UL-09 UC-011), do: seed_record(c, id, kind(id), 1)

    rows = rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-09 UL-010 UC-011 BR-012),
           "the rows name UL-09, UL-010, UC-011 and BR-012 in the order of their identifiers"
  end
end
