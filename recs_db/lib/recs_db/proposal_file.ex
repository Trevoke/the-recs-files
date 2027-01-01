defmodule RecsDb.ProposalFile do
  alias RecsDb.RecordInFile

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  def read(path) do
    with {:ok, lines} <- lines(path) do
      {preamble, chunks} = RecordInFile.split(lines)
      {kept, keyword_faults} = keywords(preamble, ~w(TITLE SOURCE_RECORD PROPOSAL))
      {items, item_faults} = items(chunks, :propose)
      outlines = outlines(chunks, :propose)
      sent = sent(outlines, path)

      faults =
        RecordInFile.unended(lines) ++
          keyword_faults ++
          errors([title(kept), source_record(kept, chunks, outlines)]) ++
          faults(chunks, outlines, item_faults, sent, :propose)

      with :ok <- first_refused(faults, path) do
        %{"TITLE" => %{value: title}, "SOURCE_RECORD" => %{value: source}} = kept
        {:ok, read_of(%{"op" => "propose", "title" => title, "source" => source}, with_attachments(items, sent))}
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
      outlines = outlines(chunks, :revise)
      sent = sent(outlines, path)

      faults =
        RecordInFile.unended(lines) ++
          keyword_faults ++
          errors([revises(kept), new_title(kept)]) ++
          faults(chunks, outlines, item_faults, sent, :revise) ++ named_twice(chunks) ++ revises_nothing(preamble, chunks)

      with :ok <- first_refused(faults, path) do
        {:ok, %{value: revises}} = revises(kept)

        base =
          case kept["TITLE"] do
            %{value: t} -> %{"op" => "revise", "proposal" => revises, "title" => t}
            nil -> %{"op" => "revise", "proposal" => revises}
          end

        read = read_of(base, with_attachments(items, sent))
        {:ok, put_in(read, [:payload, "remove"], for({:remove, r} <- items, do: r.id))}
      end
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  defp first_refused(faults, path) do
    case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
      nil -> :ok
      {line, message} -> {:error, RecordInFile.refusal(path, line, message)}
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  defp faults(chunks, outlines, item_faults, sent, op) do
    item_faults ++
      misnamed(outlines, op) ++
      unread(sent) ++
      added_with_identifier(outlines) ++
      List.wrap(RecordInFile.handle_fault(outlines)) ++
      List.wrap(RecordInFile.edge_given_twice(outlines)) ++ outside_edges(chunks) ++ moves_to_fault(chunks, outlines, op) ++ unended_moves(chunks)
  end

  # IO-224: A proposal file
  # IO-231: A handle or an identifier in a file
  defp misnamed(outlines, :propose),
    do: for(r <- outlines, not RecordInFile.handle?(r.name), do: {r.line, "a record of a proposal file is headed by a handle"})

  defp misnamed(outlines, :revise), do: for(r <- outlines, fault = RecordInFile.name_fault(r.name), do: {r.line, fault})

  # IO-218 §sent, §path: An attachment in a record's text
  defp sent(outlines, path) do
    for r <- outlines, {given, line} <- RecordInFile.sent(r),
        do: %{record: r.line, given: given, line: line, read: File.read(Path.expand(given, Path.dirname(path)))}
  end

  # IO-218 §path: An attachment in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  defp unread(sent),
    do: for(%{read: {:error, why}} = s <- sent, do: {s.line, "#{s.given} is no file recs-db can read: #{:file.format_error(why)}"})

  # IO-230 §attachments: A proposal as sent to the service
  defp with_attachments(items, sent) do
    bytes = for %{read: {:ok, bytes}} = s <- sent, do: {s.record, s.given, Base.encode64(bytes)}

    Enum.map(items, fn
      {:record, r} ->
        attachments = for {line, given, base64} <- bytes, line == r.line, into: %{}, do: {given, base64}
        {:record, if(attachments == %{}, do: r, else: Map.put(r, "attachments", attachments))}

      item ->
        item
    end)
  end

  defp outlines(chunks, op),
    do: for(c <- chunks, not retirement?(c), not move?(c), op == :propose or not removal?(c), do: RecordInFile.outline(c))

  defp revises(%{"REVISES" => %{value: p, line: line} = kept}) when p != "" do
    if RecordInFile.identifier?(p),
      do: {:ok, kept},
      else: {:error, {line, "#{p} is no identifier"}}
  end

  defp revises(_), do: {:error, {1, "this file has no #+REVISES"}}

  # IO-203: A revision file
  # IO-224 §title: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  defp new_title(%{"TITLE" => %{value: "", line: line}}), do: {:error, {line, "this file has no #+TITLE"}}
  defp new_title(_), do: :ok

  # IO-203: A revision file
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  defp revises_nothing(preamble, []),
    do: for({_, i} <- Enum.take(Enum.reject(preamble, fn {l, _} -> String.trim(l) == "" end), -1), do: {i + 1, "this revision changes no record"})

  defp revises_nothing(_preamble, _chunks), do: []

  defp named_twice(chunks) do
    chunks
    |> Enum.map(fn c -> {c.heading |> String.replace(~r/^\* ((Retire|Move|Remove) )?/, "") |> String.split(" ") |> hd(), c.at + 1} end)
    |> Enum.reject(fn {name, _} -> RecordInFile.handle?(name) end)
    |> Enum.reduce({MapSet.new(), []}, fn {id, line}, {seen, faults} ->
      if MapSet.member?(seen, id),
        do: {seen, faults ++ [{line, "#{id} is named twice in this file"}]},
        else: {MapSet.put(seen, id), faults}
    end)
    |> elem(1)
  end

  # BR-310 §2, §4: recs-db does not send a file twice
  defp added_with_identifier(outlines),
    do: for(%{"handle" => name} = r <- outlines, %{name: "IDENTIFIER", line: line} <- r.edges, do: {line, "#{name} carries an identifier already"})

  defp errors(results), do: for({:error, fault} <- results, do: fault)

  defp retirement?(%{heading: "* Retire " <> _}), do: true
  defp retirement?(_), do: false

  defp move?(%{heading: "* Move " <> _}), do: true
  defp move?(_), do: false

  defp removal?(%{heading: "* Remove " <> _}), do: true
  defp removal?(_), do: false

  # UI-188: The reply recs-db gives when it refuses a file
  defp lines(path) do
    case File.read(path) do
      {:ok, contents} -> {:ok, contents |> String.split("\n") |> without_last_end()}
      {:error, reason} -> {:cannot_read, "cannot read #{path}: #{:file.format_error(reason)}"}
    end
  end

  defp without_last_end(parts), do: if(List.last(parts) == "", do: Enum.drop(parts, -1), else: parts)

  defp keywords(preamble, allowed) do
    Enum.reduce(preamble, {%{}, []}, fn {line, i}, {acc, faults} ->
      case Regex.run(~r/^#\+([A-Za-z_]+):\s?(.*)$/, line) do
        [_, name, value] ->
          name = String.upcase(name)

          value = String.trim(value)

          cond do
            name not in allowed -> {acc, faults ++ [{i + 1, "#{name} is no keyword this file reads"}]}
            # BR-310 §1: recs-db does not send a file twice
            name == "PROPOSAL" -> {acc, faults ++ [{i + 1, "this file was sent already, as #{value}; a change to #{value} goes in a revision file"}]}
            is_map_key(acc, name) ->
              kept = if acc[name].value == "" and value != "", do: Map.put(acc, name, %{value: value, line: i + 1}), else: acc
              {kept, faults ++ [{i + 1, "#{name} is written twice in this file"}]}
            true -> {Map.put(acc, name, %{value: value, line: i + 1}), faults}
          end

        nil ->
          if String.trim(line) == "",
            do: {acc, faults},
            else: {acc, faults ++ [{i + 1, "this line is no keyword"}]}
      end
    end)
  end

  defp source_record(%{"SOURCE_RECORD" => %{value: s, line: line}}, chunks, outlines) when s != "" do
    handles = for r <- outlines, r["handle"], do: r["handle"]
    retired = for %{heading: "* Retire " <> rest} <- chunks, do: hd(String.split(rest, " ", parts: 2))

    if s in handles or s in retired,
      do: :ok,
      else: {:error, {line, "#{s} is the handle of no record of this file, and the identifier of none it retires"}}
  end

  defp source_record(kept, _chunks, _outlines), do: {:error, {empty_at(kept, "SOURCE_RECORD"), "this file has no #+SOURCE_RECORD"}}

  defp title(%{"TITLE" => %{value: t}}) when t != "", do: {:ok, t}
  defp title(kept), do: {:error, {empty_at(kept, "TITLE"), "this file has no #+TITLE"}}

  # IO-224 §title, §source-record: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  defp empty_at(kept, name), do: if(is_map_key(kept, name), do: kept[name].line, else: 1)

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

  defp item(c, _op) do
    with {:ok, r} <- RecordInFile.read_fault(c), do: {:ok, {:record, r}}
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

    cond do
      reason == [] ->
        {:error, {at + 1, "the retirement of #{id} gives no reason"}}

      # IO-224 §retirement: A proposal file
      # BR-309: A file or object not wholly in its form is refused whole
      # UI-188: The reply recs-db gives when it refuses a file
      untitled?(title) ->
        {:error, {at + 1, "this retirement has no title"}}

      true ->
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
  end

  defp untitled?(title), do: String.trim(List.first(title, "")) == ""

  @moved ~w(BELONGS_TO CITES USES CALLS IMPORTS)

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  defp move(%{at: at} = c, rest) do
    [id | title] = String.split(rest, " ", parts: 2)
    read = move_lines(c, id)
    moves = for {:ok, moves} <- read, mv <- moves, do: mv

    case {errors(read), untitled?(title)} do
      {[], _} when moves == [] -> {:error, {at + 1, "the move of #{id} gives no edge"}}
      # IO-224 §move: A proposal file
      # BR-309: A file or object not wholly in its form is refused whole
      # UI-188: The reply recs-db gives when it refuses a file
      {_, true} -> {:error, {at + 1, "this move has no title"}}
      {[first | _], _} -> {:error, first}
      {[], _} -> {:ok, {:move, %{id: id, name: id, title: List.first(title, ""), line: at + 1, moves: moves}}}
    end
  end

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  defp move_lines(c, id) do
    {_above, edges, _below} = move_parts(c)

    Enum.map(edges, fn {line, i} ->
      with [_, name, value] <- Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line),
           rel = String.upcase(name),
           true <- rel in @moved || {:not_moved, rel},
           {:ok, moves} <- moved(value, id, rel),
           nil <- Enum.find_value(moves, &(RecordInFile.name_fault(&1["edge"]["to"]) || RecordInFile.name_fault(&1["successor"]))) do
        {:ok, Enum.map(moves, &Map.put(&1, :line, i + 1))}
      else
        {:not_moved, rel} -> {:error, {i + 1, "#{rel} is no edge a move moves"}}
        fault when is_binary(fault) -> {:error, {i + 1, fault}}
        _ -> {:error, {i + 1, "this line is no move of an edge"}}
      end
    end)
  end

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  defp outside_edges(chunks) do
    Enum.flat_map(Enum.filter(chunks, &move?/1), fn c ->
      {above, _edges, below} = move_parts(c)

      for({_, i} <- above, do: {i + 1, "this line stands between the move's heading and its :PROPERTIES:"}) ++
        for({line, i} <- below, String.trim(line) != "", do: {i + 1, "a move has no text under its edges"})
    end)
  end

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  defp unended_moves(chunks),
    do: for(c <- chunks, move?(c), line = RecordInFile.unended_edges(c.lines), do: {line, "this move has no :END:"})

  # IO-224: A proposal file
  defp move_parts(%{lines: lines}) do
    {above, from} = Enum.split_while(lines, fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
    {edges, below} = from |> Enum.drop(1) |> Enum.split_while(fn {l, _} -> String.upcase(l) != ":END:" end)
    {above, RecordInFile.unended_trimmed(edges, below), Enum.drop(below, 1)}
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

  defp moves_to_fault(chunks, outlines, op) do
    headed = for r <- outlines, r["handle"], into: MapSet.new(), do: r["handle"]

    for %{heading: "* Move " <> id} = c <- chunks,
        {:ok, moves} <- move_lines(c, id),
        mv <- moves,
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
