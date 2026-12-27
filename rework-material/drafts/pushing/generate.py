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
import sys
br='''Rule: The [[UL-110][agent]] pushes what it has recorded in the [[UL-118][system's]] version control, the merged [[UL-137][reification]] of a change and the copy of the [[UL-121][records store]] among it, only where the system's AGENTS.md says to push it or the [[UL-144][record keeper]] tells it to. Otherwise it says that it is not pushed, and waits to be told.

1. The one where AGENTS.md says nothing of pushing
Given the lending library's AGENTS.md does not say whether to push
When Ola's agent has merged the reification of `EX-13: Renew a loan`
Then the agent says that it is merged and not pushed, as [[?report]] gives, and pushes nothing

2. The one where Ola then says to push
Given Ola's agent said that the reification is merged and not pushed
When Ola tells it to push
Then the agent pushes it, and pushes the next change only once it is told again

3. The one where AGENTS.md says to push
Given the lending library's AGENTS.md says to push each merged change
When Ola's agent has merged the reification of `EX-13: Renew a loan`
Then the agent pushes it, and says so

4. The one where the copy of the records store is committed
Given the lending library's AGENTS.md says to push each merged change, and nothing of the copy of the records store
When Ola's agent has committed the copy, once `EX-13: Renew a loan` is [[UL-132][accepted]]
Then the agent says that the copy is committed and not pushed
'''
UC_240=cur('UC-240'); UC_281=cur('UC-281'); UC_269=cur('UC-269'); UI_111=cur('UI-111')
o='#+TITLE: The agent pushes only as AGENTS.md or the record keeper says\n#+SOURCE_RECORD: ?push\n\n'
o+=rec('?push','The agent pushes only as AGENTS.md or the record keeper says','BR',br,num)
o+=suc('?report',UI_111,[
 ("and where the reification checks are kept, for the record keeper. Say","and where the reification checks are kept, for the record keeper; and last, whether the merged reification is pushed. Say"),
 ("then 'Kept for you in: [the folder of the checks files].'\n","then 'Kept for you in: [the folder of the checks files].', then 'Merged, and not pushed: tell me when to push it.'\n"),
 ("1. Where the agent made no inference, say 'Inferred: nothing; one record settled each decision.'\n","1. Where the agent made no inference, say 'Inferred: nothing; one record settled each decision.'\n2. Where the system's AGENTS.md says to push it, say 'Merged and pushed.' in place of the last line.\n")])
o=o.replace('    Kept for you in: docs/trf/2026-12-11T22:30:10.735039770Z/','    Kept for you in: docs/trf/2026-12-11T22:30:10.735039770Z/\n    Merged, and not pushed: tell me when to push it.')
E_='\n\n** Technology and data variations' if '** Technology and data variations' in g(UC_240)['record']['text'] else '\n\n** Business rules'
o+=suc('?reify',UC_240,[
 ("9. The [[UL-110][agent]] merges the [[UL-137][reification]] of the change in the [[UL-118][system's]] version control.","9. The [[UL-110][agent]] merges the [[UL-137][reification]] of the change in the [[UL-118][system's]] version control, and does not push it."),
 ('11a. The [[UL-144][record keeper]] runs',"10c. No check finds anything wrong, and the [[UL-118][system's]] AGENTS.md says to push what is merged:\n    10c1. The [[UL-110][agent]] pushes it; continue at 11.\n11a. The [[UL-144][record keeper]] runs"),
 (E_,"\n11c. The [[UL-144][record keeper]] tells the [[UL-110][agent]] to push it:\n    11c1. The [[UL-110][agent]] pushes it; the use case succeeds."+E_),
 ('- 10: [[BR-247]]','- 9, 10c1, 11c1: [[?push]]\n- 10: [[BR-247]]')],
 {'CITES':['?push from 9','?push from 10c1','?push from 11c1'],'USES':['UL-118 from 10c','UL-110 from 10c1','UL-144 from 11c','UL-110 from 11c','UL-110 from 11c1']})
r=g(UC_281);line=[l for l in r['record']['text'].splitlines() if l.startswith('9. ')][0]
assert 'commits the copy, and tells the [[UL-144][record keeper]].' in line,line
o+=suc('?agree',UC_281,[('commits the copy, and tells the [[UL-144][record keeper]].','commits the copy, and tells the [[UL-144][record keeper]] so, and that it is not pushed.')]+([('\n- 5b1: ','\n- 9: [[?push]]\n- 5b1: ')] if '\n- 9: ' not in r['record']['text'] else [('\n- 9: ','\n- 9: [[?push]]; ')]),{'CITES':['?push from 9']})
r=g(UC_269);t=r['record']['text'];bl=[l for l in t.splitlines() if re.match(r'- [0-9a-z, ]+: ',l)];print(bl)
nine=[l for l in t.splitlines() if l.startswith('9. ')][0]
o+=suc('?start',UC_269,[(nine,nine[:-1]+', and does not push it.')]+[(bl[-1],bl[-1]+'\n- 9: [[?push]]') if not any(l.startswith('- 9: ') for l in bl) else ('\n- 9: ','\n- 9: [[?push]]; ')],{'CITES':['?push from 9']})
M={}
for i,h in((UC_240,'?reify'),(UC_281,'?agree'),(UC_269,'?start'),(UI_111,'?report')):
    for c in g(i+'/cited-by'):
        if c['from'] in(UC_240,UC_281,UC_269): continue
        M.setdefault(c['from'],{}).setdefault(c['rel'],[]).append(cit(i,c['sections'],c['section'])+f' to {h}'+S(c['sections']))
o=o.replace(UI_111+' from 11','?report from 11').replace('[['+UI_111+']]','[[?report]]')
for c,d in sorted(M.items()): o+=f"* Move {c} {g(c)['record']['title']}\n:PROPERTIES:\n"+''.join(f":{k}: {'; '.join(v)}\n" for k,v in d.items())+':END:\n\n'
open(sys.argv[1],'w').write(o.rstrip()+'\n')
