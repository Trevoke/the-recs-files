# ADR-213: Fetch what the service's binary does not carry at its first start
defmodule RecsService.FetchTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Fetch, SmallModel}

  @fetching "the service is fetching Lean 9.9.9 before it starts: 661 MB"
  @did_not_start "the service did not start: "
  @stand_in "#!/bin/sh\necho 'Lean (version 9.9.9)'\n"

  setup do
    {home, test, packed} = {make_folder!("recs-test-home"), self(), packed()}
    {:ok, listening} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
    {:ok, port} = :inet.port(listening)
    server = start_supervised!({Task, fn -> accept_each(listening, test, packed) end})
    :ok = :gen_tcp.controlling_process(listening, server)
    sha256 = :crypto.hash(:sha256, packed) |> Base.encode16(case: :lower)
    %{home: home, ours: Path.join(home, ".local/share/the-recs-files"), at: "http://127.0.0.1:#{port}", sha256: sha256}
  end

  defp packed do
    folder = make_folder!("recs-test-archive")
    lean = Path.join(folder, "lean-9.9.9-linux")

    for {path, text} <- [{"bin/lean", @stand_in}, {"lib/libleanshared.so", :binary.copy("a shared library\n", 200_000)}] do
      File.mkdir_p!(Path.dirname(Path.join(lean, path)))
      File.write!(Path.join(lean, path), text)
    end

    File.chmod!(Path.join(lean, "bin/lean"), 0o755)
    archive = Path.join(folder, "archive.tar")
    :ok = :erl_tar.create(archive, [{~c"lean-9.9.9-linux", String.to_charlist(lean)}])
    archive |> File.read!() |> :zstd.compress() |> IO.iodata_to_binary()
  end

  defp no_archive, do: :binary.copy("not an archive\n", 100) |> :zstd.compress() |> IO.iodata_to_binary()

  defp accept_each(listening, test, packed) do
    {:ok, socket} = :gen_tcp.accept(listening)
    {:ok, asking} = Task.start(fn -> receive do: (:go -> answer(socket, test, packed)) end)
    :ok = :gen_tcp.controlling_process(socket, asking)
    send(asking, :go)
    accept_each(listening, test, packed)
  end

  defp answer(socket, test, packed) do
    {:ok, asked} = :gen_tcp.recv(socket, 0)
    ["GET", path | _] = String.split(asked, " ")
    send(test, {:asked, path})
    whole = "HTTP/1.1 200 OK\r\ncontent-length: #{byte_size(packed)}\r\n\r\n"
    half = binary_part(packed, 0, div(byte_size(packed), 2))

    case path do
      "/lean.tar.zst" -> :gen_tcp.send(socket, "HTTP/1.1 302 Found\r\nlocation: /kept.tar.zst\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")
      "/kept.tar.zst" -> :gen_tcp.send(socket, [whole, packed])
      "/cut-off" -> :gen_tcp.send(socket, [whole, half])
      "/no-archive" -> :gen_tcp.send(socket, ["HTTP/1.1 200 OK\r\ncontent-length: #{byte_size(no_archive())}\r\n\r\n", no_archive()])
      "/silent" -> :gen_tcp.send(socket, [whole, half]) && :gen_tcp.recv(socket, 0, 60_000)
      "/model/" <> name -> answer_file(socket, Path.join(SmallModel.folder(), name))
      _ -> not_found(socket)
    end

    :gen_tcp.close(socket)
  end

  defp answer_file(socket, path) do
    case File.read(path) do
      {:ok, held} -> :gen_tcp.send(socket, ["HTTP/1.1 200 OK\r\ncontent-length: #{byte_size(held)}\r\n\r\n", held])
      _ -> not_found(socket)
    end
  end

  defp not_found(socket), do: :gen_tcp.send(socket, "HTTP/1.1 404 Not Found\r\ncontent-length: 0\r\n\r\n")

  defp pinned(c, address, sha256 \\ nil) do
    %{name: "Lean 9.9.9", called: "Lean", folder: "lean-9.9.9", holds: "bin/lean", address: address, size: 661_235_214, sha256: sha256 || c.sha256}
  end

  # docs/knowledge-base/an-empty-value-in-the-env-of-an-erlang-port-takes-the-variable-out.org: An empty value in the env of an Erlang port takes the variable out
  defp begin_pinning(pinned, home, env \\ %{}, more \\ []) do
    set = for {name, value} <- [{:lean, pinned} | more], do: "Application.put_env(:recs_service, #{inspect(name)}, #{inspect(value, limit: :infinity, printable_limit: :infinity)})\n"

    starting = """
    #{set}
    {:ok, _} = Application.ensure_all_started(:recs_service)
    """

    begin_service(Map.merge(%{"HOME" => home, "RECS_LEAN_BIN" => nil}, env), nil, starting: starting)
  end

  defp said(%{files: {_, err}}), do: File.read!(err)

  defp answers_at(%{http_port: port}), do: "the service answers at http://127.0.0.1:#{port}\n"

  defp ends_unstarted!(begun) do
    assert {:exited, %{status: 1, stdout: "", stderr: said}} = await_started(begun), "the start ends with 1 and writes nothing to standard output"
    said
  end

  # UC-308 §2g, §2g1: Start the records service
  # UI-182 §1: The reply the service gives when a start goes on past what it met
  # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
  test "a first start says that it fetches Lean, puts it whole in a folder named for its version and answers, and the next, of another system, asks for nothing", c do
    before = Path.join(c.ours, "lean-9.9.8/bin/lean")
    File.mkdir_p!(Path.dirname(before))
    File.write!(before, "the one before")
    pinned = pinned(c, c.at <> "/lean.tar.zst")

    begun = begin_pinning(pinned, c.home)
    assert {:answering, _} = first = await_started(begun)
    assert said(begun) == "#{@fetching}\n#{answers_at(begun)}", "it says first that it fetches, and last where it answers"
    stop_service(first)

    lean = Path.join(c.ours, "lean-9.9.9/bin/lean")
    assert {"Lean (version 9.9.9)\n", 0} = System.cmd(lean, []), "the Lean fetched runs"
    assert File.stat!(Path.join(c.ours, "lean-9.9.9/lib/libleanshared.so")).size == 3_400_000, "each file beside it is whole"
    assert File.read!(before) == "the one before", "the version before is left where it is"
    assert Enum.sort(File.ls!(c.ours)) == ["lean-9.9.8", "lean-9.9.9"], "nothing else is left"

    assert_received {:asked, "/lean.tar.zst"}
    assert_received {:asked, "/kept.tar.zst"}
    begun = begin_pinning(pinned, c.home)
    assert {:answering, _} = second = await_started(begun)
    assert said(begun) == answers_at(begun), "the second start says where it answers alone"
    refute_received {:asked, _}, "the second start asks for nothing"
    stop_service(second)
  end

  # UC-308 §2g1a: Start the records service
  # UI-158 §14: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start that cannot fetch Lean is refused, with the address and why, and leaves nothing of it", c do
    nothing_there = "http://127.0.0.1:#{free_port()}/lean.tar.zst"

    for {address, why} <- [
          {c.at <> "/no-longer-there", "404 Not Found"},
          {nothing_there, "connection refused"},
          {"http://no-such-host.invalid/lean.tar.zst", "no address for no-such-host.invalid"},
          {c.at <> "/cut-off", "connection reset by peer"}
        ] do
      store = Path.join(make_folder!("recs-test-store-parent"), "store")

      assert ends_unstarted!(begin_pinning(pinned(c, address), c.home, %{"RECS_STORE" => store})) ==
               "#{@fetching}\n#{@did_not_start}Lean 9.9.9 could not be fetched from #{address}: #{why}\n"

      assert File.ls!(c.ours) == [], "nothing of it is left"
      refute File.exists?(store), "no records store is made"
    end
  end

  # UC-308 §2g1a: Start the records service
  # UI-158 §14: The reply the service gives when a start fails
  test "a start with no folder to put Lean in is refused with the path and why", c do
    File.mkdir_p!(Path.dirname(c.ours))
    File.write!(c.ours, "a file")
    address = c.at <> "/lean.tar.zst"

    assert ends_unstarted!(begin_pinning(pinned(c, address), c.home)) =~
             ~r/\A#{@fetching}\n#{@did_not_start}Lean 9.9.9 could not be fetched from #{address}: #{c.ours}\/\S+: not a directory\n\z/
  end

  # UC-308 §2g1a: Start the records service
  # UI-158 §15: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start that fetches what does not have the checksum its release carries is refused, and leaves nothing of it", c do
    address = c.at <> "/lean.tar.zst"

    assert ends_unstarted!(begin_pinning(pinned(c, address, String.duplicate("0", 64)), c.home)) ==
             "#{@fetching}\n#{@did_not_start}Lean 9.9.9, fetched from #{address}, does not have the checksum this release carries\n"

    assert File.ls!(c.ours) == [], "nothing of it is left"
  end

  # UC-308 §2f, §2f1: Start the records service
  test "a start whose place is taken is refused before it fetches anything", c do
    port = free_port()
    {:ok, taken} = :gen_tcp.listen(port, ip: {127, 0, 0, 1}, reuseaddr: true)
    place = "http://127.0.0.1:#{port}"

    assert ends_unstarted!(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{"RECS_PLACE" => place})) ==
             "#{@did_not_start}#{place} is taken; to name another place, set RECS_PLACE to it\n"

    :gen_tcp.close(taken)
    refute_received {:asked, _}, "nothing is asked for"
  end

  # UC-308 §1a, §1a1: Start the records service
  # UI-158 §4: The reply the service gives when a start fails
  # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  test "a start stopped as it fetches says that it was stopped first; its place is free while it fetches, and the next start clears what it left, and nothing another start still writes", c do
    begun = begin_pinning(pinned(c, c.at <> "/silent"), c.home)
    assert_receive {:asked, "/silent"}, 20_000
    assert {:error, :econnrefused} = :gen_tcp.connect({127, 0, 0, 1}, begun.http_port, []), "nothing listens at its place"

    other = begin_pinning(pinned(c, c.at <> "/silent"), c.home)
    assert_receive {:asked, "/silent"}, 20_000
    assert wait_until(fn -> length(File.ls!(c.ours)) == 2 end), "each start has a part of its own"
    {_, 0} = System.cmd("kill", ["-KILL", to_string(begun.os_pid)])
    assert os_process_gone?(begun.os_pid)

    assert {:answering, _} = last = await_started(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home))
    stop_service(last)
    assert ["lean-9.9.9", "partial." <> _] = Enum.sort(File.ls!(c.ours)), "the part of the start that was ended is gone, and the other's is there"

    {_, 0} = System.cmd("kill", ["-TERM", to_string(other.os_pid)])
    assert ends_unstarted!(other) == "#{@fetching}\n#{@did_not_start}it was stopped first\n"

    assert {:answering, _} = again = await_started(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home))
    stop_service(again)
    assert File.ls!(c.ours) == ["lean-9.9.9"], "a start that finds Lean there clears what is left too"
  end

  @fetching_model "the service is fetching F2LLM-v9-1M before it starts: 3450 MB"
  @loading_model "the service is loading F2LLM-v9-1M before it starts"

  defp meminfo(free, available) do
    file = Path.join(make_folder!("recs-test-meminfo"), "meminfo")
    File.write!(file, "MemTotal:       16384000 kB\nMemFree:        #{free} kB\nMemAvailable:   #{available} kB\nSwapFree:       19000000 kB\n")
    file
  end

  defp searched(%{http_port: port}), do: http_get(port, "/search?q=loan&nearest=true")

  # UC-308 §2g, §2g1: Start the records service
  # UI-182 §1: The reply the service gives when a start goes on past what it met
  # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
  # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
  test "a first start says of Lean and of the model that it fetches each, puts the model's files whole in a folder named for its version, and searches with it, and the next asks for nothing", c do
    model = SmallModel.pinned(c.at <> "/model/")
    begun = begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{}, model: model)
    assert {:answering, first} = started = await_started(begun)
    # UI-186 §1, §3: The reply the service gives as it starts
    assert said(begun) == "#{@fetching}\n#{@fetching_model}\n#{@loading_model}\n#{answers_at(begun)}", "a line for each it fetches, one for the model it loads, and where it answers, in that order"
    assert searched(first) =~ ~s("nearest":[]), "a search is compared"
    stop_service(started)

    put = Path.join(c.ours, model.folder)
    assert Enum.sort(File.ls!(put)) == ["config.json", "model.safetensors", "tokenizer.json"]
    for {name, _} <- model.files, do: assert(File.read!(Path.join(put, name)) == File.read!(Path.join(SmallModel.folder(), name)), "#{name} is whole")
    assert Enum.sort(File.ls!(c.ours)) == [model.folder, "lean-9.9.9"], "nothing else is left"
    for path <- ["/lean.tar.zst", "/kept.tar.zst", "/model/config.json", "/model/tokenizer.json", "/model/model.safetensors"], do: assert_received({:asked, ^path})

    begun = begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{}, model: model)
    assert {:answering, _} = second = await_started(begun)
    assert said(begun) == "#{@loading_model}\n#{answers_at(begun)}", "the second start says that it loads the model, and where it answers"
    refute_received {:asked, _}, "the second start asks for nothing"
    stop_service(second)
  end

  # UC-308 §2g1a: Start the records service
  # UI-158 §14, §15: The reply the service gives when a start fails
  test "a start that cannot fetch a file of the model, or gets one without its checksum, is refused with that file's address, and leaves nothing of the model", c do
    lean = Path.join(c.ours, "lean-9.9.9/bin/lean")
    File.mkdir_p!(Path.dirname(lean))
    File.write!(lean, @stand_in)
    whole = SmallModel.pinned(c.at <> "/model/")
    [config, {name, _} | others] = whole.files

    for {files, why} <- [
          {[config, {"gone.json", "0"} | others], "F2LLM-v9-1M could not be fetched from #{c.at}/model/gone.json: 404 Not Found"},
          {[config, {name, String.duplicate("0", 64)} | others], "F2LLM-v9-1M, fetched from #{c.at}/model/#{name}, does not have the checksum this release carries"}
        ] do
      assert ends_unstarted!(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{}, model: %{whole | files: files})) == "#{@fetching_model}\n#{@did_not_start}#{why}\n"
      assert File.ls!(c.ours) == ["lean-9.9.9"], "Lean is left as it was, and nothing of the model"
    end
  end

  # UC-308 §2g1a: Start the records service
  # UI-158 §14: The reply the service gives when a start fails
  test "a start that finds the model's folder holding something else is refused, and leaves the folder as it was", c do
    model = SmallModel.pinned(c.at <> "/model/")
    folder = Path.join(c.ours, model.folder)
    File.mkdir_p!(folder)
    File.write!(Path.join(folder, "notes"), "mine")

    assert ends_unstarted!(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{"RECS_LEAN_BIN" => "/bin/true"}, model: model)) ==
             "#{@did_not_start}F2LLM-v9-1M could not be fetched from #{c.at}/model/: #{folder} holds something other than F2LLM-v9-1M\n"

    assert File.ls!(folder) == ["notes"], "the folder is as it was"
  end

  # UC-313 §3: Start the records service
  # UI-186 §3: The reply the service gives as it starts
  # UI-158: The reply the service gives when a start fails
  test "a start whose model cannot be read says that it loads it, and then why it did not start", c do
    model = SmallModel.pinned("http://127.0.0.1:1/")
    folder = Path.join(c.ours, model.folder)
    File.mkdir_p!(folder)
    for {name, _} <- model.files, do: File.write!(Path.join(folder, name), "{")

    assert ends_unstarted!(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{"RECS_LEAN_BIN" => "/bin/true"}, model: model)) =~
             ~r/\A#{@loading_model}\n#{@did_not_start}F2LLM-v9-1M could not be read from #{folder}: .+\n\z/
  end

  # UC-308 §2h, §2h1: Start the records service
  # UI-158 §16: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start on a machine with less memory free than the service takes at most is refused before it fetches anything, and makes no records store", c do
    store = Path.join(make_folder!("recs-test-store-parent"), "store")
    more = [model: SmallModel.pinned(c.at <> "/model/"), meminfo: meminfo(6_835_000, 5_078_125)]

    # BR-283 §2, §4: The service starts only where the memory its model takes is free
    assert ends_unstarted!(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{"RECS_STORE" => store}, more)) ==
             "#{@did_not_start}F2LLM-v9-1M needs 7000 MB of memory, and 5200 MB is free; to start it, end other programs\n"

    refute_received {:asked, _}, "nothing is asked for"
    refute File.exists?(c.ours) or File.exists?(store), "nothing is made"
  end

  # UC-308 §2h: Start the records service
  test "a start goes on where what is free, with what the system can give up, is as much as the service takes at most", c do
    model = SmallModel.pinned("http://127.0.0.1:1/")
    File.mkdir_p!(c.ours)
    File.cp_r!(SmallModel.folder(), Path.join(c.ours, model.folder))
    more = [model: model, meminfo: meminfo(976_563, 6_835_938)]

    # BR-283 §1, §3: The service starts only where the memory its model takes is free
    assert {:answering, _} = service = await_started(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{"RECS_LEAN_BIN" => "/bin/true"}, more))
    stop_service(service)
  end

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  test "of two first starts at once each answers, on one whole Lean", c do
    begun = for _ <- 1..2, do: begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home)

    for service <- Enum.map(begun, &await_started/1) do
      assert match?({:answering, _}, service), "each answers, and does not end with #{inspect(service)}"
      stop_service(service)
    end

    assert File.ls!(c.ours) == ["lean-9.9.9"], "one folder is left, and no part of one"
  end

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  # UC-308 §2g1a: Start the records service
  # UI-158 §14: The reply the service gives when a start fails
  test "a start that finds Lean's folder holding something else is refused before it fetches anything, and leaves the folder as it was", c do
    folder = Path.join(c.ours, "lean-9.9.9")
    File.mkdir_p!(folder)
    File.write!(Path.join(folder, "notes"), "mine")
    address = c.at <> "/lean.tar.zst"

    assert ends_unstarted!(begin_pinning(pinned(c, address), c.home)) ==
             "#{@did_not_start}Lean 9.9.9 could not be fetched from #{address}: #{folder} holds something other than Lean\n"

    refute_received {:asked, _}, "nothing is asked for"
    assert File.ls!(folder) == ["notes"], "the folder is as it was"
  end

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  test "an empty folder where Lean is put is replaced", c do
    File.mkdir_p!(Path.join(c.ours, "lean-9.9.9"))

    assert {:answering, _} = service = await_started(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home))
    stop_service(service)
    assert File.regular?(Path.join(c.ours, "lean-9.9.9/bin/lean")), "Lean is in the folder"
  end

  # UI-158 §14: The reply the service gives when a start fails
  test "what cannot be unpacked is said with the folder it was unpacked into, and leaves nothing of it", c do
    address = c.at <> "/no-archive"
    sha256 = :crypto.hash(:sha256, no_archive()) |> Base.encode16(case: :lower)

    assert ends_unstarted!(begin_pinning(pinned(c, address, sha256), c.home)) =~
             ~r/\A#{@fetching}\n#{@did_not_start}Lean 9.9.9 could not be fetched from #{address}: #{c.ours}\/partial\.\w+\/unpacked: \S.*\n\z/

    assert File.ls!(c.ours) == [], "nothing of it is left"
  end

  # UI-158 §14: The reply the service gives when a start fails
  test "where nothing more comes, the fetching ends", c do
    folder = Path.join(c.ours, "lean-9.9.9")
    address = c.at <> "/silent"

    ExUnit.CaptureIO.capture_io(:stderr, fn ->
      assert_raise ArgumentError, "Lean 9.9.9 could not be fetched from #{address}: connection timed out", fn ->
        Fetch.fetch!(pinned(c, address), folder, silent_for: 300)
      end
    end)

    assert File.ls!(c.ours) == [], "nothing of it is left"
  end
end
