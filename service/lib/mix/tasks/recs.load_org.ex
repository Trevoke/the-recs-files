defmodule Mix.Tasks.Recs.LoadOrg do
  use Mix.Task

  @shortdoc "Loads the org records under DOCS_DIR into a fresh Relate store"

  @repo Path.expand("../../../..", __DIR__)

  @counts """
  MATCH (r:Record)
  CALL (r) {
    MATCH (r)-[:STATUS_CHANGE]->(s:StatusChange)
    RETURN s.status AS status ORDER BY s.at DESC LIMIT 1
  }
  RETURN r.kind AS kind, status, count(r) AS n ORDER BY kind, status
  """

  @edges "MATCH ()-[e]->(:Record) WHERE type(e) IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO'] RETURN count(e) AS n"

  @impl true
  def run(args) do
    {opts, [docs]} = OptionParser.parse!(args, strict: [store: :string])
    store = Path.expand(Keyword.get(opts, :store, RecsService.Config.store()))

    if String.starts_with?(store <> "/", @repo <> "/"),
      do: Mix.raise("#{store} is inside the repository; a store lives outside it")

    if File.exists?(store),
      do: Mix.raise("#{store} already exists; the load writes only a fresh store")

    Application.put_env(:recs_service, :start, false)
    Mix.Task.run("app.start")

    records = RecsService.Org.read_dir(Path.expand(docs))

    case RecsService.OrgLoad.plan(records) do
      {:stop, problems} ->
        Mix.raise(
          "the load stops before writing anything:\n" <> Enum.map_join(problems, "\n", &inspect/1)
        )

      {:ok, _} ->
        with_store(store, fn conn, writer ->
          {:ok, %{changes: changes, refused: refused}} = RecsService.OrgLoad.load(writer, records)
          report(conn, length(records), changes, refused)
        end)
    end
  end

  defp with_store(store, fun) do
    port = free_port()

    {:ok, relate} =
      RecsService.RelateProcess.start_link(
        bin: RecsService.Config.relate_bin(),
        store: store,
        port: port,
        name: nil
      )

    try do
      %{start: {m, f, a}} =
        RecsService.Relate.child_spec(address: "bolt://127.0.0.1:#{port}", name: nil)

      {:ok, conn} = apply(m, f, a)
      :ok = RecsService.Schema.ensure(conn)
      {:ok, writer} = RecsService.Writer.start_link(conn: conn, name: nil)

      try do
        fun.(conn, writer)
      after
        GenServer.stop(writer)
        GenServer.stop(conn)
      end
    after
      GenServer.stop(relate)
    end
  end

  defp report(conn, records, changes, refused) do
    {:ok, counts} = RecsService.Relate.query(conn, @counts)
    {:ok, [%{"n" => edges}]} = RecsService.Relate.query(conn, @edges)

    Mix.shell().info("#{records} records in #{changes} changes")
    Enum.each(counts, &Mix.shell().info("#{&1["kind"]} #{&1["status"]} #{&1["n"]}"))
    Mix.shell().info("#{edges} edges")

    case refused do
      [] -> Mix.shell().info("no refusals")
      _ -> Enum.each(refused, &Mix.shell().info("refused: " <> inspect(&1)))
    end
  end

  defp free_port do
    {:ok, socket} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(socket)
    :gen_tcp.close(socket)
    port
  end
end
