# ADR-218: Read each text in pieces of up to 256 tokens to make its vector
defmodule RecsService.ModelTest do
  use ExUnit.Case, async: true

  import RecsService.RelateCase, only: [assert_match: 2, make_folder!: 1]
  alias RecsService.{Model, SmallModel}

  setup_all do
    {:ok, tokenizer} = Bumblebee.load_tokenizer({:local, SmallModel.folder()})
    %{tokenizer: tokenizer, model: Model.load!(SmallModel.pinned(""), SmallModel.folder())}
  end

  defp read(c, piece), do: c.tokenizer |> Bumblebee.apply_tokenizer(piece) |> Map.fetch!("input_ids") |> Nx.axis_size(1)
  defp lines(count), do: String.duplicate("the library lends a book to a borrower\n", count)

  test "a text no longer than a piece is read whole", c do
    # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
    assert [{"A loan\nIt is so.", tokens}] = Model.pieces(c.tokenizer, "A loan\n", "It is so.")
    assert tokens in 17..21, "it counts by its length"
    assert_match [{"A loan\n", _}] = Model.pieces(c.tokenizer, "A loan\n", ""), "a record with no text is read by its title"
  end

  test "a longer text is read in pieces of up to 256 tokens, each with the title before it and cut at the end of a line", c do
    pieces = for {piece, _} <- Model.pieces(c.tokenizer, "A loan\n", lines(20) <> "the end"), do: piece
    # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
    assert length(pieces) == 4 and Enum.all?(pieces, &(read(c, &1) <= 256)), "each piece is of 256 tokens at most"
    parts = for "A loan\n" <> part <- pieces, do: part
    assert Enum.join(parts) == lines(20) <> "the end", "the pieces hold the whole text, and each the title"
    assert Enum.all?(Enum.drop(parts, -1), &String.ends_with?(&1, "\n")), "each but the last ends with a line"
  end

  test "a line longer than a piece is cut within it, and never within a character", c do
    line = String.duplicate("é🎉 東京 loan ", 100)
    parts = for {"A loan\n" <> part, _} <- Model.pieces(c.tokenizer, "A loan\n", line), do: part
    # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
    assert length(parts) > 1 and Enum.join(parts) == line and Enum.all?(parts, &String.valid?/1)
  end

  test "a text's one vector is made of all its pieces, and is the same each time, two at once too", c do
    [one, two] = for ending <- ["a fine", "a loan"], do: c.model.of_record.("A loan\n" <> lines(7) <> ending)
    assert length(one) == 8 and Enum.all?(one, &is_number/1), "it is one vector"
    # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
    assert one != two, "what the last piece says counts"
    again = for _ <- 1..2, do: Task.async(fn -> c.model.of_record.("A loan\n" <> lines(7) <> "a fine") end)
    assert Task.await_many(again) == [one, one]
    assert c.model.of_search.("loan") != c.model.of_search.("fine")
    # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
    assert length(c.model.of_search.(lines(5))) == 8, "a search is read in pieces too"
  end

  test "a long text says of each piece that it is read", c do
    Process.put(:recs_waiting, self())
    c.model.of_record.("A loan\n" <> lines(20))
    Process.delete(:recs_waiting)
    said = Stream.repeatedly(fn -> receive(do: ({:piece_read, _} -> true), after: (0 -> false)) end) |> Enum.take_while(& &1)
    # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
    assert length(said) == length(Model.pieces(c.tokenizer, "A loan\n", lines(20)))
  end

  test "a model that cannot be read is said with its folder and why" do
    folder = make_folder!("recs-test-model")
    # UI-158: The reply the service gives when a start fails
    assert_raise ArgumentError, ~r/\AF2LLM-v9-1M could not be read from #{folder}: \S/, fn -> Model.load!(SmallModel.pinned(""), folder) end
  end
end
