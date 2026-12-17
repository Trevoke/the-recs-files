defmodule RecsService.Web do
  import Plug.Conn

  alias RecsService.{Reads, Writer}

  @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"])

  def init(opts) do
    %{
      writer: Keyword.get(opts, :writer, RecsService.Writer),
      relate: Keyword.get(opts, :relate, RecsService.Relate)
    }
  end

  def call(conn, opts) do
    conn = conn |> searched() |> Plug.Parsers.call(@parsers) |> fetch_query_params()
    route(conn, conn.method, Enum.map(conn.path_info, &decoded/1), opts)
  rescue
    error in Plug.Parsers.ParseError -> reply(conn, 400, %{"error" => Exception.message(error)})
  end

  defp searched(%{path_info: ["search"]} = conn),
    do: %{conn | query_string: conn.query_string |> String.split("&") |> Enum.map_join("&", &held_words/1)}

  defp searched(conn), do: conn

  # BR-248: A search finds each record holding any one of its words, whole
  # docs/knowledge-base/plug-refuses-a-query-string-holding-a-byte-that-is-not-utf-8-in-any-of-its-parameters-before-a-route-reads-one.org: Plug refuses a query string holding a byte that is not UTF-8 in any of its parameters, before a route reads one
  defp held_words("q=" <> given) do
    words = URI.decode_www_form(given)

    if String.valid?(words) do
      "q=" <> given
    else
      "q=" <> (words |> String.split() |> Enum.map_join(" ", &if(String.valid?(&1), do: &1, else: "\uFFFD")) |> URI.encode_www_form())
    end
  end

  defp held_words(parameter), do: parameter

  # UI-119: The reply that shows a record
  # UI-128: The reply that lists a record's edges
  # UI-129: The reply that lists the records with an edge to a record
  # UI-117: The reply that lists the records a record supersedes and its successors
  defp decoded(segment) do
    with false <- segment =~ ~r/%(?![0-9A-Fa-f]{2})/,
         decoded = URI.decode(segment),
         true <- String.valid?(decoded) do
      decoded
    else
      _ -> segment
    end
  end

  defp route(conn, "POST", ["changes"], o) do
    case conn.body_params do
      # ADR-185 §Consequences: Send each record change as its smallest unique representation
      # IO-159: The service's answer to a proposal
      # ADR-151 §Decision: Pass each version as a string, to the nanosecond
      %{"op" => _} = body ->
        op = Map.delete(body, "dry_run")

        case Writer.apply_change(o.writer, op, dry_run: body["dry_run"] == true) do
          {:ok, done} -> reply(conn, 200, done)
          {:refused, refusals} -> reply(conn, 409, %{"refused" => refusals})
          {:malformed, problems} -> reply(conn, 400, %{"malformed" => problems})
          {:error, error} -> reply(conn, 503, %{"error" => inspect(error)})
        end

      _ ->
        reply(conn, 400, %{
          "malformed" => [%{at: "body", problem: "a record change is an object with op"}]
        })
    end
  end

  defp route(conn, "GET", ["records", id], o) do
    {id, former} = Reads.resolve(o.relate, id)

    case Reads.show(o.relate, id, read_opts(conn)) do
      {:ok, shown} when is_nil(former) -> reply(conn, 200, shown)
      {:ok, shown} -> reply(conn, 200, Map.put(shown, :renumbered_from, former))
      :not_found -> reply(conn, 404, %{"error" => "no record #{id}"})
    end
  end

  defp route(conn, "GET", ["records", id, "context"], o) do
    {id, _} = Reads.resolve(o.relate, id)

    case Reads.context(o.relate, id, read_opts(conn)) do
      {:ok, ctx} -> reply(conn, 200, ctx)
      :not_found -> reply(conn, 404, %{"error" => "no record #{id}"})
    end
  end

  defp route(conn, "GET", ["records", id, read], o)
       when read in ~w(cites cited-by uses lineage) do
    opts = read_opts(conn)
    {id, _} = Reads.resolve(o.relate, id)

    answer =
      case read do
        "cites" -> Reads.cites(o.relate, id, opts)
        "cited-by" -> Reads.cited_by(o.relate, id, opts)
        "uses" -> Reads.uses(o.relate, id, opts)
        "lineage" -> Reads.lineage(o.relate, id, opts)
      end

    reply(conn, 200, answer)
  end

  defp route(conn, "GET", ["search"], o) do
    case conn.query_params["q"] do
      q when is_binary(q) and q != "" ->
        limit = String.to_integer(conn.query_params["limit"] || "20")
        reply(conn, 200, Reads.search(o.relate, q, [limit: limit] ++ read_opts(conn)))

      _ ->
        reply(conn, 400, %{"error" => "search needs q"})
    end
  end

  @now_only %{"error" => "proposals are read only as they are now"}

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  defp route(conn, "GET", ["proposals"], o) do
    if conn.query_params["as_of"],
      do: reply(conn, 400, @now_only),
      else: reply(conn, 200, Reads.proposals(o.relate))
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  defp route(conn, "GET", ["proposals", id], o) do
    if conn.query_params["as_of"] do
      reply(conn, 400, @now_only)
    else
      case Reads.proposal(o.relate, id, text: conn.query_params["text"] in ~w(1 true)) do
        {:ok, p} -> reply(conn, 200, p)
        :not_found -> reply(conn, 404, %{"error" => "no proposal #{id}"})
      end
    end
  end

  defp route(conn, "GET", ["projections", kind], o) do
    proposed = conn.query_params["proposed"] in ~w(1 true)

    cond do
      kind not in RecsService.Change.kinds() ->
        reply(conn, 404, %{"error" => "no projection of kind #{kind}"})

      proposed and conn.query_params["as_of"] ->
        reply(conn, 400, @now_only)

      true ->
        reply(conn, 200, Reads.projection(o.relate, kind, [proposed: proposed] ++ read_opts(conn)))
    end
  end

  # UC-219 §3: Bring the reification up to the standing records
  defp route(conn, "GET", ["since"], o) do
    case conn.query_params["since"] do
      since when is_binary(since) and since != "" ->
        as_of = if conn.query_params["as_of"] != "", do: conn.query_params["as_of"]

        case Reads.since(o.relate, since, as_of: as_of) do
          {:ok, answer} -> reply(conn, 200, answer)
          {:earlier, answer} -> reply(conn, 422, answer)
        end

      _ ->
        reply(conn, 400, %{"error" => "since needs a version"})
    end
  end

  defp route(conn, "GET", ["checks", "citations"], o),
    do: reply(conn, 200, Reads.check_citations(o.relate, read_opts(conn)))

  defp route(conn, "POST", ["read"], o) do
    case conn.body_params do
      %{"cypher" => cypher} when is_binary(cypher) ->
        case Reads.read(o.relate, cypher, Map.get(conn.body_params, "params", %{})) do
          {:ok, rows} -> reply(conn, 200, %{"rows" => rows})
          {:error, message} -> reply(conn, 400, %{"error" => message})
        end

      _ ->
        reply(conn, 400, %{"error" => "a read is an object with cypher"})
    end
  end

  defp route(conn, _, _, _), do: reply(conn, 404, %{"error" => "nothing at #{conn.request_path}"})

  defp read_opts(conn) do
    [as_of: conn.query_params["as_of"], all: conn.query_params["all"] in ~w(1 true)]
  end

  defp reply(conn, status, body) do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(status, JSON.encode!(plain(body)))
  end

  def plain(%Boltx.Types.DateTimeWithTZOffset{} = t),
    do: Boltx.Types.DateTimeWithTZOffset.format_param(t) |> elem(1)

  def plain(%Boltx.Types.Node{} = n),
    do: %{"labels" => n.labels, "properties" => plain(n.properties)}

  def plain(%Boltx.Types.Relationship{} = r),
    do: %{"type" => r.type, "properties" => plain(r.properties)}

  def plain(%DateTime{} = t), do: DateTime.to_iso8601(t)
  def plain(%NaiveDateTime{} = t), do: NaiveDateTime.to_iso8601(t)
  def plain(%{__struct__: _} = s), do: s |> Map.from_struct() |> plain()
  def plain(map) when is_map(map), do: Map.new(map, fn {k, v} -> {to_string(k), plain(v)} end)
  def plain(list) when is_list(list), do: Enum.map(list, &plain/1)
  def plain(other), do: other
end
