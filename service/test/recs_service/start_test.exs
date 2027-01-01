defmodule RecsService.StartTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Service, Start, TestBinary}

  @did_not_start "the service did not start: "

  defp assert_refused({:exited, %{status: status, stdout: stdout, stderr: stderr}}) do
    assert status == 1, "the start ends with exit status 1"
    assert stdout == "", "nothing is written to standard output"
    assert [line, ""] = String.split(stderr, "\n"), "standard error holds one line, ended by a line end"
    refute line == ""
    line
  end

  defp assert_refused(other), do: flunk("the service did not end its start: #{inspect(other)}")

  # docs/knowledge-base/a-socket-bound-without-so-reuseaddr-and-given-it-then-keeps-its-port-from-a-bind-without-it-and-leaves-it-to-a-listener-that-has-it.org: A socket bound without SO_REUSEADDR and given it then keeps its port from a bind without it, and leaves it to a listener that has it
  defp listening!(port, options \\ []) do
    {:ok, socket} = :gen_tcp.listen(port, [:binary, active: false, reuseaddr: true, ip: {127, 0, 0, 1}] ++ options)
    on_exit(fn -> :gen_tcp.close(socket) end)
    socket
  end

  defp answering!(port) do
    listening = listening!(port)
    start_supervised!({Task, fn -> answer_each(listening) end})
  end

  defp answer_each(listening) do
    with {:ok, socket} <- :gen_tcp.accept(listening) do
      :gen_tcp.recv(socket, 0, 1_000)
      :gen_tcp.send(socket, "HTTP/1.1 200 OK\r\ncontent-length: 0\r\n\r\n")
      :gen_tcp.close(socket)
      answer_each(listening)
    end
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a records store another relate serve holds is refused with its storage locked", %{store: store} do
    line = assert_refused(run_service(%{"RECS_STORE" => store}))

    assert String.starts_with?(line, @did_not_start <> "storage locked: ")
    assert String.contains?(line, store), "the path Relate adds is there"
    refute line =~ "hint", "the hint is not said"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a bolt port in use is refused with what Relate says of it" do
    port = free_port()
    script = Path.join(make_folder!("recs-test-in-use"), "relate")

    File.write!(script, """
    #!/bin/sh
    echo "Error: serve --bolt #{port}: cannot bind 127.0.0.1:#{port}: Address already in use (os error 98)"
    echo "hint: choose another port"
    exit 1
    """)

    File.chmod!(script, 0o755)

    line = assert_refused(run_service(%{"RECS_RELATE_BIN" => script}))

    assert String.starts_with?(
             line,
             @did_not_start <> "serve --bolt #{port}: cannot bind 127.0.0.1:#{port}: Address already in use"
           )

    assert String.contains?(line, "in use"), "Relate's reason is said up to \"in use\""
  end

  # UC-313 §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a records store in a folder that cannot be made is refused by the path of the folder, for one no one may write into and one that is a file" do
    closed = make_folder!("recs-test-closed")
    File.chmod!(closed, 0o555)
    on_exit(fn -> File.chmod!(closed, 0o755) end)
    file = Path.join(make_folder!("recs-test-file"), "file")
    File.write!(file, "not a folder\n")

    assert assert_refused(run_service(%{"RECS_STORE" => Path.join([closed, "none", "store"])})) ==
             @did_not_start <> Path.join(closed, "none") <> ": permission denied"

    assert assert_refused(run_service(%{"RECS_STORE" => Path.join(file, "store")})) ==
             @did_not_start <> file <> ": not a directory"

    assert assert_refused(run_service(%{"RECS_STORE" => Path.join([closed, "none", "store"]) <> "/"})) ==
             @did_not_start <> Path.join(closed, "none") <> ": permission denied",
           "a records store given with a last / is in the folder before it"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary that is not there is refused with its path" do
    path = Path.join(System.tmp_dir!(), "no-relate-#{System.unique_integer([:positive])}")

    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => path})) ==
             @did_not_start <> "relate binary not found: " <> path
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary whose path holds é is refused with its letters as given" do
    path = Path.join(System.tmp_dir!(), "no-relate-é-#{System.unique_integer([:positive])}")

    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => path})) ==
             @did_not_start <> "relate binary not found: " <> path
  end

  test "a relate serve that says it listens and answers no connection is refused as one that did not answer" do
    relate = relate_away_at!(Path.join(make_folder!("recs-test-listens"), "away"), listens_and_answers_nothing())

    # UI-158: The reply the service gives when a start fails
    # IO-212 §1: Exit status and stream of a start that fails
    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => relate})) == @did_not_start <> "relate serve did not answer", "the one line says that relate serve did not answer"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary that says nothing is refused as one that did not answer, and its process is gone" do
    dir = make_folder!("recs-test-silent")
    pid_file = Path.join(dir, "silent.pid")
    script = Path.join(dir, "silent.sh")
    File.write!(script, "#!/bin/sh\necho $$ > #{pid_file}\nexec sleep 300\n")
    File.chmod!(script, 0o755)

    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => script})) ==
             @did_not_start <> "relate serve did not answer"

    os_pid = pid_file |> File.read!() |> String.trim()
    assert {_, 1} = System.cmd("kill", ["-0", os_pid], stderr_to_stdout: true), "the script's process is gone"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  # ADR-206 §Decision: Run relate serve as the one writer of the records store
  test "a records store that holds sections in the earlier shape is refused as StoreCheck says, and left free",
       %{conn: conn, store: store} do
    rows!(conn, "CREATE (:Part)")
    stop_supervised!(RecsService.Writer)
    stop_supervised!(RecsService.Relate)
    stop_supervised!(RecsService.RelateProcess)

    assert assert_refused(run_service(%{"RECS_STORE" => store})) ==
             @did_not_start <>
               "the store holds sections in the earlier shape (label :Part), which this release does not read"

    relate =
      start_supervised!(
        {RecsService.RelateProcess,
         bin: RecsService.Config.relate_bin(), store: store, name: nil},
        id: :reopened
      )

    assert is_integer(RecsService.RelateProcess.os_pid(relate)), "a relate serve of the test's own opens the store"
  end

  # UC-313 §2f, §2f1: Start the records service
  # UI-158 §9: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start at a place RECS_PLACE names that is taken is refused with the place as it is named, and what holds it answers on" do
    port = free_port()
    answering!(port)
    place = "http://LocalHost:#{port}"

    assert assert_refused(run_service(%{"RECS_PLACE" => place})) ==
             @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"

    assert http_get(port, "/") =~ ~r/\AHTTP\/1\.1 200 /, "what holds the place answers on"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start at a place whose host the machine does not have is refused with the place and why, can't assign requested address" do
    place = "http://192.0.2.1:#{free_port()}"

    assert assert_refused(run_service(%{"RECS_PLACE" => place})) == @did_not_start <> place <> ": can't assign requested address"
  end

  # UI-158 §8, §9: The reply the service gives when a start fails
  # BR-258: Every system's service is at one usual place by default
  test "a place that is taken is said with how to name another: by RECS_PLACE where that names it, else in docs/records-service.place, the usual place included" do
    for {named_by, how} <- [
          {nil, "write it in docs/records-service.place"},
          {"docs/records-service.place", "write it in docs/records-service.place"},
          {"RECS_PLACE", "set RECS_PLACE to it"}
        ] do
      assert Service.refusal(%{place: "http://127.0.0.1:4790", named_by: named_by}, :eaddrinuse) ==
               "http://127.0.0.1:4790 is taken; to name another place, " <> how
    end
  end

  # UC-313 §2f, §2f1: Start the records service
  # UI-158 §8: The reply the service gives when a start fails
  @tag :capture_log
  test "a place another process takes as the service comes to answer there is refused as taken" do
    port = free_port()
    place = %{place: "http://127.0.0.1:#{port}", host: "127.0.0.1", port: port, named_by: "docs/records-service.place"}
    held = Service.hold!(place, {127, 0, 0, 1})
    :ok = :gen_tcp.close(held)
    listening!(port)
    Process.flag(:trap_exit, true)

    assert {:error, refused} = Service.start_bandit(place, {127, 0, 0, 1}, held)
    assert Start.reason(refused) == place.place <> " is taken; to name another place, write it in docs/records-service.place"
  end

  # UC-313 §2f, §2f1: Start the records service
  # UI-158 §8: The reply the service gives when a start fails
  # docs/knowledge-base/on-linux-a-listener-given-so-reuseport-after-its-bind-lets-another-that-has-it-listen-beside-it-and-keeps-out-one-that-has-not.org: On Linux a listener given SO_REUSEPORT after its bind lets another that has it listen beside it, and keeps out one that has not
  @tag :capture_log
  test "a place another service has as the service comes to answer there again is refused as taken" do
    port = free_port()
    place = %{place: "http://127.0.0.1:#{port}", host: "127.0.0.1", port: port, named_by: "docs/records-service.place"}
    held = Service.hold!(place, {127, 0, 0, 1})
    :ok = :gen_tcp.close(held)
    listening!(port, reuseport: true)
    Process.flag(:trap_exit, true)

    assert {:error, refused} = Service.start_bandit(place, {127, 0, 0, 1}, held)
    assert Start.reason(refused) == place.place <> " is taken; to name another place, write it in docs/records-service.place"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a records store that is a file is refused with its path, as given, before Relate's cause" do
    dir = make_folder!("recs-test-file-store")
    file = Path.join(dir, "f")
    File.write!(file, "")

    assert assert_refused(run_service(%{"RECS_STORE" => file})) ==
             @did_not_start <> "#{file}: io error: Not a directory (os error 20)"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a records store that is a file, spelled through .., is refused with its path as it was given" do
    dir = make_folder!("recs-test-file-store")
    File.write!(Path.join(dir, "f"), "")
    File.mkdir_p!(Path.join(dir, "elsewhere"))
    spelled = Path.join([dir, "elsewhere", "..", "f"])

    assert assert_refused(run_service(%{"RECS_STORE" => spelled})) ==
             @did_not_start <> "#{spelled}: io error: Not a directory (os error 20)"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a records store another relate serve holds, spelled through .., is refused with its storage locked and no path before it",
       %{store: store} do
    File.mkdir_p!(Path.join(Path.dirname(store), "elsewhere"))
    spelled = Path.join([Path.dirname(store), "elsewhere", "..", "store"])

    line = assert_refused(run_service(%{"RECS_STORE" => spelled}))

    assert String.starts_with?(line, @did_not_start <> "storage locked: ")
    assert String.contains?(line, store), "the path Relate adds is there"
    refute String.contains?(line, ".."), "the path as given is not put before it"
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of a relate serve that did not start is the line of its error" do
    assert Start.reason({:relate_serve_did_not_start, "Error: Failed to open Relate: storage locked: /s\nhint: x\n"}) ==
             "storage locked: /s"

    assert Start.reason({:relate_serve_did_not_start, "noise\nError: serve --bolt 1: cannot bind\nhint: x\n"}) ==
             "serve --bolt 1: cannot bind"

    assert Start.reason({:relate_serve_did_not_start, "\n\n  something said\nand more\n"}) == "  something said"
    assert Start.reason({:relate_serve_did_not_start, ""}) == "relate serve did not answer"
    assert Start.reason({:relate_serve_did_not_start, "\n \n"}) == "relate serve did not answer"
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of an exception is the first line of its message that is not blank" do
    error = %RuntimeError{message: "\nwhy it failed\nand more"}

    assert Start.reason(error) == "why it failed"
    assert Start.reason({error, [{__MODULE__, :a, 0, []}]}) == "why it failed"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary that is a folder is refused as one that cannot be run" do
    folder = make_folder!("recs-test-folder")

    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => folder})) ==
             @did_not_start <> "relate binary cannot be run: " <> folder
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary with no execute permission is refused as one that cannot be run" do
    file = Path.join(make_folder!("recs-test-not-executable"), "relate")
    File.write!(file, "#!/bin/sh\nexit 0\n")
    File.chmod!(file, 0o644)

    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => file})) ==
             @did_not_start <> "relate binary cannot be run: " <> file
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary marked executable that this machine cannot run is refused as one that cannot be run" do
    file = Path.join(make_folder!("recs-test-not-runnable"), "relate")
    File.write!(file, "not a program\n")
    File.chmod!(file, 0o755)

    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => file})) ==
             @did_not_start <> "relate binary cannot be run: " <> file
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of an Erlang error with its stack is the message of its exception" do
    stack = [{__MODULE__, :a, 0, []}]

    assert Start.reason({:eacces, stack}) == "Erlang error: :eacces"
    assert Start.reason({:badarg, stack}) == "argument error"
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of an exception is its line as the message has it, and none is empty" do
    assert Start.reason(%ArgumentError{message: "errors were found:\n\n  * one"}) == "errors were found:"
    assert Start.reason(%RuntimeError{message: ":"}) == ":"
    assert Start.reason(%RuntimeError{message: "a path "}) == "a path "
    assert Start.reason(%RuntimeError{message: "\n \n"}) == "%RuntimeError{message: \"\\n \\n\"}"
    assert Start.reason("path/ends/in:") == "path/ends/in:"
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of a relate serve that did not start is its first line that opened with Error and is not blank then, else its first line that is not blank then" do
    assert Start.reason({:relate_serve_did_not_start, "Error: \nnext\n"}) == "next"
    assert Start.reason({:relate_serve_did_not_start, "Error: Failed to open Relate: \nnext\n"}) == "next"
    assert Start.reason({:relate_serve_did_not_start, "first\nError: second\n"}) == "second"
    assert Start.reason({:relate_serve_did_not_start, "Error: \n"}) == "relate serve did not answer"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary path keeps its last colon and its last space in the line" do
    folder = make_folder!("recs-test-slips")

    for slip <- [":", " "] do
      missing = Path.join(folder, "missing" <> slip)

      assert assert_refused(run_service(%{"RECS_RELATE_BIN" => missing})) ==
               @did_not_start <> "relate binary not found: " <> missing

      file = Path.join(folder, "relate" <> slip)
      File.write!(file, "not a program\n")
      File.chmod!(file, 0o644)

      assert assert_refused(run_service(%{"RECS_RELATE_BIN" => file})) ==
               @did_not_start <> "relate binary cannot be run: " <> file
    end
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a relate binary marked executable whose interpreter is not there is refused as one that cannot be run" do
    file = Path.join(make_folder!("recs-test-no-interpreter"), "relate")
    File.write!(file, "#!/no/such/interp\n")
    File.chmod!(file, 0o755)

    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => file})) ==
             @did_not_start <> "relate binary cannot be run: " <> file
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of a string is its first line, and of a statement and message the first line of the message" do
    assert Start.reason("first line\nsecond") == "first line"
    assert Start.reason({"MATCH (n) RETURN n", "the message\nits detail"}) == "the message"
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of anything else is inspect of it on one line" do
    assert Start.reason(:eaddrinuse) == ":eaddrinuse"
    reason = Start.reason({:a, %{b: String.duplicate("long ", 40)}, [1, 2]})
    refute reason =~ "\n"
    assert reason != ""
  end

  # UI-158: The reply the service gives when a start fails
  test "the reason of a supervisor that failed to start a child is that of the child's, nested once more for Bandit" do
    assert Start.reason({:shutdown, {:failed_to_start_child, X, "child said"}}) == "child said"

    assert Start.reason({:shutdown, {:failed_to_start_child, Bandit, {:shutdown, {:failed_to_start_child, :listener, :eaddrinuse}}}}) ==
             ":eaddrinuse"
  end

  # UC-313 §2c, §2c1: Start the records service
  # BR-254 §5: RECS_STORE names another folder for the records store
  # UI-158 §2: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a records store that is a relative path is refused as RECS_STORE is not an absolute path, and no folder is made" do
    checkout = make_folder!("recs-test-relative-store")
    folder = checkout!(checkout, "lending-library-7k3m9x2q\n")
    home = make_folder!("recs-test-home")
    held = fn -> for path <- Path.wildcard(Path.join(checkout, "**"), match_dot: true), do: Path.relative_to(path, checkout) end
    before = held.()

    assert assert_refused(run_service(%{"HOME" => home, "RECS_STORE" => "library/store"}, folder)) ==
             @did_not_start <> "RECS_STORE is not an absolute path: library/store"

    assert File.ls!(folder) == [], "the folder the service was started in is still empty"
    assert held.() == before, "the worktree holds the files and folders it held, and not #{inspect(held.())}"
    assert held_in(home) == [], "HOME holds nothing, and not #{inspect(held_in(home))}"
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  # BR-250 §2: The records store is kept outside the repository by default
  # BR-252 §3: The records service starts only where its records store's folder is named
  test "a records store named under folders that are not there is written there" do
    store = Path.join([make_folder!("recs-test-named-store"), "srv", "library", "store"])

    {:answering, %{http_port: port}} = service = run_service(%{"RECS_STORE" => store})
    reply = http_get(port, "/projections/ADR")
    stop_service(service)

    assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "GET /projections/ADR answers with status 200"
    assert File.exists?(Path.join(store, "manifest.json")), "the folder named holds a manifest.json"
  end

  # UC-313 §4: Start the records service
  test "the service started on an empty folder answers" do
    {:answering, %{http_port: port}} = service = run_service()
    reply = http_get(port, "/projections/ADR")
    stop_service(service)

    assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "GET /projections/ADR answers with status 200"
  end

  # UC-313 §4: Start the records service
  test "the service started on a records store spelled through .. gives its records", %{store: store, writer: writer} do
    %{"?late" => rule} = late_book_fined!(writer)
    stop_supervised!(RecsService.Writer)
    stop_supervised!(RecsService.Relate)
    stop_supervised!(RecsService.RelateProcess)

    File.mkdir_p!(Path.join(Path.dirname(store), "elsewhere"))
    spelled = Path.join([Path.dirname(store), "elsewhere", "..", "store"])
    {:answering, %{http_port: port}} = service = run_service(%{"RECS_STORE" => spelled})
    reply = http_get(port, "/projections/BR")
    stop_service(service)

    assert reply =~ ~r/\AHTTP\/1\.[01] 200 /
    assert reply =~ rule, "the records of the store are given"
  end

  @file_name "docs/records-store.name"
  @place_file "docs/records-service.place"
  @no_folder " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart"

  defp checkout!(folder, content, git \\ :folder, place \\ nil) do
    File.mkdir_p!(Path.join(folder, "docs"))
    File.mkdir_p!(Path.join(folder, "service"))
    if git == :folder, do: File.mkdir_p!(Path.join(folder, ".git")), else: File.write!(Path.join(folder, ".git"), "gitdir: elsewhere\n")
    if content, do: File.write!(Path.join(folder, @file_name), content)
    if place, do: File.write!(Path.join(folder, @place_file), place)
    Path.join(folder, "service")
  end

  # BR-251 §1, §4, §5: A committed file names the records store's folder, once
  # UC-313 §2: Start the records service
  test "the service started from each checkout of one repository gives the records of one records store", %{store: store, writer: writer} do
    %{"?late" => rule} = late_book_fined!(writer)
    stop_supervised!(RecsService.Writer)
    stop_supervised!(RecsService.Relate)
    stop_supervised!(RecsService.RelateProcess)

    home = make_folder!("recs-test-home")
    stores = Path.join(home, ".local/share/the-recs-files/stores")
    File.mkdir_p!(stores)
    File.rename!(store, Path.join(stores, "lending-library-7k3m9x2q"))
    xdg = Path.join(make_folder!("recs-test-xdg"), "not-there")
    named = "lending-library-7k3m9x2q\n"
    base = %{"HOME" => home, "XDG_DATA_HOME" => xdg, "RECS_STORE" => nil}
    first = make_folder!("recs-test-checkout")
    moved = Path.join(make_folder!("recs-test-moved"), "elsewhere")

    starts = fn service_folder, env ->
      {:answering, %{http_port: port}} = service = run_service(env, service_folder)
      reply = http_get(port, "/projections/BR")
      stop_service(service)

      assert reply =~ ~r/\AHTTP\/1\.[01] 200 /
      assert reply =~ rule, "the records of the one store are given"
    end

    starts.(checkout!(first, named), base)
    File.rename!(first, moved)
    starts.(Path.join(moved, "service"), base)
    starts.(checkout!(make_folder!("recs-test-checkout"), named, :file), base)
    starts.(checkout!(make_folder!("recs-test-checkout"), named), Map.put(base, "RECS_STORE", ""))

    refute File.exists?(xdg), "XDG_DATA_HOME names a folder that is still not there"
    assert File.ls!(stores) == ["lending-library-7k3m9x2q"], "stores/ holds the one folder"
  end

  # UC-313 §2a, §2a1: Start the records service
  # BR-252 §1: The records service starts only where its records store's folder is named
  # BR-254 §3: RECS_STORE names another folder for the records store
  # UI-187: The reply the service gives when nothing names its records store's folder
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start in a checkout with no file, RECS_STORE not set or empty, is refused with the path of the file" do
    checkout = Path.join(make_folder!("recs-test-named"), "library é : ")
    File.mkdir_p!(Path.join(checkout, ".git"))
    home = make_folder!("recs-test-home")

    for value <- [nil, ""] do
      line = assert_refused(run_service(%{"HOME" => home, "RECS_STORE" => value}, checkout))

      assert line == @did_not_start <> Path.join(checkout, @file_name) <> @no_folder
      assert File.ls!(checkout) == [".git"], "the checkout holds .git alone"
      assert held_in(home) == [], "HOME holds nothing"
    end
  end

  # UC-313 §2b, §2b1: Start the records service
  # UI-158 §1, §3, §10: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start with a file out of its form is refused with its path, and the line it holds, that it holds more than one or that it is empty" do
    home = make_folder!("recs-test-home")

    for {content, why} <- [
          {"Lending Library-7k3m9x2q\n", "Lending Library-7k3m9x2q"},
          {"lending-library-7k3m9x2q\nlibrary-p04tz8wd\n", "it holds more than one line"},
          {"", "it is empty"}
        ] do
      folder = make_folder!("recs-test-checkout")
      service = checkout!(folder, content)

      assert assert_refused(run_service(%{"HOME" => home, "RECS_STORE" => nil}, service)) ==
               @did_not_start <> Path.join(folder, @file_name) <> " does not name a folder: " <> why

      assert held_in(home) == [], "HOME holds nothing"
    end
  end

  # UC-313 §2: Start the records service
  # BR-250 §1: The records store is kept outside the repository by default
  # BR-251: A committed file names the records store's folder, once
  # IO-186 §readable-name, §drawn: The file that names the records store's folder
  test "a start with a file whose name has no line end after it, or CR LF, answers, its records store in the folder of that name" do
    for ends <- ["", "\r\n"] do
      home = make_folder!("recs-test-home")
      service = checkout!(make_folder!("recs-test-checkout"), "lending-library-7k3m9x2q" <> ends)
      started = run_service(%{"HOME" => home, "RECS_STORE" => nil}, service)

      assert match?({:answering, _}, started), "with #{inspect(ends)} after the name the service answers, and does not end with #{inspect(started)}"
      {:answering, %{http_port: port}} = started
      reply = http_get(port, "/projections/ADR")
      stop_service(started)

      assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "GET /projections/ADR answers with status 200"
      assert File.ls!(Path.join(home, ".local/share/the-recs-files/stores")) == ["lending-library-7k3m9x2q"], "the records store is in the folder of the name"
    end
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a start with RECS_STORE an absolute path answers whatever the file holds" do
    home = make_folder!("recs-test-home")

    for content <- ["Lending Library-7k3m9x2q\n", "lending-library-7k3m9x2q\n"] do
      service = checkout!(make_folder!("recs-test-checkout"), content)
      {:answering, %{http_port: port}} = started = run_service(%{"HOME" => home}, service)
      reply = http_get(port, "/projections/ADR")
      stop_service(started)

      assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "GET /projections/ADR answers with status 200"
      assert held_in(home) == [], "HOME holds nothing"
    end
  end

  defp answered!(started, port, said) do
    assert match?({:answering, %{http_port: ^port}}, started), "#{said}, port #{port}, and not #{inspect(started)}"
    assert http_get(port, "/projections/ADR") =~ ~r/\AHTTP\/1\.[01] 200 /, said
  end

  # UC-313 §2: Start the records service
  # BR-259 §1: A committed file names another place for a system's service
  # BR-261 §1, §2: RECS_PLACE names the service's place for one start of it
  test "a start with RECS_PLACE answers there, beside the service at the place the file holds, and the next start is at the file's again" do
    {named, given} = {free_port(), free_port()}
    content = "http://127.0.0.1:#{named}\n"
    folder = make_folder!("recs-test-checkout")
    service = checkout!(folder, nil, :folder, content)

    first = run_service(%{"RECS_PLACE" => nil}, service)
    answered!(first, named, "the first service answers at the place the file holds")
    second = run_service(%{"RECS_PLACE" => "http://127.0.0.1:#{given}"}, service)
    answered!(second, given, "the second answers at the place RECS_PLACE names")
    answered!(first, named, "the first still answers at its own")
    stop_service(first)
    stop_service(second)
    third = run_service(%{"RECS_PLACE" => nil}, service)
    answered!(third, named, "the next start answers at the place the file holds")
    stop_service(third)

    assert File.read!(Path.join(folder, @place_file)) == content, "the file is left as it was"
  end

  # BR-261 §3: RECS_PLACE names the service's place for one start of it
  test "a start with an empty RECS_PLACE answers at the place the file holds" do
    port = free_port()
    service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "http://127.0.0.1:#{port}\n")

    started = run_service(%{"RECS_PLACE" => ""}, service)
    answered!(started, port, "the service answers at the place the file holds")
    stop_service(started)
  end

  # BR-261: RECS_PLACE names the service's place for one start of it
  test "a start with RECS_PLACE answers there, whatever the file, RECS_HOST and RECS_PORT hold" do
    port = free_port()
    service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "127.0.0.1:4800\n")
    env = %{"RECS_PLACE" => "http://127.0.0.1:#{port}", "RECS_HOST" => "localhost", "RECS_PORT" => "abc"}

    started = run_service(env, service)
    answered!(started, port, "the service answers at the place RECS_PLACE names")
    stop_service(started)
  end

  # IO-187 §host: The file that names the service's place
  test "a start at a place whose host is a name answers at the IPv4 address of that name" do
    port = free_port()

    {:answering, %{place: said}} = started = run_service(%{"RECS_PLACE" => "http://LocalHost:#{port}"})
    # UI-186: The reply the service gives as it starts
    assert said == "http://LocalHost:#{port}", "the place is said as it is named"
    answered!(started, port, "the service answers at 127.0.0.1")
    stop_service(started)
  end

  # IO-187 §host: The file that names the service's place
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start at a place whose host has no address is refused with the place as it is named, and why" do
    place = "http://999.1.1.1:#{free_port()}"

    assert assert_refused(run_service(%{"RECS_PLACE" => place})) == @did_not_start <> place <> ": non-existing domain"
  end

  # UC-313 §2e, §2e1: Start the records service
  # BR-261 §4: RECS_PLACE names the service's place for one start of it
  # UI-158 §7: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start with RECS_PLACE out of the form of a place is refused with its value, whatever the file holds" do
    service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "http://127.0.0.1:#{free_port()}\n")

    assert assert_refused(run_service(%{"RECS_PLACE" => "127.0.0.1:4900"}, service)) ==
             @did_not_start <> "RECS_PLACE does not name a place: 127.0.0.1:4900"
  end

  # UC-313 §2, §2c1, §2e1: Start the records service
  # UI-158 §2: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start whose folder of the records store and whose place are both refused says the folder's" do
    assert assert_refused(run_service(%{"RECS_STORE" => "library/store", "RECS_PLACE" => "127.0.0.1:4900"})) ==
             @did_not_start <> "RECS_STORE is not an absolute path: library/store"
  end

  # UC-313 §2f, §2f1: Start the records service
  # BR-256 §4: However the service ends, nothing it started still holds its records store
  @tag :capture_log
  test "nothing else can listen at a start's place from when the start takes it until the service answers there" do
    Process.flag(:trap_exit, true)

    for _ <- 1..20 do
      port = free_port()
      place = %{place: "http://127.0.0.1:#{port}", host: "127.0.0.1", port: port, named_by: "docs/records-service.place"}
      held = Service.hold!(place, {127, 0, 0, 1})
      test = self()
      other = Task.async(fn -> tries_to_listen(port, fn -> send(test, :tried) end) end)
      assert_receive :tried, 5_000
      started = Service.start_bandit(place, {127, 0, 0, 1}, held)
      send(other.pid, :enough)

      assert Task.await(other) == :never_listened, "the place is never free"
      assert {:ok, bandit} = started
      Supervisor.stop(bandit)
    end
  end

  defp tries_to_listen(port, tried \\ fn -> :ok end) do
    case :gen_tcp.listen(port, ip: {127, 0, 0, 1}, reuseaddr: true) do
      {:ok, _} ->
        :listened

      {:error, :eaddrinuse} ->
        tried.()
        receive do: (:enough -> :never_listened), after: (0 -> tries_to_listen(port))
    end
  end

  # UC-313 §2f, §2f1: Start the records service
  # BR-256 §4: However the service ends, nothing it started still holds its records store
  # UI-158 §8: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a second start at the place the file holds, on the records store of the service that runs there, is refused as taken, and the first runs on" do
    port = free_port()
    service = checkout!(make_folder!("recs-test-checkout"), nil, :folder, "http://127.0.0.1:#{port}\n")
    env = %{"RECS_PLACE" => nil, "RECS_STORE" => Path.join(make_folder!("recs-test-store-parent"), "store")}

    first = run_service(env, service)
    answered!(first, port, "the first service answers at the place the file holds")

    assert assert_refused(run_service(env, service)) ==
             @did_not_start <> "http://127.0.0.1:#{port} is taken; to name another place, write it in docs/records-service.place"

    answered!(first, port, "the first still answers there")
    stop_service(first)
  end

  # UC-313 §2f, §2f1: Start the records service
  # BR-256 §4: However the service ends, nothing it started still holds its records store
  # UI-158 §9: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "of two starts at once at one place, on one records store, one answers and the other is refused as taken" do
    for _ <- 1..3 do
      port = free_port()
      place = "http://127.0.0.1:#{port}"
      env = %{"RECS_PLACE" => place, "RECS_STORE" => Path.join(make_folder!("recs-test-store-parent"), "store")}

      starts = [begin_service(env), begin_service(env)]
      {answering, refused} = starts |> Enum.map(&await_started/1) |> Enum.split_with(&match?({:answering, _}, &1))

      assert [one] = answering, "one start goes on"
      assert [other] = refused, "one start is refused"
      assert assert_refused(other) == @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"
      answered!(one, port, "the one answers at the place")
      stop_service(one)
    end
  end

  # UC-313 §2d, §2d1: Start the records service
  # UI-158 §5, §6, §11: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start with a file out of the form of a place is refused with its path, and the line it holds, that it holds more than one or that it is empty" do
    for {content, why} <- [
          {"127.0.0.1:4800\n", "127.0.0.1:4800"},
          {"http://127.0.0.1:4800\nhttp://127.0.0.1:4900\n", "it holds more than one line"},
          {"", "it is empty"}
        ] do
      folder = make_folder!("recs-test-checkout")
      service = checkout!(folder, nil, :folder, content)

      assert assert_refused(run_service(%{"RECS_PLACE" => nil}, service)) ==
               @did_not_start <> Path.join(folder, @place_file) <> " does not name a place: " <> why
    end
  end

  # ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store
  test "the service given RECS_RELATE_ADDRESS and RECS_RUN_RELATE starts as it would without them" do
    port = free_port()
    listening!(port)

    {:answering, %{http_port: answered}} =
      service = run_service(%{"RECS_RELATE_ADDRESS" => "bolt://127.0.0.1:#{port}", "RECS_RUN_RELATE" => "no"})

    reply = http_get(answered, "/projections/ADR")
    stop_service(service)

    assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "GET /projections/ADR answers with status 200"
  end

  defp store_with_rule!(store, writer) do
    %{"?late" => rule} = late_book_fined!(writer)
    stop_supervised!(RecsService.Writer)
    stop_supervised!(RecsService.Relate)
    stop_supervised!(RecsService.RelateProcess)
    assert relate_serves_gone?(store), "no relate serve holds the records store before the service starts"
    rule
  end

  defp starts_again_with!(rule, store) do
    {:answering, %{http_port: port}} = again = run_service(%{"RECS_STORE" => store})
    reply = http_get(port, "/projections/BR")
    stop_service(again)

    assert reply =~ rule, "a second service gives the rule at /projections/BR"
  end

  @stopped_first @did_not_start <> "it was stopped first"

  # UC-313 §1a, §1a1: Start the records service
  # UI-158 §4: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start that gets a SIGTERM as relate serve comes up on its records store ends 1 and says that it was stopped first, that line alone" do
    {relate, held} = relate_held_at!("'serve '*")
    begun = begin_service(%{"RECS_RELATE_BIN" => relate})
    stop_held!(begun, held)

    assert assert_refused(await_started(begun)) == @stopped_first
  end

  @stops_itself """
  require Logger
  Logger.configure(level: :info)

  stops_itself = fn ->
    {_, 0} = System.cmd("kill", ["-TERM", System.pid()])
    Process.sleep(:infinity)
  end

  """

  # UC-313 §1a, §1a1: Start the records service
  # UI-158 §4: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start that gets a SIGTERM before it finds its records store's folder, or as its last part has logged that it runs, ends 1 and says that it was stopped first, that line alone" do
    for {moment, children} <- [
          {"before it finds the folder", "stops_itself"},
          {"as its last part has logged that it runs",
           "fn -> [%{id: :last, start: {:erlang, :apply, [fn -> Logger.info(\"the last part runs\") && stops_itself.() end, []]}}] end"}
        ] do
      starting = @stops_itself <> "RecsService.Start.start_link(#{children}, strategy: :one_for_one)"

      assert {moment, assert_refused(run_service(%{}, nil, starting: starting))} == {moment, @stopped_first}
    end
  end

  # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
  # UC-313 §4: Start the records service
  # UI-186: The reply the service gives as it starts
  test "the service started as its binary starts it says where it answers, and nothing else, and a SIGTERM then ends it with 0" do
    begun = begin_service(%{}, nil, starting: "RecsService.Start.binary()")
    assert {:answering, _} = await_started(begun)
    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])

    ended = ended!(begun)
    assert ended.status == 0, "the service ends with exit status 0"
    assert ended.stderr == "the service answers at http://127.0.0.1:#{begun.http_port}\n", "one line is written to standard error"
    refute ended.stdout =~ "Running", "and none that it runs to standard output"
  end

  # docs/knowledge-base/plug-1-21-0-makes-a-folder-for-uploads-as-its-application-starts-and-never-removes-it.org: Plug 1.21.0 makes a folder for uploads as its application starts, and never removes it
  test "a start that a SIGTERM ends, and a refused start, leave no folder of Plug's in TMPDIR" do
    for {which, env} <- [{"one a SIGTERM ends", %{}}, {"a refused one", %{"RECS_PLACE" => "nowhere"}}] do
      tmp = make_folder!("recs-test-tmpdir")
      started_as_its_binary(Map.put(env, "TMPDIR", tmp), nil)

      assert {which, Path.wildcard(Path.join(tmp, "plug-*"))} == {which, []}, "#{which} leaves no plug- folder in TMPDIR"
    end
  end

  # docs/knowledge-base/plug-1-21-0-makes-a-folder-for-uploads-as-its-application-starts-and-never-removes-it.org: Plug 1.21.0 makes a folder for uploads as its application starts, and never removes it
  test "where TMPDIR cannot be written to, a start leaves no folder of Plug's under tmp/, and no tmp/ that was not there" do
    unwritable = Path.join(make_folder!("recs-test-tmpdir"), "a-file")
    File.write!(unwritable, "")

    for {which, env} <- [{"one a SIGTERM ends", %{}}, {"a refused one", %{"RECS_PLACE" => "nowhere"}}],
        {there, held} <- [{nil, nil}, {:empty, []}, {:holding, ["notes"]}] do
      folder = make_folder!("recs-test-started-from")
      if there, do: File.mkdir!(Path.join(folder, "tmp"))
      if there == :holding, do: File.write!(Path.join(folder, "tmp/notes"), "")

      started_as_its_binary(Map.put(env, "TMPDIR", unwritable), folder)
      left = with {:ok, names} <- File.ls(Path.join(folder, "tmp")), do: names

      assert {which, there, left} == {which, there, held || {:error, :enoent}}, "#{which} leaves tmp/ as it found it"
    end
  end

  defp started_as_its_binary(env, folder) do
    begun = begin_service(env, folder, starting: "RecsService.Start.binary()")

    case await_started(begun) do
      {:answering, _} ->
        {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])
        assert ended!(begun).status == 0, "the service ends with exit status 0"

      refused ->
        assert_refused(refused)
    end
  end

  # UC-313 §1a, §1a1: Start the records service
  # UI-158 §4: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start by its binary that gets a SIGTERM as what the service rests on starts ends 1 and says that it was stopped first, that line alone" do
    starting = """
    defmodule StopsItself do
      use Application

      def start(_, _) do
        {_, 0} = System.cmd("kill", ["-TERM", System.pid()])
        Process.sleep(:infinity)
      end
    end

    {:ok, [{:application, name, held}]} = :file.consult(:code.where_is_file(~c"recs_service.app"))
    :ok = :application.load({:application, :stops_itself, [mod: {StopsItself, []}, applications: [:elixir]]})
    :ok = :application.load({:application, name, Keyword.update!(held, :applications, &(&1 ++ [:stops_itself]))})
    RecsService.Start.binary()
    """

    tmp = make_folder!("recs-test-tmpdir")
    assert assert_refused(run_service(%{"TMPDIR" => tmp}, nil, starting: starting)) == @stopped_first
    # docs/knowledge-base/plug-1-21-0-makes-a-folder-for-uploads-as-its-application-starts-and-never-removes-it.org: Plug 1.21.0 makes a folder for uploads as its application starts, and never removes it
    assert Path.wildcard(Path.join(tmp, "plug-*")) == [], "it leaves no plug- folder in TMPDIR"
  end

  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a start that has failed and gets a SIGTERM before it says why ends 1 and says why, that line alone" do
    starting = """
    defmodule Failed do
      defexception []

      def message(_) do
        {_, 0} = System.cmd("kill", ["-TERM", System.pid()])
        Process.sleep(1_000)
        "a cause of its own"
      end
    end

    RecsService.Start.start_link(fn -> raise Failed end, strategy: :one_for_one)
    """

    assert assert_refused(run_service(%{}, nil, starting: starting)) == @did_not_start <> "a cause of its own"
  end

  defp ended!(%{port: port, files: {out, err}}) do
    assert_receive {^port, {:exit_status, status}}, 20_000
    %{status: status, stdout: File.read!(out), stderr: File.read!(err)}
  end

  # UI-158 §4: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  test "a service that gets a SIGTERM once it answers ends 0, and says nothing of a start" do
    begun = begin_service()
    assert {:answering, _} = await_started(begun)
    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])

    ended = ended!(begun)
    assert ended.status == 0, "the service ends with exit status 0"
    refute ended.stdout <> ended.stderr =~ "did not start"
  end

  # IO-212 §1: Exit status and stream of a start that fails
  test "what a part of the service logs as it starts is written once the start is over, and a SIGTERM from then on ends the service with 0" do
    starting = """
    #{@stops_itself}
    last = fn -> Logger.info("the last part runs") && Agent.start_link(fn -> nil end) end
    children = fn -> [%{id: :last, start: {:erlang, :apply, [last, []]}}] end
    {:ok, _} = RecsService.Start.start_link(children, strategy: :one_for_one)
    stops_itself.()
    """

    ended = ended!(begin_service(%{}, nil, starting: starting))
    assert ended.status == 0, "the service ends with exit status 0"
    assert [_, _] = String.split(ended.stdout, "the last part runs"), "what the part logged is written once"
    assert ended.stderr == "", "nothing is written to standard error"
  end

  # ADR-170 §Context: Write the records service in Elixir
  # BR-256: However the service ends, nothing it started still holds its records store
  test "on a machine that holds no kill program a stopped service waits for the relate serve it started to end" do
    path = make_folder!("recs-test-path")
    for tool <- ~w(sh basename dirname sed), do: File.ln_s!(System.find_executable(tool), Path.join(path, tool))

    store = Path.join(path, "store")

    begun = begin_service(%{"PATH" => if(TestBinary.path(), do: TestBinary.tools(), else: path), "RECS_STORE" => store})
    assert {:answering, _} = await_started(begun)
    {_, 0} = System.cmd("kill", ["-STOP" | relate_serves(store)])
    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])

    ended = ended!(begun)
    assert relate_serves(store) == [], "no relate serve holds the records store"
    assert ended.status == 0, "the service ends with exit status 0"
    refute ended.stdout =~ "terminating", "no part of the service fails as it is stopped, and it said #{ended.stdout}"
  end

  # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
  # UC-313 §4: Start the records service
  test "a service killed once it answers leaves no relate serve, and a second service answers on the records store", %{store: store, writer: writer} do
    rule = store_with_rule!(store, writer)

    {:answering, %{http_port: port, service: {{os_pid, _}, _}}} = run_service(%{"RECS_STORE" => store})
    assert http_get(port, "/projections/BR") =~ rule, "the service gives the rule before the kill"
    {_, 0} = System.cmd("kill", ["-KILL", os_pid])

    assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds"
    starts_again_with!(rule, store)
  end

  # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
  # UC-313 §1a, §4: Start the records service
  test "a service ended by kill -KILL or kill -TERM as soon as its relate serve is there leaves no relate serve, and a second service answers on the records store", %{store: store, writer: writer} do
    rule = store_with_rule!(store, writer)

    for signal <- ["KILL", "TERM"] do
      %{os_pid: os_pid} = begin_service(%{"RECS_STORE" => store})
      assert [_] = relate_serve_held(store), "a relate serve holds the records store"
      {_, 0} = System.cmd("kill", ["-" <> signal, Integer.to_string(os_pid)])

      assert relate_serves_gone?(store), "after kill -#{signal} no relate serve holds the records store within 5 seconds"
      starts_again_with!(rule, store)
    end
  end

  # BR-263 §3: A running service that cannot come back ends, and says why
  # ADR-206 §Consequences: Run relate serve as the one writer of the records store
  test "the service answers again, on a relate serve started again, once its relate serve is killed, and a SIGTERM then ends it with 0", %{store: store, writer: writer} do
    %{"?late" => rule} = late_book_fined!(writer)
    stop_supervised!(RecsService.Writer)
    stop_supervised!(RecsService.Relate)
    stop_supervised!(RecsService.RelateProcess)

    %{http_port: port} = begun = begin_service(%{"RECS_STORE" => store})
    assert {:answering, _} = await_started(begun)
    assert http_get(port, "/projections/BR") =~ rule, "the service gives the record before the kill"
    assert [first] = relate_serves(store), "one relate serve runs on the records store"
    {_, 0} = System.cmd("kill", ["-KILL", first])

    answer =
      Enum.reduce_while(1..100, nil, fn _, _ ->
        Process.sleep(100)

        with [other] when other != first <- relate_serves(store),
             {:ok, reply} <- try_get(port, "/projections/BR"),
             true <- reply =~ ~r/\AHTTP\/1\.[01] 200 / and reply =~ rule do
          {:halt, {other, reply}}
        else
          _ -> {:cont, nil}
        end
      end)

    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])
    ended = ended!(begun)

    assert {other, _} = answer, "within 10 seconds the service answers with the record, on another relate serve"
    refute other == first
    assert ended.status == 0, "the service ends with exit status 0"
    # UI-186: The reply the service gives as it starts
    assert ended.stderr == "the service answers at http://127.0.0.1:#{port}\n", "where it answers is said once, as it started"
  end

  defp relate_away_at!(away, serving \\ "") do
    relate = Path.join(Path.dirname(away), "relate")

    File.write!(relate, """
    #!/bin/sh
    while [ -e '#{away}' ]; do sleep 0.05; done
    #{serving}
    exec '#{RecsService.Config.relate_bin()}' "$@"
    """)

    File.chmod!(relate, 0o755)
    relate
  end

  defp listens_and_answers_nothing,
    do: "echo 'serve: Bolt listening on bolt://127.0.0.1:#{free_port()} (auth: none)' && exec cat"

  defp loses_its_relate_serve!(%{http_port: port}, store, away) do
    File.write!(away, "")
    assert [serve] = relate_serves(store), "one relate serve runs on the service's records store"
    {_, 0} = System.cmd("kill", ["-KILL", serve])
    assert wait_until(fn -> listeners(port) == [] end), "the service leaves its place while its relate serve is away"
  end

  defp assert_ended_as_it_cannot_come_back(begun) do
    %{status: status, stdout: stdout, stderr: stderr} = ended!(begun)
    assert status == 1, "the service ends with exit status 1"
    refute stdout =~ "the service ended", "why is not written to standard output"
    assert ["the service answers at " <> _, line, ""] = String.split(stderr, "\n"), "standard error holds where it answered and one line more, ended by a line end"
    line
  end

  # BR-263 §1, §4: A running service that cannot come back ends, and says why
  # UI-145 §1: The reply a running service gives when it cannot come back
  # IO-189 §1: Exit status and stream of a running service that cannot come back
  # BR-256: However the service ends, nothing it started still holds its records store
  test "a service whose relate serve is killed, and whose place another service has by then, ends and says that it is taken, and the other answers on", %{store: store, writer: writer} do
    rule = store_with_rule!(store, writer)
    away = Path.join(make_folder!("recs-test-relate"), "away")

    %{http_port: port} = first = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_away_at!(away)})
    assert {:answering, _} = await_started(first)
    assert http_get(port, "/projections/BR") =~ rule, "the first service gives the rule before the kill"

    loses_its_relate_serve!(first, store, away)
    place = "http://127.0.0.1:#{port}"
    {:answering, _} = second = run_service(%{"RECS_PLACE" => place})
    File.rm!(away)

    assert assert_ended_as_it_cannot_come_back(first) == "the service ended: " <> place <> " is taken"
    assert relate_serves(store) == [], "no relate serve holds the first's records store"
    assert length(listeners(port)) == 1, "the second alone listens at the place"
    reply = http_get(port, "/projections/BR")
    assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "the second answers there"
    refute reply =~ rule, "the answer is not the first's"
    stop_service(second)
  end

  # BR-263 §2: A running service that cannot come back ends, and says why
  # UI-145: The reply a running service gives when it cannot come back
  # IO-189 §1: Exit status and stream of a running service that cannot come back
  test "a service whose relate serve is killed, and whose records store another relate serve holds by then, ends and says that its storage is locked", %{store: store, writer: writer} do
    store_with_rule!(store, writer)
    away = Path.join(make_folder!("recs-test-relate"), "away")
    begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_away_at!(away)})
    assert {:answering, _} = await_started(begun)

    loses_its_relate_serve!(begun, store, away)
    other = start_supervised!({RecsService.RelateProcess, bin: RecsService.Config.relate_bin(), store: store, name: nil}, id: :other)
    File.rm!(away)

    assert String.starts_with?(assert_ended_as_it_cannot_come_back(begun), "the service ended: storage locked: ")
    assert relate_serves(store) == [Integer.to_string(RecsService.RelateProcess.os_pid(other))], "the other relate serve alone holds the records store"
  end

  # BR-263: A running service that cannot come back ends, and says why
  # UI-145: The reply a running service gives when it cannot come back
  # IO-189 §1: Exit status and stream of a running service that cannot come back
  test "a service whose relate serve is killed, and fails only after 2 seconds each time it is started again, ends and says what Relate says of it", %{store: store, writer: writer} do
    store_with_rule!(store, writer)
    folder = make_folder!("recs-test-relate")
    {away, fails} = {Path.join(folder, "away"), Path.join(folder, "fails")}
    relate = relate_away_at!(away, "[ -e '#{fails}' ] && sleep 2 && echo 'Error: a cause of its own' && exit 1")
    begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate})
    assert {:answering, _} = await_started(begun)

    File.write!(fails, "")
    loses_its_relate_serve!(begun, store, away)
    File.rm!(away)

    assert assert_ended_as_it_cannot_come_back(begun) == "the service ended: a cause of its own"
  end

  test "a service whose relate serve is killed, and answers no connection each time it is started again, ends and says that it did not answer", %{store: store, writer: writer} do
    store_with_rule!(store, writer)
    folder = make_folder!("recs-test-relate")
    {away, silent} = {Path.join(folder, "away"), Path.join(folder, "silent")}
    begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_away_at!(away, "[ -e '#{silent}' ] && #{listens_and_answers_nothing()}")})
    assert {:answering, _} = await_started(begun)

    File.write!(silent, "")
    loses_its_relate_serve!(begun, store, away)
    File.rm!(away)

    # BR-263: A running service that cannot come back ends, and says why
    # UI-145: The reply a running service gives when it cannot come back
    # IO-189 §1: Exit status and stream of a running service that cannot come back
    assert assert_ended_as_it_cannot_come_back(begun) == "the service ended: relate serve did not answer", "the one line says that the service ended, as relate serve did not answer"
  end

  # UI-145: The reply a running service gives when it cannot come back
  test "a relate serve that ended is said with its exit status, and nothing of what it wrote" do
    assert Start.reason({:relate_serve_exited, 137, "serve: Bolt listening on bolt://127.0.0.1:4000 (auth: none)\n"}) ==
             "relate serve ended with exit status 137"
  end

  defp try_get(port, path) do
    with {:ok, socket} <- :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false], 500) do
      :ok = :gen_tcp.send(socket, "GET #{path} HTTP/1.0\r\n\r\n")
      reply = read_all(socket, "")
      :gen_tcp.close(socket)
      {:ok, reply}
    end
  end
end
