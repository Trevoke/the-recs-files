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
br='''Rule: As soon as a draft uses a word in a second meaning within one bounded context, a meaning in which no [[UL-133][standing record]] uses it there while one uses it in another, and a reader could take the one for the other, the [[UL-110][agent]] shows the [[UL-144][record keeper]] each meaning the word has there, with a [[UL-141][record]] that uses it so, and asks whether the word may keep them all or something is to be done. No rule settles it in their place.

1. The one where a word takes a second meaning
Given a standing record of `EX-2: Lending` says that a loan is due on its last day
When Ola's agent drafts for that bounded context a record that says a fine is due, for a fine that is owed
Then the agent shows Ola both meanings of due, each with the record that uses it so, and asks whether the word may keep both

2. The one where it takes a third
Given standing records of `EX-2: Lending` use due of a loan's last day and of a fine that is owed, as Ola let them
When Ola's agent drafts a record that says a book is due, for one the library expects from the printer
Then the agent shows Ola all three meanings, and asks again

3. The one where both meanings stand already
Given standing records of `EX-2: Lending` use due of a loan's last day and of a fine that is owed, as Ola let them
When Ola's agent drafts another record that says a fine is due
Then the agent does not ask, as the word takes no new meaning

4. The one where the other meaning is in another bounded context
Given a standing record of `EX-2: Lending` says that a loan is due on its last day
When Ola's agent drafts for another bounded context a record that says a payment is due
Then the agent does not ask, as a word means what it means within its bounded context

5. The one where no reader takes the one for the other
Given a standing record of `EX-2: Lending` says that a borrower takes a book home
When Ola's agent drafts a record that says a payment takes ten seconds
Then the agent does not ask
'''
UC_272=cur('UC-272')
o='#+TITLE: The agent asks when a word takes a second meaning\n#+SOURCE_RECORD: ?second\n\n'
o+=rec('?second','The agent asks when a word takes a second meaning','BR',br,num)
ext='''2e. The draft uses a word in a second meaning within one bounded context:
    2e1. The [[UL-110][agent]] [[UC-189][asks the record keeper]] whether the word may keep each meaning it has there.
    2e2. The [[UL-144][record keeper]] lets it keep them; back to 2.
        2e2a. The [[UL-144][record keeper]] gives one meaning another word: back to 2, the draft saying that word, with a [[UL-50][successor]] for each [[UL-133][standing record]] that uses the first word in that meaning.
'''
o+=suc('?draft',UC_272,[('\n\n** Technology and data variations','\n'+ext.rstrip()+'\n\n** Technology and data variations'),('- 2c: [[BR-215]]','- 2c: [[BR-215]]\n- 2e, 2e1: [[?second]]')],{'CITES':['?second from 2e','?second from 2e1'],'USES':['UL-110 from 2e1','UL-144 from 2e2','UL-144 from 2e2a','UL-50 from 2e2a','UL-133 from 2e2a'],'CALLS':['UC-189 from 2e1']})
o+=moves(UC_272,'?draft')
open(sys.argv[1],'w').write(o.rstrip()+'\n')
