defmodule RecsService.Copy do
  alias RecsService.{Config, Relate, RelateProcess, Stamp, StoreCheck}

  @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"

  @holds """
  RETURN EXISTS { MATCH (k:Clock {id: 'recs'}) WHERE k.last = datetime($v) }
    OR EXISTS { MATCH (r:Record) WHERE r.recorded_at = datetime($v) }
    OR EXISTS { MATCH (s:StatusChange) WHERE s.at = datetime($v) }
    OR EXISTS { MATCH (p:Proposal) WHERE p.recorded_at = datetime($v) OR datetime($v) IN p.revised_at }
    OR EXISTS { MATCH (m:EdgeMove) WHERE m.at = datetime($v) } AS holds
  """

  def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

  # UC-232 §3, §3a, §3b, §3c, §3d, §3e: Start the records service
  # BR-249: Starting the records service loses no record change
  def start_link(opts) do
    compare(Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy))
  rescue
    error -> {:error, {error, __STACKTRACE__}}
  end

  defp compare(store, copy) do
    RelateProcess.make_folder!(Path.dirname(folder_of(store)))

    with :ok <- mend(store) do
      if copy == nil or same_folder?(store, copy), do: :ignore, else: settle(store, copy)
    end
  end

  # BR-249: Starting the records service loses no record change
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  def look_again(store, conn) do
    with :ok <- release(conn, store), do: :ignore
  rescue
    error -> {:error, {error, __STACKTRACE__}}
  end

  # BR-249: Starting the records service loses no record change
  defp mend(store) do
    case set_aside(store) do
      [] ->
        :ok

      [aside | _] ->
        if nothing_at?(place(store)) do
          with :ok <- unwrap(RelateProcess.while_held(aside, fn _ -> put_back(aside, place(store)) end, ends_by_kill: true)), do: mend(store)
        else
          refuse_unnamed_files!(store)
          unwrap(RelateProcess.while_held(store, &release(&1, store), ends_by_kill: true))
        end
    end
  end

  defp nothing_at?(place), do: File.lstat(place) == {:error, :enoent} or File.ls(place) == {:ok, []}

  # UI-137: The reply the service gives when a start fails
  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
  defp put_back(aside, place) do
    with {:error, cause} <- File.rename(aside, place), true <- nothing_at?(place), do: RelateProcess.refuse!(place, cause)
    :ok
  end

  # BR-249: Starting the records service loses no record change
  defp release(held, store) do
    Enum.reduce_while(set_aside(store), :ok, fn aside, :ok ->
      refuse_unnamed_files!(aside)

      case unwrap(RelateProcess.while_held(aside, &remove_if_held(&1, held, store, aside), ends_by_kill: true)) do
        :ok -> {:cont, :ok}
        refused -> {:halt, refused}
      end
    end)
  end

  defp remove_if_held(conn, held, store, aside) do
    latest = latest(conn)
    if latest == nil or holds?(held, latest), do: remove(aside), else: {:error, {:set_aside_ahead, store, aside}}
  end

  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
  defp remove(aside) do
    left = String.replace(aside, ~r/\.before-([0-9a-f]{32})\z/, ".copy-\\1")
    if File.rename(aside, left) == :ok, do: File.rm_rf(left)
    :ok
  end

  defp set_aside(store) do
    for folder <- Enum.uniq([folder_of(store), place(store)]), aside <- drawn(folder, ".before-"), do: aside
  end

  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp drawn(folder, kind) do
    parent = Path.dirname(folder)
    prefix = Path.basename(folder) <> kind

    with {:ok, listed} <- :file.list_dir(parent) do
      names = Enum.map(listed, &on_disk/1)

      for name <- Enum.sort(names),
          String.starts_with?(name, prefix),
          String.replace_prefix(name, prefix, "") =~ ~r/\A[0-9a-f]{32}\z/,
          path = Path.join(parent, name),
          match?({:ok, %File.Stat{type: :directory}}, File.lstat(path)),
          do: path
    else
      _ -> []
    end
  end

  defp same_folder?(store, copy) do
    with {:ok, one} <- File.stat(store), {:ok, other} <- File.stat(copy) do
      {one.major_device, one.inode} == {other.major_device, other.inode}
    else
      _ -> false
    end
  end

  @rounds 3

  defp settle(store, copy, rounds \\ @rounds) do
    case File.lstat(folder_of(store)) do
      {:error, :enoent} ->
        clone_and_ask(nil, store, copy, rounds)

      _ ->
        case File.ls(store) do
          {:ok, []} ->
            clone_and_ask(nil, store, copy, rounds)

          _ ->
            refuse_unnamed_files!(store)

            # ADR-206 §Decision: Run relate serve as the one writer of the records store
            unwrap(
              RelateProcess.while_held(
                store,
                fn held ->
                  remove_left_over(store)
                  clone_and_ask(held, store, copy, rounds)
                end,
                ends_by_kill: true
              )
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
  defp unnamed_refusal(store, true, {:refused, line}), do: raise(ArgumentError, RelateProcess.named(store, line))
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
        {:refused, RelateProcess.cause(output) || ""}
    end
  end

  # UC-232 §4: Start the records service
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  defp remove_left_over(store), do: Enum.each(drawn(place(store), ".copy-"), &File.rm_rf/1)

  defp clone_and_ask(held, store, copy, rounds) do
    RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
    # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
    write_lock_file!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
    write_lock_file!(Path.join(copy, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")

    # docs/knowledge-base/relate-clone-refuses-a-destination-that-exists-and-a-clone-killed-part-way-leaves-one-a-writer-opens-as-an-empty-store.org: relate clone refuses a destination that exists, and a clone killed part way leaves one a writer opens as an empty store
    clone = draw_clone(store)

    taken =
      try do
        with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
        with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)

        # ADR-203 §Decision: Copy the records store with relate clone while the service runs
        {output, status} = System.cmd(Config.relate_bin(), ["clone", copy, clone], stderr_to_stdout: true)
        if status != 0, do: raise(clone_failed(copy, output, status))

        unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy))) |> take(clone, store, rounds)
      after
        File.rm_rf(clone)
      end

    if taken == :retry, do: settle(store, copy, rounds - 1), else: taken
  end

  defp draw_clone(store),
    do: place(store) <> ".copy-" <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)

  defp clone_failed(copy, output, status) do
    bin = Config.relate_bin()

    cond do
      String.trim(output) != "" ->
        copy <> ": " <> output

      not RelateProcess.runs?(bin) ->
        "relate binary cannot be run: " <> Config.relate_bin_as_given()

      true ->
        copy <> ": relate clone ended with exit status " <> Integer.to_string(status)
    end
  end

  # UC-232 §3, §3a, §3b, §3c, §3d: Start the records service
  # BR-249: Starting the records service loses no record change
  defp outcome(nil, cloned, _store, copy) do
    case read_only_clock(copy) do
      {:refused, line} -> raise ArgumentError, RelateProcess.named(copy, line)
      {:version, version} when version in [nil, @epoch] -> if latest(cloned) == nil, do: :ignore, else: raise_not_latest(copy)
      {:version, version} -> taken(cloned, copy, Stamp.nine(version))
    end
  end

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

  defp taken(cloned, copy, version) do
    if latest(cloned) != version, do: raise_not_latest(copy)

    case Relate.query!(cloned, "MATCH (p:Part) RETURN count(p) AS n") do
      [%{"n" => 0}] -> :take
      _ -> raise ArgumentError, copy <> ": " <> StoreCheck.earlier_shape_line()
    end
  end

  defp raise_not_latest(copy), do: raise(ArgumentError, copy <> ": relate clone gave a clone that does not hold its latest record change")

  defp take(:take, clone, store, rounds) do
    place = place(store)

    with {:ok, %File.Stat{mode: mode}} <- File.stat(place),
         {:error, cause} <- File.chmod(clone, Bitwise.band(mode, 0o7777)),
         do: RelateProcess.refuse!(clone, cause)

    # BR-249 §5: Starting the records service loses no record change
    # UC-232 §3b, §3b1: Start the records service
    # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
    # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
    case File.rename(clone, place) do
      :ok -> :ignore
      {:error, cause} when cause in [:eexist, :enotempty] and rounds > 1 -> :retry
      {:error, cause} -> raise ArgumentError, refusal(cause, store, place)
    end
  end

  defp take(outcome, _clone, _store, _rounds), do: outcome

  # UI-137: The reply the service gives when a start fails
  def refusal(:ebusy, store, _place),
    do: store <> " is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"

  def refusal(cause, _store, place), do: place <> ": " <> to_string(:file.format_error(cause))

  @links 40

  defp place(store), do: follow(folder_of(store), 0)

  defp follow(folder, links) when links < @links do
    case :file.read_link(folder) do
      {:ok, target} -> follow_to(folder, on_disk(target), links)
      {:error, _} -> folder
    end
  end

  defp follow(folder, _links), do: folder

  defp follow_to(_folder, "/" <> _ = target, links), do: follow(folder_of(target), links + 1)
  defp follow_to(folder, target, links), do: follow(folder_of(Path.join(Path.dirname(folder), target)), links + 1)

  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp on_disk(name), do: :unicode.characters_to_binary(name, :unicode, :file.native_name_encoding())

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
