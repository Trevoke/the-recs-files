// BR-40 §2: A term belongs to one bounded context
// ADR-51 §Decision: Each term and each bounded context is a record of its own
UNWIND $cites AS c
WITH DISTINCT c.from AS id
MATCH (:Record {id: id})-[:BELONGS_TO]->(t:Record)
WITH id, count(DISTINCT t) AS n
WHERE n > 1
RETURN id AS record, n AS bounded_contexts
UNION
MATCH (t:Record:UL)
WHERE t.recorded_at = datetime($version)
OPTIONAL MATCH (t)-[b:BELONGS_TO]->(:Record)
WITH t, count(b) AS n WHERE n = 0
RETURN t.id AS record, n AS bounded_contexts
