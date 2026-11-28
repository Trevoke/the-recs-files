import sys, glob
for p in glob.glob("/home/stag/src/workbench/recs-files-relatedb/.venv/lib/python*/site-packages"):
    sys.path.insert(0, p)
import relate
