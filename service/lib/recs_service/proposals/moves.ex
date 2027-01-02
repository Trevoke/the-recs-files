defmodule RecsService.Proposals.Moves do
  alias RecsService.Relate

  @status """
  CALL (%s) {
    OPTIONAL MATCH (%s)-[:STATUS_CHANGE]->(x:StatusChange)
    RETURN x.status AS now
    ORDER BY x.at DESC
    LIMIT 1
  }
  """

  defp status(var), do: String.replace(@status, "%s", var)

  def bind(moves, ids), do: Enum.map(moves, &Map.update!(&1, "successor", fn s -> Map.get(ids, s, s) end))

  # IO-203: A revision file
  def revise(tx, id, moves, remove) do
    unmoved = drop(tx, id, Enum.uniq(Enum.map(moves, & &1["record"]) ++ remove))
    hold(tx, id, moves, next_order(tx, id))
    {unmoved, check_held(tx, id, length(moves))}
  end

  # DD-58: Edge move
  # BR-323: A proposal moves each standing record's edge to what it supersedes
  def check(tx, moves, withdrawn, {label, offset}) do
    moves
    |> Enum.with_index(offset)
    |> Enum.flat_map(fn {m, i} ->
      cond do
        not in_store?(tx, m["record"]) or m["record"] in withdrawn ->
          [%{at: "#{label}[#{i}].record", problem: "a move of an edge is an edge of a standing record the proposal does not withdraw"}]

        not holds_edge?(tx, m) ->
          [%{at: "#{label}[#{i}].edge", problem: "the record does not hold the edge"}]

        true ->
          []
      end
    end)
  end

  defp in_store?(tx, id), do: Relate.query!(tx, "MATCH (r:Record {id: $id}) RETURN r.id AS id", %{id: id}) != []

  defp holds_edge?(tx, %{"record" => record, "edge" => edge}) do
    tx
    |> Relate.query!(
      """
      MATCH (r:Record {id: $record})-[:HAS_SECTION*0..1]->(src)-[e]->(:Record {id: $to})
      WHERE type(e) = $rel
        AND ((src = r AND $from IS NULL) OR (src:Section AND src.key = $from))
        AND all(s IN $sections WHERE s IN coalesce(e.sections, []))
        AND all(s IN coalesce(e.sections, []) WHERE s IN $sections)
      RETURN e LIMIT 1
      """,
      %{record: record, to: edge["to"], rel: edge["rel"], from: edge["from"], sections: edge["sections"]}
    )
    |> Enum.any?()
  end

  defp drop(tx, id, records) do
    dropped =
      tx
      |> Relate.query!(
        "MATCH (:Proposal {id: $id})-[:MOVES]->(m:EdgeMove) WHERE m.record IN $records RETURN DISTINCT m.record AS record",
        %{id: id, records: records}
      )
      |> Enum.map(& &1["record"])

    Relate.query!(
      tx,
      "MATCH (:Proposal {id: $id})-[:MOVES]->(m:EdgeMove) WHERE m.record IN $records DETACH DELETE m",
      %{id: id, records: records}
    )

    dropped
  end

  defp next_order(tx, id) do
    [%{"n" => n}] =
      Relate.query!(tx, "MATCH (:Proposal {id: $id})-[h:MOVES]->() RETURN coalesce(max(h.order), -1) + 1 AS n", %{id: id})

    n
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v6: Proposal
  defp check_held(tx, id, sent) do
    held = held(tx, id)
    withdrawn = withdrawn(tx, id)
    {unsent, sent} = Enum.split(held, length(held) - sent)

    with [] <- check(tx, unsent, withdrawn, {"proposal.moves", 0}),
         [] <- check(tx, sent, withdrawn, {"change.moves", 0}),
         do: successor_errors(tx, id, unsent, {"proposal.moves", 0}) ++ successor_errors(tx, id, sent, {"change.moves", 0})
  end

  def held(tx, id) do
    tx
    |> Relate.query!(
      """
      MATCH (:Proposal {id: $id})-[h:MOVES]->(m:EdgeMove)
      RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections, m.successor AS successor,
             m.sections AS sections
      ORDER BY h.order
      """,
      %{id: id}
    )
    |> Enum.map(fn m ->
      %{
        "record" => m["record"],
        "edge" => %{"to" => m["to"], "rel" => m["rel"], "sections" => m["edge_sections"], "from" => m["from"]},
        "successor" => m["successor"],
        "sections" => m["sections"]
      }
    end)
  end

  defp withdrawn(tx, id) do
    tx
    |> Relate.query!(
      """
      MATCH (:Proposal {id: $id})-[:PROPOSES]->(n:Record)
      #{status("n")}WITH n, now WHERE now = 'Proposed'
      MATCH (n)-[:SUPERSEDES]->(o:Record) RETURN o.id AS id
      UNION
      MATCH (:Proposal {id: $id})-[:RETIRES]->(o:Record) RETURN o.id AS id
      """,
      %{id: id}
    )
    |> Enum.map(& &1["id"])
  end

  defp successor_errors(tx, id, moves, {label, offset}) do
    for {m, i} <- Enum.with_index(moves, offset), not successor_supersedes?(tx, id, m) do
      %{at: "#{label}[#{i}].successor", problem: "the successor is a record of the proposal that supersedes the record the edge names"}
    end
  end

  defp successor_supersedes?(tx, id, %{"successor" => successor, "edge" => %{"to" => to}}) do
    tx
    |> Relate.query!(
      """
      MATCH (:Proposal {id: $id})-[:PROPOSES]->(s:Record {id: $successor})-[:SUPERSEDES]->(:Record {id: $to})
      #{status("s")}WITH s, now WHERE now = 'Proposed'
      RETURN s.id AS id
      """,
      %{id: id, successor: successor, to: to}
    )
    |> Enum.any?()
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # ADR-191 §Decision: Keep a node for each move of an edge
  def agree(tx, id, version) do
    tx
    |> Relate.query!(
      """
      MATCH (:Proposal {id: $id})-[h:MOVES]->(m:EdgeMove)
      RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
             m.successor AS successor, m.sections AS sections
      ORDER BY h.order
      """,
      %{id: id}
    )
    |> Enum.with_index()
    |> Enum.flat_map(fn {move, order} -> make(tx, move, order, version) end)
  end

  def unmatched(unmatched) do
    for order <- unmatched,
        do: %{at: "proposal.moves[#{order}]", problem: "the record holds the edge and the successor stands"}
  end

  defp make(tx, move, order, version) do
    if shift_edge(tx, move) == [] do
      [order]
    else
      {record, holders, whole_edge?} = read_record(tx, move)
      {rewritten, places} = RecsService.EdgeMoves.rewrite(record, move, holders, whole_edge?, other_kind(tx, move))
      write_back(tx, move, record, rewritten)
      keep(tx, move, places, order, version)
      []
    end
  end

  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
  # DD-67: Edge
  # BR-327 §8: A file or object is read in any case or order only where this rule says
  defp shift_edge(tx, move) do
    moved = %{"to" => move["successor"], "rel" => move["rel"], "sections" => move["sections"], "from" => move["from"]}
    held? = holds_edge?(tx, %{"record" => move["record"], "edge" => moved})

    Relate.query!(
      tx,
      """
      MATCH (r:Record {id: $record})-[:HAS_SECTION*0..1]->(src)-[e:#{move["rel"]}]->(:Record {id: $to})
      WHERE ((src = r AND $from IS NULL) OR (src:Section AND src.key = $from))
        AND all(s IN $edge_sections WHERE s IN coalesce(e.sections, []))
        AND all(s IN coalesce(e.sections, []) WHERE s IN $edge_sections)
      WITH src, e LIMIT 1
      MATCH (n:Record {id: $successor})
      DELETE e
      #{if held?, do: "", else: "CREATE (src)-[:#{move["rel"]} {sections: $sections}]->(n)"}
      RETURN 1 AS moved
      """,
      Map.take(move, ["record", "from", "to", "edge_sections", "successor", "sections"])
      |> Map.new(fn {k, v} -> {String.to_atom(k), v} end)
    )
  end

  # IO-225: An edge in a record's text
  @described ~w(USES CALLS)
  # BR-307: A proposed record's text cites only records it has an edge to
  @cited ~w(SUPERSEDES CITES IMPORTS BELONGS_TO)

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # BR-279: A proposed record's text cites the sections its edges mean
  defp other_kind(tx, move) do
    rels = if move["rel"] in @described, do: @cited, else: @described

    tx
    |> Relate.query!(
      """
      MATCH (:Record {id: $id})-[:HAS_SECTION*0..1]->(src)-[e]->(:Record {id: $to})
      WHERE type(e) IN $rels AND size(coalesce(e.sections, [])) = 0
      RETURN DISTINCT CASE WHEN src:Section THEN src.key ELSE null END AS from
      """,
      %{id: move["record"], to: move["to"], rels: rels}
    )
    |> Enum.map(& &1["from"])
  end

  @own ~w(id kind title text recorded_at former_id)

  defp read_record(tx, move) do
    [%{"record" => props}] =
      Relate.query!(tx, "MATCH (r:Record {id: $id}) RETURN r {.*} AS record", %{id: move["record"]})

    sections =
      Relate.query!(
        tx,
        "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section) RETURN p.key AS key, p.text AS text, p.order AS order ORDER BY p.order",
        %{id: move["record"]}
      )

    holders =
      tx
      |> Relate.query!(
        """
        MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section)-[e]->(:Record {id: $to})
        RETURN DISTINCT p.key AS key
        """,
        %{id: move["record"], to: move["to"]}
      )
      |> Enum.map(& &1["key"])

    whole_edge? =
      Relate.query!(
        tx,
        "MATCH (:Record {id: $id})-[e:#{move["rel"]}]->(:Record {id: $to}) RETURN coalesce(e.sections, []) AS sections",
        %{id: move["record"], to: move["to"]}
      )
      |> Enum.any?(&(Enum.sort(&1["sections"]) == Enum.sort(move["edge_sections"])))

    fields = props |> Map.drop(@own) |> Map.filter(fn {_, v} -> is_binary(v) end)

    {%{text: props["text"], sections: sections, fields: fields}, holders, whole_edge?}
  end

  defp write_back(tx, move, record, rewritten) do
    if rewritten.text != record.text do
      Relate.query!(tx, "MATCH (r:Record {id: $id}) SET r.text = $text", %{id: move["record"], text: rewritten.text})
    end

    for {old, new} <- Enum.zip(record.sections, rewritten.sections), new["text"] != old["text"] do
      Relate.query!(
        tx,
        "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section {order: $order}) SET p.text = $text",
        %{id: move["record"], order: new["order"], text: new["text"]}
      )
    end

    changed = rewritten.fields |> Enum.filter(fn {name, s} -> s != record.fields[name] end) |> Map.new()

    if changed != %{} do
      Relate.query!(tx, "MATCH (r:Record {id: $id}) SET r += $fields", %{id: move["record"], fields: changed})
    end
  end

  defp keep(tx, move, places, order, version) do
    Relate.query!(
      tx,
      """
      MATCH (r:Record {id: $record})
      CREATE (r)-[:EDGE_MOVE]->(m:EdgeMove {rel: $rel, to: $to, edge_sections: $edge_sections, successor: $successor, sections: $sections,
                                            at: datetime($version), order: $order, keys: $keys, offsets: $offsets, cited: $cited})
      SET m.record = $record, m.from = $from
      """,
      %{
        record: move["record"],
        rel: move["rel"],
        from: move["from"],
        to: move["to"],
        edge_sections: move["edge_sections"],
        successor: move["successor"],
        sections: move["sections"],
        version: version,
        order: order,
        keys: Enum.map(places, & &1.key),
        offsets: Enum.map(places, & &1.offset),
        cited: Enum.map(places, & &1.cited)
      }
    )
  end

  def hold(_tx, _trf, [], _start), do: :ok

  def hold(tx, trf, moves, start) do
    moves
    |> Enum.with_index(start)
    |> Enum.each(fn {m, i} ->
      Relate.query!(
        tx,
        """
        MATCH (p:Proposal {id: $id})
        CREATE (p)-[:MOVES {order: $order}]->(m:EdgeMove {record: $record, rel: $rel, to: $to, edge_sections: $edge_sections, successor: $successor, sections: $sections})
        SET m.from = $from
        """,
        %{
          id: trf,
          order: i,
          record: m["record"],
          rel: m["edge"]["rel"],
          from: m["edge"]["from"],
          to: m["edge"]["to"],
          edge_sections: m["edge"]["sections"],
          successor: m["successor"],
          sections: m["sections"]
        }
      )
    end)
  end
end
