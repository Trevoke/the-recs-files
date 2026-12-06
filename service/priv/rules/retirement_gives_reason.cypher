// ADR-20261204-15qf §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
// F-20261015-wxwj §1: A retired record gives its reason
UNWIND $retires AS x
WITH x WHERE x.reason IS NULL OR trim(x.reason) = ''
RETURN x.id AS record
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1])
