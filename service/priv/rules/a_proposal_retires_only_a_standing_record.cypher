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
WHERE EXISTS {
  MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange {status: 'Accepted'})
  WHERE y.at < datetime($version)
}
WITH o, status, at, reason, n.id AS successor
RETURN $proposal AS proposal, o.id AS retired, status, toString(at) AS version, reason,
       [s IN collect(successor) WHERE s IS NOT NULL] AS successors
ORDER BY split(retired, '-')[0], toInteger(split(retired, '-')[1])
