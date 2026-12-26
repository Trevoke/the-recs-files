---
carried-out: fff5e780463539b6f1c38c3921c50f219721bcac
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T20:01:16.897916045Z/epic-1-story-1-task-2.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       step() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan; }
       difference() { step $1 | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

The tests run in parts at once, each with a network, a HOME, a TMPDIR and a _build of its own; the longest file is run by its tests' lines, half and half, and whole_suite leaves out no test:

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && rm -rf "${P:?}/$1/_build" && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       sums() { tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt | awk '{ t += $1; f += $3 } END { print t " tests in all, " f " failures" }'; }
       whole_suite() { part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait; sums; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there; and `(cd service && MIX_ENV=test own_network mix compile)` ends 0. A run that takes more than two minutes goes in the background, its output to a file of $P.

What goes is the option ends_by_kill of RelateProcess, and what only it reaches: the shell that ends relate serve by SIGKILL, and a signal given to a process group. It was there so that a relate serve whose records store had been renamed wrote nothing at the old path as it ended; `BR-270: A start reads the copy only where the records store is missing` has no start replace a records store that is held. `git grep -n ends_by_kill -- service recs_db` names service/lib/recs_service/relate_process.ex and service/test/recs_service/relate_process_test.exs alone. Each caller asks without it: service.ex, for the relate serve the service runs on; copy.ex, which holds a clone and renames it only once that holding has ended; and with_store, of the two tasks of service/lib/mix/tasks/ and of the tests.

What stays, as `BR-256: However the service ends, nothing it started still holds its records store` and `BR-263: A running service that cannot come back ends, and says why` still need it:
- relate serve ends as its standard input closes, by --mcp stdio, however the service ends;
- stop_os_process waits until the process is gone, and ends it by SIGKILL where it does not end: a relate serve that hangs is ended so, and the next one can open the records store;
- kill_args, for one process, which refuses an id that would reach any other;
- runs?, which copy.ex asks where relate clone says nothing.

1. The tests, for `BR-256: However the service ends, nothing it started still holds its records store` and `UC-261 §4a: Start the records service`. `difference 1 | git apply`. Nine go: the records store renamed onto the old path; nothing written once the RelateProcess is killed; the six of SIGTERM, SIGINT and SIGHUP; and the locale, which only the shell reads. Two go over to the relate serve every caller has: one run by a script that waits for it, and one that does not end as its standard input closes. `(cd service && own_network mix test test/recs_service/relate_process_test.exs)` gives 14 tests, 1 failure, that of what kill is given, as kill_args/2 is not there; the two pass already, as they show that the way that stays holds to the rule.

       diff --git a/service/test/recs_service/relate_process_test.exs b/service/test/recs_service/relate_process_test.exs
       index a4a04b54ba0686ec9384e31c5b05fbd537a9345a..510c6bc4661457275dd6135d39b22cd7d5ab34c5 100644
       --- a/service/test/recs_service/relate_process_test.exs
       +++ b/service/test/recs_service/relate_process_test.exs
       @@ -49,7 +49,7 @@ defmodule RecsService.RelateProcessTest do
            File.write!(script, "#!/bin/sh\necho $$ > #{pid_file}\nexec sleep 300\n")
            File.chmod!(script, 0o755)
        
       -    # UC-251 §4a: Start the records service
       +    # UC-261 §4a: Start the records service
            assert {:error, {:relate_serve_did_not_start, ""}} =
                     RecsService.RelateProcess.start_link(
                       bin: script,
       @@ -74,7 +74,7 @@ defmodule RecsService.RelateProcessTest do
            dir = make_folder!(name)
            assert File.dir?(dir), "the folder is there while the test runs"
        
       -    # UC-251 §4a: Start the records service
       +    # UC-261 §4a: Start the records service
            assert {:error, {%ArgumentError{}, _}} =
                     RecsService.RelateProcess.start_link(
                       bin: Path.join(dir, "no-relate"),
       @@ -96,153 +96,46 @@ defmodule RecsService.RelateProcessTest do
            assert os_process_gone?(os_pid), "the relate serve is gone within 5 seconds"
          end
        
       -  defp store_beside_other!(folder) do
       -    store = Path.join(folder, "store")
       -    other = Path.join(folder, "other")
       -    {:ok, :ok} = RecsService.RelateProcess.with_store(store, fn _ -> :ok end)
       -    {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["clone", store, other], stderr_to_stdout: true)
       -
       -    {:ok, _} =
       -      RecsService.RelateProcess.with_store(other, fn conn ->
       -        rows!(conn, "MERGE (k:Clock {id: 'recs'}) SET k.last = datetime('2027-01-01T00:00:00Z')")
       -      end)
       -
       -    {store, other}
       -  end
       -
       -  # BR-249: Starting the records service loses no record change
       -  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
       -  test "a relate serve ended by kill leaves the records store renamed onto its old path as it was" do
       -    folder = make_folder!("recs-test-by-kill")
       -    {store, other} = store_beside_other!(folder)
       -    aside = Path.join(folder, "aside")
       -    before = File.read!(Path.join(other, "manifest.json"))
       -
       -    assert {:ok, :ok} =
       -             RecsService.RelateProcess.while_held(
       -               store,
       -               fn _ ->
       -                 :ok = File.rename(store, aside)
       -                 :ok = File.rename(other, store)
       -               end,
       -               ends_by_kill: true
       -             )
       -
       -    assert File.read!(Path.join(store, "manifest.json")) == before, "the manifest.json at the old path is byte for byte what it was"
       -    assert {:ok, :ok} = RecsService.RelateProcess.with_store(aside, fn _ -> :ok end), "the records store set aside still opens"
       -  end
       -
       -  # BR-249: Starting the records service loses no record change
       -  # BR-256: However the service ends, nothing it started still holds its records store
       -  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
       -  test "a relate serve ended by kill is gone, and writes nowhere, once its RelateProcess is killed" do
       -    Process.flag(:trap_exit, true)
       -    folder = make_folder!("recs-test-by-kill-killed")
       -    store = Path.join(folder, "store")
       -    aside = Path.join(folder, "aside")
       -
       -    {:ok, relate} =
       -      RecsService.RelateProcess.start_link(bin: RecsService.Config.relate_bin(), store: store, name: nil, ends_by_kill: true)
       -
       -    os_pid = RecsService.RelateProcess.os_pid(relate)
       -    on_exit(fn -> System.cmd("kill", ["-KILL", to_string(os_pid)], stderr_to_stdout: true) end)
       -    :ok = File.rename(store, aside)
       -
       -    Process.exit(relate, :kill)
       -
       -    assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
       -    refute File.exists?(store), "nothing is made at the old path"
       -  end
       -
       -  defp script!(lines) do
       -    script = Path.join(make_folder!("recs-test-by-kill-script"), "relate")
       -    File.write!(script, "#!/bin/sh\n" <> lines <> "\n")
       -    File.chmod!(script, 0o755)
       -    script
       -  end
       -
       -  defp ended_by_kill!(bin, store) do
       -    {:ok, relate} = RecsService.RelateProcess.start_link(bin: bin, store: store, name: nil, ends_by_kill: true)
       +  defp relate_serve!(bin, store) do
       +    {:ok, relate} = RecsService.RelateProcess.start_link(bin: bin, store: store, name: nil)
            on_exit(fn -> for pid <- relate_serves(store), do: System.cmd("kill", ["-KILL", pid], stderr_to_stdout: true) end)
            relate
          end
        
       -  for signal <- ["TERM", "INT", "HUP"], reached <- ["relate serve alone", "each process started with it"] do
       -    # BR-249: Starting the records service loses no record change
       -    # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
       -    # docs/knowledge-base/relate-serve-with-mcp-stdio-beside-bolt-ends-as-its-standard-input-closes-and-sigterm-then-ends-it-with-no-shutdown.org: relate serve with --mcp stdio beside --bolt ends as its standard input closes, and SIGTERM then ends it with no shutdown
       -    test "a relate serve ended by kill writes nothing at its old path where SIG#{signal} reaches #{reached}" do
       -      Process.flag(:trap_exit, true)
       -      folder = make_folder!("recs-test-by-kill-signalled")
       -      store = Path.join(folder, "store")
       -      relate = ended_by_kill!(RecsService.Config.relate_bin(), store)
       -      started = relate_serves(store)
       -      :ok = File.rename(store, Path.join(folder, "aside"))
       -
       -      reached =
       -        if unquote(reached) == "relate serve alone",
       -          do: Enum.filter(started, &(File.read_link!("/proc/#{&1}/exe") == Path.expand(RecsService.Config.relate_bin()))),
       -          else: started
       -
       -      assert reached != [], "a process is there to signal"
       -      {_, 0} = System.cmd("kill", ["-" <> unquote(signal) | reached])
       -      Process.sleep(300)
       -      Process.exit(relate, :kill)
       -
       -      assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
       -      refute File.exists?(store), "nothing is made at the old path"
       -    end
       -  end
       -
          # BR-256 §3: However the service ends, nothing it started still holds its records store
       -  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
       -  test "a relate serve ended by kill, run by a relate binary that is a script and waits for it, is gone once its RelateProcess has stopped" do
       -    store = Path.join(make_folder!("recs-test-by-kill-no-exec"), "store")
       -    script = script!("#{RecsService.Config.relate_bin()} \"$@\"")
       -
       -    for _ <- 1..5 do
       -      :ok = GenServer.stop(ended_by_kill!(script, store))
       -
       -      assert relate_serves(store) == [], "no relate serve holds the records store"
       -      assert {:ok, :ok} = RecsService.RelateProcess.with_store(store, fn _ -> :ok end), "the records store opens at once"
       -    end
       -  end
       -
       -  # UI-143: The reply the service gives when a start fails
       -  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
       -  test "a relate serve ended by kill that says nothing is refused as one that cannot be run, where LC_ALL names a locale that is not there" do
       +  # docs/knowledge-base/relate-serve-with-mcp-stdio-beside-bolt-ends-as-its-standard-input-closes-and-sigterm-then-ends-it-with-no-shutdown.org: relate serve with --mcp stdio beside --bolt ends as its standard input closes, and SIGTERM then ends it with no shutdown
       +  test "a relate serve run by a relate binary that is a script and waits for it is gone once its RelateProcess has stopped or is killed" do
            Process.flag(:trap_exit, true)
       -    script = script!("[ \"$1\" = --version ] && echo relate\nexit 3")
       -    store = Path.join(make_folder!("recs-test-by-kill-locale"), "store")
       -    before = System.get_env("LC_ALL")
       -    on_exit(fn -> if before, do: System.put_env("LC_ALL", before), else: System.delete_env("LC_ALL") end)
       -    System.put_env("LC_ALL", "xx_XX.UTF-8")
       +    dir = make_folder!("recs-test-no-exec")
       +    {script, store} = {Path.join(dir, "relate"), Path.join(dir, "store")}
       +    File.write!(script, "#!/bin/sh\n#{RecsService.Config.relate_bin()} \"$@\"\n")
       +    File.chmod!(script, 0o755)
        
       -    assert {:error, {%ArgumentError{message: message}, _}} =
       -             RecsService.RelateProcess.start_link(bin: script, store: store, name: nil, ends_by_kill: true)
       +    for {said, stop} <- [{"stopped", &GenServer.stop/1}, {"killed", &Process.exit(&1, :kill)}] do
       +      stop.(relate_serve!(script, store))
        
       -    assert message == "relate binary cannot be run: " <> script
       +      assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds, once it is #{said}"
       +      assert {:ok, :ok} = RecsService.RelateProcess.with_store(store, fn _ -> :ok end), "the records store opens, once it is #{said}"
       +    end
          end
        
          # BR-256: However the service ends, nothing it started still holds its records store
       -  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
       -  test "a relate serve ended by kill whose processes are all stopped is ended" do
       -    store = Path.join(make_folder!("recs-test-by-kill-kill"), "store")
       -    relate = ended_by_kill!(RecsService.Config.relate_bin(), store)
       +  test "a relate serve that does not end as its standard input closes is ended" do
       +    store = Path.join(make_folder!("recs-test-stopped"), "store")
       +    relate = relate_serve!(RecsService.Config.relate_bin(), store)
            {_, 0} = System.cmd("kill", ["-STOP" | relate_serves(store)])
        
       -    :ok = GenServer.stop(relate)
       +    :ok = GenServer.stop(relate, :normal, 12_000)
        
            assert relate_serves(store) == [], "no relate serve holds the records store"
          end
        
          # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
       -  test "what kill is given names one process or one process group, and is refused for an id that would reach any other" do
       -    assert RecsService.RelateProcess.kill_args("KILL", 1234, false) == ["-s", "KILL", "--", "1234"]
       -    assert RecsService.RelateProcess.kill_args("KILL", 1234, true) == ["-s", "KILL", "--", "-1234"]
       +  test "what kill is given names one process, and is refused for an id that would reach any other" do
       +    assert RecsService.RelateProcess.kill_args("KILL", 1234) == ["-s", "KILL", "--", "1234"]
        
       -    for id <- [0, 1, -1, "1234"], group? <- [true, false] do
       -      assert_raise FunctionClauseError, fn -> RecsService.RelateProcess.kill_args("KILL", id, group?) end
       +    for id <- [0, 1, -1, "1234"] do
       +      assert_raise FunctionClauseError, fn -> RecsService.RelateProcess.kill_args("KILL", id) end
            end
          end
        
       @@ -316,9 +209,6 @@ defmodule RecsService.RelateProcessTest do
            end
        
            store = Path.join(make_folder!("recs-test-killed-while-held"), "store")
       -    assert RecsService.RelateProcess.while_held(store, done.(store)) == {:ok, :done}, "the holding gives what its function gave, :done, where it is to end its relate serve by the close of its standard input"
       -
       -    store = Path.join(make_folder!("recs-test-killed-while-held"), "store")
       -    assert RecsService.RelateProcess.while_held(store, done.(store), ends_by_kill: true) == {:ok, :done}, "the holding gives what its function gave, :done, where it is to end its relate serve by kill"
       +    assert RecsService.RelateProcess.while_held(store, done.(store)) == {:ok, :done}, "the holding gives what its function gave, :done"
          end
        end

2. The option goes, for the same records. `difference 2 | git apply`. The command of step 1 gives 14 tests, 0 failures.

       diff --git a/service/lib/recs_service/relate_process.ex b/service/lib/recs_service/relate_process.ex
       index 902c8356362308ac35d7eafe704608f4ac9f6643..8561949f7e52b5e27da5a086ff66391662b9126d 100644
       --- a/service/lib/recs_service/relate_process.ex
       +++ b/service/lib/recs_service/relate_process.ex
       @@ -29,11 +29,11 @@ defmodule RecsService.RelateProcess do
            end
          end
        
       -  def while_held(store, fun, opts \\ []) do
       +  def while_held(store, fun) do
            trapping = Process.flag(:trap_exit, true)
        
            try do
       -      case start_link([bin: RecsService.Config.relate_bin(), bin_as_given: RecsService.Config.relate_bin_as_given(), store: store, name: nil] ++ opts) do
       +      case start_link(bin: RecsService.Config.relate_bin(), bin_as_given: RecsService.Config.relate_bin_as_given(), store: store, name: nil) do
                {:ok, relate} -> {:ok, with_connection(relate, fun)}
                {:error, _} = refused -> refused
              end
       @@ -85,15 +85,6 @@ defmodule RecsService.RelateProcess do
              else: "relate serve did not start: #{output}"
          end
        
       -  # BR-256: However the service ends, nothing it started still holds its records store
       -  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
       -  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
       -  @killed_as_input_closes """
       -  trap '' HUP INT TERM
       -  exec 3<&0 2>/dev/null
       -  { { while read -r _; do :; done; kill -KILL 0; } <&3 & } | "$@" 2>&1 3<&-
       -  """
       -
          # docs/knowledge-base/system-cmd-raises-for-a-program-that-is-missing-or-not-executable-and-gives-only-an-exit-status-for-one-the-system-cannot-run.org: System.cmd raises for a program that is missing or not executable, and gives only an exit status for one the system cannot run
          def runs?(bin), do: not match?({"", status} when status != 0, run(bin, ["--version"]))
        
       @@ -117,26 +108,18 @@ defmodule RecsService.RelateProcess do
            # docs/knowledge-base/relate-serve-with-mcp-stdio-beside-bolt-ends-as-its-standard-input-closes-and-sigterm-then-ends-it-with-no-shutdown.org: relate serve with --mcp stdio beside --bolt ends as its standard input closes, and SIGTERM then ends it with no shutdown
            args = ["serve", "--database", RecsService.Copy.folder_of(store), "--bolt", "0", "--mcp", "stdio", "--auth", "none"]
        
       -    ends_by_kill = Keyword.get(opts, :ends_by_kill, false)
       -    if ends_by_kill and not runs?(bin), do: raise(ArgumentError, "relate binary cannot be run: #{named}")
       -
       -    {program, program_args, env} =
       -      if ends_by_kill,
       -        do: {"/bin/sh", ["-c", @killed_as_input_closes, "sh", bin | args], [{"LC_ALL", "C"}]},
       -        else: {bin, args, []}
       -
            # BR-267 §1: The service has Relate report no usage metrics
       -    env = for {name, value} <- [@no_usage_metrics | env], do: {String.to_charlist(name), String.to_charlist(value)}
       +    env = for {name, value} <- [@no_usage_metrics], do: {String.to_charlist(name), String.to_charlist(value)}
        
            os_port =
              try do
       -        Port.open({:spawn_executable, program}, [:binary, :exit_status, :stderr_to_stdout, args: program_args, env: env])
       +        Port.open({:spawn_executable, bin}, [:binary, :exit_status, :stderr_to_stdout, args: args, env: env])
              rescue
                ErlangError -> raise ArgumentError, "relate binary cannot be run: #{named}"
              end
        
            os_pid = with {:os_pid, os_pid} <- Port.info(os_port, :os_pid), do: os_pid
       -    state = %{port: os_port, os_pid: os_pid, group?: ends_by_kill, output: "", exit_status: nil, address: nil}
       +    state = %{port: os_port, os_pid: os_pid, output: "", exit_status: nil, address: nil}
        
            case await_listening(state, Keyword.get(opts, :tries, 100)) do
              {:ok, state} ->
       @@ -249,12 +232,10 @@ defmodule RecsService.RelateProcess do
          end
        
          # ADR-170 §Context: Write the records service in Elixir
       -  defp signal(name, %{os_pid: os_pid, group?: group?}),
       -    do: System.cmd("/bin/sh", ["-c", ~s(kill "$@"), "sh" | kill_args(name, os_pid, group?)], stderr_to_stdout: true)
       +  defp signal(name, %{os_pid: os_pid}), do: System.cmd("/bin/sh", ["-c", ~s(kill "$@"), "sh" | kill_args(name, os_pid)], stderr_to_stdout: true)
        
          # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
       -  def kill_args(name, os_pid, group?) when is_integer(os_pid) and os_pid > 1,
       -    do: ["-s", name, "--", if(group?, do: "-#{os_pid}", else: "#{os_pid}")]
       +  def kill_args(name, os_pid) when is_integer(os_pid) and os_pid > 1, do: ["-s", name, "--", "#{os_pid}"]
        
          defp gone?(state, tries) do
            case signal("0", state) do

3. For `BR-241: Work is reported done only on checks run after its last change`: `(cd service && own_network mix compile --force --warnings-as-errors)` ends 0; `git grep -nE 'ends_by_kill|killed_as_input|group\?' -- service` gives nothing; and `whole_suite` gives "819 tests in all, 0 failures", in about four minutes: the 828 before, less the nine. Among them are those that kill a service, or a start of it, and look for the relate serve: in start_test.exs and start_copy_test.exs. A test that depends on timing and fails there is run alone once before it is called a failure. recs_db/ is not changed.
4. `git status --short` names service/lib/recs_service/relate_process.ex and service/test/recs_service/relate_process_test.exs, and nothing else in service/. Delete P, by its name, in a command of its own. Commit the two files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: a relate serve is ended one way, and the one for a records store renamed while it is held goes (BR-256, BR-270)
