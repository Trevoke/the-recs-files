---
carried-out: 439f7992800e90ccd4514a20c39a61378df29790
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-5, on the branch trf-2026-12-26-kickstart-story-5, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T16:49:37.116346770Z/epic-2-story-5-task-4.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks and the trial to files, and see them fail on the text as it is, for `UC-258 §4b, §4b1, §i2: Start a system's records from its reification`, `BR-257: The records store's folder is the service's own, and is replaced whole` and `BR-249 §1: Starting the records service loses no record change`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 5 times; `block 6 >$P/try.sh; bash $P/try.sh` says "not so" 48 times, 6 for each case it refuses but files-of-the-system, and "so" 19 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat skills/recs-kickstart/$1 | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       has SKILL.md 'Where they name `records/store` in the repository, a folder inside it, or one that holds it, as the folder `records`, the repository and each folder above it do, say that `records/store` is for the copy made in 9, and that the records store is kept in a folder apart from it, and ask again.' 'a folder that holds the place of the copy is not taken for the records store'
       has agents-seed.md 'the records store is not kept in a folder apart from records/store and records/store.new, which are for the copy: nothing was changed' 'the command says why it stops'
       has agents-seed.md 'have the record keeper stop the service and start it again, from the root of that git worktree, at once, before you read a record' 'the start is in the worktree whose copy changed'
       say "$(/usr/bin/grep -c 'UC-256\|rk_256' skills/skill-flow.dot)" 0 'the skill flow names no withdrawn use case'
       say "$(/usr/bin/grep -c 'UC-258' skills/skill-flow.dot)" 11 'and the one that stands in its place'

2. Step 3 of skills/recs-kickstart/SKILL.md, what agents-seed.md says of the copy, and the skill flow, for the records step 1 names. From inferences 422 to 424. Run `block 2 | bash`, once; then `bash $P/checks.sh` says "so" 5 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be. epic-2-story-5-checks.md, which another agent writes, can show too: leave it be.

       cat >$P/edit.py <<'PY'
       def swap(path, old, new):
           text = open(path, encoding='utf-8').read()
           assert text.count(old) == 1, (path, old, text.count(old))
           open(path, 'w', encoding='utf-8').write(text.replace(old, new))
       SKILL, SEED = 'skills/recs-kickstart/SKILL.md', 'skills/recs-kickstart/agents-seed.md'
       swap(SKILL, """Where they name `records/store` in the repository, or a folder inside it, say that `records/store` is for the copy made in 9, and ask again.""", """Where they name `records/store` in the repository, a folder inside it, or one that holds it, as the folder `records`, the repository and each folder above it do, say that `records/store` is for the copy made in 9, and that the records store is kept in a folder apart from it, and ask again.""")
       swap(SEED, """service started, have the record keeper stop the service and start it again at
       once, before you read a record and before a proposal is accepted: only as it
       starts does the service take up what the copy holds, and where each holds a
       record change the other lacks, it refuses to start.
       """, """service started, have the record keeper stop the service and start it again, from
       the root of that git worktree, at once, before you read a record and before a
       proposal is accepted: only as it starts does the service take up what the copy
       holds, and where each holds a record change the other lacks, it refuses to start.
       """)
       swap(SEED, r'''case "$(realpath -m "$store")/" in "$(realpath -m records/store)"/*) echo "the records store itself is in records/store: nothing was changed"; exit 1 ;; esac
       ''', r'''copy=$(realpath -m records/store) kept=$(realpath -m "$store")
       within() { case "$1/" in "${2%/}"/*) ;; *) return 1 ;; esac; }
       ! { within "$kept" "$copy" || within "$kept" "$copy.new" || within "$copy" "$kept"; } || { echo "the records store is not kept in a folder apart from records/store and records/store.new, which are for the copy: nothing was changed"; exit 1; }
       ''')
       PY
       python3 $P/edit.py
       sed -i 's/UC-256/UC-258/g; s/rk_256/rk_258/g' skills/skill-flow.dot

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       4f63edce0fe39617e0873a3e85415e9e977d5d06e0711f092de4ff280e921bfb  skills/recs-kickstart/SKILL.md
       686b8bb2ae302bbdbb6d8673013b45c16040d37fff75d9c88351fc96e479b956  skills/recs-kickstart/agents-seed.md
       638f54dd3154c390fd08a1eda37d973f3f68f8a36604550a2274343e17ae69c3  skills/skill-flow.dot

4. The rows of the reification map, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170 §record, §section, §first, §last: A reification map`: `block 4 | bash`, once.

       cat >$P/map.py <<'PY'
       MAP, SKILL, SEED = 'docs/reification-skills-map.csv', 'skills/recs-kickstart/SKILL.md', 'skills/recs-kickstart/agents-seed.md'
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       rows.remove(['BR-256', '1', SEED, '69', '69'])
       for r in rows:
           if r[0] == 'UC-256':
               r[0] = 'UC-258'
           if r[2] == SEED:
               r[3:] = [str(int(n) + 2) if int(n) > 69 else n for n in r[3:]]
       guard = rows.index(['BR-257', '', SEED, '69', '69'])
       rows[guard][4] = '71'
       rows.insert(guard + 1, ['UC-258', 'i2', SEED, '72', '72'])
       rows.insert(rows.index(['UC-258', '12', SEED, '60', '80']) + 1, ['UC-258', 'i4', SEED, '60', '80'])
       at = rows.index(['UC-258', '12', SKILL, '32', '32']) + 1
       rows[at:at] = [['UC-258', 'i2', SKILL, '32', '32'], ['UC-258', 'i4', SKILL, '32', '32']]
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1531 alone. The use case that stands holds each section of the one before at the same key, so the rows that only change its identifier need no more. Then read the rows for §4b and §4b1, the four for §i2 and §i4, and each row for lines 60 to 91 of agents-seed.md, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest) / { s = $0; sub(/^(Section|Step|Extension|Interest) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Try the command as the text gives it, in bash, zsh and sh, each plainly and as Claude Code's Bash tool runs a command, for `UC-258 §4b, §12, §i2, §i4: Start a system's records from its reification`, `BR-257: The records store's folder is the service's own, and is replaced whole` and `BR-247: Reification checks run on a records store of their own`: `bash $P/try.sh` now says "so" 67 times, the 12 of task 2 first. The first run builds the binaries in $P, as step 6 of epic-2-story-5-task-2.md does; each run is in a network and home folders of its own, all in $P, so neither the service at 127.0.0.1:4790 of this machine nor its records store is reached.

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
       state() { git rev-parse HEAD; stat -c %i records records/store records/store.new; find . -path ./.git -prune -o -print | sort; }
       refused() { # the case, what is said, the shell, the form
         [ $4 = plain ] && run='. "$1"' || run='eval "$(cat "$1")" </dev/null && pwd'
         was=$(state 2>/dev/null)
         $3 -c "$run" x $P/try/$1 >$P/try/said 2>&1; ended=$?
         [ "$was" = "$(state 2>/dev/null)" ] && left='as it was' || left=changed
         say "$ended $(/usr/bin/grep -c "$2" $P/try/said) $left" '1 1 as it was' "$3, $4: $1 is refused, and nothing is changed"
       }
       apart='^the records store is not kept in a folder apart from records/store and records/store.new, which are for the copy: nothing was changed$'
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
       for shell in bash zsh sh; do for form in plain list; do refused the-records-store-itself "$apart" $shell $form; done; done
       kill -9 $service; wait $service 2>/dev/null; sleep 1
       RECS_STORE=$PWD/records/store recs-service >$P/try/eve.said 2>&1 & service=$!; up $P/try/eve.said
       say "$(records)" "$eve" 'a service killed after that starts on the same records store'
       kill $service; wait $service 2>/dev/null
       person noa; mkdir $HOME/library; cd $HOME/library; git init -q -b main .; echo ours >ours; git add ours; git commit -qm start
       mkdir -p $HOME/.local/share/the-recs-files; cp -r $P/try/ola/.local/share/the-recs-files/bin $HOME/.local/share/the-recs-files/
       while read -r case folder; do
         { echo '('; echo "RECS_STORE='$PWD/$folder'"; printf '%s\n' "$command" | sed 1d; } >$P/try/$case
         for shell in bash zsh sh; do for form in plain list; do
           git clean -fdxq; rm -rf records; mkdir -p records/store
           [ $case = inside-records-store ] || { cp -r $P/try/store/. records/store/; rm records/store/.cypherlite.* records/store/wal/.cypherlite.*; }
           [ $folder != records/store.new ] || rm -rf records/store.new
           mkdir -p $folder records/store.new; cp -r $P/try/store/. $folder/
           [ $folder = records/store.new ] || echo left >records/store.new/left
           refused $case "$apart" $shell $form
         done; done
       done <<'CASES'
       inside-records-store records/store/live
       inside-a-copy records/store/live
       in-the-place-of-the-next-copy records/store.new
       inside-the-place-of-the-next-copy records/store.new/live
       the-folder-records records
       the-repository-itself .
       the-folder-above ..
       CASES
       TRIAL
       unshare --user --net --pid --fork --kill-child --mount-proc --map-current-user --keep-caps \
         sh -c 'ip link set lo up; exec setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh \
         env -i P="$P" PATH="$P/bin:/usr/bin:/bin" HOME="$P/try" LC_ALL=C.UTF-8 bash $P/trial.sh

7. Commit the files and the map together, by their names, for `UC-258 §4b, §4b1, §i2, §i4: Start a system's records from its reification`, `BR-257: The records store's folder is the service's own, and is replaced whole` and `BR-249 §1: Starting the records service loses no record change`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
