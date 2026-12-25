Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `REV` is the revision checked: the one the user story ends at, or the merged revision once the change is merged. The service of the checks is built in a clone `$W` at `REV`, and runs on a records store of its own, as `BR-247 §1: Reification checks run on a records store of their own` gives, in a network namespace of its own, so that no call of a check can reach the system's own service. `start` gives the service `$S/relate` as its relate, which waits while the file `$S/away` is there, a minute at most, and then becomes the real one. The service's standard output goes to `$S/out`, its standard error to `$S/err`, and its exit status, once it has ended, to `$S/status`. Lines of the service's log, which begin with a time or continue such a line, are no part of a reply.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; P=http://127.0.0.1:4900; mkdir "$S/home" "$S/tmp"
    git clone -q --no-checkout $R $W && git -C $W checkout -q --detach $(git -C $R rev-parse $REV) && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' & echo $! >$S/ns.pid; sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home TMPDIR=$S/tmp PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$S/relate RECS_STORE=$S/store RECS_PLACE=$P "$@"; }
    [ "$(in_ns readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && in_ns ip -br addr show lo && echo "a network namespace of its own" || echo "STOP: run nothing more"
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    db() { (cd $W/recs_db && in_ns timeout 60 ./recs-db --service $P "$@" </dev/null); }
    # start: starts the service, and waits until its log says that it answers, or it has ended
    start() { rm -f $S/status $S/away; : >$S/out; : >$S/err
      printf '#!/bin/sh\nn=0; while [ -e %s/away ] && [ $n -lt 300 ]; do sleep 0.2; n=$((n+1)); done\nexec %s "$@"\n' $S $R/.relate/bin/relate >$S/relate; chmod +x $S/relate
      (cd $W/service; in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/out 2>$S/err; echo $? >$S/status) &
      for i in $(seq 60); do cat $S/out $S/err | /usr/bin/grep -q 'Running RecsService.Web' && break; [ -e $S/status ] && break; sleep 1; done; sleep 1; }
    # serve: the pids of what holds, or waits to open, the records store of the checks
    serve() { pgrep -f "relate serve .*$S/store"; }
    # taken: 0 where something listens at the place
    taken() { in_ns ss -ltnH 'sport = :4900' | /usr/bin/grep -q .; }
    # lose: ends the process the service started that holds the records store, and has the next one wait
    lose() { touch $S/away; kill -9 $(serve); sleep 1; }
    # other: another program takes the place, once it is free
    other() { for i in $(seq 100); do taken || break; sleep 0.1; done; taken && echo "the place is not free: the check cannot be run"
      in_ns sh -c 'echo $$ >'$S'/other.pid; exec /usr/bin/python3 -m http.server 4900 --bind 127.0.0.1 --directory '$S'/home' </dev/null >$S/other.log 2>&1 &
      for i in $(seq 100); do taken && break; sleep 0.1; done; }
    # holder: another process holds the records store, and stays off the place
    holder() { in_ns sh -c 'echo $$ >'$S'/other.pid; exec '$R'/.relate/bin/relate serve --database '$S'/store --bolt 0 --auth none' </dev/null >$S/other.log 2>&1 &
      for i in $(seq 100); do /usr/bin/grep -q 'Bolt listening' $S/other.log 2>/dev/null && break; sleep 0.1; done; }
    # ended: waits up to 60 seconds for the service to end, then shows its status, any reply on standard output, and standard error whole
    ended() { for i in $(seq 60); do [ -e $S/status ] && break; sleep 1; done; echo "status: $(cat $S/status 2>/dev/null || echo 'none, the service runs on')"
      echo "out:"; /usr/bin/grep -E 'the service (ended|did not start)' $S/out; echo "err:"; cat $S/err; }
    # stop: stops the service, where it runs, and waits until it has ended
    stop() { [ -e $S/status ] || kill $(cat $S/service.pid); for i in $(seq 60); do [ -e $S/status ] && break; sleep 1; done; rm -f $S/away; }
    gone() { kill $(cat $S/other.pid); sleep 1; rm -f $S/other.pid $S/other.log; }

At the end: `stop`, `cd /`, `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `rm -rf $S`.

1. Run `start; lose; other; rm $S/away; ended`: the service ends, as `BR-263 §1: A running service that cannot come back ends, and says why` gives, and the status shown is 1, as `IO-189 §1: Exit status and stream of a running service that cannot come back` gives. Under `err:` is one line and no other, `the service ended: http://127.0.0.1:4900 is taken`, as `UI-145 §1: The reply a running service gives when it cannot come back` gives, with nothing after `is taken`; under `out:` is nothing. Then `kill -0 $(cat $S/service.pid)` finds no such process. Then `gone; stop`. Fails where the status is "none, the service runs on": `BR-263 §4: A running service that cannot come back ends, and says why`.
2. Run `start; lose; holder; rm $S/away; ended`: the service ends, as `BR-263 §2: A running service that cannot come back ends, and says why` gives, with status 1, as `IO-189 §1: Exit status and stream of a running service that cannot come back` gives. Under `err:` is one line and no other, which begins `the service ended: storage locked`, as `UI-145: The reply a running service gives when it cannot come back` gives, and holds after that only what relate says after those words, the path of what is locked; under `out:` is nothing. Then `gone; stop`.
3. Run `start; lose`, then `printf '#!/bin/sh\necho "the disk is not there" >&2\nexit 1\n' >$S/relate; kill $(serve); ended`, so that what the service starts again fails for a cause of neither check before: the service ends, whatever the cause, as the Rule of `BR-263: A running service that cannot come back ends, and says why` gives, with status 1, and under `err:` is one line and no other, `the service ended: the disk is not there`, the why being as what failed says it, as `UI-145: The reply a running service gives when it cannot come back` gives; under `out:` is nothing. Then `stop`.
4. Run `start; was=$(serve); kill -9 $was; for i in $(seq 30); do now=$(serve); [ -n "$now" ] && [ "$now" != "$was" ] && taken && break; sleep 1; done; sleep 2; echo "$was, then $now"; db show BR-247 | head -n 1`: the two pids differ, the service having started that process again, and it answers at its place again with the record, as `BR-263 §3: A running service that cannot come back ends, and says why` gives. Then `sleep 20; ls $S/status; cat $S/out $S/err | /usr/bin/grep 'the service ended'; db show BR-247 | head -n 1`: there is no such file, no such line, and the record is shown once more: the service has not ended. Then `stop`.
5. Run checks 1 and 2 again, each up to its `ended`, and after each, `gone; serve; taken; echo $?; stop`: no process is shown and the line shown is 1, so nothing the service started still holds its records store or its place. Then `start; ls $S/status; db show BR-247 | head -n 1; stop`: the next start opens that records store and the service answers with the record, there being no such file before `stop`, as `BR-256: However the service ends, nothing it started still holds its records store` gives, and step 4 of `UC-242 §4: Start the records service`.
6. Run `other; start; ended; gone`: the service did not start, so the reply is the other one: the status is 1, under `err:` is `the service did not start: http://127.0.0.1:4900 is taken; to name another place, set RECS_PLACE to it`, as `UI-143 §9: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` give, and no line there or under `out:` holds `the service ended`, which `UI-145: The reply a running service gives when it cannot come back` keeps for a running service.
7. Run `start; stop; cat $S/out $S/err | /usr/bin/grep 'the service ended'`: nothing is shown, as the service was stopped, and had not failed to answer at its place again, which is when `UI-145: The reply a running service gives when it cannot come back` is given.
