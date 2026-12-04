import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

EDGE, CITATION = 'UL-20261203-40yg', 'UL-20261015-aycy'
AGREE, REVIEW, FIND = 'UC-20261203-1g6y', 'UC-20261203-k2yq', 'UC-20261203-zmam'
VALIDATE, REVISE, CREATE, CHANGE = 'UC-20261203-ym03', 'UC-20261203-g2mb', 'UC-20261203-sk57', 'UC-20261203-hf59'
NEW = {AGREE: 'UC-20261204-fbfk', REVIEW: 'UC-20261204-esee', FIND: 'UC-20261204-bmvj',
       VALIDATE: 'UC-20261204-hwtm', REVISE: 'UC-20261204-xg7w', CREATE: 'UC-20261204-9g0x',
       CHANGE: 'UC-20261204-pabt'}
LEAVE_OUT = 'Leaving out each edge from a record to a record it supersedes, '

# the decision's three: (old, new, the term uses dropped, the term uses added)
EDITS = {
 AGREE: [
  ('6. The recs files give the agent each standing record and each open proposal that cites, uses, supersedes or retires a record the proposal superseded or retired.',
   '6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.',
   [CITATION], [EDGE]),
  ('6a. Nothing cites, uses, supersedes or retires a record the proposal superseded or retired: the use case succeeds.',
   '6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.',
   [], [EDGE])],
 REVIEW: [
  ('3a1. The recs files give the agent each record that cites or uses it, and each record that cites or uses those.',
   '3a1. ' + LEAVE_OUT + 'the recs files give the agent each record that has an edge to it, and each record that has an edge to those.',
   [CITATION], [EDGE])],
 FIND: [
  ('1. The recs files give the agent each record that cites or uses a record the proposal supersedes or retires, and each record that cites or uses those.',
   '1. ' + LEAVE_OUT + 'the recs files give the agent each record that has an edge to a record the proposal supersedes or retires, and each record that has an edge to those.',
   [CITATION], [EDGE])],
 CREATE: [
  ('6. The agent proposes the record, with a successor for each record that holds an invalidated sentence.',
   '6. The agent proposes the record, with a successor for each record that holds an invalidated sentence and, ' + LEAVE_OUT[0].lower() + LEAVE_OUT[1:] + 'for each record that has an edge to a record the proposal supersedes or retires.',
   [], [EDGE])],
 REVISE: [
  ('4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence.',
   '4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence and, ' + LEAVE_OUT[0].lower() + LEAVE_OUT[1:] + 'for each record that has an edge to a record the proposal supersedes or retires.',
   [], [EDGE])],
 VALIDATE: [
  ('2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one.',
   '2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one and, ' + LEAVE_OUT[0].lower() + LEAVE_OUT[1:] + 'for each record that has an edge to a record the proposal supersedes or retires.',
   [], [EDGE])]}

# the success guarantees: (old, new); the record-level USES edge to Edge is added with them
GUARANTEE = {
 CREATE: ('The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates.',
          'The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates and, ' + LEAVE_OUT[0].lower() + LEAVE_OUT[1:] + 'for each record that has an edge to a record the proposal supersedes or retires.'),
 REVISE: ('The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate.',
          'The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate and, ' + LEAVE_OUT[0].lower() + LEAVE_OUT[1:] + 'for each record that has an edge to a record the proposal supersedes or retires.')}

# Validate a proposal against the standing records: a new extension after 2a1, and its edges
NEW_EXT = {VALIDATE: (
 '    2a1. The agent names the invalidated sentence and the record that holds it; the use case fails.\n',
 '2b. ' + LEAVE_OUT + 'a record that has an edge to a record the proposal supersedes or retires has no successor in it:\n'
 '    2b1. The agent names the record and the edge; the use case fails.\n',
 [('2b', ['UL-20261015-0twc', EDGE, 'UL-20261202-za86', 'UL-20261015-5wrg']),
  ('2b1', ['UL-20261202-zd85', 'UL-20261015-0twc', EDGE])])}


def live(i):
    out = subprocess.run([R + '/recs_db/recs-db', '--json', 'show', i], cwd=R + '/recs_db',
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


out = []
for old in (AGREE, REVIEW, FIND, VALIDATE, REVISE, CREATE, CHANGE):
    d = live(old)
    r = d['record']
    assert d['status'] == 'Accepted', old
    text = r['text']
    cites = [{'to': NEW.get(c['to'], c['to']), 'rel': c['rel'], 'sections': c['sections'] or [],
              **({'from': c['from']} if c['from'] else {})} for c in d['cites']]
    for was, now, drop, add in EDITS.get(old, []):
        assert text.count(was) == 1, was
        text = text.replace(was, now)
        part = was.split('.')[0]
        for t in drop:
            n = len(cites)
            cites = [c for c in cites if not (c['to'] == t and c.get('from') == part)]
            assert len(cites) == n - 1, (old, part, t)
        for t in add:
            assert not any(c['to'] == t and c.get('from') == part for c in cites), (old, part, t)
            cites.append({'to': t, 'rel': 'USES', 'sections': [], 'from': part})
    want = {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}
    if old in GUARANTEE:
        was, now = GUARANTEE[old]
        assert text.count(was) == 1 and want['success_guarantee'] == was, old
        text = text.replace(was, now)
        want['success_guarantee'] = now
        assert not any(c['to'] == EDGE and 'from' not in c for c in cites), old
        cites.append({'to': EDGE, 'rel': 'USES', 'sections': []})
    keys = [p['key'] for p in d['parts']]
    if old in NEW_EXT:
        after, ext, uses = NEW_EXT[old]
        assert text.count(after) == 1, old
        text = text.replace(after, after + ext)
        keys = keys[:keys.index('2a1') + 1] + [k for k, _ in uses] + keys[keys.index('2a1') + 1:]
        for part, terms in uses:
            cites += [{'to': t, 'rel': 'USES', 'sections': [], 'from': part} for t in terms]
    for o in NEW:
        assert o not in text, (old, o)
    fields, parts = parse('UC', text)
    assert fields == want, old
    assert [p['key'] for p in parts] == keys, old
    if old not in EDITS:
        assert [p['text'] for p in parts] == [p['text'] for p in d['parts']], old
    out.append({'id': NEW[old], 'kind': 'UC', 'title': r['title'], 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': [old]})

with open(S + '/uc-every-edge.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')
