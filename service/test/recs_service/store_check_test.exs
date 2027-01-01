defmodule RecsService.StoreCheckTest do
  use RecsService.RelateCase, async: false

  # UC-308 §4a, §4a1: Start the records service
  test "a store with sections in the earlier shape is refused and left untouched", %{conn: conn} do
    Process.flag(:trap_exit, true)
    rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})")

    assert {:error, message} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
    # UI-158: The reply the service gives when a start fails
    assert message == "the store holds sections in the earlier shape (label :Part), which this release does not read"
    # UC-308 §i2: Start the records service
    assert [%{"n" => 1}] = rows!(conn, "MATCH (p:Part) RETURN count(p) AS n")
  end

  # UC-308 §4: Start the records service
  test "a store with no sections in the earlier shape starts", %{conn: conn} do
    assert {:ok, pid} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
    assert Process.alive?(pid)
  end
end
