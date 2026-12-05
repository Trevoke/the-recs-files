defmodule RecsService.Rules.SupersedesStandingTest do
  use RecsService.RelateCase, async: false

  test "refuses superseding a record that is not Accepted", %{writer: w} do
    {:ok, %{ids: %{"?old" => "F-1"}}} = propose(w, draft("F", "?old"))

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "F-2", "superseded" => "F-1", "status" => "Proposed"}]
              }
            ]} =
             propose(w, draft("F", "?new", %{"supersedes" => ["F-1"]}))
  end

  test "a dissolved feature may be superseded by records of other kinds", %{writer: w} do
    %{"?old" => "F-1"} = standing!(w, draft("F", "?old"))

    assert {:ok, _} =
             propose(w, [
               draft("BR", "?br", %{"supersedes" => ["F-1"]}),
               draft("UC", "?uc", %{"supersedes" => ["F-1"]})
             ])
  end

  test "refuses accepting a successor whose predecessor another successor has superseded", %{
    writer: w,
    conn: conn
  } do
    %{"?old" => "F-1"} = standing!(w, draft("F", "?old"))
    {:ok, %{proposal: "TRF-2", ids: %{"?first" => "F-2"}}} = propose(w, draft("F", "?first", %{"supersedes" => ["F-1"]}))
    %{"?second" => "F-3"} = standing!(w, draft("F", "?second", %{"supersedes" => ["F-1"]}))
    before = rows!(conn, "MATCH (n) RETURN count(n) AS n")

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "F-2", "superseded" => "F-1", "status" => "Superseded"}]
              }
            ]} = agree(w, "TRF-2")

    assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
  end

  test "refuses accepting a successor whose predecessor has been retired", %{
    writer: w,
    conn: conn
  } do
    %{"?old" => "F-1"} = standing!(w, draft("F", "?old"))
    {:ok, %{proposal: "TRF-2"}} = propose(w, draft("F", "?first", %{"supersedes" => ["F-1"]}))
    :ok = retire!(w, "F-1", "no longer wanted")
    before = rows!(conn, "MATCH (n) RETURN count(n) AS n")

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "F-2", "status" => "Retired"}]
              }
            ]} = agree(w, "TRF-2")

    assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
  end
end
