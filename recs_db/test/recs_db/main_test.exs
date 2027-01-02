defmodule RecsDb.MainTest do
  use ExUnit.Case, async: true

  import RecsDb.TestMatch

  @record %{
    "record" => %{"id" => "UL-20261015-jvrn", "kind" => "UL", "title" => "Term", "text" => String.duplicate("A word.\n", 50_000)},
    "status" => "Accepted",
    "history" => [],
    "sections" => [],
    "cites" => [],
    "supersedes" => []
  }

  defp serve(body, status \\ "200 OK"), do: serve_bytes(answer(body, status))

  defp answer(body, status \\ "200 OK"),
    do: "HTTP/1.1 #{status}\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\nconnection: close\r\n\r\n" <> body

  defp serve_bytes(answers) do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(listen)
    me = self()

    spawn_link(fn ->
      for answer <- List.wrap(answers) do
        {:ok, socket} = :gen_tcp.accept(listen)
        {:ok, _} = :gen_tcp.recv(socket, 0)

        send(me, {:request, port})
        :gen_tcp.send(socket, if(is_function(answer), do: answer.(), else: answer))
        :gen_tcp.close(socket)
      end
    end)

    port
  end

  @nowhere "http://127.0.0.1:1"
  @refused 99

  # BR-258: Every system's service is at one usual place by default
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  @guard """
  folders = [File.cwd!(), :unicode.characters_to_binary(File.cwd!(), :utf8, :file.native_name_encoding())]

  named =
    Enum.flat_map(Enum.zip(argv, Enum.drop(argv, 1) ++ [""]), fn
      {"--service", url} -> [url]
      {"--service=" <> url, _} -> [url]
      _ -> []
    end)

  found = for folder <- folders, {:ok, place} <- [RecsDb.Place.place(folder)], do: place
  if Enum.any?(found ++ named, &(URI.parse(&1).port == 4790)), do: System.halt(#{@refused})
  """

  defp run(shell, args \\ ["show", "UL-20261015-jvrn"], port \\ nil, dir \\ RecsDb.TestTmp.dir(), env \\ []) do
    {argv, place} =
      case port || serve(JSON.encode!(@record)) do
        {:place, place} -> {args, place}
        port when is_integer(port) -> {["--service", "http://127.0.0.1:#{port}" | args], @nowhere}
        service -> {["--service", service | args], @nowhere}
      end

    # BR-258: Every system's service is at one usual place by default
    # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
    outer = Path.dirname(dir)
    around = if String.starts_with?(Path.basename(outer), "recs-db-test-"), do: [{outer, "http://127.0.0.1:2"}], else: []

    for {worktree, place} <- [{dir, place} | around] do
      for folder <- [".git", "docs"], do: File.mkdir_p!(Path.join(worktree, folder))
      File.write!(Path.join(worktree, "docs/records-service.place"), place)
    end

    errors = Path.join(dir, "stderr")
    status = Path.join(dir, "status")
    command = if binary = RecsDb.TestBinary.path(), do: binary(binary, argv, dir), else: elixir(argv)

    System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", ~s[#{command} 2>"#{errors}"; echo $? >"#{status}"])], cd: dir, env: env)

    ended = File.read!(status)

    if ended == "#{@refused}\n",
      do: flunk("recs-db was not run, as a place it is given, or finds from its folder, has port 4790, where the system's own service is: #{inspect(argv)}, its file given #{inspect(place)}")

    {File.read!(errors), ended}
  end

  defp elixir(argv) do
    given = "[#{Enum.map_join(argv, ", ", &~s("#{&1}"))}]"
    ~s[elixir -pa "#{Mix.Project.compile_path()}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e 'argv = #{given}; #{@guard}' -e 'RecsDb.Main.main(#{given})']
  end

  # ADR-230 §Decision: Build each binary with mix release, started by a program of our own
  defp binary(binary, argv, dir) do
    # BR-258: Every system's service is at one usual place by default
    refute Enum.any?([inspect(RecsDb.Place.place(dir)) | argv], &String.contains?(&1, ":4790")), "no place the binary is given, or finds, is the usual one"
    Enum.map_join(["env", "PATH=" <> RecsDb.TestBinary.tools(), "HOME=" <> RecsDb.TestBinary.home(), binary | argv], " ", &"'#{&1}'")
  end

  # IO-182 §0: Exit statuses and streams of recs-db
  # docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org: A raw file on /dev/stdout gives the cause of a failed write, which IO.write hides behind :terminated
  test "an output closed early ends recs-db quietly, the read having succeeded" do
    assert run("(ELIXIR) | head -c1 >/dev/null") == {"", "0\n"}
  end

  # docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org: A raw file on /dev/stdout gives the cause of a failed write, which IO.write hides behind :terminated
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

  test "an answer written into a file its standard output shares with other commands comes after what those before wrote, and before what those after write" do
    file = RecsDb.TestTmp.path("stdout")

    for redirect <- [~s(>"#{file}"), ~s(1<>"#{file}")] do
      File.write!(file, "")
      ended = run(~s[(echo before; ELIXIR; echo after) #{redirect}])

      # IO-182 §0: Exit statuses and streams of recs-db
      assert {ended, File.read!(file) == "before\n" <> shown() <> "after\n"} == {{"", "0\n"}, true},
             "show under #{redirect} ends 0, its whole answer in the file between the two lines, and nothing on standard error"
    end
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

  test "an answer of status 0 reaches a socket byte for byte where the locale is not UTF-8" do
    record = put_in(@record, ["record", "text"], String.duplicate("A loan – as §2 gives.\n", 20_000))
    {0, expected} = RecsDb.CLI.run(["show", "UL-20261015-jvrn"], fn :get, _, _ -> {:ok, 200, JSON.encode!(record)} end)

    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
    {:ok, port} = :inet.port(listen)

    arrived =
      Task.async(fn ->
        {:ok, socket} = :gen_tcp.accept(listen)
        Stream.repeatedly(fn -> :gen_tcp.recv(socket, 0) end) |> Enum.take_while(&match?({:ok, _}, &1)) |> Enum.map_join(&elem(&1, 1))
      end)

    shell = "cat >command <<'END'\nELIXIR\nEND\nbash -c 'exec bash command >/dev/tcp/127.0.0.1/#{port}'"
    {_, status} = run(shell, ["show", "UL-20261015-jvrn"], serve(JSON.encode!(record)), RecsDb.TestTmp.dir(), [{"LC_ALL", "C"}])
    arrived = Task.await(arrived, 30_000)

    # IO-182 §0: Exit statuses and streams of recs-db
    # UI-185: The reply that shows a record
    # docs/knowledge-base/linux-does-not-open-dev-stdout-anew-where-it-is-a-socket-or-another-users-and-erlangs-own-output-then-follows-the-locale.org: Linux does not open /dev/stdout anew where it is a socket, or another user's, and Erlang's own output then follows the locale
    assert {status, arrived == expected} == {"0\n", true},
           "show ends 0, the whole answer arriving at the socket byte for byte, and #{inspect(binary_part(arrived, 0, min(byte_size(arrived), 200)), binaries: :as_strings)} opens what arrived"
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

      # UI-183 §3: The reply recs-db gives when it is called wrongly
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

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      # BR-309: A file or object not wholly in its form is refused whole
      assert {status, File.read!(out), errors} == {"1\n", "#{path}:6: a record of KIND F is no longer drafted\n", ""},
             "propose of a file out of its form ends 1, the one line pointing at the KIND line on standard output and nothing on standard error"
    end

    test "a file refused for an edge out of its form ends 1, the one line pointing at the edge's line on standard output alone" do
      path = RecsDb.TestTmp.path("lend-a-book")
      text = String.replace(File.read!("test/fixtures/lend-a-book"), "1. The librarian lends a book.", "1. The librarian lends a book, as [[EX-3 §2: Renew a loan]] says.")
      File.write!(path, text)
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["propose", path], 1)

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      # BR-309: A file or object not wholly in its form is refused whole
      assert {status, File.read!(out), errors} == {"1\n", "#{path}:18: [[EX-3 §2: Renew a loan]] is no edge recs-db reads\n", ""},
             "propose of a file holding an edge out of its form ends 1, the one line pointing at the edge's line on standard output and nothing on standard error"
    end

    test "a dry run the service refuses, answered 409, ends 1, the reply given to the same refusal sent without --dry-run on standard output alone" do
      refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"retired" => "EX-4"}]}]}
      port = serve_bytes([answer(JSON.encode!(refused), "409 Conflict"), answer(~s({"error":"no record EX-4"}), "404 Not Found")])
      path = RecsDb.TestTmp.path("lend-a-book")
      File.cp!("test/fixtures/lend-a-book", path)
      # UC-314 §2a1, §var 2: Send a proposal
      # BR-210: A proposal retires only a standing record
      # IO-182 §1: Exit statuses and streams of recs-db
      assert_match {1, reply} = RecsDb.CLI.run(["propose", path], fn _, _, _ -> {:ok, 409, JSON.encode!(refused)} end),
             "propose sent without --dry-run and answered 409 ends 1"
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["propose", path, "--dry-run"], port)

      # UC-314 §2a1, §var 2: Send a proposal
      # BR-210: A proposal retires only a standing record
      # IO-182 §1: Exit statuses and streams of recs-db
      assert {status, File.read!(out), errors} == {"1\n", reply, ""},
             "propose --dry-run answered 409 ends 1, the reply given to the same refusal sent without --dry-run on standard output and nothing on standard error"
    end

    defp ended(args, service, dir \\ RecsDb.TestTmp.dir(), env \\ [], before \\ "") do
      out = Path.join(dir, "stdout")
      {errors, status} = run(~s[#{before}(ELIXIR) >"#{out}"], args, service, dir, env)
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
        # UI-183 §2, §6: The reply recs-db gives when it is called wrongly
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

      # UI-123 §1: The reply recs-db gives when a proposal is made
      # IO-182 §0: Exit statuses and streams of recs-db
      assert ended(["propose", path], serve(JSON.encode!(made))) == {"0\n", "#{named} proposed at V\n#{named} was proposed, and #{path} was left as it was\n", ""},
             "propose of a file recs-db cannot write into ends 0, the line naming TRF-7 and its version then the line naming the file left as it was on standard output and nothing on standard error"
    end

    test "a service nothing answers for ends 3, its address as given and why on standard error alone, the file as it was" do
      path = given("lend-a-book")

      for service <- ["http://127.0.0.1:1", "http://localhost:1"],
          cmd <- [["proposals"], ["propose", path]],
          flags <- [[], ["--json"]] do
        # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
        # UC-314 §2c1: Send a proposal
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ cmd, service) == {"3\n", "", "cannot reach the service at #{service}: connection refused\n"},
               "#{Enum.join(flags ++ cmd, " ")} ends 3, the one line 'cannot reach the service at #{service}: connection refused' on standard error and nothing on standard output"
      end

      # UC-314 §2c1: Send a proposal
      assert File.read!(path) == File.read!("test/fixtures/lend-a-book"), "the proposal file is as it was"
    end

    test "a service that cannot be reached for a cause of any kind ends 3, the line giving its address as given and the system's words for it on standard error alone" do
      for {serving, service, why} <- [
            {"a server closing the connection with nothing sent", fn -> "http://127.0.0.1:#{serve_bytes("")}" end, "connection reset by peer"},
            {"a server closing the connection in the middle of its body", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 200 OK\r\ncontent-length: 10\r\n\r\n[]")}" end, "connection reset by peer"},
            {"a server sending what is not HTTP and closing the connection", fn -> "http://127.0.0.1:#{serve_bytes("hello")}" end, "connection reset by peer"},
            {"a server redirecting to an address nothing answers at", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: http://127.0.0.1:1/proposals\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}" end, "connection refused"},
            {"a server redirecting to what is no address", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: http://[::1\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}" end, "invalid argument"},
            {"a server answering with a status that is no number", fn -> "http://127.0.0.1:#{serve_bytes("HTTP/1.1 abc OK\r\n\r\n")}" end, "protocol error"}
          ],
          flags <- [[], ["--json"]] do
        service = service.()

        # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: #{why}\n"},
               "#{Enum.join(flags ++ ["proposals"], " ")} on #{serving} ends 3, the one line 'cannot reach the service at #{service}: #{why}' on standard error and nothing on standard output"
      end
    end

    @tag :erl_flags
    test "on a machine that holds no certificates of authorities, recs-db asks the service as it does anywhere else" do
      none = [{"ERL_FLAGS", "-public_key cacerts_path nowhere"}]

      # ADR-170 §Context: Write the records service in Elixir
      # UI-93: The reply that lists the open proposals
      # IO-182 §0: Exit statuses and streams of recs-db
      assert ended(["proposals"], serve_proposals(), RecsDb.TestTmp.dir(), none) == proposals_ended([]), "proposals ends 0, its answer on standard output alone"
    end

    test "a service redirecting to an https address that answers with no TLS ends 3, the address as given and why on standard error alone" do
      for flags <- [[], ["--json"]] do
        unsecured = serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")
        service = "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: https://127.0.0.1:#{unsecured}/proposals\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}"

        # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: protocol error\n"},
               "#{Enum.join(flags ++ ["proposals"], " ")} on a server redirecting to an https address ends 3, the one line 'cannot reach the service at #{service}: protocol error' on standard error and nothing on standard output"
      end
    end

    defp each_ended(calls, locale \\ []) do
      calls
      |> Enum.map(fn call -> if tuple_size(call) == 2, do: Tuple.insert_at(call, 2, RecsDb.TestTmp.dir()), else: call end)
      |> Task.async_stream(fn {args, service, dir} -> ended(args, service, dir, locale) end, max_concurrency: 8, timeout: 60_000)
      |> Enum.map(fn {:ok, ended} -> ended end)
    end

    @proposals [%{"id" => "TRF-7", "title" => "Define a quote", "source" => "EX-4", "source_title" => "Quote", "records" => 1, "retires" => 0}]

    defp proposals_ended(flags, warned \\ "") do
      {"0\n", if(flags == [], do: "TRF-7: Define a quote, for EX-4: Quote (proposes 1, retires 0)\n", else: JSON.encode!(@proposals) <> "\n"), warned}
    end

    defp serve_proposals, do: serve(JSON.encode!(@proposals))

    defp at(port), do: "http://127.0.0.1:#{port}"

    defp assert_reaches(spellings) do
      calls =
        for spelling <- spellings, flags <- [[], ["--json"]], placed <- [&(&1 ++ &2), &(&2 ++ &1)] do
          [named, other, in_file] = for _ <- 1..3, do: serve_proposals()
          {placed.(spelling.(at(named), at(other)), flags ++ ["proposals"]), named, [other, in_file], proposals_ended(flags)}
        end

      ended = each_ended(for {argv, _, [_, in_file], _} <- calls, do: {argv, {:place, at(in_file) <> "\n"}})

      for {{argv, named, others, expected}, ended} <- Enum.zip(calls, ended) do
        said = Enum.join(argv, " ")

        # UI-93: The reply that lists the open proposals
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert ended == expected, "#{said} ends 0, the answer of the service at port #{named} on standard output and nothing on standard error"
        # BR-266 §1: --service names the service's place for one call of recs-db
        assert_received {:request, ^named}, "#{said} reaches the service at port #{named}"

        for other <- others do
          # BR-266 §1: --service names the service's place for one call of recs-db
          refute_received {:request, ^other}, "#{said} sends nothing to the service at port #{other}"
        end
      end
    end

    # BR-266 §1: --service names the service's place for one call of recs-db
    # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
    test "--service=URL, before the command or after it, reaches the service at URL and no other, as --service URL does" do
      assert_reaches([fn url, _ -> ["--service", url] end, fn url, _ -> ["--service=#{url}"] end])
    end

    test "--service given more than once, in either spelling, reaches the service the last names and no other" do
      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
      assert_reaches([
        fn last, first -> ["--service=#{first}", "--service", last] end,
        fn last, first -> ["--service", first, "--service=#{last}"] end,
        fn last, first -> ["--service=#{first}", "--service=#{last}"] end
      ])
    end

    test "--service after a bare -- is an argument, and the service the file names is asked" do
      [after_dashes, in_file] = for _ <- 1..2, do: serve("[]")

      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
      # IO-182 §0: Exit statuses and streams of recs-db
      assert ended(["--json", "search", "--", "--service", at(after_dashes)], {:place, at(in_file) <> "\n"}) == {"0\n", "[]\n", ""},
             "the search is answered, on standard output alone"

      # BR-259 §1: A committed file names another place for a system's service
      assert_received {:request, ^in_file}, "the service the file names is asked"
      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
      refute_received {:request, ^after_dashes}, "nothing is sent to the place given after --"
    end

    test "--service=URL, before the command or after it, ends 3 where nothing answers at URL, the address and why on standard error alone, sending nothing to the service the file names" do
      calls =
        for flags <- [[], ["--json"]],
            argv <- [["--service=http://127.0.0.1:1" | flags] ++ ["proposals"], flags ++ ["proposals", "--service=http://127.0.0.1:1"]] do
          {argv, serve("[]")}
        end

      line = "cannot reach the service at http://127.0.0.1:1: connection refused\n"

      for {{argv, in_file}, ended} <- Enum.zip(calls, each_ended(for {argv, port} <- calls, do: {argv, {:place, at(port) <> "\n"}})) do
        said = Enum.join(argv, " ")

        # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", line},
               "#{said} ends 3, the one line #{inspect(line)} on standard error and nothing on standard output"
        # BR-266 §1: --service names the service's place for one call of recs-db
        refute_received {:request, ^in_file}, "#{said} sends nothing to the service the file names"
      end
    end

    test "--service given what is out of the form of a place ends 3, its value on standard error alone, nothing sent to a service, and the file for the place and the proposal file as they were" do
      sent = given("lend-a-book")
      looked_up = given("define-a-quote")

      calls =
        for valued <- [&"127.0.0.1:#{&1}", &"#{at(&1)}/", &"https://127.0.0.1:#{&1}", fn _ -> "http://127.0.0.1:65536" end, fn _ -> "" end],
            {cmd, spelled} <- [
              {["proposals"], &["--service", &1]},
              {["proposals", "--json"], &["--service=#{&1}"]},
              {["propose", sent], &["--service=#{&1}"]},
              {["propose", looked_up], &["--service", &1]}
            ] do
          [named, in_file] = for _ <- 1..2, do: serve_proposals()
          value = valued.(named)
          {spelled.(value) ++ cmd, at(in_file) <> "\n", RecsDb.TestTmp.dir(), [named, in_file], if(value == "", do: "it is empty", else: value)}
        end

      for {{argv, place, dir, ports, why}, ended} <- Enum.zip(calls, each_ended(for {argv, place, dir, _, _} <- calls, do: {argv, {:place, place}, dir})) do
        said = Enum.join(argv, " ")

        # UI-184 §6: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", "cannot reach the service: --service does not name a place: #{why}\n"},
               "#{said} ends 3, the one line saying #{inspect(why)} on standard error and nothing on standard output"

        for port <- ports do
          # BR-266 §3: --service names the service's place for one call of recs-db
          refute_received {:request, ^port}, "#{said} sends nothing to the service at port #{port}"
        end

        # BR-266 §1: --service names the service's place for one call of recs-db
        assert File.read!(Path.join(dir, "docs/records-service.place")) == place, "#{said} leaves the file for the place as it was"
      end

      # UC-314 §2c1: Send a proposal
      assert {File.read!(sent), File.read!(looked_up)} == {File.read!("test/fixtures/lend-a-book"), File.read!("test/fixtures/define-a-quote")},
             "the proposal files are as they were"
    end

    test "with no --service recs-db asks the service the file at the root of the worktree names, from the root and from a folder under it" do
      for before <- ["", "mkdir under; cd under; "], flags <- [[], ["--json"]] do
        port = serve_proposals()

        # UI-93: The reply that lists the open proposals
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert ended(flags ++ ["proposals"], {:place, at(port) <> "\n"}, RecsDb.TestTmp.dir(), [], before) == proposals_ended(flags),
               "#{before}#{Enum.join(flags ++ ["proposals"], " ")} ends 0 with the answer of the service the file names"

        # BR-259 §1: A committed file names another place for a system's service
        assert_received {:request, ^port}, "#{before}#{Enum.join(flags ++ ["proposals"], " ")} asks the service the file names"
      end
    end

    # UC-311 §8a, §8b: Agree to a proposal
    # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
    # IO-182 §0, §1: Exit statuses and streams of recs-db
    test "check copy finds the copy of the worktree it is run in, from the root and from a folder under it, and writes its answer to standard output alone" do
      for before <- ["", "mkdir under; cd under; "] do
        dir = RecsDb.TestTmp.dir()

        assert ended(["check", "copy"], @nowhere, dir, [], before) == {"0\n", "There is no copy at records/store.\n", ""},
               "#{before}check copy ends 0 where there is no copy, with no service to ask"

        dir = RecsDb.TestTmp.dir()
        File.mkdir_p!(Path.join(dir, "records/store"))
        File.write!(Path.join(dir, "records/store/manifest.json"), "")
        port = serve(JSON.encode!(%{"copy" => true, "holds" => true}))

        assert ended(["check", "copy"], port, dir, [], before) == {"1\n", "The copy at records/store holds a record change the records store lacks.\n", ""},
               "#{before}check copy ends 1 where the service finds one"
      end
    end

    test "--service names the place for its own call alone, the file, whatever it holds, left as it was" do
      dir = RecsDb.TestTmp.dir()
      file = Path.join(dir, "docs/records-service.place")
      [once, in_file] = for _ <- 1..2, do: serve_proposals()
      place = at(in_file) <> "\n"

      # BR-266 §1: --service names the service's place for one call of recs-db
      assert ended(["proposals", "--service", at(once)], {:place, place}, dir) == proposals_ended([]), "the call with --service is answered"
      # BR-266 §1: --service names the service's place for one call of recs-db
      assert_received {:request, ^once}, "the call with --service asks the service --service names"
      # BR-266 §1: --service names the service's place for one call of recs-db
      refute_received {:request, ^in_file}, "the call with --service sends nothing to the service the file names"
      # BR-266 §1: --service names the service's place for one call of recs-db
      assert File.read!(file) == place, "the call with --service leaves the file as it was"

      # BR-266 §2: --service names the service's place for one call of recs-db
      assert ended(["proposals"], {:place, place}, dir) == proposals_ended([]), "the next call, with no --service, is answered"
      # BR-266 §2: --service names the service's place for one call of recs-db
      assert_received {:request, ^in_file}, "the next call asks the service the file names"

      for place <- ["127.0.0.1:4800\n", ""] do
        # BR-266: --service names the service's place for one call of recs-db
        assert ended(["proposals", "--service", at(serve_proposals())], {:place, place}, dir) == proposals_ended([]),
               "a call with --service is answered where the file holds #{inspect(place)}"

        # BR-266 §1: --service names the service's place for one call of recs-db
        assert File.read!(file) == place, "the file that holds #{inspect(place)} is left as it was"
      end
    end

    # IO-218 §shown: An attachment in a record's text
    # BR-266 §1: --service names the service's place for one call of recs-db
    test "show gives an attachment at the place the record was asked for at: the one --service names, or the one the file names" do
      name = String.duplicate("8d", 32) <> ".png"
      record = put_in(@record, ["record", "text"], "[[attachment:#{name}][The renewal screen]]\n")

      for named <- [:option, :file] do
        port = serve(JSON.encode!(record))
        {status, out, _} = ended(["show", "UL-20261015-jvrn"], if(named == :option, do: port, else: {:place, at(port) <> "\n"}))
        assert status == "0\n" and out =~ "[[#{at(port)}/attachments/#{name}][The renewal screen]]", "where the #{named} names the service"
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

      # UC-314 §1, §2: Send a proposal
      assert ended(["propose", path], {:place, at(first) <> "\n"}, dir) == {"0\n", "TRF-7: Define a quote proposed at V\n", ""},
             "propose, which asks for a title and then sends, is answered by the service the file named at its first request"

      # BR-266: --service names the service's place for one call of recs-db
      refute_received {:request, ^later}, "propose sends nothing to the service the file names later"
    end

    test "a service the file names that nothing answers for ends 3, its address as the file writes it and why on standard error alone, the proposal file as it was" do
      path = given("lend-a-book")

      for cmd <- [["proposals"], ["propose", path]], flags <- [[], ["--json"]] do
        # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended(flags ++ cmd, {:place, "HTTP://LocalHost:00001\r\n"}) == {"3\n", "", "cannot reach the service at HTTP://LocalHost:00001: connection refused\n"},
               "#{Enum.join(flags ++ cmd, " ")} ends 3, the one line naming the address as the file writes it on standard error and nothing on standard output"
      end

      # UC-314 §2c1: Send a proposal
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

        # UI-184 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place does not name a place: #{why}\n"},
               "#{said} ends 3, the one line saying #{inspect(why)} on standard error and nothing on standard output"

        # UC-314 §2c: Send a proposal
        refute_received {:request, ^port}, "#{said} sends nothing"
      end

      # UC-314 §2c1: Send a proposal
      assert {File.read!(sent), File.read!(looked_up)} == {File.read!("test/fixtures/lend-a-book"), File.read!("test/fixtures/define-a-quote")},
             "the proposal files are as they were"
    end

    test "a file for the place that cannot be read ends 3, its path and why on standard error alone" do
      for flags <- [[], ["--json"]] do
        dir = RecsDb.TestTmp.dir()
        port = serve_proposals()

        # UI-184 §5: The reply recs-db gives when the service cannot be reached or fails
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
        # UI-183 §3: The reply recs-db gives when it is called wrongly
        assert ended(["show"], {:place, place}) == {"2\n", "", "show was given the wrong arguments.\n" <> RecsDb.CLI.usage()},
               "show with no identifier ends 2 with its own sentence, the file holding #{inspect(place)}"

        # UC-314 §1a: Send a proposal
        # BR-309: A file or object not wholly in its form is refused whole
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

      # UI-184 §4: The reply recs-db gives when the service cannot be reached or fails
      assert ended(["proposals"], {:place, ""}, dir, env) == {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place does not name a place: it is empty\n"},
             "proposals ends 3 where the file is empty"

      # BR-259: A committed file names another place for a system's service
      refute_received {:request, ^recs_service}, "nothing is sent to the service RECS_SERVICE names"
      # BR-261: RECS_PLACE names the service's place for one start of it
      refute_received {:request, ^recs_place}, "nothing is sent to the service RECS_PLACE names"
    end

    defp assert_fails(cmds, answers, locale \\ [], warned \\ "") do
      calls =
        for {status, reason, body, said} <- answers, cmd <- cmds, flags <- [[], ["--json"]] do
          {flags ++ cmd, serve(body, "#{status} #{reason}"), "the service answered #{status}: #{said}\n"}
        end

      {under, following} =
        if locale == [], do: {"", ""}, else: {" under " <> Enum.map_join(locale, " ", fn {name, value} -> "#{name}=#{value}" end), " after Elixir's own warning"}

      for {{args, _, line}, ended} <- Enum.zip(calls, each_ended(for({args, service, _} <- calls, do: {args, service}), locale)) do
        # UI-184: The reply recs-db gives when the service cannot be reached or fails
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

      # UC-314 §2c1: Send a proposal
      assert {File.read!(sent), File.read!(looked_up)} == {File.read!("test/fixtures/lend-a-book"), File.read!("test/fixtures/define-a-quote")},
             "the proposal files are as they were"
    end

    # UI-184: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    test "a service that fails with an answer holding bytes that are not UTF-8 ends 3, its status and its answer byte for byte on standard error alone" do
      assert_fails([["proposals"]], [{503, "Service Unavailable", "ferm" <> <<0xE9>> <> " é\n", "ferm" <> <<0xE9>> <> " é"}])
    end

    test "a projection of a category answered 404 with bytes that are not UTF-8 ends 3, the status and the answer byte for byte on standard error alone" do
      # DD-54: Category
      assert_fails([["projection", "UC"]], [{404, "Not Found", "rien " <> <<0xE0>> <> " prêter\n", "rien " <> <<0xE0>> <> " prêter"}])
    end

    # UI-184: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    test "a service that fails with an answer of UTF-8 letters outside ASCII ends 3, its status and its answer byte for byte on standard error alone" do
      assert_fails([["proposals"]], [{503, "Service Unavailable", "la bibliothèque est fermée, 図書館\n", "la bibliothèque est fermée, 図書館"}])
    end

    @lc_all_c [{"LC_ALL", "C"}]

    defp warned do
      if RecsDb.TestBinary.path(), do: "", else: elixirs_warning()
    end

    defp elixirs_warning do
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
        # UI-183 §1, §2, §5, §6: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert ended == {"2\n", "", warned <> said},
               "#{Enum.join(args, " ")} under LC_ALL=C ends 2, #{inspect(said)} on standard error after Elixir's own warning, and nothing on standard output"
      end
    end

    test "under LC_ALL=C --service given letters outside ASCII ends 3, its value as given on standard error alone" do
      warned = warned()
      calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], "é"}

      for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
        # UI-184 §6: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", warned <> "cannot reach the service: --service does not name a place: é\n"},
               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line 'cannot reach the service: --service does not name a place: é' on standard error after Elixir's own warning, and nothing on standard output"
      end
    end

    test "under LC_ALL=C --service given a byte that is not UTF-8 ends 3, its value as given on standard error alone" do
      warned = warned()
      address = "http://127.0.0.1:1/" <> <<0xE9>>
      calls = for flags <- [[], ["--json"]], do: {flags ++ ["proposals"], address}

      for {{args, service}, ended} <- Enum.zip(calls, each_ended(calls, @lc_all_c)) do
        # UI-184 §6: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert ended == {"3\n", "", warned <> "cannot reach the service: --service does not name a place: " <> address <> "\n"},
               "#{Enum.join(args, " ")} on #{inspect(service)} under LC_ALL=C ends 3, the one line saying --service does not name a place, its value as given, on standard error after Elixir's own warning, and nothing on standard output"
      end
    end

    test "in a worktree whose folder's name is outside ASCII, under LC_ALL=C too, the file is found, and its path and its line are said in the bytes they have" do
      for {env, warned} <- [{[], ""}, {@lc_all_c, warned()}] do
        dir = RecsDb.TestTmp.path("bibliothèque")
        port = serve_proposals()

        # BR-259 §1: A committed file names another place for a system's service
        assert ended(["proposals"], {:place, at(port) <> "\n"}, dir, env) == proposals_ended([], warned), "proposals under #{inspect(env)} is answered"
        # BR-259 §1: A committed file names another place for a system's service
        assert_received {:request, ^port}, "proposals under #{inspect(env)} asks the service the file names"

        for line <- ["http://bibliothèque.example:4800", "http://biblioth\xE8que.example:4800"], flags <- [[], ["--json"]] do
          # UI-184 §2: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          assert ended(flags ++ ["proposals"], {:place, line <> "\n"}, dir, env) ==
                   {"3\n", "", warned <> "cannot reach the service: " <> dir <> "/docs/records-service.place does not name a place: " <> line <> "\n"},
                 "#{Enum.join(flags ++ ["proposals"], " ")} under #{inspect(env)} ends 3, the path and the line #{inspect(line)} byte for byte on standard error and nothing on standard output"
        end
      end
    end

    # UI-184: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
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

    test "a check of the copy that an older service does not know ends 3, the status and the answer as the service sent it on standard error alone" do
      dir = RecsDb.TestTmp.dir()
      File.mkdir_p!(Path.join(dir, "records/store"))
      File.write!(Path.join(dir, "records/store/manifest.json"), "")
      answer = ~s({"error":"nothing at /checks/copy"})

      # UI-184: The reply recs-db gives when the service cannot be reached or fails
      # IO-182 §3: Exit statuses and streams of recs-db
      assert ended(["check", "copy"], serve(answer, "404 Not Found"), dir) == {"3\n", "", "the service answered 404: #{answer}\n"},
             "check copy ends 3, the one line on standard error and nothing on standard output"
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
