import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

# This draft follows uc-write-rules: the use cases it supersedes are that draft's successors,
# read from its JSON, not from the store, where they stand only once it is accepted.
UC_WRITE_RULES = R + '/rework-material/drafts/uc-write-rules/uc-write-rules.json'

RULE, NEW_RULE_ID = 'BR-20261203-xkmb', 'BR-20261203-5x6q'
EDGE, BLOCK_REPLY, CITATION = 'UL-20261203-40yg', 'UI-20261203-0r5b', 'UL-20261015-aycy'
CREATE, REVISE, AGREE, REVIEW, CHANGE = ('UC-20261203-p6hr', 'UC-20261203-4fse', 'UC-20261203-8nmh',
                                         'UC-20261203-mbjd', 'UC-20261203-23zk')
NEW = {RULE: NEW_RULE_ID, CREATE: 'UC-20261203-sk57', REVISE: 'UC-20261203-g2mb', AGREE: 'UC-20261203-1g6y',
       REVIEW: 'UC-20261203-k2yq', CHANGE: 'UC-20261203-hf59'}

OLD_LINE = 'Rule: A record of a proposal cites and uses only standing records and records of its own proposal.'
NEW_LINE = ('Rule: Leaving out each edge from a record to a record it supersedes, a record of a proposal '
            'has edges only to standing records and records of its own proposal.')
EXAMPLE = ('7. The one where the called use case is in another proposal\n'
           'Given Ola\'s open proposal proposes the use case "Pay a fine"\n'
           'When Mara proposes a use case whose step 3 calls it\n'
           'Then the recs files refuse the proposal, naming Ola\'s proposal')

# Agree to a proposal, 5c and 5c2: (old, new, the term uses dropped, the term uses added)
AGREE_EDITS = [
 ('5c. A record of the proposal cites or uses a record that no longer stands:',
  '5c. A record of the proposal has an edge to a record that no longer stands and that it does not supersede:',
  [], [EDGE]),
 ('5c2. The agent tells the record keeper each citation that refused it and what the records now say of the record it names.',
  '5c2. The agent tells the record keeper each edge that refused it and what the records now say of the record it links to.',
  [CITATION], [EDGE])]


def live(i):
    out = subprocess.run([R + '/recs_db/recs-db', '--json', 'show', i], cwd=R + '/recs_db',
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


def edge(c):
    return {'to': NEW.get(c['to'], c['to']), 'rel': c['rel'], 'sections': c['sections'] or [],
            **({'from': c['from']} if c.get('from') else {})}


out = []

# the rule
d = live(RULE)
assert d['status'] == 'Accepted', RULE
text = d['record']['text']
assert text.count(OLD_LINE) == 1
text = text.replace(OLD_LINE, NEW_LINE).rstrip('\n') + '\n\n' + EXAMPLE + '\n'
cites = [edge(c) for c in d['cites']]
assert not any(c['to'] == EDGE for c in cites)
cites.append({'to': EDGE, 'rel': 'USES', 'sections': []})
cites.append({'to': BLOCK_REPLY, 'rel': 'CITES', 'sections': [], 'from': '7'})
fields, parts = parse('BR', text)
assert [p['text'] for p in parts[:6]] == [p['text'] for p in d['parts']]
assert [p['key'] for p in parts] == [str(n) for n in range(1, 8)]
out.append({'id': NEW_RULE_ID, 'kind': 'BR', 'title': d['record']['title'], 'text': text, 'fields': fields,
            'parts': parts, 'cites': cites, 'supersedes': [RULE]})

# the use cases, as uc-write-rules has them
ucs = {r['id']: r for r in json.load(open(UC_WRITE_RULES))}
assert set(ucs) == {CREATE, REVISE, AGREE, REVIEW, CHANGE}
for old in (CREATE, REVISE, AGREE, REVIEW, CHANGE):
    r = ucs[old]
    text, cites = r['text'], [edge(c) for c in r['cites']]
    if RULE in text:
        assert text.count(f'`{RULE}: ') == 1, old
        text = text.replace(f'`{RULE}: ', f'`{NEW_RULE_ID}: ')
    if old == AGREE:
        for was, now, drop, add in AGREE_EDITS:
            assert text.count(was) == 1, was
            text = text.replace(was, now)
            part = was.split('.')[0]
            for t in drop:
                n = len(cites)
                cites = [c for c in cites if not (c['to'] == t and c.get('from') == part)]
                assert len(cites) == n - 1, (part, t)
            for t in add:
                assert not any(c['to'] == t and c.get('from') == part for c in cites), (part, t)
                cites.append({'to': t, 'rel': 'USES', 'sections': [], 'from': part})
    for o in NEW:
        assert o not in text, (old, o)
    fields, parts = parse('UC', text)
    assert fields == r['fields'], old
    assert [p['key'] for p in parts] == [p['key'] for p in r['parts']], old
    out.append({'id': NEW[old], 'kind': 'UC', 'title': r['title'], 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': [old]})

with open(S + '/br-proposal-edges.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')
