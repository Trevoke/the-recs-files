defmodule RecsDb.BinaryTest do
  use ExUnit.Case, async: true

  @moduletag :binary

  defp open(args, home, dir) do
    env = [{~c"PATH", String.to_charlist(RecsDb.TestBinary.tools())}, {~c"HOME", if(home, do: String.to_charlist(home), else: false)}]
    Port.open({:spawn_executable, RecsDb.TestBinary.path()}, [:binary, :exit_status, :stderr_to_stdout, args: args, cd: dir, env: env])
  end

  defp ended(port, said \\ "") do
    receive do
      {^port, {:data, more}} -> ended(port, said <> more)
      {^port, {:exit_status, status}} -> {status, said}
    after
      60_000 -> flunk("the binary did not end within a minute, having said #{inspect(said)}")
    end
  end

  defp unpacked(home), do: Path.wildcard(Path.join(home, ".local/share/the-recs-files/binaries/*"), match_dot: true)

  test "with nothing but a shell and what unpacks it, twelve first runs at once are each answered, and leave one folder" do
    home = RecsDb.TestTmp.dir()
    dir = RecsDb.TestTmp.dir()
    runs = for _ <- 1..12, do: open([], home, dir)

    # ADR-170 §Context: Write the records service in Elixir
    # UI-126 §7: The reply recs-db gives when it is called wrongly
    for run <- runs, do: assert(ended(run) == {2, RecsDb.CLI.usage()}, "a first run says what recs-db run with no arguments says")
    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
    assert [folder] = unpacked(home), "one folder is left under ~/.local/share/the-recs-files/, and no part of one"
    assert Path.basename(folder) =~ ~r/\Arecs-db-[0-9a-f]{64}\z/, "it is named for the program and what it holds"
  end

  test "the process started is the VM's, with no node name" do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
    {:ok, at} = :inet.port(listen)
    run = open(["--service", "http://127.0.0.1:#{at}", "proposals"], RecsDb.TestBinary.home(), RecsDb.TestTmp.dir())
    {:os_pid, pid} = Port.info(run, :os_pid)
    {:ok, asked} = :gen_tcp.accept(listen, 60_000)

    # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
    assert File.read!("/proc/#{pid}/comm") == "beam.smp\n", "the process started has become the VM's"
    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
    refute File.read!("/proc/#{pid}/cmdline") =~ ~r/\0-s?name\0/, "the VM is given no node name"

    :gen_tcp.close(asked)
    assert {3, _} = ended(run)
  end

  test "an answer that cannot be written leaves no crash dump in the folder recs-db is run in" do
    dir = RecsDb.TestTmp.dir()
    refused = RecsDb.TestTmp.path("proposal")
    File.write!(refused, "no proposal\n")
    refusing = [~s(exec "$0" --service http://127.0.0.1:1 propose "$1" >/dev/full), RecsDb.TestBinary.path(), refused]
    {said, status} = System.cmd("sh", ["-c" | refusing], cd: dir, env: [{"HOME", RecsDb.TestBinary.home()}], stderr_to_stdout: true)

    assert {said =~ "no space left on device", status} == {true, 1}, "recs-db ends 1, having said why"
    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
    assert File.ls!(dir) == [], "the folder holds nothing it did not"
  end

  test "an argument is read as it was given, whatever its bytes and the locale" do
    for locale <- ["C", "C.UTF-8"], word <- ["é", <<"x", 0xE9>>, <<"x", 0xE9, " é">>, ""] do
      {said, status} = System.cmd(RecsDb.TestBinary.path(), [word], env: [{"LC_ALL", locale}, {"HOME", RecsDb.TestBinary.home()}], stderr_to_stdout: true)

      # UI-126 §1: The reply recs-db gives when it is called wrongly
      assert {said, status} == {word <> " is no command recs-db reads.\n" <> RecsDb.CLI.usage(), 2}, "#{inspect(word)} is named as given under LC_ALL=#{locale}"
    end
  end

  test "with no HOME it ends 1, saying so, and unpacks nothing" do
    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
    assert ended(open([], nil, RecsDb.TestTmp.dir())) == {1, "recs-db: HOME names no folder to unpack into\n"}
  end

  test "a file cut short ends 1, saying so, and leaves nothing unpacked" do
    home = RecsDb.TestTmp.dir()
    cut = RecsDb.TestTmp.path("recs-db")
    File.write!(cut, binary_part(File.read!(RecsDb.TestBinary.path()), 0, 4_000_000))
    {said, status} = System.cmd("sh", [cut], env: [{"HOME", home}], stderr_to_stdout: true)

    assert {status, List.last(String.split(said, "\n", trim: true))} == {1, "recs-db: #{cut} could not be unpacked into #{home}/.local/share/the-recs-files/binaries"}
    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
    assert unpacked(home) == [], "no part of a folder is left"
  end
end
