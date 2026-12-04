import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

# 'a': an edge to a record a record supersedes is outside both rules, as today;
# 'b': every edge of a record is inside both rules (see the .md, Open)
OPTION = 'a'

DIRECTION, NO_LOOP = 'BR-20261203-f00j', 'BR-20261203-0zhs'
NEW = {DIRECTION: 'BR-20261203-5ybq', NO_LOOP: 'BR-20261203-6c5x'}
EDGE, SUPERSEDED = 'UL-20261203-40yg', 'UL-20261015-sc9n'

OLD_RULE = {
 DIRECTION: 'Rule: A record cites, uses, calls, imports or belongs to only a record of its own category or of a category its category points to:',
 NO_LOOP: 'Rule: No record cites, uses, calls, imports or belongs to a record from which a chain of citations, uses, calls, imports and belongings leads back to it.'}
NEW_RULE = {'a': {
 DIRECTION: 'Rule: A record has an edge only to a record it supersedes, a record of its own category, or a record of a category its category points to:',
 NO_LOOP: 'Rule: Leaving out each edge from a record to a record it supersedes, no record has an edge to a record from which a chain of edges leads back to it.'},
            'b': {
 DIRECTION: 'Rule: A record has an edge only to a record of its own category or of a category its category points to:',
 NO_LOOP: 'Rule: No record has an edge to a record from which a chain of edges leads back to it.'}}
# candidate titles, for the record keeper's agreement
TITLE = {DIRECTION: 'A record has edges only to its own category and the categories its category points to',
         NO_LOOP: 'No chain of edges leads back to the record it starts from'}


def live(i):
    out = subprocess.run([R + '/recs_db/recs-db', '--json', 'show', i], cwd=R + '/recs_db',
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


out = []
for old in (DIRECTION, NO_LOOP):
    d = live(old)
    text = d['record']['text'] if 'record' in d else d['text']
    assert text.count(OLD_RULE[old]) == 1, old
    text = text.replace(OLD_RULE[old], NEW_RULE[OPTION][old])
    cites = [{'to': c['to'], 'rel': c['rel'], 'sections': c['sections'] or [], **({'from': c['from']} if c['from'] else {})}
             for c in d['cites']]
    add = [EDGE] + ([SUPERSEDED] if OPTION == 'a' else [])
    for t in add:
        assert not any(c['to'] == t for c in cites), (old, t)
        cites.append({'to': t, 'rel': 'USES', 'sections': []})
    fields, parts = parse('BR', text)
    assert [p['text'] for p in parts] == [p['text'] for p in d['parts']], old
    out.append({'id': NEW[old], 'kind': 'BR', 'title': TITLE[old], 'text': text, 'cites': cites,
                'fields': fields, 'parts': parts, 'supersedes': [old]})

with open(S + '/br-edge-wording.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records, option', OPTION)
