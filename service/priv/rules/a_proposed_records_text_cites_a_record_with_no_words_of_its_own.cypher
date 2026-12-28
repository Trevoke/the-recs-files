// BR-315: A proposed record's text cites a record with no words of its own
UNWIND $brackets AS b
WITH b
WHERE b.described
MATCH (r:Record {id: b.record})
WHERE size(b.cited_sections) > 0 OR NOT EXISTS {
  MATCH (r)-[:HAS_SECTION*0..1]->()-[e]->(:Record {id: b.cited})
  WHERE type(e) IN ['USES', 'CALLS']
}
RETURN DISTINCT r.id AS record, b.section AS section, b.cited AS cited
ORDER BY Ordering.cypher(record), section, Ordering.cypher(cited)
