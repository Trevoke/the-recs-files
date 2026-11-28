MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange {status: 'Retired'})
WHERE s.at = datetime($stamp) AND (s.reason IS NULL OR trim(s.reason) = '')
RETURN r.id AS record
ORDER BY record
