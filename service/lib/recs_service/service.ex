defmodule RecsService.Service do
  alias RecsService.{Attachments, Config, Fetch, Model, Relate, VectorsSupervisor}

  # UC-313 §2, §2f, §2f1, §2g, §2h, §3: Start the records service
  def children do
    store = Config.store()
    place = Config.place()
    ip = ip!(place)
    held = hold!(place, ip)
    model = Config.model()
    :ok = enough_memory!(model)
    held = fetch!(lacked(model), held, place, ip)
    model = loaded(model)

    [
      {RecsService.Copy, store: store, copy: Config.copy()},
      {RecsService.RelateProcess, bin: Config.relate_bin(), bin_as_given: Config.relate_bin_as_given(), store: store},
      {RecsService.Relate, relate: RecsService.RelateProcess},
      # BR-325 §2: No record change waits for a standing record's vector
      {RecsService.CypherReads, name: RecsService.CypherReads},
      RecsService.StoreCheck,
      {RecsService.Writer, conn: RecsService.Relate, attachments: Attachments.folder(store)},
      %{
        id: Bandit,
        start: {__MODULE__, :start_bandit, [place, ip, held, [store: store, model: model, cypher: [turns: RecsService.CypherReads]]]},
        type: :supervisor
      }
    ] ++ vectors(model)
  end

  # BR-325 §2: No record change waits for a standing record's vector
  defp vectors(nil), do: []
  defp vectors(model), do: [{VectorsSupervisor, conn: Relate, model: model, again_after: Application.get_env(:recs_service, :vectors_again_after, 5_000)}]

  # UC-313 §2h, §2h1: Start the records service
  # UI-158 §16: The reply the service gives when a start fails
  defp enough_memory!(%{memory: needed, name: name}) do
    free = Config.free_memory()

    if free && free < needed do
      raise ArgumentError, "#{name} needs #{div(needed, 1_000_000)} MB of memory, and #{div(free, 1_000_000)} MB is free; to start it, end other programs"
    end

    :ok
  end

  defp enough_memory!(_), do: :ok

  defp lacked(model) do
    pinned = if(Config.lean_set?(), do: [], else: [Config.lean()]) ++ if(match?(%{files: _}, model), do: [model], else: [])
    if pinned != [], do: :ok = Fetch.remove_left(Config.folder(hd(pinned)))
    Enum.reject(pinned, &File.regular?(Path.join(Config.folder(&1), &1.holds)))
  end

  # UC-313 §2g, §2g1: Start the records service
  defp fetch!([], held, _place, _ip), do: held

  defp fetch!(lacked, held, place, ip) do
    :ok = :gen_tcp.close(held)
    for pinned <- lacked, do: :ok = Fetch.fetch!(pinned, Config.folder(pinned))
    hold!(place, ip)
  end

  # UC-313 §3: Start the records service
  # UI-186 §3: The reply the service gives as it starts
  # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
  defp loaded(%{files: _, name: name} = model) do
    IO.binwrite(:stderr, "the service is loading #{name} before it starts\n")
    Model.load!(model, Config.folder(model))
  end

  defp loaded(model), do: model

  # UC-313 §4: Start the records service
  # UI-186: The reply the service gives as it starts
  def say_where_it_answers(service) do
    {:ok, %{start: {_, :start_bandit, [%{place: place} | _]}}} = :supervisor.get_childspec(service, Bandit)
    IO.binwrite(:stderr, "the service answers at #{place}\n")
  end

  # IO-187 §host: The file that names the service's place
  defp ip!(%{host: host} = place) do
    case :inet.getaddr(String.to_charlist(host), :inet) do
      {:ok, ip} -> ip
      {:error, cause} -> raise ArgumentError, refusal(place, cause)
    end
  end

  # UC-313 §2f, §2f1: Start the records service
  def hold!(place, ip) do
    case :gen_tcp.listen(place.port, ip: ip, reuseaddr: true) do
      {:ok, held} -> held
      {:error, cause} -> raise ArgumentError, refusal(place, cause)
    end
  end

  # UC-313 §2f, §2f1: Start the records service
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
    # BR-281: A search finds by its words each record that holds any of them
    # docs/knowledge-base/relate-1-2-0-refuses-a-full-text-query-of-more-than-1024-clauses-and-bandit-a-request-line-longer-than-10000-bytes-unless-told-a-longer-one.org: Relate 1.2.0 refuses a full-text query of more than 1,024 clauses, and Bandit a request line longer than 10,000 bytes unless told a longer one
    lines = [max_request_line_length: 4_000_000]

    case Bandit.start_link(plug: {RecsService.Web, web}, ip: ip, port: place.port, startup_log: false, thousand_island_options: options, http_1_options: lines) do
      {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) -> {:error, cause}
      other -> other
    end
  end

  # UI-158 §8, §9: The reply the service gives when a start fails
  def refusal(%{place: place, named_by: "RECS_PLACE"}, :eaddrinuse), do: place <> " is taken; to name another place, set RECS_PLACE to it"
  def refusal(%{place: place}, :eaddrinuse), do: place <> " is taken; to name another place, write it in docs/records-service.place"

  # UI-158: The reply the service gives when a start fails
  def refusal(%{place: place}, cause), do: "#{place}: #{:inet.format_error(cause)}"
end
