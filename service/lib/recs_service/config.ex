defmodule RecsService.Config do
  # UC-308 §3, §4: Start the records service
  def relate_bin do
    case relate_bin_as_given() do
      "" -> ""
      given -> Path.absname(given)
    end
  end

  def relate_bin_as_given do
    System.get_env("RECS_RELATE_BIN") ||
      Path.expand("../../../.relate/bin/relate", __DIR__)
  end

  # BR-275: A proposal's data descriptions compile, with those that rest on them
  # UC-308 §2: Start the records service
  def lean_bin, do: if(lean_set?(), do: Path.expand(System.get_env("RECS_LEAN_BIN")), else: Path.join(lean_folder(), lean().holds))

  def lean_set?, do: System.get_env("RECS_LEAN_BIN", "") != ""

  # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
  # docs/knowledge-base/lean-4-37-1-for-x86-64-linux-is-661-mb-to-download-and-3-3-gb-on-disk.org: Lean 4.37.1 for x86-64 Linux is 661 MB to download and 3.3 GB on disk
  @lean %{
    name: "Lean 4.37.1",
    called: "Lean",
    folder: "lean-4.37.1",
    holds: "bin/lean",
    address: "https://github.com/leanprover/lean4/releases/download/v4.37.1/lean-4.37.1-linux.tar.zst",
    size: 661_235_214,
    sha256: "dd354d8f12414de3ca9c53290c70c38f4272bd6d6c9b659da24fd3438873bea1"
  }

  def lean, do: Application.get_env(:recs_service, :lean, @lean)

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  def lean_folder, do: folder(lean())

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  def folder(pinned), do: Path.expand("~/.local/share/the-recs-files/" <> pinned.folder)

  # ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
  # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
  # docs/knowledge-base/f2llm-v2-1-7b-run-from-elixir-gives-the-vectors-pytorch-gives-and-embeds-267-records-in-7-minutes-on-a-processor.org: Bumblebee loads F2LLM-v2-1.7B at a pinned revision, and its vectors are PyTorch's
  @model %{
    name: "F2LLM-v2-1.7B",
    called: "F2LLM-v2-1.7B",
    folder: "F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83",
    holds: "model.safetensors",
    address: "https://huggingface.co/codefuse-ai/F2LLM-v2-1.7B/resolve/c5650fe0573b810008b5fbf79f51ff9bfa1f2e83/",
    files: [
      {"config.json", "79b0fb206d13f9015c211bd1fdcbf7a602954b8bfa98d43e9055c4f3c8fe837e"},
      {"tokenizer.json", "7e295e5bb91a3d35335f92fa4294a6e4e0ab4aa586db853e14312a62135bfddc"},
      {"model.safetensors", "d7b3a59e154c8a8e131d69f020727ba33c73a301abcb9a07e4a39cca7bacd33c"}
    ],
    size: 3_449_584_372,
    memory: 7_000_000_000
  }

  def model, do: Application.get_env(:recs_service, :model, pinned_model())
  def pinned_model, do: @model

  # BR-283: The service starts only where the memory its model takes is free
  def free_memory do
    with {:ok, text} <- File.read(Application.get_env(:recs_service, :meminfo, "/proc/meminfo")),
         [_, kibibytes] <- Regex.run(~r/^MemAvailable: +(\d+) kB$/m, text) do
      String.to_integer(kibibytes) * 1024
    else
      _ -> nil
    end
  end

  # BR-254 §1, §2, §3, §4, §5: RECS_STORE names another folder for the records store
  # UI-158 §2: The reply the service gives when a start fails
  def store do
    case System.get_env("RECS_STORE", "") do
      "" ->
        named_store()

      "/" <> _ = path ->
        path

      value ->
        raise ArgumentError, "RECS_STORE is not an absolute path: " <> value
    end
  end

  # BR-254 §2, §4: RECS_STORE names another folder for the records store
  def store_set?, do: System.get_env("RECS_STORE", "") != ""

  # BR-251: A committed file names the records store's folder, once
  # BR-250 §1: The records store is kept outside the repository by default
  # IO-186 §readable-name, §drawn: The file that names the records store's folder
  defp named_store do
    file = Path.join(worktree(File.cwd!()) || File.cwd!(), "docs/records-store.name")

    case File.read(file) do
      {:ok, text} ->
        line = held_line(file, text, "a folder")

        if Regex.match?(~r/\A([a-z0-9]+-)+[a-z0-9]{8}\z/, line) do
          Path.expand("~/.local/share/the-recs-files/stores/" <> line)
        else
          # UI-158 §1: The reply the service gives when a start fails
          raise ArgumentError, file <> " does not name a folder: " <> line
        end

      {:error, cause} when cause in [:enoent, :enotdir] ->
        # UI-135: The reply the service gives when nothing names its records store's folder
        raise ArgumentError, file <> " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart"

      {:error, cause} ->
        # UI-158: The reply the service gives when a start fails
        raise ArgumentError, file <> ": " <> to_string(:file.format_error(cause))
    end
  end

  defp worktree(folder) do
    cond do
      File.exists?(Path.join(folder, ".git")) -> folder
      Path.dirname(folder) == folder -> nil
      true -> worktree(Path.dirname(folder))
    end
  end

  # UC-308 §1, §3a, §3b, §3c: Start the records service
  def copy do
    case worktree(File.cwd!()) do
      nil ->
        nil

      worktree ->
        copy = Path.join(worktree, "records/store")
        if RecsService.Copy.there?(copy), do: copy
    end
  end

  # BR-258: Every system's service is at one usual place by default
  @usual_place %{place: "http://127.0.0.1:4790", host: "127.0.0.1", port: 4790, named_by: nil}

  @place_file "docs/records-service.place"

  # BR-261 §1, §2, §3, §4: RECS_PLACE names the service's place for one start of it
  # UI-158 §7: The reply the service gives when a start fails
  def place do
    case System.get_env("RECS_PLACE", "") do
      "" -> named_place()
      value -> read_place(value, "RECS_PLACE") || raise ArgumentError, "RECS_PLACE does not name a place: " <> first_line(value)
    end
  end

  # UI-158: The reply the service gives when a start fails
  defp first_line(value) do
    [first | _] = lines = lines(value)
    Enum.find(lines, first, &(String.trim(&1) != ""))
  end

  # BR-259 §1, §2: A committed file names another place for a system's service
  defp named_place do
    worktree = worktree(File.cwd!())
    file = worktree && Path.join(worktree, @place_file)

    case file && File.read(file) do
      {:ok, text} ->
        line = held_line(file, text, "a place")
        # UI-158 §5: The reply the service gives when a start fails
        read_place(line, @place_file) || raise ArgumentError, file <> " does not name a place: " <> line

      {:error, cause} when cause not in [:enoent, :enotdir] ->
        # UI-158: The reply the service gives when a start fails
        raise ArgumentError, file <> ": " <> to_string(:file.format_error(cause))

      _ ->
        @usual_place
    end
  end

  # UI-158 §3, §6, §10, §11: The reply the service gives when a start fails
  defp held_line(file, text, named) do
    [first | others] = lines = lines(text)

    cond do
      Enum.all?(lines, &(&1 == "")) -> raise ArgumentError, file <> " does not name " <> named <> ": it is empty"
      Enum.any?(others, &(&1 != "")) -> raise ArgumentError, file <> " does not name " <> named <> ": it holds more than one line"
      true -> first
    end
  end

  # IO-186: The file that names the records store's folder
  # IO-187: The file that names the service's place
  defp lines(text), do: String.split(text, ["\r\n", "\n"])

  # IO-187 §host, §port: The file that names the service's place
  defp read_place(place, named_by) do
    with [_, host, digits] <- Regex.run(~r/\A(?i:http):\/\/([A-Za-z0-9.-]+):([0-9]{1,5})\z/, place),
         port when port in 1..65535 <- String.to_integer(digits) do
      %{place: place, host: host, port: port, named_by: named_by}
    else
      _ -> nil
    end
  end
end
