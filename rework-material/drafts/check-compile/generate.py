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
br='''Rule: The service starts whether or not the Lean its release pins, as [[ADR-213 §Decision]] gives, compiles the Lean file of each [[UL-133][standing]] data description, as [[IO-207]] gives it. One that no longer compiles stands as it did: the service names it to whoever asks which do not compile, as [[?reply]] gives, and refuses for it only a [[UL-73][proposal]], as [[BR-275]] gives.

1. The one where a newer release's Lean compiles one no more
Given the data description `EX-57: Loan id` compiled with the Lean of the release Ola's service was of
  And the Lean of a newer release does not compile it
When Ola starts the service of the newer release
Then the service starts, and `EX-57: Loan id` stands

2. The one where a proposal does not touch it
Given Ola's service runs with a Lean that does not compile the standing data description `EX-57: Loan id`
When Ola [[UL-130][proposes]] the business rule `EX-12: A loan renews twice` and a [[UL-50][successor]] of `EX-3: Renew a loan` that [[UL-129][cites]] it
Then the system proposes them, and says nothing of `EX-57: Loan id`

3. The one where a proposed data description rests on it
Given Ola's service runs with a Lean that does not compile the standing data description `EX-57: Loan id`
When Ola proposes the data description drafted as ?renewal, which imports `EX-57: Loan id`
Then the system refuses the proposal, as ?renewal does not compile either
'''
ui='''The reply recs-db gives when asked, with check compile, whether the [[UL-133][standing]] data descriptions compile with the Lean the service runs lists each that does not, one that another imports before the one that imports it, and otherwise in the order of their identifiers, as [[DD-63]] gives it: its [[UL-128][record name]], then what Lean says of it, each thing on a line of its own. Say 'Lean [version] does not compile [record name]:' and, for each thing Lean says, '  [line]:[column]: [what Lean says]'.

1. Where Lean compiles every standing data description, say 'Lean [version] compiles every standing data description.'
2. Where no data description stands, say 'No data description stands.'
3. What Lean says is given on one line: each line end in it, with the spaces and line ends around it, is written as one space.

The reply's exit status and stream are as [[IO-182]] gives: a data description that does not compile is something the check finds.

Under --json, the reply is as [[IO-179]] gives.

Each record name in it is written as [[SG-31]] gives.

Example:

    Lean 4.37.1 does not compile EX-57: Loan id:
      4:12: Unknown identifier `Natural`

Example, where Lean compiles every standing data description:

    Lean 4.37.1 compiles every standing data description.

Example, where no data description stands:

    No data description stands.
'''
ucx=f'''** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Trigger
The record keeper wants the recs-db and the service of the newer release their agent's skills are of.

** Minimal guarantee
Each standing record stands as it did, but for a record change the record keeper agrees to.

** Success guarantee
recs-db and the service are of the release the agent's skills are of, and the record keeper knows each standing data description its Lean does not compile.

** Stakeholders and interests
- i1. Record keeper – wants recs-db and the service to do what their {A[:-7]}[agent's]] skills say.
- i2. Record keeper – wants no [[UL-133][standing record]] changed by a newer release.
- i3. Record keeper – wants to know which of their [[UL-141][records]] the newer release's Lean does not compile before a [[UL-73][proposal]] is refused for one.

** Main success scenario
1. The {RK} asks the {A} for the recs-db and the service of the release the agent's skills are of.
2. The {A} [[UC-252][downloads both]].
3. The {RK} stops the service that runs, and [[?start][starts the one downloaded]].
4. The {A} asks the system whether the [[UL-133][standing]] data descriptions compile.
5. The system says that each does, as [[?reply]] gives.

** Extensions
4a. recs-db is called wrongly:
    4a1. The {A} gives the {RK} recs-db's reply, as [[UI-126]] gives; the use case fails.
4b. The service cannot be reached, or fails:
    4b1. The {A} gives the {RK} recs-db's reply, as [[UI-151]] gives; the use case fails.
5a. A [[UL-133][standing]] data description does not compile:
    5a1. The system names each that does not, with what Lean says of it, as [[?reply]] gives.
    5a2. The {A} [[UC-189][asks the record keeper]] whether to [[UL-136][supersede]] each with one that compiles.
    5a3. The {RK} [[UC-176][supersedes them]]; the use case succeeds.
        5a3a. The {RK} leaves one as it is: the use case succeeds.

** Technology and data variations
var 3. Where the service runs on another machine, the service is downloaded, stopped and started there.

** Business rules
- 3: [[?rule]]
'''.replace("[[UL-110][[agent's]]","[[UL-110][agent's]]")
UC_282=cur('UC-282')
o='#+TITLE: A newer Lean never stops the service, and recs-db names each standing data description it does not compile\n#+SOURCE_RECORD: ?rule\n\n'
o+=rec('?rule','A newer Lean never stops the service from starting','BR',br,num)
o+=rec('?reply','The reply that says which data descriptions Lean does not compile','UI',ui,lambda t:[('',t)])
o+=rec('?newer','Take the recs-db and the service of a newer release','UC',ucx,uc)
o+=suc('?start',UC_282,[('- 4: [[BR-263]]; ','- 4: [[?rule]]; [[BR-263]]; ')],{'CITES':['?rule from 4']})
o+=moves(UC_282,'?start')
open(sys.argv[1],'w').write(o.rstrip()+'\n')
