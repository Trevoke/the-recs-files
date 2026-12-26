Every check runs on a service, records store, network, `HOME` and `XDG_CONFIG_HOME` made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives; the service that answers at `127.0.0.1:4790` of this machine is never asked, and the one of the checks answers at `127.0.0.1:4900`, in their own network alone.

Set-up, once for the file; its commands are for bash, in one shell that stays open for every check, and the four spaces before each line are no part of it. `REV` is the revision checked. Where it says STOP, run nothing more.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; COPY=$W/records/store; LIVE=$S/live/store; mkdir $S/home $S/config $S/tmp $S/kept $S/live
    git clone -q --no-checkout $R $W && git -C $W checkout -q -b checks $(git -C $R rev-parse $REV) && git -C $W remote remove origin
    git -C $W config user.name Ola; git -C $W config user.email ola@library.example
    cp -a $R/service/deps $W/service/deps; ln -s $R/.relate $W/.relate
    E=$(cd $W/service && dirname "$(asdf which mix)"); X=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    # in: runs a command in the network, the HOME and the records store of the checks, with no capability
    cat >$S/in <<END
    #!/bin/bash
    exec nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME=$S/home XDG_CONFIG_HOME=$S/config TMPDIR=$S/tmp LANG=C.UTF-8 PATH=$E:$X:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_OFFLINE=1 RELATE_TELEMETRY=0 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_STORE=$LIVE RECS_PLACE=http://127.0.0.1:4900 "\$@"
    END
    chmod +x $S/in
    [ "$($S/in readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && [ -z "$($S/in ss -Hltn)" ] && $S/in grep -q '^CapEff:[[:space:]]*0*$' /proc/self/status && echo "a network of its own" || echo "STOP"
    (cd $W/service && $S/in mix compile) && (cd $W/recs_db && $S/in mix escript.build)
    db() { (cd $W/recs_db && $S/in ./recs-db --service http://127.0.0.1:4900 "$@" </dev/null); }
    relate() { $S/in $R/.relate/bin/relate "$@"; }
    # begin: starts the service in $W; start: does so, and waits until it answers; stop: ends it
    begin() { (cd $W/service; exec $S/in mix run --no-halt </dev/null >$S/out 2>$S/err) & V=$!; }
    start() { begin; for i in $(seq 100); do kill -0 $V 2>/dev/null || { echo "the service did not start"; cat $S/err; V=; return 1; }
        $S/in curl -sf -m 2 -o /dev/null 127.0.0.1:4900/projections/ADR && { echo "the service answers"; return 0; }; sleep .5; done; echo "no answer"; return 1; }
    stop() { [ -z "$V" ] || { kill $V; wait $V; V=; }; }
    # fails [NAME=VALUE]: starts the service where it is to fail, and shows its exit status, its standard output and its standard error; status 124 is a service that ran on
    fails() { (cd $W/service; timeout -k 5 40 $S/in env "$@" mix run --no-halt </dev/null >$S/out2 2>$S/err2); echo "status $?"; echo "output:"; cat $S/out2; echo "error:"; cat $S/err2; }
    # propose TITLE: proposes a use case of that title, and says which proposal that made
    propose() { printf '#+TITLE: %s\n#+SOURCE_RECORD: ?one\n\n* ?one %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The librarian does it.\n' "$1" "$1" >$S/one.org; db propose $S/one.org; }
    # save NAME: keeps the records store as it now is under that name; hold NAME: puts one kept there as the records store the service writes; put NAME: as the copy
    save() { relate clone $LIVE $S/kept/$1; }
    hold() { stop; rm -rf $LIVE; relate clone $S/kept/$1 $LIVE; }
    put() { rm -rf $COPY; relate clone $S/kept/$1 $COPY; }
    # commit: commits the copy, and checks it out again, so that it is as a checkout brings it
    commit() { git -C $W add -A records/store; git -C $W commit -qm copy; rm -rf $COPY; git -C $W checkout -q -- records/store; }
    # spoil: leaves a conflict mark of git in the copy, so that it cannot be read
    spoil() { sed -i '1i <<<<<<< HEAD' $COPY/manifest.json; }
    # files: each file and folder of the copy, and what each file holds
    files() { (cd $COPY && { find . -type f -exec sha256sum {} + | sort -k2; find . -type d | sort; }); }
    # holds: which of the two made below the records store holds
    holds() { echo "holds:"; db projection UC | grep 'Lend a book'; db proposals | grep 'Return a book'; }
    start && save first
    propose "Return a book" && save made
    hold first; start; propose "Lend a book"     # names the proposal, TRF-N
    db accept TRF-N && save agreed; stop          # with the N it named

The records stores kept are `first`, as the checkout brings it; `made`, which holds one record change more, the one that made the proposal "Return a book"; and `agreed`, which holds two more than `first`, those that made and accepted the proposal "Lend a book". So `holds` names "Lend a book" alone on `agreed`, "Return a book" alone on `made`, and neither on `first`.

1. Run `hold agreed; put made; files >$S/before; start; holds; stop; files | diff $S/before - && echo "as it was"`, so that each holds a record change the other lacks: the service answers, holds "Lend a book" and not "Return a book", and the copy is as it was, as `BR-270 §2: A start reads the copy only where the records store is missing` and `UC-261 §3, §4: Start the records service` say. Then run the same line with `hold first` for `hold agreed`, so that the copy holds every record change of the records store and one more: the service answers, holds neither, and the copy is as it was, as `BR-270 §4: A start reads the copy only where the records store is missing` says.
2. Run `hold agreed; echo mine >$LIVE/notes.txt; put made; spoil; files >$S/before; start; holds; stop; cat $LIVE/notes.txt; files | diff $S/before - && echo "as it was"`, so that the records store is there and the copy cannot be read: the service answers, holds "Lend a book" and not "Return a book", as `BR-270 §3: A start reads the copy only where the records store is missing` says; `notes.txt` still says "mine", as `BR-271 §3: The records store's folder is the service's own, and is replaced whole` says; and the copy is as it was, as `BR-270: A start reads the copy only where the records store is missing` says.
3. Run `put agreed; commit; rm -rf $LIVE; mkdir $LIVE; echo mine >$LIVE/notes.txt; echo mine >$S/live/notes.txt; start; holds; stop; ls -A $LIVE; cat $S/live/notes.txt`, so that the folder holds a person's file and no records store: the service answers and holds "Lend a book", as `UC-261 §3a, §3a1: Start the records service`, `BR-270 §1: A start reads the copy only where the records store is missing` and `BR-272 §2: A first start with no copy makes an empty records store` say; `notes.txt` is gone from the folder, and the one beside it still says "mine", as `BR-271 §1, §4: The records store's folder is the service's own, and is replaced whole` says. Then run `put agreed; commit; rm -rf $LIVE; start; holds; stop`, so that the folder itself is not there: the service answers and holds "Lend a book" again.
4. Run `rm -rf $LIVE $COPY; start; for k in UC BR UI SG IO DD PERF UL BC ADR; do db projection $k; done; db proposals; stop`, so that neither is there: the service answers, and recs-db says of each category that none of its records stands, and then that no proposal is open, as `UC-261 §3b, §3b1: Start the records service` and `BR-272 §1: A first start with no copy makes an empty records store` say.
5. Run `rm -rf $LIVE; put agreed; spoil; files >$S/before; fails; files | diff $S/before - && echo "as it was"`, so that the records store is missing and the copy cannot be read: the status is 1, nothing is on standard output, one line is on standard error, which says "the service did not start: " and then why, and the copy is as it was, as `UC-261 §3c, §3c1: Start the records service`, `UI-143: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say. Then run `put agreed; start; holds; stop`, so that the copy can be read again: the service answers and holds "Lend a book", as the start that failed left no records store in the folder, and `BR-270 §1: A start reads the copy only where the records store is missing` says what comes of that.
6. Run `hold first; put made; files >$S/before; start; fails RECS_PLACE=http://127.0.0.1:4901; holds; stop; files | diff $S/before - && echo "as it was"`, so that a second service is started on a records store the first has open, with a copy that holds more beside it: the second ends with status 1, nothing on standard output, and one line on standard error, which says "the service did not start: " and then why, as `UC-261 §4a, §4a1: Start the records service`, `UI-143: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say; the first runs on, as `BR-256 §4: However the service ends, nothing it started still holds its records store` says, and holds neither; and the copy is as it was, as `BR-270: A start reads the copy only where the records store is missing` says.
7. Run `for t in .3 .6 .9 1.2 1.5 1.8; do rm -rf $LIVE; put agreed; begin; sleep $t; kill -KILL $V; wait $V; echo "killed after $t"; start; holds; stop; done`, so that a start that finds the records store missing is killed on its way, and the service is started again: each time the second start answers and holds "Lend a book", as the guarantees of `UC-261: Start the records service` and `BR-256: However the service ends, nothing it started still holds its records store` say.
8. Run the lines below: the last loop names no citation, so each record a comment of `service/` or `recs_db/` cites stands under the title the comment gives it, as `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else` says. The lines after it are the citations of this epic's records; each section one names is in that record, as `db show ID` gives it.

        hold first; start
        git -C $W grep -hoE '(#|//) *[A-Z]{2,4}-[0-9]+.*' $REV -- service recs_db | sed -E 's,^(#|//) *,,' | sort -u >$S/cited; wc -l <$S/cited
        for i in $(grep -oE '^[A-Z]+-[0-9]+' $S/cited | sort -u); do db show $i | head -2 >$S/shown; T=$(head -1 $S/shown); grep -E "^$i[ :]" $S/cited | while IFS= read -r c; do
          [ "$i: ${c#*: }" = "$T" ] && grep -q '^Accepted since' $S/shown || echo "not so: $c"; done; done
        echo "of this epic:"; grep -E '^(UC-261|BR-270|BR-271|BR-272|UI-143|IO-185)[ :]' $S/cited; stop

At the end, run `stop; kill $(cat $S/ns.pid); chmod -R u+w $S; rm -rf $S`.
