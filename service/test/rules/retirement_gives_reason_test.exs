defmodule RecsService.Rules.RetirementGivesReasonTest do
  use RecsService.RelateCase, async: false

  test "refuses a retirement whose reason is blank", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))

    assert {:refused, [%{rule: "retirement_gives_reason", rows: [%{"record" => "ADR-1"}]}]} =
             propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "   "}], title: "Retire it")
  end
end
