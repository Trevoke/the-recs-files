defmodule RecsService.Schema do
  alias RecsService.Relate

  @statements [
    "MERGE (k:Clock {id:'recs'}) ON CREATE SET k.last = datetime('1970-01-01T00:00:00Z')",
    "CREATE RANGE INDEX record_id IF NOT EXISTS FOR (r:Record) ON (r.id)",
    "CREATE RANGE INDEX record_former_id IF NOT EXISTS FOR (r:Record) ON (r.former_id)",
    "CREATE RANGE INDEX record_recorded_at IF NOT EXISTS FOR (r:Record) ON (r.recorded_at)",
    "CREATE FULLTEXT INDEX recordSearch IF NOT EXISTS FOR (n:Record) ON EACH [n.title, n.text]",
    "CREATE FULLTEXT INDEX sectionSearch IF NOT EXISTS FOR (n:Section) ON EACH [n.key, n.text]"
  ]

  def ensure(conn) do
    Enum.reduce_while(@statements, :ok, fn statement, :ok ->
      case Relate.query(conn, statement) do
        {:ok, _} -> {:cont, :ok}
        {:error, message} -> {:halt, {:error, {statement, message}}}
      end
    end)
  end
end
