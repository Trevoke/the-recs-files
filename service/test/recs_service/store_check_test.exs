defmodule RecsService.StoreCheckTest do
  use RecsService.RelateCase, async: false

  test "a store with sections in the earlier shape is refused and left untouched", %{conn: conn} do
    Process.flag(:trap_exit, true)
    rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})")

    assert {:error, message} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
    assert message =~ "earlier shape"
    assert message =~ "mix recs.migrate_sections --store"
    assert [%{"n" => 1}] = rows!(conn, "MATCH (p:Part) RETURN count(p) AS n")
  end

  test "a migrated store starts", %{conn: conn} do
    assert {:ok, pid} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
    assert Process.alive?(pid)
  end
end
