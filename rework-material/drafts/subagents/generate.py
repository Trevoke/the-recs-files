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
br='''Rule: Where the [[UL-110][agent's]] harness lets it hand work to other agents, it has another agent, one that carried out no other [[UL-150][task]], carry out each task, one after the other, as [[BR-235]] gives, and another, one that carried out none of the work, make each [[UL-152][reification review]], when [[BR-243]] gives; it plans, takes in what each reports, and asks the [[UL-144][record keeper]] what neither one [[UL-141][record]] nor records put together settle. Where the harness does not, the agent carries out each task and makes each reification review itself.

1. The one where an epic is carried out by several agents
Given the [[UL-148][epic]] in which a borrower renews a loan, for `EX-13: Renew a loan`, holds one [[UL-149][user story]] of two tasks
  And the harness of Ola's agent lets it hand work to other agents
When Ola's agent has the epic carried out
Then one agent carries out the first task and another its reification review, then a third the second task and a fourth its review
  And two more, neither of which carried out a task, make the user story's review and the epic's

2. The one where one agent would carry out the whole epic
Given the harness of Ola's agent lets it hand work to other agents
When Ola's agent hands the epic's two tasks to one agent
Then it breaks the rule, as the second task goes to an agent that carried out the first

3. The one where the reviewer carried out the work
Given another agent has carried out the first task
When Ola's agent has that agent make the task's reification review
Then it breaks the rule, as the review goes to the agent whose work it reads

4. The one where a task's agent meets a question
Given the agent that carries out the second task finds a decision that neither one record nor records put together settle
When it reports so
Then Ola's agent asks Ola, and the task waits

5. The one where the harness hands no work over
Given the harness of Mara's agent has no way to hand work to another agent
When Mara's agent carries out the epic
Then it carries out each task itself, and makes each reification review itself
'''
o='#+TITLE: Each task of an epic is carried out by an agent of its own, and reviewed by another\n#+SOURCE_RECORD: ?own\n\n'
o+=rec('?own','Each task has an agent of its own, and each review another','BR',br,num)
N=cur('UC-240')
o+=suc('?reify',N,[('\n\n** Business rules',"\n\n** Technology and data variations\nvar 8. The [[UL-110][agent's]] harness hands no work to another agent: the agent carries out each [[UL-150][task]] itself.\n\n** Business rules"),('8. The [[UL-110][agent]] carries out the plan in the','8. Another [[UL-110][agent]], one for each [[UL-150][task]], carries out the plan in the'),('- 8: [[BR-237]];','- 8: [[?own]]; [[BR-237]];')],{'CITES':['?own from 8'],'USES':['UL-150 from 8','UL-110 from var 8','UL-150 from var 8']})
o+=moves(N,'?reify')
open(sys.argv[1],'w').write(o.rstrip()+'\n')
