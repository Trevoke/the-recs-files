defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_retires_only_a_standing_record"
  defp retiring(id, reason \\ "No longer holds."), do: [retires: [%{"id" => id, "reason" => reason}], title: "Retire it"]

  test "retiring a proposed record is refused at proposing", %{writer: w} do
    {:ok, _} = propose(w, draft("ADR", "?mcp"))
    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Proposed"}]}]} = propose(w, [], retiring("ADR-1"))
  end

  test "Mara's retirement agreed first: Ola's agreement is refused, naming it", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1", "Ola's reason."))
    {:ok, %{proposal: mara}} = propose(w, [], retiring("ADR-1", "Mara's reason."))
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Retired", "version" => ^v, "reason" => "Mara's reason."}]}]} =
             agree(w, ola)
  end

  test "Mara's successor accepted first: Ola's retirement is refused, naming the successor", %{writer: w} do
    _ = standing!(w, draft("ADR", "?http"))
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
    _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}))

    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Superseded", "successors" => ["ADR-2"]}]}]} = agree(w, ola)
  end
end
