defmodule RecsService.RelateProcessTest do
  use RecsService.RelateCase, async: false

  test "a second relate serve on the same store is refused", %{store: store} do
    Process.flag(:trap_exit, true)

    assert {:error, {:relate_serve_did_not_start, output}} =
             RecsService.RelateProcess.start_link(
               bin: RecsService.Config.relate_bin(),
               store: store,
               port: free_port(),
               name: nil
             )

    assert output =~ "storage locked"
  end

  test "stopping the process stops relate serve", %{relate: relate} do
    os_pid = RecsService.RelateProcess.os_pid(relate)
    stop_supervised!(RecsService.Writer)
    stop_supervised!(RecsService.Relate)
    stop_supervised!(RecsService.RelateProcess)
    assert {_, 1} = System.cmd("kill", ["-0", Integer.to_string(os_pid)], stderr_to_stdout: true)
  end

  test "a second relate serve on a held store never counts as started", %{store: store} do
    Process.flag(:trap_exit, true)

    for _ <- 1..10 do
      assert {:error, {:relate_serve_did_not_start, output}} =
               RecsService.RelateProcess.start_link(
                 bin: RecsService.Config.relate_bin(),
                 store: store,
                 port: free_port(),
                 name: nil
               )

      assert output =~ "storage locked"
    end
  end
end
