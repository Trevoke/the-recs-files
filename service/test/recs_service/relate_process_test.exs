defmodule RecsService.RelateProcessTest do
  use RecsService.RelateCase, async: false

  # ADR-180 §Consequences: Store the graph of the records in a Relate database
  test "a second relate serve on the same store is refused", %{store: store} do
    Process.flag(:trap_exit, true)

    assert {:error, {:relate_serve_did_not_start, output}} =
             RecsService.RelateProcess.start_link(
               bin: RecsService.Config.relate_bin(),
               store: store,
               name: nil
             )

    assert output =~ "storage locked"
  end

  # BR-256: However the service ends, nothing it started still holds its records store
  test "stopping the process stops relate serve", %{relate: relate} do
    os_pid = RecsService.RelateProcess.os_pid(relate)
    stop_supervised!(RecsService.Writer)
    stop_supervised!(RecsService.Relate)
    stop_supervised!(RecsService.RelateProcess)
    assert {_, 1} = System.cmd("kill", ["-0", Integer.to_string(os_pid)], stderr_to_stdout: true)
  end

  # ADR-180 §Consequences: Store the graph of the records in a Relate database
  test "a second relate serve on a held store never counts as started", %{store: store} do
    Process.flag(:trap_exit, true)

    for _ <- 1..10 do
      assert {:error, {:relate_serve_did_not_start, output}} =
               RecsService.RelateProcess.start_link(
                 bin: RecsService.Config.relate_bin(),
                 store: store,
                 name: nil
               )

      assert output =~ "storage locked"
    end
  end

  # BR-256: However the service ends, nothing it started still holds its records store
  test "a relate serve that never listens is stopped when the start fails", %{store: store} do
    Process.flag(:trap_exit, true)
    dir = Path.dirname(store)
    pid_file = Path.join(dir, "silent.pid")
    script = Path.join(dir, "silent.sh")
    File.write!(script, "#!/bin/sh\necho $$ > #{pid_file}\nexec sleep 300\n")
    File.chmod!(script, 0o755)

    # UC-313 §4a: Start the records service
    assert {:error, {:relate_serve_did_not_start, ""}} =
             RecsService.RelateProcess.start_link(
               bin: script,
               store: Path.join(dir, "silent-store"),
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

    # UC-313 §4a: Start the records service
    assert {:error, {%ArgumentError{}, _}} =
             RecsService.RelateProcess.start_link(
               bin: Path.join(dir, "no-relate"),
               store: Path.join(dir, "store"),
               name: nil
             )
  end

  # BR-256 §1, §3: However the service ends, nothing it started still holds its records store
  test "a relate serve is gone once its RelateProcess is killed and no terminate runs" do
    Process.flag(:trap_exit, true)
    store = Path.join(make_folder!("recs-test-killed"), "store")
    {:ok, relate} = RecsService.RelateProcess.start_link(bin: RecsService.Config.relate_bin(), store: store, name: nil)
    os_pid = RecsService.RelateProcess.os_pid(relate)
    on_exit(fn -> System.cmd("kill", ["-KILL", to_string(os_pid)], stderr_to_stdout: true) end)

    Process.exit(relate, :kill)

    assert os_process_gone?(os_pid), "the relate serve is gone within 5 seconds"
  end

  defp relate_serve!(bin, store) do
    {:ok, relate} = RecsService.RelateProcess.start_link(bin: bin, store: store, name: nil)
    on_exit(fn -> for pid <- relate_serves(store), do: System.cmd("kill", ["-KILL", pid], stderr_to_stdout: true) end)
    relate
  end

  # BR-256 §3: However the service ends, nothing it started still holds its records store
  # docs/knowledge-base/relate-serve-with-mcp-stdio-beside-bolt-ends-as-its-standard-input-closes-and-sigterm-then-ends-it-with-no-shutdown.org: relate serve with --mcp stdio beside --bolt ends as its standard input closes, and SIGTERM then ends it with no shutdown
  test "a relate serve run by a relate binary that is a script and waits for it is gone once its RelateProcess has stopped or is killed" do
    Process.flag(:trap_exit, true)
    dir = make_folder!("recs-test-no-exec")
    {script, store} = {Path.join(dir, "relate"), Path.join(dir, "store")}
    File.write!(script, "#!/bin/sh\n#{RecsService.Config.relate_bin()} \"$@\"\n")
    File.chmod!(script, 0o755)

    for {said, stop, gone?} <- [
          {"at once, once it is stopped", &GenServer.stop/1, &(relate_serves(&1) == [])},
          {"within 5 seconds, once it is killed", &Process.exit(&1, :kill), &relate_serves_gone?/1}
        ] do
      stop.(relate_serve!(script, store))

      assert gone?.(store), "no relate serve holds the records store #{said}"
      assert_match {:ok, :ok} = with_store(store, fn _ -> :ok end), "the records store opens #{said}"
    end
  end

  # BR-256: However the service ends, nothing it started still holds its records store
  test "a relate serve that does not end as its standard input closes is ended" do
    store = Path.join(make_folder!("recs-test-stopped"), "store")
    relate = relate_serve!(RecsService.Config.relate_bin(), store)
    {_, 0} = System.cmd("kill", ["-STOP" | relate_serves(store)])

    :ok = GenServer.stop(relate, :normal, 12_000)

    assert relate_serves(store) == [], "no relate serve holds the records store"
  end

  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A process group given to kill
  test "what kill is given names one process, and is refused for an id that would reach any other" do
    assert RecsService.RelateProcess.kill_args("KILL", 1234) == ["-s", "KILL", "--", "1234"]

    for id <- [0, 1, -1, "1234"] do
      assert_raise FunctionClauseError, fn -> RecsService.RelateProcess.kill_args("KILL", id) end
    end
  end

  defp address_port!(address) do
    assert_match [_, port] = Regex.run(~r{\Abolt://127\.0\.0\.1:(\d+)\z}, address), "the address is of the form bolt://127.0.0.1:PORT"
    String.to_integer(port)
  end

  # ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store
  test "a relate serve started with no port is at an address of the form bolt://127.0.0.1:PORT that accepts a connection" do
    dir = make_folder!("recs-test-no-port")

    relate =
      start_supervised!(
        {RecsService.RelateProcess, bin: RecsService.Config.relate_bin(), store: Path.join(dir, "store"), name: nil},
        id: :no_port
      )

    port = address_port!(RecsService.RelateProcess.address(relate))
    assert port != 0, "the port is not 0"
    assert_match {:ok, socket} = :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false]), "a connection to the address is accepted"
    :gen_tcp.close(socket)
  end

  # ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store
  test "two relate serve started beside one another, each on a records store of its own, are at two addresses", %{relate: first} do
    dir = make_folder!("recs-test-two")

    second =
      start_supervised!(
        {RecsService.RelateProcess, bin: RecsService.Config.relate_bin(), store: Path.join(dir, "store"), name: nil},
        id: :second
      )

    refute RecsService.RelateProcess.address(first) == RecsService.RelateProcess.address(second), "the two addresses differ"
  end

  # ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store
  test "a line with a port in two parts is read once the second part has come" do
    dir = make_folder!("recs-test-in-parts")
    script = Path.join(dir, "relate")

    File.write!(script, """
    #!/bin/sh
    printf 'serve: Bolt listening on bolt://127.0.0.1:38'
    sleep 0.5
    printf '883 (auth: none)\\n'
    exec sleep 300
    """)

    File.chmod!(script, 0o755)

    relate =
      start_supervised!({RecsService.RelateProcess, bin: script, store: Path.join(dir, "store"), name: nil}, id: :in_parts)

    assert RecsService.RelateProcess.address(relate) == "bolt://127.0.0.1:38883"
  end

  # BR-256: However the service ends, nothing it started still holds its records store
  # docs/knowledge-base/a-supervisor-kills-a-child-that-has-not-ended-within-its-shutdown-before-it-has-ended-what-it-started.org: A supervisor kills a child that has not ended within its shutdown, before it has ended what it started
  test "the child spec allows the shutdown its terminate can take" do
    assert %{shutdown: 12_000} = RecsService.RelateProcess.child_spec([])
  end

  # docs/knowledge-base/genserver-stop-of-a-server-that-has-ended-exits-and-a-caller-that-traps-exits-outlives-a-server-it-is-linked-to.org: GenServer.stop of a server that has ended exits, and a caller that traps exits outlives a server it is linked to
  test "a relate serve killed while it is held leaves the holding to end as it was asked to" do
    done = fn store ->
      fn _ ->
        for pid <- relate_serves(store), do: System.cmd("kill", ["-KILL", pid], stderr_to_stdout: true)
        assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
        Process.sleep(200)
        :done
      end
    end

    store = Path.join(make_folder!("recs-test-killed-while-held"), "store")
    assert RecsService.RelateProcess.while_held(store, done.(store)) == {:ok, :done}, "the holding gives what its function gave, :done"
  end
end
