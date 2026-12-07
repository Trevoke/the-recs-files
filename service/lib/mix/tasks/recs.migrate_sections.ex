defmodule Mix.Tasks.Recs.MigrateSections do
  use Mix.Task

  alias RecsService.{Relate, RelateProcess, Schema, SectionMigration}

  @shortdoc "Migrates a stopped store's parts to sections"

  @repo Path.expand("../../../..", __DIR__)

  @impl true
  def run(args) do
    {opts, []} = OptionParser.parse!(args, strict: [store: :string])
    store = opts |> Keyword.get_lazy(:store, fn -> Mix.raise("--store is required") end) |> Path.expand()

    if String.starts_with?(store <> "/", @repo <> "/"),
      do: Mix.raise("#{store} is inside the repository; a store lives outside it")

    unless File.dir?(store), do: Mix.raise("#{store} does not exist; the migration reads a store that holds the records")

    Application.put_env(:recs_service, :start, false)
    Mix.Task.run("app.start")

    with_store(store, fn conn ->
      case SectionMigration.run(conn) do
        {:ok, counts} -> Enum.each(Enum.sort(counts), fn {k, n} -> Mix.shell().info("#{k}: #{n}") end)
        {:error, reason} -> Mix.raise("the migration did not run: #{inspect(reason)}")
      end
    end)
  end

  defp with_store(store, fun) do
    trapping = Process.flag(:trap_exit, true)
    port = free_port()

    try do
      relate =
        case RelateProcess.start_link(bin: RecsService.Config.relate_bin(), store: store, port: port, name: nil) do
          {:ok, relate} -> relate
          {:error, {:relate_serve_did_not_start, output}} -> Mix.raise(not_started(store, output))
          {:error, other} -> Mix.raise("relate serve did not start: #{inspect(other)}")
        end

      try do
        %{start: {m, f, a}} = Relate.child_spec(address: "bolt://127.0.0.1:#{port}", name: nil)
        {:ok, conn} = apply(m, f, a)

        try do
          :ok = Schema.ensure(conn)
          fun.(conn)
        after
          GenServer.stop(conn)
        end
      after
        GenServer.stop(relate)
      end
    after
      Process.flag(:trap_exit, trapping)
    end
  end

  defp not_started(store, output) do
    if output =~ ~r/storage locked/i,
      do: "#{store}: storage locked; a running service holds it, stop it first",
      else: "relate serve did not start: #{output}"
  end

  defp free_port do
    {:ok, socket} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(socket)
    :gen_tcp.close(socket)
    port
  end
end
