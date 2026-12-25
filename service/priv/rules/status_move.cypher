// BR-152: Only a proposed or an accepted record changes status
MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange)
WHERE s.at = datetime($stamp)
CALL (r) {
  OPTIONAL MATCH (r)-[:STATUS_CHANGE]->(p:StatusChange)
  WHERE p.at < datetime($stamp)
  RETURN p.status AS before
  ORDER BY p.at DESC
  LIMIT 1
}
WITH r, s, before
WHERE NOT (
     (before IS NULL AND s.status = 'Proposed')
  OR (before = 'Proposed' AND s.status IN ['Accepted', 'Abandoned'])
  OR (before = 'Accepted' AND s.status IN ['Superseded', 'Retired'])
)
RETURN r.id AS record, before, s.status AS status
ORDER BY Ordering.cypher(record)
