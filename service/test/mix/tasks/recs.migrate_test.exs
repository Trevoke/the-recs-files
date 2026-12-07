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

  defp without_counts(out), do: String.replace(out, ~r/^(sections|has_section|edge_moves|properties|edge_properties): \d+\n/m, "")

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

  test "a draft run relabels an old-shape store to sections and prints the counts", %{store: store, docs: docs, dir: dir} do
    seeded(store)
    out = Path.join(dir, "titles.tsv")
    printed = capture_io(fn -> Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--draft-titles", out]) end)

    assert printed =~ "has_section: 1"
    assert printed =~ "sections: 1"
    assert count(store, "MATCH (p:Part) RETURN count(p) AS n") == 0
    assert count(store, "MATCH ()-[h:HAS_SECTION]->() RETURN count(h) AS n") == 1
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

    assert without_counts(out) == "applying 1 entries\nentry 0 BC-1: Record management drop USES UL-1: Term: edge not found\n"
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

  defp grown(store), do: with_store(store, fn conn -> seed!(conn); grow_unedged!(conn) end)

  defp grown_titles(dir) do
    path = Path.join(dir, "titles.tsv")

    File.write!(path, """
    2026-11-28T00:00:00.000000000Z\tName Record management
    2026-11-28T01:00:00.000000000Z\tDefine a term
    2026-11-28T03:00:00.000000000Z\tRetire the old decision
    2026-11-28T04:00:00.000000000Z\tGrow
    """)

    path
  end

  test "--draft-unedged writes a line to each standing place and writes nothing to the store", %{store: store, docs: docs, dir: dir} do
    grown(store)
    out = Path.join(dir, "unedged.txt")
    capture_io(fn -> Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", grown_titles(dir), "--draft-unedged", out]) end)

    assert File.read!(out) == "edge\tUC-1: Reach a thing\tIO-1\t15\t\tIO-3: Third\n"
    assert count(store, "MATCH (p:Proposal) RETURN count(p) AS n") == 0
    assert count(store, "MATCH (r:Record {id: 'UC-20261015-rrrr'}) RETURN count(r) AS n") == 1
  end

  test "--unedged migrates with the resolutions and prints the counts", %{store: store, docs: docs, dir: dir} do
    grown(store)
    file = Path.join(dir, "unedged.json")
    File.write!(file, JSON.encode!([%{"record" => "UC-1", "id" => "IO-1", "offset" => 15, "successor" => "IO-3", "sections" => []}]))

    out =
      capture_io(fn ->
        Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", grown_titles(dir), "--pairs", Path.join(dir, "p"), "--unedged", file])
      end)

    assert out =~ "unedged edges 1\n"
    assert out =~ "unedged text 0\n"
    assert out =~ "unedged left 1\n"
    assert count(store, "MATCH (:Record {id: 'UC-1'})-[:HAS_SECTION]->(:Section {key: '2'})-[:CITES]->(:Record {id: 'IO-3'}) RETURN count(*) AS n") == 1
  end

  test "a resolution that matches no place stops the run, naming the record", %{store: store, docs: docs, dir: dir} do
    grown(store)
    file = Path.join(dir, "unedged.json")
    File.write!(file, JSON.encode!([%{"record" => "UC-1", "id" => "IO-1", "offset" => 16, "successor" => "IO-3", "sections" => []}]))

    out =
      capture_io(fn ->
        assert_raise Mix.Error, ~r/stops before writing/, fn ->
          Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", grown_titles(dir), "--pairs", Path.join(dir, "p"), "--unedged", file])
        end
      end)

    assert out =~ "unmatched: id IO-1: First; offset 16; record UC-1: Reach a thing\n"
    assert count(store, "MATCH (p:Proposal) RETURN count(p) AS n") == 0
  end

  defp moved_titles(dir) do
    path = Path.join(dir, "titles.tsv")

    File.write!(path, """
    2026-11-28T00:00:00.000000000Z\tName Record management
    2026-11-28T01:00:00.000000000Z\tDefine a term
    2026-11-28T03:00:00.000000000Z\tRetire the old decision
    2026-11-28T04:00:00.000000000Z\tRest
    2026-11-28T06:00:00.000000000Z\tMove
    """)

    path
  end

  @move %{
    "record" => "ADR-20261015-ffff",
    "section" => "Context",
    "rel" => "CITES",
    "from" => %{"to" => "ADR-20261015-dddd", "sections" => ["Decision"]},
    "to" => %{"to" => "ADR-20261128-eeee", "sections" => ["Decision"]}
  }

  defp moving(store), do: with_store(store, fn conn -> seed!(conn); grow_moved!(conn) end)

  test "--moves migrates the store, prints the edges it moves and moves them", %{store: store, docs: docs, dir: dir} do
    moving(store)
    file = Path.join(dir, "moves.json")
    File.write!(file, JSON.encode!([@move]))

    out =
      capture_io(fn ->
        Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", moved_titles(dir), "--pairs", Path.join(dir, "p"), "--moves", file])
      end)

    assert out =~ "moving 1 edges\n"
    assert count(store, "MATCH (:Record {id: 'ADR-3'})-[:EDGE_MOVE]->(:EdgeMove) RETURN count(*) AS n") == 1
    assert count(store, "MATCH (:Record {id: 'ADR-3'})-[:HAS_SECTION]->(:Section)-[:CITES]->(:Record {id: 'ADR-4'}) RETURN count(*) AS n") == 1
  end

  test "without --moves no edge moves", %{store: store, docs: docs, dir: dir} do
    moving(store)

    out = capture_io(fn -> Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", moved_titles(dir), "--pairs", Path.join(dir, "p")]) end)

    refute out =~ "moving"
    assert count(store, "MATCH (:EdgeMove) RETURN count(*) AS n") == 0
  end

  test "a move the plan stops on is printed with its index", %{store: store, docs: docs, dir: dir} do
    moving(store)
    file = Path.join(dir, "moves.json")
    File.write!(file, JSON.encode!([@move, @move]))

    out =
      capture_io(fn ->
        assert_raise Mix.Error, ~r/stops before writing/, fn ->
          Mix.Tasks.Recs.Migrate.run(["--store", store, "--docs", docs, "--titles", moved_titles(dir), "--pairs", Path.join(dir, "p"), "--moves", file])
        end
      end)

    assert without_counts(out) == "move 1: moved twice\n"
    assert count(store, "MATCH (p:Proposal) RETURN count(p) AS n") == 0
  end
end
