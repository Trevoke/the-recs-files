// BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
// UC-101 §2b1: Send a proposal
MATCH (r:Record) WHERE r.id IN $ids + $revised
MATCH (r)-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record)
WHERE type(e) IN ['USES', 'CALLS']
WITH r, src, type(e) AS rel, t, CASE WHEN src:Section THEN src.key ELSE null END AS section
OPTIONAL MATCH (src)-[:CALLS]->(c:Record) WHERE rel = 'USES'
WITH r, rel, t, section, collect(c.id) AS called
WITH r, rel, t, section, called,
     [b IN $brackets WHERE b.record = r.id AND b.described AND (section IS NULL OR b.section = section)] AS said
WHERE NOT any(b IN said WHERE b.cited = t.id)
  AND NOT (rel = 'USES' AND section IS NOT NULL AND any(b IN said WHERE b.cited IN called))
  AND NOT (rel = 'USES' AND section IS NULL AND r.kind = 'UC' AND any(f IN $fields WHERE f.record = r.id))
RETURN r.id AS record, section, rel, t.id AS cited
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1]), section, split(cited, '-')[0], toInteger(split(cited, '-')[1])
