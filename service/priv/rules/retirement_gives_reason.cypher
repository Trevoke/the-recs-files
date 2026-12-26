// ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
// BR-229 §8: A file or object not wholly in its form is refused whole
// DD-65 §v1: Retirement
UNWIND $retires AS x
WITH x WHERE x.reason IS NULL OR trim(x.reason) = ''
RETURN x.id AS record
ORDER BY Ordering.cypher(record)
