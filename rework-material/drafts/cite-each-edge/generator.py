# Drafts the proposal "Cite each edge in the text of the record that holds it".
# Reads the records database dumps in DIR (status, recs, parts, partedges, recedges .json).
import json, re, sys, collections
D = sys.argv[1]; OUT = sys.argv[2]
L = lambda n: json.load(open(f'{D}/{n}.json'))
st = {}
for s in L('status'):
    if s['id'] not in st or s['at'] > st[s['id']][0]: st[s['id']] = (s['at'], s['st'])
standing = {i for i, (a, s) in st.items() if s == 'Accepted'}
recs = {r['id']: r for r in L('recs')}
parts = {(p['id'], p['key']): p for p in L('parts')}
pedges = [e for e in L('partedges')]
redges = [dict(e, part=None) for e in L('recedges')]
alledges = pedges + redges

def key(i): p, n = i.split('-'); return (p, int(n))

# 'a' = append after anchor; 'r' = replace; BR examples: ('ex', n, target)
EDITS = {
 'ADR-37': [('a', "fails at once with =storage locked=", ", as [[ADR-47 §Consequences]] gives")],
 'ADR-38': [('a', "the records move to the records database", ", as [[ADR-47 §Decision]] gives")],
 'ADR-40': [('r', "the decision that it speak in the ubiquitous language", "[[ADR-7 §Decision]]"),
            ('a', "The write rules, held in the service", ", as [[ADR-48 §Decision]] gives"),
            ('a', "and asks for the records, through recs-db's commands", ", as [[ADR-46 §Consequences]] gives"),
            ('a', "refuse what it sends that breaks them, whatever it read", ", as [[ADR-48 §Consequences]] gives")],
 'ADR-41': [('a', "two versions can differ in their last digit alone", ", as [[ADR-42 §Consequences]] gives"),
            ('a', "The service is written in Elixir", ", as [[ADR-55 §Decision]] gives"),
            ('a', "=curl= included, reaches it", ", as [[ADR-46 §Consequences]] gives")],
 'ADR-42': [('a', "Each record change needs a version no earlier change has, and the versions order the changes", ", as [[ADR-50 §Consequences]] gives"),
            ('a', "Two transactions that write one node conflict, and one must be retried", ", as [[ADR-37 §Consequences]] gives")],
 'ADR-43': [('a', "read the one graph of the records", ", as [[ADR-47 §Decision]] gives,"),
            ('a', "one failing and having to be retried", ", as [[ADR-37 §Decision, §Consequences]] gives")],
 'ADR-46': [('a', "and a team shares one service", ", as [[ADR-43 §Decision]] gives")],
 'ADR-48': [('a', "which cannot write beside the writing =relate serve=", ", as [[ADR-37 §Consequences]] gives"),
            ('a', "which every record change sent to it passes through", ", as [[ADR-43 §Consequences]] gives")],
 'ADR-50': [('a', "which no git history shows", ", as [[ADR-47 §Consequences]] gives"),
            ('a', "however many records it writes, as one transaction", ", as [[ADR-43 §Decision]] gives"),
            ('a', "the records that hold the sentences it invalidates", ", as [[ADR-63 §Consequences]] gives"),
            ('a', "and each status change the time it was made", ", as [[ADR-65 §Decision]] gives")],
 'ADR-51': [('a', "which the records database does not keep", ", as [[ADR-47 §Decision]] gives"),
            ('a', "is a new record that supersedes it", ", as [[ADR-63 §Decision]] gives")],
 'ADR-55': [('a', "The service is the only client of the writing =relate serve=", ", as [[ADR-43 §Decision]] gives,")],
 'ADR-56': [('r', "replaced their wording and no decision", "replaced their wording and, as [[ADR-65 §Consequences]] gives, no decision")],
 'ADR-58': [('a', "which applies each record change in turn", ", as [[ADR-43 §Decision]] gives"),
            ('a', "A proposal is now a node of its own", ", as [[ADR-56 §Decision]] gives,")],
 'ADR-59': [('a', "takes the model's time", ", as [[ADR-40 §Consequences]] gives"),
            ('a', "for an agreement or an abandonment, the proposal's identifier", ", as [[ADR-56 §Decision]] gives")],
 'ADR-62': [('a', "Every change to what an accepted record says supersedes it", ", as [[ADR-63 §Decision]] gives"),
            ('a', "one of its edges, written where the text cites it", ", as [[ADR-61 §Decision]] gives"),
            ('a', "A supersede edge, a proposal's edges", ", as [[ADR-56 §Decision]] gives them,")],
 'ADR-63': [('a', "and Relate keeps no history of a store", ", as [[ADR-47 §Decision, §Consequences]] gives,")],
 'ADR-64': [('r', "and no proposal node.", "and no proposal node of [[ADR-56 §Decision]]."),
            ('r', "beside the new ones,", "beside the new ones of [[ADR-58 §Decision]],"),
            ('r', "Every change to what an accepted record says supersedes it, and every version comes through the clock node.",
                  "Every change to what an accepted record says supersedes it, as [[ADR-63 §Decision]] gives, and every version comes through the clock node, as [[ADR-42 §Decision]] gives."),
            ('a', "as an edge in double brackets that holds no record name", ", as [[ADR-61 §Decision]] decides"),
            ('a', "an edge to the bounded context that projection grouped it under", ", as [[ADR-51 §Decision, §Consequences]] decides,"),
            ('r', "departs from two decisions, once.", "departs from two decisions, [[ADR-63 §Decision]] and [[ADR-42 §Decision]], once."),
            ('a', "Read as of a point before the migration", ", as [[ADR-65 §Consequences]] gives,")],
 'UC-22': [('a', "the template and the examples for the record's category", ", whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-31]] gives"),
           ('r', "a data description whose Lean does not compile:", "a data description whose Lean, as [[IO-31]] gives it, does not compile:")],
 'UC-46': [('a', "each rule that refused it and what it found", ", as [[UI-17]] gives")],
 'UC-47': [('a', "3. The agent shows the record keeper the proposal", ", as [[UI-24]] and [[IO-46]] give,")],
 'UC-68': [('a', "2. The agent places it in a category by the placement tests", ", as [[ADR-40 §Context]] gives"),
           ('a', "4. The agent _drafts the record in its category's form_", ", as [[ADR-40 §Context]] gives"),
           ('a', "5. The agent _finds what the proposal changes_", ", as [[ADR-40 §Context]] gives")],
 'UC-69': [('a', "1a1. The agent names the record and the change that took it out of standing", ", as [[UI-15]] gives"),
           ('a', "each sentence the proposal invalidates in that record", ", as [[UI-23]] gives"),
           ('a', "the edge, and the record the proposal supersedes", ", as [[UI-23]] gives")],
 'UC-71': [('a', "why the record no longer holds", ", as [[DD-15 §v1]] gives"),
           ('a', "2a1. The agent names the record and the change that took it out of standing", ", as [[UI-15]] gives"),
           ('a', "4. The agent _finds what the proposal changes_", ", as [[ADR-40 §Context]] gives")],
 'UC-72': [('a', "2a1. The agent names the record and the change that took it out of standing", ", as [[UI-15]] gives"),
           ('a', "3. The agent _drafts the successor in its category's form_", ", as [[ADR-40 §Context]] gives"),
           ('a', "4. The agent _finds what the proposal changes_", ", as [[ADR-40 §Context]] gives")],
 'UC-73': [('a', "2. The agent shows the record keeper the proposal", ", as [[UI-24]] gives,"),
           ('a', "5. The recs files accept the proposal whole", ", as [[ADR-50 §Decision]] gives"),
           ('a', "5b1. The agent tells the record keeper each rule that refused it and what it found", ", as [[UI-25]] gives")],
 'UC-75': [('r', "1. The agent sends the proposal, or the revision of an open proposal:",
                 "1. The agent sends the proposal, as [[IO-48]] and [[IO-45]] give, or the revision of an open proposal, as [[IO-52]] gives:"),
           ('a', "2a2. The agent names the record and the change that took it out of standing", ", as [[UI-15]] gives"),
           ('a', "2b1. The agent tells the record keeper each rule that refused it and what it found", ", as [[UI-25]] gives")],
}
BR_EX = {'BR-24': {2: 'UI-25'}, 'BR-25': {2: 'UI-17', 3: 'UI-17', 4: 'UI-25'},
         'BR-26': {2: 'UI-25', 3: 'UI-25', 7: 'UI-25'},
         'BR-29': {2: 'UI-15', 3: 'UI-15', 4: 'UI-25', 5: 'UI-15'},
         'BR-31': {2: 'UI-25', 3: 'UI-25', 4: 'UI-25'}, 'BR-33': {2: 'UI-25', 4: 'UI-25'},
         'BR-37': {2: 'UI-15', 3: 'UI-15', 4: 'UI-25'}, 'BR-40': {2: 'UI-25', 3: 'UI-25', 5: 'UI-25'},
         'BR-41': {2: 'UI-25'}, 'BR-43': {2: 'UI-25'}}
DROPS = {('ADR-56', 'Context', 'ADR-65'): "No sentence of the context rests on how the history is kept; the read of proposals it bears on is in the consequences, which cite §Consequences.",
         ('ADR-62', 'Context', 'ADR-47'): "No sentence of the context rests on storing the records as a graph in Relate; the edges it speaks of are a term (Edge), and that each citation is an edge is ADR-61's, cited in the same sentence."}


EDITS.update({
 'IO-54': [('a', 'TRF, "-" and a number', ', as [[ADR-58 §Decision]] gives'),
           ('a', 'each write rule that refused the proposal', ', as [[ADR-48 §Decision]] gives')],
 'IO-45': [('a', "the body of recs-db's POST to the service's /changes", ', as [[ADR-46 §Decision]] gives,'),
           ('a', 'and reason, the reason', ', as [[ADR-59 §Decision, §Consequences]] gives')],
 'IO-47': [("- IDENTIFIER: the identifier the service drew for the record's handle", ', as [[ADR-58 §Consequences]] gives'),
           ('- BELONGS_TO: the bounded context a term belongs to', ', as [[ADR-51 §Decision]] gives')],
 'IO-48': [('writes the title, and heads each record by a handle', ', as [[ADR-58 §Decision, §Consequences]] gives,'),
           ("each retirement's identifier and reason", ', as [[ADR-59 §Decision, §Consequences]] gives,')],
 'IO-49': [("what the text cites so is one of the record's edges", ', as [[ADR-61 §Decision]] gives')],
 'IO-52': [('What the file does not name stays as the proposal holds it', ', as [[ADR-59 §Context, §Consequences]] gives')],
 'UI-24': [("the path of the file recs-db wrote with the proposal and each record's text", ', as [[IO-46]] gives')],
 'BR-40': [('Rule: Each term belongs to exactly one bounded context', ', as [[DD-16 §v4]] gives')],
 'BR-43': [('Rule: Every proposal has a title', ', as [[DD-20 §v1]] gives')],
 'BR-42': [],
})
EDITS['IO-54'][0] = ('a', 'TRF, "-" and a number', ', as [[ADR-58 §Decision]] gives')
DROPS.update({
 ('IO-47', None, 'ADR-59'): "No sentence of IO-47 rests on sending each record change as its smallest representation: it gives how a record is written in a file, and recs-db sends the text whole.",
 ('BR-41', None, 'DD-20'): "DD-20 §v4 (no record is retired twice) follows from the rule rather than the rule from it, and no sentence of BR-41 speaks of retiring.",
 ('BR-42', None, 'IO-52'): "The rule says what removing a record does (it is abandoned); how a revision file writes a removal (IO-52) is not what it rests on. The migration wrote this edge the other way (an I/O format may not cite a business rule).",
 ('BR-43', None, 'IO-48'): "The proposal file holds a title because of the rule; the rule does not rest on the file's form. Written the other way by the migration.",
 ('BR-43', None, 'IO-46'): "The review file shows the proposal's name; the rule does not rest on it. Written the other way by the migration.",
})

SET = sorted(set(EDITS) | set(BR_EX), key=key)
H = {i: '?' + i.lower() for i in SET}

def flex(s): return r'\s+'.join(re.escape(w) for w in s.split())


WRAPPED = []
def wrap_examples(i, t):
    # IO-32: an illustrative example whose [[...]] names no real record is wrapped in a block
    if i.startswith('UC'): return t
    lines = t.split('\n'); out = []; k = 0
    while k < len(lines):
        if lines[k].startswith('    '):
            j = k
            while j < len(lines) and (lines[j].startswith('    ') or (lines[j] == '' and j + 1 < len(lines) and lines[j + 1].startswith('    '))): j += 1
            run = lines[k:j]
            if re.search(r'\[\[(EX-|\?)', '\n'.join(run)):
                out += ['#+begin_example'] + run + ['#+end_example']; WRAPPED.append((i, '\n'.join(run)))
            else: out += run
            k = j
        else: out.append(lines[k]); k += 1
    return '\n'.join(out)

texts = {}; log = collections.defaultdict(list)
for i in SET:
    t = recs[i]['text']
    for ed in EDITS.get(i, []):
        kind, old, new = ed if len(ed) == 3 else ('a',) + tuple(ed)
        ms = list(re.finditer(flex(old), t))
        assert len(ms) == 1, (i, old, len(ms))
        m = ms[0]
        before_line = t[t.rfind('\n', 0, m.start()) + 1: (t.find('\n', m.end()) if t.find('\n', m.end()) >= 0 else len(t))]
        t = t[:m.start()] + (t[m.start():m.end()] + new if kind == 'a' else new) + t[m.end():]
        log[i].append((old, new, kind))
    for n, to in BR_EX.get(i, {}).items():
        m = re.search(r'(?m)^%d\. The one where.*?\n(?:.*\n)*?(Then [^\n]*)' % n, t)
        assert m, (i, n)
        s, e = m.span(1)
        log[i].append((t[s:e], t[s:e] + f", as [[{to}]] gives", 'ex'))
        t = t[:e] + f", as [[{to}]] gives" + t[e:]
    t = t.replace(',,', ',')
    t = wrap_examples(i, t)
    # a record of this proposal is named by its handle
    t = re.sub(r'\[\[([A-Z]+-\d+)(?=[\] ])', lambda m: '[[' + H[m.group(1)] if m.group(1) in H else m.group(0), t)
    texts[i] = t

def sec(s): return (' ' + ', '.join('§' + x for x in s)) if s else ''
def cit(e, tgt):
    p = e['part']
    return tgt + sec(e['sec']) + (f" from {p}" if p is not None else '')

out = [f"#+TITLE: Cite each edge in the text of the record that holds it", ""]
counts = collections.Counter()
for i in SET:
    es = [e for e in alledges if e['id'] == i and e['rel'] != 'SUPERSEDES']
    by = collections.defaultdict(list)
    for e in es:
        if (i, e['part'], e['to']) in DROPS and e['rel'] == 'CITES':
            counts['dropped'] += 1; continue
        by[e['rel']].append(cit(e, H.get(e['to'], e['to'])))
    out += [f"* {H[i]} {recs[i]['title']}", ":PROPERTIES:", f":KIND: {i.split('-')[0]}", f":SUPERSEDES: {i}"]
    for rel in ['BELONGS_TO', 'CITES', 'USES', 'CALLS', 'IMPORTS']:
        if by[rel]: out.append(f":{rel}: " + '; '.join(sorted(by[rel])))
    out += [":END:", texts[i].rstrip('\n'), ""]
# every CITES edge of a successor is in its text, in the part that holds it
unc = []
for i in SET:
    for e in alledges:
        if e['id'] != i or e['rel'] != 'CITES' or (i, e['part'], e['to']) in DROPS: continue
        tgt = H.get(e['to'], e['to'])
        if '[[' + tgt not in texts[i]: unc.append((i, e['part'], e['to']))

# moves: each edge of a standing record outside the proposal to a record it supersedes
moves = collections.defaultdict(lambda: collections.defaultdict(list))
for e in alledges:
    if e['rel'] == 'SUPERSEDES' or e['to'] not in H or e['id'] in H or e['id'] not in standing: continue
    moves[e['id']][e['rel']].append(cit(e, e['to']) + ' to ' + H[e['to']] + sec(e['sec']))
    counts['moves'] += 1
for r in sorted(moves, key=key):
    out += [f"* Move {r} {recs[r]['title']}", ":PROPERTIES:"]
    for rel in ['BELONGS_TO', 'CITES', 'USES', 'CALLS', 'IMPORTS']:
        if moves[r][rel]: out.append(f":{rel}: " + '; '.join(sorted(moves[r][rel])))
    out += [":END:", ""]
open(OUT + '/proposal.org', 'w').write('\n'.join(out))
json.dump({'set': SET, 'log': log, 'uncited': unc, 'counts': counts, 'moved_from': sorted(moves, key=key), 'wrapped': WRAPPED}, open(OUT + '/gen.json', 'w'), indent=1, ensure_ascii=False)
print(len(SET), dict(counts), 'uncited:', unc)
