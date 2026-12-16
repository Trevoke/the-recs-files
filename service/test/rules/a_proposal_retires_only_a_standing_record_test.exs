defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_retires_only_a_standing_record"
  defp retiring(id, reason \\ "No longer holds."), do: [retires: [%{"id" => id, "reason" => reason}], title: "Retire it"]

  test "retiring a proposed record is refused at proposing", %{writer: w} do
    {:ok, _} = propose(w, [draft("ADR", "?mcp") | use_case_leading_to([draft("ADR", "?mcp")])])
    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Proposed"}]}]} = propose(w, [], retiring("ADR-1"))
  end

  test "Mara's retirement agreed first: Ola's agreement is refused, naming it", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1", "Ola's reason."))
    {:ok, %{proposal: mara}} = propose(w, [], retiring("ADR-1", "Mara's reason."))
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Retired", "version" => ^v, "reason" => "Mara's reason."}]}]} =
             agree(w, ola)
  end

  test "Mara's successor accepted first: Ola's retirement is refused, naming the successor", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
    {:ok, %{proposal: mara}} = propose(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Superseded", "version" => ^v, "successors" => ["ADR-2"]}]}]} = agree(w, ola)
  end

  test "a successor itself superseded since still counts as the successor", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])
    _ = standing!(w, draft("ADR", "?next", %{"supersedes" => ["ADR-2"]}), moves: [leading_move("UC-1", "ADR-2", "?next")])

    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Superseded", "successors" => ["ADR-2"]}]}]} =
             propose(w, [], retiring("ADR-1"))
  end
end
