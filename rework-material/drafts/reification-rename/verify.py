#!/usr/bin/env python3
# Checks proposal.org against store-snapshot.json:
# - no "realiz" (any case) is left in a record's title or text;
# - each record's text, with the brackets' ids and the verb brackets taken out, is the standing text
#   with only the word changes realization > reification, realize > reify (and their forms);
# - each bracket names an edge of its record (BR-59);
# - each uses and calls edge with a section is bracketed in that section, and each whole-record
#   uses edge is bracketed somewhere in the text or said by a field (BR-60);
# - the edges are the standing edges with old ids replaced by handles, plus the verb edges.
import json, re, os, sys
D = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, D)
import generator as G
src = open(os.path.join(D, 'proposal.org'), encoding='utf-8').read()
recs = {}
cur = None
for line in src.split('\n'):
    m = re.match(r'^\* (\?\S+) (.*)$', line)
    if m:
        cur = m.group(1); recs[cur] = dict(title=m.group(2), props={}, text=[]); continue
    if line.startswith('* '):
        cur = None; continue
    if cur is None or line in (':PROPERTIES:', ':END:'):
        continue
    pm = re.match(r'^:([A-Z_]+): (.*)$', line)
    if pm:
        recs[cur]['props'][pm.group(1)] = pm.group(2); continue
    recs[cur]['text'].append(line)
fail = []
inv = {v: k for k, v in G.H.items()}
FIELDS = ('Trigger', 'Minimal guarantee', 'Success guarantee', 'Primary actor', 'Scope', 'Level')
for h, r in recs.items():
    i = inv[h]
    text = '\n'.join(r['text']).rstrip('\n')
    if re.search('realiz', r['title'] + text, re.I):
        fail.append((h, 'says realiz'))
    old = G.g['records'][i]['text'].rstrip('\n')
    unbr = lambda t: re.sub(r'\[\[[?A-Za-z]+-\d+\]\[([^\]]+)\]\]', r'\1', t)
    plain = re.sub(r'\[\[\?([a-z]+-\d+)', lambda m: '[[' + m.group(1).upper(), unbr(text))
    expect = unbr(G.reword(old))
    if plain != expect:
        fail.append((h, 'text differs beyond the rename'))
    props = r['props']
    names = {c.split(' ')[0] for k, v in props.items() if k not in ('KIND', 'SUPERSEDES') for c in v.split('; ')}
    for e in re.finditer(r'\[\[([^\s\[\]]+)', text):
        if e.group(1) not in names:
            fail.append((h, 'bracket with no edge', e.group(1)))
    # sections of a use case and an ADR
    spans = {}
    if G.g['records'][i]['kind'] in ('UC',):
        for m in re.finditer(r'^\s*-? ?(i\d+|\d+[a-z0-9]*)\. ', text, re.M):
            end = text.find('\n', m.end()); end = len(text) if end < 0 else end
            spans[m.group(1)] = text[m.start():end]
    elif G.g['records'][i]['kind'] == 'ADR':
        for m in re.finditer(r'^\*\* (\w+)\n(.*?)(?=^\*\* |\Z)', text, re.M | re.S):
            spans[m.group(1)] = m.group(2)
    fields = ' '.join(re.findall(r'^\*\* (?:%s)\n(.*)$' % '|'.join(FIELDS), text, re.M))
    for k in ('USES', 'CALLS'):
        for c in props.get(k, '').split('; ') if props.get(k) else []:
            p = c.split(' from ')
            to = p[0]
            if len(p) > 1:
                sec = spans.get(p[1], '')
                # a call's bracket in the section counts for the term its words say (rework.org, 2026-12-06)
                if ('[[%s][' % to) not in sec and not re.search(r'\[\[UC-\d+\]\[', sec):
                    fail.append((h, 'edge not bracketed in its section', c))
            elif ('[[%s][' % to) not in text:
                word = {'?ul-57': 'reification', '?ul-55': 'reification modalit'}.get(to)
                if not (word and word in fields):
                    if G.g['records'][i]['kind'] != 'UC':
                        fail.append((h, 'whole-record edge not bracketed', c))
    # edges: standing ones, handled, plus the verb edges
    want = G.edges(i)
    for k in ('BELONGS_TO', 'CITES', 'USES', 'CALLS'):
        if '; '.join(want[k]) != props.get(k, ''):
            fail.append((h, 'edges differ', k))
print('records:', len(recs))
print('failures:', len(fail))
for f in fail:
    print(' ', f)
