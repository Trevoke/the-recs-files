"""Turn the generator's in-memory graph into a clean model of a working system of records.

Output: model.json beside this file (use cases with their steps, extensions and variations;
records; edges), and idmap.json (the generator's record ids -> the ids used in the database).
"""
import collections, glob, json, pathlib, re
import gen

G = gen.G4
T = gen.T
HERE = pathlib.Path(__file__).parent
STONE = pathlib.Path("/home/stag/src/projects/stone/docs")

# ------------------------------------------------------------------ names and ids
def slug(t):
    return re.sub(r"[^a-z0-9]+", "-", t.lower().replace("'", "")).strip("-")

HUB_TITLE = {h[0]: h[1].replace(" [candidate]", "").strip() for h in G.hubs}
HUB_LEVEL = {h[0]: T.LEVEL.get(h[2], h[2]) for h in G.hubs}
HUB_CODE = {h[4]: h[0] for h in G.hubs if h[4]}
UC_ID = {h: slug(t) for h, t in HUB_TITLE.items()}

UW_TITLE = {}
for f in glob.glob(str(STONE / "user-workflows" / "*.org")):
    m = re.match(r"\* UW-\d{8}-(\w{4}) (.*)", open(f).readline())
    UW_TITLE[m.group(1)] = m.group(2).strip()
F_CODES = {re.match(r"f-\d{8}-(\w{4})-", pathlib.Path(f).name).group(1)
           for f in glob.glob(str(STONE / "features" / "*.org"))}
UL_TITLE = {}
for f in glob.glob(str(STONE / "ubiquitous-language" / "*.org")):
    m = re.match(r"\* (UL-\d{8}-\w{4}) (.*)", open(f).readline())
    if m:
        UL_TITLE[m.group(1)] = m.group(2).strip()

# record ids: resolve retired ids, then renumber without the drafting agent's letter
AGENT_ORDER = "ABCDJ"
def new_rid(r):
    m = re.match(r"(BR|DD|IO)-([A-Z])(\d+)$", r)
    if not m:
        return r
    return f"{m.group(1)}-{AGENT_ORDER.index(m.group(2)) * 100 + int(m.group(3))}"
RID = {r: new_rid(r) for r in G.recs}
assert len(set(RID.values())) == len(RID)
def resolve(r):
    r = G.ALIAS.get(r, r)
    return RID.get(r)

ID_RE = re.compile(r"\b(BR-[A-D]\d+|DD-[A-DJ]\d+|IO-[A-DJ]\d+|PERF-\d+|UI-[a-z0-9]{4}|UC-NEW-[A-D]\d+)\b")
NEW_ID_RE = re.compile(r"\b(BR-\d+|DD-\d+|IO-\d+|PERF-\d+|UI-[a-z0-9]{4})\b")
SEC_TAIL = r"((?:\s*§\d+(?:\s*(?:to|–)\s*§\d+)?(?:,\s*(?:and\s+)?§\d+(?:\s*(?:to|–)\s*§\d+)?)*)?)"

def mapped(code, secs_txt):
    """New record ids carrying a feature's sections."""
    if code not in G.FEAT:
        return []
    out = G.mapped(G.FEAT[code], T.secnums(secs_txt or ""))
    return list(dict.fromkeys(x for x in (resolve(i) for i in out) if x))

UC_NEW_TITLE = {n["id"]: n["title"].replace(" [candidate]", "").strip() for n in G.new_ucs}

# ------------------------------------------------------------------ text cleaning
def clean_parens(s):
    def one(m):
        inner = m.group(1)
        items = [i.strip() for i in inner.split(";")]
        items = [i for i in items if i and not re.fullmatch(r"[\s,;.:–-]*", i)]
        idlist = lambda i: re.fullmatch(r"(?:(?:BR|DD|IO|PERF)-\d+|UI-[a-z0-9]{4})(?:\s*,\s*(?:(?:BR|DD|IO|PERF)-\d+|UI-[a-z0-9]{4}))*", i)
        if items and all(idlist(i) for i in items):
            ids = list(dict.fromkeys(x.strip() for i in items for x in i.split(",")))
            return "(" + ", ".join(ids) + ")"
        out = []
        for i in items:
            if idlist(i):
                i = ", ".join(dict.fromkeys(x.strip() for x in i.split(",")))
            i = re.sub(r"^(?:,\s*)+|(?:\s*,)+$", "", i).strip()
            if i:
                out.append(i)
        return "(" + "; ".join(out) + ")" if out else "\x00"
    prev = None
    while prev != s:
        prev = s
        s = re.sub(r"\(([^()]*)\)", one, s)
        s = s.replace("(", "\x01").replace(")", "\x02") if False else s
        break
    s = re.sub(r"\s*\x00", "", s)
    return s

def clean(s, old=False):
    if not s:
        return s
    s = re.sub(r"\s*No extension of \w+ holds this case today\.", "", s)
    s = re.sub(r",\s*cut down to its steps \d+ to \d+", "", s)
    s = re.sub(r"\s*\(`?vision\.org`?[^()]*\)", "", s)
    s = re.sub(r"\s*\([^()]*agent [A-Z]'s\)", "", s)
    s = re.sub(r"\s*Owed:.*?reshaping\.(\s*Its example waits for it:.*$)?", "", s)
    s = re.sub(r"[^.;]*NOT IN RECORDS[^.]*(\([^()]*\))?[^.]*\.?", "", s)
    s = re.sub(r";?\s*cites these in place of .*$", "", s)
    s = re.sub(r",?\s*in place of (?:F-\d{8}-\w{4}(?:\s*§\d+(?:,\s*§\d+)*)?|[^.;,]*)", "", s)
    # org links -> their description's identifier
    def link(m):
        d = m.group(1)
        mm = re.match(r"((?:F|MSG)-\d{8}-\w{4}" + SEC_TAIL + r"):", d)
        if mm:
            return mm.group(1)
        return d
    s = re.sub(r"\[\[[^\]]*\]\[([^\]]*)\]\]", link, s)
    s = re.sub(r"`?\[candidate\]`?", "", s)
    s = re.sub(r"\s+per the workflow", "", s)
    s = re.sub(r";?\s*OPEN; see 3\.\d", "", s)
    s = re.sub(r"\s*\(3\.\d\)", "", s)
    s = re.sub(r"\s*\bsee 3\.\d\b", "", s)
    # user workflow references -> the use case's title, or nothing
    def uw(m):
        code = m.group(1)
        return HUB_TITLE[HUB_CODE[code]] if code in HUB_CODE else ""
    s = re.sub(r"`?UW-\d{8}-(\w{4})(?::\s*(?:" + "|".join(re.escape(t) for t in UW_TITLE.values()) + r"))?`?", uw, s)
    # term references: dropped (terms are found by full-text search)
    s = re.sub(r"`?UL-\d{8}-\w{4}(?::\s*(?:" + "|".join(re.escape(t) for t in UL_TITLE.values()) + r"))?`?", "", s)
    # features -> the records that carry them
    s = re.sub(r"F-\d{8}-(\w{4})" + SEC_TAIL, lambda m: ", ".join(mapped(m.group(1), m.group(2))), s)
    s = re.sub(r"(?<![-\w])(" + "|".join(F_CODES) + r")((?:'s)?\s+§\d+(?:\s*(?:to|–)\s*§\d+)?(?:,\s*§\d+(?:\s*(?:to|–)\s*§\d+)?)*)(?:'s)?",
               lambda m: ", ".join(mapped(m.group(1), m.group(2))), s)
    s = re.sub(r"`?MSG-\d{8}-(\w{4})`?", r"UI-\1", s)
    # short user-workflow codes: with a step key they point at the old record (dropped); alone they name the use case
    codes = "|".join(re.escape(c) for c in UW_TITLE)
    s = re.sub(r"\((" + codes + r")'s (?:field|`:ACTOR:`)\)", "", s)
    def coded(m):
        c = m.group(1)
        if old or c not in HUB_CODE and c not in HUB_TITLE:
            return ""
        return HUB_TITLE[HUB_CODE.get(c, c)] + " " + m.group(2)
    s = re.sub(r"(?<![-\w])(" + codes + "|" + "|".join(h for h in HUB_TITLE if h not in HUB_CODE and len(h) > 1) + r")(?:'s)?\s+((?:steps?\s+|extensions?\s+)?(?:\*?[0-9][\w–\-]*|\*[a-z])(?:(?:\s*(?:to|and|–)\s*|,\s*)[0-9][\w]*)*)(?![-\w])", coded, s)
    s = re.sub(r"\(\s*:[^()]*\)", "", s)
    s = re.sub(r"(?<![-\w])(" + codes + r")(?![-\w])", lambda m: HUB_TITLE[HUB_CODE[m.group(1)]] if m.group(1) in HUB_CODE else "", s)
    # use cases named by their working name inside a parenthesis, and new use cases by id
    def hubname(m):
        items = [i.strip() for i in m.group(1).split(";")]
        items = [HUB_TITLE[i] if i in HUB_TITLE and not i in HUB_CODE else i for i in items]
        return "(" + "; ".join(items) + ")"
    s = re.sub(r"\(([^()]*)\)", hubname, s)
    s = re.sub(r"UC-NEW-[A-D]\d+(?:\s+(\w+))?", lambda m: UC_NEW_TITLE.get(m.group(0).split()[0], "") + ((" " + m.group(1)) if m.group(1) else ""), s)
    # retired and lettered record ids
    s = ID_RE.sub(lambda m: resolve(m.group(1)) or m.group(1), s)
    # duplicate titles left beside each other ("Interrupt a release (Interrupt a release)")
    for t in list(HUB_TITLE.values()) + list(UC_NEW_TITLE.values()):
        s = s.replace(f"{t} ({t})", t).replace(f"{t} − ", f"{t}; ").replace(f"{t} −", t).replace(f"{t} +", t).replace(f"{t} !", t)
    s = re.sub(r"\s+[!+−](?=[\s;),.]|$)", "", s)
    s = clean_parens(s)
    s = s.replace("`", "") if False else s
    s = re.sub(r"\(\s*[;,]\s*", "(", s)
    s = re.sub(r"\s*[;,]\s*\)", ")", s)
    s = re.sub(r"\(\s*\)", "", s)
    s = re.sub(r"[ \t]+([.,;:])", r"\1", s)
    s = re.sub(r";\s*;", ";", s)
    s = re.sub(r"([.:;,])\1+", r"\1", s)
    s = re.sub(r"[ \t]{2,}", " ", s)
    s = re.sub(r":\s*\.", ".", s)
    for t in list(HUB_TITLE.values()) + list(UC_NEW_TITLE.values()):
        s = re.sub(re.escape(t) + r"\s*\(" + re.escape(t) + r"\)", t, s)
    s = re.sub(r"\bas at(?=[.;,)])", "as at any release", s) if False else s
    s = re.sub(r"\s+as(?: at)?(?=[.;,)]|\s*\()", "", s)
    s = re.sub(r"\(\s*\)", "", s)
    s = re.sub(r"[ \t]+([.,;:])", r"\1", s)
    return s.strip()

def cited(s):
    return list(dict.fromkeys(NEW_ID_RE.findall(s or "")))

# ------------------------------------------------------------------ keys and order
def key_order(where, key):
    w = {"step": 0, "extension": 1, "variation": 2}[where]
    k = str(key)
    star = k.startswith("*")
    parts = re.findall(r"\d+|[a-z]+|[*–\-]", k)
    norm = []
    for p in parts:
        if p.isdigit():
            norm.append((0, int(p), ""))
        elif p in "*–-":
            continue
        else:
            norm.append((1, 0, p))
    return (w, 1 if star else 0, norm)

# ------------------------------------------------------------------ the use case's own fields and items
FIELD = {"Context of use": "context_of_use", "Scope": "scope", "Primary actor": "primary_actor",
         "Stakeholders & interests": "stakeholders", "Precondition": "precondition", "Trigger": "trigger",
         "Minimal guarantee": "minimal_guarantee", "Success guarantee": "success_guarantee"}
ITEM_RE = re.compile(r"^\s*(?:- )?((?:\*|[0-9]+)[a-z0-9–\-]*)\.\s+(.*)$")

def first_sentence(s):
    m = re.match(r"(.+?[.!?])(\s+[A-Z`(]|$)", s)
    return m.group(1) if m else s

def split_ext(text):
    if " :: " in text:
        c, a = text.split(" :: ", 1)
        return c.strip(), a.strip()
    m = re.match(r"^(.*?[^:]):\s+(.*)$", text)
    if m and len(m.group(1)) < 260:
        return m.group(1).strip(), m.group(2).strip()
    return None, text

def parse_draft(h, txt):
    """A fully dressed draft: its fields, notes, and items as (where, key, raw text)."""
    uc, items, notes = {}, [], []
    if h == "consult":
        txt = txt[txt.index("**Sketch of it"):]
    section, cur_field = None, None
    for ln in txt.splitlines():
        if not ln.strip() or ln.startswith("###"):
            continue
        if ln.startswith("**Main success"):
            section = "step"; continue
        if ln.startswith("**Extensions"):
            section = "extension"; continue
        if ln.startswith("**Technology"):
            section = "variation"; continue
        if ln.startswith("**"):
            section = None; cur_field = None; continue
        fm = re.match(r"^- \*\*([^*:]+?):?\*\*:?\s*(?:\([^)]*\):?\s*)?(.*)$", ln)
        if fm and section is None:
            name = fm.group(1).strip()
            cur_field = FIELD.get(name)
            val = fm.group(2).strip()
            if cur_field and val and not val.startswith("NOT IN RECORDS"):
                if cur_field == "stakeholders":
                    uc.setdefault("stakeholders", []).append(val)
                else:
                    uc[cur_field] = val
            continue
        if re.match(r"^\s+- ", ln) and section is None and cur_field == "stakeholders":
            v = ln.strip()[2:]
            if "NOT IN RECORDS" not in v:
                uc.setdefault("stakeholders", []).append(v)
            continue
        if section is None and h == "consult" and ln.startswith("Consult a resident planner"):
            continue
        im = ITEM_RE.match(ln)
        if section in ("step", "extension") or (h == "consult" and im):
            if im:
                k = im.group(1)
                w = "step" if re.fullmatch(r"\d+", k) and not ln.lstrip().startswith("- ") else "extension"
                items.append((w, k, im.group(2)))
            elif section == "step" and ln.startswith("Steps ") and h == "S":
                notes.append(ln.strip())
            continue
        if section == "variation":
            vm = re.match(r"^- ([0-9–]+):\s*(.*)$", ln)
            if vm:
                items.append(("variation", vm.group(1), vm.group(2)))
            continue
    return uc, items, notes

def parse_org_uw(code):
    path = glob.glob(str(STONE / "user-workflows" / f"*-{code}-*.org"))[0]
    lines = open(path).read().splitlines()
    uc, items, opens, section = {}, [], [], None
    for ln in lines:
        m = re.match(r"^:(LEVEL|ACTOR):\s*(.*)$", ln)
        if m:
            if m.group(1) == "ACTOR":
                uc["primary_actor"] = m.group(2).strip()
            continue
        if ln.startswith("** Main success"):
            section = "step"; continue
        if ln.startswith("** Extensions"):
            section = "extension"; continue
        if ln.startswith("** Open"):
            section = "open"; continue
        if ln.startswith("*"):
            continue
        fm = re.match(r"^- (Stakeholders & Interests|Precondition|Trigger|Success guarantee|Minimal guarantee) :: (.*)$", ln)
        if fm and section is None:
            f = {"Stakeholders & Interests": "stakeholders", "Precondition": "precondition", "Trigger": "trigger",
                 "Success guarantee": "success_guarantee", "Minimal guarantee": "minimal_guarantee"}[fm.group(1)]
            if f == "stakeholders":
                uc["stakeholders"] = [x.strip() for x in re.split(r";\s+and\s+|(?<=\.)\s+(?=[A-Z]\w+ —)", fm.group(2)) if x.strip()]
            else:
                uc[f] = fm.group(2)
            continue
        if section == "open":
            if ln.startswith("- "):
                opens.append(ln[2:])
            continue
        if section == "step":
            im = re.match(r"^(\d+)\.\s+(.*)$", ln)
            if im:
                items.append(("step", im.group(1), im.group(2)))
            elif items and ln.startswith("   "):
                items[-1] = (items[-1][0], items[-1][1], items[-1][2] + " " + ln.strip())
            continue
        if section == "extension":
            im = re.match(r"^- ((?:\*|[0-9]+)[a-z0-9–\-]*)\.\s+(.*)$", ln)
            if im:
                items.append(("extension", im.group(1), im.group(2)))
            elif items and ln.startswith("  "):
                items[-1] = (items[-1][0], items[-1][1], items[-1][2] + " " + ln.strip())
            continue
        if section is None and ln.strip() and not ln.startswith(":") and not ln.startswith("A sketch") and not ln.startswith("be written"):
            uc.setdefault("description", []).append(ln.strip())
    if "description" in uc:
        uc["description"] = " ".join(uc["description"])
    if opens:
        uc["open_questions"] = opens
    return uc, items

def f_refs(raw):
    raw = re.sub(r"\[\[[^\]]*\]\[([^\]]*)\]\]", lambda m: m.group(1), raw)
    out = []
    for m in re.finditer(r"F-\d{8}-(\w{4})" + SEC_TAIL, raw):
        for n in sorted(T.secnums(m.group(2))):
            out.append(f"F-{m.group(0)[2:11]}{m.group(1)} §{n}")
    return out

# ------------------------------------------------------------------ build use cases
MARK = re.compile(r"^\((added(?: to [^)]*)?|added, and [^)]*|unchanged(?: step)?|as drafted|extended)\)\s*")
use_cases, items_out, trace = [], [], []
changes_by = collections.defaultdict(list)
for c in G.uc_changes:
    changes_by[c["use_case"]].append(c)

for h in [x[0] for x in G.hubs]:
    uc = dict(id=UC_ID[h], title=HUB_TITLE[h], goal_level=HUB_LEVEL[h])
    base, notes = [], []
    n0 = next((n for n in G.new_ucs if n["id"] == h), None)
    if h in T.SEC:
        f, base, notes = parse_draft(h, T.SEC[h])
        uc.update(f)
    elif h in HUB_CODE.values() and next(x for x in G.hubs if x[0] == h)[4]:
        f, base = parse_org_uw(next(x for x in G.hubs if x[0] == h)[4])
        uc.update(f)
    if n0:
        uc["primary_actor"] = n0.get("primary_actor")
        if n0.get("trigger"):
            uc["trigger"] = n0["trigger"]
        for ln in n0.get("steps", []):
            m = ITEM_RE.match(ln); base.append(("step", m.group(1), m.group(2)))
        for ln in n0.get("extensions", []):
            m = ITEM_RE.match(ln); base.append(("extension", m.group(1), m.group(2)))
    if h in G.triggers:
        uc["trigger"] = re.sub(r"^Trigger:\s*", "", G.triggers[h]["text"])
    if notes:
        uc["notes"] = notes

    # merge: base items, then the changes made to them
    old_base = h in T.SEC or h in HUB_CODE.values()
    cur = collections.OrderedDict()
    def put(where, key, text, old, cites=(), slot=None):
        it = dict(where=where, key=str(key), main=text, old=old, adds=[], cites=list(cites), note=None, origin="base" if old else "change")
        cur[slot or (where, str(key))] = it
        return it
    for w, k, t in base:
        if w == "variation":
            n = len([x for x in cur if x[0] == w and cur[x]["key"] == k])
            put(w, k, t, old_base, slot=(w, f"{k}#{n}"))["refs"] = f_refs(t)
        else:
            put(w, k, t, old_base)["refs"] = f_refs(t)
    ch = changes_by.get(h, [])
    ch_keys = {(c["where"], str(c["key"])) for c in ch}
    # a base extension whose features the reshaping placed at another extension of this use case has moved there
    for (w, k), it in list(cur.items()):
        if it["origin"] != "base" or not it.get("refs") or w != "extension":
            continue
        targets = set()
        for r in it["refs"]:
            for x in G.mapping.get(r, []):
                if x.startswith(f"uc:{h} "):
                    targets.add(x.split(" ", 1)[1])
        targets = {t for t in targets if re.search(r"[a-z]", t) and not t.startswith("variation")}
        if targets and it["key"] not in targets and any(("extension", t) in ch_keys for t in targets):
            trace.append(("moved", h, w, it["key"], sorted(targets)))
            del cur[(w, k)]
    var_seen = collections.Counter()
    for c in ch:
        w, k, text = c["where"], str(c["key"]), c["text"]
        if w == "minimal guarantee":
            uc["minimal_guarantee"] = text; continue
        m = MARK.match(text)
        mark = m.group(1) if m else None
        body = MARK.sub("", text)
        cites = c.get("cites", [])
        if w == "variation":
            # the reshaping restates a step's variations: they replace the draft's
            i = var_seen[k]; var_seen[k] += 1
            if i == 0:
                for kk in [x for x in cur if x[0] == "variation" and cur[x]["key"] == k and cur[x]["origin"] == "base"]:
                    trace.append(("variation replaced", h, k, cur[kk]["main"][:60])); del cur[kk]
            put(w, k, body, False, cites, slot=(w, f"{k}#c{i}"))
            continue
        ex = cur.get((w, k))
        if mark and mark.startswith("unchanged"):
            if ex:
                ex["cites"] += cites
                if not re.match(r"^(relies on|cites)\b", body):
                    ex["note"] = ((ex["note"] + " ") if ex.get("note") else "") + body
                trace.append(("annotated", h, w, k))
            else:
                put(w, k, body, False, cites)
            continue
        if mark == "as drafted" and body.startswith("now names"):
            if ex:
                ex["cites"] += cites
                ex["note"] = body[4:]
            continue
        if (mark and mark.startswith("added")) or body.startswith("…;") or body.startswith("...;"):
            cont = not mark
            body = re.sub(r"^(…|\.\.\.);\s*", "", body)
            if ex:
                ex["adds"].append((body, cont)); ex["cites"] += cites
                trace.append(("added", h, w, k))
            else:
                put(w, k, body, False, cites)
            continue
        if ex and ex["origin"] == "change" and ex.get("by") != c.get("agent"):
            # a second agent's statement at one key stands beside the first
            n = len([x for x in cur if x[0] == w and cur[x]["key"] == k])
            put(w, k, body, False, cites, slot=(w, f"{k}#{n}"))["by"] = c.get("agent")
            trace.append(("second statement", h, w, k))
            continue
        if ex:
            trace.append(("replaced", h, w, k, ex["main"][:60]))
            ex.update(main=body, old=False, origin="change", by=c.get("agent")); ex["cites"] += cites
        else:
            put(w, k, body, False, cites)["by"] = c.get("agent")

    # clean and emit
    for f in ("context_of_use", "scope", "primary_actor", "precondition", "trigger", "minimal_guarantee", "success_guarantee", "description"):
        if uc.get(f):
            uc[f] = clean(uc[f], old=old_base and not (f == "trigger" and h in G.triggers) and f != "minimal_guarantee") or None
            if uc[f] and h in T.SEC and f in ("primary_actor", "precondition", "trigger"):
                uc[f] = first_sentence(uc[f])
    for f in ("stakeholders", "notes", "open_questions"):
        if uc.get(f):
            uc[f] = [x for x in (clean(v, old=old_base) for v in uc[f]) if x]
    uc = {k: v for k, v in uc.items() if v}
    uc["field_cites"] = {f: cited(uc[f]) for f in ("context_of_use", "precondition", "minimal_guarantee", "success_guarantee") if uc.get(f) and cited(uc[f])}
    uc["field_cites"].update({f: cited(" ".join(uc[f])) for f in ("stakeholders", "notes") if uc.get(f) and cited(" ".join(uc[f]))})
    uc["trigger_cites"] = cited(uc.get("trigger"))
    if h in G.triggers:
        uc["trigger_cites"] = list(dict.fromkeys(uc["trigger_cites"] + [x for x in (resolve(i) for i in G.triggers[h].get("cites", [])) if x]))
    lst = sorted(cur.values(), key=lambda it: key_order(it["where"], it["key"]))
    for o, it in enumerate(lst):
        text = clean(it["main"], old=it["old"])
        for a, cont in it["adds"]:
            a = clean(a)
            if cont:
                text = text.rstrip(".") + "; " + a
            else:
                text = text.rstrip() + (" " if text.rstrip().endswith((".", ":")) else ". ") + a
        cond = split_ext(clean(it["main"], old=it["old"]))[0] if it["where"] == "extension" else None
        note = clean(it["note"]) if it.get("note") else None
        cs = list(dict.fromkeys(cited(text) + [x for x in (resolve(i) for i in it["cites"]) if x] + cited(note)))
        items_out.append(dict(use_case=uc["id"], where=it["where"], key=it["key"], order=o, text=text,
                              condition=cond, note=note, cites=cs))
    use_cases.append(uc)

# calls: the generator's, with the key at which the caller names the callee
calls = []
for a, b, lab, _d in G.calls:
    if a in UC_ID and b in UC_ID:
        calls.append(dict(caller=UC_ID[a], callee=UC_ID[b], at=lab))

# PERF and DD/IO cited_by: citations the generator adds outside the use cases' text
extra_cites = []
for r, v in G.recs.items():
    for c in v["src"].get("cited_by", []) or []:
        extra_cites.append((UC_ID[c["use_case"]], c.get("key", ""), RID[r]))

# ------------------------------------------------------------------ records
PROV_Q = {  # questions about how a record was drafted from its sources, not about the domain
    "BR-A1": [0], "BR-A3": [0], "BR-A11": [0], "BR-A13": [0], "BR-A14": [0], "BR-A16": [0], "BR-A19": [0], "BR-A21": [0],
    "BR-A26": [0], "BR-A27": [0], "BR-A28": [0], "BR-A36": [0], "BR-A38": [0], "BR-A40": [0], "BR-A41": [0], "BR-A42": [0],
    "BR-A43": [0], "BR-A46": [0], "BR-A47": [0], "BR-A24": [0],
    "BR-B1": [0, 1, 2, 3], "BR-B2": [0], "BR-B4": [1], "BR-B15": [0, 1], "BR-B20": [0], "BR-B22": [0], "BR-B23": [0], "BR-B24": [0],
    "BR-B28": [2], "DD-B2": [1], "DD-B3": [0], "DD-B4": [0], "DD-B5": [1], "DD-B7": [2], "IO-B2": [0],
    "BR-C11": [0], "BR-C14": [0], "BR-C19": [0], "BR-C26": [0], "BR-C30": [0], "BR-C35": [0], "DD-C1": [1], "DD-C4": [1],
    "BR-D1": [0, 2], "BR-D3": [0], "PERF-1": [0],
}
def clean_question(q):
    q = re.sub(r"^No example (?:in the feature|and no message of its own)\.\s*", "", q)
    q = re.sub(r"\s*\(the message cites ADR-\d{8}-\w{4}\)", "", q)
    q = re.sub(r",? but no requirement of these six features says so", "", q)
    q = re.sub(r"\s*(The two features use the one word differently|The feature gives none)\.", "", q)
    return clean(q)

def clean_code(t):
    """Lean and layouts: record ids resolved, feature and catalogue ids replaced; the code itself untouched."""
    if not t:
        return t
    t = re.sub(r"\s*\[candidate\]", "", t)
    t = t.replace("agent B's Address", "DD-B3's Address")
    t = re.sub(r"external(?::|,)\s*F-\d{8}-\w{4}" + SEC_TAIL, "external", t)
    t = re.sub(r"F-\d{8}-(\w{4})" + SEC_TAIL, lambda m: ", ".join(mapped(m.group(1), m.group(2))) or "external", t)
    t = re.sub(r"MSG-\d{8}-(\w{4})", r"UI-\1", t)
    return ID_RE.sub(lambda m: resolve(m.group(1)) or m.group(1), t)

def clean_example_title(t):
    t = re.sub(r"\s*\[constructed(?: from [^\]]*)?\]", "", t)
    t = re.sub(r"\s*\[contrast, from [^\]]*\]", " [contrast]", t)
    t = re.sub(r"\s*\(from MSG-\d{8}-\w{4}\)", "", t)
    return clean(t)

def clean_ui_notes(n):
    sents = re.split(r"(?<=[.])\s+(?=[A-Z])", n or "")
    keep = [s for s in sents if not re.search(r"MSG file|agent [A-Z]'s|Shared with agent", s)]
    s = " ".join(keep)
    s = s.replace("The variant these features draw: ", "").replace("Pairs used by these features:", "Pairs used:")
    return clean(s)

LABEL = {"BR": "BusinessRule", "DD": "DataDescription", "IO": "Format", "UI": "Message", "PERF": "PerformanceRequirement"}
records, examples, violations, uses_edges, describes_edges = [], [], [], [], []
for r, v in G.recs.items():
    s, k = v["src"], v["kind"]
    rec = dict(id=RID[r], kind=k, label=LABEL[k], title=clean(s["title"]))
    qs = [clean_question(q) for i, q in enumerate(s.get("questions") or []) if i not in PROV_Q.get(r, [])]
    if qs:
        rec["questions"] = [q for q in qs if q]
    if s.get("terms"):
        rec["terms"] = [f"{t}: {UL_TITLE[t]}" if t in UL_TITLE else t for t in s["terms"]]
    if k == "BR":
        rec["rule"] = clean(s["rule"])
    if k == "PERF":
        rec["requirement"] = clean(s["requirement"]); rec["measure"] = clean(s["measure"])
    if k == "DD":
        rec["reading"] = clean(s.get("reading"))
        rec["lean"] = clean_code(s.get("lean"))
        if s.get("source"):
            rec["code_locations"] = s["source"]
        for i, x in enumerate(s.get("violations") or []):
            violations.append(dict(id=f"{RID[r]}/v{i + 1}", record=RID[r], order=i, what=clean(x["what"]),
                                   reported_with=resolve(x["ui"]) if x.get("ui") else None))
    if k == "IO":
        rec["format"] = clean_code(s["format"])
        if s.get("describes") and resolve(s["describes"]):
            describes_edges.append((RID[r], resolve(s["describes"])))
    if k == "UI":
        rec["text"] = clean_code(s["text"])
        if s.get("notes"):
            rec["notes"] = clean_ui_notes(s["notes"])
    for i, e in enumerate(s.get("examples") or []):
        examples.append(dict(id=f"{RID[r]}/e{i + 1}", record=RID[r], order=i, title=clean_example_title(e["title"]),
                             given=[clean(x) for x in e.get("given", [])], when=[clean(x) for x in e.get("when", [])],
                             then=[clean(x) for x in e.get("then", [])]))
    for u in s.get("uses") or []:
        ru = resolve(u)
        if ru and ru != RID[r]:
            uses_edges.append((RID[r], ru))
    records.append(rec)
uses_edges = list(dict.fromkeys(uses_edges))

model = dict(use_cases=use_cases, items=items_out, calls=calls, extra_cites=extra_cites, records=records,
             examples=examples, violations=violations, uses=uses_edges, describes=describes_edges)
(HERE / "model.json").write_text(json.dumps(model, indent=1, ensure_ascii=False))
(HERE / "idmap.json").write_text(json.dumps(dict(records=RID, alias=G.ALIAS, use_cases=UC_ID), indent=1))
(HERE / "merge-trace.json").write_text(json.dumps(trace, indent=1, ensure_ascii=False))
if __name__ == "__main__":
    print(len(use_cases), "use cases;", len(items_out), "items", collections.Counter(i["where"] for i in items_out),
          ";", len(records), "records;", len(examples), "examples;", len(violations), "violations;", len(uses_edges), "uses;", len(describes_edges), "describes")
