# Writes review.md from the generator's edits and the measured edges.
import json,re,sys,collections
D=sys.argv[1]
sys.argv=[sys.argv[0],D,'.']
src=open('generator.py').read()
ns={}; exec(src.split("SET = sorted")[0], ns)
EDITS,BR_EX,DROPS,recs=ns['EDITS'],ns['BR_EX'],ns['DROPS'],ns['recs']
EDITS={k:[e if len(e)==3 else ('a',)+tuple(e) for e in v] for k,v in EDITS.items()}
flex=lambda s: r'\s+'.join(re.escape(w) for w in s.split())
bad=json.load(open(f'{D}/bad.json'))
def sentence(t,s,e):
    h=t.rfind('\n** ',0,s); hs=t.find('\n',h+1)+1 if h>=0 else 0
    a=max(hs,*(t.rfind(x,0,s)+len(x) if t.rfind(x,0,s)>=0 else 0 for x in ('. ','\n\n',':\n','\n- ','\n    ')))
    e=max(s,e-1)
    m=re.search(r'\.(\s|$)|;|\n(?=\s*\d+[a-z0-9]*\. |- |Given|When|Then|\*\*|\n)',t[e:]); b=e+(m.start()+1 if m else len(t)-e)
    return ' '.join(t[a:b].split())
title=lambda i: recs[i]['title']
out=["# Cite each edge in the text of the record that holds it: review","",
"Per record, each CITES edge of a standing record whose text holds no `[[<target>` where the edge is held, and what the proposal does with it. Measured 2026-12-06 against the live records database: 128 edges held by a part, of 39 records, and 23 held by the record as a whole, of 16 records, which the record keeper added to this proposal.",
"Regenerated 2026-12-06 against the live store after TRF-100 was accepted: IO-54 superseded IO-42 and UI-25 superseded UI-11, and the edges citing UI-11 moved to UI-25. Against the agreed draft, the only changes are these: the IO-42 successor now supersedes IO-54 under the handle ?io-54 and carries IO-54's text, with its changed `refused` sentence and its new example (\"refused, naming a record of the proposal\"), plus the same two citations; and each edge and citation that named UI-11 (17 examples of business rules, UC-73 §5b1, UC-75 §2b1) names UI-25. The measure is otherwise the same: 151 edges, of 52 records.",
"Edges to a record this proposal supersedes are written with its handle in the proposal file (`?adr-42` for ADR-42); here they are given by identifier.",""]
g=collections.defaultdict(list)
for x in bad: g[x[1]].append(x)
dd=[]
for i in sorted(g,key=lambda x:(x.split('-')[0],int(x.split('-')[1]))):
    if i.startswith('DD-'):
        for x in g[i]: dd.append(x); 
        continue
    out.append(f"## {i}: {title(i)}"); out.append("")
    t=recs[i]['text']
    for _,_,part,to,sec in sorted(g[i],key=lambda x:(str(x[2]),x[3])):
        c=to+(' §'+', §'.join(sec) if sec else '')
        where=part if part is not None else 'the record as a whole'
        head=f"- {where} → `{c}: {title(to)}`"
        if (i,part,to) in DROPS: out.append(head+f": **dropped**. {DROPS[(i,part,to)]}"); continue
        line=None
        b=re.search(r'\*\* Business rules\n(.*)',t,re.S)
        if b and part is not None:
            for l in b.group(1).splitlines():
                mm=re.match(r'- (.+?): (.*)',l)
                if mm and part in [k.strip() for k in mm.group(1).split(',')] and re.search(r'\[\['+re.escape(to)+r'[\] ]',mm.group(2)): line=l
        if line: out.append(head+f": **already cited** in the use case's Business rules section (`{line}`), which IO-53 reads as CITES edges of that step. No change."); continue
        done=False
        for kind,old,new in EDITS.get(i,[]):
            m0=re.search(flex(old),t)
            if i.startswith('ADR') and part is not None:
                sm=re.search(r'\*\* %s\n(.*?)(?=\n\*\* |\Z)'%part,t,re.S)
                if not (sm.start(1)<=m0.start()<sm.end(1)): continue
            if i.startswith('UC') and part is not None:
                lm=re.search(r'(?m)^\s*%s\. .*$'%re.escape(part),t)
                if not (lm.start()<=m0.start()<=lm.end()): continue
            if re.search(r'\[\['+re.escape(c)+r'\]', new):
                m=m0; s0=sentence(t,m.start(),m.end())
                t2=(t[:m.start()]+(t[m.start():m.end()]+new if kind=='a' else new)+t[m.end():]).replace(',,',',')
                s1=sentence(t2,m.start(),m.start()+len(new)+(m.end()-m.start() if kind=='a' else 0))
                out+= [head+": **cited**", f"  - before: {s0}", f"  - after: {s1}"]; done=True; break
        if not done and part is not None and i in BR_EX and int(part) in BR_EX[i]:
            m=re.search(r'(?m)^%s\. The one where.*?\n(?:.*\n)*?(Then [^\n]*)'%part,t)
            out+=[head+": **cited**", f"  - before: {m.group(1)}", f"  - after: {m.group(1)}, as [[{to}]] gives"]; done=True
        assert done,(i,part,to)
    if i=='IO-54':
        out.append("- IO-54 superseded IO-42 when TRF-100 (rework-material/drafts/refusal-names-handle/proposal.org) was accepted; this successor supersedes IO-54 and carries its text word for word, with the citations above.")
    out.append("")
out+=["## Data descriptions: the question under DD-18","",
"A data description's text is one Lean block, and IO-49 reads no edge inside a block, so none of these edges can be cited in its record's text. No DD record takes a successor here; each edge to a record this proposal supersedes moves to that successor (below). Keep them uncited, drop them, or change IO-49/IO-31?",""]
for _,i,part,to,sec in dd:
    c=to+(' §'+', §'.join(sec) if sec else '')
    out.append(f"- {i} ({part if part else 'the record as a whole'}) → `{c}: {title(to)}`")
p=open('proposal.org').read()
mv=re.findall(r'(?m)^\* Move (\S+) (.*)\n:PROPERTIES:\n((?::[A-Z_]+: .*\n)+):END:',p)
lines=[]
for i,_,b in mv:
    for l in b.strip().splitlines():
        rel,v=l[1:].split(': ',1)
        lines+=[f"- {i} {rel} {x}" for x in v.split('; ')]
out+=["","## Moves: edges of standing records outside the proposal","",
f"Each edge of a standing record outside the proposal to a record the proposal supersedes moves to its successor, the same sections (each successor keeps its predecessor's sections). {len(lines)} edges of {len(mv)} records:",""]+lines
wr=json.load(open('gen.json'))['wrapped']
out+=["","## Changes beyond the citations: examples wrapped in a block","",
"An indented example is no block, so recs-db reads each [[...]] in it as an edge of the record (IO-49), and an illustrative one names a record that does not exist. Each such example is wrapped, as IO-32 gives a block, between `#+begin_example` and `#+end_example`, its lines unchanged:",""]
for i,run in wr: out+=[f"- {i}:","","```"]+run.split('\n')+["```",""]
out+=["","## Questions for the record keeper","",
"- The data descriptions, above.",
"- Edges dropped from business rules (BR-41 → DD-20 §v4, BR-42 → IO-52, BR-43 → IO-48, IO-46): written the other way by the migration; the rule does not rest on the format. BR-40 → DD-16 §v4 and BR-43 → DD-20 §v1 are cited instead, as the rule restates the invariant.",
"- IO-47 → ADR-59 §Decision dropped: no sentence of IO-47 rests on the smallest representation.",
"- Lower confidence: IO-42 → ADR-48 §Decision, placed at `refused: each write rule that refused the proposal`.",
"- Lower confidence: UC-68 §2, §4, §5, UC-71 §4 and UC-72 §3, §4 cite ADR-40 §Context, where the agent's doing the placing, drafting and finding is in §Consequences; the edge's section is kept as it stands.",
"- Lower confidence: ADR-59 Context → ADR-56 §Decision (placed at the agreement or abandonment sent as the proposal's identifier), UC-73 §5 → ADR-50 §Decision (accepting the proposal whole), UC-46 §2a → UI-17 (the reply of one rule, cited at a step for any rule)."]
open('review.md','w').write('\n'.join(out)+'\n')
