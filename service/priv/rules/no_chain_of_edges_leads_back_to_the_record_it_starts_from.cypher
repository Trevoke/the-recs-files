// BR-226: No chain of up to eleven edges leads back to its start
// docs/knowledge-base/a-variable-length-path-with-a-node-filter-enumerates-every-path-in-relate-and-a-staged-expansion-does-not.org: A variable-length path with a node filter enumerates every path in Relate, and a staged expansion does not
MATCH (s:Record)-[:STATUS_CHANGE]->(x:StatusChange)
WHERE x.at <= datetime($version)
WITH s, x ORDER BY x.at DESC
WITH s, head(collect(x.status)) AS now
WITH collect(CASE WHEN now = 'Accepted' THEN s.id END) AS standing,
     collect(CASE WHEN now = 'Proposed' THEN s.id END) AS proposed
MATCH (p:Proposal {id: $proposal})-[:PROPOSES]->(r:Record)
WHERE r.id IN proposed OR (r.id IN standing AND $op = 'agree')
WITH standing, collect(r) AS rs
WITH standing, rs, [y IN rs | y.id] AS own
UNWIND rs AS r
CALL (r) {
  OPTIONAL MATCH (r)-[:SUPERSEDES]->(o:Record)
  RETURN [r.id] + [y IN collect(o.id) WHERE y IS NOT NULL] AS targets, [y IN collect(o.id) WHERE y IS NOT NULL] AS superseded
}
CALL (r, standing, own, superseded) {
  OPTIONAL MATCH (r)-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
  WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN superseded
  WITH n WHERE n IS NOT NULL
  RETURN collect(DISTINCT {id: n.id, chain: [r.id, n.id]}) AS frontier
}
WITH standing, own, r, targets, frontier, [f IN frontier | f.id] AS seen,
     head([f IN frontier WHERE f.id IN targets | f.chain]) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
CALL (frontier, seen, standing, own) {
  UNWIND frontier AS f
  CALL (f) {
    MATCH (:Record {id: f.id})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
    RETURN n
    UNION
    MATCH (:Proposal {id: $proposal})-[:MOVES]->(m:EdgeMove {record: f.id})
    MATCH (n:Record {id: m.successor})
    RETURN n
  }
  WITH f, n WHERE (n.id IN standing OR n.id IN own) AND NOT n.id IN seen
  WITH n.id AS id, head(collect(f.chain + n.id)) AS chain
  RETURN collect({id: id, chain: chain}) AS next
}
WITH standing, own, r, targets, next AS frontier, seen + [f IN next | f.id] AS seen,
     coalesce(found, head([f IN next WHERE f.id IN targets | f.chain])) AS found
WHERE found IS NOT NULL
RETURN r.id AS record, found AS chain
ORDER BY Ordering.cypher(record)
