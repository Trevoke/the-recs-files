defmodule RecsService.Service do
  alias RecsService.Config

  # UC-251 §2, §2f, §2f1, §3: Start the records service
  def children do
    store = Config.store()
    place = Config.place()
    ip = ip!(place)
    held = hold!(place, ip)

    [
      {RecsService.Copy, store: store, copy: Config.copy()},
      {RecsService.RelateProcess, bin: Config.relate_bin(), bin_as_given: Config.relate_bin_as_given(), store: store},
      {RecsService.Relate, relate: RecsService.RelateProcess},
      %{id: :look_again, start: {RecsService.Copy, :look_again, [store, RecsService.Relate]}},
      RecsService.StoreCheck,
      {RecsService.Writer, conn: RecsService.Relate},
      %{
        id: Bandit,
        start: {__MODULE__, :start_bandit, [place, ip, held, [store: store]]},
        type: :supervisor
      }
    ]
  end

  # IO-187 §host: The file that names the service's place
  defp ip!(%{host: host} = place) do
    case :inet.getaddr(String.to_charlist(host), :inet) do
      {:ok, ip} -> ip
      {:error, cause} -> raise ArgumentError, refusal(place, cause)
    end
  end

  # UC-251 §2f, §2f1: Start the records service
  def hold!(place, ip) do
    case :gen_tcp.listen(place.port, ip: ip, reuseaddr: true) do
      {:ok, held} -> held
      {:error, cause} -> raise ArgumentError, refusal(place, cause)
    end
  end

  # UC-251 §2f, §2f1: Start the records service
  # docs/knowledge-base/on-linux-a-listener-given-so-reuseport-after-its-bind-lets-another-that-has-it-listen-beside-it-and-keeps-out-one-that-has-not.org: On Linux a listener given SO_REUSEPORT after its bind lets another that has it listen beside it, and keeps out one that has not
  def start_bandit(place, ip, held, web \\ []) do
    beside = with :ok <- :inet.setopts(held, reuseport: true), do: bandit(place, ip, web, reuseport: true)
    :ok = :gen_tcp.close(held)

    with {:error, refused} when is_atom(refused) <- beside,
         {:error, cause} when is_atom(cause) <- bandit(place, ip, web, []) do
      {:error, {:refused, place, cause}}
    end
  end

  defp bandit(place, ip, web, transport_options) do
    options = [transport_options: transport_options]

    case Bandit.start_link(plug: {RecsService.Web, web}, ip: ip, port: place.port, thousand_island_options: options) do
      {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) -> {:error, cause}
      other -> other
    end
  end

  # UI-143 §8, §9: The reply the service gives when a start fails
  def refusal(%{place: place, named_by: "RECS_PLACE"}, :eaddrinuse), do: place <> " is taken; to name another place, set RECS_PLACE to it"
  def refusal(%{place: place}, :eaddrinuse), do: place <> " is taken; to name another place, write it in docs/records-service.place"

  # UI-143: The reply the service gives when a start fails
  def refusal(%{place: place}, cause), do: "#{place}: #{:inet.format_error(cause)}"
end
