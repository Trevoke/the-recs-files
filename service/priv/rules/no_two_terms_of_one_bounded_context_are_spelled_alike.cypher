// BR-82: No two terms of one bounded context are spelled alike
// ADR-115 §Decision: Each term and each bounded context is a record of its own
// UC-101 §2b1: Send a proposal
// UC-109 §5b1: Agree to a proposal
MATCH (p:Proposal {id: $proposal})
CALL (p) {
  OPTIONAL MATCH (p)-[:PROPOSES]->(n:Record)
  CALL (n) {
    OPTIONAL MATCH (n)-[:STATUS_CHANGE]->(x:StatusChange)
    WHERE x.at <= datetime($version)
    RETURN x.status AS s
    ORDER BY x.at DESC
    LIMIT 1
  }
  WITH n, s WHERE s = 'Proposed' OR (s = 'Accepted' AND $op = 'agree')
  RETURN collect(n.id) AS live
}
CALL (live) {
  OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(old:Record)
  WHERE n.id IN live
  RETURN collect(old.id) AS replaced
}
CALL (p) {
  OPTIONAL MATCH (p)-[:RETIRES]->(r:Record)
  RETURN collect(r.id) AS retired
}
MATCH (t:Record:UL)
WHERE t.id IN live
MATCH (t)-[:BELONGS_TO]->(bc:Record)
MATCH (o:Record:UL)-[:BELONGS_TO]->(bc)
WHERE o <> t AND toLower(o.title) = toLower(t.title)
CALL (o) {
  OPTIONAL MATCH (o)-[:STATUS_CHANGE]->(y:StatusChange)
  WHERE y.at < datetime($version)
  RETURN y.status AS now
  ORDER BY y.at DESC
  LIMIT 1
}
WITH t, bc, o WHERE o.id IN live OR (now = 'Accepted' AND NOT o.id IN replaced + retired)
WITH t, bc, o ORDER BY split(o.id, '-')[0], toInteger(split(o.id, '-')[1])
WITH t, bc, collect(o.id) AS spelled_alike
RETURN t.id AS record, t.title AS title, bc.id AS bounded_context, spelled_alike
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1])
