defmodule RecsDb.BinaryTest do
  use ExUnit.Case, async: true

  import RecsDb.TestMatch

  @moduletag :binary

  defp open(args, home, dir, given \\ [], [program | first] \\ [RecsDb.TestBinary.path()]) do
    env =
      for {name, value} <- Map.merge(%{"PATH" => RecsDb.TestBinary.tools(), "HOME" => home}, Map.new(given)),
          do: {String.to_charlist(name), if(value, do: String.to_charlist(value), else: false)}

    Port.open({:spawn_executable, program}, [:binary, :exit_status, :stderr_to_stdout, args: first ++ args, cd: dir, env: env])
  end

  defp ended(port, said \\ "") do
    receive do
      {^port, {:data, more}} -> ended(port, said <> more)
      {^port, {:exit_status, status}} -> {status, said}
    after
      60_000 -> flunk("the binary did not end within a minute, having said #{inspect(said)}")
    end
  end

  defp asking(given \\ []) do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
    {:ok, at} = :inet.port(listen)
    run = open(["--service", "http://127.0.0.1:#{at}", "proposals"], RecsDb.TestBinary.home(), RecsDb.TestTmp.dir(), given)
    {:os_pid, pid} = Port.info(run, :os_pid)
    {:ok, asked} = :gen_tcp.accept(listen, 60_000)
    {run, pid, asked}
  end

  defp signal(name, pid), do: {_, 0} = System.cmd("kill", ["-" <> name, "#{pid}"])

  defp appears(file, tries \\ 1_200) do
    cond do
      File.exists?(file) ->
        :ok

      tries == 0 ->
        flunk("#{file} did not appear within a minute")

      true ->
        Process.sleep(50)
        appears(file, tries - 1)
    end
  end

  defp unpacked(home), do: Path.wildcard(Path.join(home, ".local/share/the-recs-files/binaries/*"), match_dot: true)

  test "with nothing but a shell and what unpacks it, twelve first runs at once are each answered, and leave one folder" do
    home = RecsDb.TestTmp.dir()
    dir = RecsDb.TestTmp.dir()
    runs = for _ <- 1..12, do: open([], home, dir)

    # ADR-170 §Context: Write the records service in Elixir
    # UI-183 §7: The reply recs-db gives when it is called wrongly
    for run <- runs, do: assert(ended(run) == {2, RecsDb.CLI.usage()}, "a first run says what recs-db run with no arguments says")
    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert_match [folder] = unpacked(home), "one folder is left under ~/.local/share/the-recs-files/, and no part of one"
    assert Path.basename(folder) =~ ~r/\Arecs-db-[0-9a-f]{64}\z/, "it is named for the program and what it holds"
  end

  test "the process started is the VM's, with no node name" do
    {run, pid, asked} = asking()

    # ADR-230 §Decision: Build each binary with mix release, started by a program of our own
    assert File.read!("/proc/#{pid}/comm") == "beam.smp\n", "the process started has become the VM's"
    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    refute File.read!("/proc/#{pid}/cmdline") =~ ~r/\0-s?name\0/, "the VM is given no node name"

    :gen_tcp.close(asked)
    assert {3, _} = ended(run)
  end

  test "the variables Erlang reads flags and libraries from are not read, a node name in one included" do
    for name <- ["ERL_LIBS", "ERL_FLAGS", "ERL_AFLAGS", "ERL_ZFLAGS", "ERL_OTP#{:erlang.system_info(:otp_release)}_FLAGS"] do
      {run, pid, asked} = asking([{name, "-sname a"}])

      # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
      refute File.read!("/proc/#{pid}/cmdline") =~ ~r/\0-s?name\0/, "the VM is given no node name where #{name} holds one"
      refute "\0" <> File.read!("/proc/#{pid}/environ") =~ "\0#{name}=", "the VM is not given #{name}"

      :gen_tcp.close(asked)
      assert {3, _} = ended(run)
    end
  end

  test "a SIGINT to a call that waits for the service ends it at once" do
    {run, pid, asked} = asking()
    signal("INT", pid)

    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert ended(run) == {130, ""}, "the call has ended on the signal, the service having answered nothing"
    :gen_tcp.close(asked)
  end

  test "a first run interrupted as it unpacks leaves nothing unpacked" do
    # docs/knowledge-base/bash-runs-a-scripts-exit-trap-when-a-signal-ends-it-and-zsh-run-as-sh-does-not-on-a-sigint-or-a-sigterm-so-a-script-that-must-clean-up-traps-each-signal-too.org: bash runs a script's EXIT trap when a signal ends it, and zsh run as sh does not on a SIGINT or a SIGTERM, so a script that must clean up traps each signal too
    shells = for [shell | first] <- [["sh"], ["dash"], ["zsh", "--emulate", "sh"]], found = System.find_executable(shell), do: [found | first]

    for shell <- shells, {name, status} <- [{"HUP", 129}, {"INT", 130}, {"TERM", 143}] do
      home = RecsDb.TestTmp.dir()
      dir = RecsDb.TestTmp.dir()
      tar = Path.join(dir, "tar")

      File.write!(tar, """
      #!/bin/sh
      : >"#{dir}/waits"
      tries=0
      until [ -e "#{dir}/goes-on" ] || [ $tries = 1200 ]; do tries=$((tries + 1)); #{System.find_executable("sleep")} 0.05; done
      exec "#{System.find_executable("tar")}" "$@"
      """)

      File.chmod!(tar, 0o755)
      run = open([], home, dir, [{"PATH", dir <> ":" <> RecsDb.TestBinary.tools()}], shell ++ [RecsDb.TestBinary.path()])
      {:os_pid, pid} = Port.info(run, :os_pid)
      appears(Path.join(dir, "waits"))
      assert_match [_] = unpacked(home), "the folder it unpacks into is there"
      signal(name, pid)
      File.write!(Path.join(dir, "goes-on"), "")

      assert ended(run) == {status, ""}, "the run by #{Enum.join(shell, " ")} ends on SIG#{name}, saying nothing"
      # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
      assert unpacked(home) == [], "SIG#{name} to the run by #{Enum.join(shell, " ")} leaves no part of a folder"
    end
  end

  test "an answer that cannot be written leaves no crash dump in the folder recs-db is run in" do
    dir = RecsDb.TestTmp.dir()
    refused = RecsDb.TestTmp.path("proposal")
    File.write!(refused, "no proposal\n")
    refusing = [~s(exec "$0" --service http://127.0.0.1:1 propose "$1" >/dev/full), RecsDb.TestBinary.path(), refused]
    {said, status} = System.cmd("sh", ["-c" | refusing], cd: dir, env: [{"HOME", RecsDb.TestBinary.home()}], stderr_to_stdout: true)

    # docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org: A raw file on /dev/stdout gives the cause of a failed write, which IO.write hides behind :terminated
    assert {said =~ "no space left on device", status} == {true, 1}, "recs-db ends 1, having said why"

    unheard = [~s(exec "$0" --service http://127.0.0.1:1 proposals 2>/dev/full), RecsDb.TestBinary.path()]
    System.cmd("sh", ["-c" | unheard], cd: dir, env: [{"HOME", RecsDb.TestBinary.home()}])

    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert File.ls!(dir) == [], "the folder holds nothing it did not"
  end

  test "an argument is read as it was given, whatever its bytes and the locale" do
    for locale <- ["C", "C.UTF-8"], word <- ["é", <<"x", 0xE9>>, <<"x", 0xE9, " é">>, ""] do
      {said, status} = System.cmd(RecsDb.TestBinary.path(), [word], env: [{"LC_ALL", locale}, {"HOME", RecsDb.TestBinary.home()}], stderr_to_stdout: true)

      # UI-183 §2: The reply recs-db gives when it is called wrongly
      assert {said, status} == {word <> " is no command recs-db reads.\n" <> RecsDb.CLI.usage(), 2}, "#{inspect(word)} is named as given under LC_ALL=#{locale}"
    end
  end

  test "with no HOME it ends 1, saying so, and unpacks nothing" do
    dir = RecsDb.TestTmp.dir()

    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert ended(open([], nil, dir)) == {1, "recs-db: HOME names no folder to unpack into\n"}
    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert File.ls!(dir) == [], "nothing is unpacked into the folder it is run in"
  end

  # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
  test "where HOME cannot be written into it ends 1, saying so in one line" do
    {said, status} = System.cmd(RecsDb.TestBinary.path(), [], env: [{"HOME", "/dev/null"}, {"LC_ALL", "C"}], stderr_to_stdout: true)

    assert {status, said} ==
             {1, "recs-db: #{RecsDb.TestBinary.path()} could not be unpacked into /dev/null/.local/share/the-recs-files/binaries: mkdir: cannot create directory '/dev/null': Not a directory\n"}
  end

  test "a file cut short ends 1, saying so in one line, and leaves nothing unpacked" do
    home = RecsDb.TestTmp.dir()
    cut = RecsDb.TestTmp.path("recs-db")
    File.write!(cut, binary_part(File.read!(RecsDb.TestBinary.path()), 0, 4_000_000))
    {said, status} = System.cmd("sh", [cut], env: [{"HOME", home}, {"LC_ALL", "C"}], stderr_to_stdout: true)

    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert {status, said} == {1, "recs-db: #{cut} could not be unpacked into #{home}/.local/share/the-recs-files/binaries: gzip: stdin: unexpected end of file\n"}
    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert unpacked(home) == [], "no part of a folder is left"
  end

  test "a disk that takes none of its files ends 1, saying so in one line, and leaves nothing unpacked" do
    home = RecsDb.TestTmp.dir()
    full = [~s(trap '' XFSZ; ulimit -f 0; exec "$0"), RecsDb.TestBinary.path()]
    {said, status} = System.cmd("sh", ["-c" | full], env: [{"HOME", home}, {"LC_ALL", "C"}], stderr_to_stdout: true)

    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert {status, length(String.split(said, "\n"))} == {1, 2}, "one line is said, not #{inspect(String.slice(said, 0, 400))}"
    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert said =~ ~r/\Arecs-db: .* could not be unpacked into .*: tar: .*File too large\n\z/, "it names recs-db, and why"
    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
    assert unpacked(home) == [], "no part of a folder is left"
  end
end
