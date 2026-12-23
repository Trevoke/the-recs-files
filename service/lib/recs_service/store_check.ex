defmodule RecsService.StoreCheck do
  use GenServer

  alias RecsService.{Relate, Schema}

  def start_link(opts) do
    case Keyword.get(opts, :name, __MODULE__) do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  def earlier_shape_line,
    do: "the store holds sections in the earlier shape (label :Part); stop the service and run `mix recs.migrate_sections --store <path>`"

  @impl true
  def init(opts) do
    conn = Keyword.get(opts, :conn, Relate)

    with :ok <- Schema.ensure(conn),
         {:ok, [%{"n" => 0}]} <- Relate.query(conn, "MATCH (p:Part) RETURN count(p) AS n") do
      {:ok, conn}
    else
      {:ok, _} ->
        {:stop, earlier_shape_line()}

      {:error, reason} ->
        {:stop, reason}
    end
  end
end
