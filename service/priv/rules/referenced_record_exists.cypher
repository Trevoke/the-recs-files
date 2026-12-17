UNWIND $references AS ref
WITH DISTINCT ref.record AS record, ref.referenced AS referenced
OPTIONAL MATCH (t:Record {id: referenced})
OPTIONAL MATCH (q:Proposal {id: referenced})
WITH record, referenced, t, q
WHERE t IS NULL AND q IS NULL
RETURN record, referenced
ORDER BY Ordering.cypher(record), Ordering.cypher(referenced)
