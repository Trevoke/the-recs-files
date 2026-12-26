Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `REV` is the revision checked: the one the user story ends at, or the merged revision once the change is merged. The service and the recs-db of the checks are built in a clone `$W` at `REV`, and run with a home and a records store of their own, as `BR-247 §1: Reification checks run on a records store of their own` gives, in a network namespace of their own, so that no call of a check can reach the system's own service. `start` gives the service `$S/relate` as its relate, which becomes the real one, but for relate serve where `$S/serve` holds a word: with `mute`, it says that it listens, at a port where nothing does, and answers no connection; with `silent`, it says nothing. The service's standard output goes to `$S/out`, its standard error to `$S/err`, and its exit status, once it has ended, to `$S/status`. Lines of the service's log, which begin with a time or continue such a line, are no part of a reply.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; P=http://127.0.0.1:4900; mkdir "$S/home" "$S/tmp"
    git clone -q --no-checkout $R $W && git -C $W checkout -q --detach $(git -C $R rev-parse $REV) && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep 7200' & echo $! >$S/ns.pid; sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home TMPDIR=$S/tmp PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$S/relate RECS_STORE=$S/store RECS_PLACE=$P "$@"; }
    [ "$(in_ns readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && in_ns ip -br addr show lo && echo "a network namespace of its own" || echo "STOP: run nothing more"
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    cat >$S/relate <<END
    #!/bin/sh
    case " \$* " in *" serve "*) ;; *) exec $R/.relate/bin/relate "\$@";; esac
    echo \$\$ >$S/relate.pid
    [ "\$(cat $S/serve)" = silent ] && exec cat
    [ "\$(cat $S/serve)" = mute ] && echo 'serve: Bolt listening on bolt://127.0.0.1:4999 (auth: none)' && exec cat
    exec $R/.relate/bin/relate "\$@"
    END
    chmod +x $S/relate; : >$S/serve
    # db: recs-db on the service of the checks; its standard output and standard error are those db is given
    db() { in_ns timeout 60 $W/recs_db/recs-db --service $P "$@" </dev/null; }
    # start: starts the service, and waits, 120 seconds at most, until its log says that it answers, or it has ended
    start() { : >$S/status; : >$S/out; : >$S/err
      (cd $W/service; in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/out 2>$S/err; echo $? >$S/status) &
      for i in $(seq 480); do cat $S/out $S/err | /usr/bin/grep -q 'Running RecsService.Web' && { echo "the service has started"; break; }; [ -s $S/status ] && break; sleep .25; done; sleep 1; }
    # ended: waits, 120 seconds at most, for the service to end, then shows its status, any reply on standard output, and standard error whole
    ended() { for i in $(seq 480); do [ -s $S/status ] && break; sleep .25; done; echo "status: $(/usr/bin/grep . $S/status || echo 'none, the service runs on')"
      echo "out:"; /usr/bin/grep -E 'the service (ended|did not start)' $S/out; echo "err:"; cat $S/err; }
    # stop: stops the service, where it runs, waits until it has ended, and ends its relate serve where that runs on
    stop() { [ -s $S/status ] || kill $(cat $S/service.pid); for i in $(seq 120); do [ -s $S/status ] && break; sleep .25; done; [ -s $S/status ] || kill -9 $(cat $S/service.pid)
      for i in $(seq 20); do kill -0 $(cat $S/relate.pid) 2>/dev/null || break; sleep .25; done; kill -9 $(cat $S/relate.pid) 2>/dev/null && echo "its relate serve ran on"; : >$S/serve; }
    # lose WORD: ends the relate serve of the service, by its pid; the next one is as `$S/serve` then says
    lose() { echo "$1" >$S/serve; kill -9 $(cat $S/relate.pid); }
    # each: the answers of the checks, each by a recs-db of its own: a long one, a short one, a record not held, a long one under --json
    each() { db show UI-143; echo "- $?"; db cited-by UI-145; echo "- $?"; db show BR-99999; echo "- $?"; db --json show BR-263; echo "- $?"; }
    # whole: what each is to leave in one file, each answer having been read alone, through a pipe of its own
    whole() { db show UI-143 | cat; echo "- 0"; db cited-by UI-145 | cat; echo "- 0"; db show BR-99999 | cat; echo "- 1"; db --json show BR-263 | cat; echo "- 0"; }

At the end, or where a check cannot go on: `stop`, `cd /`, `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `rm -rf "$S"`.

First `start; whole >>$S/whole; wc $S/whole; /usr/bin/grep -n '^- ' $S/whole`, which says that the service has started and shows the four lines that end an answer; where it does not, checks 1 to 6 cannot be run. Checks 1 to 6 run on that service, one after another.

The answers of several commands in one file

1. Run `( each ) >$S/one; cmp $S/whole $S/one && echo same`: `same`. Each answer is whole in the one file and in its turn, the record not held between the others, none written over by the next; as `IO-182 §0, §1: Exit statuses and streams of recs-db` gives, each command writing its answer to standard output, with status 0, and 1 for the record not held. Fails where the file holds less than `$S/whole`, or an answer begins inside another.
2. Run `( each ) 1<>$S/two; cmp $S/whole $S/two && echo same`: `same`, as `IO-182 §0, §1: Exit statuses and streams of recs-db` gives.
3. Run `echo "kept" >$S/three; ( each ) >>$S/three; { echo "kept"; cat $S/whole; } | cmp - $S/three && echo same`, then `echo "kept" >$S/four; each_apart() { db show UI-143 >>$S/four; db cited-by UI-145 >>$S/four; }; each_apart; { echo "kept"; db show UI-143 | cat; db cited-by UI-145 | cat; } | cmp - $S/four && echo same`: `same` twice. The line the file held is still its first, and each answer follows the one before, whether one `>>` is given for all or one for each; as `IO-182 §0, §1: Exit statuses and streams of recs-db` gives.
4. Run `( db show UI-145; db show; echo "- $?"; db show UI-145 ) >$S/five 2>&1; { db show UI-145 | cat; db show 2>&1 | cat; echo "- 2"; db show UI-145 | cat; } | cmp - $S/five && echo same`: `same`. With both streams in the one file, what is wrong with the call stands whole between the two answers, with status 2; as `IO-182 §0, §2: Exit statuses and streams of recs-db` gives.
5. Run `( each ) | cat | cmp $S/whole - && echo same`, then `for i in 1 2 3; do db show UI-143 | wc -c; done; db show UI-143 >$S/six; wc -c <$S/six`: `same`, then one number four times: through a pipe, and into a file of its own, an answer is whole, as `IO-182 §0, §1: Exit statuses and streams of recs-db` gives.
6. Run `for o in '>&-' '>/dev/full'; do for c in 'show BR-99999' 'show'; do eval "db $c $o" 2>$S/e; echo "$c $o: $?"; /usr/bin/grep -c 'given the wrong arguments' $S/e; done; done; db show UI-145 >&-; echo $?; ( db show UI-145; db show UI-143 >&-; db show UI-145 ) >$S/seven; { db show UI-145 | cat; db show UI-145 | cat; } | cmp - $S/seven && echo same`: with standard output closed, and with it full, the status is 1 for the record not held, with 0 lines of a call made wrongly, and 2 for `show` with no identifier, with 1 such line on standard error; then 0 for the record held, with standard output closed; then `same`, the command whose standard output is closed leaving the answers of the others as they are; as `IO-182 §0, §1, §2: Exit statuses and streams of recs-db` gives, each command ending with the exit status of its outcome.

A relate serve that says it listens and answers no connection

7. Run `stop; echo mute >$S/serve; start; ended; stop`: the service does not start; the status is 1, under `err:` is one line and no other, `the service did not start: relate serve did not answer`, and under `out:` is nothing; as `UI-143: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` give. Then `echo silent >$S/serve; start; ended; stop`: the same status and the same line, for a relate serve that says nothing. Then `start; db show UI-145 | head -n 1; stop`: with the real relate serve the service starts, and answers with the record. Fails where the line names a connection, a queue or a pool, or is followed by another.
8. Run `start; lose mute; ended; stop`: the running service ends, as `BR-263: A running service that cannot come back ends, and says why` gives, whatever the cause; the status is 1, as `IO-189 §1: Exit status and stream of a running service that cannot come back` gives; under `err:` is one line and no other, `the service ended: relate serve did not answer`, and under `out:` is nothing; as `UI-145: The reply a running service gives when it cannot come back` gives. Then `start; was=$(cat $S/relate.pid); lose ''; sleep 15; ended_yet=$(cat $S/status); echo "$was, then $(cat $S/relate.pid); status: ${ended_yet:-none}"; db show UI-145 | head -n 1; stop`: the two pids differ, there is no status, and the service answers with the record, having come back, as `BR-263 §3: A running service that cannot come back ends, and says why` gives. Fails where the line names a connection, a queue or a pool, where it says that the service did not start, or where the service runs on, as `BR-263 §4: A running service that cannot come back ends, and says why` gives.
