defmodule RecsService.Handles do
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  @import ~r/^import «(\?[^»\n]+)»$/u
  @edge ~r/\[\[(\?[^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)\]\]/

  # IO-58: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets
  # IO-32: A block is read whole, from its begin line to its end line
  def replace_edges(text, ids) when is_binary(text) do
    text
    |> String.split("\n")
    |> Enum.map_reduce(nil, fn line, open ->
      cond do
        open && String.downcase(String.trim_trailing(line)) == "#+end_" <> elem(open, 0) -> {line, nil}
        open && elem(open, 1) && Regex.match?(@import, line) -> {import_in(line, Regex.run(@import, line), ids), open}
        open -> {line, open}
        match = Regex.run(@begin, line) -> {line, {String.downcase(Enum.at(match, 1)), String.downcase(String.trim(line)) == "#+begin_src lean"}}
        true -> {edges_in(line, ids), nil}
      end
    end)
    |> elem(0)
    |> Enum.join("\n")
  end

  def replace_edges(list, ids) when is_list(list), do: Enum.map(list, &replace_edges(&1, ids))
  def replace_edges(other, _ids), do: other

  # IO-31: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered
  defp import_in(line, [_, name], ids) do
    case ids do
      %{^name => id} -> "import «#{id}»"
      _ -> line
    end
  end

  defp edges_in(line, ids) do
    Regex.replace(@edge, line, fn whole, name, sections ->
      case ids do
        %{^name => id} -> "[[#{id}#{sections}]]"
        _ -> whole
      end
    end)
  end

  # ADR-79 §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws
  def bind(record, ids) do
    id = record["id"] || Map.fetch!(ids, record["handle"])

    record
    |> Map.put("id", id)
    |> Map.update!("text", &replace_edges(&1, ids))
    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, replace_edges(v, ids)} end))
    |> Map.update!("parts", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace_edges(t, ids) end) end))
    |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
    |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))
  end
end
