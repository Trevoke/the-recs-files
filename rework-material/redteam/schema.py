import relate, sys
db = relate.connect(sys.argv[1])
print([x for x in dir(db) if not x.startswith('_')])
