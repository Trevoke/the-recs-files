#!/usr/bin/env python3
# Drafts the bracketing pass as one proposal, rebuilt from the live store,
# with the record keeper's rulings of 2026-12-06 and 2026-12-07 (rework.org,
# "A record's text cites a term in brackets").
#   python3 generator.py [--dump DIR] OUTDIR
# Reads the store with `recs-db --json read` (read commands only), or the JSON
# files in DIR when given. Writes OUTDIR/proposal.org and OUTDIR/gen.json;
# review.py writes review.md from gen.json, and verify.py checks the proposal.
import json, re, sys, os, subprocess, collections

RECS_DB = '/home/stag/src/workbench/recs-files-relatedb/recs_db'
QUERIES = {
    'status': "MATCH (a:Record)-[:STATUS_CHANGE]->(s) RETURN a.id AS id, s.status AS st, s.at AS at",
    'recs': "MATCH (a:Record) RETURN a.id AS id, a.kind AS kind, a.title AS title, a.text AS text",
    'parts': "MATCH (a:Record)-[:HAS_PART]->(p) RETURN a.id AS id, p.key AS key, p.kind AS kind, p.order AS ord, p.text AS text",
    'pedges': "MATCH (a:Record)-[:HAS_PART]->(p)-[r]->(b:Record) RETURN a.id AS id, p.key AS part, type(r) AS rel, r.sections AS s, b.id AS to",
    'redges': "MATCH (a:Record)-[r]->(b:Record) RETURN a.id AS id, type(r) AS rel, r.sections AS s, b.id AS to",
}

def load(dump):
    out = {}
    for k, q in QUERIES.items():
        if dump:
            out[k] = json.load(open(os.path.join(dump, k + '.json')))
        else:
            r = subprocess.run(['./recs-db', '--json', 'read', q], cwd=RECS_DB, capture_output=True, text=True, check=True)
            out[k] = json.loads(r.stdout)
    return out

def key(i):
    p, n = i.lstrip('?').upper().rsplit('-', 1)
    return (p, int(n)) if n.isdigit() else (p, 0, n)

# ================================================================== the rulings
RETIRED_TERM = 'UL-31'
RETIRE_REASON = 'Recs files is the name of the system the records describe, not a term.'

# Ruling 4 (unsaid-terms.md, DROP): edges whose section never says the term.
DROP_EDGES = {
    ('UC-79', '5', 'UL-35'), ('UC-85', '3', 'UL-35'), ('UC-79', '6', 'UL-17'), ('UC-81', '5', 'UL-17'),
    ('UC-82', '5', 'UL-17'), ('BR-56', None, 'UL-25'), ('UI-29', None, 'UL-27'), ('DD-35', None, 'UL-7'),
    ('IO-68', None, 'UL-10'), ('UC-81', '1', 'UL-1'), ('UC-87', '2b1', 'UL-1'),
    ('ADR-83', None, 'UL-43'),
}
# Ruling 5: an edge to the term its sentence means.
MOVE_EDGES = {
    ('ADR-80', 'Context', 'UL-20'): 'UL-43', ('ADR-80', 'Consequences', 'UL-20'): 'UL-43',
    ('UC-48', '2a', 'UL-33'): 'UL-37', ('UC-48', '2b1a', 'UL-33'): 'UL-37', ('UC-86', '5', 'UL-22'): 'UL-36',
    ('UC-86', '4a2', 'UL-22'): 'UL-36',
}
# Rewordings: (record, ruling, old, new, n). old 'TITLE' rewrites the title. A bracket in new is
# written [[UL-n][word]]; force names a term the reworded words say, whose edge the record takes.
R = lambda rec, ruling, old, new, n=1, force=None, keep=False: dict(rec=rec, ruling=ruling, old=old, new=new, n=n, force=force, keep=keep)
REWORDS = [
    # ruling 4: unsaid-terms.md, REWORD and BRACKET AS IS
    R('ADR-79', '4, 9', 'so a draft cannot know', 'so a [[UL-40][proposal]] cannot know'),
    R('ADR-79', '4', 'A refused change draws no number', 'A refused [[UL-39][change]] draws no number'),
    R('ADR-83', '4', 'and one for the direct retirement,', 'and one for the record [[UL-20][retired]] directly,'),
    R('ADR-87', '4', 'is a new record that supersedes it,', 'is a [[UL-7][successor]] of it,'),
    R('ADR-87', '4, 9', 'a record of its own kind, prefix BC', 'a record of its own [[UL-3][category]], prefix BC'),
    R('IO-46', '4', '- retired: each record the proposal retires, by its record name, in identifier order, with the reason.',
      '- retired: each [[UL-43][retirement]] of the proposal: the record it retires, by its record name, in identifier order, with the reason.'),
    R('IO-69', '4', 'built from the data description drafted as ?identifier', 'built from the data description whose [[UL-44][handle]] is ?identifier'),
    R('DD-34', '4', '/-- The handle of the record of the proposal that the edge moves to. -/', '/-- The handle of the successor that the edge moves to. -/'),
    R('DD-35', '4', '/-- Each record the proposal would retire, in the order it was written. -/', '/-- Each retirement of the proposal, in the order it was written. -/'),
    R('UI-15', '4', 'with the record name of each record that change wrote in its place', 'with the record name of each [[UL-7][successor]] that change wrote in its place'),
    R('UI-17', '4', 'says which of the two it is,', 'says whether it is [[UL-36][accepted]] or [[UL-37][abandoned]],'),
    R('BR-47', '4', 'naming the change that accepted it', 'naming the [[UL-39][change]] that accepted it'),
    # ruling 5: UI-15 says the proposal, simpler in time
    R('UI-15', '5', "Where the record keeper's change was being proposed, then say", "Where the record keeper's change makes a [[UL-40][proposal]], then say"),
    R('UI-15', '5', 'Where it was already proposed, then say', 'Where the proposal is open, then say'),
    R('UI-15', '5', 'Example, where the change was being proposed:', 'Example, where the change makes a proposal:'),
    # ruling 6: a use case's steps say "the system"
    R('UC-74', '6', 'the recs files give the agent', 'the system gives the agent'),
    R('UC-74', '6', '2. The recs files give the agent', '2. The system gives the agent'),
    R('UC-76', '6', '1. The recs files give the agent', '1. The system gives the agent'),
    R('UC-76', '6', 'var 2b. The recs files compile the Lean', 'var 2b. The system compiles the Lean'),
    R('UC-77', '4, 6', '2. The recs files mark the proposal and every record it proposes Abandoned.',
      '2. The system marks the proposal [[UL-37][Abandoned]], and every record it proposes [[UL-33][Abandoned]].', keep=True),
    R('UC-85', '6', 'the recs files mark that record Abandoned', 'the system marks that record Abandoned'),
    R('UC-86', '6', '5. The recs files accept the proposal whole', '5. The system accepts the proposal whole'),
    R('UC-86', '6', '6. The recs files give the agent', '6. The system gives the agent'),
    R('UC-86', '6', '5a1. The recs files refuse the acceptance; back to 4.', '5a1. The system refuses the acceptance; back to 4.'),
    R('UC-86', '6', '5c1. The recs files refuse the acceptance.', '5c1. The system refuses the acceptance.'),
    R('UC-87', '6', '2. The recs files make the proposal, or revise it.', '2. The system makes the proposal, or revises it.'),
    R('UC-87', '6', '2a1. The recs files refuse the proposal.', '2a1. The system refuses the proposal.'),
    # ruling 9: a record says "category", never "kind"
    R('ADR-79', '9', 'TITLE', 'Number each category of record, and proposals, from a sequence of its own that the service draws'),
    R('ADR-87', '9', 'or a record of its own kind, to which', 'or a record of its own [[UL-3][category]], to which'),
    R('IO-70', '9', 'TITLE', 'A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text'),
    R('IO-70', '9', 'goes into records of other kinds.', 'goes into records of other categories.', force='UL-3'),
    # ruling 10: a step, an extension, an interest, a variation, an example, a violation are sections
    R('IO-53', '10', 'TITLE', "A use case's text gives its fields and sections by its section headings and the keys of its lines"),
    R('IO-53', '10', 'Each part:', "Within its sections, a use case's text has a section of its own for each interest, step, extension and variation:", force='UL-26'),
    R('IO-50', '10', 'Each part:', 'Each [[UL-26][section]]:'),
    R('IO-51', '10', 'Each part:', 'Each [[UL-26][section]]:'),
    R('IO-69', '10', 'Each part:', 'Each [[UL-26][section]]:'),
    R('IO-69', '10', 'one with no invariant has no parts.', 'one with no invariant has no sections.', force='UL-26'),
    R('IO-70', '10', 'where one part of the citing record holds the edge, "from" and that part\'s key', 'where one section of the citing record holds the edge, "from" and that section\'s key', force='UL-26'),
    R('IO-70', '10', "A use case's fields and parts are read", "A use case's fields and sections are read", force='UL-26'),
    R('IO-70', '10', "a business rule's parts as", "a business rule's sections as", force='UL-26'),
    R('IO-70', '10', 'with the fields and parts it reads out of it', 'with the fields and sections it reads out of it', force='UL-26'),
    R('IO-32', '10', 'an edge or a part of the record', 'an edge or a section of the record', force='UL-26'),
    R('IO-67', '10', 'a part with its kind (Interest', 'a section with its kind (Interest', force='UL-26'),
    R('ADR-83', '10', 'in 54 parts of 24 records', 'in 54 sections of 24 records', force='UL-26'),
    R('DD-29', '10', 'from the part of its own whose key is given', 'from the section of its own whose key is given', n=4, force='UL-26'),
    # 2026-12-07: the Lean field, the grammar's rule, and the sections left
    R('DD-29', '10b', '(part : Option String)', '(fromSection : Option String)', n=4),
    R('IO-70', '10b', 'SP "from" SP part-key]', 'SP "from" SP section-key]'),
    R('IO-70', '10b', 'part-key     = 1*VCHAR', 'section-key  = 1*VCHAR'),
    R('IO-70', '10b', 'has no fields and no parts.', 'has no fields and no sections.', force='UL-26'),
    R('IO-67', '10b', "the key of the record's own part that holds the edge", "the key of the record's own section the edge goes from", force='UL-26'),
    # 2026-12-07: the JSON member says "sections" and "section"
    R('IO-67', '10c', '"parts": [', '"sections": [', n=3),
    R('IO-67', '10c', '- fields and parts:', '- fields and sections:'),
    R('IO-67', '10c', 'The rest of its text, fields and parts is left out here.', 'The rest of its text, fields and sections is left out here.'),
    R('IO-60', '10c', '"part": "3"', '"section": "3"'),
    # 2026-12-07: every other record says "the system" for the recs files
    R('ADR-8', '6b', 'keep the recs files in a repository of their own', 'keep the system in a repository of its own'),
    R('ADR-47', '6b', 'The recs files have kept this graph', 'The system has kept this graph'),
    R('ADR-47', '6b', 'adopts the recs files keeps', 'adopts the system keeps'),
    R('ADR-69', '6b', 'What the recs files do could ship', 'What the system does could ship'),
    R('ADR-69', '6b', 'ship what the recs files do as skills', 'ship what the system does as skills'),
    R('ADR-69', '6b', 'and the recs files for what the write rules enforce', 'and the system for what the write rules enforce'),
    R('ADR-72', '6b', 'shipped with the recs files,', 'shipped with the system,'),
    R('ADR-72', '6b', 'adopts the recs files runs the service.', 'adopts the system runs the service.'),
    R('ADR-8', '6b', 'TITLE', 'The system lives apart from any project that uses it'),
    R('ADR-69', '6b', 'TITLE', 'Ship the system as skills'),
    R('UL-41', '6b', 'the recs files instruct,', 'the system instructs,'),
]
# 2026-12-07: a business rule's example says "the system": (words, its wording), in every record that says them
REWORDS_ALL = [('the recs files refuse', 'the system refuses'), ('the recs files propose', 'the system proposes'), ('the recs files make', 'the system makes')]
# Ruling 8: the narrower term uses the broader; the broader has no edge back.
FORBID = {('UL-1', 'UL-3'): 'UL-3', ('UL-1', 'UL-25'): 'UL-25', ('UL-1', 'UL-27'): 'UL-27', ('UL-28', 'UL-48'): 'UL-48',
          ('UL-29', 'UL-25'): 'UL-25', ('UL-29', 'UL-27'): 'UL-27',
          # 2026-12-07: the record keeper's answer on the pairs
          ('UL-3', 'UL-25'): 'UL-25', ('UL-25', 'UL-23'): 'UL-23', ('UL-25', 'UL-48'): 'UL-48', ('UL-26', 'UL-48'): 'UL-48',
          ('UL-19', 'UL-7'): 'UL-7', ('UL-6', 'UL-17'): 'UL-17', ('UL-6', 'UL-22'): 'UL-22', ('UL-6', 'UL-36'): 'UL-36', ('UL-6', 'UL-39'): 'UL-39'}
PROVISIONAL = {}

# ================================================================== term forms
VERBS = {
    'Superseded': ['supersede', 'supersedes', 'superseding', 'superseded'],
    'Retired': ['retire', 'retires', 'retiring', 'retired'],
    'Proposed': ['propose', 'proposes', 'proposing', 'proposed'],
    'Accepted': ['accept', 'accepts', 'accepting', 'accepted'],
    'Abandoned': ['abandon', 'abandons', 'abandoning', 'abandoned'],
    'Withdrawn': ['withdraw', 'withdraws', 'withdrawing', 'withdrew', 'withdrawn'],
    'Sweep': ['swept', 'sweeping'],
    'Standing record': ['stand', 'stands', 'stood', 'standing'],
    'Invalidated sentence': ['invalidate', 'invalidates', 'invalidated', 'invalidating'],
    'Citation': ['cite', 'cites', 'cited', 'citing'],
    'Identifier': ['identify', 'identifies', 'identified', 'identifying'],
}
def plural(w):
    if w.endswith('y') and w[-2] not in 'aeiou': return w[:-1] + 'ies'
    if w.endswith(('s', 'x', 'ch', 'sh')): return w
    return w + 's'
def forms(title):
    t = title.lower(); ws = t.split(' ')
    noun = {t, ' '.join(ws[:-1] + [plural(ws[-1])])}
    if t == 'placement tests': noun |= {'placement test'}
    verb = set(VERBS.get(title, [])) - noun
    return noun, verb
def rx(words):
    alts = '|'.join(re.escape(w).replace(r'\ ', r'\s+') for w in sorted(words, key=len, reverse=True))
    return re.compile(r"(?<![A-Za-z0-9\-])(?:" + alts + r")(?:'s|')?(?![A-Za-z0-9\-])(?!\.[A-Za-z])", re.I)

# ================================================================== text zones
# 0 prose; 1 quotes; 2 never (blocks, code, brackets, headings, grammar); 3 a use case's field or a stakeholder's name
BEGIN = re.compile(r'^#\+begin_(\w+)', re.I)
INLINE = re.compile(r"\[\[[^\]]*\](?:\[[^\]]*\])?\]|(?<!\[)\[[^\[\]\n]+\](?!\])|=[^=\s][^=]*?=|~[^~]+~|`[^`]+`|\"[^\"\n]+\"|(?<![\w’])'[^'\n]+?'(?![\w])|https?://\S+")
UC_FIELDS = ('Primary actor', 'Scope', 'Level', 'Precondition', 'Trigger', 'Minimal guarantee', 'Success guarantee')
INTEREST = re.compile(r'^- i\d+\. (.+?) – ')

def zones(kind, text):
    z = [0] * len(text)
    pos = 0; inblock = None; field = None
    for line in text.split('\n'):
        a, b = pos, pos + len(line)
        never = False
        if inblock:
            never = True
            if line.strip().lower() == '#+end_' + inblock: inblock = None
        elif BEGIN.match(line):
            inblock = BEGIN.match(line).group(1).lower(); never = True
        elif line.startswith('*') or line.startswith('#+'):
            never = True
        elif kind != 'UC' and line.startswith('    '):
            never = True
        elif kind == 'DD':
            never = True
        if line.startswith('** '): field = line[3:].strip()
        for i in range(a, b): z[i] = 2 if never else (3 if (kind == 'UC' and field in UC_FIELDS) else 0)
        if not never:
            for mm in INLINE.finditer(line):
                lvl = 2 if mm.group(0)[0] in '[=~`h' else 1
                for i in range(a + mm.start(), a + mm.end()): z[i] = 2 if lvl == 2 else max(z[i], 1)
            mi = INTEREST.match(line) if kind == 'UC' else None
            if mi:
                for i in range(a + mi.start(1), a + mi.end(1)): z[i] = 3
        pos = b + 1
    return z

def holder_spans(rec, parts):
    t = rec['text']; spans = {None: (0, len(t))}
    lines = t.split('\n'); offs = []; p = 0
    for l in lines: offs.append(p); p += len(l) + 1
    if rec['kind'] == 'UC':
        for i, l in enumerate(lines):
            m = re.match(r'^ *(\d+(?:[a-z]+\d+)*[a-z]*)\. ', l) or re.match(r'^- (i\d+)\. ', l)
            mv = re.match(r"^var (\d+[a-z]*'*)\. ", l)
            if m: spans[m.group(1)] = (offs[i], offs[i] + len(l))
            elif mv: spans['var ' + mv.group(1)] = (offs[i], offs[i] + len(l))
    elif rec['kind'] == 'ADR':
        cur = None
        for i, l in enumerate(lines):
            if l.startswith('** '):
                if cur: spans[cur] = (spans[cur][0], offs[i] - 1)
                cur = l[3:].strip(); spans[cur] = (offs[i], len(t))
    else:
        for pt in parts:
            n = t.find(pt['text'])
            if n >= 0: spans[pt['key']] = (n, n + len(pt['text']))
    return spans

def holder_of(spans, a):
    best = None
    for k, (s0, s1) in spans.items():
        if k is None: continue
        if s0 <= a < s1 and (best is None or (s1 - s0) < (spans[best][1] - spans[best][0])): best = k
    return best

def edge_holder(kind, spans, a):
    """The section an edge for a word at a goes from: a use case's or a decision's section, else the whole record."""
    return holder_of(spans, a) if kind in ('ADR', 'UC') else None

UNDER = re.compile(r'(?<![\w\[])_([^_\n]+)_(?![\w\]])')
MARK = re.compile(r'\[\[((?:UL|UC|\?ul|\?uc)-\d+)\]\[([^\]]+)\]\]')
SENSE = {'UL-22': 'record', 'UL-33': 'record', 'UL-36': 'proposal', 'UL-37': 'proposal'}
TWIN = {'UL-22': 'UL-36', 'UL-36': 'UL-22', 'UL-33': 'UL-37', 'UL-37': 'UL-33'}
RECORDISH = r"record|records|record's|successor|successors|term|terms|use case|decision|rule|ui record|i/o format|data description"

def sense(t, a, b):
    after = re.match(r"\s+(?:(?:the|a|an|each|every|its|that|this)\s+)?(\w[\w/' ]{0,20})", t[b:b + 40])
    if after:
        w = after.group(1).lower()
        if w.startswith('proposal'): return 'proposal'
        if re.match(RECORDISH, w): return 'record'
    clause = re.split(r'[.;:]\s', t[max(0, a - 90):a])[-1].lower()
    ip = clause.rfind('proposal'); ir = max((m.end() for m in re.finditer(r'\b(' + RECORDISH + r')\b', clause)), default=-1)
    if ip < 0 and ir < 0:
        rest = re.split(r'[.;:]', t[b:b + 120])[0].lower()
        mp = re.search(r'\bproposal', rest); mr = re.search(r'\b(' + RECORDISH + r')\b', rest)
        if not mp and not mr: return None
        return 'proposal' if mp and (not mr or mp.start() < mr.start()) else 'record'
    return 'proposal' if ip > ir else 'record'

def stands_of_record(t, a):
    clause = re.split(r'[.;:,]\s', t[max(0, a - 70):a])[-1].lower()
    return re.search(r'\b(' + RECORDISH + r'|proposal)\b', clause) is not None

def carries(T, o, t):
    """Ruling 7: a verb is a use where it carries the term's meaning."""
    if o['kind'] != 'verb' and not (T in SENSE and o['word'].lower() in ('accept', 'accepts', 'accepting', 'abandon', 'abandons', 'abandoning')):
        return True
    if T == 'UL-10':
        if o['word'].lower() == 'standing' and re.match(r"\s+(?:\w+\s+){0,2}records?\b", t[o['b']:o['b'] + 40]): return True
        return stands_of_record(t, o['a'])
    if T in SENSE:
        if re.search(r"\b(we|which we|risk we|cost we)\s+$", t[max(0, o['a'] - 12):o['a']]): return False
        return sense(t, o['a'], o['b']) == SENSE[T]
    return True

# Readings the regular rules cannot settle: (record, section, term) -> why the use is doubtful.
DOUBT = {
    ('ADR-9', 'Context', 'UL-41'): "'an agent on another' means any harness's agent, not the one the recs files instruct",
    ('ADR-9', 'Consequences', 'UL-15'): "'in its own terms' is not the ubiquitous language's term",
    ('ADR-10', 'Decision', 'UL-46'): "the edges of the skill flow, not of the records database",
    ('ADR-10', 'Consequences', 'UL-46'): "the skill flow's edges, not of the records database",
    ('ADR-10', 'Consequences', 'UL-48'): "the citation of a skill flow's edge, not of a record",
    ('ADR-74', 'Context', 'UL-38'): "the version of the skills a teammate installed, not a version of the records",
    ('ADR-77', 'Consequences', 'UL-38'): "a library's version, not a version of the records",
    ('IO-46', None, 'UL-38'): "a version of the file's form, not a version of the records",
    ('IO-61', None, 'UL-38'): "a version of the file's form, not a version of the records",
    ('IO-66', None, 'UL-38'): "a version of the file's form, not a version of the records",
    ('ADR-75', 'Consequences', 'UL-27'): "a proposal's title; the term is a record's title",
    ('ADR-83', 'Consequences', 'UL-27'): "the titles of past proposals; the term is a record's title",
    ('BR-56', None, 'UL-27'): "a proposal's title; the term is a record's title",
    ('ADR-7', 'Consequences', 'UL-17'): "a word proposed, not a record",
    ('ADR-83', 'Decision', 'UL-33'): "names the term Abandoned (a record's) rather than using it",
    ('ADR-83', 'Decision', 'UL-41'): "names the term Agent rather than using it",
    ('ADR-83', 'Decision', 'UL-39'): "names the term Record change rather than using it",
    ('ADR-83', 'Context', 'UL-10'): "'Old identifiers stood in the text': stood is not a record standing",
}

def judge(rid, kind, T, h, o, t):
    if kind == 'BC': return 'doubt', 'a bounded context has edges to no category (BR-27)'
    if o['zone'] == 1: return 'doubt', 'inside quotes'
    if (rid, h, T) in DOUBT: return 'doubt', DOUBT[(rid, h, T)]
    if T in SENSE:
        if not carries(T, o, t) and re.search(r"\bwe\s+$", t[max(0, o['a'] - 12):o['a']]):
            return ('skip', '') if T in ('UL-36', 'UL-37') else ('doubt', "the verb does not carry the term's meaning")
        s = sense(t, o['a'], o['b'])
        if s is None:
            return ('skip', '') if T in ('UL-36', 'UL-37') else ('doubt', "the word could mean either status, a record's or a proposal's")
        if s != SENSE[T]: return 'skip', ''
    elif not carries(T, o, t):
        return 'doubt', "the verb does not carry the term's meaning"
    if T == 'UL-1' and re.match(r"\s+(database|service)\b", t[o['b']:o['b'] + 12]):
        return 'doubt', "part of the name 'records database' or 'records service'"
    return 'add', ''

def occurrences(rid, rec, terms, TF, multi):
    t = rec['text']; z = zones(rec['kind'], t)
    calls = [(m.start(), m.end()) for m in UNDER.finditer(t)] if rec['kind'] == 'UC' else []
    occ = []
    for T in terms:
        if T == rid: continue
        noun, verb = TF[T]
        for kind, ws in (('noun', noun), ('verb', verb)):
            if not ws: continue
            for m in rx(ws).finditer(t):
                a, b = m.start(), m.end()
                occ.append(dict(T=T, a=a, b=b, word=m.group(0), kind=kind, zone=max(z[a:b]),
                                call=any(u0 <= a and b <= u1 for u0, u1 in calls), nl='\n' in m.group(0),
                                stake=rec['kind'] == 'UC' and max(z[a:b]) == 3 and bool(INTEREST.match(t[t.rfind('\n', 0, a) + 1:]))))
    longs = [o for o in occ if o['T'] in multi]
    for o in occ:
        o['inside'] = next((l['T'] for l in longs if l['T'] != o['T'] and l['a'] <= o['a'] and o['b'] <= l['b'] and (l['b'] - l['a']) > (o['b'] - o['a'])), None)
    return occ

def bracket(name, word):
    return '[[%s][%s]]' % (name, word.replace('\n', ' '))

def place(rid, rec, parts, edges, terms, TF, multi, H, titles, loops):
    """The record's text with each uses and calls edge cited in the section it goes from."""
    t = rec['text']; kind = rec['kind']
    occ = occurrences(rid, rec, terms, TF, multi)
    spans = holder_spans(rec, parts)
    out = dict(placed=[], counted=[], notfound=[], added=[], doubtful=[], calls=[], stake=[])
    used = set(); ins = []
    held = [e for e in edges if e['rel'] == 'USES']
    for e in [e for e in edges if e['rel'] == 'CALLS']:
        s0, s1 = spans.get(e['part'], (0, 0))
        us = [m for m in UNDER.finditer(t) if s0 <= m.start() < s1]
        v = titles[e['to']].split(' ')[0].lower(); v = v[:-1] if v.endswith('e') else v
        pick = [m for m in us if m.group(1).split(' ')[0].lower().startswith(v)] or us
        if not pick:
            out['notfound'].append(dict(rel='CALLS', to=e['to'], part=e['part'], why='no underlined phrase in the step', forms=[])); continue
        m = pick[0]
        ins.append((m.start(), m.end(), bracket(H.get(e['to'], e['to']), m.group(1))))
        out['calls'].append(dict(to=e['to'], part=e['part'], phrase=m.group(1)))
    if kind == 'DD':
        return dd_line(rid, rec, edges, terms, TF, H, out)
    # brackets a rewording wrote: (section, term)
    marked = set()
    for m in MARK.finditer(t):
        T = m.group(1).upper().lstrip('?')
        marked.add((edge_holder(kind, spans, m.start()), T)); marked.add((None, T))
    seen = set()
    for e in sorted(held, key=lambda e: (e['part'] is None, str(e['part']))):
        T, h = e['to'], e['part']
        if (T, h) in seen: continue
        seen.add((T, h))
        if (h, T) in marked:
            out['placed'].append(dict(to=T, part=h, word='(rewording)', verb=False, nl=False)); continue
        if h is None and any(x['to'] == T and x['part'] is not None and x['word'] for x in out['placed']):
            out['placed'].append(dict(to=T, part=None, word='(its sections)', verb=False, nl=False)); continue
        s0, s1 = spans.get(h, (0, len(t))) if h is not None else (0, len(t))
        cand = [o for o in occ if o['T'] == T and s0 <= o['a'] and o['b'] <= s1]
        ok = [o for o in cand if o['zone'] == 0 and not o['call'] and not o['inside'] and carries(T, o, t)]
        free = [o for o in ok if (o['a'], o['b']) not in used]
        if not free:
            if any(o['call'] for o in cand):
                out['counted'].append(dict(to=T, part=h, how='call', word=next(o['word'] for o in cand if o['call']))); continue
            if any(o['zone'] == 3 and not o['stake'] for o in cand):
                out['counted'].append(dict(to=T, part=h, how='field', word=next(o['word'] for o in cand if o['zone'] == 3 and not o['stake']))); continue
            if any(o['stake'] for o in cand) and not any(o['zone'] == 0 for o in cand): why = "only in an interest's stakeholder, which does not count as citing it"
            elif not cand: why = 'no form of the word in the ' + ('section' if h else 'text')
            elif ok: why = 'its only word is cited for the other term of that word'
            elif any(o['inside'] for o in cand): why = 'only inside the longer term ' + next(o['inside'] for o in cand if o['inside'])
            elif any(o['zone'] == 1 for o in cand): why = 'only inside quotes'
            elif any(o['zone'] == 0 for o in cand): why = "only in a verb that does not carry the term's meaning"
            else: why = 'only inside a block, code, a citation or a heading'
            out['notfound'].append(dict(rel='USES', to=T, part=h, why=why, forms=sorted({o['word'] for o in cand})))
            continue
        o = min(free, key=lambda o: (o['nl'], o['a']))
        used.add((o['a'], o['b']))
        ins.append((o['a'], o['b'], bracket(H.get(T, T), o['word'])))
        out['placed'].append(dict(to=T, part=h, word=o['word'], verb=o['kind'] == 'verb', nl=o['nl']))
    # a word a sentence uses with no uses edge: the record takes one
    has = collections.defaultdict(set)
    for e in held: has[e['to']].add(e['part'])
    groups = collections.OrderedDict()
    for o in sorted(occ, key=lambda o: o['a']):
        if o['inside'] or o['call'] or o['zone'] == 2 or o['stake'] or (o['a'], o['b']) in used: continue
        T = o['T']
        h = None if o['zone'] == 3 and not INTEREST.match(t[t.rfind('\n', 0, o['a']) + 1:]) else edge_holder(kind, spans, o['a'])
        if None in has[T] or h in has[T] or (h, T) in marked: continue
        verdict, why = judge(rid, kind, T, h, o, t)
        if verdict == 'skip': continue
        groups.setdefault((T, h), []).append((verdict, why, o))
    def line(o):
        e = t.find('\n', o['b']); return t[t.rfind('\n', 0, o['a']) + 1: e if e >= 0 else len(t)].strip()
    for (T, h), vs in groups.items():
        adds = [o for v, w, o in vs if v == 'add' and (o['a'], o['b']) not in used]
        if adds:
            prose = [o for o in adds if o['zone'] == 0]
            o = min(prose or adds, key=lambda o: (o['nl'], o['a']))
            chain = loops(rid, T)
            if chain:
                out['doubtful'].append(dict(to=T, part=h, word=o['word'], why=chain if isinstance(chain, str) else 'would close a loop of edges, which BR-28 refuses: ' + ' → '.join(chain), line=line(o), n=len(vs)))
                continue
            how = 'field' if o['zone'] == 3 else ('verb' if o['kind'] == 'verb' else 'noun')
            if o['zone'] == 0:
                used.add((o['a'], o['b']))
                ins.append((o['a'], o['b'], bracket(H.get(T, T), o['word'])))
            out['added'].append(dict(to=T, part=h, word=o['word'], line=line(o), n=len(vs), how=how))
        else:
            v, w, o = vs[0]
            out['doubtful'].append(dict(to=T, part=h, word=o['word'], why=w, line=line(o), n=len(vs)))
    out['stake'] = []
    for o in occ:
        if not o['stake'] or o['inside']: continue
        h = edge_holder(kind, spans, o['a'])
        if None in has[o['T']] or h in has[o['T']] or any(x['to'] == o['T'] and x['part'] == h for x in out['added']): continue
        out['stake'].append(dict(to=o['T'], part=h, word=o['word'], line=line(o)))
    new = t
    for a, b, r in sorted(ins, key=lambda x: -x[0]):
        new = new[:a] + r + new[b:]
    return new, out

DOC = re.compile(r'/--(.*?)-/', re.S)
def dd_line(rid, rec, edges, terms, TF, H, out):
    """IO-69: a data description cites each term it uses in the line before its block, with the words its docstrings say."""
    t = rec['text']; lines = t.split('\n')
    docs = ' '.join(m.group(1) for m in DOC.finditer(t))
    first = lines[0] if lines[0].startswith('[[') else None
    entries = re.findall(r'\[\[[^\]]+\](?:\[[^\]]+\])?\]', first) if first else []
    imports = {e['to'] for e in edges if e['rel'] == 'IMPORTS'}
    cites_e = [x for x in entries if re.match(r'\[\[([^\]\s]+)', x).group(1) not in imports]
    imp_e = [x for x in entries if re.match(r'\[\[([^\]\s]+)', x).group(1) in imports]
    uses = []
    for T in sorted({e['to'] for e in edges if e['rel'] == 'USES'}, key=key):
        noun, verb = TF[T]
        m = rx(noun).search(docs) or (rx(verb).search(docs) if verb else None)
        if not m:
            out['notfound'].append(dict(rel='USES', to=T, part=None, why='no form of the word in the docstrings', forms=[])); continue
        uses.append(bracket(H.get(T, T), m.group(0)))
        out['placed'].append(dict(to=T, part=None, word=m.group(0), verb=False, nl=False))
    line = ', '.join(cites_e + uses + imp_e)
    body = lines[1:] if first else lines
    return '\n'.join(([line] if line else []) + body), out

# ================================================================== the new business rule (ruling 12)
NEW = '?edge-cited'
NEW_TITLE = "A proposed record's text cites in double brackets each term it uses and each use case it calls"
NEW_TEXT = '''Rule: A proposal is made, or revised, only while the text of each record it proposes cites in double brackets, outside a block, each term and each use case that record has a uses or calls edge to: in the section the edge goes from, or anywhere in its text where the edge goes from the whole record. A term counts as cited where the words of a call's double brackets in that section say it, and where a use case's field says it.

1. The one where the term used is cited
Given the term "Quote" stands
When Ola proposes the term "Expiry date", which uses "Quote", and whose text cites "Quote" in double brackets with the word quote
Then the system proposes it

2. The one where the term used is not cited
Given the term "Quote" stands
When Ola proposes the term "Expiry date", which uses "Quote", and whose text says quote with no double brackets
Then the system refuses the proposal, naming "Expiry date" and "Quote", as [[UI-25]] gives

3. The one where the step that calls a use case does not cite it
Given the use case "Renew a loan" stands
When Ola proposes the use case "Return a book", whose step 3 calls "Renew a loan" and says renews the loan with no double brackets
Then the system refuses the proposal, naming "Return a book", its step 3 and "Renew a loan", as [[UI-25]] gives

4. The one where another section cites the term
Given the term "Loan" stands
When Ola proposes the use case "Return a book", whose step 2 has a uses edge to "Loan", and whose text cites "Loan" in double brackets at its step 1 only
Then the system refuses the proposal, naming "Return a book", its step 2 and "Loan", as [[UI-25]] gives

5. The one where the citation is inside a block
Given the term "Quote" stands
When Ola proposes the UI record "The quote screen", which uses "Quote", and whose text cites "Quote" in double brackets only inside a block
Then the system refuses the proposal, naming "The quote screen" and "Quote", as [[UI-25]] gives

6. The one where a revision adds the edge
Given Ola's open proposal holds the term "Expiry date", which uses "Quote" and cites it in double brackets
When Ola revises "Expiry date" so that it also uses the term "Loan period", and its text does not cite "Loan period" in double brackets
Then the system refuses the revision, naming "Expiry date" and "Loan period", as [[UI-25]] gives

7. The one where a standing record uses a term it does not cite
Given the standing use case "Return a book" uses the term "Loan", and its text does not cite "Loan" in double brackets
When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
Then the system proposes it

8. The one where the term is said inside a call's double brackets
Given the term "Loan" and the use case "Renew a loan" stand
When Ola proposes the use case "Return a book", whose step 3 has a uses edge to "Loan" and a calls edge to "Renew a loan", cites "Renew a loan" in double brackets with the words renews the loan, and says loan nowhere else
Then the system proposes it

9. The one where a use case's field says the term
Given the term "Borrower" stands
When Ola proposes the use case "Return a book", which uses "Borrower", whose primary actor is Borrower, and whose text cites "Borrower" in no double brackets
Then the system proposes it'''
NEW_EDGES = [dict(rel='CITES', to='UI-25', s=[], part=p) for p in ('2', '3', '4', '5', '6')] + \
            [dict(rel='USES', to=u, s=[], part=None) for u in ('UL-1', 'UL-10', 'UL-15', 'UL-26', 'UL-40', 'UL-46')]

# ================================================================== preparing each record
def ws_pattern(s):
    return re.compile(r'\s+'.join(re.escape(w) for w in s.split()))

def prepare(i, rec, edges, standing):
    """The record with the rulings applied: its title and text reworded, its edges edited."""
    text = rec['text'] or ''; title = rec['title']
    applied = []; force = []
    gen = [R(i, '6b', o, n_, n=len(ws_pattern(o).findall(text))) for o, n_ in REWORDS_ALL if ws_pattern(o).search(text)]
    for r in [r for r in REWORDS if r['rec'] == i] + gen:
        if r['old'] == 'TITLE':
            applied.append(dict(r, before=title, after=r['new'])); title = r['new']; continue
        p = ws_pattern(r['old'])
        ms = list(p.finditer(text))
        assert len(ms) == r['n'], (i, r['old'], len(ms))
        for m in reversed(ms):
            ls = text.rfind('\n', 0, m.start()) + 1; le = text.find('\n', m.end()); le = len(text) if le < 0 else le
            before = text[ls:le]
            text = text[:m.start()] + r['new'] + text[m.end():]
            le2 = text.find('\n', ls + len(r['new'])); le2 = len(text) if le2 < 0 else le2
            applied.append(dict(r, before=before, after=text[ls:le2]))
        if r['force']: force.append((r['force'], r['new']))
    es = []
    dropped = []; moved = []
    for e in edges:
        k = (i, e['part'], e['to'])
        if e['rel'] == 'USES' and e['to'] == RETIRED_TERM: dropped.append(dict(e, why='ruling 6: Recs files is retired')); continue
        if e['rel'] == 'USES' and k in DROP_EDGES:
            dropped.append(dict(e, why='ruling 4: rewording ADR-83 §Decision as unsaid-terms.md gives leaves no retirement: the record retired directly is no retirement a proposal holds' if k == ('ADR-83', None, 'UL-43') else 'ruling 4: unsaid-terms.md, DROP')); continue
        if e['rel'] == 'USES' and k in MOVE_EDGES:
            moved.append(dict(e, new=MOVE_EDGES[k])); e = dict(e, to=MOVE_EDGES[k])
        if e not in es: es.append(e)
    return dict(id=i, kind=rec['kind'], title=title, text=text), es, applied, dropped, moved, force

# ================================================================== the proposal
def main():
    args = sys.argv[1:]; dump = None
    if args and args[0] == '--dump': dump = args[1]; args = args[2:]
    OUT = args[0]
    D = load(dump)
    st = {}
    for s in D['status']:
        if s['id'] not in st or s['at'] > st[s['id']][0]: st[s['id']] = (s['at'], s['st'])
    standing = {i for i, (a, s) in st.items() if s == 'Accepted'}
    recs = {r['id']: r for r in D['recs']}
    titles = {i: r['title'] for i, r in recs.items()}
    parts = collections.defaultdict(list)
    for p in D['parts']: parts[p['id']].append(p)
    edges = collections.defaultdict(list)
    for e in D['pedges']: edges[e['id']].append(dict(rel=e['rel'], to=e['to'], s=e['s'] or [], part=e['part']))
    for e in D['redges']: edges[e['id']].append(dict(rel=e['rel'], to=e['to'], s=e['s'] or [], part=None))
    terms = {i: recs[i]['title'] for i in standing if recs[i]['kind'] == 'UL' and i != RETIRED_TERM}
    TF = {i: forms(t) for i, t in terms.items()}
    multi = {i for i, t in terms.items() if ' ' in t}
    scope = sorted((i for i in standing if recs[i]['kind'] not in ('F', 'UW') and i != RETIRED_TERM), key=key)

    prep = {}
    for i in scope:
        prep[i] = prepare(i, recs[i], edges[i], standing)
    # a rewording's term: the record takes the edge from the section the words are in
    for i in scope:
        r, es, applied, dropped, moved, force = prep[i]
        spans = holder_spans(r, parts[i])
        want = []
        for m in MARK.finditer(r['text']):
            want.append((m.group(1), edge_holder(r['kind'], spans, m.start())))
        for T, new in force:
            n = r['text'].find(new.replace('[[', '').split(']]')[0] if '[[' in new else new)
            want.append((T, edge_holder(r['kind'], spans, n) if n >= 0 else None))
        for T, h in want:
            if not any(e['rel'] == 'USES' and e['to'] == T and (e['part'] == h or e['part'] is None) for e in es):
                es.append(dict(rel='USES', to=T, s=[], part=h, reword=True))

    graph = collections.defaultdict(set)
    for i in standing:
        for e in (prep[i][1] if i in prep else edges[i]):
            if e['rel'] != 'SUPERSEDES' and e['to'] in standing and e['to'] != RETIRED_TERM: graph[i].add(e['to'])
    LOOPS = {}
    def loops(frm, to):
        if (frm, to) in FORBID:
            LOOPS[(frm, to)] = 'ruling 8: the narrower term uses the broader, so %s has no edge to %s' % (frm, to)
            return LOOPS[(frm, to)]
        if (frm, to) in PROVISIONAL:
            LOOPS[(frm, to)] = PROVISIONAL[(frm, to)]; return LOOPS[(frm, to)]
        prev = {to: None}; q = [to]
        while q:
            n = q.pop(0)
            if n == frm:
                chain = []
                while n is not None: chain.append(n); n = prev[n]
                LOOPS[(frm, to)] = [frm] + list(reversed(chain)); return LOOPS[(frm, to)]
            for m in graph[n]:
                if m not in prev: prev[m] = n; q.append(m)
        graph[frm].add(to)
        return None
    # narrower terms first, so the broader term's edge back is the one refused
    order = sorted(scope, key=lambda i: (i == 'UL-1', key(i)))
    first = {}
    for i in order:
        r, es = prep[i][0], prep[i][1]
        first[i] = place(i, r, parts[i], es, terms, TF, multi, {}, titles, loops)
    P = [i for i in scope if any(e['rel'] in ('USES', 'CALLS') for e in prep[i][1]) or first[i][1]['added']
         or prep[i][2] or prep[i][3] or prep[i][4]]
    H = {i: '?' + i.lower() for i in P}
    added_pairs = {(i, a['to']) for i in P for a in first[i][1]['added']}
    def again(frm, to): return None if (frm, to) in added_pairs else LOOPS[(frm, to)]
    res = {}
    for i in P:
        r, es = prep[i][0], prep[i][1]
        res[i] = place(i, r, parts[i], es, terms, TF, multi, H, titles, again)
    CIT = re.compile(r'\[\[([A-Z]+-\d+|\?[a-z]+-\d+)((?: §[^\]\s,]+(?:, §[^\]\s,]+)*)?)\](\[[^\]]+\])?\]')
    repairs = []
    def rename(i, text):
        lines = text.split('\n'); inblock = None
        for n, l in enumerate(lines):
            if inblock:
                if l.strip().lower() == '#+end_' + inblock: inblock = None
                continue
            m = BEGIN.match(l)
            if m: inblock = m.group(1).lower(); continue
            def sub(m):
                to = m.group(1)
                if to.startswith('?'): return m.group(0)
                if i == 'UC-74' and to == 'BR-45':
                    repairs.append((i, n)); to = 'BR-58'
                return '[[%s%s]%s]' % (H.get(to, to), m.group(2), m.group(3) or '') if m.group(3) else '[[%s%s]]' % (H.get(to, to), m.group(2))
            lines[n] = CIT.sub(sub, l)
        return '\n'.join(lines)
    nb_text, nb_out = place(NEW, dict(id=NEW, kind='BR', title=NEW_TITLE, text=NEW_TEXT), [], NEW_EDGES, terms, TF, multi, H, titles, lambda a, b: None)
    nb_text = rename(NEW, nb_text)

    def esc(edges_, extra_uses):
        by = collections.defaultdict(list)
        for e in edges_:
            if e['rel'] == 'SUPERSEDES': continue
            to = H.get(e['to'], e['to'])
            by[e['rel']].append(to + (' ' + ', '.join('§' + s for s in e['s']) if e['s'] else '') + (' from ' + e['part'] if e['part'] else ''))
        for a in extra_uses:
            by['USES'].append(H.get(a['to'], a['to']) + (' from ' + a['part'] if a['part'] else ''))
        def k(c): return (key(c.split(' from ')[0].split(' ')[0]), c)
        return {r: sorted(set(v), key=k) for r, v in by.items()}

    out = ['#+TITLE: Cite in double brackets each term a record uses and each use case it calls',
           '#+SOURCE_RECORD: ' + NEW, '']
    nbe = esc(NEW_EDGES, nb_out['added'])
    out += ['* %s %s' % (NEW, NEW_TITLE), ':PROPERTIES:', ':KIND: BR']
    for rel in ['CITES', 'USES']: out.append(':%s: %s' % (rel, '; '.join(nbe[rel])))
    out += [':END:', nb_text, '']
    texts = {}
    for i in P:
        new, o = res[i]
        new = rename(i, new)
        es = [dict(e) for e in prep[i][1]]
        if i == 'UC-87':
            assert '[[?br-59]]' in new
            new = new.replace('[[?br-59]]', '[[?br-59]]; [[%s]]' % NEW, 1)
            es.append(dict(rel='CITES', to=NEW, s=[], part='2b1'))
        texts[i] = new
        e2 = esc(es, o['added'])
        out += ['* %s %s' % (H[i], prep[i][0]['title']), ':PROPERTIES:', ':KIND: ' + recs[i]['kind'], ':SUPERSEDES: ' + i]
        for rel in ['BELONGS_TO', 'CITES', 'USES', 'CALLS', 'IMPORTS']:
            if e2.get(rel): out.append(':%s: %s' % (rel, '; '.join(e2[rel])))
        out += [':END:', new, '']
    out += ['* Retire %s %s' % (RETIRED_TERM, titles[RETIRED_TERM]), RETIRE_REASON, '']
    mv = collections.defaultdict(lambda: collections.defaultdict(list))
    leftover = []
    for s in sorted(standing, key=key):
        if s in H: continue
        for e in edges[s]:
            if e['to'] == RETIRED_TERM and e['rel'] != 'SUPERSEDES': leftover.append((s, e))
            if e['rel'] == 'SUPERSEDES' or e['to'] not in H: continue
            sec = (' ' + ', '.join('§' + x for x in e['s'])) if e['s'] else ''
            mv[s][e['rel']].append('%s%s%s to %s%s' % (e['to'], sec, (' from ' + e['part']) if e['part'] else '', H[e['to']], sec))
    for s in sorted(mv, key=key):
        out += ['* Move %s %s' % (s, titles[s]), ':PROPERTIES:']
        for rel in ['BELONGS_TO', 'CITES', 'USES', 'CALLS', 'IMPORTS']:
            if mv[s][rel]: out.append(':%s: %s' % (rel, '; '.join(sorted(set(mv[s][rel])))))
        out += [':END:', '']
    open(os.path.join(OUT, 'proposal.org'), 'w').write('\n'.join(out).rstrip('\n') + '\n')
    sc = set(scope)
    gen = dict(P=P, H=H, res={i: res[i][1] for i in P}, before={i: recs[i]['text'] for i in P}, reworded={i: prep[i][0]['text'] for i in P},
               after=texts, new_titles={i: prep[i][0]['title'] for i in P if prep[i][0]['title'] != titles[i]},
               rewords={i: prep[i][2] for i in P if prep[i][2]}, dropped={i: prep[i][3] for i in P if prep[i][3]},
               moved={i: prep[i][4] for i in P if prep[i][4]},
               reword_edges={i: [e for e in prep[i][1] if e.get('reword')] for i in P if any(e.get('reword') for e in prep[i][1])},
               doubt_outside={i: first[i][1]['doubtful'] for i in scope if i not in H and first[i][1]['doubtful']},
               new=dict(text=nb_text, out=nb_out), repairs=repairs, leftover_retired=leftover,
               moves={s: {r: v for r, v in m.items()} for s, m in mv.items()},
               titles={i: titles[i] for i in set(P) | set(mv) | set(terms) | sc | {RETIRED_TERM}},
               kinds={i: recs[i]['kind'] for i in set(P) | set(mv) | sc})
    json.dump(gen, open(os.path.join(OUT, 'gen.json'), 'w'), indent=1, ensure_ascii=False)
    print('records', len(P) + 1, 'retired 1, moved records', len(mv), 'moved edges', sum(len(set(v)) for m in mv.values() for v in m.values()), 'leftover edges to the retired term', len(leftover))

if __name__ == '__main__':
    main()
