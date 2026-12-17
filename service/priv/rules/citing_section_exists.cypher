// BR-223 §4: No citation joins a missing record or section
UNWIND $cites AS c
WITH c
WHERE c.section IS NOT NULL
MATCH (r:Record {id: c.from})
OPTIONAL MATCH (r)-[:HAS_SECTION]->(p:Section {key: c.section})
WITH c, p
WHERE p IS NULL
RETURN c.from AS record, c.section AS section, c.to AS referenced
ORDER BY Ordering.cypher(record), section, Ordering.cypher(referenced)
