// BR-209: A successor replaces only a standing record
// BR-210: A proposal retires only a standing record
// BR-223 §3: No citation joins a missing record or section
// BR-317 §2, §3, §4: A record change names only what the records store holds
UNWIND $references AS ref
WITH DISTINCT ref.record AS record, ref.section AS section, ref.referenced AS referenced, ref.rel AS rel
OPTIONAL MATCH (t:Record {id: referenced})
OPTIONAL MATCH (q:Proposal {id: referenced})
WITH record, section, referenced, rel, t, q
WHERE t IS NULL AND q IS NULL
RETURN record, section, referenced, rel
ORDER BY Ordering.cypher(record), Ordering.cypher(referenced), rel, section
