# Writes proposal.org from the live store's texts (fetched into SCRATCH) and the edits below.
import json, sys, collections
S = sys.argv[1]
OUT = sys.argv[2]
def txt(i): return open(S + i + '.txt').read().rstrip('\n')
def sub(t, a, b, n=1):
    assert t.count(a) == n, (a[:70], t.count(a)); return t.replace(a, b)

# ---- ADR-61 successor
adr61 = '''** Context
A record refers to other records in its text: a use case's step to the
business rule it follows, a decision to the decisions it rests on. Each such
citation is one of the record's edges, written where the text cites it. A
citation written with its record name holds the title the cited record had
when it was written. Written as plain text, a record name wrapped across two
lines is found by no search for it, and a title holds commas. In org mode,
text in double brackets ends where its brackets close, and a link may carry
a description after its target.

A record's sentences also use terms, each use one of its uses edges, and a
sentence says a term in whatever form it needs: lend, lent, a loan. A use
case's step calls another use case in a phrase of its own: validates the
proposal against the standing records. Held as an edge alone, a use names
no sentence that makes it, and a sentence that still says a renamed term's
old word reads as if it said the new one; a call marked by underlining the
step's phrase names no use case in the text.

The text could hold each citation's record name as it was written; or it
could hold each edge without a record name, the record name filled in from
the record the edge names wherever the text is shown. A term's uses could be
held as edges alone, and a call marked by an underlined phrase; or each
could be cited where its sentence uses the term or calls the use case, with
the words the sentence says.
** Decision
We will write each edge in a record's text, where the text cites it, in
double brackets, with the identifier of the record it names and the sections
it means, and no title, and recs-db will fill in the record name of that
record wherever it shows the text. We will write each uses edge where a
sentence uses the term, and each calls edge where a step calls the use case,
in double brackets, with the identifier of the record it names and, as its
description, the words the sentence says for it, and recs-db will show those
words. A record that uses a term has a uses edge to it. What a record's text
cites in double brackets is one of the record's edges.
** Consequences
The text a reader is shown names each record it cites by its record name,
and each term it uses and each use case it calls by the words its sentence
says. A search of the stored text for a record's title finds no citation of
it; a search for its identifier finds each citation of it, each sentence
that uses it and each step that calls it. An edge the text cites is an edge
the record has, so the text and the edges cannot part.

An edge moved to a successor keeps its words. A sentence that still says a
renamed term's old word is an invalidated sentence, replaced by a successor
of the record that holds it, in the proposal that renames the term, as
[[ADR-85 §Consequences]] gives.'''

# ---- IO-65 successor
io65 = txt('IO-65')
io65 = sub(io65, '''    cited        = "[[" name [SP section *(", " section)] "]]"
    section      = "§" 1*(VCHAR except "," and "]")''',
'''    cited        = "[[" name [SP section *(", " section)] "]]"
    described    = "[[" name "][" description "]]"
    section      = "§" 1*(VCHAR except "," and "]")
    description  = 1*((VCHAR except "[" and "]") / SP)''')
io65 = sub(io65, '''- section: each section of that record the edge means. Without sections it means the whole record.''',
'''- section: each section of that record the edge means. Without sections it means the whole record.
- description: in a uses edge, the words the sentence says for the term it uses; in a calls edge, the words the step says for the use case it calls; each in whatever form the sentence needs. It has no default.''')
io65 = sub(io65, '''- writes each edge where the record's text cites it, as cited gives, on one line; what the text cites so is one of the record's edges, as [[ADR-61 §Decision]] gives;
- writes no record name, title or description in it.''',
'''- writes each edge where the record's text cites it, as cited gives, on one line; what the text cites so is one of the record's edges, as [[?adr-61 §Decision]] gives;
- writes each uses edge where a sentence uses the term, and each calls edge where a step calls the use case, as described gives, on one line, and a uses edge to each term a sentence uses, as [[?adr-61 §Decision]] gives;
- writes no record name, title or description in an edge written as cited gives.''')
io65 = sub(io65, '''- sends the text as it holds each edge; the service replaces a handle in it with the identifier it draws for that handle;
- wherever it shows a record's text, in show, the review file and context, writes each edge where the text cites it with the citation of the record it names as its description, the text as it stood at the version read;''',
'''- sends the text as it holds each edge; the service replaces a handle in it with the identifier it draws for that handle, and leaves a description as it is;
- wherever it shows a record's text, in show, the review file and context, writes each edge written as cited gives with the citation of the record it names as its description, and each written as described gives as the text holds it, the text as it stood at the version read;''')
io65 = sub(io65, '''to the record and sections the edge moves to, as [[ADR-81]] gives.''',
'''to the record and sections the edge moves to, as [[ADR-81]] gives, and never rewrites a description.''')
io65 = sub(io65, '''Example, in a proposal file, an edge to a record of the same file:

#+begin_example
    A loan lasts as long as [[?loan-period]] says.
#+end_example''',
'''Example, a term used, as the text holds it and as it is shown:

#+begin_example
    The library [[EX-13][lent]] the book to Ola on 1 October.
#+end_example

Shown after `EX-13: Lend` is superseded by `EX-21: Lend`, and the edge is moved:

#+begin_example
    The library [[EX-21][lent]] the book to Ola on 1 October.
#+end_example

The description stays lent. Had the successor renamed the term, the sentence would be an invalidated sentence, and the record that holds it would take a successor in that proposal.

Example, a step that calls a use case:

#+begin_example
    3. The agent [[EX-30][validates the proposal against the standing records]].
#+end_example

Example, in a proposal file, an edge to a record of the same file, and a term of the same file used:

#+begin_example
    A [[?loan][loan]] lasts as long as [[?loan-period]] says.
#+end_example''')

# ---- IO-56 successor
io56 = txt('IO-56')
io56 = sub(io56, '''Example, a new term:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :USES: ?quote
    :END:
    The last day on which a ?quote can be accepted.

A new term, Expiry date, in the bounded context EX-2. Its text and its USES name the term its file heads ?quote; the service replaces both with the identifier it draws for ?quote.''',
'''Example, a new term:

#+begin_example
    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :USES: ?quote
    :END:
    The last day on which a [[?quote][quote]] can be accepted.
#+end_example

A new term, Expiry date, in the bounded context EX-2. Its text cites the term its file heads ?quote where its sentence uses it, with the word quote, and its USES names it; the service replaces the handle in both with the identifier it draws for ?quote, and leaves the word as it is.''')
io56 = sub(io56, '[[IO-65]]', '[[?io-65]]', 2)
io56 = sub(io56, '[[IO-64]]', '[[?io-64]]')
io56 = sub(io56, '[[ADR-76 §Decision]]', '[[?adr-76 §Decision]]')

# ---- IO-64 successor
io64 = txt('IO-64')
io64 = sub(io64, '''and cited as [[IO-65]] gives it.''', '''and cited and described as [[?io-65]] gives them.''')
io64 = sub(io64, '''    cites      = cited *(", " cited) LF''', '''    cites      = (cited / described) *(", " (cited / described)) LF''')
io64 = sub(io64, '''- writes the Lean in one block of language lean, and outside it only, where the record cites a record or imports a data description, one line before it that cites each of its CITES and IMPORTS edges, as [[IO-65]] gives;''',
'''- writes the Lean in one block of language lean, and outside it only, where the record cites a record, uses a term or imports a data description, one line before it that cites each of its CITES, USES and IMPORTS edges, as [[?io-65]] gives: a USES edge as described gives, with the words its docstrings say for the term, and no edge in a docstring;''')
io64 = sub(io64, '''The line before the block cites EX-12 §Decision, the record's one CITES edge, and ?identifier, its one IMPORTS edge; the block is the type Retirement, as in the example above.''',
'''The line before the block cites EX-12 §Decision, the record's one CITES edge, and ?identifier, its one IMPORTS edge; the block is the type Retirement, as in the example above.

Example, with a USES edge and an IMPORTS edge:

#+begin_example
    [[EX-31][proposal]], [[?identifier]]
    #+begin_src lean
    /-- A retirement is a record a proposal would retire, with the reason the proposal gives. -/
    structure Retirement where
      /-- The identifier of the record to retire. -/
      record : Identifier
      /-- Why the proposal retires the record. -/
      reason : String
      /-- The reason is not empty. -/
      v1 : reason ≠ ""
    #+end_src
#+end_example

The line before the block cites EX-31, the term its docstrings say proposal for, the record's one USES edge, and ?identifier, its one IMPORTS edge; the docstrings hold no edge.''')

# ---- ADR-76 successor
adr76 = txt('ADR-76')
adr76 = sub(adr76, 'A term is cited by its record name.', "A term is cited by its record name, or, where a record's text uses it, by the words its sentence says, as [[?adr-61 §Decision]] gives.")

# ---- UL-9 successor
ul9 = '''A reference to a record by its record name, with any sections it means
written after its identifier, or by its identifier and the words a sentence
says for it; or to a heading of the knowledge base.'''

# ---- UI-26 successor
ui26 = txt('UI-26')
ui26 = sub(ui26, '''- then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'
''', '''- then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'
- then, under 'Set aside', gives each record the agent set aside from the records found to be related to the proposal, one to a line: its record name, and in one line why it was set aside, so the record keeper can bring it back by revising the proposal. Say '[record name of the record set aside]: [why it was set aside].' Where the agent set none aside, it gives neither;
''')
ui26 = sub(ui26, '''    `EX-15: Withdraw a book` changes only its edge to `EX-16: Print a receipt for every loan`.

    Agree, revise, defer or abandon?''', '''    `EX-15: Withdraw a book` changes only its edge to `EX-16: Print a receipt for every loan`.

    Set aside

    `EX-18: Fine a late book`: it fines a loan, and a withdrawn book is on no loan.

    Agree, revise, defer or abandon?''')
ui26 = sub(ui26, 'Example, for a proposal of three records and a retirement, one of the records a successor for an invalidated sentence and one a successor whose only change is its edge, that moves one edge:',
       'Example, for a proposal of three records and a retirement, one of the records a successor for an invalidated sentence and one a successor whose only change is its edge, that moves one edge and sets one record aside:')

# ---- BR-45 successor
br45 = txt('BR-45') + '''

5. The one where the used term is renamed
Given step 1 of `EX-5: Return a book` says "loan", citing `EX-2: Loan`
  And Ola's proposal supersedes `EX-2: Loan` with `EX-13: Lending`
When the agent finds what Ola's proposal changes
Then the edge of step 1 of `EX-5: Return a book` moves to `EX-13: Lending`, the sentence of step 1 that says "loan" is invalidated, and `EX-5: Return a book` takes a successor whose step 1 says "lending", citing `EX-13: Lending`'''

H = {'ADR-61': '?adr-61', 'IO-65': '?io-65', 'IO-56': '?io-56', 'IO-64': '?io-64', 'ADR-76': '?adr-76', 'UL-9': '?ul-9', 'UI-26': '?ui-26', 'BR-45': '?br-45'}
def edges(i, extra_uses=(), cites_override=None):
    es = json.load(open(S + i + '.edges.json'))
    by = collections.defaultdict(list)
    for e in es:
        to = H.get(e['to'], e['to'])
        c = to + (' ' + ', '.join('§' + s for s in e['s']) if e['s'] else '') + (' from ' + e['part'] if e['part'] else '')
        by[e['rel']].append(c)
    for u in extra_uses: by['USES'].append(u)
    if cites_override is not None: by['CITES'] = cites_override
    def k(c):
        h = c.split(' ')[0].lstrip('?').upper(); p, n = h.rsplit('-', 1); return (p, int(n), c)
    return {r: sorted(set(v), key=k) for r, v in by.items()}

recs = [
 ('?adr-61', "A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says", 'ADR', 'ADR-61',
  edges('ADR-61', ['UL-7 from Consequences', 'UL-15 from Consequences', 'UL-15 from Context', 'UL-15 from Decision', 'UL-35 from Consequences', 'UL-40 from Consequences'], ['ADR-85 §Consequences from Consequences']), adr61),
 ('?ul-9', 'Citation', 'UL', 'UL-9', edges('UL-9'), ul9),
 ('?adr-76', 'Each term and each bounded context is a record of its own', 'ADR', 'ADR-76', edges('ADR-76', ['?ul-9 from Consequences']), None),
 ('?io-65', "An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets", 'IO', 'IO-65', edges('IO-65', ['UL-15', 'UL-35']), io65),
 ('?io-64', "A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered", 'IO', 'IO-64', edges('IO-64', ['UL-15']), io64),
 ('?io-56', "A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text", 'IO', 'IO-56', edges('IO-56'), io56),
 ('?ui-26', 'The reply that shows a proposal', 'UI', 'UI-26', edges('UI-26', ['UL-1', 'UL-6', 'UL-41']), ui26),
 ('?br-45', 'An updated edge goes to the successor and sections that carry what its record rests on', 'BR', 'BR-45', edges('BR-45', ['UL-35']), br45),
]
# ADR-76 successor cites ?adr-61 §Decision from Consequences
recs[2] = recs[2][:4] + ({**recs[2][4], 'CITES': sorted(recs[2][4].get('CITES', []) + ['?adr-61 §Decision from Consequences'])}, adr76)
out = ["#+TITLE: Cite each term a sentence uses and each use case a step calls, with the words the sentence says", "#+SOURCE_RECORD: ?adr-61", ""]
for h, title, kind, sup, es, text in recs:
    out += [f"* {h} {title}", ":PROPERTIES:", f":KIND: {kind}", f":SUPERSEDES: {sup}"]
    for rel in ['BELONGS_TO', 'CITES', 'USES', 'CALLS', 'IMPORTS']:
        if es.get(rel): out.append(f":{rel}: " + '; '.join(es[rel]))
    out += [":END:", text, ""]
# moves: each edge of a standing record outside the proposal to a record the proposal supersedes
inc = json.load(open(S + 'incoming.json'))
mv = collections.defaultdict(lambda: collections.defaultdict(list)); titles = {}
for e in inc:
    if e['id'] in H: continue
    titles[e['id']] = e['title']
    sec = ' ' + ', '.join('§' + s for s in e['s']) if e['s'] else ''
    mv[e['id']][e['rel']].append(e['to'] + sec + (' from ' + e['part'] if e['part'] else '') + ' to ' + H[e['to']] + sec)
def key(i): p, n = i.rsplit('-', 1); return (p, int(n))
for r in sorted(mv, key=key):
    out += [f"* Move {r} {titles[r]}", ":PROPERTIES:"]
    for rel in ['CITES', 'USES']:
        if mv[r][rel]: out.append(f":{rel}: " + '; '.join(sorted(set(mv[r][rel]))))
    out += [":END:", ""]
open(OUT, 'w').write('\n'.join(out).rstrip('\n') + '\n')
print('records', len(recs), 'moved records', len(mv), 'moved edges', sum(len(set(v)) for m in mv.values() for v in m.values()))
