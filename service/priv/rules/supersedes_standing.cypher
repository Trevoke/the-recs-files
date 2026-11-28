UNWIND $supersedes AS s
MATCH (o:Record {id: s.old})
CALL (o) {
  OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(x:StatusChange)
  WHERE x.at < datetime($stamp)
  RETURN x.status AS status
  ORDER BY x.at DESC
  LIMIT 1
}
WITH s, status
WHERE status IS NULL OR status <> 'Accepted'
RETURN s.new AS record, s.old AS superseded, status
ORDER BY record, superseded
