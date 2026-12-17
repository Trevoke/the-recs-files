defmodule RecsService.Rules.RetirementGivesReasonTest do
  use RecsService.RelateCase, async: false

  test "refuses a retirement whose reason is blank", %{writer: w} do
    http = draft("ADR", "?http")
    _ = standing!(w, [http | use_case_leading_to([http])])

    assert {:refused, [%{rule: "retirement_gives_reason", rows: [%{"record" => "ADR-1"}]}]} =
             propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "   "}], title: "Retire it")
  end
end
