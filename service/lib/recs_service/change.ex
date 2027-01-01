defmodule RecsService.Change do
  alias RecsService.Attachments

  # DD-54: Category
  @kinds ~w(UC BR DD IO UI PERF SG UL ADR BC)
  # IO-230: A proposal as sent to the service
  @section_kinds ~w(Step Extension Variation Interest Example Violation Section)
  @rels ~w(CITES USES CALLS IMPORTS BELONGS_TO)
  @identifier ~r/^[A-Z]{1,4}-\d+$/
  @identifier_form "an identifier is a category's prefix in capitals, - and its number"
  @handle ~r/^\?[a-z0-9-]+$/

  def kinds, do: @kinds
  def section_kinds, do: @section_kinds
  def rels, do: @rels

  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  # IO-191: A revision as sent to the service
  # IO-192: An agreement or an abandonment as sent to the service
  def parse_op(%{"op" => "propose"} = op), do: proposal_op(op, :propose)
  def parse_op(%{"op" => "revise"} = op), do: proposal_op(op, :revise)
  def parse_op(%{"op" => "agree"} = op), do: close_op(op, :agree)
  def parse_op(%{"op" => "abandon"} = op), do: close_op(op, :abandon)

  def parse_op(op) when is_map(op),
    do: {:malformed, [%{at: "change.op", problem: "a record change is propose, revise, agree or abandon"}]}

  def parse_op(_), do: {:malformed, [%{at: "change", problem: "a record change is an object"}]}

  defp close_op(op, tag) do
    case op["proposal"] do
      p when is_binary(p) and p != "" -> {:ok, %{op: tag, proposal: p}}
      _ -> {:malformed, [%{at: "change.proposal", problem: "the proposal is named by its identifier"}]}
    end
  end

  defp proposal_op(op, tag) do
    title = op["title"]

    # BR-211: A proposal has a title
    title_errors =
      cond do
        tag == :revise and is_nil(title) -> []
        is_binary(title) and String.trim(title) != "" -> []
        true -> [%{at: "change.title", problem: "a proposal has a title"}]
      end

    proposal_errors =
      case {tag, op["proposal"]} do
        {:propose, nil} -> []
        {:revise, p} when is_binary(p) and p != "" -> []
        {:propose, _} -> [%{at: "change.proposal", problem: "a new proposal has no identifier yet"}]
        {:revise, _} -> [%{at: "change.proposal", problem: "the proposal is named by its identifier"}]
      end

    {records, record_errors} = listed(op, "records", &proposed_record(&1, &2, tag))
    {retires, retire_errors} = listed(op, "retires", &retirement/2)
    {remove, remove_errors} = listed(op, "remove", &removal(&1, &2, tag))
    {moves, move_errors} = listed_with_places(op, "moves", &move/2)
    move_errors = move_errors ++ move_pairing_errors(moves, records, op["records"], tag)
    moves = Enum.map(moves, &elem(&1, 1))

    empty =
      if tag == :propose and records == [] and retires == [] and record_errors == [] and retire_errors == [],
        do: [%{at: "change", problem: "a proposal proposes or retires at least one record"}],
        else: []

    source_errors = if tag == :propose, do: source_errors(op["source"], records, retires, record_errors ++ retire_errors == []), else: []

    member_errors = if tag == :propose, do: unread_members(op), else: []
    twice_errors = if tag == :revise, do: named_twice(op), else: []

    case title_errors ++ proposal_errors ++ source_errors ++ record_errors ++ retire_errors ++ remove_errors ++ move_errors ++ empty ++
           member_errors ++ unheaded_handles(op) ++ twice_errors do
      [] ->
        {:ok,
         %{
           op: tag,
           proposal: op["proposal"],
           title: title,
           source: op["source"],
           records: records,
           retires: retires,
           remove: remove,
           moves: moves
         }}

      errors ->
        {:malformed, errors}
    end
  end

  @members %{
    change: ~w(op title source records retires moves dry_run),
    record: ~w(handle kind title text fields sections cites supersedes attachments),
    section: ~w(kind key text stakeholder),
    cite: ~w(to rel sections from),
    retirement: ~w(id reason),
    move: ~w(record edge successor sections),
    edge: ~w(to rel sections from)
  }

  # BR-309 §7: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  defp unread_members(op) do
    unread(op, :change, "change") ++
      each(op["records"], "change.records", fn r, at ->
        unread(r, :record, at) ++
          each(r["sections"], "#{at}.sections", &unread(&1, :section, &2)) ++
          each(r["cites"], "#{at}.cites", &unread(&1, :cite, &2))
      end) ++
      each(op["retires"], "change.retires", &unread(&1, :retirement, &2)) ++
      each(op["moves"], "change.moves", fn m, at ->
        unread(m, :move, at) ++ if(is_map(m["edge"]), do: unread(m["edge"], :edge, "#{at}.edge"), else: [])
      end)
  end

  defp unread(map, kind, at),
    do: for(key <- Map.keys(map), key not in @members[kind], do: %{at: "#{at}.#{key}", problem: "no member the service reads"})

  defp each(items, at, fun) when is_list(items),
    do: for({item, i} <- Enum.with_index(items), is_map(item), error <- fun.(item, "#{at}[#{i}]"), do: error)

  defp each(_, _at, _fun), do: []

  # IO-203: A revision file
  # IO-191: A revision as sent to the service
  # BR-309: A file or object not wholly in its form is refused whole
  defp named_twice(op) do
    named =
      each(op["records"], "change.records", &[{&1["id"], &2}]) ++
        each(op["retires"], "change.retires", &[{&1["id"], &2}]) ++
        Enum.uniq_by(each(op["moves"], "change.moves", &[{&1["record"], &2}]), &elem(&1, 0)) ++
        if(is_list(op["remove"]), do: for({id, i} <- Enum.with_index(op["remove"]), do: {id, "change.remove[#{i}]"}), else: [])

    named = Enum.filter(named, fn {id, _at} -> is_binary(id) end)
    for {_id, at} <- named -- Enum.uniq_by(named, &elem(&1, 0)), do: %{at: at, problem: "a revision names a record once"}
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v5: Proposal
  defp unheaded_handles(op) do
    records = if is_list(op["records"]), do: Enum.filter(op["records"], &is_map/1), else: []
    headed = for r <- records, do: r["handle"]

    each(op["records"], "change.records", fn r, at ->
      each(r["cites"], "#{at}.cites", fn c, cat ->
        to = c["to"]

        if is_binary(to) and to =~ @handle and to not in headed,
          do: [%{at: "#{cat}.to", problem: "each handle an edge names is the handle of one of the proposal's records"}],
          else: []
      end)
    end)
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v8: Proposal
  defp source_errors(source, records, retires, listed?) do
    cond do
      not (is_binary(source) and source != "") ->
        [%{at: "change.source", problem: "a proposal has a source record"}]

      not listed? or source in Enum.map(records, & &1["handle"]) or source in Enum.map(retires, & &1["id"]) ->
        []

      true ->
        [%{at: "change.source", problem: "the source record is one of the proposal's records, by its handle, or a record it retires, by its identifier"}]
    end
  end

  defp listed(op, key, fun) do
    {places, errors} = listed_with_places(op, key, fun)
    {Enum.map(places, &elem(&1, 1)), errors}
  end

  defp listed_with_places(op, key, fun) do
    case Map.get(op, key, []) do
      items when is_list(items) ->
        items
        |> Enum.with_index()
        |> Enum.reduce({[], []}, fn {item, i}, {vs, es} ->
          case fun.(item, "change.#{key}[#{i}]") do
            {:ok, v} -> {vs ++ [{i, v}], es}
            {:error, e} -> {vs, es ++ e}
          end
        end)

      _ ->
        {[], [%{at: "change.#{key}", problem: "#{key} are a list"}]}
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  defp retirement(%{"id" => id, "reason" => reason} = retirement, at)
       when is_binary(id) and id != "" and is_binary(reason) and reason != "" do
    case need_identifier([], retirement, "id", at) do
      [] -> {:ok, %{"id" => id, "reason" => reason}}
      errors -> {:error, errors}
    end
  end

  defp retirement(_, at),
    do: {:error, [%{at: at, problem: "a retirement names a record and gives its reason"}]}

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-58 §v1, §v2: Edge move
  defp move(move, at) when is_map(move) do
    edge = move["edge"]

    errors =
      []
      |> need_identifier(move, "record", at)
      |> need_successor(move, at)
      |> check_move_sections(move, at)
      |> check_move_edge(edge, at)
      |> Enum.reverse()

    case errors do
      [] ->
        {:ok,
         %{
           "record" => move["record"],
           "edge" => %{
             "to" => edge["to"],
             "rel" => Map.get(edge, "rel", "CITES"),
             "sections" => Map.get(edge, "sections", []),
             "from" => edge["from"]
           },
           "successor" => move["successor"],
           "sections" => Map.get(move, "sections", [])
         }}

      errors ->
        {:error, errors}
    end
  end

  defp move(_, at), do: {:error, [%{at: at, problem: "a move of an edge is an object"}]}

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  defp need_identifier(errors, map, key, at) do
    case map[key] do
      id when is_binary(id) ->
        if id =~ @identifier,
          do: errors,
          else: [%{at: "#{at}.#{key}", problem: @identifier_form} | errors]

      _ ->
        [%{at: "#{at}.#{key}", problem: "an identifier is a non-empty string"} | errors]
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203: A revision file
  defp need_successor(errors, move, at) do
    case move["successor"] do
      s when is_binary(s) ->
        if s =~ @handle or s =~ @identifier,
          do: errors,
          else: [%{at: "#{at}.successor", problem: "the successor is a handle or an identifier"} | errors]

      _ ->
        [%{at: "#{at}.successor", problem: "the successor is a handle or an identifier"} | errors]
    end
  end

  defp check_move_sections(errors, move, at) do
    case Map.get(move, "sections", []) do
      s when is_list(s) ->
        if Enum.all?(s, &(is_binary(&1) and &1 != "")),
          do: errors,
          else: [%{at: "#{at}.sections", problem: "sections are non-empty strings"} | errors]

      _ ->
        [%{at: "#{at}.sections", problem: "sections are a list"} | errors]
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  defp check_move_edge(errors, edge, at) when is_map(edge) do
    eat = "#{at}.edge"
    rel = Map.get(edge, "rel", "CITES")
    sections = Map.get(edge, "sections", [])

    errors
    |> need_identifier(edge, "to", eat)
    |> then(fn acc ->
      if rel in @rels,
        do: acc,
        else: [%{at: "#{eat}.rel", problem: "one of " <> Enum.join(@rels, ", ")} | acc]
    end)
    |> then(fn acc ->
      if is_list(sections) and Enum.all?(sections, &(is_binary(&1) and &1 != "")),
        do: acc,
        else: [%{at: "#{eat}.sections", problem: "sections are a list of non-empty strings"} | acc]
    end)
    |> then(fn acc ->
      case Map.get(edge, "from") do
        nil -> acc
        f when is_binary(f) and f != "" -> acc
        _ -> [%{at: "#{eat}.from", problem: "from is the key of a section of the record the edge goes from"} | acc]
      end
    end)
    |> then(fn acc ->
      if rel == "BELONGS_TO" and (sections not in [[], nil] or Map.get(edge, "from") != nil),
        do: [%{at: eat, problem: "a BELONGS_TO edge has no sections and no from"} | acc],
        else: acc
    end)
  end

  defp check_move_edge(errors, _, at), do: [%{at: "#{at}.edge", problem: "an edge is an object"} | errors]

  # BR-316 §9: A file or object is read in any case or order only where this rule says
  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v6, §v7: Proposal
  defp move_pairing_errors(moves, records, raw_records, tag) do
    dropped = dropped_handles(records, raw_records)

    moves
    |> Enum.reduce({[], MapSet.new()}, fn {i, m}, {errors, seen} ->
      at = "change.moves[#{i}]"
      key = {m["record"], Map.update!(m["edge"], "sections", &Enum.sort/1)}

      cond do
        MapSet.member?(seen, key) ->
          {errors ++ [%{at: at, problem: "no edge is moved twice"}], seen}

        successor_error?(m, records, tag) and not (tag == :propose and m["successor"] in dropped) ->
          {errors ++ [%{at: "#{at}.successor", problem: successor_problem(tag)}], MapSet.put(seen, key)}

        true ->
          {errors, MapSet.put(seen, key)}
      end
    end)
    |> elem(0)
  end

  defp dropped_handles(records, raw) when is_list(raw) do
    kept = Enum.map(records, & &1["handle"])

    for r <- raw, is_map(r), is_binary(r["handle"]), r["handle"] not in kept, do: r["handle"]
  end

  defp dropped_handles(_, _), do: []

  defp successor_error?(m, records, :propose) do
    not Enum.any?(records, fn r ->
      r["handle"] == m["successor"] and m["edge"]["to"] in r["supersedes"]
    end)
  end

  defp successor_error?(_m, _records, :revise), do: false

  defp successor_problem(:propose),
    do: "the successor is the handle of a record of the proposal that supersedes the record the edge names"

  defp successor_problem(:revise), do: "the successor is an identifier, or the handle of a record the revision adds"

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-191: A revision as sent to the service
  defp removal(id, at, :revise) when is_binary(id) and id != "",
    do: if(id =~ @identifier, do: {:ok, id}, else: {:error, [%{at: at, problem: @identifier_form}]})

  defp removal(_, at, :revise), do: {:error, [%{at: at, problem: "an identifier is a non-empty string"}]}
  defp removal(_, at, :propose), do: {:error, [%{at: at, problem: "a new proposal removes nothing"}]}

  defp proposed_record(record, at, tag) when is_map(record) do
    name_errors =
      case {tag, record["handle"], record["id"]} do
        {_, h, nil} when is_binary(h) and h != "" ->
          if h =~ ~r/^\?[a-z0-9-]+$/,
            do: [],
            else: [%{at: "#{at}.handle", problem: "a handle is a ? and lowercase letters, digits and hyphens"}]

        {:revise, nil, id} when is_binary(id) and id != "" ->
          need_identifier([], record, "id", at)

        {:propose, _, _} ->
          [%{at: "#{at}.handle", problem: "a new record is named by a handle"}]

        {:revise, _, _} ->
          [%{at: at, problem: "a record is named by its identifier, or by a handle if it is new"}]
      end

    with [] <- name_errors ++ body_errors(record, at),
         [] <- held_twice(record, at) do
      {:ok, normalize(record) |> Map.put("handle", record["handle"])}
    else
      errors -> {:error, errors}
    end
  end

  defp proposed_record(_, at, _), do: {:error, [%{at: at, problem: "a record is an object"}]}

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-68 §v4: Proposed record
  # BR-316 §8: A file or object is read in any case or order only where this rule says
  defp held_twice(record, at) do
    held =
      for {cite, i} <- Enum.with_index(Map.get(record, "cites", [])) do
        edge = normalize_cite(cite, nil)
        {Map.update!(edge, "sections", &Enum.sort/1), "#{at}.cites[#{i}]"}
      end

    superseded = for {id, i} <- Enum.with_index(Map.get(record, "supersedes", [])), do: {id, "#{at}.supersedes[#{i}]"}
    edges = held ++ superseded
    for {_edge, twice_at} <- edges -- Enum.uniq_by(edges, &elem(&1, 0)), do: %{at: twice_at, problem: "no edge is held twice"}
  end

  defp body_errors(record, at) do
    []
    |> need_string(record, "title", at)
    |> need_string(record, "text", at)
    |> need_member(record, "kind", @kinds, at)
    |> check_fields(record, at)
    |> check_sections(record, at)
    |> check_cites(record, at)
    |> check_supersedes(record, at)
    |> check_attachments(record, at)
    |> Enum.reverse()
  end

  defp normalize(record) do
    sent = for {path, base64} <- Map.get(record, "attachments", %{}), do: {path, Base.decode64!(base64)}
    names = Map.new(sent, fn {path, bytes} -> {path, Attachments.name(path, bytes)} end)
    kept = &Attachments.write_kept(&1, names)

    %{
      "id" => record["id"],
      "kind" => record["kind"],
      "title" => record["title"],
      "text" => kept.(record["text"]),
      "attachments" => Map.new(sent, fn {path, bytes} -> {names[path], bytes} end),
      "fields" => Map.new(Map.get(record, "fields", %{}), fn {name, value} -> {name, kept.(value)} end),
      "sections" => record |> Map.get("sections", []) |> Enum.with_index(&normalize_section/2) |> Enum.map(&Map.update!(&1, "text", kept)),
      "cites" => Enum.map(Map.get(record, "cites", []), &normalize_cite(&1, record["id"])),
      "supersedes" => Map.get(record, "supersedes", [])
    }
  end

  defp normalize_section(section, i) do
    %{
      "kind" => section["kind"],
      "key" => section["key"],
      "text" => Map.get(section, "text", ""),
      "order" => Map.get(section, "order", i),
      "stakeholder" => section["stakeholder"]
    }
  end

  defp normalize_cite(cite, from) do
    %{
      "from" => from,
      "to" => cite["to"],
      "section" => cite["from"],
      "rel" => Map.get(cite, "rel", "CITES"),
      "sections" => Map.get(cite, "sections", [])
    }
  end

  defp need_string(errors, map, key, at) do
    case map[key] do
      value when is_binary(value) and value != "" -> errors
      _ -> [%{at: "#{at}.#{key}", problem: "a non-empty string is needed"} | errors]
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  defp need_name(errors, map, key, at) do
    with ^errors <- need_string(errors, map, key, at) do
      if map[key] =~ @handle or map[key] =~ @identifier,
        do: errors,
        else: [%{at: "#{at}.#{key}", problem: "an edge names a record by its handle or its identifier"} | errors]
    end
  end

  defp need_member(errors, map, key, allowed, at) do
    if map[key] in allowed,
      do: errors,
      else: [%{at: "#{at}.#{key}", problem: "one of " <> Enum.join(allowed, ", ")} | errors]
  end

  defp check_fields(errors, record, at) do
    case Map.get(record, "fields", %{}) do
      fields when is_map(fields) ->
        Enum.reduce(fields, errors, fn {key, value}, acc ->
          cond do
            key in ~w(id kind title text recorded_at) ->
              [
                %{
                  at: "#{at}.fields.#{key}",
                  problem: "a field cannot take a record property's name"
                }
                | acc
              ]

            not String.match?(key, ~r/^[a-z][a-z0-9_]*$/) ->
              [
                %{
                  at: "#{at}.fields.#{key}",
                  problem: "a field name is lower case letters, digits and _"
                }
                | acc
              ]

            is_binary(value) or (is_list(value) and Enum.all?(value, &is_binary/1)) ->
              acc

            true ->
              [
                %{at: "#{at}.fields.#{key}", problem: "a field is a string or a list of strings"}
                | acc
              ]
          end
        end)

      _ ->
        [%{at: "#{at}.fields", problem: "fields are an object"} | errors]
    end
  end

  defp check_sections(errors, record, at) do
    case Map.get(record, "sections", []) do
      sections when is_list(sections) ->
        sections
        |> Enum.with_index()
        |> Enum.reduce(errors, fn
          {section, i}, acc when is_map(section) ->
            pat = "#{at}.sections[#{i}]"

            acc
            |> need_member(section, "kind", @section_kinds, pat)
            |> need_string(section, "key", pat)
            |> then(fn acc ->
              case {section["stakeholder"], section["kind"]} do
                {nil, "Interest"} ->
                  [
                    %{at: "#{pat}.stakeholder", problem: "an interest names its stakeholder"}
                    | acc
                  ]

                {nil, _} ->
                  acc

                {s, _} when is_binary(s) and s != "" ->
                  acc

                _ ->
                  [%{at: "#{pat}.stakeholder", problem: "a non-empty string is needed"} | acc]
              end
            end)

          {_, i}, acc ->
            [%{at: "#{at}.sections[#{i}]", problem: "a section is an object"} | acc]
        end)

      _ ->
        [%{at: "#{at}.sections", problem: "sections are a list"} | errors]
    end
  end

  defp check_cites(errors, record, at) do
    case Map.get(record, "cites", []) do
      cites when is_list(cites) ->
        cites
        |> Enum.with_index()
        |> Enum.reduce(errors, fn
          {cite, i}, acc when is_map(cite) ->
            cat = "#{at}.cites[#{i}]"
            acc = need_name(acc, cite, "to", cat)

            acc =
              if Map.get(cite, "rel", "CITES") in @rels,
                do: acc,
                else: [%{at: "#{cat}.rel", problem: "one of " <> Enum.join(@rels, ", ")} | acc]

            acc =
              case Map.get(cite, "sections", []) do
                s when is_list(s) ->
                  if Enum.all?(s, &(is_binary(&1) and &1 != "")),
                    do: acc,
                    else: [
                      %{at: "#{cat}.sections", problem: "sections are non-empty strings"} | acc
                    ]

                _ ->
                  [%{at: "#{cat}.sections", problem: "sections are a list"} | acc]
              end

            case Map.get(cite, "from") do
              nil ->
                acc

              f when is_binary(f) and f != "" ->
                acc

              _ ->
                [
                  %{at: "#{cat}.from", problem: "from is the key of a section of the citing record"}
                  | acc
                ]
            end

          {_, i}, acc ->
            [%{at: "#{at}.cites[#{i}]", problem: "a citation is an object"} | acc]
        end)

      _ ->
        [%{at: "#{at}.cites", problem: "cites are a list"} | errors]
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230: A proposal as sent to the service
  defp check_supersedes(errors, record, at) do
    case Map.get(record, "supersedes", []) do
      s when is_list(s) ->
        out_of_form = for {id, i} <- Enum.with_index(s), is_binary(id), not (id =~ @identifier), do: %{at: "#{at}.supersedes[#{i}]", problem: @identifier_form}

        if Enum.all?(s, &(is_binary(&1) and &1 != "")),
          do: Enum.reverse(out_of_form) ++ errors,
          else: [%{at: "#{at}.supersedes", problem: "identifiers are non-empty strings"} | errors]

      _ ->
        [%{at: "#{at}.supersedes", problem: "supersedes is a list of identifiers"} | errors]
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230 §attachments: A proposal as sent to the service
  defp check_attachments(errors, record, at) do
    case Map.get(record, "attachments", %{}) do
      attachments when is_map(attachments) ->
        given = if is_binary(record["text"]), do: Attachments.sent(record["text"]), else: []

        for {path, bytes} <- attachments, reduce: errors do
          errors ->
            cond do
              not (is_binary(bytes) and match?({:ok, _}, Base.decode64(bytes))) ->
                [%{at: "#{at}.attachments.#{path}", problem: "the bytes of an attachment are in base64"} | errors]

              path not in given ->
                [%{at: "#{at}.attachments.#{path}", problem: "the record's text gives no attachment by this path"} | errors]

              true ->
                errors
            end
        end

      _ ->
        [%{at: "#{at}.attachments", problem: "attachments are an object of each one's bytes by its path"} | errors]
    end
  end
end
