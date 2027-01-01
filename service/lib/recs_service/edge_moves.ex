defmodule RecsService.EdgeMoves do
  # BR-323: A proposal moves each standing record's edge to what it supersedes
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # ADR-176 §Consequences: Every change to what an accepted record says supersedes it
  # ADR-191 §Consequences: Keep a node for each move of an edge

  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # IO-231: A handle or an identifier in a file
  @edge_name "[^ \\[\\]§\\r\\n]+"
  @sections "(?: §[^ ,\\]\\r\\n]+(?:, §[^ ,\\]\\r\\n]+)*)?"
  @description "[^\\[\\]\\r\\n]+"
  @cited Regex.compile!("\\[\\[(?:(#{@edge_name})(#{@sections})|(#{@edge_name})\\]\\[(#{@description}))\\]\\]", "u")
  # BR-315: A proposed record's text cites a record with no words of its own
  # ADR-169 §Consequences: Hold the write rules in the records service
  @bracket Regex.compile!("\\[\\[(?:(#{@edge_name})(#{@sections})|(#{@edge_name})(#{@sections})\\]\\[(#{@description}))\\]\\]", "u")
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  @name ~r/^(\?[a-z0-9-]+|[A-Z]{1,4}-\d+)$/
  @described Regex.compile!("^\\[\\[#{@edge_name}\\]\\[(#{@description})\\]\\]$", "u")

  # IO-225: An edge in a record's text
  # IO-231: A handle or an identifier in a file
  def edge_pattern(name_start \\ ""),
    do: "\\[\\[(?:(#{name_start}#{@edge_name})(#{@sections})|(#{name_start}#{@edge_name})\\]\\[(#{@description}))\\]\\]"

  # BR-307 §5: A proposed record's text cites only records it has an edge to
  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # BR-315: A proposed record's text cites a record with no words of its own
  # BR-279: A proposed record's text cites the sections its edges mean
  def brackets(%{"id" => id} = record) do
    text = record["text"] || ""
    sections = record["sections"] || []
    held_spans = verbatim_spans(text, sections)

    whole =
      for {at, name, described, cited_sections} <- scan(text), not in_ranges?(held_spans, at),
          do: bracket(id, name, nil, described, cited_sections)

    held =
      for %{"key" => key} = section <- sections,
          {_, name, described, cited_sections} <- scan(section["text"] || ""),
          do: bracket(id, name, key, described, cited_sections)

    Enum.uniq(whole ++ held)
  end

  # IO-225: An edge in a record's text
  defp bracket(id, name, section, described, cited_sections),
    do: %{"record" => id, "cited" => name, "section" => section, "described" => described, "cited_sections" => cited_sections}

  # BR-315 §2: A proposed record's text cites a record with no words of its own
  defp verbatim_spans(text, sections), do: text |> places(sections) |> Enum.reject(&is_nil/1)

  # IO-181 §section: The text of an I/O record
  defp places(text, sections) do
    {places, _} =
      Enum.map_reduce(sections, {0, nil}, fn section, {cursor, before} ->
        s = section["text"] || ""

        case place(text, s, section["key"], cursor, before) do
          {a, b} -> {{a, b}, {max(cursor, b), {s, a, b}}}
          nil -> {nil, {cursor, before}}
        end
      end)

    places
  end

  # IO-181 §section: The text of an I/O record
  defp place(_, "", _, _, _), do: nil

  defp place(text, s, key, cursor, before) do
    shared = with {^s, a, b} <- before, do: {a, b}, else: (_ -> nil)

    if shared && key in entry_keys(text, elem(shared, 0)) do
      shared
    else
      case on_its_line(text, s, key, cursor) || :binary.match(text, s, scope: {cursor, byte_size(text) - cursor}) do
        {a, len} -> {a, a + len}
        :nomatch -> shared
      end
    end
  end

  # IO-181 §section: The text of an I/O record
  defp on_its_line(text, s, key, cursor) do
    ~r/^- .+?:\s+/mu
    |> Regex.scan(text, return: :index, offset: cursor)
    |> Enum.find_value(fn [{at, len}] ->
      from = at + len
      if key in entry_keys(text, from) and String.starts_with?(binary_part(text, from, byte_size(text) - from), s), do: {from, byte_size(s)}
    end)
  end

  # IO-181 §section: The text of an I/O record
  defp entry_keys(text, at) do
    line = text |> binary_part(0, at) |> String.split("\n") |> List.last()

    case Regex.run(~r/^- (.+?):\s*$/u, line) do
      [_, keys] -> keys |> String.replace(~r/\[\[[^\[\]]*\]\[([^\[\]]*)\]\]/u, "\\1") |> String.split(",") |> Enum.map(&entry_key/1)
      nil -> []
    end
  end

  # IO-181 §section: The text of an I/O record
  defp entry_key(written), do: written |> String.trim() |> String.downcase() |> String.replace(~r/ +/, "-")

  defp scan(text) do
    ranges = blocks(text)

    @bracket
    |> Regex.scan(text, return: :index)
    |> Enum.reject(fn [{at, _} | _] -> in_ranges?(ranges, at) end)
    |> Enum.map(fn
      [{at, _}, {n, nl}, {s, sl} | _] when n >= 0 -> {at, binary_part(text, n, nl), false, sections(binary_part(text, s, sl))}
      [{at, _}, _, _, {n, nl}, {s, sl} | _] -> {at, binary_part(text, n, nl), true, sections(binary_part(text, s, sl))}
    end)
    |> Enum.filter(fn {_, name, _, _} -> Regex.match?(@name, name) end)
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  def rewrite(record, move, holders, whole_edge? \\ false, others \\ nil) do
    spans = section_spans(record)
    held = held_spans(spans, move, holders, whole_edge?)
    text_blocks = blocks(record.text)
    bodies = field_bodies(record.text, text_blocks)
    read = fields(record.text)
    claimed = claimed_spans(spans, move, holders, others)
    left = left_to_whole(spans, move, others)
    found_in = fn s -> Enum.sort(citations(s, move, described?(move)) ++ other_form(s, move, others)) end

    text_found =
      record.text
      |> citations(move, described?(move))
      |> Enum.reject(fn {at, _} -> Enum.any?(left, &inside?(&1, at)) end)
      |> Enum.concat(Enum.reject(other_form(record.text, move, others), fn {at, _} -> Enum.any?(claimed, &inside?(&1, at)) end))
      |> Enum.sort()
      |> Enum.filter(fn {at, _} -> not in_ranges?(text_blocks, at) and inside?(held, at) end)

    moved = MapSet.new(text_found, &elem(&1, 0))
    {text, text_places} = apply_places(record.text, "", text_found, move)

    {sections, section_places} =
      record.sections
      |> Enum.zip(spans)
      |> Enum.map(fn {%{"key" => k, "text" => s} = section, {_, start, _}} ->
        {s2, places} = apply_places(s, "section:" <> k, Enum.filter(found_in.(s), fn {at, _} -> MapSet.member?(moved, start + at) end), move)
        {Map.put(section, "text", s2), places}
      end)
      |> Enum.unzip()

    {fields, field_places} =
      record.fields
      |> Enum.sort()
      |> Enum.map(fn {name, s} ->
        {from, to} = Map.get(bodies, name, {0, 0})
        in_text = record.text |> binary_part(from, to - from) |> found_in.()
        in_field = found_in.(s)

        if in_field ++ in_text != [] and read[name] != s,
          do: raise(ArgumentError, "a field is the body of its section in the record's text, as its form gives it")

        found = for {cite, {at, _}} <- Enum.zip(in_field, in_text), MapSet.member?(moved, from + at), do: cite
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
    |> Enum.chunk_by(& &1["at"])
    |> Enum.reduce({edges, record}, fn made, {edges, record} ->
      {Enum.flat_map(edges, &turn_edge(&1, made)), Enum.reduce(made, record, fn move, record -> turn_text(record, move) end)}
    end)
  end

  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  defp turn_edge(edge, made) do
    case Enum.filter(made, &moved_edge?(edge, &1)) do
      [] -> [edge]
      moves -> for move <- moves, do: edge |> Map.put("to", move["to"]) |> Map.put("sections", move["edge_sections"])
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

  # IO-216: The text of a use case
  @headings %{
    "actor" => "Primary actor",
    "scope" => "Scope",
    "level" => "Level",
    "precondition" => "Precondition",
    "trigger" => "Trigger",
    "minimal_guarantee" => "Minimal guarantee",
    "success_guarantee" => "Success guarantee"
  }

  # IO-216: The text of a use case
  def fields(text) do
    for {name, {from, to}} <- field_bodies(text, blocks(text)), into: %{} do
      lines = text |> binary_part(from, to - from) |> String.split("\n") |> Enum.map(&String.trim/1)
      {name, lines |> Enum.reject(&(&1 == "")) |> Enum.join(" ") |> String.replace("`", "")}
    end
  end

  # IO-216: The text of a use case
  # IO-107: A block in a record's text
  defp field_bodies(text, text_blocks) do
    headings = for [{at, len}] <- Regex.scan(~r/^\*\* .*$/mu, text, return: :index), not in_ranges?(text_blocks, at), do: {at, at + len}
    ends = headings |> Enum.drop(1) |> Enum.map(&elem(&1, 0)) |> Enum.concat([byte_size(text)])
    bodies = for {{at, from}, to} <- Enum.zip(headings, ends), into: %{}, do: {text |> binary_part(at + 3, from - at - 3) |> String.trim(), {from, to}}

    for {name, heading} <- @headings, body = bodies[heading], into: %{}, do: {name, body}
  end

  defp section_spans(%{text: text, sections: sections}) do
    Enum.zip_with(sections, places(text, sections), fn
      %{"key" => k}, {a, b} -> {k, a, b}
    end)
  end

  defp held_spans(spans, %{"from" => nil}, holders, _), do: {:outside, for({k, a, b} <- spans, k in holders, do: {a, b})}

  defp held_spans(spans, %{"from" => from}, _, true), do: {:inside, for({k, a, b} <- spans, k == from, do: {a, b}), nil}

  defp held_spans(spans, %{"from" => from}, _, false),
    do: {:inside, for({k, a, b} <- spans, k == from, do: {a, b}), for({_, a, b} <- spans, do: {a, b})}

  # BR-279: A proposed record's text cites the sections its edges mean
  defp claimed_spans(_, _, _, nil), do: []

  defp claimed_spans(spans, %{"from" => from}, holders, others),
    do: Enum.map(others, &held_spans(spans, %{"from" => &1}, [from | holders], from == nil or nil in others))

  # BR-279: A proposed record's text cites the sections its edges mean
  defp left_to_whole(spans, %{"from" => from}, others) when from != nil and is_list(others),
    do: if(nil in others, do: [{:outside, for({_, a, b} <- spans, do: {a, b})}], else: [])

  defp left_to_whole(_, _, _), do: []

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  defp other_form(_, _, nil), do: []
  defp other_form(s, move, _), do: citations(s, move, not described?(move))

  defp inside?({:inside, ranges, nil}, at), do: in_ranges?(ranges, at)
  defp inside?({:inside, ranges, sections}, at), do: in_ranges?(ranges, at) or not in_ranges?(sections, at)
  defp inside?({:outside, ranges}, at), do: not in_ranges?(ranges, at)

  defp in_ranges?(ranges, at), do: Enum.any?(ranges, fn {a, b} -> at >= a and at < b end)

  defp citations(s, move, described?) do
    wanted = MapSet.new(move["edge_sections"])

    @cited
    |> Regex.scan(s, return: :index)
    |> Enum.flat_map(fn
      [{at, len}, {n, nl}, {sa, sl}] ->
        if not described? and binary_part(s, n, nl) == move["to"] and MapSet.new(sections(binary_part(s, sa, sl))) == wanted,
          do: [{at, len}],
          else: []

      [{at, len}, _, _, {n, nl}, _] ->
        if described? and binary_part(s, n, nl) == move["to"] and MapSet.size(wanted) == 0, do: [{at, len}], else: []
    end)
  end

  defp described?(move), do: move["rel"] in ["USES", "CALLS"]

  defp sections(""), do: []
  defp sections(" §" <> rest), do: String.split(rest, ", §")

  defp blocks(s) do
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
