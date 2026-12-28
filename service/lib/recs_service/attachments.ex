defmodule RecsService.Attachments do
  alias RecsService.{Handles, RelateProcess, Rules}

  @rule "every_attachment_a_record_points_to_is_kept"

  # IO-218: An attachment in a record's text
  @words "\\]\\[[^\\[\\]\\r\\n]+\\]\\]"
  @sent Regex.compile!("\\[\\[file:([^\\[\\]\\r\\n]+)(#{@words})", "u")
  @pointed Regex.compile!("\\[\\[(file:[^\\[\\]\\r\\n]+|attachment:[^\\[\\]\\r\\n]+)#{@words}", "u")
  # IO-218 §hash, §extension: An attachment in a record's text
  @kept_name ~r/\A[0-9a-f]{64}(\.[A-Za-z0-9]+)?\z/

  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
  def folder(store), do: RecsService.Copy.folder_of(store) <> ".attachments"

  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
  # IO-218 §hash, §extension: An attachment in a record's text
  def name(path, bytes) do
    hash = :sha256 |> :crypto.hash(bytes) |> Base.encode16(case: :lower)

    case Regex.run(~r/\.([A-Za-z0-9]+)\z/, path) do
      [_, extension] -> hash <> "." <> extension
      nil -> hash
    end
  end

  # IO-218 §sent: An attachment in a record's text
  def sent(text), do: for(line <- Handles.outside_blocks(text), [_, path, _] <- Regex.scan(@sent, line), do: path)

  # IO-218 §kept: An attachment in a record's text
  def write_kept(list, names) when is_list(list), do: Enum.map(list, &write_kept(&1, names))

  def write_kept(text, names) do
    Handles.map_outside_blocks(text, fn line ->
      Regex.replace(@sent, line, fn whole, path, words ->
        case names do
          %{^path => name} -> "[[attachment:" <> name <> words
          _ -> whole
        end
      end)
    end)
  end

  # BR-293 §6: Every attachment a record points to is kept
  # UI-155: The reply that says why a write rule refused a record change
  # IO-197 §refused: The service's answer to a record change
  def check(records, folder) do
    brought = for r <- records, {name, _} <- r["attachments"], into: MapSet.new(), do: name

    rows =
      for r <- records,
          line <- Handles.outside_blocks(r["text"]),
          [_, pointed] <- Regex.scan(@pointed, line),
          not kept?(pointed, brought, folder),
          uniq: true,
          do: %{"record" => r["handle"] || r["id"], "attachment" => pointed}

    Rules.refusals(@rule, rows)
  end

  defp kept?("attachment:" <> name, brought, folder), do: name in brought or path(folder, name) != nil
  defp kept?("file:" <> _, _brought, _folder), do: false

  def path(folder, name) do
    path = folder && name =~ @kept_name && Path.join(folder, name)
    if path && File.regular?(path), do: path
  end

  # BR-293 §1: Every attachment a record points to is kept
  # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
  def keep(records, folder) do
    for r <- records, {name, bytes} <- r["attachments"], not as_sent?(folder, name), do: put!(folder, name, &File.write(&1, bytes, [:sync]))
    :ok
  rescue
    error in ArgumentError -> {:error, error.message}
  end

  # ADR-226 §Decision: Copy the records store with relate clone while the service runs
  # BR-293 §5: Every attachment a record points to is kept
  def take!(from, folder) do
    case File.ls(from) do
      {:ok, names} -> for name <- names, name =~ @kept_name, not as_sent?(folder, name), do: take_one!(Path.join(from, name), folder, name)
      {:error, :enoent} -> []
      {:error, cause} -> RelateProcess.refuse!(from, cause)
    end

    :ok
  end

  # BR-293: Every attachment a record points to is kept
  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
  defp as_sent?(folder, name) do
    with path when path != nil <- path(folder, name), {:ok, bytes} <- File.read(path) do
      name(name, bytes) == name
    else
      _ -> false
    end
  end

  # BR-293 §5: Every attachment a record points to is kept
  defp take_one!(file, folder, name) do
    case File.read(file) do
      {:ok, bytes} ->
        # UI-182 §2: The reply the service gives when a start goes on past what it met
        if name(name, bytes) == name,
          do: put!(folder, name, &File.write(&1, bytes, [:sync])),
          else: say(["the service did not take ", file, ": it is not as it was sent\n"])

      {:error, cause} ->
        RelateProcess.refuse!(file, cause)
    end
  end

  # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1, and a raw file on /dev/stderr can write into another file
  defp say(line) do
    [encoding: encoding] = :standard_error |> :io.getopts() |> Keyword.take([:encoding])
    :ok = :io.setopts(:standard_error, encoding: :latin1)
    IO.binwrite(:stderr, line)
    :io.setopts(:standard_error, encoding: encoding)
  end

  # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
  defp put!(folder, name, write) do
    new = folder <> ".new-" <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
    kept = Path.join(folder, name)

    with {:folder, :ok} <- {:folder, File.mkdir_p(folder)}, :ok <- write.(new), :ok <- File.rename(new, kept) do
      :ok
    else
      {:folder, {:error, cause}} -> RelateProcess.refuse!(folder, cause)
      {:error, cause} ->
        File.rm(new)
        RelateProcess.refuse!(kept, cause)
    end
  end
end
