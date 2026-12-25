Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `$R` is this system's repository and `REV` the revision checked: the one the user story ends at, or the merged revision once the change is merged. `check N` gives the commands of check N a scratch folder `$C` with a `HOME` of its own, so that every records store a start writes is under `$C`, as `BR-247 §1: Reification checks run on a records store of their own` gives, and a network namespace of its own, whose ports are its own too: a service started at the usual place, `http://127.0.0.1:4790`, can neither reach nor take the system's own service there. Before the first start of each check, `check` shows that the namespace is not the machine's and that nothing answers at the usual place in it; where either is not so, it runs nothing of the check.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir $S/older $S/newer
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    # two copies of the records store: newer holds every record change older holds, and the one that accepted UC-241 besides
    git -C $R archive b9a154b records/store | tar -x -C $S/older; git -C $R archive 341e910 records/store | tar -x -C $S/newer
    cat >$S/env.sh <<EOF
    export R=$R S=$S W=$W HOME=\$C/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1
    export RECS_RELATE_BIN=$R/.relate/bin/relate; OUTSIDE=$(readlink /proc/self/ns/net)
    EOF
    cat >>$S/env.sh <<'EOF'
    unset BASH_ENV HISTFILE RECS_PLACE RECS_STORE RECS_HOST RECS_PORT RECS_SERVICE
    F=$W/docs/records-store.name; N=lending-library-7k3m9x2q; X='Lending Library-7k3m9x2q'   # X is out of the form
    MORE='it holds more than one line'; EMPTY='it is empty'; P=http://127.0.0.1:4790; STORES=$HOME/.local/share/the-recs-files/stores
    run() { ( cd $W/service && exec env "$@" mix run --no-halt </dev/null >$C/a.out 2>$C/a.err ) & pid=$!; }
    alive() { [ "$pid" ] && kill -0 $pid 2>/dev/null; }
    show() { echo "  out:"; cat -A $C/a.out; echo "  err:"; cat -A $C/a.err; }
    # stop: ends the service by its pid
    stop() { alive || return 0; kill -TERM $pid; for i in $(seq 80); do alive || { pid=; return 0; }; sleep .25; done; echo "  STILL RUNS: pid $pid"; }
    # starts CONTENT [VAR=value ...]: writes CONTENT, its \r, \n and \t read, into the file, and starts the service; says whether it
    # answers, how UC-241 is shown, and whether the file was written into; then stops it
    starts() { t=$1; shift; printf '%b' "$t" >$F; cp $F $C/file; run "$@"; w=
      for i in $(seq 240); do alive || break; curl -s -m 5 -o /dev/null $P/projections/UC && { w=1; break; }; sleep .25; done
      if [ $w ]; then echo "'${t:0:60}': answers, UC-241 $(stands)"; else echo "'${t:0:60}': DOES NOT ANSWER"; show; fi
      stop; cmp $C/file $F || echo "  THE FILE WAS WRITTEN INTO"; }
    stands() { ( cd $W && ./recs_db/recs-db --service $P show UC-241 </dev/null 2>&1 ) | /usr/bin/grep -q '^Accepted since' && echo stands || echo "does not stand"; }
    # seen: each file and folder a refused start leaves as it was, with its size, its time and its sum
    seen() { find $W/docs $W/records $C/home/.local -printf '%p %y %s %T@\n' 2>&1 | sort; find $W/docs $W/records $C/home/.local -type f -exec sha256sum {} + 2>/dev/null | sort; }
    # refused CONTENT WHY [VAR=value ...]: writes CONTENT as starts does, starts the service, and waits until it ends or answers. Says "refused so"
    # where its status is 1, standard output is empty, and standard error is the one line that ends in WHY, a line of Erlang's own
    # that begins erl_child_setup: left out; then whether anything seen lists was touched
    refused() { t=$1; y=$2; shift 2; printf '%b' "$t" >$F; seen >$C/before; run "$@"
      for i in $(seq 240); do alive || break; curl -s -m 5 -o /dev/null $P/ && break; sleep .25; done
      alive && { echo "'${t:0:60}': NOT REFUSED, it answers or still runs"; stop; return; }
      wait $pid; s=$?; pid=; seen >$C/after; sed '/^erl_child_setup:/d' $C/a.err >$C/a.said
      if [ $s = 1 ] && [ ! -s $C/a.out ] && printf 'the service did not start: %s does not name a folder: %s\n' "$F" "$y" | cmp -s - $C/a.said
      then echo "'${t:0:60}': refused so"; else echo "'${t:0:60}': NOT REFUSED SO, status $s"; show; fi
      cmp -s $C/before $C/after && echo "  untouched" || { echo "  TOUCHED"; diff $C/before $C/after; }; }
    # causes [VAR=value ...]: three starts, each refused for the file, for a cause of its own
    causes() { refused "$N\r\n\r\nlibrary-p04tz8wd\r\n" "$MORE" "$@"; refused '\r\n\n' "$EMPTY" "$@"; refused "$X\r\n" "$X" "$@"; }
    nocopy() { rm -rf "${W:?}/records/store"; }
    copy() { nocopy; mkdir -p $W/records; cp -a $S/$1/records/store $W/records/store; }   # copy older, or copy newer
    pid=; trap 'stop; nocopy; echo $N >$F' EXIT
    [ "$(readlink /proc/self/ns/net)" != "$OUTSIDE" ] || { echo "no network namespace of its own: nothing is run"; trap - EXIT; exit 1; }
    ip link set lo up; curl -s -m 5 -o /dev/null $P/; [ $? = 7 ] && echo "nothing at $P" || { echo "the usual place is not free: nothing is run"; trap - EXIT; exit 1; }
    rm -f "${W:?}/docs/records-service.place"; nocopy
    EOF
    check() { export C=$S/$1; mkdir -p $C/home; BASH_ENV=$S/env.sh unshare -rn bash -c "$(cat)"; }
    check setup <<'EOF'
    (cd $W/service && mix compile) && (cd $W/recs_db && mix escript.build)
    EOF

Run the commands of check N through `check N <<'EOF'` … `EOF`, one check at a time, since they share the checkout `$W`; the first line shown is `nothing at http://127.0.0.1:4790`. To run a check again, `rm -rf "${S:?}/N"` first. A check starts with no copy at `records/store`, no records store, and `RECS_STORE` not set, and stops what it started, by its pid. Each start is shown by what the file held, its `\r`, `\n` and `\t` written out. "Refused so" asks after `IO-185 §1: Exit status and stream of a start that fails` each time: status 1, the reply on standard error, nothing on standard output. "Untouched" is said of `docs/`, the copy and everything under `$HOME/.local`, by the size, the time and the sum of each file. A line in capitals is a failure, wherever it is shown. At the end: `cd /`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; and, in a command of its own, `rm -rf "${S:?}"`.

1. Run `copy newer; starts "$N\n"; nocopy; for e in '' '\r\n' '\r\n\n' '\n\r\n' "$(printf '\\n%.0s' $(seq 200))"; do starts "$N$e"; done; ls -bA $STORES`: the first start takes the copy's records; each of the five after it, with no copy there, answers and UC-241 stands, so each is on the records store the first one wrote, whatever ends the file: nothing, CR LF, empty lines of both kinds, or 200 LF; and `ls` shows `lending-library-7k3m9x2q` alone; as `IO-186 §readable-name, §drawn: The file that names the records store's folder` and `BR-251: A committed file names the records store's folder, once` give. The file is not written into, as the agent is its writer. Fails where a file that lacks its line end loses its last character, where a CR is kept in the folder's name, where LF and CR LF may not be mixed, or where the service puts the file's line end right.
2. Run `copy newer; for t in "$N\r\n$N\r\n" "$N\n\n\nlibrary-p04tz8wd" "$N\n\t\n" "$N\r\n \r\n" "\r\n$N" '\n  \n' 'Lending Library\r\n\r\nx'; do refused "$t" "$MORE"; done; ls -A $HOME`: each of the seven is refused so and untouched, and `ls` shows no `.local`, as `UC-239 §2b, §2b1: Start the records service` and `UI-143 §3: The reply the service gives when a start fails` give: a line after the first that is not empty decides, whatever the first line holds. Fails where a second line that repeats the first is let through, where only the second line is looked at, where a last line with no line end is not counted, where a line of spaces or a tab is taken for an empty one, or where a file of an empty line and a line of spaces is said to be empty.
3. Run `copy newer; for t in '\r\n\n' '\n\r\n' '\n\n\n\r\n'; do refused "$t" "$EMPTY"; done; for e in '' '\r\n' '\n\n' '\r\n\r\n'; do refused "$X$e" "$X"; done; refused " $N\n" " $N"; refused "$N \r\n" "$N "; ls -A $HOME`: each of the nine is refused so and untouched, and `ls` shows no `.local`, as `UC-239 §2b, §2b1: Start the records service`, `UI-143 §1, §10: The reply the service gives when a start fails` and `IO-186 §readable-name, §drawn: The file that names the records store's folder` give: empty lines of both kinds are empty; the line out of the form is given as it is, spaces included; and what ends it, or the empty lines after it, is no part of it. Fails where a CR is shown at the end of the reply, where empty lines after a line out of the form are said to be more than one line, or where the name is let through because the spaces beside it are taken off with the line end.
4. Run `copy older; starts "$N\n"; copy newer; causes; starts "$N\r\n\r\n"; ls -bA $STORES`: UC-241 does not stand at first; each of the three starts is refused so and untouched, though the copy holds a record change the records store lacks; then the record keeper puts the file right, and the next start answers, where UC-241 stands, which shows that the copy was there to replace the records store all along; and `ls` shows `lending-library-7k3m9x2q` alone; as `UC-239 §2b1, §3b1: Start the records service` give, step 2 coming before step 3. Fails where a start that is refused for the file has replaced the records store by then, or has made a folder.
5. Run `copy newer; causes RECS_STORE=; starts "$N" RECS_STORE=; ls -bA $STORES`: with `RECS_STORE` set to an empty value, each of the three is refused so and untouched; then the service answers, UC-241 stands, and `ls` shows `lending-library-7k3m9x2q` alone, as `BR-254 §4: RECS_STORE names another folder for the records store` has an empty value name no other folder, and `UI-143 §1, §3, §10: The reply the service gives when a start fails` gives the replies. Fails where a set `RECS_STORE`, though empty, leads past the file.
6. Run `copy newer; for t in "$N\r\n" "$N\r\n\r\nlibrary-p04tz8wd\r\n" '' '\r\n\n' "$X\n"; do rm -rf "${C:?}/store"; starts "$t" RECS_STORE=$C/store; ls -d $C/store; done; ls -A $HOME`: the service answers each time, UC-241 stands, `$C/store` is there, and the last `ls` shows no `.local`, as the rule of `BR-254: RECS_STORE names another folder for the records store` gives with no condition on the file: where `RECS_STORE` is an absolute path, the service writes the records store in the folder at that path. Fails where the file is read, and the start refused for it, though another folder is named.
