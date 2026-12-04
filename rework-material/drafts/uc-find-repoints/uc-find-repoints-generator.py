import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

# terms
RK, AGENT, RECORD, PROPOSAL = 'UL-20261015-5dhq', 'UL-20261202-zd85', 'UL-20261015-0twc', 'UL-20261202-za86'
SUCCESSOR, SECTION, EDGE, CITATION = 'UL-20261015-5wrg', 'UL-20261027-1z2h', 'UL-20261203-40yg', 'UL-20261015-aycy'
SUPERSEDED, RETIRED = 'UL-20261015-sc9n', 'UL-20261015-t5vd'

FIND, SWEEP_F = 'UC-20261204-bmvj', 'F-20261027-v2mt'
FIND_NEW, RULE = 'UC-20261204-zh3z', 'BR-20261204-8qcq'
RULE_TITLE = 'An updated edge goes to the successor and sections that carry what its record rests on'

# every record with an edge to Find what a proposal changes, and their callers in turn
CREATE, REVISE, VALIDATE, REVIEW = 'UC-20261204-w6ms', 'UC-20261204-xg7w', 'UC-20261204-hwtm', 'UC-20261204-9c74'
SUPERSEDE, RETIRE, AGREE, CHANGE = 'UC-20261204-az8b', 'UC-20261204-q7kk', 'UC-20261204-rhyh', 'UC-20261204-grnt'
NEW = {FIND: FIND_NEW, CREATE: 'UC-20261204-y8p5', REVISE: 'UC-20261204-ky5x', VALIDATE: 'UC-20261204-14yg',
       REVIEW: 'UC-20261204-j6j5', SUPERSEDE: 'UC-20261204-zs2h', RETIRE: 'UC-20261204-p009',
       AGREE: 'UC-20261204-jz3w', CHANGE: 'UC-20261204-j8yx'}


def live(i):
    out = subprocess.run([R + '/recs_db/recs-db', '--json', 'show', i], cwd=R + '/recs_db',
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


def e(part, rel, to, sections=()):
    return {'to': to, 'rel': rel, 'sections': list(sections), 'from': part}


def uses(part, *terms):
    return [e(part, 'USES', t) for t in terms]


RULE_TEXT = """Rule: A successor drafted for a record that has an edge to a record the proposal supersedes or retires has that edge instead to each successor that carries what the record rests on, read against that successor, naming the successor's sections that carry it; where no successor carries it, the successor drafted has no such edge.

1. The one where the cited step moves
Given step 2 of the use case `EX-5: Return a book` cites step 4 of `EX-3: Renew a loan`, which refuses a reserved book
  And Ola's proposal supersedes `EX-3: Renew a loan` with `EX-9: Renew a loan`, which refuses a reserved book at its step 5
When the agent drafts the successor of `EX-5: Return a book`
Then its step 2 cites step 5 of `EX-9: Renew a loan`

2. The one where the cited record is split in two
Given step 3 of `EX-5: Return a book` cites `EX-4: A loan lasts 14 days and renews twice` for the date the book is due
  And Ola's proposal supersedes `EX-4: A loan lasts 14 days and renews twice` with `EX-11: A loan lasts 14 days` and `EX-12: A loan renews twice`
When the agent drafts the successor of `EX-5: Return a book`
Then its step 3 cites `EX-11: A loan lasts 14 days`, and not `EX-12: A loan renews twice`

3. The one where the used term is superseded
Given step 1 of `EX-5: Return a book` uses the term `EX-2: Loan`
  And Ola's proposal supersedes `EX-2: Loan` with `EX-13: Loan`
When the agent drafts the successor of `EX-5: Return a book`
Then its step 1 uses `EX-13: Loan`

4. The one where the cited record is retired
Given step 4 of `EX-5: Return a book` cites `EX-6: A late book is fined`
  And Ola's proposal retires `EX-6: A late book is fined`
When the agent drafts the successor of `EX-5: Return a book`
Then its step 4 has no edge to `EX-6: A late book is fined`
"""

RULE_EDGES = [{'to': t, 'rel': 'USES', 'sections': []}
              for t in (RECORD, EDGE, PROPOSAL, SUPERSEDED, RETIRED, SUCCESSOR, SECTION, CITATION)]

# Find what a proposal changes: 7 cites the rule; 7a takes an unclear one to the record keeper
FIND_EDITS = [
 ('5a. The proposal invalidates no sentence: continue at 7.\n',
  '5a. The proposal invalidates no sentence: continue at 7.\n'
  '7a. The agent cannot tell which successor, or which of its sections, carries what a record rests on:\n'
  '    7a1. The agent shows the record keeper the record\'s citation of the record the proposal supersedes, with each of its successors.\n'
  '    7a2. The record keeper says which successor and sections carry it, or that none does; back to 7.\n'),
 ('- 5: `BR-20261202-zjpd: Withdrawn records, abandoned records and plans hold no invalidated sentence`\n',
  '- 5: `BR-20261202-zjpd: Withdrawn records, abandoned records and plans hold no invalidated sentence`\n'
  '- 7: `%s: %s`\n' % (RULE, RULE_TITLE))]
FIND_ADDED = ([e('7', 'CITES', RULE)]
              + uses('7a', AGENT, SUCCESSOR, SECTION, RECORD)
              + uses('7a1', AGENT, RK, RECORD, CITATION, SUCCESSOR)
              + uses('7a2', RK, SUCCESSOR, SECTION))

out = []

# the business rule
assert live(SWEEP_F)['status'] == 'Accepted'
fields, parts = parse('BR', RULE_TEXT)
assert [p['key'] for p in parts] == ['1', '2', '3', '4']
out.append({'id': RULE, 'kind': 'BR', 'title': RULE_TITLE, 'text': RULE_TEXT, 'fields': fields,
            'parts': parts, 'cites': RULE_EDGES, 'supersedes': [SWEEP_F]})

for old in (FIND, CREATE, REVISE, VALIDATE, REVIEW, SUPERSEDE, RETIRE, AGREE, CHANGE):
    d = live(old)
    r = d['record']
    assert d['status'] == 'Accepted', old
    text = r['text']
    cites = [{'to': NEW.get(c['to'], c['to']), 'rel': c['rel'], 'sections': c['sections'] or [],
              **({'from': c['from']} if c['from'] else {})} for c in d['cites']]
    supersedes = [old]
    if old == FIND:
        for was, now in FIND_EDITS:
            assert text.count(was) == 1, was
            text = text.replace(was, now)
        cites += FIND_ADDED
        supersedes.append(SWEEP_F)
    else:
        # edge only: the text is the old text exactly, and some edge changed
        assert any(c['to'] in NEW for c in d['cites']), old
    want = {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}
    fields, parts = parse('UC', text)
    assert fields == want, old
    keys = {p['key'] for p in parts}
    assert all(c['from'] in keys for c in cites if 'from' in c), old
    pairs = [(c.get('from'), c['rel'], c['to'], tuple(c['sections'])) for c in cites]
    assert len(pairs) == len(set(pairs)), old
    if old != FIND:
        assert text == r['text'], old
        assert [(p['key'], p['text']) for p in parts] == [(p['key'], p['text']) for p in d['parts']], old
    else:
        oldp = [(p['key'], p['text']) for p in d['parts']]
        newp = [(p['key'], p['text']) for p in parts]
        assert all(p in newp for p in oldp), 'Find keeps every part as it was'
        assert [k for k, _ in newp if (k, _) not in oldp] == ['7a', '7a1', '7a2']
    out.append({'id': NEW[old], 'kind': 'UC', 'title': r['title'], 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': supersedes})

for rec in out:
    for o in NEW:
        assert not any(c['to'] == o for c in rec['cites']), (rec['id'], o)

with open(S + '/uc-find-repoints.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')
