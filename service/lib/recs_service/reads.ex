defmodule RecsService.Reads do
  alias RecsService.{Ordering, Relate, Stamp}

  @end_of_time "9999-12-31T23:59:59.999999999Z"
  @citing ~w(CITES USES CALLS IMPORTS BELONGS_TO)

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

  # ADR-20261205-w0s5 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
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

        shown = %{
          record: record,
          status: status,
          history: history,
          parts: parts,
          cites: cites(conn, id, opts),
          supersedes: supersedes(conn, id, opts)
        }

        if opts[:as_of] do
          {:ok, shown}
        else
          {:ok, Map.put(shown, :proposals, proposals(conn, id))}
        end
    end
  end

  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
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
    rows(
      conn,
      """
      MATCH (r:Record {id: $id})-[:HAS_PART*0..1]->(src)-[e]->(t:Record)
      WHERE type(e) IN $rels AND t.recorded_at <= datetime($p)
      #{status_of("t", "status")}
      RETURN t.id AS to, t.title AS title, type(e) AS rel, e.sections AS sections,
             CASE WHEN src:Part THEN src.key ELSE null END AS from, status
      ORDER BY from, #{Ordering.cypher("to")}
      """,
      %{id: id, p: p(opts), rels: @citing}
    )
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
      ORDER BY #{Ordering.cypher("from")}, part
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

    former =
      rows(
        conn,
        """
        MATCH (r:Record {former_id: $q}) WHERE r.recorded_at <= datetime($p)
        #{status_of("r", "status")}
        RETURN r.id AS id, r.title AS title, r.kind AS kind, status, 1.0e9 AS score, null AS part
        """,
        params
      )

    (former ++ records ++ parts)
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

  def check_citations(conn, opts \\ []), do: stale_edges(conn, opts)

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
      WITH r, src, e, t, status, n ORDER BY #{Ordering.cypher("n.id")}
      RETURN r.id AS from, r.title AS title, CASE WHEN src:Part THEN src.key ELSE null END AS part,
             type(e) AS rel, e.sections AS sections, t.id AS to, t.title AS to_title, status,
             [x IN collect(n.id) WHERE x IS NOT NULL] AS successors
      ORDER BY #{Ordering.cypher("from")}, part, #{Ordering.cypher("to")}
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
        |> Enum.sort_by(&Ordering.key(&1["id"]))

      {:ok, %{record: shown.record, status: shown.status, parts: shown.parts, cited: cited}}
    end
  end

  # UC-20261205-h9yd §6, §6a: Agree to a proposal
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
        |> Enum.map(&%{"id" => &1["from"], "title" => &1["title"], "rel" => &1["rel"], "part" => &1["part"]})

      proposals =
        rows(
          conn,
          """
          MATCH (q:Proposal)
          CALL (q) { OPTIONAL MATCH (q)-[:STATUS_CHANGE]->(s:StatusChange) RETURN count(s) AS closed }
          WITH q WHERE closed = 0
          OPTIONAL MATCH (q)-[ret:RETIRES]->(:Record {id: $id})
          OPTIONAL MATCH (q)-[:PROPOSES]->(:Record)-[:HAS_PART*0..1]->()-[e]->(:Record {id: $id})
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

  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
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
      RETURN p.id AS id, p.title AS title, records, count(o) AS retires
      ORDER BY #{Ordering.cypher("p.id")}
      """,
      %{p: @end_of_time}
    )
  end

  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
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
            do: Enum.map(records, fn r -> {:ok, s} = show(conn, r["id"]); Map.merge(r, %{"text" => s.record["text"], "parts" => s.parts, "cites" => s.cites}) end),
            else: records

        retires =
          rows(conn, "MATCH (:Proposal {id: $id})-[e:RETIRES]->(o:Record) RETURN o.id AS id, o.title AS title, e.reason AS reason ORDER BY #{Ordering.cypher("id")}", %{id: id})

        last = List.last(history)

        {:ok,
         p
         |> Map.update!("recorded_at", &Stamp.nine/1)
         |> Map.merge(%{"status" => last && last["status"], "history" => history, "records" => records, "retires" => retires})}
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
