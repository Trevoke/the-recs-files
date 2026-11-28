UNWIND $references AS ref
WITH DISTINCT ref.record AS record, ref.referenced AS referenced
OPTIONAL MATCH (t:Record {id: referenced})
WITH record, referenced, t
WHERE t IS NULL
RETURN record, referenced
ORDER BY record, referenced
