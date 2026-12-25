// BR-196: One status change per record per record change
MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange)
WHERE s.at = datetime($stamp)
WITH r, collect(s.status) AS statuses
WHERE size(statuses) > 1
RETURN r.id AS record, statuses
ORDER BY Ordering.cypher(record)
