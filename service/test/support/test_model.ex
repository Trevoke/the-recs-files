defmodule RecsService.TestModel do
  # BR-280: A search gives up to ten standing records nearest in meaning
  @alike [~w(renew renews prolong prolonged extend), ~w(loan loans lend), ~w(book books), ~w(fine fines fined), ~w(late), ~w(return back), ~w(twice often)]

  def model(opts \\ []) do
    ask = Keyword.get(opts, :ask, fn _ -> :ok end)
    of = fn text -> numbers(text, Keyword.get(opts, :more, 0)) end
    ask_search = Keyword.get(opts, :ask_search, fn _ -> :ok end)
    given = Keyword.get(opts, :given, fn _, numbers -> numbers end)

    %{
      name: Keyword.get(opts, :name, "the test's model"),
      of_record: fn text ->
        ask.(text)
        given.(text, of.(text))
      end,
      of_search: fn text ->
        ask_search.(text)
        of.(text)
      end
    }
    |> Map.merge(Map.new(Keyword.take(opts, [:within, :search_within])))
  end

  defp numbers(text, more) do
    words = text |> String.downcase() |> String.split(~r/[^a-z]+/)
    [0.1 | Enum.map(@alike, fn alike -> Enum.count(words, &(&1 in alike)) / 1 end)] ++ List.duplicate(0.0, more)
  end
end
