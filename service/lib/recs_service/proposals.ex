defmodule RecsService.Proposals do
  alias RecsService.{Handles, RecordWrites, Relate, Sequence}

  # ADR-20261204-15qf §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  def write(tx, %{op: :propose} = c, version) do
    trf = "TRF-#{Sequence.draw(tx, "TRF")}"
    ids = draw(tx, c.records)
    records = Enum.map(c.records, &Handles.bind(&1, ids))

    Relate.query!(
      tx,
      "CREATE (:Proposal {id: $id, title: $title, recorded_at: datetime($t)})",
      %{id: trf, title: c.title, t: version}
    )

    Enum.each(records, &RecordWrites.create(tx, &1, version))
    Enum.each(records, &RecordWrites.cite(tx, &1))
    link(tx, trf, Enum.map(records, & &1["id"]))
    set_retires(tx, trf, c.retires)

    %{
      answer: %{proposal: trf, title: c.title, ids: ids, abandoned: []},
      params: params(trf, "propose", records, [], [], c.retires)
    }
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

  def params(proposal, op, written, revised, removed, retires, supersedes \\ nil) do
    cites = Enum.flat_map(written, & &1["cites"])
    supersedes = supersedes || for r <- written, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old}
    new_ids = for r <- written, r["id"] not in revised, do: r["id"]

    %{
      "proposal" => proposal,
      "op" => op,
      "ids" => if(op == "propose", do: [proposal | new_ids], else: new_ids),
      "revised" => revised,
      "removed" => removed,
      "cites" => cites,
      "supersedes" => supersedes,
      "retires" => retires,
      "status" => [],
      "references" =>
        [%{"record" => proposal, "referenced" => proposal}] ++
          Enum.map(cites, &%{"record" => &1["from"], "referenced" => &1["to"]}) ++
          Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"]}) ++
          Enum.map(retires, &%{"record" => proposal, "referenced" => &1["id"]}) ++
          Enum.map(revised ++ removed, &%{"record" => proposal, "referenced" => &1})
    }
  end
end
