defmodule RecsService.Model do
  # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
  @piece 256
  @lengths [64, @piece]
  @end_and_seams 4

  # docs/knowledge-base/f2llm-v2-1-7b-run-from-elixir-gives-the-vectors-pytorch-gives-and-embeds-267-records-in-7-minutes-on-a-processor.org: Bumblebee loads F2LLM-v2-1.7B at a pinned revision, and its vectors are PyTorch's
  @before_search "Instruct: Given a question, retrieve passages that can help answer the question.\nQuery: "

  # ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
  def load!(%{name: name, folder: folder}, path) do
    {serving, tokenizer} = read!(name, path)

    model = %{
      name: "#{folder}, in pieces of #{@piece} tokens",
      of_record: fn text -> with [title, body] <- String.split(text, "\n", parts: 2), do: vector(serving, tokenizer, title <> "\n", body) end,
      of_search: fn text -> vector(serving, tokenizer, @before_search, text) end
    }

    model.of_record.(name <> "\n" <> String.duplicate("loan ", @piece))
    model.of_search.("loan")
    :erlang.garbage_collect()
    model
  end

  defp read!(name, path) do
    {type, backend, compiler} = run_on()
    {:ok, info} = Bumblebee.load_model({:local, path}, type: type, backend: backend)
    {:ok, tokenizer} = Bumblebee.load_tokenizer({:local, path})

    serving =
      Bumblebee.Text.text_embedding(info, tokenizer,
        output_attribute: :hidden_state,
        output_pool: :last_token_pooling,
        embedding_processor: :l2_norm,
        compile: [batch_size: 1, sequence_length: @lengths],
        defn_options: [compiler: compiler]
      )

    {serving, tokenizer}
  rescue
    # UI-158: The reply the service gives when a start fails
    error -> reraise ArgumentError, [message: "#{name} could not be read from #{path}: #{Exception.message(error)}"], __STACKTRACE__
  end

  # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
  defp run_on do
    if Code.ensure_loaded?(EXLA), do: {:bf16, {EXLA.Backend, client: :host}, EXLA}, else: {:f32, Nx.BinaryBackend, Nx.Defn.Evaluator}
  end

  # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
  defp vector(serving, tokenizer, head, body) do
    for {piece, tokens} <- pieces(tokenizer, head, body) do
      %{embedding: numbers} = Nx.Serving.run(serving, piece)
      RecsService.Vectors.piece_read()
      Nx.multiply(numbers, tokens)
    end
    |> Enum.reduce(&Nx.add/2)
    |> Nx.to_flat_list()
  end

  # ADR-218 §Decision: Read each text in pieces of up to 256 tokens to make its vector
  def pieces(tokenizer, head, body) do
    taken = length(tokens(tokenizer, head)) + @end_and_seams
    ends = for {_, stop} <- tokens(tokenizer, body), do: stop
    for {text, tokens} <- cut(body, 0, ends, max(@piece - taken, 1)), do: {head <> text, taken + tokens}
  end

  defp cut(body, from, ends, room) do
    case Enum.split(ends, room) do
      {here, []} ->
        [{binary_part(body, from, byte_size(body) - from), length(here)}]

      {here, _} ->
        to = last_line_end(body, from, List.last(here))
        left = Enum.drop_while(ends, &(&1 <= to))
        [{binary_part(body, from, to - from), length(ends) - length(left)} | cut(body, to, left, room)]
    end
  end

  defp last_line_end(body, from, to) do
    case :binary.matches(body, "\n", scope: {from, to - from}) do
      [] -> to
      found -> found |> List.last() |> elem(0) |> Kernel.+(1)
    end
  end

  defp tokens(tokenizer, text) do
    {:ok, encoding} = Tokenizers.Tokenizer.encode(tokenizer.native_tokenizer, text, add_special_tokens: false)
    Tokenizers.Encoding.get_offsets(encoding)
  end
end
