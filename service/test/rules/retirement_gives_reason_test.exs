defmodule RecsService.Rules.RetirementGivesReasonTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Writer

  test "refuses a retirement with no reason", %{writer: w} do
    :ok = standing!(w, record("UL-20261015-jvrn"))

    assert ["retirement_gives_reason"] ==
             broken_rules(
               Writer.apply_change(w, [%{"op" => "retire", "id" => "UL-20261015-jvrn"}])
             )
  end
end
