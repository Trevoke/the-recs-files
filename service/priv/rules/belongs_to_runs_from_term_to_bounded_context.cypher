// BR-229: A file or object not wholly in its form is refused whole
// DD-61: Edge
UNWIND $cites AS c
WITH c WHERE c.rel = 'BELONGS_TO'
MATCH (f:Record {id: c.from})
MATCH (t:Record {id: c.to})
WITH c, f, t WHERE f.kind <> 'UL' OR t.kind <> 'BC'
RETURN c.from AS record, f.kind AS from_kind, c.to AS belongs_to, t.kind AS to_kind
ORDER BY Ordering.cypher(record), Ordering.cypher(belongs_to)
