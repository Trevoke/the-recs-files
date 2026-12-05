defmodule RecsService.Handles do
  def replace(text, ids) when is_binary(text) do
    Enum.reduce(ids, text, fn {handle, id}, acc ->
      Regex.replace(Regex.compile!("(?<![\\w?-])" <> Regex.escape(handle) <> "(?![\\w-])"), acc, id)
    end)
  end

  def replace(list, ids) when is_list(list), do: Enum.map(list, &replace(&1, ids))
  def replace(other, _ids), do: other

  # ADR-20261204-2p6t §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws
  def bind(record, ids) do
    id = record["id"] || Map.fetch!(ids, record["handle"])

    record
    |> Map.put("id", id)
    |> Map.update!("title", &replace(&1, ids))
    |> Map.update!("text", &replace(&1, ids))
    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, replace(v, ids)} end))
    |> Map.update!("parts", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace(t, ids) end) end))
    |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
    |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))
  end
end
