defmodule RecsService.RelateTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Relate

  test "a statement Relate refuses rolls back its transaction and the connection keeps working",
       %{conn: c} do
    assert {:error, {:relate, _}} =
             Relate.transaction(c, fn tx ->
               Relate.query!(tx, "CREATE (:Probe {n: 1})")
               Relate.query!(tx, "THIS IS NOT CYPHER")
             end)

    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Probe) RETURN count(p) AS n")

    assert {:ok, _} =
             Relate.transaction(c, fn tx -> Relate.query!(tx, "CREATE (:Probe {n: 2})") end)

    assert [%{"n" => 1}] = rows!(c, "MATCH (p:Probe) RETURN count(p) AS n")
  end
end
