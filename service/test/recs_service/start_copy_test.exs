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

      assert Enum.reduce_while(1..500, false, fn _, _ ->
               if relate_serves(store) == [], do: (Process.sleep(10) && {:cont, false}), else: {:halt, true}
             end), "a relate serve holds the records store"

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
end
