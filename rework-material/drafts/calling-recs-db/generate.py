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
W1,W2=cur('UI-169'),cur('UI-151')
DEC,KB=cur('ADR-208'),cur('UL-122')
o="#+TITLE: recs-db reads what it is called with by OptionParser's rules, and says the first thing wrong\n#+SOURCE_RECORD: ?parser\n\n"
heads=lambda t:[(x.split('\n')[0],x) for x in re.split(r'(?m)^\*\* ',t) if x.strip()]
adr=f"""** Context
recs-db is called with a command, its arguments and its options. How each is written could follow rules of our own, which would read the spellings recs-db lists and no other, and which we would write down and keep up. Or it could follow those of OptionParser, a library that comes with Elixir, which recs-db is written in and built with, as [[{DEC} §Decision]] gives: its documentation gives its rules, and it is nothing more to install or keep up.

OptionParser also reads spellings recs-db does not list, and takes the last value of an option given twice, saying nothing of the others, as the [[{KB}][knowledge base]] gives under "OptionParser turns an option off in two spellings no list of options gives, and keeps the last of one given twice".
** Decision
We will read what recs-db is called with by OptionParser's rules, and add none of our own.
** Consequences
OptionParser's documentation says what is an option, what is its value and what is an argument, and no record lists its rules. By them, where =--service= is given twice, recs-db asks the service at the last; =--no-json= and =--json=false= each turn =--json= off; and whatever follows a bare =--= is an argument, =--service= among it. Whoever gives an option twice by a slip is not told.

A newer Elixir that reads a call otherwise changes what recs-db reads, with no record change.
"""
def cond(t):
    return [('',re.sub(r'(?m)^\d+\. .*$','',t))]+[(m[1],m[0]) for m in re.finditer(r'(?m)^(\d+)\. .*$',t)]
b=rec('?parser',"Read what recs-db is called with by OptionParser's rules",'ADR',adr,heads)

# UI-169: the text is written anew where the conditions change; the edges are read from it
t=g(W1)['record']['text']
def ed(a,b2):
    global t
    assert t.count(a)==1,(a,t.count(a));t=t.replace(a,b2)
l1=re.search(r"(?m)^1\. .*$",t)[0];l2=re.search(r"(?m)^2\. .*$",t)[0]
ed(l1+'\n'+l2,"recs-db reads what it is called with as [[?parser §Decision]] gives. Where more than one of the conditions below holds, say what the first of them gives, alone. A check's command is two words, as 'check form', so 'check' alone is a command recs-db does not read.\n\n"
   +'1. '+l2[3:]+'\n'+'2. '+l1[3:])
ed("""Example, where a command was given the wrong arguments:

    retire was given""","""Example, where recs-db was given an option it does not read:

    --shout is no option recs-db reads.
    usage: recs-db [--service URL] [--json] COMMAND
    …

Example, where a command was given the wrong arguments:

    check form was given""")
b+=rec('?wrongly',g(W1)['record']['title'],'UI',t,cond,W1)
b+=suc('?unreached',W2,[
 ("1. Where the service cannot be reached, say 'cannot reach the service at [address]: [why, as the system says it]'.",
  "1. Where the service cannot be reached, closes the connection before it has answered, or does not answer in time, say 'cannot reach the service at [the service's place]: [why, as the system says it]'. The place is the one recs-db asked, whatever address the service redirected it to."),
 ("    cannot reach the service at http://127.0.0.1:1: connection refused\n",
  "    cannot reach the service at http://127.0.0.1:1: connection refused\n\nExample, where the service closes the connection before it has answered:\n\n    cannot reach the service at http://127.0.0.1:4790: connection reset by peer\n\nExample, where the service does not answer in time:\n\n    cannot reach the service at http://127.0.0.1:4790: connection timed out\n")])
W={W1:'?wrongly',W2:'?unreached'};hd=[]
for l in b.split('\n'):
    if not l.startswith(':SUPERSEDES:'):
        for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
    hd.append(l)
o+='\n'.join(hd)+mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
