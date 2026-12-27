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
# finds each standing record that says "term", as the records stand when it is run
KINDS='UC BR UI SG IO DD PERF UL BC ADR'.split()
def standing():
    o=[]
    for k in KINDS:
        s=json.dumps(json.load(urllib.request.urlopen(B+'/projections/'+k)))
        o+=sorted(set(re.findall(rf'"id":\s*"({k}-\d+)"',s)),key=lambda x:int(x.split('-')[1]))
    return o
TERM=cur('UL-15');WORD=re.compile(r'(?<![\w"?-])(?<!UL )[Tt]erm(?=s?(?!\w))')
BY_HAND=[ # sentences the bare word would read wrongly in
 ('needs a [['+TERM+'][UL term]] the ubiquitous language does not define:','needs a new [['+TERM+'][UL term]]:'),
 ('candidate words built from UL terms the ubiquitous language already defines','candidate words built from UL terms'),
 ('The edge names EX-36, a noun UL term whose second sense','The edge names EX-36, a UL term, whose second sense'),
]
def reword(t):
    o=[];lean=False
    for l in t.split('\n'):
        if l.lower().startswith('#+begin_src'): lean=True
        elif l.lower().startswith('#+end_src'): lean=False
        o.append(l if lean and '/--' not in l else WORD.sub('UL term',l))
    t='\n'.join(o)
    for a,b in BY_HAND: t=t.replace(a,b)
    return t
def slug(t,seen):
    w=re.sub(r"[^a-z0-9 ]",'',t.lower().replace('-',' ').replace("'",'')).split()
    n=4
    while (h:='?'+'-'.join(w[:n])) in seen: n+=1
    seen.add(h);return h
R={i:g(i) for i in standing()};W={TERM:'?ul-term'};seen={'?ul-term'};N={}
for i,r in R.items():
    if i==TERM: continue
    t=r['record']['text'];n=reword(t);ti=WORD.sub('UL term',r['record']['title'])
    if n!=t or ti!=r['record']['title']: N[i]=(n,ti);W[i]=slug(ti,seen)
def keys(i,t):  # the key of the section a record's first plain use of the word is in
    k=i.split('-')[0]
    return {'UC':uc,'BR':num}.get(k,lambda t:[('',t)])(t)
b='* ?ul-term Ubiquitous language term\n:PROPERTIES:\n:KIND: UL\n:SUPERSEDES: '+TERM+'\n:BELONGS_TO: '+[c['to'] for c in R[TERM]['cites'] if c['rel']=='BELONGS_TO'][0]+'\n:END:\n'+R[TERM]['record']['text'].strip()+' Its short form is UL term.\n\n'
added=[]
for i,(t,ti) in N.items():
    r=R[i];E=r['cites'];new=[]
    if not any(c['to']==TERM for c in E):  # it said the word with no edge: it takes one
        m=re.search(r'UL terms?',t)
        if m:
            f=''
            for k,x in keys(i,t):
                if 'UL term' in x: f=k;break
            t=t[:m.start()]+f'[[{TERM}][{m[0]}]]'+t[m.end():];new=[TERM+(f' from {f}' if f else '')];added.append(i)
    b+=f"* {W[i]} {ti}\n:PROPERTIES:\n:KIND: {i.split('-')[0]}\n:SUPERSEDES: {i}\n"
    for rel in('BELONGS_TO','CITES','USES','CALLS','IMPORTS'):
        l=[cit(e['to'],e['sections'],e['from']) for e in E if e['rel']==rel]+(new if rel=='USES' else [])
        if l:b+=f":{rel}: {'; '.join(l)}\n"
    b+=f':END:\n{t.strip()}\n\n'
hd=[];P=re.compile(r'(?<![\w-])('+'|'.join(sorted(W,key=len,reverse=True))+r')(?!\d)')
for l in b.split('\n'): hd.append(l if l.startswith(':SUPERSEDES:') else P.sub(lambda m:W[m[1]],l))
o='#+TITLE: Term is renamed Ubiquitous language term, and each record that says it says UL term\n#+SOURCE_RECORD: ?ul-term\n\n'+'\n'.join(hd)+mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
if len(sys.argv)>2:
    print(len(N)+1,'successors;',len(re.findall(r'(?m)^\* Move ',o)),'records with moves; edge added:',added)
    for i,(n,ti) in N.items():
        if ti!=R[i]['record']['title']: print('TITLE',i,len(ti),ti)
        for x,y in zip(R[i]['record']['text'].split('\n'),n.split('\n')):
            if x!=y: print(i,'|',re.sub(r'\[\[[^\]]*\]\[([^\]]*)\]\]',r'\1',y)[:210])
