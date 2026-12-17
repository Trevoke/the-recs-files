// BR-244: A proposed record's text cites a record with no words of its own
// UC-221 §2b1: Send a proposal
UNWIND $brackets AS b
WITH b
WHERE b.described
  AND NOT (b.section IS NULL AND any(o IN $brackets WHERE o.record = b.record AND o.cited = b.cited AND o.described AND o.section IS NOT NULL))
MATCH (r:Record {id: b.record})
WHERE NOT EXISTS {
  MATCH (r)-[:HAS_SECTION*0..1]->(src)-[e]->(:Record {id: b.cited})
  WHERE type(e) IN ['USES', 'CALLS'] AND (NOT src:Section OR src.key = b.section)
}
RETURN DISTINCT r.id AS record, b.section AS section, b.cited AS cited
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), section, split(cited, '-')[0], toInteger(split(cited, '-')[1])
