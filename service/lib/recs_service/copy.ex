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

  # UC-231 §3, §3a, §3c, §3d, §3e: Start the records service
  # BR-249: Starting the records service loses no record change
  def start_link(opts) do
    compare(Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy))
  rescue
    error -> {:error, {error, __STACKTRACE__}}
  end

  defp compare(_store, nil), do: :ignore

  defp compare(store, copy) do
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
    File.mkdir_p!(Path.dirname(folder_of(store)))

    case File.lstat(folder_of(store)) do
      {:error, :enoent} ->
        clone_and_ask(nil, store, copy)

      _ ->
        case File.ls(store) do
          {:ok, []} ->
            clone_and_ask(nil, store, copy)

          _ ->
            # ADR-206 §Decision: Run relate serve as the one writer of the records store
            unwrap(RelateProcess.while_held(store, &clone_and_ask(&1, store, copy)))
        end
    end
  end

  defp clone_and_ask(held, store, copy) do
    # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
    write_lock_file!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
    write_lock_file!(Path.join(copy, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")

    # docs/knowledge-base/relate-clone-refuses-a-destination-that-exists-and-a-clone-killed-part-way-leaves-one-a-writer-opens-as-an-empty-store.org: relate clone refuses a destination that exists, and a clone killed part way leaves one a writer opens as an empty store
    clone = folder_of(store) <> ".copy-" <> Base.encode16(:crypto.strong_rand_bytes(4), case: :lower)

    try do
      # ADR-203 §Decision: Copy the records store with relate clone while the service runs
      {output, status} = System.cmd(Config.relate_bin(), ["clone", copy, clone], stderr_to_stdout: true)
      if status != 0, do: raise(copy <> ": " <> output)

      unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy)))
    after
      File.rm_rf(clone)
    end
  end

  # UC-231 §3, §3a, §3c, §3d: Start the records service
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
      _ -> File.write!(path, content)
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
