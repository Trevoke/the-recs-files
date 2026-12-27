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
U,D,C=cur('UI-153'),cur('ADR-220'),cur('UC-285');BR,IO,ATT,ST=cur('BR-293'),cur('IO-212'),cur('UL-114'),cur('UL-121')
o="#+TITLE: What the service says of a start that goes on, and a copy writes each attachment again\n#+SOURCE_RECORD: ?goes-on\n\n"
ui=f"""The reply the service gives when it is started and meets something that does not stop the start says in one line what it met, and the start goes on.

1. Where it fetches what its binary does not carry, say, before it fetches it, 'the service is fetching [name and version of what it fetches] before it starts: [size of the download, in whole megabytes] MB'.
2. Where an [[{ATT}][attachment]] beside the copy it makes its [[{ST}][records store]] is not as it was sent, say 'the service did not take [path of the file]: it is not as it was sent'.

It is written to standard error, since a start that then fails writes nothing to standard output, as [[{IO}]] gives.

Example, where it fetches what its binary does not carry:

    the service is fetching Lean 4.37.1 before it starts: 661 MB

Example, where an attachment beside the copy is not as it was sent:

    the service did not take /home/ola/src/lending-library/records/store.attachments/8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92.png: it is not as it was sent
"""
def cond(t):
    return [('',re.sub(r'(?m)^\d+\. .*$','',t))]+[(m[1],m[0]) for m in re.finditer(r'(?m)^(\d+)\. .*$',t)]
b=rec('?goes-on','The reply the service gives when a start goes on past what it met','UI',ui,cond,U)
b+=suc('?copy',D,[
 (f'each [[{ATT}][attachment]] that is not there yet; where',f'each [[{ATT}][attachment]] the service keeps, written again where it is there already; where'),
 ('No attachment beside a copy is changed or taken out, so a repository','An attachment written again is the same bytes under the same name, so one that git changed beside the copy is put right by the next copy. No attachment beside a copy is taken out, so a repository')])
b+=suc('?start',C,[
 (f'as [[{U}]] gives, fetches it','as [[?goes-on §1]] gives, fetches it'),
 ('the [[UL-121][records store]] it writes; continue at 4.\n3b.',f"""the [[UL-121][records store]] it writes; continue at 4.
        3a1a. An [[{ATT}][attachment]] beside the copy is not as it was sent: the system says so, as [[?goes-on §2]] gives, does not take it, and takes the others; continue at 4.
3b."""),
 ('- 3b1: ',f'- 3a1a: [[{BR}]]\n- 3b1: ')],
 {'CITES':['?goes-on §1 from 2g1','?goes-on §2 from 3a1a',BR+' from 3a1a'],'USES':[ATT+' from 3a1a']},[U+' from 2g1'])
W={U:'?goes-on',D:'?copy',C:'?start'};hd=[]
for l in b.split('\n'):
    if not l.startswith(':SUPERSEDES:'):
        for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
    hd.append(l)
o+='\n'.join(hd)+mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
