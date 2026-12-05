import json, os, re, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse

LINEAGE = 'UL-20261204-ftxh'  # proposed in ../ul-lineage/, agreed before this proposal


def rdb(*args):
    return json.loads(subprocess.run([R + '/recs_db/recs-db', '--json', *args], cwd=R + '/recs_db',
                                     capture_output=True, text=True, check=True).stdout)


def exists(i):
    return subprocess.run([R + '/recs_db/recs-db', 'show', i], cwd=R + '/recs_db',
                          capture_output=True, text=True).returncode == 0


# each record this proposal supersedes, and its successor
NEW = {
    'ADR-20261203-m6dh': 'ADR-20261204-12he',
    'ADR-20261026-y9zt': 'ADR-20261204-8nzg',
    'ADR-20261204-19gr': 'ADR-20261204-2xmd',
    'IO-20261203-e2xj': 'IO-20261204-e5jb',
    'IO-20261203-f1t3': 'IO-20261204-e0xh',
    'IO-20261203-cmbh': 'IO-20261204-4953',
    'IO-20261204-gd6k': 'IO-20261204-y7s2',
    'IO-20261204-f3ky': 'IO-20261204-c32f',
    'BR-20261203-5x6q': 'BR-20261204-k9je',
    'BR-20261204-8qcq': 'BR-20261204-1v61',
    'UC-20261204-zh3z': 'UC-20261204-xvap',
    'UC-20261204-hq4t': 'UC-20261204-9vx9',
    'UI-20261204-jcbd': 'UI-20261204-mcbj',
    'UI-20261204-2fg0': 'UI-20261204-02e4',
    'UL-20261026-3m08': 'UL-20261204-dahf',
}
ADR_LINEAGE = 'ADR-20261204-zjy3'
IO_LINK = 'IO-20261204-pha8'
BR_LINKS = 'BR-20261204-pgmm'
for n in list(NEW.values()) + [ADR_LINEAGE, IO_LINK, BR_LINKS, LINEAGE]:
    assert not exists(n), n

# a word of the text, and the term it uses
TERMS = [
    (r'\brecords?\b', 'UL-20261015-0twc'),
    (r'\bcategor(?:y|ies)\b', 'UL-20261015-3avc'),
    (r'\brecord\s+keepers?\b', 'UL-20261015-5dhq'),
    (r'\bsuccessors?\b', 'UL-20261015-5wrg'),
    (r'\bwithdrawn\b|\bwithdrew\b', 'UL-20261015-agvt'),
    (r'\bcitations?\b|\bcit(?:e|es|ed|ing)\b', 'UL-20261015-aycy'),
    (r'\bstand(?:s|ing)?\b|\bstood\b', 'UL-20261015-b7wy'),
    (r'\bterms?\b', 'UL-20261015-jvrn'),
    (r'\bsupersed(?:e|es|ed|ing)\b', 'UL-20261015-sc9n'),
    (r'\bretir(?:e|es|ed|ing)\b', 'UL-20261015-t5vd'),
    (r'\baccepted\b', 'UL-20261015-x3nr'),
    (r'\bidentifiers?\b', 'UL-20261204-dahf'),
    (r'\bsections?\b', 'UL-20261027-1z2h'),
    (r'\btitles?\b', 'UL-20261028-chtt'),
    (r'\brecord\s+names?\b', 'UL-20261028-wm45'),
    (r'\binvalidated\s+sentences?\b|\binvalidates?\b', 'UL-20261128-yyb8'),
    (r'\bversions?\b', 'UL-20261202-vjda'),
    (r'\brecord\s+changes?\b', 'UL-20261202-x1rd'),
    (r'\bproposals?\b', 'UL-20261202-za86'),
    (r'\bagent\b', 'UL-20261202-zd85'),
    (r'\bedges?\b', 'UL-20261203-40yg'),
    (r'\bhandles?\b', 'UL-20261203-f8qy'),
    (r'\blineages?\b', LINEAGE),
    (r'\bsweeps?\b', 'UL-20261015-hw61'),
    (r'\bclarifications?\b', 'UL-20261015-yr9q'),
    (r'\bprojections?\b', 'UL-20261015-xjgm'),
    (r'\bretirements?\b', 'UL-20261203-ecyy'),
    (r'\bproposed\b', 'UL-20261015-qzvs'),
]


def words(text):
    t = text.lower()
    return {term for pat, term in TERMS if re.search(pat, t)}


def retarget(t):
    return NEW.get(t, t)


# ---------------------------------------------------------------- new records

ADR_LINEAGE_TEXT = """** Context
Every change to an accepted record supersedes it, and a record that had an
edge to a superseded record took a successor of its own, if only to move
that edge to the record that replaced it: one changed sentence of one
decision superseded 29 records, 28 of them only to move an edge. An edge
names one record, the record it was written to. A record rests on what the
records it cites, uses, calls or imports say, and a term on its bounded
context; a successor supersedes the records it names, and a proposal
proposes and retires the records it names.

An edge could read the record it names, as it was written; or an edge that
says what a record rests on could point at the lineage of the record it
names, and read the record that stands in that lineage.
** Decision
We will point each cites, uses, calls and imports edge, and each edge from a
term to its bounded context, at the lineage of the record it names, and read
it as the record that stands in that lineage at the version read: each
record that stands in it, where two or more do, and the retired record it
ends in, where none does. A supersede edge, and a proposal's edge to a record
it proposes or retires, reads the record it names. A withdrawn record's edges
read as of the version that withdrew it.
** Consequences
Read as of a version, each edge reads as of that version, so a record reads
as it did then, and a withdrawn record as it did while it stood. Where a
record speaks of an edge to a record, it means the record the edge reads.

A record with an edge to a record a proposal supersedes is examined, and
takes a successor only for a change of its own, or where the records that
stand in that lineage do not carry what it rests on as the superseded record
did: a section its edge names is not carried as it was, two or more records
supersede that record, or the record that stands is of a category the
record's category does not point to. A record with an edge to a record a
proposal retires takes a successor without that edge. A record whose edges
only move on stands as it is, and one change supersedes only the records it
changes.

A proposal's records are held to the records their edges name, so an
agreement is refused where a record an edge names no longer stands, and the
proposal is revised against what changed. A supersede edge never moves, so a
successor of a record that no longer stands is refused.
"""

ADR_LINK_TEXT = """** Context
A record refers to other records in its text: a use case's step to the
business rule it follows, a decision to the decisions it rests on. Each such
citation has an edge beside it, and an edge that says what a record rests on
reads the record that stands in the lineage of the record it names. A
citation written with the record name of the record it cites still names
that record once it is superseded, though its edge reads the successor, and
an edit to it in place would change an accepted record. Written as plain
text, a record name wrapped across two lines is found by no search for it,
and a title holds commas. An org link ends where its brackets close.

The text could keep the record name it was written with, beside an edge that
reads the successor; the record name could be edited in place, as an
exception to superseding; or the text could hold a link without a record
name, and the record name be filled in wherever the text is shown.
** Decision
We will write each citation in a record's text as an org link that holds the
identifier of the record it names and the sections it means, and no title,
and recs-db will fill in the record name of the record that stands in the
lineage of the record it names wherever it shows the text, as of a version
the record name that stood at it. A record's text links only to a record it
has an edge to.
** Consequences
The stored text of an accepted record never changes, and the text a reader is
shown names the record each edge reads. A search of the stored text for a
record's title finds no citation of it; a search for its identifier finds the
citations written to it, and the edges give those written to a record whose
lineage it is in. A link with no edge beside it is refused, so the text and
the edges cannot part.
"""

IO_LINK_TEXT = """Grammar (ABNF, RFC 5234), for a link in a record's text, written in org mode. name is as IO-20261203-c0yv gives it.

    link         = "[[" name [SP section *(", " section)] "]]"
    section      = "§" 1*(VCHAR except "," and "]")

VCHAR is as IO-20261203-tjhx gives it.

Each part of a link:
- name: the record the link cites: a record of the same proposal by its handle, any other by its identifier. It has no default.
- section: each section of that record the link means. Without sections it means the whole record.

The writer:
- writes each citation in a record's text as a link, on one line;
- writes no record name, title or description in a link.

recs-db:
- sends a link as the text holds it; the service replaces a handle in it with the identifier it draws for that handle;
- wherever it shows a record's text, in show, the review file and context, writes each link with the citation of each record that stands in the lineage of the record it names as its description, separated by "; ", or of the retired record the lineage ends in, and, as of a version, of each record that stood at it;
- reads no link inside a block, as IO-20261203-tjhx gives it.

Example, as the text holds it:

    A reserved book is refused, as [[EX-12 §2]] says.

Shown after `EX-12: Renew a loan` is superseded by `EX-15: Renew a loan`:

    A reserved book is refused, as [[EX-12 §2][EX-15 §2: Renew a loan]] says.

Example, in a proposal file, a link to a record of the same file:

    A loan lasts as long as [[?loan-period]] says.
"""

BR_LINKS_TEXT = """Rule: A record's text links only to a record it has an edge to.

1. The one where the linked record has an edge
Given the business rule `EX-3: A reserved book is not renewed` stands
When Ola proposes a use case whose step 2 links to `EX-3: A reserved book is not renewed` and cites it from step 2
Then the recs files propose it

2. The one where the linked record has no edge
Given the business rule `EX-3: A reserved book is not renewed` stands
When Ola proposes a use case whose step 2 links to `EX-3: A reserved book is not renewed`, with no edge to it
Then the recs files refuse the proposal, naming the link at step 2
"""

# ---------------------------------------------------------------- successors: each change to the old text

M6DH_WAS = """An accepted record never changes once written, and its status is the only
thing about it that changes. Every accepted record the project has had stays
readable, beside what replaced it, and a citation of one reads as it did when
it was written.

There is no clarification. A change to an accepted record's wording alone, a
typo included, takes a new identifier, a cost we accept. An invalidated sentence
or a citation the sweep repoints, held in an accepted record, is replaced by
a successor of that record, so one record change can supersede many records."""
M6DH_NOW = """An accepted record never changes once written, and its status is the only
thing about it that changes. Every accepted record the project has had stays
readable, beside what replaced it.

There is no clarification. A change to an accepted record's wording alone, a
typo included, takes a new identifier, a cost we accept. An invalidated
sentence held in an accepted record is replaced by a successor of that
record, so one record change can supersede many records."""

TEXT_FORM_WAS = "A block is as IO-20261203-tjhx gives it, and no line inside one is read by this grammar."
TEXT_FORM_NOW = ("A block is as IO-20261203-tjhx gives it, and no line inside one is read by this grammar. "
                 "A citation in the text is a link, as IO-20261204-pha8 gives it.")

EDITS = {
    'ADR-20261203-m6dh': [(M6DH_WAS, M6DH_NOW)],
    'ADR-20261204-19gr': [
        ("contexts, and the records database kept no grouping. Every change to an\n"
         "accepted record supersedes it, and every version comes through the clock node.",
         "contexts, and the records database kept no grouping. Each citation in a\n"
         "record's text held the record name it was written with. Every change to an\n"
         "accepted record supersedes it, and every version comes through the clock node."),
        ("identifier in the records' text and fields with its new one, links each",
         "identifier in the records' text and fields with its new one, rewrites each\n"
         "citation in the records' text as a link that holds no record name, links each"),
        ("without superseding them, when it renumbers them, when it links each term",
         "without superseding them, when it renumbers them, when it rewrites their\n"
         "citations as links, when it links each term"),
        ("its text as it held the old identifiers is not kept, which we accept.",
         "its text as it held the old identifiers and record names is not kept, which\n"
         "we accept."),
    ],
    'IO-20261203-e2xj': [
        (TEXT_FORM_WAS, TEXT_FORM_NOW),
        ('"Business rules" is text only: the citations it shows are CITES edges, written in the record\'s edges.',
         '"Business rules" is text only: each citation it shows is a link, and a CITES edge written in the record\'s edges.'),
    ],
    'IO-20261203-f1t3': [(TEXT_FORM_WAS, TEXT_FORM_NOW)],
    'IO-20261203-cmbh': [(TEXT_FORM_WAS, TEXT_FORM_NOW)],
    'IO-20261204-gd6k': [
        ("name, identifier and prefix are as IO-20261203-c0yv gives them, and block as IO-20261203-tjhx gives it.",
         "name, identifier and prefix are as IO-20261203-c0yv gives them, block as IO-20261203-tjhx gives it, and link as IO-20261204-pha8 gives it."),
        ("- text: the record in its category's form. A use case's",
         "- text: the record in its category's form, each citation in it a link. A use case's"),
        ("IO-20261203-e2xj gives, a business rule's parts as IO-20261203-f1t3 gives, an architectural decision's as IO-20261203-cmbh gives",
         "IO-20261204-e5jb gives, a business rule's parts as IO-20261204-e0xh gives, an architectural decision's as IO-20261204-4953 gives"),
    ],
    'IO-20261204-f3ky': [
        ("- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it.",
         "- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it, each link in it shown as IO-20261204-pha8 gives."),
    ],
    'BR-20261203-5x6q': [
        ("Rule: Leaving out each edge from a record to a record it supersedes, a record of a proposal has edges only to standing records and records of its own proposal.",
         "Rule: Leaving out each edge from a record to a record it supersedes, each edge of a record of a proposal names a standing record or a record of its own proposal."),
    ],
    'BR-20261204-8qcq': [
        ("3. The one where the used term is superseded\n"
         "Given step 1 of `EX-5: Return a book` uses the term `EX-2: Loan`\n"
         "  And Ola's proposal supersedes `EX-2: Loan` with `EX-13: Loan`\n",
         "3. The one where the used term is superseded\n"
         "Given step 1 of `EX-5: Return a book` uses the term `EX-2: Loan`\n"
         "  And Ola's proposal supersedes `EX-2: Loan` with `EX-13: Loan`\n"
         "  And `EX-5: Return a book` needs a change of its own\n"),
    ],
    'UC-20261204-zh3z': [
        ("7. Leaving out each edge from a record to a record it supersedes, and each record the proposal retires, the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least, and for each record that holds an invalidated sentence.\n",
         "7. Leaving out each edge from a record to a record it supersedes, and each record the proposal retires, the agent drafts a successor for each record examined that holds an invalidated sentence, for each record that has an edge to a record the proposal retires, and for each record that has an edge to a record the proposal supersedes whose successors do not carry what it rests on as that record did: a section the edge names is not carried as it was, two or more records supersede that record, or a record that stands in its lineage is of a category the record's category does not point to.\n"
         "8. The agent gives each record examined that takes no successor.\n"),
        ("- 7: `BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on`",
         "- 7: `BR-20261204-1v61: An updated edge goes to the successor and sections that carry what its record rests on`"),
    ],
    'UC-20261204-hq4t': [
        ("6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge to a record the proposal superseded or retired.",
         "6. The recs files give the agent each standing record and each open proposal that has, or holds a record that has, an edge that names a record the proposal superseded or retired."),
        ("5c. A record of the proposal has an edge to a record that no longer stands and that it does not supersede:",
         "5c. A record of the proposal has an edge that names a record that no longer stands and that it does not supersede:"),
        ("    5c2. The agent tells the record keeper each edge that refused it and what the records now say of the record it links to.",
         "    5c2. The agent tells the record keeper each edge that refused it and what the records now say of the record it names."),
        ("6a. No standing record and no open proposal has, or holds a record that has, an edge to a record the proposal superseded or retired: the use case succeeds.",
         "6a. No standing record and no open proposal has, or holds a record that has, an edge that names a record the proposal superseded or retired: the use case succeeds."),
        ("- 5c1: `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`",
         "- 5c1: `BR-20261204-k9je: A proposal's records rest only on standing records and on one another`"),
    ],
    'UI-20261204-jcbd': [
        ("- then gives each successor whose only change is its edge, by its record name. Say '[record name of the successor] changes only its edge to [record name of the record the proposal supersedes or retires].'\n",
         "- then, under 'Examined and left unchanged', gives each record the change examined and left unchanged, by its record name, one to a line; where there is none, it gives neither;\n"),
        ("Example, for a proposal of three records, one of them a successor for an invalidated sentence and one a successor whose only change is its edge:\n\n"
         "    This change proposes three records.\n\n"
         "    `EX-10: A withdrawn book names why it was withdrawn` (candidate)\n"
         "    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)\n"
         "    `EX-15: Withdraw a book`\n",
         "Example, for a proposal of two records, one of them a successor for an invalidated sentence, and one record examined and left unchanged:\n\n"
         "    This change proposes two records.\n\n"
         "    `EX-10: A withdrawn book names why it was withdrawn` (candidate)\n"
         "    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)\n"),
        ("    `EX-15: Withdraw a book` changes only its edge to `EX-12: The reply that tells a librarian a book is no longer on the shelf`.\n",
         "    Examined and left unchanged\n\n"
         "    `EX-15: Withdraw a book`\n"),
    ],
    'UI-20261204-2fg0': [
        ("Where the proposal changes the record only through its edge, the reply names",
         "Where the record needs a successor only because of its edge, to a record the proposal retires or to a record the proposal supersedes whose successors do not carry what it rests on as that record did, the reply names"),
        ("Example, where the proposal changes the record only through its edge:\n\n"
         "    This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it.",
         "Example, where the record needs a successor only because of its edge:\n\n"
         "    This proposal retires `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it."),
    ],
    'UL-20261026-3m08': [
        ("A record's\nfile, heading, projection line and every citation of it carry it.",
         "A record's\nfile, heading and projection line carry it, and so does each citation that names it."),
    ],
}

# edges a successor gains, beyond those of the record it supersedes: (from, rel, to, sections)
GAINS = {
    'ADR-20261204-19gr': [('Decision', 'CITES', 'ADR-20261204-8nzg', ['Decision'])],
    'IO-20261203-e2xj': [(None, 'CITES', IO_LINK, [])],
    'IO-20261203-f1t3': [(None, 'CITES', IO_LINK, [])],
    'IO-20261203-cmbh': [(None, 'CITES', IO_LINK, [])],
    'IO-20261204-gd6k': [(None, 'CITES', IO_LINK, [])],
    'IO-20261204-f3ky': [(None, 'CITES', IO_LINK, [])],
}
# edges a successor loses: the old record's edges that no longer hold (from, rel, to)
LOSES = {
    # the example link of the old decision cited a decision only as a sample
    'ADR-20261026-y9zt': 'all',
}

out = []


def record(id, kind, title, text, cites, supersedes):
    fields, parts = parse(kind, text)
    keys = {p['key'] for p in parts}
    for c in cites:
        assert c.get('from') is None or c['from'] in keys, (id, c)
    pairs = [(c.get('from'), c['rel'], c['to'], tuple(c['sections'])) for c in cites]
    assert len(pairs) == len(set(pairs)), id
    out.append({'id': id, 'kind': kind, 'title': title, 'text': text, 'fields': fields, 'parts': parts,
                'cites': cites, 'supersedes': supersedes})


def edge(to, rel='CITES', sections=(), frm=None):
    e = {'to': to, 'rel': rel, 'sections': list(sections)}
    if frm:
        e['from'] = frm
    return e


def uses_of(text, frm=None):
    return [edge(t, 'USES', (), frm) for t in sorted(words(text))]


# the new decision
_, ps = parse('ADR', ADR_LINEAGE_TEXT)
c = [edge('ADR-20261204-12he', sections=['Decision'], frm='Context'),
     edge('ADR-20261203-r04a', sections=['Decision'], frm='Context'),
     edge('ADR-20261204-15qf', sections=['Decision'], frm='Context')]
for p in ps:
    c += uses_of(p['text'], p['key'])
record(ADR_LINEAGE, 'ADR', 'Point each edge that says what a record rests on at the lineage of the record it names',
       ADR_LINEAGE_TEXT, c, [])

# the link: the successor of y9zt
_, ps = parse('ADR', ADR_LINK_TEXT)
c = [edge(ADR_LINEAGE, sections=['Decision'], frm='Context'),
     edge('ADR-20261204-12he', sections=['Decision'], frm='Context')]
for p in ps:
    c += uses_of(p['text'], p['key'])
record('ADR-20261204-8nzg', 'ADR', 'A record cites another record in its text by a link without its record name',
       ADR_LINK_TEXT, c, ['ADR-20261026-y9zt'])

record(IO_LINK, 'IO', "A link in a record's text is the handle or identifier of the record it cites and the sections it means, in double brackets",
       IO_LINK_TEXT,
       [edge('IO-20261203-c0yv'), edge('IO-20261203-tjhx'), edge('ADR-20261204-8nzg', sections=['Decision'])]
       + uses_of(IO_LINK_TEXT), [])

record(BR_LINKS, 'BR', "A record's text links only to a record it has an edge to", BR_LINKS_TEXT,
       [edge('UI-20261203-0r5b', frm='2')] + uses_of(BR_LINKS_TEXT), [])

# the successors
for old, new in NEW.items():
    if old == 'ADR-20261026-y9zt':
        continue
    d = rdb('show', old)
    r = d['record']
    assert d['status'] == 'Accepted', old
    text = r['text']
    for was, now in EDITS[old]:
        assert text.count(was) == 1, (old, was)
        text = text.replace(was, now)
    title = r['title']
    if old == 'ADR-20261204-19gr':
        title = ('Migrate the records once: renumber each record, rewrite its citations as links and bring them into '
                 'the categories each category points to in place, and write a node for each past proposal at its own versions')
    _, old_parts = parse(r['kind'], r['text'])
    _, new_parts = parse(r['kind'], text)
    old_by = {p['key']: p['text'] for p in old_parts}
    new_by = {p['key']: p['text'] for p in new_parts}
    cites = []
    for e in d['cites']:
        if LOSES.get(old) == 'all':
            continue
        cites.append(edge(retarget(e['to']), e['rel'], e['sections'] or [], e['from']))
    # USES edges follow the words: where the old record holds its uses by part, for each changed part, else for
    # the whole text, a use whose word left it is dropped and one whose word came into it is added
    if any(e['rel'] == 'USES' and e['from'] for e in d['cites']):
        scopes = [(k, old_by.get(k, ''), new_by.get(k, '')) for k in sorted(set(old_by) | set(new_by), key=str)]
    else:
        scopes = [(None, r['text'], text)]
    for key, o, n in scopes:
        if o == n:
            continue
        gone, came = words(o) - words(n), words(n) - words(o)
        cites = [e for e in cites if not (e['rel'] == 'USES' and e.get('from') == key and e['to'] in gone)]
        cites += [edge(t, 'USES', (), key) for t in sorted(came)]
    for frm, rel, to, secs in GAINS.get(old, []):
        cites.append(edge(to, rel, secs, frm))
    # a use dropped from one part that another part still holds stays only there; a use added twice is once
    seen, uniq = set(), []
    for e in cites:
        k = (e.get('from'), e['rel'], e['to'], tuple(e['sections']))
        if k not in seen:
            seen.add(k)
            uniq.append(e)
    want = {k: v for k, v in r.items() if k not in ('id', 'kind', 'recorded_at', 'text', 'title')}
    fields, _ = parse(r['kind'], text)
    if r['kind'] in ('UC',):
        assert fields == want, old
    record(new, r['kind'], title, text, uniq, [old])

# the new y9zt successor's identifier is in NEW too
assert {o['id'] for o in out} == set(NEW.values()) | {ADR_LINEAGE, IO_LINK, BR_LINKS}

# no record of the proposal names a record the proposal supersedes, but by a supersede edge
for rec in out:
    for e in rec['cites']:
        assert e['to'] not in NEW, (rec['id'], e)
        assert e['to'] in {o['id'] for o in out} or e['to'] == LINEAGE or exists(e['to']), (rec['id'], e)
    for o in NEW:
        assert o not in rec['text'], (rec['id'], o)

with open(S + '/edge-lineage.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')

# the records examined: every standing record with an edge, but a supersede edge, to a record superseded here
examined = {}
for old in NEW:
    for c in rdb('cited-by', old, '--all'):
        if c['rel'] != 'SUPERSEDES' and c['status'] == 'Accepted' and c['from'] not in NEW:
            examined.setdefault(c['from'], set()).add((old, c['rel'], c.get('part') or '', tuple(c.get('sections') or [])))
with open(S + '/examined.json', 'w') as f:
    json.dump({k: sorted(map(list, v)) for k, v in sorted(examined.items())}, f, indent=1)
print(len(examined), 'records examined')
