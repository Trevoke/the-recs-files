// BR-66 §1, §2, §3: A record has edges only to its own category and the categories its category points to
UNWIND $cites AS c
WITH c WHERE c.rel IN ['CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
  AND NOT any(s IN $supersedes WHERE s.new = c.from AND s.old = c.to)
MATCH (r:Record {id: c.from})
MATCH (t:Record {id: c.to})
WITH r, t, c,
     {UC: ['UI', 'BR', 'PERF', 'IO', 'DD', 'ADR', 'UL'],
      UI: ['SG', 'IO', 'DD', 'ADR', 'UL'],
      BR: ['UI', 'IO', 'DD', 'ADR', 'UL'],
      IO: ['DD', 'ADR', 'UL'],
      DD: ['ADR', 'UL'],
      SG: ['UL'], PERF: ['UL'], ADR: ['UL'],
      UL: ['BC'],
      BC: []} AS points_to
WHERE r.kind IN keys(points_to) AND t.kind <> r.kind AND NOT t.kind IN points_to[r.kind]
RETURN r.id AS record, c.section AS section, c.rel AS rel, t.id AS cited, r.kind AS kind, t.kind AS cited_kind
ORDER BY Ordering.cypher(record), section, Ordering.cypher(cited)
