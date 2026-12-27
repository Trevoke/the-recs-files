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
one=lambda t:[('',t)]
U126=cur('UI-126');U156=cur('UI-156');I179=cur('IO-179');C289=cur('UC-289');C277=cur('UC-277');C192=cur('UC-192');C204=cur('UC-204')
W={U126:'?wrongly',U156:'?refused',I179:'?json',C289:'?agree',C277:'?abandon',C192:'?review',C204:'?settle'}
tail='''The reply's exit status and stream are as [[IO-182]] gives.

Under --json, the reply is as [[?json]] gives.
'''
closed='''The reply recs-db gives when a [[UL-73][proposal]] is [[UL-132][accepted]] or [[UL-140][abandoned]] names the proposal by its [[UL-127][identifier]] and [[UL-138][title]], and the [[UL-71][version]] it was closed at. Say '[identifier and title of the proposal] [accepted | abandoned] at [version]'.

1. Where [[UL-141][records]] were abandoned with it, it then gives each by its [[UL-128][record name]], one to a line, under 'Abandoned:'. Say '  [record name of the record]'.
2. Where the proposal was accepted, and a [[UL-133][standing record]] or an open proposal has an [[UL-142][edge]] to a record it took out of standing, it then gives, under 'Now needs attention:', each record taken out, with its status, and under it each record that has the edge, with the key of the [[UL-143][section]] that holds it and the edge's name, then each open proposal that holds such a record. Say '  [record name of the record taken out] ([status])', '    [record name of the record that has the edge], at [key of the section], [cites, uses, calls, imports or belongs to] it' and '    [identifier and title of the open proposal]'.
3. Where the whole record holds the edge, leave out ', at [key of the section]'.

'''+tail+'''
Each record name in it is written as [[SG-31]] gives, and each proposal's identifier and title as [[SG-34]] gives.

Example:

    EXP-7: Define a loan accepted at 2026-12-06T09:58:01.204117350Z

Example, where records were abandoned with it:

    EXP-7: Define a loan abandoned at 2026-12-06T09:58:01.204117350Z
    Abandoned:
      EX-36: Loan

Example, where a standing record has an edge to a record the proposal took out of standing:

    EXP-11: Stop sending overdue notices over pub/sub accepted at 2026-12-06T09:58:01.204117350Z
    Now needs attention:
      EX-4: Use pub/sub for overdue notices (Retired)
        EX-18: Fine a late book, at 3, cites it
        EXP-9: Renew loans for a fixed period
'''
listing='''The reply recs-db gives when asked for a [[UL-73][proposal]] names it by its [[UL-127][identifier]] and [[UL-138][title]], says whether it is open, or when it was [[UL-132][accepted]] or [[UL-140][abandoned]], then lists, one to a line, the [[UL-141][records]] it [[UL-130][proposes]], those it [[UL-135][retires]], with the reason, and the [[UL-142][edges]] it moves. Say '[identifier and title of the proposal]', 'Open' or '[Accepted | Abandoned] at [version]', then, under 'Proposes:', '  [record name]', under 'Retires:', '  [record name], because [reason]', and under 'Moves:', '  [record name of the record that has the edge], at [key of the section that holds it], [name of the edge] [identifier of what it names] [each section it means]: [title of what it names], which moves to [identifier of the successor] [each section it moves to]: [title of the successor]'.

1. Where the proposal proposes no record, retires none or moves no edge, leave out that heading with it.
2. Where a revision [[UL-139][abandoned]] a record of the proposal, say ' (Abandoned)' at the end of its line.
3. Where the whole record holds the edge, leave out ', at [key of the section that holds it]'.
4. Where the proposal is asked for in a file, recs-db writes the file as [[IO-183]] gives, and the reply is the path of the file alone.
5. Where recs-db cannot write that file, say 'cannot write [path of the file, as given]: [why, as the system says it]'.
6. Where no proposal has the identifier, say 'no proposal [identifier]'.

'''+tail+'''
Each [[UL-128][record name]] in it is written as [[SG-31]] gives, and the proposal's identifier and title as [[SG-34]] gives.

Example:

    EXP-9: Renew loans for a fixed period
    Open
    Proposes:
      EX-13: Renew a loan
    Moves:
      EX-5: Return a book, at 2, cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan

Example, where the proposal only retires a record, and is accepted:

    EXP-11: Stop sending overdue notices over pub/sub
    Accepted at 2026-12-06T09:58:01.204117350Z
    Retires:
      EX-4: Use pub/sub for overdue notices, because Overdue notices are sent by email.

Example, where a revision abandoned a record of the proposal:

    EXP-7: Define a loan
    Open
    Proposes:
      EX-36: Loan
      EX-37: Due date (Abandoned)

Example, where the proposal is asked for in a file:

    /tmp/define-a-loan.org

Example, where recs-db cannot write that file:

    cannot write reviews/define-a-loan.org: no such file or directory

Example, where no proposal has the identifier:

    no proposal EXP-99
'''
around='''The reply recs-db gives when asked for the context of a use case gives its [[UL-128][record name]], its text and each of its [[UL-143][sections]], as [[UI-160]] gives them, then each [[UL-141][record]] it has an [[UL-142][edge]] to: its record name, where in the use case the edges to it go from, with each section of the record they mean, and those sections, or, where they mean the whole record, its sections, or its text where it has none; then the record name of each [[UL-15][term]] that record uses. Say, for each record, '[record name]', '  cited from [key of each section the edges go from] [each section they mean]', with '; ' between two, '  [Step, Extension, Variation, Interest, Example, Violation, Requirement or Section] [key]: [text of the section]', and '  uses [record name of the term]'.

1. Where the whole use case holds the edge, say 'the record' in place of the key.
2. Where the use case, or a record it has an edge to, does not [[UL-133][stand]], say ' ([status])' after its record name.
3. Where no record holds the identifier, say 'no record [identifier]'.

'''+tail+'''
Each record name in it is written as [[SG-31]] gives.

Example:

#+begin_example
    EX-52: Find a loan

    ** Main success scenario
    1. The librarian scans the [[EX-7][book]].
    2. The library shows the loan, as [[EX-53]] gives.

    Step 1: The librarian scans the [[EX-7][book]].
    Step 2: The library shows the loan, as [[EX-53]] gives.

    EX-7: Book
      cited from 1
      A copy the library lends.

    EX-53: The loan screen
      cited from 2
      The loan screen shows the [[EX-36][loan]] and the day it is due back.
      uses EX-36: Loan
#+end_example

Example, where the whole use case holds the edge, and what it names does not stand:

    EX-14: Overdue (Superseded)
      cited from the record

Example, where no record holds the identifier:

    no record EX-99
'''
time='''A time given to recs-db, for a [[UL-71][version]], is a day, or a day and a time of day, as RFC 3339 spells them, and may leave out the seconds and the offset.

Format: ABNF (RFC 5234), for the value of --as-of and the version since is given. date-fullyear, date-month, date-mday, time-hour, time-minute and time-second are as RFC 3339 gives them.

    given     = day [("T" / SP) clock [offset]]
    day       = date-fullyear "-" date-month "-" date-mday
    clock     = time-hour ":" time-minute [":" time-second ["." 1*9DIGIT]]
    offset    = "Z" / ("+" / "-") time-hour ":" time-minute

Each rule:
- day: a day that exists. Alone, it means the moment the day begins, in UTC, so that a [[UL-103][record change]] made on that day comes after it.
- clock: the time of day. Without seconds it means the moment that minute begins, and without a fraction the moment that second begins. Absent, the day begins.
- offset: how far the time is from UTC. Absent, the time is in UTC.

Example:

    2026-12-11

The first moment of 11 December 2026 in UTC: what the [[UL-141][records]] said before any change of that day.

Example, a time with an offset and no seconds:

    2026-12-11T14:15+01:00

13:15:00 in UTC on 11 December 2026.

Example, refused:

    2026-12

A month alone is no day, so it is out of the form at its end, where "-" and the day of the month would follow.
'''
o='#+TITLE: The words recs-db says that no record gave\n#+SOURCE_RECORD: ?closed\n\n'
b=rec('?closed','The reply recs-db gives when a proposal is accepted or abandoned','UI',closed,one)
b+=rec('?listing','The reply recs-db gives when asked for a proposal','UI',listing,one)
b+=rec('?around','The reply that shows a use case and the records it has edges to','UI',around.replace('[[UI-160]]','[['+cur('UI-160')+']]'),lambda t:[('',re.sub(r'(?s)#\+begin_example.*?#\+end_example','',t))])
b+=rec('?time','A time given to recs-db','IO',time,one)
t=g(U126)['record']['text']
b+=suc('?wrongly',U126,[
 ("Say '[what is wrong]', then, where the call is of no command's form, the list.","Say '[what is wrong]', then, where the call is of no command's form, the list.\n\nThe list opens with 'usage: recs-db [--service URL] [--json] COMMAND'. It then gives, under 'read:', 'write (one record change each):' and 'check:', each command that reads, that writes or that checks, one to a line, with what it is given in capitals and each option in square brackets, commands given alike standing on one line with ' | ' between them; a line under a command says what it does where its name does not. It ends by saying where recs-db looks for the service."),
 ("search given no argument at all among them, say","search given no argument at all, a time out of the form [[?time]] gives, and a --limit that is no whole number from 1 up among them, say")],{'CITES':['?time']})
b+=suc('?refused',U156,[("Say '      [path of the file, as given]:[number of the line]'.\n","Say '      [path of the file, as given]:[number of the line]'.\n8. Where the service finds what it was sent out of its form, it gives, in place of all this, each place that is, one to a line, as [[IO-197 §malformed]] gives them. Say 'The change is malformed:' and, for each place, '  [the member's path]: [what is wrong there]'.\n"),
 ("Example, where what Lean says runs over several lines:","Example, where what the service was sent is out of its form:\n\n    The change is malformed:\n      change.records[0].title: a title is not empty\n\nExample, where what Lean says runs over several lines:")],{'CITES':['IO-197 §malformed from 8']})
a='- writes an answer recs-db gives without the service,'
b+=suc('?json',I179,[(a,'- writes a line of recs-db\'s own that goes with the service\'s answer, as the one that names a file left as it was, after that value, on a line of its own, in the words it gives without --json;\n'+a),
 ('Example, a file recs-db refuses:','''Example, a proposal made whose file recs-db cannot write into:

    $ recs-db --json propose proposals/loan.org
    {"abandoned":[],"ids":{"?loan":"EX-36"},"proposal":"EXP-7","title":"Define a loan","version":"2026-12-06T09:58:01.204117350Z"}
    EXP-7: Define a loan was proposed, and proposals/loan.org was left as it was

The first line is the service's answer, as JSON; the second is recs-db's own, in words.

Example, a file recs-db refuses:''')])
def step(i,n): return [l for l in g(i)['record']['text'].splitlines() if l.startswith(n+'. ')][0]
s5,s6=step(C289,'5'),step(C289,'6')
b+=suc('?agree',C289,[(s5,s5[:-1]+', and recs-db answers as [[?closed]] gives.'),(s6,s6[:-1]+', as [[?closed]] gives.')],{'CITES':['?closed from 5','?closed from 6']})
s2=step(C277,'2');b+=suc('?abandon',C277,[(s2,s2[:-1]+', and recs-db answers as [[?closed]] gives.')],{'CITES':['?closed from 2']})
s3=step(C192,'3');b+=suc('?review',C192,[(s3,s3.replace('shows the [[UL-144][record keeper]] the [[UL-73][proposal]], as','shows the [[UL-144][record keeper]] the [[UL-73][proposal]], which recs-db gives it as [[?listing]] gives, as'))],{'CITES':['?listing from 3']})
s2=step(C204,'2');b+=suc('?settle',C204,[(s2,s2.replace('that bear on it, and','that bear on it, a use case with the records it has edges to, as [[?around]] gives, and'))],{'CITES':['?around from 2']})
hd=[];
for l in b.split('\n'):
    if l.startswith(':SUPERSEDES:'): hd.append(l);continue
    for i,h in W.items(): l=re.sub(rf'(?<![\w-]){i}(?!\d)',h,l)
    hd.append(l)
o+='\n'.join(hd)
o+=mv(list(W.items()),set(W))
open(sys.argv[1],'w').write(o.rstrip()+'\n')
