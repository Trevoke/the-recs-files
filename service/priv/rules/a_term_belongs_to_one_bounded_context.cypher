UNWIND $cites AS c
WITH DISTINCT c.from AS id
MATCH (:Record {id: id})-[:BELONGS_TO]->(t:Record)
WITH id, count(DISTINCT t) AS n
WHERE n > 1
RETURN id AS record, n AS bounded_contexts
ORDER BY record
