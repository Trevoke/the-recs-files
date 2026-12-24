---
carried-out: false
---
Every command is run in bash from service/ of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 3 is carried out, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is outside any copy of the repository. No start may land on port 4790 of the machine, where the system's own service is, so every run of tests is made in a network of its own, which reaches no port of the machine's, and no code from before task 3 is put back under the tests' support. The commands are

       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       line() { grep -n "test \"$2" test/recs_service/$1 | cut -d: -f1; }
       copy_test() { echo test/recs_service/start_copy_test.exs:$(line start_copy_test.exs "$1"); }
       touched() { own_network mix test test/recs_service/config_test.exs test/recs_service/start_test.exs $(copy_test "a start whose place is refused") $(copy_test "a start whose place is taken") $(copy_test "a start has its place"); }

   "The tests touched" are run by `touched`, in about 70 seconds.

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

   The tests touched give 76 tests, 0 failures, with no warning of this project's code.
5. See that a port nothing listens at is not said to be taken for want of SO_REUSEADDR, for `BR-261 §2: RECS_PLACE names the service's place for one start of it`, by which the next start answers at the place of a service just stopped, and `BR-242: Code is written only after a failing test of it`. The test "a start with RECS_PLACE answers there, beside the service at the place the file holds, and the next start is at the file's again" is there from task 3, and fails where the start listens without it:

       cp lib/recs_service/service.ex "${TMPDIR:-/tmp}/service.ex.kept"
       sed -i 's/ip: ip, reuseaddr: true/ip: ip/' lib/recs_service/service.ex
       own_network mix test test/recs_service/start_test.exs:$(line start_test.exs "a start with RECS_PLACE answers there, beside")
       mv "${TMPDIR:-/tmp}/service.ex.kept" lib/recs_service/service.ex
       touch lib/recs_service/service.ex

   The run gives 1 test, 1 failure, on "http://127.0.0.1:PORT is taken; …", said of a place where nothing listens.
6. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, first the tests touched, by `touched`: 76 tests, 0 failures; then `own_network mix test`, about 8 minutes: 826 tests, 0 failures, the 820 there were with the 6 that steps 1 and 2 add;
   - from recs_db/, `own_network mix test`: 395 tests, 0 failures.
   Where "of two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite once more. No process and no recs-test-* folder of a test is left.
7. `git grep -n "UI-137\|UC-232\|IO-184" -- .` from service/ gives the 6 lines of user story 5, in config.ex, config_test.exs and start_test.exs, and none in service.ex; `git grep -n "cannot bind" -- lib` finds nothing. `git status --short` names service.ex, start_test.exs and start_copy_test.exs alone. Commit the 3 files, each staged by its name, `git show --shortstat` giving 3 files changed, 158 insertions(+), 21 deletions(-), with this message above the attribution lines your session gives you:

       service: a start whose place is taken says so before it touches the records store or the copy

       A start listens at its place before it compares the records store with
       the copy, and lets it go only as the service comes to answer there. A
       request sent there meanwhile waits, is cut off then, and never reaches
       the service.

       UC-239 §2, §2f, §2f1, §3: Start the records service
       BR-256 §4: However the service ends, nothing it started still holds its records store
       UI-143 §8, §9: The reply the service gives when a start fails
       IO-185 §1: Exit status and stream of a start that fails
