// ADR-107 §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
// DD-39 §v1: A retirement is the identifier of a record a proposal would retire, and the reason
UNWIND $retires AS x
WITH x WHERE x.reason IS NULL OR trim(x.reason) = ''
RETURN x.id AS record
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1])
