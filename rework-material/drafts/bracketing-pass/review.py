#!/usr/bin/env python3
# Writes review.md from gen.json (written by generator.py).
import json, os, collections, re, sys
D = os.path.dirname(os.path.abspath(__file__))
g = json.load(open(os.path.join(D, 'gen.json')))
T = g['titles']; K = g['kinds']; R = g['res']; P = g['P']
CHECK = sys.argv[1] if len(sys.argv) > 1 else '(not run)'
def key(i):
    p, n = i.lstrip('?').upper().rsplit('-', 1); return (p, int(n)) if n.isdigit() else (p, 0)
def rn(i): return '`%s: %s`' % (i, T.get(i, '?'))
def at(p): return ('from ' + p) if p else 'from the whole record'
L = []; w = L.append
S = lambda k: sum(len(o[k]) for o in R.values())
LOOPY = lambda x: 'loop' in x['why'] or 'ruling 8' in x['why'] or 'provisional' in x['why']
added = [(i, a) for i in P for a in R[i]['added']]
doubt = [(i, x) for i in P for x in R[i]['doubtful']] + [(i, x) for i, xs in g['doubt_outside'].items() for x in xs]
dropped = [(i, d) for i, ds in g['dropped'].items() for d in ds]
moved = [(i, m) for i, ms in g['moved'].items() for m in ms]
reword_edges = [(i, e) for i, es in g['reword_edges'].items() for e in es]
rewords = [(i, r) for i, rs in g['rewords'].items() for r in rs]
byr = collections.defaultdict(list)
for i, r in rewords: byr[r['ruling']].append((i, r))

w('# The bracketing pass: review')
w('')
w("Draft of 2026-12-07, revised with the record keeper's rulings of 2026-12-06 and 2026-12-07 (rework.org, \"A record's text cites a term in brackets\") and unsaid-terms.md's verdicts. `generator.py` reads the live store (read commands only) and writes `proposal.org` and `gen.json`; `review.py` writes this file; `verify.py` checks the proposal.")
w('')
w('## Checks')
w('')
w('- `./recs-db check form proposal.org`: "%s"' % CHECK)
w('- `verify.py`: no bracket outside a block names a record its record has no edge to; no bracket or edge names `UL-31`; each uses and calls edge is cited in the section it goes from (anywhere in the text for a whole-record edge), or counted by a call\'s bracket or a field, or listed below; no term is bracketed twice in one section; with the brackets taken out, each text is the standing text with the rewordings listed below applied.')
w('')
w('## Counts')
w('')
by = collections.Counter(K[i] for i in P)
w('- Successors: %d (%s), the new business rule `?edge-cited`, and the retirement of %s.' % (len(P), ', '.join('%s %d' % (k, by[k]) for k in sorted(by)), rn('UL-31')))
w('- Held uses edges cited: %d (of them %d by a rewording\'s bracket). Calls edges cited: %d.' % (S('placed'), sum(1 for o in R.values() for p in o['placed'] if p['word'] == '(rewording)'), S('calls')))
cc = collections.Counter(c['how'] for o in R.values() for c in o['counted'])
w('- Held uses edges counted, with no bracket of their own (ruling 2, 3): %d by a call\'s bracket, %d by a field.' % (cc['call'], cc['field']))
ah = collections.Counter(a['how'] for i, a in added)
w('- Uses edges added: %d — %d for a noun, %d for a verb (ruling 7), %d for a field (ruling 3, no bracket); and %d for a rewording\'s term.' % (len(added), ah['noun'], ah['verb'], ah['field'], len(reword_edges)))
w('- Edges dropped: %d (%d to `UL-31`, %d by unsaid-terms.md). Edges moved to another term: %d.' % (len(dropped), sum(1 for i, d in dropped if d['to'] == 'UL-31'), sum(1 for i, d in dropped if d['to'] != 'UL-31'), len(moved)))
w('- Rewordings beyond adding brackets: %d (%s).' % (len(rewords), ', '.join('ruling %s: %d' % (k, len(v)) for k, v in sorted(byr.items()))))
w('- Doubtful uses, not added: %d (%d of them for BR-28 or ruling 8). Held edges not found: %d.' % (len(doubt), sum(1 for i, x in doubt if LOOPY(x)), S('notfound')))
w('- Moves of edges of standing records outside the proposal: %s.' % '; '.join('%s: %s' % (rn(s), '; '.join(v for vs in m.values() for v in vs)) for s, m in g['moves'].items()))
w('')
w('## The new business rule')
w('')
w('`?edge-cited: %s`, the proposal\'s source record. `UC-87 §2b1: Propose a record change` cites it beside `BR-59`:' % "A proposed record's text cites in double brackets each term it uses and each use case it calls")
w('```')
w([l for l in g['after']['UC-87'].split('\n') if l.startswith('- 2b1:')][0])
w('```')
w('```')
w(g['new']['text'])
w('```')
w('')
w('## Rewordings, by ruling')
w('')
NAMES = {'4': 'unsaid-terms.md, REWORD and BRACKET AS IS', '4, 6': 'unsaid-terms.md, and the system for the recs files',
         '4, 9': 'unsaid-terms.md, and the term for its synonym', '5': 'UI-15 says the proposal', '6': 'a use case\'s steps say "the system"',
         '9': 'a record says "category", never "kind"', '10': 'a record says "section", never "part"'}
for k, v in sorted(byr.items()):
    w('### Ruling %s: %s (%d)' % (k, NAMES.get(k, ''), len(v)))
    w('')
    for i, r in v:
        w('%s%s' % (rn(i), ', its title' if r['old'] == 'TITLE' else ''))
        w('```')
        w('- ' + r['before'].strip()); w('+ ' + r['after'].strip())
        w('```')
    w('')
w('Not reworded, read as not a synonym: UL-3 "The kind a record is" and DD-5 (they define Category); ADR-80 "kind of record change", ADR-9, IO-66, IO-67, UI-30 (an edge\'s kind, a JSON member); ADR-69 "draft" (the agent drafts). "Part" kept where it is not a record\'s section: UL-26\'s definition, IO-13, IO-46, IO-61, IO-66, IO-68, IO-70 "Each part of a record:" (parts of a name, a file, an edge), ADR-11, ADR-78, ADR-86, UC-82 3a/3a1, UI-30, UL-25, the Lean field `part` and the grammar\'s `part-key`.')
w('')
w('## Retired: `UL-31: Recs files`')
w('')
w('Reason: "Recs files is the name of the system the records describe, not a term." Each use case\'s Scope keeps "The recs files", with no bracket and no edge. No standing record outside the proposal holds an edge to it (%d).' % len(g['leftover_retired']))
w('')
w('## Edges dropped')
w('')
for i, d in sorted(dropped, key=lambda x: key(x[0])):
    w('- %s %s to %s: %s' % (rn(i), at(d['part']), rn(d['to']), d['why']))
w('')
w('## Edges moved to the term the sentence means')
w('')
for i, m in moved:
    w('- %s %s: %s → %s' % (rn(i), at(m['part']), rn(m['to']), rn(m['new'])))
w('')
w('## Edges added for a rewording\'s term')
w('')
for i, e in reword_edges:
    w('- %s %s to %s' % (rn(i), at(e['part']), rn(e['to'])))
w('')
w('## Edges added for a verb (ruling 7)')
w('')
for i, a in added:
    if a['how'] == 'verb': w('- %s %s to %s, "%s": %s' % (rn(i), at(a['part']), rn(a['to']), a['word'], a['line']))
w('')
w('## Edges added for a noun')
w('')
for i, a in added:
    if a['how'] == 'noun': w('- %s %s to %s, "%s": %s' % (rn(i), at(a['part']), rn(a['to']), a['word'].replace('\n', ' '), a['line']))
w('')
w('## Edges added for a field, with no bracket (ruling 3)')
w('')
for i, a in added:
    if a['how'] == 'field': w('- %s %s to %s, "%s": %s' % (rn(i), at(a['part']), rn(a['to']), a['word'], a['line']))
w('')
w('## Held edges counted with no bracket of their own (rulings 2, 3)')
w('')
for i in P:
    for c in R[i]['counted']: w('- %s %s to %s: by a %s, "%s"' % (rn(i), at(c['part']), rn(c['to']), "call's bracket" if c['how'] == 'call' else 'field', c['word']))
w('')
w('## Held edges not found')
w('')
for i in P:
    for x in R[i]['notfound']: w('- %s %s to %s: %s %s' % (rn(i), at(x['part']), rn(x['to']), x['why'], x['forms']))
w('')
w('## Uses between terms left out: BR-28 and ruling 8')
w('')
for i, x in doubt:
    if LOOPY(x): w('- %s to %s, "%s": %s' % (rn(i), rn(x['to']), x['word'], x['why']))
w('')
w('## Doubtful uses, not added')
w('')
for i, x in sorted(doubt, key=lambda x: key(x[0])):
    if not LOOPY(x): w('- %s %s to %s, "%s": %s — %s' % (rn(i), at(x['part']), rn(x['to']), x['word'].replace('\n', ' '), x['why'], x['line']))
w('')
w('## Questions')
w('')
for q in [
    'Pairs with no clear broader term, each left as the draft first met it: Category uses Identifier (Identifier has no edge to Category); Projection uses Identifier (Identifier has no edge to Projection); Citation uses Identifier (provisional; Identifier has no edge to Citation); Section uses Citation (Citation has no edge to Section); Successor uses Superseded (Superseded has no edge to Successor); Record keeper uses Record change, which Proposed and Accepted use (Proposed and Accepted have no edge to Record keeper). Which way does each go?',
    '`IO-53` says "section" for the heading of a use case\'s text (its h2) and, by ruling 10, for a step or an extension: one word, two things. Its h2 use is left unbracketed (doubtful).',
    'Ruling 3 names a use case\'s field; this draft counts an interest\'s stakeholder name the same way (the new rule says so too). Agreed?',
    'Records outside the use cases still say "the recs files" for the system, unbracketed and with no edge: the business rules\' examples (and the new rule\'s, kept so), ADR-8, ADR-47, ADR-69, ADR-72, IO-50, UL-41. Reword to "the system" too?',
    '`ADR-83 §Decision`, reworded as unsaid-terms.md gives ("the record retired directly"), no longer says Retirement, so its edge to `UL-43` is dropped. Keep the edge with "retirement" instead?',
    'Synonyms not reworded, read as not meaning a category or a section (listed above under the rewordings): a different reading?',
]:
    w('- ' + q)
w('')
open(os.path.join(D, 'review.md'), 'w').write('\n'.join(L) + '\n')
print('review.md', len(L), 'lines')
