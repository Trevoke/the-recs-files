defmodule Mix.Tasks.Recs.MigrateTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  import RecsService.MigrationStore

  alias RecsService.Relate

  setup do
    dir = Path.join(System.tmp_dir!(), "recs-migrate-#{Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)}")
    store = Path.join(dir, "store")
    docs = Path.join(dir, "docs")
    File.mkdir_p!(docs)
    File.write!(Path.join(docs, "ubiquitous-language.org"), "#+TITLE: Ubiquitous language\n\n* Record management\n- UL-20261015-aaaa :: [[./x.org][Term]]\n")
    on_exit(fn -> File.rm_rf(dir) end)
    %{dir: dir, store: store, docs: docs}
  end

  defp seeded(store), do: with_store(store, &seed!/1)

  defp count(store, cypher) do
    with_store(store, fn conn ->
      {:ok, [%{"n" => n}]} = Relate.query(conn, cypher)
      n
    end)
  end

  test "a store inside the repository is refused", %{docs: docs} do
    store = Path.expand("../../../tmp-store", __DIR__)

    assert_raise Mix.Error, ~r/inside the repository/, fn ->
      Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--draft-titles", "out.tsv"])
    end

    refute File.exists?(store)
  end

  test "a store that does not exist is refused", %{store: store, docs: docs, dir: dir} do
    assert_raise Mix.Error, ~r/does not exist/, fn ->
      Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--draft-titles", Path.join(dir, "out.tsv")])
    end

    refute File.exists?(store)
  end

  test "a store a running relate holds is refused as storage locked", %{store: store, docs: docs, dir: dir} do
    seeded(store)

    with_store(store, fn _conn ->
      assert_raise Mix.Error, ~r/storage locked/, fn ->
        Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--draft-titles", Path.join(dir, "out.tsv")])
      end
    end)
  end

  test "--draft-titles writes one line to a proposal and writes nothing to the store", %{store: store, docs: docs, dir: dir} do
    seeded(store)
    out = Path.join(dir, "titles.tsv")
    capture_io(fn -> Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--draft-titles", out]) end)

    assert [bc, two, retire] = out |> File.read!() |> String.split("\n", trim: true) |> Enum.map(&String.split(&1, "\t"))
    assert bc == ["2026-11-28T00:00:00.000000000Z", "Record management", "BC-1: Record management"]
    assert [<<"2026-11-28T01:00:00.000000000Z">>, "", names] = two
    assert names =~ "ADR-1: Old" and names =~ "UL-1: Term"
    assert retire == ["2026-11-28T03:00:00.000000000Z", "Retire Old", "ADR-1: Old"]
    assert count(store, "MATCH (p:Proposal) RETURN count(p) AS n") == 0
  end

  test "--titles, --edits and --pairs migrate the store, print the entry left out and write the pairs", %{store: store, docs: docs, dir: dir} do
    seeded(store)

    File.write!(Path.join(dir, "titles.tsv"), """
    2026-11-28T00:00:00.000000000Z\tName Record management\tBC-1: Record management
    2026-11-28T01:00:00.000000000Z\tDefine a term\tADR-1: Old | UL-1: Term
    2026-11-28T03:00:00.000000000Z\tRetire the old decision\tADR-1: Old
    """)

    File.write!(Path.join(dir, "edits.json"), JSON.encode!([
      %{"record" => "ADR-20261015-cccc", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}
    ]))

    pairs = Path.join(dir, "pairs.tsv")

    out =
      capture_io(fn ->
        Mix.Tasks.Recs.Migrate.run([
          "--store", store, "--docs", docs, "--titles", Path.join(dir, "titles.tsv"),
          "--edits", Path.join(dir, "edits.json"), "--pairs", pairs
        ])
      end)

    assert out =~ "left out 0 ADR-1: Old drop USES UL-1: Term: Retired\n"
    refute out =~ "carried by"
    assert out =~ "applying 0 entries"
    assert out =~ "proposals 3"
    assert out =~ "cited as edges 3\n"
    assert out =~ "left 1\n"
    assert out =~ "left ADR-1: Old BR-20261202-zz9q\n"
    assert File.read!(pairs) == "ADR-20261015-cccc\tADR-1\nBC-20261202-rngh\tBC-1\nUL-20261015-aaaa\tUL-1\n"
    assert count(store, "MATCH (p:Proposal) RETURN count(p) AS n") == 3
  end

  test "a stopped run prints each problem on a line of its own by record name and writes no pairs file", %{store: store, docs: docs, dir: dir} do
    seeded(store)
    File.write!(Path.join(dir, "titles.tsv"), "2026-11-28T00:00:00.000000000Z\tA\n2026-11-28T01:00:00.000000000Z\tB\n2026-11-28T03:00:00.000000000Z\tC\n")

    File.write!(Path.join(dir, "edits.json"), JSON.encode!([
      %{"record" => "BC-20261202-rngh", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}
    ]))

    pairs = Path.join(dir, "pairs.tsv")

    out =
      capture_io(fn ->
        assert_raise Mix.Error, ~r/stops before writing/, fn ->
          Mix.Tasks.Recs.Migrate.run([
            "--store", store, "--docs", docs, "--titles", Path.join(dir, "titles.tsv"),
            "--edits", Path.join(dir, "edits.json"), "--pairs", pairs
          ])
        end
      end)

    assert out == "applying 1 entries\nentry 0 BC-1: Record management drop USES UL-1: Term: edge not found\n"
    refute File.exists?(pairs)
    assert count(store, "MATCH (p:Proposal) RETURN count(p) AS n") == 0
  end

  test "a stopped plan prints each problem by record name", %{store: store, docs: docs, dir: dir} do
    seeded(store)
    File.write!(Path.join(dir, "titles.tsv"), "2026-11-28T00:00:00.000000000Z\tA\n")

    out =
      capture_io(fn ->
        assert_raise Mix.Error, fn ->
          Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", Path.join(dir, "titles.tsv"), "--pairs", Path.join(dir, "p")])
        end
      end)

    assert out =~ "no title: at 2026-11-28T01:00:00.000000000Z\n"
    refute out =~ "%{"
  end

  test "an option that names a missing file is refused before relate starts", %{store: store, docs: docs, dir: dir} do
    File.mkdir_p!(store)

    assert_raise Mix.Error, ~r/titles.*does not exist/, fn ->
      Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", Path.join(dir, "nope.tsv"), "--pairs", Path.join(dir, "p")])
    end

    assert File.ls!(store) == []
  end
end
