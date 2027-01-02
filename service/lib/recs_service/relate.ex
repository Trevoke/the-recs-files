defmodule RecsService.Relate do
  defmodule Connection do
    @behaviour DBConnection

    defdelegate disconnect(error, state), to: Boltx.Connection
    defdelegate checkout(state), to: Boltx.Connection
    defdelegate ping(state), to: Boltx.Connection
    defdelegate handle_status(opts, state), to: Boltx.Connection
    defdelegate handle_begin(opts, state), to: Boltx.Connection
    defdelegate handle_commit(opts, state), to: Boltx.Connection
    defdelegate handle_rollback(opts, state), to: Boltx.Connection
    defdelegate handle_prepare(query, opts, state), to: Boltx.Connection
    defdelegate handle_close(query, opts, state), to: Boltx.Connection
    defdelegate handle_declare(query, params, opts, state), to: Boltx.Connection
    defdelegate handle_fetch(query, cursor, opts, state), to: Boltx.Connection
    defdelegate handle_deallocate(query, cursor, opts, state), to: Boltx.Connection

    def connect(opts) do
      with {:ok, state} <- Boltx.Connection.connect(opts), do: {:ok, update_in(state.client.sock, &{RecsService.RelateSocket, &1})}
    end

    # docs/knowledge-base/boltx-0-0-6-gives-back-as-usable-a-connection-relate-ignores-or-closes-after-a-refused-statement.org: A callback that gives :disconnect has the same process open a new connection
    def handle_execute(query, params, opts, state) do
      case Boltx.Connection.handle_execute(query, params, opts, state) do
        {:error, error, state} ->
          refusal = DBConnection.ConnectionError.exception(message: RecsService.Relate.describe(error), severity: :debug)
          {:disconnect, refusal, state}

        # docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org: Relate closes the connection of a statement that deletes what an earlier one of its transaction made
        {:error, _closed} ->
          {:disconnect, DBConnection.ConnectionError.exception(message: "Relate closed the connection", severity: :debug), state}

        answer ->
          answer
      end
    end
  end

  def child_spec(opts) do
    %{id: Keyword.get(opts, :id, __MODULE__), start: {__MODULE__, :start_link, [opts]}}
  end

  # ADR-206 §Consequences: Run relate serve as the one writer of the records store
  def start_link(opts) do
    boltx_opts =
      [
        uri: RecsService.RelateProcess.address(Keyword.fetch!(opts, :relate)),
        auth: [username: "neo4j", password: "none"],
        pool_size: Keyword.get(opts, :pool_size, 6),
        queue_target: Keyword.get(opts, :queue_target, 1_000),
        queue_interval: Keyword.get(opts, :queue_interval, 1_000),
        backoff_type: :rand_exp
      ] ++ name_opt(Keyword.get(opts, :name, __MODULE__))

    DBConnection.start_link(Connection, boltx_opts)
  end

  defp name_opt(nil), do: []
  defp name_opt(name), do: [name: name]

  def query(conn, cypher, params \\ %{}) do
    case Boltx.query(conn, cypher, params) do
      {:ok, %Boltx.Response{results: rows}} -> {:ok, rows}
      {:error, error} -> {:error, describe(error)}
    end
  rescue
    error -> {:error, Exception.message(error)}
  end

  def transaction(conn, fun, within \\ 60_000) do
    Boltx.transaction(conn, fn tx -> fun.(tx) end, timeout: within)
  rescue
    error -> {:error, {:relate, unnamed(Exception.message(error))}}
  catch
    :exit, reason -> {:error, {:relate, inspect(reason)}}
  end

  def rollback(tx, value), do: DBConnection.rollback(tx, value)

  def query!(tx, cypher, params \\ %{}) do
    case query(tx, cypher, params) do
      {:ok, rows} -> rows
      {:error, message} -> raise RuntimeError, message
    end
  end

  def describe(%Boltx.Error{bolt: %{message: message}}), do: message
  def describe(%{message: message}) when is_binary(message), do: unnamed(message)
  def describe(other), do: inspect(other)

  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
  defp unnamed(message), do: Regex.replace(~r/\A\[[^\]\n]*\] (?=connection not available and request was dropped from queue)/, message, "")
end
