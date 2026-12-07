UNWIND $cites AS c
MATCH (t:Record {id: c.to})
UNWIND c.sections AS section
OPTIONAL MATCH (t)-[:HAS_SECTION]->(p:Section {key: section})
WITH c, section, p
WHERE p IS NULL
RETURN c.from AS record, c.to AS referenced, section
ORDER BY record, referenced, section
