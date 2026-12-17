defmodule RecsDb.MainTest do
  use ExUnit.Case, async: true

  @record %{
    "record" => %{"id" => "UL-20261015-jvrn", "kind" => "UL", "title" => "Term", "text" => String.duplicate("A word.\n", 50_000)},
    "status" => "Accepted",
    "history" => [],
    "sections" => [],
    "cites" => [],
    "supersedes" => []
  }

  setup_all do
    dir = RecsDb.TestTmp.dir()
    for name <- ["lib", "mix.exs", ".tool-versions"], do: File.cp_r!(name, Path.join(dir, name))
    {_, 0} = System.cmd("mix", ["escript.build"], cd: dir, stderr_to_stdout: true)
    %{recs_db: Path.join(dir, "recs-db")}
  end

  defp serve(body, status \\ "200 OK"),
    do: serve_bytes("HTTP/1.1 #{status}\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\nconnection: close\r\n\r\n" <> body)

  defp serve_bytes(bytes) do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(listen)
    me = self()

    spawn_link(fn ->
      {:ok, socket} = :gen_tcp.accept(listen)
      {:ok, request} = :gen_tcp.recv(socket, 0)

      send(me, {:request, port})
      send(me, {:asked, port, request |> String.split(" ") |> Enum.at(1)})
      :gen_tcp.send(socket, bytes)
      :gen_tcp.close(socket)
    end)

    port
  end

  defp run(shell, args \\ ["show", "UL-20261015-jvrn"], port \\ nil, dir \\ RecsDb.TestTmp.dir(), locale \\ [], recs_db \\ nil) do
    {argv, env} =
      case port || serve(JSON.encode!(@record)) do
        {:recs_service, service} -> {args, "RECS_SERVICE='#{service}' "}
        :default -> {args, "env -u RECS_SERVICE "}
        port when is_integer(port) -> {["--service", "http://127.0.0.1:#{port}" | args], ""}
        service -> {["--service", service | args], ""}
      end

    errors = Path.join(dir, "stderr")
    status = Path.join(dir, "status")
    elixir = ~s[#{env}#{command(recs_db, argv)} 2>"#{errors}"; echo $? >"#{status}"]

    System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", elixir)], env: locale)

    {File.read!(errors), File.read!(status)}
  end

  defp command(nil, argv) do
    main = "RecsDb.Main.main([#{Enum.map_join(argv, ", ", &~s("#{&1}"))}])"
    ~s[elixir -pa "#{Mix.Project.compile_path()}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e '#{main}']
  end

  defp command(recs_db, argv), do: Enum.map_join([recs_db | argv], " ", &"'#{&1}'")

  test "an output closed early ends recs-db quietly, the read having succeeded" do
    assert run("(ELIXIR) | head -c1 >/dev/null") == {"", "0\n"}
  end

  test "an output that cannot take the write ends recs-db with an error" do
    {errors, status} = run("(ELIXIR) >/dev/full")

    assert errors =~ "no space left on device"
    assert status != "0\n"
  end

  defp run_reading_alone(args, port) do
    installs = [Path.join(:code.root_dir(), "bin"), Path.expand("../../bin", Application.app_dir(:elixir))]

    for command <- ["elixir", "erl", "escript"],
        do: assert(Enum.any?(installs, &File.regular?(Path.join(&1, command))), "#{command} is in the install's own folder")

    path = Enum.join(installs ++ [System.get_env("PATH")], ":")
    file = RecsDb.TestTmp.path("stdout")
    File.write!(file, "kept\n")
    run(~s[(ELIXIR) 1<"#{file}"], args, port, RecsDb.TestTmp.dir(), [{"PATH", path}])
    assert_received {:request, ^port}, "the test's server received recs-db's request"
    File.read!(file)
  end

  test "an answer of status 0, its standard output open for reading alone, leaves that file as it was" do
    held = run_reading_alone(["show", "UL-20261015-jvrn"], serve(JSON.encode!(@record)))

    # IO-182 §0: Exit statuses and streams of recs-db
    assert held == "kept\n", "the file standard output is open on for reading alone holds what it held"
  end

  test "an answer of status 1, its standard output open for reading alone, leaves that file as it was" do
    held = run_reading_alone(["show", "EX-99"], serve(JSON.encode!(%{"error" => "no record EX-99"}), "404 Not Found"))

    # IO-182 §1: Exit statuses and streams of recs-db
    assert held == "kept\n", "the file standard output is open on for reading alone holds what it held"
  end

  defp shown do
    {0, shown} = RecsDb.CLI.run(["show", "UL-20261015-jvrn"], fn :get, _, _ -> {:ok, 200, JSON.encode!(@record)} end)
    shown
  end

  test "an answer of status 0 is added after what a file opened for appending holds" do
    file = RecsDb.TestTmp.path("stdout")
    File.write!(file, "kept\n")
    ended = run(~s[(ELIXIR) >>"#{file}"])

    # IO-182 §0: Exit statuses and streams of recs-db
    assert {ended, File.read!(file) == "kept\n" <> shown()} == {{"", "0\n"}, true},
           "show ends 0, the file holding what it held, then the whole answer, and nothing on standard error"
  end

  test "an answer of status 0 longer than a pipe holds is written whole to one that does not block, whose reader starts late" do
    file = RecsDb.TestTmp.path("stdout")
    flags = RecsDb.TestTmp.path("flags")
    unblocked = ~s[dd oflag=nonblock count=0 status=none </dev/null; cat /proc/self/fdinfo/3 3>&1 >"#{flags}"]
    ended = run(~s[(#{unblocked}; ELIXIR) | (sleep 2; cat >"#{file}")])

    assert [_, octal] = Regex.run(~r/^flags:\s*([0-7]+)$/m, File.read!(flags))
    assert Bitwise.band(String.to_integer(octal, 8), 0o4000) != 0, "the pipe does not block"
    # IO-182 §0: Exit statuses and streams of recs-db
    assert {ended, File.read!(file) == shown()} == {{"", "0\n"}, true},
           "show ends 0, the whole answer in the pipe and nothing on standard error"
  end

  describe "the stream of an answer" do
    test "an answer of status 1 is written to standard output" do
      port = serve(JSON.encode!(%{"error" => "no record EX-99"}), "404 Not Found")
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["show", "EX-99"], port)

      # IO-182 §1: Exit statuses and streams of recs-db
      assert {status, File.read!(out) != "", errors} == {"1\n", true, ""}, "a record not held ends 1, its answer on standard output and nothing on standard error"
    end

    test "show with no identifier ends 2, its sentence then the list on standard error alone" do
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["show"], 1)

      # UI-126: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      assert {status, File.read!(out), errors} == {"2\n", "", "show was given the wrong arguments.\n" <> RecsDb.CLI.usage()},
             "show with no identifier ends 2, 'show was given the wrong arguments.' then the list on standard error and nothing on standard output"
    end

    test "an answer of status 0, propose --dry-run, is written to standard output alone" do
      port = serve(JSON.encode!(%{"version" => "V", "dry_run" => true}))
      path = RecsDb.TestTmp.path("lend-a-book")
      File.cp!("test/fixtures/lend-a-book", path)
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["propose", path, "--dry-run"], port)

      # UI-124: The reply recs-db gives to a dry run nothing refuses
      # IO-182 §0: Exit statuses and streams of recs-db
      assert {status, File.read!(out), errors} == {"0\n", "The change would be applied; nothing was written.\n", ""},
             "propose --dry-run ends 0, the one line that the change would be applied on standard output and nothing on standard error"
    end

    test "a file refused for its form ends 1, the one line pointing at the refused line on standard output alone" do
      path = RecsDb.TestTmp.path("lend-a-book")
      File.write!(path, String.replace(File.read!("test/fixtures/lend-a-book"), ":KIND: UC", ":KIND: F"))
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["propose", path], 1)

      # UC-225 §1a1: Send a proposal
      # UI-125: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      # BR-229: A file or object not wholly in its form is refused whole
      assert {status, File.read!(out), errors} == {"1\n", "#{path}:6: a record of KIND F is no longer drafted\n", ""},
             "propose of a file out of its form ends 1, the one line pointing at the KIND line on standard output and nothing on standard error"
    end

    test "a file refused for an edge out of its form ends 1, the one line pointing at the edge's line on standard output alone" do
      path = RecsDb.TestTmp.path("lend-a-book")
      text = String.replace(File.read!("test/fixtures/lend-a-book"), "1. The librarian lends a book.", "1. The librarian lends a book, as [[EX-3 §2: Renew a loan]] says.")
      File.write!(path, text)
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["propose", path], 1)

      # UC-225 §1a1: Send a proposal
      # UI-125: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      # BR-229: A file or object not wholly in its form is refused whole
      assert {status, File.read!(out), errors} == {"1\n", "#{path}:16: [[EX-3 §2: Renew a loan]] is no edge recs-db reads\n", ""},
             "propose of a file holding an edge out of its form ends 1, the one line pointing at the edge's line on standard output and nothing on standard error"
    end

    test "a dry run the service refuses, answered 409, ends 1, the reply given to the same refusal sent without --dry-run on standard output alone" do
      refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
      port = serve(JSON.encode!(refused), "409 Conflict")
      path = RecsDb.TestTmp.path("lend-a-book")
      File.cp!("test/fixtures/lend-a-book", path)
      # UC-225 §2a1, §var 2: Send a proposal
      # BR-210: A proposal retires only a standing record
      # IO-182 §1: Exit statuses and streams of recs-db
      assert {1, reply} = RecsDb.CLI.run(["propose", path], fn :post, "/changes", _ -> {:ok, 409, JSON.encode!(refused)} end),
             "propose sent without --dry-run and answered 409 ends 1"
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["propose", path, "--dry-run"], port)

      # UC-225 §2a1, §var 2: Send a proposal
      # BR-210: A proposal retires only a standing record
      # IO-182 §1: Exit statuses and streams of recs-db
      assert {status, File.read!(out), errors} == {"1\n", reply, ""},
             "propose --dry-run answered 409 ends 1, the reply given to the same refusal sent without --dry-run on standard output and nothing on standard error"
    end

    defp ended(args, service, dir \\ RecsDb.TestTmp.dir(), locale \\ [], recs_db \\ nil) do
      out = Path.join(dir, "stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], args, service, dir, locale, recs_db)
      {status, File.read!(out), errors}
    end

    defp given(fixture) do
      path = RecsDb.TestTmp.path(fixture)
      File.cp!("test/fixtures/#{fixture}", path)
      path
    end

    test "a call made wrongly that names letters outside ASCII ends 2, its sentence in UTF-8 on standard error alone" do
      for {args, said} <- [
            {["é"], "é is no command recs-db reads.\n" <> RecsDb.CLI.usage()},
            {["propose", "é.org"], "cannot read é.org: no such file or directory\n"}
          ] do
        # UI-126: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert ended(args, 1) == {"2\n", "", said},
               "#{Enum.join(args, " ")} ends 2, #{inspect(said)} on standard error and nothing on standard output"
      end
    end

    test "propose of a file recs-db cannot write into ends 0, its two lines on standard output alone" do
      path = given("lend-a-book")
      dir = Path.dirname(path)
      on_exit(fn -> File.chmod!(dir, 0o755) end)
      File.chmod!(dir, 0o555)
      named = "TRF-7: Print a loan slip when a book is lent"
      made = %{"version" => "V", "proposal" => "TRF-7", "title" => "Print a loan slip when a book is lent", "ids" => %{"?lend" => "UC-40", "?slip" => "UI-41"}}

      # UI-123: The reply recs-db gives when a proposal is made
      # IO-182 §0: Exit statuses and streams of recs-db
      assert ended(["propose", path], serve(JSON.encode!(made))) == {"0\n", "#{named} proposed at V\n#{named} was proposed, and #{path} was left as it was\n", ""},
             "propose of a file recs-db cannot write into ends 0, the line naming TRF-7 and its version then the line naming the file left as it was on standard output and nothing on standard error"
    end

    test "a service nothing answers for ends 3, its address as given and why on standard error alone, the file as it was" do
      path = given("lend-a-book")

      for service <- ["http://127.0.0.1:1", "http://127.0.0.1:1/"], cmd <- [["proposals"], ["propose", path]], flags <- [[], ["--json"]] do
        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # UC-225 §2c1: Send a proposal
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ cmd, service) == {"3\n", "", "cannot reach the service at #{service}: connection refused\n"},
               "#{Enum.join(flags ++ cmd, " ")} ends 3, the one line 'cannot reach the service at #{service}: connection refused' on standard error and nothing on standard output"
      end

      # UC-225 §2c1: Send a proposal
      assert File.read!(path) == File.read!("test/fixtures/lend-a-book"), "the proposal file is as it was"
    end

    test "a service that cannot be reached for a cause of any kind ends 3, the line giving the system's words for it on standard error alone" do
      for {serving, service, why} <- [
            {"a server closing the connection with nothing sent", fn -> "http://127.0.0.1:#{serve_bytes("")}" end, "connection reset by peer"},
            {"a server closing the connection in the middle of its body", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 200 OK\r\ncontent-length: 10\r\n\r\n[]")}" end, "connection reset by peer"},
            {"a server closing a TLS connection with nothing sent", fn -> "https://127.0.0.1:#{serve_bytes("")}" end, "connection reset by peer"},
            {"a server sending what is not HTTP and closing the connection", fn -> "http://127.0.0.1:#{serve_bytes("hello")}" end, "connection reset by peer"},
            {"an address of no scheme", fn -> "foo" end, "invalid argument"},
            {"an address of a host and a port alone", fn -> "127.0.0.1:1" end, "invalid argument"},
            {"an address of another scheme", fn -> "ftp://x" end, "invalid argument"},
            {"an address whose % opens no two hexadecimal digits", fn -> "http://%zz" end, "invalid argument"},
            {"a server answering with a status that is no number", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 abc OK\r\n\r\n")}" end, "protocol error"},
            {"a server answering a TLS connection with no TLS", fn -> "https://127.0.0.1:#{serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")}" end, "protocol error"}
          ],
          flags <- [[], ["--json"]] do
        service = service.()

        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: #{why}\n"},
               "#{Enum.join(flags ++ ["proposals"], " ")} on #{serving} ends 3, the one line 'cannot reach the service at #{service}: #{why}' on standard error and nothing on standard output"
      end
    end

    test "an address whose port is over 65535 ends 3 at once, the address as given and why on standard error alone" do
      service = "http://127.0.0.1:65536"
      dir = RecsDb.TestTmp.dir()
      run = Task.async(fn -> ended(["proposals"], service, dir) end)

      # UI-122: The reply recs-db gives when the service cannot be reached or fails
      # IO-182 §3: Exit statuses and streams of recs-db
      assert (Task.yield(run, 30_000) || Task.shutdown(run, :brutal_kill)) == {:ok, {"3\n", "", "cannot reach the service at #{service}: invalid argument\n"}},
             "proposals on #{service} ends 3 before the two minutes a request is given run out, the one line 'cannot reach the service at #{service}: invalid argument' on standard error and nothing on standard output"
    end

    test "a service redirecting to an https address that answers with no TLS ends 3, the address as given and why on standard error alone" do
      for flags <- [[], ["--json"]] do
        unsecured = serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")
        service = "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: https://127.0.0.1:#{unsecured}/proposals\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}"

        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: protocol error\n"},
               "#{Enum.join(flags ++ ["proposals"], " ")} on a server redirecting to an https address ends 3, the one line 'cannot reach the service at #{service}: protocol error' on standard error and nothing on standard output"
      end
    end

    defp each_ended(calls, locale \\ [], recs_db \\ nil) do
      calls
      |> Enum.map(fn {args, service} -> {args, service, RecsDb.TestTmp.dir()} end)
      |> Task.async_stream(fn {args, service, dir} -> ended(args, service, dir, locale, recs_db) end, max_concurrency: 8, timeout: 60_000)
      |> Enum.map(fn {:ok, ended} -> ended end)
    end

    defp assert_reaches(spellings) do
      proposals = [%{"id" => "TRF-7", "title" => "Define a quote", "source" => "EX-4", "source_title" => "Quote", "records" => 1, "retires" => 0}]

      calls =
        for spelling <- spellings, flags <- [[], ["--json"]], placed <- [&(&1 ++ &2), &(&2 ++ &1)] do
          [named, other, recs_service] = for _ <- 1..3, do: serve(JSON.encode!(proposals))
          argv = placed.(spelling.("http://127.0.0.1:#{named}", "http://127.0.0.1:#{other}"), flags ++ ["proposals"])
          line = if flags == [], do: "TRF-7: Define a quote, for EX-4: Quote (proposes 1, retires 0)\n", else: JSON.encode!(proposals) <> "\n"
          {argv, named, [other, recs_service], line}
        end

      ended = each_ended(for {argv, _, [_, recs_service], _} <- calls, do: {argv, {:recs_service, "http://127.0.0.1:#{recs_service}"}})

      for {{argv, named, others, line}, ended} <- Enum.zip(calls, ended) do
        said = Enum.join(argv, " ")

        # UI-93: The reply that lists the open proposals
        # IO-179: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert ended == {"0\n", line, ""}, "#{said} ends 0, the answer of the service at port #{named} on standard output and nothing on standard error"
        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        assert_received {:request, ^named}, "#{said} reaches the service at port #{named}"

        for other <- others do
          # UI-122: The reply recs-db gives when the service cannot be reached or fails
          refute_received {:request, ^other}, "#{said} sends nothing to the service at port #{other}"
        end
      end
    end

    test "--service=URL, before the command or after it, reaches the service at URL and no other, as --service URL does" do
      assert_reaches([fn url, _ -> ["--service", url] end, fn url, _ -> ["--service=#{url}"] end])
    end

    test "--service given more than once, in either spelling, reaches the service the first names and no other" do
      assert_reaches([
        fn first, second -> ["--service=#{first}", "--service", second] end,
        fn first, second -> ["--service", first, "--service=#{second}"] end,
        fn first, second -> ["--service=#{first}", "--service=#{second}"] end
      ])
    end

    test "--service=URL, before the command or after it, ends 3 where nothing answers at URL, or no URL is after the =, the address and why on standard error alone, sending nothing to the service RECS_SERVICE names" do
      calls =
        for {address, line} <- [
              {"http://127.0.0.1:1", "cannot reach the service at http://127.0.0.1:1: connection refused\n"},
              {"", "cannot reach the service at : invalid argument\n"}
            ],
            flags <- [[], ["--json"]],
            argv <- [["--service=#{address}" | flags] ++ ["proposals"], flags ++ ["proposals", "--service=#{address}"]] do
          {argv, serve("[]"), line}
        end

      for {{argv, recs_service, line}, ended} <- Enum.zip(calls, each_ended(for {argv, port, _} <- calls, do: {argv, {:recs_service, "http://127.0.0.1:#{port}"}})) do
        said = Enum.join(argv, " ")

        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", line},
               "#{said} ends 3, the one line #{inspect(line)} on standard error and nothing on standard output"
        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        refute_received {:request, ^recs_service}, "#{said} sends nothing to the service RECS_SERVICE names"
      end
    end

    defp assert_fails(cmds, answers, locale \\ [], warned \\ "") do
      calls =
        for {status, reason, body, said} <- answers, cmd <- cmds, flags <- [[], ["--json"]] do
          {flags ++ cmd, serve(body, "#{status} #{reason}"), "the service answered #{status}: #{said}\n"}
        end

      {under, following} =
        if locale == [], do: {"", ""}, else: {" under " <> Enum.map_join(locale, " ", fn {name, value} -> "#{name}=#{value}" end), " after Elixir's own warning"}

      for {{args, _, line}, ended} <- Enum.zip(calls, each_ended(for({args, service, _} <- calls, do: {args, service}), locale)) do
        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", warned <> line},
               "#{Enum.join(args, " ")}#{under} ends 3, the one line #{inspect(line)} on standard error#{following} and nothing on standard output"
      end
    end

    test "a service that fails ends 3, its status and its answer as it sent it on standard error alone, the file as it was" do
      sent = given("lend-a-book")
      looked_up = given("define-a-quote")

      assert_fails(
        [["show", "EX-5"], ["proposals"], ["search", "loan"], ["check", "citations"], ["propose", sent], ["propose", looked_up]],
        [
          {500, "Internal Server Error", ~s({"rule" : "é",  "error":"timeout"}\n), ~s({"rule" : "é",  "error":"timeout"})},
          {503, "Service Unavailable", "the library is closed\r\n\r\n", "the library is closed"}
        ]
      )

      # UC-225 §2c1: Send a proposal
      assert {File.read!(sent), File.read!(looked_up)} == {File.read!("test/fixtures/lend-a-book"), File.read!("test/fixtures/define-a-quote")},
             "the proposal files are as they were"
    end

    test "a service that fails with an answer holding bytes that are not UTF-8 ends 3, its status and its answer byte for byte on standard error alone" do
      assert_fails([["proposals"]], [{503, "Service Unavailable", "ferm" <> <<0xE9>> <> " é\n", "ferm" <> <<0xE9>> <> " é"}])
    end

    test "a projection of a category answered 404 with bytes that are not UTF-8 ends 3, the status and the answer byte for byte on standard error alone" do
      # DD-54: Category
      assert_fails([["projection", "UC"]], [{404, "Not Found", "rien " <> <<0xE0>> <> " prêter\n", "rien " <> <<0xE0>> <> " prêter"}])
    end

    test "a service that fails with an answer of UTF-8 letters outside ASCII ends 3, its status and its answer byte for byte on standard error alone" do
      assert_fails([["proposals"]], [{503, "Service Unavailable", "la bibliothèque est fermée, 図書館\n", "la bibliothèque est fermée, 図書館"}])
    end

    @lc_all_c [{"LC_ALL", "C"}]

    defp warned do
      {warned, 0} = System.cmd("elixir", ["-e", ":ok"], env: @lc_all_c, stderr_to_stdout: true)
      warned
    end

    test "under LC_ALL=C a call made wrongly that names letters outside ASCII ends 2, naming them as given on standard error alone" do
      warned = warned()

      calls = [
        {["é"], "é is no command recs-db reads.\n" <> RecsDb.CLI.usage()},
        {["proposals", "--é"], "--é is no option recs-db reads.\n" <> RecsDb.CLI.usage()},
        {["propose", "é.org"], "cannot read é.org: no such file or directory\n"},
        {["projection", "É"], "É is a prefix that is no category's.\n"}
      ]

      for {{args, said}, ended} <- Enum.zip(calls, each_ended(for({args, _} <- calls, do: {args, 1}), @lc_all_c)) do
        # UI-126: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert ended == {"2\n", "", warned <> said},
               "#{Enum.join(args, " ")} under LC_ALL=C ends 2, #{inspect(said)} on standard error after Elixir's own warning, and nothing on standard output"
      end
    end

    test "under LC_ALL=C an address of letters outside ASCII, given by --service or RECS_SERVICE, ends 3, the address as given on standard error alone" do
      warned = warned()
      calls = for service <- ["é", {:recs_service, "é"}], flags <- [[], ["--json"]], do: {flags ++ ["proposals"], service}

      for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", warned <> "cannot reach the service at é: invalid argument\n"},
               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line 'cannot reach the service at é: invalid argument' on standard error after Elixir's own warning, and nothing on standard output"
      end
    end

    test "under LC_ALL=C an address holding a byte that is not UTF-8, given by --service or RECS_SERVICE, ends 3, the address as given on standard error alone" do
      warned = warned()
      address = "http://127.0.0.1:1/" <> <<0xE9>>
      calls = for service <- [address, {:recs_service, address}], flags <- [[], ["--json"]], do: {flags ++ ["proposals"], service}

      for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", warned <> "cannot reach the service at " <> address <> ": invalid argument\n"},
               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line saying it cannot reach the service at the address as given: invalid argument, on standard error after Elixir's own warning, and nothing on standard output"
      end
    end

    defp locales, do: [{[{"LC_ALL", "C.UTF-8"}], ""}, {@lc_all_c, warned()}]

    defp not_utf8, do: [<<0xE9>>, "a" <> <<0xE9>> <> "b", "é" <> <<0xFF>> <> "é" <> <<0xC3>>]

    test "recs-db as built, given an argument holding a byte that is not UTF-8, ends 2 naming it as given or saying the command does not take it, on standard error alone, in a locale of UTF-8 or not", %{recs_db: recs_db} do
      calls =
        for given <- ["é" | not_utf8()], flags <- [[], ["--json"]] do
          [
            {flags ++ [given], "#{given} is no command recs-db reads.\n" <> RecsDb.CLI.usage()},
            {flags ++ ["proposals", "--#{given}"], "--#{given} is no option recs-db reads.\n" <> RecsDb.CLI.usage()},
            {flags ++ ["projection", given], "#{given} is a prefix that is no category's.\n"},
            {flags ++ ["propose", given <> ".org"], "cannot read #{given}.org: no such file or directory\n"}
          ]
        end ++
          for given <- not_utf8(),
              {cmd, args} <- [{"read", [given]}, {"accept", [given]}, {"abandon", [given]}, {"retire", [given, "--reason", "Gone.", "--title", "Gone"]}, {"retire", ["EX-4", "--reason", given, "--title", "Gone"]}] do
            [{[cmd | args], "#{cmd} was given the wrong arguments.\n" <> RecsDb.CLI.usage()}]
          end

      calls = List.flatten(calls)

      for {locale, warned} <- locales(), {{args, said}, ended} <- Enum.zip(calls, each_ended(for({args, _} <- calls, do: {args, 1}), locale, recs_db)) do
        # UI-126: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert ended == {"2\n", "", warned <> said}, "#{inspect(args)} under #{inspect(locale)} ends 2, #{inspect(said)} on standard error and nothing on standard output"
      end
    end

    test "recs-db as built sends an identifier and a search holding a byte that is not UTF-8 to the service as they were given, in a locale of UTF-8 or not", %{recs_db: recs_db} do
      for {locale, warned} <- locales() do
        calls =
          for given <- ["é" | not_utf8()],
              asked = URI.encode(given, &URI.char_unreserved?/1),
              call <- [
                {["show", given], serve(JSON.encode!(%{"error" => "no record #{asked}"}), "404 Not Found"), "/records/#{asked}", {"1\n", "no record #{asked}\n", warned}},
                {["search", "a" <> given], serve("[]"), "/search?q=a#{asked}", {"0\n", "No standing record holds a#{given}.\n", warned}}
              ],
              do: call

        for {{args, port, asked, reply}, ended} <- Enum.zip(calls, each_ended(for({args, port, _, _} <- calls, do: {args, port}), locale, recs_db)) do
          # UI-119: The reply that shows a record
          # UI-118: The reply that lists the records a search finds
          # IO-182 §0, §1: Exit statuses and streams of recs-db
          assert ended == reply, "#{inspect(args)} under #{inspect(locale)} ends with #{inspect(reply)}"
          # UI-119: The reply that shows a record
          # BR-248: A search finds each record holding any one of its words, whole
          assert_received {:asked, ^port, ^asked}, "#{inspect(args)} under #{inspect(locale)} asks the service for #{asked}"
        end
      end
    end

    test "recs-db as built, given an address of any bytes by --service or RECS_SERVICE, ends 3, the address as given on standard error alone, in a locale of UTF-8 or not", %{recs_db: recs_db} do
      for {locale, warned} <- locales(), flags <- [[], ["--json"]], path <- ["é" | not_utf8()], address <- ["http://127.0.0.1:1/" <> path], service <- [address, {:recs_service, address}] do
        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ ["proposals"], service, RecsDb.TestTmp.dir(), locale, recs_db) == {"3\n", "", warned <> "cannot reach the service at " <> address <> ": invalid argument\n"},
               "proposals on #{inspect(service)} under #{inspect(locale)} ends 3, the one line saying it cannot reach the service at the address as given: invalid argument, on standard error and nothing on standard output"
      end
    end

    test "recs-db as built reaches the service RECS_SERVICE names, takes an empty one as an empty address, and with none goes to http://127.0.0.1:4790, in a locale of UTF-8 or not", %{recs_db: recs_db} do
      for {locale, warned} <- locales() do
        port = serve("[]")

        # UI-93: The reply that lists the open proposals
        # IO-182 §0: Exit statuses and streams of recs-db
        assert ended(["proposals"], {:recs_service, "http://127.0.0.1:#{port}"}, RecsDb.TestTmp.dir(), locale, recs_db) == {"0\n", "No open proposals.\n", warned},
               "proposals under #{inspect(locale)} ends 0 with the answer of the service RECS_SERVICE names"

        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(["proposals"], {:recs_service, ""}, RecsDb.TestTmp.dir(), locale, recs_db) == {"3\n", "", warned <> "cannot reach the service at : invalid argument\n"},
               "proposals under #{inspect(locale)}, RECS_SERVICE empty, ends 3, the one line naming the empty address"

        unconnected = [{"ERL_ZFLAGS", "-kernel inet_default_connect_options [{ip,{192,0,2,1}}]"} | locale]
        {status, out, errors} = ended(["proposals"], :default, RecsDb.TestTmp.dir(), unconnected, recs_db)

        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert {status, out, String.starts_with?(errors, warned <> "cannot reach the service at http://127.0.0.1:4790: ")} == {"3\n", "", true},
               "proposals under #{inspect(locale)}, RECS_SERVICE unset and no connection made, ends 3, the one line naming http://127.0.0.1:4790"
      end
    end

    test "recs-db as built reads and writes the file at a path of any bytes, in a locale of UTF-8 or not", %{recs_db: recs_db} do
      made = %{"version" => "V", "proposal" => "TRF-7", "title" => "Print a loan slip when a book is lent", "ids" => %{"?lend" => "UC-40", "?slip" => "UI-41"}}
      reviewed = %{"id" => "TRF-7", "title" => "Print a loan slip", "source" => "UC-40", "status" => nil, "history" => [], "records" => [], "retires" => [], "moves" => []}

      for {locale, warned} <- locales(), name <- ["é" | not_utf8()] do
        path = given("lend-a-book")
        named = Path.join(Path.dirname(path), name)
        File.rename!(path, named)

        # UI-123: The reply recs-db gives when a proposal is made
        # IO-182 §0: Exit statuses and streams of recs-db
        assert ended(["propose", named], serve(JSON.encode!(made)), RecsDb.TestTmp.dir(), locale, recs_db) == {"0\n", "TRF-7: Print a loan slip when a book is lent proposed at V\n", warned},
               "propose #{inspect(name)} under #{inspect(locale)} ends 0, the line naming TRF-7 and its version on standard output"
        # BR-221 §2: recs-db writes the identifiers the service drew into the file
        assert File.read!(named) =~ "TRF-7", "propose #{inspect(name)} under #{inspect(locale)} writes the identifiers into the file of that name"

        File.rm!(named)
        # IO-182 §0: Exit statuses and streams of recs-db
        assert ended(["proposal", "TRF-7", "--file", named], serve(JSON.encode!(reviewed)), RecsDb.TestTmp.dir(), locale, recs_db) == {"0\n", named <> "\n", warned},
               "proposal TRF-7 --file #{inspect(name)} under #{inspect(locale)} ends 0, the path as given on standard output"
        {:ok, names} = :file.list_dir_all(Path.dirname(named))
        # BR-218: recs-db writes a review file whole, at the path asked for
        assert {File.regular?(named), length(names)} == {true, 1},
               "proposal TRF-7 --file #{inspect(name)} under #{inspect(locale)} writes the file of that name and no other"
      end
    end

    test "recs-db as built, its output taking no write, ends with status 1 and the system's words for why, in a locale of UTF-8 or not", %{recs_db: recs_db} do
      for {locale, _} <- locales() do
        {errors, status} = run("(ELIXIR) >/dev/full", ["show", "UL-20261015-jvrn"], nil, RecsDb.TestTmp.dir(), locale, recs_db)
        assert status == "1\n", "show under #{inspect(locale)} ends 1 where its output takes no write"
        assert errors =~ ~s[** (File.Error) could not write "/dev/stdout": no space left on device], "show under #{inspect(locale)} says why its output takes no write"
      end
    end

    test "under LC_ALL=C a service that fails ends 3, its status and its answer byte for byte on standard error alone" do
      assert_fails(
        [["proposals"]],
        [
          {503, "Service Unavailable", "ferm" <> <<0xE9>> <> " é\n", "ferm" <> <<0xE9>> <> " é"},
          {503, "Service Unavailable", "la bibliothèque est fermée, 図書館\n", "la bibliothèque est fermée, 図書館"}
        ],
        @lc_all_c,
        warned()
      )
    end

    test "a projection of a category the service answers 404 for ends 3, the status and the answer as the service sent it on standard error alone" do
      # DD-54: Category
      assert_fails(
        [["projection", "UC"], ["projection", "UC", "--proposed"]],
        [
          {404, "Not Found", ~s({"rule" : "é",  "error":"not found"}\n), ~s({"rule" : "é",  "error":"not found"})},
          {404, "Not Found", "nothing here\r\n\r\n", "nothing here"}
        ]
      )
    end
  end
end
