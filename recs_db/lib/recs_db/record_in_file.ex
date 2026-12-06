# IO-56: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text
defmodule RecsDb.RecordInFile do
  alias RecsDb.RecordText

  @rels ~w(CITES USES CALLS IMPORTS)
  @handle ~r/^\?[a-z0-9-]+$/
  @identifier ~r/^[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4})$/

  def handle?(name), do: name =~ @handle
  def identifier?(name), do: name =~ @identifier

  # IO-32: A block is read whole, from its begin line to its end line
  def split(lines, path) do
    case RecordText.block_spans(lines) do
      {:unclosed, i} ->
        {:error, "#{path}:#{i + 1}: this block has no end line"}

      {:ok, spans} ->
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

        {:ok, Enum.reverse(preamble), chunks |> Enum.reverse() |> Enum.map(&%{&1 | lines: Enum.reverse(&1.lines)})}
    end
  end

  def read(chunk, path) do
    case read_fault(chunk) do
      {:error, {line, message}} -> {:error, "#{path}:#{line}: #{message}"}
      ok -> ok
    end
  end

  def read_fault(%{at: at, heading: "* " <> heading, lines: lines}) do
    {name, title} =
      case String.split(heading, " ", parts: 2) do
        [n, t] -> {n, t}
        [n] -> {n, ""}
      end

    {edges, fault, text_lines} = drawer(lines)

    with {:ok, kind} <- earliest(fault, kind(edges, at)),
         {:ok, cites, supersedes} <- cites(edges),
         {:ok, fields, parts} <- form(kind, text_lines, cites, at) do
      named = if handle?(name), do: %{"handle" => name}, else: %{"id" => name}

      {:ok,
       Map.merge(named, %{
         "kind" => kind,
         "title" => title,
         "text" => text(text_lines),
         "fields" => fields,
         "parts" => parts,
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

  def outline(%{at: at, heading: "* " <> heading, lines: lines}) do
    [name | _] = String.split(heading, " ", parts: 2)
    {edges, _fault, text_lines} = drawer(lines)
    handle = if handle?(name), do: %{"handle" => name}, else: %{}
    Map.merge(handle, %{line: at + 1, edges: edges, text_lines: text_lines})
  end

  # IO-55: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves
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

  # IO-56: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text
  # IO-58: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets
  # IO-13: A record is named in a file by its handle or its identifier
  # IO-32: A block is read whole, from its begin line to its end line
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

  defp unheaded(r, headed) do
    in_edges =
      for %{name: n, value: v, line: line} <- r.edges, n in ~w(BELONGS_TO CITES USES CALLS IMPORTS),
          [h] <- Regex.scan(@in_text, v), not MapSet.member?(headed, h), do: {line, "#{h} heads no record of this file"}

    {:ok, spans} = RecordText.block_spans(Enum.map(r.text_lines, &elem(&1, 0)))

    in_text =
      for {{line, i}, j} <- Enum.with_index(r.text_lines), not RecordText.in_block?(spans, j),
          h <- RecordText.edge_names(line), String.starts_with?(h, "?"), not MapSet.member?(headed, h), do: {i + 1, "#{h} heads no record of this file"}

    in_imports =
      for {{line, i}, j} <- Enum.with_index(r.text_lines), lean_block?(spans, r.text_lines, j),
          [_, h] <- [Regex.run(~r/^import «(\?[^»]+)»$/u, line)], not MapSet.member?(headed, h), do: {i + 1, "#{h} heads no record of this file"}

    Enum.min_by(in_edges ++ in_text ++ in_imports, &elem(&1, 0), fn -> nil end)
  end

  defp lean_block?(spans, text_lines, j) do
    case Enum.find(spans, fn {a, b} -> j > a and j <= b end) do
      {a, _} -> String.downcase(String.trim(elem(Enum.at(text_lines, a), 0))) == "#+begin_src lean"
      nil -> false
    end
  end

  defp earliest(fault, kind) do
    case {fault, kind} do
      {nil, {:ok, k}} -> {:ok, k}
      {{line, message}, {:ok, _}} -> {:error, {line, message}}
      {nil, {:error, line, message}} -> {:error, {line, message}}
      {{fl, _}, {:error, kl, message}} when kl <= fl -> {:error, {kl, message}}
      {{fl, message}, {:error, _, _}} -> {:error, {fl, message}}
    end
  end

  defp drawer([{first, _} | rest] = lines) do
    if String.upcase(first) == ":PROPERTIES:" do
      {inside, after_end} = Enum.split_while(rest, fn {l, _} -> String.upcase(l) != ":END:" end)

      {edges, fault} = edge_lines(inside)
      {edges, fault, Enum.drop(after_end, 1)}
    else
      {[], nil, lines}
    end
  end

  defp drawer([]), do: {[], nil, []}

  @edge_names ~w(KIND SUPERSEDES BELONGS_TO CITES USES CALLS IMPORTS IDENTIFIER)
  @kinds ~w(UC BR DD IO UI PERF SG UL ADR MSG BC)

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
      %{name: "SUPERSEDES", value: v}, {:ok, c, _} ->
        {:cont, {:ok, c, String.split(v, ", ")}}

      %{name: "BELONGS_TO", value: v}, {:ok, c, s} ->
        {:cont, {:ok, c ++ [%{"to" => v, "rel" => "BELONGS_TO"}], s}}

      %{name: rel, value: v, line: line}, {:ok, c, s} when rel in @rels ->
        v
        |> String.split("; ")
        |> Enum.map(&citation/1)
        |> then(fn list ->
          if :error in list,
            do: {:halt, {:error, {line, "#{rel} holds a citation recs-db cannot read"}}},
            else: {:cont, {:ok, c ++ Enum.map(list, fn {:ok, ci} -> Map.put(ci, "rel", rel) end), s}}
        end)

      _, acc ->
        {:cont, acc}
    end)
  end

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

  defp form(kind, text_lines, cites, at) do
    case RecordText.form(kind, Enum.map(text_lines, &elem(&1, 0)), cites) do
      {:ok, fields, parts} ->
        {:ok, fields, parts}

      {:error, i, message} ->
        line =
          case Enum.at(text_lines, i) do
            {_, n} -> n + 1
            nil -> at + 1
          end

        {:error, {line, message}}
    end
  end
end
