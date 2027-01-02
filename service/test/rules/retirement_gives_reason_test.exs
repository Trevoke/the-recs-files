defmodule RecsService.Rules.RetirementGivesReasonTest do
  use RecsService.RelateCase, async: false

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-65 §v1: Retirement
  test "refuses a retirement whose reason is blank", %{writer: w} do
    http = draft("ADR", "?http")
    _ = standing!(w, [http | use_case_leading_to([http])])

    assert {:refused, [%{rule: "retirement_gives_reason", rows: [%{"record" => "ADR-1"}]}]} =
             propose(w, [], retires: [%{"id" => "ADR-1", "reason" => " \n "}], title: "Retire it")
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    rows = rule_rows(c, "retirement_gives_reason", %{"retires" => for(id <- ~w(UL-10 BR-12 UL-9 UC-11), do: %{"id" => id, "reason" => " "})})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
