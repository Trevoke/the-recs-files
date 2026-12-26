Every check runs on a service, records store, network and `HOME` made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives; the service that answers at `127.0.0.1:4790` of this machine is never asked, and the one of the checks answers at `127.0.0.1:4900`, in their own network alone.

Set-up, once for the file; its commands are for bash, and the four spaces before each line are no part of it. `REV` is the revision checked. Where it says STOP, run nothing more.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; COPY=$W/records/store; mkdir $S/home $S/tmp $S/s
    git clone -q --no-checkout $R $W && git -C $W checkout -q -b checks $(git -C $R rev-parse $REV) && git -C $W remote remove origin
    git -C $W config user.name Ola; git -C $W config user.email ola@library.example
    cp -a $R/service/deps $W/service/deps; ln -s $R/.relate $W/.relate
    echo http://127.0.0.1:4900 >$W/docs/records-service.place; git -C $W add docs/records-service.place; git -C $W commit -qm 'A place for the checks'; FIRST=$(git -C $W rev-parse HEAD)
    LIVE=$S/home/.local/share/the-recs-files/stores/$(cat $W/docs/records-store.name)
    E=$(cd $W/service && dirname "$(asdf which mix)"); X=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    # in: runs a command in the network and the HOME of the checks
    cat >$S/in <<END
    #!/bin/bash
    exec nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials env -i HOME=$S/home TMPDIR=$S/tmp LANG=C.UTF-8 PATH=$E:$X:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate "\$@"
    END
    chmod +x $S/in
    [ "$($S/in readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && [ -z "$($S/in ss -Hltn)" ] && echo "a network of its own" || echo "STOP"
    (cd $W/service && $S/in mix compile) && (cd $W/recs_db && $S/in mix escript.build)
    db() { (cd $W/recs_db && $S/in ./recs-db "$@"); }
    relate() { $S/in $R/.relate/bin/relate "$@"; }
    # start [NAME=VALUE]: starts the service in $W, and waits until it answers; stop: ends it
    start() { (cd $W/service; exec $S/in env "$@" mix run --no-halt </dev/null >$S/log 2>&1) & V=$!
      for i in $(seq 120); do kill -0 $V 2>/dev/null || { echo "the service did not start"; cat $S/log; return 1; }
        $S/in curl -s -m 2 -o /dev/null 127.0.0.1:4900/projections/ADR && return 0; sleep .5; done; echo "no answer in a minute"; return 1; }
    stop() { kill $V; wait $V; }
    # propose TITLE: proposes a use case of that title, and says which proposal that made
    propose() { printf '#+TITLE: %s\n#+SOURCE_RECORD: ?one\n\n* ?one %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The librarian does it.\n' "$1" "$1" >$S/one.org; db propose $S/one.org; }
    # save NAME: keeps the records store as it now is under that name; hold NAME: has the service write a records store as kept under it, with no copy in $W; put NAME: puts one there as the copy
    save() { relate clone $LIVE $S/s/$1; }
    hold() { stop; rm -rf $LIVE $COPY; relate clone $S/s/$1 $LIVE && start; }
    put() { rm -rf $COPY; relate clone $S/s/$1 $COPY; }
    # half: leaves the copy half merged, of one branch that holds the copy "made" and one that holds "agreed"; whole: gives $W back as it was checked out
    half() { whole; for one in made agreed; do git -C $W checkout -q -b $one $FIRST; put $one; git -C $W add -A records/store; git -C $W commit -qm $one; done; git -C $W merge made; }
    whole() { git -C $W reset -q --hard; git -C $W checkout -q checks; git -C $W reset -q --hard $FIRST; git -C $W branch -q -D made agreed 2>/dev/null; rm -rf $COPY; git -C $W checkout -q -- records/store; }
    # check [OPTION]: runs check copy in $W, and shows its standard output, its standard error and its exit status
    check() { db "$@" check copy >$S/out 2>$S/err; echo "status $?"; echo "output:"; cat $S/out; echo "error:"; cat $S/err; }
    start && save first
    propose "Return a book" && save made
    hold first && propose "Lend a book"     # names the proposal, TRF-N
    db accept TRF-N && save agreed          # with the N it named

The records stores kept are `first`, as the checkout brings it; `made`, which holds one record change more, the one that made the proposal "Return a book"; and `agreed`, which holds two more than `first`, those that made and accepted the proposal "Lend a book". In every check the answer is one line on standard output, and nothing is on standard error, as `IO-182: Exit statuses and streams of recs-db` gives.

1. Run `hold agreed; whole; check`, so that the copy is as a checkout brings it and lacks what the records store has since gained: it says "The copy at records/store holds no record change the records store lacks.", with exit status 0, as `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks` and `UC-257 §8: Agree to a proposal` say.
2. Run `hold first; put made; check`, so that the copy holds every record change of the records store and one more, which made a proposal: it says "The copy at records/store holds a record change the records store lacks.", with exit status 1, as `UI-150: The reply that says whether the copy holds a record change the records store lacks` and `UC-257 §8b: Agree to a proposal` say.
3. Run `hold agreed; put made; check`, so that each holds a record change the other lacks: it says and ends the same as in 2, as `UC-257 §8b: Agree to a proposal` says.
4. Run `hold agreed; check`, with no copy in the worktree: it says "There is no copy at records/store.", with exit status 0, as `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` and `UC-257 §8a: Agree to a proposal` say.
5. Run `stop; put agreed; start RECS_STORE=$COPY; check`, so that what is at `records/store` is the records store the service writes: it says and ends the same as in 4, as `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` says. Then run `stop; whole; start`.
6. Run `hold agreed; half; check`, so that the copy is left half merged: it says "The copy at records/store cannot be read: " and then why, as what failed says it, which holds "key must be a string", with exit status 1, as `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks` and `UC-257 §8c: Agree to a proposal` say. Then run `whole`.
7. Run `check --json` in the situations of 1, 2, 4 and 6: each time the exit status is the one found there, and the one line is either one JSON value or the very words found there, as `UI-150: The reply that says whether the copy holds a record change the records store lacks` and `IO-179: recs-db's answer under --json` say.

At the end, run `stop; kill $(cat $S/ns.pid); chmod -R u+w $S; rm -rf $S`.
