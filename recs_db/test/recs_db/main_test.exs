defmodule RecsDb.MainTest do
  use ExUnit.Case, async: true

  @record %{
    "record" => %{"id" => "UL-20261015-jvrn", "kind" => "UL", "title" => "Term", "text" => String.duplicate("A word.\n", 50_000)},
    "status" => "Accepted",
    "history" => [],
    "parts" => [],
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

  test "an output closed early ends recs-db quietly, the read having succeeded" do
    port = serve(JSON.encode!(@record))
    errors = RecsDb.TestTmp.path("stderr")
    ebin = Mix.Project.compile_path()
    run = "RecsDb.Main.main([\"--service\", \"http://127.0.0.1:#{port}\", \"show\", \"UL-20261015-jvrn\"])"

    status = RecsDb.TestTmp.path("status")

    System.cmd("sh", [
      "-c",
      ~s[(elixir -pa "#{ebin}" -e '#{run}' 2>"#{errors}"; echo $? >"#{status}") | head -c1 >/dev/null]
    ])

    assert File.read!(errors) == ""
    assert File.read!(status) == "0\n"
  end
end
