---
carried-out: 4068078d5b92f7ec16a0ef46706774e3a6925c64
---
Every command is run in bash from service/ of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 3 is carried out, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is outside any copy of the repository. No start may land on port 4790 of the machine, where the system's own service is, so every run of tests is made in a network of its own, which reaches no port of the machine's, and no code from before task 3 is put back under the tests' support. The commands are

       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       line() { grep -n "test \"$2" test/recs_service/$1 | cut -d: -f1; }
       copy_test() { echo test/recs_service/start_copy_test.exs:$(line start_copy_test.exs "$1"); }
       touched() { own_network mix test test/recs_service/config_test.exs test/recs_service/start_test.exs $(copy_test "a start whose place is refused") $(copy_test "a start whose place is taken") $(copy_test "a start has its place"); }

   "The tests touched" are run by `touched`, in about 70 seconds.

   Steps 1 to 4 are done: the worktree holds their work, not committed, in service/lib/recs_service/service.ex, service/test/recs_service/start_test.exs and service/test/recs_service/start_copy_test.exs, `git diff --shortstat` giving 3 files changed, 158 insertions(+), 21 deletions(-). Leave it as it is and go on from step 5. The code of step 4 has a fault: from the closing of the held socket until Bandit listens, nothing listens at the place, so another start can take it there, and then neither answers. "of two starts at once at one place…" failed on it once, and in 6 of 360 rounds under load. Steps 5 to 7 are for that fault.

1. In service/test/recs_service/start_test.exs, `alias RecsService.Start` becomes `alias RecsService.{Service, Start}`. The two tests that cite UI-137, withdrawn, "an HTTP port in use is refused as cannot bind its address, address already in use" and "an HTTP host the machine does not have is refused as cannot bind its address, can't assign requested address", take the words of the record that superseded it, and assert no less, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`. In their place, with their citations, go the four below, for `UC-239 §2f, §2f1: Start the records service`, `UI-143 §8, §9: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails` and `BR-258: Every system's service is at one usual place by default`; from inferences 73, 97, 98 and 108. The first and the second are the two; the usual place is said by the function alone, and no service is started there:

         # UC-239 §2f, §2f1: Start the records service
         # UI-143 §9: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start at a place RECS_PLACE names that is taken is refused with the place as it is named, and what holds it answers on" do
           port = free_port()
           answering!(port)
           place = "http://LocalHost:#{port}"

           assert assert_refused(run_service(%{"RECS_PLACE" => place})) ==
                    @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"

           assert http_get(port, "/") =~ ~r/\AHTTP\/1\.1 200 /, "what holds the place answers on"
         end

         # UI-143: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start at a place whose host the machine does not have is refused with the place and why, can't assign requested address" do
           place = "http://192.0.2.1:#{free_port()}"

           assert assert_refused(run_service(%{"RECS_PLACE" => place})) == @did_not_start <> place <> ": can't assign requested address"
         end

         # UI-143 §8, §9: The reply the service gives when a start fails
         # BR-258: Every system's service is at one usual place by default
         test "a place that is taken is said with how to name another: by RECS_PLACE where that names it, else in docs/records-service.place, the usual place included" do
           for {named_by, how} <- [
                 {nil, "write it in docs/records-service.place"},
                 {"docs/records-service.place", "write it in docs/records-service.place"},
                 {"RECS_PLACE", "set RECS_PLACE to it"}
               ] do
             assert Service.refusal(%{place: "http://127.0.0.1:4790", named_by: named_by}, :eaddrinuse) ==
                      "http://127.0.0.1:4790 is taken; to name another place, " <> how
           end
         end

         # UC-239 §2f, §2f1: Start the records service
         # UI-143 §8: The reply the service gives when a start fails
         @tag :capture_log
         test "a place another process takes as the service comes to answer there is refused as taken" do
           port = free_port()
           place = %{place: "http://127.0.0.1:#{port}", host: "127.0.0.1", port: port, named_by: "docs/records-service.place"}
           held = Service.hold!(place, {127, 0, 0, 1})
           :ok = :gen_tcp.close(held)
           listening!(port)
           Process.flag(:trap_exit, true)

           assert Service.start_bandit(place, {127, 0, 0, 1}, held) ==
                    {:error, place.place <> " is taken; to name another place, write it in docs/records-service.place"}
         end

2. In the same file, right above the citations of the test "a start with a file out of the form of a place is refused with its path, and the line it holds, that it holds more than one or that it is empty", add the following, for `UC-239 §2f, §2f1: Start the records service`, `BR-256 §4: However the service ends, nothing it started still holds its records store` and `UI-143 §8, §9: The reply the service gives when a start fails`; from inferences 68 and 110:

         # UC-239 §2f, §2f1: Start the records service
         # BR-256 §4: However the service ends, nothing it started still holds its records store
         # UI-143 §8: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a second start at the place the file holds, on the records store of the service that runs there, is refused as taken, and the first runs on" do
           port = free_port()
           service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "http://127.0.0.1:#{port}\n")
           env = %{"RECS_PLACE" => nil, "RECS_STORE" => Path.join(make_folder!("recs-test-store-parent"), "store")}

           first = run_service(env, service)
           answered!(first, port, "the first service answers at the place the file holds")

           assert assert_refused(run_service(env, service)) ==
                    @did_not_start <> "http://127.0.0.1:#{port} is taken; to name another place, write it in docs/records-service.place"

           answered!(first, port, "the first still answers there")
           stop_service(first)
         end

         # UC-239 §2f, §2f1: Start the records service
         # BR-256 §4: However the service ends, nothing it started still holds its records store
         # UI-143 §9: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "of two starts at once at one place, on one records store, one answers and the other is refused as taken" do
           for _ <- 1..3 do
             port = free_port()
             place = "http://127.0.0.1:#{port}"
             env = %{"RECS_PLACE" => place, "RECS_STORE" => Path.join(make_folder!("recs-test-store-parent"), "store")}

             starts = [begin_service(env), begin_service(env)]
             {answering, refused} = starts |> Enum.map(&await_started/1) |> Enum.split_with(&match?({:answering, _}, &1))

             assert [one] = answering, "one start goes on"
             assert [other] = refused, "one start is refused"
             assert assert_refused(other) == @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"
             answered!(one, port, "the one answers at the place")
             stop_service(one)
           end
         end

   In service/test/recs_service/start_copy_test.exs, right above `defp rule_id(store) do`, add the following, for `UC-239 §2, §2f, §2f1, §3: Start the records service` and `UI-143 §8, §9: The reply the service gives when a start fails`; from inferences 68, 89 and 108:

         # UC-239 §2f, §2f1, §3: Start the records service
         # UI-143 §8, §9: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start whose place is taken, or cannot be had, replaces no records store with a copy that is ahead of it, and what holds the place answers on" do
           base = store_with!([Enum.at(@titles, 0)])
           ahead = store_as_copied!(base)
           write_rules!(ahead, [Enum.at(@titles, 1)])
           {:answering, %{http_port: port}} = holder = run_service()
           taken = "http://127.0.0.1:#{port}"
           elsewhere = "http://192.0.2.1:#{port}"

           for {given, content, why} <- [
                 {taken, nil, taken <> " is taken; to name another place, set RECS_PLACE to it"},
                 {nil, taken <> "\n", taken <> " is taken; to name another place, write it in docs/records-service.place"},
                 {elsewhere, nil, elsewhere <> ": can't assign requested address"}
               ] do
             store = store_as_copied!(base)
             {folder, copy} = worktree!(ahead, content)
             before = {snapshot(store), snapshot(copy)}
             started = run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)

             assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
             assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
             assert refused_line!(started) == @did_not_start <> why
             assert http_get(port, "/projections/ADR") =~ ~r/\AHTTP\/1\.[01] 200 /, "what holds the place answers on"
           end

           stop_service(holder)
         end

         # UC-239 §2, §2f, §2f1, §3: Start the records service
         # UI-143 §9: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start has its place before it compares the records store with the copy, and another start there is refused as taken meanwhile" do
           base = store_with!([Enum.at(@titles, 0)])
           {ahead, added} = ahead_of!(base)
           store = store_as_copied!(base)
           {folder, _} = worktree!(ahead)
           slow = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nsleep 4\nexit $status")
           place = "http://127.0.0.1:#{free_port()}"

           first = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => slow, "RECS_PLACE" => place}, folder)
           await_clone!(store)

           assert refused_line!(run_service(%{"RECS_PLACE" => place})) ==
                    @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"

           answers!(await_started(first), added, "the first gives the added rule")
         end

   And two tests that are there check the exit status and the streams of a refused start and cite no record of it: add `# IO-185 §1: Exit status and stream of a start that fails` as the last citation above "a start whose folder of the records store and whose place are both refused says the folder's" in start_test.exs, and above "a start whose place is refused, or has no address, replaces no records store with a copy that is ahead of it, and changes neither" in start_copy_test.exs, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`:

       sed -i "/^  test \"a start whose folder of the records store and whose place are both refused/i\  # IO-185 §1: Exit status and stream of a start that fails" test/recs_service/start_test.exs
       sed -i "/^  test \"a start whose place is refused, or has no address/i\  # IO-185 §1: Exit status and stream of a start that fails" test/recs_service/start_copy_test.exs

3. See them fail, for `BR-242: Code is written only after a failing test of it`. The tests touched give 76 tests, 8 failures, the eight of steps 1 and 2, with three warnings that refusal/2, hold!/2 and start_bandit/3 are undefined:
   - "a start at a place RECS_PLACE names that is taken…" and "a start at a place whose host the machine does not have…" on "cannot bind 127.0.0.1:PORT: address already in use" and "cannot bind 192.0.2.1:PORT: can't assign requested address";
   - "a place that is taken is said with how to name another…" and "a place another process takes as the service comes to answer there…" on the functions refusal/2 and hold!/2, which are not there;
   - "a second start at the place the file holds…" on "storage locked: …";
   - "of two starts at once at one place…" on what Relate says of a records store two starts open at once: "storage locked: …", or "storage error: ambiguous legacy storage role at …";
   - "a start whose place is taken, or cannot be had…" on "the records store and the copy are as they were": the copy has replaced the records store before the start is refused;
   - "a start has its place before it compares…" on "the service did not end its start: {:answering, …": the other start answers at the place.
4. The code, in service/lib/recs_service/service.ex, for the records of steps 1 and 2 and `IO-187 §host: The file that names the service's place`; from inferences 108 and 109. The citation above children becomes `# UC-239 §2, §2f, §2f1, §3: Start the records service`; below `ip = ip!(place)` goes `held = hold!(place, ip)`; `[ip, place.port]` becomes `[place, ip, held]`; and what follows children, to the end of the file, the citation of UI-137 with it, becomes

         # IO-187 §host: The file that names the service's place
         defp ip!(%{host: host} = place) do
           case :inet.getaddr(String.to_charlist(host), :inet) do
             {:ok, ip} -> ip
             {:error, cause} -> raise ArgumentError, refusal(place, cause)
           end
         end

         # UC-239 §2f, §2f1: Start the records service
         def hold!(place, ip) do
           case :gen_tcp.listen(place.port, ip: ip, reuseaddr: true) do
             {:ok, held} -> held
             {:error, cause} -> raise ArgumentError, refusal(place, cause)
           end
         end

         # UC-239 §2f, §2f1: Start the records service
         def start_bandit(place, ip, held) do
           :ok = :gen_tcp.close(held)

           case Bandit.start_link(plug: RecsService.Web, ip: ip, port: place.port) do
             {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) -> {:error, refusal(place, cause)}
             other -> other
           end
         end

         # UI-143 §8, §9: The reply the service gives when a start fails
         def refusal(%{place: place, named_by: "RECS_PLACE"}, :eaddrinuse), do: place <> " is taken; to name another place, set RECS_PLACE to it"
         def refusal(%{place: place}, :eaddrinuse), do: place <> " is taken; to name another place, write it in docs/records-service.place"

         # UI-143: The reply the service gives when a start fails
         def refusal(%{place: place}, cause), do: "#{place}: #{:inet.format_error(cause)}"
       end

   The tests touched give 76 tests, 0 failures, with no warning of this project's code, but where "of two starts at once at one place…" meets the fault.
5. In service/test/recs_service/start_test.exs, right above the citations of the test "a second start at the place the file holds…", add the following, for `UC-239 §2f, §2f1: Start the records service`, `BR-256 §4: However the service ends, nothing it started still holds its records store` and `BR-242: Code is written only after a failing test of it`; from inferences 108 and 110:

         # UC-239 §2f, §2f1: Start the records service
         # BR-256 §4: However the service ends, nothing it started still holds its records store
         @tag :capture_log
         test "nothing else can listen at a start's place from when the start takes it until the service answers there" do
           Process.flag(:trap_exit, true)

           for _ <- 1..20 do
             port = free_port()
             place = %{place: "http://127.0.0.1:#{port}", host: "127.0.0.1", port: port, named_by: "docs/records-service.place"}
             held = Service.hold!(place, {127, 0, 0, 1})
             test = self()
             other = Task.async(fn -> tries_to_listen(port, fn -> send(test, :tried) end) end)
             assert_receive :tried, 5_000
             started = Service.start_bandit(place, {127, 0, 0, 1}, held)
             send(other.pid, :enough)

             assert Task.await(other) == :never_listened, "the place is never free"
             assert {:ok, bandit} = started
             Supervisor.stop(bandit)
           end
         end

         defp tries_to_listen(port, tried \\ fn -> :ok end) do
           case :gen_tcp.listen(port, ip: {127, 0, 0, 1}, reuseaddr: true) do
             {:ok, _} ->
               :listened

             {:error, :eaddrinuse} ->
               tried.()
               receive do: (:enough -> :never_listened), after: (0 -> tries_to_listen(port))
           end
         end

   See it fail on the code of step 4:

       own_network mix test test/recs_service/start_test.exs:$(line start_test.exs "nothing else can listen")

   The run gives 1 test, 1 failure, on "the place is never free", every time: the other process listens there in one of the 20 rounds. "of two starts at once at one place…" stays as it is.
6. Write docs/knowledge-base/on-linux-a-listener-given-so-reuseport-after-its-bind-lets-another-that-has-it-listen-beside-it-and-keeps-out-one-that-has-not.org, for `ADR-182 §Consequences: A comment in code or a test is a citation and nothing else`, by which a fact that took a run to establish is there before code cites it:

       #+TITLE: On Linux a listener given SO_REUSEPORT after its bind lets another that has it listen beside it, and keeps out one that has not

       *What it establishes.* On Linux, a socket that listens at a port without
       SO_REUSEPORT and is given it only then lets another listener that has it take
       the port beside it, and still keeps out one that has not. The port stays taken
       as the first of the two closes, and is free once both have. So a program can
       pass a port from one of its sockets to another with no moment at which a
       program that does not set SO_REUSEPORT could take it. All of them have
       SO_REUSEADDR here.

       *On the sources.* A run on Linux 7.3.7 on 2026-12-24, Elixir 1.19.5 on Erlang/OTP
       28.3, from =service/=, with the script in a scratch folder $S. It was run on Linux
       alone, and whether macOS does the same is not established. socket(7) of Linux
       says other than the run: that the option must be set on each socket, the first
       included, before it is bound. Erlang has the option =reuseport= as of OTP 26.0
       (=inet.erl= of its kernel application).

       =beside.exs=:

       #+begin_src elixir
       listen = fn options -> :gen_tcp.listen(20_000, [ip: {127, 0, 0, 1}, reuseaddr: true] ++ options) end

       said = fn label, options ->
         case listen.(options) do
           {:ok, socket} -> IO.puts("#{label}: listens") && :gen_tcp.close(socket)
           {:error, cause} -> IO.puts("#{label}: #{cause}")
         end
       end

       {:ok, first} = listen.([])
       said.("one with it, beside a first without it", reuseport: true)
       :ok = :inet.setopts(first, reuseport: true)
       said.("one without it, beside the first given it", [])
       {:ok, second} = listen.(reuseport: true)
       IO.puts("one with it, beside the first given it: listens")
       said.("one without it, beside both", [])
       :ok = :gen_tcp.close(first)
       said.("one without it, beside the second alone", [])
       :ok = :gen_tcp.close(second)
       said.("one without it, once both are closed", [])
       #+end_src

       #+begin_src sh
       elixir $S/beside.exs
       #+end_src

       #+begin_example
       one with it, beside a first without it: eaddrinuse
       one without it, beside the first given it: eaddrinuse
       one with it, beside the first given it: listens
       one without it, beside both: eaddrinuse
       one without it, beside the second alone: eaddrinuse
       one without it, once both are closed: listens
       #+end_example

   Run its script as it is written, from service/, with S a new folder of your scratchpad, by `own_network elixir $S/beside.exs`: it gives the output above.

   Then, in service/lib/recs_service/service.ex, start_bandit/3, with its citation, becomes the following, for `UC-239 §2f, §2f1: Start the records service` and `ADR-170 §Context: Write the records service in Elixir`; from inferences 108, 109 and 110. Bandit listens beside the held socket, which is closed only then; where the system refuses that, the held socket is closed and Bandit listens once more, and only where that is refused too is the place said to be taken:

         # UC-239 §2f, §2f1: Start the records service
         # docs/knowledge-base/on-linux-a-listener-given-so-reuseport-after-its-bind-lets-another-that-has-it-listen-beside-it-and-keeps-out-one-that-has-not.org: On Linux a listener given SO_REUSEPORT after its bind lets another that has it listen beside it, and keeps out one that has not
         def start_bandit(place, ip, held) do
           :inet.setopts(held, reuseport: true)
           beside = bandit(place, ip)
           :ok = :gen_tcp.close(held)

           case if(beside == {:error, :eaddrinuse}, do: bandit(place, ip), else: beside) do
             {:error, cause} when is_atom(cause) -> {:error, refusal(place, cause)}
             other -> other
           end
         end

         defp bandit(place, ip) do
           options = [transport_options: [reuseport: true]]

           case Bandit.start_link(plug: RecsService.Web, ip: ip, port: place.port, thousand_island_options: options) do
             {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) -> {:error, cause}
             other -> other
           end
         end

   The run of step 5 gives 1 test, 0 failures, and the tests touched 77 tests, 0 failures, with no warning of this project's code. "a place another process takes as the service comes to answer there…" goes through both of Bandit's tries.
7. See that a start succeeds where the system does not let Bandit listen beside the held socket, for `ADR-170 §Context: Write the records service in Elixir`, by which the service runs on macOS too, where that is not established; from inference 108. Without SO_REUSEPORT on the held socket Linux refuses it:

       cp lib/recs_service/service.ex "${TMPDIR:-/tmp}/service.ex.kept"
       sed -i '/:inet.setopts(held, reuseport: true)/d' lib/recs_service/service.ex
       touched
       mv "${TMPDIR:-/tmp}/service.ex.kept" lib/recs_service/service.ex
       touch lib/recs_service/service.ex

   The tests touched give 77 tests, 1 failure, "nothing else can listen at a start's place…", as the place is then free for a moment; each start that is to answer does. "of two starts at once at one place…" may fail too, on that moment.
8. See that a port nothing listens at is not said to be taken for want of SO_REUSEADDR, for `BR-261 §2: RECS_PLACE names the service's place for one start of it`, by which the next start answers at the place of a service just stopped, and `BR-242: Code is written only after a failing test of it`. The test "a start with RECS_PLACE answers there, beside the service at the place the file holds, and the next start is at the file's again" is there from task 3, and fails where the start listens without it:

       cp lib/recs_service/service.ex "${TMPDIR:-/tmp}/service.ex.kept"
       sed -i 's/ip: ip, reuseaddr: true/ip: ip/' lib/recs_service/service.ex
       own_network mix test test/recs_service/start_test.exs:$(line start_test.exs "a start with RECS_PLACE answers there, beside")
       mv "${TMPDIR:-/tmp}/service.ex.kept" lib/recs_service/service.ex
       touch lib/recs_service/service.ex

   The run gives 1 test, 1 failure, on "http://127.0.0.1:PORT is taken; …", said of a place where nothing listens.
9. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, first the tests touched, by `touched`: 77 tests, 0 failures; then `own_network mix test`, about 8 minutes: 827 tests, 0 failures, the 820 there were with the 6 that steps 1 and 2 add and the one of step 5;
   - from recs_db/, `own_network mix test`: 395 tests, 0 failures.
   Where "of two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite once more. No process and no recs-test-* folder of a test is left.
10. `git grep -n "UI-137\|UC-232\|IO-184" -- .` from service/ gives the 6 lines of user story 5, in config.ex, config_test.exs and start_test.exs, and none in service.ex; `git grep -n "cannot bind" -- lib` finds nothing. `git status --short` names service.ex, start_test.exs, start_copy_test.exs and the entry of step 6 alone. Commit the 4 files, each staged by its name, `git show --shortstat` giving 4 files changed, 257 insertions(+), 21 deletions(-), with this message above the attribution lines your session gives you:

       service: a start whose place is taken says so before it touches the records store or the copy

       A start listens at its place before it compares the records store with
       the copy, and lets it go only once the service listens there, so another
       start cannot take it in between. Where the system does not let the
       service listen beside the start, the start lets the place go first. A
       request sent there meanwhile waits, is cut off then, and never reaches
       the service.

       UC-239 §2, §2f, §2f1, §3: Start the records service
       BR-256 §4: However the service ends, nothing it started still holds its records store
       UI-143 §8, §9: The reply the service gives when a start fails
       IO-185 §1: Exit status and stream of a start that fails
       ADR-170 §Context: Write the records service in Elixir
