---
carried-out: c7b7738c2dd0ee7bca9d74fa0c399aae58b30dfd
---
Every command is run in bash from service/ of the worktree, on the branch trf-2026-12-23-place-epic-2, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is outside any copy of the repository. No start may land on port 4790 of the machine, where the system's own service is, so every run of tests but those of step 12 is made in a network of its own, which reaches no port of the machine's, by

       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       line() { grep -n "test \"$2" test/recs_service/$1 | cut -d: -f1; }
       touched() { own_network mix test test/recs_service/config_test.exs test/recs_service/start_test.exs test/recs_service/start_copy_test.exs:$(line start_copy_test.exs "a start whose place is refused"); }

   "The tests touched" are run by `touched`, in about a minute. The inner unshare gives the tests the user they have outside, without which root reads the files the tests close.

1. In service/test/recs_service/config_test.exs, have the test "a RECS_PLACE out of the form of a place is refused with its value, whatever the file holds" run over a file out of its form and an empty one too, for `BR-261 §4: RECS_PLACE names the service's place for one start of it`, by whose rule the file is not read where RECS_PLACE is set, and `UI-143 §7: The reply the service gives when a start fails`. Its name and citations stay, and it becomes

         test "a RECS_PLACE out of the form of a place is refused with its value, whatever the file holds" do
           for content <- ["http://127.0.0.1:4800\n", "127.0.0.1:4800\n", ""],
               folder = checkout!("recs-test-checkout", nil, content),
               value <- @out_of_form ++ ["http://127.0.0.1:4900\r"] do
             assert_raise ArgumentError, "RECS_PLACE does not name a place: " <> value, fn -> place_in(folder, value) end
           end
         end

   The code is right already, so see the test fail on code changed to read the file before it refuses RECS_PLACE, on which the test as it was passes, for `BR-242: Code is written only after a failing test of it`:

       cp lib/recs_service/config.ex "${TMPDIR:-/tmp}/config.ex.kept"
       sed -i 's/|| raise ArgumentError, "RECS_PLACE does not name a place: " <> first_line(value)$/|| (named_place() \&\& raise(ArgumentError, "RECS_PLACE does not name a place: " <> first_line(value)))/' lib/recs_service/config.ex
       own_network mix test test/recs_service/config_test.exs
       mv "${TMPDIR:-/tmp}/config.ex.kept" lib/recs_service/config.ex
       touch lib/recs_service/config.ex
       own_network mix test test/recs_service/config_test.exs

   The first run gives 28 tests, 1 failure, this test, as the path of docs/records-service.place is said in place of RECS_PLACE; the second, on the code as it is, 28 tests, 0 failures. `git diff --shortstat` gives 1 file changed, 3 insertions(+), 3 deletions(-). Commit the file, staged by its name, with this message above the attribution lines your session gives you:

       tests: a refused RECS_PLACE is said whatever the file holds, one out of its form or empty included

       BR-261 §4: RECS_PLACE names the service's place for one start of it
       UI-143 §7: The reply the service gives when a start fails

2. In config_test.exs, remove the four tests, each with the line of its citation, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`, as each cites UI-137 or UC-232 §4, both withdrawn: "an HTTP port that is no whole number from 0 to 65535 raises RECS_PORT is not a port, with its value", "an HTTP host that is empty raises RECS_HOST is not an IP address", "an HTTP port that reads well is the number it reads as, and 4790 where none is set" and "an HTTP host that reads well is the address it reads as, and 127.0.0.1 where none is set". The test "RECS_HOST and RECS_PORT change nothing of the place found" stays.
3. In service/test/recs_service/start_test.exs, for the same record, remove the four tests, each with the lines of its citations: "an HTTP port that is no number is refused as RECS_PORT is not a port, with its value as given", "an HTTP port past 65535 is refused as RECS_PORT is not a port, with its value as given", "an HTTP host that is no IP address is refused as RECS_HOST is not an IP address, with its value as given" and "the service started on an HTTP port the test gives is asked on that port". Two tests name their place by RECS_PLACE from now on, and keep their names, citations and words until task 4: in "an HTTP port in use is refused as cannot bind its address, address already in use" the start becomes `run_service(%{"RECS_PLACE" => "http://127.0.0.1:#{port}"})`, and in "an HTTP host the machine does not have is refused as cannot bind its address, can't assign requested address" it becomes `run_service(%{"RECS_PLACE" => "http://192.0.2.1:#{port}"})`.
4. In start_test.exs, extend the tests' own checkout! with the file that names the service's place, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`. Right below `@file_name "docs/records-store.name"` goes `@place_file "docs/records-service.place"`, and checkout! becomes

         defp checkout!(folder, content, git \\ :folder, place \\ nil) do
           File.mkdir_p!(Path.join(folder, "docs"))
           File.mkdir_p!(Path.join(folder, "service"))
           if git == :folder, do: File.mkdir_p!(Path.join(folder, ".git")), else: File.write!(Path.join(folder, ".git"), "gitdir: elsewhere\n")
           if content, do: File.write!(Path.join(folder, @file_name), content)
           if place, do: File.write!(Path.join(folder, @place_file), place)
           Path.join(folder, "service")
         end

   Right above the citation of the test "the service given RECS_RELATE_ADDRESS and RECS_RUN_RELATE starts as it would without them", add the following, for `UC-239 §2, §2c1, §2d, §2d1, §2e, §2e1: Start the records service`, `BR-258: Every system's service is at one usual place by default`, `BR-259 §1: A committed file names another place for a system's service`, `BR-261 §1, §2, §3, §4: RECS_PLACE names the service's place for one start of it`, `IO-187 §host: The file that names the service's place`, `UI-143 §5, §6, §7, §11: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inferences 69, 73, 97, 103 and 105. 999.1.1.1 is a host with no address that no name server is asked for:

         defp answered!(started, port, said) do
           assert match?({:answering, %{http_port: ^port}}, started), "#{said}, port #{port}, and not #{inspect(started)}"
           assert http_get(port, "/projections/ADR") =~ ~r/\AHTTP\/1\.[01] 200 /, said
         end

         # UC-239 §2: Start the records service
         # BR-259 §1: A committed file names another place for a system's service
         # BR-261 §1, §2: RECS_PLACE names the service's place for one start of it
         test "a start with RECS_PLACE answers there, beside the service at the place the file holds, and the next start is at the file's again" do
           {named, given} = {free_port(), free_port()}
           content = "http://127.0.0.1:#{named}\n"
           folder = make_folder!("recs-test-checkout")
           service = checkout!(folder, nil, :folder, content)

           first = run_service(%{"RECS_PLACE" => nil}, service)
           answered!(first, named, "the first service answers at the place the file holds")
           second = run_service(%{"RECS_PLACE" => "http://127.0.0.1:#{given}"}, service)
           answered!(second, given, "the second answers at the place RECS_PLACE names")
           answered!(first, named, "the first still answers at its own")
           stop_service(first)
           stop_service(second)
           third = run_service(%{"RECS_PLACE" => nil}, service)
           answered!(third, named, "the next start answers at the place the file holds")
           stop_service(third)

           assert File.read!(Path.join(folder, @place_file)) == content, "the file is left as it was"
         end

         # BR-261 §3: RECS_PLACE names the service's place for one start of it
         test "a start with an empty RECS_PLACE answers at the place the file holds" do
           port = free_port()
           service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "http://127.0.0.1:#{port}\n")

           started = run_service(%{"RECS_PLACE" => ""}, service)
           answered!(started, port, "the service answers at the place the file holds")
           stop_service(started)
         end

         # BR-258: Every system's service is at one usual place by default
         # BR-261: RECS_PLACE names the service's place for one start of it
         test "a start with RECS_PLACE answers there, whatever the file, RECS_HOST and RECS_PORT hold" do
           port = free_port()
           service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "127.0.0.1:4800\n")
           env = %{"RECS_PLACE" => "http://127.0.0.1:#{port}", "RECS_HOST" => "localhost", "RECS_PORT" => "abc"}

           started = run_service(env, service)
           answered!(started, port, "the service answers at the place RECS_PLACE names")
           stop_service(started)
         end

         # IO-187 §host: The file that names the service's place
         test "a start at a place whose host is a name answers at the IPv4 address of that name" do
           port = free_port()

           started = run_service(%{"RECS_PLACE" => "http://LocalHost:#{port}"})
           answered!(started, port, "the service answers at 127.0.0.1")
           stop_service(started)
         end

         # IO-187 §host: The file that names the service's place
         # UI-143: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start at a place whose host has no address is refused with the place as it is named, and why" do
           place = "http://999.1.1.1:#{free_port()}"

           assert assert_refused(run_service(%{"RECS_PLACE" => place})) == @did_not_start <> place <> ": non-existing domain"
         end

         # UC-239 §2e, §2e1: Start the records service
         # BR-261 §4: RECS_PLACE names the service's place for one start of it
         # UI-143 §7: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start with RECS_PLACE out of the form of a place is refused with its value, whatever the file holds" do
           service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "http://127.0.0.1:#{free_port()}\n")

           assert assert_refused(run_service(%{"RECS_PLACE" => "127.0.0.1:4900"}, service)) ==
                    @did_not_start <> "RECS_PLACE does not name a place: 127.0.0.1:4900"
         end

         # UC-239 §2, §2c1, §2e1: Start the records service
         test "a start whose folder of the records store and whose place are both refused says the folder's" do
           assert assert_refused(run_service(%{"RECS_STORE" => "library/store", "RECS_PLACE" => "127.0.0.1:4900"})) ==
                    @did_not_start <> "RECS_STORE is not an absolute path: library/store"
         end

         # UC-239 §2d, §2d1: Start the records service
         # UI-143 §5, §6, §11: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start with a file out of the form of a place is refused with its path, and the line it holds, that it holds more than one or that it is empty" do
           for {content, why} <- [
                 {"127.0.0.1:4800\n", "127.0.0.1:4800"},
                 {"http://127.0.0.1:4800\nhttp://127.0.0.1:4900\n", "it holds more than one line"},
                 {"", "it is empty"}
               ] do
             folder = make_folder!("recs-test-checkout")
             service = checkout!(folder, nil, :folder, content)

             assert assert_refused(run_service(%{"RECS_PLACE" => nil}, service)) ==
                      @did_not_start <> Path.join(folder, @place_file) <> " does not name a place: " <> why
           end
         end

5. In service/test/recs_service/start_copy_test.exs, extend worktree! in the same way, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`:

         defp worktree!(copy_from \\ nil, place \\ nil) do
           worktree = make_folder!("recs-test-worktree")
           File.mkdir_p!(Path.join(worktree, ".git"))
           File.mkdir_p!(Path.join(worktree, "service"))
           if copy_from, do: copy_as_checked_out!(copy_from, Path.join(worktree, "records/store"))
           if place, do: File.mkdir_p!(Path.join(worktree, "docs"))
           if place, do: File.write!(Path.join(worktree, "docs/records-service.place"), place)
           {Path.join(worktree, "service"), Path.join(worktree, "records/store")}
         end

   and right above `defp rule_id(store) do` add, for `UC-239 §2, §2d1, §2e1, §3: Start the records service` and `UI-143 §5, §7: The reply the service gives when a start fails`; from inferences 68, 73 and 105:

         # UC-239 §2, §2d1, §2e1, §3: Start the records service
         # UI-143 §5, §7: The reply the service gives when a start fails
         test "a start whose place is refused, or has no address, replaces no records store with a copy that is ahead of it, and changes neither" do
           base = store_with!([Enum.at(@titles, 0)])
           ahead = store_as_copied!(base)
           write_rules!(ahead, [Enum.at(@titles, 1)])
           no_address = "http://999.1.1.1:#{free_port()}"

           for {given, content, line} <- [
                 {"127.0.0.1:4900", nil, fn _ -> "RECS_PLACE does not name a place: 127.0.0.1:4900" end},
                 {nil, "127.0.0.1:4800\n", &(&1 <> " does not name a place: 127.0.0.1:4800")},
                 {no_address, nil, fn _ -> no_address <> ": non-existing domain" end}
               ] do
             store = store_as_copied!(base)
             {folder, copy} = worktree!(ahead, content)
             file = Path.join(Path.dirname(folder), "docs/records-service.place")
             before = {snapshot(store), snapshot(copy)}

             assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)) == @did_not_start <> line.(file)
             assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
             assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
           end
         end

6. See them fail, for `BR-242: Code is written only after a failing test of it`. begin_service still gives each start RECS_PORT, a free one, so the code that does not read RECS_PLACE yet answers there, and never at 4790. The tests touched give 70 tests, 10 failures: the 8 below, and the two that name their place by RECS_PLACE since step 3. "a start with RECS_PLACE answers there, whatever the file, RECS_HOST and RECS_PORT hold" fails on "the service did not start: RECS_HOST is not an IP address: localhost"; each other on {:answering, …}, at a port that is not the one named, or where a refusal is asked:
   - the seven of step 4 but "a start whose folder of the records store and whose place are both refused says the folder's", which holds already, and is seen to fail in step 10;
   - the one of step 5.
7. The guard of begin_service, from inferences 98 and 106, seen to fail by a test kept in no commit, from inference 100. Write service/test/recs_service/support_scratch_test.exs:

       defmodule RecsService.SupportScratchTest do
         use RecsService.RelateCase, async: false

         test "no start is made at port 4790, however it is named, and the environment and the folder are as they were" do
           before = {System.get_env("RECS_PLACE"), File.cwd!(), Enum.sort(Port.list())}

           for {place, content} <- [
                 {nil, nil},
                 {"", nil},
                 {"http://127.0.0.1:4790", nil},
                 {"http://localhost:04790", "http://127.0.0.1:4800\n"},
                 {nil, "http://127.0.0.1:4790\n"},
                 {"", "http://localhost:4790"}
               ] do
             folder = make_folder!("recs-test-checkout")
             File.mkdir_p!(Path.join(folder, ".git"))
             File.mkdir_p!(Path.join(folder, "docs"))
             if content, do: File.write!(Path.join(folder, "docs/records-service.place"), content)

             assert_raise ExUnit.AssertionError, ~r/4790/, fn -> begin_service(%{"RECS_PLACE" => place}, folder) end
             assert {System.get_env("RECS_PLACE"), File.cwd!(), Enum.sort(Port.list())} == before
           end
         end
       end

   `own_network mix test test/recs_service/support_scratch_test.exs` gives 1 test, 1 failure, "Expected exception ExUnit.AssertionError but nothing was raised": the start is made, at the free port of RECS_PORT.
8. In service/test/support/relate_case.ex, for `BR-258: Every system's service is at one usual place by default` and `BR-239: A test uses the tests' own fixtures and setup before adding its own`, the opening of begin_service, down to the line that makes HOME, becomes the following. The port a start is awaited at is the one of its place, and the free one where its place is refused:

         def begin_service(env \\ %{}, folder \\ nil, opts \\ []) do
           dir = make_folder!("recs-test-service")
           free_port = free_port()

           env =
             Map.merge(
               %{
                 "RECS_STORE" => Path.join(dir, "store"),
                 "RECS_RELATE_BIN" => RecsService.Config.relate_bin(),
                 "RECS_PORT" => "#{free_port}",
                 "RECS_PLACE" => "http://127.0.0.1:#{free_port}",
                 "HOME" => Path.join(dir, "home")
               },
               env
             )

           http_port = port_to_answer_at!(env["RECS_PLACE"], folder || dir) || free_port
           File.mkdir_p!(env["HOME"])

   and right above `def await_started(` goes

         @usual_port 4790

         # BR-258: Every system's service is at one usual place by default
         defp port_to_answer_at!(named, folder) do
           before = System.get_env("RECS_PLACE")
           put_place(named)

           try do
             %{port: port} = File.cd!(folder, &RecsService.Config.place/0)
             if port == @usual_port, do: flunk("a test starts no service at port #{@usual_port}, where the system's own is")
             port
           rescue
             ArgumentError -> nil
           after
             put_place(before)
           end
         end

         defp put_place(nil), do: System.delete_env("RECS_PLACE")
         defp put_place(named), do: System.put_env("RECS_PLACE", named)

   The command of step 7 gives 1 test, 0 failures. Then `rm test/recs_service/support_scratch_test.exs`. The guard comes before the code that reads RECS_PLACE, and is not taken out again, not even for a moment.
9. The code, for the records of steps 4 and 5; from inference 105. In service/lib/recs_service/config.ex remove http_ip and http_port, the last two functions, and the empty line before each; nothing else reads RECS_HOST or RECS_PORT. In service/lib/recs_service/service.ex the opening of children, down to the line before its list, becomes

         # UC-239 §2, §3: Start the records service
         def children do
           store = Config.store()
           place = Config.place()
           ip = ip!(place)

   its `[Config.http_ip(), Config.http_port()]` becomes `[ip, place.port]`, and what follows children, to the end of the file, becomes the following. The clause for an address of eight parts goes, as no IPv6 address is in the form of a place, and the citation of UI-137 and the words under it stay until task 4:

         # IO-187 §host: The file that names the service's place
         # UI-143: The reply the service gives when a start fails
         defp ip!(%{place: place, host: host}) do
           case :inet.getaddr(String.to_charlist(host), :inet) do
             {:ok, ip} -> ip
             {:error, cause} -> raise ArgumentError, "#{place}: #{:inet.format_error(cause)}"
           end
         end

         # UI-137: The reply the service gives when a start fails
         def start_bandit(ip, port) do
           case Bandit.start_link(plug: RecsService.Web, ip: ip, port: port) do
             {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) ->
               {:error, "cannot bind #{:inet.ntoa(ip)}:#{port}: #{:inet.format_error(cause)}"}

             other ->
               other
           end
         end
       end

   The tests touched give 70 tests, 0 failures, with no warning.
10. See the test of the order of step 2 of `UC-239 §2: Start the records service` fail where the place is found first, for `BR-242: Code is written only after a failing test of it`:

       cp lib/recs_service/service.ex "${TMPDIR:-/tmp}/service.ex.kept"
       sed -i 's/^    store = Config.store()$/    place = Config.place()/;t;s/^    place = Config.place()$/    store = Config.store()/' lib/recs_service/service.ex
       own_network mix test test/recs_service/start_test.exs:$(line start_test.exs "a start whose folder of the records store")
       mv "${TMPDIR:-/tmp}/service.ex.kept" lib/recs_service/service.ex
       touch lib/recs_service/service.ex

   Without the touch mix keeps the changed copy it compiled, as the file put back is as long and older. The run gives 1 test, 1 failure: the line said is "the service did not start: RECS_PLACE does not name a place: 127.0.0.1:4900". Run the tests touched once more: 70 tests, 0 failures. Then show, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`, that nothing else changed: `git status --short` names config.ex, service.ex, relate_case.ex and the three test files alone; `git diff --shortstat` gives 6 files changed, 174 insertions(+), 95 deletions(-); and `git grep -n "RECS_PORT\|RECS_HOST\|http_ip" -- lib` finds nothing. Commit the 6 files, each staged by its name, with this message above the attribution lines your session gives you:

       service: it answers at the place RECS_PLACE or the committed file names

       A start finds the folder of the records store, then its place and the
       address of its host, before it touches the records store or the copy.
       RECS_HOST and RECS_PORT are read no more, and no test starts a service at
       port 4790.

       UC-239 §2, §2d, §2d1, §2e, §2e1: Start the records service
       BR-258: Every system's service is at one usual place by default
       BR-259 §1: A committed file names another place for a system's service
       BR-261 §1, §2, §3, §4: RECS_PLACE names the service's place for one start of it
       IO-187 §host: The file that names the service's place
       UI-143 §5, §6, §7, §11: The reply the service gives when a start fails
       IO-185 §1: Exit status and stream of a start that fails

11. The end of RECS_PORT in begin_service, from inferences 98 and 100, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`. Write service/test/recs_service/support_scratch_test.exs, kept in no commit:

       defmodule RecsService.SupportScratchTest do
         use RecsService.RelateCase, async: false

         test "a start is given RECS_PLACE and no RECS_PORT" do
           {:answering, %{http_port: port, service: {{os_pid, _}, _}}} = service = run_service()
           named = for "RECS_P" <> _ = set <- String.split(File.read!("/proc/#{os_pid}/environ"), "\0"), do: set
           stop_service(service)

           assert named == ["RECS_PLACE=http://127.0.0.1:#{port}"]
         end
       end

    `own_network mix test test/recs_service/support_scratch_test.exs` gives 1 test, 1 failure, as RECS_PORT is given beside RECS_PLACE. In begin_service of relate_case.ex remove the line `"RECS_PORT" => "#{free_port}",`, and take RECS_HOST out of the names of `unset =`, which becomes

       unset =
         for name <- ~w(RECS_RUN_RELATE RECS_RELATE_ADDRESS XDG_DATA_HOME), not Map.has_key?(env, name),

    The same command gives 1 test, 0 failures; then `rm test/recs_service/support_scratch_test.exs`. From here on the code from before step 9 is never put back under this begin_service: it would answer at 4790. A changed copy is made from the new code. Nor is the command of the entry of docs/knowledge-base/ on a committed copy's lock files run before task 5 changes it, from inference 107.
12. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
    - from service/, first the tests touched, by `touched`: 70 tests, 0 failures; then `setsid -w mix test`, about 8 minutes: 820 tests, 0 failures, the 819 there were less the 8 of steps 2 and 3 and with the 9 of steps 4 and 5;
    - from recs_db/, `mix test`: 395 tests, 0 failures.
    Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite once more. No process and no recs-test-* folder of a test is left.
13. `git status --short` names relate_case.ex alone, and `git diff --shortstat` gives 1 file changed, 1 insertion(+), 2 deletions(-). Commit it, staged by its name, `git status --short` empty after, with this message above the attribution lines your session gives you:

       tests: a start is given RECS_PLACE alone

       The code reads RECS_PORT no more, so begin_service gives it no more.

       BR-239: A test uses the tests' own fixtures and setup before adding its own
