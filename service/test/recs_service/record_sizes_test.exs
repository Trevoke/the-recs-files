# ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
defmodule RecsService.RecordSizesTest do
  use RecsService.RelateCase, async: false

  import Plug.Test

  alias RecsService.{TestModel, Vectors, Web}

  @moduletag timeout: 300_000

  defp get(ctx, path) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store, model: TestModel.model()))
    assert conn.status == 200, "#{path} is answered with #{conn.status}: #{String.slice(conn.resp_body, 0, 300)}"
    JSON.decode!(conn.resp_body)
  end

  defp long(size), do: String.duplicate("the library lends é a book to a borrower\n", div(size, 40) + 1) |> binary_part(0, size) |> String.replace_invalid("")

  defp rule(handle, title, text, more \\ %{}), do: draft("BR", handle, Map.merge(%{"title" => title, "text" => "zebra " <> text}, more))

  for {name, size} <- [{"70 KB", 70_000}, {"200 KB", 200_000}, {"1 MB", 1_048_576}] do
    test "a record of #{name} is proposed, accepted, shown, found, superseded with a move and read from a copy, and keeps no other from its vector", ctx do
      %{writer: w, conn: c} = ctx
      text = long(unquote(size))
      big = rule("?big", "A long rule", text, %{"sections" => [%{"kind" => "Example", "key" => "1", "text" => text}]})
      other = rule("?other", "A loan renews twice", "It is so.")

      # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
      {:ok, %{proposal: first, ids: %{"?big" => id} = ids}} = propose(w, [big, other] ++ use_case_leading_to([big, other], "?all"))
      assert get(ctx, "/proposals/#{first}?text=1") |> JSON.encode!() |> byte_size() > unquote(size), "the proposal is read for its review"
      assert {:ok, _} = agree(w, first)

      assert get(ctx, "/records/#{id}")["record"]["text"] == "zebra " <> text, "the record is shown whole"
      assert get(ctx, "/search?q=zebra")|> Enum.any?(&(&1["id"] == id)), "it is found by a word"
      assert get(ctx, "/projections/BR") |> Enum.any?(&(&1["id"] == id))
      get(ctx, "/proposals")

      start_supervised!({Vectors, conn: c, model: TestModel.model()}, id: :vectors)
      # BR-284: No record change waits for a standing record's vector
      assert wait_until(fn -> length(rows!(c, "MATCH (v:Vector) RETURN v.record AS id")) == map_size(ids) end, 3_000), "each standing record has a vector"
      # BR-280: A search gives up to ten standing records nearest in meaning
      assert %{"nearest" => [_ | _], "without_vector" => 0} = get(ctx, "/search?q=prolong&nearest=true")

      successor = rule("?new", "A long rule anew", text, %{"supersedes" => [id]})
      {:ok, %{proposal: second, ids: %{"?new" => new}}} = propose(w, successor, moves: [leading_move(ids["?all"], id, "?new")])
      assert {:ok, _} = agree(w, second)
      assert get(ctx, "/records/#{new}")["record"]["text"] == "zebra " <> text

      dir = make_folder!("recs-test-long")
      store = Path.join(dir, "store")
      {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["clone", ctx.store, store], stderr_to_stdout: true)
      assert {:answering, %{http_port: port}} = run_service(%{"RECS_STORE" => store}, nil, starting: "RecsService.Start.binary()")
      assert http_get(port, "/records/#{new}") =~ " 200 ", "a service started from a copy shows it"
    end
  end
end
