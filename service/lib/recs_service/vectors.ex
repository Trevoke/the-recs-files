defmodule RecsService.Vectors do
  use GenServer
  require Logger

  alias RecsService.{Ordering, Reads, Relate}

  @most 10
  @again_within 5_000
  @pause_at_most 5_000
  @given_up_after 60_000
  @search_given_up_after 30_000

  # BR-325: No record change waits for a standing record's vector
  def start_link(opts) do
    case Keyword.get(opts, :name, __MODULE__) do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  # BR-325: No record change waits for a standing record's vector
  def look(vectors), do: GenServer.cast(vectors, :look)

  @impl true
  def init(opts) do
    pause = Keyword.get(opts, :pause_at_most, @pause_at_most)
    {:ok, next(%{conn: Keyword.fetch!(opts, :conn), model: Keyword.fetch!(opts, :model), pause_at_most: pause, next: nil, failed: []}, 0)}
  end

  @impl true
  def handle_cast(:look, state), do: {:noreply, next(%{state | failed: []}, 0)}

  # BR-325: No record change waits for a standing record's vector
  @impl true
  def handle_info(:next, state) do
    state = %{state | next: nil}

    case :timer.tc(fn -> make_one(state) end, :millisecond) do
      {_, :none} ->
        {:noreply, state}

      {took, :made} ->
        {:noreply, next(state, min(took, state.pause_at_most))}

      {_, {:failed, made_from}} ->
        {:noreply, next(%{state | failed: [made_from | state.failed]}, 0)}

      {_, {:error, why}} ->
        Logger.warning("the records store gave no vectors: " <> why)
        {:noreply, next(%{state | failed: []}, @again_within)}
    end
  end

  # BR-325: No record change waits for a standing record's vector
  def handle_info({:piece_read, _}, state), do: {:noreply, state}

  defp next(%{next: nil} = state, within), do: %{state | next: Process.send_after(self(), :next, within)}
  defp next(state, _within), do: state

  # BR-325 §1, §3, §4, §5: No record change waits for a standing record's vector
  defp make_one(%{conn: conn, model: model, failed: failed}) do
    with {:ok, standing} <- Reads.standing(conn),
         {:ok, held} <- held(conn, model),
         :ok <- remove(conn, held, standing) do
      case Enum.find(standing, &(not made?(model, held, &1) and made_from(model, &1) not in failed)) do
        nil -> :none
        record -> make(conn, model, record)
      end
    end
  end

  defp made?(model, held, record), do: get_in(held, [record["id"], "made_from"]) == made_from(model, record)

  # BR-325 §7: No record change waits for a standing record's vector
  defp make(conn, model, record) do
    with {:ok, numbers} <- numbers(model.of_record, text(record), {:each_piece, Map.get(model, :within, @given_up_after)}),
         {:ok, _} <- write(conn, model, record, one_byte_each(numbers)) do
      :made
    else
      {:error, why} ->
        Logger.warning("the vector of #{record["id"]} was not made: " <> why)
        {:failed, made_from(model, record)}
    end
  end

  # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
  def piece_read do
    with asking when is_pid(asking) <- Process.get(:recs_waiting), do: send(asking, {:piece_read, self()})
    :ok
  end

  # BR-325: No record change waits for a standing record's vector
  defp numbers(of, text, limit) do
    asking = self()

    {pid, monitor} =
      spawn_monitor(fn ->
        if match?({:each_piece, _}, limit), do: Process.put(:recs_waiting, asking)
        exit({:said, said(of, text)})
      end)

    spawn(fn -> end_with(asking, pid) end)
    awaited(pid, monitor, limit)
  end

  # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
  defp awaited(pid, monitor, limit) do
    {within, late} =
      case limit do
        {:each_piece, within} -> {within, "no piece was read within #{within} ms"}
        within -> {within, "none was made within #{within} ms"}
      end

    receive do
      {:piece_read, ^pid} -> awaited(pid, monitor, limit)
      {:DOWN, ^monitor, _, _, {:said, said}} -> said
      {:DOWN, ^monitor, _, _, why} -> {:error, "it exited: " <> Exception.format_exit(why)}
    after
      within ->
        Process.exit(pid, :kill)
        receive do: ({:DOWN, ^monitor, _, _, _} -> {:error, late})
    end
  end

  # BR-325: No record change waits for a standing record's vector
  defp end_with(asking, pid) do
    {asks, makes} = {Process.monitor(asking), Process.monitor(pid)}

    receive do
      {:DOWN, ^asks, _, _, _} -> Process.exit(pid, :kill)
      {:DOWN, ^makes, _, _, _} -> :ok
    end
  end

  defp said(of, text) do
    numbers = of.(text)

    cond do
      other = Enum.find(numbers, &(not is_number(&1))) -> {:error, "one of its numbers is #{inspect(other)}"}
      Enum.all?(numbers, &(&1 == 0)) -> {:error, "each of its numbers is 0"}
      true -> {:ok, numbers}
    end
  rescue
    error -> {:error, Exception.message(error)}
  catch
    :throw, thrown -> {:error, "it threw " <> inspect(thrown)}
    :exit, why -> {:error, "it exited: " <> Exception.format_exit(why)}
  end

  # ADR-217 §Decision: Keep the standing records' vectors in the records store
  # docs/knowledge-base/a-vector-of-2-048-numbers-takes-about-6-kb-of-a-relate-store-as-integer8-and-22-kb-as-float32-and-each-committed-copy-holds-them-all-again.org: A vector of 2,048 numbers takes about 6 KB of a Relate store as INTEGER8 and 22 KB as FLOAT32, and each committed copy holds them all again
  defp one_byte_each(numbers) do
    largest = numbers |> Enum.map(&abs/1) |> Enum.max()
    Enum.map(numbers, &round(&1 / largest * 127))
  end

  # ADR-217 §Consequences: Keep the standing records' vectors in the records store
  defp write(conn, model, record, numbers) do
    cypher = """
    MERGE (v:Vector {record: $record})
    SET v.model = $model, v.made_from = $made_from, v.numbers = vector($numbers, #{length(numbers)}, INTEGER8)
    """

    params = %{record: record["id"], model: model.name, made_from: made_from(model, record), numbers: numbers}
    Relate.query(conn, cypher, params)
  end

  # BR-325 §1: No record change waits for a standing record's vector
  defp remove(conn, held, standing) do
    case Map.keys(held) -- Enum.map(standing, & &1["id"]) do
      [] -> :ok
      left -> with {:ok, _} <- Relate.query(conn, "MATCH (v:Vector) WHERE v.record IN $left DELETE v", %{left: left}), do: :ok
    end
  end

  # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
  defp held(conn, model, similarity \\ "null", params \\ %{}) do
    cypher = """
    MATCH (v:Vector)
    RETURN v.record AS record, CASE WHEN v.model = $model THEN v.made_from END AS made_from,
           CASE WHEN v.model = $model THEN #{similarity} END AS similarity
    """

    with {:ok, rows} <- Relate.query(conn, cypher, Map.put(params, :model, model.name)), do: {:ok, Map.new(rows, &{&1["record"], &1})}
  end

  # BR-325 §4: No record change waits for a standing record's vector
  defp made_from(model, record), do: :crypto.hash(:sha256, [model.name, 0, text(record)]) |> Base.encode16(case: :lower)

  # BR-325: No record change waits for a standing record's vector
  # IO-225: An edge in a record's text
  defp text(record), do: record["title"] <> "\n" <> Regex.replace(~r/\[\[([^\[\]]+)\](?:\[([^\[\]]+)\])?\]/, record["text"] || "", fn _, to, words -> if words == "", do: to, else: words end)

  # BR-280: A search gives up to ten standing records nearest in meaning
  # UI-157 §6: The reply that lists the records a search finds
  def nearest(conn, model, search, listed, limit) do
    # UI-157 §6: The reply that lists the records a search finds
    case numbers(model.of_search, search, Map.get(model, :search_within, @search_given_up_after)) do
      {:ok, numbers} ->
        compared(conn, model, numbers, listed, limit)

      {:error, why} ->
        Logger.warning("the vector of a search was not made: " <> why)
        none_compared(conn)
    end
  end

  # UI-157 §6: The reply that lists the records a search finds
  defp none_compared(conn) do
    case Reads.standing(conn) do
      {:ok, standing} -> %{"nearest" => [], "standing" => length(standing), "without_vector" => length(standing)}
      {:error, why} -> raise RuntimeError, why
    end
  end

  defp compared(conn, model, numbers, listed, limit) do
    similarity = "vector.similarity.cosine(v.numbers, vector($numbers, #{length(numbers)}, FLOAT32))"

    with {:ok, standing} <- Reads.standing(conn),
         {:ok, held} <- held(conn, model, similarity, %{numbers: numbers}) do
      {with_vector, without} = Enum.split_with(standing, &made?(model, held, &1))

      nearest =
        for(%{"id" => id} = record <- with_vector, id not in listed, do: Map.put(Map.delete(record, "text"), "similarity", held[id]["similarity"]))
        |> Enum.sort_by(&{-&1["similarity"], Ordering.key(&1["id"])})
        |> Enum.take(min(limit, @most))

      %{"nearest" => nearest, "standing" => length(standing), "without_vector" => length(without)}
    else
      {:error, why} -> raise RuntimeError, why
    end
  end
end
