// BR-79: A proposal moves each edge of a standing record to a record it supersedes
// UC-109 §5b1: Agree to a proposal
UNWIND CASE WHEN $op = 'agree' THEN $supersedes ELSE [] END AS s
MATCH (old:Record {id: s.old})
MATCH (r:Record)-[:HAS_SECTION*0..1]->(src)-[e]->(old)
WHERE type(e) IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
WITH DISTINCT r, src, e, old
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at < datetime($version)
  RETURN x.status AS before
  ORDER BY x.at DESC
  LIMIT 1
}
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at <= datetime($version)
  RETURN y.status AS now
  ORDER BY y.at DESC
  LIMIT 1
}
WITH r, src, e, old, before, now WHERE before = 'Accepted' AND now = 'Accepted'
CALL (old) {
  OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(old)
  WHERE n.id IN [p IN $supersedes WHERE p.old = old.id | p.new]
  WITH n ORDER BY split(n.id, '-')[0], toInteger(split(n.id, '-')[1])
  RETURN [s IN collect(n.id) WHERE s IS NOT NULL] AS successors
}
RETURN r.id AS record, CASE WHEN src:Section THEN src.key ELSE null END AS section, type(e) AS rel,
       old.id AS superseded, e.sections AS sections, successors
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), section, split(superseded, '-')[0], toInteger(split(superseded, '-')[1])
