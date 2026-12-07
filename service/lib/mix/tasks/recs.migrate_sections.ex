defmodule Mix.Tasks.Recs.MigrateSections do
  use Mix.Task

  alias RecsService.{RelateProcess, SectionMigration}

  @shortdoc "Migrates a stopped store's parts to sections"

  @repo Path.expand("../../../..", __DIR__)

  @impl true
  def run(args) do
    {opts, []} = OptionParser.parse!(args, strict: [store: :string])

    store =
      opts
      |> Keyword.get_lazy(:store, fn -> Mix.raise("--store is required") end)
      |> Path.expand()

    if String.starts_with?(store <> "/", @repo <> "/"),
      do: Mix.raise("#{store} is inside the repository; a store lives outside it")

    unless File.dir?(store),
      do: Mix.raise("#{store} does not exist; the migration reads a store that holds the records")

    Application.put_env(:recs_service, :start, false)
    Mix.Task.run("app.start")

    RelateProcess.with_store(store, fn conn ->
      case SectionMigration.run(conn) do
        {:ok, counts} ->
          Enum.each(Enum.sort(counts), fn {k, n} -> Mix.shell().info("#{k}: #{n}") end)

        {:error, reason} ->
          Mix.raise("the migration did not run: #{inspect(reason)}")
      end
    end)
    |> case do
      {:ok, result} -> result
      {:error, message} -> Mix.raise(message)
    end
  end
end
