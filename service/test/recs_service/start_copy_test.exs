defmodule RecsService.StartCopyTest do
  use RecsService.RelateCase, async: false
  use RecsService.StartCopyCase

  @stopped_first @did_not_start <> "it was stopped first"

  defp closed!(folder) do
    File.chmod!(folder, 0o555)
    on_exit(fn -> File.chmod!(folder, 0o755) end)
    folder
  end

  # UC-313 §1a, §1a1: Start the records service
  # BR-256 §2: However the service ends, nothing it started still holds its records store
  # BR-270 §1: A start reads the copy only where the records store is missing
  # UI-158 §4: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start ended by kill -KILL or kill -TERM as the copy is cloned or the clone is held leaves no records store and the copy, which the next start takes; on SIGTERM it ends 1 and says that it was stopped first, that line alone" do
    base = store_with!([Enum.at(@titles, 0)])

    for signal <- ["KILL", "TERM"], {moment, called} <- [{"as the copy is cloned", "'clone '*"}, {"as the clone is held", "'serve '*.copy-*"}] do
      {folder, copy} = worktree!(base)
      copy_before = snapshot(copy)
      store = Path.join(beside!(), "store")
      {relate, held} = relate_held_at!(called)
      begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)
      stop_held!(begun, held, signal)

      ended = await_started(begun)
      if signal == "TERM", do: assert({moment, refused_line!(ended)} == {moment, @stopped_first})
      refute File.exists?(store), "the records store is not there, after kill -#{signal} #{moment}"
      assert snapshot(copy) == copy_before, "the copy is as it was, after kill -#{signal} #{moment}"
      answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the next start gives the rule, after kill -#{signal} #{moment}")
    end
  end

  # BR-293 §5: Every attachment a record points to is kept
  # ADR-226 §Decision: Copy the records store with relate clone while the service runs
  test "a start that takes the copy first takes the attachments beside it, and leaves them there" do
    base = store_with!([Enum.at(@titles, 0)])
    name = kept_name("an image", ".png")

    for attachments <- [%{name => "an image"}, %{name => "an image", "notes.txt" => "no attachment", ".gitattributes" => "* -text\n"}] do
      {folder, copy} = worktree!(base)
      store = Path.join(beside!(), "store")
      File.mkdir_p!(copy <> ".attachments")
      for {file, bytes} <- attachments, do: File.write!(Path.join(copy <> ".attachments", file), bytes)

      assert {:answering, %{http_port: port}} = started = run_service(%{"RECS_STORE" => store}, folder)
      assert http_get(port, "/attachments/" <> name) =~ ~r/\r\n\r\nan image\z/, "the service gives the image"
      assert answer(started) =~ rule_id(base), "the copy's rule is given"
      assert File.ls!(store <> ".attachments") == [name], "the image is beside the records store"
      assert Map.new(File.ls!(copy <> ".attachments"), &{&1, File.read!(Path.join(copy <> ".attachments", &1))}) == attachments, "what is beside the copy is as it was"
    end
  end

  # BR-293 §5: Every attachment a record points to is kept
  # UI-158: The reply the service gives when a start fails
  test "a start that cannot take the attachments beside the copy is refused, and makes no records store" do
    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
    store = Path.join(beside!(), "store")
    File.write!(copy <> ".attachments", "a file in the folder's place")
    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) == @did_not_start <> copy <> ".attachments: not a directory"
    refute File.exists?(store), "no records store is made"
  end

  # BR-293 §5: Every attachment a record points to is kept
  # ADR-226 §Decision: Copy the records store with relate clone while the service runs
  test "a start takes no attachment that is not as it was sent, says which, and takes the others" do
    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
    store = Path.join(beside!(), "store")
    {changed, whole} = {kept_name("a,b\n", ".csv"), kept_name("an image", ".png")}
    File.mkdir_p!(copy <> ".attachments")
    File.write!(Path.join(copy <> ".attachments", changed), "a,b\r\n")
    File.write!(Path.join(copy <> ".attachments", whole), "an image")

    %{files: {_, err}} = begun = begin_service(%{"RECS_STORE" => store}, folder)
    assert {:answering, _} = await_started(begun)
    assert File.ls!(store <> ".attachments") == [whole], "the changed file is not taken, and the other is"

    # BR-293: Every attachment a record points to is kept
    assert File.read!(err) =~ "the service did not take #{Path.join(copy <> ".attachments", changed)}: it is not as it was sent\n",
           "the start says which file it did not take, on one line"
  end

  defp kept_name(bytes, extension), do: Base.encode16(:crypto.hash(:sha256, bytes), case: :lower) <> extension

  # BR-270 §2, §3, §4: A start reads the copy only where the records store is missing
  # UC-313 §3, §4: Start the records service
  test "a records store that is there is started on as it is, and the copy is left as it was, whatever each holds" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, _} = ahead_of!(base)
    other = store_as_copied!(base)
    write_rules!(other, [Enum.at(@titles, 2)])
    [first, added, others] = @titles

    cases = [
      {"the records store holds one more", ahead, base, [first, added], []},
      {"the copy holds one more", base, ahead, [first], [added]},
      {"each holds one the other lacks", ahead, other, [first, added], [others]},
      {"the records store holds no record change", store_with!([]), base, [], [first]},
      {"the copy cannot be read", base, :unreadable, [first], []}
    ]

    for {said, store_from, copy_from, given, not_given} <- cases do
      store = store_as_copied!(store_from)
      {folder, copy} = worktree!(if(copy_from == :unreadable, do: base, else: copy_from))
      if copy_from == :unreadable, do: File.write!(Path.join(copy, "manifest.json"), "<<<")
      {store_before, copy_before} = {snapshot(store), bytes(copy)}

      started = run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_cloning("exit 1")}, folder)

      assert match?({:answering, _}, started), "the service answers, and does not end with #{inspect(started)}: #{said}"
      reply = answer(started)
      for title <- given, do: assert(reply =~ title, "each rule of the records store is given: #{said}")
      for title <- not_given, do: refute(reply =~ title, "no rule the copy alone holds is given: #{said}")
      assert snapshot(store) == store_before, "the records store is as it was: #{said}"
      assert bytes(copy) == copy_before, "the copy is byte for byte as it was, and holds no lock file: #{said}"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store: #{said}"
    end
  end

  # UC-313 §3c, §3c1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a copy whose manifest.json cannot be read is refused with its path, where the records store is not there" do
    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
    File.write!(Path.join(copy, "manifest.json"), "<<<")
    copy_before = snapshot(copy)
    store = Path.join(beside!(), "store")

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) ==
             [@did_not_start <> copy <> ": Failed to clone database: storage error: expected value at line 1 column 1"]

    assert snapshot(store) == :absent, "the records store is still not there"
    assert snapshot(copy) == copy_before, "the copy is as it was"
  end

  # UC-313 §2, §2d1, §2e1, §3: Start the records service
  # UI-158 §5, §7: The reply the service gives when a start fails
  # IO-187 §host: The file that names the service's place
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start whose place is refused, or has no address, makes no records store of the copy" do
    base = store_with!([Enum.at(@titles, 0)])
    no_address = "http://999.1.1.1:#{free_port()}"

    for {given, content, line} <- [
          {"127.0.0.1:4900", nil, fn _ -> "RECS_PLACE does not name a place: 127.0.0.1:4900" end},
          {nil, "127.0.0.1:4800\n", &(&1 <> " does not name a place: 127.0.0.1:4800")},
          {no_address, nil, fn _ -> no_address <> ": non-existing domain" end}
        ] do
      store = Path.join(beside!(), "store")
      {folder, copy} = worktree!(base, content)
      file = Path.join(Path.dirname(folder), "docs/records-service.place")
      before = {snapshot(store), snapshot(copy)}

      assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)) == @did_not_start <> line.(file)
      assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
      assert File.ls!(Path.dirname(store)) == [], "nothing is made where the records store is to be"
    end
  end

  # UC-313 §2f, §2f1, §3: Start the records service
  # UI-158 §8, §9: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start whose place is taken, or cannot be had, makes no records store of the copy, and what holds the place answers on" do
    base = store_with!([Enum.at(@titles, 0)])
    {:answering, %{http_port: port}} = holder = run_service()
    taken = "http://127.0.0.1:#{port}"
    elsewhere = "http://192.0.2.1:#{port}"

    for {given, content, why} <- [
          {taken, nil, taken <> " is taken; to name another place, set RECS_PLACE to it"},
          {nil, taken <> "\n", taken <> " is taken; to name another place, write it in docs/records-service.place"},
          {elsewhere, nil, elsewhere <> ": can't assign requested address"}
        ] do
      store = Path.join(beside!(), "store")
      {folder, copy} = worktree!(base, content)
      before = {snapshot(store), snapshot(copy)}
      started = run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)

      assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
      assert File.ls!(Path.dirname(store)) == [], "nothing is made where the records store is to be"
      assert refused_line!(started) == @did_not_start <> why
      assert http_get(port, "/projections/ADR") =~ ~r/\AHTTP\/1\.[01] 200 /, "what holds the place answers on"
    end

    stop_service(holder)
  end

  # UC-313 §2, §2f, §2f1, §3: Start the records service
  # UI-158 §9: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start has its place before it reads the copy, and another start there is refused as taken meanwhile" do
    base = store_with!([Enum.at(@titles, 0)])
    store = Path.join(beside!(), "store")
    {folder, _} = worktree!(base)
    slow = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nsleep 4\nexit $status")
    place = "http://127.0.0.1:#{free_port()}"

    first = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => slow, "RECS_PLACE" => place}, folder)
    await_clone!(store)

    assert refused_line!(run_service(%{"RECS_PLACE" => place})) ==
             @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"

    answers!(await_started(first), rule_id(base), "the first gives the copy's rule")
  end

  # BR-270: A start reads the copy only where the records store is missing
  # UC-313 §3, §4: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "where the copy is the records store itself, by its path or a link, or there is no copy, relate is not asked to clone" do
    base = store_with!([Enum.at(@titles, 0)])
    id = rule_id(base)
    script = %{"RECS_RELATE_BIN" => relate_cloning("exit 1")}

    {folder, copy} = worktree!(base)
    for file <- @held_files, do: File.cp!(Path.join(base, file), Path.join(copy, file))
    by_path = Path.join(folder, "../records/store")
    assert answer(run_service(Map.put(script, "RECS_STORE", by_path), folder)) =~ id, "the records store by its path gives its rule"

    link = Path.join(make_folder!("recs-test-link"), "store")
    File.ln_s!(copy, link)
    assert answer(run_service(Map.put(script, "RECS_STORE", link), folder)) =~ id, "the records store by a link gives its rule"

    {no_copy, _} = worktree!()
    store = store_as_copied!(base)
    assert answer(run_service(Map.put(script, "RECS_STORE", store), no_copy)) =~ id, "no copy gives the records store's rule"
  end

  # UC-313 §3c, §3c1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a copy that relate clone cannot read, and says nothing of, is named with what relate clone ended with" do
    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
    env = %{"RECS_STORE" => Path.join(beside!(), "store"), "RECS_RELATE_BIN" => relate_cloning("exit 1")}

    assert refused_line!(run_service(env, folder)) == @did_not_start <> copy <> ": relate clone ended with exit status 1"
  end

  # UC-313 §3b, §3b1: Start the records service
  # BR-272 §1: A first start with no copy makes an empty records store
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store that is not there, named with a last /. or /./, is made empty where there is no copy, or the copy holds no record change" do
    empty = Path.join(make_folder!("recs-test-store-parent"), "store")
    write_rules!(empty, [])

    for {ending, copy_from} <- [{"/.", nil}, {"/./", nil}, {"/.", empty}, {"/./", empty}] do
      {folder, _} = worktree!(copy_from)
      parent = make_folder!("recs-test-store-parent")
      store = Path.join(parent, "store") <> ending

      assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given for #{ending}"
      assert File.ls!(Path.join(parent, "store")) != [], "the records store is made for #{ending}"
    end

    {folder, _} = worktree!()
    parent = make_folder!("recs-test-store-parent")
    store = Path.join(parent, "x/y/.")

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given for x/y/."
    assert File.dir?(Path.join(parent, "x/y")), "the records store is made under the folders that were not there"
  end

  # UC-313 §3b, §3b1: Start the records service
  # BR-272 §1: A first start with no copy makes an empty records store
  test "in a worktree with no copy, a records store that is not there is made empty" do
    {folder, _} = worktree!()
    store = Path.join(make_folder!("recs-test-store-parent"), "store")

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  # UC-313 §3b, §3b1: Start the records service
  # BR-273 §5: A start takes only a folder not there or empty
  @tag timeout: 240_000
  test "in a worktree with no copy, a folder that is empty or holds only what a start cut short left is started on as an empty records store" do
    for {said, files} <- [{"nothing", []} | left_by_a_start()] do
      {folder, _} = worktree!()
      store = left!(files)

      for start <- ["the first start", "the next"] do
        started = run_service(%{"RECS_STORE" => store}, folder)
        assert match?({:answering, _}, started), "#{start} answers, on a folder that holds #{said}, and does not end with #{inspect(started)}"
        assert answer(started) =~ ~r/\r\n\r\n\[\]\z/, "#{start} gives no rule, on a folder that holds #{said}"
      end
    end
  end

  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a records store another relate serve holds is refused as locked, and the copy holds no lock file" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    {folder, copy} = worktree!(base)

    {:ok, [line]} = with_store(store, fn _conn -> refused_lines(run_service(%{"RECS_STORE" => store}, folder)) end)

    assert String.starts_with?(line, @did_not_start <> "storage locked: ")
    refute File.exists?(Path.join(copy, ".cypherlite.lock")), "the copy holds no lock file"
    refute File.exists?(Path.join(copy, "wal/.cypherlite.lock")), "the copy holds no write-ahead log lock file"
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a records store that is a file, or a folder no one may read, is refused with Relate's cause, beside a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    parent = make_folder!("recs-test-store-parent")
    file = Path.join(parent, "file")
    File.write!(file, "not a records store\n")
    closed = store_as_copied!(base)
    File.chmod!(closed, 0o000)
    on_exit(fn -> File.chmod!(closed, 0o755) end)

    for {store, cause} <- [{file, "io error: Not a directory (os error 20)"}, {closed, "storage error: inspecting the .cypherlite engine directory: Permission denied (os error 13)"}] do
      {folder, copy} = worktree!(base)
      copy_before = snapshot(copy)

      assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": " <> cause]

      assert snapshot(copy) == copy_before, "the copy is as it was"
    end
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  # UC-313 §3, §4: Start the records service
  test "a records store named with a last /. or /./ is started as the folder it names, and nothing is made inside it" do
    base = store_with!([Enum.at(@titles, 0)])

    for ending <- ["/.", "/./", "/.//."] do
      store = store_as_copied!(base)
      [ahead] = write_rules!(store, [Enum.at(@titles, 1)])
      {folder, _} = worktree!(base)
      before = snapshot(store)

      assert answer(run_service(%{"RECS_STORE" => store <> ending}, folder)) =~ ahead, "the records store's rule is given for #{ending}"

      assert snapshot(store) == before, "the records store is as it was for #{ending}"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store for #{ending}"
    end
  end

  # UC-313 §3, §4: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a relate binary named by a path relative to the folder the service is started in is asked and run, and is said as given" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    [ahead] = write_rules!(store, [Enum.at(@titles, 1)])
    {folder, _} = worktree!(base)
    File.ln_s!(RecsService.Config.relate_bin(), Path.join(Path.dirname(folder), "relate-link"))

    assert answer(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => "../relate-link"}, folder)) =~ ahead,
           "the records store's rule is given"

    assert refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => "../relate-missing"}, folder)) ==
             [@did_not_start <> "relate binary not found: ../relate-missing"]
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a refused start makes no folder for a records store that is not there, named with a last / or /." do
    part = store_with_part_node!(Enum.at(@titles, 0))

    for ending <- ["/", "/.", "/./"] do
      store = Path.join(make_folder!("recs-test-store-parent"), "store")
      {folder, copy} = worktree!(part)

      assert refused_lines(run_service(%{"RECS_STORE" => store <> ending}, folder)) == earlier_shape(copy)

      assert File.ls!(Path.dirname(store)) == [], "the folder of the records store is still not there for #{ending}"
    end
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a records store that is a link to a folder that is not there is refused with Relate's cause, not as one that is not there" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    File.ln_s!(Path.join(make_folder!("recs-test-no-disk"), "not-mounted"), store)
    {folder, copy} = worktree!(ahead)
    copy_before = snapshot(copy)

    [line] = refused_lines(run_service(%{"RECS_STORE" => store}, folder))

    assert String.starts_with?(line, @did_not_start <> store <> ": "), "the cause is Relate's, said of the records store"
    refute line =~ "the copy, at", "the copy is not said to be ahead of what was not read"
    assert snapshot(copy) == copy_before, "the copy is as it was"
  end

  # UC-313 §3, §4: Start the records service
  test "an absolute relate binary spelled through a link and .. is run as the system follows it" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    [ahead] = write_rules!(store, [Enum.at(@titles, 1)])
    {folder, _} = worktree!(base)
    real = make_folder!("recs-test-relate-real")
    File.ln_s!(RecsService.Config.relate_bin(), Path.join(real, "relate"))
    File.mkdir_p!(Path.join(real, "sub"))
    link = Path.join(make_folder!("recs-test-relate-link"), "L1")
    File.ln_s!(Path.join(real, "sub"), link)

    assert answer(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => link <> "/../relate"}, folder)) =~ ahead,
           "the records store's rule is given"
  end

  # BR-270 §2: A start reads the copy only where the records store is missing
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store spelled through a folder that is not there and .. is the records store that is there" do
    base = store_with!([Enum.at(@titles, 0)])
    parent = make_folder!("recs-test-store-parent")
    store = Path.join(parent, "store")
    File.cp_r!(base, store)
    [ahead] = write_rules!(store, [Enum.at(@titles, 1)])
    {folder, _} = worktree!(base)

    assert answer(run_service(%{"RECS_STORE" => Path.join([parent, "none", "..", "store"])}, folder)) =~ ahead,
           "the records store's rule is given"
  end

  # UC-313 §3c, §3c1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a copy that cannot be written into is refused by the path of the lock file that cannot be written" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = Path.join(beside!(), "store")
    closed!(copy)

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, ".cypherlite.lock") <> ": permission denied"
  end

  # UC-313 §3c, §3c1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a copy with no wal/ is refused by the path of the lock file that cannot be written, and no wal/ is made" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = Path.join(beside!(), "store")
    File.rm_rf!(Path.join(copy, "wal"))

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, "wal/.cypherlite.lock") <> ": no such file or directory"

    refute File.exists?(Path.join(copy, "wal")), "the copy has no wal/ still"
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a records store in a folder no one may write into is refused by the path of the folder, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    closed = closed!(make_folder!("recs-test-closed"))
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join([closed, "none", "store"])}, folder)) ==
             @did_not_start <> Path.join(closed, "none") <> ": permission denied"
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a records store in a folder that is a file is refused by the path of the file, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    file = Path.join(make_folder!("recs-test-file"), "file")
    File.write!(file, "not a folder\n")
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join(file, "store")}, folder)) ==
             @did_not_start <> file <> ": not a directory"
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  test "a folder for the clone that cannot be made beside a records store that is not there is refused by the clone's path" do
    parent = closed!(beside!())
    store = Path.join(parent, "store")
    {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))

    line = refused_line!(run_service(%{"RECS_STORE" => store}, folder))

    assert line =~ ~r/\A#{Regex.escape(@did_not_start <> store <> ".copy-")}[0-9a-f]{32}: permission denied\z/,
           "the clone's folder is said, with its 32 characters: #{line}"

    assert File.ls!(parent) == [], "nothing is made where the records store is to be"
  end

  for {name, said, locks?} <- [
        {"missing", "relate binary not found: ", false},
        {"../relate-missing", "relate binary not found: ", false},
        {"no-permission", "relate binary cannot be run: ", false},
        {"a-folder", "relate binary cannot be run: ", true},
        {"no-program", "relate binary cannot be run: ", true},
        {"no-interpreter", "relate binary cannot be run: ", true}
      ] do
    # UC-313 §4a, §4a1: Start the records service
    # UI-158: The reply the service gives when a start fails
    test "a relate binary #{name} is said as given, with nothing made beside the records store" do
      name = unquote(name)
      base = store_with!([Enum.at(@titles, 0)])
      bins = make_folder!("recs-test-bins")
      File.mkdir_p!(Path.join(bins, "a-folder"))
      File.write!(Path.join(bins, "no-permission"), "#!/bin/sh\nexit 0\n")
      File.write!(Path.join(bins, "no-program"), "not a program\n")
      File.write!(Path.join(bins, "no-interpreter"), "#!/no/such/interp\n")
      for each <- ~w(a-folder no-program no-interpreter), do: File.chmod!(Path.join(bins, each), 0o755)
      bin = if String.starts_with?(name, "."), do: name, else: Path.join(bins, name)
      {folder, copy} = worktree!(base)
      store = Path.join(make_folder!("recs-test-store-parent"), "store")

      assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => bin}, folder)) == @did_not_start <> unquote(said) <> bin

      assert File.ls!(Path.dirname(store)) == [], "nothing is made beside the records store"

      unless unquote(locks?) do
        refute File.exists?(Path.join(copy, ".cypherlite.lock")), "the copy holds no lock file"
        refute File.exists?(Path.join(copy, "wal/.cypherlite.lock")), "the copy holds no write-ahead log lock file"
      end
    end
  end

  for {name, said} <- [
        {"missing", "relate binary not found: "},
        {"../relate-missing", "relate binary not found: "},
        {"no-permission", "relate binary cannot be run: "},
        {"a-folder", "relate binary cannot be run: "},
        {"no-program", "relate binary cannot be run: "},
        {"no-interpreter", "relate binary cannot be run: "}
      ] do
    # UC-313 §4a, §4a1: Start the records service
    # UI-158: The reply the service gives when a start fails
    test "a relate binary #{name} is said as given, with nothing made beside a records store that is there" do
      name = unquote(name)
      base = store_with!([Enum.at(@titles, 0)])
      bins = make_folder!("recs-test-bins")
      File.mkdir_p!(Path.join(bins, "a-folder"))
      File.write!(Path.join(bins, "no-permission"), "#!/bin/sh\nexit 0\n")
      File.write!(Path.join(bins, "no-program"), "not a program\n")
      File.write!(Path.join(bins, "no-interpreter"), "#!/no/such/interp\n")
      for each <- ~w(a-folder no-program no-interpreter), do: File.chmod!(Path.join(bins, each), 0o755)
      bin = if String.starts_with?(name, "."), do: name, else: Path.join(bins, name)
      {folder, copy} = worktree!(base)
      store = store_as_copied!(base)
      before = bytes(store)

      assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => bin}, folder)) == @did_not_start <> unquote(said) <> bin

      assert bytes(store) == before, "the records store is as it was"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is made beside the records store"
      refute File.exists?(Path.join(copy, ".cypherlite.lock")), "the copy holds no lock file"
      refute File.exists?(Path.join(copy, "wal/.cypherlite.lock")), "the copy holds no write-ahead log lock file"
    end
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  test "the folder of a records store named / stays /, and a last / and /. are taken off any other" do
    assert RecsService.Copy.folder_of("/") == "/"
    assert RecsService.Copy.folder_of("/.") == "/"
    assert RecsService.Copy.folder_of("/x/store/./") == "/x/store"
  end

  # BR-270: A start reads the copy only where the records store is missing
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "where the copy is the records store itself, spelled through a folder that is not there and .., relate is not asked to clone" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    for file <- @held_files, do: File.cp!(Path.join(base, file), Path.join(copy, file))
    store = Path.join([Path.dirname(folder), "none", "..", "records/store"])

    assert answer(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_cloning("exit 1")}, folder)) =~ rule_id(base),
           "the records store's rule is given"
  end
end
