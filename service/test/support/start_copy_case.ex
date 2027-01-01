defmodule RecsService.StartCopyCase do
  import ExUnit.Assertions
  import RecsService.RelateCase

  alias RecsService.Writer

  @did_not_start "the service did not start: "
  @titles ["A late book is fined", "A reserved book is refused", "A lost book is replaced"]
  @held_files [".cypherlite.lock", ".cypherlite.writer", "wal/.cypherlite.lock", "wal/.cypherlite.writer"]

  defmacro __using__(_) do
    held = [did_not_start: @did_not_start, titles: @titles, held_files: @held_files]

    quote bind_quoted: [held: held] do
      import RecsService.StartCopyCase

      @did_not_start held[:did_not_start]
      @titles held[:titles]
      @held_files held[:held_files]
    end
  end

  # docs/knowledge-base/a-writing-relate-serve-that-writes-nothing-can-still-change-two-statistics-in-its-stores-manifest.org: A writing relate serve that writes nothing can still change two statistics in its store's manifest
  def snapshot(folder) do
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

  # BR-315 §1: A proposed record's text cites a record with no words of its own
  def write_rules!(store, titles) do
    {:ok, ids} =
      with_store(store, fn conn ->
        {:ok, writer} = Writer.start_link(conn: conn, name: nil)

        try do
          for title <- titles, do: late_book_fined!(writer, %{"title" => title})["?late"]
        after
          GenServer.stop(writer)
        end
      end)

    ids
  end

  def store_with!(titles) do
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    write_rules!(store, titles)
    store
  end

  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
  def copy_as_checked_out!(from, to) do
    File.mkdir_p!(Path.dirname(to))
    File.cp_r!(from, to)
    for file <- @held_files, do: File.rm!(Path.join(to, file))
    to
  end

  def store_as_copied!(from) do
    to = Path.join(make_folder!("recs-test-store-parent"), "store")
    File.cp_r!(from, to)
    to
  end

  def worktree!(copy_from \\ nil, place \\ nil) do
    worktree = make_folder!("recs-test-worktree")
    File.mkdir_p!(Path.join(worktree, ".git"))
    File.mkdir_p!(Path.join(worktree, "service"))
    if copy_from, do: copy_as_checked_out!(copy_from, Path.join(worktree, "records/store"))
    if place, do: File.mkdir_p!(Path.join(worktree, "docs"))
    if place, do: File.write!(Path.join(worktree, "docs/records-service.place"), place)
    {Path.join(worktree, "service"), Path.join(worktree, "records/store")}
  end

  def refused_lines({:exited, %{status: status, stdout: stdout, stderr: stderr}}) do
    assert status == 1, "the start ends with exit status 1"
    assert stdout == "", "nothing is written to standard output"
    assert_match [_ | _] = lines = String.split(stderr, "\n"), "standard error holds lines"
    assert List.last(lines) == "", "standard error ends with a line end"
    Enum.drop(lines, -1)
  end

  def refused_lines(other), do: flunk("the service did not end its start: #{inspect(other)}")

  def refused_line!(started) do
    assert_match [line] = refused_lines(started), "one line is said"
    line
  end

  def answer(started) do
    {:answering, %{http_port: port}} = started
    reply = http_get(port, "/projections/BR")
    stop_service(started)
    reply
  end

  def earlier_shape(copy) do
    [
      @did_not_start <>
        copy <>
        ": the store holds sections in the earlier shape (label :Part), which this release does not read"
    ]
  end

  def relate_cloning(lines) do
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

  def answers!(started, ids, said) do
    assert match?({:answering, _}, started), "#{said}: the service answers, and does not end with #{inspect(started)}"
    reply = answer(started)
    for id <- List.wrap(ids), do: assert(reply =~ id, said)
  end

  def store_with_part_node!(title) do
    store = store_with!([title])
    {:ok, _} = with_store(store, fn conn -> rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})") end)
    store
  end

  def rule_id(store) do
    {:ok, id} =
      with_store(store, fn conn ->
        [%{"id" => id}] = rows!(conn, "MATCH (r:Record:BR) RETURN r.id AS id")
        id
      end)

    id
  end

  def await_clone!(store, tries \\ 500) do
    case Path.wildcard(store <> ".copy-*/manifest.json") do
      [_ | _] = found -> found
      [] when tries > 0 -> Process.sleep(10) && await_clone!(store, tries - 1)
      [] -> flunk("no clone with a manifest.json beside #{store} within 5 seconds")
    end
  end

  def bytes(folder) do
    for path <- Path.wildcard(Path.join(folder, "**"), match_dot: true), into: %{} do
      {Path.relative_to(path, folder), if(File.dir?(path), do: :folder, else: File.read!(path))}
    end
  end

  def beside!, do: make_folder!("recs-test-store-parent")

  def ahead_of!(base) do
    ahead = store_as_copied!(base)
    [added] = write_rules!(ahead, [Enum.at(@titles, 1)])
    {ahead, added}
  end

  # docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org: What a relate serve killed as it makes a store leaves before its log is its lock and writer files, each empty or whole, and one refused over another program's manifest leaves them too
  def left_by_a_start do
    {root, wal} = {{".cypherlite.lock", "CYPHERLITE-LOCK-v1 root\n"}, {"wal/.cypherlite.lock", "CYPHERLITE-LOCK-v1 wal\n"}}
    writers = [{".cypherlite.writer", ""}, {"wal/.cypherlite.writer", ""}]

    [
      {"an empty lock file", [{".cypherlite.lock", ""}]},
      {"an empty lock file and an empty wal/", [{".cypherlite.lock", ""}, "wal"]},
      {"two empty lock files", [{".cypherlite.lock", ""}, {"wal/.cypherlite.lock", ""}]},
      {"one lock file written", [root, {"wal/.cypherlite.lock", ""}]},
      {"each lock and writer file", [root, wal | writers]},
      {"each lock and writer file and a log cut short", [root, wal, {"wal/00000001.log", "MDB"} | writers]}
    ]
  end

  def left!(files) do
    store = Path.join(beside!(), "store")
    File.mkdir_p!(store)

    for file <- files do
      case file do
        {name, contents} ->
          File.mkdir_p!(Path.dirname(Path.join(store, name)))
          File.write!(Path.join(store, name), contents)

        folder ->
          File.mkdir_p!(Path.join(store, folder))
      end
    end

    store
  end
end
