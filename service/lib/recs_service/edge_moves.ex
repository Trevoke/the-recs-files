defmodule RecsService.EdgeMoves do
  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # ADR-113 §Consequences: Every change to what an accepted record says supersedes it
  # IO-72: A block is read whole, from its begin line to its end line
  # ADR-96 §Consequences: Keep a node for each move of an edge, with what the edge named before and the text it rewrote

  # IO-164: An edge in a record's text
  # IO-107: A block in a record's text
  # IO-157: A handle or an identifier in a file
  @edge_name "[^ \\[\\]§\\r\\n]+"
  @sections "(?: §[^ ,\\]\\r\\n]+(?:, §[^ ,\\]\\r\\n]+)*)?"
  @description "[^\\[\\]\\r\\n]+"
  @cited Regex.compile!("\\[\\[(?:(#{@edge_name})(#{@sections})|(#{@edge_name})\\]\\[(#{@description}))\\]\\]", "u")
  # BR-244: A proposed record's text cites a record with no words of its own
  # ADR-169 §Consequences: Hold the write rules in the records service
  @bracket Regex.compile!("\\[\\[(?:(#{@edge_name})(#{@sections})|(#{@edge_name})(#{@sections})\\]\\[(#{@description}))\\]\\]", "u")
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  @name ~r/^(\?[a-z0-9-]+|[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4}))$/
  @described Regex.compile!("^\\[\\[#{@edge_name}\\]\\[(#{@description})\\]\\]$", "u")

  # IO-164: An edge in a record's text
  # IO-157: A handle or an identifier in a file
  def edge_pattern(name_start \\ ""),
    do: "\\[\\[(?:(#{name_start}#{@edge_name})(#{@sections})|(#{name_start}#{@edge_name})\\]\\[(#{@description}))\\]\\]"

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # IO-72: A block is read whole, from its begin line to its end line
  # BR-244 §2: A proposed record's text cites a record with no words of its own
  def brackets(%{"id" => id} = record) do
    text = record["text"] || ""
    sections = record["sections"] || []
    held_spans = verbatim_spans(text, sections)

    whole =
      for {at, name, described, gives_sections} <- scan(text), not in_ranges?(held_spans, at),
          do: bracket(id, name, nil, described, gives_sections)

    held =
      for %{"key" => key} = section <- sections,
          {_, name, described, gives_sections} <- scan(section["text"] || ""),
          do: bracket(id, name, key, described, gives_sections)

    Enum.uniq(whole ++ held)
  end

  # IO-164: An edge in a record's text
  defp bracket(id, name, section, described, gives_sections),
    do: %{"record" => id, "cited" => name, "section" => section, "described" => described, "gives_sections" => gives_sections}

  # BR-244 §2: A proposed record's text cites a record with no words of its own
  defp verbatim_spans(text, sections) do
    {spans, _} =
      Enum.flat_map_reduce(sections, 0, fn section, cursor ->
        s = section["text"] || ""
        rest = binary_part(text, cursor, byte_size(text) - cursor)

        case s != "" and :binary.match(rest, s) do
          {at, len} -> {[{cursor + at, cursor + at + len}], cursor + at + len}
          _ -> {[], cursor}
        end
      end)

    spans
  end

  defp scan(text) do
    ranges = blocks(text)

    @bracket
    |> Regex.scan(text, return: :index)
    |> Enum.reject(fn [{at, _} | _] -> in_ranges?(ranges, at) end)
    |> Enum.map(fn
      [{at, _}, {n, nl}, {_, sl} | _] when n >= 0 -> {at, binary_part(text, n, nl), false, sl > 0}
      [{at, _}, _, _, {n, nl}, {_, sl} | _] -> {at, binary_part(text, n, nl), true, sl > 0}
    end)
    |> Enum.filter(fn {_, name, _, _} -> Regex.match?(@name, name) end)
  end

  def rewrite(record, move, holders, whole_edge? \\ false) do
    spans = section_spans(record)
    held = held_spans(spans, move, holders, whole_edge?)
    text_blocks = blocks(record.text)
    normal = normalized(record.text)

    text_found =
      record.text
      |> citations(move)
      |> Enum.filter(fn {at, _} -> not in_ranges?(text_blocks, at) and inside?(held, at) end)

    moved = MapSet.new(text_found, &elem(&1, 0))
    {text, text_places} = apply_places(record.text, "", text_found, move)

    {sections, section_places} =
      record.sections
      |> Enum.zip(spans)
      |> Enum.map(fn {%{"key" => k, "text" => s} = section, {_, start, _}} ->
        {s2, places} = apply_places(s, "section:" <> k, decided(citations(s, move), [fn a -> start + a end], moved), move)
        {Map.put(section, "text", s2), places}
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

    places = text_places ++ List.flatten(section_places) ++ List.flatten(field_places)
    {%{record | text: text, sections: sections, fields: Map.merge(record.fields, Map.new(fields))}, places}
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

    Enum.reduce(places, record, fn {key, offset, cited}, record -> turn_place(record, key, offset, cited, form(move, cited)) end)
  end

  defp turn_place(record, "", offset, cited, form), do: %{record | text: put_back(record.text, offset, cited, form)}

  defp turn_place(record, "section:" <> key, offset, cited, form) do
    sections = Enum.map(record.sections, fn %{"key" => k} = section -> if k == key, do: Map.update!(section, "text", &put_back(&1, offset, cited, form)), else: section end)
    %{record | sections: sections}
  end

  defp turn_place(record, "field:" <> name, offset, cited, form),
    do: %{record | fields: Map.update!(record.fields, name, &put_back(&1, offset, cited, form))}

  defp put_back(s, offset, cited, form) do
    {before, rest} = s |> String.to_charlist() |> Enum.split(offset)
    width = length(String.to_charlist(form))

    if Enum.take(rest, width) != String.to_charlist(form), do: raise(ArgumentError, "a rewritten edge stands at its offset")

    to_string(before ++ String.to_charlist(cited) ++ Enum.drop(rest, width))
  end

  # IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines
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

  defp section_spans(%{text: text, sections: sections}) do
    {spans, _} =
      Enum.map_reduce(sections, 0, fn %{"key" => k, "text" => s}, cursor ->
        rest = binary_part(text, cursor, byte_size(text) - cursor)

        case :binary.match(rest, s) do
          {at, len} -> {{k, cursor + at, cursor + at + len}, cursor + at + len}
          :nomatch -> raise ArgumentError, "a section is a verbatim span of the record's text"
        end
      end)

    spans
  end

  defp held_spans(spans, %{"from" => nil}, holders, _), do: {:outside, for({k, a, b} <- spans, k in holders, do: {a, b})}

  defp held_spans(spans, %{"from" => from}, _, true), do: {:inside, for({k, a, b} <- spans, k == from, do: {a, b}), nil}

  defp held_spans(spans, %{"from" => from}, _, false),
    do: {:inside, for({k, a, b} <- spans, k == from, do: {a, b}), for({_, a, b} <- spans, do: {a, b})}

  defp inside?({:inside, ranges, nil}, at), do: in_ranges?(ranges, at)
  defp inside?({:inside, ranges, sections}, at), do: in_ranges?(ranges, at) or not in_ranges?(sections, at)
  defp inside?({:outside, ranges}, at), do: not in_ranges?(ranges, at)

  defp in_ranges?(ranges, at), do: Enum.any?(ranges, fn {a, b} -> at >= a and at < b end)

  defp citations(s, move) do
    wanted = MapSet.new(move["edge_sections"])

    @cited
    |> Regex.scan(s, return: :index)
    |> Enum.flat_map(fn
      [{at, len}, {n, nl}, {sa, sl}] ->
        if not described?(move) and binary_part(s, n, nl) == move["to"] and MapSet.new(sections(binary_part(s, sa, sl))) == wanted,
          do: [{at, len}],
          else: []

      [{at, len}, _, _, {n, nl}, _] ->
        if described?(move) and binary_part(s, n, nl) == move["to"] and MapSet.size(wanted) == 0, do: [{at, len}], else: []
    end)
  end

  defp described?(move), do: move["rel"] in ["USES", "CALLS"]

  defp sections(""), do: []
  defp sections(" §" <> rest), do: String.split(rest, ", §")

  def blocks(s) do
    {ranges, open, _} =
      s
      |> String.split("\n")
      |> Enum.reduce({[], nil, 0}, fn line, {acc, open, at} ->
        next = at + byte_size(line) + 1
        case {open, Regex.run(@begin, line)} do
          {nil, [_, name]} -> {acc, {at, String.downcase(name)}, next}
          {{start, name}, _} -> if String.downcase(String.trim_trailing(line)) == "#+end_" <> name, do: {[{start, next} | acc], nil, next}, else: {acc, open, next}
          _ -> {acc, open, next}
        end
      end)

    if open, do: [{elem(open, 0), byte_size(s)} | ranges], else: ranges
  end

  defp apply_places(s, key, found, move) do
    rewritten =
      found
      |> Enum.reverse()
      |> Enum.reduce(s, fn {at, len}, acc ->
        binary_part(acc, 0, at) <> form(move, binary_part(s, at, len)) <> binary_part(acc, at + len, byte_size(acc) - at - len)
      end)

    {places, _} =
      Enum.map_reduce(found, 0, fn {at, len}, delta ->
        cited = binary_part(s, at, len)
        place = %{key: key, offset: length(String.to_charlist(binary_part(rewritten, 0, at + delta))), cited: cited}
        {place, delta + byte_size(form(move, cited)) - len}
      end)

    {rewritten, places}
  end

  defp form(move, cited) do
    case Regex.run(@described, cited) do
      [_, description] -> "[[" <> move["successor"] <> "][" <> description <> "]]"
      nil -> form(move)
    end
  end

  defp form(%{"successor" => successor, "sections" => []}), do: "[[" <> successor <> "]]"
  defp form(%{"successor" => successor, "sections" => sections}), do: "[[" <> successor <> " §" <> Enum.join(sections, ", §") <> "]]"
end
