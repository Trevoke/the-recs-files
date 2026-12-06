defmodule RecsService.EdgeMoves do
  # ADR-81 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # IO-58: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets
  # ADR-82 §Consequences: Every change to what an accepted record says supersedes it
  # IO-32: A block is read whole, from its begin line to its end line
  # ADR-66 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote

  @import ~r/^import «[^»\n]*»$/mu
  @cited ~r/\[\[([^\s\[\]§]+)((?: §[^\s,\]]+(?:, §[^\s,\]]+)*)?)\]\]/u

  # IO-31: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered
  def rewrite(record, %{"rel" => "IMPORTS"} = move, _holders) do
    blocks = lean_blocks(record.text)

    found =
      @import
      |> Regex.scan(record.text, return: :index)
      |> Enum.map(fn [{at, len} | _] -> {at, len} end)
      |> Enum.filter(fn {at, len} -> in_ranges?(blocks, at) and binary_part(record.text, at, len) == "import «" <> move["to"] <> "»" end)

    {text, places} = apply_places(record.text, "", found, move)
    {%{record | text: text}, places}
  end

  def rewrite(record, move, holders) do
    spans = part_spans(record)
    held = held_spans(spans, move, holders)
    text_blocks = blocks(record.text)
    normal = normalized(record.text)

    text_found =
      record.text
      |> citations(move)
      |> Enum.filter(fn {at, _} -> not in_ranges?(text_blocks, at) and inside?(held, at) end)

    moved = MapSet.new(text_found, &elem(&1, 0))
    {text, text_places} = apply_places(record.text, "", text_found, move)

    {parts, part_places} =
      record.parts
      |> Enum.zip(spans)
      |> Enum.map(fn {%{"key" => k, "text" => s} = part, {_, start, _}} ->
        {s2, places} = apply_places(s, "part:" <> k, decided(citations(s, move), [fn a -> start + a end], moved), move)
        {Map.put(part, "text", s2), places}
      end)
      |> Enum.unzip()

    {fields, field_places} =
      record.fields
      |> Enum.sort()
      |> Enum.map(fn {name, s} ->
        cites = citations(s, move)
        found = if cites == [], do: [], else: decided(cites, placements(record.text, normal, s), moved)
        {s2, places} = apply_places(s, "field:" <> name, found, move)
        {{name, s2}, places}
      end)
      |> Enum.unzip()

    places = text_places ++ List.flatten(part_places) ++ List.flatten(field_places)
    {%{record | text: text, parts: parts, fields: Map.merge(record.fields, Map.new(fields))}, places}
  end

  def undo(edges, record, moves, p) do
    since = RecsService.Stamp.nine(p)

    moves
    |> Enum.filter(&(RecsService.Stamp.nine(&1["at"]) > since))
    |> Enum.sort_by(&{RecsService.Stamp.nine(&1["at"]), &1["order"]}, :desc)
    |> Enum.reduce({edges, record}, fn move, {edges, record} -> {turn_edge(edges, move), turn_text(record, move)} end)
  end

  defp turn_edge(edges, move) do
    case Enum.find_index(edges, &moved_edge?(&1, move)) do
      nil -> edges
      i -> List.update_at(edges, i, &(&1 |> Map.put("to", move["to"]) |> Map.put("sections", move["edge_sections"])))
    end
  end

  defp moved_edge?(edge, move) do
    edge["rel"] == move["rel"] and edge["from"] == move["from"] and edge["to"] == move["successor"] and
      Enum.sort(edge["sections"] || []) == Enum.sort(move["sections"] || [])
  end

  defp turn_text(record, move) do
    places =
      [move["keys"], move["offsets"], move["cited"]]
      |> Enum.zip()
      |> Enum.sort_by(fn {_, offset, _} -> offset end, :desc)

    Enum.reduce(places, record, fn {key, offset, cited}, record -> turn_place(record, key, offset, cited, form(move)) end)
  end

  defp turn_place(record, "", offset, cited, form), do: %{record | text: put_back(record.text, offset, cited, form)}

  defp turn_place(record, "part:" <> key, offset, cited, form) do
    parts = Enum.map(record.parts, fn %{"key" => k} = part -> if k == key, do: Map.update!(part, "text", &put_back(&1, offset, cited, form)), else: part end)
    %{record | parts: parts}
  end

  defp turn_place(record, "field:" <> name, offset, cited, form),
    do: %{record | fields: Map.update!(record.fields, name, &put_back(&1, offset, cited, form))}

  defp put_back(s, offset, cited, form) do
    {before, rest} = s |> String.to_charlist() |> Enum.split(offset)
    width = length(String.to_charlist(form))

    if Enum.take(rest, width) != String.to_charlist(form), do: raise(ArgumentError, "a rewritten edge stands at its offset")

    to_string(before ++ String.to_charlist(cited) ++ Enum.drop(rest, width))
  end

  # IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines
  defp normalized(text) do
    {chars, _} =
      for(<<c::utf8 <- text>>, do: <<c::utf8>>)
      |> Enum.map_reduce(0, fn ch, at -> {{ch, at}, at + byte_size(ch)} end)

    {kept, _} =
      chars
      |> Enum.flat_map(fn
        {"\n", at} -> [{" ", at}]
        {"`", _} -> []
        other -> [other]
      end)
      |> Enum.map_reduce(0, fn {ch, at}, n -> {{ch, at, n}, n + byte_size(ch)} end)

    string = Enum.map_join(kept, fn {ch, _, _} -> ch end)

    map =
      Map.new(Enum.flat_map(kept, fn {ch, at, n} -> for j <- 0..(byte_size(ch) - 1), do: {n + j, at + j} end))

    {string, map}
  end

  defp placements(text, {string, map}, s) do
    verbatim = for {at, _} <- :binary.matches(text, s), do: fn a -> at + a end
    read = for {at, _} <- :binary.matches(string, s), do: fn a -> Map.fetch!(map, at + a) end

    case verbatim ++ read do
      [] -> raise ArgumentError, "a field that cites the edge is a span of the record's text, as its form gives it"
      found -> found
    end
  end

  defp decided(cites, placements, moved) do
    case placements |> Enum.map(fn place -> Enum.filter(cites, fn {at, _} -> MapSet.member?(moved, place.(at)) end) end) |> Enum.uniq() do
      [found] -> found
      _ -> raise ArgumentError, "a span of the record's text that occurs twice is decided differently"
    end
  end

  defp part_spans(%{text: text, parts: parts}) do
    {spans, _} =
      Enum.map_reduce(parts, 0, fn %{"key" => k, "text" => s}, cursor ->
        rest = binary_part(text, cursor, byte_size(text) - cursor)

        case :binary.match(rest, s) do
          {at, len} -> {{k, cursor + at, cursor + at + len}, cursor + at + len}
          :nomatch -> raise ArgumentError, "a part is a verbatim span of the record's text"
        end
      end)

    spans
  end

  defp held_spans(spans, %{"from" => nil}, holders), do: {:outside, for({k, a, b} <- spans, k in holders, do: {a, b})}
  defp held_spans(spans, %{"from" => from}, _), do: {:inside, for({k, a, b} <- spans, k == from, do: {a, b})}

  defp inside?({:inside, ranges}, at), do: in_ranges?(ranges, at)
  defp inside?({:outside, ranges}, at), do: not in_ranges?(ranges, at)

  defp in_ranges?(ranges, at), do: Enum.any?(ranges, fn {a, b} -> at >= a and at < b end)

  defp citations(s, move) do
    wanted = MapSet.new(move["edge_sections"])

    @cited
    |> Regex.scan(s, return: :index)
    |> Enum.filter(fn [_, {n, nl}, {sa, sl}] ->
      binary_part(s, n, nl) == move["to"] and MapSet.new(sections(binary_part(s, sa, sl))) == wanted
    end)
    |> Enum.map(fn [{at, len} | _] -> {at, len} end)
  end

  defp sections(""), do: []
  defp sections(" §" <> rest), do: String.split(rest, ", §")

  defp lean_blocks(s) do
    Enum.filter(blocks(s), fn {at, _} ->
      [first | _] = s |> binary_part(at, byte_size(s) - at) |> String.split("\n", parts: 2)
      String.downcase(String.trim(first)) == "#+begin_src lean"
    end)
  end

  def blocks(s) do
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
        place = %{key: key, offset: length(String.to_charlist(binary_part(rewritten, 0, at + delta))), cited: binary_part(s, at, len)}
        {place, delta + byte_size(new) - len}
      end)

    {rewritten, places}
  end

  defp form(%{"rel" => "IMPORTS", "successor" => successor}), do: "import «" <> successor <> "»"
  defp form(%{"successor" => successor, "sections" => []}), do: "[[" <> successor <> "]]"
  defp form(%{"successor" => successor, "sections" => sections}), do: "[[" <> successor <> " §" <> Enum.join(sections, ", §") <> "]]"
end
