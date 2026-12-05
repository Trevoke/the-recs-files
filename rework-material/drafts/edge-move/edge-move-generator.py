import json, os, re, subprocess, sys
S = os.path.dirname(os.path.abspath(__file__))
R = '/home/stag/src/workbench/recs-files-relatedb'
sys.path.insert(0, R + '/rework-material/drafts/ul-four-terms')
from parts import parse


def rdb(*args):
    return json.loads(subprocess.run([R + '/recs_db/recs-db', '--json', *args], cwd=R + '/recs_db',
                                     capture_output=True, text=True, check=True).stdout)


def exists(i):
    return subprocess.run([R + '/recs_db/recs-db', 'show', i], cwd=R + '/recs_db',
                          capture_output=True, text=True).returncode == 0


# each record this proposal supersedes, and its successor
NEW = {
    'ADR-20261203-m6dh': 'ADR-20261205-s1v8',
    'ADR-20261026-y9zt': 'ADR-20261205-fpbt',
    'ADR-20261204-19gr': 'ADR-20261205-w0s5',
    'ADR-20261203-w8q6': 'ADR-20261205-70qm',
    'IO-20261203-e2xj': 'IO-20261205-t426',
    'IO-20261203-f1t3': 'IO-20261205-b6ym',
    'IO-20261203-cmbh': 'IO-20261205-nka4',
    'IO-20261204-gd6k': 'IO-20261205-5j1p',
    'IO-20261204-f3ky': 'IO-20261205-3y5e',
    'BR-20261204-8qcq': 'BR-20261205-712e',
    'UC-20261204-zh3z': 'UC-20261205-wa17',
    'UI-20261204-jcbd': 'UI-20261205-fkzc',
    'UI-20261204-2fg0': 'UI-20261205-6ae8',
}
ADR_MOVE = 'ADR-20261205-rpn5'
IO_LINK = 'IO-20261205-azj6'
BR_LINKS = 'BR-20261205-0f6c'
for n in list(NEW.values()) + [ADR_MOVE, IO_LINK, BR_LINKS]:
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
    (r'\bidentifiers?\b', 'UL-20261026-3m08'),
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

ADR_MOVE_TEXT = """** Context
Every change to what an accepted record says supersedes it. A record with an
edge to a superseded record took a successor of its own, if only to point
that edge at the record that replaced it: one changed sentence of one
decision superseded 29 records, 28 of them only for an edge. A record rests
on what the records it cites, uses, calls or imports say, and a term on the
bounded context it belongs to; each citation in a record's text is a link
with an edge beside it. The records are read as they stand far more often
than as they stood at an earlier version.

An edge could keep naming the record it was written to, the record that
holds it taking a successor; it could name the record and every successor
after it, and find the one that stands each time it is read; or it could be
moved, in place, to the successor.
** Decision
When a proposal that supersedes a record with one successor is accepted, we
will move each cites, uses, calls and imports edge of a standing record that
names it, and each edge from a standing term to it as the term's bounded
context, to that successor and the sections of it that carry what the record
rests on, and rewrite the link its edge carries in the record's text, in
place, at the version that accepts the proposal. That version records where
each edge it moves pointed before, and the text of each link it rewrites. A
supersede edge, a proposal's edges, and the edges of a withdrawn record or
of a record of an open proposal are never moved.
** Consequences
An edge names what stands, and a read of the standing records follows it
with no calculation; a read as of an earlier version looks up each move of
an edge made after it, and only such a read pays for it. A record's text
names what its edges name, as of any version. A withdrawn record's edges are
as they were at the version that withdrew it.

A record with an edge to a record that a proposal supersedes with two or
more successors, or with a successor of a category the record's category
does not point to, or with a successor none of whose sections carries what
the record rests on, takes a successor in that proposal, with the edges the
record keeper or their agent says it has: none, one or several. A record
with an edge to a record a proposal retires takes a successor without that
edge. A record whose edges only move takes no successor.

A record of an open proposal keeps each edge it was written with, and
agreeing to the proposal is refused while one names a record that no longer
stands; the proposal is revised against the successor.
"""

ADR_LINK_TEXT = """** Context
A record refers to other records in its text: a use case's step to the
business rule it follows, a decision to the decisions it rests on. Each such
citation has an edge beside it. A citation written with its record name
holds the title the cited record had when it was written. Written as plain
text, a record name wrapped across two lines is found by no search for it,
and a title holds commas. An org link ends where its brackets close.

The text could hold each citation's record name as it was written; or it
could hold a link without a record name, the record name filled in from the
record the link names wherever the text is shown.
** Decision
We will write each citation in a record's text as an org link that holds the
identifier of the record it names and the sections it means, and no title,
and recs-db will fill in the record name of that record wherever it shows
the text. A record's text links only to a record it has an edge to.
** Consequences
The text a reader is shown names each record it cites by its record name. A
search of the stored text for a record's title finds no citation of it; a
search for its identifier finds each citation of it. A link with no edge
beside it is refused, so the text and the edges cannot part.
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
- wherever it shows a record's text, in show, the review file and context, writes each link with the citation of the record it names as its description, the text as it stood at the version read;
- reads no link inside a block, as IO-20261203-tjhx gives it.

The service:
- where it moves the edge a link carries, rewrites the link's name and sections to the record and sections the edge moves to, as ADR-20261205-rpn5 gives.

Example, as the text holds it:

    A reserved book is refused, as [[EX-12 §2]] says.

Shown:

    A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says.

Shown after `EX-12: Renew a loan` is superseded by `EX-15: Renew a loan`, which refuses a reserved book at its §3, and the edge is moved:

    A reserved book is refused, as [[EX-15 §3][EX-15 §3: Renew a loan]] says.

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

TEXT_FORM_WAS = "A block is as IO-20261203-tjhx gives it, and no line inside one is read by this grammar."
TEXT_FORM_NOW = ("A block is as IO-20261203-tjhx gives it, and no line inside one is read by this grammar. "
                 "A citation in the text is a link, as IO-20261205-azj6 gives it.")

EDITS = {
    'ADR-20261203-m6dh': [
        ("We will make every change to an accepted record, its title and its wording\n"
         "included, as a new record that supersedes it, and never edit an accepted\n"
         "record.",
         "We will make every change to what an accepted record says, its title and\n"
         "its wording included, as a new record that supersedes it, and never edit\n"
         "what an accepted record says in place."),
        ("An accepted record never changes once written, and its status is the only\n"
         "thing about it that changes. Every accepted record the project has had stays\n"
         "readable, beside what replaced it, and a citation of one reads as it did when\n"
         "it was written.",
         "An accepted record's status, and where its edges point with the links its\n"
         "text holds for them, are the only things about it that change once it is\n"
         "written. Every accepted record the project has had stays readable, beside\n"
         "what replaced it."),
        ("An invalidated sentence\n"
         "or a citation the sweep repoints, held in an accepted record, is replaced by\n"
         "a successor of that record, so one record change can supersede many records.",
         "An invalidated\n"
         "sentence held in an accepted record is replaced by a successor of that\n"
         "record, so one record change can supersede many records."),
    ],
    'ADR-20261204-19gr': [
        ("contexts, and the records database kept no grouping. Every change to an\n"
         "accepted record supersedes it, and every version comes through the clock node.",
         "contexts, and the records database kept no grouping. Each citation in a\n"
         "record's text held the record name it was written with. Every change to\n"
         "what an accepted record says supersedes it, and every version comes through\n"
         "the clock node."),
        ("identifier in the records' text and fields with its new one, links each",
         "identifier in the records' text and fields with its new one, rewrites each\n"
         "citation in the records' text as a link that holds no record name, links each"),
        ("without superseding them, when it renumbers them, when it links each term",
         "without superseding them, when it renumbers them, when it rewrites their\n"
         "citations as links, when it links each term"),
        ("After it, every change to an accepted record supersedes it and\n"
         "every version comes through the clock node, as before,",
         "After it, every change to what an accepted record says supersedes\n"
         "it and every version comes through the clock node, as before,"),
        ("its text as it held the old identifiers is not kept, which we accept.",
         "its text as it held the old identifiers and record names is not kept, which\n"
         "we accept."),
    ],
    'ADR-20261203-w8q6': [
        ("all. An accepted record never changes once written, and its status is the\n"
         "only thing about it that changes. A record's edges come from its own text,\n"
         "so each is written with its record and changes only with it. A proposed\n"
         "record is revised in place, and no decision rests on it.",
         "all. An accepted record's status changes, and so does where an edge of it\n"
         "points, with the link its text holds for that edge, when the record the edge\n"
         "names is superseded; nothing else about an accepted record changes. A\n"
         "record's edges come from its own text, so each is written with its record.\n"
         "A proposed record is revised in place, and no decision rests on it."),
        ("We will keep, on each record's node, the time the record was written, and,\n"
         "for each status it takes, a status-change node linked from its record with\n"
         "the status and the time it was made, added and never changed. Edges carry no\n"
         "time.",
         "We will keep, on each record's node, the time the record was written; for\n"
         "each status it takes, a status-change node linked from its record with the\n"
         "status and the time it was made; and for each move of an edge, a node linked\n"
         "from the record that holds the edge with the record and sections the edge\n"
         "named before, the text of the link that was rewritten, and the time of the\n"
         "move; each added and never changed. Edges carry no time."),
        ("The records as they stood at any point are read from the times on records\n"
         "and status changes, and an accepted record and its statuses are read back\n"
         "exactly as they stood. No snapshot or copy of a record is kept. A record's\n"
         "status at a point is its latest status change at or before it, which every\n"
         "read of the standing records works out. A revised proposed record carries",
         "The records as they stood at any point are read from the times on records,\n"
         "status changes and moves of edges, and an accepted record, its edges and its\n"
         "statuses are read back exactly as they stood. No snapshot or copy of a\n"
         "record is kept. A record's status at a point is its latest status change at\n"
         "or before it, which every read of the standing records works out. A read of\n"
         "the standing records follows each edge as it stands; a read as of an\n"
         "earlier point undoes each move of an edge made after it, latest first. A\n"
         "revised proposed record carries"),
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
         "name, identifier and prefix are as IO-20261203-c0yv gives them, block as IO-20261203-tjhx gives it, and link as IO-20261205-azj6 gives it."),
        ("- text: the record in its category's form. A use case's",
         "- text: the record in its category's form, each citation in it a link. A use case's"),
        ("IO-20261203-e2xj gives, a business rule's parts as IO-20261203-f1t3 gives, an architectural decision's as IO-20261203-cmbh gives",
         "IO-20261205-t426 gives, a business rule's parts as IO-20261205-b6ym gives, an architectural decision's as IO-20261205-nka4 gives"),
    ],
    'IO-20261204-f3ky': [
        ("- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it.",
         "- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it, each link in it shown as IO-20261205-azj6 gives."),
    ],
    'BR-20261204-8qcq': [
        ("Rule: A successor drafted for a record that has an edge to a record the proposal supersedes or retires has that edge instead to each successor that carries what the record rests on, read against that successor, naming the successor's sections that carry it; where no successor carries it, the successor drafted has no such edge.",
         "Rule: An edge of a standing record to a record the proposal supersedes with one successor moves to that successor, naming the successor's sections that carry what the record rests on, read against that successor. A successor drafted for a record whose edge names a record the proposal retires, or supersedes with two or more successors, with a successor of a category the record's category does not point to, or with a successor none of whose sections carries what the record rests on, has that edge instead to each successor that carries it, naming the sections that carry it; where no successor carries it, the successor drafted has no such edge."),
        ("Given step 2 of the use case `EX-5: Return a book` cites step 4 of `EX-3: Renew a loan`, which refuses a reserved book\n"
         "  And Ola's proposal supersedes `EX-3: Renew a loan` with `EX-9: Renew a loan`, which refuses a reserved book at its step 5\n"
         "When the agent drafts the successor of `EX-5: Return a book`\n"
         "Then its step 2 cites step 5 of `EX-9: Renew a loan`",
         "Given step 2 of the use case `EX-5: Return a book` cites step 4 of `EX-3: Renew a loan`, which refuses a reserved book\n"
         "  And Ola's proposal supersedes `EX-3: Renew a loan` with `EX-9: Renew a loan`, which refuses a reserved book at its step 5\n"
         "When the agent finds what Ola's proposal changes\n"
         "Then the edge of step 2 of `EX-5: Return a book` moves to step 5 of `EX-9: Renew a loan`, and `EX-5: Return a book` takes no successor"),
        ("When the agent drafts the successor of `EX-5: Return a book`\n"
         "Then its step 1 uses `EX-13: Loan`",
         "When the agent finds what Ola's proposal changes\n"
         "Then the edge of step 1 of `EX-5: Return a book` moves to `EX-13: Loan`, and `EX-5: Return a book` takes no successor"),
    ],
    'UC-20261204-zh3z': [
        ("7. Leaving out each edge from a record to a record it supersedes, and each record the proposal retires, the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least, and for each record that holds an invalidated sentence.\n",
         "7. Leaving out each edge from a record to a record it supersedes, and each record the proposal retires, the agent drafts a successor for each record that holds an invalidated sentence, and for each record that has an edge to a record the proposal retires, without that edge.\n"
         "8. For each edge of a standing record to a record the proposal supersedes, the agent gives the successor and the sections of it that the edge moves to: those that carry what the record rests on.\n"),
        ("7a. The agent cannot tell which successor, or which of its sections, carries what a record rests on:\n"
         "    7a1. The agent shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors.\n"
         "    7a2. The record keeper says which successor and sections carry it, or that none does; back to 7.\n",
         "8a. Two or more records of the proposal supersede the record the edge names:\n"
         "    8a1. The agent says which of them, and which of their sections, carry what the record rests on: none, one or several.\n"
         "    8a2. The agent drafts a successor for the record, with an edge to each of them that carries it; back to 8.\n"
         "8b. The successor is of a category the record's category does not point to, or none of its sections carries what the record rests on:\n"
         "    8b1. The agent drafts a successor for the record; back to 8.\n"
         "8c. The agent cannot tell which successor, or which of its sections, carries what a record rests on:\n"
         "    8c1. The agent shows the record keeper the record's citation of the record the proposal supersedes, with each of its successors.\n"
         "    8c2. The record keeper says which successor and sections carry it, or that none does; back to 8.\n"),
        ("- 7: `BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on`",
         "- 7, 8: `BR-20261205-712e: An updated edge goes to the successor and sections that carry what its record rests on`"),
    ],
    'UI-20261204-jcbd': [
        ("Example, for a proposal of three records, one of them a successor for an invalidated sentence and one a successor whose only change is its edge:\n\n"
         "    This change proposes three records.\n\n"
         "    `EX-10: A withdrawn book names why it was withdrawn` (candidate)\n"
         "    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)\n"
         "    `EX-15: Withdraw a book`\n",
         "Example, for a proposal of three records and a retirement, one of the records a successor for an invalidated sentence and one a successor whose only change is its edge:\n\n"
         "    This change proposes three records and retires one record.\n\n"
         "    `EX-10: A withdrawn book names why it was withdrawn` (candidate)\n"
         "    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)\n"
         "    `EX-15: Withdraw a book`\n\n"
         "    Retires `EX-16: Print a receipt for every loan`:\n\n"
         "        The library emails each borrower the details of every loan.\n"),
        ("    `EX-15: Withdraw a book` changes only its edge to `EX-12: The reply that tells a librarian a book is no longer on the shelf`.\n",
         "    `EX-15: Withdraw a book` changes only its edge to `EX-16: Print a receipt for every loan`.\n"),
    ],
    'UI-20261204-2fg0': [
        ("Where the proposal changes the record only through its edge, the reply names",
         "Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names"),
        ("Example, where the proposal changes the record only through its edge:\n\n"
         "    This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it.",
         "Example, where the record needs a successor only for its edge:\n\n"
         "    This proposal retires `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it."),
    ],
}

TITLES = {
    'ADR-20261203-m6dh': 'Every change to what an accepted record says supersedes it',
    'ADR-20261204-19gr': ('Migrate the records once: renumber each record, rewrite its citations as links and bring them into '
                          'the categories each category points to in place, and write a node for each past proposal at its own versions'),
    'ADR-20261203-w8q6': ('Keep the history of the records as the time each record was written and a node for each status '
                          'change and each move of an edge'),
}

# edges a successor gains, beyond those of the record it supersedes: (from, rel, to, sections)
GAINS = {
    'ADR-20261204-19gr': [('Decision', 'CITES', 'ADR-20261205-fpbt', ['Decision'])],
    'ADR-20261203-w8q6': [('Context', 'CITES', ADR_MOVE, ['Decision'])],
    'IO-20261203-e2xj': [(None, 'CITES', IO_LINK, [])],
    'IO-20261203-f1t3': [(None, 'CITES', IO_LINK, [])],
    'IO-20261203-cmbh': [(None, 'CITES', IO_LINK, [])],
    'IO-20261204-gd6k': [(None, 'CITES', IO_LINK, [])],
    'IO-20261204-f3ky': [(None, 'CITES', IO_LINK, [])],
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


# the decision
_, ps = parse('ADR', ADR_MOVE_TEXT)
c = [edge('ADR-20261205-s1v8', sections=['Decision'], frm='Context'),
     edge('ADR-20261205-fpbt', sections=['Decision'], frm='Context'),
     edge('ADR-20261203-r04a', sections=['Decision'], frm='Context'),
     edge('ADR-20261204-15qf', sections=['Decision'], frm='Decision')]
for p in ps:
    c += uses_of(p['text'], p['key'])
record(ADR_MOVE, 'ADR', 'Move each edge that says what a record rests on to the successor of the record it names, in place',
       ADR_MOVE_TEXT, c, [])

# the link: the successor of y9zt, which keeps none of y9zt's edges (its example link cited a decision only as a sample)
_, ps = parse('ADR', ADR_LINK_TEXT)
c = []
for p in ps:
    c += uses_of(p['text'], p['key'])
record('ADR-20261205-fpbt', 'ADR', 'A record cites another record in its text by a link without its record name',
       ADR_LINK_TEXT, c, ['ADR-20261026-y9zt'])

record(IO_LINK, 'IO', "A link in a record's text is the handle or identifier of the record it cites and the sections it means, in double brackets",
       IO_LINK_TEXT,
       [edge('IO-20261203-c0yv'), edge('IO-20261203-tjhx'), edge('ADR-20261205-fpbt', sections=['Decision']),
        edge(ADR_MOVE, sections=['Decision'])]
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
    title = TITLES.get(old, r['title'])
    _, old_parts = parse(r['kind'], r['text'])
    _, new_parts = parse(r['kind'], text)
    old_by = {p['key']: p['text'] for p in old_parts}
    new_by = {p['key']: p['text'] for p in new_parts}
    # Find's extension 7a is now 8c: its edges go with it
    rekey = {'7a': '8c', '7a1': '8c1', '7a2': '8c2'} if old == 'UC-20261204-zh3z' else {}
    cites = []
    for e in d['cites']:
        cites.append(edge(retarget(e['to']), e['rel'], e['sections'] or [], rekey.get(e['from'], e['from'])))
    old_by = {rekey.get(k, k): v for k, v in old_by.items()}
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
    # a part that is gone takes its edges with it
    keys = set(new_by)
    cites = [e for e in cites if e.get('from') is None or e['from'] in keys]
    for frm, rel, to, secs in GAINS.get(old, []):
        cites.append(edge(to, rel, secs, frm))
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

assert {o['id'] for o in out} == set(NEW.values()) | {ADR_MOVE, IO_LINK, BR_LINKS}

# Find's step 8 cites the business rule as step 7 does
for o in out:
    if o['id'] == 'UC-20261205-wa17':
        o['cites'].append(edge('BR-20261205-712e', frm='8'))

# no record of the proposal names a record the proposal supersedes, but by a supersede edge
ids = {o['id'] for o in out}
for rec in out:
    for e in rec['cites']:
        assert e['to'] not in NEW, (rec['id'], e)
        assert e['to'] in ids or exists(e['to']), (rec['id'], e)
    for o in NEW:
        assert o not in rec['text'], (rec['id'], o)

with open(S + '/edge-move.json', 'w') as f:
    json.dump(out, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(out), 'records')

# the edges this proposal moves, under the decision it carries: every edge, but a supersede edge, of a standing
# record outside this proposal to a record superseded here, moved to its one successor; each section is kept,
# the successor carrying it under the same name, but where KEEP says otherwise
KEEP = {}
moves = []
for old, new in NEW.items():
    for c in rdb('cited-by', old, '--all'):
        if c['rel'] != 'SUPERSEDES' and c['status'] == 'Accepted' and c['from'] not in NEW:
            secs = c.get('sections') or []
            moves.append({'record': c['from'], 'part': c.get('part') or None, 'rel': c['rel'],
                          'from': {'to': old, 'sections': secs},
                          'to': {'to': new, 'sections': KEEP.get((c['from'], old), secs)}})
moves.sort(key=lambda m: (m['record'], m['part'] or '', m['from']['to']))
with open(S + '/moves.json', 'w') as f:
    json.dump(moves, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(moves), 'edges moved, of', len({m['record'] for m in moves}), 'records')
