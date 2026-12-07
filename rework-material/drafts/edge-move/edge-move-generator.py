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
    # a proposal holds each edge it moves (record keeper, 2026-12-05)
    'DD-20261204-d1p2': 'DD-20261205-4a3p',
    'IO-20261204-h318': 'IO-20261205-1dbe',
    'IO-20261204-f7p1': 'IO-20261205-825k',
    'IO-20261204-fkka': 'IO-20261205-qk7r',
    'UC-20261204-14yg': 'UC-20261205-4thk',
    'UC-20261204-hq4t': 'UC-20261205-h9yd',
    # sending a proposal is the subfunction Send a proposal (record keeper, 2026-12-05)
    'UC-20261204-j5a3': 'UC-20261205-1hf3',
    'UC-20261204-jaef': 'UC-20261205-f51k',
    'UC-20261204-j3qn': 'UC-20261205-dtxd',
    'UC-20261204-j36c': 'UC-20261205-75td',
    # "edge", never "link" (record keeper, 2026-12-05)
    'UL-20261203-40yg': 'UL-20261205-6e7v',
}
ADR_MOVE = 'ADR-20261205-rpn5'
IO_LINK = 'IO-20261205-azj6'
DD_MOVE = 'DD-20261205-sm8f'
UC_SEND = 'UC-20261205-yjez'
for n in list(NEW.values()) + [ADR_MOVE, IO_LINK, DD_MOVE, UC_SEND]:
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
    (r'\bedges?\b', 'UL-20261205-6e7v'),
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
bounded context it belongs to; each citation in a record's text is a link,
and a link is one of the record's edges. The records are read as they stand far more often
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
rests on, as the proposal holds them, and rewrite the link its edge carries
in the record's text, in place, at the version that accepts the proposal. That version records where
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

A proposal holds each edge it moves, with the successor and sections the
agent found for it, so the record keeper reads each move of an edge before
it stands, and a proposal that lacks one is refused at its validation.

A record of an open proposal keeps each edge it was written with, and
agreeing to the proposal is refused while one names a record that no longer
stands; the proposal is revised against the successor.
"""

ADR_LINK_TEXT = """** Context
A record refers to other records in its text: a use case's step to the
business rule it follows, a decision to the decisions it rests on. Each such
citation is a link, and a link is one of the record's edges. A citation
written with its record name holds the title the cited record had when it
was written. Written as plain
text, a record name wrapped across two lines is found by no search for it,
and a title holds commas. An org link ends where its brackets close.

The text could hold each citation's record name as it was written; or it
could hold a link without a record name, the record name filled in from the
record the link names wherever the text is shown.
** Decision
We will write each citation in a record's text as an org link that holds the
identifier of the record it names and the sections it means, and no title,
and recs-db will fill in the record name of that record wherever it shows
the text. A link in a record's text is one of the record's edges.
** Consequences
The text a reader is shown names each record it cites by its record name. A
search of the stored text for a record's title finds no citation of it; a
search for its identifier finds each citation of it. Having a link in its
text is having the edge, so the text and the edges cannot part.
"""

IO_LINK_TEXT = """Grammar (ABNF, RFC 5234), for a link in a record's text, written in org mode. name is as IO-20261203-c0yv gives it.

    link         = "[[" name [SP section *(", " section)] "]]"
    section      = "§" 1*(VCHAR except "," and "]")

VCHAR is as IO-20261203-tjhx gives it.

Each part of a link:
- name: the record the link cites: a record of the same proposal by its handle, any other by its identifier. It has no default.
- section: each section of that record the link means. Without sections it means the whole record.

The writer:
- writes each citation in a record's text as a link, on one line; a link is one of the record's edges;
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



DD_MOVE_TEXT = """#+begin_src lean
import «DD-20261204-6wqv»
import «DD-20261204-a5np»
import «DD-20261204-bg1a»

/-- A move of an edge is an edge of a standing record that a proposal moves to a record it proposes, and the sections of that record the edge moves to. -/
structure EdgeMove where
  /-- The identifier of the standing record that holds the edge. -/
  record : Identifier
  /-- The edge as it stands, naming the record the proposal supersedes. -/
  edge : Edge
  /-- The handle of the record of the proposal that the edge moves to. -/
  successor : Handle
  /-- Each section of that record the edge moves to. Empty, the whole record. -/
  sections : List String
  /-- The edge names a record by its identifier. -/
  v1 : ∃ i : Identifier, edge.target = .inr i
  /-- The edge is no supersession. -/
  v2 : ∀ i : Identifier, edge ≠ .supersedes i
#+end_src
"""


UC_SEND_TEXT = """** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Minimal guarantee
The standing records are as they were.

** Success guarantee
The proposal is made, or revised: it holds each record, each retirement with its reason, each successor drafted and each edge it moves.

** Main success scenario
1. The agent sends the proposal, or the revision of an open proposal: each record, each retirement with its reason, each successor drafted and each move of an edge given.
2. The recs files make the proposal, or revise it.

** Extensions
2a. A record the proposal supersedes or retires no longer stands:
    2a1. The recs files refuse the proposal.
    2a2. The agent names the record and the change that took it out of standing; the use case fails.
2b. A write rule refuses the proposal:
    2b1. The agent tells the record keeper each rule that refused it and what it found; the use case fails.

** Business rules
- 2a1: `BR-20261203-8rrx: A successor replaces only a standing record`; `BR-20261203-r6hv: A proposal retires only a standing record`
- 2b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261204-425a: One status change per record per record change`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`; `BR-20261204-69jk: A proposal has a title`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`
"""

# ---------------------------------------------------------------- successors: each change to the old text

TEXT_FORM_WAS = "A block is as IO-20261203-tjhx gives it, and no line inside one is read by this grammar."
TEXT_FORM_NOW = ("A block is as IO-20261203-tjhx gives it, and no line inside one is read by this grammar. "
                 "A citation in the text is a link, as IO-20261205-azj6 gives it.")

EDITS = {
    'UL-20261203-40yg': [
        ("A link the records database holds from one thing to another:",
         "What the records database holds from one thing to another:"),
        ("An edge may name sections of the record it links to.",
         "An edge may name sections of the record it names."),
    ],
    'UC-20261204-j5a3': [
        ("The proposal is made: the record proposed, with a successor proposed for each record it changes.",
         "The proposal is made: the record proposed, with a successor proposed for each record it changes, and each edge it moves."),
        ("6. The agent proposes the record, with each successor drafted at 5.",
         "6. The agent _sends the proposal_."),
        ("6a. A record the proposal supersedes no longer stands:\n"
         "    6a1. The recs files refuse the proposal.\n"
         "    6a2. The agent names the record and the change that took it out of standing; back to 3.\n"
         "6b. A write rule refuses the proposal:\n"
         "    6b1. The agent tells the record keeper each rule that refused it and what it found; back to 4.\n",
         "6a. The proposal is refused because a record it supersedes no longer stands: back to 3.\n"
         "6b. A write rule refuses the proposal: back to 4.\n"),
        ("\n- 6a1: `BR-20261203-8rrx: A successor replaces only a standing record`\n"
         "- 6b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`; `BR-20261203-qbmq: A proposal has a title`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`\n",
         "\n"),
    ],
    'UC-20261204-jaef': [
        ("The proposal is made: the successor proposed, with a successor proposed for each record it changes.",
         "The proposal is made: the successor proposed, with a successor proposed for each record it changes, and each edge it moves."),
        ("5. The agent proposes the successor, with each successor drafted at 4.",
         "5. The agent _sends the proposal_."),
        ("5a. A record the proposal supersedes no longer stands:\n"
         "    5a1. The recs files refuse the proposal.\n"
         "    5a2. The agent names the record and the change that took it out of standing; back to 2.\n"
         "5b. A write rule refuses the proposal:\n"
         "    5b1. The agent tells the record keeper each rule that refused it and what it found; back to 3.\n",
         "5a. The proposal is refused because a record it supersedes no longer stands: back to 2.\n"
         "5b. A write rule refuses the proposal: back to 3.\n"),
        ("\n- 5a1: `BR-20261203-8rrx: A successor replaces only a standing record`\n"
         "- 5b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`; `BR-20261203-qbmq: A proposal has a title`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`\n",
         "\n"),
    ],
    'UC-20261204-j3qn': [
        ("The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes.",
         "The proposal is made: the record's retirement proposed with its reason, with a successor proposed for each record it changes, and each edge it moves."),
        ("5. The agent proposes the record's retirement with its reason, with each successor drafted at 4.",
         "5. The agent _sends the proposal_."),
        ("5a. A record the proposal supersedes or retires no longer stands:\n"
         "    5a1. The recs files refuse the proposal.\n"
         "    5a2. The agent names the record and the change that took it out of standing; back to 2.\n"
         "5b. A write rule refuses the proposal:\n"
         "    5b1. The agent tells the record keeper each rule that refused it and what it found; back to 4.\n",
         "5a. The proposal is refused because a record it supersedes or retires no longer stands: back to 2.\n"
         "5b. A write rule refuses the proposal: back to 4.\n"),
        ("\n- 5a1: `BR-20261203-8rrx: A successor replaces only a standing record`; `BR-20261203-r6hv: A proposal retires only a standing record`\n"
         "- 5b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-kn0t: Only a proposed or an accepted record changes status`; `BR-20261203-m1r8: One status change per record per record change`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`; `BR-20261203-qbmq: A proposal has a title`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`\n",
         "\n"),
    ],
    'UC-20261204-j36c': [
        ("The proposal holds the revised records, with a successor proposed for each record they change.",
         "The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move."),
        ("4. The agent revises the proposal, with each successor drafted at 3.",
         "4. The agent _sends the proposal_, revised."),
        ("4a. A record the proposal supersedes or retires no longer stands:\n"
         "    4a1. The recs files refuse the revision.\n"
         "    4a2. The agent _validates the proposal against the standing records_; back to 1.\n"
         "4b. A write rule refuses the revision:\n"
         "    4b1. The agent tells the record keeper each rule that refused it and what it found; back to 2.\n",
         "4a. The revision is refused because a record the proposal supersedes or retires no longer stands:\n"
         "    4a1. The agent _validates the proposal against the standing records_; back to 1.\n"
         "4b. A write rule refuses the revision: back to 2.\n"),
        ("- 4a1: `BR-20261203-8rrx: A successor replaces only a standing record`; `BR-20261203-r6hv: A proposal retires only a standing record`\n"
         "- 4b1: `BR-20261203-fkvg: No citation joins a missing record or section`; `BR-20261203-31qg: A proposed record belongs to one proposal`; `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`; `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to`; `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`\n",
         ""),
    ],

    'DD-20261204-d1p2': [
        ("import «DD-20261203-5ndw»\n",
         "import «DD-20261203-5ndw»\nimport «DD-20261205-sm8f»\n"),
        ("/-- A proposal is its title, the records it proposes and the records it would retire. -/",
         "/-- A proposal is its title, the records it proposes, the records it would retire and the edges it moves. -/"),
        ("  retirements : List Retirement\n",
         "  retirements : List Retirement\n"
         "  /-- Each edge of a standing record the proposal moves, in the order it was written. -/\n"
         "  moves : List EdgeMove\n"),
        ("e.target = .inl h → ∃ s ∈ records, s.handle = h\n",
         "e.target = .inl h → ∃ s ∈ records, s.handle = h\n"
         "  /-- Each move of an edge goes to one of its records, which supersedes the record the edge names. -/\n"
         "  v6 : ∀ m ∈ moves, ∃ s ∈ records, s.handle = m.successor ∧ ∃ i : Identifier, m.edge.target = .inr i ∧ Edge.supersedes i ∈ s.edges\n"
         "  /-- No edge is moved twice. -/\n"
         "  v7 : (moves.map (fun m => (m.record, m.edge))).Nodup\n"),
    ],
    'IO-20261204-h318': [
        ('     "retires": [retirement, ...],\n',
         '     "retires": [retirement, ...],\n     "moves": [move, ...],\n'),
        ('    retirement = {"id": identifier, "reason": string}\n',
         '    retirement = {"id": identifier, "reason": string}\n'
         '    move       = {"record": identifier, "edge": edge, "successor": handle, "sections": [string, ...]}\n'
         '    edge       = {"to": identifier, "rel": rel, "sections": [string, ...], "from": string}\n'),
        ("- dry_run: true has the service",
         "- moves: each edge of a standing record the proposal moves, DD-20261205-sm8f: record, the identifier of the record that holds the edge; edge, the edge as it stands, its members as a record's cites gives them; successor, the handle of the record of the proposal the edge moves to; sections, each section of that record the edge moves to, without its §, absent none, for the whole record. Absent, none.\n"
         "- dry_run: true has the service"),
        ("recs-db writes the records and retirements in the order the proposal file holds them",
         "recs-db writes the records, retirements and moves in the order the proposal file holds them"),
        ("DD-20261203-18ke, DD-20261203-hfmb or DD-20261203-newa.",
         "DD-20261203-18ke, DD-20261203-hfmb, DD-20261203-newa or DD-20261205-sm8f."),
        ('                  "supersedes": ["EX-3"]}]}\n\n'
         '?renew supersedes EX-3; its step 3a1 cites examples 1 and 3 of EX-12, the first edge\'s rel being CITES by default, and the use case as a whole uses EX-7. With no retires and no dry_run, it retires nothing and the service writes it.',
         '                  "supersedes": ["EX-3"]}],\n'
         '     "moves": [{"record": "EX-5", "edge": {"to": "EX-3", "sections": ["4"], "from": "2"},\n'
         '                "successor": "?renew", "sections": ["5"]}]}\n\n'
         '?renew supersedes EX-3; its step 3a1 cites examples 1 and 3 of EX-12, the first edge\'s rel being CITES by default, and the use case as a whole uses EX-7. The edge by which step 2 of EX-5 cites step 4 of EX-3 moves to step 5 of ?renew. With no retires and no dry_run, it retires nothing and the service writes it.'),
    ],
    'IO-20261204-f7p1': [
        ("    proposal-file = keywords 1*(record / retirement)\n",
         "    proposal-file = keywords 1*(record / retirement / move)\n"),
        ("    reason        = 1*line           ; every line up to the next h1 line or the end of the file\n",
         "    reason        = 1*line           ; every line up to the next h1 line or the end of the file\n"
         "    move          = h1 \"Move\" SP identifier SP title LF \":PROPERTIES:\" LF 1*(\":\" edge-name \":\" SP moved *(\"; \" moved) LF) \":END:\" LF\n"
         "    moved         = citation SP \"to\" SP name [SP section *(\", \" section)]\n"),
        ("- retirement: each accepted record the proposal would retire: its identifier, its title, and the reason, on one line or more. Neither has a default.\n",
         "- retirement: each accepted record the proposal would retire: its identifier, its title, and the reason, on one line or more. Neither has a default.\n"
         "- move: each standing record whose edges the proposal moves: its identifier and title, then, under the name of each edge's kind, BELONGS_TO, CITES, USES, CALLS or IMPORTS, each edge as it stands, a citation naming the record the proposal supersedes, then \"to\" and the record of the file and the sections it moves to. edge-name, citation, section and name are as IO-20261205-5j1p gives them. None has a default.\n"),
        ("- writes the retired record's title as the records database holds it, for the person who reads the file;\n",
         "- writes the retired record's title, and the title of a record whose edges move, as the records database holds it, for the person who reads the file;\n"),
        ("- sends the title, each record, and each retirement's identifier and reason, in the order the file holds them;\n",
         "- sends the title, each record, each retirement's identifier and reason, and each move of an edge, in the order the file holds them;\n"),
        ("a retirement with no reason, or a retirement whose title is not the one the records database holds for its identifier; pointing at the line;",
         "a retirement with no reason, a retirement or a move whose title is not the one the records database holds for its identifier, a move under an edge name other than BELONGS_TO, CITES, USES, CALLS or IMPORTS, or a move to a name that heads no record of the file; pointing at the line;"),
        ("The file carries a proposal keyword, so it was sent once already, as TRF-9; recs-db refuses to send it again, pointing at line 2. A change to TRF-9 goes in a revision file.",
         "The file carries a proposal keyword, so it was sent once already, as TRF-9; recs-db refuses to send it again, pointing at line 2. A change to TRF-9 goes in a revision file.\n\n"
         "Example, a successor and an edge it moves:\n\n"
         "    #+TITLE: Renew loans for a fixed period\n\n"
         "    * ?renew Renew a loan\n"
         "    :PROPERTIES:\n"
         "    :KIND: UC\n"
         "    :SUPERSEDES: EX-3\n"
         "    :END:\n\n"
         "    * Move EX-5 Return a book\n"
         "    :PROPERTIES:\n"
         "    :CITES: EX-3 §4 from 2 to ?renew §5\n"
         "    :END:\n\n"
         "The proposal supersedes EX-3 with the use case drafted as ?renew, and the edge by which step 2 of EX-5 cites step 4 of EX-3 moves to step 5 of ?renew. The text of ?renew is left out here."),
    ],
    'IO-20261204-fkka': [
        ("    revision-file = keywords 1*(record / retirement / removal)\n",
         "    revision-file = keywords 1*(record / retirement / move / removal)\n"),
        ("retirement as IO-20261203-cv30 gives it.",
         "retirement as IO-20261203-cv30 gives it, move as IO-20261205-825k gives it."),
        ("- removal: removes that record from the proposal, or, where the proposal retires that record, that retirement.\n",
         "- move: replaces every move the proposal holds of that record's edges, or, where it holds none, is added; it names the record it moves to by its identifier, or, where the file adds that record, by its handle.\n"
         "- removal: removes that record from the proposal, or, where the proposal retires that record, that retirement, or, where it moves edges of that record, those moves.\n"),
        ("- reads keyword names in any case, and the words Retire and Remove as written;\n"
         "- sends revises, the title where there is one, and each record, retirement and removal, in the order the file holds them;\n",
         "- reads keyword names in any case, and the words Retire, Move and Remove as written;\n"
         "- sends revises, the title where there is one, and each record, retirement, move and removal, in the order the file holds them;\n"),
        ("TRF-7 takes the new title, and its retirement of EX-4 the new reason, over two lines; its records stay as they were.",
         "TRF-7 takes the new title, and its retirement of EX-4 the new reason, over two lines; its records stay as they were.\n\n"
         "Example, a move to other sections:\n\n"
         "    #+REVISES: TRF-9\n\n"
         "    * Move EX-5 Return a book\n"
         "    :PROPERTIES:\n"
         "    :CITES: EX-3 §4 from 2 to EX-13 §6\n"
         "    :END:\n\n"
         "TRF-9 now moves the edge by which step 2 of EX-5 cites step 4 of EX-3 to step 6 of EX-13, the record it proposes; its other moves of edges of EX-5, if any, are gone."),
    ],
    'UC-20261204-14yg': [
        ("2. The agent _finds what the proposal changes_, validating that the proposal holds each successor drafted.",
         "2. The agent _finds what the proposal changes_, validating that the proposal holds each successor drafted and each move of an edge given."),
        ("    2a1. The agent names the record it would succeed, and each sentence the proposal invalidates in that record; the use case fails.\n",
         "    2a1. The agent names the record it would succeed, and each sentence the proposal invalidates in that record; the use case fails.\n"
         "2b. A move of an edge given at 2 is not in the proposal:\n"
         "    2b1. The agent names the record that holds the edge, the edge, and the record the proposal supersedes; the use case fails.\n"),
    ],
    'UC-20261204-hq4t': [
        ("The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded and every record it retires is retired, in one record change.",
         "The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded, each edge it moves is moved, and every record it retires is retired, in one record change."),
    ],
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
         "- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it, each link in it shown as IO-20261205-azj6 gives.\n"
         "- moved: each standing record whose edges the proposal moves, by its record name, in identifier order, with each edge as it stands and the record and sections it moves to, by their identifiers."),
        ("    review-file  = keywords *entry *retired\n",
         "    review-file  = keywords *entry *retired *moved\n"),
        ("    retired      = h1 \"Retire\" SP identifier SP title LF reason\n",
         "    retired      = h1 \"Retire\" SP identifier SP title LF reason\n"
         "    moved        = h1 \"Move\" SP identifier SP title LF 1*(\"- \" edge-name SP citation SP \"to\" SP identifier [SP section *(\", \" section)] LF)\n"),
        ("A proposal that proposes no record has no entry, and one that retires none has no retired.",
         "A proposal that proposes no record has no entry, one that retires none has no retired, and one that moves no edge has no moved. edge-name, citation and section are as IO-20261205-5j1p gives them."),
        ("TRF-8 was accepted; it proposed no record and retired EX-9.",
         "TRF-8 was accepted; it proposed no record and retired EX-9.\n\n"
         "Example, an open proposal that moves an edge:\n\n"
         "    #+TITLE: TRF-9: Renew loans for a fixed period\n"
         "    #+STATUS: open\n\n"
         "    * EX-13 Renew a loan\n"
         "    ** Primary actor\n"
         "    Borrower\n\n"
         "    * Move EX-5 Return a book\n"
         "    - CITES EX-3 §4 from 2 to EX-13 §5\n\n"
         "TRF-9 proposes EX-13, and moves the edge by which step 2 of EX-5 cites step 4 of EX-3 to step 5 of EX-13. The rest of the text of EX-13 is left out here."),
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
         "    Moved edges\n\n"
         "    `EX-17: Shelve a returned book` cites `EX-12: The reply that tells a librarian a book is no longer on the shelf`, which moves to `EX-11: The reply that tells a librarian a book was withdrawn`.\n\n"
         "    `EX-15: Withdraw a book` changes only its edge to `EX-16: Print a receipt for every loan`.\n"),
        ("- then gives each successor whose only change is its edge, by its record name.",
         "- then, under 'Moved edges', gives each edge the proposal moves, one to a line: the record name of the record that holds it, the edge's kind, the citation of the record it names, and the citation of the record and sections it moves to. Say '[record name of the record that holds it] [cites, uses, calls, imports or belongs to] [citation of the record it names], which moves to [citation of the record and sections it moves to].' Where the proposal moves no edge, it gives neither;\n"
         "- then gives each successor whose only change is its edge, by its record name."),
        ("Example, for a proposal of three records and a retirement, one of the records a successor for an invalidated sentence and one a successor whose only change is its edge:",
         "Example, for a proposal of three records and a retirement, one of the records a successor for an invalidated sentence and one a successor whose only change is its edge, that moves one edge:"),
    ],
    'UI-20261204-2fg0': [
        ("Where the proposal changes the record only through its edge, the reply names",
         "Where the record needs a successor only for its edge, to a record the proposal retires or to a record the proposal supersedes that the edge cannot move to, the reply names"),
        ("Example, where the proposal changes the record only through its edge:\n\n"
         "    This proposal supersedes `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it.",
         "Example, where the record needs a successor only for its edge:\n\n"
         "    This proposal retires `EX-7: Pay a fine`, and holds no successor for `EX-6: Renew a loan`, which calls it."),
        ("Each citation in it is written as",
         "Where the proposal holds no move for an edge of a standing record to a record it supersedes, the reply names the record it supersedes and the record that holds the edge, each by its record name, and the edge by its kind. Say 'This proposal supersedes [record name of the record it supersedes], and holds no move of the edge by which [record name of the record that holds it] [cites, uses, calls, imports or belongs to] it.', then 'Revise the proposal to add the move.'\n\n"
         "Each citation in it is written as"),
        ("    Revise the proposal to add a successor that updates the edge.\n",
         "    Revise the proposal to add a successor that updates the edge.\n\n"
         "Example, where the proposal holds no move for an edge:\n\n"
         "    This proposal supersedes `EX-3: Renew a loan`, and holds no move of the edge by which `EX-5: Return a book` cites it.\n"
         "    Revise the proposal to add the move.\n"),
    ],
}

TITLES = {
    'DD-20261204-d1p2': 'A proposal is its title, the records it proposes, the records it would retire and the edges it moves',
    'IO-20261204-h318': 'A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves',
    'IO-20261204-f7p1': ("A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with "
                         "its reason, and each edge it moves"),
    'IO-20261204-fkka': ('A revision file names its proposal and holds only the records, retirements and moves of edges it '
                         'replaces, adds or removes'),
    'IO-20261204-f3ky': ("A review file holds the proposal's name and status, each record's text, each retirement's reason "
                         "and each edge it moves"),
    'UI-20261204-2fg0': 'The reply that tells the record keeper a proposal lacks a successor or the move of an edge',
    'ADR-20261203-m6dh': 'Every change to what an accepted record says supersedes it',
    'ADR-20261204-19gr': ('Migrate the records once: renumber each record, rewrite its citations as links and bring them into '
                          'the categories each category points to in place, and write a node for each past proposal at its own versions'),
    'ADR-20261203-w8q6': ('Keep the history of the records as the time each record was written and a node for each status '
                          'change and each move of an edge'),
}

# edges a successor gains, beyond those of the record it supersedes: (from, rel, to, sections)
GAINS = {
    'UC-20261204-j5a3': [('6', 'CALLS', UC_SEND, [])],
    'UC-20261204-jaef': [('5', 'CALLS', UC_SEND, [])],
    'UC-20261204-j3qn': [('5', 'CALLS', UC_SEND, [])],
    'UC-20261204-j36c': [('4', 'CALLS', UC_SEND, [])],
    'DD-20261204-d1p2': [(None, 'IMPORTS', DD_MOVE, [])],
    'IO-20261204-h318': [(None, 'CITES', DD_MOVE, [])],
    'IO-20261204-f7p1': [(None, 'CITES', 'IO-20261205-5j1p', [])],
    'UC-20261204-14yg': [('2b1', 'CITES', 'UI-20261205-6ae8', [])],
    'ADR-20261204-19gr': [('Decision', 'CITES', 'ADR-20261205-fpbt', ['Decision'])],
    'ADR-20261203-w8q6': [('Context', 'CITES', ADR_MOVE, ['Decision'])],
    'IO-20261203-e2xj': [(None, 'CITES', IO_LINK, [])],
    'IO-20261203-f1t3': [(None, 'CITES', IO_LINK, [])],
    'IO-20261203-cmbh': [(None, 'CITES', IO_LINK, [])],
    'IO-20261204-gd6k': [(None, 'CITES', IO_LINK, [])],
    'IO-20261204-f3ky': [(None, 'CITES', IO_LINK, [])],
}
GAINS['IO-20261204-fkka'] = [(None, 'CITES', 'IO-20261205-825k', [])]

out = []
SENDERS = {'UC-20261204-j5a3': '6', 'UC-20261204-jaef': '5', 'UC-20261204-j3qn': '5', 'UC-20261204-j36c': '4'}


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

record(DD_MOVE, 'DD', 'A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to',
       DD_MOVE_TEXT,
       [edge('DD-20261204-6wqv', 'IMPORTS'), edge('DD-20261204-a5np', 'IMPORTS'), edge('DD-20261204-bg1a', 'IMPORTS'),
        edge(ADR_MOVE, sections=['Decision'])] + uses_of(DD_MOVE_TEXT), [])

_, ps = parse('UC', UC_SEND_TEXT)
c = [edge('IO-20261205-825k', frm='1'), edge('IO-20261205-qk7r', frm='1'), edge('IO-20261205-1dbe', frm='1'),
     edge('BR-20261203-8rrx', frm='2a1'), edge('BR-20261203-r6hv', frm='2a1'), edge('UI-20261203-4prr', frm='2a2'),
     edge('UI-20261203-0r5b', frm='2b1')] + \
    [edge(b, frm='2b1') for b in ('BR-20261203-fkvg', 'BR-20261203-kn0t', 'BR-20261204-425a', 'BR-20261203-31qg',
                                  'BR-20261203-5x6q', 'BR-20261204-69jk', 'BR-20261203-5ybq', 'BR-20261203-6c5x')]
c.append(edge('UL-20261128-h0vf', 'USES'))
for pp in ps:
    if pp['kind'] in ('Step', 'Extension'):
        c += uses_of(pp['text'], pp['key'])
record(UC_SEND, 'UC', 'Send a proposal', UC_SEND_TEXT, c, [])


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
    rekey = {'7a': '8c', '7a1': '8c1', '7a2': '8c2'} if old == 'UC-20261204-zh3z' else \
        {'4a2': '4a1x'} if old == 'UC-20261204-j36c' else {}
    cites = []
    for e in d['cites']:
        if old in SENDERS and e['rel'] == 'CITES' and e['from'] == SENDERS[old]:
            continue
        if old == 'UC-20261204-j36c' and e['from'] in ('4a1',):
            continue
        cites.append(edge(retarget(e['to']), e['rel'], e['sections'] or [], rekey.get(e['from'], e['from'])))
    cites = [dict(c, **{'from': '4a1'}) if c.get('from') == '4a1x' else c for c in cites]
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
        if old in ('UC-20261204-hq4t',) + tuple(SENDERS):
            assert {k: v for k, v in fields.items() if k != 'success_guarantee'} == \
                {k: v for k, v in want.items() if k != 'success_guarantee'}, old
        else:
            assert fields == want, old
    record(new, r['kind'], title, text, uniq, [old])

assert {o['id'] for o in out} == set(NEW.values()) | {ADR_MOVE, IO_LINK, DD_MOVE, UC_SEND}

# Find's step 8 cites the business rule as step 7 does
for o in out:
    if o['id'] == 'UC-20261205-wa17':
        o['cites'].append(edge('BR-20261205-712e', frm='8'))


# "edge", never "link", in every record of the proposal (record keeper, 2026-12-05)
TITLES_POST = {
    'ADR-20261205-fpbt': 'A record\'s text cites each of its edges without the record name of the record it names',
    IO_LINK: 'An edge is written in a record\'s text as the handle or identifier of the record it names and the sections it means, in double brackets',
    'ADR-20261205-w0s5': ('Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and '
                          'bring them into the categories each category points to in place, and write a node for each past '
                          'proposal at its own versions'),
}
ADR_EDGE_TEXT = """** Context
A record refers to other records in its text: a use case's step to the
business rule it follows, a decision to the decisions it rests on. Each such
citation is one of the record's edges, written where the text cites it. A
citation written with its record name holds the title the cited record had
when it was written. Written as plain text, a record name wrapped across two
lines is found by no search for it, and a title holds commas. In org mode,
text in double brackets ends where its brackets close.

The text could hold each citation's record name as it was written; or it
could hold each edge without a record name, the record name filled in from
the record the edge names wherever the text is shown.
** Decision
We will write each edge in a record's text, where the text cites it, in
double brackets, with the identifier of the record it names and the sections
it means, and no title, and recs-db will fill in the record name of that
record wherever it shows the text. What a record's text cites in double
brackets is one of the record's edges.
** Consequences
The text a reader is shown names each record it cites by its record name. A
search of the stored text for a record's title finds no citation of it; a
search for its identifier finds each citation of it. An edge the text cites
is an edge the record has, so the text and the edges cannot part.
"""
IO_EDGE_TEXT = """Grammar (ABNF, RFC 5234), for an edge written in a record's text, in org mode. name is as IO-20261203-c0yv gives it.

    cited        = "[[" name [SP section *(", " section)] "]]"
    section      = "§" 1*(VCHAR except "," and "]")

VCHAR is as IO-20261203-tjhx gives it.

Each part of an edge written in a record's text:
- name: the record the edge names: a record of the same proposal by its handle, any other by its identifier. It has no default.
- section: each section of that record the edge means. Without sections it means the whole record.

The writer:
- writes each edge where the record's text cites it, as cited gives, on one line; what the text cites so is one of the record's edges;
- writes no record name, title or description in it.

recs-db:
- sends the text as it holds each edge; the service replaces a handle in it with the identifier it draws for that handle;
- wherever it shows a record's text, in show, the review file and context, writes each edge where the text cites it with the citation of the record it names as its description, the text as it stood at the version read;
- reads no edge inside a block, as IO-20261203-tjhx gives it.

The service:
- where it moves an edge, rewrites its name and sections, wherever the text cites it, to the record and sections the edge moves to, as ADR-20261205-rpn5 gives.

Example, as the text holds it:

    A reserved book is refused, as [[EX-12 §2]] says.

Shown:

    A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says.

Shown after `EX-12: Renew a loan` is superseded by `EX-15: Renew a loan`, which refuses a reserved book at its §3, and the edge is moved:

    A reserved book is refused, as [[EX-15 §3][EX-15 §3: Renew a loan]] says.

Example, in a proposal file, an edge to a record of the same file:

    A loan lasts as long as [[?loan-period]] says.
"""
POST = {
    ADR_MOVE: [
        ("each citation in a record's text is a link,\nand a link is one of the record's edges.",
         "each citation in a record's text is\none of its edges, written where the text cites it."),
        ("and rewrite the link its edge carries\nin the record's text,",
         "and rewrite the record's text where\nit cites that edge,"),
        ("and the text of each link it rewrites.", "and the text it rewrites, as it stood."),
    ],
    'ADR-20261205-s1v8': [
        ("where its edges point with the links its\ntext holds for them,", "where its edges point, wherever its\ntext cites them too,"),
    ],
    'ADR-20261205-w0s5': [
        ("No term was linked to its bounded context:", "No term had an edge to its bounded context:"),
        ("citation in the records' text as a link that holds no record name, links each\nstanding term in place to the bounded context",
         "citation in the records' text as an edge in double brackets that holds no\nrecord name, gives each standing term in place an edge to the bounded context"),
        ("under, links the six terms written since,", "under, gives the six terms written since their edges,"),
        ("citations as links, when it links each term\nto its bounded context,", "citations as edges in double brackets, when it gives each term\nan edge to its bounded context,"),
    ],
    'ADR-20261205-70qm': [
        ("points, with the link its text holds for that edge,", "points, with its text where it cites that edge,"),
        ("a status-change node linked from its record with the", "a status-change node joined to its record with the"),
        ("a node linked\nfrom the record that holds the edge", "a node joined\nto the record that holds the edge"),
        ("the text of the link that was rewritten,", "the text that was rewritten where the record cites the edge,"),
    ],
    'IO-20261205-t426': [
        ("A citation in the text is a link, as IO-20261205-azj6 gives it.", "A citation in the text is one of the record's edges, written as IO-20261205-azj6 gives it."),
        ("each citation it shows is a link, and a CITES edge written in the record's edges.", "each citation it shows is a CITES edge, written as IO-20261205-azj6 gives it and in the record's edges."),
    ],
    'IO-20261205-b6ym': [("A citation in the text is a link, as IO-20261205-azj6 gives it.", "A citation in the text is one of the record's edges, written as IO-20261205-azj6 gives it.")],
    'IO-20261205-nka4': [("A citation in the text is a link, as IO-20261205-azj6 gives it.", "A citation in the text is one of the record's edges, written as IO-20261205-azj6 gives it.")],
    'IO-20261205-5j1p': [
        ("and link as IO-20261205-azj6 gives it.", "and cited as IO-20261205-azj6 gives it."),
        ("each citation in it a link.", "each citation in it one of its edges, written as IO-20261205-azj6 gives it."),
    ],
    'IO-20261205-3y5e': [("each link in it shown as IO-20261205-azj6 gives.", "each edge it cites shown as IO-20261205-azj6 gives.")],
    'UI-20261205-6ae8': [("the record whose edge links to it", "the record whose edge names it")] * 2,
    'UC-20261205-h9yd': [("what the records now say of the record it links to.", "what the records now say of the record it names.")],
}
for o in out:
    if o['id'] in TITLES_POST:
        o['title'] = TITLES_POST[o['id']]
    if o['id'] == 'ADR-20261205-fpbt':
        o['text'] = ADR_EDGE_TEXT
    if o['id'] == IO_LINK:
        o['text'] = IO_EDGE_TEXT
    for was, now in POST.get(o['id'], []):
        assert was in o['text'], (o['id'], was)
        o['text'] = o['text'].replace(was, now, 1)
    o['fields'], o['parts'] = parse(o['kind'], o['text'])
    assert not re.search(r'(?i)\blink', o['title'] + o['text']), (o['id'], [l for l in o['text'].split('\n') if 'link' in l.lower()])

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
            moves.append({'record': c['from'], 'section': c.get('section') or None, 'rel': c['rel'],
                          'from': {'to': old, 'sections': secs},
                          'to': {'to': new, 'sections': KEEP.get((c['from'], old), secs)}})
moves.sort(key=lambda m: (m['record'], m['section'] or '', m['from']['to']))
with open(S + '/moves.json', 'w') as f:
    json.dump(moves, f, indent=1, ensure_ascii=False)
    f.write('\n')
print(len(moves), 'edges moved, of', len({m['record'] for m in moves}), 'records')
