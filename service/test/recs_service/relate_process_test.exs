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

    # UC-239 §4a: Start the records service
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

    # UC-239 §4a: Start the records service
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

  defp store_beside_other!(folder) do
    store = Path.join(folder, "store")
    other = Path.join(folder, "other")
    {:ok, :ok} = RecsService.RelateProcess.with_store(store, fn _ -> :ok end)
    {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["clone", store, other], stderr_to_stdout: true)

    {:ok, _} =
      RecsService.RelateProcess.with_store(other, fn conn ->
        rows!(conn, "MERGE (k:Clock {id: 'recs'}) SET k.last = datetime('2027-01-01T00:00:00Z')")
      end)

    {store, other}
  end

  # BR-249: Starting the records service loses no record change
  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
  test "a relate serve ended by kill leaves the records store renamed onto its old path as it was" do
    folder = make_folder!("recs-test-by-kill")
    {store, other} = store_beside_other!(folder)
    aside = Path.join(folder, "aside")
    before = File.read!(Path.join(other, "manifest.json"))

    assert {:ok, :ok} =
             RecsService.RelateProcess.while_held(
               store,
               fn _ ->
                 :ok = File.rename(store, aside)
                 :ok = File.rename(other, store)
               end,
               ends_by_kill: true
             )

    assert File.read!(Path.join(store, "manifest.json")) == before, "the manifest.json at the old path is byte for byte what it was"
    assert {:ok, :ok} = RecsService.RelateProcess.with_store(aside, fn _ -> :ok end), "the records store set aside still opens"
  end

  # BR-249: Starting the records service loses no record change
  # BR-256: However the service ends, nothing it started still holds its records store
  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
  test "a relate serve ended by kill is gone, and writes nowhere, once its RelateProcess is killed" do
    Process.flag(:trap_exit, true)
    folder = make_folder!("recs-test-by-kill-killed")
    store = Path.join(folder, "store")
    aside = Path.join(folder, "aside")

    {:ok, relate} =
      RecsService.RelateProcess.start_link(bin: RecsService.Config.relate_bin(), store: store, name: nil, ends_by_kill: true)

    os_pid = RecsService.RelateProcess.os_pid(relate)
    on_exit(fn -> System.cmd("kill", ["-KILL", to_string(os_pid)], stderr_to_stdout: true) end)
    :ok = File.rename(store, aside)

    Process.exit(relate, :kill)

    assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
    refute File.exists?(store), "nothing is made at the old path"
  end

  defp script!(lines) do
    script = Path.join(make_folder!("recs-test-by-kill-script"), "relate")
    File.write!(script, "#!/bin/sh\n" <> lines <> "\n")
    File.chmod!(script, 0o755)
    script
  end

  defp ended_by_kill!(bin, store) do
    {:ok, relate} = RecsService.RelateProcess.start_link(bin: bin, store: store, name: nil, ends_by_kill: true)
    on_exit(fn -> for pid <- relate_serves(store), do: System.cmd("kill", ["-KILL", pid], stderr_to_stdout: true) end)
    relate
  end

  for signal <- ["TERM", "INT", "HUP"], reached <- ["relate serve alone", "each process started with it"] do
    # BR-249: Starting the records service loses no record change
    # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
    # docs/knowledge-base/relate-serve-with-mcp-stdio-beside-bolt-ends-as-its-standard-input-closes-and-sigterm-then-ends-it-with-no-shutdown.org: relate serve with --mcp stdio beside --bolt ends as its standard input closes, and SIGTERM then ends it with no shutdown
    test "a relate serve ended by kill writes nothing at its old path where SIG#{signal} reaches #{reached}" do
      Process.flag(:trap_exit, true)
      folder = make_folder!("recs-test-by-kill-signalled")
      store = Path.join(folder, "store")
      relate = ended_by_kill!(RecsService.Config.relate_bin(), store)
      started = relate_serves(store)
      :ok = File.rename(store, Path.join(folder, "aside"))

      reached =
        if unquote(reached) == "relate serve alone",
          do: Enum.filter(started, &(File.read_link!("/proc/#{&1}/exe") == Path.expand(RecsService.Config.relate_bin()))),
          else: started

      assert reached != [], "a process is there to signal"
      {_, 0} = System.cmd("kill", ["-" <> unquote(signal) | reached])
      Process.sleep(300)
      Process.exit(relate, :kill)

      assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
      refute File.exists?(store), "nothing is made at the old path"
    end
  end

  # BR-256 §3: However the service ends, nothing it started still holds its records store
  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
  test "a relate serve ended by kill, run by a relate binary that is a script and waits for it, is gone once its RelateProcess has stopped" do
    store = Path.join(make_folder!("recs-test-by-kill-no-exec"), "store")
    script = script!("#{RecsService.Config.relate_bin()} \"$@\"")

    for _ <- 1..5 do
      :ok = GenServer.stop(ended_by_kill!(script, store))

      assert relate_serves(store) == [], "no relate serve holds the records store"
      assert {:ok, :ok} = RecsService.RelateProcess.with_store(store, fn _ -> :ok end), "the records store opens at once"
    end
  end

  # UI-143: The reply the service gives when a start fails
  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
  test "a relate serve ended by kill that says nothing is refused as one that cannot be run, where LC_ALL names a locale that is not there" do
    Process.flag(:trap_exit, true)
    script = script!("[ \"$1\" = --version ] && echo relate\nexit 3")
    store = Path.join(make_folder!("recs-test-by-kill-locale"), "store")
    before = System.get_env("LC_ALL")
    on_exit(fn -> if before, do: System.put_env("LC_ALL", before), else: System.delete_env("LC_ALL") end)
    System.put_env("LC_ALL", "xx_XX.UTF-8")

    assert {:error, {%ArgumentError{message: message}, _}} =
             RecsService.RelateProcess.start_link(bin: script, store: store, name: nil, ends_by_kill: true)

    assert message == "relate binary cannot be run: " <> script
  end

  # BR-256: However the service ends, nothing it started still holds its records store
  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
  test "a relate serve ended by kill whose processes are all stopped is ended by a kill that takes a process group only after --" do
    folder = make_folder!("recs-test-by-kill-kill")
    refused = Path.join(folder, "refused")
    called = Path.join(folder, "called")
    store = Path.join(folder, "store")
    real = System.find_executable("kill")
    path = System.get_env("PATH")

    File.write!(Path.join(folder, "kill"), """
    #!/bin/sh
    echo "$*" >> #{called}
    case "$2" in -*[0-9]*) echo "$*" >> #{refused}; exit 64;; esac
    exec #{real} "$@"
    """)

    File.chmod!(Path.join(folder, "kill"), 0o755)
    relate = ended_by_kill!(RecsService.Config.relate_bin(), store)
    os_pid = RecsService.RelateProcess.os_pid(relate)
    {_, 0} = System.cmd(real, ["-STOP" | relate_serves(store)])
    on_exit(fn -> System.put_env("PATH", path) end)
    System.put_env("PATH", folder <> ":" <> path)

    :ok = GenServer.stop(relate)

    refute File.exists?(refused), "no process group is given without -- before it"
    calls = called |> File.read!() |> String.split("\n", trim: true) |> Enum.uniq()
    assert calls == ["-0 -- -#{os_pid}", "-KILL -- -#{os_pid}"], "the process group is asked for, then killed"
    assert relate_serves(store) == [], "no relate serve holds the records store"
  end

  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
  test "what kill is given names one process or one process group, and is refused for an id that would reach any other" do
    assert RecsService.RelateProcess.kill_args("KILL", 1234, false) == ["-KILL", "--", "1234"]
    assert RecsService.RelateProcess.kill_args("KILL", 1234, true) == ["-KILL", "--", "-1234"]

    for id <- [0, 1, -1, "1234"], group? <- [true, false] do
      assert_raise FunctionClauseError, fn -> RecsService.RelateProcess.kill_args("KILL", id, group?) end
    end
  end

  defp address_port!(address) do
    assert [_, port] = Regex.run(~r{\Abolt://127\.0\.0\.1:(\d+)\z}, address), "the address is of the form bolt://127.0.0.1:PORT"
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
    assert {:ok, socket} = :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false]), "a connection to the address is accepted"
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

  test "the child spec allows the shutdown its terminate can take" do
    assert %{shutdown: 12_000} = RecsService.RelateProcess.child_spec([])
  end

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
    assert RecsService.RelateProcess.while_held(store, done.(store)) == {:ok, :done}, "the holding gives what its function gave, :done, where it is to end its relate serve by the close of its standard input"

    store = Path.join(make_folder!("recs-test-killed-while-held"), "store")
    assert RecsService.RelateProcess.while_held(store, done.(store), ends_by_kill: true) == {:ok, :done}, "the holding gives what its function gave, :done, where it is to end its relate serve by kill"
  end
end
