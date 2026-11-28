defmodule RecsService.Relate do
  def child_spec(opts) do
    address = Keyword.fetch!(opts, :address)

    boltx_opts =
      [
        uri: address,
        auth: [username: "neo4j", password: "none"],
        pool_size: Keyword.get(opts, :pool_size, 2),
        backoff_type: :rand_exp
      ] ++ name_opt(Keyword.get(opts, :name, __MODULE__))

    %{id: Keyword.get(opts, :id, __MODULE__), start: {Boltx, :start_link, [boltx_opts]}}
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

  def transaction(conn, fun) do
    Boltx.transaction(conn, fn tx -> fun.(tx) end, timeout: 60_000)
  rescue
    error -> {:error, {:relate, Exception.message(error)}}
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
  def describe(%{message: message}) when is_binary(message), do: message
  def describe(other), do: inspect(other)
end
