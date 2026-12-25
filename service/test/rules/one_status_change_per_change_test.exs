defmodule RecsService.Rules.OneStatusChangePerChangeTest do
  use RecsService.RelateCase, async: false

  # BR-196 §2: One status change per record per record change
  test "refuses a record given two status changes in one change", %{conn: c} do
    seed_record(c, "UL-1", "UL", 1)
    seed_status(c, "UL-1", "Proposed", 1)
    seed_status(c, "UL-1", "Accepted", 1)

    assert [%{"record" => "UL-1"}] =
             rule_rows(c, "one_status_change_per_change", %{"stamp" => stamp(1)})
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_status(c, id, "Retired", 1)

    rows = rule_rows(c, "one_status_change_per_change", %{"stamp" => stamp(1)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
