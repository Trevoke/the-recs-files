import json, re, sys, os
S = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, S)
from parts import parse

R = '/home/stag/src/workbench/recs-files-relatedb'
DR = R + '/rework-material/drafts'
OUT = DR + '/ul-four-terms'
EDITS = json.load(open(DR + '/edge-direction-repair/edge-edits.json'))
S2 = {s: r['id'] for r in json.load(open(DR + '/io-block/io-block.json')) for s in r['supersedes']}
C = json.load(open(S + '/ft-closure.json'))
IDS = json.load(open(S + '/ft-ids.json'))

def live(i):
    return json.load(open(f'{S}/ft/{i}.json'))

# ---- the four terms
BC_PROP, BC_MGMT = 'BC-20261202-rjt8', 'BC-20261202-rngh'
REC, IDF, PROP, SEC, TERM, ACC, RETD, CIT, SUCC_T = ('UL-20261015-0twc', 'UL-20261026-3m08', 'UL-20261202-za86',
    'UL-20261027-1z2h', 'UL-20261015-jvrn', 'UL-20261015-x3nr', 'UL-20261015-t5vd', 'UL-20261015-aycy', 'UL-20261015-sc9n')
HANDLE, EDGE, RETIRE, INVAR = (f'UL-20261203-{IDS[0]}', f'UL-20261203-{IDS[1]}', f'UL-20261203-{IDS[2]}', f'UL-20261203-{IDS[3]}')

def u(*ts):
    return [{'to': t, 'rel': 'USES', 'sections': []} for t in ts]

TERMS = [
 {'id': HANDLE, 'kind': 'UL', 'title': 'Handle',
  'text': 'The name a proposal gives a record it proposes, until the record has an identifier.\n',
  'cites': [{'to': BC_PROP, 'rel': 'BELONGS_TO', 'sections': []}] + u(PROP, REC, IDF)},
 {'id': EDGE, 'kind': 'UL', 'title': 'Edge',
  'text': 'A link the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it links to.\n',
  'cites': [{'to': BC_MGMT, 'rel': 'BELONGS_TO', 'sections': []}] + u(REC, SUCC_T, CIT, TERM, PROP, RETD, SEC)},
 {'id': RETIRE, 'kind': 'UL', 'title': 'Retirement',
  'text': 'An accepted record a proposal would retire, with the reason the proposal gives.\n',
  'cites': [{'to': BC_PROP, 'rel': 'BELONGS_TO', 'sections': []}] + u(ACC, REC, PROP, RETD)},
 {'id': INVAR, 'kind': 'UL', 'title': 'Invariant',
  'text': 'A condition that every value of the type a data description defines meets, each one a section of that data description.\n',
  'cites': [{'to': BC_MGMT, 'rel': 'BELONGS_TO', 'sections': []}] + u(SEC)},
]
WORDS = {HANDLE: r'\bhandles?\b', EDGE: r'\bedges?\b', RETIRE: r'\bretirements?\b', INVAR: r'\binvariants?\b'}
# judgement calls: a use of the word that is not the term
NOT_TERM = {('ADR-20261019-bwyc', EDGE): "a skill flow's edge, between two skills, not an edge the records database holds"}

# sentences the four terms invalidate, and the wording that replaces each
INVALIDATED = {'DD-20261203-1j3f': [
  ('An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports',
   'An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports'),
  ('/-- An edge links a proposed record to a record it names:', '/-- An edge of a proposed record links it to a record it names:')],
 # the sweep of the renamed term Invalidated sentence, which the successor now uses
 'ADR-20261128-zvqv': [('A falsified sentence\nor a citation', 'An invalidated sentence\nor a citation')]}

# ---- new identifiers for the successors
NEW = {}
for k, i in enumerate(sorted(C)):
    pre = i.split('-')[0]
    NEW[i] = f'{pre}-20261203-{IDS[4 + k]}'

def mapid(i):
    i = S2.get(i, i)
    return NEW.get(i, i)

absorbed = []
stale = []
STANDING = set(open(S + '/ft/standing.txt').read().split()) - set(C)
SUPBY = {x['b']: x['a'] for x in json.load(open(S + '/e3.json')) if x['rel'] == 'SUPERSEDES'}
for k, v in S2.items(): SUPBY[k] = v
def once(t, old, new, rid):
    n = t.count(old)
    assert n == 1, (rid, n, old[:160])
    return t.replace(old, new)

records = []
for rid in sorted(C):
    d = live(rid); r = d['record']
    text = r['text']
    fields_live = {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}
    cites = [{'to': c['to'], 'rel': c['rel'], 'sections': c['sections'] or [], **({'from': c['from']} if c['from'] else {})} for c in d['cites']]
    removed_fields = []
    for i, x in enumerate(EDITS):
        if x['record'] in S2 or x['record'] != rid: continue
        if x['action'] == 'drop':
            n = len(cites)
            cites = [c for c in cites if not (c['to'] == x['to'] and c['rel'] == x['rel'] and c.get('from') == x.get('from') and sorted(c['sections']) == sorted(x['sections'] or []))]
            assert len(cites) == n - 1, (rid, x)
        elif x['action'] == 'add':
            cites.append({'to': S2.get(x['to'], x['to']), 'rel': x['rel'], 'sections': x['sections'] or [], **({'from': x['from']} if x.get('from') else {})})
        elif x['action'] == 'remove-field':
            removed_fields.append(x['field'])
        for t in x.get('text') or []:
            text = once(text, t['old'], t['new'], rid)
        absorbed.append({'entry': i, 'record': rid, 'action': x['action'], 'rel': x.get('rel'), 'to': x.get('to'), 'sections': x.get('sections'), 'from': x.get('from'), 'field': x.get('field')})
    # repoint every citation and every identifier in the text
    for c in cites:
        c['to'] = mapid(c['to'])
    for o in sorted(set(list(S2) + list(NEW)), key=len, reverse=True):
        text = text.replace(o, mapid(o))
    # a citation of a record superseded before this change goes to its standing successor
    for c in cites:
        if c['to'] not in STANDING and c['to'] not in NEW.values():
            s = c['to']
            while s not in STANDING and s in SUPBY: s = SUPBY[s]
            assert s in STANDING, (rid, c)
            stale.append((rid, c['to'], c.get('from'), s)); c['to'] = s
    # the four terms
    added = []
    for term, pat in WORDS.items():
        if (rid, term) in NOT_TERM: continue
        if re.search(pat, text + '\n' + r['title'], re.I):
            cites.append({'to': term, 'rel': 'USES', 'sections': []}); added.append(term)
    title = r['title']
    if rid in INVALIDATED:
        for old, new in INVALIDATED[rid]:
            if old == title: title = new
            else: text = once(text, old, new, rid)
    fields, parts = parse(r['kind'], text)
    for f in removed_fields:
        assert f not in fields, (rid, f)
    if r['kind'] == 'UC':
        pass
    # dedupe edges
    seen, ded = set(), []
    for c in cites:
        k = (c['to'], c['rel'], tuple(c['sections']), c.get('from'))
        if k in seen: continue
        seen.add(k); ded.append(c)
    # a part-held edge needs its part
    keys = {p['key'] for p in parts}
    for c in ded:
        if c.get('from'):
            assert c['from'] in keys, (rid, c)
    records.append({'id': NEW[rid], 'kind': r['kind'], 'title': title, 'text': text, 'fields': fields,
                    'parts': parts, 'cites': ded, 'supersedes': [rid], '_added': added})

out = [dict(t, fields={}, parts=[], supersedes=[]) for t in TERMS] + records
for x in out:
    for o in list(S2) + list(NEW):
        assert o not in x['text'], (x['id'], o)
added = {x['id']: x.pop('_added', []) for x in out}
json.dump(out, open(OUT + '/ul-four-terms.json', 'w'), indent=1, ensure_ascii=False)
open(OUT + '/ul-four-terms.json', 'a').write('\n')
json.dump({'new': NEW, 'added_uses': added, 'absorbed': absorbed, 'stale': stale, 'terms': [HANDLE, EDGE, RETIRE, INVAR]},
          open(S + '/ft-meta.json', 'w'), indent=1)
print(len(out), 'records;', len(absorbed), 'edit-list entries absorbed;',
      sum(1 for v in added.values() if v), 'successors take a USES edge to a new term')
