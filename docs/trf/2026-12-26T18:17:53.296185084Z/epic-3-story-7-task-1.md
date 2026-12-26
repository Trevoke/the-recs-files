---
carried-out: 59a7aff52e901a82ed0ef029969aca4580f40798
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-4, on the branch trf-2026-12-26-kickstart-story-4, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-26T18:17:53.296185084Z/epic-3-story-7-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-260 §8b, §12a, §12a1: Start a system's records from its reification` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 6 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(/usr/bin/grep -cF -- "$2" skills/recs-kickstart/$1)" 1 "$3"; }
       has references/the-service.md 'or a folder above it, that folder is why: tell them so, ask again where the records store is kept, as 3 of the skill says' 'a folder the service does not start on is asked for again'
       has references/the-service.md 'go on from there to the start, with the vision and the names as they agreed to them' 'what they agreed to is kept'
       has SKILL.md 'Where the commit of .gitignore or the command fails, tell the record keeper what failed' 'a commit that fails is told, as a copy that fails is'
       has SKILL.md 'try no second time, undo nothing, and stop' 'nothing is tried again or undone'
       say "$(cat docs/reification-skills-map.csv skills/skill-flow.dot | /usr/bin/grep -c 'UC-258\|UI-146\|rk_258')" 0 'the map and the skill flow name no withdrawn record'
       say "$(/usr/bin/grep -c 'UC-260 §12a1\|§8b, §9.*§12a1' skills/skill-flow.dot)" 1 'the skill flow names the new steps'

2. What references/the-service.md says of a start that fails, what 9 of SKILL.md says of a copy that fails, the skill flow and the rows of the reification map, for the records step 1 names, `UC-251 §2c1, §4a1: Start the records service`, `IO-170 §record, §section: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inferences 440 to 444. Run `block 2 | bash`, once; then `bash $P/checks.sh` says "so" 6 times, `git status --short` shows the files named in 3 alone, but for epic-3-story-7-checks.md where another agent writes it, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       cat >$P/edit.py <<'PY'
       def swap(path, old, new):
           text = open(path, encoding='utf-8').read()
           assert text.count(old) == 1, (path, old, text.count(old))
           open(path, 'w', encoding='utf-8').write(text.replace(old, new))
       SKILL, SERVICE, FLOW, MAP = 'skills/recs-kickstart/SKILL.md', 'skills/recs-kickstart/references/the-service.md', 'skills/skill-flow.dot', 'docs/reification-skills-map.csv'
       swap(SERVICE, """Where it says how to start, that is what they do; where it names something to put right,""", """Where it says how to start, that is what they do; where it names `RECS_STORE`, the folder of their own they named for the records store, or a folder above it, that folder is why: tell them so, ask again where the records store is kept, as 3 of the skill says, and go on from there to the start, with the vision and the names as they agreed to them; where it names something else to put right,""")
       swap(SKILL, """Where it fails, tell the record keeper what it said, and that this copy is not committed, and stop.""", """Where the commit of .gitignore or the command fails, tell the record keeper what failed, in the words it said, and that the copy is not committed; try no second time, undo nothing, and stop.""")
       text = open(FLOW, encoding='utf-8').read().replace('UC-258', 'UC-260').replace('rk_258', 'rk_260')
       open(FLOW, 'w', encoding='utf-8').write(text)
       swap(FLOW, '§8 (BR-245), §9, §11, §12 (BR-249)', '§8 (BR-245), §8b, §9, §11, §12 (BR-249), §12a1')
       stands = {'UC-258': 'UC-260', 'UI-146': 'UI-151'}
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       rows = [[stands.get(r[0], r[0])] + r[1:] for r in rows]
       at = rows.index(['UI-133', '', SERVICE, '21', '21']) + 1
       rows.insert(at, ['UC-260', '8b', SERVICE, '21', '21'])
       at = rows.index(['UC-260', '12', SKILL, '32', '32']) + 1
       rows[at:at] = [['UC-260', '12a', SKILL, '32', '32'], ['UC-260', '12a1', SKILL, '32', '32']]
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       f597c97d08b849701d5e87a8013abb83c6b5988f8e46de4bc731bcc3f630dab9  docs/reification-skills-map.csv
       8420af8850b901f7a6d687a08d5e1ef58bf843fc8a2951f9ff3eb32dd367c134  skills/recs-kickstart/SKILL.md
       4924cc50d7d610b5d0165a844c5c4eb542b316deee62cb826e27e106a660ff95  skills/recs-kickstart/references/the-service.md
       9f2a87927ef46695460c35aa865a2f112b22bfe68dabce88a6ed50cdbe77a300  skills/skill-flow.dot

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1534 alone. The use case that stands holds each section of the one before at the same key, and so does the reply, so the rows that only change an identifier need no more. Then read the rows for §8b, §12a and §12a1 beside the section each names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $1 == "UI-151"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest) / { s = $0; sub(/^(Section|Step|Extension|Interest) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. See that the service says what the text has the agent look for, for `UC-251 §2c1, §4a1: Start the records service`, `UI-143 §2: The reply the service gives when a start fails` and `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/try.sh; bash $P/try.sh` says "so" 12 times, in some half a minute: the 9 where the folder is why, and the 3 where it is not. It builds the binaries in $P, and starts them in four parts at once, each in a network and a home folder of its own, all in $P, so neither the service at 127.0.0.1:4790 of this machine nor its records store is reached.

       main=/home/stag/src/workbench/recs-files-relatedb
       erlang=$main/.worktrees/trf-2026-12-26-binaries-epic-2-story-3/.erlang
       [ -x $erlang/bin/erl ] || { echo "no Erlang at $erlang"; exit 1; }
       [ -e $P/bin/recs-service ] || {
       mkdir -p $P/source $P/bin
       git archive HEAD -- service recs_db packaging LICENSE README.md | tar -x -C $P/source
       cp -r $main/service/deps $P/source/service/; [ ! -d $main/recs_db/deps ] || cp -r $main/recs_db/deps $P/source/recs_db/
       RECS_RELATE_BIN=$main/.relate/bin/relate sh $P/source/packaging/build-binary.sh $P/built $erlang >$P/build.said 2>&1 || { tail $P/build.said; exit 1; }
       cp $P/built/recs-db-linux-amd64 $P/bin/recs-db; cp $P/built/recs-service-linux-amd64 $P/bin/recs-service
       }
       rm -rf $P/try; mkdir -p $P/try
       $main/.relate/bin/relate clone $main/records/store $P/try/store >/dev/null
       cat >$P/trial.sh <<'TRIAL'
       start() { # the case, whether the folder is why, the folder named
         RECS_STORE=$3 timeout 30 recs-service >$P/try/$part.said 2>&1; ended=$?
         names=no folder=$3
         /usr/bin/grep -q RECS_STORE $P/try/$part.said && names=yes
         while [ "${folder#/}" != "$folder" ] && [ "$folder" != "$HOME" ]; do
           /usr/bin/grep -qE "(^|[ '])$folder([^[:alnum:]_.-]|$)" $P/try/$part.said && [ "$folder" != "$HOME/library" ] && names=yes; folder=${folder%/*}
         done
         [ "$ended $names" = "1 $2" ] && echo "so: $1" || echo "not so: $1: $ended $names: $(cat $P/try/$part.said)"
       }
       mkdir -p $HOME/library; cd $HOME/library; git init -q -b main .
       case $part in
       one)
         start 'a relative path names RECS_STORE' yes library/store
         mkdir $HOME/closed; chmod 555 $HOME/closed
         start 'a folder nobody may write in is named' yes $HOME/closed
         start 'a folder that cannot be made is named' yes $HOME/closed/store
         echo x >$HOME/file; start 'a file is named' yes $HOME/file
         start 'a folder below a file is named, by the file' yes $HOME/file/store;;
       two)
         mkdir $HOME/unread; chmod 000 $HOME/unread; start 'a folder nobody may read is named' yes $HOME/unread
         mkdir $HOME/notes; echo x >$HOME/notes/notes.txt; start 'a folder with other files is named' yes $HOME/notes
         mkdir -p $HOME/broken/nodes; echo '{' >$HOME/broken/manifest.json; start 'a records store that cannot be read is named' yes $HOME/broken;;
       three)
         cp -r $P/try/store $HOME/held; RECS_STORE=$HOME/held recs-service >/dev/null 2>&1 & service=$!
         for i in $(seq 100); do recs-db proposals >/dev/null 2>&1 && break; sleep .1; done
         start 'a place that is taken names no folder of theirs' no $HOME/another
         RECS_PLACE=http://127.0.0.1:4999 start 'a records store another service holds is named' yes $HOME/held
         kill $service; wait $service 2>/dev/null;;
       four)
         mkdir docs; echo 127.0.0.1 >docs/records-service.place; start 'a file that names no place names no folder of theirs' no $HOME/another; rm -r docs
         mkdir -p records/store/nodes; echo '{' >records/store/manifest.json; start 'a copy that cannot be read names no folder of theirs' no $HOME/another;;
       esac
       TRIAL
       for part in one two three four; do
         mkdir $P/try/$part
         unshare --user --net --pid --fork --kill-child --mount-proc --map-current-user --keep-caps \
           sh -c 'ip link set lo up; exec setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh \
           env -i P="$P" part=$part PATH="$P/bin:/usr/bin:/bin" HOME="$P/try/$part" LC_ALL=C.UTF-8 bash $P/trial.sh >$P/try/$part.out 2>&1 &
       done; wait
       cat $P/try/one.out $P/try/two.out $P/try/three.out $P/try/four.out; chmod -R u+rwx $P/try

6. Commit the files of step 3 together, by their names, for `UC-260 §8b, §12a, §12a1: Start a system's records from its reification` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
