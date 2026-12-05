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
        do: %{rule: name, rows: Enum.map(rows, &spell/1)}
  end

  # ADR-20261203-462c §Consequences: Pass each version between the service and its clients as a string, to the nanosecond
  defp spell(row) do
    Map.new(row, fn
      {k, v} when k in ["version", "at"] and is_binary(v) -> {k, RecsService.Stamp.nine(v)}
      kv -> kv
    end)
  end
end
