// ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
MATCH (n)
WHERE (n:Record OR n:Proposal) AND n.recorded_at = datetime($stamp)
WITH n, CASE WHEN n:Proposal THEN 'TRF' ELSE n.kind END AS prefix
WHERE NOT n.id =~ ('^' + prefix + '-[1-9][0-9]*$')
RETURN n.id AS record, prefix AS kind
ORDER BY Ordering.cypher(record)
