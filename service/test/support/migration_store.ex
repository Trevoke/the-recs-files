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

  @stamp "datetime('2026-11-28T04:00:00.000000000Z')"
  @standing "(%s)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: #{@stamp}}) CREATE (%s)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T05:00:00.000000000Z')})"
  @superseded "CREATE (%s)-[:STATUS_CHANGE]->(:StatusChange {status: 'Superseded', at: datetime('2026-11-28T06:00:00.000000000Z')})"

  @grown """
  CREATE (pppp:Record:IO {id: 'IO-20261203-pppp', kind: 'IO', title: 'First', text: 'x', recorded_at: #{@stamp}})
  CREATE (gggg:Record:IO {id: 'IO-20261204-gggg', kind: 'IO', title: 'Second', text: 'x', recorded_at: #{@stamp}})
  CREATE (jjjj:Record:IO {id: 'IO-20261205-jjjj', kind: 'IO', title: 'Third', text: 'x', recorded_at: #{@stamp}})
  CREATE (rrrr:Record:UC {id: 'UC-20261015-rrrr', kind: 'UC', title: 'Reach a thing', text: '1. cafe\u0301\n2. as IO-20261203-pppp gives it\n', recorded_at: #{@stamp}})
  CREATE (rrrr)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: '2', text: '2. as IO-20261203-pppp gives it\n', order: 0})
  CREATE (gggg)-[:SUPERSEDES {sections: []}]->(pppp)
  CREATE (jjjj)-[:SUPERSEDES {sections: []}]->(gggg)
  CREATE #{String.replace(@standing, "%s", "pppp")}
  CREATE #{String.replace(@standing, "%s", "gggg")}
  CREATE #{String.replace(@standing, "%s", "jjjj")}
  CREATE #{String.replace(@standing, "%s", "rrrr")}
  #{String.replace(@superseded, "%s", "pppp")}
  #{String.replace(@superseded, "%s", "gggg")}
  """

  def grow_unedged!(conn), do: {:ok, _} = Relate.query(conn, @grown)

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
