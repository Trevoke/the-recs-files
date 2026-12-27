# BR-281: A search finds by its words each record that holds any of them
defmodule RecsService.LongSearchTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Service, TestModel}

  setup %{writer: w} do
    standing!(w, [draft("BR", "?br", %{"title" => "A loan renews twice"}) | use_case_leading_to([draft("BR", "?br")])])
    :ok
  end

  defp serve(ctx) do
    {:ok, held} = :gen_tcp.listen(0, ip: {127, 0, 0, 1}, reuseaddr: true)
    {:ok, port} = :inet.port(held)
    web = [writer: ctx.writer, relate: ctx.conn, store: ctx.store, model: TestModel.model()]
    {:ok, server} = Service.start_bandit(%{place: "http://127.0.0.1:#{port}", port: port}, {127, 0, 0, 1}, held, web)
    Process.unlink(server)
    on_exit(fn -> Process.alive?(server) && Supervisor.stop(server) end)
    port
  end

  defp words(count), do: Enum.map_join(1..count, " ", &"w#{&1}")

  for {name, searched} <- [
        {"of more than 1,024 words", quote(do: "loan " <> words(1_500))},
        {"of 14,000 characters", quote(do: "loan " <> String.duplicate("abcdefg ", 1_750))},
        {"of 200,000 characters", quote(do: "loan " <> words(30_000))}
      ] do
    test "a search #{name} gives its answer", ctx do
      reply = http_get(serve(ctx), "/search?nearest=true&q=" <> URI.encode_www_form(unquote(searched)))
      # UI-157: The reply that lists the records a search finds
      # BR-281 §1: A search finds by its words each record that holds any of them
      assert reply =~ " 200 " and reply =~ "A loan renews twice", "it answers with what it found: #{String.slice(reply, 0, 300)}"
    end
  end
end
