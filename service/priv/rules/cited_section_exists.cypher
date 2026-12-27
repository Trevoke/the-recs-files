// BR-223 §2: No citation joins a missing record or section
UNWIND $cites AS c
MATCH (t:Record {id: c.to})
UNWIND c.sections AS referenced_section
OPTIONAL MATCH (t)-[:HAS_SECTION]->(p:Section {key: referenced_section})
WITH c, referenced_section, p
WHERE p IS NULL
RETURN c.from AS record, c.section AS section, c.to AS referenced, referenced_section
ORDER BY Ordering.cypher(record), Ordering.cypher(referenced), referenced_section, section
