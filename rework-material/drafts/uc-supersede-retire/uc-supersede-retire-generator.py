import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

# terms
RK, AGENT, STANDING, RECORD = 'UL-20261015-5dhq', 'UL-20261202-zd85', 'UL-20261015-b7wy', 'UL-20261015-0twc'
SUCCESSOR, CATEGORY, PROPOSAL, PROPOSED = 'UL-20261015-5wrg', 'UL-20261015-3avc', 'UL-20261202-za86', 'UL-20261015-qzvs'
ACCEPTED, RETIRED, SUPERSEDED, RETIREMENT = 'UL-20261015-x3nr', 'UL-20261015-t5vd', 'UL-20261015-sc9n', 'UL-20261203-ecyy'
RECS_FILES = 'UL-20261128-h0vf'

# records the new use cases call or cite
DRAFT, FIND = 'UC-20261203-4y25', 'UC-20261204-bmvj'
SKILLS = 'ADR-20261203-2rnh'
PROPOSAL_FILE, PROPOSAL_JSON = 'IO-20261203-cv30', 'IO-20261203-y7ak'
NO_LONGER_STANDS, WRITE_RULE_REFUSED = 'UI-20261203-4prr', 'UI-20261203-0r5b'
RETIREMENT_DD = 'DD-20261203-5ndw'
ONLY_STANDING_SUPERSEDED, ONLY_STANDING_RETIRED = 'BR-20261203-8rrx', 'BR-20261203-r6hv'
WRITE_RULES = ['BR-20261203-fkvg', 'BR-20261203-kn0t', 'BR-20261203-m1r8', 'BR-20261203-31qg',
               'BR-20261203-5x6q', 'BR-20261203-qbmq', 'BR-20261203-5ybq', 'BR-20261203-6c5x']

# superseded, and their successors
WEWG, ZB7E = 'UW-20261014-wewg', 'UW-20261014-zb7e'
CREATE, REVIEW, AGREE, CHANGE = 'UC-20261204-9g0x', 'UC-20261204-esee', 'UC-20261204-fbfk', 'UC-20261204-pabt'
SHOWS = 'UI-20261204-p45q'
SUPERSEDE_NEW, RETIRE_NEW = 'UC-20261204-az8b', 'UC-20261204-q7kk'
NEW = {WEWG: SUPERSEDE_NEW, ZB7E: RETIRE_NEW, CREATE: 'UC-20261204-w6ms', REVIEW: 'UC-20261204-9c74',
       AGREE: 'UC-20261204-rhyh', CHANGE: 'UC-20261204-grnt', SHOWS: 'UI-20261204-e8m4'}


def live(i):
    out = subprocess.run([R + '/recs_db/recs-db', '--json', 'show', i], cwd=R + '/recs_db',
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


def title(i):
    return live(i)['record']['title']


def br_line(ids):
    return '; '.join('`%s: %s`' % (i, title(i)) for i in ids)


HEAD = """** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Minimal guarantee
The standing records are as they were.

"""

SUPERSEDE_TEXT = HEAD + """** Success guarantee
The proposal is made: the successor proposed, with a successor proposed for each record it changes.

** Stakeholders and interests
- i1. Record keeper – wants what has changed in what a standing record decides drafted as its successor, with every sentence it invalidates found.
- i2. Record keeper – wants no other record keeper's change lost or overwritten.

** Main success scenario
1. The record keeper tells the agent which standing record to supersede, and what has changed in what it decides.
2. The agent validates that the record still stands.
3. The agent _drafts the successor in its category's form_.
4. The agent _finds what the proposal changes_.
5. The agent proposes the successor, with each successor drafted at 4.

** Extensions
2a. The record no longer stands:
    2a1. The agent names the record and the change that took it out of standing; the use case fails.
3a. Only part of what the record decides has changed:
    3a1. The agent _drafts a successor in its category's form_ for the part that still holds, carried over in its own words; continue at 4.
5a. A record the proposal supersedes no longer stands:
    5a1. The recs files refuse the proposal.
    5a2. The agent names the record and the change that took it out of standing; back to 2.
5b. A write rule refuses the proposal:
    5b1. The agent tells the record keeper each rule that refused it and what it found; back to 3.

** Technology and data variations
var 1. The record keeper names one standing record, or several that one successor replaces.

** Business rules
- 2: {only_superseded}
- 5a1: {only_superseded}
- 5b1: {write_rules}
"""

RETIRE_TEXT = HEAD + """** Success guarantee
The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes.

** Stakeholders and interests
- i1. Record keeper – wants a standing record that no longer holds taken out of the standing records with the reason why, with every sentence its retirement invalidates found.
- i2. Record keeper – wants no other record keeper's change lost or overwritten.

** Main success scenario
1. The record keeper tells the agent which standing record no longer holds, and why.
2. The agent validates that the record still stands.
3. The agent validates that nothing replaces the record.
4. The agent _finds what the proposal changes_.
5. The agent proposes the record's retirement with its reason, with each successor drafted at 4.

** Extensions
1a. The record keeper gives no reason:
    1a1. The agent asks the record keeper why the record no longer holds; continue at 2.
2a. The record no longer stands:
    2a1. The agent names the record and the change that took it out of standing; the use case fails.
3a. Something replaces the record:
    3a1. The agent shows the record keeper what replaces it.
    3a2. The record keeper _supersedes the accepted record_; the use case fails.
5a. A record the proposal supersedes or retires no longer stands:
    5a1. The recs files refuse the proposal.
    5a2. The agent names the record and the change that took it out of standing; back to 2.
5b. A write rule refuses the proposal:
    5b1. The agent tells the record keeper each rule that refused it and what it found; back to 4.

** Business rules
- 2: {only_retired}
- 5a1: {only_superseded}; {only_retired}
- 5b1: {write_rules}
"""


def e(part, rel, to, sections=()):
    return {'to': to, 'rel': rel, 'sections': list(sections), 'from': part}


def uses(part, *terms):
    return [e(part, 'USES', t) for t in terms]


WRITE_RULE_EDGES = lambda part: [e(part, 'CITES', b) for b in WRITE_RULES] + [e(part, 'CITES', WRITE_RULE_REFUSED)]

SUPERSEDE_EDGES = (
    uses('1', RK, AGENT, STANDING, SUPERSEDED)
    + [e('2', 'CITES', ONLY_STANDING_SUPERSEDED)] + uses('2', AGENT, STANDING)
    + [e('3', 'CALLS', DRAFT), e('3', 'CITES', SKILLS, ['Context'])] + uses('3', AGENT, SUCCESSOR, CATEGORY)
    + [e('4', 'CALLS', FIND), e('4', 'CITES', SKILLS, ['Context'])] + uses('4', AGENT, PROPOSAL)
    + [e('5', 'CITES', PROPOSAL_FILE), e('5', 'CITES', PROPOSAL_JSON)] + uses('5', AGENT, SUCCESSOR, PROPOSED)
    + uses('2a', STANDING, RECORD)
    + [e('2a1', 'CITES', NO_LONGER_STANDS)] + uses('2a1', AGENT, RECORD)
    + uses('3a', RECORD)
    + [e('3a1', 'CALLS', DRAFT)] + uses('3a1', AGENT, SUCCESSOR, CATEGORY)
    + uses('5a', STANDING, RECORD, PROPOSAL, SUPERSEDED)
    + [e('5a1', 'CITES', ONLY_STANDING_SUPERSEDED)] + uses('5a1', RECS_FILES, PROPOSAL)
    + [e('5a2', 'CITES', NO_LONGER_STANDS)] + uses('5a2', AGENT, RECORD)
    + WRITE_RULE_EDGES('5b1') + uses('5b1', AGENT, RK)
    + uses('var 1', RK, STANDING, SUCCESSOR)
    + [{'to': RECS_FILES, 'rel': 'USES', 'sections': []}])

RETIRE_EDGES = (
    uses('1', RK, AGENT, STANDING, RECORD)
    + [e('2', 'CITES', ONLY_STANDING_RETIRED)] + uses('2', AGENT, STANDING)
    + uses('3', AGENT, RECORD)
    + [e('4', 'CALLS', FIND), e('4', 'CITES', SKILLS, ['Context'])] + uses('4', AGENT, PROPOSAL)
    + [e('5', 'CITES', PROPOSAL_FILE), e('5', 'CITES', PROPOSAL_JSON)] + uses('5', AGENT, RETIREMENT, SUCCESSOR, PROPOSED)
    + uses('1a', RK)
    + [e('1a1', 'CITES', RETIREMENT_DD, ['v1'])] + uses('1a1', AGENT, RK, RECORD)
    + uses('2a', STANDING, RECORD)
    + [e('2a1', 'CITES', NO_LONGER_STANDS)] + uses('2a1', AGENT, RECORD)
    + uses('3a', RECORD)
    + uses('3a1', AGENT, RK)
    + [e('3a2', 'CALLS', SUPERSEDE_NEW)] + uses('3a2', RK, ACCEPTED, RECORD)
    + uses('5a', STANDING, RECORD, PROPOSAL, SUPERSEDED, RETIRED)
    + [e('5a1', 'CITES', ONLY_STANDING_SUPERSEDED), e('5a1', 'CITES', ONLY_STANDING_RETIRED)] + uses('5a1', RECS_FILES, PROPOSAL)
    + [e('5a2', 'CITES', NO_LONGER_STANDS)] + uses('5a2', AGENT, RECORD)
    + WRITE_RULE_EDGES('5b1') + uses('5b1', AGENT, RK)
    + [{'to': RECS_FILES, 'rel': 'USES', 'sections': []}])

# Create a proposal §3a: superseding is reachable from it (the seven things, item 2)
CREATE_EDIT = (
    '3a. A standing record already decides it: the agent shows the record keeper that record; the use case fails.',
    '3a. A standing record already decides it:\n'
    '    3a1. The agent shows the record keeper that record.\n'
    '    3a2. The record keeper _supersedes the accepted record_; the use case succeeds.\n'
    '    3a2a. The record keeper leaves that record as it is: the use case fails.',
    # (part, edges dropped as (rel, to), edges added)
    [('3a', [('USES', AGENT)], []),
     ('3a1', [], uses('3a1', AGENT, RK, RECORD)),
     ('3a2', [], [e('3a2', 'CALLS', SUPERSEDE_NEW)] + uses('3a2', RK, ACCEPTED, RECORD)),
     ('3a2a', [], uses('3a2a', RK, RECORD))])

# The reply that shows a proposal: each retirement and its reason (item 4)
SHOWS_EDITS = [
 ("- opens by saying what the change proposes. Say 'This change proposes [number of records].'\n"
  "- gives each proposed record by its record name;\n",
  "- opens by saying what the change proposes and retires. Say 'This change proposes [number of records].' Where it also retires records, say 'This change proposes [number of records] and retires [number of records].', and where it only retires them, 'This change retires [number of records].'\n"
  "- gives each proposed record by its record name;\n"
  "- then gives each retirement: the record name of the record it retires, then its reason quoted exactly in a code block. Say 'Retires [record name of the record it retires]:'\n"),
 ("Example, shown again after a revision added a successor:\n",
  "Example, for a proposal that retires one record and invalidates no sentence:\n\n"
  "    This change retires one record.\n\n"
  "    Retires `EX-16: Print a receipt for every loan`:\n\n"
  "        The library emails each borrower the details of every loan.\n\n"
  "    The proposal, with each record's text, is in proposals/loan-receipts.org.\n\n"
  "    This change does not invalidate standing records.\n\n"
  "    Agree, revise, defer or abandon?\n\n"
  "Example, shown again after a revision added a successor:\n")]

out = []

# the two user goals
fmt = {'only_superseded': br_line([ONLY_STANDING_SUPERSEDED]), 'only_retired': br_line([ONLY_STANDING_RETIRED]),
       'write_rules': br_line(WRITE_RULES)}
for old, ttl, text, cites in ((WEWG, 'Supersede an accepted record', SUPERSEDE_TEXT, SUPERSEDE_EDGES),
                              (ZB7E, 'Retire an accepted record', RETIRE_TEXT, RETIRE_EDGES)):
    assert live(old)['status'] == 'Accepted', old
    text = text.format(**fmt)
    fields, parts = parse('UC', text)
    keys = {p['key'] for p in parts}
    assert all(c['from'] in keys for c in cites if 'from' in c), (old, [c['from'] for c in cites if c.get('from') not in keys and 'from' in c])
    pairs = [(c.get('from'), c['rel'], c['to']) for c in cites]
    assert len(pairs) == len(set(pairs)), old
    out.append({'id': NEW[old], 'kind': 'UC', 'title': ttl, 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': [old]})

for old in (CREATE, REVIEW, AGREE, CHANGE, SHOWS):
    d = live(old)
    r = d['record']
    assert d['status'] == 'Accepted', old
    text = r['text']
    cites = [{'to': NEW.get(c['to'], c['to']), 'rel': c['rel'], 'sections': c['sections'] or [],
              **({'from': c['from']} if c['from'] else {})} for c in d['cites']]
    if old == CREATE:
        was, now, edits = CREATE_EDIT
        assert text.count(was) == 1
        text = text.replace(was, now)
        for part, drop, add in edits:
            for rel, t in drop:
                n = len(cites)
                cites = [c for c in cites if not (c['to'] == t and c['rel'] == rel and c.get('from') == part)]
                assert len(cites) == n - 1, (part, t)
            cites += add
    if old == CHANGE:
        cites += [e('var 1', 'CALLS', SUPERSEDE_NEW), e('var 1', 'CALLS', RETIRE_NEW)]
    if r['kind'] == 'UI':
        for was, now in SHOWS_EDITS:
            assert text.count(was) == 1, was
            text = text.replace(was, now)
        for t in (RETIREMENT, RETIRED):
            assert not any(c['to'] == t for c in cites)
            cites.append({'to': t, 'rel': 'USES', 'sections': []})
        out.append({'id': NEW[old], 'kind': 'UI', 'title': r['title'], 'text': text, 'fields': {},
                    'parts': [], 'cites': cites, 'supersedes': [old]})
        continue
    want = {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}
    fields, parts = parse('UC', text)
    assert fields == want, old
    keys = {p['key'] for p in parts}
    assert all(c['from'] in keys for c in cites if 'from' in c), old
    if old != CREATE:
        assert text == r['text'], old
        assert [p['text'] for p in parts] == [p['text'] for p in d['parts']], old
    out.append({'id': NEW[old], 'kind': 'UC', 'title': r['title'], 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': [old]})

for rec in out:
    for o in NEW:
        assert not any(c['to'] == o for c in rec['cites']), (rec['id'], o)

with open(S + '/uc-supersede-retire.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')
