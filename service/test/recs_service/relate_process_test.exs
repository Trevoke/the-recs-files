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

  test "a relate serve that never listens is stopped when the start fails", %{store: store} do
    Process.flag(:trap_exit, true)
    dir = Path.dirname(store)
    pid_file = Path.join(dir, "silent.pid")
    script = Path.join(dir, "silent.sh")
    File.write!(script, "#!/bin/sh\necho $$ > #{pid_file}\nexec sleep 300\n")
    File.chmod!(script, 0o755)

    assert {:error, {:relate_serve_did_not_start, ""}} =
             RecsService.RelateProcess.start_link(
               bin: script,
               store: Path.join(dir, "silent-store"),
               port: free_port(),
               tries: 3,
               name: nil
             )

    os_pid = pid_file |> File.read!() |> String.trim()
    assert {_, 1} = System.cmd("kill", ["-0", os_pid], stderr_to_stdout: true)
  end

  test "a folder a test is given is removed once the test ends though its relate serve did not start", %{store: store} do
    Process.flag(:trap_exit, true)
    name = "#{store |> Path.dirname() |> Path.basename()}-not-started"

    on_exit(fn ->
      assert Path.wildcard(Path.join(System.tmp_dir!(), "#{name}-*")) == [],
             "the folder is removed once the test ends"
    end)

    dir = make_folder!(name)
    assert File.dir?(dir), "the folder is there while the test runs"

    assert {:error, {%ArgumentError{}, _}} =
             RecsService.RelateProcess.start_link(
               bin: Path.join(dir, "no-relate"),
               store: Path.join(dir, "store"),
               port: free_port(),
               name: nil
             )
  end

  test "the child spec allows the shutdown its terminate can take" do
    assert %{shutdown: 12_000} = RecsService.RelateProcess.child_spec([])
  end
end
