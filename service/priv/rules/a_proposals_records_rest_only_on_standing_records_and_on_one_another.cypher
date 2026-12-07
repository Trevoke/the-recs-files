// BR-70: A proposal's records rest only on standing records and on one another
MATCH (p:Proposal {id: $proposal})-[:PROPOSES]->(r:Record)
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at <= datetime($version)
  RETURN x.status AS now
  ORDER BY x.at DESC
  LIMIT 1
}
WITH p, r, now WHERE now = 'Proposed' OR (now = 'Accepted' AND $op = 'agree')
MATCH (r)-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record)
WHERE type(e) IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
OPTIONAL MATCH (p)-[own:PROPOSES]->(t)
WITH r, src, e, t, own WHERE own IS NULL
CALL (t) {
  OPTIONAL MATCH (t)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($version)
  RETURN y.status AS status, y.at AS at, y.reason AS reason
  ORDER BY y.at DESC
  LIMIT 1
}
WITH r, src, e, t, status, at, reason WHERE status IS NULL OR status <> 'Accepted'
CALL (t) {
  OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t)
  WHERE EXISTS {
    MATCH (n)-[:STATUS_CHANGE]->(z:StatusChange {status: 'Accepted'})
    WHERE z.at < datetime($version)
  }
  WITH n ORDER BY split(n.id, '-')[0], toInteger(split(n.id, '-')[1])
  RETURN [s IN collect(n.id) WHERE s IS NOT NULL] AS successors
}
CALL (t) {
  OPTIONAL MATCH (q:Proposal)-[:PROPOSES]->(t)
  RETURN q.id AS proposal LIMIT 1
}
RETURN r.id AS record, CASE WHEN src:Section THEN src.key ELSE null END AS section, type(e) AS rel,
       t.id AS cited, status, toString(at) AS version, reason, successors, proposal
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), section, split(cited, '-')[0], toInteger(split(cited, '-')[1])
