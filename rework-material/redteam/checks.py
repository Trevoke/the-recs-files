import relate, sys, re, collections
db = relate.connect(sys.argv[1]); c = db.cursor()
def q(s): c.execute(s); return c.fetchall()
ucs = {r['id']: r for r in q("MATCH (u:UseCase) RETURN u.id AS id, u.title AS title")}
title2id = {r['title']: r['id'] for r in ucs.values()}
keys = collections.defaultdict(set)
for r in q("MATCH (s:Step) RETURN s.use_case AS u, s.key AS k"): keys[r['u']].add(('step',r['k']))
for r in q("MATCH (e:Extension) RETURN e.use_case AS u, e.key AS k"): keys[r['u']].add(('ext',r['k']))
steps = q("MATCH (s:Step) RETURN s.uid AS uid, s.use_case AS u, s.key AS k, s.text AS t")
exts = q("MATCH (e:Extension) RETURN e.uid AS uid, e.use_case AS u, e.key AS k, e.condition AS c, e.text AS t")
# 1. dangling cross-references "<Title> <key>"
print("## dangling cross-use-case step/extension references")
for r in steps+exts:
    for title, uid in title2id.items():
        for m in re.finditer(re.escape(title)+r" (\d+[a-z]?\d*)\b", r['t'] or ''):
            k = m.group(1)
            if ('step',k) not in keys[uid] and ('ext',k) not in keys[uid]:
                print(" ", r['uid'], "->", title, k)
print("## 'step N' references beyond own steps")
for r in steps+exts:
    for m in re.finditer(r"\bstep (\d+)\b", r['t'] or ''):
        if ('step', m.group(1)) not in keys[r['u']]: print(" ", r['uid'], m.group(0))
# 2. step subjects
actors = ('Stone','Operator','Planner','Guardian','Reviewer','The release','Each','The machine','The planner','In a job','At each','Before','Future','The job','It ','The plan','The workcell','Interrupted')
print("## step first words")
cnt = collections.Counter((r['t'] or '').split(' ')[0] for r in steps); print(" ", cnt.most_common())
# 3. check vs validate
print("## steps/extension handling using 'checks'")
for r in steps+exts:
    if re.search(r"\bchecks?\b", r['t'] or ''): print(" ", r['uid'], "|", re.search(r".{0,40}\bchecks?\b.{0,40}", r['t']).group(0))
print("## 'validates' count", sum(1 for r in steps+exts if 'validates' in (r['t'] or '')))
# 4. plan-language syntax in steps
print("## steps quoting plan-language syntax (#: or ~...~ or JSON)")
n=0
for r in steps:
    if re.search(r"#:|~[^~]+~|\(define-|\[\(", r['t'] or ''): n+=1; print(" ", r['uid'], "|", re.findall(r"#:[\w-]+|~[^~]+~|\(define-[\w-]+|\[\(.*?\]", r['t'])[:4])
print("  total", n, "of", len(steps))
# 5. step length
L = sorted(len((r['t'] or '').split()) for r in steps); print("## step word counts median", L[len(L)//2], "max", L[-1], ">40 words:", sum(1 for x in L if x>40))
L2 = sorted(len((r['t'] or '').split()) for r in exts); print("## ext word counts median", L2[len(L2)//2], "max", L2[-1], ">60:", sum(1 for x in L2 if x>60))
# 6. if-statements in steps
print("## steps containing ' if ' / 'where '")
for r in steps:
    if re.search(r"\b(if|where|unless|otherwise)\b", r['t'] or '', re.I): print(" ", r['uid'], "|", re.search(r".{0,30}\b(if|where|unless|otherwise)\b.{0,40}", r['t'], re.I).group(0))
# 7. extension endings
print("## extension endings")
cats = collections.Counter(); unended=[]
for r in exts:
    t = (r['t'] or '').lower()
    if re.search(r"rejoin|back to|returns to|then step|carries on|goes on|continues|on to step", t): cats['rejoin']+=1
    elif re.search(r"ends in failure|fails the job|refuse|refused|not expressible|faults|raises|ends the release|ends with|use case ends|the release ends", t): cats['failure/refusal']+=1
    elif re.search(r"\(([A-Z][a-z].*?)\)|: [A-Z][a-z]+ a ", r['t'] or ''): cats['sub use case / pointer']+=1
    else: cats['unstated']+=1; unended.append(r['uid'])
print(" ", dict(cats)); print("  unstated:", unended)
