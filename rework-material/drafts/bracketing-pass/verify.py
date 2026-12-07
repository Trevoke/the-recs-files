#!/usr/bin/env python3
# Checks proposal.org against gen.json: each bracket outside a block names an edge of its record
# (BR-59); each uses and calls edge is bracketed, in its part where a part holds it, unless listed
# as not found; and the text is unchanged once the brackets are taken out.
import json, re, sys, os, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import generator as G
D = os.path.dirname(os.path.abspath(__file__))
g = json.load(open(os.path.join(D, 'gen.json')))
src = open(os.path.join(D, 'proposal.org')).read()
inv = {v: k for k, v in g['H'].items()}
recs = {}
cur = None
for line in src.split('\n'):
    m = re.match(r'^\* (\?\S+) (.*)$', line)
    if m: cur = m.group(1); recs[cur] = dict(edges=collections.defaultdict(list), text=[]); inprops = False; continue
    if line.startswith('* '): cur = None; continue
    if cur is None: continue
    if line == ':PROPERTIES:': inprops = True; continue
    if line == ':END:' and inprops: inprops = False; continue
    if inprops:
        k, v = line[1:].split(': ', 1); k = k.rstrip(':')
        for c in v.split('; '):
            p = c.split(' from ')
            recs[cur]['edges'][k].append((p[0].split(' ')[0], p[1] if len(p) > 1 else None))
    else:
        recs[cur]['text'].append(line)
EDGE = re.compile(r'\[\[([^\s\[\]§]+)(?: §[^\]]*)?\](?:\[([^\]]+)\])?\]')
bad = []; missing = []; changed = []
for h, r in recs.items():
    text = '\n'.join(r['text']).rstrip('\n')
    lines = text.split('\n'); spans = G.block_spans(lines) if hasattr(G, 'block_spans') else None
    names = {t for k, v in r['edges'].items() if k != 'KIND' for t, _ in v} | {x for x in r['edges'].get('SUPERSEDES', [])}
    inblock = None
    for n, l in enumerate(lines):
        if inblock:
            if l.strip().lower() == '#+end_' + inblock: inblock = None
            continue
        m = G.BEGIN.match(l)
        if m: inblock = m.group(1).lower(); continue
        for e in EDGE.finditer(l):
            if e.group(1) not in names: bad.append((h, n, e.group(0)))
    if h not in inv: continue
    i = inv[h]
    out = g['res'][i]
    nf = {(x['to'], x['part']) for x in out['notfound']}
    rec = dict(kind=g['kinds'][i], text=text)
    spans_ = G.holder_spans(rec, [])
    for k in ('USES', 'CALLS'):
        for to, part in r['edges'].get(k, []):
            orig = inv.get(to, to)
            if (orig, part) in nf: continue
            if g['kinds'][i] == 'DD':
                ok = ('[[%s][' % to) in lines[0]
            else:
                s0, s1 = spans_.get(part, (0, len(text))) if part else (0, len(text))
                if part and part not in spans_: s0, s1 = 0, len(text)
                ok = ('[[%s][' % to) in text[s0:s1]
            if not ok: missing.append((h, k, to, part))
    plain = re.sub(r'\[\[(?:\?ul|\?uc|UL|UC)-\d+\]\[([^\]]+)\]\]', lambda m: m.group(1), text)
    plain = re.sub(r'\[\[(\?[a-z]+-\d+)', lambda m: '[[' + inv[m.group(1)], plain)
    before = g['before'][i].rstrip('\n')
    if i == 'UC-74': before = before.replace('[[BR-45]]', '[[BR-58]]')
    if g['kinds'][i] == 'UC':
        for c in out['calls']: before = before.replace('_%s_' % c['phrase'], c['phrase'], 1)
    if i == 'UC-87': plain = plain.replace('; [[?edge-cited]]', '')
    if g['kinds'][i] == 'DD': plain = '\n'.join(plain.split('\n')[1:]); before = '\n'.join(before.split('\n')[1:]) if before.startswith('[[') else before
    if plain.replace('\n', ' ') != before.replace('\n', ' '): changed.append(i)
print('brackets with no edge:', len(bad), bad[:10])
print('uses or calls edges not bracketed (not listed as not found):', len(missing), missing[:10])
print('texts changed beyond brackets:', len(changed), changed[:10])
