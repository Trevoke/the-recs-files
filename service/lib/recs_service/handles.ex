defmodule RecsService.Handles do
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  # IO-164: An edge in a record's text
  # IO-157: A handle or an identifier in a file
  @edge Regex.compile!(RecsService.EdgeMoves.edge_pattern("\\?"), "u")

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # IO-72: A block is read whole, from its begin line to its end line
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
    Regex.replace(@edge, line, fn
      whole, "", "", name, description ->
        case ids do
          %{^name => id} -> "[[#{id}][#{description}]]"
          _ -> whole
        end

      whole, name, sections, _, _ ->
        case ids do
          %{^name => id} -> "[[#{id}#{sections}]]"
          _ -> whole
        end
    end)
  end

  # ADR-108 §Consequences: Number each category of record, and proposals, from a sequence of its own that the service draws
  def bind(record, ids) do
    id = record["id"] || Map.fetch!(ids, record["handle"])

    record
    |> Map.put("id", id)
    |> Map.update!("text", &replace_edges(&1, ids))
    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, replace_edges(v, ids)} end))
    |> Map.update!("sections", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace_edges(t, ids) end) end))
    |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
    |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))
  end
end
