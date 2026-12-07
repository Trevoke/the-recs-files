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

  defp serve(body) do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(listen)

    spawn_link(fn ->
      {:ok, socket} = :gen_tcp.accept(listen)
      {:ok, _} = :gen_tcp.recv(socket, 0)

      :gen_tcp.send(
        socket,
        "HTTP/1.1 200 OK\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\nconnection: close\r\n\r\n" <> body
      )

      :gen_tcp.close(socket)
    end)

    port
  end

  defp run(shell) do
    port = serve(JSON.encode!(@record))
    errors = RecsDb.TestTmp.path("stderr")
    status = RecsDb.TestTmp.path("status")
    ebin = Mix.Project.compile_path()
    main = "RecsDb.Main.main([\"--service\", \"http://127.0.0.1:#{port}\", \"show\", \"UL-20261015-jvrn\"])"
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
end
