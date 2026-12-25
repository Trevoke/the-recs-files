defmodule RecsService.Rules.StatusMoveTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  alias RecsService.Writer

  # BR-152: Only a proposed or an accepted record changes status
  test "a proposed record may be accepted or abandoned", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?accepted") | use_case_leading_to([term("?accepted")])])
    {:ok, %{proposal: "TRF-2"}} = propose(w, [term("?abandoned") | use_case_leading_to([term("?abandoned")])])
    assert {:ok, _} = agree(w, "TRF-1")
    assert {:ok, _} = abandon(w, "TRF-2")
  end

  # UC-198 §2: Abandon a proposal
  test "abandon moves a proposed record to Abandoned", %{writer: w, conn: conn} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
    {:ok, _} = abandon(w, "TRF-1")
    rows = rows!(conn, "MATCH (:Record {id: $id})-[:STATUS_CHANGE]->(s:StatusChange) RETURN s.status AS status", %{"id" => "UL-1"})
    assert "Abandoned" in Enum.map(rows, & &1["status"])
  end

  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  test "there is no reject operation", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
    assert {:malformed, _} = Writer.apply_change(w, %{"op" => "reject", "proposal" => "TRF-1"})
  end

  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  test "there is no withdraw operation", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
    assert {:malformed, _} = Writer.apply_change(w, %{"op" => "withdraw", "proposal" => "TRF-1"})
  end

  # BR-152 §3: Only a proposed or an accepted record changes status
  test "an accepted record may be retired", %{writer: w, conn: conn} do
    %{"?term" => "UL-1"} = standing!(w, [term("?term") | use_case_leading_to([term("?term"), "BC-99"])])
    assert :ok = retire!(w, "UL-1", "Reason.")

    rows = rows!(conn, "MATCH (:Record {id: $id})-[:STATUS_CHANGE]->(s:StatusChange) RETURN s.status AS status", %{"id" => "UL-1"})
    assert "Retired" in Enum.map(rows, & &1["status"])
  end

  # BR-152: Only a proposed or an accepted record changes status
  test "refuses accepting a record twice", %{conn: c} do
    seed_chain(c, "UL-1", ["Proposed", "Accepted", "Accepted"])

    assert [%{"record" => "UL-1", "before" => "Accepted", "status" => "Accepted"}] =
             rule_rows(c, "status_move", %{"stamp" => stamp(3)})
  end

  # BR-152 §4: Only a proposed or an accepted record changes status
  test "refuses retiring a proposed record", %{conn: c} do
    seed_chain(c, "UL-1", ["Proposed", "Retired"])

    assert [%{"record" => "UL-1", "before" => "Proposed", "status" => "Retired"}] =
             rule_rows(c, "status_move", %{"stamp" => stamp(2)})
  end

  # BR-152: Only a proposed or an accepted record changes status
  test "refuses any move out of an abandoned record", %{conn: c} do
    for {op, n} <- Enum.with_index(~w(Accepted Retired Abandoned), 1) do
      id = "UL-#{n}"
      seed_chain(c, id, ["Proposed", "Abandoned", op])

      rows = rule_rows(c, "status_move", %{"stamp" => stamp(3)}) |> Enum.filter(&(&1["record"] == id))

      assert match?([%{"record" => ^id, "before" => "Abandoned", "status" => ^op}], rows),
             "the rows that refuse #{id} are one, of its move from Abandoned to #{op}, and not #{inspect(rows)}"
    end
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11) do
      seed_standing(c, id)
      seed_status(c, id, "Accepted", 2)
    end

    rows = rule_rows(c, "status_move", %{"stamp" => stamp(2)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
