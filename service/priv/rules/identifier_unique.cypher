UNWIND $ids AS id
WITH DISTINCT id
MATCH (r:Record {id: id})
WITH id, count(r) AS n
WHERE n > 1
RETURN id AS record, n
ORDER BY record
