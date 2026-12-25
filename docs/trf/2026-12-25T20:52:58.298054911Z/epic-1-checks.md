Set-up, once for the file; its commands are for bash. `$R` is this system's repository and `REV` the revision of the merged reification. Everything runs in a network namespace of its own, so nothing meets the live service at `http://127.0.0.1:4790`; each records store is made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<the merged revision>
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir $S/home $S/tmp
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    cat >$S/relate <<EOF
    #!/bin/bash
    case " \$* " in *" serve "*) ;; *) exec $R/.relate/bin/relate "\$@";; esac
    echo \$\$ >$S/relate.pid
    for i in \$(seq 200); do [ -e $S/away ] || break; sleep .1; done
    exec $R/.relate/bin/relate "\$@"
    EOF
    chmod +x $S/relate
    cat >$S/env.sh <<EOF
    unset RECS_PLACE RECS_STORE
    export S=$S W=$W HOME=$S/home TMPDIR=$S/tmp PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1
    export RELATE=$R/.relate/bin/relate RECS_RELATE_BIN=$S/relate P=http://127.0.0.1:4900
    EOF
    cat >>$S/env.sh <<'EOF'
    # gone PID SECONDS: waits until that process has ended, at most so long
    gone() { for i in $(seq $(( $2 * 4 ))); do kill -0 $1 2>/dev/null || return 0; sleep .25; done; return 1; }
    # start FOLDER: starts the service on the records store $S/FOLDER; $S/out and $S/err hold its standard output and
    # standard error, $S/pid its pid, and $S/status its exit status once it has ended
    start() { rm -f $S/away $S/status $S/pid; : >$S/out; : >$S/err
      ( cd $W/service; RECS_PLACE=$P RECS_STORE=$S/$1 mix run --no-halt </dev/null >$S/out 2>$S/err & echo $! >$S/pid; wait $!; echo $? >$S/status ) 2>/dev/null &
      for i in $(seq 240); do
        [ -e $S/status ] && { echo "the service did not start, status $(cat $S/status)"; cat $S/err; return 1; }
        started 1 && { echo "the service has started"; return 0; }; sleep .25
      done; echo "the service has not started in 60 seconds"; return 1; }
    # started N: the service's log says N times that it has started
    started() { [ "$(cat $S/out $S/err | /usr/bin/grep -c 'Running RecsService.Web.*(http)$')" -ge $1 ]; }
    # lose: ends the relate serve the service started, whose next one then waits, at most 20 seconds, until back
    lose() { touch $S/away; kill -KILL $(cat $S/relate.pid)
      for i in $(seq 40); do ss -Hltn 'sport = :4900' | /usr/bin/grep -q . || { echo "the place is free"; return 0; }; sleep .25; done
      echo "the place is not free"; return 1; }
    back() { rm -f $S/away; }
    # ended: waits at most 60 seconds for the service to end, and shows how it did; where it runs on, says so and kills it
    ended() { if gone $(cat $S/pid) 60; then sleep 1; echo "status $(cat $S/status)"; else echo "THE SERVICE RUNS ON"; kill -KILL $(cat $S/pid); fi
      echo "standard error:"; cat $S/err; echo "the reply on standard output: $(/usr/bin/grep -c 'the service ended' $S/out) times"
      gone $(cat $S/relate.pid) 5 && echo "its relate serve has ended" || { echo "ITS RELATE SERVE RUNS ON"; kill -KILL $(cat $S/relate.pid); }; }
    # stop: stops the service
    stop() { kill -TERM $(cat $S/pid) 2>/dev/null; gone $(cat $S/pid) 20 || { echo "killed"; kill -KILL $(cat $S/pid); }; gone $(cat $S/relate.pid) 5; }
    # take: another program takes the place; hold FOLDER: another process holds that records store; let: ends either
    take() { /usr/bin/python3 -m http.server 4900 --bind 127.0.0.1 >/dev/null 2>&1 & o=$!; sleep 1; kill -0 $o && echo "another program has the place"; }
    hold() { rm -f $S/in.fifo; mkfifo $S/in.fifo; $RELATE serve --database $S/$1 --bolt 0 --mcp stdio --auth none <>$S/in.fifo >/dev/null 2>&1 & o=$!; sleep 2; kill -0 $o && echo "another process holds the records store"; }
    let() { kill $o; gone $o 10 || kill -KILL $o; }
    EOF
    ( unshare --user --net --map-current-user --keep-caps bash -c "ip link set lo up; echo \$\$ >$S/ns.pid; exec sleep 3000" >/dev/null 2>&1 & ); sleep 1
    printf '#!/bin/bash\nBASH_ENV=%s/env.sh exec nsenter -t $(cat %s/ns.pid) -U -n --preserve-credentials bash "$@"\n' $S $S >$S/in; chmod +x $S/in
    readlink /proc/self/ns/net; $S/in -c 'readlink /proc/self/ns/net; id -u; ss -Hltn'

The last line shows two network namespaces that differ, a uid that is not 0, and no place listened at; where it does not, run nothing further. Then:

    $S/in <<'EOF'
    mv $W/records/store $S/copy-in-checkout
    (cd $W/service && mix compile) && (cd $W/recs_db && mix escript.build)
    EOF

Write `$S/loan.org` as the end of this file gives it, beginning at the margin. Run the commands of each of the checks 1 to 6 in one call of `$S/in <<'EOF'` … `EOF`, which loads the functions above. In each, `start` says that the service has started, `lose` that the place is free, and `take` and `hold` that the other has what they name; where one does not, the check cannot be run. The service's log lines are no part of a reply, on either stream. At the end: `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf $S`.

A running service that cannot come back

1. Run `start taken; lose; take; back; ended; let; start taken; stop`: the service ends by itself, with status 1; standard error holds the one line `the service ended: http://127.0.0.1:4900 is taken`, and standard output does not hold it; its relate serve has ended, and once the other program has let go of the place the service starts again on the same records store; as `BR-263 §1: A running service that cannot come back ends, and says why`, `UI-145 §1: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back` and `BR-256: However the service ends, nothing it started still holds its records store` give. Fails where the service runs on and answers nowhere, as `BR-263 §4: A running service that cannot come back ends, and says why` gives; where it ends with another status or says nothing; or where it says that it did not start, or where to name another place.
2. Run `start held; lose; hold held; back; ended; let; start held; stop`: the service ends by itself, with status 1; standard error holds one line of reply, which begins `the service ended: ` and says `storage locked`, and standard output does not hold it; its relate serve has ended, and once the other process has let go of the records store the service starts again on it; as `BR-263 §2: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back` and `BR-256: However the service ends, nothing it started still holds its records store` give. Fails where only a taken place ends the service, or where the reply says that the process ended and not why its next one failed.
3. Run `start shut; lose; chmod 000 $S/shut; back; ended; chmod 755 $S/shut; start shut; stop`: the service ends by itself, with status 1; standard error holds one line of reply, which begins `the service ended: ` and says `Permission denied`, and standard output does not hold it; then the service starts again on that records store; as `BR-263: A running service that cannot come back ends, and says why`, whatever the cause, `UI-145: The reply a running service gives when it cannot come back` and `IO-189 §1: Exit status and stream of a running service that cannot come back` give. Fails where the service ends for the causes of 1 and 2 alone, or gives one of their replies for this one.
4. Run `start back; a=$(cat $S/pid); lose; back; for i in $(seq 120); do started 2 && break; sleep .25; done; sleep 10; $W/recs_db/recs-db --service $P projection UC; echo "status $?"; kill -0 $a && echo "the service runs"; cat $S/err; stop`: recs-db is answered, with status 0, and says that it found no record; the service runs, under the pid it had, and `the service ended` is nowhere on its standard error; as `BR-263 §3: A running service that cannot come back ends, and says why` gives. Fails where the service ends as soon as the process it started does.

The start of the service

5. Run `start two`, then `D="$W/recs_db/recs-db --service $P"; $D propose $S/loan.org; $D accept $(sed -n 's/^#+PROPOSAL: //p' $S/loan.org)`, then `q=$(cat $S/relate.pid); kill -KILL $(cat $S/pid); gone $q 20 && echo "its relate serve has ended"; start two; $D projection UC; stop`: the proposal is made and accepted; the relate serve of the killed service ends by itself, the service starts again on the same records store, and the projection lists `Renew a loan`; as `BR-256 §1: However the service ends, nothing it started still holds its records store` and `UC-242 §4: Start the records service` give. Fails where the start is refused because the records store is locked.
6. Run `take; start new; let`, then `start new; stop; hold new; start new; let`: with the place taken, and then with the records store held, the service does not start, with status 1, and says `the service did not start: ` and why, never `the service ended: `; as `UC-242 §2f1, §4a1: Start the records service` gives, a start that fails being no running service that cannot come back. Fails where the reply of a running service is given for a start.

What the code cites

7. Run `git -C $R grep -nw 'UC-239' $REV -- service recs_db`, then `git -C $R grep -nwE 'UC-242|BR-263|UI-145|IO-189' $REV -- service recs_db`: the first shows nothing; in the second each citation in a comment stands alone on its line, gives the record's name in full, `Start the records service`, `A running service that cannot come back ends, and says why`, `The reply a running service gives when it cannot come back` or `Exit status and stream of a running service that cannot come back`, and names only sections the record has; as `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else` gives. Fails where a citation of the superseded use case is left, or a comment says in words what it cites.

`$S/loan.org`:

    #+TITLE: Renew a loan
    #+SOURCE_RECORD: ?renew

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower asks for more days.
    2. The desk gives a new day.
