// BR-209: A successor replaces only a standing record
UNWIND $supersedes AS s
MATCH (o:Record {id: s.old})
CALL (o) {
  OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at < datetime($stamp)
  RETURN x.status AS status, x.at AS at, x.reason AS reason
  ORDER BY x.at DESC
  LIMIT 1
}
WITH s, o, status, at, reason
WHERE status IS NULL OR status <> 'Accepted'
OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(o)
WHERE EXISTS {
  MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange {status: 'Accepted'})
  WHERE y.at < datetime($stamp)
}
WITH s, status, at, reason, n.id AS successor ORDER BY Ordering.cypher(successor)
RETURN s.new AS record, s.old AS superseded, status, toString(at) AS version, reason,
       [c IN collect(successor) WHERE c IS NOT NULL] AS successors
ORDER BY Ordering.cypher(record), Ordering.cypher(superseded)
