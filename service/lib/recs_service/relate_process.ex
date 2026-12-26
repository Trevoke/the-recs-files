defmodule RecsService.RelateProcess do
  use GenServer, shutdown: 12_000
  require Logger

  alias RecsService.{Relate, Schema}

  def start_link(opts) do
    case Keyword.get(opts, :name, __MODULE__) do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  def os_pid(server), do: GenServer.call(server, :os_pid)

  def address(server), do: GenServer.call(server, :address)

  def with_store(store, fun) do
    result =
      while_held(store, fn conn ->
        :ok = Schema.ensure(conn)
        fun.(conn)
      end)

    case result do
      {:error, {:relate_serve_did_not_start, output}} -> {:error, not_started(store, output)}
      {:error, other} -> {:error, "relate serve did not start: #{inspect(other)}"}
      ok -> ok
    end
  end

  def while_held(store, fun, opts \\ []) do
    trapping = Process.flag(:trap_exit, true)

    try do
      case start_link([bin: RecsService.Config.relate_bin(), bin_as_given: RecsService.Config.relate_bin_as_given(), store: store, name: nil] ++ opts) do
        {:ok, relate} -> {:ok, with_connection(relate, fun)}
        {:error, _} = refused -> refused
      end
    after
      Process.flag(:trap_exit, trapping)
    end
  end

  defp with_connection(relate, fun) do
    try do
      %{start: {m, f, a}} = Relate.child_spec(relate: relate, name: nil)
      {:ok, conn} = apply(m, f, a)

      try do
        fun.(conn)
      after
        GenServer.stop(conn)
      end
    after
      stop(relate)
    end
  end

  defp stop(relate) do
    GenServer.stop(relate)
  catch
    :exit, _ -> :ok
  end

  def make_folder!(folder) do
    with {:error, cause} <- File.mkdir_p(folder), do: refuse!(folder, cause)
    :ok
  end

  def check_bin!(bin, named) do
    unless File.exists?(bin), do: raise(ArgumentError, "relate binary not found: #{named}")
    unless runnable?(bin), do: raise(ArgumentError, "relate binary cannot be run: #{named}")
    :ok
  end

  # UI-143: The reply the service gives when a start fails
  def refuse!(path, cause), do: raise(ArgumentError, refusal(path, cause))

  def refusal(path, cause), do: path <> ": " <> to_string(:file.format_error(cause))

  defp not_started(store, output) do
    if output =~ ~r/storage locked/i,
      do: "#{store}: storage locked; a running service holds it, stop it first",
      else: "relate serve did not start: #{output}"
  end

  # BR-256: However the service ends, nothing it started still holds its records store
  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
  @killed_as_input_closes """
  trap '' HUP INT TERM
  exec 3<&0 2>/dev/null
  { { while read -r _; do :; done; kill -KILL 0; } <&3 & } | "$@" 2>&1 3<&-
  """

  # docs/knowledge-base/system-cmd-raises-for-a-program-that-is-missing-or-not-executable-and-gives-only-an-exit-status-for-one-the-system-cannot-run.org: System.cmd raises for a program that is missing or not executable, and gives only an exit status for one the system cannot run
  def runs?(bin), do: not match?({"", status} when status != 0, run(bin, ["--version"]))

  # BR-267: The service has Relate report no usage metrics
  # docs/knowledge-base/relate-1-2-0-records-a-usage-event-for-each-serve-clone-statement-and-version-unless-relate-telemetry-is-0-which-beats-the-users-own-setting.org: relate 1.2.0 records a usage event for each serve, clone, statement and --version unless RELATE_TELEMETRY is 0, which beats the user's own setting
  @no_usage_metrics {"RELATE_TELEMETRY", "0"}

  def run(bin, args), do: System.cmd(bin, args, stderr_to_stdout: true, env: [@no_usage_metrics])

  @impl true
  def init(opts) do
    Process.flag(:trap_exit, true)
    bin = Keyword.fetch!(opts, :bin)
    store = Keyword.fetch!(opts, :store)
    named = Keyword.get(opts, :bin_as_given, bin)
    make_folder!(Path.dirname(RecsService.Copy.folder_of(store)))
    check_bin!(bin, named)

    # ADR-206 §Decision: Run relate serve as the one writer of the records store
    # docs/knowledge-base/relate-serve-listens-on-127-0-0-1-alone-where-no-host-is-given-and-on-bolt-0-takes-a-free-port-and-prints-it.org: relate serve listens on 127.0.0.1 alone where no --host is given, and on --bolt 0 takes a free port and prints it
    # docs/knowledge-base/relate-serve-with-mcp-stdio-beside-bolt-ends-as-its-standard-input-closes-and-sigterm-then-ends-it-with-no-shutdown.org: relate serve with --mcp stdio beside --bolt ends as its standard input closes, and SIGTERM then ends it with no shutdown
    args = ["serve", "--database", RecsService.Copy.folder_of(store), "--bolt", "0", "--mcp", "stdio", "--auth", "none"]

    ends_by_kill = Keyword.get(opts, :ends_by_kill, false)
    if ends_by_kill and not runs?(bin), do: raise(ArgumentError, "relate binary cannot be run: #{named}")

    {program, program_args, env} =
      if ends_by_kill,
        do: {"/bin/sh", ["-c", @killed_as_input_closes, "sh", bin | args], [{"LC_ALL", "C"}]},
        else: {bin, args, []}

    # BR-267 §1: The service has Relate report no usage metrics
    env = for {name, value} <- [@no_usage_metrics | env], do: {String.to_charlist(name), String.to_charlist(value)}

    os_port =
      try do
        Port.open({:spawn_executable, program}, [:binary, :exit_status, :stderr_to_stdout, args: program_args, env: env])
      rescue
        ErlangError -> raise ArgumentError, "relate binary cannot be run: #{named}"
      end

    os_pid = with {:os_pid, os_pid} <- Port.info(os_port, :os_pid), do: os_pid
    state = %{port: os_port, os_pid: os_pid, group?: ends_by_kill, output: "", exit_status: nil, address: nil}

    case await_listening(state, Keyword.get(opts, :tries, 100)) do
      {:ok, state} ->
        {:ok, state}

      {:error, %{output: "", exit_status: status}} when status != nil ->
        raise ArgumentError, "relate binary cannot be run: #{named}"

      {:error, state} ->
        stop_os_process(state)
        {:stop, {:relate_serve_did_not_start, name_store(state.output, store)}}
    end
  end

  # UI-143: The reply the service gives when a start fails
  # docs/knowledge-base/relate-names-the-store-by-its-real-path-in-storage-locked-and-names-no-path-in-an-io-error.org: Relate names the store by its real path in storage locked, and names no path in an io error
  defp name_store(output, store) do
    Regex.replace(~r/^Error: Failed to open Relate: [^\n]*/m, output, fn line ->
      prefix = "Error: Failed to open Relate: "
      prefix <> named(store, String.replace_prefix(line, prefix, ""))
    end, global: false)
  end

  # UI-143: The reply the service gives when a start fails
  def named(store, cause), do: if(cause =~ ~r{(^| )/}, do: cause, else: store <> ": " <> cause)

  # UI-143: The reply the service gives when a start fails
  # docs/knowledge-base/relate-writes-its-usage-metrics-notice-on-standard-error-before-a-refusal-the-first-time-a-user-asks-it-a-statement-and-not-for-serve-clone-or-version.org: relate writes its usage-metrics notice on standard error before a refusal, the first time a user asks it a statement, and not for serve, clone or --version
  def cause(output) do
    failed = "Failed to open Relate: "

    lines =
      for line <- String.split(output, "\n"),
          error? <- [String.starts_with?(line, "Error: ")],
          line <- [String.replace_prefix(line, "Error: ", "")],
          opened? <- [String.starts_with?(line, failed)],
          line <- [String.replace_prefix(line, failed, "")],
          String.trim(line) != "",
          do: {opened?, error?, line}

    case Enum.find(lines, &elem(&1, 0)) || Enum.find(lines, &elem(&1, 1)) || List.first(lines) do
      {_, _, line} -> line
      nil -> nil
    end
  end

  defp runnable?(bin) do
    match?({:ok, %File.Stat{type: :regular, mode: mode}} when Bitwise.band(mode, 0o111) != 0, File.stat(bin))
  end

  defp await_listening(state, 0), do: {:error, state}

  defp await_listening(state, tries) do
    receive do
      {port, {:data, data}} when port == state.port ->
        await_listening(%{state | output: state.output <> data}, tries)

      {port, {:exit_status, status}} when port == state.port ->
        {:error, %{state | port: nil, exit_status: status}}
    after
      0 ->
        # docs/knowledge-base/relate-serve-opens-its-bolt-port-before-its-store-and-releases-the-store-lock-only-when-its-os-process-exits.org: A connection to the Bolt port is no sign that the store is open
        case Regex.run(~r{serve: Bolt listening on (bolt://127\.0\.0\.1:\d+) }, state.output) do
          [_, address] ->
            {:ok, %{state | address: address}}

          nil ->
            Process.sleep(50)
            await_listening(state, tries - 1)
        end
    end
  end

  @impl true
  def handle_call(:os_pid, _from, state), do: {:reply, state.os_pid, state}
  def handle_call(:address, _from, state), do: {:reply, state.address, state}

  @impl true
  def handle_info({port, {:data, data}}, %{port: port} = state) do
    Logger.debug("relate serve: " <> data)
    {:noreply, state}
  end

  def handle_info({port, {:exit_status, status}}, %{port: port} = state) do
    {:stop, {:relate_serve_exited, status, state.output}, %{state | port: nil}}
  end

  def handle_info(_, state), do: {:noreply, state}

  @impl true
  def terminate(_reason, state) do
    stop_os_process(state)
    :ok
  end

  # BR-256: However the service ends, nothing it started still holds its records store
  defp stop_os_process(%{port: nil}), do: :ok

  defp stop_os_process(%{port: port} = state) do
    # docs/knowledge-base/relate-serve-with-mcp-stdio-beside-bolt-ends-as-its-standard-input-closes-and-sigterm-then-ends-it-with-no-shutdown.org: relate serve with --mcp stdio beside --bolt ends as its standard input closes, and SIGTERM then ends it with no shutdown
    if Port.info(port), do: Port.close(port)

    # docs/knowledge-base/relate-serve-opens-its-bolt-port-before-its-store-and-releases-the-store-lock-only-when-its-os-process-exits.org: relate serve opens its Bolt port before its store and releases the store lock only when its OS process exits
    unless gone?(state, 500) do
      signal("KILL", state)
      gone?(state, 500)
    end

    :ok
  end

  # ADR-170 §Context: Write the records service in Elixir
  defp signal(name, %{os_pid: os_pid, group?: group?}),
    do: System.cmd("/bin/sh", ["-c", ~s(kill "$@"), "sh" | kill_args(name, os_pid, group?)], stderr_to_stdout: true)

  # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
  def kill_args(name, os_pid, group?) when is_integer(os_pid) and os_pid > 1,
    do: ["-s", name, "--", if(group?, do: "-#{os_pid}", else: "#{os_pid}")]

  defp gone?(state, tries) do
    case signal("0", state) do
      {_, 1} ->
        true

      _ when tries > 0 ->
        Process.sleep(10)
        gone?(state, tries - 1)

      _ ->
        false
    end
  end
end
