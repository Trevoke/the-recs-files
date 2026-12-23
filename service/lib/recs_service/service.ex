defmodule RecsService.Service do
  alias RecsService.Config

  def children do
    store = Config.store()

    [
      {RecsService.Copy, store: store, copy: Config.copy()},
      {RecsService.RelateProcess, bin: Config.relate_bin(), bin_as_given: Config.relate_bin_as_given(), store: store},
      {RecsService.Relate, relate: RecsService.RelateProcess},
      %{id: :look_again, start: {RecsService.Copy, :look_again, [store, RecsService.Relate]}},
      RecsService.StoreCheck,
      {RecsService.Writer, conn: RecsService.Relate},
      %{
        id: Bandit,
        start: {__MODULE__, :start_bandit, [Config.http_ip(), Config.http_port()]},
        type: :supervisor
      }
    ]
  end

  # UI-137: The reply the service gives when a start fails
  def start_bandit(ip, port) do
    case Bandit.start_link(plug: RecsService.Web, ip: ip, port: port) do
      {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) ->
        {:error, "cannot bind #{address(ip)}:#{port}: #{:inet.format_error(cause)}"}

      other ->
        other
    end
  end

  defp address(ip) when tuple_size(ip) == 8, do: "[#{:inet.ntoa(ip)}]"
  defp address(ip), do: to_string(:inet.ntoa(ip))
end
