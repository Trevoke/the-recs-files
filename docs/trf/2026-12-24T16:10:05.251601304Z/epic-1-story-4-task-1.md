---
carried-out: 445d4c174d2880e321b7d1ed0058111c8c7d60b6
---
Every command is run in bash, with no history kept, from service/ of the worktree, on the branch trf-2026-12-23-place-epic-2, once user story 3 is carried out, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is outside any copy of the repository. No start may land on port 4790 of the machine, where the system's own service is, so every run of tests and every start is made in a network of its own, which reaches no port of the machine's: `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. Signal nothing but by the exact process id of what you started. The commands are

       unset HISTFILE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       line() { grep -n "test \"$2" test/recs_service/$1 | cut -d: -f1; }
       start_test() { echo test/recs_service/start_test.exs:$(line start_test.exs "$1"); }
       new_tests() { own_network mix test $(start_test "a start that gets a SIGTERM as relate serve") $(start_test "a start that gets a SIGTERM before it finds") $(start_test "a start that has failed and gets") $(start_test "a service that gets a SIGTERM once") $(start_test "what a part of the service logs") test/recs_service/start_copy_test.exs:$(line start_copy_test.exs "a start that gets a SIGTERM as the copy"); }

   "The new tests" are run by `new_tests`, in about 6 seconds.

1. In service/test/support/relate_case.ex, begin_service starts what a test gives it in place of the whole service, relate_held_at! makes a relate binary that says it is there and waits where it is called as given, and stop_held! sends the SIGTERM once it has said so, for `BR-239: A test uses the tests' own fixtures and setup before adding its own` and `UC-239 §1a: Start the records service`. The held relate reads its standard input, which closes as the VM ends, so it leaves no process. `git apply` takes the difference from the root of the worktree once the 7 spaces before each line are gone:

       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index e4e40c2..ead9123 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -68,6 +68,13 @@ defmodule RecsService.RelateCase do
              for path <- :code.get_path(), not String.starts_with?(to_string(path), root), do: ["-pa ", quoted(path)]

            exported = for {name, ""} <- env, do: "export #{name}=;"
       +    starting = Path.join(dir, "starting.exs")
       +    if opts[:starting], do: File.write!(starting, opts[:starting])
       +
       +    eval =
       +      if opts[:starting],
       +        do: "{ok, _} = application:ensure_all_started(logger), 'Elixir.Code':eval_file(<<\"#{starting}\">>).",
       +        else: "{ok, _} = application:ensure_all_started(recs_service)."

            command =
              Enum.join(
       @@ -78,7 +85,7 @@ defmodule RecsService.RelateCase do
                    "-noshell",
                    if(Keyword.get(opts, :fnu, true), do: "+fnu", else: ""),
                    Enum.intersperse(paths, " "),
       -            "-eval #{quoted("{ok, _} = application:ensure_all_started(recs_service).")}",
       +            "-eval #{quoted(eval)}",
                    ">#{quoted(out)} 2>#{quoted(err)}"
                  ],
                " "
       @@ -127,6 +134,27 @@ defmodule RecsService.RelateCase do
            await_service(port, service, http_port, files, System.monotonic_time(:millisecond) + @service_wait)
          end

       +  def relate_held_at!(called) do
       +    dir = make_folder!("recs-test-relate-held")
       +    {relate, held} = {Path.join(dir, "relate"), Path.join(dir, "held")}
       +
       +    File.write!(relate, """
       +    #!/bin/sh
       +    case "$*" in
       +      #{called}) : >'#{held}'; read -r _; exit 1 ;;
       +    esac
       +    exec '#{RecsService.Config.relate_bin()}' "$@"
       +    """)
       +
       +    File.chmod!(relate, 0o755)
       +    {relate, held}
       +  end
       +
       +  def stop_held!(%{os_pid: os_pid}, held) do
       +    assert wait_until(fn -> File.exists?(held) end, 1_000), "the start comes to where it is held within 20 seconds"
       +    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(os_pid)])
       +  end
       +
          def os_process_gone?(os_pid) do
            wait_until(fn -> match?({_, 1}, System.cmd("kill", ["-0", to_string(os_pid)], stderr_to_stdout: true)) end)
          end

2. The tests, for `UC-239 §1a, §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inferences 129, 132, 134 and 135. In service/test/recs_service/start_test.exs, right above the citations of the test "a service killed once it answers leaves no relate serve…":

         @stopped_first @did_not_start <> "it was stopped first"

         # UC-239 §1a, §1a1: Start the records service
         # UI-143 §4: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start that gets a SIGTERM as relate serve comes up on its records store ends 1 and says that it was stopped first, that line alone" do
           {relate, held} = relate_held_at!("'serve '*")
           begun = begin_service(%{"RECS_RELATE_BIN" => relate})
           stop_held!(begun, held)

           assert assert_refused(await_started(begun)) == @stopped_first
         end

         @stops_itself """
         require Logger
         Logger.configure(level: :info)

         stops_itself = fn ->
           {_, 0} = System.cmd("kill", ["-TERM", System.pid()])
           Process.sleep(:infinity)
         end

         """

         # UC-239 §1a, §1a1: Start the records service
         # UI-143 §4: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start that gets a SIGTERM before it finds its records store's folder, or as its last part has logged that it runs, ends 1 and says that it was stopped first, that line alone" do
           for {moment, children} <- [
                 {"before it finds the folder", "stops_itself"},
                 {"as its last part has logged that it runs",
                  "fn -> [%{id: :last, start: {:erlang, :apply, [fn -> Logger.info(\"the last part runs\") && stops_itself.() end, []]}}] end"}
               ] do
             starting = @stops_itself <> "RecsService.Start.start_link(#{children}, strategy: :one_for_one)"

             assert {moment, assert_refused(run_service(%{}, nil, starting: starting))} == {moment, @stopped_first}
           end
         end

         # UI-143: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start that has failed and gets a SIGTERM before it says why ends 1 and says why, that line alone" do
           starting = """
           defmodule Failed do
             defexception []

             def message(_) do
               {_, 0} = System.cmd("kill", ["-TERM", System.pid()])
               Process.sleep(1_000)
               "a cause of its own"
             end
           end

           RecsService.Start.start_link(fn -> raise Failed end, strategy: :one_for_one)
           """

           assert assert_refused(run_service(%{}, nil, starting: starting)) == @did_not_start <> "a cause of its own"
         end

         defp ended!(%{port: port, files: {out, err}}) do
           assert_receive {^port, {:exit_status, status}}, 20_000
           %{status: status, stdout: File.read!(out), stderr: File.read!(err)}
         end

         # UI-143 §4: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a service that gets a SIGTERM once it answers ends 0, and says nothing of a start" do
           begun = begin_service()
           assert {:answering, _} = await_started(begun)
           {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])

           ended = ended!(begun)
           assert ended.status == 0, "the service ends with exit status 0"
           refute ended.stdout <> ended.stderr =~ "did not start"
         end

         # IO-185 §1: Exit status and stream of a start that fails
         test "what a part of the service logs as it starts is written once the start is over, and a SIGTERM from then on ends the service with 0" do
           starting = """
           #{@stops_itself}
           last = fn -> Logger.info("the last part runs") && Agent.start_link(fn -> nil end) end
           children = fn -> [%{id: :last, start: {:erlang, :apply, [last, []]}}] end
           {:ok, _} = RecsService.Start.start_link(children, strategy: :one_for_one)
           stops_itself.()
           """

           ended = ended!(begin_service(%{}, nil, starting: starting))
           assert ended.status == 0, "the service ends with exit status 0"
           assert [_, _] = String.split(ended.stdout, "the last part runs"), "what the part logged is written once"
           assert ended.stderr == "", "nothing is written to standard error"
         end

   In service/test/recs_service/start_copy_test.exs, right above the citations of the test "a start ended by kill -KILL as it holds a clone…":

         # UC-239 §1a, §1a1: Start the records service
         # UI-143 §4: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start that gets a SIGTERM as the copy is cloned, or as the clone is held to be compared, ends 1 and says that it was stopped first, that line alone" do
           base = store_with!([Enum.at(@titles, 0)])

           for {moment, called} <- [{"as the copy is cloned", "'clone '*"}, {"as the clone is held", "'serve '*.copy-*"}] do
             store = store_as_copied!(base)
             {folder, _} = worktree!(base)
             {relate, held} = relate_held_at!(called)
             begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)
             stop_held!(begun, held)

             assert {moment, refused_line!(await_started(begun))} == {moment, @did_not_start <> "it was stopped first"}
           end
         end

   In "a start that has failed…" the SIGTERM is sent from where the start has failed and has not said why; `Process.sleep(1_000)` only gives what the VM would do with it the time to show.
3. See them fail, for `BR-242: Code is written only after a failing test of it`. The new tests give 6 tests, 4 failures:
   - "a start that gets a SIGTERM as relate serve comes up…", "a start that gets a SIGTERM before it finds its records store's folder…" and "a start that gets a SIGTERM as the copy is cloned…" on "the start ends with exit status 1": the VM ends it with 0;
   - "a start that has failed and gets a SIGTERM before it says why…" on "nothing is written to standard output": the VM says "SIGTERM received - shutting down" there beside the start's line.
   "a service that gets a SIGTERM once it answers…" and "what a part of the service logs…" pass, and no code is written on them until step 5 has seen them fail.
4. Write docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org, for `ADR-182 §Consequences: A comment in code or a test is a citation and nothing else`, by which a fact that took a run to establish is there before code cites it, and `ADR-184 §Decision: Write the knowledge base in org`; from inferences 129 to 131:

       #+TITLE: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup

       *What it establishes.* An Erlang VM ends itself on SIGTERM by a handler of its
       own, with exit status 0. A function given to Elixir's =System.trap_signal= for
       SIGTERM runs before that handler, and where more than one is given, the last
       given runs first. Each runs in one process of the VM's, =erl_signal_server=, one
       after the other, and not in the process that gave it. From that:

       - A function that halts the VM decides its exit status, and the VM's own handler
         says nothing. It does so too where the process that gave it waits for
         something else, or is gone.
       - A function that never returns keeps each one given before it, and the VM's own
         handler, from running, for as long as the VM lasts.
       - =System.trap_signal= and =System.untrap_signal= wait for a function that runs
         to end. So once the second gives =:ok=, the function has run whole or never
         will, and the next SIGTERM gets the VM's own handler, as if none had been given.
       - A function given for SIGHUP runs in a program started by =nohup= too, which
         SIGHUP does not reach otherwise.

       *On the sources.* The documentation of =System.trap_signal= in Elixir 1.19.5 has
       the functions run before the VM's own, the last given first, and all from one
       process, so that one that blocks holds up the next; that none can be given or
       taken away from within one; and that ={:error, :not_sup}= is given where the
       system does not support it. That the process that gave a function may be gone,
       and that taking one away waits, it does not say: both follow from its code, which
       adds a handler to =erl_signal_server= by =gen_event:add_handler= and takes it
       away by =gen_event:delete_handler=, each of which waits for its answer without
       end, and the run below shows them. =os:set_signal= of Erlang/OTP 28.3, which it calls,
       names no system it does not work on. A run on Linux 7.3.7 on 2026-12-24,
       Elixir 1.19.5 on Erlang/OTP 28.3; it was not run on macOS.

       =trap.exs=, in a scratch folder $S:

       #+begin_src elixir
       gets = fn signal ->
         {_, 0} = System.cmd("kill", ["-" <> signal, System.pid()])
         Process.sleep(500)
       end

       halts = fn -> IO.puts("it ends the VM") && System.halt(1) end
       [way] = System.argv()

       case way do
         "two given" ->
           {:ok, _} = System.trap_signal(:sigterm, fn -> IO.puts("the first given") end)
           {:ok, _} = System.trap_signal(:sigterm, fn -> IO.puts("the last given") end)
           gets.("TERM")

         "one that halts" ->
           {:ok, _} = System.trap_signal(:sigterm, halts)
           gets.("TERM")

         "one whose giver is gone" ->
           giver = spawn(fn -> System.trap_signal(:sigterm, halts) end)
           Process.sleep(500)
           IO.puts("its giver is there: #{Process.alive?(giver)}")
           gets.("TERM")

         "the last never returns" ->
           {:ok, _} = System.trap_signal(:sigterm, halts)
           {:ok, _} = System.trap_signal(:sigterm, fn -> Process.sleep(:infinity) end)
           gets.("TERM")
           IO.puts("the VM runs on")
           System.halt(2)

         "taken away as it runs" ->
           {:ok, id} = System.trap_signal(:sigusr2, fn -> Process.sleep(1_500) && IO.puts("it has run") end)
           gets.("USR2")
           IO.puts("to be taken away")
           :ok = System.untrap_signal(:sigusr2, id)
           IO.puts("taken away")
           System.halt(2)

         "taken away" ->
           {:ok, id} = System.trap_signal(:sigterm, halts)
           :ok = System.untrap_signal(:sigterm, id)
           gets.("TERM")

         "none for SIGHUP" ->
           gets.("HUP")
           IO.puts("the VM runs on")
           System.halt(2)

         "one for SIGHUP" ->
           {:ok, _} = System.trap_signal(:sighup, halts)
           gets.("HUP")
       end

       Process.sleep(:infinity)
       #+end_src

       #+begin_src bash
       for way in "two given" "one that halts" "one whose giver is gone" "the last never returns" \
                  "taken away as it runs" "taken away" "none for SIGHUP" "one for SIGHUP"; do
         echo "$way:"
         nohup elixir $S/trap.exs "$way" </dev/null 2>/dev/null | sed '/^$/d; s/^[0-9:.]* //; s/^/  /'
         echo "  exit status ${PIPESTATUS[0]}"
       done
       #+end_src

       #+begin_example
       two given:
         the last given
         the first given
         [notice] SIGTERM received - shutting down
         exit status 0
       one that halts:
         it ends the VM
         exit status 1
       one whose giver is gone:
         its giver is there: false
         it ends the VM
         exit status 1
       the last never returns:
         the VM runs on
         exit status 2
       taken away as it runs:
         to be taken away
         it has run
         taken away
         exit status 2
       taken away:
         [notice] SIGTERM received - shutting down
         exit status 0
       none for SIGHUP:
         the VM runs on
         exit status 2
       one for SIGHUP:
         it ends the VM
         exit status 1
       #+end_example

   Run its two blocks as they are written, the first as trap.exs in S, a new folder of your scratchpad, the second by `own_network bash`, with S exported: in about 20 seconds they give the output above, to the last character, as three runs did. The commands are run from service/, whose .tool-versions names the Elixir.
5. In service/lib/recs_service/start.ex, everything from the first citation, of UC-239, to right above the citation of UI-133 becomes the following, for `UC-239 §1a, §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inferences 129, 130, 132, 134 and 135:

         # UC-239 §1a, §1a1, §4a, §4a1: Start the records service
         # UI-143: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
         # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
         def start_link(children, opts) do
           {:ok, _} = System.trap_signal(:sigterm, fn -> end_start("it was stopped first") end)
           :logger.add_primary_filter(@quiet_until_started, {&quiet/2, self()})

           result =
             try do
               Supervisor.start_link(children.(), opts)
             rescue
               error -> {:error, {error, __STACKTRACE__}}
             end

           :logger.remove_primary_filter(@quiet_until_started)

           case result do
             {:ok, _} = started -> started
             {:error, reason} -> fail(reason)
           end
         end

         defp quiet(%{level: level}, _) when level in [:emergency, :alert, :critical, :error, :warning, :notice], do: :stop

         defp quiet(%{msg: {:string, _}} = event, start) do
           send(start, {@quiet_until_started, event})
           :stop
         end

         defp quiet(_, _), do: :ignore

         # UI-143: The reply the service gives when a start fails
         # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
         defp fail(reason) do
           {:ok, _} = System.trap_signal(:sigterm, fn -> Process.sleep(:infinity) end)
           end_start(reason(reason))
         end

         # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1, and a raw file on /dev/stderr can write into another file
         defp end_start(why) do
           :io.setopts(:standard_error, encoding: :latin1)
           IO.binwrite(:stderr, ["the service did not start: ", why, "\n"])
           System.halt(1)
         end

   The new tests give 6 tests, 2 failures, "a service that gets a SIGTERM once it answers…" and "what a part of the service logs…", both on "the service ends with exit status 0": the start's function is still there once the service runs. They are now failing tests of the code that takes it away. So, in start_link, `{:ok, _} = System.trap_signal` becomes `{:ok, stopped} = System.trap_signal`, and the case after `:logger.remove_primary_filter(@quiet_until_started)` becomes

           case result do
             {:ok, _} = started ->
               :ok = System.untrap_signal(:sigterm, stopped)
               started

             {:error, reason} ->
               fail(reason)
           end

   The new tests give 6 tests, 1 failure, "what a part of the service logs…", on "what the part logged is written once": it is held back and never written. Then `log_held_back()` goes on a line of its own between the untrap_signal and `started`, and right below `defp quiet(_, _), do: :ignore`, after an empty line, goes

         defp log_held_back do
           receive do
             {@quiet_until_started, %{level: level, msg: {:string, said}, meta: meta}} ->
               :logger.log(level, said, meta)
               log_held_back()
           after
             0 -> :ok
           end
         end

   The new tests give 6 tests, 0 failures, with no warning of this project's code, and that part of start.ex is

         # UC-239 §1a, §1a1, §4a, §4a1: Start the records service
         # UI-143: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
         # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
         def start_link(children, opts) do
           {:ok, stopped} = System.trap_signal(:sigterm, fn -> end_start("it was stopped first") end)
           :logger.add_primary_filter(@quiet_until_started, {&quiet/2, self()})

           result =
             try do
               Supervisor.start_link(children.(), opts)
             rescue
               error -> {:error, {error, __STACKTRACE__}}
             end

           :logger.remove_primary_filter(@quiet_until_started)

           case result do
             {:ok, _} = started ->
               :ok = System.untrap_signal(:sigterm, stopped)
               log_held_back()
               started

             {:error, reason} ->
               fail(reason)
           end
         end

         defp quiet(%{level: level}, _) when level in [:emergency, :alert, :critical, :error, :warning, :notice], do: :stop

         defp quiet(%{msg: {:string, _}} = event, start) do
           send(start, {@quiet_until_started, event})
           :stop
         end

         defp quiet(_, _), do: :ignore

         defp log_held_back do
           receive do
             {@quiet_until_started, %{level: level, msg: {:string, said}, meta: meta}} ->
               :logger.log(level, said, meta)
               log_held_back()
           after
             0 -> :ok
           end
         end

         # UI-143: The reply the service gives when a start fails
         # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
         defp fail(reason) do
           {:ok, _} = System.trap_signal(:sigterm, fn -> Process.sleep(:infinity) end)
           end_start(reason(reason))
         end

         # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1, and a raw file on /dev/stderr can write into another file
         defp end_start(why) do
           :io.setopts(:standard_error, encoding: :latin1)
           IO.binwrite(:stderr, ["the service did not start: ", why, "\n"])
           System.halt(1)
         end

6. See what a start by the command of AGENTS.md says of a SIGTERM at each moment, 10 ms apart, which shows the moments no test holds, for `UC-239 §1a1: Start the records service`, `IO-185 §1: Exit status and stream of a start that fails` and `BR-256 §1, §2: However the service ends, nothing it started still holds its records store`; from inferences 129 and 130. It is kept in no commit. Run it in a clone, never in the worktree, as each start writes two lock files into the copy it finds at records/store. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. moments.sh, in P:

       S=$1 kind=$2 from=$3 to=$4 step=$5 place=http://127.0.0.1:20790
       start() { RECS_STORE=$S/$1/store RECS_PLACE=$place exec nohup mix run --no-halt </dev/null >$S/$1/out 2>$S/$1/err; }
       rules() { curl -s -m 5 -o $S/$1/reply $place/projections/UI; }
       said() { grep -v '^nohup: ' $S/$n/$1 | sed 's/^[0-9:.]* //' | tr '\n' '|' | cut -c1-110; }
       whole() { for _ in $(seq 100); do rules $1 && break; sleep 0.1; done; }
       rules . && { echo "something answers at $place"; exit 1; }
       mkdir -p $S/first && start first & pid=$!
       whole first; kill -TERM $pid; wait $pid
       for ms in $(seq $from $step $to); do
         n=$kind$ms; mkdir $S/$n
         [ $kind = behind ] && cp -r $S/older $S/$n/store
         start $n & pid=$!
         sleep $((ms / 1000)).$(printf %03d $((ms % 1000)))
         kill -TERM $pid 2>/dev/null
         if timeout 4 tail --pid=$pid -f /dev/null; then wait $pid; echo -n "$ms ms: status $?, out: $(said out), err: $(said err)"
         else rules $n && echo -n "$ms ms: runs on, and answers" || echo -n "$ms ms: runs on, out: $(said out), err: $(said err)"; kill -KILL $pid; wait $pid 2>/dev/null; fi
         sleep 0.5; echo -n "; relate serves left: $(ps -eo args= | grep -c "[ ]serve .*$S/$n/")"
         start $n & pid=$!
         whole $n; cmp -s $S/$n/reply $S/first/reply && echo "; the next start gives what the copy holds" || echo "; THE NEXT START DOES NOT"
         kill -TERM $pid; wait $pid
         rm -r $S/$n
       done

   Each start has a records store of its own, which is not there yet (`none`) or is the one of before TRF-232 (`behind`), which the copy replaces, and the HOME and the place are scratch ones; the tools are named by their folders, as asdf finds none with another HOME. After each, the next start on the same records store is asked for the user interface records, which TRF-232 changed, and compared with what the copy gives. From the root of the worktree, with your changes in it:

       git clone -q --no-hardlinks . $P/clone && cp -r service/lib service/test $P/clone/service/ && cp -r service/deps $P/clone/service/
       mkdir -p $P/home $P/none $P/behind/older $P/tmp
       git archive 341e910 records/store | tar -x --strip-components=2 -C $P/behind/older
       printf 'CYPHERLITE-LOCK-v1 root\n' >$P/behind/older/.cypherlite.lock; printf 'CYPHERLITE-LOCK-v1 wal\n' >$P/behind/older/wal/.cypherlite.lock
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       run() { ( cd $P/clone/service && export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH && "$@" ); }
       run mix compile
       run own_network bash $P/moments.sh $P/none none 0 1300 10 >$P/none.txt
       run own_network bash $P/moments.sh $P/behind behind 0 1800 10 >$P/behind.txt

   As run on 2026-12-24, with the machine busy,

   - 0 and 10 ms: status 143, nothing said; 20 to 70 ms: the VM drops the SIGTERM, and the service answers;
   - from 80 ms, while Mix loads, the VM takes it: status 0 or 1, with "SIGTERM received - shutting down", errors of Elixir's, both, or nothing. That is left as it is, and nothing is asserted of it; the last was at 310 ms with `none` and 300 ms with `behind`;
   - from then until the service has come to answer, 65 starts with `none`, 320 to 990 ms, and 150 with `behind`, 310 to 1800 ms: each status 1, nothing on standard output, and "the service did not start: it was stopped first" alone on standard error;
   - the 34 of `none` that had answered, from 950 ms on: status 0, "Running RecsService.Web with Bandit…" and "SIGTERM received - shutting down" on standard output, nothing on standard error;
   - after each of the 312: no relate serve left, and the next start gives what the copy holds.
   Each start has one of these ends, and none says that it did not start in other words, beside anything else, or with another status. The moments shift with how busy the machine is: at a busier time the VM still took it at 1210 ms. In a first such run, made beside a whole run of the tests, 5 starts of 312 had neither ended nor answered 4 seconds after their SIGTERM, at 850 to 1160 ms; what they had said was not kept, and none of the more than 1,100 starts made since, this run's included, did so. moments.sh now gives what such a start has said: where it says "SIGTERM received" the VM took it, and where it says nothing of it, stop and find the cause. The run of the task as carried out had 15 such starts of 312, on a busy machine. Its review made 38 more, with ERL_AFLAGS=-init_debug: each had its SIGTERM before the VM's kernel application was up, where the VM drops it; of those waited for up to 120 seconds, each answered; and none of the starts given theirs in the service's own code was lost or hung. That the 15 were such starts is inferred, as how far each had booted was not seen. Such a run is judged with a wait of 60 to 120 seconds, and with -init_debug.
7. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, `own_network mix test`, about 10 minutes: 835 tests, 0 failures, the 829 there were with the 6 of step 2;
   - from recs_db/, `own_network mix test`: 416 tests, 0 failures.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run that suite once more. No process and no recs-test-* folder of a test is left. Then delete P, by its name, in a command of its own.
8. `git status --short` names service/lib/recs_service/start.ex, service/test/recs_service/start_test.exs, service/test/recs_service/start_copy_test.exs, service/test/support/relate_case.ex and the entry of step 4 alone. Commit the 5 files, each staged by its name, `git show --shortstat` giving 5 files changed, 305 insertions(+), 7 deletions(-), with this message above the attribution lines your session gives you:

       service: a start that gets a SIGTERM before it has come to answer says that it was stopped first, and ends 1

       A start takes SIGTERM itself from before it finds the folder of its
       records store until every part of it has started. Whichever comes first,
       the SIGTERM or a cause of the start's own, is the one it says, in one
       line. What a part logs as it starts is written once the start is over. A
       service that has come to answer ends on SIGTERM as before.

       UC-239 §1a, §1a1: Start the records service
       BR-256 §1, §2: However the service ends, nothing it started still holds its records store
       UI-143 §4: The reply the service gives when a start fails
       IO-185 §1: Exit status and stream of a start that fails
       ADR-182 §Consequences: A comment in code or a test is a citation and nothing else
       ADR-184 §Decision: Write the knowledge base in org
