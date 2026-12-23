defmodule RecsService.Copy do
  alias RecsService.{Config, Relate, RelateProcess, Stamp}

  @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"

  @holds """
  RETURN EXISTS { MATCH (k:Clock {id: 'recs'}) WHERE k.last = datetime($v) }
    OR EXISTS { MATCH (r:Record) WHERE r.recorded_at = datetime($v) }
    OR EXISTS { MATCH (s:StatusChange) WHERE s.at = datetime($v) }
    OR EXISTS { MATCH (p:Proposal) WHERE p.recorded_at = datetime($v) OR datetime($v) IN p.revised_at }
    OR EXISTS { MATCH (m:EdgeMove) WHERE m.at = datetime($v) } AS holds
  """

  def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

  # UC-232 §3, §3a, §3c, §3d, §3e: Start the records service
  # BR-249: Starting the records service loses no record change
  def start_link(opts) do
    compare(Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy))
  rescue
    error -> {:error, {error, __STACKTRACE__}}
  end

  defp compare(_store, nil), do: :ignore

  defp compare(store, copy) do
    RelateProcess.make_folder!(Path.dirname(folder_of(store)))

    if same_folder?(store, copy), do: :ignore, else: settle(store, copy)
  end

  defp same_folder?(store, copy) do
    with {:ok, one} <- File.stat(store), {:ok, other} <- File.stat(copy) do
      {one.major_device, one.inode} == {other.major_device, other.inode}
    else
      _ -> false
    end
  end

  defp settle(store, copy) do
    case File.lstat(folder_of(store)) do
      {:error, :enoent} ->
        clone_and_ask(nil, store, copy)

      _ ->
        case File.ls(store) do
          {:ok, []} ->
            clone_and_ask(nil, store, copy)

          _ ->
            refuse_unnamed_files!(store)

            # ADR-206 §Decision: Run relate serve as the one writer of the records store
            unwrap(
              RelateProcess.while_held(store, fn held ->
                remove_left_over(store)
                clone_and_ask(held, store, copy)
              end)
            )
        end
    end
  end

  # BR-249: Starting the records service loses no record change
  # UI-137: The reply the service gives when a start fails
  defp refuse_unnamed_files!(store) do
    folder = folder_of(store)
    manifest = File.read(Path.join(folder, "manifest.json"))
    text = with {:ok, text} <- manifest, do: text, else: (_ -> "")

    unnamed? =
      for kind <- ["nodes", "relationships"],
          {:ok, names} <- [File.ls(Path.join(folder, kind))],
          name <- names,
          not String.contains?(text, "\"" <> kind <> "/" <> name <> "\""),
          do: name

    if unnamed? != [] do
      RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
      unnamed_refusal(store, manifest != {:error, :enoent}, read_only_clock(folder))
    end

    :ok
  end

  @epoch "1970-01-01T00:00:00Z"

  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
  defp unnamed_refusal(_store, _manifest?, {:version, version}) when version not in [nil, @epoch], do: :ok
  defp unnamed_refusal(_store, false, {:version, @epoch}), do: :ok
  defp unnamed_refusal(_store, _manifest?, {:refused, ""}), do: :ok
  defp unnamed_refusal(store, true, {:refused, line}), do: raise(ArgumentError, store <> ": " <> line)
  defp unnamed_refusal(store, _manifest?, _), do: raise(ArgumentError, store <> " holds data files that no manifest.json names")

  # docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org: A read-only open writes nothing and tells another Relate database from an empty records store, and data files with no manifest read as empty
  defp read_only_clock(folder) do
    args = ["-d", folder, "--read-only", "--json", "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last"]

    case System.cmd(Config.relate_bin(), args, stderr_to_stdout: true) do
      {output, 0} ->
        case Regex.run(~r/"last":"([^"]+)"/, output) do
          [_, version] -> {:version, version}
          nil -> {:version, nil}
        end

      {output, _} ->
        {:refused, output |> String.split("\n") |> Enum.find("", &(String.trim(&1) != "")) |> String.replace_prefix("Error: ", "") |> String.replace_prefix("Failed to open Relate: ", "")}
    end
  end

  # UC-232 §4: Start the records service
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  defp remove_left_over(store) do
    folder = folder_of(store)
    parent = Path.dirname(folder)
    prefix = Path.basename(folder) <> ".copy-"

    with {:ok, names} <- File.ls(parent) do
      for name <- names,
          String.starts_with?(name, prefix),
          rest = String.replace_prefix(name, prefix, ""),
          rest =~ ~r/\A[0-9a-f]{32}\z/,
          match?({:ok, %File.Stat{type: :directory}}, File.lstat(Path.join(parent, name))),
          do: File.rm_rf(Path.join(parent, name))
    end

    :ok
  end

  defp clone_and_ask(held, store, copy) do
    RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
    # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
    write_lock_file!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
    write_lock_file!(Path.join(copy, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")

    # docs/knowledge-base/relate-clone-refuses-a-destination-that-exists-and-a-clone-killed-part-way-leaves-one-a-writer-opens-as-an-empty-store.org: relate clone refuses a destination that exists, and a clone killed part way leaves one a writer opens as an empty store
    clone = draw_clone(store)

    try do
      with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
      with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)

      # ADR-203 §Decision: Copy the records store with relate clone while the service runs
      {output, status} = System.cmd(Config.relate_bin(), ["clone", copy, clone], stderr_to_stdout: true)
      if status != 0, do: raise(clone_failed(copy, output, status))

      unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy)))
    after
      File.rm_rf(clone)
    end
  end

  defp draw_clone(store),
    do: folder_of(store) <> ".copy-" <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)

  defp clone_failed(copy, output, status) do
    bin = Config.relate_bin()

    cond do
      String.trim(output) != "" ->
        copy <> ": " <> output

      # docs/knowledge-base/system-cmd-raises-for-a-program-that-is-missing-or-not-executable-and-gives-only-an-exit-status-for-one-the-system-cannot-run.org: System.cmd raises for a program that is missing or not executable, and gives only an exit status for one the system cannot run
      match?({"", version_status} when version_status != 0, System.cmd(bin, ["--version"], stderr_to_stdout: true)) ->
        "relate binary cannot be run: " <> Config.relate_bin_as_given()

      true ->
        copy <> ": relate clone ended with exit status " <> Integer.to_string(status)
    end
  end

  # UC-232 §3, §3a, §3c, §3d: Start the records service
  # BR-249: Starting the records service loses no record change
  defp outcome(held, cloned, store, copy) do
    copy_latest = latest(cloned)
    store_latest = held && latest(held)

    cond do
      copy_latest == nil -> :ignore
      held && holds?(held, copy_latest) -> :ignore
      store_latest == nil -> {:error, {:copy_ahead, store, copy}}
      holds?(cloned, store_latest) -> {:error, {:copy_ahead, store, copy}}
      true -> {:error, {:each_lacks, store, copy}}
    end
  end

  def folder_of(store) do
    case String.replace(store, ~r{(/\.|/)+$}, "") do
      "" -> "/"
      folder -> folder
    end
  end

  defp unwrap({:ok, outcome}), do: outcome
  defp unwrap({:error, _} = refused), do: refused

  defp write_lock_file!(path, content) do
    case File.stat(path) do
      {:ok, %File.Stat{size: size}} when size > 0 -> :ok
      _ -> with {:error, cause} <- File.write(path, content), do: RelateProcess.refuse!(path, cause)
    end
  end

  # ADR-205 §Decision: Take each record change's version from Relate's clock
  def latest(conn) do
    case Relate.query!(conn, @latest) do
      [%{"last" => last}] -> Stamp.nine(last)
      [] -> nil
    end
  end

  # ADR-204 §Consequences: Write each record change under a version of its own
  def holds?(conn, version) do
    [%{"holds" => holds}] = Relate.query!(conn, @holds, %{"v" => version})
    holds
  end
end
