"""Check the database against the generator's in-memory graph, then run sample queries."""
import collections, json, pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import transform as X          # rebuilds the model from the generator, in memory
from rl import relate

G = X.G
DB = pathlib.Path(__file__).parent.parent / "db" / "use-cases.rl"
conn = relate.connect(str(DB))
cur = conn.cursor()
def q(s, **p):
    cur.execute(s, p)
    return cur.fetchall()

print("== nodes by label")
for r in q("MATCH (n) UNWIND labels(n) AS l RETURN l, count(*) AS c ORDER BY l"):
    print(f"  {r['l']:24} {r['c']}")
print("== relationships by type")
for r in q("MATCH ()-[r]->() RETURN type(r) AS t, count(*) AS c ORDER BY t"):
    print(f"  {r['t']:24} {r['c']}")

print("== against the generator")
kinds = collections.Counter(v["kind"] for v in G.recs.values())
db_kinds = {r["k"]: r["c"] for r in q("MATCH (n:Record) RETURN n.kind AS k, count(*) AS c")}
print("  use cases:", len(G.hubs), "in memory;", q("MATCH (u:UseCase) RETURN count(u) AS c")[0]["c"], "in db")
print("  records by kind:", dict(kinds), "in memory;", db_kinds, "in db")
print("  calls:", len(G.calls), "in memory;", q("MATCH ()-[c:CALLS]->() RETURN count(c) AS c")[0]["c"], "in db")
print("  examples:", sum(len(v["src"].get("examples") or []) for v in G.recs.values()), "in memory;", q("MATCH (e:Example) RETURN count(e) AS c")[0]["c"], "in db")
print("  violations:", sum(len(v["src"].get("violations") or []) for v in G.recs.values()), "in memory;", q("MATCH (v:Violation) RETURN count(v) AS c")[0]["c"], "in db")
print("  use-case changes:", len(G.uc_changes), "in memory, merged with the drafts' and the user workflows' own items into",
      q("MATCH (x) WHERE x:Step OR x:Extension OR x:Variation RETURN count(x) AS c")[0]["c"], "steps, extensions and variations")
# record -> record: the generator's `uses` (uses, violations' messages, a format's data description)
mem_uses = {(X.RID[a], X.RID[b]) for a, bs in G.uses.items() for b in bs}
db_uses = {(r["a"], r["b"]) for r in q("MATCH (a:Record)-[:USES|DESCRIBES]->(b:Record) RETURN a.id AS a, b.id AS b")}
db_uses |= {(r["a"], r["b"]) for r in q("MATCH (a:DataDescription)-[:HAS_VIOLATION]->(:Violation)-[:REPORTED_WITH]->(b:Message) RETURN a.id AS a, b.id AS b")}
print("  record-to-record links:", len(mem_uses), "in memory;", len(db_uses), "in db; missing", sorted(mem_uses - db_uses)[:10], "; extra", len(db_uses - mem_uses))
# use case -> record: the generator's direct citations
mem_direct = {(X.UC_ID[h.split("-", 1)[1]], X.RID[r]) for r, hs in G.direct.items() for h in hs}
db_direct = {(r["u"], r["r"]) for r in q("""
    MATCH (u:UseCase)-[:HAS_STEP|HAS_EXTENSION|HAS_VARIATION|HAS_TRIGGER]->()-[:CITES]->(r:Record) RETURN u.id AS u, r.id AS r
    UNION MATCH (u:UseCase)-[:CITES]->(r:Record) RETURN u.id AS u, r.id AS r""")}
lost = sorted(mem_direct - db_direct)
print("  use case -> record citations:", len(mem_direct), "in memory;", len(db_direct), "in db;", len(lost), "of memory's not in db;", len(db_direct - mem_direct), "new in db")
for u, r in lost:
    print("     lost:", u, r)
unreached = q("MATCH (r:Record) WHERE NOT ()-[:CITES]->(r) AND NOT ()-[:USES|DESCRIBES|REPORTED_WITH]->(r) RETURN r.id AS id ORDER BY id")
print("  records nothing cites or uses:", [r["id"] for r in unreached])

print("\n== Q1: a use case's steps, extensions and variations, with what each cites")
for r in q("""MATCH (u:UseCase {id: 'consult-a-resident-planner'})-[h:HAS_STEP|HAS_EXTENSION|HAS_VARIATION]->(x)
              OPTIONAL MATCH (x)-[:CITES]->(rec:Record)
              WITH x, type(h) AS kind, collect(rec.id) AS cites ORDER BY x.order
              RETURN kind, x.key AS key, substring(x.text, 0, 70) AS text, cites"""):
    print(f"  {r['kind'][4:]:9} {r['key']:5} {r['text']:72} {r['cites']}")

print("\n== Q2: a record and every use case that reaches it (cited directly, or through records that use it)")
for r in q("""MATCH (rec:Record {id: 'IO-6'})
              MATCH (u:UseCase)-[:HAS_STEP|HAS_EXTENSION|HAS_VARIATION|HAS_TRIGGER]->(x)-[:CITES]->(c:Record)-[:USES|DESCRIBES*0..2]->(rec)
              RETURN rec.id AS id, rec.title AS title, u.title AS use_case, collect(DISTINCT coalesce(x.key, 'trigger')) AS at,
                     collect(DISTINCT CASE WHEN c.id = rec.id THEN null ELSE c.id END) AS via
              ORDER BY use_case"""):
    print(f"  {r['id']} {r['title'][:40]} <- {r['use_case']} at {r['at']}{('  via ' + ', '.join(r['via'])) if r['via'] else ''}")

print("\n== Q3: full-text search 'fallback' over records and examples")
for r in q("""CALL db.index.fulltext.queryNodes('recordSearch', 'fallback') YIELD node, score
              RETURN coalesce(node.id, '') AS id, labels(node) AS labels, node.title AS title, score LIMIT 8"""):
    print(f"  {r['score']:.3f} {r['id']:10} {[l for l in r['labels'] if l != 'Record']} {r['title'][:70]}")
print("== Q3b: full-text search 'interrupt' over use cases and their items")
for r in q("""CALL db.index.fulltext.queryNodes('useCaseSearch', 'interrupt') YIELD node, score
              OPTIONAL MATCH (u:UseCase)-[:HAS_STEP|HAS_EXTENSION|HAS_VARIATION|HAS_TRIGGER]->(node)
              RETURN labels(node) AS labels, coalesce(node.title, u.title) AS use_case, node.key AS key, score LIMIT 8"""):
    print(f"  {r['score']:.3f} {r['labels']} {r['use_case']} {r['key'] or ''}")
conn.close()
