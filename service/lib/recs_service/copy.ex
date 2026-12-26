defmodule RecsService.Copy do
  defmodule StoreFailed do
    defexception [:message]
  end

  alias RecsService.{Config, Relate, RelateProcess, Stamp, Start, StoreCheck}

  @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"

  @holds """
  RETURN EXISTS { MATCH (k:Clock {id: 'recs'}) WHERE k.last = datetime($v) }
    OR EXISTS { MATCH (r:Record) WHERE r.recorded_at = datetime($v) }
    OR EXISTS { MATCH (s:StatusChange) WHERE s.at = datetime($v) }
    OR EXISTS { MATCH (p:Proposal) WHERE p.recorded_at = datetime($v) OR datetime($v) IN p.revised_at }
    OR EXISTS { MATCH (m:EdgeMove) WHERE m.at = datetime($v) } AS holds
  """

  def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

  # UC-251 §3, §3a, §3b, §3c, §3d, §3e: Start the records service
  # BR-249: Starting the records service loses no record change
  def start_link(opts) do
    compare(Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy))
  rescue
    error -> {:error, {error, __STACKTRACE__}}
  end

  # UC-259 §8, §8b, §8c: Agree to a proposal
  # UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks
  # BR-249 §1, §2, §3: Starting the records service loses no record change
  def check(held, store, copy) do
    if same_folder?(store, copy) do
      %{"copy" => false}
    else
      case ask_clone(held, store, copy, fn outcome, _clone -> outcome end) do
        :ignore -> %{"copy" => true, "holds" => false}
        :take -> %{"copy" => true, "holds" => true}
        {:error, {:each_lacks, _, _}} -> %{"copy" => true, "holds" => true}
        {:error, reason} -> cannot_be_read(copy, reason)
      end
    end
  rescue
    # UI-151: The reply recs-db gives when the service cannot be reached or fails
    error in StoreFailed -> reraise error, __STACKTRACE__
    # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
    error -> cannot_be_read(copy, error)
  end

  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
  defp cannot_be_read(copy, reason),
    do: %{"copy" => true, "cannot_be_read" => String.replace_prefix(Start.reason(reason), copy <> ": ", "")}

  @rounds 3

  defp compare(store, copy, rounds \\ @rounds) do
    RelateProcess.make_folder!(Path.dirname(folder_of(store)))

    with :ok <- mend(store),
         {:again, rounds} <- if(copy == nil or same_folder?(store, copy), do: :ignore, else: settle(store, copy, rounds)),
         do: compare(store, copy, rounds)
  end

  # BR-249: Starting the records service loses no record change
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  def look_again(store, conn) do
    with :ok <- remove_or_refuse_set_aside(conn, store), do: :ignore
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
          unwrap(RelateProcess.while_held(store, &remove_or_refuse_set_aside(&1, store), ends_by_kill: true))
        end
    end
  end

  defp nothing_at?(place), do: File.lstat(place) == {:error, :enoent} or File.ls(place) == {:ok, []}

  # UI-143: The reply the service gives when a start fails
  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
  defp put_back(aside, place) do
    with {:error, cause} <- File.rename(aside, place), true <- nothing_at?(place), do: RelateProcess.refuse!(place, cause)
    :ok
  end

  # BR-249: Starting the records service loses no record change
  defp remove_or_refuse_set_aside(held, store) do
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

  defp set_aside(store), do: beside(store, ".before-")

  defp beside(store, kind), do: [folder_of(store), place(store)] |> Enum.uniq() |> Enum.flat_map(&drawn(&1, kind))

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

  defp settle(store, copy, rounds) do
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
                  with :ok <- remove_or_refuse_set_aside(held, store) do
                    remove_left_over(store)
                    clone_and_ask(held, store, copy, rounds)
                  end
                end,
                ends_by_kill: true
              )
            )
        end
    end
  end

  # BR-249: Starting the records service loses no record change
  # UI-143: The reply the service gives when a start fails
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp refuse_unreadable_link!(store) do
    place = place(store)
    unread? = match?({:ok, %File.Stat{type: :symlink}}, File.lstat(place)) and match?({:error, _}, :file.read_link(place))
    if unread? or not String.valid?(place), do: RelateProcess.refuse!(folder_of(store), :einval)
  end

  # BR-249: Starting the records service loses no record change
  # UI-143: The reply the service gives when a start fails
  defp refuse_unnamed_files!(named) do
    folder = folder_of(named)

    if unnamed_files(folder) != [] do
      RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
      go_on_or_refuse!(named, File.read(Path.join(folder, "manifest.json")) != {:error, :enoent}, read_only_clock(folder))
    end

    :ok
  end

  defp unnamed_files(folder) do
    text = with {:ok, text} <- File.read(Path.join(folder, "manifest.json")), do: text, else: (_ -> "")

    for kind <- ["nodes", "relationships"],
        {:ok, names} <- [File.ls(Path.join(folder, kind))],
        name <- names,
        not String.contains?(text, "\"" <> kind <> "/" <> name <> "\""),
        do: name
  end

  defp raise_unnamed(named), do: raise(ArgumentError, named <> " holds data files that no manifest.json names")

  @epoch "1970-01-01T00:00:00Z"

  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
  defp go_on_or_refuse!(_named, _manifest?, {:version, version}) when version not in [nil, @epoch], do: :ok
  defp go_on_or_refuse!(_named, false, {:version, @epoch}), do: :ok
  defp go_on_or_refuse!(_named, _manifest?, {:refused, ""}), do: :ok
  defp go_on_or_refuse!(named, true, {:refused, line}), do: raise(ArgumentError, RelateProcess.named(named, line))
  defp go_on_or_refuse!(named, _manifest?, _), do: raise_unnamed(named)

  # docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org: A read-only open writes nothing and tells another Relate database from an empty records store, and data files with no manifest read as empty
  defp read_only_clock(folder) do
    args = ["-d", folder, "--read-only", "--json", "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last"]

    case RelateProcess.run(Config.relate_bin(), args) do
      {output, 0} ->
        case Regex.run(~r/"last":"([^"]+)"/, output) do
          [_, version] -> {:version, version}
          nil -> {:version, nil}
        end

      {output, _} ->
        {:refused, RelateProcess.cause(output) || ""}
    end
  end

  # UC-251 §4: Start the records service
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  defp remove_left_over(store), do: Enum.each(beside(store, ".copy-"), &File.rm_rf/1)

  defp clone_and_ask(held, store, copy, rounds),
    do: ask_clone(held, store, copy, fn outcome, clone -> take(outcome, held, clone, store, rounds) end)

  defp ask_clone(held, store, copy, answer) do
    RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
    # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
    write_lock_file!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
    write_lock_file!(Path.join(copy, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")

    # docs/knowledge-base/relate-clone-refuses-a-destination-that-exists-and-a-clone-killed-part-way-leaves-one-a-writer-opens-as-an-empty-store.org: relate clone refuses a destination that exists, and a clone killed part way leaves one a writer opens as an empty store
    clone = draw(store, ".copy-")

    try do
      with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
      with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)

      # BR-249 §1: Starting the records service loses no record change
      clock = read_only_clock(copy)

      # ADR-203 §Decision: Copy the records store with relate clone while the service runs
      {output, status} = RelateProcess.run(Config.relate_bin(), ["clone", copy, clone])
      if status != 0, do: raise(clone_failed(copy, output, status))
      refuse_unnamed_files!(copy)

      unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy, clock))) |> answer.(clone)
    after
      File.rm_rf(clone)
    end
  end

  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp draw(store, kind) do
    place = place(store)
    if(String.valid?(place), do: place, else: folder_of(store)) <> kind <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
  end

  defp clone_failed(copy, output, status) do
    said = output |> String.split("\n") |> Enum.find(&(String.trim(&1) != ""))

    cond do
      said != nil ->
        copy <> ": " <> said

      not RelateProcess.runs?(Config.relate_bin()) ->
        "relate binary cannot be run: " <> Config.relate_bin_as_given()

      true ->
        copy <> ": relate clone ended with exit status " <> Integer.to_string(status)
    end
  end

  # UC-251 §3, §3a, §3b, §3c, §3d: Start the records service
  # BR-249: Starting the records service loses no record change
  defp outcome(nil, cloned, _store, copy, clock) do
    version = version_of_copy(copy, clock)
    if version == nil and latest(cloned) == nil, do: :ignore, else: check_clone!(cloned, copy, version)
  end

  defp outcome(held, cloned, store, copy, clock) do
    copy_latest = latest(cloned)
    store_latest = of_store(fn -> latest(held) end)

    cond do
      copy_latest == nil -> :ignore
      of_store(fn -> holds?(held, copy_latest) end) -> :ignore
      store_latest == nil and unnamed_files(folder_of(store)) != [] -> raise_unnamed(store)
      store_latest == nil or holds?(cloned, store_latest) -> check_clone!(cloned, copy, version_of_copy(copy, clock))
      true -> {:error, {:each_lacks, store, copy}}
    end
  end

  defp of_store(ask) do
    ask.()
  rescue
    error in RuntimeError -> reraise StoreFailed, [message: error.message], __STACKTRACE__
  end

  defp version_of_copy(copy, clock) do
    case clock do
      {:refused, line} -> raise ArgumentError, RelateProcess.named(copy, line)
      {:version, version} when version in [nil, @epoch] -> nil
      {:version, version} -> Stamp.nine(version)
    end
  end

  defp check_clone!(cloned, copy, version) do
    if version != nil and not holds?(cloned, version),
      do: raise(ArgumentError, copy <> ": relate clone gave a clone that does not hold its latest record change")

    case Relate.query!(cloned, "MATCH (p:Part) RETURN count(p) AS n") do
      [%{"n" => 0}] -> :take
      _ -> raise ArgumentError, copy <> ": " <> StoreCheck.earlier_shape_line()
    end
  end

  defp take(:take, held, clone, store, rounds) do
    refuse_unreadable_link!(store)
    place = place(store)

    with {:ok, %File.Stat{mode: mode}} <- File.stat(place),
         {:error, cause} <- File.chmod(clone, Bitwise.band(mode, 0o7777)),
         do: RelateProcess.refuse!(clone, cause)

    if held, do: replace(clone, place, store, rounds), else: put_first(clone, place, store, rounds)
  end

  defp take(outcome, _held, _clone, _store, _rounds), do: outcome

  # BR-249 §5: Starting the records service loses no record change
  # UC-251 §3b, §3b1: Start the records service
  # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
  # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
  defp put_first(clone, place, store, rounds) do
    if set_aside(store) != [] do
      {:again, rounds}
    else
      case File.rename(clone, place) do
        :ok -> :ignore
        {:error, cause} -> again_or_refuse(cause, place, store, rounds)
      end
    end
  end

  # BR-249 §1: Starting the records service loses no record change
  # BR-257: The records store's folder is the service's own, and is replaced whole
  # UC-251 §3b1: Start the records service
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
  defp replace(clone, place, store, rounds) do
    aside = draw(store, ".before-")
    with {:error, cause} <- File.rename(place, aside), do: raise(ArgumentError, refusal(store, place, cause))

    case File.rename(clone, place) do
      :ok ->
        if rounds > 1, do: {:again, rounds - 1}, else: :ignore

      {:error, cause} ->
        File.rename(aside, place)
        again_or_refuse(cause, place, store, rounds)
    end
  end

  defp again_or_refuse(cause, _place, _store, rounds) when cause in [:eexist, :enotempty] and rounds > 1, do: {:again, rounds - 1}
  defp again_or_refuse(cause, place, store, _rounds), do: raise(ArgumentError, refusal(store, place, cause))

  # UI-143: The reply the service gives when a start fails
  def refusal(store, _place, :ebusy),
    do: store <> " is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"

  def refusal(_store, place, cause), do: RelateProcess.refusal(place, cause)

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
