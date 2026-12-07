defmodule Mix.Tasks.Recs.MigrateSectionsTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  alias RecsService.Relate
  import RecsService.MigrationStore, only: [with_store: 2]

  setup do
    dir =
      Path.join(
        System.tmp_dir!(),
        "recs-sections-#{Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)}"
      )

    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf(dir) end)
    %{store: Path.join(dir, "store")}
  end

  @parts """
  CREATE (a:Record:ADR {id: 'ADR-1', kind: 'ADR', title: 'Decide', text: 'Context here.', recorded_at: datetime('2026-11-28T00:00:00Z')})
  CREATE (a)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: 'Context', text: 'Context here.', order: 0})
  CREATE (a)-[:EDGE_MOVE]->(:EdgeMove {keys: ['', 'part:Context'], offsets: [0, 0], cited: ['x', 'x']})
  """

  defp count(store, cypher),
    do:
      with_store(store, fn conn ->
        {:ok, [%{"n" => n}]} = Relate.query(conn, cypher)
        n
      end)

  test "a store inside the repository is refused" do
    store = Path.expand("../../../tmp-store", __DIR__)

    assert_raise Mix.Error, ~r/inside the repository/, fn ->
      Mix.Tasks.Recs.MigrateSections.run(["--store", store])
    end

    refute File.exists?(store)
  end

  test "a store that does not exist is refused", %{store: store} do
    assert_raise Mix.Error, ~r/does not exist/, fn ->
      Mix.Tasks.Recs.MigrateSections.run(["--store", store])
    end
  end

  test "a store a running service holds is refused", %{store: store} do
    File.mkdir_p!(store)
    port = RecsService.RelateCase.free_port()

    {:ok, relate} =
      RecsService.RelateProcess.start_link(
        bin: RecsService.Config.relate_bin(),
        store: store,
        port: port,
        name: nil
      )

    try do
      assert_raise Mix.Error, ~r/storage locked/, fn ->
        Mix.Tasks.Recs.MigrateSections.run(["--store", store])
      end
    after
      GenServer.stop(relate)
    end
  end

  test "a store of parts is migrated to sections, and a second run changes nothing", %{
    store: store
  } do
    with_store(store, fn conn -> {:ok, _} = Relate.query(conn, @parts) end)

    out = capture_io(fn -> Mix.Tasks.Recs.MigrateSections.run(["--store", store]) end)
    assert out =~ "sections: 1"

    assert count(
             store,
             "MATCH (:Record {id: 'ADR-1'})-[:HAS_SECTION]->(:Section {key: 'Context'}) RETURN count(*) AS n"
           ) == 1

    assert count(
             store,
             "MATCH (m:EdgeMove) WHERE 'section:Context' IN m.keys RETURN count(m) AS n"
           ) == 1

    out = capture_io(fn -> Mix.Tasks.Recs.MigrateSections.run(["--store", store]) end)
    assert out =~ "sections: 0"
  end
end
