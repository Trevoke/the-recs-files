// BR-213 §4: An abandoned record keeps its text and its identifier
// ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
UNWIND $ids AS id
WITH DISTINCT id
OPTIONAL MATCH (r:Record {id: id})
OPTIONAL MATCH (q:Proposal {id: id})
WITH id, count(DISTINCT r) + count(DISTINCT q) AS n
WHERE n > 1
RETURN id AS record, n
ORDER BY Ordering.cypher(record)
