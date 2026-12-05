defmodule RecsService.Rules.StatusMoveTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Writer

  defp stamp(n), do: "2026-12-03T00:00:00.00000000#{n}Z"

  defp seed_chain(c, id, statuses) do
    rows!(c, """
    CREATE (r:Record:UL {id: '#{id}', kind: 'UL', title: 't', text: 't', recorded_at: datetime('#{stamp(1)}')})
    """)

    for {status, n} <- Enum.with_index(statuses, 1) do
      rows!(
        c,
        "MATCH (r:Record {id: $id}) CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: $status, at: datetime($at)})",
        %{"id" => id, "status" => status, "at" => stamp(n)}
      )
    end
  end

  test "a proposed record may be accepted or abandoned", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UL", "?accepted"))
    {:ok, %{proposal: "TRF-2"}} = propose(w, draft("UL", "?abandoned"))
    assert {:ok, _} = agree(w, "TRF-1")
    assert {:ok, _} = abandon(w, "TRF-2")
  end

  test "abandon moves a proposed record to Abandoned", %{writer: w, conn: conn} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UL", "?term"))
    {:ok, _} = abandon(w, "TRF-1")
    rows = rows!(conn, "MATCH (:Record {id: $id})-[:STATUS_CHANGE]->(s:StatusChange) RETURN s.status AS status", %{"id" => "UL-1"})
    assert "Abandoned" in Enum.map(rows, & &1["status"])
  end

  test "there is no reject operation", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UL", "?term"))
    assert {:malformed, _} = Writer.apply_change(w, %{"op" => "reject", "proposal" => "TRF-1"})
  end

  test "there is no withdraw operation", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UL", "?term"))
    assert {:malformed, _} = Writer.apply_change(w, %{"op" => "withdraw", "proposal" => "TRF-1"})
  end

  test "an accepted record may be retired", %{writer: w} do
    %{"?term" => "UL-1"} = standing!(w, draft("UL", "?term"))
    assert :ok = retire!(w, "UL-1", "Reason.")
  end

  test "refuses accepting a record twice", %{conn: c} do
    rows!(c, """
    CREATE (r:Record:UL {id: 'UL-1', kind: 'UL', title: 't', text: 't', recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-12-03T00:00:00.000000001Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-12-03T00:00:00.000000002Z')})
    CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-12-03T00:00:00.000000003Z')})
    """)

    assert [%{"record" => "UL-1", "before" => "Accepted", "status" => "Accepted"}] =
             rule_rows(c, "status_move", %{"stamp" => "2026-12-03T00:00:00.000000003Z"})
  end

  test "refuses retiring a proposed record", %{conn: c} do
    seed_chain(c, "UL-1", ["Proposed", "Retired"])

    assert [%{"record" => "UL-1", "before" => "Proposed", "status" => "Retired"}] =
             rule_rows(c, "status_move", %{"stamp" => stamp(2)})
  end

  test "refuses any move out of an abandoned record", %{conn: c} do
    for {op, n} <- Enum.with_index(~w(Accepted Retired Abandoned), 1) do
      id = "UL-#{n}"
      seed_chain(c, id, ["Proposed", "Abandoned", op])

      assert [%{"record" => ^id, "before" => "Abandoned", "status" => ^op}] =
               rule_rows(c, "status_move", %{"stamp" => stamp(3)}) |> Enum.filter(&(&1["record"] == id)),
             op
    end
  end
end
