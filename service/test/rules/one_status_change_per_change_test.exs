defmodule RecsService.Rules.OneStatusChangePerChangeTest do
  use RecsService.RelateCase, async: false

  test "refuses a record given two status changes in one change", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    seed_status(c, "UL-1", "Proposed", 1)
    seed_status(c, "UL-1", "Accepted", 1)

    assert [%{"record" => "UL-1"}] =
             rule_rows(c, "one_status_change_per_change", %{"stamp" => stamp(1)})
  end
end
