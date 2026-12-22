defmodule RecsService.Writer do
  use GenServer

  alias RecsService.{Change, Relate, Rules}

  # ADR-205 §Decision: Take each record change's version from Relate's clock
  @stamp """
  MATCH (k:Clock {id:'recs'})
  WITH k, CASE WHEN datetime.statement() > k.last THEN datetime.statement()
               ELSE k.last + duration({nanoseconds: $step}) END AS t
  SET k.last = t
  RETURN toString(t) AS t
  """

  def start_link(opts) do
    case Keyword.get(opts, :name, __MODULE__) do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  def apply_change(writer, op, opts \\ []) do
    case Change.parse_op(op) do
      {:ok, change} -> GenServer.call(writer, {:apply_op, change, opts}, 120_000)
      malformed -> malformed
    end
  end

  @impl true
  def init(opts), do: {:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load()}}

  @impl true
  def handle_call({:apply_op, change, opts}, _from, state) do
    dry_run = Keyword.get(opts, :dry_run, false)

    result =
      Relate.transaction(state.conn, fn tx ->
        [%{"t" => t}] = Relate.query!(tx, @stamp, %{"step" => :rand.uniform(1_000_000_000)})
        version = RecsService.Stamp.nine(t)
        done = RecsService.Proposals.write(tx, change, version)
        unmatched = Map.get(done, :unmatched, [])
        params = Map.merge(done.params, %{"stamp" => version, "version" => version})

        handles = Map.new(done.answer.ids, fn {handle, id} -> {id, handle} end)

        case Rules.check(tx, state.rules, params, handles) do
          [] when unmatched != [] -> Relate.rollback(tx, {:malformed, RecsService.Proposals.Moves.unmatched(unmatched)})
          [] when dry_run -> Relate.rollback(tx, {:dry_run, version})
          [] -> Map.put(done.answer, :version, version)
          refusals -> Relate.rollback(tx, {:refused, refusals})
        end
      end)

    reply =
      case result do
        {:ok, %{} = done} when change.op == :agree ->
          {:ok, Map.put(done, :attention, RecsService.Reads.attention(state.conn, change.proposal))}

        {:ok, done} -> {:ok, done}
        {:error, {:dry_run, version}} -> {:ok, %{version: version, dry_run: true}}
        {:error, {:refused, refusals}} -> {:refused, refusals}
        {:error, {:malformed, errors}} -> {:malformed, errors}
        {:error, other} -> {:error, other}
      end

    {:reply, reply, state}
  end
end
