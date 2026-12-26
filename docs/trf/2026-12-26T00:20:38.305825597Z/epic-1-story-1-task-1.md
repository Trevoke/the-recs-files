---
carried-out: 6af6ce828068abdca238b1934b23749ef5be43b6
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-gaps-epic-1, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-1-story-1-task-1.md
       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-cannot-come-back-epic-1/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The tests, in recs_db/test/ alone, for `BR-266 §3: --service names the service's place for one call of recs-db` and `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails`; from inferences 250 to 253. `difference 1 | git apply`:
   - place_test.exs: `Place.named` takes a place in its form, and refuses each value out of it, an empty one too, with its value as given.
   - main_test.exs: recs-db given such a `--service` ends 3 with the one line on standard error; the rows and tests of an address that is no place, which recs-db took until now, are gone; a service that redirects to what is no address is a new row.
   - cli_test.exs: the tests of addresses that can no longer be given are gone.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 980b75c..ce751c5 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1481,36 +1481,6 @@ defmodule RecsDb.CLITest do
            end
          end
        
       -  test "an address that names no host is answered as no address of an HTTP service" do
       -    for service <- ["http://", "http:", "http:///x"], flags <- [[], ["--json"]] do
       -      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       -      assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
       -               {3, "cannot reach the service at #{service}: invalid argument\n"},
       -             "#{Enum.join(flags ++ ["proposals"], " ")} on the address #{service} ends 3 with the one line 'cannot reach the service at #{service}: invalid argument'"
       -    end
       -  end
       -
       -  test "an address whose port is over 65535 is answered as no address of an HTTP service" do
       -    for service <- ["http://127.0.0.1:65536", "http://127.0.0.1:99999", "https://127.0.0.1:99999/"], flags <- [[], ["--json"]] do
       -      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       -      assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
       -               {3, "cannot reach the service at #{service}: invalid argument\n"},
       -             "#{Enum.join(flags ++ ["proposals"], " ")} on the address #{service} ends 3 with the one line 'cannot reach the service at #{service}: invalid argument'"
       -    end
       -  end
       -
       -  test "an address holding a byte that is not UTF-8 is answered as no address of an HTTP service" do
       -    for service <- ["http://127.0.0.1:1/" <> <<0xE9>>, "http://x" <> <<0xE9>> <> ":1"], flags <- [[], ["--json"]] do
       -      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       -      assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
       -               {3, "cannot reach the service at " <> service <> ": invalid argument\n"},
       -             "#{Enum.join(flags ++ ["proposals"], " ")} on the address #{inspect(service)} ends 3 with the one line saying it cannot reach the service at the address as given: invalid argument"
       -    end
       -  end
       -
          test "a command that sends what it is given in JSON, given a byte that is not UTF-8, ends 2 with the sentence naming it, then the list, sending nothing" do
            byte = <<0xE9>>
        
       @@ -1556,38 +1526,6 @@ defmodule RecsDb.CLITest do
            assert with_later == without, "accept TRF-7 --service <<0xE9>> is answered the same as accept TRF-7"
          end
        
       -  test "an address whose host holds a % not followed by two hexadecimal digits is answered as no address of an HTTP service" do
       -    answers =
       -      for service <- ["http://%", "http://%2", "http://x%", "http://x%2", "http://%:80", "https://%"], flags <- [[], ["--json"]] do
       -        {service, flags, CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3))}
       -      end
       -
       -    # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -    # IO-182 §3: Exit statuses and streams of recs-db
       -    assert answers == for({service, flags, _} <- answers, do: {service, flags, {3, "cannot reach the service at #{service}: invalid argument\n"}}),
       -           "proposals on each address, with and without --json, ends 3 with the one line 'cannot reach the service at [the address]: invalid argument'"
       -  end
       -
       -  test "a named host that cannot be resolved, its % followed by two hexadecimal digits, is answered as a name that does not resolve" do
       -    for service <- ["http://library.example", "http://x%2d.example"] do
       -      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       -      assert CLI.run(["proposals"], fn _, _, _ -> {:error, {service, :nxdomain}} end) ==
       -               {3, "cannot reach the service at #{service}: non-existing domain\n"},
       -             "proposals on the address #{service} ends 3 with the one line 'cannot reach the service at #{service}: non-existing domain'"
       -    end
       -  end
       -
       -  test "a service at a named host, or at one whose % is followed by two hexadecimal digits, where nothing answers, is answered as one that refuses the connection" do
       -    for service <- ["http://localhost:1", "http://127%2e0.0.1:1", "http://loc%61lhost:1"], flags <- [[], ["--json"]] do
       -      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       -      assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
       -               {3, "cannot reach the service at #{service}: connection refused\n"},
       -             "#{Enum.join(flags ++ ["proposals"], " ")} on the address #{service} ends 3 with the one line 'cannot reach the service at #{service}: connection refused'"
       -    end
       -  end
       -
          test "an unknown command ends 2 with the sentence naming it, then the list" do
            # UI-126 §1: The reply recs-db gives when it is called wrongly
            # IO-182 §2: Exit statuses and streams of recs-db
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index 1aa7e48..6f71d57 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -277,7 +277,9 @@ defmodule RecsDb.MainTest do
            test "a service nothing answers for ends 3, its address as given and why on standard error alone, the file as it was" do
              path = given("lend-a-book")
        
       -      for service <- ["http://127.0.0.1:1", "http://127.0.0.1:1/"], cmd <- [["proposals"], ["propose", path]], flags <- [[], ["--json"]] do
       +      service = "http://127.0.0.1:1"
       +
       +      for cmd <- [["proposals"], ["propose", path]], flags <- [[], ["--json"]] do
                # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
                # UC-236 §2c1: Send a proposal
                # IO-182 §3: Exit statuses and streams of recs-db
       @@ -293,14 +295,9 @@ defmodule RecsDb.MainTest do
              for {serving, service, why} <- [
                    {"a server closing the connection with nothing sent", fn -> "http://127.0.0.1:#{serve_bytes("")}" end, "connection reset by peer"},
                    {"a server closing the connection in the middle of its body", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 200 OK\r\ncontent-length: 10\r\n\r\n[]")}" end, "connection reset by peer"},
       -            {"a server closing a TLS connection with nothing sent", fn -> "https://127.0.0.1:#{serve_bytes("")}" end, "connection reset by peer"},
                    {"a server sending what is not HTTP and closing the connection", fn -> "http://127.0.0.1:#{serve_bytes("hello")}" end, "connection reset by peer"},
       -            {"an address of no scheme", fn -> "foo" end, "invalid argument"},
       -            {"an address of a host and a port alone", fn -> "127.0.0.1:1" end, "invalid argument"},
       -            {"an address of another scheme", fn -> "ftp://x" end, "invalid argument"},
       -            {"an address whose % opens no two hexadecimal digits", fn -> "http://%zz" end, "invalid argument"},
       -            {"a server answering with a status that is no number", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 abc OK\r\n\r\n")}" end, "protocol error"},
       -            {"a server answering a TLS connection with no TLS", fn -> "https://127.0.0.1:#{serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")}" end, "protocol error"}
       +            {"a server redirecting to what is no address", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: http://[::1\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}" end, "invalid argument"},
       +            {"a server answering with a status that is no number", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 abc OK\r\n\r\n")}" end, "protocol error"}
                  ],
                  flags <- [[], ["--json"]] do
                service = service.()
       @@ -312,17 +309,6 @@ defmodule RecsDb.MainTest do
              end
            end
        
       -    test "an address whose port is over 65535 ends 3 at once, the address as given and why on standard error alone" do
       -      service = "http://127.0.0.1:65536"
       -      dir = RecsDb.TestTmp.dir()
       -      run = Task.async(fn -> ended(["proposals"], service, dir) end)
       -
       -      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       -      assert (Task.yield(run, 30_000) || Task.shutdown(run, :brutal_kill)) == {:ok, {"3\n", "", "cannot reach the service at #{service}: invalid argument\n"}},
       -             "proposals on #{service} ends 3 before the two minutes a request is given run out, the one line 'cannot reach the service at #{service}: invalid argument' on standard error and nothing on standard output"
       -    end
       -
            test "a service redirecting to an https address that answers with no TLS ends 3, the address as given and why on standard error alone" do
              for flags <- [[], ["--json"]] do
                unsecured = serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")
       @@ -390,18 +376,16 @@ defmodule RecsDb.MainTest do
              ])
            end
        
       -    test "--service=URL, before the command or after it, ends 3 where nothing answers at URL, or no URL is after the =, the address and why on standard error alone, sending nothing to the service the file names" do
       +    test "--service=URL, before the command or after it, ends 3 where nothing answers at URL, the address and why on standard error alone, sending nothing to the service the file names" do
              calls =
       -        for {address, line} <- [
       -              {"http://127.0.0.1:1", "cannot reach the service at http://127.0.0.1:1: connection refused\n"},
       -              {"", "cannot reach the service at : invalid argument\n"}
       -            ],
       -            flags <- [[], ["--json"]],
       -            argv <- [["--service=#{address}" | flags] ++ ["proposals"], flags ++ ["proposals", "--service=#{address}"]] do
       -          {argv, serve("[]"), line}
       +        for flags <- [[], ["--json"]],
       +            argv <- [["--service=http://127.0.0.1:1" | flags] ++ ["proposals"], flags ++ ["proposals", "--service=http://127.0.0.1:1"]] do
       +          {argv, serve("[]")}
                end
        
       -      for {{argv, in_file, line}, ended} <- Enum.zip(calls, each_ended(for {argv, port, _} <- calls, do: {argv, {:place, at(port) <> "\n"}})) do
       +      line = "cannot reach the service at http://127.0.0.1:1: connection refused\n"
       +
       +      for {{argv, in_file}, ended} <- Enum.zip(calls, each_ended(for {argv, port} <- calls, do: {argv, {:place, at(port) <> "\n"}})) do
                said = Enum.join(argv, " ")
        
                # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       @@ -413,6 +397,45 @@ defmodule RecsDb.MainTest do
              end
            end
        
       +    test "--service given what is out of the form of a place ends 3, its value on standard error alone, nothing sent to a service, and the file for the place and the proposal file as they were" do
       +      sent = given("lend-a-book")
       +      looked_up = given("define-a-quote")
       +
       +      calls =
       +        for valued <- [&"127.0.0.1:#{&1}", &"#{at(&1)}/", &"https://127.0.0.1:#{&1}", fn _ -> "http://127.0.0.1:65536" end, fn _ -> "" end],
       +            {cmd, spelled} <- [
       +              {["proposals"], &["--service", &1]},
       +              {["proposals", "--json"], &["--service=#{&1}"]},
       +              {["propose", sent], &["--service=#{&1}"]},
       +              {["propose", looked_up], &["--service", &1]}
       +            ] do
       +          [named, in_file] = for _ <- 1..2, do: serve_proposals()
       +          value = valued.(named)
       +          {spelled.(value) ++ cmd, at(in_file) <> "\n", RecsDb.TestTmp.dir(), [named, in_file], if(value == "", do: "it is empty", else: value)}
       +        end
       +
       +      for {{argv, place, dir, ports, why}, ended} <- Enum.zip(calls, each_ended(for {argv, place, dir, _, _} <- calls, do: {argv, {:place, place}, dir})) do
       +        said = Enum.join(argv, " ")
       +
       +        # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
       +        # IO-182 §3: Exit statuses and streams of recs-db
       +        assert ended == {"3\n", "", "cannot reach the service: --service does not name a place: #{why}\n"},
       +               "#{said} ends 3, the one line saying #{inspect(why)} on standard error and nothing on standard output"
       +
       +        for port <- ports do
       +          # BR-266 §3: --service names the service's place for one call of recs-db
       +          refute_received {:request, ^port}, "#{said} sends nothing to the service at port #{port}"
       +        end
       +
       +        # BR-266 §1: --service names the service's place for one call of recs-db
       +        assert File.read!(Path.join(dir, "docs/records-service.place")) == place, "#{said} leaves the file for the place as it was"
       +      end
       +
       +      # UC-243 §2c1: Send a proposal
       +      assert {File.read!(sent), File.read!(looked_up)} == {File.read!("test/fixtures/lend-a-book"), File.read!("test/fixtures/define-a-quote")},
       +             "the proposal files are as they were"
       +    end
       +
            test "with no --service recs-db asks the service the file at the root of the worktree names, from the root and from a folder under it" do
              for before <- ["", "mkdir under; cd under; "], flags <- [[], ["--json"]] do
                port = serve_proposals()
       @@ -651,28 +674,28 @@ defmodule RecsDb.MainTest do
              end
            end
        
       -    test "under LC_ALL=C an address of letters outside ASCII, given by --service, ends 3, the address as given on standard error alone" do
       +    test "under LC_ALL=C --service given letters outside ASCII ends 3, its value as given on standard error alone" do
              warned = warned()
              calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], "é"}
        
              for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
       -        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
       -        assert ended == {"3\n", "", warned <> "cannot reach the service at é: invalid argument\n"},
       -               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line 'cannot reach the service at é: invalid argument' on standard error after Elixir's own warning, and nothing on standard output"
       +        assert ended == {"3\n", "", warned <> "cannot reach the service: --service does not name a place: é\n"},
       +               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line 'cannot reach the service: --service does not name a place: é' on standard error after Elixir's own warning, and nothing on standard output"
              end
            end
        
       -    test "under LC_ALL=C an address holding a byte that is not UTF-8, given by --service, ends 3, the address as given on standard error alone" do
       +    test "under LC_ALL=C --service given a byte that is not UTF-8 ends 3, its value as given on standard error alone" do
              warned = warned()
              address = "http://127.0.0.1:1/" <> <<0xE9>>
              calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], address}
        
              for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
       -        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
       -        assert ended == {"3\n", "", warned <> "cannot reach the service at " <> address <> ": invalid argument\n"},
       -               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line saying it cannot reach the service at the address as given: invalid argument, on standard error after Elixir's own warning, and nothing on standard output"
       +        assert ended == {"3\n", "", warned <> "cannot reach the service: --service does not name a place: " <> address <> "\n"},
       +               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line saying --service does not name a place, its value as given, on standard error after Elixir's own warning, and nothing on standard output"
              end
            end
        
       diff --git a/recs_db/test/recs_db/place_test.exs b/recs_db/test/recs_db/place_test.exs
       index 33b90c7..2355fbb 100644
       --- a/recs_db/test/recs_db/place_test.exs
       +++ b/recs_db/test/recs_db/place_test.exs
       @@ -147,6 +147,23 @@ defmodule RecsDb.PlaceTest do
            for content <- ["", "\n", "\r\n", "\n\n", "\r\n\n"], do: refused_in_file(content, "it is empty")
          end
        
       +  # BR-266 §1: --service names the service's place for one call of recs-db
       +  # IO-187 §host, §port: The file that names the service's place
       +  test "a place --service names is given as it is written" do
       +    for {place, _host, _port} <- @in_form, do: assert(Place.named(place) == {:ok, place})
       +  end
       +
       +  # BR-266 §3: --service names the service's place for one call of recs-db
       +  # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
       +  # IO-187 §host, §port: The file that names the service's place
       +  test "a value of --service out of the form of a place is refused with the value, and an empty one as empty" do
       +    for value <- @out_of_form ++ ["http://biblioth\xE8que.example:4800", "http://127.0.0.1:4800\n", "http://127.0.0.1:4800\r"] do
       +      assert Place.named(value) == {:error, "--service does not name a place: " <> value}
       +    end
       +
       +    assert Place.named("") == {:error, "--service does not name a place: it is empty"}
       +  end
       +
          # UI-144: The reply recs-db gives when the service cannot be reached or fails
          # BR-259: A committed file names another place for a system's service
          test "a file for the place that cannot be read is refused with its path and the system's words for the cause" do

2. See the new tests fail before any code is changed, for `BR-242 §1: Code is written only after a failing test of it`. `(cd recs_db && own_network mix test)` gives 412 tests, 5 failures: the two of `Place.named` in place_test.exs, and the three of main_test.exs of a `--service` out of its form, under LC_ALL=C with letters outside ASCII, and under LC_ALL=C with a byte that is not UTF-8.
3. The code, for `BR-266 §3: --service names the service's place for one call of recs-db` and `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails`; from inferences 250 to 253. `difference 3 | git apply` changes four files of recs_db/lib/recs_db/: place.ex says whether what `--service` names is a place, by the form a place in its file is held to; main.ex asks it; http.ex and cli.ex lose what read an address out of that form.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index 5de76b1..99c1697 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -513,7 +513,7 @@ defmodule RecsDb.CLI do
          # IO-182 §3: Exit statuses and streams of recs-db
          defp why(:timeout), do: why(:etimedout)
          defp why(reason) when reason in [:closed, :socket_closed_remotely, {:shutdown, :server_closed}], do: why(:econnreset)
       -  defp why(reason) when reason in [{:no_scheme}, :invalid_uri, :invalid_percent_encoding] or (is_tuple(reason) and elem(reason, 0) == :bad_scheme), do: why(:einval)
       +  defp why(:invalid_uri), do: why(:einval)
        
          defp why(reason) when is_atom(reason) do
            case List.to_string(:inet.format_error(reason)) do
       diff --git a/recs_db/lib/recs_db/http.ex b/recs_db/lib/recs_db/http.ex
       index a92530c..802f62d 100644
       --- a/recs_db/lib/recs_db/http.ex
       +++ b/recs_db/lib/recs_db/http.ex
       @@ -1,25 +1,13 @@
        defmodule RecsDb.HTTP do
       -  # UI-144: The reply recs-db gives when the service cannot be reached or fails
       -  # IO-182 §3: Exit statuses and streams of recs-db
       -  def request(service, method, path, body),
       -    do: if(address?(service), do: send_request(service, method, path, body), else: {:error, {service, :einval}})
       -
       -  # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
       -  # IO-182 §3: Exit statuses and streams of recs-db
       -  defp address?(service) do
       -    %URI{host: host, port: port} = URI.parse(service)
       -    String.valid?(service) and to_string(host) =~ ~r/\A([^%]|%[0-9A-Fa-f]{2})+\z/ and (port == nil or port <= 65_535)
       -  end
       -
          # UI-144: The reply recs-db gives when the service cannot be reached or fails
          # ADR-103 §Decision: Serve the records service over HTTP
       -  defp send_request(service, method, path, body) do
       +  def request(service, method, path, body) do
            {:ok, _} = Application.ensure_all_started([:inets, :ssl])
            # UI-144: The reply recs-db gives when the service cannot be reached or fails
            # IO-182 §3: Exit statuses and streams of recs-db
            # docs/knowledge-base/otps-ssl-writes-a-tls-alert-to-standard-output-as-a-notice-unless-its-log-level-is-none.org: OTP's ssl writes a TLS alert to standard output as a notice, unless its log_level is none
            :ok = :logger.set_application_level(:ssl, :none)
       -    url = String.to_charlist(String.trim_trailing(service, "/") <> path)
       +    url = String.to_charlist(service <> path)
            opts = [timeout: 120_000, connect_timeout: 5_000]
        
            request =
       diff --git a/recs_db/lib/recs_db/main.ex b/recs_db/lib/recs_db/main.ex
       index e540574..1e2130a 100644
       --- a/recs_db/lib/recs_db/main.ex
       +++ b/recs_db/lib/recs_db/main.ex
       @@ -71,9 +71,9 @@ defmodule RecsDb.Main do
          end
        
          # BR-259 §1, §4: A committed file names another place for a system's service
       -  # BR-260 §1, §2: --service names the service's place for one call of recs-db
       +  # BR-266 §1, §2, §3: --service names the service's place for one call of recs-db
          defp place(nil), do: Process.get(:place) || tap(RecsDb.Place.place(folder()), &Process.put(:place, &1))
       -  defp place(service), do: {:ok, service}
       +  defp place(service), do: RecsDb.Place.named(service)
        
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
          defp folder, do: as_given(File.cwd!())
       diff --git a/recs_db/lib/recs_db/place.ex b/recs_db/lib/recs_db/place.ex
       index b9efe05..7f3fee0 100644
       --- a/recs_db/lib/recs_db/place.ex
       +++ b/recs_db/lib/recs_db/place.ex
       @@ -22,6 +22,11 @@ defmodule RecsDb.Place do
            end
          end
        
       +  # BR-266 §3: --service names the service's place for one call of recs-db
       +  # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
       +  def named(""), do: {:error, "--service does not name a place: it is empty"}
       +  def named(place), do: if(place?(place), do: {:ok, place}, else: {:error, "--service does not name a place: " <> place})
       +
          defp worktree(folder) do
            cond do
              File.exists?(Path.join(folder, ".git")) -> folder

   `(cd recs_db && own_network mix test)` gives 412 tests, 0 failures, with no warning.
4. See the row of a service that redirects to what is no address, which passed at once, fail without the clause it rests on, for `BR-242 §3: Code is written only after a failing test of it`; in a clone, never here:

       git clone -q . $P/w && git diff | git -C $P/w apply && sed -i '/defp why(:invalid_uri)/d' $P/w/recs_db/lib/recs_db/cli.ex
       (cd $P/w/recs_db && own_network mix test test/recs_db/main_test.exs)

   It gives 39 tests, 1 failure, "a service that cannot be reached for a cause of any kind…", whose message begins "proposals on a server redirecting to what is no address".
5. Nothing has changed since the run of step 3, for `BR-241: Work is reported done only on checks run after its last change`: `git diff --stat` names the seven files of steps 1 and 3 alone. Where anything has, run it again.
6. `git status --short` names the seven files of steps 1 and 3, and nothing else but service/deps, where it is not ignored. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: --service is held to the form of a place, and refused out of it (BR-266, UI-146)
