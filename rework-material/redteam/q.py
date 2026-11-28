import relate, sys, json
db = relate.connect(sys.argv[1])
c = db.cursor()
for q in sys.argv[2:]:
    print("##", q)
    try:
        c.execute(q)
        desc = [d[0] for d in (c.description or [])]
        print(desc)
        for r in c.fetchall(): print(r)
    except Exception as e: print("ERR", e)
