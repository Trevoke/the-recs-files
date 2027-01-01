# IO-232: A record in a file
# BR-309: A file or object not wholly in its form is refused whole
defmodule RecsDb.RecordInFile do
  alias RecsDb.RecordText

  @rels ~w(CITES USES CALLS IMPORTS)
  @handle ~r/^\?[a-z0-9-]+$/
  @identifier ~r/^[A-Z]{1,4}-\d+$/

  def handle?(name), do: name =~ @handle
  def identifier?(name), do: name =~ @identifier

  # IO-231: A handle or an identifier in a file
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  def name_fault(name), do: if(not handle?(name) and not identifier?(name), do: "#{name} is no handle and no identifier")
  def identifier_fault(name), do: if(not identifier?(name), do: "#{name} is no identifier")

  # BR-201: recs-db reads no line of a block as a heading, edge or section
  def split(lines) do
    spans = RecordText.spans(lines)

    {preamble, chunks} =
      lines
      |> Enum.with_index()
      |> Enum.reduce({[], []}, fn {line, i}, {pre, chunks} ->
        cond do
          String.starts_with?(line, "* ") and not RecordText.in_block?(spans, i) ->
            {pre, [%{at: i, heading: line, lines: []} | chunks]}

          chunks == [] ->
            {[{line, i} | pre], chunks}

          true ->
            [c | rest] = chunks
            {pre, [%{c | lines: [{line, i} | c.lines]} | rest]}
        end
      end)

    chunks =
      case chunks do
        [last | rest] -> [Map.put(last, :ends_file, true) | rest]
        [] -> []
      end

    {Enum.reverse(preamble), chunks |> Enum.reverse() |> Enum.map(&%{&1 | lines: Enum.reverse(&1.lines)})}
  end

  # BR-309 §2: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  def unended(lines) do
    case RecordText.block_spans(lines) do
      {:unclosed, i} -> [{i + 1, "this block has no end line"}]
      {:ok, _} -> []
    end
  end

  def read(chunk, path) do
    case read_fault(chunk) do
      # UI-188: The reply recs-db gives when it refuses a file
      {:error, {line, message}} -> {:error, refusal(path, line, message)}
      ok -> ok
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  def refusal(path, line, message),
    do: message |> List.wrap() |> Enum.map_join("\n", &"#{path}:#{line}: #{&1}")

  def read_fault(%{at: at, heading: "* " <> heading, lines: lines} = chunk) do
    {name, title} =
      case String.split(heading, " ", parts: 2) do
        [n, t] -> {n, t}
        [n] -> {n, ""}
      end

    {edges, fault, text_lines} = drawer(lines)
    lacks = lacks(title, lines, at)

    with {:ok, kind, cites, supersedes} <- earliest(fault, kind(edges, at), cites(edges), lacks),
         {:ok, fields, sections} <- form(kind, text_lines, cites, unopened(chunk)) do
      named = if handle?(name), do: %{"handle" => name}, else: %{"id" => name}

      {:ok,
       Map.merge(named, %{
         "kind" => kind,
         "title" => title,
         "text" => text(text_lines),
         "fields" => fields,
         "sections" => sections,
         "cites" => cites,
         "supersedes" => supersedes,
         :name => name,
         :line => at + 1,
         :identifier => value(edges, "IDENTIFIER"),
         :edges => edges,
         :text_lines => text_lines
       })}
    end
  end

  # IO-232 §text: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  defp unopened(%{ends_file: true, lines: [_ | _] = lines}), do: elem(List.last(lines), 1) + 1
  defp unopened(%{at: at}), do: at + 1

  # IO-232 §title: A record in a file
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  defp lacks(title, lines, at) do
    open = unended_edges(lines)

    if(String.trim(title) == "", do: [{at + 1, "this record has no title"}], else: []) ++
      if(open, do: [{open, "this record has no :END:"}], else: [])
  end

  # IO-232: A record in a file
  # IO-224: A proposal file
  def unended_edges(lines) do
    from = Enum.drop_while(lines, fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
    if from != [] and not Enum.any?(from, fn {l, _} -> String.upcase(l) == ":END:" end), do: elem(List.last(unended_trimmed(from, [])), 1) + 1
  end

  # IO-232: A record in a file
  # IO-224: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  def unended_trimmed(edges, [] = _from_end), do: edges |> Enum.reverse() |> Enum.drop_while(&(String.trim(elem(&1, 0)) == "")) |> Enum.reverse()
  def unended_trimmed(edges, _from_end), do: edges

  def outline(%{at: at, heading: "* " <> heading, lines: lines}) do
    [name | _] = String.split(heading, " ", parts: 2)
    {edges, _fault, text_lines} = drawer(lines)
    handle = if handle?(name), do: %{"handle" => name}, else: %{}
    Map.merge(handle, %{name: name, line: at + 1, edges: edges, text_lines: text_lines})
  end

  # IO-218 §sent: An attachment in a record's text
  def sent(record) do
    for {path, i} <- record.text_lines |> Enum.map(&elem(&1, 0)) |> RecordText.sent(), do: {path, elem(Enum.at(record.text_lines, i), 1) + 1}
  end

  # IO-230: A proposal as sent to the service
  def payload(record), do: Map.reject(record, fn {k, _} -> is_atom(k) end)

  def citation(value) do
    {main, from} =
      case String.split(value, " from ", parts: 2) do
        [m, f] -> {m, f}
        [m] -> {m, nil}
      end

    case String.split(main, " ", parts: 2) do
      [name] ->
        {:ok, cite(name, [], from)}

      [name, sections] ->
        sections = String.split(sections, ", ")

        if Enum.all?(sections, &(&1 =~ ~r/^§[^,\s]+$/)),
          do: {:ok, cite(name, Enum.map(sections, &String.trim_leading(&1, "§")), from)},
          else: :error
    end
  end

  defp cite(name, sections, from) do
    %{"to" => name}
    |> then(&if(sections == [], do: &1, else: Map.put(&1, "sections", sections)))
    |> then(&if(from, do: Map.put(&1, "from", from), else: &1))
  end

  @in_text ~r/(?<![\w?-])\?[a-z0-9-]+(?![\w-])/

  # IO-225: An edge in a record's text
  # IO-231: A handle or an identifier in a file
  # BR-201 §2: recs-db reads no line of a block as a heading, edge or section
  # BR-324: recs-db refuses a file that shows it would break an invariant
  def check_handles(records, path) do
    case handle_fault(records) do
      nil -> :ok
      {line, message} -> {:error, "#{path}:#{line}: #{message}"}
    end
  end

  def handle_fault(records) do
    headed = for r <- records, r["handle"], into: MapSet.new(), do: r["handle"]

    [headed_once(records), Enum.find_value(records, &unheaded(&1, headed))]
    |> Enum.reject(&is_nil/1)
    |> Enum.min_by(&elem(&1, 0), fn -> nil end)
  end

  defp headed_once(records) do
    records
    |> Enum.filter(& &1["handle"])
    |> Enum.reduce_while(MapSet.new(), fn r, seen ->
      if MapSet.member?(seen, r["handle"]),
        do: {:halt, {r.line, "#{r["handle"]} already heads a record of this file"}},
        else: {:cont, MapSet.put(seen, r["handle"])}
    end)
    |> case do
      {_, _} = fault -> fault
      _ -> nil
    end
  end

  # BR-324 §5: recs-db refuses a file that shows it would break an invariant
  # DD-68 §v4: Proposed record
  # BR-327 §8: A file or object is read in any case or order only where this rule says
  def edge_given_twice(records) do
    Enum.find_value(records, fn r ->
      Enum.find_value(r.edges, fn %{name: name, value: value, line: line} ->
        given = given(name, value)

        case given -- Enum.uniq_by(given, &elem(&1, 0)) do
          [{_, twice} | _] -> {line, "#{name} gives #{twice} twice in this record"}
          [] -> nil
        end
      end)
    end)
  end

  defp given("SUPERSEDES", value), do: for(one <- String.split(value, ", "), do: {one, one})

  defp given(name, value) when name in @rels do
    for one <- String.split(value, "; "), {:ok, edge} <- [citation(one)], do: {Map.update(edge, "sections", [], &Enum.sort/1), one}
  end

  defp given(_, _), do: []

  defp unheaded(r, headed) do
    in_edges =
      for %{name: n, value: v, line: line} <- r.edges, n in ~w(BELONGS_TO CITES USES CALLS IMPORTS),
          [h] <- Regex.scan(@in_text, v), not MapSet.member?(headed, h), do: {line, "#{h} heads no record of this file"}

    spans = RecordText.spans(Enum.map(r.text_lines, &elem(&1, 0)))

    in_text =
      for {{line, i}, j} <- Enum.with_index(r.text_lines), not RecordText.in_block?(spans, j),
          h <- RecordText.edge_names(line), String.starts_with?(h, "?"), not MapSet.member?(headed, h), do: {i + 1, "#{h} heads no record of this file"}

    Enum.min_by(in_edges ++ in_text, &elem(&1, 0), fn -> nil end)
  end

  # UI-188: The reply recs-db gives when it refuses a file
  defp earliest(fault, kind, cites, lacks) do
    faults = for({:error, line, message} <- [kind], do: {line, message}) ++ List.wrap(fault) ++ for({:error, held} <- [cites], do: held) ++ lacks

    case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
      nil ->
        {:ok, kind} = kind
        {:ok, cites, supersedes} = cites
        {:ok, kind, cites, supersedes}

      first ->
        {:error, first}
    end
  end

  defp drawer([{first, _} | rest] = lines) do
    if String.upcase(first) == ":PROPERTIES:" do
      {inside, after_end} = Enum.split_while(rest, fn {l, _} -> String.upcase(l) != ":END:" end)

      {edges, fault} = inside |> unended_trimmed(after_end) |> edge_lines()
      {edges, fault, Enum.drop(after_end, 1)}
    else
      {[], nil, lines}
    end
  end

  defp drawer([]), do: {[], nil, []}

  @edge_names ~w(KIND SUPERSEDES BELONGS_TO CITES USES CALLS IMPORTS IDENTIFIER)
  @kinds ~w(UC BR DD IO UI PERF SG UL ADR BC)

  defp edge_lines(inside) do
    Enum.reduce(inside, {[], nil}, fn {line, i}, {acc, fault} ->
      case Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line) do
        [_, name, value] ->
          name = String.upcase(name)

          cond do
            name not in @edge_names -> {acc, fault || {i + 1, "#{name} is no edge name recs-db reads"}}
            Enum.any?(acc, &(&1.name == name)) -> {acc, fault || {i + 1, "#{name} is written twice in this record"}}
            true -> {acc ++ [%{name: name, value: String.trim(value), line: i + 1}], fault}
          end

        nil ->
          {acc, fault || {i + 1, "this line is no edge"}}
      end
    end)
  end

  defp kind(edges, at) do
    case Enum.find(edges, &(&1.name == "KIND")) do
      nil -> {:error, at + 1, "this record has no KIND"}
      %{value: k, line: line} when k in ~w(F UW) -> {:error, line, "a record of KIND #{k} is no longer drafted"}
      %{value: k} when k in @kinds -> {:ok, k}
      %{value: k, line: line} -> {:error, line, "#{k} is no category's prefix"}
    end
  end

  defp value(edges, name), do: Enum.find_value(edges, &(&1.name == name && &1.value))

  defp cites(edges) do
    Enum.reduce_while(edges, {:ok, [], []}, fn
      %{name: "SUPERSEDES", value: v, line: line}, {:ok, c, _} ->
        named = String.split(v, ", ")
        in_form(Enum.find_value(named, &identifier_fault/1), line, {:ok, c, named})

      %{name: "BELONGS_TO", value: v, line: line}, {:ok, c, s} ->
        in_form(name_fault(v), line, {:ok, c ++ [%{"to" => v, "rel" => "BELONGS_TO"}], s})

      %{name: rel, value: v, line: line}, {:ok, c, s} when rel in @rels ->
        v
        |> String.split("; ")
        |> Enum.map(&citation/1)
        |> then(fn list ->
          if :error in list,
            do: {:halt, {:error, {line, "#{rel} holds a citation recs-db cannot read"}}},
            else: in_form(Enum.find_value(list, fn {:ok, ci} -> name_fault(ci["to"]) end), line, {:ok, c ++ Enum.map(list, fn {:ok, ci} -> Map.put(ci, "rel", rel) end), s})
        end)

      _, acc ->
        {:cont, acc}
    end)
  end

  defp in_form(nil, _line, read), do: {:cont, read}
  defp in_form(fault, line, _read), do: {:halt, {:error, {line, fault}}}

  defp text(lines) do
    lines
    |> Enum.map(&elem(&1, 0))
    |> Enum.reverse()
    |> Enum.drop_while(&(String.trim(&1) == ""))
    |> Enum.reverse()
    |> case do
      [] -> ""
      ls -> Enum.join(ls, "\n") <> "\n"
    end
  end

  # IO-232 §text: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  defp text_given({:ok, _, _} = read, text_lines), do: if(text(text_lines) == "", do: {:error, 0, "this record has no text"}, else: read)
  defp text_given(fault, _text_lines), do: fault

  defp form(kind, text_lines, cites, unopened) do
    # IO-232 §text: A record in a file
    text_lines = with [] <- Enum.drop_while(text_lines, &(elem(&1, 0) == "")), do: text_lines
    lines = Enum.map(text_lines, &elem(&1, 0))

    edge_fault = earliest_in_text(RecordText.edge_fault(lines), words_fault(lines, cites))

    case text_given(earliest_in_text(RecordText.form(kind, lines, cites), edge_fault), text_lines) do
      {:ok, fields, sections} ->
        {:ok, fields, sections}

      {:error, i, message} ->
        line =
          case Enum.at(text_lines, i) do
            {_, n} -> n + 1
            nil -> unopened
          end

        {:error, {line, message}}
    end
  end

  # IO-225: An edge in a record's text
  # IO-232: A record in a file
  # BR-309: A file or object not wholly in its form is refused whole
  defp words_fault(lines, cites) do
    used_or_called = for %{"rel" => rel, "to" => to} <- cites, rel in ~w(USES CALLS), into: MapSet.new(), do: to
    spans = RecordText.spans(lines)

    lines
    |> Enum.with_index()
    |> Enum.reject(fn {_, i} -> RecordText.in_block?(spans, i) end)
    |> Enum.find_value(fn {line, i} ->
      Enum.find_value(RecordText.described_edges(line), fn {pair, name} ->
        if not MapSet.member?(used_or_called, name),
          do: {:error, i, "#{pair} gives words for #{name}, which this record neither uses nor calls"}
      end)
    end)
  end

  defp earliest_in_text(nil, fault), do: fault
  defp earliest_in_text(form, nil), do: form
  defp earliest_in_text({:error, i, _} = form, {:error, j, _}) when i <= j, do: form
  defp earliest_in_text(_form, edge_fault), do: edge_fault
end
