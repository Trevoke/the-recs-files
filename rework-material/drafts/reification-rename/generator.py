#!/usr/bin/env python3
# Drafts proposal.org from store-snapshot.json, which holds the text and edges of the nine
# standing records that say "realiz", as `./recs-db --json read` gave them on 2026-12-07.
import json, re, os
D = os.path.dirname(os.path.abspath(__file__))
g = json.load(open(os.path.join(D, 'store-snapshot.json'), encoding='utf-8'))

ORDER = ['UL-57', 'UL-55', 'BC-3', 'UL-53', 'ADR-95', 'ADR-116', 'ADR-117', 'UC-111', 'UC-113']
H = {i: '?' + i.lower() for i in ORDER}
TITLE = {
    'UL-57': 'Reification',
    'UL-55': 'Reification modality',
    'BC-3': 'Record reification',
    'ADR-116': 'The code reification skills are a prototype adapted from superpowers',
    'UC-111': 'Reify a change to the system',
    'UC-113': "Start a project's records from its reification",
}
WORDS = [(r'\bRealization\b', 'Reification'), (r'\brealization\b', 'reification'),
         (r'\bRealizing\b', 'Reifying'), (r'\brealizing\b', 'reifying'),
         (r'\bRealizes\b', 'Reifies'), (r'\brealizes\b', 'reifies'),
         (r'\bRealize\b', 'Reify'), (r'\brealize\b', 'reify')]
# A verb that carries the term's meaning takes an edge and a bracket (rework.org, 2026-12-06):
# (record, section, sentence as reworded, sentence bracketed)
VERBS = [
    ('UC-111', '5', 'writes a plan that reifies the change', 'writes a plan that [[?ul-57][reifies]] the change'),
    ('ADR-116', 'Decision', 'We will reify [[UL-1][records]]', 'We will [[?ul-57][reify]] [[UL-1][records]]'),
    ('ADR-117', 'Decision', 'extension it reifies,', 'extension it [[?ul-57][reifies]],'),
]
# "realize the plan" is plain English for carrying it out, not the term (record keeper, rework.org "** Reification", e355a37)
PLAIN = [('reifies the plan', 'carries out the plan'), ('Reifying the plan', 'Carrying out the plan')]
MOVES = [  # (record, title, rel, edge, to)
    ('ADR-96', 'Keep a node for each move of an edge, with what the edge named before and the text it rewrote',
     'CITES', ['ADR-95 §Decision from Context'], ['?adr-95 §Decision']),
    ('ADR-99', 'Ship the system as skills', 'USES', ['UL-53 from Context'], ['?ul-53']),
    ('ADR-105', 'Write each record change to the records database under a version of its own',
     'CITES', ['ADR-95 §Decision from Context'], ['?adr-95 §Decision']),
    ('ADR-107', 'Hold each proposal as a node that links the records it proposes and the accepted records it would retire',
     'CITES', ['ADR-95 §Consequences from Consequences'], ['?adr-95 §Consequences']),
    ('ADR-111', 'Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions',
     'CITES', ['ADR-95 §Consequences from Consequences'], ['?adr-95 §Consequences']),
    ('UC-106', 'Create a proposal', 'USES', ['UL-53 from 2', 'UL-53 from 2a'], ['?ul-53', '?ul-53']),
]


def reword(text):
    for pat, rep in WORDS:
        text = re.sub(pat, rep, text)
    for a, b in PLAIN:
        text = text.replace(a, b)
    return text


def rehandle(text):
    return re.sub(r'\[\[([A-Z]+-\d+)', lambda m: '[[' + H.get(m.group(1), m.group(1)), text)


def name(to, s):
    return H.get(to, to) + (' ' + ', '.join('§' + x for x in s) if s else '')


def edges(i):
    order = {(x['id'], x['key']): x['ord'] for x in g['sections']}
    out = {'BELONGS_TO': [], 'CITES': [], 'USES': [], 'CALLS': []}
    pe = sorted([e for e in g['pedges'] if e['id'] == i], key=lambda e: (order[(i, e['part'])], e['rel'], e['to']))
    for e in pe:
        out[e['rel']].append(name(e['to'], e['s']) + ' from ' + e['part'])
    for v in VERBS:
        if v[0] == i:
            out['USES'].append('?ul-57 from ' + v[1])
    for e in sorted([e for e in g['redges'] if e['id'] == i], key=lambda e: (e['rel'], int(e['to'].split('-')[1]))):
        out[e['rel']].append(name(e['to'], e['s']))
    return out


def record(i):
    r = g['records'][i]
    text = rehandle(reword(r['text']))
    for v in VERBS:
        if v[0] == i:
            assert text.count(v[2]) == 1, (i, v[2])
            text = text.replace(v[2], v[3])
    e = edges(i)
    lines = ['* %s %s' % (H[i], TITLE.get(i, r['title'])), ':PROPERTIES:', ':KIND: ' + r['kind'], ':SUPERSEDES: ' + i]
    for k in ('BELONGS_TO', 'CITES', 'USES', 'CALLS'):
        if e[k]:
            lines.append(':%s: %s' % (k, '; '.join(e[k])))
    lines.append(':END:')
    return '\n'.join(lines) + '\n' + text.rstrip('\n') + '\n'


def move(m):
    rec, title, rel, es, tos = m
    return '* Move %s %s\n:PROPERTIES:\n:%s: %s\n:END:\n' % (
        rec, title, rel, '; '.join('%s to %s' % (a, b) for a, b in zip(es, tos)))


out = ['#+TITLE: Rename the term Realization to Reification, with its bounded context and every record that says it',
       '#+SOURCE_RECORD: ?ul-57', '']
out += [record(i) for i in ORDER]
out += [move(m) for m in MOVES]
open(os.path.join(D, 'proposal.org'), 'w', encoding='utf-8').write('\n'.join(out))
