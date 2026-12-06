defmodule RecsService.EdgeMoves do
  # ADR-20261205-rpn5 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # IO-20261205-azj6: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets
  # ADR-20261205-s1v8 §Consequences: Every change to what an accepted record says supersedes it
  # IO-20261203-tjhx: A block is read whole, from its begin line to its end line

  @cited ~r/\[\[([^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)\]\]/u

  def rewrite(record, move, holders) do
    spans = part_spans(record)
    held = held_spans(spans, move, holders)

    {text, text_places} = apply_places(record.text, "", cited(record.text, move, &inside?(held, &1)), move)

    {parts, part_places} =
      record.parts
      |> Enum.map(fn %{"key" => k, "text" => s} = part ->
        if part_holds?(k, move, holders) do
          {s2, places} = apply_places(s, "part:" <> k, cited(s, move, fn _ -> true end), move)
          {Map.put(part, "text", s2), places}
        else
          {part, []}
        end
      end)
      |> Enum.unzip()

    {fields, field_places} =
      record.fields
      |> Enum.sort()
      |> Enum.map(fn {name, s} ->
        {s2, places} = apply_places(s, "field:" <> name, cited(s, move, &field_allowed?(record.text, s, held, &1)), move)
        {{name, s2}, places}
      end)
      |> Enum.unzip()

    places = text_places ++ List.flatten(part_places) ++ List.flatten(field_places)
    {%{record | text: text, parts: parts, fields: Map.merge(record.fields, Map.new(fields))}, places}
  end

  defp part_holds?(key, %{"from" => nil}, holders), do: key not in holders
  defp part_holds?(key, %{"from" => from}, _), do: key == from

  defp part_spans(%{text: text, parts: parts}) do
    {spans, _} =
      Enum.map_reduce(parts, 0, fn %{"key" => k, "text" => s}, cursor ->
        rest = binary_part(text, cursor, byte_size(text) - cursor)

        case :binary.match(rest, s) do
          {at, len} -> {{k, cursor + at, cursor + at + len}, cursor + at + len}
          :nomatch -> {{k, nil, nil}, cursor}
        end
      end)

    spans
  end

  defp held_spans(spans, %{"from" => nil}, holders), do: {:outside, for({k, a, b} <- spans, k in holders and a != nil, do: {a, b})}
  defp held_spans(spans, %{"from" => from}, _), do: {:inside, for({k, a, b} <- spans, k == from and a != nil, do: {a, b})}

  defp inside?({:inside, ranges}, at), do: Enum.any?(ranges, fn {a, b} -> at >= a and at < b end)
  defp inside?({:outside, ranges}, at), do: not Enum.any?(ranges, fn {a, b} -> at >= a and at < b end)

  defp field_allowed?(text, field, held, at) do
    case :binary.match(text, field) do
      {start, _} -> inside?(held, start + at)
      :nomatch -> raise ArgumentError, "a field is a verbatim span of the record's text"
    end
  end

  defp cited(s, move, allowed) do
    blocks = blocks(s)
    wanted = MapSet.new(move["edge_sections"])

    @cited
    |> Regex.scan(s, return: :index)
    |> Enum.filter(fn [{at, len}, {n, nl}, {sa, sl}] ->
      binary_part(s, n, nl) == move["to"] and
        MapSet.new(sections(binary_part(s, sa, sl))) == wanted and
        not Enum.any?(blocks, fn {a, b} -> at >= a and at < b end) and
        allowed.(at) and len > 0
    end)
    |> Enum.map(fn [{at, len} | _] -> {at, len} end)
  end

  defp sections(""), do: []
  defp sections(" §" <> rest), do: String.split(rest, ", §")

  defp blocks(s) do
    {ranges, open, _} =
      s
      |> String.split("\n")
      |> Enum.reduce({[], nil, 0}, fn line, {acc, open, at} ->
        next = at + byte_size(line) + 1
        lower = String.downcase(line)

        cond do
          open == nil and String.starts_with?(lower, "#+begin_") -> {acc, at, next}
          open != nil and String.starts_with?(lower, "#+end_") -> {[{open, next} | acc], nil, next}
          true -> {acc, open, next}
        end
      end)

    if open, do: [{open, byte_size(s)} | ranges], else: ranges
  end

  defp apply_places(s, key, found, move) do
    new = form(move)

    rewritten =
      found
      |> Enum.reverse()
      |> Enum.reduce(s, fn {at, len}, acc ->
        binary_part(acc, 0, at) <> new <> binary_part(acc, at + len, byte_size(acc) - at - len)
      end)

    {places, _} =
      Enum.map_reduce(found, 0, fn {at, len}, delta ->
        place = %{key: key, offset: String.length(binary_part(rewritten, 0, at + delta)), cited: binary_part(s, at, len)}
        {place, delta + byte_size(new) - len}
      end)

    {rewritten, places}
  end

  defp form(%{"successor" => successor, "sections" => []}), do: "[[" <> successor <> "]]"
  defp form(%{"successor" => successor, "sections" => sections}), do: "[[" <> successor <> " §" <> Enum.join(sections, ", §") <> "]]"
end
