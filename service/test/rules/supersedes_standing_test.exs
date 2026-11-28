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

  test "refuses accepting a successor whose predecessor another successor has superseded", %{
    writer: w,
    conn: conn
  } do
    :ok = standing!(w, record("F-20261101-0ad1"))
    {:ok, _} = propose(w, record("F-20261102-ne1a", %{"supersedes" => ["F-20261101-0ad1"]}))
    :ok = standing!(w, record("F-20261103-ne2b", %{"supersedes" => ["F-20261101-0ad1"]}))
    before = rows!(conn, "MATCH (n) RETURN count(n) AS n")

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [
                  %{
                    "record" => "F-20261102-ne1a",
                    "superseded" => "F-20261101-0ad1",
                    "status" => "Superseded"
                  }
                ]
              }
            ]} = accept(w, "F-20261102-ne1a")

    assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
  end

  test "refuses accepting a successor whose predecessor has been retired", %{
    writer: w,
    conn: conn
  } do
    :ok = standing!(w, record("F-20261101-0ad1"))
    {:ok, _} = propose(w, record("F-20261102-ne1a", %{"supersedes" => ["F-20261101-0ad1"]}))

    {:ok, _} =
      RecsService.Writer.apply_change(w, [
        %{"op" => "retire", "id" => "F-20261101-0ad1", "reason" => "no longer wanted"}
      ])

    before = rows!(conn, "MATCH (n) RETURN count(n) AS n")

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "F-20261102-ne1a", "status" => "Retired"}]
              }
            ]} = accept(w, "F-20261102-ne1a")

    assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
  end
end
