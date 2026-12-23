defmodule RecsService.StartCopyTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{RelateProcess, Writer}

  @did_not_start "the service did not start: "
  @titles ["A late book is fined", "A reserved book is refused", "A lost book is replaced"]
  @held_files [".cypherlite.lock", ".cypherlite.writer", "wal/.cypherlite.lock", "wal/.cypherlite.writer"]

  # docs/knowledge-base/a-writing-relate-serve-that-writes-nothing-can-still-change-two-statistics-in-its-stores-manifest.org: A writing relate serve that writes nothing can still change two statistics in its store's manifest
  defp snapshot(folder) do
    case File.ls(folder) do
      {:error, :enoent} ->
        :absent

      {:ok, _} ->
        for path <- Path.wildcard(Path.join(folder, "**"), match_dot: true),
            relative = Path.relative_to(path, folder),
            relative not in @held_files do
          cond do
            File.dir?(path) -> {relative, :folder}
            relative == "manifest.json" -> {relative, path |> File.read!() |> String.split("\n") |> Enum.reject(&(&1 =~ ~r/"bytes_per_(node|rel)"/))}
            true -> {relative, File.read!(path)}
          end
        end
        |> Enum.sort()
    end
  end

  # BR-244 §1: A proposed record's text cites a record with no words of its own
  defp write_rules!(store, titles) do
    {:ok, ids} =
      RelateProcess.with_store(store, fn conn ->
        {:ok, writer} = Writer.start_link(conn: conn, name: nil)

        try do
          for title <- titles, do: late_book_fined!(writer, %{"title" => title})["?late"]
        after
          GenServer.stop(writer)
        end
      end)

    ids
  end

  defp store_with!(titles) do
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    write_rules!(store, titles)
    store
  end

  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
  defp copy_as_checked_out!(from, to) do
    File.mkdir_p!(Path.dirname(to))
    File.cp_r!(from, to)
    for file <- @held_files, do: File.rm!(Path.join(to, file))
    to
  end

  defp store_as_copied!(from) do
    to = Path.join(make_folder!("recs-test-store-parent"), "store")
    File.cp_r!(from, to)
    to
  end

  defp worktree!(copy_from \\ nil) do
    worktree = make_folder!("recs-test-worktree")
    File.mkdir_p!(Path.join(worktree, ".git"))
    File.mkdir_p!(Path.join(worktree, "service"))
    if copy_from, do: copy_as_checked_out!(copy_from, Path.join(worktree, "records/store"))
    {Path.join(worktree, "service"), Path.join(worktree, "records/store")}
  end

  defp refused_lines({:exited, %{status: status, stdout: stdout, stderr: stderr}}) do
    assert status == 1, "the start ends with exit status 1"
    assert stdout == "", "nothing is written to standard output"
    assert [_ | _] = lines = String.split(stderr, "\n"), "standard error holds lines"
    assert List.last(lines) == "", "standard error ends with a line end"
    Enum.drop(lines, -1)
  end

  defp refused_lines(other), do: flunk("the service did not end its start: #{inspect(other)}")

  defp closed!(folder) do
    File.chmod!(folder, 0o555)
    on_exit(fn -> File.chmod!(folder, 0o755) end)
    folder
  end

  defp refused_line!(started) do
    assert [line] = refused_lines(started), "one line is said"
    line
  end

  defp answer(started) do
    {:answering, %{http_port: port}} = started
    reply = http_get(port, "/projections/BR")
    stop_service(started)
    reply
  end

  defp each_lacks(store, copy) do
    [
      @did_not_start <>
        "the records store it writes, at #{store}, and the copy, at #{copy}, each hold a record change the other lacks; neither was changed",
      "to start on one, move the other to another folder and start the service again, then propose again what only the one you moved held"
    ]
  end

  defp copy_ahead(store, copy),
    do: [@did_not_start <> "the copy, at #{copy}, holds a record change the records store it writes, at #{store}, lacks; neither was changed"]

  defp relate_failing_clone do
    script = Path.join(make_folder!("recs-test-clone-fails"), "relate")

    File.write!(script, """
    #!/bin/sh
    if [ "$1" = clone ]; then exit 1; fi
    exec #{RecsService.Config.relate_bin()} "$@"
    """)

    File.chmod!(script, 0o755)
    script
  end

  defp relate_slow_failing_clone do
    script = Path.join(make_folder!("recs-test-clone-slow"), "relate")

    File.write!(script, """
    #!/bin/sh
    if [ "$1" = clone ]; then sleep 3; exit 1; fi
    exec #{RecsService.Config.relate_bin()} "$@"
    """)

    File.chmod!(script, 0o755)
    script
  end

  # BR-256 §2: However the service ends, nothing it started still holds its records store
  test "a service ended by kill -KILL or kill -TERM while relate clone runs leaves no relate serve, and a start with relate gives the rule" do
    base = store_with!([Enum.at(@titles, 0)])

    for signal <- ["KILL", "TERM"] do
      store = store_as_copied!(base)
      {folder, _} = worktree!(base)
      %{os_pid: os_pid} = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_slow_failing_clone()}, folder)

      assert [_ | _] = relate_serve_held(store), "a relate serve holds the records store"

      Process.sleep(500)
      {_, 0} = System.cmd("kill", ["-" <> signal, Integer.to_string(os_pid)])

      assert relate_serves_gone?(store), "after kill -#{signal} no relate serve holds the records store within 5 seconds"
      assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ rule_id(base), "a start with relate gives the rule"
    end
  end

  # UC-232 §3, §4: Start the records service
  # BR-249 §2, §8: Starting the records service loses no record change
  test "a records store with one more rule than the copy is started as it is, and the copy is left with its two lock files" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    [ahead] = write_rules!(store, [Enum.at(@titles, 1)])
    {folder, copy} = worktree!(base)
    before = snapshot(copy)

    reply = answer(run_service(%{"RECS_STORE" => store}, folder))

    assert reply =~ ahead, "the records store's rule is given"
    assert snapshot(copy) == before, "the copy is as it was but for its lock files"
    assert File.read!(Path.join(copy, ".cypherlite.lock")) == "CYPHERLITE-LOCK-v1 root\n", "the copy's lock file names its root role"
    assert File.read!(Path.join(copy, "wal/.cypherlite.lock")) == "CYPHERLITE-LOCK-v1 wal\n", "the copy's write-ahead log lock file names its wal role"
    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
  end

  # UC-232 §3c, §3c1: Start the records service
  # BR-249 §3: Starting the records service loses no record change
  # UI-133: The reply the service gives when it refuses to start
  # IO-185 §1: Exit status and stream of a start that fails
  test "a records store and a copy that each hold a rule of their own are refused, and left as they were" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    write_rules!(store, [Enum.at(@titles, 1)])
    other = store_as_copied!(base)
    write_rules!(other, [Enum.at(@titles, 2)])
    {folder, copy} = worktree!(other)
    {store_before, copy_before} = {snapshot(store), snapshot(copy)}

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == each_lacks(store, copy)

    assert snapshot(store) == store_before, "the records store is as it was"
    assert snapshot(copy) == copy_before, "the copy is as it was"
    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
  end

  # BR-249: Starting the records service loses no record change
  # UI-137: The reply the service gives when a start fails
  test "a copy with one more rule is refused, for a records store as it was copied, one not there and an empty one, and nothing is made" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])

    as_copied = store_as_copied!(base)
    not_there = Path.join(make_folder!("recs-test-store-parent"), "store")
    empty = Path.join(make_folder!("recs-test-store-parent"), "store")
    File.mkdir_p!(empty)

    for store <- [as_copied, not_there, empty] do
      {folder, copy} = worktree!(ahead)
      {store_before, copy_before} = {snapshot(store), snapshot(copy)}

      assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == copy_ahead(store, copy)

      assert snapshot(store) == store_before, "the records store is as it was: #{store}"
      assert snapshot(copy) == copy_before, "the copy is as it was"
      assert Enum.reject(File.ls!(Path.dirname(store)), &(&1 == "store")) == [], "no .copy- folder is left beside the records store"
    end

    refute File.exists?(not_there), "the records store that was not there is still not there"
    assert File.ls!(empty) == [], "the empty records store is still empty"
  end

  # UC-232 §3e, §3e1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a copy whose manifest.json cannot be read is refused with its path, for a records store there and not there" do
    base = store_with!([Enum.at(@titles, 0)])
    there = store_as_copied!(base)
    not_there = Path.join(make_folder!("recs-test-store-parent"), "store")

    for store <- [there, not_there] do
      {folder, copy} = worktree!(base)
      File.write!(Path.join(copy, "manifest.json"), "<<<")
      {store_before, copy_before} = {snapshot(store), snapshot(copy)}

      assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) ==
               [@did_not_start <> copy <> ": Failed to clone database: storage error: expected value at line 1 column 1"]

      assert snapshot(store) == store_before, "the records store is as it was"
      assert snapshot(copy) == copy_before, "the copy is as it was"
    end
  end

  # BR-249: Starting the records service loses no record change
  test "a copy that holds no record change is started on the records store, or on an empty one where it is not there" do
    store = store_with!([Enum.at(@titles, 0)])
    id = rule_id(store)
    empty = Path.join(make_folder!("recs-test-store-parent"), "store")
    write_rules!(empty, [])
    {folder, _} = worktree!(empty)

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ id, "the records store's rule is given"

    not_there = Path.join(make_folder!("recs-test-store-parent"), "store")
    assert answer(run_service(%{"RECS_STORE" => not_there}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  defp rule_id(store) do
    {:ok, id} =
      RelateProcess.with_store(store, fn conn ->
        [%{"id" => id}] = rows!(conn, "MATCH (r:Record:BR) RETURN r.id AS id")
        id
      end)

    id
  end

  # BR-249 §4: Starting the records service loses no record change
  # UC-232 §3a: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "where the copy is the records store itself, by its path or a link, or there is no copy, relate is not asked to clone" do
    base = store_with!([Enum.at(@titles, 0)])
    id = rule_id(base)
    script = %{"RECS_RELATE_BIN" => relate_failing_clone()}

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

  # BR-249 §4: Starting the records service loses no record change
  # UC-232 §3a: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store and a copy apart are compared by relate clone, which is asked" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    {folder, copy} = worktree!(base)

    [line] = refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_failing_clone()}, folder))

    assert String.starts_with?(line, @did_not_start <> copy <> ":"), "the copy that relate clone could not read is named"

    # UI-137: The reply the service gives when a start fails
    assert line == @did_not_start <> copy <> ": relate clone ended with exit status 1", "the copy, and what relate clone ended with, are said"
  end

  # UC-232 §3d, §3d1: Start the records service
  # BR-253 §1: A first start with no copy makes an empty records store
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

  # UC-232 §3d, §3d1: Start the records service
  # BR-253 §1: A first start with no copy makes an empty records store
  test "in a worktree with no copy, a records store that is not there is made empty" do
    {folder, _} = worktree!()
    store = Path.join(make_folder!("recs-test-store-parent"), "store")

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a records store another relate serve holds is refused as locked, and the copy holds no lock file" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    {folder, copy} = worktree!(base)

    {:ok, [line]} = RelateProcess.with_store(store, fn _conn -> refused_lines(run_service(%{"RECS_STORE" => store}, folder)) end)

    assert String.starts_with?(line, @did_not_start <> "storage locked: ")
    refute File.exists?(Path.join(copy, ".cypherlite.lock")), "the copy holds no lock file"
    refute File.exists?(Path.join(copy, "wal/.cypherlite.lock")), "the copy holds no write-ahead log lock file"
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  # BR-249 §3: Starting the records service loses no record change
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
  # UC-232 §3, §4: Start the records service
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

  # UC-232 §3, §4: Start the records service
  # UI-137: The reply the service gives when a start fails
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
  # BR-249 §3: Starting the records service loses no record change
  test "a refused start makes no folder for a records store that is not there, named with a last / or /." do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])

    for ending <- ["/", "/.", "/./"] do
      store = Path.join(make_folder!("recs-test-store-parent"), "store")
      {folder, copy} = worktree!(ahead)

      assert refused_lines(run_service(%{"RECS_STORE" => store <> ending}, folder)) == copy_ahead(store <> ending, copy)

      assert File.ls!(Path.dirname(store)) == [], "the folder of the records store is still not there for #{ending}"
    end
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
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

  # UC-232 §3, §4: Start the records service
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

  # BR-249 §2: Starting the records service loses no record change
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

  # UC-232 §3e, §3e1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a copy that cannot be written into is refused by the path of the lock file that cannot be written" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = store_as_copied!(base)
    closed!(copy)

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, ".cypherlite.lock") <> ": permission denied"
  end

  # UC-232 §3e, §3e1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a copy with no wal/ is refused by the path of the lock file that cannot be written, and no wal/ is made" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = store_as_copied!(base)
    File.rm_rf!(Path.join(copy, "wal"))

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, "wal/.cypherlite.lock") <> ": no such file or directory"

    refute File.exists?(Path.join(copy, "wal")), "the copy has no wal/ still"
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a records store in a folder no one may write into is refused by the path of the folder, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    closed = closed!(make_folder!("recs-test-closed"))
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join([closed, "none", "store"])}, folder)) ==
             @did_not_start <> Path.join(closed, "none") <> ": permission denied"
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a records store in a folder that is a file is refused by the path of the file, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    file = Path.join(make_folder!("recs-test-file"), "file")
    File.write!(file, "not a folder\n")
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join(file, "store")}, folder)) ==
             @did_not_start <> file <> ": not a directory"
  end

  for there? <- [true, false] do
    # UC-232 §4a, §4a1: Start the records service
    # UI-137: The reply the service gives when a start fails
    test "a folder for the clone that cannot be made beside a records store #{if there?, do: "that is there", else: "that is not there"} is refused by the clone's path" do
      base = store_with!([Enum.at(@titles, 0)])
      parent = make_folder!("recs-test-store-parent")
      store = Path.join(parent, "store")
      if unquote(there?), do: File.cp_r!(base, store)
      closed!(parent)
      {folder, _} = worktree!(base)
      before = snapshot(store)

      line = refused_line!(run_service(%{"RECS_STORE" => store}, folder))

      assert line =~ ~r/\A#{Regex.escape(@did_not_start <> store <> ".copy-")}[0-9a-f]{32}: permission denied\z/,
             "the clone's folder is said, with its 32 characters: #{line}"

      assert snapshot(store) == before, "the records store is as it was"
    end
  end

  for {name, said, locks?} <- [
        {"missing", "relate binary not found: ", false},
        {"../relate-missing", "relate binary not found: ", false},
        {"no-permission", "relate binary cannot be run: ", false},
        {"a-folder", "relate binary cannot be run: ", true},
        {"no-program", "relate binary cannot be run: ", true},
        {"no-interpreter", "relate binary cannot be run: ", true}
      ] do
    # UC-232 §4a, §4a1: Start the records service
    # UI-137: The reply the service gives when a start fails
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

  defp folder_with_lock!(path) do
    File.mkdir_p!(Path.join(path, "wal"))
    File.write!(Path.join(path, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
    path
  end

  # UC-232 §4: Start the records service
  # BR-249: Starting the records service loses no record change
  test "a start that holds the records store removes the folders beside it that are a clone's of an earlier start, and no other" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    beside = Path.dirname(store)
    {folder, _} = worktree!(base)

    name = fn characters -> "store.copy-" <> characters end
    clone = String.duplicate("0a1b2c3d", 4)
    {file, link, closed_name} = {name.(String.duplicate("a", 32)), name.(String.duplicate("b", 32)), name.(String.duplicate("c", 32))}

    kept_folders =
      [
        name.("20261223"),
        name.("507fcf3a"),
        name.(String.duplicate("507fcf3a", 5)),
        name.(String.slice(clone, 1..-1//1)),
        name.(clone <> "4"),
        name.(String.upcase(clone)),
        name.("mine"),
        "store.before",
        "other.copy-" <> clone
      ]

    for each <- [name.(clone) | kept_folders], do: folder_with_lock!(Path.join(beside, each))
    File.write!(Path.join(beside, file), "a file\n")
    led_to = folder_with_lock!(Path.join(make_folder!("recs-test-led-to"), "folder"))
    File.ln_s!(led_to, Path.join(beside, link))
    closed_wal = folder_with_lock!(Path.join(beside, closed_name))
    File.chmod!(Path.join(closed_wal, "wal"), 0o555)
    on_exit(fn -> File.chmod(Path.join(closed_wal, "wal"), 0o755) end)
    id = rule_id(base)

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ id, "the records store's rule is given"

    assert Enum.sort(File.ls!(beside)) == Enum.sort(["store", file, link, closed_name] ++ kept_folders),
           "the folder named for a clone alone is gone, and the one whose wal/ is closed stays"

    assert File.ls!(led_to) == ["wal"], "the folder the link leads to is as it was"
    assert File.exists?(Path.join(led_to, "wal/.cypherlite.lock")), "the folder the link leads to holds its lock file"

    File.chmod!(Path.join(closed_wal, "wal"), 0o755)
    assert answer(run_service(%{"RECS_STORE" => store <> "/."}, folder)) =~ id, "the records store's rule is given again"

    assert Enum.sort(File.ls!(beside)) == Enum.sort(["store", file, link] ++ kept_folders),
           "the folder whose wal/ was closed is gone once it is opened"
  end

  defp await_clone!(store, tries \\ 500) do
    case Path.wildcard(store <> ".copy-*/manifest.json") do
      [_ | _] = found -> found
      [] when tries > 0 -> Process.sleep(10) && await_clone!(store, tries - 1)
      [] -> flunk("no clone with a manifest.json beside #{store} within 5 seconds")
    end
  end

  # BR-256 §2: However the service ends, nothing it started still holds its records store
  # UC-232 §4: Start the records service
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a clone folder is not removed by a start that does not hold the records store, and is by the start after, with the records store alone beside itself" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    {folder, _} = worktree!(base)
    relate = RecsService.Config.relate_bin()
    script = Path.join(make_folder!("recs-test-clone-sleeps"), "relate")

    File.write!(script, """
    #!/bin/sh
    if [ "$1" = clone ]; then
      #{relate} "$@"
      status=$?
      sleep 5
      exit $status
    fi
    exec #{relate} "$@"
    """)

    File.chmod!(script, 0o755)

    %{os_pid: os_pid} = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)
    [manifest] = await_clone!(store)
    clone = Path.dirname(manifest)

    assert String.starts_with?(refused_line!(run_service(%{"RECS_STORE" => store}, folder)), @did_not_start <> "storage locked: ")
    assert File.exists?(manifest), "the clone's folder is still there, with its manifest.json"

    {_, 0} = System.cmd("kill", ["-KILL", Integer.to_string(os_pid)])
    assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
    assert File.exists?(manifest), "the clone's folder is still there once the first start is killed"
    assert File.dir?(clone)

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ rule_id(base), "the records store's rule is given"
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  test "the folder of a records store named / stays /, and a last / and /. are taken off any other" do
    assert RecsService.Copy.folder_of("/") == "/"
    assert RecsService.Copy.folder_of("/.") == "/"
    assert RecsService.Copy.folder_of("/x/store/./") == "/x/store"
  end

  # BR-249 §4: Starting the records service loses no record change
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "where the copy is the records store itself, spelled through a folder that is not there and .., relate is not asked to clone" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    for file <- @held_files, do: File.cp!(Path.join(base, file), Path.join(copy, file))
    store = Path.join([Path.dirname(folder), "none", "..", "records/store"])

    assert answer(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_failing_clone()}, folder)) =~ rule_id(base),
           "the records store's rule is given"
  end

  defp take_names!(store, globs \\ []) do
    File.rm!(Path.join(store, "manifest.json"))
    File.rm_rf!(Path.join(store, ".relate"))
    for glob <- globs, file <- Path.wildcard(Path.join(store, glob)), do: File.rm!(file)
    store
  end

  defp bytes(folder) do
    for path <- Path.wildcard(Path.join(folder, "**"), match_dot: true), into: %{} do
      {Path.relative_to(path, folder), if(File.dir?(path), do: :folder, else: File.read!(path))}
    end
  end

  defp unnamed_line(given), do: [@did_not_start <> given <> " holds data files that no manifest.json names"]

  defp refused_unnamed!(base, none, prepare) do
    for {name, from} <- [{"one rule", base}, {"no record change", none}] do
      {given, store} = prepare.(store_as_copied!(base))
      {folder, copy} = worktree!(from)
      {store_before, copy_before} = {snapshot(store), snapshot(copy)}
      {store_bytes, copy_bytes} = {bytes(store), bytes(copy)}

      assert refused_lines(run_service(%{"RECS_STORE" => given}, folder)) == unnamed_line(given),
             "the start is refused, with a copy of #{name}"

      assert snapshot(store) == store_before, "the records store is as it was, with a copy of #{name}"
      assert snapshot(copy) == copy_before, "the copy is as it was, with a copy of #{name}"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store, with a copy of #{name}"
      assert bytes(store) == store_bytes, "the records store holds the same files, lock and writer files too, with a copy of #{name}"
      assert bytes(copy) == copy_bytes, "the copy holds the same files, lock and writer files too, with a copy of #{name}"
    end
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-249: Starting the records service loses no record change
  test "a records store of data files no manifest.json names, with no manifest.json and no .relate/, is refused, as STORE/." do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      {take_names!(store) <> "/.", store}
    end)
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-249: Starting the records service loses no record change
  test "a records store of data files no manifest.json names, and no write-ahead log, is refused, as a link to it" do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      take_names!(store, ["wal/*.log"])
      link = Path.join(make_folder!("recs-test-link"), "store")
      File.ln_s!(store, link)
      {link, store}
    end)
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-249: Starting the records service loses no record change
  test "a records store of data files whose manifest.json, written after, names none, is refused" do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      take_names!(store)
      {:ok, :ok} = RelateProcess.with_store(store, fn _ -> :ok end)
      {store, store}
    end)
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a records store whose manifest.json holds <<< is refused with Relate's line" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "manifest.json"), "<<<")
    {folder, _} = worktree!(base)

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) ==
             [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
  end

  # BR-249 §2: Starting the records service loses no record change
  test "a records store with a data file its manifest.json does not name, beside a version, is started as it is" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "nodes/0-262144-left.parquet"), "left")
    {folder, _} = worktree!(base)

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ rule_id(base), "the records store's rule is given"
  end

  # BR-256 §2: However the service ends, nothing it started still holds its records store
  # UC-232 §4: Start the records service
  test "a first start cut short, with a data file no manifest.json names, is started on as an empty records store" do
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
    {folder, _} = worktree!(store_with!([]))

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a records store whose manifest.json holds <<< is refused with Relate's line at the first start of a relate that never ran" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "manifest.json"), "<<<")
    {folder, _} = worktree!(base)
    home = make_folder!("recs-test-home")

    env = %{"RECS_STORE" => store, "HOME" => home, "XDG_CONFIG_HOME" => Path.join(home, "config")}

    assert refused_lines(run_service(env, folder)) == [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
  end

  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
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
end
