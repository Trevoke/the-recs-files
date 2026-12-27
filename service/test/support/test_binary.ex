defmodule RecsService.TestBinary do
  def path, do: System.get_env("RECS_SERVICE_BINARY")

  # ADR-170 §Context: Write the records service in Elixir
  def tools, do: Path.join(System.tmp_dir!(), "recs-service-binary-test-" <> System.pid())

  def make do
    File.mkdir_p!(tools())
    for tool <- ~w(sh mkdir mktemp mv rm tail tar gzip cmp cp chmod), do: File.ln_s!(System.find_executable(tool), Path.join(tools(), tool))
  end

  def remove, do: File.rm_rf!(tools())

  # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
  def unpacked(home), do: Path.wildcard(Path.join(home, ".local/share/the-recs-files/binaries/*"), match_dot: true)

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
  def put_model(home, from \\ RecsService.SmallModel.folder()) do
    put = model(home)

    with true <- String.starts_with?(home, "/") and not File.exists?(put), :ok <- File.mkdir_p(Path.dirname(put)), do: File.ln_s!(from, put)
  end

  def model(home), do: Path.join([home, ".local/share/the-recs-files", RecsService.Config.pinned_model().folder])

  # ADR-214 §Consequences: Carry Relate inside the service's binary
  def relate(home), do: Path.join(home, ".local/share/the-recs-files/bin/relate")
end
