defmodule RecsDb.ProposalFile do
  alias RecsDb.RecordInFile

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  def read(path) do
    with {:ok, lines} <- lines(path) do
      {preamble, chunks} = RecordInFile.split(lines)
      kept = keywords(preamble, ~w(TITLE SOURCE_RECORD PROPOSAL))
      {items, item_faults} = items(chunks, :propose)

      outlines = outlines(chunks)

      {items, unread} = with_attachments(items, path)

      faults =
        RecordInFile.unended(lines) ++
          unread ++
          file_faults(kept) ++
          errors([source_record(elem(kept, 0), chunks, outlines)]) ++
          item_faults ++
          added_with_identifier(items) ++
          List.wrap(RecordInFile.handle_fault(outlines)) ++
          List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(items, outlines, :propose)

      case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
        nil ->
          %{"TITLE" => %{value: title}} = elem(kept, 0)
          %{"SOURCE_RECORD" => %{value: source}} = elem(kept, 0)
          {:ok, read_of(%{"op" => "propose", "title" => title, "source" => source}, items)}

        # UI-188: The reply recs-db gives when it refuses a file
        {line, message} ->
          {:error, RecordInFile.refusal(path, line, message)}
      end
    end
  end

  # IO-203: A revision file
  # IO-191: A revision as sent to the service
  # BR-309: A file or object not wholly in its form is refused whole
  def read_revision(path) do
    with {:ok, lines} <- lines(path) do
      {preamble, chunks} = RecordInFile.split(lines)
      {kept, keyword_faults} = keywords(preamble, ~w(REVISES TITLE))
      {items, item_faults} = items(chunks, :revise)
      outlines = outlines(chunks)

      {items, unread} = with_attachments(items, path)

      faults =
        RecordInFile.unended(lines) ++
          unread ++
          keyword_faults ++
          errors([revises(kept)]) ++
          item_faults ++
          named_twice(items) ++
          added_with_identifier(items) ++
          List.wrap(RecordInFile.handle_fault(outlines)) ++
          List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(items, outlines, :revise)

      case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
        nil ->
          {:ok, %{value: revises}} = revises(kept)

          base =
            case kept["TITLE"] do
              %{value: t} when t != "" -> %{"op" => "revise", "proposal" => revises, "title" => t}
              _ -> %{"op" => "revise", "proposal" => revises}
            end

          read = read_of(base, items)
          {:ok, put_in(read, [:payload, "remove"], for({:remove, r} <- items, do: r.id))}

        # UI-188: The reply recs-db gives when it refuses a file
        {line, message} ->
          {:error, RecordInFile.refusal(path, line, message)}
      end
    end
  end

  # IO-218 §sent, §path: An attachment in a record's text
  # IO-230 §attachments: A proposal as sent to the service
  # BR-309: A file or object not wholly in its form is refused whole
  defp with_attachments(items, path) do
    Enum.map_reduce(items, [], fn
      {:record, r}, faults ->
        read = for {given, line} <- RecordInFile.sent(r), do: {given, line, File.read(Path.expand(given, Path.dirname(path)))}
        attachments = for {given, _, {:ok, bytes}} <- read, into: %{}, do: {given, Base.encode64(bytes)}
        unread = for {given, line, {:error, why}} <- read, do: {line, "#{given} is no file recs-db can read: #{:file.format_error(why)}"}
        {{:record, if(attachments == %{}, do: r, else: Map.put(r, "attachments", attachments))}, faults ++ unread}

      item, faults ->
        {item, faults}
    end)
  end

  defp outlines(chunks),
    do: for(c <- chunks, not retirement?(c), not move?(c), not removal?(c), do: RecordInFile.outline(c))

  defp revises(%{"REVISES" => %{value: p, line: line} = kept}) when p != "" do
    if RecordInFile.identifier?(p),
      do: {:ok, kept},
      else: {:error, {line, "#{p} is no identifier"}}
  end

  defp revises(_), do: {:error, {1, "this file has no #+REVISES"}}

  defp named_twice(items) do
    items
    |> Enum.flat_map(fn
      {:record, r} -> if r["id"], do: [{r["id"], r.line}], else: []
      {_, r} -> [{r.id, r.line}]
    end)
    |> Enum.reduce({MapSet.new(), []}, fn {id, line}, {seen, faults} ->
      if MapSet.member?(seen, id),
        do: {seen, faults ++ [{line, "#{id} is named twice in this file"}]},
        else: {MapSet.put(seen, id), faults}
    end)
    |> elem(1)
  end

  # BR-310 §2, §4: recs-db does not send a file twice
  defp added_with_identifier(items),
    do:
      for(
        {:record, r} <- items,
        r["handle"],
        r.identifier,
        do: {Enum.find_value(r.edges, &(&1.name == "IDENTIFIER" && &1.line)), "#{r.name} carries an identifier already"}
      )

  defp file_faults({kept, faults}),
    do: faults ++ errors([not_sent(kept), title(kept)])

  defp errors(results), do: for({:error, fault} <- results, do: fault)

  defp retirement?(%{heading: "* Retire " <> _}), do: true
  defp retirement?(_), do: false

  defp move?(%{heading: "* Move " <> _}), do: true
  defp move?(_), do: false

  defp removal?(%{heading: "* Remove " <> _}), do: true
  defp removal?(_), do: false

  defp lines(path) do
    case File.read(path) do
      {:ok, contents} -> {:ok, String.split(contents, "\n")}
      {:error, reason} -> {:cannot_read, "cannot read #{path}: #{:file.format_error(reason)}"}
    end
  end

  defp keywords(preamble, allowed) do
    Enum.reduce(preamble, {%{}, []}, fn {line, i}, {acc, faults} ->
      case Regex.run(~r/^#\+([A-Za-z_]+):\s?(.*)$/, line) do
        [_, name, value] ->
          name = String.upcase(name)

          if name in allowed,
            do: {Map.put(acc, name, %{value: String.trim(value), line: i + 1}), faults},
            else: {acc, faults ++ [{i + 1, "#{name} is no keyword this file reads"}]}

        nil ->
          if String.trim(line) == "",
            do: {acc, faults},
            else: {acc, faults ++ [{i + 1, "this line is no keyword"}]}
      end
    end)
  end

  defp not_sent(%{"PROPOSAL" => %{value: p, line: line}}),
    do:
      {:error,
       {line, "this file was sent already, as #{p}; a change to #{p} goes in a revision file"}}

  defp not_sent(_), do: :ok

  defp source_record(%{"SOURCE_RECORD" => %{value: s, line: line}}, chunks, outlines) when s != "" do
    handles = for r <- outlines, r["handle"], do: r["handle"]
    retired = for %{heading: "* Retire " <> rest} <- chunks, do: hd(String.split(rest, " ", parts: 2))

    if s in handles or s in retired,
      do: :ok,
      else: {:error, {line, "#{s} is the handle of no record of this file, and the identifier of none it retires"}}
  end

  defp source_record(_, _chunks, _outlines), do: {:error, {1, "this file has no #+SOURCE_RECORD"}}

  defp title(%{"TITLE" => %{value: t}}) when t != "", do: {:ok, t}
  defp title(_), do: {:error, {1, "this file has no #+TITLE"}}

  defp items(chunks, op) do
    results = Enum.map(chunks, &item(&1, op))
    {for({:ok, item} <- results, do: item), errors(results)}
  end

  defp item(%{heading: "* Remove " <> rest, at: at, lines: lines}, :revise) do
    [id | _] = String.split(rest, " ", parts: 2)

    text = Enum.find(lines, fn {l, _} -> String.trim(l) != "" end)

    cond do
      not RecordInFile.identifier?(id) -> {:error, {at + 1, "#{id} is no identifier"}}
      text == nil -> {:ok, {:remove, %{id: id, name: id, line: at + 1}}}
      true -> {:error, {elem(text, 1) + 1, "a removal has no text under it"}}
    end
  end

  defp item(%{heading: "* Retire " <> rest} = c, _op), do: unnamed(c, rest) || retirement(c, rest)

  defp item(%{heading: "* Move " <> rest} = c, _op), do: unnamed(c, rest) || move(c, rest)

  defp item(c, op) do
    with {:ok, r} <- RecordInFile.read_fault(c) do
      named = RecordInFile.name_fault(r.name)

      cond do
        op == :propose and not RecordInFile.handle?(r.name) -> {:error, {r.line, "a record of a proposal file is headed by a handle"}}
        named -> {:error, {r.line, named}}
        true -> {:ok, {:record, r}}
      end
    end
  end

  # IO-224: A proposal file
  # IO-231: A handle or an identifier in a file
  defp unnamed(%{at: at}, rest) do
    fault = rest |> String.split(" ", parts: 2) |> hd() |> RecordInFile.identifier_fault()
    if fault, do: {:error, {at + 1, fault}}
  end

  defp retirement(%{at: at, lines: lines}, rest) do
    [id | title] = String.split(rest, " ", parts: 2)

    reason =
      lines
      |> Enum.map(&elem(&1, 0))
      |> Enum.reverse()
      |> Enum.drop_while(&(String.trim(&1) == ""))
      |> Enum.reverse()

    if reason == [],
      do: {:error, {at + 1, "the retirement of #{id} gives no reason"}},
      else:
        {:ok,
         {:retire,
          %{
            id: id,
            name: id,
            title: List.first(title, ""),
            reason: Enum.join(reason, "\n") <> "\n",
            line: at + 1
          }}}
  end

  @moved ~w(BELONGS_TO CITES USES CALLS IMPORTS)

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  defp move(%{at: at, lines: lines}, rest) do
    [id | title] = String.split(rest, " ", parts: 2)

    lines
    |> Enum.drop_while(fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
    |> Enum.drop(1)
    |> Enum.take_while(fn {l, _} -> String.upcase(l) != ":END:" end)
    |> Enum.reduce_while({:ok, []}, fn {line, i}, {:ok, acc} ->
      with [_, name, value] <- Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line),
           rel = String.upcase(name),
           true <- rel in @moved || {:not_moved, rel},
           {:ok, moves} <- moved(value, id, rel),
           nil <- Enum.find_value(moves, &(RecordInFile.name_fault(&1["edge"]["to"]) || RecordInFile.name_fault(&1["successor"]))) do
        {:cont, {:ok, acc ++ Enum.map(moves, &Map.put(&1, :line, i + 1))}}
      else
        {:not_moved, rel} -> {:halt, {:error, {i + 1, "#{rel} is no edge a move moves"}}}
        fault when is_binary(fault) -> {:halt, {:error, {i + 1, fault}}}
        _ -> {:halt, {:error, {i + 1, "this line is no move of an edge"}}}
      end
    end)
    |> case do
      {:ok, []} ->
        {:error, {at + 1, "the move of #{id} gives no edge"}}

      {:ok, moves} ->
        {:ok,
         {:move, %{id: id, name: id, title: List.first(title, ""), line: at + 1, moves: moves}}}

      error ->
        error
    end
  end

  defp moved(value, record, rel) do
    value
    |> String.split("; ")
    |> Enum.reduce_while({:ok, []}, fn one, {:ok, acc} ->
      with [edge, to] <- String.split(one, " to ", parts: 2),
           {:ok, e} <- RecordInFile.citation(edge),
           {:ok, s} <- RecordInFile.citation(to),
           false <- Map.has_key?(s, "from") do
        move = %{
          "record" => record,
          "edge" => Map.put(e, "rel", rel),
          "successor" => s["to"],
          "sections" => Map.get(s, "sections", [])
        }

        {:cont, {:ok, acc ++ [move]}}
      else
        _ -> {:halt, :error}
      end
    end)
  end

  defp moves_to_fault(items, outlines, op) do
    headed = for r <- outlines, r["handle"], into: MapSet.new(), do: r["handle"]

    for {:move, m} <- items,
        mv <- m.moves,
        not MapSet.member?(headed, mv["successor"]),
        not (op == :revise and RecordInFile.identifier?(mv["successor"])),
        do: {mv.line, "#{mv["successor"]} heads no record of this file"}
  end

  # IO-224: A proposal file
  # BR-309 §6: A file or object not wholly in its form is refused whole
  def check_titles(titles, path, lookup) do
    Enum.reduce_while(titles, :ok, fn %{id: id, title: title, line: line}, :ok ->
      case lookup.(id) do
        {:ok, ^title} ->
          {:cont, :ok}

        {:ok, held} ->
          {:halt, {:error, "#{path}:#{line}: the records database holds #{id} as #{held}"}}

        :none ->
          {:halt, {:error, "#{path}:#{line}: the records database holds no #{id}"}}

        {:failed, _} = failed ->
          {:halt, failed}
      end
    end)
  end

  # BR-306: recs-db writes the identifiers the service drew into the file
  def write_pairs(path, proposal, ids) do
    with {:ok, contents} <- File.read(path),
         lines = String.split(contents, "\n"),
         {:ok, spans} <- RecsDb.RecordText.block_spans(lines),
         {out, _} =
           Enum.flat_map_reduce(
             Enum.with_index(lines),
             %{titled: proposal == nil, record: nil},
             &pair_line(&1, &2, proposal, ids, spans)
           ),
         written = Enum.join(out, "\n"),
         true <- written != contents,
         :ok <- writable(path),
         {:ok, %{mode: mode}} <- File.stat(path),
         :ok <- replace(path, written, Bitwise.band(mode, 0o7777)) do
      :ok
    else
      # BR-306: recs-db writes the identifiers the service drew into the file
      # UI-92 §2: The reply recs-db gives when a proposal is revised
      false -> :ok
      {:error, reason} -> {:error, "cannot write #{path}: #{:file.format_error(reason)}"}
      {:unclosed, _} -> {:error, "cannot write #{path}: a block has no end line"}
    end
  end

  # IO-220: A review file
  # BR-218: recs-db writes a review file whole, at the path asked for
  def write_review(path, p, place \\ nil) do
    head = "#+TITLE: #{p["id"]}: #{p["title"]}\n#+STATUS: #{p["status"] || "open"}\n"

    entries =
      for r <- p["records"],
          not removed?(r, p),
          do: "* #{r["id"]} #{r["title"]}\n" <> ends(RecsDb.RecordText.fill(r["text"], r["cites"] || [], place))

    retired = for r <- p["retires"], do: "* Retire #{r["id"]} #{r["title"]}\n" <> ends(r["reason"])

    case replace(path, Enum.join([head | entries ++ retired ++ moved(p["moves"] || [])], "\n")) do
      :ok -> :ok
      {:error, reason} -> {:error, "cannot write #{path}: #{:file.format_error(reason)}"}
    end
  end

  # BR-303: A record a revision removes from its proposal is abandoned
  # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
  defp removed?(record, proposal) do
    case List.last(record["history"] || []) do
      %{"status" => "Abandoned", "at" => at} -> at not in Enum.map(proposal["history"], & &1["at"])
      _ -> false
    end
  end

  defp moved(moves) do
    moves
    |> Enum.group_by(& &1["record"])
    |> Enum.sort_by(fn {id, _} -> identifier_order(id) end)
    |> Enum.map(fn {id, [first | _] = ms} ->
      "* Move #{id} #{first["title"]}\n" <>
        Enum.map_join(ms, "", fn m ->
          from = if m["from"], do: " from #{m["from"]}", else: ""

          "- #{m["rel"]} #{m["to"]}#{sections(m["edge_sections"])}#{from} to #{m["successor"]}#{sections(m["sections"])}\n"
        end)
    end)
  end

  defp sections(s) when s in [nil, []], do: ""
  defp sections(s), do: " " <> Enum.map_join(s, ", ", &("§" <> &1))

  # DD-63: Identifier
  @places ~w(BC UL UC BR UI SG IO DD ADR PERF) |> Enum.with_index() |> Map.new()

  # DD-63: Identifier
  defp identifier_order(id) do
    [prefix, number] = String.split(id, "-", parts: 2)
    {Map.get(@places, prefix, map_size(@places)), prefix, String.to_integer(number)}
  end

  defp ends(""), do: ""
  defp ends(text), do: if(String.ends_with?(text, "\n"), do: text, else: text <> "\n")

  # BR-306 §5: recs-db writes the identifiers the service drew into the file
  # UI-123 §1: The reply recs-db gives when a proposal is made
  # UI-92 §2: The reply recs-db gives when a proposal is revised
  # docs/knowledge-base/a-read-only-file-in-a-folder-one-can-write-into-is-replaced-by-a-rename-and-refuses-only-an-open-to-write-into-it.org: A read-only file in a folder one can write into is replaced by a rename, and refuses only an open to write into it
  defp writable(path) do
    with {:ok, file} <- File.open(path, [:append]), do: File.close(file)
  end

  # BR-306: recs-db writes the identifiers the service drew into the file
  defp replace(path, contents, mode \\ nil) do
    temporary = "#{path}.#{System.unique_integer([:positive])}.tmp"

    with :ok <- File.touch(temporary),
         :ok <- give_mode(temporary, mode && 0o600),
         :ok <- File.write(temporary, contents),
         :ok <- give_mode(temporary, mode),
         :ok <- File.rename(temporary, path) do
      :ok
    else
      {:error, _} = error ->
        File.rm(temporary)
        error
    end
  end

  defp give_mode(_path, nil), do: :ok
  defp give_mode(path, mode), do: File.chmod(path, mode)

  defp pair_line({line, i}, st, proposal, ids, spans) do
    block = RecsDb.RecordText.in_block?(spans, i)

    cond do
      block ->
        {[line], st}

      not st.titled and line =~ ~r/^#\+source_record:/i ->
        {[line, "#+PROPOSAL: #{proposal}"], %{st | titled: true}}

      String.starts_with?(line, "* ") ->
        {[line], %{st | record: line |> String.split(" ") |> Enum.at(1)}}

      String.upcase(line) == ":END:" and Map.has_key?(ids, st.record) ->
        {[":IDENTIFIER: #{ids[st.record]}", line], %{st | record: nil}}

      String.upcase(line) == ":END:" ->
        {[line], %{st | record: nil}}

      true ->
        {[line], st}
    end
  end

  defp read_of(base, items) do
    %{
      payload:
        Map.merge(base, %{
          "records" => for({:record, r} <- items, do: RecordInFile.payload(r)),
          "retires" => for({:retire, r} <- items, do: %{"id" => r.id, "reason" => r.reason}),
          "moves" => for({:move, m} <- items, mv <- m.moves, do: Map.delete(mv, :line))
        }),
      titles:
        for(
          {kind, r} <- items,
          kind in [:retire, :move],
          do: %{id: r.id, title: r.title, line: r.line}
        ),
      headings: Map.new(for({kind, r} <- items, kind in [:record, :retire], do: {r.name, r.line})),
      handle_titles: Map.new(for({:record, r} <- items, String.starts_with?(r.name, "?"), do: {r.name, r["title"]}))
    }
  end
end
