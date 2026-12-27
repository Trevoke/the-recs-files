# writes proposal.org beside it from the records as they stand: python3 generate.py [service [output]]
import json,os,sys,urllib.request
B=sys.argv[1] if len(sys.argv)>1 else 'http://127.0.0.1:4790'
OUT=sys.argv[2] if len(sys.argv)>2 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'proposal.org')
g=lambda p:json.load(urllib.request.urlopen(B+'/records/'+p))
S=lambda q:(' '+', '.join('§'+x for x in q)) if q else ''
def cit(to,q,f): return to+S(q)+(f' from {f}' if f else '')
E={}
E['UI-119']=(None,[
('then each of its edges, one to a line, as [[UI-147]] gives. Say',
 'then each of its edges, one to a line, as [[UI-147]] gives; and last, after an empty line, the use cases nearest to it of those that lead to it, as the records [[UL-133][stood]] at the version asked for: those from which the shortest chain of edges leads to it, in the order of their identifiers, as [[DD-63]] gives it. Say'),
("[key]: [text of the section]'.\n\n1. ","[key]: [text of the section]', and, last, 'Led to by [record name of each use case, joined by \", \"]'.\n\n1. "),
("Say '[identifier asked for] was renumbered [record name].'\n","Say '[identifier asked for] was renumbered [record name].'\n6. Where other use cases lead to the record, further from it, say how many after the nearest: 'Led to by [record name of each use case, joined by \", \"] and [how many others] more'.\n7. Where no use case leads to the record, say, in place of that line, 'No use case leads to it.'\n8. Where the record did not stand at that version, is a [[UL-15][term]] or a bounded context, or is a use case of level User goal or Summary to which no other leads, leave that line out, with the empty line before it.\n"),
("    uses EX-36: Loan\n    1 uses EX-19: Borrower\n#+end_example\n","    uses EX-36: Loan\n    1 uses EX-19: Borrower\n\n    Led to by EX-3: Renew a loan\n#+end_example\n"),
("Example, where the identifier asked for is the one the record held before it was renumbered:","Example, where other use cases lead to the record, further from it:\n\n    Led to by EX-3: Renew a loan, EX-5: Return a book and 4 more\n\nExample, where no use case leads to the record:\n\n    No use case leads to it.\n\nExample, where the identifier asked for is the one the record held before it was renumbered:")],
 [('CITES','DD-63'),('USES','UL-15'),('USES','UL-133')])
E['UI-149']=('The reply that says what a check of the citations finds',[
("cites [identifier of what it names] [each section it means]: [title of what it names] ([status]; superseded by [identifier of each record that supersedes it])'.\n",
 "cites [identifier of what it names] [each section it means]: [title of what it names] ([status]; superseded by [identifier of each record that supersedes it])'.\n\nAfter an empty line it then lists each standing record, a [[UL-15][term]] and a bounded context too, that no use case leads to, one to a line, in the order of their identifiers. Say 'No use case leads to [record name].'\n"),
("say 'Every standing record cites only standing records.'\n","say 'Every standing record cites only standing records.'\n4. Where a use case leads to every standing record, say 'A use case leads to every standing record.'\n"),
("    EX-5: Return a book, at 2, cites EX-3 §4: Renew a loan (Superseded; superseded by EX-15)\n\nExample, where the whole","    EX-5: Return a book, at 2, cites EX-3 §4: Renew a loan (Superseded; superseded by EX-15)\n\n    No use case leads to EX-16: Print a receipt for every loan.\n    No use case leads to EX-24: Hold.\n\nExample, where the whole"),
("    Every standing record cites only standing records.","    Every standing record cites only standing records.\n\n    No use case leads to EX-24: Hold.\n\nExample, where a use case leads to every standing record too:\n\n    Every standing record cites only standing records.\n\n    A use case leads to every standing record.")],
 [('USES','UL-15')])
H={'UI-119':'?show','UI-149':'?check'}
o=['#+TITLE: Showing a record says which use cases lead to it, and a check of the citations names each record none leads to','#+SOURCE_RECORD: ?show','']
for i,(title,ed,add) in E.items():
    r=g(i);t=r['record']['text'];
    for a,b in ed:
        assert t.count(a)==1,(i,a,t.count(a));t=t.replace(a,b)
    o+=[f"* {H[i]} {title or r['record']['title']}",':PROPERTIES:',':KIND: UI',f':SUPERSEDES: {i}']
    for rel in('CITES','USES'):
        l=[cit(e['to'],e['sections'],e['from']) for e in r['cites'] if e['rel']==rel];l+=[x for q,x in add if q==rel and x not in l]
        o.append(f":{rel}: "+'; '.join(l))
    o+=[':END:',t.strip('\n'),'']
M={}
for i in E:
    for c in g(i+'/cited-by'): M.setdefault(c['from'],[]).append(cit(i,c['sections'],c['section'])+' to '+H[i])
for c in sorted(M): o+=[f"* Move {c} {g(c)['record']['title']}",':PROPERTIES:',':CITES: '+'; '.join(M[c]),':END:','']
open(OUT,'w').write('\n'.join(o).rstrip()+'\n')
