defmodule RecsService.Start do
  @behaviour :gen_event

  @quiet_until_started :recs_service_start
  @stopped_first "it was stopped first"

  # ADR-230 §Decision, §Consequences: Build each binary with mix release, started by a program of our own
  def binary do
    :ok = :gen_event.add_handler(:erl_signal_server, __MODULE__, [])
    # docs/knowledge-base/plug-1-21-0-makes-a-folder-for-uploads-as-its-application-starts-and-never-removes-it.org: Plug 1.21.0 makes a folder for uploads as its application starts, and never removes it
    Application.put_env(:recs_service, :had_tmp, File.exists?("tmp"))
    {:ok, _} = Application.ensure_all_started(:recs_service)
  end

  @impl :gen_event
  def init(_), do: {:ok, []}

  # UC-313 §1a, §1a1: Start the records service
  # UI-158 §4: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  @impl :gen_event
  def handle_event(:sigterm, _), do: end_start(@stopped_first)
  def handle_event(_, state), do: {:ok, state}

  @impl :gen_event
  def handle_call(_, state), do: {:ok, :ok, state}

  # UC-313 §1a, §1a1, §4a, §4a1: Start the records service
  # UI-158: The reply the service gives when a start fails
  # IO-212 §1: Exit status and stream of a start that fails
  # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
  # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
  def start_link(children, opts) do
    {:ok, stopped} = System.trap_signal(:sigterm, fn -> end_start(@stopped_first) end)
    :gen_event.delete_handler(:erl_signal_server, __MODULE__, [])
    :logger.add_primary_filter(@quiet_until_started, {&quiet/2, self()})

    result =
      try do
        Supervisor.start_link(children.(), opts)
      rescue
        error -> {:error, {error, __STACKTRACE__}}
      end

    :logger.remove_primary_filter(@quiet_until_started)

    case result do
      {:ok, _} = started ->
        :ok = System.untrap_signal(:sigterm, stopped)
        log_held_back()
        started

      {:error, reason} ->
        fail(reason)
    end
  end

  defp quiet(%{level: level}, _) when level in [:emergency, :alert, :critical, :error, :warning, :notice], do: :stop

  defp quiet(%{msg: {:string, _}} = event, start) do
    send(start, {@quiet_until_started, event})
    :stop
  end

  defp quiet(_, _), do: :ignore

  defp log_held_back do
    receive do
      {@quiet_until_started, %{level: level, msg: {:string, said}, meta: meta}} ->
        :logger.log(level, said, meta)
        log_held_back()
    after
      0 -> :ok
    end
  end

  # docs/knowledge-base/plug-1-21-0-makes-a-folder-for-uploads-as-its-application-starts-and-never-removes-it.org: Plug 1.21.0 makes a folder for uploads as its application starts, and never removes it
  def remove_plugs_folder do
    for dir <- :persistent_term.get(Plug.Upload, []) do
      File.rmdir(dir)
      under_tmp = Path.join(File.cwd!(), "tmp")
      if Path.dirname(dir) == under_tmp and not Application.get_env(:recs_service, :had_tmp, true), do: File.rmdir(under_tmp)
    end
  end

  # UI-158: The reply the service gives when a start fails
  # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
  defp fail(reason) do
    {:ok, _} = System.trap_signal(:sigterm, fn -> Process.sleep(:infinity) end)
    end_start(reason(reason))
  end

  # BR-263: A running service that cannot come back ends, and says why
  # docs/knowledge-base/an-application-runs-its-stop-callback-whether-its-supervisor-gave-up-or-was-told-to-stop-and-only-the-supervisors-own-reports-which-a-primary-filter-sees-tell-which-and-why.org: An application runs its stop callback whether its supervisor gave up or was told to stop, and only the supervisor's own reports, which a primary filter sees, tell which and why
  def note_failures(service) do
    failures = :ets.new(:failures, [:public])
    :ok = :logger.add_primary_filter(:recs_service_failures, {&note_failure/2, {service, failures}})
    failures
  end

  defp note_failure(%{msg: {:report, %{label: {:supervisor, kind}, report: report}}}, {service, failures}) when self() == service do
    case kind do
      :shutdown -> :ets.insert(failures, {:given_up, true})
      kind when kind in [:child_terminated, :start_error] -> :ets.insert(failures, {:last, report[:reason]})
      _ -> :ok
    end

    :ignore
  end

  defp note_failure(_, _), do: :ignore

  # UI-145: The reply a running service gives when it cannot come back
  # IO-189 §1: Exit status and stream of a running service that cannot come back
  def end_if_given_up(failures) do
    if :ets.member(failures, :given_up), do: say_and_halt("the service ended: ", why_it_ended(:ets.lookup_element(failures, :last, 2)))
  end

  # UI-145 §1: The reply a running service gives when it cannot come back
  defp why_it_ended({:refused, %{place: place}, :eaddrinuse}), do: place <> " is taken"
  defp why_it_ended(reason), do: reason(reason)

  defp end_start(why), do: say_and_halt("the service did not start: ", why)

  # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1, and a raw file on /dev/stderr can write into another file
  defp say_and_halt(what, why) do
    remove_plugs_folder()
    :io.setopts(:standard_error, encoding: :latin1)
    IO.binwrite(:stderr, [what, why, "\n"])
    System.halt(1)
  end

  # UI-158: The reply the service gives when a start fails
  def reason({:shutdown, {:failed_to_start_child, _child, reason}}), do: reason(reason)
  def reason({:refused, place, cause}), do: RecsService.Service.refusal(place, cause)
  def reason({:relate_serve_exited, status, _output}), do: "relate serve ended with exit status #{status}"
  def reason({:relate_serve_did_not_start, output}), do: relate_reason(output)

  def reason({exception, stack}) when is_exception(exception) and is_list(stack), do: reason(exception)
  def reason({error, [{_, _, _, _} | _] = stack}), do: reason(Exception.normalize(:error, error, stack))
  def reason(exception) when is_exception(exception), do: first_line(Exception.message(exception)) || inspected(exception)
  def reason(text) when is_binary(text), do: first_line(text) || inspected(text)
  def reason({statement, message}) when is_binary(statement) and is_binary(message), do: reason(message)
  def reason(other), do: inspected(other)

  defp relate_reason(output), do: RecsService.RelateProcess.cause(output) || "relate serve did not answer"

  # UI-158: The reply the service gives when a start fails
  # UI-145: The reply a running service gives when it cannot come back
  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
  defp first_line("connection not available and request was dropped from queue" <> _), do: "relate serve did not answer"
  defp first_line(text), do: text |> String.split("\n") |> Enum.find(&(String.trim(&1) != ""))

  defp inspected(term), do: term |> inspect(width: :infinity) |> String.replace(~r/\s*\n\s*/, " ")
end
