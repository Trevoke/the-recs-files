#!/usr/bin/env python3
# Drafts the bracketing pass as one proposal, rebuilt from the live store.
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

# ------------------------------------------------------------------ term forms
STATUS = {'UL-8', 'UL-17', 'UL-19', 'UL-20', 'UL-22', 'UL-33', 'UL-36', 'UL-37'}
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

# ------------------------------------------------------------------ text zones
BEGIN = re.compile(r'^#\+begin_(\w+)', re.I)
INLINE = re.compile(r"\[\[[^\]]*\](?:\[[^\]]*\])?\]|(?<!\[)\[[^\[\]\n]+\](?!\])|=[^=\s][^=]*?=|~[^~]+~|`[^`]+`|\"[^\"\n]+\"|(?<![\w’])'[^'\n]+?'(?![\w])|https?://\S+")
UC_FIELDS = ('Primary actor', 'Scope', 'Level')
INTEREST = re.compile(r'^- i\d+\. (.+?) – ')

def zones(kind, text):
    """Per character: 0 prose; 1 quotes, a use case's actor, scope or level, a stakeholder's name; 2 never."""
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
        for i in range(a, b): z[i] = 2 if never else (1 if (kind == 'UC' and field in UC_FIELDS) else 0)
        if not never:
            for mm in INLINE.finditer(line):
                lvl = 2 if mm.group(0)[0] in '[=~`h' else 1
                for i in range(a + mm.start(), a + mm.end()): z[i] = max(z[i], lvl)
            mi = INTEREST.match(line) if kind == 'UC' else None
            if mi:
                for i in range(a + mi.start(1), a + mi.end(1)): z[i] = max(z[i], 1)
        pos = b + 1
    return z

def holder_spans(rec, parts):
    """Each part key's (start, end) in the record's text; None is the whole text."""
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

UNDER = re.compile(r'(?<![\w\[])_([^_\n]+)_(?![\w\]])')
SENSE = {'UL-22': 'record', 'UL-33': 'record', 'UL-36': 'proposal', 'UL-37': 'proposal'}
TWIN = {'UL-22': 'UL-36', 'UL-36': 'UL-22', 'UL-33': 'UL-37', 'UL-37': 'UL-33'}
RECORDISH = r"record|records|record's|successor|successors|term|terms|use case|decision|rule|ui record|i/o format|data description"

def sense(t, a, b):
    """Which of a homonym's two terms a word means: 'record', 'proposal' or None."""
    after = re.match(r"\s+(\w[\w/' ]{0,20})", t[b:b + 25])
    if after:
        w = after.group(1).lower()
        if w.startswith('proposal'): return 'proposal'
        if re.match(RECORDISH, w): return 'record'
    clause = re.split(r'[.;:]\s', t[max(0, a - 90):a])[-1].lower()
    ip = clause.rfind('proposal'); ir = max((m.end() for m in re.finditer(r'\b(' + RECORDISH + r')\b', clause)), default=-1)
    if ip < 0 and ir < 0: return None
    return 'proposal' if ip > ir else 'record'

def stands_of_record(t, a):
    clause = re.split(r'[.;:,]\s', t[max(0, a - 70):a])[-1].lower()
    return re.search(r'\b(' + RECORDISH + r'|proposal)\b', clause) is not None

def status_use(t, a, b, word):
    """A status word used as the status: before a noun, after a copula, or written as the status's name."""
    if word[0].isupper() and a > 0 and t[a - 2:a] not in ('. ', '\n') and not t[:a].endswith(('1. ', '2. ', '3. ', '4. ', '5. ', '6. ', '7. ')):
        return True
    w = word.lower().rstrip("'s")
    if not w.endswith(('ed', 'wn')): return False
    if re.match(r"\s+(" + RECORDISH + r"|proposal|proposals|one|ones)\b", t[b:b + 25], re.I): return True
    if re.search(r"\b(is|are|was|were|be|been|being|stays|stay|not|now|since|once|first|its)\s+$", t[max(0, a - 25):a], re.I): return True
    return False

# Reading of each candidate the regular rules cannot settle: (record, part, term) -> reason it is doubtful.
DOUBT = {
    ('ADR-9', 'Context', 'UL-41'): "'an agent on another' means any harness's agent, not the one the recs files instruct",
    ('ADR-9', 'Consequences', 'UL-15'): "'in its own terms' is not the ubiquitous language's term",
    ('ADR-10', 'Decision', 'UL-46'): "the edges of the skill flow, not of the records database",
    ('ADR-10', 'Consequences', 'UL-46'): "the skill flow's edges, not of the records database",
    ('ADR-74', 'Context', 'UL-38'): "the version of the skills a teammate installed, not a version of the records",
    ('ADR-77', 'Consequences', 'UL-38'): "a library's version, not a version of the records",
    ('IO-46', None, 'UL-38'): "a version of the file's form, not a version of the records",
    ('IO-61', None, 'UL-38'): "a version of the file's form, not a version of the records",
    ('IO-66', None, 'UL-38'): "a version of the file's form, not a version of the records",
    ('IO-53', None, 'UL-26'): "a section of the text under a heading, not a part a citation refers to",
    ('ADR-75', 'Consequences', 'UL-27'): "a proposal's title; the term is a record's title",
    ('ADR-83', 'Consequences', 'UL-27'): "the titles of past proposals; the term is a record's title",
    ('BR-56', None, 'UL-27'): "a proposal's title; the term is a record's title",
    ('BR-56', '1', 'UL-27'): "a proposal's title; the term is a record's title",
    ('BR-56', '2', 'UL-27'): "a proposal's title; the term is a record's title",
    ('ADR-10', 'Consequences', 'UL-48'): "the citation of a skill flow's edge, not of a record",
    ('ADR-7', 'Consequences', 'UL-17'): "a word proposed, not a record",
    ('ADR-83', 'Decision', 'UL-33'): "names the term Abandoned (a record's) rather than using it",
    ('ADR-83', 'Decision', 'UL-41'): "names the term Agent rather than using it",
    ('ADR-83', 'Decision', 'UL-31'): "names the term Recs files rather than using it",
    ('ADR-83', 'Decision', 'UL-39'): "names the term Record change rather than using it",
}

def judge(rid, kind, T, h, o, t):
    """add, doubt (with why), or skip (the word is its twin term's)."""
    if kind == 'BC': return 'doubt', 'a bounded context has edges to no category (BR-27)'
    if o['zone'] == 1: return 'doubt', 'inside quotes, or in a use case\'s actor, scope or level, or a stakeholder\'s name'
    if (rid, h, T) in DOUBT: return 'doubt', DOUBT[(rid, h, T)]
    if T in SENSE:
        if T in ('UL-36', 'UL-37') and (o['kind'] == 'verb' and not o['word'].lower().endswith('ed') or sense(t, o['a'], o['b']) is None):
            return 'skip', ''
        if o['kind'] == 'verb' and not o['word'].lower().endswith('ed'): return 'doubt', 'the verb, not the status'
        s = sense(t, o['a'], o['b'])
        if s is None: return 'doubt', 'the word could mean either status, a record\'s or a proposal\'s'
        if s != SENSE[T]: return 'skip', ''
    if T in STATUS and not status_use(t, o['a'], o['b'], o['word']):
        return 'doubt', 'the verb, not the status'
    if o['kind'] == 'verb': return 'doubt', 'a verb form of the term'
    if T == 'UL-1' and re.match(r"\s+(database|service)\b", t[o['b']:o['b'] + 12]):
        return 'doubt', "part of the name 'records database' or 'records service'"
    return 'add', ''

def occurrences(rid, rec, terms, TF, multi):
    t = rec['text']; z = zones(rec['kind'], t)
    under = [(m.start(), m.end()) for m in UNDER.finditer(t)] if rec['kind'] == 'UC' else []
    occ = []
    for T in terms:
        if T == rid: continue
        noun, verb = TF[T]
        for kind, ws in (('noun', noun), ('verb', verb)):
            if not ws: continue
            for m in rx(ws).finditer(t):
                a, b = m.start(), m.end()
                occ.append(dict(T=T, a=a, b=b, word=m.group(0), kind=kind, zone=max(z[a:b]),
                                call=any(u0 <= a and b <= u1 for u0, u1 in under), nl='\n' in m.group(0)))
    longs = [o for o in occ if o['T'] in multi]
    for o in occ:
        o['inside'] = next((l['T'] for l in longs if l['T'] != o['T'] and l['a'] <= o['a'] and o['b'] <= l['b'] and (l['b'] - l['a']) > (o['b'] - o['a'])), None)
    return occ

def bracket(name, word):
    return '[[%s][%s]]' % (name, word.replace('\n', ' '))

def place(rid, rec, parts, edges, terms, TF, multi, H, titles, loops):
    """The record's text with each uses and calls edge cited where its sentence uses or calls it."""
    t = rec['text']; kind = rec['kind']
    occ = occurrences(rid, rec, terms, TF, multi)
    spans = holder_spans(rec, parts)
    out = dict(placed=[], notfound=[], added=[], doubtful=[], calls=[])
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
    seen = set()
    for e in sorted(held, key=lambda e: (e['part'] is None, str(e['part']))):
        T, h = e['to'], e['part']
        if (T, h) in seen: continue
        seen.add((T, h))
        s0, s1 = spans.get(h, (0, len(t))) if h is not None else (0, len(t))
        cand = [o for o in occ if o['T'] == T and s0 <= o['a'] and o['b'] <= s1]
        ok = [o for o in cand if o['zone'] == 0 and not o['call'] and not o['inside'] and not (T == 'UL-10' and o['kind'] == 'verb' and not stands_of_record(t, o['a']))]
        free = [o for o in ok if (o['a'], o['b']) not in used]
        if not free:
            if not cand: why = 'no form of the word in the ' + ('part' if h else 'text')
            elif ok: why = 'its only word is cited for ' + next((x['to'] for x in out['placed'] if x.get('ab') in {(o['a'], o['b']) for o in ok}), 'another term')
            elif any(o['call'] for o in cand): why = 'only inside the underlined phrase of a call'
            elif any(o['inside'] for o in cand): why = 'only inside the longer term ' + next(o['inside'] for o in cand if o['inside'])
            elif any(o['zone'] == 1 for o in cand): why = "only inside quotes, or in a use case's actor, scope or level, or a stakeholder's name"
            else: why = 'only inside a block, code, a citation or a heading'
            out['notfound'].append(dict(rel='USES', to=T, part=h, why=why, forms=sorted({o['word'] for o in cand})))
            continue
        hint = SENSE.get(T)
        def rank(o):
            near = 0 if not hint else (0 if sense(t, o['a'], o['b']) == hint else 1)
            return (o['zone'], o['kind'] == 'verb', near, o['nl'], o['a'])
        o = min(free, key=rank)
        used.add((o['a'], o['b']))
        ins.append((o['a'], o['b'], bracket(H.get(T, T), o['word'])))
        out['placed'].append(dict(to=T, part=h, word=o['word'], zone=o['zone'], verb=o['kind'] == 'verb',
                                  homonym=bool(hint) and rank(o)[2] == 1, nl=o['nl'], ab=(o['a'], o['b'])))
    # a word a sentence uses with no uses edge
    has = collections.defaultdict(set)
    for e in held: has[e['to']].add(e['part'])
    groups = collections.OrderedDict()
    for o in sorted(occ, key=lambda o: o['a']):
        if o['inside'] or o['call'] or o['zone'] == 2 or (o['a'], o['b']) in used: continue
        h = holder_of(spans, o['a']) if kind in ('ADR', 'UC') else None; T = o['T']
        if None in has[T] or h in has[T]: continue
        verdict, why = judge(rid, kind, T, h, o, t)
        if verdict == 'skip': continue
        groups.setdefault((T, h), []).append((verdict, why, o))
    for (T, h), vs in groups.items():
        adds = [o for v, w, o in vs if v == 'add' and (o['a'], o['b']) not in used]
        line = lambda o: t[t.rfind('\n', 0, o['a']) + 1: (t.find('\n', o['b']) if t.find('\n', o['b']) >= 0 else len(t))].strip()
        if adds:
            o = min(adds, key=lambda o: (o['nl'], o['a']))
            chain = loops(rid, T)
            if chain:
                out['doubtful'].append(dict(to=T, part=h, word=o['word'], why='would close a loop of edges, which BR-28 refuses: ' + ' → '.join(chain), line=line(o), n=len(vs)))
                continue
            used.add((o['a'], o['b']))
            ins.append((o['a'], o['b'], bracket(H.get(T, T), o['word'])))
            out['added'].append(dict(to=T, part=h, word=o['word'], line=line(o), n=len(vs)))
        else:
            v, w, o = vs[0]
            out['doubtful'].append(dict(to=T, part=h, word=o['word'], why=w, line=line(o), n=len(vs)))
    new = t
    for a, b, r in sorted(ins, key=lambda x: -x[0]):
        new = new[:a] + r + new[b:]
    for x in out['placed']: x.pop('ab', None)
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
        out['placed'].append(dict(to=T, part=None, word=m.group(0), zone=0, verb=False, homonym=False, nl=False))
    line = ', '.join(cites_e + uses + imp_e)
    body = lines[1:] if first else lines
    return '\n'.join(([line] if line else []) + body), out

# ------------------------------------------------------------------ the new business rule
NEW = '?edge-cited'
NEW_TITLE = "A proposed record's text cites in double brackets each term it uses and each use case it calls"
NEW_TEXT = '''Rule: A proposal is made, or revised, only while the text of each record it proposes cites in double brackets, outside a block, each record that record uses or calls, in the text of the part that holds the edge where a part holds it.

1. The one where the term used is cited
Given the term "Quote" stands
When Ola proposes the term "Expiry date", which uses "Quote", and whose text cites "Quote" in double brackets with the word quote
Then the recs files propose it

2. The one where the term used is not cited
Given the term "Quote" stands
When Ola proposes the term "Expiry date", which uses "Quote", and whose text says quote with no double brackets
Then the recs files refuse the proposal, naming "Expiry date" and "Quote", as [[UI-25]] gives

3. The one where the step that calls a use case does not cite it
Given the use case "Renew a loan" stands
When Ola proposes the use case "Return a book", whose step 3 calls "Renew a loan" and says renews the loan with no double brackets
Then the recs files refuse the proposal, naming "Return a book", its step 3 and "Renew a loan", as [[UI-25]] gives

4. The one where another part cites the term
Given the term "Loan" stands
When Ola proposes the use case "Return a book", whose step 2 uses "Loan", and whose text cites "Loan" in double brackets at its step 1 only
Then the recs files refuse the proposal, naming "Return a book", its step 2 and "Loan", as [[UI-25]] gives

5. The one where the citation is inside a block
Given the term "Quote" stands
When Ola proposes the UI record "The quote screen", which uses "Quote", and whose text cites "Quote" in double brackets only inside a block
Then the recs files refuse the proposal, naming "The quote screen" and "Quote", as [[UI-25]] gives

6. The one where a revision adds the edge
Given Ola's open proposal holds the term "Expiry date", which uses "Quote" and cites it in double brackets
When Ola revises "Expiry date" so that it also uses the term "Loan period", and its text does not cite "Loan period" in double brackets
Then the recs files refuse the revision, naming "Expiry date" and "Loan period", as [[UI-25]] gives

7. The one where a standing record uses a term it does not cite
Given the standing use case "Return a book" uses the term "Loan", and its text does not cite "Loan" in double brackets
When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
Then the recs files propose it'''
NEW_EDGES = [dict(rel='CITES', to='UI-25', s=[], part=p) for p in ('2', '3', '4', '5', '6')] + \
            [dict(rel='USES', to=u, s=[], part=None) for u in ('UL-1', 'UL-10', 'UL-15', 'UL-40', 'UL-46')]

# ------------------------------------------------------------------ the proposal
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
    terms = {i: recs[i]['title'] for i in standing if recs[i]['kind'] == 'UL'}
    TF = {i: forms(t) for i, t in terms.items()}
    multi = {i for i, t in terms.items() if ' ' in t}
    scope = sorted((i for i in standing if recs[i]['kind'] not in ('F', 'UW')), key=key)

    # the graph BR-28 walks, without supersedes edges; added edges join it as they are added
    graph = collections.defaultdict(set)
    for i in standing:
        for e in edges[i]:
            if e['rel'] != 'SUPERSEDES' and e['to'] in standing: graph[i].add(e['to'])
    def loops(frm, to):
        prev = {to: None}; q = [to]
        while q:
            n = q.pop(0)
            if n == frm:
                chain = []
                while n is not None: chain.append(n); n = prev[n]
                return [frm] + list(reversed(chain))
            for m in graph[n]:
                if m not in prev: prev[m] = n; q.append(m)
        graph[frm].add(to)
        return None
    LOOPS = {}
    def loops_kept(frm, to):
        c = loops(frm, to)
        if c: LOOPS[(frm, to)] = c
        return c

    # first pass, identifiers as they stand, to settle which records take a successor
    first = {}
    for i in scope:
        first[i] = place(i, recs[i], parts[i], edges[i], terms, TF, multi, {}, titles, loops_kept)
    P = [i for i in scope if any(e['rel'] in ('USES', 'CALLS') for e in edges[i]) or first[i][1]['added']]
    H = {i: '?' + i.lower() for i in P}
    # second pass with handles; the graph already holds the added edges, so loops() finds none twice
    graph_added = {(i, a['to']) for i in P for a in first[i][1]['added']}
    def no_loop(frm, to): return None if (frm, to) in graph_added else LOOPS[(frm, to)]
    res = {}
    for i in P:
        new, out = place(i, recs[i], parts[i], edges[i], terms, TF, multi, H, titles, no_loop)
        res[i] = (new, out)
    # existing citations of a record that takes a successor name its handle; UC-74's stale BR-45 is BR-58's
    CIT = re.compile(r'\[\[([A-Z]+-\d+)((?: §[^\]\s,]+(?:, §[^\]\s,]+)*)?)\]\]')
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
                if i == 'UC-74' and to == 'BR-45':
                    repairs.append((i, n)); to = 'BR-58'
                return '[[%s%s]]' % (H.get(to, to), m.group(2))
            lines[n] = CIT.sub(sub, l)
        return '\n'.join(lines)
    # the business rule and UC-87's line citing it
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
        def k(c):
            p = c.split(' from ')
            return (key(p[0].split(' ')[0]), c)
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
        es = list(edges[i])
        if i == 'UC-87':
            new = new.replace('[[?br-59]]', '[[?br-59]]; [[%s]]' % NEW, 1) if '[[?br-59]]' in new else new
            es = es + [dict(rel='CITES', to=NEW, s=[], part='2b1')]
        texts[i] = new
        e2 = esc(es, o['added'])
        out += ['* %s %s' % (H[i], titles[i]), ':PROPERTIES:', ':KIND: ' + recs[i]['kind'], ':SUPERSEDES: ' + i]
        for rel in ['BELONGS_TO', 'CITES', 'USES', 'CALLS', 'IMPORTS']:
            if e2.get(rel): out.append(':%s: %s' % (rel, '; '.join(e2[rel])))
        out += [':END:', new, '']
    # moves: each edge of a standing record outside the proposal to a record the proposal supersedes
    mv = collections.defaultdict(lambda: collections.defaultdict(list))
    for s in sorted(standing, key=key):
        if s in H: continue
        for e in edges[s]:
            if e['rel'] == 'SUPERSEDES' or e['to'] not in H: continue
            sec = (' ' + ', '.join('§' + x for x in e['s'])) if e['s'] else ''
            mv[s][e['rel']].append('%s%s%s to %s%s' % (e['to'], sec, (' from ' + e['part']) if e['part'] else '', H[e['to']], sec))
    for s in sorted(mv, key=key):
        out += ['* Move %s %s' % (s, titles[s]), ':PROPERTIES:']
        for rel in ['BELONGS_TO', 'CITES', 'USES', 'CALLS', 'IMPORTS']:
            if mv[s][rel]: out.append(':%s: %s' % (rel, '; '.join(sorted(set(mv[s][rel])))))
        out += [':END:', '']
    open(os.path.join(OUT, 'proposal.org'), 'w').write('\n'.join(out).rstrip('\n') + '\n')
    gen = dict(P=P, H=H, res={i: res[i][1] for i in P}, before={i: recs[i]['text'] for i in P}, after=texts,
               doubt_outside={i: first[i][1]['doubtful'] for i in scope if i not in H and first[i][1]['doubtful']},
               new=dict(text=nb_text, out=nb_out), repairs=repairs,
               moves={s: {r: v for r, v in m.items()} for s, m in mv.items()}, titles={i: titles[i] for i in set(P) | set(mv) | set(terms) | set(scope)},
               kinds={i: recs[i]['kind'] for i in set(P) | set(mv) | set(scope)})
    json.dump(gen, open(os.path.join(OUT, 'gen.json'), 'w'), indent=1, ensure_ascii=False)
    print('records', len(P) + 1, 'moved records', len(mv), 'moved edges', sum(len(set(v)) for m in mv.values() for v in m.values()))

if __name__ == '__main__':
    main()
