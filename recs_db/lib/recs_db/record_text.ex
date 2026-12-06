defmodule RecsDb.RecordText do
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  @edge ~r/\[\[([^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)\]\]/

  @uc_fields [
    {"Primary actor", "actor"},
    {"Scope", "scope"},
    {"Level", "level"},
    {"Precondition", "precondition"},
    {"Trigger", "trigger"},
    {"Minimal guarantee", "minimal_guarantee"},
    {"Success guarantee", "success_guarantee"}
  ]
  @uc_lines %{
    "Stakeholders and interests" => [:interest],
    "Main success scenario" => [:step],
    "Extensions" => [:step, :extension],
    "Technology and data variations" => [:variation]
  }
  @step ~r/^ *(\d+(?:[a-z]+\d+)*)\. (.*)$/
  @extension ~r/^ *(\d+(?:[a-z]+\d+)*[a-z]+)\. (.*)$/
  @interest ~r/^- (i\d+)\. (.+?) – (.*)$/u
  @variation ~r/^var (\d+[a-z]*'*)\. (.*)$/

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

  # IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines
  def form("UC", lines, _cites) do
    with {:ok, sections} <- h2_sections(lines),
         {:ok, parts} <- uc_parts(sections) do
      fields =
        @uc_fields
        |> Enum.flat_map(fn {heading, field} ->
          case Enum.find(sections, &(&1.name == heading)) do
            nil -> []
            s -> [{field, field_text(s.body)}]
          end
        end)
        |> Map.new()

      {:ok, fields, parts}
    end
  end

  def form(_kind, _lines, _cites), do: {:ok, %{}, []}

  defp field_text(body) do
    body
    |> Enum.map(&elem(&1, 0))
    |> Enum.reject(&(String.trim(&1) == ""))
    |> Enum.map_join(" ", &String.trim/1)
    |> String.replace("`", "")
  end

  def h2_sections(lines) do
    spans = spans(lines)

    sections =
      lines
      |> Enum.with_index()
      |> Enum.reduce([], fn {line, i}, acc ->
        block = in_block?(spans, i)

        cond do
          String.starts_with?(line, "** ") and not block ->
            [%{name: line |> String.slice(3..-1//1) |> String.trim(), at: i, body: []} | acc]

          acc == [] ->
            acc

          true ->
            [s | rest] = acc
            [%{s | body: [{line, i, block} | s.body]} | rest]
        end
      end)

    {:ok, sections |> Enum.reverse() |> Enum.map(&%{&1 | body: Enum.reverse(&1.body)})}
  end

  defp spans(lines) do
    case block_spans(lines) do
      {:ok, s} -> s
      {:unclosed, i} -> [{i, length(lines) - 1}]
    end
  end

  defp uc_parts(sections) do
    parts =
      sections
      |> Enum.filter(&Map.has_key?(@uc_lines, &1.name))
      |> Enum.flat_map(fn s ->
        for {line, _i, false} <- s.body, String.trim(line) != "", do: {line, @uc_lines[s.name]}
      end)
      |> Enum.flat_map(fn {line, kinds} ->
        case Enum.find_value(kinds, &uc_line(&1, line)) do
          nil -> []
          part -> [part]
        end
      end)

    {:ok, parts}
  end

  defp uc_line(:step, line) do
    case Regex.run(@step, line) do
      [_, k, t] -> %{"kind" => "Step", "key" => k, "text" => t}
      nil -> nil
    end
  end

  defp uc_line(:extension, line) do
    case Regex.run(@extension, line) do
      [_, k, t] ->
        %{"kind" => "Extension", "key" => k, "text" => String.replace_suffix(t, ":", "")}

      nil ->
        nil
    end
  end

  defp uc_line(:interest, line) do
    case Regex.run(@interest, line) do
      [_, k, s, t] -> %{"kind" => "Interest", "key" => k, "stakeholder" => s, "text" => t}
      nil -> nil
    end
  end

  defp uc_line(:variation, line) do
    case Regex.run(@variation, line) do
      [_, k, t] -> %{"kind" => "Variation", "key" => "var " <> k, "text" => t}
      nil -> nil
    end
  end
end
