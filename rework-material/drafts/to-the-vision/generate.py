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
IO=cur('IO-205');DR=cur('UC-287');LEADS=cur('BR-274')
br="""Rule: Each interest in a [[UL-133][standing]] use case serves the vision: what the stakeholder wants is part of what the vision's one sentence promises, or of a need the vision says it meets. A use case of level Subfunction holds no interest, as [[IOX]] gives, and serves those of the use cases that call it. As a use case leads to each other [[UL-141][record]], as [[LEADS]] gives, each record is then there for the vision.

1. The one where an interest serves the vision's sentence
Given the lending library's vision says "Every library knows which books it can lend today."
  And Ola asks the [[UL-110][agent]] for `EX-59: Lend a book`, with the interest "Librarian: wants the book out on loan from the moment it is lent."
When the agent weighs the interest against the vision
Then it serves the vision, as a library that has not put a book out on loan takes it for one it can lend

2. The one where an interest serves a need
Given the vision says it meets the need of "Finding a book, where the shelf and the list disagree"
  And Ola asks the agent for `EX-5: Return a book`, with the interest "Librarian: wants to know which shelf the book went back to."
When the agent weighs the interest against the vision
Then it serves the vision, as it is part of that need

3. The one where an interest serves nothing in the vision
Given the vision's sentence and its needs say nothing of what borrowers read next
  And Ola asks the agent for `EX-5: Return a book`, with the interest "Borrower: wants to hear of new books like the one they return."
When the agent weighs the interest against the vision
Then it serves nothing in the vision, and the agent asks Ola whether the interest goes or the vision changes

4. The one where a subfunction serves its callers' interests
Given `EX-52: Find a loan` is a use case of level Subfunction, which `EX-3: Renew a loan` calls
When the agent weighs `EX-52: Find a loan` against the vision
Then it looks to the interests of `EX-3: Renew a loan`, as `EX-52: Find a loan` holds none
""".replace('IOX','?use-case-text').replace('LEADS',LEADS)
o="#+TITLE: Each interest of a use case serves the vision\n#+SOURCE_RECORD: ?vision\n\n"
b=rec('?vision','Each interest of a use case serves the vision','BR',br,num)
a='A use case whose level is "Subfunction" holds no "Stakeholders and interests", "Trigger", "Minimal guarantee" or "Success guarantee" section.'
b+=suc('?use-case-text',IO,[(a,a+' One whose level is "Summary" or "User goal" holds at least one interest.'),
 ('    A record keeper sends a proposal for review.\n','    A record keeper sends a proposal for review.\n\n    ** Stakeholders and interests\n    - i1. Record keeper – wants to read the proposal before it is agreed to.\n'),
 ('"A record keeper sends a proposal for review."; Step 1','"A record keeper sends a proposal for review."; the Interest i1 of the stakeholder Record keeper; Step 1')])
x='\n** Technology and data variations\n';y='- 2e, 2e1: '
b+=suc('?draft',DR,[(x,f"""2f. The {'[[UL-141][record]]'} is a use case with an interest that serves nothing in the vision:
    2f1. The {A} [[{cur('UC-296')}][asks the record keeper]] whether the interest goes or the vision changes; back to 2.
"""+x),(y,'- 2f: [[?vision]]\n'+y)],
 {'CITES':['?vision from 2f'],'USES':['UL-141 from 2f','UL-110 from 2f1'],'CALLS':[cur('UC-296')+' from 2f1']})
W={IO:'?use-case-text',DR:'?draft'};hd=[]
for l in b.split('\n'):
    if not l.startswith(':SUPERSEDES:'):
        for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
    hd.append(l)
o+='\n'.join(hd)+mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
