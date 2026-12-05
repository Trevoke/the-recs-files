import json, os, subprocess
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'


def exists(i):
    return subprocess.run([R + '/recs_db/recs-db', 'show', i], cwd=R + '/recs_db',
                          capture_output=True, text=True).returncode == 0


ID = 'UL-20261204-ftxh'
assert not exists(ID), ID
# the terms the definition uses, and the bounded context it belongs to; each must stand
EDGES = [('BELONGS_TO', 'BC-20261202-rngh'),  # Record management
         ('USES', 'UL-20261015-0twc'),        # Record
         ('USES', 'UL-20261015-5wrg')]        # Successor
for _, t in EDGES:
    assert exists(t), t
rec = {'id': ID, 'kind': 'UL', 'title': 'Lineage',
       'text': 'A record, each successor that replaces it, and each successor of those in turn.\n',
       'fields': {}, 'parts': [],
       'cites': [{'to': t, 'rel': rel, 'sections': []} for rel, t in EDGES],
       'supersedes': []}
with open(S + '/ul-lineage.json', 'w') as f:
    json.dump([rec], f, indent=1, ensure_ascii=False)
    f.write('\n')
print(1, 'record')
