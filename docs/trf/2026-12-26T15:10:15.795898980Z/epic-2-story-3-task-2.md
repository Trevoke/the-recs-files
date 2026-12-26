---
carried-out: 899db60df0940f015d5a0fcc5860d01cdb4cd1f7
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-3, on the branch trf-2026-12-26-kickstart-story-3, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T15:10:15.795898980Z/epic-2-story-3-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-250 §8, §9, §7a, §8a, §10b: Start a system's records from its reification`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 9 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       has SKILL.md 'have the record keeper start the service as `references/the-service.md` says' 'step 6 sends to the one place that says how it is started'
       has SKILL.md 'the command that starts the service;' 'the command that starts the service goes in AGENTS.md'
       has SKILL.md 'have them stop the service and start it again' 'a place named late is taken up'
       has references/the-service.md 'write it to docs/records-service.place' 'another place is written to its file'
       has references/the-service.md 'Never pick another place yourself' 'only the record keeper names another place'
       has references/the-service.md 'RECS_STORE=/srv/library/store recs-service' 'a folder of their own is given to the start'
       has references/the-service.md 'Where it says that the place is taken' 'a place that is taken is answered'
       has agents-seed.md 'Where it cannot reach the service, give the record keeper its reply and the command that starts it' 'AGENTS.md says what to do where the service is not running'
       say "$(/usr/bin/grep -c 'UC-250 §7a1, §8a2, §10b1 (IO-187)' skills/skill-flow.dot)" 1 'the skill flow names the steps'

2. Steps 6 and 7 of skills/recs-kickstart/SKILL.md, the new references/the-service.md, the lines of agents-seed.md that say where the service is, and the skill flow, for `UC-250 §8, §9, §7a, §7a1, §8a, §8a1, §8a2, §10b, §10b1, §10b2, §10b3: Start a system's records from its reification`, `UC-251 §1: Start the records service`, `UI-143 §8: The reply the service gives when a start fails`, `IO-187: The file that names the service's place`, `BR-254: RECS_STORE names another folder for the records store`, `BR-258 §3: Every system's service is at one usual place by default` and `BR-259: A committed file names another place for a system's service`. From inferences 390 to 393. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 9 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       cat >$P/swap.py <<'PY'
       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       PY
       cat >skills/recs-kickstart/references/the-service.md <<'NEW'
       # Starting the system's service

       ## Another place for it

       The service answers at `http://127.0.0.1:4790`. Where the record keeper names another place for this system's service, before its first start or at any time after, write it to docs/records-service.place, one line and its line end, and commit that file alone: `http://`, the name or the IPv4 address of the machine the service runs on, `:`, and a port from 1 to 65535:

           http://127.0.0.1:4800

       The service and recs-db read that file in the git worktree they are run in. Never pick another place yourself.

       ## The start

       The record keeper starts the service. Show them the command, to run from the root of the repository in a terminal of their own, where it goes on running until Ctrl-C stops it:

           recs-service

       Where they named a folder of their own for the records store, the command gives it, by its absolute path:

           RECS_STORE=/srv/library/store recs-service

       Wait until they say what became of it. A start that fails ends, and says why in one line that opens "the service did not start:". Ask them for that line; where it names a file or a setting, that is what has to be put right before they start it again.

       Where it says that the place is taken, something runs there already. Ask the record keeper whether it is this system's own service, started before: where it is, go on with it. Where it is not, or they do not know, ask them which other place this system's service is to have, write it as above, and have them start it again.
       NEW
       cat >$P/edit.py <<'PY'
       from swap import swap
       swap('skills/recs-kickstart/SKILL.md', [
           ("""ask the record keeper to start the service, with `RECS_STORE` set to the folder they named in 3 where they named one of their own, and wait.""",
            """have the record keeper start the service as `references/the-service.md` says, with `RECS_STORE` set to the folder they named in 3 where they named one of their own, and wait."""),
           ("""the folder of the records store; whether git worktrees""",
            """the folder of the records store; the command that starts the service; whether git worktrees"""),
           ("""Show every line that differs from the seed, removals included; wait.""",
            """Show every line that differs from the seed, removals included; wait. Where they name another place for the service now, write it as `references/the-service.md` says, have them stop the service and start it again, and show them the lines that change."""),
       ])
       swap('skills/recs-kickstart/agents-seed.md', [
           ("""the record keeper named for it>.
       """, """the record keeper named for it>.

       Run `recs-db` in the git worktree you work in. Where it cannot reach the
       service, give the record keeper its reply and the command that starts it, which
       they run from the root of the repository, in a terminal of their own, and wait:

       ```
       <`recs-service`; where the record keeper named a folder of their own for the
       records store, `RECS_STORE=`, that folder's absolute path and a space before it>
       ```

       A start that fails says why in one line: ask them for it.
       """),
       ])
       swap('skills/skill-flow.dot', [
           ("""§8 (BR-245), §9, §11\"""", """§8 (BR-245), §9, §11\\nUC-250 §7a1, §8a2, §10b1 (IO-187)\""""),
       ])
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       05bf0b515d081c788eb17a0f57b38853cbeeedad8da4215447f987a0e8fcdb6f  skills/recs-kickstart/SKILL.md
       d71dbea0c9d4413329ce3e6c6f68e72cd2e298adcf463d6c6554aae9a98938d4  skills/recs-kickstart/agents-seed.md
       a6df905f73e9b697f05cffa96d8d80236f3c0ea13e5541ae77033855ce857385  skills/recs-kickstart/references/the-service.md
       768f1272de5ecf2bd003e99d4f2b0b458cd4bfc4d43ba3322a68670993747922  skills/skill-flow.dot

4. The rows of the reification map, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once.

       cat >$P/rows.py <<'PY'
       MAP = 'docs/reification-skills-map.csv'
       def change(path, after, by, add):
           """moves the rows of path whose lines come after a line down by so many, then puts each new row after the last that begins no later"""
           rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
           for r in rows:
               if r[2] == path:
                   r[3:] = [str(int(n) + by) if int(n) > after else n for n in r[3:]]
           for r in add:
               key, first, last = r.rsplit(' ', 2)
               r = key.split(',') + [path, first, last]
               at = next((i for i, x in enumerate(rows) if x[2] == path), None)
               if at is None:
                   at = max(i for i, x in enumerate(rows) if x[2].startswith('skills/recs-kickstart/')) + 1
               while at < len(rows) and rows[at][2] == path and int(rows[at][3]) <= int(first):
                   at += 1
               rows.insert(at, r)
           open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY
       cat >$P/map.py <<'PY'
       from rows import change
       change('skills/recs-kickstart/SKILL.md', 9999, 0, [
           'UC-251,1 23 23',
           'UC-250,10b 28 28', 'UC-250,10b1 28 28', 'UC-250,10b2 28 28', 'UC-250,10b3 28 28',
       ])
       change('skills/recs-kickstart/agents-seed.md', 40, 11, [
           'BR-259, 42 42', 'UC-250,9 42 49', 'UC-251,1 42 49', 'BR-254, 47 48', 'UI-143, 51 51',
       ])
       change('skills/recs-kickstart/references/the-service.md', 0, 0, [
           'BR-258, 5 5', 'BR-259, 5 9', 'IO-187, 5 7', 'UC-250,7a 5 7', 'UC-250,7a1 5 7',
           'UC-250,8 11 21', 'UC-251,1 11 21', 'BR-254, 17 19', 'UI-143, 21 23',
           'UC-250,8a 23 23', 'UC-250,8a1 23 23', 'UC-250,8a2 23 23',
       ])
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1481 alone. Then read each row this task adds beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. See that the skill flow is still drawn, `dot -Tsvg skills/skill-flow.dot >$P/flow.svg && echo drawn`. Commit the files and the map together, for `UC-250 §8, §9: Start a system's records from its reification` and `UC-251 §1: Start the records service`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
