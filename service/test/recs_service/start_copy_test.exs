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

  # UC-261 §1a, §1a1: Start the records service
  # BR-256 §2: However the service ends, nothing it started still holds its records store
  # BR-270 §1: A start reads the copy only where the records store is missing
  # UI-143 §4: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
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

  # BR-270 §2, §3, §4: A start reads the copy only where the records store is missing
  # UC-261 §3, §4: Start the records service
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

  # UC-261 §3c, §3c1: Start the records service
  # UI-143: The reply the service gives when a start fails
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

  # UC-261 §2, §2d1, §2e1, §3: Start the records service
  # UI-143 §5, §7: The reply the service gives when a start fails
  # IO-187 §host: The file that names the service's place
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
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

  # UC-261 §2f, §2f1, §3: Start the records service
  # UI-143 §8, §9: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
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

  # UC-261 §2, §2f, §2f1, §3: Start the records service
  # UI-143 §9: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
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

  defp rule_id(store) do
    {:ok, id} =
      RelateProcess.with_store(store, fn conn ->
        [%{"id" => id}] = rows!(conn, "MATCH (r:Record:BR) RETURN r.id AS id")
        id
      end)

    id
  end

  # BR-270: A start reads the copy only where the records store is missing
  # UC-261 §3, §4: Start the records service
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

  # UC-261 §3c, §3c1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a copy that relate clone cannot read, and says nothing of, is named with what relate clone ended with" do
    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
    env = %{"RECS_STORE" => Path.join(beside!(), "store"), "RECS_RELATE_BIN" => relate_cloning("exit 1")}

    assert refused_line!(run_service(env, folder)) == @did_not_start <> copy <> ": relate clone ended with exit status 1"
  end

  # UC-261 §3b, §3b1: Start the records service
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

  # UC-261 §3b, §3b1: Start the records service
  # BR-272 §1: A first start with no copy makes an empty records store
  test "in a worktree with no copy, a records store that is not there is made empty" do
    {folder, _} = worktree!()
    store = Path.join(make_folder!("recs-test-store-parent"), "store")

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  # UC-261 §3b, §3b1: Start the records service
  # BR-272: A first start with no copy makes an empty records store
  test "in a worktree with no copy, a folder that holds no records store, but a file a person put in it or a lock file alone, is started on as an empty records store, and the file stays" do
    for file <- ["notes.txt", ".cypherlite.writer"] do
      {folder, _} = worktree!()
      store = make_folder!("recs-test-store")
      File.write!(Path.join(store, file), "")

      for said <- ["the first start", "the next"] do
        started = run_service(%{"RECS_STORE" => store}, folder)
        assert match?({:answering, _}, started), "#{said} answers, beside #{file}, and does not end with #{inspect(started)}"
        assert answer(started) =~ ~r/\r\n\r\n\[\]\z/, "#{said} gives no rule, beside #{file}"
        assert File.exists?(Path.join(store, file)), "#{file} is still there after #{said}"
      end
    end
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

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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
  # UC-261 §3, §4: Start the records service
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

  # UC-261 §3, §4: Start the records service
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
  test "a refused start makes no folder for a records store that is not there, named with a last / or /." do
    part = store_with_part_node!(Enum.at(@titles, 0))

    for ending <- ["/", "/.", "/./"] do
      store = Path.join(make_folder!("recs-test-store-parent"), "store")
      {folder, copy} = worktree!(part)

      assert refused_lines(run_service(%{"RECS_STORE" => store <> ending}, folder)) == earlier_shape(copy)

      assert File.ls!(Path.dirname(store)) == [], "the folder of the records store is still not there for #{ending}"
    end
  end

  # UC-261 §4a, §4a1: Start the records service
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

  # UC-261 §3, §4: Start the records service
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

  # UC-261 §3c, §3c1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a copy that cannot be written into is refused by the path of the lock file that cannot be written" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = Path.join(beside!(), "store")
    closed!(copy)

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, ".cypherlite.lock") <> ": permission denied"
  end

  # UC-261 §3c, §3c1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a copy with no wal/ is refused by the path of the lock file that cannot be written, and no wal/ is made" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, copy} = worktree!(base)
    store = Path.join(beside!(), "store")
    File.rm_rf!(Path.join(copy, "wal"))

    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
             @did_not_start <> Path.join(copy, "wal/.cypherlite.lock") <> ": no such file or directory"

    refute File.exists?(Path.join(copy, "wal")), "the copy has no wal/ still"
  end

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a records store in a folder no one may write into is refused by the path of the folder, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    closed = closed!(make_folder!("recs-test-closed"))
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join([closed, "none", "store"])}, folder)) ==
             @did_not_start <> Path.join(closed, "none") <> ": permission denied"
  end

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a records store in a folder that is a file is refused by the path of the file, with a copy" do
    base = store_with!([Enum.at(@titles, 0)])
    file = Path.join(make_folder!("recs-test-file"), "file")
    File.write!(file, "not a folder\n")
    {folder, _} = worktree!(base)

    assert refused_line!(run_service(%{"RECS_STORE" => Path.join(file, "store")}, folder)) ==
             @did_not_start <> file <> ": not a directory"
  end

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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
    # UC-261 §4a, §4a1: Start the records service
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
    # UC-261 §4a, §4a1: Start the records service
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

  defp await_clone!(store, tries \\ 500) do
    case Path.wildcard(store <> ".copy-*/manifest.json") do
      [_ | _] = found -> found
      [] when tries > 0 -> Process.sleep(10) && await_clone!(store, tries - 1)
      [] -> flunk("no clone with a manifest.json beside #{store} within 5 seconds")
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

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-270: A start reads the copy only where the records store is missing
  test "a records store of data files no manifest.json names, with no manifest.json and no .relate/, is refused, as STORE/." do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      {take_names!(store) <> "/.", store}
    end)
  end

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-270: A start reads the copy only where the records store is missing
  test "a records store of data files no manifest.json names, and no write-ahead log, is refused, as a link to it" do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      take_names!(store, ["wal/*.log"])
      link = Path.join(make_folder!("recs-test-link"), "store")
      File.ln_s!(store, link)
      {link, store}
    end)
  end

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-270: A start reads the copy only where the records store is missing
  test "a records store of data files whose manifest.json, written after, names none, is refused" do
    refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
      take_names!(store)
      {:ok, :ok} = RelateProcess.with_store(store, fn _ -> :ok end)
      {store, store}
    end)
  end

  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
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
  # UC-261 §4: Start the records service
  test "a first start cut short, with a data file no manifest.json names, is there, and started on as an empty records store, whatever the copy holds" do
    store = cut_short_store!()
    {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))

    assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
  end

  # UC-261 §4a, §4a1: Start the records service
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

  # UC-261 §4a, §4a1: Start the records service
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

  # BR-270 §1: A start reads the copy only where the records store is missing
  # UC-261 §3a, §3a1: Start the records service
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

  # UC-261 §3c, §3c1: Start the records service
  # UI-143: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # BR-272 §2: A first start with no copy makes an empty records store
  test "a copy that cannot be taken is refused, for a records store not there and an empty one, which are as they were" do
    base = store_with!([Enum.at(@titles, 0)])
    ahead = store_as_copied!(base)
    write_rules!(ahead, [Enum.at(@titles, 1)])
    empty_store = store_with!([])

    named_none = take_names!(store_as_copied!(base))
    {:ok, :ok} = RelateProcess.with_store(named_none, fn _ -> :ok end)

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

  defp beside!, do: make_folder!("recs-test-store-parent")

  defp ahead_of!(base) do
    ahead = store_as_copied!(base)
    [added] = write_rules!(ahead, [Enum.at(@titles, 1)])
    {ahead, added}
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
  # UC-261 §3a, §3a1: Start the records service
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

  # BR-271 §1, §2: The records store's folder is the service's own, and is replaced whole
  test "a copy takes the place of a folder that holds only a file whose name is not UTF-8" do
    base = store_with!([Enum.at(@titles, 0)])
    {folder, _} = worktree!(base)
    store = Path.join(beside!(), "store")
    File.mkdir_p!(store)
    {_, 0} = System.cmd("sh", ["-c", ~S|touch "$1/$(printf 'bad\377')"|, "sh", store])

    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the copy's rule is given")
    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
  end

  # BR-271 §1, §2, §4: The records store's folder is the service's own, and is replaced whole
  # UC-261 §3a, §3a1: Start the records service
  test "a file a person put in a folder that holds no records store goes with it where the copy takes its place, and one beside the folder stays" do
    base = store_with!([Enum.at(@titles, 0)])
    store = Path.join(beside!(), "store")
    File.mkdir_p!(store)
    File.chmod!(store, 0o750)
    inside = Path.join(store, "notes.txt")
    beside = Path.join(Path.dirname(store), "notes.txt")
    for file <- [inside, beside], do: File.write!(file, "a note")
    {folder, copy} = worktree!(base)
    copy_before = snapshot(copy)

    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the copy's rule is given")

    refute File.exists?(inside), "the file in the folder is gone with it"
    assert File.read(beside) == {:ok, "a note"}, "the file beside the folder is as it was"
    assert Enum.sort(File.ls!(Path.dirname(store))) == ["notes.txt", "store"], "nothing else is left beside the records store"
    assert mode_of(store) == 0o750, "the folder has the mode it had"
    assert snapshot(copy) == copy_before, "the copy is as it was"
  end

  # BR-271 §3: The records store's folder is the service's own, and is replaced whole
  # UC-261 §3, §4: Start the records service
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

  # BR-270 §1: A start reads the copy only where the records store is missing
  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
  test "a folder that holds lock files and folders alone holds no records store, and the copy takes its place" do
    base = store_with!([Enum.at(@titles, 0)])

    for {said, files} <- [{"a lock file", [".cypherlite.lock"]}, {"each lock and writer file", @held_files}] do
      store = Path.join(beside!(), "store")
      for folder <- ["nodes", "relationships", "wal"], do: File.mkdir_p!(Path.join(store, folder))
      for file <- files, do: File.cp!(Path.join(base, file), Path.join(store, file))
      {folder, _} = worktree!(base)

      answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the copy's rule is given for #{said}")
      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{said}"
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
  # UI-143: The reply the service gives when a start fails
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
  # UC-261 §3a1, §4: Start the records service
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
