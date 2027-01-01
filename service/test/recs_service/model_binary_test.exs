# ADR-216: Embed the records' text with F2LLM-v2-1.7B
defmodule RecsService.ModelBinaryTest do
  use ExUnit.Case, async: false

  import RecsService.RelateCase
  alias RecsService.TestBinary

  @moduletag :binary
  @moduletag :model
  @moduletag timeout: 300_000

  defp search(port, words), do: port |> http_get("/search?nearest=true&q=" <> URI.encode_www_form(words)) |> String.split("\r\n\r\n") |> List.last() |> JSON.decode!()

  defp change!(port, body) do
    {:ok, {{_, 200, _}, _, answer}} =
      :httpc.request(:post, {~c"http://127.0.0.1:#{port}/changes", [], ~c"application/json", JSON.encode!(body)}, [], body_format: :binary)

    JSON.decode!(answer)
  end

  defp stands!(port, rules) do
    records = Enum.concat(rules, use_case_leading_to(rules, "?all"))
    %{"proposal" => proposal} = change!(port, %{"op" => "propose", "title" => "Rules", "source" => "?all", "records" => records})
    change!(port, %{"op" => "agree", "proposal" => proposal})
  end

  defp rule(handle, title, text), do: draft("BR", handle, %{"title" => title, "text" => text})

  test "with the model itself, a search in other words finds the record that says it, waits for no more than a piece of a long one, and the service takes no more memory than its start asks for" do
    {home, store} = {make_folder!("recs-test-home"), Path.join(make_folder!("recs-test-store-parent"), "store")}
    TestBinary.put_model(home, System.fetch_env!("RECS_TEST_MODEL"))
    {:answering, %{service: {{os_pid, _}, _}, http_port: port}} = service = run_service(%{"HOME" => home, "RECS_STORE" => store})

    stands!(port, [
      rule("?twice", "A loan renews twice", "Rule: A borrower keeps a book for a second and a third period of three weeks, and no longer."),
      rule("?late", "A late book is fined", "Rule: Each day after the day a book is due costs its borrower ten cents."),
      rule("?shelf", "A book has one shelf mark", "Rule: The mark on its spine says where the book stands.")
    ])

    assert wait_until(fn -> search(port, "prolong")["without_vector"] == 0 end, 3_000)
    # BR-280 §1: A search gives up to ten standing records nearest in meaning
    assert %{"found" => [], "nearest" => [%{"title" => "A loan renews twice"} | _]} = search(port, "prolong")
    assert %{"nearest" => [%{"title" => "A late book is fined"} | _]} = search(port, "penalty for overdue returns")

    line = "The librarian writes in the ledger who holds the book, from which day and until which day.\n"
    stands!(port, [rule("?long", "The ledger", String.duplicate(line, 200))])
    Process.sleep(1_000)
    {took, %{"nearest" => nearest, "without_vector" => without}} = :timer.tc(fn -> search(port, "prolong") end, :millisecond)
    # BR-325 §6: No record change waits for a standing record's vector
    assert nearest != [] and without > 0 and took < 5_000, "a search is answered while the vector of a record of some 15 pieces is made, in #{took} ms"
    assert wait_until(fn -> search(port, "prolong")["without_vector"] == 0 end, 12_000)

    [_, peak] = Regex.run(~r/VmHWM:\s+(\d+) kB/, File.read!("/proc/#{os_pid}/status"))
    # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
    # BR-283: The service starts only where the memory its model takes is free
    assert String.to_integer(peak) * 1024 < RecsService.Config.pinned_model().memory - 1_000_000_000, "it held #{peak} kB at most, and leaves room for the records store"

    stop_service(service)
    {:answering, %{http_port: port}} = again = run_service(%{"HOME" => home, "RECS_STORE" => store})
    # BR-325: No record change waits for a standing record's vector
    assert search(port, "prolong")["without_vector"] == 0, "a second start makes no vector again"
    stop_service(again)
  end
end
