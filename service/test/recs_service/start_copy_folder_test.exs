defmodule RecsService.StartCopyFolderTest do
  use RecsService.RelateCase, async: false
  use RecsService.StartCopyCase

  alias RecsService.RelateProcess

  defp clone_not_latest(copy), do: [@did_not_start <> copy <> ": relate clone gave a clone that does not hold its latest record change"]

  defp mode_of(folder), do: Bitwise.band(File.stat!(folder).mode, 0o7777)

  defp take_names!(store, globs \\ []) do
    File.rm!(Path.join(store, "manifest.json"))
    File.rm_rf!(Path.join(store, ".relate"))
    for glob <- globs, file <- Path.wildcard(Path.join(store, glob)), do: File.rm!(file)
    store
  end

  defp unnamed_line(given), do: [@did_not_start <> given <> " holds data files that no manifest.json names"]

  defp refused_unnamed!(base, none, prepare) do
    for {name, from} <- [{"a copy of one rule", base}, {"a copy of no record change", none}, {"no copy", nil}] do
      {given, store} = prepare.(store_as_copied!(base))
      {folder, copy} = worktree!(from)
      {store_before, copy_before} = {snapshot(store), snapshot(copy)}
      {store_bytes, copy_bytes} = {bytes(store), bytes(copy)}

      assert refused_lines(run_service(%{"RECS_STORE" => given}, folder)) == unnamed_line(given),
             "the start is refused, with #{name}"

      assert snapshot(store) == store_before, "the records store is as it was, with #{name}"
      assert snapshot(copy) == copy_before, "the copy is as it was, with #{name}"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store, with #{name}"
      assert bytes(store) == store_bytes, "the records store holds the same files, lock and writer files too, with #{name}"
      assert bytes(copy) == copy_bytes, "the copy holds the same files, lock and writer files too, with #{name}"
    end
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  # BR-270: A start reads the copy only where the records store is missing
  test "a records store of data files no manifest.json names, with no manifest.json and no .relate/, is refused, as STORE/." do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      {take_names!(store) <> "/.", store}
    end)
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  # BR-270: A start reads the copy only where the records store is missing
  test "a records store of data files no manifest.json names, and no write-ahead log, is refused, as a link to it" do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      take_names!(store, ["wal/*.log"])
      link = Path.join(make_folder!("recs-test-link"), "store")
      File.ln_s!(store, link)
      {link, store}
    end)
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  # BR-270: A start reads the copy only where the records store is missing
  test "a records store of data files whose manifest.json, written after, names none, is refused" do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      take_names!(store)
      {:ok, :ok} = with_store(store, fn _ -> :ok end)
      {store, store}
    end)
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a records store whose manifest.json holds <<< is refused with Relate's line" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "manifest.json"), "<<<")
    {folder, _} = worktree!(base)

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) ==
             [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
  end

  # BR-270 §2: A start reads the copy only where the records store is missing
  test "a records store with a data file its manifest.json does not name, beside a version, is started as it is" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "nodes/0-262144-left.parquet"), "left")
    {folder, _} = worktree!(base)

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ rule_id(base), "the records store's rule is given"
  end

  defp cut_short_store! do
    Process.flag(:trap_exit, true)
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    {:ok, relate} = RelateProcess.start_link(bin: RecsService.Config.relate_bin(), store: store, name: nil)
    os_pid = RelateProcess.os_pid(relate)
    on_exit(fn -> System.cmd("kill", ["-KILL", Integer.to_string(os_pid)], stderr_to_stdout: true) end)
    %{start: {m, f, a}} = RecsService.Relate.child_spec(relate: relate, name: nil)
    {:ok, conn} = apply(m, f, a)
    :ok = RecsService.Schema.ensure(conn)
    {_, 0} = System.cmd("kill", ["-KILL", Integer.to_string(os_pid)])
    assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
    refute File.exists?(Path.join(store, "manifest.json")), "no manifest.json is written"
    File.mkdir_p!(Path.join(store, "nodes"))
    File.write!(Path.join(store, "nodes/0-262144-cut.parquet"), "cut")
    store
  end

  # BR-256 §2: However the service ends, nothing it started still holds its records store
  # UC-313 §4: Start the records service
  test "a first start cut short, with a data file no manifest.json names, is there, and started on as an empty records store, whatever the copy holds" do
    store = cut_short_store!()
    {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a records store whose manifest.json holds <<< is refused with Relate's line at the first start of a relate that never ran" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "manifest.json"), "<<<")
    {folder, _} = worktree!(base)
    home = make_folder!("recs-test-home")

    env = %{"RECS_STORE" => store, "HOME" => home, "XDG_CONFIG_HOME" => Path.join(home, "config")}

    assert refused_lines(run_service(env, folder)) == [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a refusal whose cause holds the path of the records store says it once" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "nodes/0-262144-left.parquet"), "left")
    File.rm_rf!(Path.join(store, ".relate"))
    File.rm_rf!(Path.join(store, "wal"))
    for file <- ~w(.cypherlite.lock .cypherlite.writer), do: File.rm_rf!(Path.join(store, file))
    {folder, _} = worktree!(base)

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) ==
             [@did_not_start <> "storage error: read-only open requires an existing database at " <> store]
  end

  # BR-270 §1: A start reads the copy only where the records store is missing
  # UC-313 §3a, §3a1: Start the records service
  # BR-272 §2: A first start with no copy makes an empty records store
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a copy is taken for a records store not there, however it is named, and for an empty one of mode 0750, and nothing else is made" do
    base = store_with!([Enum.at(@titles, 0)])
    id = rule_id(base)

    spellings = [
      {"as it is", & &1, ["store"]},
      {"with a last /", &(&1 <> "/"), ["store"]},
      {"with a last /./", &(&1 <> "/./"), ["store"]},
      {"through a folder not there and ..", &Path.join([Path.dirname(&1), "none", "..", Path.basename(&1)]), ["none", "store"]}
    ]

    for {said, spell, beside} <- spellings do
      {folder, copy} = worktree!(base)
      parent = make_folder!("recs-test-store-parent")
      store = spell.(Path.join(parent, "store"))
      copy_before = snapshot(copy)

      answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given, #{said}")
      answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given again, #{said}")

      assert snapshot(copy) == copy_before, "the copy is as it was, #{said}"
      assert Enum.sort(File.ls!(parent)) == beside, "the records store is alone but for the folder not there, #{said}"
    end

    {folder, copy} = worktree!(base)
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    File.mkdir_p!(store)
    File.chmod!(store, 0o750)
    copy_before = snapshot(copy)

    answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given for an empty folder")
    answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given again for an empty folder")

    assert snapshot(copy) == copy_before, "the copy is as it was, for an empty folder"
    assert mode_of(store) == 0o750, "the folder has the mode it had"
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  # BR-270 §1: A start reads the copy only where the records store is missing
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a copy is taken for a records store that is a link to an empty folder, and the link stays" do
    base = store_with!([Enum.at(@titles, 0)])
    id = rule_id(base)

    {folder, copy} = worktree!(base)
    disk = make_folder!("recs-test-disk")
    real = Path.join(disk, "real")
    File.mkdir_p!(real)
    parent = make_folder!("recs-test-store-parent")
    link = Path.join(parent, "store")
    File.ln_s!(real, link)
    copy_before = snapshot(copy)

    answers!(run_service(%{"RECS_STORE" => link <> "/."}, folder), id, "the copy's rule is given for a link")
    answers!(run_service(%{"RECS_STORE" => link <> "/."}, folder), id, "the copy's rule is given again for a link")

    assert File.read_link!(link) == real, "the link is as it was"
    assert File.exists?(Path.join(real, "manifest.json")), "the folder it leads to holds manifest.json"
    assert File.ls!(disk) == ["real"], "nothing is beside the folder it leads to"
    assert File.ls!(parent) == ["store"], "nothing is beside the link"
    assert snapshot(copy) == copy_before, "the copy is as it was"

    {folder, _} = worktree!(base)
    disk = make_folder!("recs-test-disk")
    File.mkdir_p!(Path.join(disk, "real"))
    File.ln_s!("real/", Path.join(disk, "second"))
    store = Path.join([disk, "none", "..", "second"])

    answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given for a link spelled through none and ..")
    answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given again for it")

    assert File.read_link!(Path.join(disk, "second")) == "real/", "the link is as it was"
    assert File.exists?(Path.join(disk, "real/manifest.json")), "the last folder holds manifest.json"
    assert Enum.sort(File.ls!(disk)) == ["none", "real", "second"], "nothing named .copy- is beside the link or the folder"
  end

  # UC-313 §3c, §3c1: Start the records service
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  # BR-272 §2: A first start with no copy makes an empty records store
  test "a copy that cannot be taken is refused, for a records store not there and an empty one, which are as they were" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])
    empty_store = store_with!([])

    named_none = take_names!(store_as_copied!(base))
    {:ok, :ok} = with_store(named_none, fn _ -> :ok end)

    cases = [
      {"data files its manifest.json does not name", named_none, nil, &unnamed_line/1},
      {"data files and no manifest.json", :no_manifest, nil, &unnamed_line/1},
      {"a node labelled Part", store_with_part_node!(Enum.at(@titles, 0)), nil, &earlier_shape/1},
      {"a clone of another store", ahead, "#{RecsService.Config.relate_bin()} clone #{base} \"$3\"", &clone_not_latest/1},
      {"a clone of an empty store", ahead, "#{RecsService.Config.relate_bin()} clone #{empty_store} \"$3\"", &clone_not_latest/1}
    ]

    for {said, from, lines, refusal} <- cases, kind <- [:not_there, :empty] do
      {folder, copy} = worktree!(if(from == :no_manifest, do: base, else: from))
      if from == :no_manifest, do: take_names!(copy)
      parent = make_folder!("recs-test-store-parent")
      store = Path.join(parent, "store")
      if kind == :empty, do: File.mkdir_p!(store)
      env = %{"RECS_STORE" => store <> "/."}
      env = if lines, do: Map.put(env, "RECS_RELATE_BIN", relate_cloning(lines)), else: env
      copy_before = snapshot(copy)

      assert refused_lines(run_service(env, folder)) == refusal.(copy), "the line is whole: #{said}, #{kind}"

      assert snapshot(copy) == copy_before, "the copy is as it was: #{said}, #{kind}"
      assert File.ls!(parent) == if(kind == :empty, do: ["store"], else: []), "nothing is made beside the records store: #{said}, #{kind}"
      assert kind != :empty or File.ls!(store) == [], "the empty folder is still empty: #{said}"
    end
  end

  defp relate_as_the_copy_gains(copy, gained, moment) do
    gain = "if [ -d #{gained} ]; then rm -rf #{copy} && mv #{gained} #{copy}; fi"
    clone = "#{RecsService.Config.relate_bin()} \"$@\""

    case moment do
      :after_the_clone -> relate_cloning("#{clone}\nstatus=$?\n#{gain}\nexit $status")
      :before_the_clone -> relate_cloning("#{gain}\n#{clone}")
    end
  end

  # BR-270 §1: A start reads the copy only where the records store is missing
  test "a copy that gains a record change as a start clones it is taken with what it held, and left with what it gained" do
    base = store_with!([Enum.at(@titles, 0)])

    for moment <- [:after_the_clone, :before_the_clone] do
      gained = store_as_copied!(base)
      write_rules!(gained, [Enum.at(@titles, 2)])
      gained_before = snapshot(gained)
      {folder, copy} = worktree!(base)
      store = Path.join(beside!(), "store")
      env = %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_as_the_copy_gains(copy, gained, moment)}

      answers!(run_service(env, folder), rule_id(base), "the rule the copy held is given, #{moment}")
      assert snapshot(copy) == gained_before, "the copy is as it was with the rule it gained, #{moment}"
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{moment}"
    end
  end

  # BR-270 §2: A start reads the copy only where the records store is missing
  test "a records store that another start makes as the copy is cloned is there, and started on as it is" do
    base = store_with!([Enum.at(@titles, 0)])
    other = store_with!([Enum.at(@titles, 2)])
    {folder, copy} = worktree!(base)
    store = Path.join(beside!(), "store")
    script = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\ncp -r #{other} #{store}\nexit $status")
    copy_before = snapshot(copy)

    answers!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder), rule_id(other), "the rule of the records store made first is given")

    assert snapshot(copy) == copy_before, "the copy is as it was"
    assert snapshot(store) == snapshot(other), "the records store made first is as it was"
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  # BR-270 §1: A start reads the copy only where the records store is missing
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "of two first starts the one that renames first is taken, and the other is refused as locked" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, _} = worktree!(base)
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    slow = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nsleep 4\nexit $status")

    first = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => slow}, folder)
    await_clone!(store)
    {:answering, %{http_port: port}} = second = run_service(%{"RECS_STORE" => store}, folder)

    on_exit(fn -> stop_service(second) end)

    assert String.starts_with?(refused_line!(await_started(first)), @did_not_start <> "storage locked: "), "the first start is refused as locked"
    assert http_get(port, "/projections/BR") =~ rule_id(base), "the second still gives the rule"
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  defp latin1_service(folder, env), do: run_service(Map.merge(%{"LANG" => "C", "LC_ALL" => "C"}, env), folder, fnu: false)

  defp without_encoding_warning(lines), do: Enum.reject(lines, &String.starts_with?(&1, "warning: the VM is running with native name encoding"))

  defp link_to_umlaut!(target) do
    parent = beside!()
    File.mkdir_p!(Path.join(parent, Path.dirname(target)))
    link = Path.join(parent, "store")
    File.ln_s!(target, link)
    {parent, link, Path.join(parent, target)}
  end

  # BR-270 §1: A start reads the copy only where the records store is missing
  # UC-313 §3a, §3a1: Start the records service
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  test "a copy is taken for a records store that is a link to a folder whose name holds ü, by a VM whose file names are latin1" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    {parent, link, place} = link_to_umlaut!("sub/bücher")
    File.mkdir_p!(place)
    copy_before = snapshot(copy)

    answers!(latin1_service(folder, %{"RECS_STORE" => link}), rule_id(base), "the copy's rule is given")

    assert File.exists?(Path.join(place, "manifest.json")), "the folder the link leads to holds manifest.json"
    assert File.ls!(Path.dirname(place)) == ["bücher"], "the folder the link leads to is alone beside itself"
    assert Enum.sort(File.ls!(parent)) == ["store", "sub"], "the link and its folder are alone"
    assert snapshot(copy) == copy_before, "the copy is as it was"
  end

  defp sh!(script, args), do: {_, 0} = System.cmd("sh", ["-ec", script, "sh" | args], stderr_to_stdout: true)

  @everything_in """
  cd "$1"
  find . -printf '%y %m %n %i %l %p\\0' | LC_ALL=C sort -z | od -An -c
  find . -type f -exec sha256sum {} + | LC_ALL=C sort
  """

  defp everything_in(folder) do
    {said, 0} = System.cmd("sh", ["-ec", @everything_in, "sh", folder], stderr_to_stdout: true)
    said
  end

  defp other_files_line(given), do: @did_not_start <> given <> " holds other files and no records store; to name another folder, set RECS_STORE to it"

  @notes_what_it_is_asked """
  #!/bin/sh
  echo "$@" >>"$0.asked"
  exit 1
  """

  defp relate_that_is_never_asked! do
    script = Path.join(make_folder!("recs-test-never-asked"), "relate")
    File.write!(script, @notes_what_it_is_asked)
    File.chmod!(script, 0o755)
    script
  end

  defp refused_as_it_was!(kinds, from) do
    for {said, prepare} <- kinds do
      parent = beside!()
      store = Path.join(parent, "store")
      File.mkdir_p!(store)
      File.write!(Path.join(parent, "notes.txt"), "a note beside")
      prepare.(store)
      before = everything_in(parent)
      {folder, copy} = worktree!(from)
      copy_before = bytes(copy)
      relate = relate_that_is_never_asked!()

      assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)) == other_files_line(store),
             "the start is refused for #{said}"

      assert everything_in(parent) == before, "the folder, and what is beside it, is as it was, for #{said}"
      assert bytes(copy) == copy_before, "the copy is as it was, for #{said}"
      refute File.exists?(relate <> ".asked"), "relate is not run, for #{said}"
    end
  end

  defp files_of_a_person do
    [
      {"a file", &File.write!(Path.join(&1, "notes.txt"), "a note")},
      {"a hidden file alone", &File.write!(Path.join(&1, ".notes"), "")},
      {"a file whose name is not UTF-8", &sh!(~S|touch "$1/$(printf 'bad\377')"|, [&1])},
      {"an empty folder", &File.mkdir_p!(Path.join(&1, "papers"))},
      {"a link to a file", &File.ln_s!("../notes.txt", Path.join(&1, "notes"))},
      {"a link to nothing", &File.ln_s!("none", Path.join(&1, "notes"))}
    ]
  end

  defp files_like_relates do
    [
      {"a file beside what a start cut short left", fn store -> sh!(~S|mkdir "$1/wal"; touch "$1/.cypherlite.lock" "$1/wal/.cypherlite.lock" "$1/notes.txt"|, [store]) end},
      {"a lock file with words of a person's", &File.write!(Path.join(&1, ".cypherlite.lock"), "keep")},
      {"a writer file with words of a person's", &File.write!(Path.join(&1, ".cypherlite.writer"), "keep")},
      {"a lock file that is a link", &File.ln_s!("../notes.txt", Path.join(&1, ".cypherlite.lock"))},
      {"a wal/ that is a link to an empty folder", fn store -> sh!(~S|mkdir "$1/../elsewhere"; ln -s ../elsewhere "$1/wal"|, [store]) end},
      {"a wal/ with a log of a person's", fn store -> sh!(~S|mkdir "$1/wal"; echo 'Monday: rain' >"$1/wal/00000001.log"|, [store]) end},
      {"a nodes/ with a file of a person's", fn store -> sh!(~S|mkdir "$1/nodes"; echo 'a note' >"$1/nodes/notes.txt"|, [store]) end},
      {"a manifest.json of another program", &File.write!(Path.join(&1, "manifest.json"), ~S|{"name": "app", "icons": []}|)},
      {"a manifest.json of another program that has a format_version", &File.write!(Path.join(&1, "manifest.json"), ~S|{"format_version": 2, "header": {"name": "pack"}}|)},
      {"each lock and writer file and empty folders", fn store -> sh!(~S|mkdir "$1/wal" "$1/nodes" "$1/relationships"; echo CYPHERLITE-LOCK-v1 root >"$1/.cypherlite.lock"; echo CYPHERLITE-LOCK-v1 wal >"$1/wal/.cypherlite.lock"; touch "$1/.cypherlite.writer" "$1/wal/.cypherlite.writer"|, [store]) end},
      {"an empty nodes/ beside an empty lock file", fn store -> sh!(~S|mkdir "$1/nodes"; touch "$1/.cypherlite.lock"|, [store]) end},
      {"an empty relationships/ beside an empty lock file", fn store -> sh!(~S|mkdir "$1/relationships"; touch "$1/.cypherlite.lock"|, [store]) end}
    ]
  end

  for {copy, from} <- [{"a copy", quote(do: store_with!([Enum.at(@titles, 0)]))}, {"no copy", nil}] do
    # BR-273 §1, §7: A start takes only a folder not there or empty
    # UC-313 §3d, §3d1: Start the records service
    # UI-158 §13: The reply the service gives when a start fails
    @tag timeout: 240_000
    test "a folder that holds no records store but a person's files is refused, with #{copy}, and is as it was" do
      refused_as_it_was!(files_of_a_person(), unquote(from))
    end

    # BR-273 §1, §7: A start takes only a folder not there or empty
    # UC-313 §3d, §3d1: Start the records service
    # UI-158 §13: The reply the service gives when a start fails
    @tag timeout: 240_000
    test "a folder whose files are named like Relate's and are not a start's is refused, with #{copy}, and is as it was" do
      refused_as_it_was!(files_like_relates(), unquote(from))
    end
  end

  # BR-273 §2: A start takes only a folder not there or empty
  test "the folder one level above another system's records store is refused, with a copy and with none, and that records store is as it was" do
    base = store_with!([Enum.at(@titles, 0)])
    museum = store_with!([Enum.at(@titles, 1)])

    for from <- [base, nil], do: refused_as_it_was!([{"another system's records store", &File.cp_r!(museum, Path.join(&1, "museum"))}], from)
  end

  # BR-273 §3: A start takes only a folder not there or empty
  test "the system's own repository, and the folder its copy is in, are refused, and the repository is as it was" do
    base = store_with!([Enum.at(@titles, 0)])

    for from <- [base, nil], within <- [".", "records"] do
      {folder, copy} = worktree!(from)
      repository = Path.dirname(folder)
      File.mkdir_p!(Path.dirname(copy))
      if from == nil, do: File.write!(Path.join(repository, "records/notes.txt"), "a note")
      File.write!(Path.join(repository, ".git/HEAD"), "ref: refs/heads/main\n")
      before = everything_in(repository)
      store = Path.join(repository, within)

      assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) == other_files_line(store), "the start is refused for #{within}"
      assert everything_in(repository) == before, "the repository is as it was, for #{within}"
      assert File.ls!(Path.dirname(repository)) |> Enum.filter(&(&1 =~ ".copy-")) == [], "no clone is left beside the repository, for #{within}"
    end
  end

  # BR-273: A start takes only a folder not there or empty
  # docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org: A read-only open writes nothing and tells another Relate database from an empty records store, and data files with no manifest read as empty
  test "a folder that holds another Relate database is refused, with a copy and with none, and is as it was" do
    base = store_with!([Enum.at(@titles, 0)])
    parent = beside!()
    other = Path.join(parent, "store")
    {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["-d", other, "--json", "UNWIND range(1, 5) AS n CREATE (:Painting {n: n})"], stderr_to_stdout: true)

    for from <- [base, nil] do
      before = everything_in(parent)
      {folder, _} = worktree!(from)

      assert refused_line!(run_service(%{"RECS_STORE" => other}, folder)) == other_files_line(other)
      assert everything_in(parent) == before, "the other Relate database is as it was"
    end
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a folder in the folder that no one may read is named, and the start is refused, with a copy and with none" do
    base = store_with!([Enum.at(@titles, 0)])

    for from <- [base, nil] do
      store = Path.join(beside!(), "store")
      wal = Path.join(store, "wal")
      File.mkdir_p!(wal)
      File.chmod!(wal, 0o000)
      on_exit(fn -> File.chmod!(wal, 0o755) end)
      {folder, _} = worktree!(from)

      assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) == @did_not_start <> wal <> ": permission denied"
      assert File.ls!(store) == ["wal"], "the folder holds what it held"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is beside the folder"
    end
  end

  # UI-158 §12: The reply the service gives when a start fails
  # BR-254 §4: RECS_STORE names another folder for the records store
  test "where the committed file names the folder that holds other files, the start says to move them" do
    {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))
    docs = Path.join(Path.dirname(folder), "docs")
    File.mkdir_p!(docs)
    File.write!(Path.join(docs, "records-store.name"), "lending-library-7k3m9x2q\n")
    home = make_folder!("recs-test-home")
    store = Path.join(home, ".local/share/the-recs-files/stores/lending-library-7k3m9x2q")
    File.mkdir_p!(store)
    File.write!(Path.join(store, "notes.txt"), "a note")

    for value <- [nil, ""] do
      env = %{"HOME" => home, "XDG_CONFIG_HOME" => Path.join(home, "config"), "RECS_STORE" => value}

      assert refused_line!(run_service(env, folder)) ==
               @did_not_start <> store <> " holds other files and no records store; to start in it, move them to another folder"

      assert File.ls!(store) == ["notes.txt"], "the folder holds the file alone"
    end
  end

  # BR-273 §1: A start takes only a folder not there or empty
  test "a file a person puts in the folder as the copy is cloned stays, and the start is refused" do
    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
    store = Path.join(beside!(), "store")
    script = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nmkdir #{store}; echo 'a note' >#{store}/notes.txt\nexit $status")
    copy_before = snapshot(copy)

    assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)) == other_files_line(store)

    assert File.read(Path.join(store, "notes.txt")) == {:ok, "a note\n"}, "the file is as it was"
    assert File.ls!(store) == ["notes.txt"], "the folder holds the file alone"
    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the folder"
    assert snapshot(copy) == copy_before, "the copy is as it was"
  end

  # BR-273 §4: A start takes only a folder not there or empty
  test "a file beside an empty folder stays as the copy takes that folder" do
    base = store_with!([Enum.at(@titles, 0)])
    store = Path.join(beside!(), "store")
    File.mkdir_p!(store)
    beside = Path.join(Path.dirname(store), "notes.txt")
    File.write!(beside, "a note")
    {folder, _} = worktree!(base)

    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the copy's rule is given")

    assert File.read(beside) == {:ok, "a note"}, "the file beside the folder is as it was"
    assert Enum.sort(File.ls!(Path.dirname(store))) == ["notes.txt", "store"], "nothing else is left beside the records store"
  end

  # BR-273 §6: A start takes only a folder not there or empty
  # UC-313 §3, §4: Start the records service
  test "a file a person put in the folder of a records store stays, whatever the copy holds" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, _} = ahead_of!(base)
    store = store_as_copied!(base)
    inside = Path.join(store, "notes.txt")
    File.write!(inside, "a note")
    {folder, _} = worktree!(ahead)

    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the records store's rule is given")

    assert File.read(inside) == {:ok, "a note"}, "the file in the folder is as it was"
  end

  # BR-273 §5: A start takes only a folder not there or empty
  # BR-270 §1: A start reads the copy only where the records store is missing
  @tag timeout: 240_000
  test "a folder that holds only what a start cut short left is taken for the copy" do
    base = store_with!([Enum.at(@titles, 0)])

    for {said, files} <- left_by_a_start() do
      store = left!(files)
      {folder, _} = worktree!(base)

      answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the copy's rule is given for #{said}")
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{said}"
    end
  end

  # BR-273 §5: A start takes only a folder not there or empty
  # BR-270 §1: A start reads the copy only where the records store is missing
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "of two starts at once on a folder a start cut short left, with a copy and with none, one answers and the other is refused, and one records store is there" do
    base = store_with!([Enum.at(@titles, 0)])

    for from <- [base, nil] do
      {folder, _} = worktree!(from)
      {_, files} = List.keyfind(left_by_a_start(), "each lock and writer file", 0)
      store = left!(files)
      begun = for _ <- 1..2, do: begin_service(%{"RECS_STORE" => store}, folder)
      started = Enum.map(begun, &await_started/1)
      on_exit(fn -> for {:answering, _} = one <- started, do: stop_service(one) end)

      assert_match [{:answering, %{http_port: port}}] = Enum.filter(started, &match?({:answering, _}, &1)), "one of the two answers"
      assert [other] = Enum.reject(started, &match?({:answering, _}, &1))
      assert refused_line!(other) =~ ~r/#{@did_not_start}storage (locked: |error: ambiguous legacy storage role)/, "the other is refused as Relate refuses a second writer"
      if from, do: assert(http_get(port, "/projections/BR") =~ rule_id(base), "the one that answers gives the copy's rule")
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
    end
  end

  for signal <- ["KILL", "TERM"] do
    # BR-270 §1: A start reads the copy only where the records store is missing
    # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
    # docs/knowledge-base/a-sigterm-that-reaches-an-erlang-vm-as-it-boots-is-dropped-with-no-trace-until-kernel-has-added-its-handler-and-a-second-one-ends-the-vm.org: A SIGTERM that reaches an Erlang VM as it boots is dropped with no trace until kernel has added its handler, and a second one ends the VM
    @tag timeout: 240_000
    test "a start ended by kill -#{signal} at any moment as it takes the copy leaves no relate serve, and the next start gives each rule" do
      base = store_with!([Enum.at(@titles, 0)])
      {ahead, added} = ahead_of!(base)
      rules = [rule_id(base), added]

      for milliseconds <- [0, 100, 200, 300, 400, 500, 700, 1500] do
        store = Path.join(beside!(), "store")
        {folder, _} = worktree!(ahead)
        starts = Path.join(folder, "starts")
        starting = "File.write!(#{inspect(starts)}, \"\")\n{:ok, _} = Application.ensure_all_started(:recs_service)"
        %{os_pid: os_pid} = begin_service(%{"RECS_STORE" => store}, folder, starting: starting)
        assert wait_until(fn -> File.exists?(starts) end, 1_000), "the service's own code is about to run within 20 seconds"
        Process.sleep(milliseconds)
        {_, 0} = System.cmd("kill", ["-" <> unquote(signal), Integer.to_string(os_pid)])
        after_it = "after kill -#{unquote(signal)} at #{milliseconds} ms"

        assert os_process_gone?(os_pid), "the start has ended within 5 seconds, #{after_it}"
        assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds, #{after_it}"
        answers!(run_service(%{"RECS_STORE" => store}, folder), rules, "the next start gives each rule, #{after_it}")
      end
    end
  end

  defp link_to_not_utf8!(from) do
    parent = beside!()
    link = Path.join(parent, "store")
    made = ~S|d="$1/$(printf 'bad\377')"; if [ -n "$3" ]; then cp -R "$3" "$d"; else mkdir "$d"; fi; ln -s "$(printf 'bad\377')" "$2"|
    {_, 0} = System.cmd("sh", ["-c", made, "sh", parent, link, from])
    {parent, link}
  end

  # BR-270 §2: A start reads the copy only where the records store is missing
  # UI-158: The reply the service gives when a start fails
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  test "a records store that is a link to a folder whose name is not UTF-8 is started on as it is, and where the folder is empty the start is refused with the link's path" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, _} = ahead_of!(base)

    for {vm, start} <- [{"UTF-8", &run_service(&2, &1)}, {"latin1", &latin1_service/2}], from <- [base, ""] do
      {folder, _} = worktree!(ahead)
      {parent, link} = link_to_not_utf8!(from)
      {:ok, before} = :file.list_dir_all(parent)
      started = start.(folder, %{"RECS_STORE" => link <> "/."})

      if from == "",
        do: assert(started |> refused_lines() |> without_encoding_warning() == [@did_not_start <> link <> ": invalid argument"], "the link and the system's words are said, by a VM whose file names are #{vm}"),
        else: answers!(started, rule_id(base), "the records store's rule is given, by a VM whose file names are #{vm}")

      assert :file.list_dir_all(parent) == {:ok, before}, "nothing is left beside the link, by a VM whose file names are #{vm}"
    end
  end

  # UI-158: The reply the service gives when a start fails
  test "what relate clone says is said by its first line that is not blank" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = Path.join(beside!(), "store")
    script = relate_cloning("printf '\\nthread main panicked at env.rs\\nnote: run\\n' >&2\nexit 101")

    assert refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)) ==
             [@did_not_start <> copy <> ": thread main panicked at env.rs"]
  end

  defp relate_noting_what_it_is_told! do
    dir = make_folder!("recs-test-relate-told")
    {relate, told} = {Path.join(dir, "relate"), Path.join(dir, "told")}

    File.write!(relate, """
    #!/bin/sh
    echo "$1 $RELATE_TELEMETRY" >>'#{told}'
    exec '#{RecsService.Config.relate_bin()}' "$@"
    """)

    File.chmod!(relate, 0o755)
    {relate, told}
  end

  # BR-267 §1, §3: The service has Relate report no usage metrics
  # UC-313 §3a1, §4: Start the records service
  test "each relate the service runs reports no usage metrics where the record keeper has turned them on, and leaves their setting as it is" do
    base = store_with!([Enum.at(@titles, 0)])
    store = Path.join(beside!(), "store")
    {folder, _} = worktree!(base)
    {relate, told} = relate_noting_what_it_is_told!()
    config = make_folder!("recs-test-config")
    setting = Path.join(config, "relate/config.json")
    File.mkdir_p!(Path.dirname(setting))
    File.write!(setting, ~s({"telemetry":true}))
    turned_on = %{"XDG_CONFIG_HOME" => config, "RELATE_TELEMETRY" => "1", "DO_NOT_TRACK" => nil}

    env = Map.merge(turned_on, %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate})
    answers!(run_service(env, folder), rule_id(base), "the copy's rule is given")

    assert told |> File.read!() |> String.split("\n", trim: true) |> Enum.uniq() |> Enum.sort() ==
             ["-d 0", "clone 0", "serve 0"],
           "each relate the service runs is told to report none"

    assert File.ls!(Path.dirname(setting)) == ["config.json"], "none of them leaves a usage event"
    assert File.read!(setting) == ~s({"telemetry":true}), "the record keeper's setting is as it was"
  end
end
