defmodule RecsService.Copy do
  alias RecsService.{Config, Relate, RelateProcess, Stamp, Start, StoreCheck}

  @holds """
  RETURN EXISTS { MATCH (k:Clock {id: 'recs'}) WHERE k.last = datetime($v) }
    OR EXISTS { MATCH (r:Record) WHERE r.recorded_at = datetime($v) }
    OR EXISTS { MATCH (s:StatusChange) WHERE s.at = datetime($v) }
    OR EXISTS { MATCH (p:Proposal) WHERE p.recorded_at = datetime($v) OR datetime($v) IN p.revised_at }
    OR EXISTS { MATCH (m:EdgeMove) WHERE m.at = datetime($v) } AS holds
  """

  def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

  # UC-261 §3, §3a, §3b, §3c: Start the records service
  # BR-270: A start reads the copy only where the records store is missing
  def start_link(opts) do
    {store, copy} = {Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy)}
    RelateProcess.make_folder!(Path.dirname(folder_of(store)))

    cond do
      there?(store) -> refuse_unnamed_files!(store)
      copy != nil -> with_clone(store, copy, fn _cloned -> :ok end, &take(&1, store))
      true -> open_beside_files!(folder_of(store))
    end

    :ignore
  rescue
    error -> {:error, {error, __STACKTRACE__}}
  end

  # UC-261 §3b, §3b1: Start the records service
  # BR-272: A first start with no copy makes an empty records store
  # docs/knowledge-base/a-writer-refuses-a-folder-that-holds-files-of-a-persons-alone-and-opens-it-as-an-empty-store-beside-them-once-its-two-lock-files-name-each-directorys-role.org: A writer refuses a folder that holds files of a person's alone, and opens it as an empty store beside them once its two lock files name each directory's role
  defp open_beside_files!(folder) do
    if match?({:ok, [_ | _]}, File.ls(folder)) do
      RelateProcess.make_folder!(Path.join(folder, "wal"))
      write_lock_files!(folder)
    end
  end

  # BR-270 §1: A start reads the copy only where the records store is missing
  # BR-271 §1, §3: The records store's folder is the service's own, and is replaced whole
  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
  def there?(store) do
    folder = folder_of(store)

    case File.ls(folder) do
      {:ok, names} -> "manifest.json" in names or Enum.any?(["nodes", "relationships", "wal"], &holds_data?(Path.join(folder, &1)))
      {:error, _} -> File.lstat(folder) != {:error, :enoent}
    end
  end

  defp holds_data?(folder) do
    case File.ls(folder) do
      {:ok, names} -> names -- [".cypherlite.lock", ".cypherlite.writer"] != []
      {:error, cause} -> cause not in [:enoent, :enotdir]
    end
  end

  # UC-261 §3a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp refuse_unreadable_link!(store) do
    place = place(store)
    unread? = match?({:ok, %File.Stat{type: :symlink}}, File.lstat(place)) and match?({:error, _}, :file.read_link(place))
    if unread? or not String.valid?(place), do: RelateProcess.refuse!(folder_of(store), :einval)
  end

  # UC-261 §4a, §4a1: Start the records service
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

  @epoch "1970-01-01T00:00:00Z"

  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
  defp go_on_or_refuse!(_named, _manifest?, {:version, version}) when version not in [nil, @epoch], do: :ok
  defp go_on_or_refuse!(_named, false, {:version, @epoch}), do: :ok
  defp go_on_or_refuse!(_named, _manifest?, {:refused, ""}), do: :ok
  defp go_on_or_refuse!(named, true, {:refused, line}), do: raise(ArgumentError, RelateProcess.named(named, line))
  defp go_on_or_refuse!(named, _manifest?, _), do: raise(ArgumentError, named <> " holds data files that no manifest.json names")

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

  # ADR-203 §Decision: Copy the records store with relate clone while the service runs
  # docs/knowledge-base/relate-clone-refuses-a-destination-that-exists-and-a-clone-killed-part-way-leaves-one-a-writer-opens-as-an-empty-store.org: relate clone refuses a destination that exists, and a clone killed part way leaves one a writer opens as an empty store
  def with_clone(store, copy, ask, then \\ fn _clone -> :ok end) do
    RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
    write_lock_files!(copy)
    clone = draw(store)

    try do
      with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
      with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)

      clock = read_only_clock(copy)
      {output, status} = RelateProcess.run(Config.relate_bin(), ["clone", copy, clone])
      if status != 0, do: raise(clone_failed(copy, output, status))
      refuse_unnamed_files!(copy)
      version = version_of!(copy, clock)

      case RelateProcess.while_held(clone, fn cloned -> check_clone!(cloned, copy, version) && ask.(cloned) end) do
        {:ok, answer} ->
          then.(clone)
          answer

        {:error, reason} ->
          raise ArgumentError, Start.reason(reason)
      end
    after
      File.rm_rf(clone)
    end
  end

  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp draw(store) do
    place = place(store)
    if(String.valid?(place), do: place, else: folder_of(store)) <> ".copy-" <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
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

  defp version_of!(copy, clock) do
    case clock do
      {:refused, line} -> raise ArgumentError, RelateProcess.named(copy, line)
      {:version, version} when version in [nil, @epoch] -> nil
      {:version, version} -> Stamp.nine(version)
    end
  end

  # UC-261 §3a1: Start the records service
  # ADR-205 §Decision: Take each record change's version from Relate's clock
  defp check_clone!(cloned, copy, version) do
    if version != nil and not holds?(cloned, version),
      do: raise(ArgumentError, copy <> ": relate clone gave a clone that does not hold its latest record change")

    case Relate.query!(cloned, "MATCH (p:Part) RETURN count(p) AS n") do
      [%{"n" => 0}] -> true
      _ -> raise ArgumentError, copy <> ": " <> StoreCheck.earlier_shape_line()
    end
  end

  # BR-271: The records store's folder is the service's own, and is replaced whole
  # UC-261 §3a1: Start the records service
  # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
  # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
  defp take(clone, store) do
    refuse_unreadable_link!(store)
    place = place(store)

    with {:ok, %File.Stat{mode: mode}} <- File.stat(place),
         {:error, cause} <- File.chmod(clone, Bitwise.band(mode, 0o7777)),
         do: RelateProcess.refuse!(clone, cause)

    case File.rename(clone, place) do
      :ok -> :ok
      {:error, cause} when cause in [:eexist, :enotempty] -> if there?(store), do: refuse_unnamed_files!(store), else: put_whole(clone, place, store)
      {:error, cause} -> raise ArgumentError, refusal(store, place, cause)
    end
  end

  # BR-271 §1: The records store's folder is the service's own, and is replaced whole
  defp put_whole(clone, place, store) do
    left = draw(store)
    with {:error, cause} <- File.rename(place, left), do: raise(ArgumentError, refusal(store, place, cause))
    put = if there?(left), do: {:error, :eexist}, else: File.rename(clone, place)

    if put == :ok do
      File.rm_rf(left)
    else
      with {:error, cause} <- File.rename(left, place), do: RelateProcess.refuse!(left, cause)
      {:error, cause} = put
      RelateProcess.refuse!(place, cause)
    end
  end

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

  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
  defp write_lock_files!(folder) do
    write_lock_file!(Path.join(folder, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
    write_lock_file!(Path.join(folder, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
  end

  defp write_lock_file!(path, content) do
    case File.stat(path) do
      {:ok, %File.Stat{size: size}} when size > 0 -> :ok
      _ -> with {:error, cause} <- File.write(path, content), do: RelateProcess.refuse!(path, cause)
    end
  end

  # ADR-204 §Consequences: Write each record change under a version of its own
  def holds?(conn, version) do
    [%{"holds" => holds}] = Relate.query!(conn, @holds, %{"v" => version})
    holds
  end
end
