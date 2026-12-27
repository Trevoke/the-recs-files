defmodule RecsService.Service do
  alias RecsService.{Config, Fetch, Relate, VectorsSupervisor}

  # UC-280 §2, §2f, §2f1, §2g, §3: Start the records service
  def children do
    store = Config.store()
    place = Config.place()
    ip = ip!(place)
    held = hold!(place, ip)
    held = if lean_there?(), do: held, else: fetch_lean!(held, place, ip)

    [
      {RecsService.Copy, store: store, copy: Config.copy()},
      {RecsService.RelateProcess, bin: Config.relate_bin(), bin_as_given: Config.relate_bin_as_given(), store: store},
      {RecsService.Relate, relate: RecsService.RelateProcess},
      RecsService.StoreCheck,
      {RecsService.Writer, conn: RecsService.Relate},
      %{
        id: Bandit,
        start: {__MODULE__, :start_bandit, [place, ip, held, [store: store, model: Config.model()]]},
        type: :supervisor
      }
    ] ++ vectors(Config.model())
  end

  # BR-282 §2: No record change waits for a standing record's vector
  defp vectors(nil), do: []
  defp vectors(model), do: [{VectorsSupervisor, conn: Relate, model: model, again_after: Application.get_env(:recs_service, :vectors_again_after, 5_000)}]

  defp lean_there? do
    Config.lean_set?() or (Fetch.remove_left(Config.lean_folder()) == :ok and File.regular?(Config.lean_bin()))
  end

  # UC-280 §2g, §2g1: Start the records service
  defp fetch_lean!(held, place, ip) do
    :ok = :gen_tcp.close(held)
    :ok = Fetch.fetch!(Config.lean(), Config.lean_folder())
    hold!(place, ip)
  end

  # IO-187 §host: The file that names the service's place
  defp ip!(%{host: host} = place) do
    case :inet.getaddr(String.to_charlist(host), :inet) do
      {:ok, ip} -> ip
      {:error, cause} -> raise ArgumentError, refusal(place, cause)
    end
  end

  # UC-280 §2f, §2f1: Start the records service
  def hold!(place, ip) do
    case :gen_tcp.listen(place.port, ip: ip, reuseaddr: true) do
      {:ok, held} -> held
      {:error, cause} -> raise ArgumentError, refusal(place, cause)
    end
  end

  # UC-280 §2f, §2f1: Start the records service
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

  # UI-154 §8, §9: The reply the service gives when a start fails
  def refusal(%{place: place, named_by: "RECS_PLACE"}, :eaddrinuse), do: place <> " is taken; to name another place, set RECS_PLACE to it"
  def refusal(%{place: place}, :eaddrinuse), do: place <> " is taken; to name another place, write it in docs/records-service.place"

  # UI-154: The reply the service gives when a start fails
  def refusal(%{place: place}, cause), do: "#{place}: #{:inet.format_error(cause)}"
end
