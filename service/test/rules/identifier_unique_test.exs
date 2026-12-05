defmodule RecsService.Rules.IdentifierUniqueTest do
  use RecsService.RelateCase, async: false

  test "refuses a record whose identifier is already used", %{conn: c} do
    rows!(c, """
    CREATE (:Record:UL {id: 'UL-1', kind: 'UL', title: 't', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (:Record:UL {id: 'UL-1', kind: 'UL', title: 'Another', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000002Z')})
    """)

    assert [%{"record" => "UL-1"}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end

  test "refuses two records with one identifier in one change", %{conn: c} do
    rows!(c, """
    CREATE (:Record:UL {id: 'UL-1', kind: 'UL', title: 't', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (:Record:UL {id: 'UL-1', kind: 'UL', title: 't', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
    """)

    assert [%{"record" => "UL-1", "n" => 2}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
  end
end
