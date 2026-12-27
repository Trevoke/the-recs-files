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
C=cur('UC-175')
br='''Rule: A read of the [[UL-121][records store]] with Cypher, asked through recs-db, finds the [[UL-141][records]] that [[UL-133][stand]], or that stood at the [[UL-71][version]] asked for, with their text, their [[UL-143][sections]] and their [[UL-142][edges]] as they were then, and no other record, whatever the query says; asked for all, it finds every record, each with its status. It writes nothing, whatever the query says.

1. The one where the query names no status
Given `EX-3: Renew a loan` is [[UL-136][superseded]] by `EX-13: Renew a loan`
When Ola's [[UL-110][agent]] reads each use case titled Renew a loan, with Cypher that says nothing of status
Then it finds `EX-13: Renew a loan` alone

2. The one where the records are asked for as of an earlier version
Given `EX-3: Renew a loan` stood until `EX-13: Renew a loan` superseded it on 11 December 2026
When the agent reads them so as of 10 December 2026
Then it finds `EX-3: Renew a loan` alone, with the edges to it that were moved since

3. The one where all are asked for
Given `EX-3: Renew a loan` is superseded by `EX-13: Renew a loan`
When the agent reads them so, asking for all
Then it finds both, each with its status

4. The one where the query would write
Given `EX-36: Loan` stands
When the agent sends a query that sets its title
Then the [[UL-121][records store]] is as it was
'''
ui='''The reply recs-db gives to a read of the [[UL-121][records store]] with Cypher is what the query found, as JSON on one line: an array of its rows, each an object of the names the query returns. Say '[the rows]'.

1. Where the query finds nothing, say '[]'.
2. Where Relate refuses the query, say '[why, as Relate says it, on as many lines]'.

The reply's exit status and stream are as [[IO-182]] gives: the answer to a query Relate refuses is no.

Under --json, the reply is the same.

Example:

    [{"id":"EX-13","title":"Renew a loan"}]

Example, where the query finds nothing:

    []

Example, where Relate refuses the query:

    syntax error: parse error: unexpected token "RETRUN"
      MATCH (n:Record) RETRUN n
                       ^
'''
o='#+TITLE: A read with Cypher finds the records that stand, or that stood at a version\n#+SOURCE_RECORD: ?read\n\n'
o+=rec('?read','A read with Cypher finds only records that stand, unless asked for all','BR',br,num)
o+=rec('?rows','The reply recs-db gives to a read with Cypher','UI',ui,lambda t:[('',t)])
t=g(C)['record']['text'];s=[l for l in t.splitlines() if l.startswith('2. ')][0];last=t.rstrip().splitlines()[-1]
o+=suc('?learn',C,[(s,s[:-1]+', by their words, their meaning, their [[UL-142][edges]] or, where none of those asks what it needs, a read with Cypher, which recs-db answers as [[?rows]] gives.')]+([(last,last+'\n\n** Business rules\n- 2: [[?read]]')] if '** Business rules' not in t else [('** Business rules\n','** Business rules\n- 2: [[?read]]\n')]),{'CITES':['?rows from 2','?read from 2'],'USES':['UL-142 from 2']})
o+=mv([(C,'?learn')])
open(sys.argv[1],'w').write(o.rstrip()+'\n')
