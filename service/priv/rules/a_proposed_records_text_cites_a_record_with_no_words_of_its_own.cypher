// BR-244: A proposed record's text cites a record with no words of its own
// UC-221 §2b1: Send a proposal
UNWIND $brackets AS b
WITH b
WHERE b.described
MATCH (r:Record {id: b.record})
WHERE b.gives_sections OR NOT EXISTS {
  MATCH (r)-[:HAS_SECTION*0..1]->()-[e]->(:Record {id: b.cited})
  WHERE type(e) IN ['USES', 'CALLS']
}
RETURN DISTINCT r.id AS record, b.section AS section, b.cited AS cited
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), section, split(cited, '-')[0], toInteger(split(cited, '-')[1])
