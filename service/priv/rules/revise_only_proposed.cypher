UNWIND $revised AS id
OPTIONAL MATCH (r:Record {id: id})
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(x:StatusChange)
  RETURN x.status AS status
  ORDER BY x.at DESC
  LIMIT 1
}
WITH id, status
WHERE status IS NULL OR status <> 'Proposed'
RETURN id AS record, status
ORDER BY Ordering.cypher(record)
