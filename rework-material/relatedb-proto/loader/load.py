"""Build the Relate database from model.json, from scratch."""
import json, os, pathlib, re, shutil, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from rl import relate

HERE = pathlib.Path(__file__).parent
DB = HERE.parent / "db" / "use-cases.rl"
M = json.loads((HERE / "model.json").read_text())

for p in DB.parent.iterdir():
    (shutil.rmtree if p.is_dir() else os.remove)(p)
conn = relate.connect(str(DB))
cur = conn.cursor()
run = lambda q, **p: cur.execute(q, p)

def nonnull(d):
    return {k: v for k, v in d.items() if v not in (None, [], {})}

# ---------------------------------------------------------------- use cases
ucs = []
for u in M["use_cases"]:
    d = {k: v for k, v in u.items() if k not in ("field_cites", "trigger_cites")}
    d["search_text"] = "\n".join(str(v if isinstance(v, str) else " ".join(v)) for k, v in d.items() if k not in ("id", "goal_level"))
    ucs.append(nonnull(d))
for d in ucs:
    props = ", ".join(f"{k}: $d.{k}" for k in d)
    run(f"CREATE (:UseCase {{{props}}})", d=d)

LABEL = {"step": "Step", "extension": "Extension", "variation": "Variation"}
REL = {"step": "HAS_STEP", "extension": "HAS_EXTENSION", "variation": "HAS_VARIATION"}
items = []
for it in M["items"]:
    uid = f"{it['use_case']}/{it['where']} {it['key']}#{it['order']}"
    it["uid"] = uid
    items.append(it)
    d = nonnull(dict(uid=uid, use_case=it["use_case"], key=it["key"], order=it["order"], text=it["text"],
                     condition=it["condition"], note=it["note"]))
    props = ", ".join(f"{k}: $d.{k}" for k in d)
    run(f"MATCH (u:UseCase {{id: $d.use_case}}) CREATE (u)-[:{REL[it['where']]}]->(:{LABEL[it['where']]} {{{props}}})", d=d)

# structure inside a use case: an extension extends its step; a nested extension sits within its parent; a variation varies its step
by_uc = {}
for it in items:
    by_uc.setdefault(it["use_case"], []).append(it)
for uc, its in by_uc.items():
    steps = {i["key"]: i for i in its if i["where"] == "step"}
    exts = {i["key"]: i for i in its if i["where"] == "extension"}
    for i in its:
        k = i["key"]
        if i["where"] == "extension":
            parents = [p for p in exts if p != k and k.startswith(p)]
            if parents:
                run("MATCH (a:Extension {uid: $a}), (b:Extension {uid: $b}) CREATE (a)-[:WITHIN]->(b)", a=i["uid"], b=exts[max(parents, key=len)]["uid"])
            else:
                m = re.match(r"^(\d+)[a-z]$", k)
                if m and m.group(1) in steps:
                    run("MATCH (a:Extension {uid: $a}), (b:Step {uid: $b}) CREATE (a)-[:EXTENDS]->(b)", a=i["uid"], b=steps[m.group(1)]["uid"])
        if i["where"] == "variation" and k in steps:
            run("MATCH (a:Variation {uid: $a}), (b:Step {uid: $b}) CREATE (a)-[:VARIES]->(b)", a=i["uid"], b=steps[k]["uid"])

for c in M["calls"]:
    run("MATCH (a:UseCase {id: $a}), (b:UseCase {id: $b}) CREATE (a)-[:CALLS {at: $at}]->(b)", a=c["caller"], b=c["callee"], at=c["at"])

# ---------------------------------------------------------------- records
KIND_FIELDS = ("rule", "requirement", "measure", "reading", "lean", "format", "text", "notes")
for r in M["records"]:
    d = {k: v for k, v in r.items() if k != "label"}
    d["search_text"] = "\n".join([r.get(k) or "" for k in KIND_FIELDS] + r.get("questions", []))
    d = nonnull(d)
    props = ", ".join(f"{k}: $d.{k}" for k in d)
    run(f"CREATE (:Record:{r['label']} {{{props}}})", d=d)
for e in M["examples"]:
    d = nonnull(dict(e, search_text="\n".join([e["title"]] + e["given"] + e["when"] + e["then"])))
    rec = d.pop("record")
    props = ", ".join(f"{k}: $d.{k}" for k in d)
    run(f"MATCH (r:Record {{id: $rec}}) CREATE (r)-[:HAS_EXAMPLE]->(:Example {{{props}}})", d=d, rec=rec)
for v in M["violations"]:
    run("MATCH (r:DataDescription {id: $rec}) CREATE (r)-[:HAS_VIOLATION]->(:Violation {id: $id, what: $what, order: $order})",
        rec=v["record"], id=v["id"], what=v["what"], order=v["order"])
    if v["reported_with"]:
        run("MATCH (x:Violation {id: $id}), (m:Message {id: $m}) CREATE (x)-[:REPORTED_WITH]->(m)", id=v["id"], m=v["reported_with"])
for a, b in M["uses"]:
    run("MATCH (a:Record {id: $a}), (b:Record {id: $b}) CREATE (a)-[:USES]->(b)", a=a, b=b)
for a, b in M["describes"]:
    run("MATCH (a:Format {id: $a}), (b:Record {id: $b}) CREATE (a)-[:DESCRIBES]->(b)", a=a, b=b)

# ---------------------------------------------------------------- citations
missing = set()
recids = {r["id"] for r in M["records"]}
def cite(match, key, rid, **props):
    if rid not in recids:
        missing.add(rid); return
    ps = ", ".join(f"{k}: ${k}" for k in props)
    run(f"MATCH (x {match}), (r:Record {{id: $rid}}) CREATE (x)-[:CITES{(' {' + ps + '}') if ps else ''}]->(r)", key=key, rid=rid, **props)
for it in items:
    for rid in it["cites"]:
        cite("{uid: $key}", it["uid"], rid)
for u in M["use_cases"]:
    if u.get("trigger"):
        run("MATCH (u:UseCase {id: $id}) CREATE (u)-[:HAS_TRIGGER]->(:Trigger {use_case: $id, text: $t})", id=u["id"], t=u["trigger"])
        for rid in u.get("trigger_cites", []):
            if rid in recids:
                run("MATCH (t:Trigger {use_case: $id}), (r:Record {id: $rid}) CREATE (t)-[:CITES]->(r)", id=u["id"], rid=rid)
            else:
                missing.add(rid)
    for f, rids in u.get("field_cites", {}).items():
        for rid in rids:
            if rid in recids:
                run("MATCH (u:UseCase {id: $id}), (r:Record {id: $rid}) CREATE (u)-[:CITES {field: $f}]->(r)", id=u["id"], rid=rid, f=f)
# citations a record declares of its own (the use case and key that cite it), placed on that item where it exists
done = {(it["use_case"], it["key"], rid) for it in items for rid in it["cites"]}
for uc, key, rid in M["extra_cites"]:
    if (uc, key, rid) in done:
        continue
    tgt = [it for it in items if it["use_case"] == uc and it["key"] == key]
    if tgt:
        run("MATCH (x {uid: $u}), (r:Record {id: $rid}) CREATE (x)-[:CITES]->(r)", u=tgt[0]["uid"], rid=rid)
        tgt[0]["cites"].append(rid)
    else:
        run("MATCH (u:UseCase {id: $id}), (r:Record {id: $rid}) CREATE (u)-[:CITES {at: $k}]->(r)", id=uc, rid=rid, k=key)
    done.add((uc, key, rid))

# ---------------------------------------------------------------- full-text search
run("CREATE FULLTEXT INDEX recordSearch IF NOT EXISTS FOR (n:Record|Example) ON EACH [n.title, n.search_text]")
run("CREATE FULLTEXT INDEX useCaseSearch IF NOT EXISTS FOR (n:UseCase|Step|Extension|Variation|Trigger) ON EACH [n.title, n.text, n.search_text]")
conn.close()
print("built", DB, "; cited ids not among the records:", sorted(missing))
