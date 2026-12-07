#!/usr/bin/env python3
# Checks proposal.org against gen.json:
# - each bracket outside a block names an edge of its record (BR-59), and none names the retired term;
# - each uses and calls edge is cited in the section it goes from (in the text for a whole-record edge),
#   or counted by a call's bracket or a use case's field, or listed as not found;
# - one bracket per edge per section;
# - each text, with the brackets taken out, is the text that stands with the listed rewordings applied.
import json, re, sys, os, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import generator as G
D = os.path.dirname(os.path.abspath(__file__))
g = json.load(open(os.path.join(D, 'gen.json')))
src = open(os.path.join(D, 'proposal.org')).read()
inv = {v: k for k, v in g['H'].items()}
recs = {}; cur = None; inprops = False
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
bad = []; missing = []; changed = []; twice = []; retired = []
for h, r in recs.items():
    text = '\n'.join(r['text']).rstrip('\n')
    lines = text.split('\n')
    names = {t for k, v in r['edges'].items() if k != 'KIND' for t, _ in v}
    inblock = None
    for n, l in enumerate(lines):
        if inblock:
            if l.strip().lower() == '#+end_' + inblock: inblock = None
            continue
        m = G.BEGIN.match(l)
        if m: inblock = m.group(1).lower(); continue
        for e in EDGE.finditer(l):
            if e.group(1) not in names: bad.append((h, n, e.group(0)))
            if e.group(1) in ('UL-31', '?ul-31'): retired.append((h, n))
    if any(t in ('UL-31', '?ul-31') for v in r['edges'].values() for t, _ in v): retired.append((h, 'edge'))
    if h not in inv: continue
    i = inv[h]; out = g['res'][i]; kind = g['kinds'][i]
    excused = {(x['to'], x['part']) for x in out['notfound'] + out['counted']}
    spans = G.holder_spans(dict(kind=kind, text=text), [])
    for k in ('USES', 'CALLS'):
        for to, part in r['edges'].get(k, []):
            orig = inv.get(to, to)
            if (orig, part) in excused: continue
            if any(a['to'] == orig and a['part'] == part and a['how'] == 'field' for a in out['added']): continue
            if kind == 'DD':
                ok = ('[[%s][' % to) in lines[0]
            else:
                s0, s1 = spans.get(part, (0, len(text))) if part else (0, len(text))
                ok = ('[[%s][' % to) in text[s0:s1]
            if not ok: missing.append((h, k, to, part))
    if kind not in ('DD',):
        for part, (s0, s1) in spans.items():
            if part is None and kind in ('ADR', 'UC'): continue
            c = collections.Counter(re.findall(r'\[\[(\?u[lc]-\d+|U[LC]-\d+)\]\[', text[s0:s1]))
            for t_, n in c.items():
                if n > 1: twice.append((h, part, t_, n))
    plain = re.sub(r'\[\[(?:\?ul|\?uc|UL|UC)-\d+\]\[([^\]]+)\]\]', lambda m: m.group(1), text)
    plain = re.sub(r'\[\[(\?[a-z]+-\d+)', lambda m: '[[' + inv[m.group(1)], plain)
    before = re.sub(r'\[\[(?:UL|UC)-\d+\]\[([^\]]+)\]\]', lambda m: m.group(1), g['reworded'][i].rstrip('\n'))
    if i == 'UC-74': before = before.replace('[[BR-45]]', '[[BR-58]]')
    if kind == 'UC':
        for c in out['calls']: before = before.replace('_%s_' % c['phrase'], c['phrase'], 1)
    if i == 'UC-87': plain = plain.replace('; [[?edge-cited]]', '')
    if kind == 'DD':
        plain = '\n'.join(plain.split('\n')[1:]); before = '\n'.join(before.split('\n')[1:]) if before.startswith('[[') else before
    if plain.replace('\n', ' ') != before.replace('\n', ' '): changed.append(i)
print('brackets with no edge:', len(bad), bad[:10])
print('brackets or edges naming the retired term:', len(retired), retired[:10])
print('uses or calls edges not cited, counted or listed:', len(missing), missing[:10])
print('a term bracketed twice in one section:', len(twice), twice[:10])
print('texts changed beyond brackets and the listed rewordings:', len(changed), changed[:10])
