defmodule RecsService.BinaryTest do
  use ExUnit.Case, async: false

  import RecsService.RelateCase
  alias RecsService.TestBinary

  @moduletag :binary

  @did_not_start "the service did not start: "

  defp ended!(%{port: port, files: {out, err}}) do
    assert_receive {^port, {:exit_status, status}}, 20_000
    {status, File.read!(out), File.read!(err)}
  end

  defp signal(name, os_pid), do: {_, 0} = System.cmd("kill", ["-" <> name, to_string(os_pid)])

  defp holding(folder, tool) do
    held = Path.join(folder, "held")

    File.write!(Path.join(folder, tool), """
    #!/bin/sh
    : >"#{held}"
    tries=0
    until [ -e "#{folder}/goes-on" ] || [ $tries = 1200 ]; do tries=$((tries + 1)); #{System.find_executable("sleep")} 0.05; done
    exec "#{System.find_executable(tool)}" "$@"
    """)

    File.chmod!(Path.join(folder, tool), 0o755)
    held
  end

  # UC-313 §4: Start the records service
  test "with nothing but a shell and what unpacks it, the service answers, on the Relate it carries" do
    home = make_folder!("recs-test-home")
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    {:answering, %{service: {{os_pid, _}, _}}} = service = run_service(%{"HOME" => home, "RECS_STORE" => store})

    # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
    assert File.read!("/proc/#{os_pid}/comm") == "beam.smp\n", "the process started has become the VM's"
    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
    refute File.read!("/proc/#{os_pid}/cmdline") =~ ~r/\0-s?name\0/, "the VM is given no node name"
    assert_match [unpacked] = TestBinary.unpacked(home), "one folder is left, and no part of one"
    assert Path.basename(unpacked) =~ ~r/\Arecs-service-[0-9a-f]{64}\z/, "it is named for the program and what it holds"

    # ADR-214 §Decision, §Consequences: Carry Relate inside the service's binary
    assert [relate] = relate_serves(store)
    assert File.read_link!("/proc/#{relate}/exe") == Path.join(unpacked, "relate/relate"), "the relate serve that runs is the one the binary carries"

    for text <- ["LICENSE", "THIRDPARTY-NOTICES.md"],
        do: assert(File.read!(Path.join([unpacked, "relate", text])) == File.read!(Path.join("../packaging/relate", text)), "Relate's #{text} goes with it")

    # ADR-226 §Decision: Copy the records store with relate clone while the service runs
    copy = Path.join(make_folder!("recs-test-copy"), "store")
    assert {_, 0} = System.cmd(TestBinary.relate(home), ["clone", store, copy], stderr_to_stdout: true)
    assert File.exists?(Path.join(copy, "manifest.json")), "the relate put at bin/relate copies the records store while the service runs"
    assert File.ls!(Path.dirname(TestBinary.relate(home))) == ["relate"], "bin/ holds relate alone"
    stop_service(service)

    put = File.stat!(TestBinary.relate(home))
    {:answering, _} = again = run_service(%{"HOME" => home, "RECS_STORE" => store})
    stop_service(again)
    assert File.stat!(TestBinary.relate(home)).inode == put.inode, "a second start leaves the relate it finds there"
  end

  # ADR-214 §Consequences: Carry Relate inside the service's binary
  test "a relate of another version is replaced, and a process that runs it runs on" do
    home = make_folder!("recs-test-home")
    File.mkdir_p!(Path.dirname(TestBinary.relate(home)))
    File.cp!(System.find_executable("sleep"), TestBinary.relate(home))
    running = Port.open({:spawn_executable, TestBinary.relate(home)}, [:exit_status, args: ["60"]])
    {:os_pid, other} = Port.info(running, :os_pid)

    service = run_service(%{"HOME" => home})
    assert match?({:answering, _}, service), "the service answers, and does not end with #{inspect(service)}"
    assert [unpacked] = TestBinary.unpacked(home)
    assert File.read!(TestBinary.relate(home)) == File.read!(Path.join(unpacked, "relate/relate")), "bin/relate is the one the binary carries"
    refute os_process_gone?(other), "the process that ran the one before runs on"
    signal("KILL", other)
    stop_service(service)
  end

  # ADR-214 §Consequences: Carry Relate inside the service's binary
  test "the services of two systems first started at once both answer, and leave one folder and one relate" do
    home = make_folder!("recs-test-home")
    services = for _ <- 1..2, do: begin_service(%{"HOME" => home})

    for service <- Enum.map(services, &await_started/1) do
      assert match?({:answering, _}, service), "each answers, and does not end with #{inspect(service)}"
      stop_service(service)
    end

    assert_match [_] = TestBinary.unpacked(home), "one folder is left, and no part of one"
    assert File.ls!(Path.dirname(TestBinary.relate(home))) == ["relate"], "bin/ holds relate alone"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "with no HOME, or no place for Relate, it ends 1, saying why in one line" do
    home = make_folder!("recs-test-home")
    File.mkdir_p!(TestBinary.relate(home))
    File.write!(Path.join(TestBinary.relate(home), "held"), "")
    bin = Path.dirname(TestBinary.relate(home))

    assert {1, "", why} = ended!(begin_service(%{"HOME" => home, "LC_ALL" => "C"}))
    assert_match [line, ""] = String.split(why, "\n"), "one line is said, not #{inspect(why)}"
    assert String.starts_with?(line, @did_not_start <> "Relate could not be put at #{bin}/relate: mv: "), "it says why: #{line}"
    assert File.ls!(bin) == ["relate"], "nothing else is left in bin/"

    assert ended!(begin_service(%{"HOME" => nil})) == {1, "", @did_not_start <> "HOME names no folder to unpack into\n"}
  end

  # UC-313 §1a, §1a1: Start the records service
  # UI-158 §4: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start stopped as it unpacks, or as it puts Relate in its place, ends 1, says that it was stopped first and leaves no part of what it wrote" do
    for tool <- ["mktemp", "tar", "cp"], name <- ["HUP", "INT", "TERM"] do
      {home, folder} = {make_folder!("recs-test-home"), make_folder!("recs-test-tools")}
      held = holding(folder, tool)
      begun = begin_service(%{"HOME" => home, "PATH" => folder <> ":" <> TestBinary.tools()})
      assert wait_until(fn -> File.exists?(held) end, 1_000), "the start comes to #{tool}"
      signal(name, begun.os_pid)
      File.write!(Path.join(folder, "goes-on"), "")

      assert {tool, name, ended!(begun)} == {tool, name, {1, "", @did_not_start <> "it was stopped first\n"}}
      assert Path.wildcard(Path.join(home, ".local/share/the-recs-files/*/partial*")) == [], "SIG#{name} at #{tool} leaves no part"
    end
  end

  defp processes_of(home) do
    for "/proc/" <> pid = folder <- Path.wildcard("/proc/[0-9]*"),
        {:ok, called} <- [File.read(Path.join(folder, "cmdline"))],
        String.contains?(called, home),
        do: {pid, String.replace(called, "\0", " ")}
  end

  # BR-256 §1: However the service ends, nothing it started still holds its records store
  # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
  test "a SIGTERM, or a Ctrl-C, stops the service that runs, and Relate with it, and leaves no process" do
    home = make_folder!("recs-test-home")
    env = %{"HOME" => home, "RECS_STORE" => Path.join(make_folder!("recs-test-store-parent"), "store")}

    for {name, status} <- [{"TERM", 0}, {"INT", 130}] do
      begun = begin_service(env)
      assert_match {:answering, %{place: place}} = await_started(begun), "the service answers before the SIG#{name}"
      assert_match [_] = relate_serves(env["RECS_STORE"]), "one relate serve runs on its records store"
      signal(name, begun.os_pid)

      assert {^status, _, said} = ended!(begun)
      # UI-186 §3: The reply the service gives as it starts
      assert said == "the service is loading F2LLM-v2-1.7B before it starts\nthe service answers at #{place}\n", "SIG#{name} has it say nothing but what its start says"
      assert wait_until(fn -> processes_of(home) == [] end), "SIG#{name} leaves no process, and not #{inspect(processes_of(home))}"
    end
  end
end
