import json, sys, re
S = '/tmp/claude-1000/-home-stag-src-workbench-recs-files-relatedb/9a78204f-d4d4-4fa0-9075-c565b6aa36c6/scratchpad'
B = S + '/blk'
R = '/home/stag/src/workbench/recs-files-relatedb'
OUT = R + '/rework-material/drafts/io-block'
EDITS = json.load(open(R + '/rework-material/drafts/edge-direction-repair/edge-edits.json'))

BLK, NAM = 'IO-20261203-82bk', 'IO-20261203-hk5q'
SUCC = {
 'IO-20261203-7jmf': 'IO-20261203-85vw', 'IO-20261203-wfrx': 'IO-20261203-9vkb',
 'IO-20261203-gkx5': 'IO-20261203-hw8s', 'IO-20261203-8r65': 'IO-20261203-2sx2',
 'IO-20261203-5jnz': 'IO-20261203-w0wa', 'IO-20261203-8x1n': 'IO-20261203-kjgh',
 'IO-20261203-as63': 'IO-20261203-ngt4', 'IO-20261203-ee61': 'IO-20261203-7vb7',
 'IO-20261203-gt7r': 'IO-20261203-k5ma', 'IO-20261203-x0p7': 'IO-20261203-jjx2',
 'UI-20261203-wc6q': 'UI-20261203-41zt'}
# made-up records in examples (rework.org 7813e0c)
EXMAP = [('BC-2', 'EX-2'), ('UC-4', 'EX-3'), ('ADR-4', 'EX-4'), ('UL-7', 'EX-7'), ('ADR-9', 'EX-9'),
         ('BR-12', 'EX-12'), ('UC-12', 'EX-13'), ('UL-36', 'EX-36')]

absorbed = []

def once(t, old, new, rid):
    n = t.count(old)
    assert n == 1, (rid, n, old[:120])
    return t.replace(old, new)

def load(rid):
    d = json.load(open(f'{B}/{rid}.json'))
    cites = [{'to': c['to'], 'rel': c['rel'], 'sections': c['sections'] or [], **({'from': c['from']} if c['from'] else {})} for c in d['cites']]
    return {'text': d['record']['text'], 'title': d['record']['title'], 'kind': d['record']['kind'], 'cites': cites}

def drop(rec, to, rel='CITES'):
    n = len(rec['cites'])
    rec['cites'] = [c for c in rec['cites'] if not (c['to'] == to and c['rel'] == rel)]
    assert len(rec['cites']) < n, (to, rel)

def add(rec, to, rel='CITES', sections=()):
    rec['cites'].append({'to': to, 'rel': rel, 'sections': list(sections)})

def apply_edit_list(rid, rec, skip_text_for=()):
    for i, x in enumerate(EDITS):
        if x['record'] != rid: continue
        assert x['action'] == 'drop', x
        drop(rec, x['to'], x['rel'])
        if x['to'] not in skip_text_for:
            for t in x.get('text') or []:
                rec['text'] = once(rec['text'], t['old'], t['new'], rid)
        absorbed.append((i, rid, x['action'], x['rel'], x['to'], x['sections'], x.get('from')))

def repoint(rec, rid):
    for c in rec['cites']:
        if c['to'] in SUCC: c['to'] = SUCC[c['to']]
    for o, n in SUCC.items():
        rec['text'] = rec['text'].replace(o, n)

def ex(rec, rid):
    for o, n in EXMAP:
        rec['text'] = re.sub(r'(?<![A-Za-z0-9-])' + re.escape(o) + r'(?![0-9])', n, rec['text'])

records = []
def emit(rid, rec, supersedes):
    records.append({'id': rid, 'kind': rec['kind'], 'title': rec['title'], 'text': rec['text'],
                    'fields': {}, 'parts': [], 'cites': rec['cites'], 'supersedes': supersedes})

# ---- the block record
blk_text = '''Grammar (ABNF, RFC 5234), for a block in a record's text, written in org mode.

    block        = "#+begin_" block-name *(SP / VCHAR) LF *line "#+end_" block-name LF
    block-name   = "src" / "example" / "export" / "quote" / "verse" / "center" / "comment"

VCHAR, here and in each grammar that cites this record, is any character but a line break and a space. Block names are read in any case, as org reads them: =#+BEGIN_SRC= is =#+begin_src=.

The writer:
- writes a text artifact of the record (CSS, HTML, SVG, the source of a diagram, a data description's Lean) in a block;
- inside a block, puts a comma before each line that begins with "*", ",*", "#+" or ",#+", as org requires.

recs-db, reading:
- reads a block whole, from its begin line to its end line;
- reads no line of a block as a heading, an edge or a part of the record, whatever it begins with, but where the text form of the record's category reads inside a block;
- sends the block in the record's text as the file holds it;
- refuses the whole file, and sends nothing, where a block has a begin line and no end line; pointing at its begin line.

Example:

    The review screen lists the proposal's records:
    #+begin_src html
    <ol>
    2. not a step
    </ol>
    #+end_src

One block, of name src. The line "2. not a step" is inside it, so recs-db reads it as a line of the block and as no step.

Example, refused:

    The review screen lists the proposal's records:
    #+begin_src html
    <ol>
    </ol>

The block has a begin line and no end line, so recs-db refuses the file, pointing at the line of =#+begin_src html=.
'''
emit(BLK, {'kind': 'IO', 'title': 'A block is read whole, from its begin line to its end line', 'text': blk_text,
           'cites': [{'to': 'UL-20261015-0twc', 'rel': 'USES', 'sections': []},
                     {'to': 'UL-20261015-3avc', 'rel': 'USES', 'sections': []}]}, [])

# ---- the name record
nam_text = '''Grammar (ABNF, RFC 5234), for the name of a record in a file written in org mode.

    name         = handle / identifier
    handle       = "?" 1*(%x61-7A / DIGIT / "-")
    identifier   = prefix "-" 1*DIGIT / prefix "-" 8DIGIT "-" 4(%x61-7A / DIGIT)
    prefix       = 1*4(%x41-5A)

Each part of a name:
- handle: names a record the file proposes, until the service draws its identifier.
- identifier: names a record the records database holds.
- prefix: the prefix of the record's category.

The writer names another record of the same file by its handle, in its text and its edges, and any other record by its identifier.

recs-db reads handles and identifiers as written, case and all.

Example:

    ?expiry
    EX-36

=?expiry= is a handle, of a record the file proposes; =EX-36= is an identifier, its prefix EX.
'''
emit(NAM, {'kind': 'IO', 'title': 'A record is named in a file by its handle or its identifier', 'text': nam_text,
           'cites': [{'to': 'UL-20261015-0twc', 'rel': 'USES', 'sections': []},
                     {'to': 'UL-20261015-3avc', 'rel': 'USES', 'sections': []},
                     {'to': 'UL-20261026-3m08', 'rel': 'USES', 'sections': []}]}, [])

# ---- 7jmf
rid = 'IO-20261203-7jmf'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'Grammar (ABNF, RFC 5234), for a record in a file written in org mode.\n',
         f'Grammar (ABNF, RFC 5234), for a record in a file written in org mode. name, identifier and prefix are as {NAM} gives them, and block as {BLK} gives it.\n', rid)
t = once(t, '''    name         = handle / identifier
    handle       = "?" 1*(%x61-7A / DIGIT / "-")
    identifier   = prefix "-" 1*DIGIT / prefix "-" 8DIGIT "-" 4(%x61-7A / DIGIT)
    prefix       = 1*4(%x41-5A)
''', '', rid)
t = once(t, '''    block        = "#+begin_" block-name *(SP / VCHAR) LF *line "#+end_" block-name LF
    block-name   = "src" / "example" / "export" / "quote" / "verse" / "center" / "comment"
''', '', rid)
t = once(t, '''VCHAR, here and in the grammars that build on this one, is any character but a line break and a space. Keywords, property keys and block names are read in any case, as org reads them: =#+title:=, =:Kind:= and =#+BEGIN_SRC= are =#+TITLE:=, =:KIND:= and =#+begin_src=.''',
         f'''VCHAR is as {BLK} gives it. Keywords and property keys are read in any case, as org reads them: =#+title:= and =:Kind:= are =#+TITLE:= and =:KIND:=.''', rid)
t = once(t, '- name: a handle or an identifier. A handle names a record the file proposes, until the service draws its identifier; an identifier names a record the records database holds. It has no default.',
         f'- name: the record\'s handle or identifier, as {NAM} gives them. It has no default.', rid)
t = once(t, '- names another record of the same file by its handle, in its text and its edges, and any other record by its identifier;\n',
         f'- names each record as {NAM} gives it;\n', rid)
t = once(t, '''- writes a text artifact of the record (CSS, HTML, SVG, the source of a diagram, a data description's Lean) in a block, and, inside a block, puts a comma before each line that begins with "*", ",*", "#+" or ",#+", as org requires.''',
         f'''- writes a text artifact of the record in a block, as {BLK} gives it.''', rid)
t = once(t, '- reads edge names in any case, and handles and identifiers as written, case and all;', '- reads edge names in any case;', rid)
t = once(t, '- reads a block whole and reads nothing inside it but a data description\'s Lean, as IO-20261203-wfrx gives: no line of a block is a heading, an edge, or a part of IO-20261203-gkx5, IO-20261203-5jnz or IO-20261203-8r65, whatever it begins with;',
         f'- reads a block whole, as {BLK} gives it: no line of a block is a heading or an edge, whatever it begins with;', rid)
t = once(t, 'The line "2. not a step" is inside a block, so recs-db reads it as part of the text and as nothing else; the record is sent with the block in its text.',
         f'The line "2. not a step" is inside a block, as {BLK} gives it; the record is sent with the block in its text.', rid)
r['text'] = t; ex(r, rid); repoint(r, rid)
add(r, BLK); add(r, NAM)
emit(SUCC[rid], r, [rid])

# ---- wfrx
rid = 'IO-20261203-wfrx'; r = load(rid); apply_edit_list(rid, r, skip_text_for=('IO-20261203-7jmf',)); t = r['text']
t = once(t, 'for the text of a record whose KIND is DD. A block is as IO-20261203-7jmf gives it.',
         f'for the text of a record whose KIND is DD. A block is as {BLK} gives it.', rid)
t = once(t, '; name as IO-20261203-7jmf gives it', f'; name as {NAM} gives it', rid)
t = once(t, 'and writes an IMPORTS edge to each, as IO-20261203-7jmf gives;', 'and writes an IMPORTS edge to each;', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, BLK); add(r, NAM)
emit(SUCC[rid], r, [rid])

# ---- gkx5
rid = 'IO-20261203-gkx5'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'A block is as {REC} gives it', f'A block is as {BLK} gives it', rid)
t = once(t, '"Level" / "Used by" / "Precondition"', '"Level" / "Precondition"', rid)
t = once(t, '- used_by: "Used by". Absent, the use case is used by none.\n', '', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, BLK)
emit(SUCC[rid], r, [rid])

# ---- 8r65
rid = 'IO-20261203-8r65'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'A block is as {REC} gives it', f'A block is as {BLK} gives it', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, BLK)
emit(SUCC[rid], r, [rid])

# ---- 5jnz
rid = 'IO-20261203-5jnz'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'for the text of a record whose KIND is BR.\n',
         f'for the text of a record whose KIND is BR. A block is as {BLK} gives it, and no line inside one is read by this grammar.\n', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, BLK)
emit(SUCC[rid], r, [rid])

# ---- 8x1n
rid = 'IO-20261203-8x1n'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'record and h1 are as IO-20261203-7jmf gives them.', f'record and h1 are as IO-20261203-7jmf gives them, identifier as {NAM} gives it.', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, NAM)
r['text'] = once(r['text'], ':IDENTIFIER: EX-36', ':IDENTIFIER: UL-36', rid)
r['text'] = once(r['text'], 'proposes the term EX-36, Quote', 'proposes the term UL-36, Quote', rid)
emit(SUCC[rid], r, [rid])

# ---- ee61
rid = 'IO-20261203-ee61'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'record and h1 are as IO-20261203-7jmf gives them, retirement as IO-20261203-8x1n gives it.',
         f'record and h1 are as IO-20261203-7jmf gives them, identifier as {NAM} gives it, retirement as IO-20261203-8x1n gives it.', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, NAM)
emit(SUCC[rid], r, [rid])

# ---- gt7r
rid = 'IO-20261203-gt7r'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'h1 is as IO-20261203-7jmf gives it.', f'h1 is as IO-20261203-7jmf gives it, identifier as {NAM} gives it.', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, NAM)
emit(SUCC[rid], r, [rid])

# ---- as63
rid = 'IO-20261203-as63'; r = load(rid); apply_edit_list(rid, r); t = r['text']
t = once(t, 'a prefix in capitals, as IO-20261203-7jmf gives them.', f'a prefix in capitals, as {NAM} gives them.', rid)
r['text'] = t; ex(r, rid); repoint(r, rid); add(r, NAM)
emit(SUCC[rid], r, [rid])

# ---- x0p7
rid = 'IO-20261203-x0p7'; r = load(rid); apply_edit_list(rid, r); ex(r, rid); repoint(r, rid)
r['text'] = once(r['text'], '"ids": {"?quote": "EX-36"}', '"ids": {"?quote": "UL-36"}', rid)
r['text'] = once(r['text'], 'drew EX-36 for the record', 'drew UL-36 for the record', rid)
emit(SUCC[rid], r, [rid])

# ---- wc6q
rid = 'UI-20261203-wc6q'; r = load(rid); apply_edit_list(rid, r); ex(r, rid); repoint(r, rid)
emit(SUCC[rid], r, [rid])

# checks
order = [BLK, NAM] + list(SUCC.values())
for x in records:
    for o in SUCC:
        assert o not in x['text'], (x['id'], o)
    assert '{REC}' not in x['text'], x['id']
    if x['id'] in ('IO-20261203-kjgh', 'IO-20261203-jjx2'): x_text = x['text'].replace('UL-36', '')
    else: x_text = x['text']
    for p in ['BC-', 'UC-', 'ADR-', 'UL-', 'BR-', 'F-', 'UW-', 'UI-', 'IO-', 'DD-']:
        for m in re.finditer(r'(?<![A-Za-z0-9])' + re.escape(p) + r'\d+(?![0-9-])', x_text):
            raise AssertionError((x['id'], m.group(0)))
    keys = [(c['to'], c['rel'], c.get('from')) for c in x['cites']]
    assert len(keys) == len(set(keys)), (x['id'], keys)
json.dump(records, open(OUT + '/io-block.json', 'w'), indent=1, ensure_ascii=False)
open(OUT + '/io-block.json', 'a').write('\n')
json.dump([{'entry': i, 'record': a, 'action': b, 'rel': c, 'to': d, 'sections': e, 'from': f} for i, a, b, c, d, e, f in absorbed],
          open(S + '/blk-absorbed.json', 'w'), indent=1)
print(len(records), 'records;', len(absorbed), 'edit-list entries absorbed')
