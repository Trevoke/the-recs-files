import relate, sys
db = relate.connect(sys.argv[1]); c = db.cursor()
def q(s, **p):
    c.execute(s, p) if p else c.execute(s); return c.fetchall()
for u in q("MATCH (u:UseCase) RETURN u ORDER BY u.id"):
    u = u['u']; props = u if isinstance(u, dict) else getattr(u,'properties',u)
    print("="*80)
    for k,v in (props.items() if hasattr(props,'items') else []):
        if k!='search_text': print(f"{k}: {v}")
    uid = props['id']
    for r in q(f"MATCH (u:UseCase {{id:'{uid}'}})-[:HAS_TRIGGER]->(t) RETURN t.text AS t"): print("TRIGGER-NODE:", r['t'])
    print("-- steps")
    for r in q(f"MATCH (u:UseCase {{id:'{uid}'}})-[:HAS_STEP]->(s) RETURN s.key AS k, s.text AS t, s.note AS n ORDER BY s.order"): print(f"  {r['k']}. {r['t']}" + (f"  [note: {r['n']}]" if r['n'] else ""))
    print("-- extensions")
    for r in q(f"MATCH (u:UseCase {{id:'{uid}'}})-[:HAS_EXTENSION]->(e) OPTIONAL MATCH (e)-[:EXTENDS]->(s:Step) OPTIONAL MATCH (e)-[:WITHIN]->(p:Extension) RETURN e.order AS o, e.key AS k, e.condition AS c, e.text AS t, e.note AS n, collect(DISTINCT s.key) AS at, collect(DISTINCT p.key) AS within ORDER BY o"): print(f"  {r['k']} [at {r['at']} within {r['within']}] COND: {r['c']} || {r['t']}" + (f" [note: {r['n']}]" if r['n'] else ""))
    print("-- variations")
    for r in q(f"MATCH (u:UseCase {{id:'{uid}'}})-[:HAS_VARIATION]->(v) OPTIONAL MATCH (v)-[:VARIES]->(s) RETURN v.order AS o, v.key AS k, v.text AS t, collect(s.key) AS at ORDER BY o"): print(f"  {r['k']} [at {r['at']}] {r['t']}")
    print("-- calls")
    for r in q(f"MATCH (u:UseCase {{id:'{uid}'}})-[:CALLS]->(o) RETURN o.id AS o"): print("  ->", r['o'])
