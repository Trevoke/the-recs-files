defmodule RecsService.Migration do
  alias RecsService.{Ordering, Relate, Stamp}

  @dated ~r/\b[A-Z]+-\d{8}-[0-9a-z]{4}\b/

  @placed %{
    "UL-20261128-yyb8" => "Proposal context",
    "UL-20261128-h0vf" => "Record management",
    "UL-20261128-x9mt" => "Record management"
  }

  def placed, do: @placed

  def repoint(text, numbers) when is_binary(text),
    do: Regex.replace(@dated, text, fn old -> Map.get(numbers, old, old) end)

  def repoint(list, numbers) when is_list(list), do: Enum.map(list, &repoint(&1, numbers))
  def repoint(other, _numbers), do: other

  # ADR-114 §Decision: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says
  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # IO-72: A block is read whole, from its begin line to its end line
  # ADR-193 §Decision: Migrate the records once, in place
  @kinds ~w(UC BR DD IO UI PERF SG UL ADR BC F UW MSG)
  @id "(?:#{Enum.join(@kinds, "|")})-\\d{8}-[0-9a-z]{4}"
  @token "§[^\\s,:`\\]]+"
  @sections "(?:\\s+#{@token}(?:,\\s+#{@token})*)?"
  @bare "§[A-Za-z0-9]+(?:\\.[A-Za-z0-9]+)*"
  @bare_sections "(?:\\s+#{@bare}(?:,\\s+#{@bare})*)?"
  @citation Regex.compile!(
              "\\[\\[[^\\[\\]]*\\]\\[#{@id}#{@sections}(?::[^\\]]*)?\\]\\]" <>
                "|\\[\\[#{@id}#{@sections}\\]\\]" <>
                "|`#{@id}#{@sections}:\\s[^`]*`" <>
                "|`#{@id}#{@sections}`" <>
                "|\\b#{@id}\\b#{@bare_sections}",
              "u"
            )
  @named Regex.compile!("(#{@id})(#{@sections})", "u")

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  def cite_as_edges(text, edges, numbers) do
    blocks = RecsService.EdgeMoves.blocks(text)

    places =
      @citation
      |> Regex.scan(text, return: :index)
      |> Enum.map(fn [{at, len}] -> {at, len} end)
      |> Enum.reject(fn {at, len} -> Enum.any?(blocks, fn {a, b} -> at >= a and at < b end) or existing_edge?(binary_part(text, at, len)) end)

    {pieces, rewritten, left, cursor} =
      Enum.reduce(places, {[], 0, [], 0}, fn {at, len}, {pieces, rewritten, left, cursor} ->
        place = binary_part(text, at, len)
        [_, id, sections] = Regex.run(@named, place)
        kept = binary_part(text, cursor, at - cursor)

        if id in edges do
          {[edge(number(numbers, id), sections), kept | pieces], rewritten + 1, left, at + len}
        else
          offset = length(String.to_charlist(binary_part(text, 0, at)))
          {[place, kept | pieces], rewritten, [%{id: id, offset: offset} | left], at + len}
        end
      end)

    rest = binary_part(text, cursor, byte_size(text) - cursor)
    {IO.iodata_to_binary(Enum.reverse([rest | pieces])), rewritten, Enum.reverse(left)}
  end

  @existing Regex.compile!("^\\[\\[#{@id}(?:\\s|\\]\\])", "u")
  defp existing_edge?(place), do: Regex.match?(@existing, place)

  defp number(numbers, id) do
    case numbers do
      %{^id => n} -> n
      _ -> raise ArgumentError, "the plan's numbers hold no number for #{id}"
    end
  end

  defp edge(number, ""), do: "[[" <> number <> "]]"

  defp edge(number, sections) do
    kept = sections |> String.split(~r/,?\s+§/, trim: true) |> Enum.join(", §")
    "[[" <> number <> " §" <> kept <> "]]"
  end

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # DD-43 §v6, §v7: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves
  def plan(rows, grouping, titles, placed, edits \\ [], resolutions \\ [], moves \\ []) do
    numbers = numbers(rows.records)
    by_record = Enum.group_by(rows.statuses, & &1["id"])
    latest = Map.new(by_record, fn {id, ss} -> {id, List.last(Enum.sort_by(ss, &Stamp.nine(&1["at"])))["status"]} end)

    {groups, group_problems} = groups(rows.statuses, by_record)
    retirements = for s <- rows.statuses, s["status"] == "Retired", do: s

    entries =
      Enum.map(groups, fn {made, agreed, ids} -> %{made_at: made, agreed_at: agreed, records: ids |> Enum.sort_by(&Ordering.key/1) |> Enum.map(&numbers[&1]), retires: []} end) ++
        Enum.map(retirements, fn s -> %{made_at: Stamp.nine(s["at"]), agreed_at: Stamp.nine(s["at"]), records: [], retires: [%{"id" => numbers[s["id"]], "reason" => s["reason"]}]} end)

    proposals =
      entries
      |> Enum.sort_by(& &1.made_at)
      |> Enum.with_index(1)
      |> Enum.map(fn {e, n} -> Map.merge(e, %{id: "TRF-#{n}", title: titles[e.made_at], moves: []}) end)

    {proposals, move_problems} = hold_moves(proposals, moves, rows, numbers)

    title_problems = for p <- proposals, p.title in [nil, ""], do: %{problem: :no_title, at: p.made_at}

    {links, link_problems} = links(rows, grouping, Map.merge(@placed, placed), numbers, latest)

    sequences =
      rows.records
      |> Enum.frequencies_by(& &1["kind"])
      |> Map.put("TRF", length(proposals))

    edit_list = edit_list(edits, rows, numbers)

    case group_problems ++ title_problems ++ link_problems ++ edit_list.problems ++ move_problems do
      [] ->
        {:ok, %{numbers: numbers, proposals: proposals, links: links, sequences: sequences,
                edits: edit_list.edits, left_out: edit_list.left_out, retargeted: edit_list.retargeted,
                rows: rows, resolutions: resolutions}}

      problems ->
        {:stop, problems}
    end
  end

  defp hold_moves(proposals, moves, rows, numbers) do
    supersedes = MapSet.new(Map.get(rows, :supersedes, []), &{&1["new"], &1["old"]})

    {held, problems, _seen} =
      moves
      |> Enum.with_index()
      |> Enum.reduce({%{}, [], MapSet.new()}, fn {m, i}, {held, problems, seen} ->
        named = m["from"]["to"]
        successor = m["to"]["to"]
        key = {m["record"], m["rel"], m["section"], named, Enum.sort(m["from"]["sections"])}
        proposal = Enum.find(proposals, &(numbers[successor] in &1.records))

        problem =
          cond do
            Enum.any?([m["record"], named, successor], &(not Map.has_key?(numbers, &1))) -> :unknown_record
            proposal == nil -> :no_proposal
            not MapSet.member?(supersedes, {successor, named}) -> :does_not_supersede
            MapSet.member?(seen, key) -> :moved_twice
            true -> nil
          end

        if problem do
          {held, problems ++ [%{move: i, problem: problem}], seen}
        else
          move = %{
            "record" => numbers[m["record"]],
            "rel" => m["rel"],
            "from" => m["section"],
            "to" => numbers[named],
            "edge_sections" => m["from"]["sections"],
            "successor" => numbers[successor],
            "sections" => m["to"]["sections"]
          }

          {Map.update(held, proposal.id, [move], &(&1 ++ [move])), problems, MapSet.put(seen, key)}
        end
      end)

    {Enum.map(proposals, &Map.put(&1, :moves, Map.get(held, &1.id, []))), problems}
  end

  # ADR-111 §Decision, §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  def edit_list(edits, rows, numbers) do
    latest = rows.statuses |> Enum.group_by(& &1["id"]) |> Map.new(fn {id, ss} -> {id, List.last(Enum.sort_by(ss, &Stamp.nine(&1["at"])))["status"]} end)
    successors = Enum.group_by(Map.get(rows, :supersedes, []), & &1["old"], & &1["new"])

    edits
    |> Enum.with_index()
    |> Enum.flat_map(fn {e, i} -> edit(e, i, &standing(&1, successors, latest), numbers, latest) end)
    |> Enum.reduce(%{edits: [], left_out: [], retargeted: [], problems: []}, fn {key, x}, acc -> Map.update!(acc, key, &(&1 ++ [x])) end)
  end

  defp edit(e, i, standing, numbers, latest) do
    cond do
      not Map.has_key?(numbers, e["record"]) or (e["to"] != nil and not Map.has_key?(numbers, e["to"])) ->
        [problems: %{problem: :unknown_record, entry: i}]

      latest[e["record"]] != "Accepted" ->
        [left_out: %{entry: i, record: numbers[e["record"]], status: latest[e["record"]], successors: Enum.map(standing.(e["record"]), &numbers[&1])}]

      e["action"] == "add" and latest[e["to"]] != "Accepted" ->
        case standing.(e["to"]) do
          [to] -> [retargeted: %{entry: i, record: numbers[e["record"]], from: numbers[e["to"]], to: numbers[to]}, edits: renumber(%{e | "to" => to}, i, numbers)]
          many -> [problems: %{problem: :no_single_successor, entry: i, to: numbers[e["to"]], successors: Enum.map(many, &numbers[&1])}]
        end

      true ->
        [edits: renumber(e, i, numbers)]
    end
  end

  defp standing(id, successors, latest) do
    case latest[id] do
      "Accepted" -> [id]
      "Superseded" -> successors |> Map.get(id, []) |> Enum.flat_map(&standing(&1, successors, latest)) |> Enum.uniq()
      _ -> []
    end
  end

  defp renumber(e, i, numbers) do
    e
    |> Map.put("entry", i)
    |> Map.update!("record", &numbers[&1])
    |> Map.update("to", nil, &(&1 && numbers[&1]))
    |> Map.update("text", [], fn ts -> Enum.map(ts, &Map.take(&1, ["old", "new"])) end)
  end

  # ADR-111 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  defp numbers(records) do
    records
    |> Enum.group_by(& &1["kind"])
    |> Enum.flat_map(fn {kind, rs} ->
      rs |> Enum.map(& &1["id"]) |> Enum.sort_by(&Ordering.key/1) |> Enum.with_index(1) |> Enum.map(fn {old, n} -> {old, "#{kind}-#{n}"} end)
    end)
    |> Map.new()
  end

  defp groups(statuses, by_record) do
    statuses
    |> Enum.filter(&(&1["status"] == "Proposed"))
    |> Enum.group_by(&Stamp.nine(&1["at"]), & &1["id"])
    |> Enum.map(fn {made, ids} ->
      agreed = ids |> Enum.map(fn id -> Enum.find(by_record[id], &(&1["status"] == "Accepted")) end) |> Enum.map(&(&1 && Stamp.nine(&1["at"]))) |> Enum.uniq()

      case agreed do
        [at] when is_binary(at) -> {:ok, {made, at, ids}}
        _ -> {:error, %{problem: :not_accepted_whole, at: made}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, g}, {gs, ps} -> {[g | gs], ps}
      {:error, p}, {gs, ps} -> {gs, [p | ps]}
    end)
    |> then(fn {gs, ps} -> {gs, Enum.sort_by(ps, & &1.at)} end)
  end

  # ADR-115 §Decision: Each term and each bounded context is a record of its own
  defp links(rows, grouping, placed, numbers, latest) do
    linked = MapSet.new(rows.belongs, & &1["term"])
    bc_by_title = for r <- rows.records, r["kind"] == "BC", latest[r["id"]] == "Accepted", into: %{}, do: {r["title"], r["id"]}
    heading = Map.new(grouping, &{&1["term"], &1["heading"]}) |> Map.merge(placed)

    rows.records
    |> Enum.filter(&(&1["kind"] == "UL" and latest[&1["id"]] == "Accepted" and &1["id"] not in linked))
    |> Enum.sort_by(&Ordering.key(&1["id"]))
    |> Enum.map(fn t ->
      case bc_by_title[heading[t["id"]]] do
        nil -> {:error, %{problem: :no_bounded_context, term: t["id"]}}
        bc -> {:ok, %{"term" => numbers[t["id"]], "bc" => numbers[bc]}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, l}, {ls, ps} -> {ls ++ [l], ps}
      {:error, p}, {ls, ps} -> {ls, ps ++ [p]}
    end)
  end

  @edge_types ~w(CITES USES CALLS IMPORTS BELONGS_TO)
  @left_as_they_are ~w(F UW)

  # BR-66: A record has edges only to its own category and the categories its category points to
  @points_to %{
    "UC" => ~w(UI BR PERF IO DD ADR UL),
    "UI" => ~w(SG IO DD ADR UL),
    "BR" => ~w(UI IO DD ADR UL),
    "IO" => ~w(DD ADR UL),
    "DD" => ~w(ADR UL),
    "SG" => ~w(UL),
    "PERF" => ~w(UL),
    "ADR" => ~w(UL),
    "UL" => ~w(BC),
    "BC" => []
  }

  def points_to, do: @points_to

  # ADR-110 §Decision, §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place
  # BR-80 §1, §2: An updated edge goes to the successor and sections that carry what its record rests on
  def unedged(places, rows, numbers) do
    old = Map.new(numbers, fn {o, n} -> {n, o} end)
    latest = rows.statuses |> Enum.group_by(& &1["id"]) |> Map.new(fn {id, ss} -> {id, List.last(Enum.sort_by(ss, &Stamp.nine(&1["at"])))["status"]} end)
    accepted = Enum.filter(Map.get(rows, :supersedes, []), &(latest[&1["new"]] in ~w(Accepted Superseded Retired)))
    successors = Enum.group_by(accepted, & &1["old"], & &1["new"])

    Enum.map(places, fn %{record: record, id: id} ->
      cond do
        latest[old[record]] != "Accepted" -> :left
        id == record -> :text
        not Map.has_key?(old, id) -> :text
        true -> standing_successor(old[id], latest, successors) |> pointed(record, numbers)
      end
    end)
  end

  defp standing_successor(id, latest, successors) do
    case latest[id] do
      "Accepted" ->
        {:ok, id}

      "Superseded" ->
        case Map.get(successors, id, []) do
          [one] -> standing_successor(one, latest, successors)
          [] -> {:ask, "ends at a Superseded record"}
          _ -> {:ask, "two or more successors"}
        end

      "Retired" ->
        {:ask, "retired"}

      nil ->
        {:ask, "ends at a record with no status"}

      status ->
        {:ask, "ends at #{if String.starts_with?(status, ["A", "E", "I", "O", "U"]), do: "an", else: "a"} #{status} record"}
    end
  end

  defp pointed({:ask, reason}, _record, _numbers), do: {:ask, reason}

  defp pointed({:ok, successor}, record, numbers) do
    if pointed?(record, numbers[successor]), do: {:edge, numbers[successor]}, else: {:ask, "category"}
  end

  defp kind_of(id), do: id |> String.split("-") |> hd()

  def read(conn) do
    q = fn cypher ->
      {:ok, rows} = Relate.query(conn, cypher)
      rows
    end

    %{
      records: q.("MATCH (r:Record) RETURN r.id AS id, r.kind AS kind, r.title AS title ORDER BY id"),
      statuses:
        q.("MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) RETURN r.id AS id, s.status AS status, toString(s.at) AS at, s.reason AS reason ORDER BY s.at")
        |> Enum.map(&Map.update!(&1, "at", fn at -> Stamp.nine(at) end)),
      belongs: q.("MATCH (t:Record)-[:BELONGS_TO]->(b:Record) RETURN t.id AS term, b.id AS bc"),
      supersedes: q.("MATCH (n:Record)-[:SUPERSEDES]->(o:Record) RETURN n.id AS new, o.id AS old")
    }
  end

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  defp prepare(tx, plan) do
    [%{"n" => n}] = Relate.query!(tx, "MATCH (x) WHERE x:Proposal OR x:Sequence RETURN count(x) AS n")
    if n > 0, do: Relate.rollback(tx, :already_migrated)

    [%{"last" => clock}] = Relate.query!(tx, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last")

    old = Map.new(plan.numbers, fn {o, n} -> {n, o} end)
    apply_edits(tx, Enum.map(plan.edits, &named_by_old(&1, old)))
    clock
  end

  defp named_by_old(e, old) do
    e |> Map.update!("record", &old[&1]) |> Map.update("to", nil, &(&1 && old[&1]))
  end

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  defp renumber_records(tx, numbers) do
    pairs = Enum.map(numbers, fn {old, new} -> %{"old" => old, "new" => new} end)
    Relate.query!(tx, "UNWIND $pairs AS x MATCH (r:Record {id: x.old}) SET r.id = x.new, r.former_id = x.old", %{pairs: pairs})
    repoint_records(tx, numbers)
    repoint_sections(tx, numbers)
    repoint_reasons(tx, numbers)
  end

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  def draft_unedged(conn, plan) do
    Relate.transaction(conn, fn tx ->
      prepare(tx, plan)
      Relate.rollback(tx, {:drafted, tx |> gather() |> places(plan) |> Enum.filter(&(&1.via == nil)) |> Enum.map(&Map.take(&1, [:record, :id, :offset, :key, :outcome]))})
    end)
    |> case do
      {:error, {:drafted, places}} -> {:ok, places}
      {:error, :already_migrated} -> {:stop, :already_migrated}
      {:error, other} -> {:stop, other}
    end
  end

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  def run(conn, plan) do
    Relate.transaction(conn, fn tx ->
      clock = prepare(tx, plan)
      {cited, left, unedged} = cite_records(tx, plan)
      renumber_records(tx, plan.numbers)

      Relate.query!(
        tx,
        """
        UNWIND $ps AS p
        CREATE (n:Proposal {id: p.id, title: p.title, recorded_at: datetime(p.made_at)})
        CREATE (n)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime(p.agreed_at)})
        """,
        %{ps: Enum.map(plan.proposals, &%{"id" => &1.id, "title" => &1.title, "made_at" => &1.made_at, "agreed_at" => &1.agreed_at})}
      )

      Relate.query!(
        tx,
        """
        UNWIND $ps AS p
        UNWIND p.records AS rid
        MATCH (n:Proposal {id: p.id}), (r:Record {id: rid})
        CREATE (n)-[:PROPOSES]->(r)
        """,
        %{ps: Enum.map(plan.proposals, &%{"id" => &1.id, "records" => &1.records})}
      )

      make_moves(tx, plan.proposals)

      Relate.query!(
        tx,
        """
        UNWIND $ps AS p
        UNWIND p.retires AS x
        MATCH (n:Proposal {id: p.id}), (r:Record {id: x.id})
        CREATE (n)-[:RETIRES {reason: x.reason}]->(r)
        """,
        %{ps: Enum.map(plan.proposals, &%{"id" => &1.id, "retires" => &1.retires})}
      )

      Relate.query!(
        tx,
        """
        UNWIND $links AS l
        MATCH (t:Record {id: l["term"]}), (b:Record {id: l["bc"]})
        CREATE (t)-[:BELONGS_TO {sections: []}]->(b)
        """,
        %{links: plan.links}
      )

      Relate.query!(tx, "UNWIND $s AS s CREATE (:Sequence {prefix: s.prefix, last: s.last})",
        %{s: Enum.map(plan.sequences, fn {k, v} -> %{"prefix" => k, "last" => v} end)})

      case problems_after(tx, plan, clock) do
        [] -> Map.merge(counts(tx, plan), Map.merge(unedged, %{cited_as_edges: cited, left: length(left), left_places: left}))
        problems -> Relate.rollback(tx, {:after, problems})
      end
    end)
    |> case do
      {:ok, counts} -> {:ok, counts}
      {:error, :already_migrated} -> {:stop, :already_migrated}
      {:error, other} -> {:stop, other}
    end
  end

  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  # ADR-96 §Decision: Keep a node for each move of an edge, with what the edge named before and the text it rewrote
  defp make_moves(tx, proposals) do
    held = for %{moves: [_ | _]} = p <- proposals, do: p

    for p <- held, do: RecsService.Proposals.Moves.hold(tx, p.id, Enum.map(p.moves, &held/1), 0)

    unmatched =
      held
      |> Enum.sort_by(& &1.agreed_at)
      |> Enum.flat_map(fn p ->
        p.moves
        |> Enum.with_index()
        |> Enum.flat_map(fn {m, order} ->
          for _ <- RecsService.Proposals.Moves.make(tx, m, order, p.agreed_at), do: %{proposal: p.id, move: order, problem: :edge_not_found}
        end)
      end)

    if unmatched != [], do: Relate.rollback(tx, {:moves, unmatched})
  end

  defp held(m) do
    %{
      "record" => m["record"],
      "edge" => %{"rel" => m["rel"], "from" => m["from"], "to" => m["to"], "sections" => m["edge_sections"]},
      "successor" => m["successor"],
      "sections" => m["sections"]
    }
  end

  @identifier_props ["id", "former_id"]
  @skipped ~w(id kind title recorded_at former_id)

  defp gather(tx) do
    edges =
      Relate.query!(
        tx,
        """
        MATCH (a:Record)-[:HAS_SECTION*0..1]->()-[e]->(b:Record)
        WHERE type(e) IN $types
        RETURN a.id AS id, collect(DISTINCT b.id) AS edges
        """,
        %{types: @edge_types ++ ["SUPERSEDES"]}
      )
      |> Map.new(&{&1["id"], &1["edges"]})

    records = Relate.query!(tx, "MATCH (r:Record) RETURN r.id AS id, properties(r) AS props ORDER BY id")
    sections = Relate.query!(tx, "MATCH (r:Record)-[:HAS_SECTION]->(p:Section) RETURN r.id AS id, p.kind AS kind, p.key AS key, p.order AS ord, p.text AS text ORDER BY id, ord")

    text_changes =
      for %{"id" => id, "props" => props} <- records,
          {field, value} <- props,
          field not in @skipped,
          is_binary(value) do
        %{id: id, where: {:record, field}, value: value, key: record_key(field)}
      end

    section_changes = for %{"id" => id, "text" => text} = section <- sections, is_binary(text), do: %{id: id, where: {:section, section}, value: text, key: "section:" <> to_string(section["key"])}

    texts = Enum.with_index(text_changes ++ section_changes, fn t, i -> Map.put(t, :ix, i) end)
    %{edges: edges, sections: Enum.group_by(sections, & &1["id"]), texts: texts}
  end

  defp record_key("text"), do: ""
  defp record_key(field), do: "field:" <> field

  defp byte_offset(text, offset), do: text |> String.to_charlist() |> Enum.take(offset) |> List.to_string() |> byte_size()
  defp codepoints(text), do: length(String.to_charlist(text))

  defp places(g, plan) do
    placed =
      Enum.flat_map(g.texts, fn t ->
        ids = Map.get(g.edges, t.id, [])
        {_, _, left} = cite_as_edges(t.value, ids, Map.new(ids, &{&1, &1}))
        Enum.map(left, &Map.merge(&1, %{old: &1.id, id: Map.get(plan.numbers, &1.id, &1.id), record: plan.numbers[t.id], held_by: t.id, ix: t.ix, key: t.key, where: t.where}))
      end)

    placed = Enum.zip_with(placed, unedged(placed, plan.rows, plan.numbers), &Map.put(&1, :outcome, &2))
    index = MapSet.new(for p <- placed, p.key == "", do: {p.record, p.id, p.offset})
    Enum.map(placed, &Map.put(&1, :via, counterpart(&1, g, index)))
  end

  defp counterpart(%{where: {:section, section}} = p, g, index) do
    with %{} = text <- Enum.find(g.texts, &(&1.id == p.held_by and &1.where == {:record, "text"})),
         {_, at, _} <- Enum.find(section_spans(text.value, Map.get(g.sections, p.held_by, [])), fn {s, _, _} -> s["key"] == section["key"] and s["ord"] == section["ord"] end),
         offset = codepoints(binary_part(text.value, 0, at)) + p.offset,
         true <- MapSet.member?(index, {p.record, p.id, offset}) do
      offset
    else
      _ -> nil
    end
  end

  defp counterpart(_place, _g, _index), do: nil

  defp place_at(text, offset) do
    at = byte_offset(text, offset)

    case Regex.run(@citation, text, return: :index, offset: at) do
      [{^at, len}] -> {at, len}
      _ -> nil
    end
  end

  # ADR-111 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  defp pointed?(record, successor) do
    from = kind_of(record)
    to = kind_of(successor)
    from in @left_as_they_are or from == to or to in Map.get(@points_to, from, [])
  end

  defp edge_form(successor, []), do: "[[" <> successor <> "]]"
  defp edge_form(successor, sections), do: "[[" <> successor <> " §" <> Enum.join(sections, ", §") <> "]]"

  defp section_spans(text, sections) do
    {spans, _} =
      Enum.map_reduce(sections, 0, fn section, from ->
        case is_binary(section["text"]) and section["text"] != "" and :binary.match(text, section["text"], scope: {from, byte_size(text) - from}) do
          {at, len} -> {{section, at, at + len}, at + len}
          _ -> {nil, from}
        end
      end)

    Enum.reject(spans, &is_nil/1)
  end

  defp holder(%{where: {:section, section}}, _offset, _sections), do: section

  defp holder(%{where: {:record, "text"}, value: value, id: id}, offset, sections) do
    at = byte_offset(value, offset)

    case Enum.find(section_spans(value, Map.get(sections, id, [])), fn {_section, a, b} -> at >= a and at < b end) do
      {section, _, _} -> section
      nil -> nil
    end
  end

  defp holder(_text, _offset, _sections), do: nil

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  # ADR-110 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  defp cite_records(tx, plan) do
    g = gather(tx)
    placed = places(g, plan)
    resolutions = Map.get(plan, :resolutions, [])
    key = fn r -> {r["record"], r["id"], r["offset"], Map.get(r, "key", "")} end
    asking = for p <- placed, match?({tag, _} when tag in [:edge, :ask], p.outcome), do: p
    asked = Enum.filter(asking, &(&1.via == nil))
    resolved = Map.new(resolutions, &{key.(&1), &1})
    resolution_of = fn p -> resolved[{p.record, p.id, p.via || p.offset, if(p.via, do: "", else: p.key)}] end
    text? = fn p -> match?(%{"text" => true}, resolution_of.(p)) end
    placed = Enum.map(placed, fn p -> if p in asking and text?.(p), do: %{p | outcome: :text}, else: p end)
    acting = for p <- placed, match?({tag, _} when tag in [:edge, :ask], p.outcome), do: p
    form = fn r -> Map.has_key?(r, "successor") != (Map.get(r, "text") == true) end
    holds = MapSet.new(asked, &{&1.record, &1.id, &1.offset, &1.key})
    old = Map.new(plan.numbers, fn {o, n} -> {n, o} end)
    standing = standing_ids(tx)

    shown = fn base, k -> if k == "", do: base, else: Map.put(base, :key, k) end

    problems =
      (for(p <- asked, not Map.has_key?(resolved, {p.record, p.id, p.offset, p.key}), do: shown.(%{problem: :unresolved, record: p.record, id: p.id, offset: p.offset}, p.key)) ++
         for(r <- resolutions, not MapSet.member?(holds, key.(r)), do: shown.(%{problem: :unmatched, record: r["record"], id: r["id"], offset: r["offset"]}, elem(key.(r), 3))) ++
         for(r <- resolutions, MapSet.member?(holds, key.(r)), not form.(r), do: shown.(%{problem: :resolution_form, record: r["record"], id: r["id"], offset: r["offset"]}, elem(key.(r), 3))) ++
         for(r <- resolutions, MapSet.member?(holds, key.(r)), form.(r), Map.has_key?(r, "successor"), not MapSet.member?(standing, old[r["successor"]]), do: %{problem: :successor_not_standing, record: r["record"], successor: r["successor"]}) ++
         for(r <- resolutions, MapSet.member?(holds, key.(r)), form.(r), Map.has_key?(r, "successor"), MapSet.member?(standing, old[r["successor"]]), not pointed?(r["record"], r["successor"]),
             do: %{problem: :successor_out_of_category, record: r["record"], successor: r["successor"]}))
      |> Enum.uniq()

    if problems != [], do: Relate.rollback(tx, {:unedged, problems})

    by_text = Enum.group_by(acting, & &1.ix)

    {writes, cited, edges} =
      Enum.reduce(g.texts, {[], 0, []}, fn t, {writes, cited, edges} ->
        ids = Map.get(g.edges, t.id, [])
        mine = Enum.sort_by(Map.get(by_text, t.ix, []), & &1.offset, :desc)

        replaced =
          Enum.reduce(mine, t.value, fn p, text ->
            r = resolution_of.(p)
            {at, len} = place_at(text, p.offset)
            binary_part(text, 0, at) <> edge_form(r["successor"], r["sections"]) <> binary_part(text, at + len, byte_size(text) - at - len)
          end)

        {new, n, _} = cite_as_edges(replaced, ids, plan.numbers)
        writes = if new == t.value, do: writes, else: [{t, new} | writes]

        made =
          for p <- mine do
            r = resolution_of.(p)
            {t.id, holder(t, p.offset, g.sections), old[r["successor"]], r["sections"]}
          end

        {writes, cited + n, edges ++ made}
      end)

    for {%{id: id, where: {:record, field}}, new} <- writes do
      Relate.query!(tx, "MATCH (r:Record {id: $id}) SET r.`#{field}` = $v", %{id: id, v: new})
    end

    for {%{id: id, where: {:section, section}}, new} <- writes do
      Relate.query!(
        tx,
        "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section {kind: $kind, key: $key, order: $ord}) SET p.text = $text",
        %{id: id, kind: section["kind"], key: section["key"], ord: section["ord"], text: new}
      )
    end

    written = edges |> Enum.uniq() |> Enum.map(&write_cites(tx, &1)) |> Enum.sum()
    once = Enum.filter(placed, &(&1.via == nil))
    left = for p <- once, p.outcome in [:text, :left], do: %{record: p.record, id: p.id, offset: p.offset}
    outcomes = Enum.frequencies_by(once, & &1.outcome)

    {cited, left, %{unedged_edges: written, unedged_text: Map.get(outcomes, :text, 0), unedged_left: Map.get(outcomes, :left, 0)}}
  end

  defp write_cites(tx, {record, from, successor, sections}) do
    params = %{record: record, to: successor, sections: sections}

    {source, params} =
      case from do
        nil -> {"(s:Record {id: $record})", params}
        from -> {"(:Record {id: $record})-[:HAS_SECTION]->(s:Section {kind: $kind, key: $key, order: $ord})", Map.merge(params, %{kind: from["kind"], key: from["key"], ord: from["ord"]})}
      end

    case Relate.query!(tx, "MATCH #{source}, (t:Record {id: $to}) RETURN count(t) AS n", params) do
      [%{"n" => 1}] -> :ok
      _ -> Relate.rollback(tx, {:unedged, [%{problem: :no_successor, record: record, to: successor}]})
    end

    case Relate.query!(tx, "MATCH #{source}-[e:CITES]->(:Record {id: $to}) WHERE coalesce(e.sections, []) = $sections RETURN count(e) AS n", params) do
      [%{"n" => 0}] ->
        Relate.query!(tx, "MATCH #{source}, (t:Record {id: $to}) CREATE (s)-[:CITES {sections: $sections}]->(t)", params)
        1

      _ ->
        0
    end
  end

  defp changed(props, numbers) do
    for {k, v} <- props,
        k not in @identifier_props,
        is_binary(v) or (is_list(v) and Enum.all?(v, &is_binary/1)),
        new = repoint(v, numbers),
        new != v,
        into: %{},
        do: {k, new}
  end

  defp repoint_records(tx, numbers) do
    changes =
      for %{"id" => id, "props" => props} <- Relate.query!(tx, "MATCH (r:Record) RETURN r.id AS id, properties(r) AS props"),
          changed = changed(props, numbers),
          changed != %{},
          do: %{"id" => id, "changed" => changed}

    if changes != [], do: Relate.query!(tx, "UNWIND $cs AS c MATCH (r:Record {id: c.id}) SET r += c.changed", %{cs: changes})
  end

  defp repoint_sections(tx, numbers) do
    changes =
      for %{"text" => text} = section <-
            Relate.query!(tx, "MATCH (r:Record)-[:HAS_SECTION]->(p:Section) RETURN r.id AS id, p.kind AS kind, p.key AS key, p.order AS ord, p.text AS text"),
          new = repoint(text, numbers),
          new != text,
          do: Map.put(section, "text", new)

    if changes != [],
      do:
        Relate.query!(
          tx,
          "UNWIND $cs AS c MATCH (:Record {id: c.id})-[:HAS_SECTION]->(p:Section {kind: c.kind, key: c.key, order: c.ord}) SET p.text = c.text",
          %{cs: changes}
        )
  end

  defp repoint_reasons(tx, numbers) do
    changes =
      for %{"reason" => reason} = s <-
            Relate.query!(tx, "MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.reason IS NOT NULL RETURN r.id AS id, toString(s.at) AS at, s.reason AS reason"),
          new = repoint(reason, numbers),
          new != reason,
          do: Map.put(s, "reason", new)

    if changes != [],
      do:
        Relate.query!(
          tx,
          "UNWIND $cs AS c MATCH (:Record {id: c.id})-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.at = datetime(c.at) SET s.reason = c.reason",
          %{cs: changes}
        )
  end

  # ADR-111 §Decision: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  defp apply_edits(tx, edits) do
    Enum.each(edits, fn e ->
      case apply_edit(tx, e) do
        :ok -> :ok
        {:error, reason} -> Relate.rollback(tx, {:edit_list, e["entry"], reason})
      end
    end)
  end

  @source "(r:Record {id: $record})-[:HAS_SECTION*0..1]->(src)-[e]->(:Record {id: $to})"
  @source_where "type(e) = $rel AND coalesce(e.sections, []) = $sections AND ((src:Section AND src.key = $from) OR (src = r AND $from IS NULL))"

  defp apply_edit(tx, %{"action" => "drop"} = e) do
    params = Map.take(e, ["record", "to", "rel", "sections", "from"])

    case Relate.query!(tx, "MATCH #{@source} WHERE #{@source_where} RETURN count(e) AS n", params) do
      [%{"n" => 1}] ->
        Relate.query!(tx, "MATCH #{@source} WHERE #{@source_where} DELETE e", params)
        apply_text(tx, e)

      _ ->
        {:error, :edge_not_found}
    end
  end

  defp apply_edit(tx, %{"action" => "add", "rel" => rel} = e) when rel in @edge_types do
    params = %{record: e["record"], to: e["to"], sections: e["sections"], from: e["from"]}

    rows =
      if e["from"] do
        Relate.query!(
          tx,
          "MATCH (:Record {id: $record})-[:HAS_SECTION]->(p:Section {key: $from}), (t:Record {id: $to}) CREATE (p)-[x:#{rel} {sections: $sections}]->(t) RETURN count(x) AS n",
          params
        )
      else
        Relate.query!(
          tx,
          "MATCH (r:Record {id: $record}), (t:Record {id: $to}) CREATE (r)-[x:#{rel} {sections: $sections}]->(t) RETURN count(x) AS n",
          params
        )
      end

    case rows do
      [%{"n" => n}] when n > 0 -> apply_text(tx, e)
      _ -> {:error, :section_not_found}
    end
  end

  defp apply_edit(tx, %{"action" => "remove-field", "field" => field} = e) do
    if Regex.match?(~r/^[a-z_]+$/, field) do
      case Relate.query!(tx, "MATCH (r:Record {id: $record}) WHERE r.`#{field}` IS NOT NULL REMOVE r.`#{field}` RETURN count(r) AS n", %{record: e["record"]}) do
        [%{"n" => 1}] -> apply_text(tx, e)
        _ -> {:error, :field_not_found}
      end
    else
      {:error, :field_not_found}
    end
  end

  defp apply_edit(_tx, _e), do: {:error, :unknown_action}

  defp apply_text(tx, %{"text" => texts, "record" => record}) when texts != [] do
    [%{"text" => text}] = Relate.query!(tx, "MATCH (r:Record {id: $id}) RETURN r.text AS text", %{id: record})
    sections = Relate.query!(tx, "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section) RETURN p.kind AS kind, p.key AS key, p.order AS ord, p.text AS text", %{id: record})

    Enum.reduce_while(texts, {text, sections}, fn %{"old" => old, "new" => new}, {text, sections} ->
      if length(String.split(text, old)) - 1 == 1 do
        {:cont, {String.replace(text, old, new), Enum.map(sections, &Map.update!(&1, "text", fn t -> String.replace(t, old, new) end))}}
      else
        {:halt, :text_not_found_once}
      end
    end)
    |> case do
      :text_not_found_once ->
        {:error, :text_not_found_once}

      {text, sections} ->
        Relate.query!(tx, "MATCH (r:Record {id: $id}) SET r.text = $text", %{id: record, text: text})

        Enum.each(sections, fn section ->
          Relate.query!(
            tx,
            "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section {kind: $kind, key: $key, order: $ord}) SET p.text = $text",
            %{id: record, kind: section["kind"], key: section["key"], ord: section["ord"], text: section["text"]}
          )
        end)

        :ok
    end
  end

  defp apply_text(_tx, _e), do: :ok

  defp standing_ids(tx) do
    Relate.query!(tx, "MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) RETURN r.id AS id, s.status AS status, toString(s.at) AS at")
    |> Enum.group_by(& &1["id"])
    |> Enum.filter(fn {_id, ss} -> List.last(Enum.sort_by(ss, &Stamp.nine(&1["at"])))["status"] == "Accepted" end)
    |> MapSet.new(fn {id, _} -> id end)
  end

  defp standing_edges(tx, standing) do
    Relate.query!(
      tx,
      """
      MATCH (a:Record)-[:HAS_SECTION*0..1]->()-[e]->(b:Record)
      WHERE type(e) IN $types
      RETURN DISTINCT a.id AS a, a.kind AS a_kind, b.id AS b, b.kind AS b_kind, type(e) AS rel
      """,
      %{types: @edge_types}
    )
    |> Enum.filter(&MapSet.member?(standing, &1["a"]))
  end

  defp breaking?(e), do: e["a_kind"] != e["b_kind"] and e["b_kind"] not in Map.get(@points_to, e["a_kind"], [])

  # BR-67: No chain of edges leads back to the record it starts from
  defp loops(edges, standing) do
    graph = :digraph.new()

    try do
      for e <- edges, MapSet.member?(standing, e["b"]) do
        :digraph.add_vertex(graph, e["a"])
        :digraph.add_vertex(graph, e["b"])
        :digraph.add_edge(graph, e["a"], e["b"])
      end

      :digraph_utils.cyclic_strong_components(graph)
    after
      :digraph.delete(graph)
    end
  end

  # ADR-111 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  defp problems_after(tx, plan, clock) do
    standing = standing_ids(tx)
    edges = standing_edges(tx, standing)
    kinds = Map.new(edges, &{&1["a"], &1["a_kind"]}) |> Map.merge(Map.new(edges, &{&1["b"], &1["b_kind"]}))

    dated =
      for %{"id" => id} <- Relate.query!(tx, "MATCH (r:Record) WHERE r.id =~ '.*-[0-9]{8}-[0-9a-z]{4}' RETURN r.id AS id"),
          do: %{problem: :dated_identifier, record: id}

    proposes =
      for %{"id" => id, "n" => n} <-
            Relate.query!(tx, "MATCH (r:Record) OPTIONAL MATCH (p:Proposal)-[x:PROPOSES]->(r) RETURN r.id AS id, count(x) AS n"),
          n != 1,
          do: %{problem: :proposes, record: id, count: n}

    belongs =
      for %{"id" => id, "n" => n} <-
            Relate.query!(tx, "MATCH (r:Record {kind: 'UL'}) OPTIONAL MATCH (r)-[x:BELONGS_TO]->(:Record) RETURN r.id AS id, count(x) AS n"),
          MapSet.member?(standing, id),
          n != 1,
          do: %{problem: :bounded_contexts, term: id, count: n}

    old_left =
      for %{"id" => id, "texts" => texts} <-
            Relate.query!(tx, "MATCH (r:Record) OPTIONAL MATCH (r)-[:HAS_SECTION]->(p:Section) WITH r, collect(p.text) AS ptexts RETURN r.id AS id, [r.text] + ptexts AS texts"),
          Enum.any?(texts, fn t -> is_binary(t) and Regex.scan(@dated, t) |> Enum.any?(fn [old] -> Map.has_key?(plan.numbers, old) end) end),
          do: %{problem: :old_identifier, record: id}

    clock_moved =
      case Relate.query!(tx, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last") do
        [%{"last" => ^clock}] -> []
        _ -> [%{problem: :clock_moved}]
      end

    breaking =
      for e <- edges, breaking?(e), e["a_kind"] not in @left_as_they_are,
          do: %{problem: :edge_out_of_category, record: e["a"], to: e["b"], rel: e["rel"]}

    looping =
      for component <- loops(edges, standing),
          Enum.any?(component, &(kinds[&1] not in @left_as_they_are)),
          do: %{problem: :loop, records: Enum.sort_by(component, &Ordering.key/1)}

    dated ++ proposes ++ belongs ++ old_left ++ clock_moved ++ breaking ++ looping
  end

  defp counts(tx, plan) do
    one = fn cypher -> [%{"n" => n}] = Relate.query!(tx, cypher); n end
    standing = standing_ids(tx)
    edges = standing_edges(tx, standing)
    kept = for e <- edges, breaking?(e), do: e
    kinds = Map.new(edges, &{&1["a"], &1["a_kind"]}) |> Map.merge(Map.new(edges, &{&1["b"], &1["b_kind"]}))

    %{
      records: Relate.query!(tx, "MATCH (r:Record) RETURN r.kind AS kind, count(r) AS n ORDER BY kind") |> Map.new(&{&1["kind"], &1["n"]}),
      proposals: one.("MATCH (p:Proposal) RETURN count(p) AS n"),
      proposes: one.("MATCH (:Proposal)-[x:PROPOSES]->() RETURN count(x) AS n"),
      retires: one.("MATCH (:Proposal)-[x:RETIRES]->() RETURN count(x) AS n"),
      belongs_to: one.("MATCH (:Record)-[x:BELONGS_TO]->(:Record) RETURN count(x) AS n"),
      sequences: one.("MATCH (s:Sequence) RETURN count(s) AS n"),
      edits_applied: length(plan.edits),
      kept_edges: length(kept),
      kept_loops: length(for c <- loops(edges, standing), Enum.all?(c, &(kinds[&1] in @left_as_they_are)), do: c)
    }
  end
end
