# writes proposal.org from the records as they stand, read with recs-db: python3 generate.py proposal.org
import json,re,subprocess,sys,os
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../recs_db')
def db(*a): return json.loads(subprocess.run(['./recs-db','--json',*a],cwd=R,capture_output=True,text=True,check=True).stdout)
show=lambda i:db('show',i)
S=lambda q:(' '+', '.join('§'+x for x in q)) if q else ''
def cit(to,q,f): return to+S(q)+(f' from {f}' if f else '')
def scan(t,parts):
    U=[];C=[]
    for f,b in parts(t):
        b=re.sub(r'(?ms)^#\+begin_.*?^#\+end_\w+$','',b)
        for m in re.finditer(r'\[\[((?:[A-Z]+-\d+|\?[a-z0-9-]+))((?: §[^\]]+)?)\](?:\[([^\]]+)\])?\]',b):
            r=m[1]+m[2]+(f' from {f}' if f else '')
            L=U if m[1].startswith('UL-') else C
            if r not in L:L.append(r)
    return C,U
whole=lambda t:[('',t)]
def adr(t):
    p=re.split(r'(?m)^\*\* (.+)\n',t);return list(zip(p[1::2],p[2::2]))
def num(t):
    p=re.split(r'\n(?=\d+\. )',t);return [('',p[0])]+[(re.match(r'\d+',x)[0],x) for x in p[1:]]
def new(h,title,kind,text,parts):
    C,U=scan(text,parts)
    if parts is num:
        w={x for x in C+U if ' from ' not in x};k=lambda L:[x for x in L if x in w or x.split(' from ')[0] not in w];C,U=k(C),k(U)
    return f'* {h} {title}\n:PROPERTIES:\n:KIND: {kind}\n'+''.join(f':{n}: {"; ".join(l)}\n' for n,l in(('CITES',C),('USES',U)) if l)+f':END:\n{text.strip()}\n\n'
W={'ADR-203':'?copy','IO-199':'?in-a-file','IO-183':'?review-file','IO-208':'?as-sent','UI-160':'?shown','UC-299':'?send'}
def put(s):  # each edge to a record the proposal supersedes names its successor
    for i,h in W.items(): s=re.sub(rf'(?<![\w-]){i}(?!\d)',h,s)
    return s
def suc(i,edits,add={}):
    r=show(i);t=r['record']['text']
    for a,b in edits:
        assert t.count(a)==1,(i,a,t.count(a));t=t.replace(a,b)
    o=''
    for rel in('CITES','USES','CALLS'):
        l=[cit(e['to'],e['sections'],e['from']) for e in r['cites'] if e['rel']==rel];l+=[x for x in add.get(rel,[]) if x not in l]
        if l:o+=f":{rel}: {'; '.join(l)}\n"
    return f"* {W[i]} {r['record']['title']}\n:PROPERTIES:\n:KIND: {i.split('-')[0]}\n:SUPERSEDES: {i}\n"+put(o+f':END:\n{t.strip()}\n\n')
def moves():
    M={}
    for i,h in W.items():
        for c in db('cited-by',i):
            if c['from'] not in W: M.setdefault((c['from'],c['title']),{}).setdefault(c['rel'],[]).append(cit(i,c['sections'],c['section'])+' to '+h+S(c['sections']))
    return ''.join(f"* Move {c} {t}\n:PROPERTIES:\n"+''.join(f":{k}: {'; '.join(v)}\n" for k,v in d.items())+':END:\n\n' for (c,t),d in sorted(M.items()))

AT='[[UL-114][attachment]]'
beside=f'''** Context
A [[UL-141][record's]] text holds what can be written as text, the source of a diagram among it. An image, such as a screenshot or a wireframe, cannot be written so, and has to be an {AT}. Relate, which holds the records, as [[ADR-180 §Decision]] gives, stores no bytes, as the [[UL-122][knowledge base]] gives under "Relate 1.2.0 stores no byte property, and relate clone copies only the store's own files".

The image could be written into the text as base64: the text is then a third longer than the image, each reader of the record reads it, and org shows no image from it, as the knowledge base gives under "One org text carries a UI record's prose, CSS, HTML, diagram source and example data, and an image only as base64 that org neither shows nor exports". The record could hold the path of a file in the [[UL-118][system's]] repository, with its hash: git keeps the file, but a checkout of another branch takes it away, and a service on another machine does not have it. Or the service could keep the file itself, and the record hold its hash.
** Decision
We will have the service keep each {AT} as a file in a folder beside the folder of the [[UL-121][records store]], named as that folder is with ".attachments" after it, and name the file by the SHA-256 of its bytes, with its extension.
** Consequences
One file that several [[UL-141][records]] point to is kept once. A file that was changed has another name, so no {AT} is written over, and a [[UL-134][withdrawn]] record still points to the attachment it had when it was agreed to. The service writes each attachment before the [[UL-103][record change]] that brings it, so that no record points to one that is not there; a record change that then fails leaves a file no record points to. Nothing takes a file out of the folder, so it only grows.

No search reads what an attachment holds: a record is found by the words its text says of it. As =relate clone= copies the [[UL-121][records store]] alone, a copy of it does not hold the attachments, and has to take them in a step of its own.
'''
kept=f'''Rule: Each {AT} a [[UL-141][record]] points to is kept, as it was sent, for as long as the record is, whatever becomes of the record; a [[UL-103][record change]] whose records point to one neither sent with it nor kept before, as [[?link §sent, §kept]] gives, is refused whole.

1. The one where a [[UL-73][proposal]] brings an image
Given Ola's proposal file [[UL-130][proposes]] the UI record `EX-45: The renewal screen`, whose text points to the image =renewal-screen.png=, beside the file
When Ola sends the proposal
Then the image is kept, and `EX-45: The renewal screen` points to it once Ola has deleted =renewal-screen.png=

2. The one where a later record points to the same image
Given `EX-45: The renewal screen` points to an image
When Ola proposes `EX-53: The loan screen`, whose text points to that image by the name it is kept under
Then the proposal is made, and the image is not sent again

3. The one where a [[UL-50][successor]] has another image
Given `EX-45: The renewal screen` points to an image
When Ola agrees to its successor, which points to a new one
Then both images are kept, and `EX-45: The renewal screen` still points to its own

4. The one where the proposal is abandoned
Given Ola's open proposal proposes `EX-45: The renewal screen`, which points to an image
When Ola [[UL-140][abandons]] the proposal
Then the image is kept, and `EX-45: The renewal screen` still points to it

5. The one where the records are read on a new machine
Given the lending library's repository holds a copy of its [[UL-121][records store]], in which `EX-45: The renewal screen` points to an image
When Ola starts the service on a machine that has no records store of the library's
Then the image is kept there too, from beside the copy, as [[?copy §Decision]] gives

6. The one where the image is nowhere
Given no {AT} is kept under the name the text of `EX-53: The loan screen` gives, and none is sent
When Ola sends the proposal of `EX-53: The loan screen`
Then the service refuses the proposal, naming `EX-53: The loan screen`, as [[UI-155]] gives
'''
H='8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92'
link=f'''An {AT} is written in a [[UL-141][record's]] text as the file it is sent from, or the name it is kept under, and the words that say what it shows, in double brackets.

Format: ABNF (RFC 5234), for an attachment written in a record's text, in org mode. VCHAR and a block are as [[IO-107]] gives them, and no line inside a block is read by this grammar. host and port are as [[IO-187 §host, §port]] gives them.

#+begin_example
    sent         = "[[file:" path "][" words "]]"
    kept         = "[[attachment:" kept-name "][" words "]]"
    shown        = "[[http://" host ":" port "/attachments/" kept-name "][" words "]]"
    kept-name    = hash ["." extension]
    path         = 1*((VCHAR except "[" and "]") / SP)
    hash         = 64(DIGIT / %x61-66)
    extension    = 1*(ALPHA / DIGIT)
    words        = 1*((VCHAR except "[" and "]") / SP)
#+end_example

Each rule:
- sent: an attachment that is not kept yet, as a [[UL-73][proposal]] file or a revision file gives it. It has no default.
- kept: an attachment that is kept, as the text in the [[UL-121][records store]] gives it, and as a file gives one that was kept before. It has no default.
- shown: an attachment as recs-db shows it: the address at which the service gives the file. It has no default.
- path: the path of the file, from the folder of the proposal file or the revision file. It has no default.
- hash: the SHA-256 of the file's bytes, in hexadecimal, as [[?beside §Decision]] gives. It has no default.
- extension: what follows the last "." in the file's name. Absent, the name has none.
- words: what the attachment shows, said to a reader who does not open it. It has no default.

The writer:
- writes each attachment on one line;
- writes an attachment that is kept already as kept gives, never as shown gives;
- where the writer is the service, writes in the text it keeps, in place of each attachment written as sent gives, the same attachment as kept gives.

Example, in a proposal file:

#+begin_example
    The renewal screen shows the loan and its new due date:
    [[file:images/renewal-screen.png][The renewal screen, with the new due date under the title]]
#+end_example

The image is in the folder images, beside the proposal file, and is sent with the proposal.

Example, as the records store holds it:

#+begin_example
    [[attachment:{H}.png][The renewal screen, with the new due date under the title]]
#+end_example

The service kept the image of the example above under its hash. A [[UL-50][successor's]] text points to the same image with this line.

Example, as recs-db shows it:

#+begin_example
    [[http://127.0.0.1:4790/attachments/{H}.png][The renewal screen, with the new due date under the title]]
#+end_example

A browser opens the image at that address.

Example, a file that is not there, refused:

#+begin_example
    [[file:images/renewal.png][The renewal screen]]
#+end_example

The folder images holds no renewal.png, so recs-db refuses the proposal file, pointing at this line.

Example, an attachment copied from what recs-db shows, refused:

#+begin_example
    [[http://127.0.0.1:4790/attachments/{H}.png][The renewal screen]]
#+end_example

A proposal file gives an attachment that is kept as kept gives, and this line is as shown gives, so recs-db refuses the file, pointing at it.
'''
o='''#+TITLE: A record can have images: an attachment is sent with its proposal, kept beside the records store under its hash, and copied with the records
#+SOURCE_RECORD: ?beside

'''
o+=new('?beside','Keep each attachment beside the records store, named by its hash','ADR',beside,adr)
o+=new('?kept','Every attachment a record points to is kept','BR',kept,num)
o+=new('?link',"An attachment in a record's text",'IO',link,whole)
D='We will make each copy of the [[UL-121][records store]] the service writes with =relate clone=, while the service runs.'
o+=suc('ADR-203',[
 (D,D[:-1]+f', and then put beside the copy, as [[?beside §Decision]] gives, each {AT} that is not there yet; where a copy becomes the records store the service writes, the attachments beside the copy are first put beside that records store in the same way.'),
 ('until another copy is made.',f'until another copy is made. Each {AT} a record of the copy points to is beside the copy, since the service keeps it before the record change that brings it. No attachment beside a copy is changed or taken out, so a repository that holds the copy holds each attachment once, at its own size, for good; a cost we accept.')],
 {'CITES':['?beside §Decision from Decision'],'USES':['UL-114 from Decision','UL-114 from Consequences']})
a="- writes a text artifact of the record in a block, as [[IO-107]] gives it."
o+=suc('IO-199',[(a,a[:-1]+f';\n- writes each {AT} of the record, such as an image, as [[?link]] gives it.')],{'CITES':['?link'],'USES':['UL-114']})
a='each [[UL-142][edge]] it [[UL-129][cites]] shown as [[IO-206]] gives'
o+=suc('IO-183',[(a,a+f' and each {AT} as [[?link §shown]] gives')],{'CITES':['?link §shown'],'USES':['UL-114']})
a='"supersedes": [identifier, ...]}\n    retirement'
b=[l for l in show('IO-208')['record']['text'].splitlines() if l.startswith('- [[UL-136][supersedes]]: ')][0]
c='Example, refused:\n\n    {"op": "propose", "title": "Define a loan"'
o+=suc('IO-208',[(a,'"supersedes": [identifier, ...],\n                  "attachments": {path: string, ...}}\n    retirement'),
 (b,b+f'\n- attachments: the bytes of each {AT} a record\'s text gives as [[?link §sent]] gives, in base64 (RFC 4648), by its path as the text gives it. They are no part of the proposal: the text points to each. Absent, none.'),
 (c,'''Example, a record with an image:

#+begin_example
    {"op": "propose", "title": "Show the renewal on a screen", "source": "?renewal-screen",
     "records": [{"handle": "?renewal-screen", "kind": "UI", "title": "The renewal screen",
                  "text": "The renewal screen shows ...\\n[[file:images/renewal-screen.png][The renewal screen]]\\n...",
                  "attachments": {"images/renewal-screen.png": "iVBORw0KGgo..."}}]}
#+end_example

The image is sent under the path the text gives it by, and the service keeps it. The rest of the text and of the image is left out here.

'''+c)],{'CITES':['?link §sent'],'USES':['UL-114']})
u='each [[UL-142][edge]] in it written as [[IO-206]] gives'
o+=suc('UI-160',[(u,u+f' and each {AT} as [[?link §shown]] gives')],{'CITES':['?link §shown'],'USES':['UL-114']})
o+=suc('UC-299',[('- 2b1: [[BR-264]]; ','- 2b1: [[BR-264]]; [[?kept]]; ')],{'CITES':['?kept from 2b1']})
o+=moves()
open(sys.argv[1],'w').write(o.rstrip()+'\n')
