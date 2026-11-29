defmodule RecsService.Reads do
  alias RecsService.{Relate, Stamp}

  @end_of_time "9999-12-31T23:59:59.999999999Z"
  @citing ~w(CITES USES CALLS IMPORTS)

  defp p(opts), do: Keyword.get(opts, :as_of) || @end_of_time

  defp status_of(var, as) do
    """
    CALL (#{var}) {
      OPTIONAL MATCH (#{var})-[:STATUS_CHANGE]->(sc:StatusChange)
      WHERE sc.at <= datetime($p)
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

        parts =
          rows(
            conn,
            """
            MATCH (:Record {id: $id})-[:HAS_PART]->(p:Part)
            OPTIONAL MATCH (p)-[:HELD_BY]->(s:Stakeholder)
            RETURN p.kind AS kind, p.key AS key, p.text AS text, s.name AS stakeholder ORDER BY p.order
            """,
            params
          )

        {:ok,
         %{
           record: record,
           status: status,
           history: history,
           parts: parts,
           cites: cites(conn, id, opts),
           supersedes: supersedes(conn, id, opts)
         }}
    end
  end

  def cites(conn, id, opts \\ []) do
    rows(
      conn,
      """
      MATCH (r:Record {id: $id})-[:HAS_PART*0..1]->(src)-[e]->(t:Record)
      WHERE type(e) IN $rels AND t.recorded_at <= datetime($p)
      #{status_of("t", "status")}
      RETURN t.id AS to, t.title AS title, type(e) AS rel, e.sections AS sections,
             CASE WHEN src:Part THEN src.key ELSE null END AS from, status
      ORDER BY from, to
      """,
      %{id: id, p: p(opts), rels: @citing}
    )
  end

  defp supersedes(conn, id, opts) do
    rows(
      conn,
      """
      MATCH (:Record {id: $id})-[:SUPERSEDES]->(o:Record)
      RETURN o.id AS id, o.title AS title ORDER BY id
      """,
      %{id: id, p: p(opts)}
    )
  end

  def projection(conn, kind, opts \\ []) do
    wanted = if Keyword.get(opts, :proposed, false), do: "Proposed", else: "Accepted"

    rows(
      conn,
      """
      MATCH (r:Record {kind: $kind}) WHERE r.recorded_at <= datetime($p)
      #{status_of("r", "status")}
      WITH r, status WHERE status = $wanted
      RETURN r.id AS id, r.title AS title ORDER BY id
      """,
      %{kind: kind, p: p(opts), wanted: wanted}
    )
  end

  def cited_by(conn, id, opts \\ []),
    do: citing(conn, id, Keyword.get(opts, :rels, @citing), opts)

  def uses(conn, id, opts \\ []), do: citing(conn, id, ["USES"], opts)

  defp citing(conn, id, rels, opts) do
    conn
    |> rows(
      """
      MATCH (r:Record)-[:HAS_PART*0..1]->(src)-[e]->(:Record {id: $id})
      WHERE type(e) IN $rels AND r.recorded_at <= datetime($p)
      #{status_of("r", "status")}
      RETURN r.id AS from, r.title AS title, r.kind AS kind, type(e) AS rel, e.sections AS sections,
             CASE WHEN src:Part THEN src.key ELSE null END AS part, status
      ORDER BY from, part
      """,
      %{id: id, p: p(opts), rels: rels}
    )
    |> standing(opts, "status")
  end

  defp standing(rows, opts, key) do
    if Keyword.get(opts, :all, false), do: rows, else: Enum.filter(rows, &(&1[key] == "Accepted"))
  end

  def search(conn, query, opts \\ []) do
    params = %{q: query, p: p(opts)}

    records =
      rows(
        conn,
        """
        CALL db.index.fulltext.queryNodes('recordSearch', $q) YIELD node, score
        WITH node AS r, score WHERE r.recorded_at <= datetime($p)
        #{status_of("r", "status")}
        RETURN r.id AS id, r.title AS title, r.kind AS kind, status, score, null AS part
        """,
        params
      )

    parts =
      rows(
        conn,
        """
        CALL db.index.fulltext.queryNodes('partSearch', $q) YIELD node, score
        MATCH (r:Record)-[:HAS_PART]->(node) WHERE r.recorded_at <= datetime($p)
        #{status_of("r", "status")}
        RETURN r.id AS id, r.title AS title, r.kind AS kind, status, score, node.key AS part
        """,
        params
      )

    (records ++ parts)
    |> standing(opts, "status")
    |> Enum.group_by(& &1["id"])
    |> Enum.map(fn {_, hits} ->
      best = Enum.max_by(hits, & &1["score"])

      Map.put(
        best,
        "parts",
        hits |> Enum.map(& &1["part"]) |> Enum.reject(&is_nil/1) |> Enum.uniq()
      )
      |> Map.delete("part")
    end)
    |> Enum.sort_by(&{-&1["score"], &1["id"]})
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
        RETURN o.id AS id, o.title AS title, status, depth ORDER BY depth, id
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
        RETURN n.id AS id, n.title AS title, status, depth ORDER BY depth, id
        """,
        params
      )

    %{predecessors: predecessors, successors: successors}
  end

  def check_citations(conn, opts \\ []) do
    rows = stale_edges(conn, opts)
    followed = lineage_standing(conn, rows, opts)

    Enum.reject(rows, &(&1["rel"] == "USES" and MapSet.member?(followed, &1["to"])))
  end

  defp lineage_standing(conn, rows, opts) do
    terms =
      for(%{"rel" => "USES", "to" => "UL-" <> _ = to} <- rows, uniq: true, do: to)

    if terms == [] do
      MapSet.new()
    else
      rows(
        conn,
        """
        MATCH (n:Record)-[:SUPERSEDES*1..]->(t:Record)
        WHERE t.id IN $terms AND n.id STARTS WITH 'UL-' AND n.recorded_at <= datetime($p)
        #{status_of("n", "status")}
        WITH t, n, status WHERE status = 'Accepted'
        RETURN DISTINCT t.id AS id
        """,
        %{p: p(opts), terms: terms}
      )
      |> MapSet.new(& &1["id"])
    end
  end

  defp stale_edges(conn, opts) do
    rows(
      conn,
      """
      MATCH (r:Record)-[:HAS_PART*0..1]->(src)-[e]->(t:Record)
      WHERE type(e) IN $rels AND r.recorded_at <= datetime($p)
      #{status_of("r", "citing_status")}
      WITH r, src, e, t, citing_status WHERE citing_status = 'Accepted'
      #{status_of("t", "status")}
      WITH r, src, e, t, status WHERE status <> 'Accepted'
      OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t)
      WITH r, src, e, t, status, n ORDER BY n.id
      RETURN r.id AS from, r.title AS title, CASE WHEN src:Part THEN src.key ELSE null END AS part,
             type(e) AS rel, e.sections AS sections, t.id AS to, t.title AS to_title, status,
             [x IN collect(n.id) WHERE x IS NOT NULL] AS successors
      ORDER BY from, part, to
      """,
      %{p: p(opts), rels: @citing}
    )
  end

  def context(conn, id, opts \\ []) do
    with {:ok, shown} <- show(conn, id, opts) do
      cited =
        shown.cites
        |> Enum.group_by(& &1["to"])
        |> Enum.map(fn {to, edges} ->
          {:ok, target} = show(conn, to, opts)
          wanted = edges |> Enum.flat_map(&(&1["sections"] || [])) |> MapSet.new()

          %{
            "id" => to,
            "title" => target.record["title"],
            "kind" => target.record["kind"],
            "status" => target.status,
            "text" => target.record["text"],
            "cited_from" => Enum.map(edges, &Map.take(&1, ["from", "rel", "sections"])),
            "sections" => Enum.filter(target.parts, &MapSet.member?(wanted, &1["key"])),
            "uses" =>
              for(
                c <- target.cites,
                c["rel"] == "USES",
                do: %{"id" => c["to"], "title" => c["title"]}
              )
          }
        end)
        |> Enum.sort_by(& &1["id"])

      {:ok, %{record: shown.record, status: shown.status, parts: shown.parts, cited: cited}}
    end
  end

  def read(conn, cypher, params \\ %{}) do
    case Relate.transaction(conn, fn tx ->
           Relate.rollback(tx, {:rows, Relate.query!(tx, cypher, params)})
         end) do
      {:error, {:rows, rows}} -> {:ok, rows}
      {:error, {:relate, message}} -> {:error, message}
      {:error, other} -> {:error, inspect(other)}
    end
  end
end
