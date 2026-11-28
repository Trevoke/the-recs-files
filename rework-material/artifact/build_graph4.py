"""Fourth shape: the proposed summary with feature records dissolved into BR / DD / IO / UI records."""
import html, json, pathlib, re
import build_page as B
import build_graph3 as T
import graphview as G

E = html.escape
H = pathlib.Path(__file__).parent
R = H.parent / "reshape"
AG = {}
for L in "ABC":
    p = R / f"{L}.json"
    if p.exists():
        AG[L] = json.loads(p.read_text())

G.TAG.update({"BR": "RULE", "DD": "TYPE", "IO": "FORMAT", "UI": "MESSAGE", "PERF": "PERF"})
P = "h"
hid = lambda i: f"{P}-{i}"
rid = lambda i: f"{P}-r-{i}"
LV = {"summary": "white", "user goal": "blue", "subfunction": "indigo"}

# ------------------------------------------------------------ collect records
recs, kinds = {}, {}
mapping, uc_changes, new_ucs, leftovers, candidates, notes = {}, [], [], [], [], {}
for L, a in AG.items():
    for r in a["rules"]:
        recs[r["id"]] = dict(kind="BR", src=r, agent=L)
    for t in a["types"]:
        recs[t["id"]] = dict(kind="DD", src=t, agent=L)
    for o in a.get("io", []):
        recs[o["id"]] = dict(kind="IO", src=o, agent=L)
    for u in a.get("ui", []):
        if u["id"] in recs:   # same message reshaped by two agents: keep one, join notes
            old = recs[u["id"]]["src"]
            if u.get("notes") and u["notes"] not in (old.get("notes") or ""):
                old["notes"] = ((old.get("notes") or "") + "\n" + u["notes"]).strip()
            continue
        recs[u["id"]] = dict(kind="UI", src=u, agent=L)
    mapping.update(a["mapping"])
    uc_changes += [dict(c, agent=L) for c in a["uc_changes"]]
    new_ucs += [dict(n, agent=L) for n in a.get("new_use_cases", [])]
    leftovers += [dict(x, agent=L) for x in a.get("leftover", [])]
    candidates += a.get("candidates", [])
    notes[L] = a.get("notes", "")

# the record keeper's decisions, applied as overlays: D (refusals, running totals, timing), E (performance, owed example)
ALIAS = {}
triggers = {}
OV = {L: json.loads((R / f"{L}.json").read_text()) for L in "DE" if (R / f"{L}.json").exists()}
same = lambda c, m: c["use_case"] == m["use_case"] and c["where"] == m["where"] and str(c["key"]) == str(m["key"]) and (not m.get("agent") or m["agent"] == c.get("agent"))
for L, o in OV.items():
    for r in o.get("rules_replace", []) + o.get("rules_add", []):
        recs[r["id"]] = dict(kind="BR", src=r, agent=L)
    for old, to in o.get("rules_remove", {}).items():
        recs.pop(old, None)
        m = re.match(r"\s*((?:BR|PERF|DD|IO)-[A-Z]?\d+|UC-NEW-[A-Z]\d+)", to or "")
        if m:
            ALIAS[old] = m.group(1)
    for x in o.get("perf", []):
        recs[x["id"]] = dict(kind="PERF", src=x, agent=L)
        if x.get("replaces"):
            recs.pop(x["replaces"], None)
            ALIAS[x["replaces"]] = x["id"]
    rm = o.get("uc_changes_remove", []) + o.get("uc_changes_replace", [])
    uc_changes = [c for c in uc_changes if not any(same(c, m) for m in rm)]
    uc_changes += [dict(c, agent=L) for c in o.get("uc_changes_replace", []) + o.get("uc_changes_add", [])]
    new_ucs += [dict(n, agent=L) for n in o.get("new_use_cases", [])]
    triggers.update(o.get("triggers", {}))
    mapping.update(o.get("mapping_updates", {}))
    leftovers = [x for x in leftovers if not any(x["covers"].startswith(k) for k in o.get("leftover_remove", []))]
    notes[L] = json.dumps(o.get("summary", ""))
# chains of aliases resolve to the last
for k in list(ALIAS):
    seen = set()
    while ALIAS[k] in ALIAS and ALIAS[k] not in seen:
        seen.add(ALIAS[k]); ALIAS[k] = ALIAS[ALIAS[k]]

# Lean translations of data descriptions written in Haskell
LEAN = json.loads((R / "lean-AC.json").read_text()) if (R / "lean-AC.json").exists() else {}
for r in recs.values():
    if r["kind"] == "DD" and r["src"]["id"] in LEAN:
        r["src"].update({k: v for k, v in LEAN[r["src"]["id"]].items() if v})

FIXED = json.loads((R / "lean-fixed.json").read_text()) if (R / "lean-fixed.json").exists() else {}
for r in recs.values():
    if r["kind"] == "DD" and r["src"]["id"] in FIXED and FIXED[r["src"]["id"]].get("lean"):
        r["src"]["lean"] = FIXED[r["src"]["id"]]["lean"]
        r["src"]["compiled"] = True
J = json.loads((R / "J.json").read_text()) if (R / "J.json").exists() else None
if J:
    for t in J.get("types", []):
        recs[t["id"]] = dict(kind="DD", src=dict(t, compiled=True), agent="J")
    for o in J.get("io", []):
        recs[o["id"]] = dict(kind="IO", src=o, agent="J")
    first_dd = next((t["id"] for t in J.get("types", [])), None)
    first_io = next((o["id"] for o in J.get("io", [])), None)
    for old in J.get("replaces", []):
        if old in recs:
            del recs[old]
            ALIAS[old] = first_dd if old.startswith("DD") else first_io

# UL terms cited anywhere
ULDIR = "ubiquitous-language"
ul_codes = set()
def scan_ul(s):
    for m in re.finditer(r"\bUL-\d{8}-([a-z0-9]{4})\b", s or ""):
        ul_codes.add(m.group(1))
for r in recs.values():
    scan_ul(json.dumps(r["src"]))
for c in uc_changes:
    scan_ul(c["text"])
for sec in T.SEC.values():
    scan_ul(sec)
ul_codes = {c for c in ul_codes if __import__("glob").glob(f"{B.STONE}/{ULDIR}/*-{c}-*.org")}
# terms are found by full-text search, not drawn or held as records
ul_codes = set()

ID_RE = re.compile(r"\b(BR-[A-D]\d+|DD-[A-DJ]\d+|IO-[A-DJ]\d+|PERF-\d+|UI-[a-z0-9]{4}|UC-NEW-[A-D]\d+)\b")

# ------------------------------------------------------------ hubs and calls
hubs = [(h[0], h[1], h[2], h[3], h[4]) for h in T.HUBS]
order = [h[0] for h in hubs]
calls = [(a, b, lab, (a, b) in T.DASHED) for a, b, lab in T.CALLS]
for n in new_ucs:
    title = n["title"].replace(" [candidate]", "")
    lvl = LV.get(n["level"], "indigo")
    first = n["called_from"][0]["use_case"] if n.get("called_from") else "S"
    pos = order.index(first) + 1 if first in order else len(order)
    while pos < len(order) and order[pos] in {h[0] for h in hubs if h[2] == "indigo"} and lvl == "indigo":
        pos += 1
    order.insert(pos, n["id"])
    hubs.append((n["id"], title, lvl, True, None))
    for c in n.get("called_from", []):
        calls.append((c["use_case"], n["id"], c.get("key", ""), True))
hubs.sort(key=lambda h: order.index(h[0]))

# ------------------------------------------------------------ citations hub -> record
cites = {}
def cite(h, r, key):
    r = ALIAS.get(r, r)
    if r in recs:
        cites.setdefault(r, {}).setdefault(hid(h), set()).add(key)

def mapped(fid, secs):
    out = []
    keys = [k for k in mapping if k.startswith(fid + " ")]
    for k in keys:
        n = int(re.search(r"§(\d+)", k).group(1))
        if secs and n not in secs:
            continue
        out += [x for x in mapping[k] if not x.startswith("uc:") and x != "leftover"]
    return list(dict.fromkeys(out))

FEAT = {fid.split("-")[-1]: fid for a in AG.values() for fid in a["features"]}
REF_RE = re.compile(r"\b(F|MSG|UL)-(\d{8})-([a-z0-9]{4})((?:\s*§\d+(?:\s*(?:to|–)\s*§\d+)?(?:,\s*§\d+(?:\s*(?:to|–)\s*§\d+)?)*)?)")

for h, txt in T.SEC.items():
    field = "context"
    for ln in txt.splitlines():
        fm = re.match(r"^- \*\*([^*:]+)", ln)
        if fm:
            field = {"Minimal guarantee": "min. guarantee", "Success guarantee": "guarantee", "Precondition": "precondition",
                     "Stakeholders & interests": "stakeholders", "Context of use": "context", "Trigger": "trigger"}.get(fm.group(1).strip(), "argument")
        if ln.startswith("**Technology"): field = "variations"
        if ln.startswith("**Extensions"): field = "extensions"
        if ln.startswith("**Main success"): field = "scenario"
        key = T.line_key(ln, field)
        if field == "variations":
            vm = re.match(r"^- ([0-9–]+):", ln); key = f"var {vm.group(1)}" if vm else "variations"
        for m in REF_RE.finditer(ln):
            k, code = m.group(1), m.group(3)
            if k == "F" and code in FEAT:
                for x in mapped(FEAT[code], T.secnums(m.group(4))):
                    cite(h, x, key)
            elif k == "MSG":
                cite(h, f"UI-{code}", key)
            elif k == "UL":
                cite(h, f"UL-{code}", key)

for c in uc_changes:
    key = c["key"] if c["where"] != "variation" else f"var {c['key']}"
    for x in c.get("cites", []) + ID_RE.findall(c["text"]):
        cite(c["use_case"], x, key)
for x in [r["src"] for r in recs.values() if r["kind"] == "PERF"]:
    for c in x.get("cited_by", []):
        cite(c["use_case"], x["id"], c.get("key", ""))
if J:
    for t in J.get("types", []) + J.get("io", []):
        for c in t.get("cited_by", []):
            cite(c["use_case"], t["id"], c.get("key", ""))
for i, t in triggers.items():
    for x in t.get("cites", []) + ID_RE.findall(t.get("text", "")):
        cite(i, x, "trigger")
for n in new_ucs:
    if n.get("trigger"):
        for x in ID_RE.findall(n["trigger"]):
            cite(n["id"], x, "trigger")
    for ln in n.get("steps", []) + n.get("extensions", []):
        km = re.match(r"^([0-9]+[a-z0-9]*)\.", ln)
        for x in ID_RE.findall(ln):
            cite(n["id"], x, km.group(1) if km else "text")

# records only other records use (no use case cites them) still need a holder: hang them on the use case that cites their user
uses = {}
for r, v in recs.items():
    s = v["src"] or {}
    for u in (s.get("uses") or []) + ["UL-" + t.split("-")[-1] for t in (s.get("terms") or []) if t.startswith("UL-")] + [x["ui"] for x in s.get("violations", []) if x.get("ui")] + ([s["describes"]] if s.get("describes") else []):
        u = ALIAS.get(u, u)
        if u in recs and u != r:
            uses.setdefault(r, set()).add(u)
used_by = {}
for a, bs in uses.items():
    for b in bs:
        used_by.setdefault(b, set()).add(a)
direct = {r: dict(h) for r, h in cites.items()}
# a record no use case cites directly is held by a use case that cites a record using it; terms are always held, never drawn
def holder(r, seen=()):
    if r in direct:
        return sorted(direct[r])[0]
    for u in sorted(used_by.get(r, [])):
        if u not in seen:
            h = holder(u, seen + (r,))
            if h:
                return h
    return None
unreached = []
final = {}
for r, v in recs.items():
    dh = direct.get(r, {})
    if v["kind"] != "UL" and len(dh) >= 2:
        final[r] = dh
        continue
    h = holder(r)
    if h is None:
        unreached.append(r)
        h = hid("S")
        final[r] = {h: {"reached by no use case"}}
    else:
        key = ", ".join(sorted(dh[h])) if h in dh else "via " + ", ".join(sorted(u for u in used_by.get(r, []) if holder(u) == h)[:2] or ["a record"])
        final[r] = {h: {key}}
cites = final
orphans = unreached

# ------------------------------------------------------------ rendering
def node_of(x):
    x = ALIAS.get(x, x)
    return rid(x) if x in recs else (hid(x) if x in {h[0] for h in hubs} else None)

def shown(i):
    return ALIAS.get(i, i)

def link_text(s):
    s = E(s)
    s = ID_RE.sub(lambda m: B.ref(node_of(m.group(1)), shown(m.group(1))) if node_of(m.group(1)) else m.group(1), s)
    s = re.sub(r"\bUL-\d{8}-([a-z0-9]{4})\b", lambda m: B.ref(rid("UL-" + m.group(1)), m.group(0)) if "UL-" + m.group(1) in recs else m.group(0), s)
    return s

def chips(ids, label):
    ids = list(dict.fromkeys(shown(i) for i in ids if shown(i) in recs))
    if not ids:
        return ""
    return f'<div class="em-uses"><span>{label}</span> ' + " ".join(B.ref(rid(i), E(i)) for i in ids) + "</div>"

def covers(lst):
    return f'<p class="em-covers">Carries {E(", ".join(lst))}</p>' if lst else ""

def examples(s):
    return "".join(
        f'<div class="em-card em-ex"><div class="em-t">{link_text(e["title"])}</div>'
        + "".join(f'<div class="em-g"><b>{w}</b><ul>' + "".join(f"<li>{link_text(x)}</li>" for x in e.get(key, [])) + "</ul></div>"
                  for w, key in (("Given", "given"), ("When", "when"), ("Then", "then")) if e.get(key))
        + "</div>" for e in s.get("examples", []))

def render(r):
    v = recs[r]; s = v["src"]; k = v["kind"]
    if k == "UL":
        return B.plain_block(ULDIR, r[3:], "term")
    if k == "PERF":
        qs = "".join(f'<div class="em-card em-q">{link_text(q)}</div>' for q in s.get("questions", []))
        return (f'<div class="em"><div class="em-card em-perf"><div class="em-lab">Requirement</div>{link_text(s["requirement"])}</div>'
                f'<div class="em-lab">Measure</div><div class="em-measure">{E(s["measure"])}</div>'
                + (f'<div class="em-lab">Examples ({len(s["examples"])})</div><div class="em-exs">{examples(s)}</div>' if s.get("examples") else "")
                + (f'<div class="em-lab">Questions</div><div class="em-qs">{qs}</div>' if qs else "")
                + (f'<p class="em-covers">Was {E(s["replaces"])}, a business rule</p>' if s.get("replaces") else "")
                + chips(s.get("uses", []), "Uses") + covers(s.get("covers", [])) + "</div>")
    if k == "BR":
        ex = "".join(
            f'<div class="em-card em-ex"><div class="em-t">{link_text(e["title"])}</div>'
            + "".join(f'<div class="em-g"><b>{w}</b><ul>' + "".join(f"<li>{link_text(x)}</li>" for x in e.get(key, [])) + "</ul></div>"
                      for w, key in (("Given", "given"), ("When", "when"), ("Then", "then")) if e.get(key))
            + "</div>" for e in s.get("examples", []))
        qs = "".join(f'<div class="em-card em-q">{link_text(q)}</div>' for q in s.get("questions", []))
        return (f'<div class="em"><div class="em-card em-rule"><div class="em-lab">Rule</div>{link_text(s["rule"])}</div>'
                f'<div class="em-lab">Examples ({len(s.get("examples", []))})</div><div class="em-exs">{ex}</div>'
                + (f'<div class="em-lab">Questions</div><div class="em-qs">{qs}</div>' if qs else "")
                + chips(s.get("uses", []), "Uses") + chips(s.get("terms", []), "Terms") + covers(s.get("covers", [])) + "</div>")
    if k == "DD":
        vio = "".join(f'<tr><td>{link_text(x["what"])}</td><td>{link_text(x.get("ui", ""))}</td></tr>' for x in s.get("violations", []))
        qs = "".join(f'<div class="em-card em-q">{link_text(q)}</div>' for q in s.get("questions", []))
        code = s.get("lean") or s.get("haskell", "")
        lang = ("Lean 4 · compiles" if s.get("compiled") else "Lean 4 · not yet compiled") if s.get("lean") else "Haskell (Lean translation pending)"
        return ((f'<div class="dd-read"><div class="em-lab">Read aloud</div>{link_text(s["reading"])}</div>' if s.get("reading") else "")
                + f'<div class="em-lab">{lang}</div><pre class="hs">{E(code)}</pre>'
                + (f'<p class="note">{link_text(s["notes"])}</p>' if s.get("notes") and isinstance(s.get("notes"), str) else "")
                + (f'<div class="em-lab">When the written form breaks the type</div><div class="tablewrap"><table><thead><tr><th>Violation</th><th>Reported with</th></tr></thead><tbody>{vio}</tbody></table></div>' if vio else "")
                + (f'<div class="em-lab">Questions</div><div class="em-qs">{qs}</div>' if qs else "")
                + (f'<p class="em-covers">Written by {E(", ".join(s["source"]))}</p>' if s.get("source") else "")
                + covers(s.get("covers", [])))
    if k == "IO":
        return (f'<pre class="io">{E(s["format"])}</pre>' + chips([s.get("describes")] if s.get("describes") else [], "Lays out")
                + covers(s.get("covers", [])))
    if k == "UI":
        return (f'<div class="ui-msg"><span class="ui-prompt">$</span> <span>{E(s["text"])}</span></div>'
                + (f'<div class="md">{link_text(s["notes"])}</div>' if s.get("notes") else "")
                + f'<p class="em-covers">Was {E(s.get("from", ""))}</p>')

def title_of(r):
    v = recs[r]
    if v["kind"] == "UL":
        return B.rec_head(B.rec_file(ULDIR, r[3:]))[1]
    return v["src"]["title"]

# use-case bodies: the draft text with feature citations rewritten into the new records, then the reshaping's additions
def rewrite_draft(txt):
    def rep(m):
        k, code = m.group(1), m.group(3)
        if k == "F" and code in FEAT:
            new = mapped(FEAT[code], T.secnums(m.group(4)))
            return f"{m.group(0)} → " + ", ".join(new) if new else m.group(0)
        if k == "MSG":
            return f"UI-{code}"
        return m.group(0)
    return REF_RE.sub(rep, txt)

def md(txt):
    s = E(txt)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"^#+ (.*)$", r"<strong class='mdh'>\1</strong>", s, flags=re.M)
    s = re.sub(r"\bF-\d{8}-[a-z0-9]{4}(?:\s*§\d+(?:\s*(?:to|–)\s*§\d+)?(?:,\s*§\d+(?:\s*(?:to|–)\s*§\d+)?)*)?\s*→", lambda m: f'<span class="was">{m.group(0)}</span>', s)
    s = ID_RE.sub(lambda m: B.ref(node_of(m.group(1)), shown(m.group(1))) if node_of(m.group(1)) else m.group(1), s)
    s = re.sub(r"\bUL-\d{8}-([a-z0-9]{4})\b", lambda m: B.ref(rid("UL-" + m.group(1)), m.group(0)) if "UL-" + m.group(1) in recs else m.group(0), s)
    s = re.sub(r"\bUW-\d{8}-([a-z0-9]{4})\b", lambda m: B.ref(hid(m.group(1)), m.group(0)) if m.group(1) in order else m.group(0), s)
    return f'<div class="md">{s}</div>'

hub_body = {}
for h in hubs:
    i = h[0]; parts = []
    n0 = next((n for n in new_ucs if n["id"] == i), None)
    trig = triggers.get(i, {}).get("text") or (n0 or {}).get("trigger")
    if trig:
        trig = re.sub(r"^Trigger:\s*", "", trig)
        parts.append(f'<div class="uc-trig"><b>Trigger</b> {link_text(trig)}</div>')
    adds = [c for c in uc_changes if c["use_case"] == i]
    if adds:
        rows = "".join(f'<li><b>{E(c["where"])} {E(c["key"])}</b> {link_text(c["text"])}</li>'
                       for c in sorted(adds, key=lambda c: (["step", "extension", "variation"].index(c["where"]) if c["where"] in ("step", "extension", "variation") else 3, c["key"])))
        parts.append(f'<h4 class="held-h">From the dissolved features ({len(adds)})</h4><ul class="uc-adds">{rows}</ul>')
    n = next((n for n in new_ucs if n["id"] == i), None)
    if n:
        parts.append(f'<p class="note">New in the reshaping. Primary actor: {E(n.get("primary_actor", ""))}.</p>'
                     + '<div class="md">' + "\n".join(link_text(x) for x in n.get("steps", []))
                     + ("\n\nExtensions\n" + "\n".join(link_text(x) for x in n.get("extensions", [])) if n.get("extensions") else "") + "</div>"
                     + covers(n.get("covers", [])))
    if i in T.SEC:
        parts.append('<details><summary>The draft\'s text, with its feature citations rewritten</summary>' + md(rewrite_draft(T.SEC[i])) + "</details>")
    if h[4]:
        parts.append("<details><summary>Stone's record as it stands</summary>" + B.uw_block(h[4]) + "</details>")
    hub_body[hid(i)] = "".join(parts)

G_hubs = []
for i, title, lvl, cand, code in hubs:
    sub = T.LEVEL[lvl] + (" · candidate" if cand else f" · {code}" if code else " · decided")
    if i.startswith("UC-NEW"):
        sub = T.LEVEL[lvl] + " · new, candidate"
    G_hubs.append((hid(i), title, sub, lvl, cand))
G_calls = [(hid(a), hid(b), lab, d) for a, b, lab, d in calls if a in order and b in order]
G_recs = {}
B.CODE2NODE.clear()
for r, v in recs.items():
    lab = title_of(r) if v["kind"] == "UL" else f"{r} {title_of(r)}"
    G_recs[rid(r)] = dict(kind=v["kind"], title=title_of(r), label=lab, meta=(r if v["kind"] != "UL" else B.rec_head(B.rec_file(ULDIR, r[3:]))[0]),
                          body=render(r), cites=cites[r])

MIN = 4
if __name__ == "__main__":
    html_, data, stats = G.build(P, G_hubs, G_calls, G_recs, hub_body, hid("S"), "reshape-data.json",
                                 "Stone reshaped: use cases with every call, and the rules, types, formats and messages four or more of them cite", toggle=True, min_shared=MIN)
    # record-to-record links as chips
    for r in G_recs:
        k = r[len(P) + 3:]
        extra = [(rid(u), "uses", "uses") for u in sorted(uses.get(k, [])) if rid(u) in G_recs] + \
                [(rid(u), "used by", "used by") for u in sorted(used_by.get(k, [])) if rid(u) in G_recs]
        if r in data and "con" in data[r]:
            data[r]["con"] = data[r]["con"] + [list(x) for x in extra]
    (H / "ex-reshape.html").write_text(html_)
    (H / "reshape-data.json").write_text(json.dumps(data))
    kinds = {}
    for r, v in recs.items():
        kinds[v["kind"]] = kinds.get(v["kind"], 0) + 1
    total = sum(len([k for k in a["mapping"]]) for a in AG.values())
    lo = sum(1 for k, v in mapping.items() if any(x == "leftover" for x in v))
    summ = dict(agents=list(AG), kinds=kinds, hubs=len(G_hubs), new_ucs=len(new_ucs), uc_changes=len(uc_changes), mapped=total,
                leftover_items=len(leftovers), orphans=orphans, stats=stats)
    (H / "reshape-summary.json").write_text(json.dumps(dict(summ, leftovers=leftovers, candidates=candidates, notes=notes), indent=1))
    print(json.dumps(summ))
