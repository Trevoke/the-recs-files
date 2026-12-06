defmodule RecsDb.TestTmp do
  def dir do
    dir = Path.join(System.tmp_dir!(), "recs-db-test-" <> Base.url_encode64(:crypto.strong_rand_bytes(9)))
    File.mkdir_p!(dir)
    ExUnit.Callbacks.on_exit(fn -> File.rm_rf(dir) end)
    dir
  end

  def path(name), do: Path.join(dir(), name)
end

ExUnit.start()
