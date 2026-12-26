---
carried-out: 4f238a2ffbb0bca3a2a237f387f797941d4bfd90
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-4, on the branch trf-2026-12-26-kickstart-story-4, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is tagged, published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-26T18:17:53.296185084Z/epic-3-story-7-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-260 §8b, §10b3, §12a1: Start a system's records from its reification` and `BR-256 §4: However the service ends, nothing it started still holds its records store`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 5 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(/usr/bin/grep -cF -- "$2" skills/recs-kickstart/references/$1)" 1 "$3"; }
       has the-service.md 'a file in that folder or a folder above it, that folder is why' 'a reply that names a file in the folder is read as naming the folder'
       has the-service.md 'Where the service has started on it before, the records are in it: ask for no other folder; have them stop the service started before' 'a folder that holds the records is kept'
       has the-service.md 'Where it has not, and they named the folder themselves, tell them that it is why, ask again where the records store is kept' 'another folder is asked for at a first start alone'
       has ../SKILL.md 'that the start of the records is not finished, as the copy is not committed; try no second time' 'where the copy fails the start of the records is not said to be done'
       say "$(/usr/bin/grep -c '^BR-256,4,skills/recs-kickstart/references/the-service.md,21,23$' docs/reification-skills-map.csv)" 1 'the map has the lines'

2. What references/the-service.md says of a start that fails, what 9 of SKILL.md has the agent say of a copy that fails, and the row of the reification map, for the records step 1 names, `UC-251 §4a1: Start the records service` and `IO-170 §first, §last: A reification map`. From inferences 447 and 448. Run `block 2 | bash`, once; then `bash $P/checks.sh` says "so" 5 times, `git status --short` shows the files named in 3 alone, but for epic-3-story-7-checks.md where another agent writes it, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       cat >$P/edit.py <<'PY'
       def swap(path, old, new):
           text = open(path, encoding='utf-8').read()
           assert text.count(old) == 1, (path, old, text.count(old))
           open(path, 'w', encoding='utf-8').write(text.replace(old, new))
       SERVICE = 'skills/recs-kickstart/references/the-service.md'
       swap(SERVICE, """Where it says how to start, that is what they do; where it names `RECS_STORE`, the folder of their own they named for the records store, or a folder above it, that folder is why: tell them so, ask again where the records store is kept, as 3 of the skill says, and go on from there to the start, with the vision and the names as they agreed to them; where it names something else to put right, that is put right before they start it again; where it names nothing to put right, show it to them and stop.""", """Where it says how to start, that is what they do. Where it names `RECS_STORE`, the folder of the records store, a file in that folder or a folder above it, that folder is why. Where the service has started on it before, the records are in it: ask for no other folder; have them stop the service started before, which may still run and hold it, and start again, and where that fails too, show them what it said and stop. Where it has not, and they named the folder themselves, tell them that it is why, ask again where the records store is kept, as 3 of the skill says, and go on from there to the start, with the vision and the names as they agreed to them. Otherwise, where it names something to put right, that is put right before they start it again; where it names nothing to put right, show it to them and stop.""")
       swap('skills/recs-kickstart/SKILL.md', """and that the copy is not committed; try no second time""", """and that the start of the records is not finished, as the copy is not committed; try no second time""")
       swap('docs/reification-skills-map.csv', f'BR-256,4,{SERVICE},23,23\n', f'BR-256,4,{SERVICE},21,23\n')
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       28f894fcf3bc3e1cebc3ded0d24407ed25a7c27d6b799c5356f9e46a3fbe811b  docs/reification-skills-map.csv
       9666267db88c2c6b5aaa83ea78287ed92ded37b961ec461ac5a6505211e548b7  skills/recs-kickstart/SKILL.md
       5ec08ec3aeab32112455ac41c0f1b5ade65bec408b396d0ba9e4af2b452dfcce  skills/recs-kickstart/references/the-service.md

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1534 alone. The text keeps its number of lines, so no other row moves.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $1 == "UI-151"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest) / { s = $0; sub(/^(Section|Step|Extension|Interest) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. See that the service does what the text rests on, for `UC-260 §10b1, §10b2, §10b3: Start a system's records from its reification`, `BR-256 §4: However the service ends, nothing it started still holds its records store` and `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/try.sh; bash $P/try.sh` says "so" 7 times, in some half a minute: 4 for a folder of the record keeper's own, and 3 for the one docs/records-store.name names. It builds the binaries in $P, and starts them in two parts at once, each in a network and a home folder of its own, all in $P, so neither the service at 127.0.0.1:4790 of this machine nor its records store is reached.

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
       cat >$P/trial.sh <<'TRIAL'
       say() { if [ "$1" = "$2" ]; then echo "so: $part: $3"; else echo "not so: $part: $3: $1"; fi; }
       up() { for i in $(seq 100); do recs-db proposals >/dev/null 2>&1 && return; sleep .1; done; echo "not so: $part: it answers: $(cat $HOME/said)"; }
       stands() { recs-db show UL-1 2>&1 | sed -n '1p;2s/ since .*//p' | tr '\n' ' '; }
       mkdir -p $HOME/library/docs; cd $HOME/library; git init -q -b main .
       case $part in
       own) export RECS_STORE=$HOME/libstore; folder=$RECS_STORE;;
       named) echo lending-library-7k3m9x2q >docs/records-store.name; folder=$HOME/.local/share/the-recs-files/stores/lending-library-7k3m9x2q;;
       esac
       cat >$HOME/loan.org <<'END'
       #+TITLE: The lending library keeps loans
       #+SOURCE_RECORD: ?borrow

       * ?lending Lending
       :PROPERTIES:
       :KIND: BC
       :END:
       Gives the people who lend a library's books one place to see who holds each book.

       * ?loan Loan
       :PROPERTIES:
       :KIND: UL
       :BELONGS_TO: ?lending
       :END:
       A book a person has taken home and not yet brought back.

       * ?borrow Borrow a book
       :PROPERTIES:
       :KIND: UC
       :USES: ?loan
       :END:
       ** Primary actor
       Librarian

       ** Scope
       The lending library

       ** Level
       User goal

       ** Trigger
       A person asks for a book.

       ** Main success scenario
       1. The librarian writes down the [[?loan][loan]].
       END
       recs-service >$HOME/said 2>&1 & first=$!; up
       recs-db propose $HOME/loan.org >$HOME/proposed 2>&1 && recs-db accept TRF-1 >>$HOME/proposed 2>&1 || cat $HOME/proposed
       say "$(stands)" 'UL-1: Loan Accepted ' 'the service starts on the folder, and a record is accepted'
       echo http://127.0.0.1:4800 >docs/records-service.place
       timeout 30 recs-service >$HOME/second 2>&1; ended=$?
       say "$ended $(cat $HOME/second)" "1 the service did not start: storage locked: $folder/.cypherlite.writer" 'at another place, with the first still running, it does not start, and names a file in the folder'
       if [ $part = own ]; then
         RECS_STORE=$HOME/another recs-service >$HOME/said 2>&1 & other=$!; up
         say "$(stands)" 'no record UL-1 ' 'on another folder it starts, and the record is not there'
         kill $other; wait $other 2>/dev/null
       fi
       kill $first; wait $first 2>/dev/null
       recs-service >$HOME/said 2>&1 & second=$!; up
       say "$(stands)" 'UL-1: Loan Accepted ' 'once the first is stopped it starts at the other place, and the record stands'
       kill $second; wait $second 2>/dev/null
       TRIAL
       for part in own named; do
         mkdir $P/try/$part
         unshare --user --net --pid --fork --kill-child --mount-proc --map-current-user --keep-caps \
           sh -c 'ip link set lo up; exec setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh \
           env -i P="$P" part=$part PATH="$P/bin:/usr/bin:/bin" HOME="$P/try/$part" LC_ALL=C.UTF-8 bash $P/trial.sh >$P/try/$part.out 2>&1 &
       done; wait
       cat $P/try/own.out $P/try/named.out

6. Commit the files of step 3 together, by their names, for `UC-260 §8b, §10b3, §12a1: Start a system's records from its reification` and `BR-256 §4: However the service ends, nothing it started still holds its records store`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
