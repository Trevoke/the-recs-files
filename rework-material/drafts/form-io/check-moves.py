import json,re,subprocess,sys
f=open(sys.argv[1]).read()
sup={}
for m in re.finditer(r'^\* (\?\S+) .*?\n:PROPERTIES:\n(.*?):END:',f,re.S|re.M):
    s=re.search(r'^:SUPERSEDES: (.*)$',m.group(2),re.M)
    if s:
        for i in s.group(1).split(', '): sup[i]=m.group(1)
needed=set()
for old in sup:
    out=subprocess.run(['./recs-db','--json','cited-by',old],cwd='recs_db',capture_output=True,text=True).stdout
    for e in json.loads(out):
        if e['from'] in sup: continue
        needed.add((e['from'],e['rel'],old,tuple(e['sections']),e['section']))
held=set()
for m in re.finditer(r'^\* Move (\S+) .*?\n:PROPERTIES:\n(.*?):END:',f,re.S|re.M):
    rec=m.group(1)
    for line in m.group(2).strip().split('\n'):
        rel,val=line[1:].split(': ',1)
        for c in val.split('; '):
            mm=re.match(r'(\S+)((?: §[^ ,]+,?)*)(?: from (.+?))? to (\S+)(?: §.*)?$',c)
            secs=tuple(x.strip().lstrip('§').rstrip(',') for x in mm.group(2).split() if x.strip())
            held.add((rec,rel,mm.group(1),secs,mm.group(3)))
print("superseded:",sup)
print("needed",len(needed),"held",len(held),"missing",len(needed-held),"extra",len(held-needed))
for x in sorted(needed-held): print("missing",x)
for x in sorted(held-needed): print("extra",x)
