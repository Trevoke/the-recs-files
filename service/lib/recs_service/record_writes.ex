defmodule RecsService.RecordWrites do
  alias RecsService.{Change, Relate}

  def create(tx, record, stamp) do
    Relate.query!(
      tx,
      """
      CREATE (r:Record:#{record["kind"]} {id: $id, kind: $kind, title: $title, text: $text, recorded_at: datetime($t)})
      SET r += $fields
      CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime($t)})
      """,
      %{
        id: record["id"],
        kind: record["kind"],
        title: record["title"],
        text: record["text"],
        fields: record["fields"],
        t: stamp
      }
    )

    fill(tx, record, stamp)
  end

  def replace(tx, record, stamp) do
    Relate.query!(
      tx,
      "MATCH (:Record {id: $id})-[:HAS_PART]->(p:Part) DETACH DELETE p",
      %{id: record["id"]}
    )

    Relate.query!(
      tx,
      """
      MATCH (:Record {id: $id})-[e]->(:Record)
      WHERE type(e) IN $rels
      DELETE e
      """,
      %{id: record["id"], rels: ["SUPERSEDES" | Change.rels()]}
    )

    Relate.query!(
      tx,
      """
      MATCH (r:Record {id: $id})
      SET r = {id: $id, kind: $kind, title: $title, text: $text, recorded_at: datetime($t)}
      SET r += $fields
      """,
      %{
        id: record["id"],
        kind: record["kind"],
        title: record["title"],
        text: record["text"],
        fields: record["fields"],
        t: stamp
      }
    )

    fill(tx, record, stamp)
  end

  def fill(tx, record, stamp) do
    record["parts"]
    |> Enum.group_by(& &1["kind"])
    |> Enum.each(fn {kind, parts} ->
      Relate.query!(
        tx,
        """
        MATCH (r:Record {id: $id}) WHERE r.recorded_at = datetime($t)
        UNWIND $parts AS p
        CREATE (r)-[:HAS_PART]->(:Part:#{kind} {kind: p.kind, key: p.key, text: p.text, order: p.order})
        """,
        %{id: record["id"], t: stamp, parts: parts}
      )
    end)

    interests = Enum.filter(record["parts"], &(&1["stakeholder"] != nil))

    if interests != [] do
      Relate.query!(
        tx,
        """
        MATCH (r:Record {id: $id}) WHERE r.recorded_at = datetime($t)
        UNWIND $parts AS p
        MATCH (r)-[:HAS_PART]->(i:Part {key: p.key, kind: p.kind})
        MERGE (s:Stakeholder {name: p.stakeholder})
        CREATE (i)-[:HELD_BY]->(s)
        """,
        %{id: record["id"], t: stamp, parts: interests}
      )
    end

    if record["supersedes"] != [] do
      Relate.query!(
        tx,
        """
        MATCH (r:Record {id: $id}) WHERE r.recorded_at = datetime($t)
        UNWIND $olds AS old
        MATCH (o:Record {id: old}) WHERE o.recorded_at < datetime($t)
        CREATE (r)-[:SUPERSEDES]->(o)
        """,
        %{id: record["id"], t: stamp, olds: record["supersedes"]}
      )
    end
  end

  def cite(tx, record) do
    record["cites"]
    |> Enum.group_by(& &1["rel"])
    |> Enum.each(fn {rel, cites} ->
      Relate.query!(
        tx,
        """
        UNWIND $cites AS c
        MATCH (r:Record {id: c.from})
        MATCH (t:Record {id: c.to})
        OPTIONAL MATCH (r)-[:HAS_PART]->(fp:Part {key: c.part})
        WITH r, t, c, CASE WHEN c.part IS NULL THEN r ELSE fp END AS source
        WHERE source IS NOT NULL
        CREATE (source)-[:#{rel} {sections: c.sections}]->(t)
        """,
        %{cites: cites}
      )
    end)
  end

  def status(tx, s, stamp) do
    Relate.query!(
      tx,
      """
      MATCH (r:Record {id: $id})
      CREATE (r)-[:STATUS_CHANGE]->(c:StatusChange {status: $status, at: datetime($t)})
      SET c.reason = $reason
      """,
      %{id: s["id"], status: s["status"], reason: s["reason"], t: stamp}
    )
  end

  def supersede(tx, accepted, stamp) do
    Relate.query!(
      tx,
      """
      UNWIND $ids AS id
      MATCH (:Record {id: id})-[:SUPERSEDES]->(o:Record)
      WITH DISTINCT o
      CALL (o) {
        OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(x:StatusChange)
        WHERE x.at < datetime($t)
        RETURN x.status AS before
        ORDER BY x.at DESC
        LIMIT 1
      }
      WITH o, before WHERE before = 'Accepted'
      CREATE (o)-[:STATUS_CHANGE]->(:StatusChange {status: 'Superseded', at: datetime($t)})
      """,
      %{ids: accepted, t: stamp}
    )
  end
end
