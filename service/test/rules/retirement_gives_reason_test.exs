defmodule RecsService.Rules.RetirementGivesReasonTest do
  use RecsService.RelateCase, async: false

  test "refuses a retirement with no reason", %{conn: c} do
    seed_chain(c, "UL-1", ["Proposed", "Accepted"])
    seed_status(c, "UL-1", "Retired", 3, " ")

    assert [%{"record" => "UL-1"}] = rule_rows(c, "retirement_gives_reason", %{"stamp" => stamp(3)})
  end
end
