import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

# terms
EDGE, CITATION, RECORD, SUCCESSOR = 'UL-20261203-40yg', 'UL-20261015-aycy', 'UL-20261015-0twc', 'UL-20261015-5wrg'
SUPERSEDED, RETIRED, PROPOSAL, AGENT = 'UL-20261015-sc9n', 'UL-20261015-t5vd', 'UL-20261202-za86', 'UL-20261202-zd85'
INVALIDATED = 'UL-20261128-yyb8'

AGREE, REVIEW, FIND = 'UC-20261203-1g6y', 'UC-20261203-k2yq', 'UC-20261203-zmam'
VALIDATE, REVISE, CREATE, CHANGE = 'UC-20261203-ym03', 'UC-20261203-g2mb', 'UC-20261203-sk57', 'UC-20261203-hf59'
NEW = {AGREE: 'UC-20261204-fbfk', REVIEW: 'UC-20261204-esee', FIND: 'UC-20261204-bmvj',
       VALIDATE: 'UC-20261204-hwtm', REVISE: 'UC-20261204-xg7w', CREATE: 'UC-20261204-9g0x',
       CHANGE: 'UC-20261204-pabt'}
MISSING, SHOWS = 'UI-20261203-kqgc', 'UI-20261203-2qxr'
NEW.update({MISSING: 'UI-20261204-2fg0', SHOWS: 'UI-20261204-p45q'})
# the subfunction's new title (record keeper, 2026-12-04)
TITLE = {FIND: 'Find what a proposal changes',
         MISSING: 'The reply that tells the record keeper a record the proposal changes has no successor'}
LEAVE_OUT = 'Leaving out each edge from a record to a record it supersedes, '

# Each edit: (old text, new text, {part: (term uses dropped, edges added)}); an edge added is
# (rel, to). Parts not named keep their edges; a part key renamed is in RENAME.
EDITS = {
 AGREE: [
  ('6. The recs files give the agent each standing record and each open proposal that cites, uses, supersedes or retires a record the proposal superseded or retired.',
   '6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.',
   {'6': ([CITATION], [('USES', EDGE)])}),
  ('6a. Nothing cites, uses, supersedes or retires a record the proposal superseded or retired: the use case succeeds.',
   '6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.',
   {'6a': ([], [('USES', EDGE)])})],
 REVIEW: [
  ('3a1. The recs files give the agent each record that cites or uses it, and each record that cites or uses those.',
   '3a1. The agent _finds what the proposal changes_.',
   {'3a1': ([RECORD, CITATION], [('CALLS', FIND), ('USES', PROPOSAL)])})],
 FIND: [
  ('1. The recs files give the agent each record that cites or uses a record the proposal supersedes or retires, and each record that cites or uses those.',
   '1. ' + LEAVE_OUT + 'the recs files give the agent each record that has an edge to a record the proposal supersedes or retires, and each record that has an edge to those.',
   {'1': ([CITATION], [('USES', EDGE)])}),
  ('3. The agent vets that list, keeping each record that bears on the proposal.\n'
   '4. The agent finds each sentence in the records given and kept that the proposal invalidates.\n'
   '5. The agent drafts the wording that replaces each invalidated sentence.',
   '3. The agent vets that list, keeping each record that bears on the proposal.\n'
   '4. The agent examines each record given and kept, and follows the edges on past a record that needs no change of its own.\n'
   '5. The agent finds each sentence in the records examined that the proposal invalidates.\n'
   '6. The agent drafts the wording that replaces each invalidated sentence.\n'
   '7. Leaving out each edge from a record to a record it supersedes, and each record the proposal retires, the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least, and for each record that holds an invalidated sentence.',
   {'4': ([], [('USES', AGENT), ('USES', RECORD), ('USES', EDGE)]),
    '7': ([], [('USES', AGENT), ('USES', SUCCESSOR), ('USES', RECORD), ('USES', EDGE), ('USES', PROPOSAL),
               ('USES', SUPERSEDED), ('USES', RETIRED), ('USES', INVALIDATED)])}),
  ('4a. The proposal invalidates no sentence: the use case succeeds.',
   '5a. The proposal invalidates no sentence: continue at 7.', {}),
  ('- 4: `BR-20261202-zjpd', '- 5: `BR-20261202-zjpd', {})],
 VALIDATE: [
  ('2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one.',
   '2. The agent _finds what the proposal changes_, validating that the proposal holds each successor drafted.',
   {'2': ([INVALIDATED], [])}),
  ('2a. A sentence the proposal invalidates has no successor in it:\n'
   '    2a1. The agent names the invalidated sentence and the record that holds it; the use case fails.',
   '2a. A successor drafted at 2 is not in the proposal:\n'
   '    2a1. The agent names the record it would succeed, and each sentence the proposal invalidates in that record; the use case fails.',
   {'2a': ([INVALIDATED], [('USES', SUCCESSOR), ('USES', PROPOSAL)])})],
 REVISE: [
  ('3. The agent _finds the sentences the proposal now invalidates_.',
   '3. The agent _finds what the proposal now changes_.', {}),
  ('4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence.',
   '4. The agent revises the proposal, with each successor drafted at 3.',
   {'4': ([INVALIDATED], [])})],
 CREATE: [
  ('5. The agent _finds the sentences the proposal invalidates_.',
   '5. The agent _finds what the proposal changes_.', {}),
  ('6. The agent proposes the record, with a successor for each record that holds an invalidated sentence.',
   '6. The agent proposes the record, with each successor drafted at 5.',
   {'6': ([INVALIDATED], [])})]}

MISSING_OLD = """then 'Revise the proposal to add its replacement.'

Each citation"""
MISSING_NEW = """then 'Revise the proposal to add its replacement.'

Where the proposal changes the record only through its edge, the reply names the record the proposal supersedes or retires and the record whose edge links to it, each by its record name, and the edge by its kind. Say 'This proposal [supersedes or retires] [record name of the record it supersedes or retires], and holds no successor for [record name of the record whose edge links to it], which [cites, uses, calls, imports or belongs to] it.', then 'Revise the proposal to add a successor that updates the edge.'

Each citation"""
MISSING_EXAMPLE = """
Example, where the proposal changes the record only through its edge:

    This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it.
    Revise the proposal to add a successor that updates the edge.
"""
SHOWS_EDITS = [
 ("""- where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records.'
""",
  """- where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records.'
- then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'
"""),
 ('Example, for a proposal of two records, one of them a successor for an invalidated sentence:\n\n    This change proposes two records.\n\n    `EX-10: A withdrawn book names why it was withdrawn` (candidate)\n    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)\n',
  'Example, for a proposal of three records, one of them a successor for an invalidated sentence and one a successor whose only change is its edge:\n\n    This change proposes three records.\n\n    `EX-10: A withdrawn book names why it was withdrawn` (candidate)\n    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)\n    `EX-15: Withdraw a book`\n'),
 ("""        '[title] was withdrawn on [date], because [reason].'

    Agree, revise, defer or abandon?

Example, for a proposal of one record""",
  """        '[title] was withdrawn on [date], because [reason].'

    `EX-15: Withdraw a book` changes only its edge to `EX-12: The reply that tells a librarian a book is no longer on the shelf`.

    Agree, revise, defer or abandon?

Example, for a proposal of one record""")]

# Find's old part keys and their new ones
RENAME = {FIND: {'4': '5', '5': '6', '4a': '5a'}}

# the success guarantees: (old, new)
GUARANTEE = {
 CREATE: ('The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates.',
          'The proposal is made: the record proposed, with a successor proposed for each record it changes.'),
 REVISE: ('The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate.',
          'The proposal holds the revised records, with a successor proposed for each record they change.')}


def live(i):
    out = subprocess.run([R + '/recs_db/recs-db', '--json', 'show', i], cwd=R + '/recs_db',
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


out = []
for old in (AGREE, REVIEW, FIND, VALIDATE, REVISE, CREATE, CHANGE, MISSING, SHOWS):
    d = live(old)
    r = d['record']
    assert d['status'] == 'Accepted', old
    text = r['text']
    rename = RENAME.get(old, {})
    cites = [{'to': NEW.get(c['to'], c['to']), 'rel': c['rel'], 'sections': c['sections'] or [],
              **({'from': rename.get(c['from'], c['from'])} if c['from'] else {})} for c in d['cites']]
    for was, now, edges in EDITS.get(old, []):
        assert text.count(was) == 1, was
        text = text.replace(was, now)
        for part, (drop, add) in edges.items():
            for t in drop:
                n = len(cites)
                cites = [c for c in cites if not (c['to'] == t and c.get('from') == part)]
                assert len(cites) == n - 1, (old, part, t)
            for rel, t in add:
                t = NEW.get(t, t)
                assert not any(c['to'] == t and c.get('from') == part for c in cites), (old, part, t)
                cites.append({'to': t, 'rel': rel, 'sections': [], 'from': part})
    want = {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}
    if old in GUARANTEE:
        was, now = GUARANTEE[old]
        assert text.count(was) == 1 and want['success_guarantee'] == was, old
        text = text.replace(was, now)
        want['success_guarantee'] = now
    for o in NEW:
        assert o not in text, (old, o)
    if r['kind'] == 'UI':
        if old == MISSING:
            assert text.count(MISSING_OLD) == 1
            text = text.replace(MISSING_OLD, MISSING_NEW).rstrip('\n') + '\n' + MISSING_EXAMPLE
        else:
            for was, now in SHOWS_EDITS:
                assert text.count(was) == 1, was
                text = text.replace(was, now)
        assert not any(c['to'] == EDGE for c in cites), old
        cites.append({'to': EDGE, 'rel': 'USES', 'sections': []})
        if old == MISSING:
            cites.append({'to': SUCCESSOR, 'rel': 'USES', 'sections': []})
        out.append({'id': NEW[old], 'kind': 'UI', 'title': TITLE.get(old, r['title']), 'text': text, 'fields': {},
                    'parts': [], 'cites': cites, 'supersedes': [old]})
        continue
    fields, parts = parse('UC', text)
    assert fields == want, old
    keys = {p['key'] for p in parts}
    assert all(c['from'] in keys for c in cites if 'from' in c), old
    if old not in EDITS:
        assert [p['text'] for p in parts] == [p['text'] for p in d['parts']], old
    out.append({'id': NEW[old], 'kind': 'UC', 'title': TITLE.get(old, r['title']), 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': [old]})

with open(S + '/uc-every-edge.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')
