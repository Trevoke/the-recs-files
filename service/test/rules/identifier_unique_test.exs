defmodule RecsService.Rules.IdentifierUniqueTest do
  use RecsService.RelateCase, async: false

  test "refuses a record whose identifier is already used", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    seed_record(c, "UL-1", "UL", 2)

    assert [%{"record" => "UL-1"}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end

  test "refuses two records with one identifier in one change", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    seed_record(c, "UL-1", "UL", 1)

    assert [%{"record" => "UL-1", "n" => 2}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end

  test "refuses a proposal and a record with one identifier", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    rows!(c, "CREATE (:Proposal {id: 'UL-1', recorded_at: datetime($at)})", %{"at" => stamp(1)})

    assert [%{"record" => "UL-1"}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end
end
