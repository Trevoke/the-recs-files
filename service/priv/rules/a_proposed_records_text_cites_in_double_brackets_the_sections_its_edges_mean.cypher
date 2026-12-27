// BR-279: A proposed record's text cites the sections its edges mean
UNWIND $brackets AS b
MATCH (r:Record {id: b.record})-[:HAS_SECTION*0..1]->(src)-[e]->(:Record {id: b.cited})
WHERE type(e) IN ['SUPERSEDES', 'CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
WITH b, r, collect({from: CASE WHEN src:Section THEN src.key ELSE null END, sections: coalesce(e.sections, [])}) AS edges
WITH b, r, edges, [x IN edges WHERE x.from IS NULL] AS whole, [x IN edges WHERE x.from = b.section] AS own
WITH b, r, CASE WHEN size(own) > 0 THEN own WHEN b.section IS NULL AND size(whole) = 0 THEN edges ELSE whole END AS meant
WHERE NOT any(x IN meant WHERE all(s IN x.sections WHERE s IN b.cited_sections) AND all(s IN b.cited_sections WHERE s IN x.sections))
RETURN DISTINCT r.id AS record, b.section AS section, b.cited AS cited, b.cited_sections AS cited_sections
ORDER BY Ordering.cypher(record), section, Ordering.cypher(cited), cited_sections
