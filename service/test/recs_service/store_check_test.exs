defmodule RecsService.StoreCheckTest do
  use RecsService.RelateCase, async: false

  # UC-249 §4a, §4a1: Start the records service
  test "a store with sections in the earlier shape is refused and left untouched", %{conn: conn} do
    Process.flag(:trap_exit, true)
    rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})")

    assert {:error, message} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
    assert message =~ "earlier shape"
    assert message =~ "mix recs.migrate_sections --store"
    # BR-249: Starting the records service loses no record change
    assert [%{"n" => 1}] = rows!(conn, "MATCH (p:Part) RETURN count(p) AS n")
  end

  # UC-249 §4: Start the records service
  test "a store with no sections in the earlier shape starts", %{conn: conn} do
    assert {:ok, pid} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
    assert Process.alive?(pid)
  end
end
