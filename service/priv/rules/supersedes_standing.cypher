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
WHERE EXISTS {
  MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange {status: 'Accepted'})
  WHERE y.at < datetime($stamp)
}
WITH s, status, at, reason, n.id AS successor
RETURN s.new AS record, s.old AS superseded, status, toString(at) AS version, reason,
       [c IN collect(successor) WHERE c IS NOT NULL] AS successors
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), split(superseded, '-')[0], toInteger(split(superseded, '-')[1])
