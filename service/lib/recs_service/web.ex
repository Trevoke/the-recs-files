defmodule RecsService.Web do
  import Plug.Conn

  alias RecsService.{Attachments, CheckCopy, CypherReads, DataDescriptions, Reads, Vectors, Writer}

  @largest 100_000_000
  # docs/knowledge-base/plug-1-21-0-refuses-as-too-large-a-json-body-that-takes-over-32-mb-to-read-whatever-length-it-is-given-unless-max-parse-heap-size-is-infinity.org: Plug 1.21.0 refuses as too large a JSON body that takes over 32 MB to read, whatever length it is given, unless max_parse_heap_size is infinity
  @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"], length: @largest, max_parse_heap_size: :infinity)

  def init(opts) do
    %{
      writer: Keyword.get(opts, :writer, RecsService.Writer),
      relate: Keyword.get(opts, :relate, RecsService.Relate),
      cypher: Keyword.get(opts, :cypher, []),
      store: Keyword.get(opts, :store),
      model: Keyword.get(opts, :model),
      lean: Keyword.get(opts, :lean, [])
    }
  end

  def call(conn, opts) do
    conn = conn |> Plug.Parsers.call(@parsers) |> fetch_query_params() |> versions_in_utc(opts)
    route(conn, conn.method, Enum.map(conn.path_info, &decoded/1), opts)
  rescue
    # IO-197 §error: The service's answer to a record change
    Plug.Parsers.RequestTooLargeError -> reply(conn, 503, %{"error" => "the change is larger than #{div(@largest, 1_000_000)} MB: send its attachments in more than one proposal"})
    error in Plug.Parsers.ParseError -> reply(conn, 400, %{"error" => Exception.message(error)})
    error -> failed(conn, :error, error, Plug.Exception.status(error), Exception.message(error), __STACKTRACE__)
  catch
    :exit, why -> failed(conn, :exit, why, 500, Exception.format_exit(why), __STACKTRACE__)
  end

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  defp failed(conn, kind, reason, status, why, stack) do
    reply(conn, status, %{"error" => why})
    :erlang.raise(kind, reason, stack)
  end

  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  defp versions_in_utc(conn, o) do
    given = for {name, version} when name in ~w(as_of since) and is_binary(version) <- conn.query_params, into: %{}, do: {name, Reads.in_utc(o.relate, version)}

    %{conn | query_params: Map.merge(conn.query_params, given)}
  end

  # UI-185: The reply that shows a record
  # UI-177: The reply that lists a record's edges
  # UI-148: The reply that lists the records with an edge to a record
  # UI-117: The reply that lists the records a record supersedes and its successors
  defp decoded(segment) do
    decoded = URI.decode(segment)
    if String.valid?(decoded), do: decoded, else: segment
  end

  defp route(conn, "POST", ["changes"], o) do
    case conn.body_params do
      # ADR-185 §Consequences: Send each record change as its smallest unique representation
      # IO-197: The service's answer to a record change
      # ADR-151 §Decision: Pass each version as a string, to the nanosecond
      %{"op" => _} = body ->
        op = Map.delete(body, "dry_run")

        case Writer.apply_change(o.writer, op, dry_run: body["dry_run"] == true) do
          {:ok, done} -> reply(conn, 200, done)
          {:refused, refusals} -> reply(conn, 409, %{"refused" => refusals})
          {:malformed, problems} -> reply(conn, 400, %{"malformed" => problems})
          {:error, error} -> reply(conn, 503, %{"error" => if(is_binary(error), do: error, else: inspect(error))})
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
      {:ok, shown} ->
        # UI-185 §6: The reply that shows a record
        shown = if conn.query_params["led_to_by"] in ~w(1 true), do: Map.put(shown, :led_to_by, Reads.led_to_by(o.relate, id, read_opts(conn))), else: shown
        reply(conn, 200, if(former, do: Map.put(shown, :renumbered_from, former), else: shown))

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
        found = Reads.search(o.relate, q, [limit: limit] ++ read_opts(conn))
        reply(conn, 200, if(o.model && conn.query_params["nearest"] in ~w(1 true), do: with_nearest(conn, o, q, found, limit), else: found))

      _ ->
        reply(conn, 400, %{"error" => "search needs q"})
    end
  end

  # IO-218 §shown: An attachment in a record's text
  defp route(conn, "GET", ["attachments", name], o) do
    case Attachments.path(o.store && Attachments.folder(o.store), name) do
      nil -> reply(conn, 404, %{"error" => "no attachment #{name}"})
      path -> conn |> put_resp_content_type(MIME.from_path(name), nil) |> send_file(200, path)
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

      # UI-180: The reply that lists a projection's records
      kind == "UL" and is_binary(conn.query_params["bounded_context"]) ->
        {id, _} = Reads.resolve(o.relate, conn.query_params["bounded_context"])

        case Reads.terms(o.relate, id, [proposed: proposed] ++ read_opts(conn)) do
          {:ok, terms} -> reply(conn, 200, terms)
          :not_found -> reply(conn, 404, %{"error" => "no bounded context #{id}"})
        end

      kind == "BC" and not proposed and conn.query_params["terms"] in ~w(1 true) ->
        reply(conn, 200, Reads.bounded_contexts(o.relate, read_opts(conn)))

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

  # UI-178: The reply that says what a check of the citations finds
  defp route(conn, "GET", ["checks", "citations"], o) do
    opts = read_opts(conn)
    reply(conn, 200, %{edges: Reads.check_citations(o.relate, opts), not_led_to: Reads.not_led_to(o.relate, opts)})
  end

  # UC-311 §8, §8b, §8c: Agree to a proposal
  # UI-150: The reply that says whether the copy holds a record change the records store lacks
  defp route(conn, "GET", ["checks", "copy"], o) do
    case conn.query_params["copy"] do
      copy when is_binary(copy) and copy != "" -> reply(conn, 200, CheckCopy.check(o.relate, o.store, copy))
      _ -> reply(conn, 400, %{"error" => "check copy needs copy"})
    end
  end

  # UC-301 §4, §4b: Take the recs-db and the service of a newer release
  defp route(conn, "GET", ["checks", "compile"], o) do
    case DataDescriptions.check_standing(o.relate, o.lean) do
      {:ok, answer} -> reply(conn, 200, answer)
      {:error, why} -> reply(conn, 503, %{"error" => why})
    end
  end

  defp route(conn, "POST", ["read"], o) do
    case conn.body_params do
      # BR-322: A read with Cypher finds only records that stand, unless asked for all
      %{"cypher" => cypher} = asked when is_binary(cypher) ->
        as_of = if is_binary(asked["as_of"]), do: Reads.in_utc(o.relate, asked["as_of"])

        read = fn alone, within -> Reads.read(alone, cypher, Map.get(asked, "params", %{}), as_of: as_of, all: asked["all"] == true, within: within) end

        case CypherReads.run(o.store, o.cypher, read) do
          # UI-184: The reply recs-db gives when the service cannot be reached or fails
          :no_turn -> reply(conn, 503, %{"error" => "one read with Cypher runs at a time, and this one got no turn: ask again once it has ended"})
          # UI-184: The reply recs-db gives when the service cannot be reached or fails
          {:failed, why} -> reply(conn, 503, %{"error" => why})
          {:ok, rows} -> reply(conn, 200, %{"rows" => rows})
          {:error, message} -> reply(conn, 400, %{"error" => message})
        end

      _ ->
        reply(conn, 400, %{"error" => "a read is an object with cypher"})
    end
  end

  defp route(conn, _, _, _), do: reply(conn, 404, %{"error" => "nothing at #{conn.request_path}"})

  # BR-280: A search gives up to ten standing records nearest in meaning
  defp with_nearest(conn, o, q, found, limit) do
    if Reads.earlier?(o.relate, conn.query_params["as_of"]),
      do: %{"found" => found, "nearest" => []},
      else: Map.put(Vectors.nearest(o.relate, o.model, q, Enum.map(found, & &1["id"]), limit), "found", found)
  end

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
