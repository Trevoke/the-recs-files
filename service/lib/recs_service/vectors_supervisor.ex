defmodule RecsService.VectorsSupervisor do
  use GenServer
  require Logger

  alias RecsService.Vectors

  # BR-284: No record change waits for a standing record's vector
  # docs/knowledge-base/a-supervisor-gives-up-only-where-more-than-max-restarts-fall-within-max-seconds-so-a-part-whose-starts-each-fail-slowly-is-started-for-ever.org: A supervisor gives up only where more than max_restarts fall within max_seconds, so a part whose starts each fail slowly is started for ever
  def start_link(opts), do: GenServer.start_link(__MODULE__, opts)

  @impl true
  def init(opts) do
    Process.flag(:trap_exit, true)
    {again_after, vectors} = Keyword.pop!(opts, :again_after)
    {:ok, start(%{vectors: Keyword.delete(vectors, :name), again_after: again_after, pid: nil})}
  end

  @impl true
  def handle_info(:start, state), do: {:noreply, start(state)}

  def handle_info({:EXIT, pid, why}, %{pid: pid} = state) do
    Logger.warning("what makes the vectors ended, and is started again: " <> Exception.format_exit(why))
    Process.send_after(self(), :start, state.again_after)
    {:noreply, %{state | pid: nil}}
  end

  defp start(state) do
    {:ok, pid} = Vectors.start_link(state.vectors)
    %{state | pid: pid}
  end
end
