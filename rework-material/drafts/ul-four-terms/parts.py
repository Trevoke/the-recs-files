import re

UC_FIELDS = {'Primary actor': 'actor', 'Scope': 'scope', 'Level': 'level', 'Used by': 'used_by',
             'Precondition': 'precondition', 'Trigger': 'trigger', 'Minimal guarantee': 'minimal_guarantee',
             'Success guarantee': 'success_guarantee'}


def sections(text, h='** '):
    out, cur = [], None
    for line in text.split('\n'):
        if line.startswith(h):
            cur = [line[len(h):].strip(), []]
            out.append(cur)
        elif cur is not None:
            cur[1].append(line)
    return out


def uc(text):
    fields, parts = {}, []
    for name, body in sections(text):
        if name in UC_FIELDS:
            v = ' '.join(l.strip() for l in body if l.strip()).replace('`', '')
            fields[UC_FIELDS[name]] = v
        elif name == 'Stakeholders and interests':
            for l in body:
                m = re.match(r'- (i\d+)\. (.*?) – (.*)$', l)
                if m:
                    parts.append({'kind': 'Interest', 'key': m[1], 'text': m[3], 'stakeholder': m[2]})
        elif name in ('Main success scenario', 'Extensions'):
            for l in body:
                m = re.match(r'\s*(\d+(?:[a-z]+\d+)*)\. (.*)$', l)
                if m:
                    parts.append({'kind': 'Step', 'key': m[1], 'text': m[2]})
                    continue
                m = re.match(r'\s*(\d+(?:[a-z]+\d+)*[a-z]+)\. (.*)$', l)
                if m:
                    parts.append({'kind': 'Extension', 'key': m[1], 'text': re.sub(r':$', '', m[2])})
        elif name == 'Technology and data variations':
            for l in body:
                m = re.match(r"var (\d+[a-z]*'*)\. (.*)$", l)
                if m:
                    parts.append({'kind': 'Variation', 'key': 'var ' + m[1], 'text': m[2]})
    return fields, parts


def br(text):
    parts = []
    for block in re.split(r'\n\n+', text):
        m = re.match(r'(\d+)\. (The one where .*)', block, re.S)
        if m:
            parts.append({'kind': 'Example', 'key': m[1], 'text': m[2].rstrip('\n')})
    return {}, parts


def adr(text):
    out = []
    ms = list(re.finditer(r'^\*\* (.*)\n', text, re.M))
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(text)
        out.append({'kind': 'Section', 'key': m[1].strip(), 'text': text[m.end():end]})
    return {}, out


def dd(text):
    parts = []
    lines = text.split('\n')
    for i, l in enumerate(lines):
        m = re.match(r'\s+(v\d+) : ', l)
        if m and i > 0:
            d = re.match(r'\s+/-- (.*) -/$', lines[i - 1])
            if d:
                parts.append({'kind': 'Violation', 'key': m[1], 'text': d[1]})
    return {}, parts


def parse(kind, text):
    return {'UC': uc, 'BR': br, 'ADR': adr, 'DD': dd}.get(kind, lambda t: ({}, []))(text)
