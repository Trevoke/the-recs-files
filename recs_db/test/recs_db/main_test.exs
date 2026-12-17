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

  defp serve(body, status \\ "200 OK") do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(listen)

    spawn_link(fn ->
      {:ok, socket} = :gen_tcp.accept(listen)
      {:ok, _} = :gen_tcp.recv(socket, 0)

      :gen_tcp.send(
        socket,
        "HTTP/1.1 #{status}\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\nconnection: close\r\n\r\n" <> body
      )

      :gen_tcp.close(socket)
    end)

    port
  end

  defp run(shell, args \\ ["show", "UL-20261015-jvrn"], port \\ nil) do
    port = port || serve(JSON.encode!(@record))
    errors = RecsDb.TestTmp.path("stderr")
    status = RecsDb.TestTmp.path("status")
    ebin = Mix.Project.compile_path()
    main = "RecsDb.Main.main([#{Enum.map_join(["--service", "http://127.0.0.1:#{port}" | args], ", ", &~s("#{&1}"))}])"
    elixir = ~s[elixir -pa "#{ebin}" -e '#{main}' 2>"#{errors}"; echo $? >"#{status}"]

    System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", elixir)])

    {File.read!(errors), File.read!(status)}
  end

  test "an output closed early ends recs-db quietly, the read having succeeded" do
    assert run("(ELIXIR) | head -c1 >/dev/null") == {"", "0\n"}
  end

  test "an output that cannot take the write ends recs-db with an error" do
    {errors, status} = run("(ELIXIR) >/dev/full")

    assert errors =~ "no space left on device"
    assert status != "0\n"
  end

  describe "the stream of an answer" do
    test "an answer of status 1 is written to standard output" do
      port = serve(JSON.encode!(%{"error" => "no record EX-99"}), "404 Not Found")
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["show", "EX-99"], port)

      # IO-178 §1: Exit statuses and streams of recs-db
      assert {status, File.read!(out) != "", errors} == {"1\n", true, ""}, "a record not held ends 1, its answer on standard output and nothing on standard error"
    end

    test "an answer of status 2 is written to standard error" do
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["show"], 1)

      # IO-178 §2: Exit statuses and streams of recs-db
      assert {status, File.read!(out), errors != ""} == {"2\n", "", true}, "a call made wrongly ends 2, what is wrong on standard error and nothing on standard output"
    end

    test "an answer of status 0, propose --dry-run, is written to standard output alone" do
      port = serve(JSON.encode!(%{"version" => "V", "dry_run" => true}))
      path = RecsDb.TestTmp.path("lend-a-book")
      File.cp!("test/fixtures/lend-a-book", path)
      out = RecsDb.TestTmp.path("stdout")
      {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["propose", path, "--dry-run"], port)

      # UI-124: The reply recs-db gives to a dry run nothing refuses
      # IO-178: Exit statuses and streams of recs-db
      assert {status, File.read!(out), errors} == {"0\n", "The change would be applied; nothing was written.\n", ""},
             "propose --dry-run ends 0, the one line that the change would be applied on standard output and nothing on standard error"
    end
  end
end
