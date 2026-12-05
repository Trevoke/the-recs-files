// BR-20261203-8rrx: A successor replaces only a standing record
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
CALL (n) {
  OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($stamp)
  RETURN y.status AS successor_status
  ORDER BY y.at DESC
  LIMIT 1
}
WITH s, status, at, reason, CASE WHEN successor_status = 'Accepted' THEN n.id END AS successor
RETURN s.new AS record, s.old AS superseded, status, toString(at) AS version, reason,
       [c IN collect(successor) WHERE c IS NOT NULL] AS successors
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), split(superseded, '-')[0], toInteger(split(superseded, '-')[1])
