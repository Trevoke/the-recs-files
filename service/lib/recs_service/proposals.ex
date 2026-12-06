defmodule RecsService.Proposals do
  alias RecsService.{Handles, RecordWrites, Relate, Sequence}

  # ADR-20261204-15qf §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  def write(tx, %{op: :propose} = c, version) do
    trf = "TRF-#{Sequence.draw(tx, "TRF")}"
    ids = draw(tx, c.records)
    records = Enum.map(c.records, &Handles.bind(&1, ids))
    moves = bind_moves(c.moves, ids)
    check_moves(tx, moves, Enum.flat_map(records, & &1["supersedes"]) ++ Enum.map(c.retires, & &1["id"]))

    Relate.query!(
      tx,
      "CREATE (:Proposal {id: $id, title: $title, recorded_at: datetime($t)})",
      %{id: trf, title: c.title, t: version}
    )

    Enum.each(records, &RecordWrites.create(tx, &1, version))
    Enum.each(records, &RecordWrites.cite(tx, &1))
    link(tx, trf, Enum.map(records, & &1["id"]))
    set_retires(tx, trf, c.retires)
    hold_moves(tx, trf, moves)

    %{
      answer: %{proposal: trf, title: c.title, ids: ids, abandoned: []},
      params: params(trf, "propose", records, [], [], c.retires, moves: moves)
    }
  end

  # UC-20261205-75td §4, §4c: Revise a proposal
  def write(tx, %{op: :revise, proposal: id} = c, version) do
    {added, replaced} = Enum.split_with(c.records, &(&1["handle"] != nil))
    ids = draw(tx, added)
    added = Enum.map(added, &Handles.bind(&1, ids))
    replaced = Enum.map(replaced, &Handles.bind(&1, ids))

    if c.title,
      do: Relate.query!(tx, "MATCH (p:Proposal {id: $id}) SET p.title = $title", %{id: id, title: c.title})

    Enum.each(replaced, &RecordWrites.replace(tx, &1, version))
    Enum.each(added, &RecordWrites.create(tx, &1, version))
    Enum.each(added ++ replaced, &RecordWrites.cite(tx, &1))
    link(tx, id, Enum.map(added, & &1["id"]))

    # BR-20261204-66qx: A record a revision removes from its proposal is abandoned
    abandoned = if c.remove == [], do: [], else: abandon_records(tx, id, c.remove, version)

    unretired =
      tx
      |> Relate.query!(
        "MATCH (:Proposal {id: $id})-[:RETIRES]->(r:Record) WHERE r.id IN $remove RETURN r.id AS id",
        %{id: id, remove: c.remove}
      )
      |> Enum.map(& &1["id"])

    Relate.query!(
      tx,
      "MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record) WHERE r.id IN $remove DELETE e",
      %{id: id, remove: c.remove}
    )

    set_retires(tx, id, c.retires)

    moves = bind_moves(c.moves, ids)
    unmoved = drop_moves(tx, id, Enum.uniq(Enum.map(moves, & &1["record"]) ++ c.remove))
    hold_moves(tx, id, moves, next_order(tx, id))
    check_held_moves(tx, id, length(moves))

    title =
      case Relate.query!(tx, "MATCH (p:Proposal {id: $id}) RETURN p.title AS title", %{id: id}) do
        [%{"title" => title}] -> title
        [] -> nil
      end

    %{
      answer: %{proposal: id, title: title, ids: ids, abandoned: abandoned},
      params:
        params(id, "revise", added ++ replaced, Enum.map(replaced, & &1["id"]), c.remove -- (unretired ++ unmoved), c.retires,
          unretired: unretired,
          moves: moves
        )
    }
  end

  @before """
  CALL (r) {
    OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
    WHERE x.at < datetime($t)
    RETURN x.status AS before
    ORDER BY x.at DESC
    LIMIT 1
  }
  """

  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  # UC-20261205-h9yd §5: Agree to a proposal
  def write(tx, %{op: :agree, proposal: id}, version) do
    title = close(tx, id, "Accepted", version)

    accepted =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
        #{@before}
        WITH r, before WHERE before = 'Proposed'
        CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime($t)})
        RETURN r.id AS id ORDER BY #{RecsService.Ordering.cypher("r.id")}
        """,
        %{id: id, t: version}
      )
      |> Enum.map(& &1["id"])

    RecordWrites.supersede(tx, accepted, version)

    retires =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record)
        #{@before}
        WITH r, e, before
        FOREACH (_ IN CASE WHEN before = 'Accepted' THEN [1] ELSE [] END |
          CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime($t), reason: e.reason}))
        RETURN r.id AS id, e.reason AS reason ORDER BY #{RecsService.Ordering.cypher("r.id")}
        """,
        %{id: id, t: version}
      )

    supersedes =
      Relate.query!(
        tx,
        """
        UNWIND $ids AS nid
        MATCH (n:Record {id: nid})-[:SUPERSEDES]->(o:Record)
        RETURN n.id AS new, o.id AS old
        """,
        %{ids: accepted}
      )

    %{
      answer: %{proposal: id, title: title, ids: %{}, abandoned: []},
      params: params(id, "agree", [], [], [], retires, supersedes: supersedes)
    }
  end

  # UC-20261204-h6dt §2: Abandon a proposal
  def write(tx, %{op: :abandon, proposal: id}, version) do
    title = close(tx, id, "Abandoned", version)
    abandoned = abandon_records(tx, id, nil, version)

    %{
      answer: %{proposal: id, title: title, ids: %{}, abandoned: abandoned},
      params: params(id, "abandon", [], [], [], [], supersedes: [])
    }
  end

  defp abandon_records(tx, id, only, version) do
    Relate.query!(
      tx,
      """
      MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
      WHERE $only IS NULL OR r.id IN $only
      #{@before}
      WITH r, before WHERE before = 'Proposed'
      CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Abandoned', at: datetime($t)})
      RETURN r.id AS id, r.title AS title ORDER BY #{RecsService.Ordering.cypher("r.id")}
      """,
      %{id: id, only: only, t: version}
    )
  end

  defp close(tx, id, status, version) do
    case Relate.query!(
           tx,
           """
           MATCH (p:Proposal {id: $id})
           CREATE (p)-[:STATUS_CHANGE]->(:StatusChange {status: $status, at: datetime($t)})
           RETURN p.title AS title
           """,
           %{id: id, status: status, t: version}
         ) do
      [%{"title" => title}] -> title
      [] -> nil
    end
  end

  defp bind_moves(moves, ids), do: Enum.map(moves, &Map.update!(&1, "successor", fn s -> Map.get(ids, s, s) end))

  # DD-20261205-sm8f: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to
  # ADR-20261205-rpn5 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place
  defp check_moves(tx, moves, withdrawn, place \\ &"change.moves[#{&1}]")
  defp check_moves(_tx, [], _withdrawn, _place), do: :ok

  defp check_moves(tx, moves, withdrawn, place) do
    errors =
      moves
      |> Enum.with_index()
      |> Enum.flat_map(fn {m, i} ->
        cond do
          not standing?(tx, m["record"]) or m["record"] in withdrawn ->
            [%{at: place.(i) <> ".record", problem: "a move of an edge is an edge of a standing record the proposal does not withdraw"}]

          not holds_edge?(tx, m) ->
            [%{at: place.(i) <> ".edge", problem: "the record does not hold the edge"}]

          true ->
            []
        end
      end)

    if errors != [], do: Relate.rollback(tx, {:malformed, errors}), else: :ok
  end

  defp standing?(tx, id) do
    tx
    |> Relate.query!(
      """
      MATCH (r:Record {id: $id})
      CALL (r) {
        OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
        RETURN x.status AS now
        ORDER BY x.at DESC
        LIMIT 1
      }
      RETURN now
      """,
      %{id: id}
    )
    |> Enum.any?(&(&1["now"] == "Accepted"))
  end

  defp holds_edge?(tx, %{"record" => record, "edge" => edge}) do
    tx
    |> Relate.query!(
      """
      MATCH (r:Record {id: $record})-[:HAS_PART*0..1]->(src)-[e]->(:Record {id: $to})
      WHERE type(e) = $rel
        AND ((src = r AND $from IS NULL) OR (src:Part AND src.key = $from))
        AND all(s IN $sections WHERE s IN coalesce(e.sections, []))
        AND all(s IN coalesce(e.sections, []) WHERE s IN $sections)
      RETURN e LIMIT 1
      """,
      %{record: record, to: edge["to"], rel: edge["rel"], from: edge["from"], sections: edge["sections"]}
    )
    |> Enum.any?()
  end

  # IO-20261205-qk7r: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes
  defp drop_moves(tx, id, records) do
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

  # DD-20261205-4a3p §v6: A proposal is its title, the records it proposes, the records it would retire and the edges it moves
  defp check_held_moves(tx, id, sent) do
    held =
      tx
      |> Relate.query!(
        """
        MATCH (:Proposal {id: $id})-[h:MOVES]->(m:EdgeMove)
        RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS sections, m.successor AS successor
        ORDER BY h.order
        """,
        %{id: id}
      )
      |> Enum.map(fn m ->
        %{
          "record" => m["record"],
          "edge" => %{"to" => m["to"], "rel" => m["rel"], "sections" => m["sections"], "from" => m["from"]},
          "successor" => m["successor"]
        }
      end)

    withdrawn =
      tx
      |> Relate.query!(
        """
        MATCH (:Proposal {id: $id})-[:PROPOSES]->(:Record)-[:SUPERSEDES]->(o:Record) RETURN o.id AS id
        UNION
        MATCH (:Proposal {id: $id})-[:RETIRES]->(o:Record) RETURN o.id AS id
        """,
        %{id: id}
      )
      |> Enum.map(& &1["id"])

    first_sent = length(held) - sent
    place = fn i -> if i >= first_sent, do: "change.moves[#{i - first_sent}]", else: "proposal.moves[#{i}]" end

    check_moves(tx, held, withdrawn, place)

    errors =
      for {m, i} <- Enum.with_index(held), not successor_supersedes?(tx, id, m) do
        %{at: place.(i) <> ".successor", problem: "the successor is a record of the proposal that supersedes the record the edge names"}
      end

    if errors != [], do: Relate.rollback(tx, {:malformed, errors}), else: :ok
  end

  defp successor_supersedes?(tx, id, %{"successor" => successor, "edge" => %{"to" => to}}) do
    tx
    |> Relate.query!(
      "MATCH (:Proposal {id: $id})-[:PROPOSES]->(s:Record {id: $successor})-[:SUPERSEDES]->(:Record {id: $to})
      CALL (s) {
        OPTIONAL MATCH (s)-[:STATUS_CHANGE]->(x:StatusChange)
        RETURN x.status AS now
        ORDER BY x.at DESC
        LIMIT 1
      }
      WITH s, now WHERE now = 'Proposed'
      RETURN s.id AS id",
      %{id: id, successor: successor, to: to}
    )
    |> Enum.any?()
  end

  defp hold_moves(tx, trf, moves, start \\ 0)
  defp hold_moves(_tx, _trf, [], _start), do: :ok

  defp hold_moves(tx, trf, moves, start) do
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

  # ADR-20261204-2p6t §Decision: Number each kind of record, and proposals, from a sequence of its own that the service draws
  defp draw(tx, records) do
    for r <- records, r["handle"] != nil, into: %{},
        do: {r["handle"], "#{r["kind"]}-#{Sequence.draw(tx, r["kind"])}"}
  end

  defp link(_tx, _trf, []), do: :ok

  defp link(tx, trf, ids) do
    Relate.query!(
      tx,
      """
      MATCH (p:Proposal {id: $id})
      UNWIND $ids AS rid
      MATCH (r:Record {id: rid})
      CREATE (p)-[:PROPOSES]->(r)
      """,
      %{id: trf, ids: ids}
    )
  end

  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  defp set_retires(_tx, _trf, []), do: :ok

  defp set_retires(tx, trf, retires) do
    Relate.query!(
      tx,
      """
      MATCH (p:Proposal {id: $id})
      UNWIND $retires AS x
      MATCH (o:Record {id: x.id})
      MERGE (p)-[e:RETIRES]->(o)
      SET e.reason = x.reason
      """,
      %{id: trf, retires: retires}
    )
  end

  def params(proposal, op, written, revised, removed, retires, opts \\ []) do
    supersedes = Keyword.get(opts, :supersedes)
    unretired = Keyword.get(opts, :unretired, [])
    moves = Keyword.get(opts, :moves, [])

    cites =
      Enum.flat_map(written, & &1["cites"]) ++
        Enum.map(moves, &%{"from" => &1["record"], "to" => &1["successor"], "sections" => &1["sections"]})

    supersedes = supersedes || for r <- written, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old}
    new_ids = for r <- written, r["id"] not in revised, do: r["id"]

    %{
      "proposal" => proposal,
      "op" => op,
      "ids" => if(op == "propose", do: [proposal | new_ids], else: new_ids),
      "revised" => revised,
      "removed" => removed,
      "unretired" => unretired,
      "cites" => cites,
      "supersedes" => supersedes,
      "retires" => retires,
      "status" => [],
      "references" =>
        [%{"record" => proposal, "referenced" => proposal}] ++
          Enum.map(cites, &%{"record" => &1["from"], "referenced" => &1["to"]}) ++
          Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"]}) ++
          Enum.map(retires, &%{"record" => proposal, "referenced" => &1["id"]}) ++
          Enum.map(revised ++ removed ++ unretired, &%{"record" => proposal, "referenced" => &1})
    }
  end
end
