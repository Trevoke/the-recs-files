// BR-20261203-3nxp: A proposal is accepted or abandoned once
MATCH (p:Proposal {id: $proposal})
CALL (p) {
  OPTIONAL MATCH (p)-[:STATUS_CHANGE]->(b:StatusChange)
  WHERE b.at < datetime($version)
  RETURN b.status AS status, b.at AS at
  ORDER BY b.at DESC
  LIMIT 1
}
WITH p, status, at WHERE status IS NOT NULL
RETURN p.id AS proposal, p.title AS title, status, toString(at) AS version
