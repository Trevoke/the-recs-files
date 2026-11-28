UNWIND $cites AS c
WITH c
WHERE c.part IS NOT NULL
MATCH (r:Record {id: c.from})
OPTIONAL MATCH (r)-[:HAS_PART]->(p:Part {key: c.part})
WITH c, p
WHERE p IS NULL
RETURN c.from AS record, c.part AS part, c.to AS referenced
ORDER BY record, part
