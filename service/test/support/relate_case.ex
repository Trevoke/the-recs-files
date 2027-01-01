defmodule RecsService.RelateCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      import RecsService.RelateCase
    end
  end

  # docs/knowledge-base/exunits-assert-of-a-match-with-a-message-fails-with-the-value-and-no-message.org: ExUnit's assert of a match with a message fails with the value and no message
  defmacro assert_match({:=, _, [pattern, expression]}, message) do
    wanted = Macro.to_string(pattern)
    binding_nothing = Macro.prewalk(pattern, &Macro.update_meta(&1, fn meta -> Keyword.put(meta, :generated, true) end))

    quote do
      value = unquote(expression)

      if not match?(unquote(binding_nothing), value) do
        ExUnit.Assertions.flunk(unquote(message) <> "\n\nwanted: " <> unquote(wanted) <> "\n\ngiven: " <> inspect(value, pretty: true))
      end

      unquote(pattern) = value
    end
  end

  setup do: start_records_store!()

  def start_records_store!(id \\ & &1) do
    dir = make_folder!("recs-test")
    store = Path.join(dir, "store")
    start = fn {module, _} = child -> start_supervised!(child, id: id.(module)) end

    relate =
      start.(
        {RecsService.RelateProcess,
         bin: RecsService.Config.relate_bin(), store: store, name: nil}
      )

    conn = start.({RecsService.Relate, relate: relate, name: nil})
    :ok = RecsService.Schema.ensure(conn)
    writer = start.({RecsService.Writer, conn: conn, name: nil, attachments: RecsService.Attachments.folder(store)})

    %{conn: conn, writer: writer, relate: relate, store: store}
  end

  def with_store(store, fun) do
    RecsService.RelateProcess.while_held(store, fn conn ->
      :ok = RecsService.Schema.ensure(conn)
      fun.(conn)
    end)
  end

  def make_folder!(name) do
    dir = Path.join(System.tmp_dir!(), "#{name}-#{Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)}")
    on_exit(fn -> File.rm_rf(dir) end)
    File.mkdir_p!(dir)
    dir
  end

  def make_checkout!(folder, store_named, place_named, git \\ :folder) do
    File.mkdir_p!(Path.join(folder, "docs"))
    if git == :folder, do: File.mkdir_p!(Path.join(folder, ".git")), else: File.write!(Path.join(folder, ".git"), "gitdir: elsewhere\n")
    if store_named, do: File.write!(Path.join(folder, "docs/records-store.name"), store_named)
    if place_named, do: File.write!(Path.join(folder, "docs/records-service.place"), place_named)
    folder
  end

  @service_wait 30_000

  # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
  # docs/knowledge-base/an-empty-value-in-the-env-of-an-erlang-port-takes-the-variable-out.org: An empty value in the env of an Erlang port takes the variable out
  def run_service(env \\ %{}, folder \\ nil, opts \\ []) do
    begin_service(env, folder, opts) |> await_started()
  end

  def begin_service(env \\ %{}, folder \\ nil, opts \\ []) do
    dir = make_folder!("recs-test-service")
    free_port = free_port()
    binary = if opts[:starting], do: nil, else: RecsService.TestBinary.path()

    env =
      Map.merge(
        %{
          "RECS_STORE" => Path.join(dir, "store"),
          "RECS_RELATE_BIN" => if(binary, do: nil, else: RecsService.Config.relate_bin()),
          "PATH" => if(binary && !env["RECS_RELATE_BIN"], do: RecsService.TestBinary.tools(), else: System.get_env("PATH")),
          "RECS_PLACE" => "http://127.0.0.1:#{free_port}",
          "HOME" => Path.join(dir, "home"),
          "RECS_LEAN_BIN" => RecsService.Config.lean_bin()
        },
        env
      )

    http_port = port_to_answer_at!(env["RECS_PLACE"], folder || dir) || free_port
    if env["HOME"], do: File.mkdir_p!(env["HOME"])
    if binary && env["HOME"], do: RecsService.TestBinary.put_model(env["HOME"])
    out = Path.join(dir, "stdout")
    err = Path.join(dir, "stderr")
    started = Path.join(dir, "started")
    root = to_string(:code.root_dir())

    paths =
      for path <- :code.get_path(), not String.starts_with?(to_string(path), root), do: ["-pa ", quoted(path)]

    exported = for {name, ""} <- env, do: "export #{name}=;"
    starting = Path.join(dir, "starting.exs")
    if opts[:starting], do: File.write!(starting, opts[:starting])

    eval =
      if opts[:starting],
        do: "{ok, _} = application:ensure_all_started(logger), 'Elixir.Code':eval_file(<<\"#{starting}\">>).",
        else: "{ok, _} = application:ensure_all_started(recs_service)."

    from_source = [
      quoted(Path.join([root, "bin", "erl"])),
      "-noshell",
      if(Keyword.get(opts, :fnu, true), do: "+fnu", else: ""),
      Enum.intersperse(paths, " "),
      "-eval #{quoted("application:set_env(recs_service, model, nil), " <> eval)}"
    ]

    # ADR-230 §Decision: Build each binary with mix release, started by a program of our own
    started_by = if binary, do: [quoted(binary)], else: from_source
    command = Enum.join(exported ++ ["exec"] ++ started_by ++ [">#{quoted(out)} 2>#{quoted(err)}"], " ")

    set =
      for {name, value} <- env, value not in [nil, ""], do: {String.to_charlist(name), String.to_charlist(value)}

    absent = for {name, value} <- env, value in [nil, ""], do: {String.to_charlist(name), false}

    port =
      Port.open({:spawn_executable, "/bin/sh"}, [:exit_status, args: ["-c", command], env: set ++ absent, cd: folder || dir])

    {:os_pid, os_pid} = Port.info(port, :os_pid)
    service = {{Integer.to_string(os_pid), start_time(os_pid)}, started}
    on_exit(fn -> stop_service_process(service) end)
    %{port: port, service: service, os_pid: os_pid, http_port: http_port, files: {out, err}}
  end

  # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
  # ADR-214 §Consequences: Carry Relate inside the service's binary
  def held_in(home) do
    if RecsService.TestBinary.path() do
      for put <- ["binaries", "bin", RecsService.Config.pinned_model().folder], do: File.rm_rf!(Path.join([home, ".local/share/the-recs-files", put]))
      for folder <- [".local/share/the-recs-files", ".local/share", ".local"], do: File.rmdir(Path.join(home, folder))
    end

    File.ls!(home)
  end

  @usual_port 4790

  # BR-258: Every system's service is at one usual place by default
  defp port_to_answer_at!(named, folder) do
    before = System.get_env("RECS_PLACE")
    put_place(named)

    try do
      %{port: port} = File.cd!(folder, &RecsService.Config.place/0)
      if port == @usual_port, do: flunk("a test starts no service at port #{@usual_port}, where the system's own is")
      port
    rescue
      ArgumentError -> nil
    after
      put_place(before)
    end
  end

  defp put_place(nil), do: System.delete_env("RECS_PLACE")
  defp put_place(named), do: System.put_env("RECS_PLACE", named)

  def await_started(%{port: port, service: service, http_port: http_port, files: files}) do
    await_service(port, service, http_port, files, System.monotonic_time(:millisecond) + @service_wait)
  end

  def relate_held_at!(called) do
    dir = make_folder!("recs-test-relate-held")
    {relate, held} = {Path.join(dir, "relate"), Path.join(dir, "held")}

    File.write!(relate, """
    #!/bin/sh
    case "$*" in
      #{called}) : >'#{held}'; read -r _; exit 1 ;;
    esac
    exec '#{RecsService.Config.relate_bin()}' "$@"
    """)

    File.chmod!(relate, 0o755)
    {relate, held}
  end

  def stop_held!(%{os_pid: os_pid}, held, signal \\ "TERM") do
    assert wait_until(fn -> File.exists?(held) end, 1_000), "the start comes to where it is held within 20 seconds"
    {_, 0} = System.cmd("kill", ["-" <> signal, Integer.to_string(os_pid)])
  end

  def os_process_gone?(os_pid) do
    wait_until(fn -> match?({_, 1}, System.cmd("kill", ["-0", to_string(os_pid)], stderr_to_stdout: true)) end)
  end

  def relate_serves_gone?(store), do: wait_until(fn -> relate_serves(store) == [] end)

  def relate_serve_held(store) do
    wait_until(fn -> relate_serves(store) != [] end)
    relate_serves(store)
  end

  def wait_until(done?, tries \\ 250) do
    cond do
      done?.() -> true
      tries == 0 -> false
      true -> Process.sleep(20) && wait_until(done?, tries - 1)
    end
  end

  def relate_serves(store) do
    {out, 0} = System.cmd("ps", ["-eo", "pid,args"])

    for line <- String.split(out, "\n"),
        String.contains?(line, "relate") and String.contains?(line, " serve ") and String.contains?(line, store),
        [pid | _] = String.split(String.trim(line), " "),
        do: pid
  end

  def http_get(port, path) do
    {:ok, reply} = try_get(port, path, :infinity)
    reply
  end

  def try_get(port, path, within \\ 500) do
    with {:ok, socket} <- :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false], within) do
      :ok = :gen_tcp.send(socket, "GET #{path} HTTP/1.0\r\n\r\n")
      reply = read_all(socket, "")
      :gen_tcp.close(socket)
      {:ok, reply}
    end
  end

  def read_all(socket, acc) do
    case :gen_tcp.recv(socket, 0, 5_000) do
      {:ok, data} -> read_all(socket, acc <> data)
      {:error, _} -> acc
    end
  end

  def stop_service({:answering, %{service: service}}), do: stop_service_process(service)

  defp await_service(port, service, http_port, {out, err}, deadline) do
    receive do
      {^port, {:exit_status, status}} ->
        {:exited, %{status: status, stdout: File.read!(out), stderr: File.read!(err)}}
    after
      100 ->
        note_started(service)

        cond do
          place = says_where_it_answers(err) ->
            assert listens?(service, http_port) and answers?(http_port), "once the service says that it answers at #{place}, it answers at port #{http_port}"
            {:answering, %{http_port: http_port, service: service, place: place}}

          System.monotonic_time(:millisecond) > deadline ->
            stop_service_process(service)
            flunk("the service neither ended nor answered in #{div(@service_wait, 1000)} seconds")

          true ->
            await_service(port, service, http_port, {out, err}, deadline)
        end
    end
  end

  # UI-186: The reply the service gives as it starts
  defp says_where_it_answers(err) do
    with [_, place] <- Regex.run(~r/(?:\A|\n)the service answers at (.*)\n\z/, File.read!(err)), do: place
  end

  # docs/knowledge-base/the-inode-in-a-listeners-line-of-proc-net-tcp-is-the-one-a-file-descriptor-of-its-process-leads-to-which-tells-whether-a-process-listens-at-a-port.org: The inode in a listener's line of /proc/net/tcp is the one a file descriptor of its process leads to, which tells whether a process listens at a port
  defp listens?({{os_pid, _}, _}, port) do
    descriptors = "/proc/#{os_pid}/fd"

    with [inode | _] <- listeners(port),
         {:ok, names} <- File.ls(descriptors) do
      Enum.any?(names, &(File.read_link(Path.join(descriptors, &1)) == {:ok, "socket:[#{inode}]"}))
    else
      _ -> false
    end
  end

  def listeners(port) do
    address = "0100007F:" <> String.pad_leading(Integer.to_string(port, 16), 4, "0")

    for line <- String.split(File.read!("/proc/net/tcp"), "\n"),
        [_, ^address, _, "0A", _, _, _, _, _, inode | _] <- [String.split(line)],
        do: inode
  end

  defp answers?(port) do
    with {:ok, socket} <- :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false], 500) do
      :gen_tcp.send(socket, "GET /projections/ADR HTTP/1.0\r\n\r\n")
      reply = :gen_tcp.recv(socket, 0, 2_000)
      :gen_tcp.close(socket)
      match?({:ok, "HTTP/1." <> _}, reply)
    else
      _ -> false
    end
  end

  defp note_started({root, started} = service) do
    if alive?(root) do
      known = known_started(started)
      noted = for pid <- descendants(elem(root, 0)), time = start_time(pid), {pid, time} not in known, do: {pid, time}
      File.write!(started, Enum.map(noted, fn {pid, time} -> "#{pid} #{time}\n" end), [:append])
    end

    service
  end

  defp known_started(started) do
    case File.read(started) do
      {:ok, text} -> for line <- String.split(text, "\n", trim: true), [pid, time] = String.split(line, " "), do: {pid, time}
      _ -> []
    end
  end

  defp descendants(pid) do
    case System.cmd("pgrep", ["-P", pid], stderr_to_stdout: true) do
      {out, 0} -> for child <- String.split(out, "\n", trim: true), do: [child | descendants(child)]
      _ -> []
    end
    |> List.flatten()
  end

  defp start_time(pid) do
    with {:ok, stat} <- File.read("/proc/#{pid}/stat"),
         [_, after_name] <- String.split(stat, ") ", parts: 2) do
      Enum.at(String.split(after_name, " "), 19)
    else
      _ -> nil
    end
  end

  defp alive?({_, nil}), do: false
  defp alive?({pid, time}), do: start_time(pid) == time

  defp stop_service_process({{os_pid, _} = root, started} = service) do
    if alive?(root) do
      note_started(service)
      System.cmd("kill", ["-TERM", os_pid], stderr_to_stdout: true)
      wait_gone(root, 150)
      note_started(service)
    end

    for {pid, _} = descendant <- known_started(started), alive?(descendant),
        do: System.cmd("kill", ["-KILL", pid], stderr_to_stdout: true)

    if alive?(root), do: System.cmd("kill", ["-KILL", os_pid], stderr_to_stdout: true)
    Enum.each([root | known_started(started)], &wait_gone(&1, 50))
  end

  defp wait_gone(started, tries) do
    if alive?(started) and tries > 0 do
      Process.sleep(100)
      wait_gone(started, tries - 1)
    end
  end

  defp quoted(text), do: "'" <> String.replace(to_string(text), "'", "'\\''") <> "'"

  # docs/knowledge-base/linux-hands-out-by-itself-only-the-ports-of-ip-local-port-range-to-a-listener-on-port-0-and-to-an-outgoing-connection.org: Linux hands out by itself only the ports of ip_local_port_range, to a listener on port 0 and to an outgoing connection
  # docs/knowledge-base/a-socket-bound-without-so-reuseaddr-and-given-it-then-keeps-its-port-from-a-bind-without-it-and-leaves-it-to-a-listener-that-has-it.org: A socket bound without SO_REUSEADDR and given it then keeps its port from a bind without it, and leaves it to a listener that has it
  def free_port do
    [first_handed_out | _] = String.split(File.read!("/proc/sys/net/ipv4/ip_local_port_range"))
    port = Enum.random(10_000..(String.to_integer(first_handed_out) - 1)//1)
    {:ok, socket} = :socket.open(:inet, :stream, :tcp)

    case :socket.bind(socket, %{family: :inet, addr: {127, 0, 0, 1}, port: port}) do
      :ok ->
        :ok = :socket.setopt(socket, {:socket, :reuseaddr}, true)
        port

      {:error, :eaddrinuse} ->
        :socket.close(socket)
        free_port()
    end
  end

  def on_every_connection(conn, fun) do
    test = self()

    held =
      for _ <- connections() do
        Task.async(fn ->
          DBConnection.run(conn, fn c ->
            send(test, {:held, self()})
            receive do: (:all_held -> fun.(c))
          end)
        end)
      end

    for %{pid: pid} <- held, do: assert_receive({:held, ^pid}, 5_000)
    for %{pid: pid} <- held, do: send(pid, :all_held)
    Task.await_many(held)
  end

  def connections do
    for {_, pool, _, _} <- DynamicSupervisor.which_children(DBConnection.ConnectionPool.Supervisor),
        {_, connection, _, _} <- Supervisor.which_children(pool),
        do: connection
  end

  # BR-319: A use case leads to each record a proposal adds or would cut off
  def draft(kind, handle, overrides \\ %{}) do
    fields = if kind == "UC", do: %{"fields" => Map.merge(%{"level" => "User goal"}, Map.get(overrides, "fields", %{}))}, else: %{}

    # IO-226: The text of a data description
    text = if kind == "DD", do: "#+begin_src lean\n#+end_src\n", else: "Text of #{handle}"

    Map.merge(
      %{"handle" => handle, "kind" => kind, "title" => "Title of #{handle}", "text" => text},
      Map.merge(overrides, fields)
    )
  end

  # BR-319 §1: A use case leads to each record a proposal adds or would cut off
  # BR-308: A record has edges only to its category and those it points to
  def use_case_leading_to(records, handle \\ "?use-case") do
    {steps, through} =
      records
      |> List.wrap()
      |> Enum.with_index(1)
      |> Enum.map(fn {record, n} -> leading_step(record, n, handle) end)
      |> Enum.unzip()

    use_case =
      draft("UC", handle, %{
        "text" => Enum.map_join(steps, &"#{&1["key"]}. #{&1["text"]}\n"),
        "sections" => Enum.map(steps, &Map.take(&1, ["kind", "key", "text"])),
        "cites" => Enum.map(steps, & &1["cite"])
      })

    [use_case | Enum.reject(through, &is_nil/1)]
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  def leading_move(record, to, successor, step \\ "1")

  def leading_move(term, "BC-" <> _ = to, successor, _step) do
    %{"record" => term, "edge" => %{"to" => to, "rel" => "BELONGS_TO"}, "successor" => successor, "sections" => []}
  end

  def leading_move(use_case, to, successor, step) do
    rel = if String.starts_with?(to, "UL-"), do: "USES", else: "CITES"
    %{"record" => use_case, "edge" => %{"to" => to, "rel" => rel, "from" => step}, "successor" => successor, "sections" => []}
  end

  defp leading_step(%{"handle" => name, "kind" => kind}, n, handle), do: leading_step(name, kind, n, handle)
  defp leading_step(%{"id" => name, "kind" => kind}, n, handle), do: leading_step(name, kind, n, handle)
  defp leading_step(id, n, handle) when is_binary(id), do: leading_step(id, id |> String.split("-") |> hd(), n, handle)

  defp leading_step(name, "SG", n, handle) do
    through = draft("UI", "#{handle}-#{n}", %{"text" => "[[#{name}]]", "cites" => [%{"to" => name}]})
    leading_step(through, n, handle) |> elem(0) |> then(&{&1, through})
  end

  defp leading_step(name, "BC", n, handle) do
    through = draft("UL", "#{handle}-#{n}", %{"cites" => [%{"to" => name, "rel" => "BELONGS_TO"}]})
    leading_step(through, n, handle) |> elem(0) |> then(&{&1, through})
  end

  defp leading_step(name, kind, n, _handle) do
    {text, rel} = if kind == "UL", do: {"[[#{name}][term]]", "USES"}, else: {"[[#{name}]]", "CITES"}
    {%{"kind" => "Step", "key" => "#{n}", "text" => text, "cite" => %{"to" => name, "rel" => rel, "from" => "#{n}"}}, nil}
  end

  def seed_bounded_context(conn) do
    seed_record(conn, "BC-99", "BC", 1)
    seed_status(conn, "BC-99", "Accepted", 1)
  end

  def term(handle, overrides \\ %{}) do
    belongs = %{"to" => "BC-99", "rel" => "BELONGS_TO"}
    draft("UL", handle, Map.update(overrides, "cites", [belongs], &[belongs | &1]))
  end

  def propose(writer, records, opts \\ []) do
    RecsService.Writer.apply_change(
      writer,
      %{
        "op" => "propose",
        "title" => Keyword.get(opts, :title, "A proposal"),
        "source" => Keyword.get_lazy(opts, :source, fn -> source_of(records, opts) end),
        "records" => List.wrap(records),
        "retires" => Keyword.get(opts, :retires, []),
        "moves" => Keyword.get(opts, :moves, [])
      },
      Keyword.take(opts, [:dry_run])
    )
  end

  defp source_of(records, opts) do
    case List.wrap(records) do
      [%{"handle" => handle} | _] -> handle
      [] -> opts |> Keyword.get(:retires, []) |> List.first(%{}) |> Map.get("id")
    end
  end

  def library!(writer, return_sections \\ []) do
    step = %{"kind" => "Step", "key" => "2", "text" => "A reserved book is refused, as [[?renew §4]] says."}
    sections = [step | return_sections]

    standing!(writer, [
      draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. The library refuses a reserved book.\n",
                              "sections" => [%{"kind" => "Step", "key" => "4", "text" => "The library refuses a reserved book."}]}),
      draft("UC", "?return", %{"title" => "Return a book", "text" => Enum.map_join(sections, &"#{&1["key"]}. #{&1["text"]}\n"),
                               "sections" => sections,
                               "cites" => [%{"to" => "?renew", "sections" => ["4"], "from" => "2"}]})
    ])
  end

  def renew_successor(overrides \\ %{}) do
    draft("UC", "?renew2", Map.merge(%{"title" => "Renew a loan", "supersedes" => ["UC-1"], "text" => "5. The library refuses a reserved book.\n",
                                       "sections" => [%{"kind" => "Step", "key" => "5", "text" => "The library refuses a reserved book."}]}, overrides))
  end

  def return_move(overrides \\ %{}) do
    Map.merge(%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
                "successor" => "?renew2", "sections" => ["5"]}, overrides)
  end

  # BR-315 §1: A proposed record's text cites a record with no words of its own
  def late_book_fined!(writer, overrides \\ %{}) do
    late = draft("BR", "?late", Map.merge(%{"title" => "A late book is fined"}, overrides))
    standing!(writer, [late | use_case_leading_to([late], "?fine")])
  end

  # BR-315 §1, §2: A proposed record's text cites a record with no words of its own
  def fine_successor(use_case, rule, bracket, overrides \\ %{}) do
    step = "The library fines the borrower, as #{bracket} says."

    draft("UC", "?fine", Map.merge(%{"title" => "Fine a late book", "supersedes" => [use_case], "text" => "2. #{step}\n",
                                     "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}],
                                     "cites" => [%{"to" => rule, "from" => "2"}]}, overrides))
  end

  def revise(writer, proposal, changes, opts \\ []) when is_binary(proposal),
    do: RecsService.Writer.apply_change(writer, Map.merge(%{"op" => "revise", "proposal" => proposal}, changes), opts)

  def agree(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "agree", "proposal" => proposal})
  def abandon(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "abandon", "proposal" => proposal})

  def standing!(writer, records, opts \\ []) do
    {:ok, %{proposal: p, ids: ids}} = propose(writer, records, opts)
    {:ok, _} = agree(writer, p)
    ids
  end

  def retire!(writer, id, reason) do
    {:ok, %{proposal: p}} = propose(writer, [], retires: [%{"id" => id, "reason" => reason}], title: "Retire #{id}")
    {:ok, _} = agree(writer, p)
    :ok
  end

  def rule_rows(conn, name, params) do
    {_, cypher} = List.keyfind(RecsService.Rules.load(), name, 0)
    {:ok, rows} = RecsService.Relate.query(conn, cypher, params)

    rows
  end

  def held_moves(conn, proposal) do
    rows!(conn, """
    MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
    RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
           m.successor AS successor, m.sections AS sections ORDER BY h.order
    """, %{p: proposal})
  end

  def rows!(conn, cypher, params \\ %{}) do
    {:ok, rows} = RecsService.Relate.query(conn, cypher, params)
    rows
  end

  def stamp(n), do: "2026-12-03T00:00:00.00000000#{n}Z"

  def seed_record(conn, id, kind, n) do
    rows!(
      conn,
      "CREATE (:Record:#{kind} {id: $id, kind: $kind, title: 't', text: 't', recorded_at: datetime($at)})",
      %{"id" => id, "kind" => kind, "at" => stamp(n)}
    )
  end

  def seed_status(conn, id, status, n, reason \\ nil) do
    rows!(
      conn,
      "MATCH (r:Record {id: $id}) CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: $status, at: datetime($at), reason: $reason})",
      %{"id" => id, "status" => status, "at" => stamp(n), "reason" => reason}
    )
  end

  def seed_chain(conn, id, statuses) do
    seed_record(conn, id, "UL", 1)
    for {status, n} <- Enum.with_index(statuses, 1), do: seed_status(conn, id, status, n)
    :ok
  end

  def seed_standing(conn, id) do
    seed_record(conn, id, id |> String.split("-") |> hd(), 1)
    seed_status(conn, id, "Accepted", 1)
  end

  def seed_edge(conn, from, section, rel, to, sections \\ []) do
    [_] =
      rows!(
        conn,
        """
        MATCH (r:Record {id: $from}), (t:Record {id: $to})
        OPTIONAL MATCH (r)-[:HAS_SECTION]->(s:Section {key: $section})
        WITH t, CASE WHEN $section IS NULL THEN r ELSE s END AS src
        CREATE (src)-[e:#{rel} {sections: $sections}]->(t)
        RETURN type(e) AS rel
        """,
        %{"from" => from, "section" => section, "to" => to, "sections" => sections}
      )

    :ok
  end

  def seed_successors(conn, old, ids) do
    for id <- ids do
      seed_standing(conn, id)
      seed_edge(conn, id, nil, "SUPERSEDES", old)
    end
  end

  def seed_proposal(conn, id, proposed) do
    rows!(conn, "CREATE (:Proposal {id: $id, recorded_at: datetime($at)})", %{"id" => id, "at" => stamp(1)})

    for record <- proposed do
      seed_record(conn, record, record |> String.split("-") |> hd(), 1)
      seed_status(conn, record, "Proposed", 1)
      rows!(conn, "MATCH (p:Proposal {id: $id}), (r:Record {id: $record}) CREATE (p)-[:PROPOSES]->(r)", %{"id" => id, "record" => record})
    end
  end

  def broken_rules({:refused, refusals}), do: refusals |> Enum.map(& &1.rule) |> Enum.sort()
end
