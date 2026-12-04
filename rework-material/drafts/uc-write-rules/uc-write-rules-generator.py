import json, os, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

# None: Agree to a proposal is repointed only (see the .md, Open);
# 'name': its 5b1 also names the no-loop rule
AGREE = None

DIRECTION, NO_LOOP = 'BR-20261203-5ybq', 'BR-20261203-6c5x'
RULES = (f"; `{DIRECTION}: A record has edges only to its own category and the categories its category points to`"
         f"; `{NO_LOOP}: No chain of edges leads back to the record it starts from`")
CREATE, REVISE, AGREE_UC, REVIEW, CHANGE = ('UC-20261203-y3pe', 'UC-20261203-fh80', 'UC-20261203-zs3h',
                                            'UC-20261203-c77a', 'UC-20261203-7n8g')
NEW = {CREATE: 'UC-20261203-p6hr', REVISE: 'UC-20261203-4fse', AGREE_UC: 'UC-20261203-8nmh',
       REVIEW: 'UC-20261203-mbjd', CHANGE: 'UC-20261203-23zk'}

# the write rule line each successor lengthens, and the part whose CITES edges it takes
OLD_LINE = {
 CREATE: ('6b1', "- 6b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`; `BR-20261203-qbmq: A proposal has a title`", (DIRECTION, NO_LOOP)),
 REVISE: ('4b1', "- 4b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-xkmb: A proposal's records rest only on standing records and on one another`", (DIRECTION, NO_LOOP))}
if AGREE == 'name':
    OLD_LINE[AGREE_UC] = ('5b1', "- 5b1: `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-3nxp: A proposal is accepted or abandoned once`", (NO_LOOP,))


def live(i):
    out = subprocess.run([R + '/recs_db/recs-db', '--json', 'show', i], cwd=R + '/recs_db',
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


TITLE = {DIRECTION: live(DIRECTION)['record']['title'], NO_LOOP: live(NO_LOOP)['record']['title']}
out = []
for old in (CREATE, REVISE, AGREE_UC, REVIEW, CHANGE):
    d = live(old)
    r = d['record']
    assert d['status'] == 'Accepted', old
    text, title = r['text'], r['title']
    cites = [{'to': NEW.get(c['to'], c['to']), 'rel': c['rel'], 'sections': c['sections'] or [],
              **({'from': c['from']} if c['from'] else {})} for c in d['cites']]
    if old in OLD_LINE:
        part, line, rules = OLD_LINE[old]
        assert text.count(line) == 1, old
        text = text.replace(line, line + ''.join(f"; `{b}: {TITLE[b]}`" for b in rules))
        for b in rules:
            assert not any(c['to'] == b for c in cites), (old, b)
            cites.append({'to': b, 'rel': 'CITES', 'sections': [], 'from': part})
    for o, n in NEW.items():
        assert o not in text, (old, o)
    fields, parts = parse('UC', text)
    assert fields == {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}, old
    assert [p['text'] for p in parts] == [p['text'] for p in d['parts']], old
    out.append({'id': NEW[old], 'kind': 'UC', 'title': title, 'text': text, 'fields': fields,
                'parts': parts, 'cites': cites, 'supersedes': [old]})

with open(S + '/uc-write-rules.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records, agreement option', AGREE)
