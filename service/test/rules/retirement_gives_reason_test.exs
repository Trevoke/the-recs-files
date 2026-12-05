defmodule RecsService.Rules.RetirementGivesReasonTest do
  use RecsService.RelateCase, async: false

  test "refuses a retirement with no reason", %{writer: w, conn: c} do
    %{"?term" => "UL-1"} = standing!(w, draft("UL", "?term"))

    rows!(c, """
    MATCH (r:Record {id: 'UL-1'})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime('2099-01-01T00:00:00.000000001Z'), reason: ' '})
    """)

    assert [%{"record" => "UL-1"}] =
             rule_rows(c, "retirement_gives_reason", %{"stamp" => "2099-01-01T00:00:00.000000001Z"})
  end
end
