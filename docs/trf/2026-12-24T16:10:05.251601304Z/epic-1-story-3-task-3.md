---
carried-out: 7454723f095b56be7ca223ad17ee6aaa7c682a7b
---
Every command is run in bash from recs_db/ of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 2 is carried out and its guard finds the place by both names of the folder, as inference 123 says, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is a folder outside any copy of the repository, in no git worktree, and of ASCII letters alone. No recs-db that a test, a check or a run made to fail starts may ask at port 4790, where the system's own service is, as a proposal sent there would be written to the system's own records: every run is made in a network of its own, which reaches no port of the machine's, and every run of tests first sees that nothing answers at 4790 there. The order of the steps keeps it so at each commit. The commands are

       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       tests() { own_network sh -c 'curl -s -o /dev/null http://127.0.0.1:4790/; [ $? = 7 ] || { echo "something answers at 4790"; exit 1; }; exec mix test "$@"' sh "$@"; }
       scratch() {
         { head -n -1 test/recs_db/main_test.exs | sed 's/^defmodule RecsDb.MainTest/defmodule RecsDb.SupportScratchTest/'; for f in "$@"; do echo; sed 's/^  test /  @tag :scratch\n  test /' "$S/$f"; done; echo end; } >test/recs_db/support_scratch_test.exs
         tests test/recs_db/support_scratch_test.exs --only scratch
         rm test/recs_db/support_scratch_test.exs
       }

   S is a new folder of your scratchpad, outside the worktree. A difference below is given as git writes one, from the root of the worktree, with a line or two around each change, and `git apply` takes it from there once the 7 spaces before each line are gone.

1. The tests' support, and the 5 citations of UI-122, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`, `BR-260 §1: --service names the service's place for one call of recs-db` and `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`; from inferences 115 and 120. A test's server can give more than one answer, one to a request, and an answer can be a function run when its request has come. run takes a call's environment, by which a test can name RECS_SERVICE beside a file; where the test gives none, RECS_SERVICE is still http://127.0.0.1:1. ended takes what the shell is to do before recs-db, and each_ended a folder. In recs_db/test/recs_db/main_test.exs:

       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -12,6 +12,8 @@ defmodule RecsDb.MainTest do

       -  defp serve(body, status \\ "200 OK"),
       -    do: serve_bytes("HTTP/1.1 #{status}\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\nconnection: close\r\n\r\n" <> body)
       +  defp serve(body, status \\ "200 OK"), do: serve_bytes(answer(body, status))

       -  defp serve_bytes(bytes) do
       +  defp answer(body, status \\ "200 OK"),
       +    do: "HTTP/1.1 #{status}\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\nconnection: close\r\n\r\n" <> body
       +
       +  defp serve_bytes(answers) do
            {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
       @@ -21,8 +23,10 @@ defmodule RecsDb.MainTest do
            spawn_link(fn ->
       -      {:ok, socket} = :gen_tcp.accept(listen)
       -      {:ok, _} = :gen_tcp.recv(socket, 0)
       +      for answer <- List.wrap(answers) do
       +        {:ok, socket} = :gen_tcp.accept(listen)
       +        {:ok, _} = :gen_tcp.recv(socket, 0)

       -      send(me, {:request, port})
       -      :gen_tcp.send(socket, bytes)
       -      :gen_tcp.close(socket)
       +        send(me, {:request, port})
       +        :gen_tcp.send(socket, if(is_function(answer), do: answer.(), else: answer))
       +        :gen_tcp.close(socket)
       +      end
            end)
       @@ -51,11 +55,12 @@ defmodule RecsDb.MainTest do

       -  defp run(shell, args \\ ["show", "UL-20261015-jvrn"], port \\ nil, dir \\ RecsDb.TestTmp.dir(), locale \\ []) do
       -    {argv, recs_service, place} =
       +  defp run(shell, args \\ ["show", "UL-20261015-jvrn"], port \\ nil, dir \\ RecsDb.TestTmp.dir(), env \\ []) do
       +    {argv, place} =
              case port || serve(JSON.encode!(@record)) do
       -        {:recs_service, service} -> {args, service, @nowhere}
       -        {:place, place} -> {args, @nowhere, place}
       -        port when is_integer(port) -> {["--service", "http://127.0.0.1:#{port}" | args], @nowhere, @nowhere}
       -        service -> {["--service", service | args], @nowhere, @nowhere}
       +        {:place, place} -> {args, place}
       +        port when is_integer(port) -> {["--service", "http://127.0.0.1:#{port}" | args], @nowhere}
       +        service -> {["--service", service | args], @nowhere}
              end

       +    env = Map.merge(%{"RECS_SERVICE" => @nowhere}, Map.new(env))
       +
            # BR-258: Every system's service is at one usual place by default
       @@ -74,5 +79,5 @@ defmodule RecsDb.MainTest do
            given = "[#{Enum.map_join(argv, ", ", &~s("#{&1}"))}]"
       -    elixir = ~s[RECS_SERVICE='#{recs_service}' elixir -pa "#{ebin}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e 'argv = #{given}; #{@guard}' -e 'RecsDb.Main.main(#{given})' 2>"#{errors}"; echo $? >"#{status}"]
       +    elixir = ~s[elixir -pa "#{ebin}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e 'argv = #{given}; #{@guard}' -e 'RecsDb.Main.main(#{given})' 2>"#{errors}"; echo $? >"#{status}"]

       -    System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", elixir)], cd: dir, env: locale)
       +    System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", elixir)], cd: dir, env: env)

       @@ -81,3 +86,3 @@ defmodule RecsDb.MainTest do
            if ended == "#{@refused}\n",
       -      do: flunk("recs-db was not run, as a place it is given, or finds from its folder, has port 4790, where the system's own service is: #{inspect(argv)}, RECS_SERVICE #{inspect(recs_service)}, its file given #{inspect(place)}")
       +      do: flunk("recs-db was not run, as a place it is given, or finds from its folder, has port 4790, where the system's own service is: #{inspect(argv)}, RECS_SERVICE #{inspect(env["RECS_SERVICE"])}, its file given #{inspect(place)}")

       @@ -235,5 +240,5 @@ defmodule RecsDb.MainTest do

       -    defp ended(args, service, dir \\ RecsDb.TestTmp.dir(), locale \\ []) do
       +    defp ended(args, service, dir \\ RecsDb.TestTmp.dir(), env \\ [], before \\ "") do
              out = Path.join(dir, "stdout")
       -      {errors, status} = run(~s[(ELIXIR) >"#{out}"], args, service, dir, locale)
       +      {errors, status} = run(~s[#{before}(ELIXIR) >"#{out}"], args, service, dir, env)
              {status, File.read!(out), errors}
       @@ -336,3 +341,3 @@ defmodule RecsDb.MainTest do
              calls
       -      |> Enum.map(fn {args, service} -> {args, service, RecsDb.TestTmp.dir()} end)
       +      |> Enum.map(fn call -> if tuple_size(call) == 2, do: Tuple.insert_at(call, 2, RecsDb.TestTmp.dir()), else: call end)
              |> Task.async_stream(fn {args, service, dir} -> ended(args, service, dir, locale) end, max_concurrency: 8, timeout: 60_000)
       @@ -341,16 +346,22 @@ defmodule RecsDb.MainTest do

       -    defp assert_reaches(spellings) do
       -      proposals = [%{"id" => "TRF-7", "title" => "Define a quote", "source" => "EX-4", "source_title" => "Quote", "records" => 1, "retires" => 0}]
       +    @proposals [%{"id" => "TRF-7", "title" => "Define a quote", "source" => "EX-4", "source_title" => "Quote", "records" => 1, "retires" => 0}]

       +    defp proposals_ended(flags, warned \\ "") do
       +      {"0\n", if(flags == [], do: "TRF-7: Define a quote, for EX-4: Quote (proposes 1, retires 0)\n", else: JSON.encode!(@proposals) <> "\n"), warned}
       +    end
       +
       +    defp serve_proposals, do: serve(JSON.encode!(@proposals))
       +
       +    defp at(port), do: "http://127.0.0.1:#{port}"
       +
       +    defp assert_reaches(spellings) do
              calls =
                for spelling <- spellings, flags <- [[], ["--json"]], placed <- [&(&1 ++ &2), &(&2 ++ &1)] do
       -          [named, other, recs_service] = for _ <- 1..3, do: serve(JSON.encode!(proposals))
       -          argv = placed.(spelling.("http://127.0.0.1:#{named}", "http://127.0.0.1:#{other}"), flags ++ ["proposals"])
       -          line = if flags == [], do: "TRF-7: Define a quote, for EX-4: Quote (proposes 1, retires 0)\n", else: JSON.encode!(proposals) <> "\n"
       -          {argv, named, [other, recs_service], line}
       +          [named, other, in_file] = for _ <- 1..3, do: serve_proposals()
       +          {placed.(spelling.(at(named), at(other)), flags ++ ["proposals"]), named, [other, in_file], proposals_ended(flags)}
                end

       -      ended = each_ended(for {argv, _, [_, recs_service], _} <- calls, do: {argv, {:recs_service, "http://127.0.0.1:#{recs_service}"}})
       +      ended = each_ended(for {argv, _, [_, in_file], _} <- calls, do: {argv, {:place, at(in_file) <> "\n"}})

       -      for {{argv, named, others, line}, ended} <- Enum.zip(calls, ended) do
       +      for {{argv, named, others, expected}, ended} <- Enum.zip(calls, ended) do
                said = Enum.join(argv, " ")
       @@ -360,3 +371,3 @@ defmodule RecsDb.MainTest do
                # IO-182 §0: Exit statuses and streams of recs-db
       -        assert ended == {"0\n", line, ""}, "#{said} ends 0, the answer of the service at port #{named} on standard output and nothing on standard error"
       +        assert ended == expected, "#{said} ends 0, the answer of the service at port #{named} on standard output and nothing on standard error"
                # UI-144: The reply recs-db gives when the service cannot be reached or fails
       @@ -365,3 +376,3 @@ defmodule RecsDb.MainTest do
                for other <- others do
       -          # UI-122: The reply recs-db gives when the service cannot be reached or fails
       +          # BR-260 §1: --service names the service's place for one call of recs-db
                  refute_received {:request, ^other}, "#{said} sends nothing to the service at port #{other}"
       @@ -383,3 +394,3 @@ defmodule RecsDb.MainTest do

       -    test "--service=URL, before the command or after it, ends 3 where nothing answers at URL, or no URL is after the =, the address and why on standard error alone, sending nothing to the service RECS_SERVICE names" do
       +    test "--service=URL, before the command or after it, ends 3 where nothing answers at URL, or no URL is after the =, the address and why on standard error alone, sending nothing to the service the file names" do
              calls =
       @@ -394,6 +405,6 @@ defmodule RecsDb.MainTest do

       -      for {{argv, recs_service, line}, ended} <- Enum.zip(calls, each_ended(for {argv, port, _} <- calls, do: {argv, {:recs_service, "http://127.0.0.1:#{port}"}})) do
       +      for {{argv, in_file, line}, ended} <- Enum.zip(calls, each_ended(for {argv, port, _} <- calls, do: {argv, {:place, at(port) <> "\n"}})) do
                said = Enum.join(argv, " ")

       -        # UI-122: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
       @@ -401,4 +412,4 @@ defmodule RecsDb.MainTest do
                       "#{said} ends 3, the one line #{inspect(line)} on standard error and nothing on standard output"
       -        # UI-122: The reply recs-db gives when the service cannot be reached or fails
       -        refute_received {:request, ^recs_service}, "#{said} sends nothing to the service RECS_SERVICE names"
       +        # BR-260 §1: --service names the service's place for one call of recs-db
       +        refute_received {:request, ^in_file}, "#{said} sends nothing to the service the file names"
              end
       @@ -478,8 +489,8 @@ defmodule RecsDb.MainTest do

       -    test "under LC_ALL=C an address of letters outside ASCII, given by --service or RECS_SERVICE, ends 3, the address as given on standard error alone" do
       +    test "under LC_ALL=C an address of letters outside ASCII, given by --service, ends 3, the address as given on standard error alone" do
              warned = warned()
       -      calls = for service <- ["é", {:recs_service, "é"}], flags <- [[], ["--json"]], do: {flags ++ ["proposals"], service}
       +      calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], "é"}

              for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
       -        # UI-122: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
       @@ -490,9 +501,9 @@ defmodule RecsDb.MainTest do

       -    test "under LC_ALL=C an address holding a byte that is not UTF-8, given by --service or RECS_SERVICE, ends 3, the address as given on standard error alone" do
       +    test "under LC_ALL=C an address holding a byte that is not UTF-8, given by --service, ends 3, the address as given on standard error alone" do
              warned = warned()
              address = "http://127.0.0.1:1/" <> <<0xE9>>
       -      calls = for service <- [address, {:recs_service, address}], flags <- [[], ["--json"]], do: {flags ++ ["proposals"], service}
       +      calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], address}

              for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
       -        # UI-122: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db

   What each test this changes asserts, and what allows it, from `BR-238 §1: A test is removed or loosened only where a record it cites was withdrawn`, the withdrawn record being UI-122, which each of them cites:
   - "--service=URL, before the command or after it, reaches the service at URL and no other…" and "--service given more than once…", both through assert_reaches, assert as much as before: the third service, sent nothing, is the one the file names, where RECS_SERVICE named it. Its citation of UI-122 becomes `BR-260 §1: --service names the service's place for one call of recs-db`;
   - "--service=URL, before the command or after it, ends 3…" asserts as much as before, of the service the file names, as its name now says. Its two citations become `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails` and `BR-260 §1: --service names the service's place for one call of recs-db`;
   - "under LC_ALL=C an address of letters outside ASCII…" and "under LC_ALL=C an address holding a byte that is not UTF-8…" assert less: the two calls of each that gave RECS_SERVICE alone go, and the two with --service stay, their names following. The citation of each becomes `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`.

   No test is removed, and no other test changes. `tests` gives 406 tests, 0 failures, main.ex still reading RECS_SERVICE.
2. The new tests, for `UC-236 §1, §1a, §1b, §2c, §2c1: Send a proposal`, `BR-259 §1: A committed file names another place for a system's service`, `BR-260 §1, §2: --service names the service's place for one call of recs-db`, `BR-261: RECS_PLACE names the service's place for one start of it`, `UI-144 §1, §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db`; from inferences 69, 71, 72, 116, 117, 119, 123 and 124. The folder outside ASCII is made by RecsDb.TestTmp.path with its one name, so that a recs-db that takes the VM's name for it asks at http://127.0.0.1:2, which the test's file does not name. In main_test.exs, right above `defp assert_fails(`, goes

           test "with no --service recs-db asks the service the file at the root of the worktree names, from the root and from a folder under it" do
             for before <- ["", "mkdir under; cd under; "], flags <- [[], ["--json"]] do
               port = serve_proposals()

               # UI-93: The reply that lists the open proposals
               # IO-179: recs-db's answer under --json
               # IO-182 §0: Exit statuses and streams of recs-db
               assert ended(flags ++ ["proposals"], {:place, at(port) <> "\n"}, RecsDb.TestTmp.dir(), [], before) == proposals_ended(flags),
                      "#{before}#{Enum.join(flags ++ ["proposals"], " ")} ends 0 with the answer of the service the file names"

               # BR-259 §1: A committed file names another place for a system's service
               assert_received {:request, ^port}, "#{before}#{Enum.join(flags ++ ["proposals"], " ")} asks the service the file names"
             end
           end

           test "--service names the place for its own call alone, the file, whatever it holds, left as it was" do
             dir = RecsDb.TestTmp.dir()
             file = Path.join(dir, "docs/records-service.place")
             [once, in_file] = for _ <- 1..2, do: serve_proposals()
             place = at(in_file) <> "\n"

             # BR-260 §1: --service names the service's place for one call of recs-db
             assert ended(["proposals", "--service", at(once)], {:place, place}, dir) == proposals_ended([]), "the call with --service is answered"
             # BR-260 §1: --service names the service's place for one call of recs-db
             assert_received {:request, ^once}, "the call with --service asks the service --service names"
             # BR-260 §1: --service names the service's place for one call of recs-db
             refute_received {:request, ^in_file}, "the call with --service sends nothing to the service the file names"
             # BR-260 §1: --service names the service's place for one call of recs-db
             assert File.read!(file) == place, "the call with --service leaves the file as it was"

             # BR-260 §2: --service names the service's place for one call of recs-db
             assert ended(["proposals"], {:place, place}, dir) == proposals_ended([]), "the next call, with no --service, is answered"
             # BR-260 §2: --service names the service's place for one call of recs-db
             assert_received {:request, ^in_file}, "the next call asks the service the file names"

             for place <- ["127.0.0.1:4800\n", ""] do
               # BR-260: --service names the service's place for one call of recs-db
               assert ended(["proposals", "--service", at(serve_proposals())], {:place, place}, dir) == proposals_ended([]),
                      "a call with --service is answered where the file holds #{inspect(place)}"

               # BR-260 §1: --service names the service's place for one call of recs-db
               assert File.read!(file) == place, "the file that holds #{inspect(place)} is left as it was"
             end
           end

           test "a call asks at one place until it ends, where the file names another between its first request and its second" do
             dir = RecsDb.TestTmp.dir()
             path = given("define-a-quote")
             later = serve_proposals()
             made = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-41"}}

             looked_up = fn ->
               File.write!(Path.join(dir, "docs/records-service.place"), at(later) <> "\n")
               answer(JSON.encode!(%{"record" => %{"title" => "Use pub/sub for job notifications"}}))
             end

             first = serve_bytes([looked_up, answer(JSON.encode!(made))])

             # UC-236 §1, §2: Send a proposal
             assert ended(["propose", path], {:place, at(first) <> "\n"}, dir) == {"0\n", "TRF-7: Define a quote proposed at V\n", ""},
                    "propose, which asks for a title and then sends, is answered by the service the file named at its first request"

             # BR-259 §1: A committed file names another place for a system's service
             refute_received {:request, ^later}, "propose sends nothing to the service the file names later"
           end

           test "a service the file names that nothing answers for ends 3, its address as the file writes it and why on standard error alone, the proposal file as it was" do
             path = given("lend-a-book")

             for cmd <- [["proposals"], ["propose", path]], flags <- [[], ["--json"]] do
               # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
               # IO-182 §3: Exit statuses and streams of recs-db
               assert ended(flags ++ cmd, {:place, "HTTP://LocalHost:00001\r\n"}) == {"3\n", "", "cannot reach the service at HTTP://LocalHost:00001: connection refused\n"},
                      "#{Enum.join(flags ++ cmd, " ")} ends 3, the one line naming the address as the file writes it on standard error and nothing on standard output"
             end

             # UC-236 §2c1: Send a proposal
             assert File.read!(path) == File.read!("test/fixtures/lend-a-book"), "the proposal file is as it was"
           end

           test "a file that names no place ends 3, its path and what is wrong with it on standard error alone, nothing sent and the proposal file as it was" do
             sent = given("lend-a-book")
             looked_up = given("define-a-quote")

             calls =
               for cmd <- [["proposals"], ["propose", sent], ["propose", looked_up]],
                   flags <- [[], ["--json"]],
                   held <- [
                     &{"127.0.0.1:#{&1}\n", "127.0.0.1:#{&1}"},
                     &{"#{at(&1)}\n#{at(&1)}\n", "it holds more than one line"},
                     &{"#{at(&1)}\n  \n", "it holds more than one line"},
                     fn _ -> {"", "it is empty"} end,
                     fn _ -> {"\n\r\n", "it is empty"} end
                   ] do
                 port = serve_proposals()
                 {place, why} = held.(port)
                 {flags ++ cmd, place, RecsDb.TestTmp.dir(), port, why}
               end

             for {{args, place, dir, port, why}, ended} <- Enum.zip(calls, each_ended(for {args, place, dir, _, _} <- calls, do: {args, {:place, place}, dir})) do
               said = "#{Enum.join(args, " ")}, the file holding #{inspect(place)},"

               # UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
               # IO-182 §3: Exit statuses and streams of recs-db
               assert ended == {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place does not name a place: #{why}\n"},
                      "#{said} ends 3, the one line saying #{inspect(why)} on standard error and nothing on standard output"

               # UC-236 §2c: Send a proposal
               refute_received {:request, ^port}, "#{said} sends nothing"
             end

             # UC-236 §2c1: Send a proposal
             assert {File.read!(sent), File.read!(looked_up)} == {File.read!("test/fixtures/lend-a-book"), File.read!("test/fixtures/define-a-quote")},
                    "the proposal files are as they were"
           end

           test "a file for the place that cannot be read ends 3, its path and why on standard error alone" do
             for flags <- [[], ["--json"]] do
               dir = RecsDb.TestTmp.dir()
               port = serve_proposals()

               # UI-144: The reply recs-db gives when the service cannot be reached or fails
               # IO-182 §3: Exit statuses and streams of recs-db
               assert ended(flags ++ ["proposals"], {:place, at(port) <> "\n"}, dir, [], "chmod 0 docs/records-service.place; ") ==
                        {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place: permission denied\n"},
                      "#{Enum.join(flags ++ ["proposals"], " ")} ends 3, the one line naming the file and why it cannot be read on standard error and nothing on standard output"
             end
           end

           test "a call made wrongly, and a proposal file refused for its form, are answered as such where the file names no place" do
             path = given("lend-a-book")
             File.write!(path, String.replace(File.read!(path), ":KIND: UC", ":KIND: F"))

             for place <- ["127.0.0.1:4800\n", ""] do
               # UC-236 §1b1: Send a proposal
               # UI-126 §3: The reply recs-db gives when it is called wrongly
               assert ended(["show"], {:place, place}) == {"2\n", "", "show was given the wrong arguments.\n" <> RecsDb.CLI.usage()},
                      "show with no identifier ends 2 with its own sentence, the file holding #{inspect(place)}"

               # UC-236 §1a1: Send a proposal
               # UI-125: The reply recs-db gives when it refuses a file
               assert ended(["propose", path], {:place, place}) == {"1\n", "#{path}:6: a record of KIND F is no longer drafted\n", ""},
                      "propose of a file out of its form ends 1 with the line it refuses, the file for the place holding #{inspect(place)}"
             end
           end

           test "RECS_SERVICE and RECS_PLACE, each naming a service, change nothing and have nothing sent there" do
             [in_file, recs_service, recs_place] = for _ <- 1..3, do: serve_proposals()
             env = [{"RECS_SERVICE", at(recs_service)}, {"RECS_PLACE", at(recs_place)}]
             dir = RecsDb.TestTmp.dir()

             # BR-259 §1: A committed file names another place for a system's service
             assert ended(["proposals"], {:place, at(in_file) <> "\n"}, dir, env) == proposals_ended([]), "proposals is answered"
             # BR-259 §1: A committed file names another place for a system's service
             assert_received {:request, ^in_file}, "proposals asks the service the file names"

             # UI-144 §4: The reply recs-db gives when the service cannot be reached or fails
             assert ended(["proposals"], {:place, ""}, dir, env) == {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place does not name a place: it is empty\n"},
                    "proposals ends 3 where the file is empty"

             # BR-259: A committed file names another place for a system's service
             refute_received {:request, ^recs_service}, "nothing is sent to the service RECS_SERVICE names"
             # BR-261: RECS_PLACE names the service's place for one start of it
             refute_received {:request, ^recs_place}, "nothing is sent to the service RECS_PLACE names"
           end

   and right above `test "under LC_ALL=C a service that fails ends 3,…` goes

           test "in a worktree whose folder's name is outside ASCII, under LC_ALL=C too, the file is found, and its path and its line are said in the bytes they have" do
             for {env, warned} <- [{[], ""}, {@lc_all_c, warned()}] do
               dir = RecsDb.TestTmp.path("bibliothèque")
               port = serve_proposals()

               # BR-259 §1: A committed file names another place for a system's service
               assert ended(["proposals"], {:place, at(port) <> "\n"}, dir, env) == proposals_ended([], warned), "proposals under #{inspect(env)} is answered"
               # BR-259 §1: A committed file names another place for a system's service
               assert_received {:request, ^port}, "proposals under #{inspect(env)} asks the service the file names"

               for line <- ["http://bibliothèque.example:4800", "http://biblioth\xE8que.example:4800"], flags <- [[], ["--json"]] do
                 # UI-144 §2: The reply recs-db gives when the service cannot be reached or fails
                 # IO-182 §3: Exit statuses and streams of recs-db
                 assert ended(flags ++ ["proposals"], {:place, line <> "\n"}, dir, env) ==
                          {"3\n", "", warned <> "cannot reach the service: " <> dir <> "/docs/records-service.place does not name a place: " <> line <> "\n"},
                        "#{Enum.join(flags ++ ["proposals"], " ")} under #{inspect(env)} ends 3, the path and the line #{inspect(line)} byte for byte on standard error and nothing on standard output"
               end
             end
           end

   In recs_db/test/recs_db/cli_test.exs, below the test "an unknown command ends 2 with the sentence naming it, then the list" and an empty line, goes the test of the last line of the list of commands, for `BR-258: Every system's service is at one usual place by default`, `BR-259 §1: A committed file names another place for a system's service` and `BR-260 §1: --service names the service's place for one call of recs-db`; from inference 126:

         test "the list of commands ends with where the service is" do
           # UI-126: The reply recs-db gives when it is called wrongly
           # BR-258: Every system's service is at one usual place by default
           # BR-259 §1: A committed file names another place for a system's service
           # BR-260 §1: --service names the service's place for one call of recs-db
           assert List.last(String.split(CLI.usage(), "\n", trim: true)) ==
                    "The service is at --service, else at the place docs/records-service.place holds, else at http://127.0.0.1:4790.",
                  "the last line of the list names --service, the file and the usual place, in that order, and nothing else"
         end

   See them fail, for `BR-242: Code is written only after a failing test of it`: `tests` gives 416 tests, 9 failures, each of them new. The one of cli_test.exs finds the old line. In 7 of the 8 of main_test.exs recs-db, called with no --service, does not read the file: it asks where the support's RECS_SERVICE says and ends 3 with "cannot reach the service at http://127.0.0.1:1: connection refused", with --json and without. In the eighth, of RECS_SERVICE and RECS_PLACE, it is answered by the service RECS_SERVICE names, and the test fails on "proposals asks the service the file names". The tenth, "a call made wrongly, and a proposal file refused for its form, are answered as such where the file names no place", passes at once, as recs-db does so already: it is no failing test of the code of step 3, from `BR-242 §3: Code is written only after a failing test of it`, and step 7 shows what it catches.
3. The code, for the records of step 2. recs-db asks in one place alone, the function main gives RecsDb.CLI.run, called for each request; so the place is found there, at the first request, and kept for the call. Where there is none, that function gives why in place of an answer, RecsDb.CLI passes it on as it does any answer it cannot use, with --json too, and the one function that says "cannot reach the service" says it, `failed` of cli.ex:

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -37,3 +37,3 @@ defmodule RecsDb.CLI do

       -  The service is at --service, else RECS_SERVICE, else http://127.0.0.1:4790.
       +  The service is at --service, else at the place docs/records-service.place holds, else at http://127.0.0.1:4790.
          """
       @@ -506,2 +506,5 @@ defmodule RecsDb.CLI do
          defp failed({:error, {service, reason}}), do: {3, "cannot reach the service at #{service}: #{why(reason)}\n"}
       +  # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +  # IO-182 §3: Exit statuses and streams of recs-db
       +  defp failed({:error, why}), do: {3, "cannot reach the service: #{why}\n"}

       diff --git a/recs_db/lib/recs_db/main.ex b/recs_db/lib/recs_db/main.ex
       --- a/recs_db/lib/recs_db/main.ex
       +++ b/recs_db/lib/recs_db/main.ex
       @@ -6,3 +6,3 @@ defmodule RecsDb.Main do
            {service, argv} = argv |> Enum.map(&as_given/1) |> service()
       -    {code, out} = RecsDb.CLI.run(argv, &RecsDb.HTTP.request(service, &1, &2, &3))
       +    {code, out} = RecsDb.CLI.run(argv, &ask(service, &1, &2, &3))
            write(if(code in [0, 1], do: :stdio, else: :stderr), out)
       @@ -58,5 +58,4 @@ defmodule RecsDb.Main do

       +  # BR-260 §1: --service names the service's place for one call of recs-db
          defp service(argv) do
       -    # UI-144: The reply recs-db gives when the service cannot be reached or fails
       -    # IO-182 §3: Exit statuses and streams of recs-db
            case Enum.split_while(argv, &(&1 != "--service" and not String.starts_with?(&1, "--service="))) do
       @@ -64,5 +63,18 @@ defmodule RecsDb.Main do
              {before, ["--service", url | rest]} -> {url, before ++ rest}
       -      _ -> {as_given(System.get_env("RECS_SERVICE", "http://127.0.0.1:4790")), argv}
       +      _ -> {nil, argv}
            end
          end
       +
       +  # UC-236 §1, §2c: Send a proposal
       +  defp ask(service, method, path, body) do
       +    with {:ok, service} <- place(service), do: RecsDb.HTTP.request(service, method, path, body)
       +  end
       +
       +  # BR-259 §1, §4: A committed file names another place for a system's service
       +  # BR-260 §1, §2: --service names the service's place for one call of recs-db
       +  defp place(nil), do: Process.get(:place) || tap(RecsDb.Place.place(folder()), &Process.put(:place, &1))
       +  defp place(service), do: {:ok, service}
       +
       +  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
       +  defp folder, do: as_given(File.cwd!())
        end

   No code of recs-db but this reads RECS_SERVICE or the usual place, and nothing in it reads RECS_PLACE. The entry of docs/knowledge-base/ that main.ex cites above `folder` establishes how the VM gives the folder it runs in where the locale is not UTF-8, from inference 122; this task establishes nothing beyond it, and adds no entry. Neither `UI-126: The reply recs-db gives when it is called wrongly` nor `IO-182 §2: Exit statuses and streams of recs-db` says anything of the last line of the list: the one asks for each command with its arguments and options, the other for the stream and the exit status.

   `tests` gives 416 tests, 0 failures, in about 25 seconds, where it took about 21; on a machine busy with other work it takes up to four times that.
4. See that recs-db does not open the file for a call that asks nothing, for `UC-236 §1b: Send a proposal`; from inferences 71 and 116. A file that is a named pipe with no writer holds whoever opens it, and `show` with no identifier asks nothing; the guard opens the file itself, so this is run without the tests:

       d=$(mktemp -d); mkdir "$d/.git" "$d/docs"; mkfifo "$d/docs/records-service.place"
       ebin=$PWD/_build/test/lib/recs_db/ebin
       installs=$(mix run --no-compile --no-start -e 'IO.puts(Enum.join([Path.join(:code.root_dir(), "bin"), Path.expand("../../bin", Application.app_dir(:elixir))], ":"))' | tail -1)
       (cd "$d"; PATH=$installs:$PATH own_network timeout -k 1 20 elixir -pa "$ebin" -e 'RecsDb.Main.main(["show"])' 2>&1 | head -1; echo "${PIPESTATUS[0]}")
       rm -r "$d"

   gives "show was given the wrong arguments.", then 2, at once; opening the file, it would be stopped after 20 seconds with 124 or 137.
5. Commit the 4 files, recs_db/lib/recs_db/cli.ex, recs_db/lib/recs_db/main.ex, recs_db/test/recs_db/cli_test.exs and recs_db/test/recs_db/main_test.exs, each staged by its name, 4 files changed, 268 insertions(+), 46 deletions(-), `git status --short` empty after, with this message above the attribution lines your session gives you:

       recs-db: ask at --service, else at the service's place, and read RECS_SERVICE no more

       docs/records-service.place at the root of the worktree names the place,
       else it is the usual one. It is found once for a call, when there is
       first something to ask. A file that names no place ends 3 with why.

       UC-236 §1, §2c1: Send a proposal
       BR-259 §1: A committed file names another place for a system's service
       BR-260 §1, §2: --service names the service's place for one call of recs-db
       UI-144 §1, §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
6. The end of RECS_SERVICE in the tests' support, for `BR-258: Every system's service is at one usual place by default`; from inferences 115, 120 and 123. First a test of it, kept in no commit, from inference 100. Write $S/given.exs, its lines indented by two spaces as here:

         test "a run is given no RECS_SERVICE, and is refused still where --service, or the file, names port 4790" do
           seen = RecsDb.TestTmp.path("seen")
           run(~s[echo "${RECS_SERVICE-none}" >"#{seen}"; (ELIXIR)], ["show"], {:place, @nowhere})
           assert File.read!(seen) == "none\n"

           usual = "http://127.0.0.1:4790"

           for {args, place} <- [{["show"], usual}, {["show", "--service", usual], @nowhere}, {["--service=#{usual}", "show"], @nowhere}], env <- [[], [{"LC_ALL", "C"}]] do
             assert_raise ExUnit.AssertionError, ~r/recs-db was not run/, fn -> run("(ELIXIR)", args, {:place, place}, RecsDb.TestTmp.path("bibliothèque"), env) end
           end
         end

   `(unset RECS_SERVICE; scratch given.exs)` gives 1 test, 1 failure (39 excluded): RECS_SERVICE is "http://127.0.0.1:1", not "none". Then, in main_test.exs, the guard looks at RECS_SERVICE no more either, as recs-db does not read it:

       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -51,5 +51,5 @@ defmodule RecsDb.MainTest do

          found = for folder <- folders, {:ok, place} <- [RecsDb.Place.place(folder)], do: place
       -  if Enum.any?([System.get_env("RECS_SERVICE", "") | found ++ named], &(URI.parse(&1).port == 4790)), do: System.halt(#{@refused})
       +  if Enum.any?(found ++ named, &(URI.parse(&1).port == 4790)), do: System.halt(#{@refused})
          """

       @@ -62,6 +62,4 @@ defmodule RecsDb.MainTest do
              end

       -    env = Map.merge(%{"RECS_SERVICE" => @nowhere}, Map.new(env))
       -
            # BR-258: Every system's service is at one usual place by default
            # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
       @@ -85,5 +83,5 @@ defmodule RecsDb.MainTest do

            if ended == "#{@refused}\n",
       -      do: flunk("recs-db was not run, as a place it is given, or finds from its folder, has port 4790, where the system's own service is: #{inspect(argv)}, RECS_SERVICE #{inspect(env["RECS_SERVICE"])}, its file given #{inspect(place)}")
       +      do: flunk("recs-db was not run, as a place it is given, or finds from its folder, has port 4790, where the system's own service is: #{inspect(argv)}, its file given #{inspect(place)}")

            {File.read!(errors), ended}

   `(unset RECS_SERVICE; scratch given.exs)` gives 1 test, 0 failures (39 excluded). RECS_SERVICE is given now by the one test that shows it changes nothing, and by that test alone.
7. See that the tests catch a fault, on changed copies of the new code, each of cli.ex or main.ex as step 5 committed it, for `BR-242: Code is written only after a failing test of it`; from inference 125. In each copy the usual place is http://127.0.0.1:1 too, so that a copy that wrongly comes to the usual place asks where nothing answers:

       changed() {
         sed -i 's|@usual_place "http://127.0.0.1:4790"|@usual_place "http://127.0.0.1:1"|' lib/recs_db/place.ex
         sed -i "$2" "lib/recs_db/$1"
         git diff --quiet -- "lib/recs_db/$1" && echo "nothing changed"
         (unset RECS_SERVICE RECS_PLACE; tests test/recs_db/main_test.exs 2>&1 | grep -E '^ +[0-9]+\) |tests,')
         git checkout -q -- lib
       }

   Of 39 tests each gives the failures said here:
   - the place found again for each request, `changed main.ex 's/tap(RecsDb.Place.place(folder()), &Process.put(:place, &1))/RecsDb.Place.place(folder())/'`: 1, "a call asks at one place until it ends…";
   - the folder's name as the VM gives it, `changed main.ex 's/defp folder, do: as_given(File.cwd!())/defp folder, do: File.cwd!()/'`: 1, "in a worktree whose folder's name is outside ASCII…", recs-db having asked at http://127.0.0.1:2 under LC_ALL=C;
   - the file refused before the call is read, `changed main.ex 's/^    {code, out} = /    if service == nil, do: with({:error, why} <- place(nil), do: (write(:stderr, "cannot reach the service: #{why}\\n"); System.halt(3)))\n&/'`: 1, "a call made wrongly, and a proposal file refused for its form…";
   - the file read beside --service, `changed main.ex 's/defp place(service), do: {:ok, service}/defp place(service), do: with({:ok, _} <- RecsDb.Place.place(folder()), do: {:ok, service})/'`: 1, "--service names the place for its own call alone…";
   - the file taken before --service, `changed main.ex 's/defp place(service), do: {:ok, service}/defp place(_service), do: place(nil)/'`: 26, the two of assert_reaches among them;
   - the file removed by a call with --service, `changed main.ex 's/^  defp place(service), do: {:ok, service}/  defp place(service), do: (File.rm(Path.join(folder(), "docs\/records-service.place")); {:ok, service})/'`: 1, "--service names the place for its own call alone…";
   - RECS_SERVICE read, `changed main.ex 's/_ -> {nil, argv}/_ -> {System.get_env("RECS_SERVICE"), argv}/'`: 1, "RECS_SERVICE and RECS_PLACE…"; and RECS_PLACE read, the same with that name: 1, the same test;
   - the address said in other letters than the file's, `changed main.ex 's/with {:ok, service} <- place(service), do: RecsDb/with {:ok, service} <- place(service), service = String.downcase(service), do: RecsDb/'`: 1, "a service the file names that nothing answers for ends 3…";
   - a file that names no place taken for a service that cannot be reached, `changed main.ex 's/with {:ok, service} <- place(service), do: \(.*\)$/with({:ok, service} <- place(service), do: \1, else: (_ -> {:error, {"http:\/\/127.0.0.1:1", :econnrefused}}))/'`: 4, those of a file that names no place, that cannot be read, that is in a folder outside ASCII, and that is empty beside RECS_SERVICE;
   - another reply under --json, `changed cli.ex 's/^  defp failed(other, _f), do: failed(other)$/  defp failed({:error, why}, f) when is_binary(why) and is_map_key(f, :json), do: {3, JSON.encode!(%{"error" => why}) <> "\\n"}\n&/'`: 3, those of a file that names no place, that cannot be read, and that is in a folder outside ASCII.

   `git status --short` names recs_db/test/recs_db/main_test.exs alone after them.
8. See that no citation of UI-122 is left, and RECS_SERVICE nowhere but in the test of it, from the root of the worktree: `git grep -n UI-122 -- service recs_db` finds nothing, and `git grep -n RECS_SERVICE -- service recs_db` finds 3 lines of main_test.exs, all in "RECS_SERVICE and RECS_PLACE, each naming a service, change nothing and have nothing sent there".
9. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from recs_db/, `tests`: 416 tests, 0 failures, the 406 there were and the 10 of step 2;
   - from service/, `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate own_network mix test`, about 8 minutes: 829 tests, 0 failures, as before, nothing of service/ having changed.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite of service/ once more. No process and no recs-db-test-* or recs-test-* folder of these runs is left; a run of steps 2 or 7 that fails may leave a recs-db-test-* folder, to be deleted by its name.
10. Commit recs_db/test/recs_db/main_test.exs alone, staged by its name, 1 file changed, 2 insertions(+), 4 deletions(-), `git status --short` empty after, with this message above the attribution lines your session gives you, and then delete $S by its name:

       tests: a run of recs-db is given RECS_SERVICE no more

       recs-db does not read it. One test gives it, and shows that it changes
       nothing. From here on main.ex from before the commit above this one is
       never put under these tests: it would ask at the usual place, where the
       system's own service is, and the guard would see nothing of it.

       BR-258: Every system's service is at one usual place by default

   From this commit on, from `BR-258: Every system's service is at one usual place by default` and inferences 115 and 125:
   - no one puts main.ex, or a recs-db built, from before step 5's commit under the tests as they stand then, nor these tests' support under older code: a changed copy is made from the new code, and with the usual place changed as in step 7;
   - no one runs a command that names its service by RECS_SERVICE alone, as those of the plans and reification checks of earlier changes do, with a recs-db built from step 5's commit or later: it would ask at the service's place, which in this repository is the usual one. Run again, it is given --service. The commands of the entry of docs/knowledge-base/ on recs-db search are such until task 4 changes them;
   - ./recs-db built from the worktree and run with no --service in this repository asks the system's own service, as ./recs-db did with neither --service nor RECS_SERVICE: no check of this task runs it.
