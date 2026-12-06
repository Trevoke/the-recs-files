// BR-20261203-31qg §1, §2: A proposed record belongs to one proposal
UNWIND $revised + $removed AS id
MATCH (r:Record {id: id})
OPTIONAL MATCH (q:Proposal)-[:PROPOSES]->(r)
WITH id, q WHERE q IS NULL OR q.id <> $proposal
RETURN id AS record, q.id AS proposal, q.title AS title
ORDER BY split(id, '-')[0], toInteger(split(id, '-')[1])
