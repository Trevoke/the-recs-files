defmodule RecsService.Proposals do
  alias RecsService.Proposals.Moves
  alias RecsService.{EdgeMoves, Handles, RecordWrites, Relate, Sequence}

  # BR-301 §1: A proposed record belongs to one proposal
  # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
  def write(tx, %{op: :propose} = c, version) do
    trf = "TRF-#{Sequence.draw(tx, "TRF")}"
    ids = draw(tx, c.records)
    records = Enum.map(c.records, &Handles.bind(&1, ids))
    moves = Moves.bind(c.moves, ids)
    malformed = Moves.check(tx, moves, Enum.flat_map(records, & &1["supersedes"]) ++ Enum.map(c.retires, & &1["id"]), {"change.moves", 0})

    Relate.query!(
      tx,
      "CREATE (:Proposal {id: $id, title: $title, source: $source, recorded_at: datetime($t)})",
      %{id: trf, title: c.title, source: Map.get(ids, c.source, c.source), t: version}
    )

    Enum.each(records, &RecordWrites.create(tx, &1, version))
    Enum.each(records, &RecordWrites.cite(tx, &1))
    link(tx, trf, Enum.map(records, & &1["id"]))
    set_retires(tx, trf, c.retires)
    Moves.hold(tx, trf, moves, 0)

    %{
      answer: %{proposal: trf, title: c.title, ids: ids, abandoned: []},
      malformed: malformed,
      params: params(trf, "propose", records, [], [], c.retires, moves: moves, held: moves)
    }
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  # UC-199 §4c: Revise a proposal
  def write(tx, %{op: :revise, proposal: id} = c, version) do
    {added, replaced} = Enum.split_with(c.records, &(&1["handle"] != nil))
    ids = draw(tx, added)
    added = Enum.map(added, &Handles.bind(&1, ids))
    replaced = Enum.map(replaced, &Handles.bind(&1, ids))

    # ADR-204 §Decision, §Consequences: Write each record change under a version of its own
    Relate.query!(
      tx,
      "MATCH (p:Proposal {id: $id}) SET p.revised_at = coalesce(p.revised_at, []) + datetime($t)",
      %{id: id, t: version}
    )

    # BR-202 §4: A proposal is accepted or abandoned once
    if c.title,
      do:
        Relate.query!(
          tx,
          "MATCH (p:Proposal {id: $id}) WHERE NOT EXISTS { MATCH (p)-[:STATUS_CHANGE]->(:StatusChange) } SET p.title = $title",
          %{id: id, title: c.title}
        )

    Enum.each(replaced, &RecordWrites.replace(tx, &1, version))
    Enum.each(added, &RecordWrites.create(tx, &1, version))
    Enum.each(added ++ replaced, &RecordWrites.cite(tx, &1))
    link(tx, id, Enum.map(added, & &1["id"]))

    # BR-303: A record a revision removes from its proposal is abandoned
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

    moves = Moves.bind(c.moves, ids)
    {unmoved, malformed} = Moves.revise(tx, id, moves, c.remove)

    # UC-199 §4a: Revise a proposal
    whole = whole(tx, id)
    sent = Enum.map(c.retires, & &1["id"])
    retires = c.retires ++ Enum.reject(whole.retires, &(&1["id"] in sent))
    supersedes = Enum.uniq(supersedes(added ++ replaced) ++ whole.supersedes)

    title =
      case Relate.query!(tx, "MATCH (p:Proposal {id: $id}) RETURN p.title AS title", %{id: id}) do
        [%{"title" => title}] -> title
        [] -> nil
      end

    %{
      answer: %{proposal: id, title: title, ids: ids, abandoned: abandoned},
      malformed: malformed,
      params:
        params(id, "revise", added ++ replaced, Enum.map(replaced, & &1["id"]), c.remove -- (unretired ++ unmoved), retires,
          unretired: unretired,
          moves: moves,
          supersedes: supersedes,
          held: whole.held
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

  # BR-152: Only a proposed or an accepted record changes status
  # BR-202 §1: A proposal is accepted or abandoned once
  # BR-209 §1: A successor replaces only a standing record
  # BR-210 §1: A proposal retires only a standing record
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  # UC-302 §5: Agree to a proposal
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
    held = Moves.held(tx, id)
    unmatched = Moves.agree(tx, id, version)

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
      unmatched: unmatched,
      params: params(id, "agree", [], [], [], retires, supersedes: supersedes, held: held)
    }
  end

  # BR-152: Only a proposed or an accepted record changes status
  # BR-202: A proposal is accepted or abandoned once
  # UC-298 §2: Abandon a proposal
  def write(tx, %{op: :abandon, proposal: id}, version) do
    title = close(tx, id, "Abandoned", version)
    abandoned = abandon_records(tx, id, nil, version)

    %{
      answer: %{proposal: id, title: title, ids: %{}, abandoned: abandoned},
      params: params(id, "abandon", [], [], [], [], supersedes: [])
    }
  end

  # UC-199 §4a: Revise a proposal
  # BR-202 §4: A proposal is accepted or abandoned once
  defp whole(tx, id) do
    case Relate.query!(tx, "MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(x:StatusChange) RETURN x.status AS status", %{id: id}) do
      [] -> open(tx, id)
      _ -> %{retires: [], supersedes: [], held: []}
    end
  end

  defp open(tx, id) do
    retires =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record)
        RETURN r.id AS id, e.reason AS reason ORDER BY #{RecsService.Ordering.cypher("r.id")}
        """,
        %{id: id}
      )

    supersedes =
      Relate.query!(
        tx,
        """
        MATCH (:Proposal {id: $id})-[:PROPOSES]->(n:Record)-[:SUPERSEDES]->(o:Record)
        WHERE NOT EXISTS { MATCH (n)-[:STATUS_CHANGE]->(x:StatusChange) WHERE x.status <> 'Proposed' }
        RETURN n.id AS new, o.id AS old
        """,
        %{id: id}
      )

    %{retires: retires, supersedes: supersedes, held: Moves.held(tx, id)}
  end

  defp supersedes(written), do: for(r <- written, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old})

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

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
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

  # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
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
    held = Keyword.get(opts, :held, [])

    cites =
      Enum.flat_map(written, & &1["cites"]) ++
        Enum.map(moves, &%{"from" => &1["record"], "section" => &1["edge"]["from"], "to" => &1["successor"], "sections" => &1["sections"]})

    supersedes = supersedes || supersedes(written)
    new_ids = for r <- written, r["id"] not in revised, do: r["id"]

    %{
      "proposal" => proposal,
      "op" => op,
      "ids" => if(op == "propose", do: [proposal | new_ids], else: new_ids),
      "revised" => revised,
      "removed" => removed,
      "unretired" => unretired,
      "cites" => cites,
      "moves" =>
        for(%{"edge" => edge} = m <- held,
            do: %{"record" => m["record"], "section" => edge["from"], "rel" => edge["rel"], "to" => edge["to"],
                  "edge_sections" => edge["sections"], "successor" => m["successor"], "sections" => m["sections"]}),
      "supersedes" => supersedes,
      "retires" => retires,
      "status" => [],
      "brackets" => Enum.flat_map(written, &EdgeMoves.brackets/1),
      "fields" =>
        for(r <- written, {name, value} <- r["fields"] || %{}, value not in ["", [], nil, %{}],
            do: %{"record" => r["id"], "field" => name}),
      "references" =>
        [%{"record" => proposal, "referenced" => proposal}] ++
          Enum.map(cites, &%{"record" => &1["from"], "section" => &1["section"], "referenced" => &1["to"], "rel" => &1["rel"] || "MOVES"}) ++
          Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"], "rel" => "SUPERSEDES"}) ++
          Enum.map(retires, &%{"record" => proposal, "referenced" => &1["id"], "rel" => "RETIRES"}) ++
          Enum.map(revised ++ removed ++ unretired, &%{"record" => proposal, "referenced" => &1})
    }
  end
end
