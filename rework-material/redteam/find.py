import sys, re
path = sys.argv[1]; pages = open(path, encoding='utf-8', errors='replace').read().split('\f')
norm = lambda s: re.sub(r'\s+', ' ', s).lower()
for phrase in sys.argv[2:]:
    hits = [i+1 for i,p in enumerate(pages) if norm(phrase) in norm(p)]
    out = []
    for h in hits:
        # printed page number: a lone number line near top/bottom
        nums = re.findall(r'^\s*(\d{1,3})\s*$', pages[h-1], re.M)
        out.append(f"pdfpage {h} printed {nums[:2]}")
    print(f"{phrase[:60]!r}: {out or 'NOT FOUND'}")
