// BR-213 §3: An abandoned record keeps its text and its identifier
// BR-264 §3: A record change names only what the records store holds
// ADR-176 §Decision: Every change to what an accepted record says supersedes it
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
