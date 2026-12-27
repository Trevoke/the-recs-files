defmodule RecsService.Copy do
  alias RecsService.{Attachments, Config, Relate, RelateProcess, Stamp, Start, StoreCheck}

  @holds """
  RETURN EXISTS { MATCH (k:Clock {id: 'recs'}) WHERE k.last = datetime($v) }
    OR EXISTS { MATCH (r:Record) WHERE r.recorded_at = datetime($v) }
    OR EXISTS { MATCH (s:StatusChange) WHERE s.at = datetime($v) }
    OR EXISTS { MATCH (p:Proposal) WHERE p.recorded_at = datetime($v) OR datetime($v) IN p.revised_at }
    OR EXISTS { MATCH (m:EdgeMove) WHERE m.at = datetime($v) } AS holds
  """

  def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

  # UC-285 §3, §3a, §3b, §3c, §3d, §3d1: Start the records service
  # BR-270: A start reads the copy only where the records store is missing
  # BR-272 §1: A first start with no copy makes an empty records store
  # BR-273: A start takes only a folder not there or empty
  def start_link(opts) do
    {store, copy} = {Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy)}
    RelateProcess.make_folder!(Path.dirname(folder_of(store)))
    begin(store, copy)
    :ignore
  rescue
    error -> {:error, {error, __STACKTRACE__}}
  end

  defp begin(store, copy) do
    case holds(store) do
      :records_store ->
        refuse_no_records_store!(store)

      :other_files ->
        refuse_other_files!(store)

      _ when copy != nil ->
        with_clone(store, copy, fn _cloned -> :ok end, &take(&1, store, copy))

      :cut_short ->
        clear!(store)
        begin(store, copy)

      :nothing ->
        :ok
    end
  end

  # BR-273 §5: A start takes only a folder not there or empty
  # docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org: What a relate serve killed as it makes a store leaves before its log is its lock and writer files, each empty or whole, and one refused over another program's manifest leaves them too
  @cut_short %{
    ".cypherlite.lock" => ["", "CYPHERLITE-LOCK-v1 root\n"],
    ".cypherlite.writer" => [""],
    "wal" => %{
      ".cypherlite.lock" => ["", "CYPHERLITE-LOCK-v1 wal\n"],
      ".cypherlite.writer" => [""],
      "00000001.log" => ["", "M", "MD", "MDB", "MDBW", "MDBWA", "MDBWAL", "MDBWAL0"]
    }
  }

  # BR-270 §1: A start reads the copy only where the records store is missing
  # BR-273: A start takes only a folder not there or empty
  defp holds(store) do
    folder = folder_of(store)

    case names(folder) do
      {:ok, []} -> :nothing
      {:ok, _} -> if records_store?(folder), do: :records_store, else: if(left?(folder <> "/.", @cut_short), do: :cut_short, else: :other_files)
      {:error, _} -> if File.lstat(folder) == {:error, :enoent}, do: :nothing, else: :records_store
    end
  end

  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp names(folder) do
    with {:ok, names} <- :file.list_dir_all(folder), do: {:ok, Enum.map(names, &if(is_list(&1), do: List.to_string(&1), else: &1))}
  end

  defp records_store?(folder) do
    manifest = said(Path.join(folder, "manifest.json"), &File.read/1, "")

    Enum.all?([~s("format_version"), ~s("next_node_id")], &(manifest =~ &1)) or
      Enum.any?(["nodes", "relationships"], fn kind -> Enum.any?(said(Path.join(folder, kind), &names/1, []), &String.ends_with?(&1, ".parquet")) end) or
      Enum.any?(said(Path.join(folder, "wal"), &names/1, []), &(&1 =~ ~r/\A\d{8}\.log\z/ and log?(Path.join([folder, "wal", &1]))))
  end

  defp log?(path), do: said(path, fn path -> File.open(path, [:read], &IO.binread(&1, 8)) end, "") == "MDBWAL01"

  defp said(path, ask, none) do
    case ask.(path) do
      {:ok, said} -> said
      {:error, cause} when cause in [:enoent, :enotdir, :eisdir] -> none
      {:error, cause} -> RelateProcess.refuse!(path, cause)
    end
  end

  defp left?(path, held) do
    case {held, File.lstat(path)} do
      {%{}, {:ok, %File.Stat{type: :directory}}} -> Enum.all?(said(path, &names/1, []), &(held[&1] != nil and left?(Path.join(path, &1), held[&1])))
      {[_ | _], {:ok, %File.Stat{type: :regular, size: size}}} when size < 100 -> said(path, &File.read/1, nil) in held
      _ -> false
    end
  end

  # BR-273 §5: A start takes only a folder not there or empty
  # docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org: What a relate serve killed as it makes a store leaves before its log is its lock and writer files, each empty or whole, and one refused over another program's manifest leaves them too
  defp clear!(store) do
    alone(store, fn ->
      if holds(store) == :cut_short do
        Process.sleep(500)
        if holds(store) == :cut_short, do: clear_folder!(folder_of(store))
      end
    end)
  end

  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  # docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org: On Linux an abstract local socket name is held by one process at a time, makes no file, and is free once that process ends, however it ends
  defp alone(store, fun, tries \\ 200) do
    {:ok, %File.Stat{major_device: device, inode: inode}} = File.stat(folder_of(store))

    case :gen_tcp.listen(0, ifaddr: {:local, <<0, "recs-service-#{device}-#{inode}">>}) do
      {:ok, held} ->
        try do
          fun.()
        after
          :gen_tcp.close(held)
        end

      {:error, :eaddrinuse} when tries > 0 ->
        Process.sleep(50)
        alone(store, fun, tries - 1)

      {:error, cause} ->
        RelateProcess.refuse!(folder_of(store), cause)
    end
  end

  defp clear_folder!(folder) do
    {wal, files} = Map.pop!(@cut_short, "wal")
    log = Path.join(folder, "wal")
    paths = Enum.map(Map.keys(files), &Path.join(folder, &1)) ++ Enum.map(Map.keys(wal), &Path.join(log, &1))

    for path <- paths, do: gone!(path, File.rm(path))
    gone!(log, File.rmdir(log))
  end

  defp gone!(_path, :ok), do: :ok
  defp gone!(_path, {:error, cause}) when cause in [:enoent, :enotdir, :eexist, :enotempty], do: :ok
  defp gone!(path, {:error, cause}), do: RelateProcess.refuse!(path, cause)

  # UI-158 §12, §13: The reply the service gives when a start fails
  defp refuse_other_files!(store) do
    another = if Config.store_set?(), do: "to name another folder, set RECS_STORE to it", else: "to start in it, move them to another folder"
    raise ArgumentError, store <> " holds other files and no records store; " <> another
  end

  # BR-273: A start takes only a folder not there or empty
  # docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org: A read-only open writes nothing and tells another Relate database from an empty records store, and data files with no manifest read as empty
  @foreign """
  MATCH (n) WITH count(n) AS nodes, count(CASE WHEN n:Clock OR n:Record OR n:Part THEN 1 END) AS known
  RETURN nodes > 0 AND known = 0 AS foreign
  """

  defp refuse_no_records_store!(store) do
    refuse_unnamed_files!(store)
    RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
    {output, _} = RelateProcess.run(Config.relate_bin(), ["-d", folder_of(store), "--read-only", "--json", @foreign])
    if output =~ ~s("foreign":true), do: refuse_other_files!(store)
  end

  # UC-285 §3a, §3b, §3c: Start the records service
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

  # UC-285 §3a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp refuse_unreadable_link!(store) do
    place = place(store)
    unread? = match?({:ok, %File.Stat{type: :symlink}}, File.lstat(place)) and match?({:error, _}, :file.read_link(place))
    if unread? or not String.valid?(place), do: RelateProcess.refuse!(folder_of(store), :einval)
  end

  # UC-285 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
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
    with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
    with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)

    try do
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

  # UC-285 §3a1: Start the records service
  # ADR-205 §Decision: Take each record change's version from Relate's clock
  defp check_clone!(cloned, copy, version) do
    if version != nil and not holds?(cloned, version),
      do: raise(ArgumentError, copy <> ": relate clone gave a clone that does not hold its latest record change")

    case Relate.query!(cloned, "MATCH (p:Part) RETURN count(p) AS n") do
      [%{"n" => 0}] -> true
      _ -> raise ArgumentError, copy <> ": " <> StoreCheck.earlier_shape_line()
    end
  end

  # BR-273: A start takes only a folder not there or empty
  # UC-285 §3a1, §3d, §3d1: Start the records service
  # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
  # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
  # ADR-220 §Decision: Copy the records store with relate clone while the service runs
  defp take(clone, store, copy) do
    refuse_unreadable_link!(store)

    case holds(store) do
      :records_store ->
        refuse_no_records_store!(store)

      :other_files ->
        refuse_other_files!(store)

      :cut_short ->
        clear!(store)
        take(clone, store, copy)

      :nothing ->
        :ok = Attachments.take!(Attachments.folder(copy), Attachments.folder(store))
        put(clone, store, copy)
    end
  end

  # BR-273 §4: A start takes only a folder not there or empty
  defp put(clone, store, copy) do
    place = place(store)

    with {:ok, %File.Stat{mode: mode}} <- File.stat(place),
         {:error, cause} <- File.chmod(clone, Bitwise.band(mode, 0o7777)),
         do: RelateProcess.refuse!(clone, cause)

    case File.rename(clone, place) do
      :ok -> :ok
      {:error, cause} when cause in [:eexist, :enotempty] -> take(clone, store, copy)
      {:error, cause} -> raise ArgumentError, refusal(store, place, cause)
    end
  end

  # UI-158: The reply the service gives when a start fails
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
