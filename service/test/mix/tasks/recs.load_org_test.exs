defmodule Mix.Tasks.Recs.LoadOrgTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  @docs Path.expand("../../fixtures/org/docs", __DIR__)

  setup do
    dir =
      Path.join(
        System.tmp_dir!(),
        "recs-load-#{Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)}"
      )

    on_exit(fn -> File.rm_rf(dir) end)
    %{store: Path.join(dir, "store")}
  end

  test "the org records load into a fresh store, counted by kind and status", %{store: store} do
    out = capture_io(fn -> Mix.Tasks.Recs.LoadOrg.run([@docs, "--store", store]) end)

    assert out =~ "7 records in 12 changes"
    assert out =~ "F Accepted 1"
    assert out =~ "F Superseded 1"
    assert out =~ "UW Accepted 2"
    assert out =~ "7 edges"
    assert out =~ "no refusals"
    assert File.dir?(store)
  end

  test "a store that already exists is left as it is", %{store: store} do
    File.mkdir_p!(store)

    assert_raise Mix.Error, ~r/already exists/, fn ->
      Mix.Tasks.Recs.LoadOrg.run([@docs, "--store", store])
    end

    assert File.ls!(store) == []
  end

  test "a store inside the repository is refused" do
    store = Path.expand("../../../tmp-store", __DIR__)

    assert_raise Mix.Error, ~r/inside the repository/, fn ->
      Mix.Tasks.Recs.LoadOrg.run([@docs, "--store", store])
    end

    refute File.exists?(store)
  end
end
