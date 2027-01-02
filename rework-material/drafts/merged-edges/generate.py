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
M,F=cur('BR-321'),cur('BR-300')
E,PR,ORD,WHEN=cur('DD-67'),cur('DD-68'),cur('BR-316'),cur('ADR-225')
o="#+TITLE: An edge is held once, and the agent puts right once what the service finds out of its form\n#+SOURCE_RECORD: ?moves\n\n"
end='\n'+[l for l in g(M)['record']['text'].splitlines() if l][-1]
b=suc('?moves',M,[
 (f'each moved as [[{WHEN} §Decision]] gives. ',f'each moved as [[{WHEN} §Decision]] gives. Where edges so moved come to be one edge, as [[{E}]] and [[{ORD}]] give an edge, the record holds it once. '),
 (end,end+"""

12. The one where two edges come to be one
Given step 2 of the use case `EX-5: Return a book` cites step 3 of `EX-3: Renew a loan` by one edge, and step 4 of `EX-3: Renew a loan` by another
  And Ola's proposal supersedes `EX-3: Renew a loan`, and moves both edges to step 5 of its successor
When Ola agrees to Ola's proposal
Then step 2 of `EX-5: Return a book` holds one edge to step 5 of the successor, and `EX-5: Return a book` takes no successor""")],
 {'CITES':[E,ORD]})
end=[l for l in g(F)['record']['text'].splitlines() if l][-5:]
end='\n'.join(end)
b+=suc('?file',F,[
 ('[[DD-64 §v3, §v5, §v6, §v8]]: ',f'[[DD-64 §v3, §v5, §v6, §v8]] or [[{PR} §v4]]: '),
 ('; or a [[UL-79][source record]] that names','; an edge given twice in one record; or a [[UL-79][source record]] that names'),
 (end,end+"""

5. The one where one record is given an edge twice
Given line 9 of Ola's proposal file proposals/renew.org, in the edges of the use case drafted as ?renew, reads ":CITES: EX-12 §1 from 2; EX-6 from 3; EX-12 §1 from 2"
When Ola sends the proposal
Then recs-db refuses the whole file and sends nothing, pointing at proposals/renew.org:9""")],
 {'CITES':[f'{PR} §v4']})
SEND,OUT,FORM,SET=cur('UC-310'),cur('UI-170'),cur('BR-309'),cur('BR-291')
line=lambda t,p:[l for l in t.splitlines() if l.startswith(p)][0]
t=g(SEND)['record']['text']
c1=line(t,'    2c1. ');v2=line(t,'var 2. ');r2=line(t,'- 2b1: ')
assert v2.count('at 2, 2a and 2b, and')==1
b+=suc('?send',SEND,[
 (c1,c1+f"""
2d. The service finds what it was sent out of its form, as [[{OUT} §8]] gives:
    2d1. The {A} puts right what recs-db's reply points at; back to 1.
        2d1a. The service finds it out of its form again: the {A} gives the {RK} recs-db's reply, as [[{OUT} §8]] gives; the use case fails."""),
 (v2,v2.replace('at 2, 2a and 2b, and','at 2, 2a, 2b and 2d, and')),
 (r2,r2+f'\n- 2d: [[{FORM}]]\n- 2d1: [[{SET}]]')],
 {'CITES':[f'{OUT} §8 from 2d',f'{FORM} from 2d',f'{SET} from 2d1',f'{OUT} §8 from 2d1a'],
  'USES':['UL-110 from 2d1','UL-110 from 2d1a','UL-144 from 2d1a']})
W={M:'?moves',F:'?file',SEND:'?send'};hd=[]
for l in b.split('\n'):
    if not l.startswith(':SUPERSEDES:'):
        for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
    hd.append(l)
o+='\n'.join(hd)+mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
