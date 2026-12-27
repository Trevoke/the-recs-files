defmodule RecsService.Reads do
  alias RecsService.{EdgeMoves, Ordering, Relate, Stamp}

  @end_of_time "9999-12-31T23:59:59.999999999Z"
  @citing ~w(CITES USES CALLS IMPORTS BELONGS_TO)

  defp p(opts), do: Keyword.get(opts, :as_of) || @end_of_time

  defp status_of(var, as, at \\ "p") do
    """
    CALL (#{var}) {
      OPTIONAL MATCH (#{var})-[:STATUS_CHANGE]->(sc:StatusChange)
      WHERE sc.at <= datetime($#{at})
      RETURN sc.status AS #{as}
      ORDER BY sc.at DESC
      LIMIT 1
    }
    """
  end

  defp rows(conn, cypher, params) do
    case Relate.query(conn, cypher, params) do
      {:ok, rows} -> rows
      {:error, message} -> raise RuntimeError, message
    end
  end

  @own ~w(id kind title text recorded_at former_id)

  # ADR-191 §Consequences: Keep a node for each move of an edge
  defp moves_after(conn, opts, ids) do
    if opts[:as_of] do
      {where, params} = if ids == :all, do: {"", %{}}, else: {" AND r.id IN $ids", %{ids: ids}}

      rows(
        conn,
        """
        MATCH (r:Record)-[:EDGE_MOVE]->(m:EdgeMove) WHERE m.at > datetime($p) AND r.recorded_at <= datetime($p)#{where}
        RETURN r.id AS record, m {.*, at: toString(m.at)} AS m
        """,
        Map.put(params, :p, p(opts))
      )
      |> Enum.group_by(& &1["record"], & &1["m"])
    else
      %{}
    end
  end

  defp touching(conn, id, opts) do
    if opts[:as_of] do
      rows(
        conn,
        """
        MATCH (r:Record)-[:EDGE_MOVE]->(m:EdgeMove) WHERE m.at > datetime($p) AND (m.to = $id OR m.successor = $id)
        RETURN DISTINCT r.id AS id
        """,
        %{id: id, p: p(opts)}
      )
      |> Enum.map(& &1["id"])
    else
      []
    end
  end

  defp stood(record, sections) do
    %{text: record["text"], sections: sections, fields: record |> Map.drop(@own) |> Map.filter(fn {_, v} -> is_binary(v) end)}
  end

  defp state(conn, id) do
    [%{"record" => record}] = rows(conn, "MATCH (r:Record {id: $id}) RETURN r {.*} AS record", %{id: id})

    sections =
      rows(
        conn,
        "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section) RETURN p.key AS key, p.text AS text ORDER BY p.order",
        %{id: id}
      )

    stood(record, sections)
  end

  defp edges_of(conn, id, opts) do
    rows(
      conn,
      """
      MATCH (:Record {id: $id})-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record)
      WHERE type(e) IN $rels
      #{status_of("t", "status")}
      RETURN t.id AS to, t.title AS title, type(e) AS rel, e.sections AS sections,
             CASE WHEN src:Section THEN src.key ELSE null END AS from, src.order AS ord, status,
             t.recorded_at <= datetime($p) AS visible
      """,
      %{id: id, p: p(opts), rels: @citing}
    )
  end

  defp targets(conn, ids, opts) do
    rows(
      conn,
      """
      MATCH (t:Record) WHERE t.id IN $ids
      #{status_of("t", "status")}
      OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t)
      RETURN t.id AS id, t.title AS title, status, t.recorded_at <= datetime($p) AS visible,
             [x IN collect(n.id) WHERE x IS NOT NULL] AS successors
      """,
      %{ids: ids, p: p(opts)}
    )
    |> Map.new(&{&1["id"], &1})
  end

  defp turned(conn, id, opts, moves, record) do
    before = edges_of(conn, id, opts)
    {edges, record} = EdgeMoves.undo(before, record, moves, p(opts))
    changed = for {a, b} <- Enum.zip(before, edges), a["to"] != b["to"], do: b["to"]
    found = targets(conn, Enum.uniq(changed), opts)

    edges =
      for {a, b} <- Enum.zip(before, edges) do
        if a["to"] == b["to"] do
          b
        else
          case found[b["to"]] do
            nil -> Map.merge(b, %{"title" => nil, "status" => nil, "visible" => false})
            t -> Map.merge(b, Map.take(t, ["title", "status", "visible"]))
          end
        end
      end

    {for(e <- edges, e["visible"], do: Map.delete(e, "visible")), record}
  end

  # UI-147: The reply that lists a record's edges
  defp edge_order(edges),
    do: edges |> Enum.sort_by(&{place(&1, "from"), Ordering.key(&1["to"]), rel_and_sections(&1)}) |> without_ord()

  # UI-147: The reply that lists a record's edges
  defp place(edge, section), do: {not is_nil(edge[section]), edge["ord"]}

  defp rel_and_sections(edge), do: {edge["rel"], edge["sections"]}

  defp without_ord(edges), do: Enum.map(edges, &Map.delete(&1, "ord"))

  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  # docs/knowledge-base/relate-orders-two-datetimes-of-one-instant-by-their-offsets-and-equals-them-only-where-the-offsets-are-equal.org: Relate orders two datetimes of one instant by their offsets, and equals them only where the offsets are equal
  def in_utc(conn, version) do
    case Relate.query(conn, "RETURN toString(datetime({datetime: datetime($version), timezone: 'Z'})) AS version", %{version: version}) do
      {:ok, [%{"version" => utc}]} -> Stamp.nine(utc)
      {:error, _} -> version
    end
  end

  # ADR-193 §Consequences: Migrate the records once, in place
  def resolve(conn, id) do
    case rows(conn, "MATCH (r:Record) WHERE r.id = $id OR r.former_id = $id RETURN r.id AS id", %{id: id}) do
      [%{"id" => ^id}] -> {id, nil}
      [%{"id" => new}] -> {new, id}
      _ -> {id, nil}
    end
  end

  def show(conn, id, opts \\ []) do
    params = %{id: id, p: p(opts), rels: @citing}

    case rows(
           conn,
           """
           MATCH (r:Record {id: $id}) WHERE r.recorded_at <= datetime($p)
           #{status_of("r", "status")}
           RETURN r {.*, recorded_at: toString(r.recorded_at)} AS record, status
           """,
           params
         ) do
      [] ->
        :not_found

      [%{"record" => record, "status" => status}] ->
        record = Map.update!(record, "recorded_at", &Stamp.nine/1)

        history =
          rows(
            conn,
            """
            MATCH (:Record {id: $id})-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.at <= datetime($p)
            RETURN s.status AS status, toString(s.at) AS at, s.reason AS reason ORDER BY s.at
            """,
            params
          )
          |> Enum.map(&Map.update!(&1, "at", fn at -> Stamp.nine(at) end))

        sections =
          rows(
            conn,
            """
            MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section)
            OPTIONAL MATCH (p)-[:HELD_BY]->(s:Stakeholder)
            RETURN p.kind AS kind, p.key AS key, p.text AS text, s.name AS stakeholder ORDER BY p.order
            """,
            params
          )

        {record, sections, edges} =
          case moves_after(conn, opts, [id]) do
            moves when moves == %{} ->
              {record, sections, current_cites(conn, id, opts)}

            %{^id => moves} ->
              {edges, back} = turned(conn, id, opts, moves, stood(record, sections))

              {record |> Map.merge(back.fields) |> Map.put("text", back.text),
               Enum.zip_with(sections, back.sections, &Map.put(&1, "text", &2["text"])), edge_order(edges)}
          end

        shown = %{
          record: record,
          status: status,
          history: history,
          sections: sections,
          cites: edges,
          supersedes: supersedes(conn, id, opts)
        }

        if opts[:as_of] do
          {:ok, shown}
        else
          {:ok, Map.put(shown, :proposals, proposals(conn, id))}
        end
    end
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  defp proposals(conn, id) do
    rows(
      conn,
      """
      MATCH (q:Proposal)-[e:PROPOSES|RETIRES]->(:Record {id: $id})
      CALL (q) {
        OPTIONAL MATCH (q)-[:STATUS_CHANGE]->(s:StatusChange)
        RETURN s.status AS status ORDER BY s.at DESC LIMIT 1
      }
      RETURN q.id AS id, q.title AS title, type(e) AS rel, status
      ORDER BY #{Ordering.cypher("q.id")}
      """,
      %{id: id}
    )
  end

  def cites(conn, id, opts \\ []) do
    case moves_after(conn, opts, [id]) do
      %{^id => moves} -> conn |> turned(id, opts, moves, state(conn, id)) |> elem(0) |> edge_order()
      _ -> current_cites(conn, id, opts)
    end
  end

  defp current_cites(conn, id, opts) do
    rows(
      conn,
      """
      MATCH (r:Record {id: $id})-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record)
      WHERE type(e) IN $rels AND t.recorded_at <= datetime($p)
      #{status_of("t", "status")}
      RETURN t.id AS to, t.title AS title, type(e) AS rel, e.sections AS sections,
             CASE WHEN src:Section THEN src.key ELSE null END AS from, src.order AS ord, status
      """,
      %{id: id, p: p(opts), rels: @citing}
    )
    |> edge_order()
  end

  defp supersedes(conn, id, opts) do
    rows(
      conn,
      """
      MATCH (:Record {id: $id})-[:SUPERSEDES]->(o:Record)
      RETURN o.id AS id, o.title AS title ORDER BY #{Ordering.cypher("o.id")}
      """,
      %{id: id, p: p(opts)}
    )
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  @bounded_context """
  OPTIONAL MATCH (r)-[:BELONGS_TO]->(b:Record)
  CALL (r) {
    OPTIONAL MATCH (r)-[:EDGE_MOVE]->(m:EdgeMove {rel: 'BELONGS_TO'}) WHERE m.at > datetime($p)
    RETURN m.to AS was ORDER BY m.at LIMIT 1
  }
  WITH r, status, coalesce(was, b.id) AS bounded_context
  """

  # UI-180: The reply that lists a projection's records
  def terms(conn, bounded_context, opts \\ []) do
    wanted = if Keyword.get(opts, :proposed, false), do: "Proposed", else: "Accepted"

    case rows(conn, "MATCH (b:Record {id: $id, kind: 'BC'}) WHERE b.recorded_at <= datetime($p) RETURN b.id AS id", %{id: bounded_context, p: p(opts)}) do
      [] ->
        :not_found

      _ ->
        {:ok,
         rows(
           conn,
           """
           MATCH (r:Record {kind: 'UL'}) WHERE r.recorded_at <= datetime($p)
           #{status_of("r", "status")}
           WITH r, status WHERE status = $wanted
           #{@bounded_context}
           WHERE bounded_context = $id
           RETURN r.id AS id, r.title AS title ORDER BY #{Ordering.cypher("r.id")}
           """,
           %{id: bounded_context, p: p(opts), wanted: wanted}
         )}
    end
  end

  # UI-180: The reply that lists a projection's records
  def bounded_contexts(conn, opts \\ []) do
    held =
      rows(
        conn,
        """
        MATCH (r:Record {kind: 'UL'}) WHERE r.recorded_at <= datetime($p)
        #{status_of("r", "status")}
        WITH r, status WHERE status = 'Accepted'
        #{@bounded_context}
        RETURN bounded_context AS id, count(r) AS terms
        """,
        %{p: p(opts)}
      )
      |> Map.new(&{&1["id"], &1["terms"]})

    for b <- projection(conn, "BC", opts), do: Map.put(b, "terms", Map.get(held, b["id"], 0))
  end

  def projection(conn, kind, opts \\ []) do
    wanted = if Keyword.get(opts, :proposed, false), do: "Proposed", else: "Accepted"

    rows(
      conn,
      """
      MATCH (r:Record {kind: $kind}) WHERE r.recorded_at <= datetime($p)
      #{status_of("r", "status")}
      WITH r, status WHERE status = $wanted
      RETURN r.id AS id, r.title AS title ORDER BY #{Ordering.cypher("r.id")}
      """,
      %{kind: kind, p: p(opts), wanted: wanted}
    )
  end

  # BR-284: No record change waits for a standing record's vector
  def standing(conn) do
    Relate.query(conn, """
    MATCH (r:Record)
    CALL (r) {
      OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(sc:StatusChange)
      RETURN sc.status AS status, sc.at AS at
      ORDER BY sc.at DESC
      LIMIT 1
    }
    WITH r, status, at WHERE status = 'Accepted'
    RETURN r.id AS id, r.title AS title, r.kind AS kind, r.text AS text ORDER BY at DESC
    """)
  end

  # BR-280: A search gives up to ten standing records nearest in meaning
  def earlier?(_conn, nil), do: false

  def earlier?(conn, version) do
    [%{"earlier" => earlier}] = rows(conn, "MATCH (k:Clock {id: 'recs'}) RETURN datetime($version) < k.last AS earlier", %{version: version})
    earlier
  end

  # UI-130: The reply that names each record standing at one version and not the other
  def since(conn, since, opts \\ []) do
    later = Keyword.get(opts, :as_of) || latest(conn)

    # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
    [%{"version" => version, "since" => since, "earlier" => earlier}] =
      rows(
        conn,
        "RETURN toString(datetime($later)) AS version, toString(datetime($since)) AS since, datetime($later) < datetime($since) AS earlier",
        %{later: later, since: since}
      )

    version = Stamp.nine(version)
    since = Stamp.nine(since)

    if earlier do
      {:earlier, %{version: version, since: since}}
    else
      records =
        rows(
          conn,
          """
          MATCH (r:Record) WHERE r.recorded_at <= datetime($p)
          #{status_of("r", "after")}
          #{status_of("r", "before", "since")}
          WITH r, coalesce(before, '') = 'Accepted' AS stood, coalesce(after, '') = 'Accepted' AS stands
          WHERE stood <> stands
          RETURN r.id AS id, r.title AS title, stands
          ORDER BY #{Ordering.cypher("r.id")}
          """,
          %{p: version, since: since}
        )

      {:ok, %{version: version, since: since, records: records}}
    end
  end

  # ADR-204 §Consequences: Write each record change under a version of its own
  defp latest(conn) do
    [%{"last" => last}] = rows(conn, "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last", %{})
    last
  end

  def cited_by(conn, id, opts \\ []),
    do: citing(conn, id, Keyword.get(opts, :rels, @citing), opts)

  def uses(conn, id, opts \\ []), do: citing(conn, id, ["USES"], opts)

  # UI-148: The reply that lists the records with an edge to a record
  defp citing(conn, id, rels, opts) do
    moved = touching(conn, id, opts)

    (current_citing(conn, id, rels, opts, moved) ++ stood_citing(conn, id, rels, opts, moved))
    |> Enum.sort_by(&{Ordering.key(&1["from"]), place(&1, "section"), rel_and_sections(&1)})
    |> without_ord()
    |> standing(opts, "status")
  end

  defp stood_citing(_conn, _id, _rels, _opts, []), do: []

  defp stood_citing(conn, id, rels, opts, moved) do
    moves = moves_after(conn, opts, moved)

    for r <- moved,
        [head] <- [rows(conn, "MATCH (r:Record {id: $r}) WHERE r.recorded_at <= datetime($p)\n#{status_of("r", "status")}RETURN r.title AS title, r.kind AS kind, status", %{r: r, p: p(opts)})],
        {edge, _} <- [turned(conn, r, opts, moves[r], state(conn, r))],
        e <- edge,
        e["to"] == id and e["rel"] in rels do
      %{"from" => r, "title" => head["title"], "kind" => head["kind"], "rel" => e["rel"], "sections" => e["sections"], "section" => e["from"], "ord" => e["ord"], "status" => head["status"]}
    end
  end

  defp current_citing(conn, id, rels, opts, moved) do
    rows(
      conn,
      """
      MATCH (r:Record)-[:HAS_SECTION*0..1]->(src)-[e]->(:Record {id: $id})
      WHERE type(e) IN $rels AND r.recorded_at <= datetime($p) AND NOT r.id IN $moved
      #{status_of("r", "status")}
      RETURN r.id AS from, r.title AS title, r.kind AS kind, type(e) AS rel, e.sections AS sections,
             CASE WHEN src:Section THEN src.key ELSE null END AS section, src.order AS ord, status
      """,
      %{id: id, p: p(opts), rels: rels, moved: moved}
    )
  end

  defp standing(rows, opts, key) do
    if Keyword.get(opts, :all, false), do: rows, else: Enum.filter(rows, &(&1[key] == "Accepted"))
  end

  # BR-281: A search finds by its words each record that holds any of them
  # docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org: Relate 1.2.0's full-text query reads each word as a word once AND, OR and NOT are lower case, its syntax escaped and a word of no letter or digit left out
  @operators ~w(AND OR NOT)
  @most_words 1024
  @syntax ~r/[\\+\-!(){}\[\]^"~*?:\/&|]/

  defp as_words(query) do
    query
    |> String.split()
    |> Enum.filter(&String.match?(&1, ~r/[\p{L}\p{N}]/u))
    |> Enum.map(fn word -> if word in @operators, do: String.downcase(word), else: word end)
    |> Enum.uniq_by(&String.downcase/1)
    # BR-281: A search finds by its words each record that holds any of them
    # docs/knowledge-base/relate-1-2-0-refuses-a-full-text-query-of-more-than-1024-clauses-and-bandit-a-request-line-longer-than-10000-bytes-unless-told-a-longer-one.org: Relate 1.2.0 refuses a full-text query of more than 1,024 clauses, and Bandit a request line longer than 10,000 bytes unless told a longer one
    |> Enum.take(@most_words)
    |> Enum.map_join(" ", &Regex.replace(@syntax, &1, "\\\\\\0"))
  end

  def search(conn, query, opts \\ []) do
    params = %{q: query, words: as_words(query), p: p(opts)}

    records =
      rows(
        conn,
        """
        CALL db.index.fulltext.queryNodes('recordSearch', $words) YIELD node, score
        WITH node AS r, score WHERE r.recorded_at <= datetime($p)
        #{status_of("r", "status")}
        RETURN r.id AS id, r.title AS title, r.kind AS kind, status, score, null AS section, null AS ord
        """,
        params
      )

    section_hits =
      rows(
        conn,
        """
        CALL db.index.fulltext.queryNodes('sectionSearch', $words) YIELD node, score
        MATCH (r:Record)-[:HAS_SECTION]->(node) WHERE r.recorded_at <= datetime($p)
        #{status_of("r", "status")}
        RETURN r.id AS id, r.title AS title, r.kind AS kind, status, score, node.key AS section, node.order AS ord
        """,
        params
      )

    former =
      rows(
        conn,
        """
        MATCH (r:Record {former_id: $q}) WHERE r.recorded_at <= datetime($p)
        #{status_of("r", "status")}
        RETURN r.id AS id, r.title AS title, r.kind AS kind, status, 1.0e9 AS score, null AS section, null AS ord
        """,
        params
      )

    (former ++ records ++ section_hits)
    |> standing(opts, "status")
    |> Enum.group_by(& &1["id"])
    |> Enum.map(fn {_, hits} ->
      best = Enum.max_by(hits, & &1["score"])

      Map.put(
        best,
        "sections",
        hits |> Enum.reject(&is_nil(&1["section"])) |> Enum.sort_by(& &1["ord"]) |> Enum.map(& &1["section"]) |> Enum.uniq()
      )
      |> Map.drop(["section", "ord"])
    end)
    |> Enum.sort_by(&{-&1["score"], Ordering.key(&1["id"])})
    |> Enum.take(Keyword.get(opts, :limit, 20))
  end

  def lineage(conn, id, opts \\ []) do
    params = %{id: id, p: p(opts)}

    predecessors =
      rows(
        conn,
        """
        MATCH path = (:Record {id: $id})-[:SUPERSEDES*1..]->(o:Record)
        WITH o, min(length(path)) AS depth
        #{status_of("o", "status")}
        RETURN o.id AS id, o.title AS title, status, depth ORDER BY depth, #{Ordering.cypher("id")}
        """,
        params
      )

    successors =
      rows(
        conn,
        """
        MATCH path = (n:Record)-[:SUPERSEDES*1..]->(:Record {id: $id})
        WHERE n.recorded_at <= datetime($p)
        WITH n, min(length(path)) AS depth
        #{status_of("n", "status")}
        RETURN n.id AS id, n.title AS title, status, depth ORDER BY depth, #{Ordering.cypher("id")}
        """,
        params
      )

    %{predecessors: predecessors, successors: successors}
  end

  # UI-160 §6: The reply that shows a record
  # BR-274: A use case leads to each record a proposal adds or would cut off
  def led_to_by(conn, id, opts \\ []) do
    standing = standing_edges(conn, opts)
    held_by = for {from, r} <- standing, to <- r["to"], reduce: %{}, do: (held -> Map.update(held, to, [from], &[from | &1]))

    if(standing[id], do: chains([id], held_by, %{id => 0}, 1), else: %{})
    |> Enum.filter(fn {from, edges} -> edges > 0 and standing[from]["kind"] == "UC" end)
    |> Enum.sort_by(fn {from, edges} -> {edges, Ordering.key(from)} end)
    |> Enum.map(fn {from, edges} -> %{"id" => from, "title" => standing[from]["title"], "edges" => edges} end)
  end

  # UI-161 §4: The reply that says what a check of the citations finds
  # BR-274: A use case leads to each record a proposal adds or would cut off
  def not_led_to(conn, opts \\ []) do
    standing = standing_edges(conn, opts)
    use_cases = for {id, %{"kind" => "UC"}} <- standing, do: id
    reached = chains(use_cases, Map.new(standing, fn {id, r} -> {id, r["to"]} end), Map.new(use_cases, &{&1, 0}), 1)
    led = for {from, _} <- reached, to <- standing[from]["to"], into: MapSet.new(), do: to

    for {id, r} <- standing, not (r["kind"] == "UC" and r["level"] in ["User goal", "Summary"]), id not in led do
      %{"id" => id, "title" => r["title"]}
    end
    |> Enum.sort_by(&Ordering.key(&1["id"]))
  end

  defp chains([], _next, found, _edges), do: found

  defp chains(from, next, found, edges) do
    reached = for(f <- from, to <- Map.get(next, f, []), not is_map_key(found, to), do: to) |> Enum.uniq()
    chains(reached, next, Map.merge(found, Map.new(reached, &{&1, edges})), edges + 1)
  end

  # docs/knowledge-base/relate-gives-every-standing-record-of-279-with-the-records-its-edges-name-in-18-ms-and-asked-backwards-from-one-record-takes-from-3-to-170.org: Relate gives every standing record of 279, with the records its edges name, in 18 ms, and asked backwards from one record takes from 3 to 170
  defp standing_edges(conn, opts) do
    standing =
      rows(
        conn,
        """
        MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.at <= datetime($p)
        WITH r, s ORDER BY s.at DESC
        WITH r, head(collect(s.status)) AS status WHERE status = 'Accepted'
        OPTIONAL MATCH (r)-[:HAS_SECTION*0..1]->()-[e]->(t:Record) WHERE type(e) IN $rels
        RETURN r.id AS id, r.title AS title, r.kind AS kind, r.level AS level, [x IN collect(DISTINCT t.id) WHERE x IS NOT NULL] AS to
        """,
        %{p: p(opts), rels: @citing}
      )
      |> Map.new(&{&1["id"], &1})

    turned =
      for {id, moves} <- moves_after(conn, opts, :all), is_map_key(standing, id), into: standing do
        {edges, _} = turned(conn, id, opts, moves, state(conn, id))
        {id, Map.put(standing[id], "to", edges |> Enum.map(& &1["to"]) |> Enum.uniq())}
      end

    Map.new(turned, fn {id, r} -> {id, Map.update!(r, "to", fn to -> Enum.filter(to, &is_map_key(standing, &1)) end)} end)
  end

  # DD-63: Identifier
  # UI-149: The reply that lists each edge to a record that no longer stands
  def check_citations(conn, opts \\ []) do
    moves = moves_after(conn, opts, :all)

    (stale_edges(conn, opts, Map.keys(moves)) ++ stood_stale(conn, opts, moves))
    |> Enum.sort_by(&{Ordering.key(&1["from"]), place(&1, "section"), Ordering.key(&1["to"]), rel_and_sections(&1)})
    |> without_ord()
  end

  defp stood_stale(conn, opts, moves) do
    for {r, held} <- moves,
        [head] <- [rows(conn, "MATCH (r:Record {id: $r}) WHERE r.recorded_at <= datetime($p)\n#{status_of("r", "status")}RETURN r.title AS title, status", %{r: r, p: p(opts)})],
        head["status"] == "Accepted",
        {edges, _} <- [turned(conn, r, opts, held, state(conn, r))],
        e <- edges,
        e["status"] not in [nil, "Accepted"] do
      %{
        "from" => r,
        "title" => head["title"],
        "section" => e["from"],
        "ord" => e["ord"],
        "rel" => e["rel"],
        "sections" => e["sections"],
        "to" => e["to"],
        "to_title" => e["title"],
        "status" => e["status"],
        "successors" => successors(conn, e["to"], opts)
      }
    end
  end

  # UI-149: The reply that lists each edge to a record that no longer stands
  # UL-136: Superseded
  @has_superseded "EXISTS { MATCH (n)-[:STATUS_CHANGE]->(a:StatusChange {status: 'Accepted'}) WHERE a.at <= datetime($p) }"

  defp successors(conn, id, opts) do
    rows(conn, "MATCH (n:Record)-[:SUPERSEDES]->(:Record {id: $id}) WHERE #{@has_superseded} RETURN n.id AS id", %{id: id, p: p(opts)})
    |> Enum.map(& &1["id"])
    |> Enum.sort_by(&Ordering.key/1)
  end

  defp stale_edges(conn, opts, skip) do
    rows(
      conn,
      """
      MATCH (r:Record)-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record)
      WHERE type(e) IN $rels AND r.recorded_at <= datetime($p) AND NOT r.id IN $skip
      #{status_of("r", "citing_status")}
      WITH r, src, e, t, citing_status WHERE citing_status = 'Accepted'
      #{status_of("t", "status")}
      WITH r, src, e, t, status WHERE status <> 'Accepted'
      OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t) WHERE #{@has_superseded}
      WITH r, src, e, t, status, n ORDER BY #{Ordering.cypher("n.id")}
      RETURN r.id AS from, r.title AS title, CASE WHEN src:Section THEN src.key ELSE null END AS section,
             src.order AS ord, type(e) AS rel, e.sections AS sections, t.id AS to, t.title AS to_title, status,
             [x IN collect(n.id) WHERE x IS NOT NULL] AS successors
      """,
      %{p: p(opts), rels: @citing, skip: skip}
    )
  end

  def context(conn, id, opts \\ []) do
    with {:ok, shown} <- show(conn, id, opts) do
      cited =
        shown.cites
        |> Enum.group_by(& &1["to"])
        |> Enum.map(fn {to, edges} ->
          {:ok, target} = show(conn, to, opts)
          meant = Enum.map(edges, &(&1["sections"] || []))
          # UI-179: The reply that shows a use case and the records it has edges to
          wanted = if [] in meant, do: MapSet.new(), else: meant |> List.flatten() |> MapSet.new()

          %{
            "id" => to,
            "title" => target.record["title"],
            "kind" => target.record["kind"],
            "status" => target.status,
            "text" => target.record["text"],
            "cites" => target.cites,
            "cited_from" => Enum.map(edges, &Map.take(&1, ["from", "rel", "sections"])),
            "sections" => Enum.filter(target.sections, &MapSet.member?(wanted, &1["key"])),
            "uses" =>
              for(
                c <- target.cites,
                c["rel"] == "USES",
                do: %{"id" => c["to"], "title" => c["title"]}
              )
          }
        end)
        |> Enum.sort_by(&Ordering.key(&1["id"]))

      {:ok, %{record: shown.record, status: shown.status, sections: shown.sections, cited: cited}}
    end
  end

  # UC-289 §6, §6a: Agree to a proposal
  def attention(conn, proposal) do
    withdrawn =
      rows(
        conn,
        """
        MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(a:StatusChange {status: 'Accepted'})
        MATCH (o:Record)-[:STATUS_CHANGE]->(s:StatusChange)
        WHERE s.at = a.at AND s.status IN ['Superseded', 'Retired']
        RETURN o.id AS id, o.title AS title, s.status AS status
        ORDER BY #{Ordering.cypher("id")}
        """,
        %{id: proposal}
      )

    withdrawn
    |> Enum.map(fn o ->
      records =
        cited_by(conn, o["id"])
        |> Enum.map(&%{"id" => &1["from"], "title" => &1["title"], "rel" => &1["rel"], "section" => &1["section"]})

      proposals =
        rows(
          conn,
          """
          MATCH (q:Proposal)
          CALL (q) { OPTIONAL MATCH (q)-[:STATUS_CHANGE]->(s:StatusChange) RETURN count(s) AS closed }
          WITH q WHERE closed = 0
          OPTIONAL MATCH (q)-[ret:RETIRES]->(:Record {id: $id})
          OPTIONAL MATCH (q)-[:PROPOSES]->(:Record)-[:HAS_SECTION*0..1]->()-[e]->(:Record {id: $id})
          WHERE type(e) IN $rels OR type(e) = 'SUPERSEDES'
          WITH q, count(ret) + count(e) AS links WHERE links > 0
          RETURN q.id AS id, q.title AS title
          ORDER BY #{Ordering.cypher("q.id")}
          """,
          %{id: o["id"], rels: @citing}
        )

      Map.merge(o, %{"records" => records, "proposals" => proposals})
    end)
    |> Enum.reject(&(&1["records"] == [] and &1["proposals"] == []))
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  def proposals(conn) do
    rows(
      conn,
      """
      MATCH (p:Proposal)
      CALL (p) { OPTIONAL MATCH (p)-[:STATUS_CHANGE]->(s:StatusChange) RETURN count(s) AS closed }
      WITH p WHERE closed = 0
      OPTIONAL MATCH (p)-[:PROPOSES]->(r:Record)
      #{status_of("r", "rs")}
      WITH p, count(CASE WHEN rs = 'Proposed' THEN r END) AS records
      OPTIONAL MATCH (p)-[:RETIRES]->(o:Record)
      WITH p, records, count(o) AS retires
      CALL (p) { OPTIONAL MATCH (p)-[:MOVES]->(m:EdgeMove) RETURN count(m) AS moves }
      OPTIONAL MATCH (s:Record {id: p.source})
      RETURN p.id AS id, p.title AS title, p.source AS source, s.title AS source_title, records, retires, moves
      ORDER BY #{Ordering.cypher("p.id")}
      """,
      %{p: @end_of_time}
    )
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  def proposal(conn, id, opts \\ []) do
    case rows(conn, "MATCH (p:Proposal {id: $id}) RETURN p.id AS id, p.title AS title, toString(p.recorded_at) AS recorded_at", %{id: id}) do
      [] ->
        :not_found

      [p] ->
        history =
          rows(conn, "MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(s) RETURN s.status AS status, toString(s.at) AS at ORDER BY s.at", %{id: id})
          |> Enum.map(&Map.update!(&1, "at", fn at -> Stamp.nine(at) end))

        records =
          rows(
            conn,
            """
            MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:Record)
            #{status_of("r", "status")}
            RETURN r.id AS id, r.title AS title, r.kind AS kind, status
            ORDER BY #{Ordering.cypher("id")}
            """,
            %{id: id, p: @end_of_time}
          )

        records =
          if Keyword.get(opts, :text, false),
            do: Enum.map(records, fn r -> {:ok, s} = show(conn, r["id"]); Map.merge(r, %{"text" => s.record["text"], "sections" => s.sections, "cites" => s.cites, "history" => s.history}) end),
            else: records

        retires =
          rows(conn, "MATCH (:Proposal {id: $id})-[e:RETIRES]->(o:Record) RETURN o.id AS id, o.title AS title, e.reason AS reason ORDER BY #{Ordering.cypher("id")}", %{id: id})

        # IO-183 §moved: A review file
        # SG-31: A record name in a reply recs-db gives
        moves =
          rows(
            conn,
            """
            MATCH (:Proposal {id: $id})-[h:MOVES]->(m:EdgeMove)
            MATCH (r:Record {id: m.record})
            MATCH (t:Record {id: m.to})
            MATCH (s:Record {id: m.successor})
            RETURN m.record AS record, r.title AS title, m.rel AS rel, m.from AS from, m.to AS to, t.title AS to_title,
                   m.edge_sections AS edge_sections, m.successor AS successor, s.title AS successor_title, m.sections AS sections
            ORDER BY h.order
            """,
            %{id: id}
          )

        last = List.last(history)

        {:ok,
         p
         |> Map.update!("recorded_at", &Stamp.nine/1)
         |> Map.merge(%{"status" => last && last["status"], "history" => history, "records" => records, "retires" => retires, "moves" => moves})}
    end
  end

  # BR-290 §1, §2, §3, §4: A read with Cypher finds only records that stand, unless asked for all
  # docs/knowledge-base/relate-refuses-no-record-change-and-turns-no-read-beside-an-open-transaction-and-writes-none-of-it-before-its-commit.org: Relate refuses no record change and turns no read beside an open transaction, and writes none of it before its commit
  def read(conn, cypher, params \\ %{}, opts \\ []) do
    case Relate.transaction(conn, fn tx ->
           leave_what_stands(tx, opts)
           Relate.rollback(tx, {:rows, Relate.query!(tx, cypher, params)})
         end) do
      {:error, {:rows, rows}} -> {:ok, rows}
      # UI-151: The reply recs-db gives when the service cannot be reached or fails
      {:error, {:relate, "connection not available" <> _}} -> :no_turn
      {:error, {:relate, message}} -> {:error, message}
      {:error, other} -> {:error, inspect(other)}
    end
  end

  # BR-290 §1, §2, §3: A read with Cypher finds only records that stand, unless asked for all
  # docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org: Relate closes the connection of a statement that deletes what an earlier one of its transaction made
  defp leave_what_stands(tx, opts) do
    turned = for {id, moves} <- moves_after(tx, opts, :all), do: stood_then(tx, id, moves, opts)
    turned_edges = Enum.flat_map(turned, & &1.edges)
    version = %{p: p(opts)}

    Relate.query!(tx, "MATCH (r:Record) #{status_of("r", "status")} SET r.status = status", version)

    if opts[:as_of] do
      Relate.query!(tx, "UNWIND $edges AS was MATCH (src)-[e]->() WHERE elementId(src) = was.src AND elementId(e) = was.e DELETE e", %{edges: turned_edges})
      Relate.query!(tx, "MATCH (n:StatusChange|EdgeMove) WHERE n.at > datetime($p) DETACH DELETE n", version)
      Relate.query!(tx, "MATCH (q:Proposal) WHERE q.recorded_at > datetime($p) DETACH DELETE q", version)
    end

    Relate.query!(tx, """
    MATCH (r:Record) WHERE #{if opts[:all], do: "r.status IS NULL", else: "coalesce(r.status, '') <> 'Accepted'"}
    OPTIONAL MATCH (r)-[:HAS_SECTION|STATUS_CHANGE|EDGE_MOVE]->(held)
    DETACH DELETE held, r
    """)

    for {rel, edges} <- Enum.group_by(turned_edges, & &1["rel"]) do
      Relate.query!(
        tx,
        """
        UNWIND $edges AS was
        MATCH (src) WHERE elementId(src) = was.src
        MATCH (t:Record {id: was.to})
        CREATE (src)-[:#{rel} {sections: was.sections}]->(t)
        """,
        %{edges: edges}
      )
    end

    if turned != [] do
      Relate.query!(tx, "UNWIND $records AS was MATCH (r:Record {id: was.id}) SET r += was.said", %{records: for(was <- turned, do: Map.take(was, [:id, :said]))})

      Relate.query!(
        tx,
        "UNWIND $sections AS was MATCH (:Record {id: was.id})-[:HAS_SECTION]->(s:Section {key: was.key}) SET s.text = was.text",
        %{sections: Enum.flat_map(turned, & &1.sections)}
      )
    end
  end

  # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
  # ADR-191 §Consequences: Keep a node for each move of an edge
  defp stood_then(tx, id, moves, opts) do
    now = state(tx, id)

    edges =
      rows(
        tx,
        """
        MATCH (:Record {id: $id})-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record) WHERE type(e) IN $rels
        RETURN elementId(src) AS src, elementId(e) AS e, type(e) AS rel, t.id AS to, e.sections AS sections,
               CASE WHEN src:Section THEN src.key ELSE null END AS from
        """,
        %{id: id, rels: @citing}
      )

    {stood, record} = EdgeMoves.undo(edges, now, moves, p(opts))

    %{
      id: id,
      said: Map.put(record.fields, "text", record.text),
      edges: for({edge, was} <- Enum.zip(edges, stood), edge != was, do: was),
      sections: for({section, was} <- Enum.zip(now.sections, record.sections), section != was, do: Map.put(was, "id", id))
    }
  end
end
