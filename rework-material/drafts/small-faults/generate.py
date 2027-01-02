# writes proposal.org from the records as they stand, read with recs-db: python3 generate.py proposal.org
import json,re,subprocess,sys,os
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../recs_db')
def db(*a): return json.loads(subprocess.run(['./recs-db','--json',*a],cwd=R,capture_output=True,text=True,check=True).stdout)
S=lambda q:(' '+', '.join('§'+x for x in q)) if q else ''
def cit(to,q,f): return to+S(q)+(f' from {f}' if f else '')
W={'UI-182':'?starts','UI-135':'?unnamed','UC-308':'?start'}
def put(s):
    for i,h in W.items(): s=re.sub(rf'(?<![\w-]){i}(?!\d)',h,s)
    return s
def suc(i,edits,add={},title=None):
    r=db('show',i);t=r['record']['text']
    for a,b in edits:
        assert t.count(a)==1,(i,a,t.count(a));t=t.replace(a,b)
    o=''
    for rel in('CITES','USES','CALLS'):
        l=[cit(e['to'],e['sections'],e['from']) for e in r['cites'] if e['rel']==rel];l+=[x for x in add.get(rel,[]) if x not in l]
        if l:o+=f":{rel}: {'; '.join(l)}\n"
    return f"* {W[i]} {title or r['record']['title']}\n:PROPERTIES:\n:KIND: {i.split('-')[0]}\n:SUPERSEDES: {i}\n"+put(o+f':END:\n{t.strip()}\n\n')
def moves():
    M={}
    for i,h in W.items():
        for c in db('cited-by',i):
            if c['from'] not in W: M.setdefault((c['from'],c['title']),{}).setdefault(c['rel'],[]).append(cit(i,c['sections'],c['section'])+' to '+h+S(c['sections']))
    return ''.join(f"* Move {c} {t}\n:PROPERTIES:\n"+''.join(f":{k}: {'; '.join(v)}\n" for k,v in d.items())+':END:\n\n' for (c,t),d in sorted(M.items()))
o='''#+TITLE: The service says what a start waits on and where it then answers, and names recs-kickstart where no records store is named
#+SOURCE_RECORD: ?starts

'''
o+=suc('UI-182',[
 ('The reply the service gives when it is started and meets something that does not stop the start says in one line what it met, and the start goes on.',
  "The reply the service gives as it starts says, in one line for each, what it met that does not stop the start and what the start waits on, and last, once it answers, at which place, as [[IO-187]] gives it. Say, last, 'the service answers at [the place]'."),
 ("say 'the service did not take [path of the file]: it is not as it was sent'.\n","say 'the service did not take [path of the file]: it is not as it was sent'.\n3. Where it loads the model its binary pins, say, before it loads it, 'the service is loading [name of the model] before it starts'.\n"),
 ('Example, where it fetches',"Example:\n\n    the service answers at http://127.0.0.1:4790\n\nExample, where it fetches"),
 ('12020c923adc6c92.png: it is not as it was sent','12020c923adc6c92.png: it is not as it was sent\n\nExample, where it loads its model:\n\n    the service is loading F2LLM-v2-1.7B before it starts')],
 {'CITES':['IO-187']},'The reply the service gives as it starts')
o+=suc('UI-135',[
 ("says in one line that it did not start, and which file it did not find. Say","says in one line that it did not start, which file it did not find, and what starts the records of a system that keeps none yet. Say"),
 ("no other folder is named for the records store'.","no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart'."),
 ("records-store.name is not there, and no other folder is named for the records store","records-store.name is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart")])
o+=suc('UC-308',[
 ('3. The system finds the [[UL-121][records store]] it writes in that folder.','3. The system says that it loads the model, as [[?starts §3]] gives, loads it, and finds the [[UL-121][records store]] it writes in that folder.'),
 ('4. The system starts on the [[UL-121][records store]] it writes.','4. The system starts on the [[UL-121][records store]] it writes, and says at which place it answers, as [[?starts]] gives.'),
 ('3b1. The system starts on a new, empty [[UL-121][records store]]; the use case succeeds.','3b1. The system makes a new, empty [[UL-121][records store]] the one it writes; continue at 4.')],
 {'CITES':['?starts §3 from 3','?starts from 4']})
o+=moves()
open(sys.argv[1],'w').write(o.rstrip()+'\n')
