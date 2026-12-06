// ADR-20261204-2p6t §Decision: Number each kind of record, and proposals, from a sequence of its own that the service draws
UNWIND $ids AS id
WITH DISTINCT id
OPTIONAL MATCH (r:Record {id: id})
OPTIONAL MATCH (q:Proposal {id: id})
WITH id, count(DISTINCT r) + count(DISTINCT q) AS n
WHERE n > 1
RETURN id AS record, n
ORDER BY record
