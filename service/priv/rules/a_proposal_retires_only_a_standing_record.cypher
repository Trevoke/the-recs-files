// BR-20261203-r6hv: A proposal retires only a standing record
UNWIND $retires AS x
MATCH (o:Record {id: x.id})
CALL (o) {
  OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(s:StatusChange)
  WHERE s.at < datetime($version)
  RETURN s.status AS status, s.at AS at, s.reason AS reason
  ORDER BY s.at DESC
  LIMIT 1
}
WITH o, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(o)
CALL (n) {
  OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($version)
  RETURN y.status AS successor_status
  ORDER BY y.at DESC
  LIMIT 1
}
WITH o, status, at, reason, CASE WHEN successor_status = 'Accepted' THEN n.id END AS successor
RETURN $proposal AS proposal, o.id AS retired, status, toString(at) AS version, reason,
       [s IN collect(successor) WHERE s IS NOT NULL] AS successors
ORDER BY split(retired, '-')[0], toInteger(split(retired, '-')[1])
