// ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
// DD-56 §v1: Retirement
UNWIND $retires AS x
WITH x WHERE x.reason IS NULL OR trim(x.reason) = ''
RETURN x.id AS record
ORDER BY Ordering.cypher(record)
