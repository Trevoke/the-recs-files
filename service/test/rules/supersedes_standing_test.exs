defmodule RecsService.Rules.SupersedesStandingTest do
  use RecsService.RelateCase, async: false

  test "refuses superseding a record that is not Accepted", %{writer: w} do
    {:ok, _} = propose(w, record("F-20261014-bhn8"))

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [
                  %{
                    "record" => "F-20261027-jtb9",
                    "superseded" => "F-20261014-bhn8",
                    "status" => "Proposed"
                  }
                ]
              }
            ]} =
             propose(w, record("F-20261027-jtb9", %{"supersedes" => ["F-20261014-bhn8"]}))
  end

  test "a dissolved feature may be superseded by records of other kinds", %{writer: w} do
    :ok = standing!(w, record("F-20261015-wxwj"))

    assert {:ok, _} =
             propose(w, [
               record("BR-20261128-aaaa", %{"supersedes" => ["F-20261015-wxwj"]}),
               record("UC-20261128-aaaa", %{"supersedes" => ["F-20261015-wxwj"]})
             ])
  end
end
