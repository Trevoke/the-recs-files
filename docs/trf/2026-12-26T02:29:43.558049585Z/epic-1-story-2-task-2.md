---
carried-out: 3276c5d5eddabedb8ab1f6caa9c3648316e252b7
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-2-task-2.md
       mkdir -p $P/home $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The tests, in service/test/recs_service/, for `ADR-170 §Context: Write the records service in Elixir`, "nothing else installed to run it", and `BR-256: However the service ends, nothing it started still holds its records store`; from inference 334. `difference 1 | git apply`: one in start_test.exs stops a service whose PATH holds no kill, and in relate_process_test.exs the arguments of kill take the form of POSIX.1-2024, `-s NAME`, which every shell's own kill reads with `--` after it. The kill that was put on the PATH there, to see what it was given, goes with the program.

       diff --git a/service/test/recs_service/relate_process_test.exs b/service/test/recs_service/relate_process_test.exs
       index df794b7..09d6f00 100644
       --- a/service/test/recs_service/relate_process_test.exs
       +++ b/service/test/recs_service/relate_process_test.exs
       @@ -226,40 +226,20 @@ defmodule RecsService.RelateProcessTest do
        
          # BR-256: However the service ends, nothing it started still holds its records store
          # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
       -  test "a relate serve ended by kill whose processes are all stopped is ended by a kill that takes a process group only after --" do
       -    folder = make_folder!("recs-test-by-kill-kill")
       -    refused = Path.join(folder, "refused")
       -    called = Path.join(folder, "called")
       -    store = Path.join(folder, "store")
       -    real = System.find_executable("kill")
       -    path = System.get_env("PATH")
       -
       -    File.write!(Path.join(folder, "kill"), """
       -    #!/bin/sh
       -    echo "$*" >> #{called}
       -    case "$2" in -*[0-9]*) echo "$*" >> #{refused}; exit 64;; esac
       -    exec #{real} "$@"
       -    """)
       -
       -    File.chmod!(Path.join(folder, "kill"), 0o755)
       +  test "a relate serve ended by kill whose processes are all stopped is ended" do
       +    store = Path.join(make_folder!("recs-test-by-kill-kill"), "store")
            relate = ended_by_kill!(RecsService.Config.relate_bin(), store)
       -    os_pid = RecsService.RelateProcess.os_pid(relate)
       -    {_, 0} = System.cmd(real, ["-STOP" | relate_serves(store)])
       -    on_exit(fn -> System.put_env("PATH", path) end)
       -    System.put_env("PATH", folder <> ":" <> path)
       +    {_, 0} = System.cmd("kill", ["-STOP" | relate_serves(store)])
        
            :ok = GenServer.stop(relate)
        
       -    refute File.exists?(refused), "no process group is given without -- before it"
       -    calls = called |> File.read!() |> String.split("\n", trim: true) |> Enum.uniq()
       -    assert calls == ["-0 -- -#{os_pid}", "-KILL -- -#{os_pid}"], "the process group is asked for, then killed"
            assert relate_serves(store) == [], "no relate serve holds the records store"
          end
        
          # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
          test "what kill is given names one process or one process group, and is refused for an id that would reach any other" do
       -    assert RecsService.RelateProcess.kill_args("KILL", 1234, false) == ["-KILL", "--", "1234"]
       -    assert RecsService.RelateProcess.kill_args("KILL", 1234, true) == ["-KILL", "--", "-1234"]
       +    assert RecsService.RelateProcess.kill_args("KILL", 1234, false) == ["-s", "KILL", "--", "1234"]
       +    assert RecsService.RelateProcess.kill_args("KILL", 1234, true) == ["-s", "KILL", "--", "-1234"]
        
            for id <- [0, 1, -1, "1234"], group? <- [true, false] do
              assert_raise FunctionClauseError, fn -> RecsService.RelateProcess.kill_args("KILL", id, group?) end
       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 1e46771..d1dae5c 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -875,6 +875,21 @@ defmodule RecsService.StartTest do
            assert ended.stderr == "", "nothing is written to standard error"
          end
        
       +  # ADR-170 §Context: Write the records service in Elixir
       +  # BR-256: However the service ends, nothing it started still holds its records store
       +  test "on a machine that holds no kill program a stopped service waits for the relate serve it started to end" do
       +    path = make_folder!("recs-test-path")
       +    for tool <- ~w(sh basename dirname sed), do: File.ln_s!(System.find_executable(tool), Path.join(path, tool))
       +
       +    begun = begin_service(%{"PATH" => path})
       +    assert {:answering, _} = await_started(begun)
       +    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])
       +
       +    ended = ended!(begun)
       +    assert ended.status == 0, "the service ends with exit status 0"
       +    refute ended.stdout =~ "terminating", "no part of the service fails as it is stopped, and it said #{ended.stdout}"
       +  end
       +
          # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
          # UC-249 §4: Start the records service
          test "a service killed once it answers leaves no relate serve, and a second service answers on the records store", %{store: store, writer: writer} do

2. For `BR-242 §1: Code is written only after a failing test of it`: `(cd service && own_network mix test test/recs_service/start_test.exs test/recs_service/relate_process_test.exs)` gives 87 tests, 2 failures, in about two minutes: "on a machine that holds no kill program", with `** (stop) :enoent`, and "what kill is given names one process".
3. The code: `difference 3 | git apply`. The service sends its signals by the kill of /bin/sh, which it starts already.

       diff --git a/service/lib/recs_service/relate_process.ex b/service/lib/recs_service/relate_process.ex
       index a5db3c2..7cfb93b 100644
       --- a/service/lib/recs_service/relate_process.ex
       +++ b/service/lib/recs_service/relate_process.ex
       @@ -239,11 +239,13 @@ defmodule RecsService.RelateProcess do
            :ok
          end
        
       -  defp signal(name, %{os_pid: os_pid, group?: group?}), do: System.cmd("kill", kill_args(name, os_pid, group?), stderr_to_stdout: true)
       +  # ADR-170 §Context: Write the records service in Elixir
       +  defp signal(name, %{os_pid: os_pid, group?: group?}),
       +    do: System.cmd("/bin/sh", ["-c", ~s(kill "$@"), "sh" | kill_args(name, os_pid, group?)], stderr_to_stdout: true)
        
          # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
          def kill_args(name, os_pid, group?) when is_integer(os_pid) and os_pid > 1,
       -    do: ["-" <> name, "--", if(group?, do: "-#{os_pid}", else: "#{os_pid}")]
       +    do: ["-s", name, "--", if(group?, do: "-#{os_pid}", else: "#{os_pid}")]
        
          defp gone?(state, tries) do
            case signal("0", state) do

4. After the last change, for `BR-241: Work is reported done only on checks run after its last change`: the command of step 2 gives 87 tests, 0 failures.
5. `git status --short` names service/lib/recs_service/relate_process.ex, service/test/recs_service/relate_process_test.exs and service/test/recs_service/start_test.exs, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: it stops its relate serve on a machine that holds no kill program (ADR-170, BR-256)
