defmodule RecsService.Rules.IdentifierUniqueTest do
  use RecsService.RelateCase, async: false

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "refuses a record whose identifier is already used", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    seed_record(c, "UL-1", "UL", 2)

    assert [%{"record" => "UL-1"}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "refuses two records with one identifier in one change", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    seed_record(c, "UL-1", "UL", 1)

    assert [%{"record" => "UL-1", "n" => 2}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "refuses a proposal and a record with one identifier", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    rows!(c, "CREATE (:Proposal {id: 'UL-1', recorded_at: datetime($at)})", %{"at" => stamp(1)})

    assert [%{"record" => "UL-1"}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), n <- [1, 2], do: seed_record(c, id, id |> String.split("-") |> hd(), n)

    rows = rule_rows(c, "identifier_unique", %{"ids" => ~w(UL-10 BR-12 UL-9 UC-11)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
