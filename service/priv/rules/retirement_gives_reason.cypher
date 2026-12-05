// ADR-20261204-15qf §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
// BR-20261203-kn0t §3: Only a proposed or an accepted record changes status
UNWIND $retires AS x
WITH x WHERE x.reason IS NULL OR trim(x.reason) = ''
RETURN x.id AS record
ORDER BY split(record, '-')[0], toInteger(split(record, '-')[1])
