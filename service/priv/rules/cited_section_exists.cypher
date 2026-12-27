// BR-223 §2: No citation joins a missing record or section
UNWIND $cites AS c
MATCH (t:Record {id: c.to})
UNWIND c.sections AS section
OPTIONAL MATCH (t)-[:HAS_SECTION]->(p:Section {key: section})
WITH c, section, p
WHERE p IS NULL
RETURN c.from AS record, c.to AS referenced, section AS referenced_section
ORDER BY Ordering.cypher(record), Ordering.cypher(referenced), section
