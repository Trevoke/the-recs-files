#!/usr/bin/env python3
# Writes review.md from gen.json (written by generator.py).
import json, os, collections, re
D = os.path.dirname(os.path.abspath(__file__))
g = json.load(open(os.path.join(D, 'gen.json')))
T = g['titles']; K = g['kinds']; R = g['res']; P = g['P']
def key(i):
    p, n = i.rsplit('-', 1); return (p, int(n))
def rn(i): return '`%s: %s`' % (i, T[i])
def at(p): return ('at ' + p) if p else 'whole record'
L = []
w = L.append

placed = sum(len(o['placed']) for o in R.values()); calls = sum(len(o['calls']) for o in R.values())
added = sum(len(o['added']) for o in R.values()); doubt = sum(len(o['doubtful']) for o in R.values()) + sum(len(v) for v in g['doubt_outside'].values())
nf = sum(len(o['notfound']) for o in R.values())
moved = sum(len(set(v)) for m in g['moves'].values() for v in m.values())
only_added = [i for i in P if not any(x for x in (R[i]['placed'], R[i]['calls'], R[i]['notfound']))]

w('# The bracketing pass: review')
w('')
w('Draft of 2026-12-07 for rework.org\'s item "A record\'s text cites a term in brackets", its remaining part: the bracketing pass, one proposal, drafted by a script, as TRF-101 was. `generator.py` reads the live store (recs-db read commands only) and writes `proposal.org` and `gen.json`; this file is written from `gen.json` by `review.py`; `verify.py` checks the proposal.')
w('')
w('Checks:')
w('- `./recs-db check form proposal.org`: "The change would be applied; nothing was written." (4,050 lines, 125 records, about a second; nothing in its size broke.) A copy with one bracket naming a record it has no edge to is refused by `a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to`, so the dry run does apply BR-59.')
w('- `verify.py`: no bracket outside a block names a record its record has no edge to; every uses and calls edge is bracketed, in the text of the part that holds it, except those listed under "Held terms not found"; with the brackets taken out, each text is the text that stands, but for the underlines of the calls, UC-74\'s repair and UC-87\'s added citation.')
w('- The edges added close no loop (BR-28); those that would are listed with the doubtful ones.')
w('')
w('## Counts')
w('')
by = collections.Counter(K[i] for i in P)
w('- Successors: %d, by category: %s; and the new business rule, `?edge-cited`. %d of the successors are records that held no uses or calls edge and take one here: %s.' % (
    len(P), ', '.join('%s %d' % (k, by[k]) for k in ['ADR', 'BR', 'DD', 'IO', 'UC', 'UI', 'UL']), len(only_added), ', '.join(only_added)))
pk = collections.Counter();
for i in P: pk[K[i]] += len(R[i]['placed'])
w('- Uses edges cited where the record already held them: %d (%s). A part that holds two edges to one term is one bracket.' % (placed, ', '.join('%s %d' % (k, pk[k]) for k in ['ADR', 'BR', 'DD', 'IO', 'UC', 'UI', 'UL'])))
w('- Calls edges cited, the underlined phrase as the words: %d, in 8 use cases. No underline is left.' % calls)
w('- Uses edges added, each cited: %d. Doubtful uses not added: %d. Held edges not found in their text: %d.' % (added, doubt, nf))
w('- Moves: %d edge of %d standing record outside the proposal (%s); every other edge into a superseded record is held by a record that itself takes a successor, whose edge names the successor\'s handle (BR-57 example 4).' % (moved, len(g['moves']), ', '.join(rn(s) for s in g['moves'])))
w('- Standing records outside the proposal, the features and user workflows aside: `ADR-9`, `UL-29` (each read; every use found is doubtful), and the three bounded contexts.')
w('')
w('How a bracket is placed: one bracket per edge, at the first use of the term in the part that holds the edge (in the whole text for an edge the record holds), preferring prose to quotes and fields, the noun to a verb form, and, for the two Accepted and the two Abandoned, a word whose sentence is about a record or a proposal as the edge says. A data description cites its uses in its citation line, after its cites and before its imports, with the word its docstrings say (IO-69). A bracket that would have spanned a line break joins the two lines (%d places).' % sum(1 for i in P for p in R[i]['placed'] if p['nl']))
w('')
w('## The new business rule')
w('')
w('`?edge-cited`: "A proposed record\'s text cites in double brackets each term it uses and each use case it calls". A new business rule, not a successor to `BR-59: A proposed record\'s text cites in double brackets only records it has an edge to`: the two refuse different proposals for different reasons to change. BR-59 refuses a bracket with no edge; this refuses an edge with no bracket. Which brackets count as an edge (a citation inside a block does not, BR-59 §5) and which edges need a bracket (uses and calls; cites and imports could be added later) change apart, and one record holding both would have two reasons to change. UC-87\'s successor adds it to step 2b1\'s Business rules line, with a cites edge from 2b1:')
w('')
w('```')
w([l for l in g['after']['UC-87'].split('\n') if l.startswith('- 2b1:')][0])
w('```')
w('')
w('Its text, as the proposal holds it:')
w('')
w('```')
w(g['new']['text'])
w('```')
w('')
w('It is the proposal\'s source record (`#+SOURCE_RECORD: ?edge-cited`). Its code comes after the agreement.')
w('')
w('## UC-74\'s repair')
w('')
w('`?uc-74` writes its Business rules line `- 7, 8: [[?br-58]]`: BR-45\'s bracket repaired to BR-58, which this proposal also supersedes, so the handle. Its cites edges from 7 and 8 already name BR-58.')
w('')
w('## Every added edge')
w('')
w('Each a uses edge the record did not hold, for a word its sentence uses in the term\'s meaning, cited at that word. Use cases and decisions hold it from the part the word is in; other categories from the whole record, as they hold their uses edges now. "n" counts the uses of the term the edge covers there.')
w('')
for i in sorted(P, key=key):
    if not R[i]['added']: continue
    w('### %s' % rn(i))
    for a in R[i]['added']:
        w('- %s, %s, "%s" (n=%d): %s' % (rn(a['to']), at(a['part']), a['word'].replace('\n', ' '), a['n'], a['line']))
    w('')
w('## Held terms not found')
w('')
w('An edge the record holds whose term no word of the part (or text) says, in any form, outside brackets, blocks and code. Not forced: the edge may be wrong, or the word may be one the records do not own. Left unbracketed in the proposal.')
w('')
why = collections.defaultdict(list)
for i in sorted(P, key=key):
    for x in R[i]['notfound']:
        why[re.sub(r'cited for (UL|UC)-\d+$', 'cited for the other term of that word', x['why'])].append((i, x))
for k, xs in why.items():
    w('### %s (%d)' % (k[0].upper() + k[1:], len(xs)))
    for i, x in xs:
        w('- %s, %s: %s%s' % (rn(i), at(x['part']), rn(x['to']), (' (words found: %s)' % ', '.join(x['forms'])) if x['forms'] else ''))
    w('')
w('## Edges whose word reads as the other status')
w('')
w('The record holds the edge to one Accepted or Abandoned, but the only word for it reads as the other one\'s: a record\'s status (UL-22, UL-33) or a proposal\'s (UL-36, UL-37). Bracketed as the edge says; the edge may be wrong.')
w('')
for i in sorted(P, key=key):
    for p in R[i]['placed']:
        if p['homonym']: w('- %s, %s: %s, "%s"' % (rn(i), at(p['part']), rn(p['to']), p['word']))
w('')
w('## Held edges cited at a verb, or in a field')
w('')
vb = collections.Counter(); fl = []
for i in P:
    for p in R[i]['placed']:
        if p['verb']: vb[T[p['to']]] += 1
        if p['zone']: fl.append((i, p))
w('Cited at a verb form of the term, the only form the part says: %s.' % ', '.join('%s %d' % kv for kv in vb.most_common()))
w('')
w('Cited in a use case\'s scope, or inside quotes, the only place the text says it:')
for i, p in sorted(fl, key=lambda x: key(x[0])):
    w('- %s, %s: %s, "%s"' % (rn(i), at(p['part']), rn(p['to']), p['word']))
w('')
w('## Doubtful uses, not added')
w('')
dd = collections.defaultdict(list)
for i in sorted(P, key=key):
    for x in R[i]['doubtful']: dd[x['why'] if 'loop' not in x['why'] else 'would close a loop of edges, which BR-28 refuses'].append((i, x))
for i, xs in sorted(g['doubt_outside'].items(), key=lambda kv: key(kv[0])):
    for x in xs: dd[x['why'] if 'loop' not in x['why'] else 'would close a loop of edges, which BR-28 refuses'].append((i, x))
for k in sorted(dd, key=lambda k: -len(dd[k])):
    xs = dd[k]
    w('### %s (%d)' % (k[0].upper() + k[1:], len(xs)))
    for i, x in xs:
        extra = (' — ' + x['why'].split(': ', 1)[1]) if 'loop' in x['why'] else ''
        w('- %s, %s: %s, "%s": %s%s' % (rn(i), at(x['part']), rn(x['to']), x['word'].replace('\n', ' '), x['line'], extra))
    w('')
loops_n = len(dd.get('would close a loop of edges, which BR-28 refuses', []))
w('## Questions')
w('')
for q in [
    'One bracket per edge, at the first use in the part that holds it, as this draft does; or a bracket at every sentence that uses the term? `ADR-86: A record\'s text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says` says "each uses edge where a sentence uses the term", which reads either way.',
    'A term used only inside a call\'s phrase (31 uses edges, under "Held terms not found"): IO-68\'s description takes no bracket, so the term cannot be cited inside the call\'s. Keep the edge unbracketed, drop it, or let the new rule count the call\'s bracket as citing it?',
    'The %d other held edges not found (no form of the word in the part, or only inside a longer term or a block): drop each edge, or keep it unbracketed?' % (nf - sum(1 for i in P for x in R[i]['notfound'] if 'underlined' in x['why'])),
    'The edges whose word reads as the other status (UL-22/UL-36, UL-33/UL-37): move each to the other term?',
    'Definitions in a circle: %d uses between terms are left out because each would close a loop that BR-28 refuses (Record and Identifier, Record and Title, Successor and Superseded, Citation and Reference...). Which direction does the record keeper keep, or does a term\'s definition not count as a use?' % loops_n,
    'A use case\'s primary actor "Record keeper" and each stakeholder\'s name are left unbracketed (doubtful): bracket them, which puts a bracket in the actor field and the stakeholder\'s name, or not?',
    'Verb forms (stands, cites, supersedes, invalidates...) are cited where the record already holds the edge and they are its only word, but never added where it does not (listed as doubtful). Is a verb a use of a status or of Standing record, Citation, Invalidated sentence?',
    'The source record is the new business rule, `?edge-cited`, the one record whose change is a decision; the rest carry out `ADR-86` (itself taking a successor here). Agreed?',
    'The belongs-to edge stays uncited (the foreman\'s reading, not yet ruled).',
]:
    w('- ' + q)
w('')
w('## Ten records, before and after')
w('')
SAMPLE = ['UC-74', 'UC-48', 'ADR-86', 'ADR-4', 'BR-59', 'DD-29', 'IO-61', 'UI-15', 'UL-1', 'UL-39']
for i in SAMPLE:
    if i not in P: continue
    w('### %s' % rn(i))
    w('')
    w('Before:')
    w('```')
    w(g['before'][i].rstrip('\n'))
    w('```')
    w('After:')
    w('```')
    w(g['after'][i].rstrip('\n'))
    w('```')
    w('')
open(os.path.join(D, 'review.md'), 'w').write('\n'.join(L) + '\n')
print('review.md', len(L), 'lines')
