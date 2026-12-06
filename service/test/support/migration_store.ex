defmodule RecsService.MigrationStore do
  alias RecsService.{Relate, RelateProcess, Schema}

  @seed """
  CREATE (bc:Record:BC {id: 'BC-20261202-rngh', kind: 'BC', title: 'Record management', text: 'The bounded context of record changes.', recorded_at: datetime('2026-11-28T00:00:00.000000000Z')})
  CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T00:00:00.000000000Z')})
  CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T00:30:00.000000000Z')})
  CREATE (t:Record:UL {id: 'UL-20261015-aaaa', kind: 'UL', title: 'Term', text: 'A word.', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
  CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
  CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
  CREATE (a:Record:ADR {id: 'ADR-20261015-cccc', kind: 'ADR', title: 'Old', text: 'Uses UL-20261015-aaaa, not BR-20261202-zz9q.', used_by: 'UL-20261015-aaaa §1', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
  CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
  CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
  CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime('2026-11-28T03:00:00.000000000Z'), reason: 'Gone.'})
  CREATE (a)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: 'Context', text: 'See UL-20261015-aaaa.', order: 0})
  CREATE (a)-[:USES {sections: []}]->(t)
  """

  def seed!(conn), do: {:ok, _} = Relate.query(conn, @seed)

  def with_store(store, fun) do
    port = RecsService.RelateCase.free_port()
    {:ok, relate} = RelateProcess.start_link(bin: RecsService.Config.relate_bin(), store: store, port: port, name: nil)
    %{start: {m, f, a}} = Relate.child_spec(address: "bolt://127.0.0.1:#{port}", name: nil)
    {:ok, conn} = apply(m, f, a)

    try do
      :ok = Schema.ensure(conn)
      fun.(conn)
    after
      GenServer.stop(conn)
      GenServer.stop(relate)
    end
  end
end
