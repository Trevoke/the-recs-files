---
carried-out: ba77c91958a0b4ad07818b8e96bfae71bf2ab858
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-3, on the branch trf-2026-12-26-kickstart-story-3, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T16:04:07.290241907Z/epic-2-story-3-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-250 §8a, §10b, §10b2, §10b3: Start a system's records from its reification`, `UC-251 §1: Start the records service` and `UI-133: The reply the service gives when it refuses to start`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 10 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       has references/the-service.md 'Ask them for all it said' 'every line of a start that fails is asked for'
       has references/the-service.md 'where it names nothing to put right, show it to them and stop' 'a cause that names nothing to put right ends the work'
       has agents-seed.md 'ask them for all it said' 'AGENTS.md asks for every line too'
       has references/the-service.md 'where the service runs already, have the record keeper stop it and start it again' 'a place named while the service runs is taken up'
       has SKILL.md 'show them the lines that change, and wait' 'the lines that change are agreed to'
       has references/the-service.md "the root of the git worktree you write the system's files in, whose path you give them" 'the first start is made where the files are'
       has agents-seed.md 'the root of a git worktree of the repository' 'a later start is made in a git worktree'
       has references/the-service.md "RECS_STORE='/srv/library/store' recs-service" 'a path that holds a space is one value'
       has agents-seed.md 'absolute path in single quotes' 'and so in AGENTS.md'
       has references/the-service.md 'Before you ask for another place, run `recs-db since 1970-01-01T00:00:00.000000000Z` and `recs-db proposals`' 'the record keeper sees whose records answer'

2. What the review of task 2 found: references/the-service.md, step 7 of skills/recs-kickstart/SKILL.md, and the lines of agents-seed.md on the start, for `UI-133: The reply the service gives when it refuses to start`, `UC-250 §8a, §8a1, §10, §10b1, §10b2, §10b3: Start a system's records from its reification`, `UC-251 §1: Start the records service`, `BR-252 §1: The records service starts only where its records store's folder is named`, `BR-254 §1: RECS_STORE names another folder for the records store`, `BR-256 §4: However the service ends, nothing it started still holds its records store`, `BR-259: A committed file names another place for a system's service`, `UI-130: The reply that names each record standing at one version and not the other` and `UI-93: The reply that lists the open proposals`. From inferences 399 to 401. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 10 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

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
       swap('skills/recs-kickstart/references/the-service.md', [
           ("""The service and recs-db read that file in the git worktree they are run in. Never""",
            """The service reads that file as it starts, and recs-db at each call, in the git worktree they are run in: where the service runs already, have the record keeper stop it and start it again. Never"""),
           ("""to run from the root of the repository in a terminal of their own, where""",
            """to run from the root of the git worktree you write the system's files in, whose path you give them, in a terminal of their own, where"""),
           ("""the command gives it, by its absolute path:""",
            """the command gives it, by its absolute path, in single quotes:"""),
           ("""RECS_STORE=/srv/library/store recs-service""",
            """RECS_STORE='/srv/library/store' recs-service"""),
           ("""A start that fails ends, and says why in one line that opens "the service did not start:". Ask them for that line; where it names a file or a setting, that is what has to be put right before they start it again.""",
            """A start that fails ends, and says why, in words that open "the service did not start:". Ask them for all it said. Where it says how to start, that is what they do; where it names something to put right, that is put right before they start it again; where it names nothing to put right, show it to them and stop."""),
           ("""something runs there already. Ask the record keeper whether it is this system's own service, started before: where it is, go on with it. Where it is not, or they do not know, ask them which""",
            """something runs there already. It can be this system's own service, started before, which can run on after its terminal was closed. Before you ask for another place, run `recs-db since 1970-01-01T00:00:00.000000000Z` and `recs-db proposals` in that git worktree, show the record keeper what they say, and ask whether it is this system's own service: where it is, go on with it. Where it is not, or they still do not know, ask them which"""),
       ])
       swap('skills/recs-kickstart/SKILL.md', [
           ("""and show them the lines that change. Add""", """show them the lines that change, and wait. Add"""),
       ])
       swap('skills/recs-kickstart/agents-seed.md', [
           ("""they run from the root of the repository, in a terminal of their own, and wait:
       """, """they run from the root of a git worktree of the repository, in a terminal of
       their own, and wait:
       """),
           ("""records store, `RECS_STORE=`, that folder's absolute path and a space before it>
       """, """records store, `RECS_STORE=`, that folder's absolute path in single quotes and a
       space before it>
       """),
           ("""A start that fails says why in one line: ask them for it.
       """, """A start that fails says why: ask them for all it said. Where it says how to start,
       that is what they do; where it names nothing to put right, stop.
       """),
       ])
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       c4b40d9d6524f4725759df35c30716f2f60bffa374dcd085189d642e359cd3df  skills/recs-kickstart/SKILL.md
       d8c23ab2e8f49099904b507cf69fb6655a6e3c0c57cbefa56bb695d937de2c1e  skills/recs-kickstart/agents-seed.md
       eb450ed790fceac074d58f94cf9b02d3a19334e4e6ffb97433cc94f599fbc26f  skills/recs-kickstart/references/the-service.md

4. The rows of the reification map, those the review found missing among them, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once.

       cat >$P/map.py <<'PY'
       MAP = 'docs/reification-skills-map.csv'
       SERVICE = 'skills/recs-kickstart/references/the-service.md'
       SEED = 'skills/recs-kickstart/agents-seed.md'
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       moved = {('42', '49'): ('42', '51'), ('47', '48'): ('48', '50'), ('51', '51'): ('53', '54')}
       for r in rows:
           if r[2] == SEED:
               r[3:] = moved.get((r[3], r[4])) or [str(int(n) + 3) if int(n) > 51 else n for n in r[3:]]
       for path, key, first, last in [
           (SEED, 'UI-146,', 42, 45), (SEED, 'UI-133,', 53, 54),
           (SERVICE, 'UC-250,10b1', 5, 7), (SERVICE, 'BR-258,3', 9, 9),
           (SERVICE, 'UC-250,10b2', 9, 9), (SERVICE, 'UC-250,10b3', 9, 9),
           (SERVICE, 'UI-133,', 21, 21), (SERVICE, 'BR-256,4', 23, 23),
           (SERVICE, 'UI-130,', 23, 23), (SERVICE, 'UI-93,', 23, 23),
       ]:
           at = next(i for i, x in enumerate(rows) if x[2] == path)
           while at < len(rows) and rows[at][2] == path and int(rows[at][3]) <= first:
               at += 1
           rows.insert(at, key.split(',') + [path, str(first), str(last)])
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1491 alone. Then read each row that `git diff -U0 -- docs/reification-skills-map.csv` shows added, for a line above 54 of agents-seed.md or any line of references/the-service.md, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the files and the map together, for `UI-133: The reply the service gives when it refuses to start`, `UC-250 §8a, §10b: Start a system's records from its reification` and `UC-251 §1: Start the records service`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
