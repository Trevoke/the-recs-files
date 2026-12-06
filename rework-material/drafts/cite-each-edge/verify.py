import json,re,sys
D=sys.argv[1]
g=json.load(open('gen.json'))
L=lambda n: json.load(open(f'{D}/{n}.json'))
pe=L('partedges')
txt=open('proposal.org').read()
recs={}
for blk in re.split(r'(?m)^(?=\* )',txt):
    m=re.match(r'\* (\?\S+) ',blk)
    if m: recs[m.group(1)]=blk.split(':END:\n',1)[1]
H={i:'?'+i.lower() for i in g['set']}
drops=[('ADR-56','Context','ADR-65'),('ADR-62','Context','ADR-47')]
bad=[];ok=0
for e in pe:
    if e['id'] not in H or e['rel']!='CITES' or (e['id'],e['part'],e['to']) in drops: continue
    t=recs[H[e['id']]]; tgt='[['+H.get(e['to'],e['to'])
    k=e['part']; pre=e['id'].split('-')[0]
    if pre=='ADR':
        m=re.search(r'\*\* %s\n(.*?)(?=\n\*\* |\Z)'%k,t,re.S); seg=m.group(1)
    elif pre=='BR':
        m=re.search(r'(?ms)^%s\. The one where.*?(?=^\d+\. The one|\Z)'%k,t); seg=m.group(0)
    else:
        m=re.search(r'(?m)^\s*%s\. .*$'%re.escape(k),t); seg=m.group(0)
        b=re.search(r'\*\* Business rules\n(.*)',t,re.S)
        if b:
            for line in b.group(1).splitlines():
                mm=re.match(r'- (.+?): (.*)',line)
                if mm and k in [x.strip() for x in mm.group(1).split(',')]: seg+=' '+mm.group(2)
    if tgt+']' in seg or tgt+' ' in seg: ok+=1
    else: bad.append((e['id'],k,e['to']))
print('cited in own part:',ok,'not:',bad)
