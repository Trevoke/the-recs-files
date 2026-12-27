---
carried-out: false
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. service/deps is in place, and RECS_RELATE_BIN, exported, names the relate of the main checkout, by its absolute path. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. See what is owed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`, `IO-210: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`: `git grep -cE '\b(UI-(96|119|149)|IO-(126|156|157|158|160|161|162|164|165|167|169|170|171|185))\b' -- service recs_db packaging skills docs/reification-skills-map.csv` names each file that cites a record TRF-268 or TRF-269 superseded.

2. Move each to its successor, which has every section it had under the same key, and the new title of UI-161: `block 2 >$P/sweep.py; python3 $P/sweep.py` says nothing. The command of step 1 then names no file, and `git diff --stat` as many insertions as deletions.

       import re, subprocess
       new = dict(zip('UI-96 UI-119 UI-149 IO-126 IO-156 IO-157 IO-158 IO-160 IO-161 IO-162 IO-164 IO-165 IO-167 IO-169 IO-170 IO-171 IO-185'.split(),
                      'UI-159 UI-160 UI-161 IO-199 IO-200 IO-201 IO-202 IO-203 IO-204 IO-205 IO-206 IO-207 IO-208 IO-209 IO-210 IO-211 IO-212'.split()))
       old = re.compile(r'\b(' + '|'.join(new) + r')\b')
       paths = subprocess.run('git ls-files service recs_db packaging skills/skill-flow.dot docs/reification-skills-map.csv', shell=True, capture_output=True, text=True, check=True).stdout.split()
       for path in paths:
           try:
               text = open(path, encoding='utf-8', newline='').read()
           except UnicodeDecodeError:
               continue
           swept = re.sub(r'(\bUI-161\b[^:\n]*: )The reply that lists each edge to a record that no longer stands', r'\1The reply that says what a check of the citations finds', old.sub(lambda m: new[m[1]], text))
           if swept != text:
               open(path, 'w', encoding='utf-8', newline='').write(swept)

3. See that each row of the map on a successor names a record that stands and a section it has: `block 3 >$P/rows.sh; bash $P/rows.sh` says nothing.

       map=docs/reification-skills-map.csv main=/home/stag/src/workbench/recs-files-relatedb/recs_db
       grep -E '^(UI-(159|160|161)|IO-(199|20[0-9]|21[0-2])),' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd $main && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || grep -q "^Section $key: " $P/$record || echo "$record has no $key"
       done
       sort $map | uniq -d

4. See that only citations changed: `(cd recs_db && mix test)` and `(cd service && mix test)` give no failure.

5. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 5 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add service recs_db packaging skills/skill-flow.dot docs/reification-skills-map.csv
       git commit -q -m "The records of TRF-268 and TRF-269 are cited as they stand" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: the sections of the records, epic 2, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
