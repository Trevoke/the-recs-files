---
carried-out: 42fac1c7e2086c4a47426346c9f7401f50f65c8f
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-cannot-come-back-epic-1, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-25T20:52:58.298054911Z/epic-1-story-1-task-1.md
       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-edge-sections-epic-1/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }
       start_tests() { (cd ${2:-.}/service && own_network mix test test/recs_service/start_test.exs$1); }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run of start_tests takes two to four minutes: give it ten, or run it in the background and wait for its end.

1. The tests, in service/test/recs_service/start_test.exs alone, for `BR-263 §1, §2, §3, §4: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back`, `UI-145 §1: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back` and `BR-256: However the service ends, nothing it started still holds its records store`; from inferences 230 to 236. `difference 1 | git apply`:
   - The test of a service whose place another service has by then asserts that the service ends with status 1 and the one line, and that no relate serve of its is left, beside what it asserted of the other service. What it does to hold its relate serve back is in functions of their own, for the two new tests after it.
   - New tests: another relate serve holds the records store by then; relate serve fails only after 2 seconds each time, so three tries take longer than the 5 seconds the supervisor counts in now; what is said of a relate serve that ended.
   - The test of a service that comes back ends it by SIGTERM, and asserts status 0 and nothing on standard error, from inference 234.
   - The two tests that call start_bandit read its refusal through Start.reason, and assert the same words.

       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 7a1dc75..6e10380 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -197,8 +197,8 @@ defmodule RecsService.StartTest do
            listening!(port)
            Process.flag(:trap_exit, true)
        
       -    assert Service.start_bandit(place, {127, 0, 0, 1}, held) ==
       -             {:error, place.place <> " is taken; to name another place, write it in docs/records-service.place"}
       +    assert {:error, refused} = Service.start_bandit(place, {127, 0, 0, 1}, held)
       +    assert Start.reason(refused) == place.place <> " is taken; to name another place, write it in docs/records-service.place"
          end
        
          # UC-239 §2f, §2f1: Start the records service
       @@ -213,8 +213,8 @@ defmodule RecsService.StartTest do
            listening!(port, reuseport: true)
            Process.flag(:trap_exit, true)
        
       -    assert Service.start_bandit(place, {127, 0, 0, 1}, held) ==
       -             {:error, place.place <> " is taken; to name another place, write it in docs/records-service.place"}
       +    assert {:error, refused} = Service.start_bandit(place, {127, 0, 0, 1}, held)
       +    assert Start.reason(refused) == place.place <> " is taken; to name another place, write it in docs/records-service.place"
          end
        
          # UI-143: The reply the service gives when a start fails
       @@ -895,14 +895,16 @@ defmodule RecsService.StartTest do
            end
          end
        
       +  # BR-263 §3: A running service that cannot come back ends, and says why
          # ADR-206 §Consequences: Run relate serve as the one writer of the records store
       -  test "the service answers again, on a relate serve started again, once its relate serve is killed", %{store: store, writer: writer} do
       +  test "the service answers again, on a relate serve started again, once its relate serve is killed, and a SIGTERM then ends it with 0", %{store: store, writer: writer} do
            %{"?late" => rule} = late_book_fined!(writer)
            stop_supervised!(RecsService.Writer)
            stop_supervised!(RecsService.Relate)
            stop_supervised!(RecsService.RelateProcess)
        
       -    {:answering, %{http_port: port}} = service = run_service(%{"RECS_STORE" => store})
       +    %{http_port: port} = begun = begin_service(%{"RECS_STORE" => store})
       +    assert {:answering, _} = await_started(begun)
            assert http_get(port, "/projections/BR") =~ rule, "the service gives the record before the kill"
            assert [first] = relate_serves(store), "one relate serve runs on the records store"
            {_, 0} = System.cmd("kill", ["-KILL", first])
       @@ -920,42 +922,109 @@ defmodule RecsService.StartTest do
                end
              end)
        
       -    stop_service(service)
       +    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])
       +    ended = ended!(begun)
        
            assert {other, _} = answer, "within 10 seconds the service answers with the record, on another relate serve"
            refute other == first
       +    assert ended.status == 0, "the service ends with exit status 0"
       +    assert ended.stderr == "", "nothing is written to standard error"
          end
        
       -  # UC-239 §2f, §2f1: Start the records service
       -  test "a service whose relate serve is killed does not answer beside another service that has its place by then", %{store: store, writer: writer} do
       -    rule = store_with_rule!(store, writer)
       -    folder = make_folder!("recs-test-relate")
       -    held_back = Path.join(folder, "held-back")
       -    relate = Path.join(folder, "relate")
       -    File.write!(relate, "#!/bin/sh\nwhile [ -e '#{held_back}' ]; do sleep 0.05; done\nexec '#{RecsService.Config.relate_bin()}' \"$@\"\n")
       -    File.chmod!(relate, 0o755)
       +  defp relate_away_at!(away, serving \\ "") do
       +    relate = Path.join(Path.dirname(away), "relate")
        
       -    %{http_port: port, files: {out, _}} = begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate})
       -    first = await_started(begun)
       -    assert http_get(port, "/projections/BR") =~ rule, "the first service gives the rule before the kill"
       +    File.write!(relate, """
       +    #!/bin/sh
       +    while [ -e '#{away}' ]; do sleep 0.05; done
       +    #{serving}
       +    exec '#{RecsService.Config.relate_bin()}' "$@"
       +    """)
       +
       +    File.chmod!(relate, 0o755)
       +    relate
       +  end
        
       -    File.write!(held_back, "")
       -    assert [serve] = relate_serves(store), "one relate serve runs on the first's records store"
       +  defp loses_its_relate_serve!(%{http_port: port}, store, away) do
       +    File.write!(away, "")
       +    assert [serve] = relate_serves(store), "one relate serve runs on the service's records store"
            {_, 0} = System.cmd("kill", ["-KILL", serve])
       -    assert wait_until(fn -> listeners(port) == [] end), "the first leaves its place while its relate serve is away"
       +    assert wait_until(fn -> listeners(port) == [] end), "the service leaves its place while its relate serve is away"
       +  end
        
       -    {:answering, _} = second = run_service(%{"RECS_PLACE" => "http://127.0.0.1:#{port}"})
       -    File.rm!(held_back)
       +  defp assert_ended_as_it_cannot_come_back(begun) do
       +    %{status: status, stdout: stdout, stderr: stderr} = ended!(begun)
       +    assert status == 1, "the service ends with exit status 1"
       +    refute stdout =~ "the service ended", "why is not written to standard output"
       +    assert [line, ""] = String.split(stderr, "\n"), "standard error holds one line, ended by a line end"
       +    line
       +  end
       +
       +  # BR-263 §1, §4: A running service that cannot come back ends, and says why
       +  # UI-145 §1: The reply a running service gives when it cannot come back
       +  # IO-189 §1: Exit status and stream of a running service that cannot come back
       +  # BR-256: However the service ends, nothing it started still holds its records store
       +  test "a service whose relate serve is killed, and whose place another service has by then, ends and says that it is taken, and the other answers on", %{store: store, writer: writer} do
       +    rule = store_with_rule!(store, writer)
       +    away = Path.join(make_folder!("recs-test-relate"), "away")
       +
       +    %{http_port: port} = first = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_away_at!(away)})
       +    assert {:answering, _} = await_started(first)
       +    assert http_get(port, "/projections/BR") =~ rule, "the first service gives the rule before the kill"
        
       -    assert wait_until(fn -> File.read!(out) =~ "Application recs_service exited" or length(listeners(port)) > 1 end, 1_500),
       -           "the first comes to answer again, or ends"
       +    loses_its_relate_serve!(first, store, away)
       +    place = "http://127.0.0.1:#{port}"
       +    {:answering, _} = second = run_service(%{"RECS_PLACE" => place})
       +    File.rm!(away)
        
       +    assert assert_ended_as_it_cannot_come_back(first) == "the service ended: " <> place <> " is taken"
       +    assert relate_serves(store) == [], "no relate serve holds the first's records store"
            assert length(listeners(port)) == 1, "the second alone listens at the place"
            reply = http_get(port, "/projections/BR")
            assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "the second answers there"
            refute reply =~ rule, "the answer is not the first's"
            stop_service(second)
       -    stop_service(first)
       +  end
       +
       +  # BR-263 §2: A running service that cannot come back ends, and says why
       +  # UI-145: The reply a running service gives when it cannot come back
       +  # IO-189 §1: Exit status and stream of a running service that cannot come back
       +  test "a service whose relate serve is killed, and whose records store another relate serve holds by then, ends and says that its storage is locked", %{store: store, writer: writer} do
       +    store_with_rule!(store, writer)
       +    away = Path.join(make_folder!("recs-test-relate"), "away")
       +    begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_away_at!(away)})
       +    assert {:answering, _} = await_started(begun)
       +
       +    loses_its_relate_serve!(begun, store, away)
       +    other = start_supervised!({RecsService.RelateProcess, bin: RecsService.Config.relate_bin(), store: store, name: nil}, id: :other)
       +    File.rm!(away)
       +
       +    assert String.starts_with?(assert_ended_as_it_cannot_come_back(begun), "the service ended: storage locked: ")
       +    assert relate_serves(store) == [Integer.to_string(RecsService.RelateProcess.os_pid(other))], "the other relate serve alone holds the records store"
       +  end
       +
       +  # BR-263: A running service that cannot come back ends, and says why
       +  # UI-145: The reply a running service gives when it cannot come back
       +  # IO-189 §1: Exit status and stream of a running service that cannot come back
       +  test "a service whose relate serve is killed, and fails only after 2 seconds each time it is started again, ends and says what Relate says of it", %{store: store, writer: writer} do
       +    store_with_rule!(store, writer)
       +    folder = make_folder!("recs-test-relate")
       +    {away, fails} = {Path.join(folder, "away"), Path.join(folder, "fails")}
       +    relate = relate_away_at!(away, "[ -e '#{fails}' ] && sleep 2 && echo 'Error: a cause of its own' && exit 1")
       +    begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate})
       +    assert {:answering, _} = await_started(begun)
       +
       +    File.write!(fails, "")
       +    loses_its_relate_serve!(begun, store, away)
       +    File.rm!(away)
       +
       +    assert assert_ended_as_it_cannot_come_back(begun) == "the service ended: a cause of its own"
       +  end
       +
       +  # UI-145: The reply a running service gives when it cannot come back
       +  test "a relate serve that ended is said with its exit status, and nothing of what it wrote" do
       +    assert Start.reason({:relate_serve_exited, 137, "serve: Bolt listening on bolt://127.0.0.1:4000 (auth: none)\n"}) ==
       +             "relate serve ended with exit status 137"
          end
        
          defp try_get(port, path) do

2. See the new tests fail before any code is changed, for `BR-242 §1: Code is written only after a failing test of it`. `start_tests` gives 61 tests, 4 failures: "a service whose relate serve is killed, and whose place another service has by then…", "…and whose records store another relate serve holds by then…" and "…and fails only after 2 seconds each time…", each with no message after 20000ms, as the service runs on; and "a relate serve that ended is said with its exit status…", whose left is the inspected tuple.
3. The code, for `BR-263 §1, §2, §4: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back`, `UI-145 §1: The reply a running service gives when it cannot come back` and `IO-189 §1: Exit status and stream of a running service that cannot come back`; from inferences 230 to 235. `difference 3 | git apply` changes three files:
   - service/lib/recs_service/application.ex: the supervisor gives up at a fourth restart within 60 seconds, where it was 5; and the application's stop, run once every part is stopped, has the service end where the supervisor gave up.
   - service/lib/recs_service/start.ex: note_failures keeps, from the supervisor's own reports, its last failure and whether it gave up; end_if_given_up writes the line and ends the VM with 1, by the function a failed start uses; reason has the words for a place refused and for a relate serve that ended.
   - service/lib/recs_service/service.ex: start_bandit gives a place refused as what it is, and no longer as the start's words.

       diff --git a/service/lib/recs_service/application.ex b/service/lib/recs_service/application.ex
       index f342f02..bb2da70 100644
       --- a/service/lib/recs_service/application.ex
       +++ b/service/lib/recs_service/application.ex
       @@ -1,12 +1,23 @@
        defmodule RecsService.Application do
          use Application
        
       +  alias RecsService.{Service, Start}
       +
          @impl true
          def start(_type, _args) do
       -    opts = [strategy: :rest_for_one, name: RecsService.Supervisor]
       +    # BR-263: A running service that cannot come back ends, and says why
       +    # docs/knowledge-base/a-supervisor-gives-up-only-where-more-than-max-restarts-fall-within-max-seconds-so-a-part-whose-starts-each-fail-slowly-is-started-for-ever.org: A supervisor gives up only where more than max_restarts fall within max_seconds, so a part whose starts each fail slowly is started for ever
       +    opts = [strategy: :rest_for_one, name: RecsService.Supervisor, max_restarts: 3, max_seconds: 60]
        
       -    if Application.get_env(:recs_service, :start, true),
       -      do: RecsService.Start.start_link(&RecsService.Service.children/0, opts),
       -      else: Supervisor.start_link([], opts)
       +    if Application.get_env(:recs_service, :start, true) do
       +      with {:ok, service} <- Start.start_link(&Service.children/0, opts), do: {:ok, service, Start.note_failures(service)}
       +    else
       +      Supervisor.start_link([], opts)
       +    end
          end
       +
       +  # BR-263: A running service that cannot come back ends, and says why
       +  @impl true
       +  def stop([]), do: :ok
       +  def stop(failures), do: Start.end_if_given_up(failures)
        end
       diff --git a/service/lib/recs_service/service.ex b/service/lib/recs_service/service.ex
       index eb26b38..2624a2d 100644
       --- a/service/lib/recs_service/service.ex
       +++ b/service/lib/recs_service/service.ex
       @@ -47,7 +47,7 @@ defmodule RecsService.Service do
        
            with {:error, refused} when is_atom(refused) <- beside,
                 {:error, cause} when is_atom(cause) <- bandit(place, ip, []) do
       -      {:error, refusal(place, cause)}
       +      {:error, {:refused, place, cause}}
            end
          end
        
       diff --git a/service/lib/recs_service/start.ex b/service/lib/recs_service/start.ex
       index 451b364..efe5666 100644
       --- a/service/lib/recs_service/start.ex
       +++ b/service/lib/recs_service/start.ex
       @@ -56,10 +56,42 @@ defmodule RecsService.Start do
            end_start(reason(reason))
          end
        
       +  # BR-263: A running service that cannot come back ends, and says why
       +  # docs/knowledge-base/an-application-runs-its-stop-callback-whether-its-supervisor-gave-up-or-was-told-to-stop-and-only-the-supervisors-own-reports-which-a-primary-filter-sees-tell-which-and-why.org: An application runs its stop callback whether its supervisor gave up or was told to stop, and only the supervisor's own reports, which a primary filter sees, tell which and why
       +  def note_failures(service) do
       +    failures = :ets.new(:failures, [:public])
       +    :ok = :logger.add_primary_filter(:recs_service_failures, {&note_failure/2, {service, failures}})
       +    failures
       +  end
       +
       +  defp note_failure(%{msg: {:report, %{label: {:supervisor, kind}, report: report}}}, {service, failures}) when self() == service do
       +    case kind do
       +      :shutdown -> :ets.insert(failures, {:given_up, true})
       +      kind when kind in [:child_terminated, :start_error] -> :ets.insert(failures, {:last, report[:reason]})
       +      _ -> :ok
       +    end
       +
       +    :ignore
       +  end
       +
       +  defp note_failure(_, _), do: :ignore
       +
       +  # UI-145: The reply a running service gives when it cannot come back
       +  # IO-189 §1: Exit status and stream of a running service that cannot come back
       +  def end_if_given_up(failures) do
       +    if :ets.member(failures, :given_up), do: say_and_halt("the service ended: ", why_it_ended(:ets.lookup_element(failures, :last, 2)))
       +  end
       +
       +  # UI-145 §1: The reply a running service gives when it cannot come back
       +  defp why_it_ended({:refused, %{place: place}, :eaddrinuse}), do: place <> " is taken"
       +  defp why_it_ended(reason), do: reason(reason)
       +
       +  defp end_start(why), do: say_and_halt("the service did not start: ", why)
       +
          # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1, and a raw file on /dev/stderr can write into another file
       -  defp end_start(why) do
       +  defp say_and_halt(what, why) do
            :io.setopts(:standard_error, encoding: :latin1)
       -    IO.binwrite(:stderr, ["the service did not start: ", why, "\n"])
       +    IO.binwrite(:stderr, [what, why, "\n"])
            System.halt(1)
          end
        
       @@ -74,6 +106,8 @@ defmodule RecsService.Start do
            do: "the records store an earlier start set aside, at #{aside}, holds a record change the records store it writes, at #{store}, lacks; neither was changed"
        
          def reason({:shutdown, {:failed_to_start_child, _child, reason}}), do: reason(reason)
       +  def reason({:refused, place, cause}), do: RecsService.Service.refusal(place, cause)
       +  def reason({:relate_serve_exited, status, _output}), do: "relate serve ended with exit status #{status}"
          def reason({:relate_serve_did_not_start, output}), do: relate_reason(output)
        
          def reason({exception, stack}) when is_exception(exception) and is_list(stack), do: reason(exception)

   `start_tests` gives 61 tests, 0 failures, with no warning of a file of service/lib/recs_service/.
4. See the test that passed at once, of a service that comes back and is ended by SIGTERM, fail where the service says that it ended without its supervisor having given up, and the test of slow tries fail where the supervisor counts within 5 seconds, for `BR-242 §3: Code is written only after a failing test of it`. The code is changed in clones, never here:

       changed() { git clone -q . $P/$1 && cp -r service/deps $P/$1/service/ && git diff -- service | git -C $P/$1 apply && sed -i "$2" $P/$1/service/lib/recs_service/$3 && ! cmp -s service/lib/recs_service/$3 $P/$1/service/lib/recs_service/$3 || echo unchanged; }
       line() { grep -n "$1" service/test/recs_service/start_test.exs | cut -d: -f1; }
       changed says-always 's/member(failures, :given_up)/member(failures, :last)/' start.ex
       start_tests :$(line 'test "the service answers again') $P/says-always
       changed five-seconds 's/max_seconds: 60/max_seconds: 5/' application.ex
       start_tests :$(line 'fails only after 2 seconds') $P/five-seconds

   Each gives 1 test, 1 failure (60 excluded), and neither says "unchanged": the first "the service ends with exit status 0", the second no message after 20000ms.
5. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)`, 416 tests, 0 failures, and `(cd service && own_network mix test)`, about 11 minutes, 843 tests, 0 failures, three more than before. Then delete P, by its name, in a command of its own.
6. `git status --short` names four files alone, those of steps 1 and 3. Commit them from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: a running service that cannot come back ends, and says why in one line, with exit status 1 (BR-263, UI-145, IO-189)
