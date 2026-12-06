// BR-28: No chain of edges leads back to the record it starts from
MATCH (s:Record)-[:STATUS_CHANGE]->(x:StatusChange)
WHERE x.at <= datetime($version)
WITH s, x ORDER BY x.at DESC
WITH s, head(collect(x.status)) AS now
WITH collect(CASE WHEN now = 'Accepted' THEN s.id END) AS standing,
     collect(CASE WHEN now = 'Proposed' THEN s.id END) AS proposed
MATCH (p:Proposal {id: $proposal})-[:PROPOSES]->(r:Record)
WHERE r.id IN proposed OR (r.id IN standing AND $op = 'agree')
WITH standing, collect(r) AS rs
WITH standing, rs, [y IN rs | y.id] AS own
UNWIND rs AS r
MATCH path = (r)-[:HAS_PART|CITES|USES|CALLS|IMPORTS|BELONGS_TO*1..]->(back:Record)
WHERE (back = r OR (r)-[:SUPERSEDES]->(back))
  AND all(n IN nodes(path)[1..-1] WHERE n:Part OR n.id IN standing OR n.id IN own)
WITH r, back, [n IN nodes(path) WHERE n:Record | n.id] AS chain
WHERE back = r OR size(chain) > 2
WITH r, chain ORDER BY size(chain)
WITH r, head(collect(chain)) AS chain
RETURN r.id AS record, chain
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1])
