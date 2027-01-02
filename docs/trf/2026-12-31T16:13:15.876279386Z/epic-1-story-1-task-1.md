---
carried-out: 4e3202d4e223d4d02d6d7e4d4ac7bb68bef08a1b
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-31-optionparser in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-31T16:13:15.876279386Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-31T16:13:15.876279386Z/epic-1-story-1-task-1.md; block $1); }

1. The tools, in a home and a network of the tests' own: `block 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; tests before)` says `457 tests, 0 failures (11 excluded)`.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       elixir=$(cd $main/recs_db && asdf where elixir) erlang=$(cd $main/recs_db && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() { (cd recs_db && own_network nice mix test >$P/out/$1 2>&1); grep -E '^ +[0-9]+\) test|tests, ' $P/out/$1; }

2. The tests, first, for `ADR-228 §Decision, §Consequences: Read what recs-db is called with by OptionParser's rules`, `UI-183 §1, §2, §3: The reply recs-db gives when it is called wrongly` and `UI-184 §1: The reply recs-db gives when the service cannot be reached or fails`: `block 2 >$P/tests.patch; git apply $P/tests.patch`. Two tests held that `--no-` and a value after `=` are refused, and cited UI-169, which was superseded; three take their place. The test of `--service` given twice asserts as much as before, of the last place now. `(. $P/env.sh; tests red)` lists 12 tests that fail and ends `461 tests, 12 failures (11 excluded)`, with a warning in $P/out/red that RecsDb.CLI.service/1 is undefined.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 71181e89..7b8a75d4 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1707,9 +1707,9 @@ defmodule RecsDb.CLITest do
        
          test "check compile called wrongly, or asked of a service that fails, says so" do
            for argv <- [["check", "compile", "DD-1"], ["check", "compile", "--all"]] do
       -      # UI-169: The reply recs-db gives when it is called wrongly
       +      # UI-183 §3: The reply recs-db gives when it is called wrongly
              # IO-182 §2: Exit statuses and streams of recs-db
       -      assert {2, "check was given the wrong arguments.\n" <> _} = CLI.run(argv, fake([]))
       +      assert {2, "check compile was given the wrong arguments.\n" <> _} = CLI.run(argv, fake([]))
            end
        
            fails = fake([{{:get, "/checks/compile"}, {503, ~s({"error":"Lean, which compiles data descriptions, is not at /opt/lean"})}}])
       @@ -2951,7 +2951,9 @@ defmodule RecsDb.CLITest do
                {["--frob", "proposals"], "--frob"},
                {["show", "EX-5", "--frob"], "--frob"},
                {["--frob=3", "show", "EX-5"], "--frob"},
       -        {["-x"], "-x"}
       +        {["-x"], "-x"},
       +        {["proposals", "--no-service"], "--no-service"},
       +        {["search", "loan", "--no-limit", "3"], "--no-limit"}
              ]
        
              for {args, option} <- calls, flags <- [[], ["--json"]] do
       @@ -2974,22 +2976,30 @@ defmodule RecsDb.CLITest do
                {["show"], "show was given the wrong arguments.\n"},
                {["show", "EX-4", "EX-5"], "show was given the wrong arguments.\n"},
                {["proposals", "TRF-14"], "proposals was given the wrong arguments.\n"},
       -        {["check", "frob"], "check was given the wrong arguments.\n"},
       -        {["check", "copy", "records/store"], "check was given the wrong arguments.\n"},
       -        {["check", "copy", "--as-of", "2026-12-03"], "check was given the wrong arguments.\n"},
       +        {["check"], "check is no command recs-db reads.\n"},
       +        {["check", "frob"], "check frob is no command recs-db reads.\n"},
       +        {["check", "frob", "EX-4"], "check frob is no command recs-db reads.\n"},
       +        {["check form"], "check form is no command recs-db reads.\n"},
       +        {["check", "form"], "check form was given the wrong arguments.\n"},
       +        {["check", "copy", "records/store"], "check copy was given the wrong arguments.\n"},
       +        {["check", "copy", "--as-of", "2026-12-03"], "check copy was given the wrong arguments.\n"},
                {["retire", "ADR-4"], "retire was given the wrong arguments.\n"},
                {["retire", "ADR-4", "--reason", "No longer holds."], "retire was given the wrong arguments.\n"},
                {["retire", "ADR-4", "--title", "Stop serving over HTTP"], "retire was given the wrong arguments.\n"},
                {["search"], "search was given the wrong arguments.\n"},
                {["search", "loan", "--limit", "x"], "search was given the wrong arguments.\n"},
                {["show", "EX-5", "--as-of"], "show was given the wrong arguments.\n"},
       +        {["proposals", "--service"], "proposals was given the wrong arguments.\n"},
       +        {["proposals", "--", "--service", "http://127.0.0.1:1"], "proposals was given the wrong arguments.\n"},
       +        {["--", "--frob"], "--frob is no command recs-db reads.\n"},
                {[], ""}
              ]
        
              for {args, sentence} <- calls, flags <- [[], ["--json"]] do
                said = Enum.join(["recs-db" | flags ++ Enum.map(args, &inspect/1)], " ")
        
       -        # UI-169 §1, §3, §7: The reply recs-db gives when it is called wrongly
       +        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +        # UI-183 §2, §3, §7: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([], {200, []})) == {2, sentence <> CLI.usage()},
                       "#{said} ends 2 with #{inspect(sentence)}, then the list"
       @@ -3101,64 +3111,77 @@ defmodule RecsDb.CLITest do
          end
        
          describe "an option that takes no value" do
       -    test "written with --no- before its name, ends 2 with the sentence that recs-db does not read it, then the list, sending no request and leaving the file as it was" do
       -      path = copy("define-a-quote")
       -
       +    test "turned off, as --no-json or --json=false, or given again and off the last time, is as one not given" do
              calls = [
       -        {["--no-json", "proposals"], "--no-json"},
       -        {["accept", "TRF-7", "--no-dry-run"], "--no-dry-run"},
       -        {["propose", path, "--no-dry-run"], "--no-dry-run"},
       -        {["search", "loan", "--no-all"], "--no-all"},
       -        {["projection", "UC", "--no-proposed"], "--no-proposed"}
       +        {"json", ["proposals"], "No open proposals.\n", "/proposals"},
       +        {"all", ["search", "loan"], "No standing record holds loan.\n", "/search?q=loan&nearest=true"},
       +        {"proposed", ["projection", "UC"], "No use case stands.\n", "/projections/UC"},
       +        {"proposed", ["projection", "UC", "--as-of", "2026-12-11"], "No use case stands.\n", "/projections/UC?as_of=2026-12-11"}
              ]
        
       -      for {args, option} <- calls, flags <- [[], ["--json"]] do
       -        said = Enum.join(flags ++ args, " ")
       +      for {name, args, reply, asked} <- calls,
       +          off <- [["--no-#{name}"], ["--#{name}=false"], ["--#{name}", "--no-#{name}"], ["--#{name}", "--#{name}=false"]],
       +          argv <- [args ++ off, off ++ args] do
       +        said = Enum.join(argv, " ")
        
       -        # UI-169 §2: The reply recs-db gives when it is called wrongly
       -        # IO-182 §2: Exit statuses and streams of recs-db
       -        assert CLI.run(flags ++ args, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {2, "#{option} is no option recs-db reads.\n" <> CLI.usage()},
       -               "#{said} ends 2 with '#{option} is no option recs-db reads.', then the list"
       -        # UI-169: The reply recs-db gives when it is called wrongly
       -        # IO-182 §2: Exit statuses and streams of recs-db
       -        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
       +        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +        # IO-182 §0: Exit statuses and streams of recs-db
       +        assert CLI.run(argv, fake([], {200, []})) == {0, reply}, "#{said} ends 0 with #{inspect(reply)}"
       +        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +        assert_received {:request, :get, ^asked, nil}, "#{said} asks the service for #{asked}"
              end
       +    end
        
       -      # BR-306: recs-db writes the identifiers the service drew into the file
       -      # UI-169: The reply recs-db gives when it is called wrongly
       -      assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "propose --no-dry-run leaves the file as it was"
       +    test "--dry-run turned off, sends the proposal, and writes the identifiers into the file" do
       +      for off <- [["--no-dry-run"], ["--dry-run=false"], ["--dry-run", "--no-dry-run"]] do
       +        path = copy("define-a-quote")
       +        said = Enum.join(["propose" | off], " ")
       +
       +        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +        # UI-123: The reply recs-db gives when a proposal is made
       +        assert CLI.run(["propose", path | off], fake([@ex4, {{:post, "/changes"}, {200, @made}}])) == {0, "TRF-7: Define a quote proposed at V\n"},
       +               "#{said} ends 0 with the one line 'TRF-7: Define a quote proposed at V'"
       +
       +        assert_received {:request, :post, "/changes", body}
       +        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +        assert body["dry_run"] == false, "#{said} sends the proposal, and no dry run"
       +        # BR-306 §1: recs-db writes the identifiers the service drew into the file
       +        assert File.read!(path) =~ "#+PROPOSAL: TRF-7\n", "#{said} writes the proposal's identifier into the file"
       +      end
            end
        
       -    test "given a value after =, ends 2 with the sentence that the command was given the wrong arguments, then the list, sending no request and leaving the file as it was" do
       +    test "that the command does not take, turned off, or with a value neither true nor false, ends 2 with the sentence that the command was given the wrong arguments, then the list, sending nothing" do
              path = copy("define-a-quote")
        
              calls = [
       -        {["--json=false", "proposals"], "proposals"},
       -        {["--json=true", "proposals"], "proposals"},
       -        {["propose", path, "--dry-run=false"], "propose"},
       -        {["propose", path, "--dry-run=true"], "propose"},
       -        {["search", "loan", "--all=false"], "search"},
       -        {["projection", "UC", "--proposed=true"], "projection"}
       +        {["accept", "TRF-7", "--no-dry-run"], "accept"},
       +        {["accept", "TRF-7", "--dry-run=false"], "accept"},
       +        {["show", "EX-5", "--no-all"], "show"},
       +        {["check", "form", path, "--no-dry-run"], "check form"},
       +        {["--json=x", "proposals"], "proposals"},
       +        {["--no-json=false", "proposals"], "proposals"},
       +        {["propose", path, "--dry-run=x"], "propose"},
       +        {["propose", path, "--no-dry-run=true"], "propose"}
              ]
        
              for {args, command} <- calls, flags <- [[], ["--json"]] do
                said = Enum.join(flags ++ args, " ")
        
       -        # UI-169 §3: The reply recs-db gives when it is called wrongly
       +        # UI-183 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {2, "#{command} was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with '#{command} was given the wrong arguments.', then the list"
       -        # UI-169: The reply recs-db gives when it is called wrongly
       +        # UI-183: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                refute_received {:request, _, _, _}, "#{said} sends no request to the service"
              end
        
              # BR-306: recs-db writes the identifiers the service drew into the file
       -      # UI-169: The reply recs-db gives when it is called wrongly
       -      assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "propose --dry-run=false and propose --dry-run=true leave the file as it was"
       +      # UI-183: The reply recs-db gives when it is called wrongly
       +      assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "each leaves the file as it was"
            end
        
       -    test "written alone, once or more than once, before the argument or after it, is read" do
       +    test "written alone, once or more than once, or with =true, or on the last time it is given, before the argument or after it, is read" do
              path = copy("define-a-quote")
        
              calls = [
       @@ -3168,17 +3191,17 @@ defmodule RecsDb.CLITest do
                {"--dry-run", ["propose", path], "The change would be applied; nothing was written.\n", {:post, "/changes"}}
              ]
        
       -      for {option, args, reply, {method, asked}} <- calls, times <- 1..3, options = List.duplicate(option, times), argv <- [args ++ options, options ++ args] do
       +      for {option, args, reply, {method, asked}} <- calls, options <- [[option], [option, option], [option <> "=true"], [String.replace_prefix(option, "--", "--no-"), option]], argv <- [args ++ options, options ++ args] do
                said = Enum.join(argv, " ")
        
                # UI-180 §2: The reply that lists a projection's records
                # UI-157 §3: The reply that lists the records a search finds
                # UI-124: The reply recs-db gives to a dry run nothing refuses
       -        # UI-169: The reply recs-db gives when it is called wrongly
       +        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
                # IO-215: recs-db's answer under --json
                # IO-182 §0: Exit statuses and streams of recs-db
                assert CLI.run(argv, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {0, reply}, "#{said} ends 0 with #{inspect(reply)}"
       -        # UI-169: The reply recs-db gives when it is called wrongly
       +        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
                assert_received {:request, ^method, ^asked, body}, "#{said} asks the service for #{asked}"
                # UC-304 §var 2: Send a proposal
                assert body["dry_run"] == if(option == "--dry-run", do: true), "#{said} sends dry_run true where it is given --dry-run"
       @@ -3186,6 +3209,39 @@ defmodule RecsDb.CLITest do
            end
          end
        
       +  test "an option that takes a value, given twice, is read with the last, and what follows a bare -- is an argument" do
       +    for {args, asked} <- [
       +          {["search", "loan", "--limit", "1", "--limit", "5"], "/search?q=loan&limit=5&nearest=true"},
       +          {["search", "loan", "--as-of", "2026-12-03", "--as-of=2026-12-11"], "/search?q=loan&as_of=2026-12-11&nearest=true"},
       +          {["search", "--", "loan", "--limit", "--frob"], "/search?q=loan+--limit+--frob&nearest=true"}
       +        ] do
       +      said = Enum.join(args, " ")
       +
       +      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +      # IO-182 §0: Exit statuses and streams of recs-db
       +      assert {0, _} = CLI.run(args, fake([], {200, []})), "#{said} ends 0"
       +      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +      assert_received {:request, :get, ^asked, nil}, "#{said} asks the service for #{asked}"
       +    end
       +  end
       +
       +  test "the service's place is the last --service gives before a bare --, and none where it gives none" do
       +    for {argv, place} <- [
       +          {["proposals"], nil},
       +          {["--service", "a", "proposals"], "a"},
       +          {["proposals", "--service=a"], "a"},
       +          {["--service", "a", "proposals", "--service=b"], "b"},
       +          {["--service=a", "--service", "b", "proposals"], "b"},
       +          {["proposals", "--service="], ""},
       +          {["--service", "a", "search", "--", "--service", "b"], "a"},
       +          {["search", "--", "--service", "b"], nil}
       +        ] do
       +      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +      # BR-266 §1: --service names the service's place for one call of recs-db
       +      assert CLI.service(argv) == place, "#{Enum.join(argv, " ")} names #{inspect(place)}"
       +    end
       +  end
       +
          describe "a call wrong in more than one way" do
            test "is answered in one sentence: an option recs-db does not read, then a command it does not read, then the command's arguments and options, then a search's words or a projection's prefix" do
              calls = [
       @@ -3193,6 +3249,8 @@ defmodule RecsDb.CLITest do
                {["show", "--limit", "x", "--frob"], "--frob is no option recs-db reads.\n"},
                {["frob", "--all"], "frob is no command recs-db reads.\n"},
                {["frob", "--limit", "x"], "frob is no command recs-db reads.\n"},
       +        {["check", "--all"], "check is no command recs-db reads.\n"},
       +        {["check", "frob", "--limit", "x"], "check frob is no command recs-db reads.\n"},
                {["search", "—", "--proposed"], "search was given the wrong arguments.\n"},
                {["projection", "XX", "--all"], "projection was given the wrong arguments.\n"},
                {["projection", "XX", "--proposed", "--as-of", @version], "projection was given the wrong arguments.\n"},
       @@ -3200,7 +3258,7 @@ defmodule RecsDb.CLITest do
              ]
        
              for {args, sentence} <- calls do
       -        # UI-169: The reply recs-db gives when it is called wrongly
       +        # UI-183 §1, §2, §3, §4, §5, §7: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(args, fake([], {200, []})) == {2, sentence <> CLI.usage()},
                       "#{Enum.join(args, " ")} ends 2 with #{inspect(sentence)}, then the list"
       @@ -3212,6 +3270,9 @@ defmodule RecsDb.CLITest do
          end
        
          describe "the options of a command" do
       +    defp called(["check", check | _]), do: "check " <> check
       +    defp called([command | _]), do: command
       +
            defp calls do
              proposing = copy("define-a-quote")
              superseding = copy("move-proposal")
       @@ -3344,8 +3405,8 @@ defmodule RecsDb.CLITest do
        
                # UI-169 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
       -        assert CLI.run(flags ++ args ++ option, fake([@ex4], {200, Map.merge(@term, @dry)})) == {2, "#{hd(args)} was given the wrong arguments.\n" <> CLI.usage()},
       -               "#{said} ends 2 with '#{hd(args)} was given the wrong arguments.', then the list"
       +        assert CLI.run(flags ++ args ++ option, fake([@ex4], {200, Map.merge(@term, @dry)})) == {2, "#{called(args)} was given the wrong arguments.\n" <> CLI.usage()},
       +               "#{said} ends 2 with '#{called(args)} was given the wrong arguments.', then the list"
                # UI-169: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                refute_received {:request, _, _, _}, "#{said} sends no request to the service"
       @@ -3385,8 +3446,8 @@ defmodule RecsDb.CLITest do
        
                # UI-169 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
       -        assert CLI.run(flags ++ args, fake([])) == {2, "#{hd(args)} was given the wrong arguments.\n" <> CLI.usage()},
       -               "#{said} ends 2 with '#{hd(args)} was given the wrong arguments.', then the list"
       +        assert CLI.run(flags ++ args, fake([])) == {2, "#{called(args)} was given the wrong arguments.\n" <> CLI.usage()},
       +               "#{said} ends 2 with '#{called(args)} was given the wrong arguments.', then the list"
                # UI-169: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                refute_received {:request, _, _, _}, "#{said} sends no request to the service"
       @@ -3424,8 +3485,8 @@ defmodule RecsDb.CLITest do
                # IO-213 §day, §clock, §offset: A time given to recs-db
                # UI-169 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
       -        assert CLI.run(flags ++ args, fake([], {500, ""})) == {2, "#{hd(args)} was given the wrong arguments.\n" <> CLI.usage()},
       -               "#{said} ends 2 with '#{hd(args)} was given the wrong arguments.', then the list"
       +        assert CLI.run(flags ++ args, fake([], {500, ""})) == {2, "#{called(args)} was given the wrong arguments.\n" <> CLI.usage()},
       +               "#{said} ends 2 with '#{called(args)} was given the wrong arguments.', then the list"
                # UI-169: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                refute_received {:request, _, _, _}, "#{said} sends no request to the service"
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index 69096373..98633b26 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -314,11 +314,12 @@ defmodule RecsDb.MainTest do
              assert File.read!(path) == File.read!("test/fixtures/lend-a-book"), "the proposal file is as it was"
            end
        
       -    test "a service that cannot be reached for a cause of any kind ends 3, the line giving the system's words for it on standard error alone" do
       +    test "a service that cannot be reached for a cause of any kind ends 3, the line giving its address as given and the system's words for it on standard error alone" do
              for {serving, service, why} <- [
                    {"a server closing the connection with nothing sent", fn -> "http://127.0.0.1:#{serve_bytes("")}" end, "connection reset by peer"},
                    {"a server closing the connection in the middle of its body", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 200 OK\r\ncontent-length: 10\r\n\r\n[]")}" end, "connection reset by peer"},
                    {"a server sending what is not HTTP and closing the connection", fn -> "http://127.0.0.1:#{serve_bytes("hello")}" end, "connection reset by peer"},
       +            {"a server redirecting to an address nothing answers at", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: http://127.0.0.1:1/proposals\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}" end, "connection refused"},
                    {"a server redirecting to what is no address", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: http://[::1\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}" end, "invalid argument"},
                    {"a server answering with a status that is no number", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 abc OK\r\n\r\n")}" end, "protocol error"}
                  ],
       @@ -401,14 +402,29 @@ defmodule RecsDb.MainTest do
              assert_reaches([fn url, _ -> ["--service", url] end, fn url, _ -> ["--service=#{url}"] end])
            end
        
       -    test "--service given more than once, in either spelling, reaches the service the first names and no other" do
       +    test "--service given more than once, in either spelling, reaches the service the last names and no other" do
       +      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
              assert_reaches([
       -        fn first, second -> ["--service=#{first}", "--service", second] end,
       -        fn first, second -> ["--service", first, "--service=#{second}"] end,
       -        fn first, second -> ["--service=#{first}", "--service=#{second}"] end
       +        fn last, first -> ["--service=#{first}", "--service", last] end,
       +        fn last, first -> ["--service", first, "--service=#{last}"] end,
       +        fn last, first -> ["--service=#{first}", "--service=#{last}"] end
              ])
            end
        
       +    test "--service after a bare -- is an argument, and the service the file names is asked" do
       +      [after_dashes, in_file] = for _ <- 1..2, do: serve("[]")
       +
       +      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +      # IO-182 §0: Exit statuses and streams of recs-db
       +      assert ended(["--json", "search", "--", "--service", at(after_dashes)], {:place, at(in_file) <> "\n"}) == {"0\n", "[]\n", ""},
       +             "the search is answered, on standard output alone"
       +
       +      # BR-259 §1: A committed file names another place for a system's service
       +      assert_received {:request, ^in_file}, "the service the file names is asked"
       +      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +      refute_received {:request, ^after_dashes}, "nothing is sent to the place given after --"
       +    end
       +
            test "--service=URL, before the command or after it, ends 3 where nothing answers at URL, the address and why on standard error alone, sending nothing to the service the file names" do
              calls =
                for flags <- [[], ["--json"]],

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`. In cli.ex, the options that take no value are `:boolean`, for `ADR-228 §Decision: Read what recs-db is called with by OptionParser's rules`; one turned off is dropped before the command sees it; and called_wrongly/1 names a check by its two words, for `UI-183 §2, §3: The reply recs-db gives when it is called wrongly`. In main.ex, the place of `--service` is read by OptionParser, from the whole call, before anything is asked. `(. $P/env.sh; tests green)` says `461 tests, 0 failures (11 excluded)`, and `grep -c warning $P/out/green` says 0.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index ad09dcac..70eefe0b 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -88,38 +88,46 @@ defmodule RecsDb.CLI do
            "check compile" => [],
            "check copy" => []
          }
       -  @commands for {command, _} <- @options, do: hd(String.split(command))
       +  @commands for {command, _} <- @options, do: String.split(command)
        
       -  # UI-169: The reply recs-db gives when it is called wrongly
       -  # IO-182 §2: Exit statuses and streams of recs-db
       -  # docs/knowledge-base/optionparser-reads-no-json-and-json-false-as-a-boolean-option-and-refuses-both-as-a-count.org: OptionParser reads "--no-json" and "--json=false" as a boolean option, and refuses both as a count
       -  @option_types [as_of: :string, all: :count, proposed: :count, dry_run: :count, limit: :integer, reason: :string, title: :string, json: :count, service: :string, file: :string]
       -  @option_names for {option, _} <- @option_types, do: "--" <> String.replace(Atom.to_string(option), "_", "-")
       +  # ADR-228 §Decision: Read what recs-db is called with by OptionParser's rules
       +  @option_types [as_of: :string, all: :boolean, proposed: :boolean, dry_run: :boolean, limit: :integer, reason: :string, title: :string, json: :boolean, service: :string, file: :string]
       +  # docs/knowledge-base/optionparser-turns-an-option-off-in-two-spellings-no-list-of-options-gives-and-keeps-the-last-of-one-given-twice.org: OptionParser turns an option off in two spellings no list of options gives, and keeps the last of one given twice
       +  @option_names for {option, type} <- @option_types, before <- if(type == :boolean, do: ["--", "--no-"], else: ["--"]), do: before <> String.replace(Atom.to_string(option), "_", "-")
        
          # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
          @no_copy "There is no copy at records/store."
        
          def usage, do: @usage
        
       +  # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +  # BR-266 §1: --service names the service's place for one call of recs-db
       +  def service(argv) do
       +    {flags, _args, _invalid} = OptionParser.parse(argv, strict: @option_types)
       +    flags[:service]
       +  end
       +
          def run(argv, http, folder \\ &File.cwd!/0, place \\ nil) do
            place = place || fn -> RecsDb.Place.place(folder.()) end
            {flags, args, invalid} = OptionParser.parse(argv, strict: @option_types)
            unread = Enum.find(invalid, fn {option, _} -> option not in @option_names end)
        
            cond do
       -      # UI-169 §2: The reply recs-db gives when it is called wrongly
       +      # UI-183 §1: The reply recs-db gives when it is called wrongly
              # IO-182 §2: Exit statuses and streams of recs-db
              unread -> {2, "#{elem(unread, 0)} is no option recs-db reads.\n" <> @usage}
       -      invalid != [] or not takes?(args, Keyword.keys(flags)) or not json_holds?(args, Keyword.values(Keyword.delete(flags, :service))) -> called_wrongly(args)
       +      invalid != [] or not takes?(args, flags) or not json_holds?(args, Keyword.values(Keyword.delete(flags, :service))) -> called_wrongly(args)
              not of_their_kind?(args, flags) -> called_wrongly(args)
       -      true -> command(args, flags |> Map.new(&given/1) |> Map.merge(%{folder: folder, place: place}), answering(http))
       +      true -> command(args, flags |> Enum.reject(&off?/1) |> Map.new(&given/1) |> Map.merge(%{folder: folder, place: place}), answering(http))
            end
          end
        
       -  # UI-169: The reply recs-db gives when it is called wrongly
       -  # IO-182 §2: Exit statuses and streams of recs-db
       +  # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
       +  defp off?({_option, value}), do: value == false
       +
       +  # IO-213 §clock, §offset: A time given to recs-db
          defp given({:as_of, version}), do: {:as_of, String.upcase(version)}
       -  defp given({option, value}), do: {option, @option_types[option] == :count or value}
       +  defp given(flag), do: flag
        
          defp answering(http) do
            fn method, path, body ->
       @@ -150,9 +158,9 @@ defmodule RecsDb.CLI do
          end
        
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       -  # UI-169 §3: The reply recs-db gives when it is called wrongly
       +  # UI-183 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
       -  defp takes?(args, options), do: options -- [:json, :service | options(args)] == [] and [:proposed, :as_of] -- options != []
       +  defp takes?(args, flags), do: Keyword.keys(flags) -- [:json, :service | options(args)] == [] and not (flags[:proposed] == true and is_binary(flags[:as_of]))
        
          # UI-169 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
       @@ -447,12 +455,16 @@ defmodule RecsDb.CLI do
          defp copy_checked(%{"holds" => true}), do: {1, "The copy at records/store holds a record change the records store lacks."}
          defp copy_checked(%{"holds" => false}), do: {0, "The copy at records/store holds no record change the records store lacks."}
        
       -  # UI-169 §1, §3, §7: The reply recs-db gives when it is called wrongly
       +  # UI-183 §2, §3, §7: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
       -  defp called_wrongly([cmd | _]) when cmd in @commands, do: {2, "#{cmd} was given the wrong arguments.\n" <> @usage}
       -  defp called_wrongly([cmd | _]), do: {2, "#{cmd} is no command recs-db reads.\n" <> @usage}
          defp called_wrongly([]), do: {2, @usage}
        
       +  defp called_wrongly(args) do
       +    words = Enum.take(args, if(hd(args) == "check", do: 2, else: 1))
       +    wrong = if words in @commands, do: "was given the wrong arguments", else: "is no command recs-db reads"
       +    {2, "#{Enum.join(words, " ")} #{wrong}.\n" <> @usage}
       +  end
       +
          # IO-224: A proposal file
          # UC-304 §1: Send a proposal
          # BR-302: recs-db sends a file's records as the file holds them
       diff --git a/recs_db/lib/recs_db/main.ex b/recs_db/lib/recs_db/main.ex
       index ee317bea..469b2630 100644
       --- a/recs_db/lib/recs_db/main.ex
       +++ b/recs_db/lib/recs_db/main.ex
       @@ -13,7 +13,8 @@ defmodule RecsDb.Main do
          # UI-169: The reply recs-db gives when it is called wrongly
          # IO-182 §0, §1, §2, §3: Exit statuses and streams of recs-db
          def main(argv) do
       -    {service, argv} = argv |> Enum.map(&as_given/1) |> service()
       +    argv = Enum.map(argv, &as_given/1)
       +    service = RecsDb.CLI.service(argv)
            {code, out} = RecsDb.CLI.run(argv, &ask(service, &1, &2, &3), &folder/0, fn -> place(service) end)
            write(if(code in [0, 1], do: :stdio, else: :stderr), out)
            System.halt(code)
       @@ -72,15 +73,6 @@ defmodule RecsDb.Main do
            if :file.native_name_encoding() == :latin1, do: :unicode.characters_to_binary(value, :utf8, :latin1), else: value
          end
        
       -  # BR-266 §1: --service names the service's place for one call of recs-db
       -  defp service(argv) do
       -    case Enum.split_while(argv, &(&1 != "--service" and not String.starts_with?(&1, "--service="))) do
       -      {before, ["--service=" <> url | rest]} -> {url, before ++ rest}
       -      {before, ["--service", url | rest]} -> {url, before ++ rest}
       -      _ -> {nil, argv}
       -    end
       -  end
       -
          # UC-304 §1, §2c: Send a proposal
          defp ask(service, method, path, body) do
            with {:ok, service} <- place(service), do: RecsDb.HTTP.request(service, method, path, body)

4. recs-db as built, with no service: `block 4 >$P/built.sh; (. $P/env.sh; own_network bash $P/built.sh)` ends with "so" and nothing before it. What it builds, recs_db/recs-db, is ignored by git.

       (cd recs_db && mix escript.build >$P/out/build 2>&1) || { cat $P/out/build; exit 1; }
       recs_db=$PWD/recs_db/recs-db
       mkdir -p $P/folder && cd $P/folder && failed=0
       is() { said=$1; shift; got=$($recs_db "$@" 2>&1 | head -n 1); [ "$got" = "$said" ] || { echo "not so: recs-db $*: $got"; failed=1; }; }
       is "cannot reach the service at http://127.0.0.1:2: connection refused" --service http://127.0.0.1:1 proposals --service=http://127.0.0.1:2
       is "cannot reach the service at http://127.0.0.1:1: connection refused" --service http://127.0.0.1:1 search -- --service http://127.0.0.1:2
       is "cannot reach the service at http://127.0.0.1:1: connection refused" --service http://127.0.0.1:1 --no-json proposals --json=false
       is "check is no command recs-db reads." check
       is "check shw is no command recs-db reads." check shw
       is "check form was given the wrong arguments." check form
       is "accept was given the wrong arguments." --service http://127.0.0.1:1 accept TRF-7 --no-dry-run
       is "--shout is no option recs-db reads." shw --shout
       [ $failed = 0 ] && echo so

5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       files="recs_db/lib/recs_db/cli.ex recs_db/lib/recs_db/main.ex recs_db/test/recs_db/cli_test.exs recs_db/test/recs_db/main_test.exs"
       git add -- $files
       git commit -q -m "recs-db reads what it is called with by OptionParser's rules, and names a check by its two words" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- $files
