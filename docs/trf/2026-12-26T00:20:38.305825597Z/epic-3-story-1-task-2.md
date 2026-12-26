---
carried-out: 440b211e2b70a2e31cfa1708b8b6f4960d8f14ed
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-3-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-243 §1c, §1c1, §1c1a: Send a proposal`, `UC-246 §var 6: Agree to a proposal` and `UC-247 §2b: Abandon a proposal`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       dir=skills/recs-writing-records
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $dir/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       lacks() { say "$([ -e $dir/$1 ] && /usr/bin/grep -cE -- "$2" $dir/$1)" 0 "$3"; }

       has SKILL.md 'Whatever you ask of recs-db, where it is called wrongly, a file it cannot read included, or the service cannot be reached or fails, give the record keeper its reply, and stop.' 'a wrong call and a failing service are answered once, for every call'
       say "$(/usr/bin/grep -o 'called wrongly' $dir/SKILL.md | wc -l)" 1 'and nowhere else'
       has SKILL.md 'before you send the file again, see whether' 'a file is not sent again blindly'
       has SKILL.md 'name the proposal to the record keeper, and do not send the file again' 'a proposal made is named, and not sent again'
       lacks SKILL.md 'recs-db supersede' 'one command sends every proposal'
       has SKILL.md 'whether its records are new, supersede others, or both' 'propose is said to take each kind of file'
       has SKILL.md 'Where the records store does not hold it, tell the record keeper so' 'an abandonment of a proposal the store does not hold is answered'
       has SKILL.md 'whatever proposal took it out of standing' 'check citations is said to give each edge to a record no longer standing'

2. What TRF-235 asks of skills/recs-writing-records/SKILL.md, and the command that sends a proposal. One line is added, 44; every line after it moves down by one, for `UC-243 §1, §1b1, §1c1, §1c1a, §2c1: Send a proposal`, `UC-244 §1a1, §1b1: Find what a proposal changes`, `UC-245 §1b1, §1c1: Validate that a record still stands`, `UC-246 §5d1, §5e1, §6, §var 6: Agree to a proposal`, `UC-247 §2a, §2b, §2c1, §2d1: Abandon a proposal`, `BR-264: A record change names only what the records store holds`, `IO-158: A proposal file` and `IO-167: A proposal as sent to the service`. From inferences 306 to 309. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 8 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       cat >$P/swap.py <<'PY'
       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       PY

       cat >$P/edit.py <<'PY'
       from swap import swap
       swap('skills/recs-writing-records/SKILL.md', [
           ("""`recs-db cited-by ID` for the records with an edge to one.
       """, """`recs-db cited-by ID` for the records with an edge to one. Whatever you ask of recs-db, where it is called wrongly, a file it cannot read included, or the service cannot be reached or fails, give the record keeper its reply, and stop.
       """),
           ("""then send it with `recs-db propose FILE`, or `recs-db supersede FILE` where its records supersede others.""",
            """then send it with `recs-db propose FILE`, whether its records are new, supersede others, or both."""),
           (""" what is wrong there, and stop. Where recs-db is called wrongly, a file it cannot read included, or the service cannot be reached or fails, give them recs-db's reply, and stop.
       """, """ what is wrong there, and stop.
       """),
           ("""one to a line; then draft again from step 3.
       """, """one to a line; then draft again from step 3.
          - The service could not be reached, or failed: before you send the file again, see whether the proposal was made, by its title and its source record in `recs-db proposals`, or, for a revision, whether what `recs-db proposal TRF-N --file PATH` writes holds what the file changes. Where it was, name the proposal to the record keeper, and do not send the file again.
       """),
           ("""Where recs-db refuses the file or is called wrongly, or the service cannot be reached or fails, stop.""",
            """Where recs-db refuses the file, stop; where the service failed, look first, as in step 8, before you send it again."""),
           ("""The proposal and every record it proposes are abandoned.
       """, """The proposal and every record it proposes are abandoned. Where the records store does not hold it, tell the record keeper so, with the business rule that refused it; where it was accepted or abandoned before, say which, and in which change.
       """),
           ("""an edge to a record the proposal superseded or retired (`recs-db check citations`, `recs-db cited-by ID`).""",
            """an edge to a record the proposal superseded or retired, as recs-db's reply gives them. `recs-db check citations` gives each edge of a standing record to a record that no longer stands, whatever proposal took it out of standing."""),
       ])
       PY
       python3 $P/edit.py

3. The sums of the file step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       0a5d0675291e65f93f8deb3a51d6ba17464e4637cb2180496c4b4ac475b434b0  skills/recs-writing-records/SKILL.md

4. The rows of the reification map for skills/recs-writing-records/SKILL.md, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once.

       cat >$P/rows.py <<'PY'
       MAP = 'docs/reification-skills-map.csv'
       def change(path, drop, turn, add):
           """drop: rows taken out; turn: each other row of the file, turned; add: rows put after the last row that begins no later"""
           rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
           for r in drop:
               rows.remove(r.split(','))
           rows = [turn(r) if r[2] == path else r for r in rows]
           for r in add:
               r = r.split(',')
               start = next(i for i, x in enumerate(rows) if x[2] == path)
               at = start
               while at < len(rows) and rows[at][2] == path and int(rows[at][3]) <= int(r[3]):
                   at += 1
               rows.insert(at, r)
           open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY

       cat >$P/map.py <<'PY'
       from rows import change
       SKILL = 'skills/recs-writing-records/SKILL.md'
       def turn(r):
           first, last = int(r[3]), int(r[4])
           if first >= 44:
               first, last = first + 1, last + 1
           elif (first, last) == (40, 43):
               last = 44
           return r[:3] + [str(first), str(last)]
       gone = [f'{x},{SKILL},{n},{n}' for n in (41, 62) for x in ('UC-243,1b1', 'UI-126,', 'UC-243,2c1', 'UI-146,')]
       new = [f'{x},{SKILL},16,16' for x in ('UC-243,1b1', 'UC-243,2c1', 'UC-244,1a1', 'UC-244,1b1', 'UC-245,1b1', 'UC-245,1c1', 'UC-246,5d1', 'UC-246,5e1', 'UC-247,2c1', 'UC-247,2d1', 'UI-126,', 'UI-146,')]
       new += [f'{x},{SKILL},44,44' for x in ('UC-243,1c1', 'UC-243,1c1a', 'UI-93,', 'IO-183,')]
       new += [f'UC-243,1c1,{SKILL},63,63']
       new += [f'{x},{SKILL},64,64' for x in ('UC-247,2a', 'UC-247,2b', 'BR-264,', 'UI-91,', 'UI-106,')]
       new += [f'{x},{SKILL},66,66' for x in ('UC-246,var 6', 'UI-149,')]
       change(SKILL, gone, turn, new)
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1456 alone; it asks the service for the record of each row, and can take some minutes, so run it with a long timeout. Then read each row step 4 adds beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-writing-records/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the file and the map together, for `UC-243 §1c, §1c1, §1c1a: Send a proposal` and `BR-264: A record change names only what the records store holds`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
