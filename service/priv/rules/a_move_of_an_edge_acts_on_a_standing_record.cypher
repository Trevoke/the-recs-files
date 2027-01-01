// BR-323 §9, §10: A proposal moves each standing record's edge to what it supersedes
// UI-155 §2: The reply that says why a write rule refused a record change
UNWIND $moves AS m
MATCH (r:Record {id: m.record})
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(s:StatusChange)
  WHERE s.at < datetime($version)
  RETURN s.status AS status, s.at AS at, s.reason AS reason
  ORDER BY s.at DESC
  LIMIT 1
}
WITH m, r, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(r)
WHERE EXISTS {
  MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange {status: 'Accepted'})
  WHERE y.at < datetime($version)
}
WITH m, r, status, at, reason, n.id AS successor ORDER BY Ordering.cypher(successor)
RETURN r.id AS record, m.section AS section, m.rel AS rel, m.to AS to, m.edge_sections AS edge_sections,
       m.successor AS successor, m.sections AS sections, status, toString(at) AS version, reason,
       [c IN collect(successor) WHERE c IS NOT NULL] AS successors
ORDER BY Ordering.cypher(record), section, Ordering.cypher(to)
