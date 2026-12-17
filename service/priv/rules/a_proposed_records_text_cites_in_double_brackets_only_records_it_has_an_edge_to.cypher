// BR-81: A proposed record's text cites in double brackets only records it has an edge to
// UC-101 §2b1: Send a proposal
UNWIND $brackets AS b
MATCH (r:Record {id: b.record})
WHERE NOT EXISTS {
  MATCH (r)-[:HAS_SECTION*0..1]->()-[e]->(:Record {id: b.cited})
  WHERE type(e) IN ['SUPERSEDES', 'CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
}
RETURN DISTINCT r.id AS record, b.cited AS cited
ORDER BY Ordering.cypher(record), Ordering.cypher(cited)
