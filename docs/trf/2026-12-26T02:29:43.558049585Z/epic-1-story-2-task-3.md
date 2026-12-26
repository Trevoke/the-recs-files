---
carried-out: 974f8df63ab48bd7798150cd513f6cb0dd06da73
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-2-task-3.md
       mkdir -p $P/home $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The tests, in service/test/recs_service/start_test.exs, for `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own`, "has it start the service from an expression", `UC-249 §1a, §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inference 335. `difference 1 | git apply`: the service answers where that expression starts it, and one stopped while what it rests on starts, before any code of its own ran until now, says that it was stopped first.

       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index d1dae5c..5fd2f24 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -822,6 +822,41 @@ defmodule RecsService.StartTest do
            end
          end
        
       +  # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +  # UC-249 §4: Start the records service
       +  test "the service started as its binary starts it answers, and a SIGTERM then ends it with 0" do
       +    begun = begin_service(%{}, nil, starting: "RecsService.Start.binary()")
       +    assert {:answering, _} = await_started(begun)
       +    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])
       +
       +    ended = ended!(begun)
       +    assert ended.status == 0, "the service ends with exit status 0"
       +    assert ended.stderr == "", "nothing is written to standard error"
       +  end
       +
       +  # UC-249 §1a, §1a1: Start the records service
       +  # UI-143 §4: The reply the service gives when a start fails
       +  # IO-185 §1: Exit status and stream of a start that fails
       +  test "a start by its binary that gets a SIGTERM as what the service rests on starts ends 1 and says that it was stopped first, that line alone" do
       +    starting = """
       +    defmodule StopsItself do
       +      use Application
       +
       +      def start(_, _) do
       +        {_, 0} = System.cmd("kill", ["-TERM", System.pid()])
       +        Process.sleep(:infinity)
       +      end
       +    end
       +
       +    {:ok, [{:application, name, held}]} = :file.consult(:code.where_is_file(~c"recs_service.app"))
       +    :ok = :application.load({:application, :stops_itself, [mod: {StopsItself, []}, applications: [:elixir]]})
       +    :ok = :application.load({:application, name, Keyword.update!(held, :applications, &(&1 ++ [:stops_itself]))})
       +    RecsService.Start.binary()
       +    """
       +
       +    assert assert_refused(run_service(%{}, nil, starting: starting)) == @stopped_first
       +  end
       +
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          test "a start that has failed and gets a SIGTERM before it says why ends 1 and says why, that line alone" do

2. For `BR-242 §1: Code is written only after a failing test of it`: `(cd service && own_network mix test test/recs_service/start_test.exs:$(grep -n 'as its binary starts it answers' test/recs_service/start_test.exs | cut -d: -f1):$(grep -n 'a start by its binary that gets' test/recs_service/start_test.exs | cut -d: -f1))` gives 2 tests, 2 failures: RecsService.Start.binary/0 is undefined.
3. The code: `difference 3 | git apply`. The first line of binary/0 has the VM hand a SIGTERM to RecsService.Start, which needs nothing of Elixir's started; start_link/2 takes it away once its own is there.

       diff --git a/service/lib/recs_service/start.ex b/service/lib/recs_service/start.ex
       index a7c9c98..93e3b95 100644
       --- a/service/lib/recs_service/start.ex
       +++ b/service/lib/recs_service/start.ex
       @@ -1,5 +1,27 @@
        defmodule RecsService.Start do
       +  @behaviour :gen_event
       +
          @quiet_until_started :recs_service_start
       +  @stopped_first "it was stopped first"
       +
       +  # ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own
       +  def binary do
       +    :ok = :gen_event.add_handler(:erl_signal_server, __MODULE__, [])
       +    {:ok, _} = Application.ensure_all_started(:recs_service, :permanent)
       +  end
       +
       +  @impl :gen_event
       +  def init(_), do: {:ok, []}
       +
       +  # UC-249 §1a, §1a1: Start the records service
       +  # UI-143 §4: The reply the service gives when a start fails
       +  # IO-185 §1: Exit status and stream of a start that fails
       +  @impl :gen_event
       +  def handle_event(:sigterm, _), do: end_start(@stopped_first)
       +  def handle_event(_, state), do: {:ok, state}
       +
       +  @impl :gen_event
       +  def handle_call(_, state), do: {:ok, :ok, state}
        
          # UC-249 §1a, §1a1, §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
       @@ -7,7 +29,8 @@ defmodule RecsService.Start do
          # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
          # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
          def start_link(children, opts) do
       -    {:ok, stopped} = System.trap_signal(:sigterm, fn -> end_start("it was stopped first") end)
       +    {:ok, stopped} = System.trap_signal(:sigterm, fn -> end_start(@stopped_first) end)
       +    :gen_event.delete_handler(:erl_signal_server, __MODULE__, [])
            :logger.add_primary_filter(@quiet_until_started, {&quiet/2, self()})
        
            result =

4. After the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd service && own_network mix test test/recs_service/start_test.exs)` gives 66 tests, 0 failures, in about two minutes, and `(cd service && own_network mix compile --force 2>&1 | grep -A3 'recs_service/')` shows no warning.
5. `git status --short` names service/lib/recs_service/start.ex and service/test/recs_service/start_test.exs, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: an expression starts it, and says that it was stopped first from its first line on (ADR-208, UC-249)
