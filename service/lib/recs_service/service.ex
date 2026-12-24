defmodule RecsService.Service do
  alias RecsService.Config

  # UC-239 §2, §3: Start the records service
  def children do
    store = Config.store()
    place = Config.place()
    ip = ip!(place)

    [
      {RecsService.Copy, store: store, copy: Config.copy()},
      {RecsService.RelateProcess, bin: Config.relate_bin(), bin_as_given: Config.relate_bin_as_given(), store: store},
      {RecsService.Relate, relate: RecsService.RelateProcess},
      %{id: :look_again, start: {RecsService.Copy, :look_again, [store, RecsService.Relate]}},
      RecsService.StoreCheck,
      {RecsService.Writer, conn: RecsService.Relate},
      %{
        id: Bandit,
        start: {__MODULE__, :start_bandit, [ip, place.port]},
        type: :supervisor
      }
    ]
  end

  # IO-187 §host: The file that names the service's place
  # UI-143: The reply the service gives when a start fails
  defp ip!(%{place: place, host: host}) do
    case :inet.getaddr(String.to_charlist(host), :inet) do
      {:ok, ip} -> ip
      {:error, cause} -> raise ArgumentError, "#{place}: #{:inet.format_error(cause)}"
    end
  end

  # UI-137: The reply the service gives when a start fails
  def start_bandit(ip, port) do
    case Bandit.start_link(plug: RecsService.Web, ip: ip, port: port) do
      {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) ->
        {:error, "cannot bind #{:inet.ntoa(ip)}:#{port}: #{:inet.format_error(cause)}"}

      other ->
        other
    end
  end
end
