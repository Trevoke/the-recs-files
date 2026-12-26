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

  # ADR-209 §Consequences: Carry Relate inside the service's binary
  def relate(home), do: Path.join(home, ".local/share/the-recs-files/bin/relate")
end
