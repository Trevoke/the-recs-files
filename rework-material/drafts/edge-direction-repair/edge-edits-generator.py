import json,sys,re
S,D=sys.argv[1],sys.argv[2]
sys.path.insert(0,S); from allow import cat; from scc import sccs
allow={'UC':{'UC','UI','BR','PERF','IO','DD','ADR','UL'},'UI':{'UI','SG','IO','DD','ADR','UL'},'IO':{'IO','DD','ADR','UL'},'BR':{'BR','UI','IO','DD','ADR','UL'},'DD':{'DD','ADR','UL'},'ADR':{'ADR','UL'},'UL':{'UL','BC'},'SG':{'SG','UL'},'PERF':{'PERF','UL'},'BC':{'BC'},'F':{'F'},'UW':{'UW'},'MSG':{'MSG'}}
R={r['id']:r for r in json.load(open(S+'/all.json'))}
ed=[]
def E(rec,action,why,rel=None,to=None,sections=(),frm=None,text=None,field=None,decision=None):
    x={'record':rec,'action':action}
    if rel: x.update({'rel':rel,'to':to,'sections':list(sections),'from':frm})
    if field: x['field']=field
    if text:
        for t in text: assert R[rec]['text'].count(t['old'])==1,(rec,t['old'][:80])
        x['text']=text
    x['why']=why
    if decision: x['decision']=decision
    ed.append(x)
def T(o,n): return {'old':o,'new':n}
N4='UC-20261202-n4ej';GW='UC-20261202-gwsw';HT='UC-20261202-htdx';H0='UC-20261202-h0xd';KC='UC-20261202-kcn4';N46='UC-20261202-n46e';N0='UC-20261202-n0rm';N5='UC-20261202-n5w2'
TBL='rework.org 61fc9c3 (the table)'
# 1. I/O format -> use case step: reversed
for io in ['IO-20261203-gkx5','IO-20261203-5jnz','IO-20261203-8r65']:
    E(io,'drop','reversed: an I/O format points to no use case',rel='CITES',to=N4,sections=['1'],decision=TBL)
    E(N4,'add',f'reverses {io} CITES {N4} §1: the step cites the text form it drafts in',rel='CITES',to=io,frm='1',decision=TBL)
E('IO-20261203-wfrx','drop','reversed: an I/O format points to no use case',rel='CITES',to=N4,sections=['1','2b'],decision=TBL,
  text=[T('Whether the Lean compiles is not read from the text; compiling it tells, as UC-20261202-n4ej §2b gives.','Whether the Lean compiles is not read from the text; compiling it tells.')])
for s in ['1','2b']: E(N4,'add',f'reverses IO-20261203-wfrx CITES {N4} §{s}',rel='CITES',to='IO-20261203-wfrx',frm=s,decision=TBL)
for io,uc,st in [('IO-20261203-as63',GW,'6'),('IO-20261203-8x1n',GW,'6'),('IO-20261203-ee61',HT,'4'),('IO-20261203-gt7r',H0,'3')]:
    E(io,'drop','reversed: an I/O format points to no use case',rel='CITES',to=uc,sections=[st],decision=TBL)
    E(uc,'add',f'reverses {io} CITES {uc} §{st}',rel='CITES',to=io,frm=st,decision=TBL)
# 2. I/O format -> business rule: reversed (BR -> IO, 61fc9c3)
for io,brr in [('IO-20261203-8x1n','BR-20261202-w20k'),('IO-20261203-ee61','BR-20261202-fkdw'),('IO-20261203-gt7r','BR-20261202-w20k')]:
    E(io,'drop','reversed: an I/O format points to no business rule',rel='CITES',to=brr,decision=TBL)
    E(brr,'add',f'reverses {io} CITES {brr}: the rule cites the format it holds for',rel='CITES',to=io,decision=TBL)
# 3. data description invariant -> business rule: reversed
for dd,part,brr in [('DD-20261203-fzpa','v1','BR-20261202-w20k'),('DD-20261203-fzpa','v4','BR-20261202-ew84'),('DD-20261203-rqsw','v4','BR-20261203-rqpt')]:
    E(dd,'drop','reversed: a data description points to no business rule',rel='CITES',to=brr,frm=part,decision=TBL)
    E(brr,'add',f'reverses {dd} §{part} CITES {brr}: the rule cites the invariant that states it',rel='CITES',to=dd,sections=[part],decision=TBL)
# 4. ADR -> use case: reversed
E('ADR-20261202-3j3g','drop','reversed: an architectural decision points to no use case',rel='CITES',to=GW,sections=['2','4','5'],frm='Context',decision=TBL)
for s in ['2','4','5']: E(GW,'add',f'reverses ADR-20261202-3j3g §Context CITES {GW} §{s}: the step cites the decision that has the agent do it through skills',rel='CITES',to='ADR-20261202-3j3g',sections=['Context'],frm=s,decision=TBL)
# 5. UI records name no step they serve (a8723b1): Presents lines reversed onto the use case; every UI->UC citation and its sentences go
UIDEC='rework.org a8723b1 (a UI record names no use case step it serves)'
FDEC='rework.org a8723b1 (a citation example cites a made-up record, never a feature)'
FOLD='Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.'
FNEW='Each citation in it is written as `EX-1 §2: A loan is renewed at most twice` is.'
pres={'UI-20261202-nw6q':[(GW,'6a2'),(N46,'1a1')],'UI-20261202-q1rx':[(N46,'2a1')],'UI-20261202-q8av':[(N0,'2a')],
      'UI-20261202-rce8':[(GW,'6b1'),(HT,'4b1'),(KC,'5b1')],'UI-20261203-wc6q':[(H0,'3'),(KC,'2')]}
for ui,lst in pres.items():
    for uc,s in lst: E(uc,'add',f'reverses the "Presents" line of {ui}: the step cites the user interface that presents it',rel='CITES',to=ui,frm=s,decision=UIDEC)
_wt=R['UI-20261203-wc6q']['text']
WCOLD=_wt[_wt.index('Example, at'):]
WCNEW=open(S+'/wc_new.txt').read()
uitext={
'UI-20261202-nw6q':[
 T("Presents `UC-20261202-gwsw §6a2: Create a proposal` and `UC-20261202-n46e §1a1: Validate a proposal against the standing records`:\n- `Create a proposal §6a2`: a record the proposal supersedes no longer stands when the record is proposed\n- `Validate a proposal against the standing records §1a1`: a record the proposal supersedes or retires no longer stands once it is proposed\n\n",""),
 T("At `Create a proposal §6a2`, then say 'The records are as they were.' At `Validate a proposal against the standing records §1a1`, then say 'Your change is left as it was proposed.'",
   "Where the record keeper's change was being proposed, then say 'The records are as they were.' Where it was already proposed, then say 'Your change is left as it was proposed.'"),
 T("Both end with the step the work goes back to, by its citation; at `Validate a proposal against the standing records §1a1` that step is the first of `Revise a proposal`. Say 'Back to [citation of the step].'",
   "Both end with the step the work goes back to, by its citation. Say 'Back to [citation of the step].'"),
 T(FOLD,FNEW),
 T("Example, at `Create a proposal §6a2`:","Example, where the change was being proposed:"),
 T("    Back to `UC-20261202-gwsw §3: Create a proposal`.","    Back to `EX-4 §3: Renew a loan`."),
 T("`ADR-20261128-jkhk: Serve the records service over HTTP` was superseded by `ADR-20261203-m3vt: Serve the records service over HTTP and MCP`","`EX-2: Serve the catalogue over HTTP` was superseded by `EX-3: Serve the catalogue over HTTP and gRPC`"),
],
'UI-20261202-q1rx':[
 T("Presents `UC-20261202-n46e §2a1: Validate a proposal against the standing records`:\n- `Validate a proposal against the standing records §2a1`: a sentence the proposal invalidates has no successor in it\n\n",""),
 T(" It ends with the step the work goes on at, which is the first of `Revise a proposal`.",""),
 T(FOLD,FNEW),
 T("Example, at `Validate a proposal against the standing records §2a1`:","Example:"),
 T("`ADR-20261015-q54w §Context: The agent speaks in the ubiquitous language`","`EX-5 §Context: Speak the library's language`"),
 T("    The record keeper and the system meet through the agent.\n","    Librarians and readers meet at the front desk.\n"),
],
'UI-20261202-q8av':[
 T("Presents `UC-20261202-n0rm §2a: Abandon a proposal`:\n- `Abandon a proposal §2a`: a write rule refuses the abandonment because the proposal is already accepted or abandoned\n\n",""),
 T(FOLD,FNEW),
 T("Example, at `Abandon a proposal §2a`:","Example:"),
 T("`TRF-14: Define a quote`","`EX-6: Define a due date`"),
],
'UI-20261202-rce8':[
 T("Presents `UC-20261202-gwsw §6b1: Create a proposal`, `UC-20261202-htdx §4b1: Revise a proposal` and `UC-20261202-kcn4 §5b1: Agree to a proposal`:\n- `Create a proposal §6b1`: a write rule refuses the proposal\n- `Revise a proposal §4b1`: a write rule refuses the revision\n- `Agree to a proposal §5b1`: a write rule refuses the acceptance\n\n",""),
 T("It then says what became of the change, and ends with the step the work goes back to, by its citation; at `Agree to a proposal §5b1` that step is the first of `Revise a proposal`. At `Create a proposal §6b1`, say 'The records are as they were. Back to [citation of the step].' At `Revise a proposal §4b1` and `Agree to a proposal §5b1`, say 'The change is left as it was proposed. Back to [citation of the step].'",
   "It then says what became of the change, and ends with the step the work goes back to, by its citation. Where the change was a proposal being made, say 'The records are as they were. Back to [citation of the step].' Where it was a revision or an acceptance, say 'The change is left as it was proposed. Back to [citation of the step].'"),
 T(FOLD,FNEW),
 T("Example, at `Create a proposal §6b1`, for one rule and one finding:","Example, for a proposal being made, one rule and one finding:"),
 T("    The records are as they were. Back to `UC-20261202-gwsw §4: Create a proposal`.","    The records are as they were. Back to `EX-4 §4: Renew a loan`."),
 T("`BR-20261202-ar64: No citation joins a missing record or section` refuses this change:","`EX-7: A citation names a step that exists` refuses this change:"),
 T("`UI-20261203-r7tw: The reply that lists a term's uses` cites `UW-20261014-svb1 §7: Rename a term`, which has no step 7.","`EX-8: The loan screen` cites `EX-9 §7: Lend a book`, which has no step 7."),
],
'UI-20261203-wc6q':[
 T("Presents `UC-20261202-h0xd §3: Review a proposal` and `UC-20261202-kcn4 §2: Agree to a proposal`:\n- `Review a proposal §3`: the proposal is shown for review\n- `Agree to a proposal §2`: the proposal is shown for the record keeper's agreement\n\n",""),
 T(FOLD,FNEW),
 T(WCOLD,WCNEW),
]}
P=json.load(open(S+'/edges.json'))+json.load(open(S+'/pedges.json'))
st=set(open(S+'/standing.txt').read().split())
P=[e for e in P if e['a'] in st and e['b'] in st and e['rel'] not in ('SUPERSEDES','HAS_PART')]
for ui,tx in uitext.items():
    first=True
    for e in P:
        if e['a']==ui and (e['b'].startswith('UC-') or e['b'].startswith('F-')):
            dec=FDEC if e['b'].startswith('F-') else UIDEC
            E(ui,'drop','a user interface names no use case step it serves' if e['b'].startswith('UC-') else 'a citation example cites a made-up record, never a feature',
              rel=e['rel'],to=e['b'],sections=e['sections'] or [],frm=e['part'],decision=dec,text=tx if first else None)
            first=False
    if not any(e['a']==ui and e['b']=='UL-20261015-aycy' and e['rel']=='USES' for e in P):
        E(ui,'add','its citation sentence uses the term',rel='USES',to='UL-20261015-aycy',decision=FDEC)
# 6. settled drops
E('IO-20261203-gt7r','drop','an I/O format points to no user interface; UI-20261203-wc6q already cites IO-20261203-gt7r',rel='CITES',to='UI-20261203-wc6q',decision=TBL)
E('UI-20261202-nw6q','drop','a user interface points to no business rule; BR-20261202-73pr already cites it from examples 2, 3, 5',rel='CITES',to='BR-20261202-73pr',decision=TBL)
E('UI-20261202-q8av','drop','a user interface points to no business rule; BR-20261202-f4mf already cites it from examples 2, 3',rel='CITES',to='BR-20261202-f4mf',decision=TBL)
E('ADR-20261202-09ta','drop','an architectural decision points to no bounded context; its text keeps "in the proposal context"',rel='USES',to='BC-20261202-rjt8',frm='Consequences',decision=TBL)
for uw in ['UW-20261014-wewg','UW-20261014-zb7e']:
    E('UC-20261202-gpn4','drop','a use case points to no user workflow; the variation\'s text names the use cases still to be drafted',rel='CALLS',to=uw,frm='var 1',decision=TBL)
# 7. Used by
UB='rework.org a8723b1 (a use case has no "Used by" section)'
cal={N4:[(GW,['4']),(HT,['2'])],N46:[(H0,['2']),(HT,['4a2']),(KC,['4'])],N5:[(GW,['5']),(HT,['3']),(N46,['2'])]}
for uc,lst in cal.items():
    sec=re.search(r'\*\* Used by\n.*?\n\n',R[uc]['text'],re.S).group(0)
    for k,(c,s) in enumerate(lst):
        E(uc,'drop','a use case has no "Used by" section; cited-by gives its callers',rel='CITES',to=c,sections=s,decision=UB,text=[T(sec,'')] if k==0 else None)
    E(uc,'remove-field','the used_by field goes with the section',field='used_by',decision=UB)
E(KC,'drop','a use case extension names no caller by an edge; its text stays',rel='CITES',to=H0,sections=['4'],frm='1a',decision='rework.org f52063e (an extension names no caller by an edge)')
# 8. ADR loop: never cite what follows
AD='rework.org f52063e (an architectural decision cites the decisions it rests on, never those that follow from it)'
for a,b,secs in [('ADR-20261202-00dr','ADR-20261202-0v53',['Decision']),('ADR-20261202-00dr','ADR-20261202-3v8t',['Consequences']),
                 ('ADR-20261202-09ta','ADR-20261202-0hh9',['Decision']),('ADR-20261202-0hh9','ADR-20261202-00dr',['Decision']),
                 ('ADR-20261202-0hh9','ADR-20261202-09ta',['Decision']),('ADR-20261202-3j3g','ADR-20261202-00dr',['Decision'])]:
    E(a,'drop','its Consequences cite a decision that follows from it; the sentence reads true without the citation',rel='CITES',to=b,sections=secs,frm='Consequences',decision=AD)
# 9. Version without Record change
E('UL-20261202-vjda','drop','Version is defined without Record change',rel='USES',to='UL-20261202-x1rd',decision='rework.org f52063e (Version defined without Record change)',
  text=[T('The time a record change is written, shared by every record and status change in it.','The time a set of record and status changes is written together.')])
# 10. request names no answer
E('IO-20261203-as63','drop','an I/O record for a request names no answer; IO-20261203-x0p7 cites the request',rel='CITES',to='IO-20261203-x0p7',decision='rework.org f52063e (a request names no answer)',
  text=[T('or DD-20261203-kf90; it answers as IO-20261203-x0p7 gives.','or DD-20261203-kf90.')])
# 11. text form cites no record-in-a-file
E('IO-20261203-wfrx','drop','no text form cites the record-in-a-file record, which cites it',rel='CITES',to='IO-20261203-7jmf',decision='rework.org d923dba (the record-in-a-file record cites each text form, and no text form cites it back)',
  text=[T('Grammar (ABNF, RFC 5234), for the text of a record whose KIND is DD. A block is as IO-20261203-7jmf gives it.','Grammar (ABNF, RFC 5234), for the text of a record whose KIND is DD.'),
        T('; name as IO-20261203-7jmf gives it','; name the handle or identifier of a data description'),
        T('and writes an IMPORTS edge to each, as IO-20261203-7jmf gives;','and writes an IMPORTS edge to each;')])
json.dump(ed,open(f'{D}/edge-edits.json','w'),indent=1,ensure_ascii=False); open(f'{D}/edge-edits.json','a').write('\n')
# simulate
Es=[(e['a'],e['rel'],e['b'],tuple(e['sections'] or []),e['part']) for e in P if e['a']!='ADR-20261202-2ay3']
for x in ed:
    if x['action'] not in ('drop','add'): continue
    k=(x['record'],x['rel'],x['to'],tuple(x['sections']),x['from'])
    if x['action']=='drop':
        assert k in Es,k; Es=[e for e in Es if e!=k]
    else: Es.append(k)
from collections import Counter
print(Counter(x['action'] for x in ed), 'text edits', sum(len(x.get('text',[])) for x in ed))
bad=[e for e in Es if cat(e[2]) not in allow[cat(e[0])]]
print('forbidden left',len(bad)); [print('  ',e) for e in bad]
G={}
for e in Es: G.setdefault(e[0],set()).add(e[2])
for s in sccs(G): print('LOOP',s)
# leftover text mentions of UC ids in UI texts / F ids
for ui,tx in uitext.items():
    t=R[ui]['text']
    for x in tx: t=t.replace(x['old'],x['new'])
    left=re.findall(r'\b(?!EX-)[A-Z]{1,4}-\d[\w-]*|`(?:Create|Revise|Agree to|Review|Abandon|Validate) a proposal|trf-',t)
    print(ui,'leftover',left)

# 12. bounded contexts described by purpose, using no term (rework.org c3a7def)
BCD='rework.org c3a7def (a bounded context is described by its purpose and uses no term)'
bcw={'BC-20261202-rjt8':("Gives the people who decide what a project holds true one place to put forward a set of changes to it, rework that set, and approve or drop it whole.",['UL-20261202-za86']),
     'BC-20261202-rngh':("Keeps what a project has decided, defined and required written down and current, and carries a changed word into every place that uses it.",['UL-20261015-hw61','UL-20261202-x1rd']),
     'BC-20261202-s3d6':("Takes a project from first ideas to working software, and checks that the software does what the project has written down.",['UL-20261015-0twc'])}
for bc,(w,uses) in bcw.items():
    old=R[bc]['text'].rstrip('\n')
    for k,u in enumerate(uses):
        E(bc,'drop','a bounded context points to nothing; its text is reworded by its purpose and uses no term',rel='USES',to=u,decision=BCD,text=[T(old,w)] if k==0 else None)
json.dump(ed,open(f'{D}/edge-edits.json','w'),indent=1,ensure_ascii=False); open(f'{D}/edge-edits.json','a').write('\n')
Es=[(e['a'],e['rel'],e['b'],tuple(e['sections'] or []),e['part']) for e in P if e['a']!='ADR-20261202-2ay3']
for x in ed:
    if x['action'] not in ('drop','add'): continue
    k=(x['record'],x['rel'],x['to'],tuple(x['sections']),x['from'])
    if x['action']=='drop':
        assert k in Es,k; Es=[e for e in Es if e!=k]
    else: Es.append(k)
print('FINAL', Counter(x['action'] for x in ed), 'text edits', sum(len(x.get('text',[])) for x in ed))
bad=[e for e in Es if cat(e[2]) not in allow[cat(e[0])]]
print('FINAL forbidden left',len(bad), Counter(cat(e[0]) for e in bad))
G={}
for e in Es: G.setdefault(e[0],set()).add(e[2])
for s in sccs(G): print('FINAL LOOP',s)
