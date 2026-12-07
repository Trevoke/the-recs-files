defmodule RecsService.SectionMigration do
  alias RecsService.{Relate, Schema}

  @steps [
    sections: "MATCH (p:Part) SET p:Section REMOVE p:Part RETURN count(p) AS n",
    has_section: "MATCH (r)-[h:HAS_PART]->(p) CREATE (r)-[:HAS_SECTION]->(p) DELETE h RETURN count(*) AS n",
    edge_moves: """
    MATCH (m:EdgeMove) WHERE any(k IN coalesce(m.keys, []) WHERE k STARTS WITH 'part:')
    SET m.keys = [k IN m.keys | CASE WHEN k STARTS WITH 'part:' THEN 'section:' + substring(k, 5) ELSE k END]
    RETURN count(m) AS n
    """,
    properties: "MATCH (n) WHERE n.part IS NOT NULL SET n.section = n.part REMOVE n.part RETURN count(n) AS n",
    edge_properties: "MATCH ()-[e]->() WHERE e.part IS NOT NULL SET e.section = e.part REMOVE e.part RETURN count(e) AS n"
  ]

  def run(conn) do
    with {:ok, counts} <- relabel(conn),
         {:ok, _} <- Relate.query(conn, "DROP INDEX partSearch IF EXISTS"),
         {:ok, _} <- Relate.query(conn, "DROP INDEX sectionSearch IF EXISTS"),
         :ok <- Schema.ensure(conn) do
      {:ok, counts}
    end
  end

  defp relabel(conn) do
    Relate.transaction(conn, fn tx ->
      Map.new(@steps, fn {name, cypher} -> {name, n(Relate.query!(tx, cypher))} end)
    end)
  end

  defp n([%{"n" => n}]), do: n
  defp n([]), do: 0
end
