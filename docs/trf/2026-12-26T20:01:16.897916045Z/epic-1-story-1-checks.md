Every check runs on a service, records stores, a network and a `HOME` made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives; the service that answers at `127.0.0.1:4790` of this machine is never asked, and the one of the checks answers at `127.0.0.1:4900`, in their own network alone.

Set-up, once for the file; its commands are for bash, all in one shell with the checks, and the four spaces before each line are no part of it. `REV` is the revision checked. Where it says STOP, run nothing more but the last line of this file.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; COPY=$W/records/store; mkdir $S/home $S/tmp $S/s
    git clone -q --no-checkout $R $S/repo && git -C $S/repo remote remove origin && git -C $S/repo worktree add -q -b checks $W $(git -C $R rev-parse $REV)
    git -C $W config user.name Ola; git -C $W config user.email ola@library.example
    cp -a $R/service/deps $W/service/deps; ln -s $R/.relate $W/.relate
    echo http://127.0.0.1:4900 >$W/docs/records-service.place; git -C $W add docs/records-service.place; git -C $W commit -qm 'A place for the checks'; FIRST=$(git -C $W rev-parse HEAD)
    LIVE=$S/home/.local/share/the-recs-files/stores/$(cat $W/docs/records-store.name)
    E=$(cd $W/service && dirname "$(asdf which mix)"); X=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    # in: runs a command in the network and the HOME of the checks, with no capability
    cat >$S/in <<END
    #!/bin/bash
    exec nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME=$S/home XDG_CONFIG_HOME=$S/home/.config TMPDIR=$S/tmp LANG=C.UTF-8 PATH=$E:$X:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate "\$@"
    END
    chmod +x $S/in
    [ "$($S/in readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && [ -z "$($S/in ss -Hltn)" ] && [ "$($S/in grep CapEff /proc/self/status | tr -d '0[:space:]')" = CapEff: ] && echo "a network of its own" || echo "STOP"
    (cd $W/service && $S/in mix compile) && (cd $W/recs_db && $S/in mix escript.build)
    db() { (cd $W/recs_db && $S/in ./recs-db "$@"); }
    relate() { $S/in $R/.relate/bin/relate "$@"; }
    # start [NAME=VALUE]: starts the service in $W, and waits until it answers, or shows its exit status, standard output and standard error where it ends first; stop: ends it
    start() { (cd $W/service; exec $S/in env "$@" mix run --no-halt </dev/null >$S/start.out 2>$S/start.err) & V=$!
      for i in $(seq 90); do kill -0 $V 2>/dev/null || { wait $V; echo "did not start, status $?"; echo "output:"; cat $S/start.out; echo "error:"; cat $S/start.err; V=; return 1; }
        $S/in curl -s -m 2 -o /dev/null 127.0.0.1:4900/projections/ADR && { echo started; return 0; }; sleep .5; done; echo "no answer in 45 seconds"; return 1; }
    stop() { [ -z "$V" ] || { kill $V; wait $V; V=; } 2>/dev/null; }
    # second: starts another service at a place of its own, on the folder the first one writes, and shows its exit status, standard output and standard error; status 124 is one still running after 45 seconds, then ended
    second() { (cd $W/service; exec timeout 45 $S/in env RECS_PLACE=http://127.0.0.1:4901 mix run --no-halt </dev/null >$S/second.out 2>$S/second.err); echo "status $?"; echo "output:"; cat $S/second.out; echo "error:"; cat $S/second.err; }
    # accept TITLE: proposes a use case of that title, and accepts the proposal
    accept() { printf '#+TITLE: %s\n#+SOURCE_RECORD: ?one\n\n* ?one %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The librarian does it.\n' "$1" "$1" >$S/one.org; db accept $(db propose $S/one.org | grep -o 'TRF-[0-9]*' | head -1); }
    # save NAME: keeps the records store the service writes, as it now is, under that name
    save() { rm -rf $S/s/$1; relate clone $LIVE $S/s/$1; }
    # none: stops the service, and leaves no records store and no copy; hold NAME: puts a records store as kept under that name in the folder of the one the service writes; put NAME: puts one at records/store, as the copy
    none() { stop; whole; rm -rf $LIVE $COPY; }
    hold() { mkdir -p $(dirname $LIVE); relate clone $S/s/$1 $LIVE; }
    put() { rm -rf $COPY; relate clone $S/s/$1 $COPY; }
    # half: leaves the copy half merged, of one branch that holds the copy "lend" and one that holds "renew", so that it cannot be read; whole: gives $W back as it was checked out
    half() { whole; for one in lend renew; do git -C $W checkout -q -b $one $FIRST; put $one; git -C $W add -A records/store; git -C $W commit -qm $one; done; git -C $W merge lend >/dev/null 2>&1; [ -n "$(git -C $W ls-files -u records/store)" ] && echo "the copy is half merged" || echo STOP; }
    whole() { git -C $W reset -q --hard; git -C $W checkout -q checks; git -C $W reset -q --hard $FIRST; git -C $W branch -q -D lend renew 2>/dev/null; rm -rf $COPY; git -C $W checkout -q -- records/store; }
    # sums DIR: every file under it with its checksum; before: notes how the copy is; same: says whether it is still so
    sums() { (cd $1 && find . -type f -exec sha256sum {} + | sort -k 2); }
    before() { BEFORE=$(sums $COPY); }
    same() { [ -n "$BEFORE" ] && [ "$(sums $COPY)" = "$BEFORE" ] && echo "the copy is as it was" || echo "the copy has changed"; }
    # titles: says which of the two use cases made below stands in the records store the service writes
    titles() { db projection UC | grep -oE 'Lend a book|A loan renews twice' | sort -u; }
    # check: runs check copy in $W, and shows its exit status, its standard output and its standard error
    check() { db check copy >$S/out 2>$S/err; echo "status $?"; echo "output:"; cat $S/out; echo "error:"; cat $S/err; }
    none; whole; start && save first
    accept "Lend a book" && save lend
    none; hold first; start && accept "A loan renews twice" && save renew

The records stores kept are `first`, as the checkout brings it; `lend`, which holds two record changes more, those that made and accepted the proposal "Lend a book"; and `renew`, which holds two more than `first` too, those that made and accepted the proposal "A loan renews twice". So `lend` and `renew` each hold a record change the other lacks. At its end the set-up says "started" twice, and that each proposal was accepted. In the checks, `$COPY` is `records/store` in the worktree the service is started in, and `$LIVE` the folder of the records store the service writes.

1. Run `none; put lend; mkdir $S/repo/records; relate clone $S/s/renew $S/repo/records/store; start; titles; rm -rf $S/repo/records`, so that the folder holds no records store, the copy in the worktree the service is started in holds "Lend a book", and another worktree of the repository holds another copy: it says "started", then "Lend a book" alone, as `BR-270 §1: A start reads the copy only where the records store is missing`, `BR-272 §2: A first start with no copy makes an empty records store` and `UC-261 §3a: Start the records service` say.
2. Run `none; hold lend; put renew; before; start; titles; same; check`, so that each holds a record change the other lacks: it says "started", then "Lend a book" alone, then "the copy is as it was", and `check` still says "The copy at records/store holds a record change the records store lacks.", as `BR-270 §2: A start reads the copy only where the records store is missing` and `UC-261 §3: Start the records service` say.
3. Run `none; hold lend; half; before; start; titles; same`, so that the records store is there and the copy cannot be read: it says "the copy is half merged", "started", then "Lend a book" alone, then "the copy is as it was", as `BR-270 §3: A start reads the copy only where the records store is missing` says.
4. Run `none; hold first; put lend; before; start; titles; same`, so that the copy holds every record change of the records store and more: it says "started", then neither title, then "the copy is as it was", as `BR-270 §4: A start reads the copy only where the records store is missing` says.
5. Run `none; ls -d $LIVE; start; for k in UC BR UI SG IO DD PERF UL BC ADR; do db projection $k; done; db proposals`, so that there is neither a records store nor a copy: `ls` finds no such folder, it says "started", and then no record of any kind and no proposal is listed, as `BR-272 §1: A first start with no copy makes an empty records store` and `UC-261 §3b: Start the records service` say.
6. Run `none; half; before; start; same`, so that the folder holds no records store and the copy cannot be read: it says "the copy is half merged", then "did not start, status 1", with nothing under "output:" and, under "error:", one line, "the service did not start: " and then why, which holds "key must be a string"; then "the copy is as it was", as `UC-261 §3c: Start the records service`, `UI-143: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
7. Run `none; put lend; mkdir -p $LIVE; echo mine >$LIVE/notes.txt; start; titles; ls $LIVE/notes.txt`, so that the folder holds a file a person put there and nothing else: it says "started", then "Lend a book" alone, and `ls` finds no such file, as `BR-271 §1, §2: The records store's folder is the service's own, and is replaced whole` say.
8. Run `none; hold lend; echo mine >$LIVE/notes.txt; put lend; start; titles; cat $LIVE/notes.txt`, so that the folder holds the records store and that file: it says "started", then "Lend a book" alone, then "mine", as `BR-271 §3: The records store's folder is the service's own, and is replaced whole` says.
9. Run `none; put lend; mkdir -p $LIVE; echo mine >$LIVE/../notes.txt; start; titles; cat $LIVE/../notes.txt; rm $LIVE/../notes.txt`, so that the folder holds nothing and the file is beside it: it says "started", then "Lend a book" alone, then "mine", as `BR-271 §4: The records store's folder is the service's own, and is replaced whole` says.
10. Run `none; hold lend; put lend; before; start; second; same; titles`, so that the records store is there, open in another process, when the second service is started, and the copy could be read: after "started", the second start says "status 1", with nothing under "output:" and, under "error:", one line, "the service did not start: " and then why; then "the copy is as it was", and the first service still answers with "Lend a book" alone, as `UC-261 §4a: Start the records service`, `UI-143: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails` and `BR-256 §4: However the service ends, nothing it started still holds its records store` say.
11. Run `none; half; mkdir -p $(dirname $LIVE); mv $COPY $LIVE; put lend; before; start; same`, so that the service cannot start on the records store it writes, which is there half merged, and the copy could be read: it says "the copy is half merged", of what is then moved to the folder, then "did not start, status 1", with nothing under "output:" and, under "error:", one line, "the service did not start: " and then why, which holds "key must be a string"; then "the copy is as it was", as `UC-261 §4a: Start the records service`, `UI-143: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails` and `BR-270: A start reads the copy only where the records store is missing` say.
12. Run `none; hold lend; put first; start; check`, so that the copy lacks what the records store has since gained: after "started", it says "status 0" and, under "output:", the one line "The copy at records/store holds no record change the records store lacks.", with nothing under "error:", as `UC-262 §8: Agree to a proposal` and `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks` say.
13. Run `none; hold first; start; put lend; check`, so that the copy holds record changes the records store lacks: after "started", it says "status 1" and, under "output:", the one line "The copy at records/store holds a record change the records store lacks.", with nothing under "error:", as `UC-262 §8b: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks` say.
14. Run `none; hold lend; start; check`, with no copy in the worktree: after "started", it says "status 0" and, under "output:", the one line "There is no copy at records/store.", with nothing under "error:", as `UC-262 §8a: Agree to a proposal` and `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` say.
15. Run `none; put lend; start RECS_STORE=$COPY; check`, so that what is at `records/store` is the records store the service writes: it says the same as in 14, as `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` says.
16. Run `none; hold lend; start; half; check`, so that the copy cannot be read: after "started" and "the copy is half merged", it says "status 1" and, under "output:", the one line "The copy at records/store cannot be read: " and then why, which holds "key must be a string", with nothing under "error:", as `UC-262 §8c: Agree to a proposal` and `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks` say.

At the end, run `stop; kill $(cat $S/ns.pid); chmod -R u+w ${S:?}; rm -rf ${S:?}`.
