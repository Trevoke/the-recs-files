"""Import the generator in memory, with every file write it makes at import disabled."""
import os, sys, pathlib
ART = "/tmp/claude-1000/-home-stag-src-workbench-recs-files-relatedb/a80ed164-94e7-4711-b96f-6ead5a018d97/scratchpad/artifact"
_wt, _wb = pathlib.Path.write_text, pathlib.Path.write_bytes
pathlib.Path.write_text = lambda self, *a, **k: None
pathlib.Path.write_bytes = lambda self, *a, **k: None
sys.dont_write_bytecode = True
sys.path.insert(0, ART)
_cwd = os.getcwd(); os.chdir(ART)
import build_graph4 as G4
os.chdir(_cwd)
T = G4.T
pathlib.Path.write_text, pathlib.Path.write_bytes = _wt, _wb
