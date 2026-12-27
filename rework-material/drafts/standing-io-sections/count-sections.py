import json,re,sys,glob,os
d=sys.argv[1]
LW=("rule","member","section","field","exit status")
tot=0; rows=[]
for f in sorted(glob.glob(d+"/IO-*.json")):
    j=json.load(open(f)); rid=j["record"]["id"]; t=j["record"]["text"]
    lines=t.split("\n"); out=[]; inblock=False; para_start=True; issues=[]
    # form checks
    paras=re.split(r"\n\s*\n",t)
    if not paras[1].startswith("Format: "): issues.append("no 'Format: ' second paragraph")
    if "\n" in paras[0].strip(): issues.append("decision is more than one line")
    entries=[]; cur=None; seen_example=False; prev_blank=True
    for ln in lines:
        if re.match(r"^\s*#\+begin_",ln,re.I): inblock=True; continue
        if re.match(r"^\s*#\+end_",ln,re.I): inblock=False; prev_blank=False; continue
        if inblock: continue
        if ln.strip()=="": prev_blank=True; cur=None; continue
        if prev_blank and ln.startswith("Example"): seen_example=True
        if seen_example: prev_blank=False; continue
        m=re.match(r"^Each (.+):$",ln)
        if prev_blank and m:
            cur=m.group(1)
            if cur not in LW: issues.append("list-word %r not a list-word"%cur)
            prev_blank=False; continue
        if cur and ln.startswith("- "):
            m2=re.match(r"^- (.+?): (.*)$",ln)
            if not m2: issues.append("entry without ': ' %r"%ln[:60]); continue
            keys=[k.strip() for k in re.split(r", (?![^\[]*\]\])",m2.group(1))]
            edges=re.findall(r"\[\[([A-Z]+-\d+(?: §[^\]]+)?)\]",m2.group(2))
            entries.append((cur,keys,edges))
        prev_blank=False
    keys=[k for e in entries for k in e[1]]
    dup=sorted({k for k in keys if keys.count(k)>1})
    worded=[k for k in keys if "[[" in k]
    nedges=sum(len(e[2]) for e in entries)
    tot+=len(keys)
    cb=[l.strip() for l in open(f.replace(".json",".citedby")) if l.strip()]
    print("%s: %d sections; lists: %s; dup keys: %s; keys from a uses edge: %s; edges from entries: %d; citers: %d; issues: %s"%(rid,len(keys),sorted({e[0] for e in entries}),dup,worded,nedges,len(cb),issues))
    print("   keys:", ", ".join(keys))
print("TOTAL sections", tot)
