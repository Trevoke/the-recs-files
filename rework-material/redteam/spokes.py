import relate, sys, re, collections
db = relate.connect(sys.argv[1]); c = db.cursor()
def q(s): c.execute(s); return c.fetchall()
recs = {r['id']: r for r in q("MATCH (r:Record) RETURN r.id AS id, labels(r) AS l, r.title AS title, r.kind AS kind")}
print("sample ids", collections.Counter(re.sub(r'[\d]+|-[0-9a-z]{4}$','N',i) for i in recs).most_common(8))
for lab in ['BusinessRule','DataDescription','Format','Message','PerformanceRequirement']:
    r = q(f"MATCH (r:{lab}) RETURN r.id AS id, r.kind AS kind, r.title AS t LIMIT 2"); print(lab, r)
# codes in text vs CITES edges
code = re.compile(r"\b(?:BR|DD|IO|UI|PERF)-[0-9a-z]+\b")
nodes = q("MATCH (n) WHERE n:Step OR n:Extension OR n:Variation OR n:Trigger RETURN coalesce(n.uid, n.use_case) AS uid, labels(n) AS l, n.text AS t")
cites = collections.defaultdict(set)
for r in q("MATCH (n)-[:CITES]->(r:Record) RETURN coalesce(n.uid, n.use_case) AS uid, labels(n) AS l, r.id AS rid"): cites[(r['uid'],r['l'][0])].add(r['rid'])
missing_node=set(); uncited=0; extra=0; total=0
for n in nodes:
    t = n['t'] or ''
    found = set(code.findall(t))
    # expand ranges "BR-6 to BR-9"
    for a,b in re.findall(r"BR-(\d+) to BR-(\d+)", t):
        found |= {f"BR-{i}" for i in range(int(a), int(b)+1)}
    total += len(found)
    have = cites[(n['uid'], n['l'][0])]
    for f in found:
        if f not in recs: missing_node.add(f)
        elif f not in have: uncited+=1
    extra += len(have - found)
print("codes in use-case text:", total, "| not a node:", sorted(missing_node)[:40], len(missing_node), "| node exists but no CITES edge:", uncited, "| CITES edges not in text:", extra)
r = q("MATCH (r:Record) WHERE NOT ()-[:CITES]->(r) AND NOT ()-[:USES]->(r) AND NOT ()-[:DESCRIBES]->(r) AND NOT ()-[:REPORTED_WITH]->(r) RETURN labels(r)[1] AS l, count(*) AS n, collect(r.id)[0..6] AS ids")
print("records no use case or record reaches:", r)
r = q("MATCH (r:Record) WHERE NOT ()-[:CITES]->(r) RETURN labels(r)[1] AS l, count(*) AS n")
print("records no use-case node CITES directly:", r)
# messages: are message texts quoted inside use-case text?
msgs = q("MATCH (m:Message) RETURN m.id AS id, m.text AS t")
hits=[]
for m in msgs:
    if m['t'] and len(m['t'])>25:
        frag = m['t'][:25]
        for n in nodes:
            if frag in (n['t'] or ''): hits.append((m['id'], n['uid']))
print("message texts quoted in use case text:", hits[:5], len(hits))
