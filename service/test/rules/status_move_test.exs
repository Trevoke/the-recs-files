defmodule RecsService.Rules.StatusMoveTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Writer
  @id "UL-20261015-jvrn"

  defp move(w, op, id \\ @id),
    do: Writer.apply_change(w, [%{"op" => op, "id" => id, "reason" => "Reason."}])

  test "a proposed record may be accepted or abandoned", %{writer: w} do
    for {op, n} <- [{"accept", "a"}, {"abandon", "b"}] do
      id = "UL-20261015-jvr#{n}"
      {:ok, _} = propose(w, record(id))
      assert {:ok, _} = move(w, op, id)
    end
  end

  test "abandon moves a proposed record to Abandoned", %{writer: w, conn: conn} do
    {:ok, _} = propose(w, record(@id))
    {:ok, _} = move(w, "abandon")
    rows = rows!(conn, "MATCH (:Record {id: $id})-[:STATUS_CHANGE]->(s:StatusChange) RETURN s.status AS status", %{"id" => @id})
    assert "Abandoned" in Enum.map(rows, & &1["status"])
  end

  test "there is no reject operation", %{writer: w} do
    {:ok, _} = propose(w, record(@id))
    assert {:malformed, _} = move(w, "reject")
  end

  test "there is no withdraw operation", %{writer: w} do
    {:ok, _} = propose(w, record(@id))
    assert {:malformed, _} = move(w, "withdraw")
  end

  test "an accepted record may be retired", %{writer: w} do
    :ok = standing!(w, record(@id))
    assert {:ok, _} = move(w, "retire")
  end

  test "refuses accepting a record twice", %{writer: w} do
    :ok = standing!(w, record(@id))

    assert {:refused,
            [
              %{
                rule: "status_move",
                rows: [%{"record" => @id, "before" => "Accepted", "status" => "Accepted"}]
              }
            ]} =
             move(w, "accept")
  end

  test "refuses retiring a proposed record", %{writer: w} do
    {:ok, _} = propose(w, record(@id))
    assert ["status_move"] == broken_rules(move(w, "retire"))
  end

  test "refuses any move out of an abandoned record", %{writer: w} do
    {:ok, _} = propose(w, record(@id))
    {:ok, _} = move(w, "abandon")

    for op <- ~w(accept retire abandon),
        do: assert(["status_move"] == broken_rules(move(w, op)), op)
  end
end
