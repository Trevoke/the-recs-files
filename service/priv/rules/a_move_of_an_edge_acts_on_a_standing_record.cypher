// UC-20261205-h9yd §5a: Agree to a proposal
// ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
UNWIND $moves AS m
MATCH (r:Record {id: m.record})
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(s:StatusChange)
  WHERE s.at < datetime($version)
  RETURN s.status AS status, s.at AS at, s.reason AS reason
  ORDER BY s.at DESC
  LIMIT 1
}
WITH r, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(r)
WHERE EXISTS {
  MATCH (n)-[:STATUS_CHANGE]->(y:StatusChange {status: 'Accepted'})
  WHERE y.at < datetime($version)
}
WITH r, status, at, reason, n.id AS successor
RETURN r.id AS record, status, toString(at) AS version, reason,
       [c IN collect(successor) WHERE c IS NOT NULL] AS successors
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1])
