# writes, from the records as they stand, the answers recommended and the other two:
# python3 generate.py proposal.org other-answers.org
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
CTX,TITLE,SEND=map(cur,('UI-179','BR-211','UC-312'))
def write(path,title,source,W,body,retire=''):
    hd=[]
    for l in body.split('\n'):
        if not l.startswith(':SUPERSEDES:'):
            for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
        hd.append(l)
    open(path,'w').write((f"#+TITLE: {title}\n#+SOURCE_RECORD: {source}\n\n"+'\n'.join(hd)+retire+mv(list(W.items()),set(W))).rstrip()+'\n')
ctx=suc('?context',CTX,[("then the record name of each [[UL-155][UL term]] that record uses. Say,","then the record name of each [[UL-155][UL term]] that record uses. Those records, and the UL terms each uses, come each once, in the order of their identifiers, as [[DD-63]] gives it. Say,")],{'CITES':['DD-63']})
assert {c['from'] for c in g(TITLE+'/cited-by')}=={SEND}
write(sys.argv[1],"A use case's context comes in order, and a proposal's title is left to its form",'?context',{CTX:'?context',SEND:'?send'},
 ctx+suc('?send',SEND,[(f'[[{TITLE}]]; ','')],{},(f'{TITLE} from 2b1',)),
 f"* Retire {TITLE} {g(TITLE)['record']['title']}\nThat a proposal has a title is an invariant of a proposal, as DD-64 §v1 gives, and BR-309 has recs-db and the service refuse what breaks one as out of its form. This rule said it a second time, and said that a write rule refuses it, which none does.\n\n")
sup=rec('?supersede','recs-db supersede sends only records that each supersede another','BR',"""
Rule: recs-db supersede sends a proposal file only where each [[UL-141][record]] the file [[UL-130][proposes]] [[UL-136][supersedes]] another; where one does not, recs-db refuses the whole file and sends nothing, pointing at the line of that record's heading, as [[UI-188]] gives.

1. The one where each record supersedes another
Given Ola's proposal file proposals/renew.org holds the use case drafted as ?renew alone, which supersedes `EX-3: Renew a loan`
When Ola sends it with recs-db supersede
Then recs-db sends it

2. The one where a record supersedes none
Given line 5 of Ola's proposal file proposals/loan.org heads the use case drafted as ?lend, which supersedes no record
When Ola sends it with recs-db supersede
Then recs-db refuses the whole file and sends nothing, pointing at proposals/loan.org:5
""",num)
keep=suc('?title',TITLE,[('Then the system refuses the proposal, as [[UI-155]] gives','Then the system refuses the proposal as out of its form, as [[UI-170 §8]] gives')],{'CITES':['UI-170 §8 from 2']},('UI-155 from 2',))
t=g(SEND)['record']['text']
send=suc('?send',SEND,[(f'[[{TITLE}]]; ',''),('- 1a: [[BR-309]]; [[BR-324]]','- 1a: [[BR-309]]; [[BR-324]]; [[?supersede]]'),('- 2d: [[BR-309]]',f'- 2d: [[BR-309]]; [[{TITLE}]]')],{'CITES':['?supersede from 1a',f'{TITLE} from 2d']},(f'{TITLE} from 2b1',))
write(sys.argv[2],"A use case's context comes in order, and two refusals are given as they are made",'?context',{CTX:'?context',SEND:'?send',TITLE:'?title'},ctx+sup+keep+send)
