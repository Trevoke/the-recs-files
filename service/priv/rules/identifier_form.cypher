MATCH (r:Record)
WHERE r.recorded_at = datetime($stamp)
  AND NOT r.id =~ ('^' + r.kind + '-[0-9]{8}-[0-9a-hjkmnp-tv-z]{4}$')
  AND NOT r.id =~ ('^' + r.kind + '-[1-9][0-9]*$')
RETURN r.id AS record, r.kind AS kind
ORDER BY record
