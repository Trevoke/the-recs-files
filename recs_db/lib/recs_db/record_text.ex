defmodule RecsDb.RecordText do
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  @edge ~r/\[\[([^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)\]\]/

  # IO-20261203-tjhx: A block is read whole, from its begin line to its end line
  def block_spans(lines) do
    lines
    |> Enum.with_index()
    |> Enum.reduce({[], nil}, fn
      {line, i}, {spans, nil} ->
        case Regex.run(@begin, line) do
          [_, name] -> {spans, {String.downcase(name), i}}
          nil -> {spans, nil}
        end

      {line, i}, {spans, {name, b}} ->
        if String.downcase(String.trim_trailing(line)) == "#+end_" <> name,
          do: {[{b, i} | spans], nil},
          else: {spans, {name, b}}
    end)
    |> case do
      {spans, nil} -> {:ok, Enum.reverse(spans)}
      {_, {_, b}} -> {:unclosed, b}
    end
  end

  def in_block?(spans, i), do: Enum.any?(spans, fn {a, b} -> i >= a and i <= b end)

  # IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets
  def fill(text, _edges) when text in [nil, ""], do: text || ""

  def fill(text, edges) do
    titles = Map.new(edges, &{&1["to"], &1["title"]})
    lines = String.split(text, "\n")

    spans =
      case block_spans(lines) do
        {:ok, spans} -> spans
        {:unclosed, b} -> [{b, length(lines)}]
      end

    lines
    |> Enum.with_index()
    |> Enum.map_join("\n", fn {line, i} ->
      if in_block?(spans, i), do: line, else: fill_line(line, titles)
    end)
  end

  defp fill_line(line, titles) do
    Regex.replace(@edge, line, fn whole, name, sections ->
      case titles do
        %{^name => title} -> "[[#{name}#{sections}][#{name}#{sections}: #{title}]]"
        _ -> whole
      end
    end)
  end

  def form(_kind, _lines, _cites), do: {:ok, %{}, []}
end
