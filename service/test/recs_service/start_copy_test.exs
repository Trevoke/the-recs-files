defmodule RecsService.StartCopyTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{RelateProcess, Writer}

  @did_not_start "the service did not start: "
  @stopped_first @did_not_start <> "it was stopped first"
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

  defp worktree!(copy_from \\ nil, place \\ nil) do
    worktree = make_folder!("recs-test-worktree")
    File.mkdir_p!(Path.join(worktree, ".git"))
    File.mkdir_p!(Path.join(worktree, "service"))
    if copy_from, do: copy_as_checked_out!(copy_from, Path.join(worktree, "records/store"))
    if place, do: File.mkdir_p!(Path.join(worktree, "docs"))
    if place, do: File.write!(Path.join(worktree, "docs/records-service.place"), place)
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

  defp earlier_shape(copy) do
    [
      @did_not_start <>
        copy <>
        ": the store holds sections in the earlier shape (label :Part); stop the service and run `mix recs.migrate_sections --store <path>`"
    ]
  end

  defp clone_not_latest(copy), do: [@did_not_start <> copy <> ": relate clone gave a clone that does not hold its latest record change"]

  defp relate_cloning(lines) do
    script = Path.join(make_folder!("recs-test-clone-lines"), "relate")

    File.write!(script, """
    #!/bin/sh
    if [ "$1" = clone ]; then
    #{lines}
    exit $?
    fi
    exec #{RecsService.Config.relate_bin()} "$@"
    """)

    File.chmod!(script, 0o755)
    script
  end

  defp answers!(started, ids, said) do
    assert match?({:answering, _}, started), "#{said}: the service answers, and does not end with #{inspect(started)}"
    reply = answer(started)
    for id <- List.wrap(ids), do: assert(reply =~ id, said)
  end

  defp mode_of(folder), do: Bitwise.band(File.stat!(folder).mode, 0o7777)

  defp store_with_part_node!(title) do
    store = store_with!([title])
    {:ok, _} = RelateProcess.with_store(store, fn conn -> rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})") end)
    store
  end

  # UC-251 §1a, §1a1: Start the records service
  # BR-256 §2: However the service ends, nothing it started still holds its records store
  # BR-249 §2: Starting the records service loses no record change
  # UI-143 §4: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a start ended by kill -KILL as the copy is cloned, or kill -TERM then or as the clone is held, leaves no relate serve, and the next gives each rule; on SIGTERM it ends 1 and says that it was stopped first, that line alone" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    rules = [rule_id(base), added]

    for {signal, moment, called} <- [
          {"KILL", "as the copy is cloned", "'clone '*"},
          {"TERM", "as the copy is cloned", "'clone '*"},
          {"TERM", "as the clone is held", "'serve '*.copy-*"}
        ] do
      store = store_as_copied!(ahead)
      {folder, _} = worktree!(base)
      {relate, held} = relate_held_at!(called)
      begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)
      assert [_ | _] = relate_serve_held(store), "a relate serve holds the records store"
      stop_held!(begun, held, signal)

      assert relate_serves_gone?(store), "after kill -#{signal} #{moment} no relate serve holds the records store within 5 seconds"
      if signal == "TERM", do: assert({moment, refused_line!(await_started(begun))} == {moment, @stopped_first})
      answers!(run_service(%{"RECS_STORE" => store}, folder), rules, "the next start gives each rule, after kill -#{signal} #{moment}")
    end
  end

  # UC-251 §3, §4: Start the records service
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

  # UC-251 §3c, §3c1: Start the records service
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

  # BR-249 §1, §5: Starting the records service loses no record change
  # UC-251 §3b, §3b1: Start the records service
  test "a copy with one more rule replaces a records store as it was copied, and becomes the records store where it is not there or empty" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    [added] = write_rules!(ahead, [Enum.at(@titles, 1)])

    as_copied = store_as_copied!(base)
    not_there = Path.join(make_folder!("recs-test-store-parent"), "store")
    empty = Path.join(make_folder!("recs-test-store-parent"), "store")
    File.mkdir_p!(empty)

    for store <- [as_copied, not_there, empty] do
      {folder, copy} = worktree!(ahead)
      copy_before = snapshot(copy)

      answers!(run_service(%{"RECS_STORE" => store}, folder), added, "the copy's added rule is given: #{store}")

      assert snapshot(copy) == copy_before, "the copy is as it was"
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself: #{store}"
    end
  end

  # UC-251 §3e, §3e1: Start the records service
  # UI-143: The reply the service gives when a start fails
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

  # UC-251 §2, §2d1, §2e1, §3: Start the records service
  # UI-143 §5, §7: The reply the service gives when a start fails
  # IO-187 §host: The file that names the service's place
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a start whose place is refused, or has no address, replaces no records store with a copy that is ahead of it, and changes neither" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])
    no_address = "http://999.1.1.1:#{free_port()}"

    for {given, content, line} <- [
          {"127.0.0.1:4900", nil, fn _ -> "RECS_PLACE does not name a place: 127.0.0.1:4900" end},
          {nil, "127.0.0.1:4800\n", &(&1 <> " does not name a place: 127.0.0.1:4800")},
          {no_address, nil, fn _ -> no_address <> ": non-existing domain" end}
        ] do
      store = store_as_copied!(base)
      {folder, copy} = worktree!(ahead, content)
      file = Path.join(Path.dirname(folder), "docs/records-service.place")
      before = {snapshot(store), snapshot(copy)}

      assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)) == @did_not_start <> line.(file)
      assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
    end
  end

  # UC-251 §2f, §2f1, §3: Start the records service
  # UI-143 §8, §9: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a start whose place is taken, or cannot be had, replaces no records store with a copy that is ahead of it, and what holds the place answers on" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])
    {:answering, %{http_port: port}} = holder = run_service()
    taken = "http://127.0.0.1:#{port}"
    elsewhere = "http://192.0.2.1:#{port}"

    for {given, content, why} <- [
          {taken, nil, taken <> " is taken; to name another place, set RECS_PLACE to it"},
          {nil, taken <> "\n", taken <> " is taken; to name another place, write it in docs/records-service.place"},
          {elsewhere, nil, elsewhere <> ": can't assign requested address"}
        ] do
      store = store_as_copied!(base)
      {folder, copy} = worktree!(ahead, content)
      before = {snapshot(store), snapshot(copy)}
      started = run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)

      assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
      assert refused_line!(started) == @did_not_start <> why
      assert http_get(port, "/projections/ADR") =~ ~r/\AHTTP\/1\.[01] 200 /, "what holds the place answers on"
    end

    stop_service(holder)
  end

  # UC-251 §2, §2f, §2f1, §3: Start the records service
  # UI-143 §9: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a start has its place before it compares the records store with the copy, and another start there is refused as taken meanwhile" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    store = store_as_copied!(base)
    {folder, _} = worktree!(ahead)
    slow = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nsleep 4\nexit $status")
    place = "http://127.0.0.1:#{free_port()}"

    first = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => slow, "RECS_PLACE" => place}, folder)
    await_clone!(store)

    assert refused_line!(run_service(%{"RECS_PLACE" => place})) ==
             @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"

    answers!(await_started(first), added, "the first gives the added rule")
  end

  defp rule_id(store) do
    {:ok, id} =
      RelateProcess.with_store(store, fn conn ->
        [%{"id" => id}] = rows!(conn, "MATCH (r:Record:BR) RETURN r.id AS id")
        id
      end)

    id
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §3a: Start the records service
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

  # BR-249: Starting the records service loses no record change
  # UC-251 §3, §3e, §3e1: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store and a copy apart are compared by relate clone, which is asked" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    {folder, copy} = worktree!(base)

    [line] = refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_cloning("exit 1")}, folder))

    assert String.starts_with?(line, @did_not_start <> copy <> ":"), "the copy that relate clone could not read is named"

    # UI-143: The reply the service gives when a start fails
    assert line == @did_not_start <> copy <> ": relate clone ended with exit status 1", "the copy, and what relate clone ended with, are said"
  end

  # UC-251 §3d, §3d1: Start the records service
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

  # UC-251 §3d, §3d1: Start the records service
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

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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
  # UC-251 §3, §4: Start the records service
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

  # UC-251 §3, §4: Start the records service
  # UI-143: The reply the service gives when a start fails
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
    part = store_with_part_node!(Enum.at(@titles, 0))

    for ending <- ["/", "/.", "/./"] do
      store = Path.join(make_folder!("recs-test-store-parent"), "store")
      {folder, copy} = worktree!(part)

      assert refused_lines(run_service(%{"RECS_STORE" => store <> ending}, folder)) == earlier_shape(copy)

      assert File.ls!(Path.dirname(store)) == [], "the folder of the records store is still not there for #{ending}"
    end
  end

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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

  # UC-251 §3, §4: Start the records service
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

  # UC-251 §3e, §3e1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a copy that cannot be written into is refused by the path of the lock file that cannot be written" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = store_as_copied!(base)
    closed!(copy)

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, ".cypherlite.lock") <> ": permission denied"
  end

  # UC-251 §3e, §3e1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a copy with no wal/ is refused by the path of the lock file that cannot be written, and no wal/ is made" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = store_as_copied!(base)
    File.rm_rf!(Path.join(copy, "wal"))

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, "wal/.cypherlite.lock") <> ": no such file or directory"

    refute File.exists?(Path.join(copy, "wal")), "the copy has no wal/ still"
  end

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a records store in a folder no one may write into is refused by the path of the folder, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    closed = closed!(make_folder!("recs-test-closed"))
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join([closed, "none", "store"])}, folder)) ==
             @did_not_start <> Path.join(closed, "none") <> ": permission denied"
  end

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a records store in a folder that is a file is refused by the path of the file, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    file = Path.join(make_folder!("recs-test-file"), "file")
    File.write!(file, "not a folder\n")
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join(file, "store")}, folder)) ==
             @did_not_start <> file <> ": not a directory"
  end

  for there? <- [true, false] do
    # UC-251 §4a, §4a1: Start the records service
    # UI-143: The reply the service gives when a start fails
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
    # UC-251 §4a, §4a1: Start the records service
    # UI-143: The reply the service gives when a start fails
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
    # UC-251 §4a, §4a1: Start the records service
    # UI-143: The reply the service gives when a start fails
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

  defp folder_with_lock!(path) do
    File.mkdir_p!(Path.join(path, "wal"))
    File.write!(Path.join(path, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
    path
  end

  # UC-251 §4: Start the records service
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
  # UC-251 §4: Start the records service
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a clone folder is not removed by a start that does not hold the records store, and is by the start after, with the records store alone beside itself" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    {folder, _} = worktree!(base)
    relate = RecsService.Config.relate_bin()
    script = relate_cloning("#{relate} \"$@\"\nstatus=$?\nsleep 5\nexit $status")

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

  # BR-249: Starting the records service loses no record change
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "where the copy is the records store itself, spelled through a folder that is not there and .., relate is not asked to clone" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    for file <- @held_files, do: File.cp!(Path.join(base, file), Path.join(copy, file))
    store = Path.join([Path.dirname(folder), "none", "..", "records/store"])

    assert answer(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_cloning("exit 1")}, folder)) =~ rule_id(base),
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

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-249: Starting the records service loses no record change
  test "a records store of data files no manifest.json names, with no manifest.json and no .relate/, is refused, as STORE/." do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      {take_names!(store) <> "/.", store}
    end)
  end

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-249: Starting the records service loses no record change
  test "a records store of data files whose manifest.json, written after, names none, is refused" do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      take_names!(store)
      {:ok, :ok} = RelateProcess.with_store(store, fn _ -> :ok end)
      {store, store}
    end)
  end

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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
  # UC-251 §4: Start the records service
  test "a first start cut short, with a data file no manifest.json names, is started on as an empty records store" do
    store = cut_short_store!()
    {folder, _} = worktree!(store_with!([]))

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a records store whose manifest.json holds <<< is refused with Relate's line at the first start of a relate that never ran" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    File.write!(Path.join(store, "manifest.json"), "<<<")
    {folder, _} = worktree!(base)
    home = make_folder!("recs-test-home")

    env = %{"RECS_STORE" => store, "HOME" => home, "XDG_CONFIG_HOME" => Path.join(home, "config")}

    assert refused_lines(run_service(env, folder)) == [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
  end

  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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

  # BR-249 §5: Starting the records service loses no record change
  # UC-251 §3b, §3b1: Start the records service
  # BR-253 §2: A first start with no copy makes an empty records store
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

  # BR-249 §5: Starting the records service loses no record change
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

  # UC-251 §3e, §3e1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-253 §2: A first start with no copy makes an empty records store
  test "a copy that cannot be taken is refused, for a records store not there and an empty one, which are as they were" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])
    empty_store = store_with!([])

    cases = [
      {"a node labelled Part", store_with_part_node!(Enum.at(@titles, 0)), nil, &earlier_shape/1},
      {"a clone of another store", ahead, "#{RecsService.Config.relate_bin()} clone #{base} \"$3\"", &clone_not_latest/1},
      {"a clone of an empty store", ahead, "#{RecsService.Config.relate_bin()} clone #{empty_store} \"$3\"", &clone_not_latest/1}
    ]

    for {said, from, lines, refusal} <- cases, kind <- [:not_there, :empty] do
      {folder, copy} = worktree!(from)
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

  # UC-251 §3e, §3e1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # BR-249 §1: Starting the records service loses no record change
  test "a clone that holds more than the records store, and not the copy's latest record change, is refused, and the records store is as it was" do
    base = store_with!([Enum.at(@titles, 0)])
    partial = store_as_copied!(base)
    write_rules!(partial, [Enum.at(@titles, 1)])
    ahead = store_as_copied!(partial)
    write_rules!(ahead, [Enum.at(@titles, 2)])
    {folder, copy} = worktree!(ahead)
    store = store_as_copied!(base)
    script = relate_cloning("#{RecsService.Config.relate_bin()} clone #{partial} \"$3\"")
    {store_before, copy_before} = {snapshot(store), snapshot(copy)}

    assert refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)) == clone_not_latest(copy), "the line is whole"

    assert snapshot(store) == store_before, "the records store is as it was"
    assert snapshot(copy) == copy_before, "the copy is as it was"
    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
  end

  defp relate_as_the_copy_gains(copy, gained, moment) do
    gain = "if [ -d #{gained} ]; then rm -rf #{copy} && mv #{gained} #{copy}; fi"
    clone = "#{RecsService.Config.relate_bin()} \"$@\""

    case moment do
      :after_the_clone -> relate_cloning("#{clone}\nstatus=$?\n#{gain}\nexit $status")
      :before_the_clone -> relate_cloning("#{gain}\n#{clone}")
    end
  end

  # UC-251 §3b, §3b1: Start the records service
  # BR-249 §1: Starting the records service loses no record change
  test "a copy that gains a record change as a start compares it replaces a records store it is ahead of" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    for moment <- [:after_the_clone, :before_the_clone] do
      gained = store_as_copied!(ahead)
      [last] = write_rules!(gained, [Enum.at(@titles, 2)])
      gained_before = snapshot(gained)
      {folder, copy} = worktree!(ahead)
      store = store_as_copied!(base)
      env = %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_as_the_copy_gains(copy, gained, moment)}

      started = run_service(env, folder)

      assert match?({:answering, _}, started), "the service answers, #{moment}, and does not end with #{inspect(started)}"
      reply = answer(started)
      assert reply =~ added, "the rule the copy held is given, #{moment}"
      assert reply =~ last, "the rule the copy gained is given, #{moment}"
      assert snapshot(copy) == gained_before, "the copy is as it was with the rule it gained, #{moment}"
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{moment}"
    end
  end

  # BR-249 §1, §5: Starting the records service loses no record change
  test "a copy that gains a record change as a start clones it is taken where no records store is there, and the next start has what it gained" do
    base = store_with!([Enum.at(@titles, 0)])

    for {said, from} <- [{"a copy of one rule", base}, {"a copy with no record change", store_with!([])}],
        moment <- [:after_the_clone, :before_the_clone] do
      gained = store_as_copied!(from)
      [last] = write_rules!(gained, [Enum.at(@titles, 2)])
      gained_before = snapshot(gained)
      {folder, copy} = worktree!(from)
      store = Path.join(make_folder!("recs-test-store-parent"), "store")
      env = %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_as_the_copy_gains(copy, gained, moment)}

      started = run_service(env, folder)

      assert match?({:answering, _}, started), "the service answers, #{said}, #{moment}, and does not end with #{inspect(started)}"
      reply = answer(started)
      assert from != base or reply =~ rule_id(base), "the rule the copy held is given, #{said}, #{moment}"
      assert moment == :after_the_clone or reply =~ last, "the rule the clone holds is given, #{said}, #{moment}"
      assert snapshot(copy) == gained_before, "the copy is as it was with the rule it gained, #{said}, #{moment}"

      answers!(run_service(%{"RECS_STORE" => store}, folder), last, "the next start gives the rule the copy gained, #{said}, #{moment}")
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{said}, #{moment}"
    end
  end

  # BR-249 §2, §3: Starting the records service loses no record change
  test "another start that makes the records store first is not replaced, and is compared with" do
    base = store_with!([Enum.at(@titles, 0)])

    first = store_as_copied!(base)
    [added] = write_rules!(first, [Enum.at(@titles, 1)])
    {folder, copy} = worktree!(base)
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    relate = RecsService.Config.relate_bin()
    script = relate_cloning("#{relate} \"$@\"\nstatus=$?\nif [ ! -e #{store} ]; then cp -r #{first} #{store}; fi\nexit $status")
    copy_before = snapshot(copy)

    answers!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder), added, "the rule of the records store made first is given")

    assert snapshot(copy) == copy_before, "the copy is as it was"
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"

    other = store_with!([Enum.at(@titles, 2)])
    {folder, copy} = worktree!(base)
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    script = relate_cloning("#{relate} \"$@\"\nstatus=$?\nif [ ! -e #{store} ]; then cp -r #{other} #{store}; fi\nexit $status")

    assert refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)) == each_lacks(store, copy),
           "each holds a record change the other lacks"

    assert snapshot(store) == snapshot(other), "the records store made first is as it was"
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  # BR-249 §5: Starting the records service loses no record change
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

  # UC-251 §1a, §1a1: Start the records service
  # BR-256 §2: However the service ends, nothing it started still holds its records store
  # BR-249 §5: Starting the records service loses no record change
  # UI-143 §4: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a start ended by kill -KILL or kill -TERM as it holds a clone leaves no records store, and the next two starts take the copy and leave it alone beside itself" do
    base = store_with!([Enum.at(@titles, 0)])

    for signal <- ["KILL", "TERM"] do
      {folder, _} = worktree!(base)
      store = Path.join(make_folder!("recs-test-store-parent"), "store")
      {relate, held} = relate_held_at!("'serve '*.copy-*")
      begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)
      stop_held!(begun, held, signal)

      ended = await_started(begun)
      if signal == "TERM", do: assert(refused_line!(ended) == @stopped_first)
      refute File.exists?(store), "the records store is not there, after kill -#{signal}"
      answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the next start gives the rule, after kill -#{signal}")
      answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the one after it gives the rule, after kill -#{signal}")
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, after kill -#{signal}"
    end
  end

  @chars String.duplicate("0a1b2c3d", 4)

  defp cloned!(from, to) do
    clone = Path.join(Path.dirname(to), "clone")
    {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["clone", from, clone], stderr_to_stdout: true)
    {:ok, :ok} = RelateProcess.with_store(clone, fn _ -> :ok end)
    File.rename!(clone, to)
    to
  end

  defp aside!(store, from, characters), do: cloned!(from, store <> ".before-" <> characters)

  defp place!(store, from), do: cloned!(from, store)

  defp kept(folder), do: folder |> bytes() |> Map.drop(@held_files)

  defp each_start(base, fun) do
    for {said, from} <- [{"no copy", nil}, {"a copy of one rule", base}] do
      {folder, _} = worktree!(from)
      fun.(folder, said)
    end
  end

  defp beside!, do: make_folder!("recs-test-store-parent")

  defp aside_ahead(store, aside) do
    [
      @did_not_start <>
        "the records store an earlier start set aside, at #{aside}, holds a record change the records store it writes, at #{store}, lacks; neither was changed"
    ]
  end

  defp ahead_of!(base) do
    ahead = store_as_copied!(base)
    [added] = write_rules!(ahead, [Enum.at(@titles, 1)])
    {ahead, added}
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §4: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store set aside is put back where nothing, or an empty folder, is at its place, however the records store is named" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    spellings = [
      {"nothing there", & &1, fn _ -> :ok end, ["store"]},
      {"an empty folder there", & &1, &File.mkdir_p!/1, ["store"]},
      {"with a last /.", &(&1 <> "/."), fn _ -> :ok end, ["store"]},
      {"through a folder not there and ..", &Path.join([Path.dirname(&1), "none", "..", Path.basename(&1)]), fn _ -> :ok end, ["none", "store"]}
    ]

    for {said, spell, prepare, left} <- spellings do
      each_start(base, fn folder, copied ->
        parent = beside!()
        store = Path.join(parent, "store")
        prepare.(store)
        aside!(store, ahead, @chars)

        answers!(run_service(%{"RECS_STORE" => spell.(store)}, folder), added, "the rule the records store set aside holds is given, #{said}, #{copied}")

        assert Enum.sort(File.ls!(parent)) == left, "the records store is alone but for the folder not there, #{said}, #{copied}"
      end)
    end
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §4: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store set aside is put back where a link leads, and the link stays one, with no copy" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    for {said, named, prepare} <- [{"a link to nothing, set aside for real", :real, fn _ -> :ok end}, {"a link to an empty folder, set aside for store", :store, &File.mkdir_p!/1}] do
      {folder, _} = worktree!()
      parent = beside!()
      real = Path.join(parent, "real")
      link = Path.join(parent, "store")
      File.ln_s!(real, link)
      prepare.(real)
      aside!(if(named == :real, do: real, else: link), ahead, @chars)

      answers!(run_service(%{"RECS_STORE" => link}, folder), added, "the rule the records store set aside holds is given, #{said}")

      assert File.read_link!(link) == real, "the link is still one, #{said}"
      assert Enum.sort(File.ls!(parent)) == ["real", "store"], "real and the link are alone, #{said}"
    end
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §4: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store set aside is put back at records/store of the worktree itself, where it is not there, with no copy" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    {folder, copy} = worktree!()
    File.mkdir_p!(Path.dirname(copy))
    aside!(copy, ahead, @chars)

    answers!(run_service(%{"RECS_STORE" => copy}, folder), added, "the rule the records store set aside holds is given")

    assert File.ls!(Path.dirname(copy)) == ["store"], "the records store is alone beside itself"
  end

  # BR-249: Starting the records service loses no record change
  test "a records store set aside is removed where the records store at its place holds its latest record change, or it holds none" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    none = store_with!([])

    cases = [
      {"a records store of one more over one", ahead, added, base},
      {"a records store of one rule over the same", base, rule_id(base), base},
      {"a records store of one rule over one of none", base, rule_id(base), none}
    ]

    for {said, place_from, id, aside_from} <- cases do
      each_start(base, fn folder, copied ->
        parent = beside!()
        store = Path.join(parent, "store")
        place!(store, place_from)
        aside!(store, aside_from, @chars)

        answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the rule of the records store at its place is given, #{said}, #{copied}")

        assert File.ls!(parent) == ["store"], "the records store is alone beside itself, #{said}, #{copied}"
      end)
    end
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a records store set aside that holds a record change the records store at its place lacks refuses the start, and neither is changed" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, _} = ahead_of!(base)
    other = store_with!(["A reserved book is refused"])

    lock_alone = fn store ->
      File.mkdir_p!(store)
      File.write!(Path.join(store, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
    end

    cases = [
      {"a records store of one rule", ahead, &place!(&1, base), "", true},
      {"a records store of none", ahead, &place!(&1, store_with!([])), "", true},
      {"a folder of a lock file alone", ahead, lock_alone, "", false},
      {"a records store of one rule, named with a last /.", ahead, &place!(&1, base), "/.", true},
      {"a records store of one rule, set aside from another", other, &place!(&1, base), "", true}
    ]

    for {said, aside_from, prepare, given, whole?} <- cases do
      each_start(base, fn folder, copied ->
        parent = beside!()
        store = Path.join(parent, "store")
        prepare.(store)
        aside = aside!(store, aside_from, @chars)
        {aside_before, place_before} = {kept(aside), snapshot(store)}

        assert refused_lines(run_service(%{"RECS_STORE" => store <> given}, folder)) == aside_ahead(store <> given, aside),
               "the start is refused with the line, #{said}, #{copied}"

        assert kept(aside) == aside_before, "the records store set aside is as it was, lock and writer files apart, #{said}, #{copied}"
        assert not whole? or snapshot(store) == place_before, "the records store at its place is as it was, #{said}, #{copied}"
        assert whole? or File.read!(Path.join(store, ".cypherlite.lock")) == "CYPHERLITE-LOCK-v1 root\n", "the lock file is as it was, #{said}, #{copied}"
        assert Enum.sort(File.ls!(parent)) == ["store", Path.basename(aside)], "both are there, #{said}, #{copied}"
      end)
    end
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a start is refused with the line of data files no manifest.json names or of what Relate cannot open, and nothing is changed, with no copy" do
    base = store_with!([Enum.at(@titles, 0)])

    prepared = fn named ->
      {folder, _} = worktree!()
      parent = beside!()
      store = Path.join(parent, "store")
      {folder, parent, store, named}
    end

    {folder, parent, store, _} = prepared.(nil)
    take_names!(place!(store, base))
    aside = aside!(store, base, @chars)
    {place_before, aside_before} = {kept(store), kept(aside)}
    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == unnamed_line(store), "the start is refused in one line, that the records store at its place holds data files that no manifest.json names"
    assert {kept(store), kept(aside)} == {place_before, aside_before}, "both are as they were, place unnamed"
    assert Enum.sort(File.ls!(parent)) == ["store", Path.basename(aside)], "both are there, place unnamed"

    {folder, parent, store, _} = prepared.(nil)
    place!(store, base)
    aside = take_names!(aside!(store, base, @chars))
    {place_before, aside_before} = {snapshot(store), kept(aside)}
    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == unnamed_line(aside), "the start is refused in one line, that the records store set aside holds data files that no manifest.json names"
    assert {snapshot(store), kept(aside)} == {place_before, aside_before}, "both are as they were, aside unnamed"
    assert Enum.sort(File.ls!(parent)) == ["store", Path.basename(aside)], "both are there, aside unnamed"

    for place? <- [false, true] do
      {folder, parent, store, _} = prepared.(nil)
      if place?, do: place!(store, base)
      aside = aside!(store, base, @chars)
      File.write!(Path.join(aside, "manifest.json"), "<<<")
      {place_before, aside_before} = {snapshot(store), kept(aside)}

      assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> aside <> ": storage error: expected value at line 1 column 1"],
             "the start is refused in one line, what Relate says of the records store set aside, place #{place?}"

      assert {snapshot(store), kept(aside)} == {place_before, aside_before}, "both are as they were, place #{place?}"
      assert Enum.sort(File.ls!(parent)) == Enum.sort(if(place?, do: ["store"], else: []) ++ [Path.basename(aside)]), "only what was there is there, place #{place?}"
    end
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a start is refused with Relate's line for a records store at its place that is a file, and the records store set aside stays" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, _} = worktree!()
    parent = beside!()
    store = Path.join(parent, "store")
    File.write!(store, "a file")
    aside = aside!(store, base, @chars)
    aside_before = kept(aside)

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": io error: Not a directory (os error 20)"],
           "the start is refused in one line, what Relate says of the file at the records store's place"

    assert kept(aside) == aside_before, "the records store set aside is as it was"
    assert File.read!(store) == "a file", "the file is as it was"
  end

  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a records store set aside that another relate serve holds refuses the start as locked, and nothing is changed, whether the place is empty or holds a records store" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, _} = ahead_of!(base)

    for place? <- [false, true] do
      {folder, _} = worktree!()
      parent = beside!()
      store = Path.join(parent, "store")
      if place?, do: place!(store, base)
      aside = aside!(store, ahead, @chars)
      place_before = snapshot(store)

      {:ok, line} =
        RelateProcess.with_store(aside, fn _ ->
          refused_line!(run_service(%{"RECS_STORE" => store}, folder))
        end)

      assert String.starts_with?(line, @did_not_start <> "storage locked: "), "the line starts with storage locked, place #{place?}"
      assert File.dir?(aside), "the records store set aside is there, place #{place?}"
      assert snapshot(store) == place_before, "the place is as it was, place #{place?}"
    end
  end

  # UI-143: The reply the service gives when a start fails
  test "in a folder that cannot be written into, a records store set aside that cannot be put back refuses the start, and one that cannot be removed does not" do
    base = store_with!([Enum.at(@titles, 0)])

    {folder, _} = worktree!()
    parent = beside!()
    store = Path.join(parent, "store")
    aside = aside!(store, base, @chars)
    aside_before = kept(aside)
    closed!(parent)

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": permission denied"], "the start is refused in one line, the path of the records store's place and permission denied"
    assert kept(aside) == aside_before, "the records store set aside is as it was"

    {folder, _} = worktree!()
    parent = beside!()
    store = Path.join(parent, "store")
    place!(store, base)
    aside = aside!(store, base, @chars)
    closed!(parent)

    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the rule is given where the records store set aside cannot be removed")
    assert File.dir?(aside), "the records store set aside is there"
  end

  # BR-249: Starting the records service loses no record change
  test "of more than one records store set aside, the first by name is put back, and each other is removed or refuses the start" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    last = String.duplicate("f", 32)

    {folder, _} = worktree!()
    parent = beside!()
    store = Path.join(parent, "store")
    aside!(store, ahead, @chars)
    aside!(store, base, last)

    answers!(run_service(%{"RECS_STORE" => store}, folder), added, "the rule of the first is given")
    assert File.ls!(parent) == ["store"], "the records store is alone beside itself"

    {folder, _} = worktree!()
    parent = beside!()
    store = Path.join(parent, "store")
    aside!(store, base, @chars)
    second = aside!(store, ahead, last)
    second_before = kept(second)

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == aside_ahead(store, second), "the second is refused with the line"
    assert kept(second) == second_before, "the second is as it was"
    assert Enum.sort(File.ls!(parent)) == ["store", Path.basename(second)], "the records store and the second are there"
  end

  # BR-249: Starting the records service loses no record change
  test "a folder beside a records store that is not one set aside is as it was, and the start gives no rule, with no copy" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, _} = worktree!()
    parent = beside!()
    store = Path.join(parent, "store")

    folders =
      for name <- [
            "store.before",
            "store.before-20261223",
            "store.before-" <> String.slice(@chars, 1..-1//1),
            "store.before-" <> @chars <> "0",
            "store.before-" <> String.upcase(@chars),
            "other.before-" <> @chars
          ],
          do: cloned!(base, Path.join(parent, name))

    file = Path.join(parent, "store.before-" <> String.duplicate("a", 32))
    File.write!(file, "a file")
    link = Path.join(parent, "store.before-" <> String.duplicate("b", 32))
    File.ln_s!("store.before", link)
    before = for path <- folders, do: bytes(path)

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"

    assert for(path <- folders, do: bytes(path)) == before, "each folder is as it was"
    assert File.read!(file) == "a file", "the file is as it was"
    assert File.read_link!(link) == "store.before", "the link is as it was"
  end

  defp relate_moving(spare, aside) do
    script = Path.join(make_folder!("recs-test-relate-moving"), "relate")

    File.write!(script, """
    #!/bin/sh
    if [ "$1" = serve ] && [ -d #{spare} ]; then mv #{spare} #{aside}; fi
    exec #{RecsService.Config.relate_bin()} "$@"
    """)

    File.chmod!(script, 0o755)
    script
  end

  # BR-249: Starting the records service loses no record change
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a records store set aside once the service's relate serve opens the records store is looked for again, with no copy" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    for place? <- [false, true] do
      {folder, _} = worktree!()
      parent = beside!()
      store = Path.join(parent, "store")
      if place?, do: place!(store, base)
      spare = cloned!(ahead, Path.join(parent, "spare"))
      aside = store <> ".before-" <> @chars
      env = %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_moving(spare, aside)}
      aside_before = kept(spare)

      assert refused_lines(run_service(env, folder)) == aside_ahead(store, aside), "the line is said, place #{place?}"
      assert kept(aside) == aside_before, "the records store set aside is as it was, place #{place?}"
    end

    {folder, _} = worktree!()
    parent = beside!()
    store = Path.join(parent, "store")
    place!(store, ahead)
    spare = cloned!(base, Path.join(parent, "spare"))
    env = %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_moving(spare, store <> ".before-" <> @chars)}

    answers!(run_service(env, folder), added, "the rule of the records store at its place is given")
    assert File.ls!(parent) == ["store"], "the records store is alone beside itself"
  end

  # BR-256 §4: However the service ends, nothing it started still holds its records store
  test "of two starts at once that both find a records store set aside, one goes on and the other is refused as locked" do
    base = store_with!([Enum.at(@titles, 0)])
    id = rule_id(base)

    for _ <- 1..10 do
      {folder, _} = worktree!()
      parent = beside!()
      store = Path.join(parent, "store")
      aside!(store, base, @chars)
      env = %{"RECS_STORE" => store}

      first = begin_service(env, folder)
      second = begin_service(env, folder)
      {answering, refused} = Enum.split_with([await_started(first), await_started(second)], &match?({:answering, _}, &1))

      assert [one] = answering, "one start goes on"
      assert [other] = refused, "one start is refused"
      assert answer(one) =~ id, "the one gives the rule"
      assert String.starts_with?(refused_line!(other), @did_not_start <> "storage locked: "), "the other is refused as locked"

      if File.ls!(parent) != ["store"], do: answers!(run_service(env, folder), id, "one more start gives the rule")
      assert File.ls!(parent) == ["store"], "the records store is alone beside itself"
    end
  end

  defp latin1_service(folder, env), do: run_service(Map.merge(%{"LANG" => "C", "LC_ALL" => "C"}, env), folder, fnu: false)

  # BR-249: Starting the records service loses no record change
  # UC-251 §4: Start the records service
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  # docs/knowledge-base/system-get-env-in-a-vm-whose-native-name-encoding-is-latin1-gives-each-byte-of-a-value-as-a-character-so-a-path-with-a-non-ascii-name-is-given-in-other-bytes-than-were-set.org: System.get_env in a VM whose native name encoding is latin1 gives each byte of a value as a character, so a path with a non-ASCII name is given in other bytes than were set
  test "a records store whose last folder name holds ü is mended as any is, by a VM whose file names are latin1" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    named = fn ->
      given = Path.join(beside!(), "bücher")
      {given, :unicode.characters_to_binary(given, :latin1, :utf8)}
    end

    {folder, _} = worktree!()
    {given, store} = named.()
    aside!(store, ahead, @chars)
    answers!(latin1_service(folder, %{"RECS_STORE" => given}), added, "the rule the records store set aside holds is given, nothing at its place")
    assert File.ls!(Path.dirname(store)) == [Path.basename(store)], "the records store is alone beside itself, nothing at its place"

    {folder, _} = worktree!()
    {given, store} = named.()
    place!(store, ahead)
    aside!(store, base, @chars)
    answers!(latin1_service(folder, %{"RECS_STORE" => given}), added, "the rule of the records store at its place is given")
    assert File.ls!(Path.dirname(store)) == [Path.basename(store)], "the records store set aside is removed"

    {folder, _} = worktree!(base)
    {given, store} = named.()
    place!(store, base)
    left = store <> ".copy-" <> @chars
    File.mkdir_p!(Path.join(left, "wal"))
    File.write!(Path.join(left, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
    answers!(latin1_service(folder, %{"RECS_STORE" => given}), rule_id(base), "the rule is given beside a clone of an earlier start")
    assert File.ls!(Path.dirname(store)) == [Path.basename(store)], "the clone of an earlier start is removed"
  end

  defp without_encoding_warning(lines), do: Enum.reject(lines, &String.starts_with?(&1, "warning: the VM is running with native name encoding"))

  defp link_to_umlaut!(target) do
    parent = beside!()
    File.mkdir_p!(Path.join(parent, Path.dirname(target)))
    link = Path.join(parent, "store")
    File.ln_s!(target, link)
    {parent, link, Path.join(parent, target)}
  end

  # BR-249: Starting the records service loses no record change
  # UC-251 §4, §4a, §4a1: Start the records service
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  test "a records store that is a link to a folder whose name holds ü is mended as any is, by a VM whose file names are latin1" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    target = "sub/bücher"

    cases = [
      {"nothing at its place, one of more", nil, ahead, added, :put_back},
      {"an empty folder at its place", :empty, ahead, added, :put_back},
      {"one of the same at its place", base, base, rule_id(base), :removed},
      {"one of more at its place, one of fewer set aside", ahead, base, added, :removed},
      {"one of fewer at its place, one of more set aside", base, ahead, nil, :refused}
    ]

    for {said, place_from, aside_from, id, result} <- cases, beside <- [:link, :target] do
      {folder, _} = worktree!()
      {parent, link, place} = link_to_umlaut!(target)
      if place_from == :empty, do: File.mkdir_p!(place)
      if is_binary(place_from), do: place!(place, place_from)
      aside = aside!(if(beside == :link, do: link, else: place), aside_from, @chars)
      {aside_before, place_before} = {kept(aside), snapshot(place)}
      said = "#{said}, set aside beside the #{beside}"

      if result == :refused do
        lines = latin1_service(folder, %{"RECS_STORE" => link}) |> refused_lines() |> without_encoding_warning()
        assert lines == aside_ahead(link, aside), "the start is refused with the line, #{said}"
        assert kept(aside) == aside_before, "the records store set aside is as it was, #{said}"
        assert snapshot(place) == place_before, "the records store at its place is as it was, #{said}"
        assert File.dir?(aside), "the records store set aside is there, #{said}"
      else
        answers!(latin1_service(folder, %{"RECS_STORE" => link}), id, "the rule is given, #{said}")
        assert File.ls!(Path.dirname(place)) == ["bücher"], "the folder the link leads to is alone beside itself, #{said}"
        assert Enum.sort(File.ls!(parent)) == ["store", "sub"], "the link and its folder are alone, #{said}"
      end

      assert File.read_link!(link) == target, "the link is as it was, #{said}"
    end
  end

  # BR-249 §5: Starting the records service loses no record change
  # UC-251 §3b, §3b1: Start the records service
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

  # BR-249 §5: Starting the records service loses no record change
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  test "a records store that holds only a file whose name is not UTF-8 is refused with the cause of the rename, and not taken for an empty one without end" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = Path.join(beside!(), "store")
    File.mkdir_p!(store)
    {_, 0} = System.cmd("sh", ["-c", ~S|touch "$1/$(printf 'bad\377')"|, "sh", store])
    {store_before, copy_before} = {bytes(store), snapshot(copy)}

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": file already exists"],
           "the start is refused with the folder and the system's words"

    assert bytes(store) == store_before, "the records store is as it was"
    assert snapshot(copy) == copy_before, "the copy is as it was"
    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
  end

  # BR-249 §1: Starting the records service loses no record change
  # UC-251 §3b, §3b1: Start the records service
  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a copy with one more rule replaces a records store of mode 0750, however it is named, and a link to a records store stays one" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    spellings = [
      {"as it is", & &1, ["store"]},
      {"with a last /.", &(&1 <> "/."), ["store"]},
      {"through a folder not there and ..", &Path.join([Path.dirname(&1), "none", "..", Path.basename(&1)]), ["none", "store"]}
    ]

    for {said, spell, beside} <- spellings do
      {folder, copy} = worktree!(ahead)
      store = store_as_copied!(base)
      File.chmod!(store, 0o750)
      copy_before = snapshot(copy)

      answers!(run_service(%{"RECS_STORE" => spell.(store)}, folder), added, "the copy's added rule is given, #{said}")
      answers!(run_service(%{"RECS_STORE" => spell.(store)}, folder), added, "the copy's added rule is given again, #{said}")

      assert mode_of(store) == 0o750, "the records store has the mode it had, #{said}"
      assert snapshot(copy) == copy_before, "the copy is as it was, #{said}"
      assert Enum.sort(File.ls!(Path.dirname(store))) == beside, "the records store is alone but for the folder not there, #{said}"
    end

    {folder, _} = worktree!(ahead)
    parent = beside!()
    disk = make_folder!("recs-test-disk")
    real = Path.join(disk, "real")
    place!(real, base)
    link = Path.join(parent, "store")
    File.ln_s!(real, link)
    cloned!(base, link <> ".copy-" <> @chars)

    answers!(run_service(%{"RECS_STORE" => link <> "/."}, folder), added, "the copy's added rule is given for a link")

    assert File.read_link!(link) == real, "the link is as it was"
    assert File.ls!(parent) == ["store"], "nothing is beside the link"
    assert File.ls!(disk) == ["real"], "nothing is beside the folder it leads to"
  end

  # BR-257 §1, §2, §4: The records store's folder is the service's own, and is replaced whole
  # UC-251 §3b1: Start the records service
  test "a file a person put in the folder of a records store goes with it where the copy replaces it, and one beside the folder stays" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    store = store_as_copied!(base)
    inside = Path.join(store, "notes.txt")
    beside = Path.join(Path.dirname(store), "notes.txt")
    for file <- [inside, beside], do: File.write!(file, "a note")
    {folder, _} = worktree!(ahead)

    answers!(run_service(%{"RECS_STORE" => store}, folder), added, "the start is not refused for the file, and the copy's added rule is given")

    refute File.exists?(inside), "the file in the folder is gone with it"
    assert File.read(beside) == {:ok, "a note"}, "the file beside the folder is as it was"
  end

  # BR-257 §3: The records store's folder is the service's own, and is replaced whole
  # UC-251 §3, §4: Start the records service
  test "a file a person put in the folder of a records store stays where the copy replaces nothing" do
    base = store_with!([Enum.at(@titles, 0)])
    store = store_as_copied!(base)
    inside = Path.join(store, "notes.txt")
    File.write!(inside, "a note")
    {folder, _} = worktree!(base)

    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the records store's rule is given")

    assert File.read(inside) == {:ok, "a note"}, "the file in the folder is as it was"
  end

  defp proposal_made!(from, change) do
    store = store_as_copied!(from)

    {:ok, id} =
      RelateProcess.with_store(store, fn conn ->
        {:ok, writer} = Writer.start_link(conn: conn, name: nil)

        try do
          change.(writer)
        after
          GenServer.stop(writer)
        end
      end)

    {store, id}
  end

  # BR-249 §1, §6, §7: Starting the records service loses no record change
  test "a copy that differs from a records store by a proposal alone replaces it where it is ahead, and is left where it is behind" do
    base = store_with!([Enum.at(@titles, 0)])

    {made, id} =
      proposal_made!(base, fn writer ->
        {:ok, %{proposal: id}} = propose(writer, [draft("BR", "?made") | use_case_leading_to([draft("BR", "?made")], "?make")])
        id
      end)

    {revised, _} =
      proposal_made!(made, fn writer ->
        {:ok, _} = revise(writer, id, %{"title" => "Said anew"})
        id
      end)

    for {copy_from, store_from, title} <- [{made, base, "A proposal"}, {revised, made, "Said anew"}, {base, made, "A proposal"}, {made, revised, "Said anew"}] do
      {folder, _} = worktree!(copy_from)
      store = store_as_copied!(store_from)
      {:answering, %{http_port: port}} = started = run_service(%{"RECS_STORE" => store}, folder)
      reply = http_get(port, "/proposals")
      stop_service(started)

      assert reply =~ title, "the proposal is given with the title #{title}"
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
    end
  end

  # BR-249: Starting the records service loses no record change
  # UI-143: The reply the service gives when a start fails
  test "a copy replaces a records store that holds no record change, a folder of a lock file alone included, and not one of data files no manifest.json names" do
    base = store_with!([Enum.at(@titles, 0)])
    id = rule_id(base)
    lock_alone = Path.join(make_folder!("recs-test-store-parent"), "store")
    File.mkdir_p!(lock_alone)
    File.write!(Path.join(lock_alone, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")

    for {said, store} <- [{"no record change", store_as_copied!(store_with!([]))}, {"a lock file alone", lock_alone}] do
      {folder, _} = worktree!(base)

      answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given for #{said}")

      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{said}"
    end

    store = cut_short_store!()
    {folder, _} = worktree!(base)
    before = bytes(store)

    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == unnamed_line(store), "the start is refused"
    assert bytes(store) == before, "the file is as it was"
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  # UC-251 §3e, §3e1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a copy that cannot be taken is refused for a records store of one rule and for one not there, which are as they were" do
    base = store_with!([Enum.at(@titles, 0)])
    {part, _} = ahead_of!(base)
    {:ok, _} = RelateProcess.with_store(part, fn conn -> rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})") end)
    unnamed = take_names!(store_as_copied!(base))
    {:ok, :ok} = RelateProcess.with_store(unnamed, fn _ -> :ok end)

    for {said, refusal} <- [{"a node labelled Part", &earlier_shape/1}, {"data files no manifest.json names", &unnamed_line/1}],
        kind <- [:there, :not_there] do
      {folder, copy} = worktree!(if(said =~ "Part", do: part, else: unnamed))

      parent = make_folder!("recs-test-store-parent")
      store = Path.join(parent, "store")
      if kind == :there, do: File.cp_r!(base, store)
      store_before = snapshot(store)

      assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == refusal.(copy), "the line is whole: #{said}, #{kind}"

      assert snapshot(store) == store_before, "the records store is as it was: #{said}, #{kind}"
      assert File.ls!(parent) == if(kind == :there, do: ["store"], else: []), "nothing is beside the records store: #{said}, #{kind}"
    end
  end

  # BR-249 §1, §4: Starting the records service loses no record change
  # BR-256 §2: However the service ends, nothing it started still holds its records store
  test "a start cut short at each step of the replacement is mended by the next, whatever copy it has" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    steps = [
      {"after the first", fn store -> place!(store, base) && cloned!(ahead, store <> ".copy-" <> @chars) end, false},
      {"after the second", fn store -> aside!(store, base, @chars) && cloned!(ahead, store <> ".copy-" <> @chars) end, false},
      {"after the third", fn store -> place!(store, ahead) && aside!(store, base, @chars) && nil end, true}
    ]

    for {said, prepare, replaced?} <- steps, {copied, from} <- [{"a copy of more", ahead}, {"a copy of one rule", base}, {"no copy", nil}] do
      {folder, _} = worktree!(from)
      parent = beside!()
      store = Path.join(parent, "store")
      clone = prepare.(store)
      id = if replaced? or from == ahead, do: added, else: rule_id(base)

      answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the rule is given, #{said}, #{copied}")

      left = if clone && from == nil, do: ["store", Path.basename(clone)], else: ["store"]
      assert Enum.sort(File.ls!(parent)) == left, "only the records store is left, but for a clone where there is no copy, #{said}, #{copied}"
    end
  end

  for signal <- ["KILL", "TERM"] do
    # BR-249 §1: Starting the records service loses no record change
    # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
    # docs/knowledge-base/a-sigterm-that-reaches-an-erlang-vm-as-it-boots-is-dropped-with-no-trace-until-kernel-has-added-its-handler-and-a-second-one-ends-the-vm.org: A SIGTERM that reaches an Erlang VM as it boots is dropped with no trace until kernel has added its handler, and a second one ends the VM
    @tag timeout: 240_000
    test "a start ended by kill -#{signal} at any moment of the replacement leaves no relate serve, and the next start takes the copy and leaves the records store alone" do
      base = store_with!([Enum.at(@titles, 0)])
      {ahead, added} = ahead_of!(base)
      rules = [rule_id(base), added]

      for milliseconds <- [0, 100, 200, 300, 400, 500, 700, 1500] do
        store = store_as_copied!(base)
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
        assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{after_it}"
      end
    end
  end

  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "of two starts with a copy of more, the one that holds the records store takes the copy and the other is refused as locked" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    store = store_as_copied!(base)
    {folder, _} = worktree!(ahead)
    slow = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nsleep 3\nexit $status")

    first = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => slow}, folder)
    await_clone!(store)

    assert String.starts_with?(refused_line!(run_service(%{"RECS_STORE" => store}, folder)), @did_not_start <> "storage locked: "), "the other is refused as locked"
    answers!(await_started(first), added, "the first gives the added rule")
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  # BR-249: Starting the records service loses no record change
  test "a records store set aside once the records store is held, or just before a first start's rename, is looked for, and the start does not replace what it lacks" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    other = store_with!([Enum.at(@titles, 2)])

    {folder, _} = worktree!(ahead)
    parent = beside!()
    store = Path.join(parent, "store")
    place!(store, base)
    spare = cloned!(other, Path.join(parent, "spare"))
    aside = store <> ".before-" <> @chars
    aside_before = kept(spare)
    store_before = snapshot(store)

    assert refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_moving(spare, aside)}, folder)) == aside_ahead(store, aside),
           "the line is said"

    assert snapshot(store) == store_before, "the records store is as it was"
    assert kept(aside) == aside_before, "the records store set aside is as it was"
    assert Enum.sort(File.ls!(parent)) == ["store", Path.basename(aside)], "the records store and the one set aside are alone"

    {folder, _} = worktree!(base)
    parent = beside!()
    store = Path.join(parent, "store")
    spare = cloned!(ahead, Path.join(parent, "spare"))
    aside = store <> ".before-" <> @chars
    script = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nmv #{spare} #{aside}\nexit $status")

    answers!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder), added, "the rule of the records store set aside is given")
    assert File.ls!(parent) == ["store"], "the records store is alone beside itself"
  end

  defp link_to_not_utf8!(from) do
    parent = beside!()
    link = Path.join(parent, "store")
    made = ~S|d="$1/$(printf 'bad\377')"; if [ -n "$3" ]; then cp -R "$3" "$d"; else mkdir "$d"; fi; ln -s "$(printf 'bad\377')" "$2"|
    {_, 0} = System.cmd("sh", ["-c", made, "sh", parent, link, from])
    {parent, link}
  end

  # BR-249: Starting the records service loses no record change
  # UI-143: The reply the service gives when a start fails
  test "a records store that is a link to a folder whose name is not UTF-8 is refused with the link's path where a copy is to be taken, and started on with no copy" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, _} = ahead_of!(base)

    for {said, from} <- [{"a records store", base}, {"an empty folder", ""}] do
      {folder, _} = worktree!(ahead)
      {parent, link} = link_to_not_utf8!(from)
      {:ok, before} = :file.list_dir_all(parent)

      assert refused_lines(run_service(%{"RECS_STORE" => link <> "/."}, folder)) == [@did_not_start <> link <> ": invalid argument"],
             "the link and the system's words are said, #{said}"

      assert :file.list_dir_all(parent) == {:ok, before}, "the folder is as it was, #{said}"

      if from != "" do
        {folder, _} = worktree!()
        answers!(run_service(%{"RECS_STORE" => link <> "/."}, folder), rule_id(base), "with no copy the rule is given")
      end
    end
  end

  # BR-249 §2: Starting the records service loses no record change
  # UI-143: The reply the service gives when a start fails
  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  test "a records store that is a link to a folder whose name is not UTF-8 is started as it is where it holds one more rule than the copy, and refused where the copy does" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)

    for {vm, start} <- [{"UTF-8", &run_service(&2, &1)}, {"latin1", &latin1_service/2}] do
      {folder, _} = worktree!(base)
      {parent, link} = link_to_not_utf8!(ahead)
      {:ok, before} = :file.list_dir_all(parent)

      answers!(start.(folder, %{"RECS_STORE" => link <> "/."}), added, "the records store's rule is given, by a VM whose file names are #{vm}")
      assert :file.list_dir_all(parent) == {:ok, before}, "nothing is left beside the link, by a VM whose file names are #{vm}"

      {folder, _} = worktree!(ahead)
      {parent, link} = link_to_not_utf8!(base)
      {:ok, before} = :file.list_dir_all(parent)
      store_before = snapshot(link)

      assert start.(folder, %{"RECS_STORE" => link <> "/."}) |> refused_lines() |> without_encoding_warning() ==
               [@did_not_start <> link <> ": invalid argument"],
             "the link and the system's words are said, by a VM whose file names are #{vm}"

      assert snapshot(link) == store_before, "the records store is as it was, by a VM whose file names are #{vm}"
      assert :file.list_dir_all(parent) == {:ok, before}, "nothing is left beside the link, by a VM whose file names are #{vm}"
    end
  end

  # UI-143: The reply the service gives when a start fails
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
  # UC-251 §3b1, §4: Start the records service
  test "each relate the service runs reports no usage metrics where the record keeper has turned them on, and leaves their setting as it is" do
    base = store_with!([Enum.at(@titles, 0)])
    {ahead, added} = ahead_of!(base)
    store = store_as_copied!(base)
    {folder, _} = worktree!(ahead)
    {relate, told} = relate_noting_what_it_is_told!()
    config = make_folder!("recs-test-config")
    setting = Path.join(config, "relate/config.json")
    File.mkdir_p!(Path.dirname(setting))
    File.write!(setting, ~s({"telemetry":true}))
    turned_on = %{"XDG_CONFIG_HOME" => config, "RELATE_TELEMETRY" => "1", "DO_NOT_TRACK" => nil}

    env = Map.merge(turned_on, %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate})
    answers!(run_service(env, folder), added, "the copy's added rule is given")

    assert told |> File.read!() |> String.split("\n", trim: true) |> Enum.uniq() |> Enum.sort() ==
             ["--version 0", "-d 0", "clone 0", "serve 0"],
           "each relate the service runs is told to report none"

    assert File.ls!(Path.dirname(setting)) == ["config.json"], "none of them leaves a usage event"
    assert File.read!(setting) == ~s({"telemetry":true}), "the record keeper's setting is as it was"
  end
end
