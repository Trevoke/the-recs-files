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
ASK=cur('UC-189');V=cur('UI-126');SIX=[cur(x) for x in('UC-245','UC-277','UC-278','UC-279','UC-284','UC-289')]
W=dict(zip(SIX,('?stands','?abandon','?send','?changes','?newer','?agree')));W[ASK]='?ask'
br='''Rule: What the [[UL-141][records]], a run or a plain inference from them settles, the [[UL-110][agent]] settles itself and goes on, and says what it did and what settled it. A slip of its own it puts right once; where it is wrong again, it brings it to the [[UL-144][record keeper]]. What only the record keeper knows or may decide, it asks, as [[BR-219]] gives. What neither a run nor a source establishes, it rests nothing on, and says what it looked for. What is only likely is not settled. Where another record says what the agent does, that record holds; and nothing here lets it change a [[UL-133][standing record]], send anything out of the [[UL-118][system]], as [[BR-289]] gives of a push, or do what cannot be undone, unless the record keeper says so.

1. The one where the agent calls recs-db wrongly
Given Ola's agent called recs-db with an option it does not read, and recs-db said so, as [[UI-126]] gives
When the agent reads the reply
Then it makes the call again, put right, goes on, and tells Ola which call it put right

2. The one where the call put right is wrong too
Given the agent has put its call right once, and recs-db says again that it is wrong
When the agent reads the second reply
Then it gives Ola that reply and stops

3. The one where only Ola knows
Given the lending library's AGENTS.md names skills as its one [[UL-120][reification modality]]
  And a [[UL-141][record]] to [[UL-137][reify]] is about the library's website
When the agent comes to it
Then it asks Ola which reification modality the website belongs to, and names the one Ola gives in AGENTS.md

4. The one where nothing establishes a fact
Given a draft would rest on how many slips the desk's scanner reads in a minute, and neither a run nor a source says
When the agent has looked
Then the draft rests nothing on it, the [[UL-122][knowledge base]] gets no entry, and the agent tells Ola what it looked for

5. The one where two copies of the records store conflict
Given Ola's and Mara's committed copies of the [[UL-121][records store]] conflict as their work is brought together, and each is only a copy of what the service holds
When Ola's agent meets it
Then it takes either copy whole, and never parts of both, goes on, and tells Ola which it took

6. The one where the agent could guess
Given the records say that a loan renews twice, and not whether an overdue one renews at all, which most libraries refuse
When the work turns on it
Then the agent asks Ola, and does not take the likely answer for the library's

7. The one where the records settle it and the agent still may not
Given `EX-12: A loan renews twice` and a newer record of Ola's plainly contradict each other, and which one Ola means is clear from what Ola said
When the agent finds it
Then it tells Ola and offers a [[UL-50][successor]], and proposes none unless Ola says so
'''
br=br.replace('[[UI-126]]','[['+V+']]')
o='#+TITLE: The agent stops only for what it can\'t settle itself\n#+SOURCE_RECORD: ?settles\n\n'
b=rec('?settles',"The agent stops only for what it can't settle itself",'BR',br,num)
t=g(ASK)['record']['text'];x='** Business rules\n';assert x in t
b+=suc('?ask',ASK,[(x,x+'- 1: [[?settles]]\n')],{'CITES':['?settles from 1']})
for i in SIX:
    r=g(i);L=r['record']['text'].split('\n');n=[k for k,l in enumerate(L) if f'[[{V}]]' in l];assert len(n)==1
    k=n[0];a,c=L[k-1],L[k];assert 'called wrongly' in a,a
    ka,kc=re.match(r'\s*(\S+)\. ',a)[1],re.match(r'\s*(\S+)\. ',c)[1]
    drop=[cit(e['to'],e['sections'],e['from']) for e in r['cites'] if e['from'] in(ka,kc)]
    b+=suc(W[i],i,[(a+'\n'+c+'\n','')],{},drop)
hd=[]
for l in b.split('\n'):
    if l.startswith(':SUPERSEDES:'): hd.append(l);continue
    for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
    hd.append(l)
o+='\n'.join(hd)+mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
