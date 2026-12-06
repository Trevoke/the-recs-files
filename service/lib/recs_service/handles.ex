defmodule RecsService.Handles do
  def replace(text, ids) when is_binary(text) do
    Enum.reduce(ids, text, fn {handle, id}, acc ->
      Regex.replace(Regex.compile!("(?<![\\w?-])" <> Regex.escape(handle) <> "(?![\\w-])"), acc, id)
    end)
  end

  def replace(list, ids) when is_list(list), do: Enum.map(list, &replace(&1, ids))
  def replace(other, _ids), do: other

  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  @edge ~r/\[\[(\?[^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)\]\]/

  # IO-49: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets
  def replace_edges(text, ids) when is_binary(text) do
    text
    |> String.split("\n")
    |> Enum.map_reduce(nil, fn line, open ->
      cond do
        open && String.downcase(String.trim_trailing(line)) == "#+end_" <> open -> {line, nil}
        open -> {line, open}
        match = Regex.run(@begin, line) -> {line, String.downcase(Enum.at(match, 1))}
        true -> {edges_in(line, ids), nil}
      end
    end)
    |> elem(0)
    |> Enum.join("\n")
  end

  def replace_edges(list, ids) when is_list(list), do: Enum.map(list, &replace_edges(&1, ids))
  def replace_edges(other, _ids), do: other

  defp edges_in(line, ids) do
    Regex.replace(@edge, line, fn whole, name, sections ->
      case ids do
        %{^name => id} -> "[[#{id}#{sections}]]"
        _ -> whole
      end
    end)
  end

  # ADR-20261204-2p6t §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws
  def bind(record, ids) do
    id = record["id"] || Map.fetch!(ids, record["handle"])

    record
    |> Map.put("id", id)
    |> Map.update!("title", &replace(&1, ids))
    |> Map.update!("text", &replace_edges(&1, ids))
    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, replace_edges(v, ids)} end))
    |> Map.update!("parts", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace_edges(t, ids) end) end))
    |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
    |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))
  end
end
