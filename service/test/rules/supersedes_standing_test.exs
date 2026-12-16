defmodule RecsService.Rules.SupersedesStandingTest do
  use RecsService.RelateCase, async: false

  test "refuses superseding a record that is not Accepted", %{writer: w} do
    {:ok, %{ids: %{"?old" => "F-1"}}} = propose(w, draft("F", "?old"))

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "?new", "superseded" => "F-1", "status" => "Proposed"}]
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

  test "Mara's retirement agreed first: Ola's successor is refused at agreement, naming the retirement and its reason", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    {:ok, %{proposal: ola}} = propose(w, draft("ADR", "?ola", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?ola")])
    :ok = retire!(w, "ADR-1", "Every service is reached over MCP.")

    assert {:refused, refusals} = agree(w, ola)
    assert %{rows: [%{"superseded" => "ADR-1", "status" => "Retired", "reason" => "Every service is reached over MCP."}]} =
             Enum.find(refusals, &(&1.rule == "supersedes_standing"))
  end

  test "a successor itself superseded since still counts as the successor", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])
    _ = standing!(w, draft("ADR", "?next", %{"supersedes" => ["ADR-2"]}), moves: [leading_move("UC-1", "ADR-2", "?next")])

    assert {:refused, refusals} = propose(w, [draft("ADR", "?ola", %{"supersedes" => ["ADR-1"]}) | use_case_leading_to([draft("ADR", "?ola")])])
    assert %{rows: [%{"superseded" => "ADR-1", "status" => "Superseded", "successors" => ["ADR-2"]}]} =
             Enum.find(refusals, &(&1.rule == "supersedes_standing"))
  end
end
