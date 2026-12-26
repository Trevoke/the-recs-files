---
carried-out: 897196886b070dbe539786e139b132c5d26df017
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-5, on the branch trf-2026-12-26-kickstart-story-5, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T16:49:37.116346770Z/epic-2-story-5-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks and the trial to files, and see them fail on the text as it is, for `BR-257: The records store's folder is the service's own, and is replaced whole`, `BR-256 §1: However the service ends, nothing it started still holds its records store`, `UC-256 §4b, §4b1, §i2, §12: Start a system's records from its reification` and `BR-249 §1, §3: Starting the records service loses no record change`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 7 times; `block 6 >$P/try.sh; bash $P/try.sh` says "not so" 24 times, 6 for each of files-of-the-system, the-records-store-itself, inside-records-store and inside-a-copy, and "so" 13 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat skills/recs-kickstart/$1 | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       has SKILL.md 'Where they name `records/store` in the repository, or a folder inside it, say that `records/store` is for the copy made in 9, and ask again.' 'the place of the copy is not taken for the records store'
       has agents-seed.md 'Where `records/store` holds a copy of the records store, whoever clones' 'AGENTS.md says of a copy only where there is one'
       has agents-seed.md 'Where a pull, a merge or a checkout has changed the copy in the worktree since the service started' 'a copy the agent made asks for no start'
       has agents-seed.md 'at once, before you read a record and before a proposal is accepted' 'the start comes before the two part'
       say "$(/usr/bin/grep -c 'after a pull' skills/recs-kickstart/agents-seed.md)" 0 'nothing asks for it only before a copy'
       say "$(/usr/bin/grep -c '§4b1' skills/skill-flow.dot)" 1 'the skill flow names the step'
       say "$(/usr/bin/grep -c 'UC-254\|rk_254' skills/skill-flow.dot)" 0 'and no withdrawn use case'

2. Step 3 of skills/recs-kickstart/SKILL.md, what agents-seed.md says of the copy, and the skill flow, for the records step 1 names, and `UI-133: The reply the service gives when it refuses to start`. From inferences 417 to 421. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 7 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be. A file of docs/trf/ that another agent writes, epic-2-story-5-checks.md, can show too: leave it be.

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
           ("""Where they name a folder of their own, write no such file""", """Where they name `records/store` in the repository, or a folder inside it, say that `records/store` is for the copy made in 9, and ask again. Where they name another folder of their own, write no such file"""),
       ])
       swap('skills/recs-kickstart/agents-seed.md', [
           ("""`records/store` holds a copy of the records store, so whoever clones the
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

       """, """Where `records/store` holds a copy of the records store, whoever clones the
       repository has the records: the service takes them up as it starts. The copy
       holds the records as they were when it was made. One is made, in the place of the
       one before, while the service runs, from the root of a git worktree of the
       repository, with:

       ```
       (
       store=${RECS_STORE:-~/.local/share/the-recs-files/stores/"$(cat docs/records-store.name)"} || exit 1
       case "$(realpath -m "$store")/" in "$(realpath -m records/store)"/*) echo "the records store itself is in records/store: nothing was changed"; exit 1 ;; esac
       [ ! -e records/store ] || { [ -e records/store/manifest.json ] && [ -d records/store/nodes ]; } || { echo "records/store holds something other than a copy of the records store: nothing was changed"; exit 1; }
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
       first line that fails: say what it said.

       Where a pull, a merge or a checkout has changed the copy in the worktree since the
       service started, have the record keeper stop the service and start it again at
       once, before you read a record and before a proposal is accepted: only as it
       starts does the service take up what the copy holds, and where each holds a
       record change the other lacks, it refuses to start.

       """),
       ])
       swap('skills/skill-flow.dot', [
           ("""§4a, §5 (IO-186)""", """§4a, §4b1, §5 (IO-186)"""),
       ])
       PY
       python3 $P/edit.py
       sed -i 's/UC-254/UC-256/g; s/rk_254/rk_256/g' skills/skill-flow.dot

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       3ef4ccc5c8e7e794c8cfda32aeeb539e0bd5ddb61e17968fd3626e63b5058c9b  skills/recs-kickstart/SKILL.md
       e447364b0c0b81287e40a57aac510f91902b7344301d99d994ac1f39ecc88b35  skills/recs-kickstart/agents-seed.md
       47aafbe1c7463199887f4720c45ba1f5b3094cb7e76ff3184fd1389eecb87e92  skills/skill-flow.dot

4. The rows of the reification map, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once.

       cat >$P/map.py <<'PY'
       MAP, SEED = 'docs/reification-skills-map.csv', 'skills/recs-kickstart/agents-seed.md'
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       rows = [r for r in rows if not (r[2] == SEED and 60 <= int(r[3]) <= 83)]
       for r in rows:
           if r[0] == 'UC-254':
               r[0] = 'UC-256'
           if r[2] == SEED:
               r[3:] = [str(int(n) + 7) if int(n) > 83 else n for n in r[3:]]
       at = next(i for i, r in enumerate(rows) if r[2] == SEED and int(r[3]) > 59)
       rows[at:at] = [key.split(',') + [SEED, str(first), str(last)] for key, first, last in [
           ('UC-256,12', 60, 78),
           ('ADR-203,Consequences', 60, 64),
           ('BR-249,5', 60, 61),
           ('ADR-203,Decision', 62, 78),
           ('BR-254,', 68, 68),
           ('BR-257,', 69, 69),
           ('BR-256,1', 69, 69),
           ('ADR-209,Consequences', 73, 73),
           ('BR-254,1', 81, 82),
           ('BR-249,1', 85, 89),
           ('BR-249,3', 85, 89),
       ]]
       at = rows.index(['UC-256', '4a', 'skills/recs-kickstart/SKILL.md', '22', '22'])
       rows[at + 1:at + 1] = [['UC-256', key, 'skills/recs-kickstart/SKILL.md', '22', '22'] for key in ('4b', '4b1')]
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1528 alone, and no line that a record does not stand. The use case that stands holds each section of the one before at the same key, so the rows that only change its identifier need no more. Then read each other row that `git diff -U0 -- docs/reification-skills-map.csv` shows added for a line up to 89 of agents-seed.md, and the two for §4b and §4b1 in SKILL.md, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Try the command as the text gives it, in bash, zsh and sh, each plainly and as Claude Code's Bash tool runs a command, for `UC-256 §4b, §12, §i2: Start a system's records from its reification`, `BR-257: The records store's folder is the service's own, and is replaced whole` and `BR-247: Reification checks run on a records store of their own`: `bash $P/try.sh` now says "so" 37 times, the 12 of task 2 first. The first run builds the binaries in $P, as step 6 of epic-2-story-5-task-2.md does; each run is in a network and home folders of its own, all in $P, so neither the service at 127.0.0.1:4790 of this machine nor its records store is reached.

       main=/home/stag/src/workbench/recs-files-relatedb
       erlang=$main/.worktrees/trf-2026-12-26-binaries-epic-2-story-3/.erlang
       [ -x $erlang/bin/erl ] || { echo "no Erlang at $erlang"; exit 1; }
       [ -e $P/bin/recs-service ] || {
       mkdir -p $P/source $P/bin $P/try
       git archive HEAD -- service recs_db packaging LICENSE README.md | tar -x -C $P/source
       cp -r $main/service/deps $P/source/service/; [ ! -d $main/recs_db/deps ] || cp -r $main/recs_db/deps $P/source/recs_db/
       RECS_RELATE_BIN=$main/.relate/bin/relate sh $P/source/packaging/build-binary.sh $P/built $erlang >$P/build.said 2>&1 || { tail $P/build.said; exit 1; }
       cp $P/built/recs-db-linux-amd64 $P/bin/recs-db; cp $P/built/recs-service-linux-amd64 $P/bin/recs-service
       }
       rm -rf $P/try; mkdir -p $P/try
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
       refused() { # the case, what is said, the shell, the form
         [ $4 = plain ] && run='. "$1"' || run='eval "$(cat "$1")" </dev/null && pwd'
         was="$(git rev-parse HEAD) $(stat -c %i records/store) $(ls -A records records/store)"
         $3 -c "$run" x $P/try/$1 >$P/try/said 2>&1; ended=$?
         now="$(git rev-parse HEAD) $(stat -c %i records/store) $(ls -A records records/store)"
         [ "$was" = "$now" ] && left='as it was' || left=changed
         say "$ended $(/usr/bin/grep -c "$2" $P/try/said) $left" '1 1 as it was' "$3, $4: $1 is refused, and records/store left"
       }
       person ada; git clone -q $P/try/ola/library $HOME/library; cd $HOME/library; git rm -rq records; cp -r $P/try/ola/.local $HOME/.local
       mkdir -p records/store; echo ours >records/store/ours; git add records/store/ours; git commit -qam ours; ours=$(git rev-parse HEAD)
       cp $P/try/named $P/try/files-of-the-system
       for shell in bash zsh sh; do for form in plain list; do
         refused files-of-the-system '^records/store holds something other than a copy' $shell $form
         git reset -q --hard $ours; git clean -fdxq records
       done; done
       person eve; mkdir $HOME/library; cd $HOME/library; git init -q -b main .; echo ours >ours; git add ours; git commit -qm start
       mkdir records; cp -r $P/try/store records/store
       { echo '('; echo "RECS_STORE='$PWD/records/store'"; printf '%s\n' "$command" | sed 1d; } >$P/try/the-records-store-itself
       RECS_STORE=$PWD/records/store recs-service >$P/try/eve.said 2>&1 & service=$!; up $P/try/eve.said; eve=$(records)
       for shell in bash zsh sh; do for form in plain list; do refused the-records-store-itself '^the records store itself is in records/store' $shell $form; done; done
       kill -9 $service; wait $service 2>/dev/null; sleep 1
       RECS_STORE=$PWD/records/store recs-service >$P/try/eve.said 2>&1 & service=$!; up $P/try/eve.said
       say "$(records)" "$eve" 'a service killed after that starts on the same records store'
       kill $service; wait $service 2>/dev/null
       person noa; mkdir $HOME/library; cd $HOME/library; git init -q -b main .; echo ours >ours; git add ours; git commit -qm start
       for case in inside-records-store inside-a-copy; do
         { echo '('; echo "RECS_STORE='$PWD/records/store/live'"; printf '%s\n' "$command" | sed 1d; } >$P/try/$case
         mkdir -p $HOME/.local/share/the-recs-files; cp -r $P/try/ola/.local/share/the-recs-files/bin $HOME/.local/share/the-recs-files/
         for shell in bash zsh sh; do for form in plain list; do
           rm -rf records; mkdir -p records/store
           [ $case = inside-records-store ] || { cp -r $P/try/store/. records/store/; rm records/store/.cypherlite.* records/store/wal/.cypherlite.*; }
           cp -r $P/try/store records/store/live
           refused $case '^the records store itself is in records/store' $shell $form
         done; done
       done
       TRIAL
       unshare --user --net --pid --fork --kill-child --mount-proc --map-current-user --keep-caps \
         sh -c 'ip link set lo up; exec setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh \
         env -i P="$P" PATH="$P/bin:/usr/bin:/bin" HOME="$P/try" LC_ALL=C.UTF-8 bash $P/trial.sh

7. Commit the files and the map together, by their names, for `UC-256 §4b, §12, §i2: Start a system's records from its reification` and `BR-257: The records store's folder is the service's own, and is replaced whole`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
