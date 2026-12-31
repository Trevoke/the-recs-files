defmodule RecsService.CheckCopyTest do
  use RecsService.RelateCase, async: false

  import Plug.Test

  alias RecsService.{CheckCopy, Config, RelateProcess, Web, Writer}

  @lock_files [".cypherlite.lock", "wal/.cypherlite.lock"]
  @held_files @lock_files ++ [".cypherlite.writer", "wal/.cypherlite.writer"]

  @holds_one %{"copy" => true, "holds" => true}
  @holds_none %{"copy" => true, "holds" => false}

  # ADR-226 §Decision: Copy the records store with relate clone while the service runs
  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
  defp copy_of!(store) do
    copy = Path.join(make_folder!("recs-test-check-copy"), "records/store")
    File.mkdir_p!(Path.dirname(copy))
    {_, 0} = System.cmd(Config.relate_bin(), ["clone", store, copy], stderr_to_stdout: true)
    for file <- @held_files, do: File.rm(Path.join(copy, file))
    copy
  end

  defp write_into!(copy, title) do
    {:ok, _} =
      RelateProcess.with_store(copy, fn conn ->
        {:ok, writer} = Writer.start_link(conn: conn, name: nil)

        try do
          late_book_fined!(writer, %{"title" => title})
        after
          GenServer.stop(writer)
        end
      end)

    for file <- @held_files, do: File.rm(Path.join(copy, file))
    copy
  end

  defp ahead_of!(store, title), do: store |> copy_of!() |> open!() |> write_into!(title)

  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
  defp open!(copy) do
    File.write!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
    File.write!(Path.join(copy, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
    copy
  end

  defp bytes(folder) do
    for path <- Path.wildcard(Path.join(folder, "**"), match_dot: true), not File.dir?(path), into: %{}, do: {Path.relative_to(path, folder), File.read!(path)}
  end

  defp check(ctx, query) do
    conn = Web.call(conn(:get, "/checks/copy" <> query), Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  defp checked(ctx, copy), do: check(ctx, "?" <> URI.encode_query(copy: copy))

  # ADR-205 §Decision: Take each record change's version from Relate's clock
  test "the latest version is that of the last record change, a proposal, a revision, an agreement or an abandonment, and none where there is no record change", ctx do
    assert CheckCopy.latest(ctx.conn) == nil, "a records store with no record change gives nil"

    rule = draft("BR", "?first")
    {:ok, %{proposal: proposal, version: proposed}} = propose(ctx.writer, [rule | use_case_leading_to([rule], "?leading")])
    assert CheckCopy.latest(ctx.conn) == proposed, "a proposal's version is the latest"

    for {said, change} <- [{"a revision", &revise(&1, proposal, %{"title" => "A new title"})}, {"an agreement", &agree(&1, proposal)}] do
      {:ok, %{version: version}} = change.(ctx.writer)
      assert CheckCopy.latest(ctx.conn) == version, "#{said} gives the latest"
    end

    other = draft("BR", "?second")
    {:ok, %{proposal: proposal}} = propose(ctx.writer, [other | use_case_leading_to([other], "?leading")])
    {:ok, %{version: abandoned}} = abandon(ctx.writer, proposal)
    assert CheckCopy.latest(ctx.conn) == abandoned, "an abandonment gives the latest"
  end

  # UC-302 §8: Agree to a proposal
  # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
  test "a copy of the records store holds no record change it lacks, as made and once the records store has gone on, and one that holds no record change neither", ctx do
    empty = copy_of!(ctx.store)
    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
    copy = copy_of!(ctx.store)

    assert checked(ctx, empty) == {200, @holds_none}, "a copy that holds no record change holds none the records store lacks"
    assert checked(ctx, copy) == {200, @holds_none}, "a copy as made holds none the records store lacks"

    late_book_fined!(ctx.writer, %{"title" => "A lost book is replaced"})

    assert checked(ctx, copy) == {200, @holds_none}, "a copy the records store has gone on from holds none it lacks"
  end

  # UC-302 §8b: Agree to a proposal
  # UI-150: The reply that says whether the copy holds a record change the records store lacks
  test "a copy with a record change of its own holds one the records store lacks, whether or not the records store has one the copy lacks", ctx do
    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
    copy = ahead_of!(ctx.store, "A reserved book is refused")

    assert checked(ctx, copy) == {200, @holds_one}, "a copy ahead of the records store holds one it lacks"

    late_book_fined!(ctx.writer, %{"title" => "A lost book is replaced"})

    assert checked(ctx, copy) == {200, @holds_one}, "a copy holds one the records store lacks where each holds one the other lacks"
  end

  # UC-302 §8b1, §8c1: Agree to a proposal
  # ADR-226 §Consequences: Copy the records store with relate clone while the service runs
  # docs/knowledge-base/writing-a-fresh-checkouts-two-lock-files-and-cloning-it-changes-nothing-git-holds-and-the-version-of-its-latest-change-is-read-without-its-sections.org: Writing a fresh checkout's two lock files and cloning it changes nothing git holds, and the version of its latest change is read without its sections
  test "a check adds the two lock files to the copy and changes nothing else in it, leaves the records store alone beside itself, and the service writes on", ctx do
    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
    copy = ahead_of!(ctx.store, "A reserved book is refused")
    before = bytes(copy)

    assert {200, @holds_one} = checked(ctx, copy)

    assert Map.drop(bytes(copy), @lock_files) == before, "each file of the copy is as it was"
    assert Enum.sort(Map.keys(bytes(copy)) -- Map.keys(before)) == @lock_files, "the two lock files alone are added"
    assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
    assert %{"?late" => _} = late_book_fined!(ctx.writer, %{"title" => "A lost book is replaced"}), "the service still writes"
  end

  # UC-302 §8a: Agree to a proposal
  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
  test "where what is there is the records store itself, by its path or a link, there is no copy", ctx do
    link = Path.join(make_folder!("recs-test-check-copy"), "store")
    File.ln_s!(ctx.store, link)

    for place <- [ctx.store, link] do
      assert checked(ctx, place) == {200, %{"copy" => false}}, "#{place} is no copy"
    end
  end

  # UC-302 §8c: Agree to a proposal
  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
  # docs/knowledge-base/a-git-merge-of-two-copies-of-records-store-conflicts-and-the-half-merged-copy-cannot-be-read-until-one-side-is-taken-whole.org: A git merge of two copies of records/store conflicts, and the half-merged copy cannot be read until one side is taken whole
  test "a copy that cannot be read is said so, with the cause a start gives and not the copy's path before it", ctx do
    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
    half_merged = copy_of!(ctx.store)
    manifest = Path.join(half_merged, "manifest.json")
    File.write!(manifest, "<<<<<<< HEAD\n" <> File.read!(manifest))
    not_there = Path.join(make_folder!("recs-test-check-copy"), "records/store")

    assert {200, %{"copy" => true, "cannot_be_read" => why}} = checked(ctx, half_merged)
    assert why =~ ~r/\AFailed to clone database: .*\z/, "why is one line, as Relate says it"

    assert checked(ctx, not_there) ==
             {200, %{"copy" => true, "cannot_be_read" => Path.join(not_there, ".cypherlite.lock") <> ": no such file or directory"}},
           "a copy the service does not find cannot be read"

    assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
  end

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
  @tag :capture_log
  test "where the records store does not answer the check fails as any other read does, and does not say that the copy cannot be read", ctx do
    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
    copy = copy_of!(ctx.store)
    {_, 0} = System.cmd("kill", ["-STOP" | relate_serves(ctx.store)])

    failed =
      try do
        checked(ctx, copy)
      rescue
        error -> Plug.Exception.status(error)
      end

    assert failed == 500, "the check fails with status 500, and does not answer #{inspect(failed)}"
    assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
  end

  test "a check that names no copy is refused", ctx do
    for query <- ["", "?copy="], do: assert({400, %{"error" => "check copy needs copy"}} = check(ctx, query))
  end

  # UC-302 §8, §8b: Agree to a proposal
  # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
  test "a running service checks a copy against the records store it writes, and answers on", ctx do
    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
    ahead = ahead_of!(ctx.store, "A reserved book is refused")
    copy = copy_of!(ctx.store)
    written = open!(copy_of!(ctx.store))
    started = {:answering, %{http_port: port}} = run_service(%{"RECS_STORE" => written})

    for {copy, holds} <- [{ahead, true}, {copy, false}, {ahead, true}] do
      reply = http_get(port, "/checks/copy?" <> URI.encode_query(copy: copy))
      assert reply =~ "200 OK" and reply =~ ~s("holds":#{holds}), "the service answers #{holds}, not #{reply}"
    end

    assert http_get(port, "/checks/copy?" <> URI.encode_query(copy: written)) =~ ~s({"copy":false}), "the records store it writes is no copy"
    stop_service(started)
  end
end
