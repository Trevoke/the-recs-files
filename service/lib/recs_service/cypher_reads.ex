# BR-322: A read with Cypher finds only records that stand, unless asked for all
defmodule RecsService.CypherReads do
  use GenServer

  alias RecsService.{Relate, RelateProcess}

  # ADR-227 §Decision: Run each read with Cypher in a read-only Relate of its own
  # docs/knowledge-base/relate-serve-goes-on-running-a-statement-its-client-has-given-up-and-only-the-end-of-its-process-ends-it.org: relate serve goes on running a statement its client has given up, and only the end of its process ends it
  # ADR-227 §Consequences: Run each read with Cypher in a read-only Relate of its own
  @turns 1
  @wait 40_000
  @within 60_000
  @memory 4_194_304
  @starts 3

  def start_link(opts), do: GenServer.start_link(__MODULE__, @turns, Keyword.take(opts, [:name]))

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  def run(store, opts, fun) do
    case take(opts[:turns], Keyword.get(opts, :wait, @wait)) do
      :no_turn ->
        :no_turn

      turn ->
        try do
          alone(store, opts, fun, @starts)
        after
          give(opts[:turns], turn)
        end
    end
  end

  defp take(nil, _), do: nil
  defp take(server, wait), do: GenServer.call(server, {:take, wait}, :infinity)

  defp give(nil, _), do: :ok
  defp give(server, turn), do: GenServer.cast(server, {:give, turn})

  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  # docs/knowledge-base/relate-serve-read-only-lets-a-transaction-delete-and-never-commit-it-beside-the-stores-writer.org: relate serve --read-only lets a transaction delete and never commit it, beside the store's writer
  defp alone(store, opts, fun, starts) do
    trapping = Process.flag(:trap_exit, true)

    try do
      reader = [bin: RecsService.Config.relate_bin(), bin_as_given: RecsService.Config.relate_bin_as_given(), store: store, name: nil, read_only: Keyword.get(opts, :memory, @memory)]

      case RelateProcess.start_link(reader) do
        {:ok, relate} -> asked(relate, opts, fun)
        {:error, _} when starts > 1 -> alone(store, opts, fun, starts - 1)
        # UI-158: The reply the service gives when a start fails
        {:error, why} -> {:failed, "relate did not start for the read with Cypher: " <> said(why)}
      end
    after
      Process.flag(:trap_exit, trapping)
      unless trapping, do: flush_exits()
    end
  end

  # UI-158: The reply the service gives when a start fails
  defp said({:relate_serve_did_not_start, output}), do: RelateProcess.cause(output) || "relate said nothing"
  defp said(why), do: RecsService.Start.reason(why)

  defp flush_exits do
    receive do
      {:EXIT, _, :normal} -> flush_exits()
    after
      0 -> :ok
    end
  end

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  defp asked(relate, opts, fun) do
    {:ok, conn} = Relate.start_link(relate: relate, name: nil, pool_size: 1, queue_target: @within)
    within = Keyword.get(opts, :within, @within)
    began = System.monotonic_time(:millisecond)

    try do
      case fun.(conn, within) do
        {:error, message} = refused -> given_up(relate, within, System.monotonic_time(:millisecond) - began, message =~ "connection") || refused
        found -> found
      end
    after
      stop(conn)
      stop(relate)
    end
  end

  defp given_up(_, within, took, _) when took >= within,
    do: {:failed, "a read with Cypher is given #{div(within, 1000)} s, and this one had not ended"}

  defp given_up(_, _, _, false), do: nil

  defp given_up(relate, _, _, true) do
    receive do
      {:EXIT, ^relate, _} -> {:failed, "relate ended as the read with Cypher ran, as it does where a query needs more memory than it is given"}
    after
      500 -> nil
    end
  end

  defp stop(server) do
    GenServer.stop(server)
  catch
    :exit, _ -> :ok
  end

  @impl true
  def init(turns), do: {:ok, %{free: turns, waiting: :queue.new(), held: %{}}}

  @impl true
  def handle_call({:take, _}, {caller, _}, %{free: free} = state) when free > 0 do
    turn = Process.monitor(caller)
    {:reply, turn, %{state | free: free - 1, held: Map.put(state.held, turn, caller)}}
  end

  def handle_call({:take, wait}, {caller, _} = from, state) do
    turn = Process.monitor(caller)
    Process.send_after(self(), {:give_up, turn}, wait)
    {:noreply, %{state | waiting: :queue.in({turn, from}, state.waiting)}}
  end

  @impl true
  def handle_cast({:give, turn}, state), do: {:noreply, freed(state, turn)}

  @impl true
  def handle_info({:DOWN, turn, :process, _, _}, state), do: {:noreply, freed(left(state, turn), turn)}

  def handle_info({:give_up, turn}, state) do
    for {^turn, from} <- :queue.to_list(state.waiting) do
      Process.demonitor(turn, [:flush])
      GenServer.reply(from, :no_turn)
    end

    {:noreply, left(state, turn)}
  end

  defp left(state, turn), do: %{state | waiting: :queue.filter(fn {waiting, _} -> waiting != turn end, state.waiting)}

  defp freed(state, turn) do
    case Map.pop(state.held, turn) do
      {nil, _} ->
        state

      {_, held} ->
        Process.demonitor(turn, [:flush])

        case :queue.out(state.waiting) do
          {{:value, {next, {caller, _} = from}}, waiting} ->
            GenServer.reply(from, next)
            %{state | held: Map.put(held, next, caller), waiting: waiting}

          {:empty, _} ->
            %{state | held: held, free: state.free + 1}
        end
    end
  end
end
