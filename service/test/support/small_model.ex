defmodule RecsService.SmallModel do
  @folder Path.expand("small_model", __DIR__)

  # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
  def folder, do: @folder

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  def pinned(address, changes \\ %{}) do
    files = for name <- ["config.json", "tokenizer.json", "model.safetensors"], do: {name, @folder |> Path.join(name) |> File.read!() |> then(&:crypto.hash(:sha256, &1)) |> Base.encode16(case: :lower)}

    Map.merge(
      %{name: "F2LLM-v9-1M", called: "F2LLM-v9-1M", folder: "F2LLM-v9-1M-0123abc", holds: "model.safetensors", address: address, files: files, size: 3_449_584_372, memory: 7_000_000_000},
      changes
    )
  end
end
