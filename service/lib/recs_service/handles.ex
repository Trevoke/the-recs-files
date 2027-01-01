defmodule RecsService.Handles do
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  # IO-225: An edge in a record's text
  # IO-231: A handle or an identifier in a file
  @edge Regex.compile!(RecsService.EdgeMoves.edge_pattern("\\?"), "u")

  # BR-318 §1, §2: An identifier takes the place of a handle only inside an edge
  # IO-232: A record in a file
  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  # IO-107: A block in a record's text
  def replace_edges(text, ids) when is_binary(text), do: map_outside_blocks(text, &edges_in(&1, ids))
  def replace_edges(list, ids) when is_list(list), do: Enum.map(list, &replace_edges(&1, ids))
  def replace_edges(other, _ids), do: other

  # IO-107: A block in a record's text
  def map_outside_blocks(text, fun),
    do: Enum.map_join(lines(text), "\n", fn {line, outside?} -> if outside?, do: fun.(line), else: line end)

  # IO-107: A block in a record's text
  def outside_blocks(text), do: for({line, true} <- lines(text), do: line)

  defp lines(text) do
    text
    |> String.split("\n")
    |> Enum.map_reduce(nil, fn line, open ->
      cond do
        open && String.downcase(String.trim_trailing(line)) == "#+end_" <> open -> {{line, false}, nil}
        open -> {{line, false}, open}
        match = Regex.run(@begin, line) -> {{line, false}, String.downcase(Enum.at(match, 1))}
        true -> {{line, true}, nil}
      end
    end)
    |> elem(0)
  end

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

  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  # IO-216: The text of a use case
  # IO-230 §fields: A proposal as sent to the service
  def bind(record, ids) do
    id = record["id"] || Map.fetch!(ids, record["handle"])
    text = replace_edges(record["text"], ids)
    read = RecsService.EdgeMoves.fields(text)

    record
    |> Map.put("id", id)
    |> Map.put("text", text)
    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, read[k] || replace_edges(v, ids)} end))
    |> Map.update!("sections", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace_edges(t, ids) end) end))
    |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
    |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))
  end
end
