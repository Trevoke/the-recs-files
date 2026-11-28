defmodule RecsService.Rules do
  alias RecsService.Relate

  def dir, do: Application.app_dir(:recs_service, "priv/rules")

  def load(dir \\ dir()) do
    dir
    |> Path.join("*.cypher")
    |> Path.wildcard()
    |> Enum.sort()
    |> Enum.map(&{Path.basename(&1, ".cypher"), File.read!(&1)})
  end

  def check(tx, rules, params) do
    for {name, cypher} <- rules,
        rows = Relate.query!(tx, cypher, params),
        rows != [],
        do: %{rule: name, rows: rows}
  end
end
