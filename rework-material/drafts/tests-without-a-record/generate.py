# writes what people can meet, and apart from it the successor of the rule on removing a test:
# python3 generate.py proposal.org removing-a-test.org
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
ID,BIN,FILE,REC,VEC,TEST=map(cur,('ADR-186','ADR-208','UI-125','IO-229','BR-284','BR-238'))
def write(path,title,source,W,body):
    hd=[]
    for l in body.split('\n'):
        if not l.startswith(':SUPERSEDES:'):
            for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
        hd.append(l)
    open(path,'w').write((f"#+TITLE: {title}\n#+SOURCE_RECORD: {source}\n\n"+'\n'.join(hd)+mv(list(W.items()),set(W))).rstrip()+'\n')
b=suc('?identifier',ID,[('sequential numbering, and his rule that an identity is never reused.','''sequential numbering, and his rule that an identity is never reused.

A [[UL-141][record]] that had a dated [[UL-126][identifier]] keeps it beside its number, and is found by it too,
by each command that reads a record by its identifier and by a search. A
[[UL-134][withdrawn]] record whose prefix no [[UL-107][category]] has any more keeps that prefix, and
comes after every other where records are listed in the order of their
identifiers, by its prefix, then its number.''')],{'USES':['UL-134 from Consequences']})
b+=suc('?binary',BIN,[('so no run finds half of one. A running','so no run finds half of one. A binary that cannot be unpacked starts neither recs-db nor the service: it says in one line on standard error what could not be unpacked, where, and why, and ends with exit status 1. A running')])
b+=suc('?refused-file',FILE,[("that its form does not allow. Say '","that its form does not allow. Where it finds several such lines before it asks the service anything, it points at the first of them, alone. Say '")])
b+=suc('?record-in-a-file',REC,[('has no fields and no sections. It has no default.','has no fields and no sections. Empty lines before and after it, and before and after what a heading in it opens, are read as no part of its form. It has no default.')])
b+=suc('?vector',VEC,[(' of each [[UL-141][record]] that no longer stands. No start,',' of each [[UL-141][record]] that no longer stands. A vector it cannot make it passes over, writing in its log which and why, and goes on with the others. No start,'),
 ('is answered before the fourth is','''is answered before the fourth is

7. The one where a vector cannot be made
Given `EX-13: Renew a loan` and `EX-5: Return a book` stand and have no vector
  And the model fails as it reads the text of `EX-13: Renew a loan`
When the service makes the vectors of both
Then the service writes in its log that the vector of `EX-13: Renew a loan` was not made, and why
  And it makes the vector of `EX-5: Return a book`''')])
write(sys.argv[1],'Five records give what the tests check and no record gave','?identifier',{ID:'?identifier',BIN:'?binary',FILE:'?refused-file',REC:'?record-in-a-file',VEC:'?vector'},b)
t=suc('?test',TEST,[('only where a [[UL-141][record]] it [[UL-129][cites]] was [[UL-134][withdrawn]].','only where a [[UL-141][record]] it [[UL-129][cites]] was [[UL-134][withdrawn]], or where no [[UL-133][standing record]] gives what it checks and the [[UL-144][record keeper]] agrees to it.'),
 ('makes it assert less, and finds the cause','''makes it assert less, and finds the cause

3. The one where no record gives what a test checks
Given a test checks that a loan with no borrower is refused, and no [[UL-133][standing record]] gives that
  And Ola agreed that the test goes
When the [[UL-110][agent]] tidies the tests
Then the agent removes the test

4. The one where the record keeper finds a record missing
Given a test checks that a book lent twice in one day is counted once, and no [[UL-133][standing record]] gives that
  And Ola, asked whether the test goes, said that a [[UL-141][record]] is missing
When the [[UL-110][agent]] tidies the tests
Then the agent keeps the test, and makes it assert no less''')],{'USES':['UL-133','UL-144','UL-110 from 3','UL-110 from 4']},('UL-133 from 2',),title='A test is removed or loosened only where no standing record gives what it checks')
write(sys.argv[2],'A test no record gives is removed where the record keeper agrees','?test',{TEST:'?test'},t)
