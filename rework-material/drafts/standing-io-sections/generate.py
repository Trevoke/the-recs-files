# writes proposal.org beside it from the records as they stand: python3 generate.py
import json,re,os,urllib.request
g=lambda p:json.load(urllib.request.urlopen('http://127.0.0.1:4790/records/'+p))
IO='IO-126 IO-156 IO-157 IO-158 IO-160 IO-161 IO-162 IO-164 IO-165 IO-167 IO-169 IO-170 IO-171'.split()
SET=IO+['IO-185','UI-96'];H={i:'?'+i.lower() for i in SET};R={i:g(i) for i in SET}
G='''    cited        = "[[" name [SP section *(", " section)] "]]"
    described    = "[[" name "][" description "]]"
    section      = "§" 1*(VCHAR except "," and "]")
    description  = 1*((VCHAR except "[" and "]") / SP)
'''
CHANGED={'IO-164':[(G,'#+begin_example\n'+G+'#+end_example\n')],
'IO-171':[('    version-file = version LF\n','    version-file = version *(LF / CRLF)\n'),
 ('so that versions compare as strings of one spelling, as [[ADR-151 §Consequences]] gives.','so that versions compare as strings of one spelling, as [[ADR-151 §Consequences]] gives, and one LF after it.')],
'IO-185':[('The records service, started where it does not start, ends with exit status 1 and writes why to standard error.','Where the records service says that it did not start, it ends with exit status 1 and writes why to standard error.')]}
# a citer that rests on sections of a record and says so in words
PLAIN={('UI-91','UI-96'):['4'],('UI-97','UI-96'):['1','3'],('UI-155','UI-96'):['1','2']}
S=lambda q:(' '+', '.join('§'+x for x in q)) if q else ''
def cit(to,q,f): return to+S(q)+(f' from {f}' if f else '')
out=['#+TITLE: The I/O records whose texts give sections they do not hold take successors that hold them, as does the UI record whose conditions others name','#+SOURCE_RECORD: ?io-126','']
for i in SET:
    r=R[i];t=r['record']['text']
    for a,b in CHANGED.get(i,[]):
        assert t.count(a)==1,(i,a);t=t.replace(a,b)
    t=re.sub(r'\[\[((?:IO|UI)-\d+)(?=[\] ])',lambda m:'[['+H.get(m[1],m[1]),t)
    out+=[f"* {H[i]} {r['record']['title']}",':PROPERTIES:',f":KIND: {i[:2]}",f':SUPERSEDES: {i}']
    for rel in('CITES','USES','CALLS','IMPORTS'):
        e=[cit(H.get(e['to'],e['to']),e['sections'],e['from']) for e in r['cites'] if e['rel']==rel]
        if e: out.append(f":{rel}: "+'; '.join(e))
    out+=[':END:',t.strip('\n'),'']
citers=sorted({c['from'] for i in SET for c in g(i+'/cited-by')}-set(SET),key=lambda x:(x.split('-')[0],int(x.split('-')[1])));n=0
for c in citers:
    r=g(c);by={}
    for e in r['cites']:
        if e['to'] in H: by.setdefault(e['rel'],[]).append(cit(e['to'],e['sections'],e['from'])+' to '+H[e['to']]+S(PLAIN.get((c,e['to']),[])));n+=1
    out+=[f"* Move {c} {r['record']['title']}",':PROPERTIES:']+[f":{k}: "+'; '.join(v) for k,v in by.items()]+[':END:','']
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'proposal.org'),'w').write('\n'.join(out).rstrip()+'\n');print(len(SET),'successors',len(citers),'records with moves',n,'edges moved')
