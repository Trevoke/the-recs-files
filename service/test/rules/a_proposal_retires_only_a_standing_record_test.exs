defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_retires_only_a_standing_record"
  defp retiring(id, reason \\ "No longer holds."), do: [retires: [%{"id" => id, "reason" => reason}], title: "Retire it"]

  # BR-210 §4: A proposal retires only a standing record
  test "retiring a proposed record is refused at proposing", %{writer: w} do
    {:ok, _} = propose(w, [draft("ADR", "?mcp") | use_case_leading_to([draft("ADR", "?mcp")])])
    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Proposed"}]}]} = propose(w, [], retiring("ADR-1"))
  end

  # BR-210 §2: A proposal retires only a standing record
  # IO-197: The service's answer to a record change
  test "Mara's retirement agreed first: Ola's agreement is refused, naming it", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1", "Ola's reason."))
    {:ok, %{proposal: mara}} = propose(w, [], retiring("ADR-1", "Mara's reason."))
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Retired", "version" => ^v, "reason" => "Mara's reason."}]}]} =
             agree(w, ola)
  end

  # BR-210 §3: A proposal retires only a standing record
  test "Mara's successor accepted first: Ola's retirement is refused, naming the successor", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
    {:ok, %{proposal: mara}} = propose(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])
    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Superseded", "version" => ^v, "successors" => ["ADR-2"]}]}]} = agree(w, ola)
  end

  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  # IO-197 §proposal, §refused: The service's answer to a record change
  # BR-210: A proposal retires only a standing record
  test "a refused proposal gives no number of its own, and a refused agreement gives the proposal's", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
    :ok = retire!(w, "ADR-1", "Mara's reason.")

    assert {:refused, [%{rule: @rule, rows: [%{"proposal" => made}]}]} = propose(w, [], retiring("ADR-1"))
    assert made == nil, "the answer to a proposal that was not made gives no proposal, and not #{inspect(made)}"
    assert {:refused, [%{rule: @rule, rows: [%{"proposal" => ^ola}]}]} = agree(w, ola)
  end

  # BR-210: A proposal retires only a standing record
  test "a successor itself superseded since still counts as the successor", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])
    _ = standing!(w, draft("ADR", "?next", %{"supersedes" => ["ADR-2"]}), moves: [leading_move("UC-1", "ADR-2", "?next")])

    assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Superseded", "successors" => ["ADR-2"]}]}]} =
             propose(w, [], retiring("ADR-1"))
  end

  test "the rows come in the order of the identifiers of the records retired", %{conn: c} do
    for {id, n} <- Enum.with_index(~w(UL-10 BR-12 UL-9 UC-11), 1), do: seed_record(c, id, id |> String.split("-") |> hd(), n)

    rows = rule_rows(c, @rule, %{"proposal" => "TRF-9", "retires" => for(id <- ~w(UL-10 BR-12 UL-9 UC-11), do: %{"id" => id}), "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["retired"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end

  test "a row lists the successors in the order of their identifiers", %{conn: c} do
    seed_record(c, "ADR-9", "ADR", 1)
    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

    rows = rule_rows(c, @rule, %{"proposal" => "TRF-9", "retires" => [%{"id" => "ADR-9"}], "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["successors"]) == [~w(UL-9 UL-10 UC-11 BR-12)],
           "the row lists the successors UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
