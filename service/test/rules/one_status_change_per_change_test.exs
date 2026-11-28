defmodule RecsService.Rules.OneStatusChangePerChangeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Writer

  test "refuses a record given two status changes in one change", %{writer: w} do
    id = "UL-20261015-jvrn"

    result =
      Writer.apply_change(w, [
        %{"op" => "propose", "record" => record(id)},
        %{"op" => "accept", "id" => id}
      ])

    assert "one_status_change_per_change" in broken_rules(result)
  end
end
