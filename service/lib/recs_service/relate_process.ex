defmodule RecsService.RelateProcess do
  use GenServer
  require Logger

  def start_link(opts) do
    case Keyword.get(opts, :name, __MODULE__) do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  def os_pid(server), do: GenServer.call(server, :os_pid)

  @impl true
  def init(opts) do
    Process.flag(:trap_exit, true)
    bin = Keyword.fetch!(opts, :bin)
    store = Keyword.fetch!(opts, :store)
    port = Keyword.fetch!(opts, :port)
    File.mkdir_p!(Path.dirname(store))

    unless File.exists?(bin), do: raise(ArgumentError, "relate binary not found: #{bin}")

    os_port =
      Port.open({:spawn_executable, bin}, [
        :binary,
        :exit_status,
        :stderr_to_stdout,
        args: ["serve", "--database", store, "--bolt", Integer.to_string(port), "--auth", "none"]
      ])

    {:os_pid, os_pid} = Port.info(os_port, :os_pid)
    state = %{port: os_port, os_pid: os_pid, tcp: port, output: ""}

    case await_listening(state, 100) do
      {:ok, state} -> {:ok, state}
      {:error, state} -> {:stop, {:relate_serve_did_not_start, state.output}}
    end
  end

  defp await_listening(state, 0), do: {:error, state}

  defp await_listening(state, tries) do
    receive do
      {port, {:data, data}} when port == state.port ->
        await_listening(%{state | output: state.output <> data}, tries)

      {port, {:exit_status, _}} when port == state.port ->
        {:error, state}
    after
      0 ->
        case :gen_tcp.connect(~c"127.0.0.1", state.tcp, [:binary, active: false], 100) do
          {:ok, socket} ->
            :gen_tcp.close(socket)
            {:ok, state}

          {:error, _} ->
            Process.sleep(50)
            await_listening(state, tries - 1)
        end
    end
  end

  @impl true
  def handle_call(:os_pid, _from, state), do: {:reply, state.os_pid, state}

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
  def terminate(_reason, %{os_pid: os_pid}) do
    System.cmd("kill", ["-TERM", Integer.to_string(os_pid)], stderr_to_stdout: true)
    :ok
  end
end
