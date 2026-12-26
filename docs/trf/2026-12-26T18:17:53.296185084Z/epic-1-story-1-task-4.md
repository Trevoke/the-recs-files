---
carried-out: bf5ed5002b02d54a7dc18f06699202e987b44d11
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-check-copy, on the branch trf-2026-12-26-check-copy, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T18:17:53.296185084Z/epic-1-story-1-task-4.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The tests, in recs_db/test/recs_db/cli_test.exs and main_test.exs, for `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §1, §3: Exit statuses and streams of recs-db`. `difference 1 | git apply`: each command that asks the service is given a 404 that is of no record and no proposal, with and without --json, and is to end 3. Two tests that had a record not held answered in other words than the service's are given the service's; and the citations of UI-146 in the two files are of UI-151, at the same sections. `(cd recs_db && own_network mix test)` gives 421 tests, 2 failures (11 excluded): "ends 3 with the one line giving the status and what the service answered, as it sent it", first of check copy, and "check copy ends 3, the one line on standard error and nothing on standard output".

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index adc03b53eb4f41c1967e195a41bc4257eee4ddde..a65a753b969d2bf7917296892925ce05db1861db 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -166,7 +166,7 @@ defmodule RecsDb.CLITest do
          end
        
          test "a record not in the store is said to be missing, by its identifier" do
       -    assert {1, out} = CLI.run(["show", "UC-20261128-zzzz"], fake([]))
       +    assert {1, out} = CLI.run(["show", "UC-20261128-zzzz"], fake([], {404, %{"error" => "no record UC-20261128-zzzz"}}))
            assert out =~ "UC-20261128-zzzz"
          end
        
       @@ -1062,13 +1062,13 @@ defmodule RecsDb.CLITest do
            path = copy("define-a-quote")
            # IO-182 §1: Exit statuses and streams of recs-db
            # BR-229: A file or object not wholly in its form is refused whole
       -    assert {1, "#{path}:11: the records database holds no EX-4\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {404, %{"error" => "no EX-4"}}}]))
       +    assert {1, "#{path}:11: the records database holds no EX-4\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {404, %{"error" => "no record EX-4"}}}]))
            refute_received {:request, :post, _, _}
          end
        
          test "a service that errors on the title lookup fails the propose before sending" do
            path = copy("define-a-quote")
       -    # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +    # UI-151: The reply recs-db gives when the service cannot be reached or fails
            # IO-182 §3: Exit statuses and streams of recs-db
            assert {3, "the service answered 500: {\"error\": \"boom\"}\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {500, ~s({"error": "boom"})}}])),
                   "propose on a service answering 500 to the title lookup ends 3 with 'the service answered 500: {\"error\": \"boom\"}'"
       @@ -1536,7 +1536,7 @@ defmodule RecsDb.CLITest do
        
          test "a service that does not answer is named with its address" do
            down = fn _, _, _ -> {:error, {"http://127.0.0.1:1", :econnrefused}} end
       -    # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +    # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
            # IO-182 §3: Exit statuses and streams of recs-db
            assert CLI.run(["show", "X"], down) == {3, "cannot reach the service at http://127.0.0.1:1: connection refused\n"},
                   "show ends 3 with the one line 'cannot reach the service at http://127.0.0.1:1: connection refused'"
       @@ -1553,7 +1553,7 @@ defmodule RecsDb.CLITest do
                  {:no_posix_error, "protocol error"}
                ],
                flags <- [[], ["--json"]] do
       -      # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert CLI.run(flags ++ ["proposals"], fn _, _, _ -> {:error, {"http://library.example", reason}} end) ==
                       {3, "cannot reach the service at http://library.example: #{why}\n"},
       @@ -1819,7 +1819,7 @@ defmodule RecsDb.CLITest do
              no_projection = fake([], {404, ~s({"error": "no projection of kind UC"})})
        
              for flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
       -        # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ ["projection", "UC"], no_projection) == {3, ~s(the service answered 404: {"error": "no projection of kind UC"}\n)},
                       "projection UC #{Enum.join(flags, " ")} on a service answering 404 ends 3 with the one line giving the status and what the service answered, as it sent it"
       @@ -1832,18 +1832,39 @@ defmodule RecsDb.CLITest do
              path = copy("define-a-quote")
        
              for status <- [500, 503, 600], flags <- [[], ["--json"]], cmd <- [["show", "EX-5"], ["propose", path], ["check", "citations"]] do
       -        # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ cmd, fake([@ex4], {status, ~s({"error": "boom"})})) == {3, ~s(the service answered #{status}: {"error": "boom"}\n)},
                       "#{Enum.join(flags ++ cmd, " ")} on a service answering #{status} ends 3 with the one line giving the status and what the service answered, as it sent it"
              end
        
       -      # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-151: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert_received {:request, :post, "/changes", _}, "propose sent its proposal to the service that failed"
            end
          end
        
       +  describe "a service that does not know what recs-db asks" do
       +    test "each command that asks it ends with status 3, giving the status and what the service answered, with and without --json" do
       +      worktree = worktree!(["records/store/manifest.json"])
       +      review = RecsDb.TestTmp.path("review")
       +
       +      calls =
       +        [["check", "copy"], ["check", "citations"], ["check", "form", copy("lend-a-book")], ["since", "2026-12-03"], ["proposals"], ["search", "loan"], ["read", "RETURN 1"]] ++
       +          for(read <- ~w(show uses cites cited-by lineage context), do: [read, "EX-5"]) ++
       +          [["proposal", "TRF-7"], ["proposal", "TRF-7", "--file", review], ["propose", copy("define-a-quote")], ["revise", copy("revision-replace")], ["accept", "TRF-7"], ["abandon", "TRF-7"]]
       +
       +      for args <- calls, flags <- [[], ["--json"]], answer <- [~s({"error":"nothing at /a/path"}), "nothing here"] do
       +        # UI-151: The reply recs-db gives when the service cannot be reached or fails
       +        # IO-182 §3: Exit statuses and streams of recs-db
       +        assert CLI.run(flags ++ args, fake([], {404, answer}), fn -> worktree end) == {3, "the service answered 404: #{answer}\n"},
       +               "#{Enum.join(flags ++ args, " ")} ends 3 with the one line giving the status and what the service answered, as it sent it"
       +      end
       +
       +      refute File.exists?(review), "no review file is written"
       +    end
       +  end
       +
          describe "uses, cites, cited-by and lineage of a record not held" do
            @no_ex99 %{"error" => "no record EX-99"}
            @edge_reads [{"uses", [], [["--all"], ["--as-of", @version]]}, {"cites", [], [["--as-of", @version]]},
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index f8fc5901af888cddf1ef99b1f555ef1abc68b016..0879d8eacf45aa3ce626f7e8074add1c06419219 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -303,7 +303,7 @@ defmodule RecsDb.MainTest do
              for service <- ["http://127.0.0.1:1", "http://localhost:1"],
                  cmd <- [["proposals"], ["propose", path]],
                  flags <- [[], ["--json"]] do
       -        # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
                # UC-243 §2c1: Send a proposal
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ cmd, service) == {"3\n", "", "cannot reach the service at #{service}: connection refused\n"},
       @@ -325,7 +325,7 @@ defmodule RecsDb.MainTest do
                  flags <- [[], ["--json"]] do
                service = service.()
        
       -        # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: #{why}\n"},
                       "#{Enum.join(flags ++ ["proposals"], " ")} on #{serving} ends 3, the one line 'cannot reach the service at #{service}: #{why}' on standard error and nothing on standard output"
       @@ -347,7 +347,7 @@ defmodule RecsDb.MainTest do
                unsecured = serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")
                service = "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: https://127.0.0.1:#{unsecured}/proposals\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}"
        
       -        # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: protocol error\n"},
                       "#{Enum.join(flags ++ ["proposals"], " ")} on a server redirecting to an https address ends 3, the one line 'cannot reach the service at #{service}: protocol error' on standard error and nothing on standard output"
       @@ -421,7 +421,7 @@ defmodule RecsDb.MainTest do
              for {{argv, in_file}, ended} <- Enum.zip(calls, each_ended(for {argv, port} <- calls, do: {argv, {:place, at(port) <> "\n"}})) do
                said = Enum.join(argv, " ")
        
       -        # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended == {"3\n", "", line},
                       "#{said} ends 3, the one line #{inspect(line)} on standard error and nothing on standard output"
       @@ -450,7 +450,7 @@ defmodule RecsDb.MainTest do
              for {{argv, place, dir, ports, why}, ended} <- Enum.zip(calls, each_ended(for {argv, place, dir, _, _} <- calls, do: {argv, {:place, place}, dir})) do
                said = Enum.join(argv, " ")
        
       -        # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §6: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended == {"3\n", "", "cannot reach the service: --service does not name a place: #{why}\n"},
                       "#{said} ends 3, the one line saying #{inspect(why)} on standard error and nothing on standard output"
       @@ -559,7 +559,7 @@ defmodule RecsDb.MainTest do
              path = given("lend-a-book")
        
              for cmd <- [["proposals"], ["propose", path]], flags <- [[], ["--json"]] do
       -        # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ cmd, {:place, "HTTP://LocalHost:00001\r\n"}) == {"3\n", "", "cannot reach the service at HTTP://LocalHost:00001: connection refused\n"},
                       "#{Enum.join(flags ++ cmd, " ")} ends 3, the one line naming the address as the file writes it on standard error and nothing on standard output"
       @@ -591,7 +591,7 @@ defmodule RecsDb.MainTest do
              for {{args, place, dir, port, why}, ended} <- Enum.zip(calls, each_ended(for {args, place, dir, _, _} <- calls, do: {args, {:place, place}, dir})) do
                said = "#{Enum.join(args, " ")}, the file holding #{inspect(place)},"
        
       -        # UI-146 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended == {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place does not name a place: #{why}\n"},
                       "#{said} ends 3, the one line saying #{inspect(why)} on standard error and nothing on standard output"
       @@ -610,7 +610,7 @@ defmodule RecsDb.MainTest do
                dir = RecsDb.TestTmp.dir()
                port = serve_proposals()
        
       -        # UI-146 §5: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §5: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ ["proposals"], {:place, at(port) <> "\n"}, dir, [], "chmod 0 docs/records-service.place; ") ==
                         {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place: permission denied\n"},
       @@ -645,7 +645,7 @@ defmodule RecsDb.MainTest do
              # BR-259 §1: A committed file names another place for a system's service
              assert_received {:request, ^in_file}, "proposals asks the service the file names"
        
       -      # UI-146 §4: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-151 §4: The reply recs-db gives when the service cannot be reached or fails
              assert ended(["proposals"], {:place, ""}, dir, env) == {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place does not name a place: it is empty\n"},
                     "proposals ends 3 where the file is empty"
        
       @@ -665,7 +665,7 @@ defmodule RecsDb.MainTest do
                if locale == [], do: {"", ""}, else: {" under " <> Enum.map_join(locale, " ", fn {name, value} -> "#{name}=#{value}" end), " after Elixir's own warning"}
        
              for {{args, _, line}, ended} <- Enum.zip(calls, each_ended(for({args, service, _} <- calls, do: {args, service}), locale)) do
       -        # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended == {"3\n", "", warned <> line},
                       "#{Enum.join(args, " ")}#{under} ends 3, the one line #{inspect(line)} on standard error#{following} and nothing on standard output"
       @@ -736,7 +736,7 @@ defmodule RecsDb.MainTest do
              calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], "é"}
        
              for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
       -        # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §6: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended == {"3\n", "", warned <> "cannot reach the service: --service does not name a place: é\n"},
                       "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line 'cannot reach the service: --service does not name a place: é' on standard error after Elixir's own warning, and nothing on standard output"
       @@ -749,7 +749,7 @@ defmodule RecsDb.MainTest do
              calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], address}
        
              for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
       -        # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-151 §6: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended == {"3\n", "", warned <> "cannot reach the service: --service does not name a place: " <> address <> "\n"},
                       "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line saying --service does not name a place, its value as given, on standard error after Elixir's own warning, and nothing on standard output"
       @@ -767,7 +767,7 @@ defmodule RecsDb.MainTest do
                assert_received {:request, ^port}, "proposals under #{inspect(env)} asks the service the file names"
        
                for line <- ["http://bibliothèque.example:4800", "http://biblioth\xE8que.example:4800"], flags <- [[], ["--json"]] do
       -          # UI-146 §2: The reply recs-db gives when the service cannot be reached or fails
       +          # UI-151 §2: The reply recs-db gives when the service cannot be reached or fails
                  # IO-182 §3: Exit statuses and streams of recs-db
                  assert ended(flags ++ ["proposals"], {:place, line <> "\n"}, dir, env) ==
                           {"3\n", "", warned <> "cannot reach the service: " <> dir <> "/docs/records-service.place does not name a place: " <> line <> "\n"},
       @@ -788,6 +788,18 @@ defmodule RecsDb.MainTest do
              )
            end
        
       +    test "a check of the copy that an older service does not know ends 3, the status and the answer as the service sent it on standard error alone" do
       +      dir = RecsDb.TestTmp.dir()
       +      File.mkdir_p!(Path.join(dir, "records/store"))
       +      File.write!(Path.join(dir, "records/store/manifest.json"), "")
       +      answer = ~s({"error":"nothing at /checks/copy"})
       +
       +      # UI-151: The reply recs-db gives when the service cannot be reached or fails
       +      # IO-182 §3: Exit statuses and streams of recs-db
       +      assert ended(["check", "copy"], serve(answer, "404 Not Found"), dir) == {"3\n", "", "the service answered 404: #{answer}\n"},
       +             "check copy ends 3, the one line on standard error and nothing on standard output"
       +    end
       +
            test "a projection of a category the service answers 404 for ends 3, the status and the answer as the service sent it on standard error alone" do
              # DD-54: Category
              assert_fails(

2. The reply, for the same records. From inference 436. `difference 2 | git apply`: what decides that the service failed looks at its answer in place of the command: a status of 500 or more, or a 404 whose answer is not that it holds no such record or no such proposal. The citations of UI-146 in cli.ex are of UI-151.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index b6269446700045e4d7bad62459015cb969c30520..1af7a99fa11cc11b8be1de17c26b7bbf691eac2a 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -101,7 +101,7 @@ defmodule RecsDb.CLI do
              unread -> {2, "#{elem(unread, 0)} is no option recs-db reads.\n" <> @usage}
              invalid != [] or not takes?(args, Keyword.keys(flags)) or not json_holds?(args, Keyword.values(Keyword.delete(flags, :service))) -> called_wrongly(args)
              not of_their_kind?(args, flags) -> called_wrongly(args)
       -      true -> command(args, flags |> Map.new(&given/1) |> Map.put(:folder, folder), answering(args, http))
       +      true -> command(args, flags |> Map.new(&given/1) |> Map.put(:folder, folder), answering(http))
            end
          end
        
       @@ -109,19 +109,24 @@ defmodule RecsDb.CLI do
          # IO-182 §2: Exit statuses and streams of recs-db
          defp given({option, value}), do: {option, @option_types[option] == :count or value}
        
       -  defp answering(args, http) do
       +  defp answering(http) do
            fn method, path, body ->
              case http.(method, path, body) do
       -        {:ok, status, answer} -> if fails?(args, status), do: {:fails, status, answer}, else: {:ok, status, decoded(answer)}
       +        {:ok, status, answer} -> if fails?(status, answer), do: {:fails, status, answer}, else: {:ok, status, decoded(answer)}
                unreached -> unreached
              end
            end
          end
        
       -  # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-151: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
       -  defp fails?(["projection", _], 404), do: true
       -  defp fails?(_args, status), do: status >= 500
       +  defp fails?(404, answer), do: not not_held?(decoded(answer))
       +  defp fails?(status, _answer), do: status >= 500
       +
       +  # IO-182 §1: Exit statuses and streams of recs-db
       +  defp not_held?(%{"error" => "no record " <> _}), do: true
       +  defp not_held?(%{"error" => "no proposal " <> _}), do: true
       +  defp not_held?(_answer), do: false
        
          defp decoded(answer) do
            case JSON.decode(answer) do
       @@ -529,18 +534,18 @@ defmodule RecsDb.CLI do
          defp failed({:ok, 404, %{"error" => message}}), do: {1, message <> "\n"}
          # IO-182 §1: Exit statuses and streams of recs-db
          defp failed({:ok, 400, %{"error" => message}}), do: {1, message <> "\n"}
       -  # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-151: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp failed({:fails, status, answer}), do: {3, "the service answered #{status}: #{String.replace(answer, ~r/[\r\n]+\z/, "")}\n"}
          defp failed({:ok, status, answer}), do: {1, "the service answered #{status}: #{JSON.encode!(answer)}\n"}
       -  # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp failed({:error, {service, reason}}), do: {3, "cannot reach the service at #{service}: #{why(reason)}\n"}
       -  # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-151: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp failed({:error, why}), do: {3, "cannot reach the service: #{why}\n"}
        
       -  # UI-146 §1: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp why(:timeout), do: why(:etimedout)
          defp why(reason) when reason in [:closed, :socket_closed_remotely, {:shutdown, :server_closed}], do: why(:econnreset)

3. For `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)` gives 421 tests, 0 failures (11 excluded), in under a minute; `git grep -c UI-146 -- recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs recs_db/test/recs_db/main_test.exs` prints nothing. The files of service/ are not changed, so its suite is not run.
4. `git status --short` names recs_db/lib/recs_db/cli.ex and recs_db/test/recs_db/cli_test.exs and main_test.exs, and nothing else in recs_db/. Delete P, by its name, in a command of its own. Commit the three files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: a service that does not know what it asks has failed, and it ends 3 (UI-151)
