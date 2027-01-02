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
    for rel in('CITES','USES','CALLS','IMPORTS'):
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
D,G,N=cur('DD-66'),cur('UC-302'),cur('UC-304')
P='[[UL-73][proposal]]'
o="#+TITLE: What the records say of a refused file, an unanswered sending, a closed proposal and an edge held twice\n#+SOURCE_RECORD: ?send\n\n"
line=lambda t,s:[l for l in t.splitlines() if l.startswith(s)][0]

t=g(N)['record']['text']
a1=line(t,'    1a1. ');c=line(t,'1c. ');r=line(t,'- 1a1: ')
FT,SL,ALR=cur('BR-309'),cur('BR-300'),cur('BR-310')
UI,SET=cur('UI-125'),cur('BR-291')
assert r==f'- 1a1: [[{FT}]]; [[{SL}]]; [[{ALR}]]',r
new1=f"""    1a1. The {A} puts right what recs-db's reply points at, as [[{UI}]] gives; back to 1.
        1a1a. recs-db refuses the file put right too: the {A} gives the {RK} recs-db's reply, as [[{UI}]] gives; the use case fails.
1b. recs-db refuses the file as one sent already:
    1b1. The {A} gives the {RK} recs-db's reply, as [[{UI}]] gives; the use case fails."""
ext=c.replace('and the service failed:','and the service could not be reached, or failed:');assert ext!=c
b=suc('?send',N,[(a1,new1),(c,ext),(r,f'- 1a: [[{FT}]]; [[{SL}]]\n- 1a1: [[{SET}]]\n- 1b: [[{ALR}]]')],
 {'CITES':[f'{FT} from 1a',f'{SL} from 1a',f'{SET} from 1a1',f'{ALR} from 1b',f'{UI} from 1a1a',f'{UI} from 1b1'],
  'USES':['UL-110 from 1a1a','UL-144 from 1a1a','UL-110 from 1b1','UL-144 from 1b1']},
 (f'{FT} from 1a1',f'{SL} from 1a1',f'{ALR} from 1a1','UL-144 from 1a1'))

t=g(G)['record']['text']
n6=line(t,'6a. ');b5=line(t,'- 5b1: ');c5=line(t,'- 5c1: ');ONCE,REF,SAID=cur('BR-202'),cur('UI-170'),cur('UI-91')
assert f'; [[{ONCE}]]' in b5
e5=f"""5f. The {P} is already [[UL-132][accepted]] or [[UL-140][abandoned]]:
    5f1. The system refuses the acceptance, as [[{REF}]] gives.
    5f2. The {A} tells the {RK} so, as [[{SAID}]] gives; the use case fails."""
b+=suc('?agree',G,[(n6,e5+'\n'+n6),(b5,b5.replace(f'; [[{ONCE}]]','')),(c5,c5+f'\n- 5f1: [[{ONCE}]]')],
 {'CITES':[f'{ONCE} from 5f1',f'{REF} from 5f1',f'{SAID} from 5f2'],
  'USES':['UL-73 from 5f','UL-132 from 5f','UL-140 from 5f','UL-110 from 5f2','UL-144 from 5f2']},(f'{ONCE} from 5b1',))

v3='  v3 : category = .ul → (edges.filter Edge.isBelongsTo).length = 1\n'
b+=suc('?proposed',D,[(v3,v3+'  /-- No edge is held twice. -/\n  v4 : edges.Nodup\n')])
W={N:'?send',G:'?agree',D:'?proposed'};hd=[]
for l in b.split('\n'):
    if not l.startswith(':SUPERSEDES:'):
        for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
    hd.append(l)
o+='\n'.join(hd)+mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
