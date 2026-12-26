---
carried-out: 2c0cb20a0391b67c342823e36930d6e9503f0621
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-5, on the branch trf-2026-12-26-kickstart-story-5, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T16:49:37.116346770Z/epic-2-story-5-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks and the trial to files, for `UC-254 §12: Start a system's records from its reification` and `ADR-203 §Decision: Copy the records store with relate clone while the service runs`, and see the checks fail on the text as it is: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 9 times. The trial, in 6, takes the command from the text, so it can be run once 2 is done.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       has SKILL.md '9. **The copy.** Last, give whoever clones the repository the records.' 'the copy is the last step'
       has SKILL.md 'it is no copy of the records store: change nothing in it' "files of the system's own stay"
       has SKILL.md 'add the lines `.cypherlite.lock` and `.cypherlite.writer` to .gitignore' 'a copy has its lines of .gitignore'
       has SKILL.md 'tell the record keeper what it said, and that this copy is not committed, and stop' 'a copy that fails is said'
       has agents-seed.md '~/.local/share/the-recs-files/bin/relate clone "$store" records/store.new &&' "the copy is made with the service's own Relate"
       has agents-seed.md "git add --force -- records/store ':(exclude,glob)**/.cypherlite.*' &&" 'no part of the copy is left out'
       has agents-seed.md 'Where the command that starts the service sets `RECS_STORE`, put that setting' "a folder of the record keeper's own is copied from"
       has agents-seed.md 'as after a pull, have the record keeper stop the service and start it again first' "a teammate's record changes are taken up first"
       say "$(/usr/bin/grep -c '§12 (BR-249)' skills/skill-flow.dot)" 1 'the skill flow names the step'

2. A ninth step of skills/recs-kickstart/SKILL.md, the copy and its command in agents-seed.md, the skill flow, and an entry of the knowledge base, for `UC-254 §12: Start a system's records from its reification`, `ADR-203 §Decision, §Consequences: Copy the records store with relate clone while the service runs`, `ADR-209 §Consequences: Carry Relate inside the service's binary`, `BR-249 §1, §5: Starting the records service loses no record change` and `BR-254 §1, §4: RECS_STORE names another folder for the records store`. The command names no folder of any one system, so it is the same in each, as `IO-196 §text: The recs files' text in a system's AGENTS.md` has the recs files' text. From inferences 411 to 416. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 9 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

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
       swap('skills/recs-kickstart/SKILL.md', [
           ("""Kickstart writes records, AGENTS.md, `.gitignore` and the knowledge base, and""", """Kickstart writes records, their copy in the repository, AGENTS.md, `.gitignore` and the knowledge base, and"""),
           ("""through recs-writing-records and the development flow.

       ## What Comes""", """through recs-writing-records and the development flow.
       9. **The copy.** Last, give whoever clones the repository the records. Where `records/store` is there already, and does not hold both `manifest.json` and `nodes`, it is no copy of the records store: change nothing in it, show the record keeper what it holds, and stop. Otherwise add the lines `.cypherlite.lock` and `.cypherlite.writer` to .gitignore, where it lacks them, and commit that file alone: each clone's service writes these files for itself. Then, while the service runs, run the command that makes another copy, as `agents-seed.md` gives it, with `RECS_STORE` set to the folder they named in 3 where they named one of their own: it puts the copy in the place of one made before, and commits it alone. Where it fails, tell the record keeper what it said, and that this copy is not committed, and stop.

       ## What Comes"""),
       ])
       swap('skills/recs-kickstart/agents-seed.md', [
           ("""`recs-kickstart` skill, says. Read no more of that skill: the records are started.
       """, """`recs-kickstart` skill, says. Read no more of that skill: the records are started.

       `records/store` holds a copy of the records store, so whoever clones the
       repository has the records: the service takes them up as it starts. The copy
       holds the records as they were when it was made. Another is made, while the
       service runs, from the root of a git worktree of the repository, with:

       ```
       (
       store=${RECS_STORE:-~/.local/share/the-recs-files/stores/"$(cat docs/records-store.name)"} &&
       rm -rf records/store.new &&
       mkdir -p records &&
       ~/.local/share/the-recs-files/bin/relate clone "$store" records/store.new &&
       rm -rf records/store &&
       mv records/store.new records/store &&
       git add --force -- records/store ':(exclude,glob)**/.cypherlite.*' &&
       git commit -m "records/store: a copy of the records store" -- records/store
       )
       ```

       Where the command that starts the service sets `RECS_STORE`, put that setting, as
       it stands there, on a line of its own after the `(`. The command stops at the
       first line that fails: say what it said. Where the copy in the worktree has
       changed since the service started, as after a pull, have the record keeper stop
       the service and start it again first, so that it takes up what that copy holds.
       """),
       ])
       swap('skills/skill-flow.dot', [
           ("""§8 (BR-245), §9, §11\\n""", """§8 (BR-245), §9, §11, §12 (BR-249)\\n"""),
       ])
       PY
       python3 $P/edit.py
       cat >docs/knowledge-base/a-copy-of-the-records-store-a-systems-gitignore-hides-a-part-of-is-committed-in-part-and-a-clones-service-refuses-it-or-starts-empty.org <<'ORG'
       #+TITLE: A copy of the records store a system's .gitignore hides a part of is committed in part, and a clone's service refuses it or starts empty

       *What it establishes.* =git add= leaves out, with no failure, what the repository's =.gitignore= names. A copy at =records/store= holds =wal/00000001.log=, =manifest.json= and =.parquet= files, and a system's =.gitignore= can name any of these, as =*.log= does. In a clone, a copy without its log or its =.parquet= files keeps the service from starting. One without its =manifest.json= is read as an empty records store: the service starts, says nothing, and answers with no records. =git add --force= takes the files in whatever =.gitignore= says, and with =:(exclude,glob)**/.cypherlite.*= it leaves out the lock and writer files, which the service writes for itself in each clone.

       *From a run.* In a clone whose =records/store= is whole, with no records store of its own yet, one part was taken away before each start of the binary =recs-service=, in a network and a home folder of its own:

       #+begin_src sh
       rm -r records/store/wal; recs-service
       git checkout -q records; rm records/store/nodes/*; recs-service
       git checkout -q records; rm records/store/manifest.json; recs-service & sleep 4; recs-db projection BC
       #+end_src

       #+begin_example
       the service did not start: .../records/store/wal/.cypherlite.lock: no such file or directory
       the service did not start: .../records/store: Failed to clone database: storage error: invalid manifest shard path: nodes/0-262144-4e901d7a9a3619c667ed3e0f1692b885.parquet
       #+end_example

       The third starts, and =recs-db projection BC= names no record. With the three parts there, the same clone answers as the service the copy was made of.

       With =*.log=, =*.parquet= and =manifest.json= in =.gitignore=, =git add --force -- records/store ':(exclude,glob)**/.cypherlite.*'= committed the five files of the copy.

       *When and where.* Run on 2026-12-26, on Linux x86-64 with git, and Relate 1.2.0 inside the service's binary, built at 6dfe1726.
       ORG

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       4d9f07948a2330ea64098eb15850e616f00adda2bc6a6811be5b81f3bd8d5369  skills/recs-kickstart/SKILL.md
       4d00a97b35e86d0600cc0aa0b549bb88cba3955222e12a2a1b84c1dfd63aef85  skills/recs-kickstart/agents-seed.md
       275f24896c88e6db2925bebbdfe4b4587135e86cb38650f50c6e7117f71f1f75  skills/skill-flow.dot
       23bb9b029d682cc8e9e0edd41b08f799f6d51f1c64ecdaed6f682c900fb2b074  docs/knowledge-base/a-copy-of-the-records-store-a-systems-gitignore-hides-a-part-of-is-committed-in-part-and-a-clones-service-refuses-it-or-starts-empty.org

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
       change('skills/recs-kickstart/SKILL.md', 31, 1, ['UC-254,12 32 32', 'ADR-203,Decision 32 32', 'BR-249, 32 32'])
       change('skills/recs-kickstart/agents-seed.md', 58, 24, [
           'UC-254,12 60 75',
           'ADR-203,Consequences 60 64',
           'BR-249,5 60 61',
           'ADR-203,Decision 62 75',
           'BR-254, 67 67',
           'ADR-209,Consequences 70 70',
           'BR-254,1 78 79',
           'BR-249,1 80 82',
       ])
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1523 alone. Then read each row this task adds beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Try the command as the text gives it, with the binaries of recs-db and the service, for `UC-254 §12, §i4: Start a system's records from its reification`, `BR-249 §5: Starting the records service loses no record change` and `BR-247: Reification checks run on a records store of their own`. `block 6 | bash` builds both in $P, in under a minute, from this worktree, with the Erlang another worktree holds and the libraries the main checkout holds, and publishes nothing; it then runs the trial in a network and home folders of its own, all in $P, so the service at 127.0.0.1:4790 of this machine is not reached, and says "so" 12 times.

       main=/home/stag/src/workbench/recs-files-relatedb
       erlang=$main/.worktrees/trf-2026-12-26-binaries-epic-2-story-3/.erlang
       [ -x $erlang/bin/erl ] || { echo "no Erlang at $erlang"; exit 1; }
       mkdir -p $P/source $P/bin $P/try
       git archive HEAD -- service recs_db packaging LICENSE README.md | tar -x -C $P/source
       cp -r $main/service/deps $P/source/service/; [ ! -d $main/recs_db/deps ] || cp -r $main/recs_db/deps $P/source/recs_db/
       RECS_RELATE_BIN=$main/.relate/bin/relate sh $P/source/packaging/build-binary.sh $P/built $erlang >$P/build.said 2>&1 || { tail $P/build.said; exit 1; }
       cp $P/built/recs-db-linux-amd64 $P/bin/recs-db; cp $P/built/recs-service-linux-amd64 $P/bin/recs-service
       $main/.relate/bin/relate clone $main/records/store $P/try/store >/dev/null
       cat >$P/trial.sh <<'TRIAL'
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3: $1"; fi; }
       up() { for i in $(seq 100); do recs-db projection UC >/dev/null 2>&1 && return; sleep .1; done; cat $1; }
       records() { recs-db projection UC | md5sum; }
       person() { export HOME=$P/try/$1; mkdir -p $HOME; git config --global user.name $1; git config --global user.email $1@example.org; }
       command=$(/usr/bin/python3 -I -c 'import re, sys; print(re.search(r"\n```\n(\(\nstore=.*?\n\))\n```\n", sys.stdin.read(), re.S)[1])' <skills/recs-kickstart/agents-seed.md)
       printf '%s\n' "$command" >$P/try/named
       { echo '('; echo "RECS_STORE='$P/try/own folder/store'"; printf '%s\n' "$command" | sed 1d; } >$P/try/own
       person ola; mkdir $HOME/library; cd $HOME/library; git init -q -b main .; mkdir docs
       printf '*.log\n*.parquet\nmanifest.json\n.cypherlite.lock\n.cypherlite.writer\n' >.gitignore
       echo lending-library-7k3m9x2q >docs/records-store.name; git add -A; git commit -qm start
       echo theirs >theirs; git add theirs
       mkdir -p ~/.local/share/the-recs-files/stores "$P/try/own folder"
       cp -r $P/try/store ~/.local/share/the-recs-files/stores/lending-library-7k3m9x2q; cp -r $P/try/store "$P/try/own folder/store"
       recs-service >$P/try/ola.said 2>&1 & service=$!; up $P/try/ola.said; ola=$(records)
       for shell in bash zsh sh; do for form in plain list; do
         mkdir -p records/store.new; echo left >records/store.new/left
         [ $form = plain ] && run='. "$1"' || run='eval "$(cat "$1")" </dev/null && pwd'
         $shell -c "$run" x $P/try/named >$P/try/said 2>&1; ended=$?
         say "$ended $(git show --format= --name-only HEAD | /usr/bin/grep -vc '^records/store/') $(git status --short | tr '\n' ' ')" '0 0 A  theirs ' "$shell, $form: the copy alone is committed, and nothing of it is left out"
       done; done
       before=$(git rev-parse HEAD) held=$(ls records/store/nodes)
       mv docs/records-store.name docs/away; bash -c 'eval "$(cat "$1")" </dev/null && pwd' x $P/try/named >$P/try/said 2>&1; ended=$?; mv docs/away docs/records-store.name
       say "$ended $(git rev-parse HEAD) $(ls records/store/nodes)" "1 $before $held" 'a copy that cannot be made leaves the one before, and commits nothing'
       rm docs/records-store.name
       for shell in bash zsh sh; do $shell $P/try/own >$P/try/said 2>&1; say $? 0 "$shell: a folder of the record keeper's own, with a space in its path, is copied"; done; git checkout -q docs
       kill $service; wait $service 2>/dev/null
       person mara; git clone -q $P/try/ola/library $HOME/library; cd $HOME/library
       recs-service >$P/try/mara.said 2>&1 & service=$!; up $P/try/mara.said
       say "$(records)" "$ola" "a clone's service starts on the records of the copy"
       say "$(git status --short)" '' 'and leaves the clone as it was'
       kill $service; wait $service 2>/dev/null
       TRIAL
       unshare --user --net --pid --fork --kill-child --mount-proc --map-current-user --keep-caps \
         sh -c 'ip link set lo up; exec setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh \
         env -i P="$P" PATH="$P/bin:/usr/bin:/bin" HOME="$P/try" LC_ALL=C.UTF-8 bash $P/trial.sh

7. Commit the files and the map together, by their names, for `UC-254 §12: Start a system's records from its reification` and `ADR-203 §Decision: Copy the records store with relate clone while the service runs`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
