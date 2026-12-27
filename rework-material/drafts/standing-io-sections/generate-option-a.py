import json,re,sys,glob
D=sys.argv[1]; OUT=sys.argv[2]
SET="IO-126 IO-143 IO-147 IO-156 IO-157 IO-158 IO-159 IO-160 IO-161 IO-162 IO-164 IO-165 IO-167 IO-168 IO-169 IO-170 IO-171 IO-176".split()
H={i:"?"+i.lower() for i in SET}
LW=("rule","member","section","field","exit status")
def norm(k):
    m=re.fullmatch(r"(.*)\[\[[A-Z]+-\d+\]\[([^\]]+)\]\](.*)",k)
    return (m.group(1)+m.group(2)+m.group(3)) if m else k
def entries(t):
    out=[]; inblock=False; cur=None; seen=False; pb=True
    for ln in t.split("\n"):
        if re.match(r"^\s*#\+begin_",ln,re.I): inblock=True; continue
        if re.match(r"^\s*#\+end_",ln,re.I): inblock=False; pb=False; continue
        if inblock: continue
        if ln.strip()=="": pb=True; cur=None; continue
        if pb and ln.startswith("Example"): seen=True
        if seen: pb=False; continue
        m=re.match(r"^Each (.+):$",ln)
        if pb and m and m.group(1) in LW: cur=m.group(1); pb=False; continue
        if cur and ln.startswith("- "):
            m2=re.match(r"^- (.+?): (.*)$",ln)
            keys=[norm(k.strip()) for k in re.split(r", (?![^\[]*\]\])",m2.group(1))]
            out.append((keys,m2.group(0)))
        pb=False
    return out
def cite(to,secs,frm=None):
    s=to+(" "+", ".join("§"+x for x in secs) if secs else "")
    return s+(" from "+frm if frm else "")
recs=[]; spaced=[]; multi=[]
for i in SET:
    j=json.load(open(f"{D}/{i}.json")); t=j["record"]["text"]; title=None
    title=[c for c in [j.get("record",{}).get("title")] if c]
    recs.append((i,j))
def title_of(j):
    for k in ("title",):
        if j["record"].get(k): return j["record"][k]
    return None
# titles from projection file
T={}
for l in open(f"{D}/../titles.txt"):
    a,b=l.rstrip("\n").split(": ",1); T[a]=b
L=[]
L.append("#+TITLE: The standing I/O records take successors, their text as accepted, so that each entry key of their lists is a section, as IO-143 §Section gives (candidate)")
L.append("#+SOURCE_RECORD: ?io-143")
L.append("")
rows=[]
for i,j in recs:
    t=j["record"]["text"]; ents=entries(t)
    # text: co-superseded identifiers -> handles
    nt=re.sub(r"\[\[(IO-\d+)(?=[\] ])",lambda m:"[["+H.get(m.group(1),m.group(1)),t)
    by={}
    for e in j["cites"]:
        rel=e["rel"]; to=H.get(e["to"],e["to"]); secs=e["sections"]
        # from: the one entry whose text holds every bracket of this edge
        pat="[["+e["to"]+("" if not secs else " "+", ".join("§"+s for s in secs))
        pat2=pat+("]" if True else "")
        holders=[k for k,line in ents if (pat+"]") in line]
        total=t.count(pat+"]")
        frm=None
        if holders and total==len(holders) and len(holders)==1:
            keys=holders[0]
            if len(keys)>1: multi.append((i,e["to"],keys))
            elif " " in keys[0]: spaced.append((i,e["to"],keys[0]))
            else: frm=keys[0]
        by.setdefault(rel,[]).append(cite(to,secs,frm))
    L.append(f"* {H[i]} {T[i]}")
    L.append(":PROPERTIES:"); L.append(":KIND: IO"); L.append(f":SUPERSEDES: {i}")
    for rel in ("CITES","USES"):
        if rel in by:
            seen=[]; [seen.append(x) for x in by[rel] if x not in seen]
            L.append(f":{rel}: "+"; ".join(seen))
    L.append(":END:"); L.append(nt.rstrip("\n")); L.append("")
    rows.append((i,[k for ks,_ in ents for k in ks]))
# moves
CAND={("UC-220","4"):"§epics, §epic-checks",("UC-220","5"):"§epic, §story-checks",("UC-220","6"):"§story",("UC-220","7"):"§task",("UC-220","3a1"):"§inferences",("UC-220","8b1"):"§inferences",("UI-110","IO-171"):"§version",("UI-108","IO-170"):"§file, §first, §last"}
for f in sorted(glob.glob(f"{D}/c/*.json")):
    j=json.load(open(f)); rid=j["record"]["id"]; by={}
    for e in j["cites"]:
        if e["to"] not in SET: continue
        c=CAND.get((rid,e["from"])) if e["to"]=="IO-176" else CAND.get((rid,e["to"]))
        mv=cite(e["to"],e["sections"],e["from"])+" to "+H[e["to"]]+(" "+c if c else "")
        by.setdefault(e["rel"],[]).append(mv)
    if not by: continue
    L.append(f"* Move {rid} {T.get(rid,'?')}"); L.append(":PROPERTIES:")
    for rel,v in by.items(): L.append(f":{rel}: "+"; ".join(v))
    L.append(":END:")
open(OUT,"w").write("\n".join(L)+"\n")
print("records",len(recs),"sections",sum(len(r[1]) for r in rows))
for r in rows: print(r[0],len(r[1]),", ".join(r[1]))
print("edge from an entry of several keys (no from):",multi)
print("edge from a key with a space (no from):",spaced)
