defmodule RecsService.Rules.OneStatusChangePerChangeTest do
  use RecsService.RelateCase, async: false

  test "refuses a record given two status changes in one change", %{conn: c} do
    rows!(c, """
    CREATE (r:Record:UL {id: 'UL-1', kind: 'UL', title: 't', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-12-03T00:00:00.000000001Z')})
    """)

    assert [%{"record" => "UL-1"}] =
             rule_rows(c, "one_status_change_per_change", %{"stamp" => "2026-12-03T00:00:00.000000001Z"})
  end
end
