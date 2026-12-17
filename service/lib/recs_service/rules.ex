defmodule RecsService.Rules do
  alias RecsService.{Ordering, Relate}

  def dir, do: Application.app_dir(:recs_service, "priv/rules")

  def load(dir \\ dir()) do
    dir
    |> Path.join("*.cypher")
    |> Path.wildcard()
    |> Enum.sort()
    |> Enum.map(&{Path.basename(&1, ".cypher"), &1 |> File.read!() |> ordered()})
  end

  # DD-63: Identifier
  defp ordered(cypher),
    do: Regex.replace(~r/Ordering\.cypher\(([\w.]+)\)/, cypher, fn _, identifier -> Ordering.cypher(identifier) end)

  def check(tx, rules, params, handles \\ %{}) do
    for {name, cypher} <- rules,
        rows = Relate.query!(tx, cypher, params),
        rows != [],
        do: %{rule: name, rows: Enum.map(rows, &spell(&1, handles))}
  end

  # IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle
  # ADR-100 §Consequences: Pass each version between the service and its clients as a string, to the nanosecond
  defp spell(row, handles) do
    Map.new(row, fn
      {k, v} when k in ["version", "at"] and is_binary(v) -> {k, RecsService.Stamp.nine(v)}
      {k, v} when is_binary(v) -> {k, Map.get(handles, v, v)}
      {k, v} when is_list(v) -> {k, Enum.map(v, &handle(&1, handles))}
      kv -> kv
    end)
  end

  defp handle(v, handles) when is_binary(v), do: Map.get(handles, v, v)
  defp handle(v, _handles), do: v
end
