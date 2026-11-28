"""Third explorer: the proposed summary for Stone, drawn as a graph (one node per record, every citing edge)."""
import json, pathlib, re, html
import build_page as B
from gen_graphs import wrap, trunc

H = pathlib.Path(__file__).parent
DRAFT = pathlib.Path("/tmp/claude-1000/-home-stag-src-workbench-recs-files-relatedb/a80ed164-94e7-4711-b96f-6ead5a018d97/scratchpad/stone-summary/draft.md").read_text()
E = html.escape
P = "g"
nid = lambda i: f"{P}-{i}"

# ---------------------------------------------------------------- hubs, in outline order
# (id, title, level, candidate, stone code or None, note)
HUBS = [
    ("S", "Take a problem to a complete job", "white", True, None),
    ("m8c4", "Decompose a problem into a process plan", "blue", False, "m8c4"),
    ("defm", "Define a machine", "indigo", True, None),
    ("t9bp", "Give a machine equipment", "indigo", False, "t9bp"),
    ("defws", "Define a workstation that checks its own work", "indigo", False, None),
    ("defwc", "Define a workcell", "indigo", True, None),
    ("route", "Write a workcell's routing", "indigo", True, None),
    ("RP", "Have a resident planner assess a workcell", "blue", True, None),
    ("defrp", "Define a resident planner", "indigo", True, None),
    ("PP", "Write a production plan for a process plan", "blue", True, None),
    ("intlk", "Address an interlock to a workcell", "indigo", True, None),
    ("maxrw", "Declare a workcell's max rework", "indigo", True, None),
    ("nfb", "Name an allocation's fallback", "indigo", True, None),
    ("subs", "Subscribe to what a job publishes", "indigo", True, None),
    ("4cwz", "Get a long job done without watching it", "blue", False, "4cwz"),
    ("rework", "Rework a workcell", "indigo", True, None),
    ("fb", "Start a workcell again under its allocation's fallback", "indigo", True, None),
    ("consult", "Consult a resident planner", "indigo", True, None),
    ("hold", "Hold the job at a breach", "indigo", True, None),
    ("v8a9", "Fix what stopped a job", "blue", False, "v8a9"),
    ("p4xb", "Recover a job whose process died partway", "blue", False, "p4xb"),
    ("7va0", "See what a revision would do before releasing it", "blue", False, "7va0"),
    ("es68", "Resume a job under a plan you have since edited", "blue", False, "es68"),
    ("f959", "Run the same plan somewhere else", "blue", False, "f959"),
    ("x5as", "Make the next job better than this one", "blue", False, "x5as"),
    ("r6qk", "Oversee a facility", "white", False, "r6qk"),
    ("whfd", "Steer a machine while its job runs", "blue", False, "whfd"),
    ("848g", "Raise a limit on a running job", "indigo", False, "848g"),
    ("dskc", "See the job in your own terms", "blue", False, "dskc"),
]
LEVEL = {"white": "summary", "blue": "user goal", "indigo": "subfunction"}
INDENT = {"white": 0, "blue": 22, "indigo": 44}

# use case -> use case, from the draft (caller, callee, key, dashed)
CALLS = [
    ("S", "m8c4", "1"), ("S", "RP", "2"), ("S", "PP", "3"), ("S", "4cwz", "4"), ("S", "x5as", "5"),
    ("S", "f959", "3a"), ("S", "r6qk", "4a"), ("S", "v8a9", "4b"), ("S", "p4xb", "4c"), ("S", "7va0", "4d"), ("S", "es68", "4d"),
    ("m8c4", "defm", "steps 2, 5"), ("m8c4", "t9bp", "missing today"), ("m8c4", "defws", "2b"), ("m8c4", "defwc", "step 4"), ("m8c4", "route", "step 3"),
    ("RP", "defrp", "1"), ("RP", "intlk", "6"), ("RP", "maxrw", "6"), ("RP", "defws", "var 1"),
    ("PP", "maxrw", "4"), ("PP", "intlk", "5"), ("PP", "subs", "6"), ("PP", "nfb", "var 3"), ("PP", "RP", "6a"),
    ("4cwz", "v8a9", "2a"), ("4cwz", "p4xb", "4–5a"), ("4cwz", "rework", "5b"), ("4cwz", "fb", "5c"), ("4cwz", "consult", "5d"), ("4cwz", "hold", "5e"),
    ("consult", "rework", "3a2a, 3c"), ("consult", "fb", "3c"), ("consult", "hold", "*a"),
    ("v8a9", "es68", "5"), ("v8a9", "p4xb", "5"), ("7va0", "es68", "4"), ("f959", "PP", "1"), ("x5as", "m8c4", "2"),
    ("r6qk", "4cwz", "2"), ("r6qk", "p4xb", "2"), ("r6qk", "dskc", "3"), ("r6qk", "848g", "3a"), ("r6qk", "whfd", "4"),
]
DASHED = {("m8c4", "t9bp")}

# ---------------------------------------------------------------- draft sections
def section(start, end=None):
    i = DRAFT.index(start)
    j = DRAFT.index(end, i + 1) if end else len(DRAFT)
    return DRAFT[i:j].strip()

SEC = {
    "S": section("### Take a problem to a complete job", "### Above, replaces, or absorbs?"),
    "RP": section("### 3.1 Have a resident planner", "### 3.2 "),
    "PP": section("### 3.2 Write a production plan", "### 3.3 "),
    "4cwz": section("### 3.3 Get a long job done", "### 3.4 "),
    "consult": section("### 3.4 The open question", "---\n\n## 4."),
}
ABOVE = section("### Above, replaces, or absorbs?", "---\n\n## 2.")
LADDER = section("## 2. The ladder under it", "---\n\n## 3.")
TABLE4 = section("## 4. Every accepted use case", "---\n\n## 5.")
CANDS = section("## 5. Every candidate word", "---\n\n## 6.")
OPENQ = section("## 6. Open questions")

# ---------------------------------------------------------------- spokes from the fully dressed sections
ID_RE = re.compile(r"\b(F|MSG|UL)-(\d{8})-([a-z0-9]{4})((?:\s*§\d+(?:\s*(?:to|–)\s*§\d+)?(?:,\s*§\d+(?:\s*(?:to|–)\s*§\d+)?)*)?)")


def secnums(s):
    out = set()
    for a, b in re.findall(r"§(\d+)(?:\s*(?:to|–)\s*§(\d+))?", s):
        a = int(a); b = int(b) if b else a
        out.update(range(a, b + 1))
    return out


def line_key(ln, field):
    m = re.match(r"^\s*(?:- )?(\*?[0-9]+[a-z0-9–\-]*[a-z]?)\.\s", ln)
    if m:
        return m.group(1)
    return field


spokes = {}   # code -> dict(kind, id, secs set, cites {hub: set(keys)})
for hub, txt in SEC.items():
    field = "context"
    for ln in txt.splitlines():
        fm = re.match(r"^- \*\*([^*:]+)", ln)
        if fm:
            field = {"Minimal guarantee": "min. guarantee", "Success guarantee": "guarantee", "Precondition": "precondition",
                     "Stakeholders & interests": "stakeholders", "Context of use": "context", "Trigger": "trigger"}.get(fm.group(1).strip(), "argument")
        if ln.startswith("**Technology"):
            field = "variations"
        if ln.startswith("**Extensions"):
            field = "extensions"
        if ln.startswith("**Main success"):
            field = "scenario"
        key = line_key(ln, field)
        if field == "variations":
            vm = re.match(r"^- ([0-9–]+):", ln)
            key = f"var {vm.group(1)}" if vm else "variations"
        for m in ID_RE.finditer(ln):
            kind, code = m.group(1), m.group(3)
            sp = spokes.setdefault(code, dict(kind=kind, rid=f"{kind}-{m.group(2)}-{code}", secs=set(), cites={}))
            sp["secs"] |= secnums(m.group(4))
            sp["cites"].setdefault(hub, set()).add(key)

# ---------------------------------------------------------------- panel bodies
B.CODE2NODE.clear()
for h in HUBS:
    if h[4]:
        B.CODE2NODE[h[4]] = nid(h[0])
for code in spokes:
    B.CODE2NODE[code] = nid("sp-" + code)
TITLE2HUB = {h[1]: nid(h[0]) for h in HUBS}


def md(txt):
    s = E(txt)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"(?<![\w*])\*([^*\n]+)\*(?!\w)", r"<em>\1</em>", s)
    s = re.sub(r"^#+ (.*)$", r"<strong class='mdh'>\1</strong>", s, flags=re.M)
    # identifiers
    def rep(m):
        n = B.CODE2NODE.get(m.group(3))
        return B.ref(n, m.group(0)) if n else m.group(0)
    s = re.sub(r"\b(F|MSG|UL|UW)-(\d{8})-([a-z0-9]{4})\b", rep, s)
    # candidate titles named in prose
    for t, n in sorted(TITLE2HUB.items(), key=lambda x: -len(x[0])):
        s = re.sub(r"(?<![\w>])(" + re.escape(E(t)) + r")(?![\w<])", lambda m: B.ref(n, m.group(1)), s, count=1) if f'data-to="{n}"' not in s else s
    return f'<div class="md">{s}</div>'


def ladder_rows(code_or_title):
    rows = [l for l in (LADDER + "\n" + TABLE4).splitlines() if l.startswith("|") and code_or_title in l]
    return "\n".join(rows)


def ladder_md(rows):
    out = []
    for r in rows.splitlines():
        cells = [c.strip() for c in r.strip("|").split("|")]
        out.append(" · ".join(c for c in cells if c))
    return "\n\n".join(out)


bodies, meta = {}, {}
for hid, title, lvl, cand, code in HUBS:
    parts = []
    if hid in SEC:
        parts.append(md(SEC[hid]))
        if hid == "S":
            parts.append("<details><summary>Above, replaces, or absorbs?</summary>" + md(ABOVE) + "</details>")
    else:
        rows = ladder_rows(code if code else title)
        if rows:
            parts.append('<p class="note">From the draft\'s ladder and its table of where each use case lands:</p>' + md(ladder_md(rows)))
        elif cand:
            parts.append('<p class="note">Named in the draft as a sub use case; not written out.</p>')
    if code:
        parts.append('<details><summary>Stone\'s record as it stands</summary>' + B.uw_block(code) + "</details>")
    if hid == "defws":
        parts.append('<p class="note">Decided: its own subfunction. Today its text is in steps 1–2 of <code>UW-20261120-6s4z: Make a workstation check its own work</code>.</p>')
    bodies[nid(hid)] = "".join(parts)
    meta[nid(hid)] = dict(title=title, meta=f"{LEVEL[lvl]} level use case" + (" · candidate title" if cand else f" · Stone's {code}" if code else " · decided, no record yet"), kind="uc", level=lvl)

for code, sp in spokes.items():
    n = nid("sp-" + code)
    secs = sorted(sp["secs"]) or None
    if sp["kind"] == "F":
        body = B.feature_block(code, secs)
    elif sp["kind"] == "MSG":
        body = B.plain_block("message-catalog", code, "message")
    else:
        body = B.plain_block("ubiquitous-language", code, "term")
    cited = len(sp["cites"])
    rid, title = B.rec_head(B.rec_file({"F": "features", "MSG": "message-catalog", "UL": "ubiquitous-language"}[sp["kind"]], code))
    sp["title"] = title
    bodies[n] = body
    meta[n] = dict(title=title, meta=f"{rid} · cited by {cited} use case{'s' if cited > 1 else ''} in this draft", kind=sp["kind"], level="")

# ---------------------------------------------------------------- layout
W, HX, HW, SX, SW = 960, 230, 270, 640, 310
HG, SH, SG = 12, 24, 6
pos, y = {}, 10
for hid, title, lvl, cand, code in HUBS:
    lines = wrap(title, 30)
    hh = 30 + 15 * len(lines)
    pos[hid] = (HX + INDENT[lvl], y, HW - INDENT[lvl], hh, lines)
    y += hh + HG
hub_bottom = y
# spokes ordered by the mean height of the hubs that cite them
def bary(sp):
    ys = [pos[h][1] + pos[h][3] / 2 for h in sp["cites"]]
    return sum(ys) / len(ys)
order = sorted(spokes, key=lambda c: bary(spokes[c]))
n = len(order)
span = max(hub_bottom, n * (SH + SG))
step = span / n
spos = {c: 10 + i * step for i, c in enumerate(order)}
Htot = max(hub_bottom, 10 + n * step) + 10

TAG = B.TAG
out = [f'<svg viewBox="0 0 {W} {Htot:.0f}" role="group" aria-label="The proposed summary for Stone as a graph: each use case and each cited record appears once, with an edge for every citation">',
       f'<defs><marker id="arr-{P}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="currentColor"/></marker></defs>']
# spoke edges
con = {}
def add(a, b, lab, d):
    con.setdefault(a, []).append((b, lab, d))
for c in order:
    sp = spokes[c]
    cy = spos[c] + SH / 2
    for h, keys in sp["cites"].items():
        x, hy, w, hh, _ = pos[h]
        x1, y1 = x + w, hy + hh / 2
        out.append(f'<path class="sp-edge g-edge" data-a="{nid(h)}" data-b="{nid("sp-" + c)}" d="M{x1},{y1:.1f} C{x1+70},{y1:.1f} {SX-70},{cy:.1f} {SX},{cy:.1f}"/>')
        lab = ", ".join(sorted(keys))
        add(nid(h), nid("sp-" + c), lab, "spoke"); add(nid("sp-" + c), nid(h), lab, "hub")
# call edges: curves bulging left
for a, b, lab in CALLS:
    ax, ay, aw, ah, _ = pos[a]; bx, by, bw, bh, _ = pos[b]
    y1, y2 = ay + ah / 2, by + bh / 2
    bulge = min(200, 24 + abs(y2 - y1) * 0.22)
    d = ' stroke-dasharray="5 3"' if (a, b) in DASHED else ""
    out.append(f'<path class="uc-edge g-edge" data-a="{nid(a)}" data-b="{nid(b)}" d="M{ax},{y1:.1f} C{ax-bulge},{y1:.1f} {bx-bulge},{y2:.1f} {bx-1},{y2:.1f}" marker-end="url(#arr-{P})"{d}/>')
    add(nid(a), nid(b), lab, "calls"); add(nid(b), nid(a), lab, "called by")
# hubs
for hid, title, lvl, cand, code in HUBS:
    x, hy, w, hh, lines = pos[hid]
    d = ' stroke-dasharray="5 3"' if cand else ""
    t = "".join(f'<text class="hub-title" x="{x+14}" y="{hy+18+15*j:.1f}">{E(ln)}</text>' for j, ln in enumerate(lines))
    sub = LEVEL[lvl] + (" · candidate" if cand else f" · {code}" if code else " · decided")
    out.append(f'<g class="node hubn" data-id="{nid(hid)}" tabindex="0" role="button" aria-label="{E(title)}">'
               f'<rect class="uch uch-{lvl}" x="{x}" y="{hy:.1f}" width="{w}" height="{hh}" rx="6"{d}/>'
               f'<rect class="hubstripe-{lvl}" x="{x}" y="{hy:.1f}" width="6" height="{hh}" rx="2"/>{t}'
               f'<text class="hub-sub" x="{x+14}" y="{hy+hh-9:.1f}">{E(sub)}</text></g>')
# spokes
for c in order:
    sp = spokes[c]; ry = spos[c]; cy = ry + SH / 2; k = sp["kind"]
    cnt = len(sp["cites"])
    label = f"{c} {sp['title']}" if k != "UL" else sp["title"]
    badge = f'<text class="sp-count" x="{SX+SW-8}" y="{cy+4:.1f}" text-anchor="end">×{cnt}</text>' if cnt > 1 else ""
    out.append(f'<g class="node spoke k-{k}{" shared" if cnt > 1 else ""}" data-id="{nid("sp-" + c)}" tabindex="0" role="button" aria-label="{E(TAG[k].lower() + ": " + sp["title"])}">'
               f'<rect class="sp sp-{k}" x="{SX}" y="{ry:.1f}" width="{SW}" height="{SH}" rx="4"/>'
               f'<text class="sp-tag" x="{SX+8}" y="{cy+3.8:.1f}">{TAG[k]}</text>'
               f'<text class="sp-text" x="{SX+68}" y="{cy+4:.1f}">{E(trunc(label, 36 if cnt > 1 else 40))}</text>{badge}</g>')
out.append("</svg>")
svg = "\n".join(out)

data = {}
for k in meta:
    data[k] = dict(meta[k], body=bodies[k], con=con.get(k, []))
ex = f'''
<div class="explorer mode-graph" data-start="{nid('S')}" data-src="summary-data.json" id="ex-{P}">
  <div class="ex-graph" tabindex="-1">
{svg}
  </div>
  <aside class="ex-panel" aria-live="polite" aria-label="Selected use case or record">
    <div class="ex-panel-inner"></div>
  </aside>
</div>'''
(H / "ex-summary.html").write_text(ex)
(H / "summary-data.json").write_text(json.dumps(data))
(H / "summary-extra.html").write_text(md(OPENQ))
shared = sorted(((len(s["cites"]), c, s["title"]) for c, s in spokes.items()), reverse=True)
print(len(HUBS), "hubs", len(spokes), "spokes", sum(len(s["cites"]) for s in spokes.values()), "spoke edges", len(CALLS), "calls")
print("shared:", [(n, c) for n, c, t in shared if n > 1])
