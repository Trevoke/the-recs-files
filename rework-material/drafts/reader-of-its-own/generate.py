# writes proposal.org from the records as they stand: python3 generate.py proposal.org
import json,re,urllib.request
import os
B=os.environ.get('SVC','http://127.0.0.1:4790')
g=lambda p:json.load(urllib.request.urlopen(B+'/records/'+p))
def cur(i):  # the record that stands in its place
    while g(i)['status']=='Superseded': i=min(g(i+'/lineage')['successors'],key=lambda x:x['depth'])['id']
    return i
S=lambda q:(' '+', '.join('§'+x for x in q)) if q else ''
def cit(to,q,f): return to+S(q)+(f' from {f}' if f else '')
def scan(t,where):
    U=[];C=[];K=[]
    for f,b in where(t):
        for m in re.finditer(r'\[\[([^\]\s]+)((?: §[^\]]+)?)\](?:\[([^\]]+)\])?\]',b):
            r=m[1]+m[2]+(f' from {f}' if f else '')
            L=U if m[1].startswith('UL-') else (K if m[3] else C)
            if r not in L:L.append(r)
    return C,U,K
def uc(t):
    o=[];sec=''
    for l in t.splitlines():
        if l.startswith('** '): sec=l[3:];continue
        if sec=='Stakeholders and interests' and (m:=re.match(r'- (i\d+)\. ',l)): o.append((m[1],l))
        elif sec=='Main success scenario' and (m:=re.match(r'(\d+)\. ',l)): o.append((m[1],l))
        elif sec=='Extensions' and (m:=re.match(r'\s*(\d+[a-z0-9]*)\. ',l)): o.append((m[1],l))
        elif sec=='Technology and data variations' and (m:=re.match(r"(var [^.]+)\. ",l)): o.append((m[1],l))
        elif sec=='Business rules' and (m:=re.match(r'- ([^:]+): ',l)): o+=[(k.strip(),l) for k in m[1].split(',')]
    return o
def num(t):
    p=re.split(r'\n(?=\d+\. )',t)
    return [('',p[0])]+[(re.match(r'\d+',x)[0],x) for x in p[1:]]
def rec(h,title,kind,text,where,sup='',extra=''):
    C,U,K=scan(text,where)
    if kind=='BR':
        w={x for x in C+U if ' from ' not in x};C=[x for x in C if ' from ' not in x or x.split(' from ')[0] not in w];U=[x for x in U if ' from ' not in x or x.split(' from ')[0] not in w]
    return f'* {h} {title}\n:PROPERTIES:\n:KIND: {kind}\n'+(f':SUPERSEDES: {sup}\n' if sup else '')+extra+''.join(f':{n}: {"; ".join(l)}\n' for n,l in(('CITES',C),('USES',U),('CALLS',K)) if l)+f':END:\n{text.strip()}\n\n'
def suc(h,i,edits,add={},drop=(),title=None):
    r=g(i);t=r['record']['text']
    for a,b in edits:
        assert t.count(a)==1,(i,a,t.count(a));t=t.replace(a,b)
    o=f"* {h} {title or r['record']['title']}\n:PROPERTIES:\n:KIND: {i.split('-')[0]}\n:SUPERSEDES: {i}\n"
    for rel in('CITES','USES','CALLS'):
        l=[cit(e['to'],e['sections'],e['from']) for e in r['cites'] if e['rel']==rel];l=[x for x in l if x not in drop]+[x for x in add.get(rel,[]) if x not in l]
        if l:o+=f":{rel}: {'; '.join(l)}\n"
    return o+f':END:\n{t.strip()}\n\n'
def moves(i,h,skip=()):
    M={}
    for c in g(i+'/cited-by'):
        if c['from'] not in skip: M.setdefault(c['from'],{}).setdefault(c['rel'],[]).append(cit(i,c['sections'],c['section'])+f' to {h}'+S(c['sections']))
    return ''.join(f"* Move {c} {g(c)['record']['title']}\n:PROPERTIES:\n"+''.join(f":{k}: {'; '.join(v)}\n" for k,v in d.items())+':END:\n\n' for c,d in sorted(M.items()))
A='[[UL-110][agent]]';RK='[[UL-144][record keeper]]'
def mv(pairs,skip=()):  # the moves of several records superseded together
    M={}
    for i,h in pairs:
        for c in g(i+'/cited-by'):
            if c['from'] not in skip: M.setdefault(c['from'],{}).setdefault(c['rel'],[]).append(cit(i,c['sections'],c['section'])+' to '+h+S(c['sections']))
    return ''.join(f"* Move {c} {g(c)['record']['title']}\n:PROPERTIES:\n"+''.join(f":{k}: {'; '.join(v)}\n" for k,v in d.items())+':END:\n\n' for c,d in sorted(M.items()))
import sys
BR=cur('BR-290');W,A=cur('ADR-206'),cur('ADR-175')
RS,RC,R,KB,_=[cur(x) for x in('UL-121','UL-103','UL-141','UL-122','UL-110')]
adr=f"""** Context
The service answers the reads its clients send it, as [[{A} §Consequences]] gives, and one of them is a read of the [[{RS}][records store]] with a Cypher query the client writes itself. How long such a query runs, and how much memory it takes, is known only by running it.

Relate 1.2.0 goes on running a query its client has given up, at a whole core and in whatever memory it asks for, until the process it runs in ends, as the [[{KB}][knowledge base]] gives under "relate serve goes on running a statement its client has given up, and only the end of its process ends it".

Such a query could be run by the =relate serve= that writes the records store, as [[{W} §Decision]] gives, which answers every other read and applies each [[{RC}][record change]]. Under the limits Relate has, none ends the query or bounds its memory. With that =relate serve= ended and started again where a query does not end, every other read and record change stops for it. Or each could be run by a =relate serve --read-only= of its own on the same records store, which takes no writer's lock and commits nothing, as the knowledge base gives under "relate serve --read-only lets a transaction delete and never commit it, beside the store's writer".
** Decision
We will run each read with Cypher in a =relate serve --read-only= of its own on the [[{RS}][records store]], started for that read under a limit on its memory and ended once the read is answered or its time is up, with a limit on how many run at once.
** Consequences
A query that would not end, or that asks for more memory than it is given, ends with its own process: no [[{RC}][record change]] waits for it, and no read but one with Cypher, which may wait for its turn. Nothing such a query writes stays, and the =relate serve= of [[{W} §Decision]] is still the one writer of the [[{RS}][records store]]. A read with Cypher finds the [[{R}][records]] as they were when its own Relate opened the records store.

Each read with Cypher takes longer by the start of a Relate, some 0.1 to 0.3 s on a records store of 1,574 records, and no other read does. A records store too large to open within the limit on memory answers no read with Cypher until the limit is raised; every other read goes on. The memory these reads take comes on top of what the service takes itself. The limit on memory is one the machine's operating system sets on a process; where it sets none, only its time bounds a query.
"""
def sec(t): return [(m[1],m[2]) for m in re.finditer(r'(?ms)^\*\* (\w+)\n(.*?)(?=^\*\* |\Z)',t)]
b=rec('?reader','Run each read with Cypher in a read-only Relate of its own','ADR',adr,sec)
b+=suc('?cypher',BR,[('It writes nothing, whatever the query says.\n','It writes nothing, whatever the query says, since it runs as [[?reader §Decision]] gives.\n')],{'CITES':['?reader §Decision']})
o="#+TITLE: Each read with Cypher runs in a read-only Relate of its own\n#+SOURCE_RECORD: ?reader\n\n"+b+moves(BR,'?cypher')
open(sys.argv[1],'w').write(o.rstrip()+'\n')
