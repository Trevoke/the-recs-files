defmodule RecsService.Writer do
  use GenServer

  alias RecsService.{Change, RecordWrites, Relate, Rules}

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

  def apply_change(writer, ops, opts \\ [])

  def apply_change(writer, op, opts) when is_map(op) do
    case Change.parse_op(op) do
      {:ok, change} -> GenServer.call(writer, {:apply_op, change, opts}, 120_000)
      malformed -> malformed
    end
  end

  def apply_change(writer, ops, opts) do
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

  def handle_call({:apply_op, change, opts}, _from, state) do
    dry_run = Keyword.get(opts, :dry_run, false)

    result =
      Relate.transaction(state.conn, fn tx ->
        [%{"t" => t}] = Relate.query!(tx, @stamp)
        version = RecsService.Stamp.nine(t)
        done = RecsService.Proposals.write(tx, change, version)
        params = Map.merge(done.params, %{"stamp" => version, "version" => version})

        case Rules.check(tx, state.rules, params) do
          [] when dry_run -> Relate.rollback(tx, {:dry_run, version})
          [] -> Map.put(done.answer, :version, version)
          refusals -> Relate.rollback(tx, {:refused, refusals})
        end
      end)

    reply =
      case result do
        {:ok, done} -> {:ok, done}
        {:error, {:dry_run, version}} -> {:ok, %{version: version, dry_run: true}}
        {:error, {:refused, refusals}} -> {:refused, refusals}
        {:error, other} -> {:error, other}
      end

    {:reply, reply, state}
  end

  defp write(tx, change, stamp) do
    Enum.each(change.records, &RecordWrites.create(tx, &1, stamp))
    Enum.each(change.revisions, &RecordWrites.replace(tx, &1, stamp))
    Enum.each(change.records ++ change.revisions, &RecordWrites.cite(tx, &1))
    Enum.each(change.status, &RecordWrites.status(tx, &1, stamp))

    accepted = for %{"status" => "Accepted", "id" => id} <- change.status, do: id
    if accepted != [], do: RecordWrites.supersede(tx, accepted, stamp)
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
end
