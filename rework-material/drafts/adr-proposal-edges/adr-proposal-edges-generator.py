import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

ADR = 'ADR-20261203-y5p4'
CITATION = 'UL-20261015-aycy'

# the ADR's successor, then every standing record with an edge to a record superseded here, in turn
NEW = {
 ADR: 'ADR-20261204-15qf',
 'ADR-20261203-2nmq': 'ADR-20261204-19gr',
 'ADR-20261203-j74y': 'ADR-20261204-2p6t',
 'ADR-20261203-vt72': 'ADR-20261204-3ayh',
 'BR-20261203-gkr6': 'BR-20261204-3wbe',
 'BR-20261203-m1r8': 'BR-20261204-425a',
 'BR-20261203-phz1': 'BR-20261204-66qx',
 'BR-20261203-qbmq': 'BR-20261204-69jk',
 'DD-20261203-18ke': 'DD-20261204-6wqv',
 'DD-20261203-5ndw': 'DD-20261204-7vs1',
 'DD-20261203-he72': 'DD-20261204-9p6y',
 'DD-20261203-hfmb': 'DD-20261204-a5np',
 'DD-20261203-newa': 'DD-20261204-bg1a',
 'DD-20261203-v66m': 'DD-20261204-d1p2',
 'IO-20261203-7f22': 'IO-20261204-f3ky',
 'IO-20261203-cv30': 'IO-20261204-f7p1',
 'IO-20261203-n5p8': 'IO-20261204-fkka',
 'IO-20261203-ne4j': 'IO-20261204-gcr3',
 'IO-20261203-ptjt': 'IO-20261204-gd6k',
 'IO-20261203-y7ak': 'IO-20261204-h318',
 'UC-20261203-fhv3': 'UC-20261204-h6dt',
 'UC-20261204-j6j5': 'UC-20261204-h940',
 'UC-20261204-j8yx': 'UC-20261204-hdbh',
 'UC-20261204-jz3w': 'UC-20261204-hq4t',
 'UC-20261204-ky5x': 'UC-20261204-j36c',
 'UC-20261204-p009': 'UC-20261204-j3qn',
 'UC-20261204-y8p5': 'UC-20261204-j5a3',
 'UC-20261204-zs2h': 'UC-20261204-jaef',
 'UI-20261204-e8m4': 'UI-20261204-jcbd',
}

# ADR-20261203-y5p4 §Consequences: the one sentence the decision changes
WAS = ("Proposals are independent: each proposed record belongs to one proposal, and\n"
       "a proposal's records cite and use only standing records and one another, so\n"
       "abandoning or revising one proposal never touches a record another needs.")
NOW = ("Proposals are independent: each proposed record belongs to one proposal, and,\n"
       "leaving out each edge from a record to a record it supersedes, a proposal's\n"
       "records have edges only to standing records and one another, so abandoning or\n"
       "revising one proposal never touches a record another needs.")


def rdb(*args):
    return json.loads(subprocess.run([R + '/recs_db/recs-db', '--json', *args], cwd=R + '/recs_db',
                                     capture_output=True, text=True, check=True).stdout)


def exists(i):
    return subprocess.run([R + '/recs_db/recs-db', 'show', i], cwd=R + '/recs_db',
                          capture_output=True, text=True).returncode == 0


# the walk: every standing record with an edge, but a supersede edge, to a record superseded here
closure, queue = set(), [ADR]
while queue:
    for c in rdb('cited-by', queue.pop(0), '--all'):
        if c['rel'] != 'SUPERSEDES' and c['status'] == 'Accepted' and c['from'] not in closure:
            assert c['kind'] not in ('F', 'UW'), c
            closure.add(c['from'])
            queue.append(c['from'])
assert closure | {ADR} == set(NEW), sorted(closure ^ (set(NEW) - {ADR}))
for n in NEW.values():
    assert not exists(n), n

out = []
for old, new in NEW.items():
    d = rdb('show', old)
    r = d['record']
    assert d['status'] == 'Accepted', old
    text = r['text']
    cites = [{'to': NEW.get(c['to'], c['to']), 'rel': c['rel'], 'sections': c['sections'] or [],
              **({'from': c['from']} if c['from'] else {})} for c in d['cites']]
    if old == ADR:
        assert text.count(WAS) == 1
        text = text.replace(WAS, NOW)
        # §Consequences no longer speaks of citing
        cites = [c for c in cites if not (c['to'] == CITATION and c.get('from') == 'Consequences')]
        assert len(cites) == len(d['cites']) - 1
    else:
        # edge only: the text is the old text exactly, and some edge changed
        assert any(c['to'] in NEW for c in d['cites']), old
    want = {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}
    fields, parts = parse(r['kind'], text)
    if r['kind'] in ('UC', 'BR', 'ADR', 'DD'):
        assert fields == want, old
        if old != ADR:
            assert [(p['key'], p['text']) for p in parts] == [(p['key'], p['text']) for p in d['parts']], old
    else:
        assert not d['parts'] and not want, old
    keys = {p['key'] for p in parts}
    assert all(c['from'] in keys for c in cites if 'from' in c), old
    pairs = [(c.get('from'), c['rel'], c['to'], tuple(c['sections'])) for c in cites]
    assert len(pairs) == len(set(pairs)), old
    out.append({'id': new, 'kind': r['kind'], 'title': r['title'], 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': [old]})

for rec in out:
    for o in NEW:
        assert not any(c['to'] == o for c in rec['cites']), (rec['id'], o)

with open(S + '/adr-proposal-edges.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')
