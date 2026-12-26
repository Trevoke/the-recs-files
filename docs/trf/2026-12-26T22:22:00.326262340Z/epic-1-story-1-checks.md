Every check runs on a service, records stores, a network and a `HOME` made for the checks, under `$S`, and in a clone of the repository made there, as `BR-247 §1: Reification checks run on a records store of their own` gives. The service that answers at `127.0.0.1:4790` of this machine is never asked. The service can take away the folder it is given: `RECS_STORE` only ever names a folder under `$S`, and `start` refuses any other.

Set-up, once for the file; its commands are for bash, and the four spaces before each line are no part of it. `REV` is the revision checked. Where it says STOP, run nothing more. Where a check is run in another shell than the set-up, run `. $S/words` there first, with the `S` the set-up shows.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir $S/home $S/tmp $S/s $S/bin; echo "S=$S"
    git clone -q --no-checkout $R $W && git -C $W checkout -q -b checks $(git -C $R rev-parse $REV) && git -C $W remote remove origin
    git -C $W config user.name Ola; git -C $W config user.email ola@library.example
    cp -a $R/service/deps $W/service/deps; cp -L $R/.relate/bin/relate $S/bin/relate
    echo http://127.0.0.1:4900 >$W/docs/records-service.place; git -C $W add docs/records-service.place; git -C $W commit -qm 'A place for the checks'
    E=$(cd $W/service && dirname "$(asdf which mix)"); X=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    # in: runs a command in the network and the HOME of the checks, with no capability
    cat >$S/in <<END
    #!/bin/bash
    exec nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials setpriv --ambient-caps=-all --inh-caps=-all env -i HOME=$S/home XDG_CONFIG_HOME=$S/home/.config RELATE_TELEMETRY=0 TMPDIR=$S/tmp LANG=C.UTF-8 PATH=$E:$X:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_OFFLINE=1 RECS_RELATE_BIN=$S/bin/relate "\$@"
    END
    chmod +x $S/in
    cat >$S/words <<END
    S=$S; W=$W
    END
    cat >>$S/words <<'END'
    COPY=$W/records/store; STORES=$S/home/.local/share/the-recs-files/stores; LIVE=$STORES/$(cat $W/docs/records-store.name)
    db() { (cd $W/recs_db && $S/in ./recs-db "$@"); }
    relate() { $S/in $S/bin/relate "$@"; }
    # start [NAME=VALUE ...]: starts the service in $W, or in the checkout D names; says "it answers", or else its exit status and what it wrote
    start() { local a p=4900 n=$S/start.$(date +%s%N)
      for a in "$@"; do case $a in RECS_STORE=$S/?*) ;; RECS_STORE=*) echo "STOP: $a is not under $S"; return 9;; RECS_PLACE=*) p=${a##*:};; esac; done
      ( cd ${D:-$W}/service; $S/in env "$@" mix run --no-halt </dev/null >$n.out 2>$n.err & echo $! >$S/v.$p; wait $!; echo $? >$n.status ) &
      for a in $(seq 240); do [ -s $n.status ] && { rm -f $S/v.$p; echo "status $(cat $n.status)"; echo "output:"; cat $n.out; echo "error:"; cat $n.err; return 1; }
        $S/in curl -s -m 2 -o /dev/null 127.0.0.1:$p/projections/ADR && { echo "it answers"; return 0; }; sleep .25; done; echo "no answer in a minute"; return 1; }
    # stop: ends the service, and waits until it has ended
    stop() { local v; for v in $S/v.*; do [ -e $v ] || continue; kill $(cat $v) 2>/dev/null; while kill -0 $(cat $v) 2>/dev/null; do sleep .1; done; rm $v; done; }
    # tree FOLDER: one line that is the same only while every file and folder in it is
    tree() { (cd "$1" && { find . -path ./service/_build -prune -o -printf '%y %p %l\n' | sort; find . -path ./service/_build -prune -o -type f -print0 | sort -z | xargs -0r sha256sum; } | sha256sum); }
    # same FOLDER LINE: says whether what the folder holds is as it was when tree gave that line
    same() { [ "$(tree "$1")" = "$2" ] && echo "as it was" || echo "NOT as it was"; }
    # lay STORE COPY: ends the service, and lays out the records store and the copy, each as kept under that name in $S/s, or none where it says none
    lay() { stop; chmod -R u+w $STORES $COPY 2>/dev/null; rm -rf $STORES $COPY; mkdir -p $STORES
      [ $1 = none ] || cp -a $S/s/$1 $LIVE; [ $2 = none ] || cp -a $S/s/$2 $COPY; }
    # cut SECONDS: starts the service and kills it that long after it first puts anything among the folders of the records stores; shows what it left there
    cut() { ( cd $W/service; exec $S/in mix run --no-halt </dev/null >/dev/null 2>&1 ) & local v=$!
      while kill -0 $v 2>/dev/null && [ -z "$(ls -A $STORES)" ]; do :; done; sleep $1; kill -9 $v; wait $v 2>/dev/null; (cd $STORES && find . -mindepth 1); }
    # holds: says what the record that the kept records stores differ in is in the records store the service writes
    holds() { db show $(cat $S/id) | head -2; }
    # check: runs check copy, and shows its standard output, its standard error and its exit status
    check() { db check copy >$S/c.out 2>$S/c.err; echo "status $?"; echo "output:"; cat $S/c.out; echo "error:"; cat $S/c.err; }
    # add TITLE: a use case of that title is proposed and accepted
    add() { printf '#+TITLE: %s\n#+SOURCE_RECORD: ?one\n\n* ?one %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The librarian does it.\n' "$1" "$1" >$S/one.org
      db propose $S/one.org | tee $S/p; db accept $(grep -o 'TRF-[0-9]*' $S/p | head -1); grep -o 'UC-[0-9]*' $S/one.org | head -1 >$S/id; }
    END
    . $S/words
    [ "$($S/in readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && [ -z "$($S/in ss -Hltn)" ] && $S/in grep -q '^CapEff:[[:space:]]*0*$' /proc/self/status && echo "a network of its own, and no capability" || echo "STOP"
    (cd $W/service && $S/in mix compile) && (cd $W/recs_db && $S/in mix escript.build)
    cp -a $COPY $S/s/checkout; cp -a $S/s/checkout $S/s/unnamed; rm $S/s/unnamed/manifest.json; cp -a $S/s/unnamed $S/s/bare; rm -rf $S/s/bare/.relate
    start && relate clone $LIVE $S/s/first
    add "Lend a book" && relate clone $LIVE $S/s/lent
    lay first none; start && add "Return a book" && relate clone $LIVE $S/s/returned
    stop
    for one in lent returned; do git -C $W checkout -q -b $one checks; rm -rf $COPY; cp -a $S/s/$one $COPY; git -C $W add -A records/store; git -C $W commit -qm $one; done
    git -C $W merge -q lent; cp -a $COPY $S/s/half; git -C $W reset -q --hard; git -C $W checkout -q checks

The set-up keeps these under `$S/s`, each a records store or a copy to lay out: `first`, as the checkout brings it; `lent`, which holds two record changes more, those in which the use case "Lend a book" was proposed and accepted; `returned`, which holds two others more, those of "Return a book"; `half`, a copy half merged of those two; and `unnamed` and `bare`, the copy of the checkout with no `manifest.json`, `bare` with no `.relate` folder either. The two use cases have one identifier, so `holds` tells by the title which of them the records store holds. `check` shows nothing under "error:" in any check.

1. Run `lay none lent; start; holds`, so that the folder of the records store is not there and the copy holds "Lend a book": the service answers, and `holds` says "Lend a book", and that it is accepted, as `UC-265 §3a: Start the records service`, `BR-270 §1: A start reads the copy only where the records store is missing` and `BR-272 §2: A first start with no copy makes an empty records store` say.
2. With the service of 1 still running, run `check`, so that the copy holds nothing the records store lacks: status 0, and the output "The copy at records/store holds no record change the records store lacks.", as `UC-262 §8: Agree to a proposal` and `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks` say.
3. Run `lay returned lent; A=$(tree $COPY); start; holds; same $COPY "$A"`, so that each holds a record change the other lacks: the service answers, `holds` says "Return a book", and that it is accepted, and the copy is as it was, as `UC-265 §3: Start the records service` and `BR-270 §2: A start reads the copy only where the records store is missing` say.
4. With the service of 3 still running, run `check`: status 1, and the output "The copy at records/store holds a record change the records store lacks.", as `UC-262 §8b: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks` say.
5. Run `lay first lent; A=$(tree $COPY); start; holds; same $COPY "$A"`, so that the copy holds every record change of the records store and more: the service answers, `holds` shows no "Lend a book", as the records store does not hold it, and the copy is as it was, as `BR-270 §4: A start reads the copy only where the records store is missing` says.
6. Run `lay lent half; A=$(tree $COPY); start; holds; same $COPY "$A"`, so that the records store is there and the copy, half merged, cannot be read: the service answers, `holds` says "Lend a book", and that it is accepted, and the copy is as it was, as `BR-270 §3: A start reads the copy only where the records store is missing` says.
7. With the service of 6 still running, run `check; same $COPY "$A"`: status 1, the output one line that opens with "The copy at records/store cannot be read: " and then says why, and the copy is as it was, as `UC-262 §8c: Agree to a proposal` and `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks` say.
8. Run `lay none half; A=$(tree $COPY); start; same $COPY "$A"`, so that the records store is missing and the copy cannot be read: it does not answer, and ends with status 1, nothing on its output and one line on its error, which opens with "the service did not start: " and then says why; and the copy is as it was, as `UC-265 §3c: Start the records service`, `UI-152: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say. Then run `rm -rf $COPY; cp -a $S/s/lent $COPY; start; holds`, so that the copy can be read again: the service answers, and `holds` says "Lend a book", as what the start before left does not count, as `BR-273: A start takes only a folder not there or empty` says.
9. Run `for one in unnamed bare; do lay none $one; start; diff -r $S/s/$one $COPY; done`, so that the folder at `records/store` holds the data files of the copy and no `manifest.json`, first with the copy's `.relate` folder and then without it, and the records store is missing: both times it does not answer, and ends with status 1, nothing on its output and one line on its error, which opens with "the service did not start: " and then says why, and the folder at `records/store` is as it was, `diff` showing nothing but, at most, a lock file written there ("Only in" and then `.cypherlite.lock`), without which a committed copy does not open, as `ADR-203 §Consequences: Copy the records store with relate clone while the service runs` says; the service starts neither on an empty records store nor on one that lacks what the copy held, as `UC-265 §3c: Start the records service` and its success guarantee, `UI-152: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
10. Run `lay lent none; start; for one in unnamed bare; do rm -rf $COPY; cp -a $S/s/$one $COPY; check; done`, so that the folder at `records/store` is each of the two of 9 in turn, and the records store is there: both times status 1, and the output one line that opens with "The copy at records/store cannot be read: " and then says why, as `UC-262 §8c: Agree to a proposal` and `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks` say.
11. Run `lay none none; start; for k in UC BR UI SG IO DD PERF UL BC ADR; do db projection $k; done; db proposals`, so that neither a records store nor a copy is there: the service answers, no projection lists a record, and there is no open proposal, as `UC-265 §3b: Start the records service` and `BR-272 §1: A first start with no copy makes an empty records store` say.
12. With the service of 11 still running, run `check`: status 0, and the output "There is no copy at records/store.", as `UC-262 §8a: Agree to a proposal` and `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` say.
13. Run `lay none none; mkdir $LIVE; start; db projection UC`, so that the folder of the records store is there and empty, and there is no copy: the service answers, and the projection lists no record, as `UC-265 §3b: Start the records service` says.
14. Run `lay none lent; mkdir $LIVE; echo mine >$LIVE/notes.txt; A=$(tree $LIVE); start; same $LIVE "$A"; echo "$LIVE"`, so that the folder of the records store holds a person's file alone: it does not answer, and ends with status 1, nothing on its output and one line on its error, "the service did not start: [the path `echo` shows] holds other files and no records store; to start in it, move them to another folder"; and the folder, `notes.txt` in it, is as it was, as `UC-265 §3d: Start the records service`, `BR-273 §1: A start takes only a folder not there or empty`, `UI-152 §12: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
15. Run `lay none lent; mkdir $S/stores; cp -a $S/s/returned $S/stores/museum; A=$(tree $S/stores); start RECS_STORE=$S/stores; same $S/stores "$A"; echo "$S/stores"`, so that `RECS_STORE` names the folder above another system's records store: it does not answer, and ends with status 1, nothing on its output and one line on its error, "the service did not start: [the path `echo` shows] holds other files and no records store; to name another folder, set RECS_STORE to it"; and that records store is as it was, as `BR-273 §2: A start takes only a folder not there or empty` and `UI-152 §13: The reply the service gives when a start fails` say.
16. Run `lay none lent; cp -a $W $S/library; (cd $S/library/service && $S/in mix compile); A=$(tree $S/library); D=$S/library start RECS_STORE=$S/library; same $S/library "$A"; echo "$S/library"`, so that `RECS_STORE` names the repository the service is started in, whose `records/store` holds the copy: it ends and says the same as in 15, with the path `echo` shows; and the repository is as it was, as `BR-273 §3: A start takes only a folder not there or empty` and `UI-152 §13: The reply the service gives when a start fails` say.
17. Run `lay none lent; mkdir $LIVE; echo mine >$STORES/notes.txt; start; holds; cat $STORES/notes.txt`, so that the folder of the records store is there and empty, with `notes.txt` beside it: the service answers, `holds` says "Lend a book", and that it is accepted, and `notes.txt` still says "mine", as `BR-273 §4: A start takes only a folder not there or empty` says.
18. Run `for w in 0 0.3; do lay none lent; cut $w; start; holds; done`, so that a first start is cut short, once as soon as it has put anything there and once a little later, and the service is started again: both times the service answers, and `holds` says "Lend a book", and that it is accepted, as `BR-273 §5: A start takes only a folder not there or empty` says.
19. Run `lay lent first; echo mine >$LIVE/notes.txt; start; holds; cat $LIVE/notes.txt`, so that the folder holds the records store and `notes.txt`: the service answers, `holds` says "Lend a book", and that it is accepted, and `notes.txt` still says "mine", as `BR-273 §6: A start takes only a folder not there or empty` says.
20. With the service of 19 still running, run `check`, so that the records store holds record changes the copy lacks, and the copy none it lacks: status 0, and the output "The copy at records/store holds no record change the records store lacks.", as `UC-262 §8: Agree to a proposal` and `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks` say.
21. Run `lay none none; mkdir $S/papers; echo mine >$S/papers/letter.txt; A=$(tree $S/papers); start RECS_STORE=$S/papers; same $S/papers "$A"; echo "$S/papers"`, so that there is no copy and `RECS_STORE` names a folder of papers: it ends and says the same as in 15, with the path `echo` shows; and the folder holds the papers alone, as it did, as `UC-265 §3d: Start the records service`, `BR-273 §7: A start takes only a folder not there or empty` and `UI-152 §13: The reply the service gives when a start fails` say.
22. Run `lay lent returned; start; A=$(tree $COPY); start RECS_PLACE=http://127.0.0.1:4901; holds; same $COPY "$A"`, so that a second service is started on a records store the first has open: the first answers; of the second, it does not answer, and ends with status 1, nothing on its output and one line on its error, which opens with "the service did not start: storage locked"; `holds`, asked of the first, still says "Lend a book", and the copy is as it was, as `UC-265 §4a: Start the records service`, `UI-152: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
23. Run `lay none returned; start RECS_STORE=$COPY; holds; check`, so that what is at `records/store` is the records store the service writes: the service answers, `holds` says "Return a book", and `check` gives status 0 and the output "There is no copy at records/store.", as `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` says.

At the end, run `stop; kill $(cat $S/ns.pid); chmod -R u+w $S; rm -rf "${S:?}"`.
