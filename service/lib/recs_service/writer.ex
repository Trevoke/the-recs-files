defmodule RecsService.Writer do
  use GenServer

  alias RecsService.{Change, Relate, Rules}

  @stamp """
  MATCH (k:Clock {id:'recs'})
  WITH k, CASE WHEN datetime.statement() > k.last THEN datetime.statement()
               ELSE k.last + duration({nanoseconds: 1}) END AS t
  SET k.last = t
  RETURN toString(t) AS t
  """

  def start_link(opts) do
    case Keyword.get(opts, :name, __MODULE__) do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  def apply_change(writer, ops, opts \\ []) do
    case Change.parse(ops) do
      {:ok, change} -> GenServer.call(writer, {:apply, change, opts}, 120_000)
      malformed -> malformed
    end
  end

  @impl true
  def init(opts), do: {:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load()}}

  @impl true
  def handle_call({:apply, change, opts}, _from, state) do
    dry_run = Keyword.get(opts, :dry_run, false)

    result =
      Relate.transaction(state.conn, fn tx ->
        [%{"t" => t}] = Relate.query!(tx, @stamp)
        stamp = RecsService.Stamp.nine(t)
        write(tx, change, stamp)
        params = change.params |> Map.put("stamp", stamp) |> accepted_supersedes(tx)

        case Rules.check(tx, state.rules, params) do
          [] when dry_run -> Relate.rollback(tx, {:dry_run, stamp})
          [] -> %{stamp: stamp}
          refusals -> Relate.rollback(tx, {:refused, refusals})
        end
      end)

    reply =
      case result do
        {:ok, done} -> {:ok, done}
        {:error, {:dry_run, stamp}} -> {:ok, %{stamp: stamp, dry_run: true}}
        {:error, {:refused, refusals}} -> {:refused, refusals}
        {:error, other} -> {:error, other}
      end

    {:reply, reply, state}
  end

  defp write(tx, change, stamp) do
    Enum.each(change.records, &propose(tx, &1, stamp))
    Enum.each(change.revisions, &revise(tx, &1, stamp))
    Enum.each(change.records ++ change.revisions, &cite(tx, &1))
    Enum.each(change.status, &status(tx, &1, stamp))

    accepted = for %{"status" => "Accepted", "id" => id} <- change.status, do: id
    if accepted != [], do: supersede(tx, accepted, stamp)
  end

  defp accepted_supersedes(params, tx) do
    ids = for %{"status" => "Accepted", "id" => id} <- params["status"], do: id

    stored =
      Relate.query!(
        tx,
        """
        UNWIND $ids AS id
        MATCH (n:Record {id: id})-[:SUPERSEDES]->(o:Record)
        RETURN DISTINCT n.id AS new, o.id AS old
        """,
        %{ids: ids}
      )

    Map.update!(params, "supersedes", &Enum.uniq(&1 ++ stored))
  end

  defp propose(tx, record, stamp) do
    Relate.query!(
      tx,
      """
      CREATE (r:Record:#{record["kind"]} {id: $id, kind: $kind, title: $title, text: $text, recorded_at: datetime($t)})
      SET r += $fields
      CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime($t)})
      """,
      %{
        id: record["id"],
        kind: record["kind"],
        title: record["title"],
        text: record["text"],
        fields: record["fields"],
        t: stamp
      }
    )

    fill(tx, record, stamp)
  end

  defp revise(tx, record, stamp) do
    Relate.query!(
      tx,
      "MATCH (:Record {id: $id})-[:HAS_PART]->(p:Part) DETACH DELETE p",
      %{id: record["id"]}
    )

    Relate.query!(
      tx,
      """
      MATCH (:Record {id: $id})-[e]->(:Record)
      WHERE type(e) IN $rels
      DELETE e
      """,
      %{id: record["id"], rels: ["SUPERSEDES" | Change.rels()]}
    )

    Relate.query!(
      tx,
      """
      MATCH (r:Record {id: $id})
      SET r = {id: $id, kind: $kind, title: $title, text: $text, recorded_at: datetime($t)}
      SET r += $fields
      """,
      %{
        id: record["id"],
        kind: record["kind"],
        title: record["title"],
        text: record["text"],
        fields: record["fields"],
        t: stamp
      }
    )

    fill(tx, record, stamp)
  end

  defp fill(tx, record, stamp) do
    record["parts"]
    |> Enum.group_by(& &1["kind"])
    |> Enum.each(fn {kind, parts} ->
      Relate.query!(
        tx,
        """
        MATCH (r:Record {id: $id}) WHERE r.recorded_at = datetime($t)
        UNWIND $parts AS p
        CREATE (r)-[:HAS_PART]->(:Part:#{kind} {kind: p.kind, key: p.key, text: p.text, order: p.order})
        """,
        %{id: record["id"], t: stamp, parts: parts}
      )
    end)

    interests = Enum.filter(record["parts"], &(&1["stakeholder"] != nil))

    if interests != [] do
      Relate.query!(
        tx,
        """
        MATCH (r:Record {id: $id}) WHERE r.recorded_at = datetime($t)
        UNWIND $parts AS p
        MATCH (r)-[:HAS_PART]->(i:Part {key: p.key, kind: p.kind})
        MERGE (s:Stakeholder {name: p.stakeholder})
        CREATE (i)-[:HELD_BY]->(s)
        """,
        %{id: record["id"], t: stamp, parts: interests}
      )
    end

    if record["supersedes"] != [] do
      Relate.query!(
        tx,
        """
        MATCH (r:Record {id: $id}) WHERE r.recorded_at = datetime($t)
        UNWIND $olds AS old
        MATCH (o:Record {id: old}) WHERE o.recorded_at < datetime($t)
        CREATE (r)-[:SUPERSEDES]->(o)
        """,
        %{id: record["id"], t: stamp, olds: record["supersedes"]}
      )
    end
  end

  defp cite(tx, record) do
    record["cites"]
    |> Enum.group_by(& &1["rel"])
    |> Enum.each(fn {rel, cites} ->
      Relate.query!(
        tx,
        """
        UNWIND $cites AS c
        MATCH (r:Record {id: c.from})
        MATCH (t:Record {id: c.to})
        OPTIONAL MATCH (r)-[:HAS_PART]->(fp:Part {key: c.part})
        WITH r, t, c, CASE WHEN c.part IS NULL THEN r ELSE fp END AS source
        WHERE source IS NOT NULL
        CREATE (source)-[:#{rel} {sections: c.sections}]->(t)
        """,
        %{cites: cites}
      )
    end)
  end

  defp status(tx, s, stamp) do
    Relate.query!(
      tx,
      """
      MATCH (r:Record {id: $id})
      CREATE (r)-[:STATUS_CHANGE]->(c:StatusChange {status: $status, at: datetime($t)})
      SET c.reason = $reason
      """,
      %{id: s["id"], status: s["status"], reason: s["reason"], t: stamp}
    )
  end

  defp supersede(tx, accepted, stamp) do
    Relate.query!(
      tx,
      """
      UNWIND $ids AS id
      MATCH (:Record {id: id})-[:SUPERSEDES]->(o:Record)
      WITH DISTINCT o
      CALL (o) {
        OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(x:StatusChange)
        WHERE x.at < datetime($t)
        RETURN x.status AS before
        ORDER BY x.at DESC
        LIMIT 1
      }
      WITH o, before WHERE before = 'Accepted'
      CREATE (o)-[:STATUS_CHANGE]->(:StatusChange {status: 'Superseded', at: datetime($t)})
      """,
      %{ids: accepted, t: stamp}
    )
  end
end
