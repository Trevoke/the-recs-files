Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `$R` is this system's repository and `REV` the revision checked: the one the user story ends at, or the merged revision once the change is merged. `check N` gives the commands of check N a scratch folder `$C` with a `HOME` of its own, records stores under `$C`, as `BR-247 §1: Reification checks run on a records store of their own` gives, and a network namespace of its own, whose ports are its own too. So a service started at the usual place, `http://127.0.0.1:4790`, can neither reach nor take the system's own service there. Before the first start of each check, `check` shows that the namespace is not the machine's and that nothing answers at the usual place in it; where either is not so, it runs nothing of the check.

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
    F=$W/docs/records-service.place; D='the service did not start:'; T='is taken; to name another place,'
    BY_FILE="$T write it in docs/records-service.place"; BY_VARIABLE="$T set RECS_PLACE to it"
    Z="$W/docs $W/records $C/store $C/home/.local"   # what a refused start leaves untouched
    silent() { curl -s -m 5 -o /dev/null "$1/"; [ $? = 7 ] && echo "nothing at $1" || { echo "$1 is taken"; false; }; }
    run() { ( cd $W/service && exec env "$@" mix run --no-halt </dev/null >$C/$n.out 2>$C/$n.err ) & pid=$!; echo $pid >$C/$n.pid; }
    ended() { rm "${C:?}/${1:?}.pid"; }
    # start NAME PLACE [VAR=value ...]: waits until the service answers at PLACE, or ends
    start() { n=$1; p=$2; shift 2; run "$@"
      for i in $(seq 240); do
        kill -0 $pid 2>/dev/null || { wait $pid; echo "$n ended, status $?"; ended $n; cat -A $C/$n.out $C/$n.err; return; }
        curl -s -m 5 -o /dev/null "$p/projections/UC" && { echo "$n answers at $p"; return; }; sleep .25
      done; echo "$n does not answer at $p"; }
    # answers NAME PLACE: the service started before still runs, and answers there
    answers() { kill -0 $(cat $C/$1.pid) && curl -s -m 5 -o /dev/null "$2/projections/UC" && echo "$1 still answers at $2" || echo "$1 NO LONGER answers at $2"; }
    # seen: each file and folder of $Z, with its size, its time and its sum
    seen() { find $Z -printf '%p %y %s %T@\n' 2>&1 | sort; find $Z -type f -exec sha256sum {} + 2>/dev/null | sort; }
    # refused NAME LINE [VAR=value ...]: waits until the service ends; says "refused so" where its status is 1, standard output
    # is empty and standard error is LINE alone, or else shows all three; then says whether anything of $Z was touched
    refused() { n=$1; l=$2; shift 2; seen >$C/before; run "$@"
      for i in $(seq 240); do kill -0 $pid 2>/dev/null || break; sleep .25; done
      if kill -0 $pid 2>/dev/null; then echo "$n: NOT refused, still runs"; stop $n; return; fi
      wait $pid; s=$?; ended $n; seen >$C/after
      if [ $s = 1 ] && [ ! -s $C/$n.out ] && printf '%s\n' "$l" | cmp -s - $C/$n.err; then echo "$n: refused so"
      else echo "$n: ended, status $s; out, then err:"; cat -A $C/$n.out; echo --; cat -A $C/$n.err; fi
      cmp -s $C/before $C/after && echo "$n: untouched" || { echo "$n: TOUCHED"; diff $C/before $C/after; }; }
    # take NAME ADDRESS PORT: something that is no service holds the place, and never says a word to who connects
    take() { /usr/bin/python3 -c 'import socket, sys, time
    s = socket.socket(socket.AF_INET6 if ":" in sys.argv[1] else socket.AF_INET); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    if ":" in sys.argv[1]: s.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_V6ONLY, 1)
    s.bind((sys.argv[1], int(sys.argv[2]))); s.listen(); print("held", flush=True); time.sleep(86400)' $2 $3 </dev/null >$C/$1.out 2>$C/$1.err & echo $! >$C/$1.pid
      for i in $(seq 40); do /usr/bin/grep -q held $C/$1.out && return; sleep .1; done; echo "$1 does not hold $2:$3"; cat $C/$1.err; }
    # stop NAME ...: ends each process by the pid kept for it
    stop() { for m; do q=$(cat $C/$m.pid) || continue; kill -TERM $q 2>/dev/null
      for i in $(seq 80); do kill -0 $q 2>/dev/null || break; sleep .25; done
      kill -0 $q 2>/dev/null && echo "$m, pid $q, still runs" || ended $m; done; }
    place() { printf '%b' "$1" >$F; }
    noplace() { rm -f "${W:?}/docs/records-service.place"; }
    nocopy() { rm -rf "${W:?}/records/store"; }
    copy() { nocopy; cp -a $S/$1/records/store $W/records/store; }   # copy older, or copy newer
    ask() { ( cd $W && ./recs_db/recs-db "$@" </dev/null ); }
    # stands PLACE: how UC-241 is shown by the service there
    stands() { ask --service $1 show UC-241 2>&1 | /usr/bin/grep -q '^Accepted since' && echo "UC-241 stands" || echo "UC-241 does not stand"; }
    # causes [VAR=value ...]: seven starts, each refused for the service's place, for a cause of its own
    causes() {
      place '127.0.0.1:4800\n'; refused file-form "$D $F does not name a place: 127.0.0.1:4800" "$@"
      place 'http://127.0.0.1:4800\nhttp://127.0.0.1:4900\n'; refused file-lines "$D $F does not name a place: it holds more than one line" "$@"
      place '\n'; refused file-empty "$D $F does not name a place: it is empty" "$@"
      place 'http://127.0.0.1:4800\n'; refused variable-form "$D RECS_PLACE does not name a place: 127.0.0.1:4900" RECS_PLACE=127.0.0.1:4900 "$@"
      take t1 127.0.0.1 4800; refused file-taken "$D http://127.0.0.1:4800 $BY_FILE" "$@"
      take t2 127.0.0.1 4900; refused variable-taken "$D http://127.0.0.1:4900 $BY_VARIABLE" RECS_PLACE=http://127.0.0.1:4900 "$@"
      noplace; take t3 127.0.0.1 4790; refused usual-taken "$D http://127.0.0.1:4790 $BY_FILE" "$@"
      stop t1 t2 t3; }
    trap 'for x in $C/*.pid; do [ -e $x ] && stop $(basename $x .pid); done; noplace; nocopy' EXIT
    [ "$(readlink /proc/self/ns/net)" != "$OUTSIDE" ] || { echo "no network namespace of its own: nothing is run"; exit 1; }
    ip link set lo up && silent http://127.0.0.1:4790 || { echo "the usual place is not free: nothing is run"; exit 1; }
    noplace; nocopy
    EOF
    check() { export C=$S/$1; mkdir -p $C/home; BASH_ENV=$S/env.sh unshare -rn bash -c "$(cat)"; }
    check setup <<'EOF'
    echo lending-library-7k3m9x2q >$W/docs/records-store.name
    (cd $W/service && mix compile) && (cd $W/recs_db && mix escript.build)
    EOF

Run the commands of check N through `check N <<'EOF'` … `EOF`, one check at a time, since they share the checkout `$W`; the first line shown is `nothing at http://127.0.0.1:4790`. To run a check again, `rm -rf "${S:?}/N"` first. A check starts with no file that names the service's place and no copy, and stops what it started, each by its own pid, as it ends. "Refused so" asks after `IO-185 §1: Exit status and stream of a start that fails` each time: status 1, the reply on standard error, nothing on standard output. "Untouched" is said of the records store, the copy and `docs/`, by the size, the time and the sum of each file. At the end: `cd /`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf "${S:?}"`.

A refused start comes before the records store and the copy

1. Run `copy older; start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$C/store; stands http://127.0.0.1:4900; stop a; copy newer; causes RECS_STORE=$C/store; pgrep -af "relate .*$C/store"; start b http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$C/store; stands http://127.0.0.1:4900`: UC-241 does not stand at first; each of the seven starts is refused so and untouched; `pgrep` shows nothing; and b answers, where UC-241 stands, which shows that the copy was there to replace the records store all along. `UC-239 §2d1, §2e1, §2f1: Start the records service` end the use case at step 2, before §3b1 replaces anything, and `UI-143 §5, §6, §7, §8, §9, §11: The reply the service gives when a start fails` give the lines. Fails where the copy replaces the records store and the place is looked at only then.
2. Run `copy newer; causes; ls -A $HOME; start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900; stands http://127.0.0.1:4900; ls $HOME/.local/share/the-recs-files/stores`: with `RECS_STORE` not set and no records store there yet, each of the seven is refused so and untouched, and the first `ls` shows no `.local`; then a answers, UC-241 stands, and the second `ls` shows `lending-library-7k3m9x2q`, as `UC-239 §2d1, §2e1, §2f1: Start the records service` and `BR-250 §1: The records store is kept outside the repository by default` give. Fails where a refused start leaves an empty folder, or the copy, where the records store is to be written.
3. Run `cp $S/lend.org $C/; start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$C/store; ask --service http://127.0.0.1:4900 propose $C/lend.org; stop a; copy newer; causes RECS_STORE=$C/store; refused b "$D the records store it writes, at $C/store, and the copy, at $W/records/store, each hold a record change the other lacks; neither was changed"$'\n'"to start on one, move the other to another folder and start the service again, then propose again what only the one you moved held" RECS_STORE=$C/store`, with `$S/lend.org` below: the proposal is made; each of the seven is refused so, for its place, and untouched, though the records store and the copy each hold a record change the other lacks; and b, whose place is free, is refused so for that, as `UC-239 §2d1, §2e1, §2f1, §3c1: Start the records service` give, step 2 coming before step 3. Whether b is untouched is not asked here. Fails where the two are compared first, and the record keeper is told of them in place of the service's place.

A place that is taken

4. Run `Z="$W/docs $W/records"; start a http://127.0.0.1:4790 RECS_STORE=$C/store; refused b "$D http://127.0.0.1:4790 $BY_FILE" RECS_STORE=$C/store; answers a http://127.0.0.1:4790`: the record keeper starts the same service twice, on one records store: the second is refused so, for its place, and the first still answers, as `UC-239 §2f, §2f1: Start the records service`, `UI-143 §8: The reply the service gives when a start fails` and `BR-256 §4: However the service ends, nothing it started still holds its records store` give. Fails where the second opens the records store first, and says that it is locked.
5. Run `take t1 0.0.0.0 4900; refused a "$D http://127.0.0.1:4900 $BY_VARIABLE" RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$C/store; stop t1; take t2 127.0.0.2 4900; start b http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$C/store`: a is refused so and untouched, as what holds the port on every address holds it at 127.0.0.1 too; b answers, as the place is a host and a port, and the same port at another host is another place; as `UI-143 §9: The reply the service gives when a start fails` and `IO-187 §host, §port: The file that names the service's place` give. Fails where the service waits for a word from what holds its place, which never says one, or looks at the port alone.
6. Run `take t1 127.0.0.1 4800; take t2 ::1 4800; place 'http://localhost:4800\n'; refused a "$D http://localhost:4800 $BY_FILE" RECS_STORE=$C/store; place 'http://127.0.0.1:4800\r\n'; refused b "$D http://127.0.0.1:4800 $BY_FILE" RECS_STORE=$C/store; refused c "$D http://localhost:4800 $BY_VARIABLE" RECS_PLACE=http://localhost:4800 RECS_STORE=$C/store`: each is refused so and untouched: the reply gives the place as it was named, as `UI-143 §8, §9: The reply the service gives when a start fails` and `IO-187 §host: The file that names the service's place` give. Fails where a name is shown as the address it leads to, or the CR that ends the line is shown with the place.
7. Run `take t1 127.0.0.1 4790; refused a "$D http://127.0.0.1:4790 $BY_VARIABLE" RECS_PLACE=http://127.0.0.1:4790 RECS_STORE=$C/store; refused b "$D http://127.0.0.1:4790 $BY_FILE" RECS_PLACE= RECS_STORE=$C/store; place 'http://127.0.0.1:4790\n'; refused c "$D http://127.0.0.1:4790 $BY_FILE" RECS_STORE=$C/store`: each is refused so and untouched: the words follow what named the place, `RECS_PLACE` where it names the usual one, and not `RECS_PLACE` where it is empty and so names none, as `UI-143 §8, §9: The reply the service gives when a start fails` and `BR-261 §3: RECS_PLACE names the service's place for one start of it` give. Fails where the words are picked by whether the place is the usual one, or by whether the variable is set.
8. Run `Z="$W/docs $W/records $C/other"; take t1 127.0.0.1 4790; refused a "$D http://127.0.0.1:4790 $BY_FILE" RECS_STORE=$C/store; place 'http://127.0.0.1:4800\n'; start a http://127.0.0.1:4800 RECS_STORE=$C/store; take t2 127.0.0.1 4900; refused b "$D http://127.0.0.1:4900 $BY_VARIABLE" RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$C/other; start b http://127.0.0.1:4901 RECS_PLACE=http://127.0.0.1:4901 RECS_STORE=$C/other; answers a http://127.0.0.1:4800; cat $F`: a and b are each refused so and untouched at first; the record keeper does what each reply says, and the next start answers at the place then named, a at 4800 and b at 4901, a still answering and the file still holding `http://127.0.0.1:4800`, as `UI-143 §8, §9: The reply the service gives when a start fails`, `BR-259 §1: A committed file names another place for a system's service` and `BR-261 §1: RECS_PLACE names the service's place for one start of it` give. Fails where a reply sends the record keeper to a setting that does not move the service.

A place that is out of its form

9. Run `place 'http://127.0.0.1:4800\n'; for v in ' ' ' http://127.0.0.1:4900' 'http://127.0.0.1:4900 ' 'http://127.0.0.1:49x0' 'http://127.0.0.1:004900' 'http://:4900' 'http://[::1]:4900' 'http://lending_library:4900' 'http://ola@127.0.0.1:4900' 'http://127.0.0.1:4900#loans'; do refused a "$D RECS_PLACE does not name a place: $v" RECS_PLACE="$v" RECS_STORE=$C/store; done`: each of the ten is refused so and untouched, its value given as it is, spaces included, as `UC-239 §2e, §2e1: Start the records service`, `UI-143 §7: The reply the service gives when a start fails`, `BR-261 §4: RECS_PLACE names the service's place for one start of it` and `IO-187 §host, §port: The file that names the service's place` give. Fails where the value is trimmed before it is read, where one space is taken for an empty value, or where the value is read as any URL is: an underscore, a user, a fragment or a port of six digits is let through.
10. Run `for v in ' http://127.0.0.1:4800' 'http://127.0.0.1:4800 ' 'http://127.0.0.1:48x0' 'http://127.0.0.1:004800' 'http://lending_library:4800' 'http://ola@127.0.0.1:4800' 'http://127.0.0.1:4800#loans'; do place "$v\n"; refused a "$D $F does not name a place: $v" RECS_STORE=$C/store; done; for e in '' '\r\n' '\n\n' '\r\n\r\n'; do place "127.0.0.1:4800$e"; refused b "$D $F does not name a place: 127.0.0.1:4800" RECS_STORE=$C/store; done`: each of the eleven is refused so and untouched: the line is given as it is, spaces included, and what ends it, or the empty lines after it, is no part of it, as `UC-239 §2d, §2d1: Start the records service`, `UI-143 §5: The reply the service gives when a start fails` and `IO-187 §host, §port: The file that names the service's place` give. Fails where the file is trimmed before it is read, where a CR is shown, or where an empty line after a line out of the form is said to be more than one line.
11. Run `for e in '\n  \n' '\r\n127.0.0.1:4800\r\n' 'http://127.0.0.1:4800\n\nhttp://127.0.0.1:4800\n'; do place "$e"; refused a "$D $F does not name a place: it holds more than one line" RECS_STORE=$C/store; done; place '\r\n\n'; refused b "$D $F does not name a place: it is empty" RECS_STORE=$C/store`: each is refused so and untouched: a line after the first that is not empty decides, whether the first line is empty or an empty line comes between; and a line that ends in CR LF is as empty as one that ends in LF; as `UI-143 §6, §11: The reply the service gives when a start fails` gives. Fails where a file of an empty line and a line of spaces is said to be empty, or where only the second line is looked at.
12. Run `for v in http://127.0.0.1:04900 HTTP://127.0.0.1:4900; do start a http://127.0.0.1:4900 RECS_PLACE=$v RECS_STORE=$C/store; stop a; done; place 'http://127.0.0.1:04800\n'; start a http://127.0.0.1:4800 RECS_STORE=$C/store`: the service answers each time, as `IO-187 §port: The file that names the service's place` gives a port one to five digits, from 1 to 65535, and its form is ABNF as RFC 5234 gives it, in which `"http://"` stands for those letters in either case. Fails where the form is held narrower than the record gives it.

What names the place for one start

13. Run `start a http://127.0.0.1:4790 RECS_PLACE= RECS_STORE=$C/store; silent http://127.0.0.2:4790; stop a; place '127.0.0.1:4800\n'; refused b "$D $F does not name a place: 127.0.0.1:4800" RECS_PLACE= RECS_STORE=$C/store; place ''; refused c "$D $F does not name a place: it is empty" RECS_PLACE= RECS_STORE=$C/store`: with `RECS_PLACE` empty and no file, a answers at the usual place, and nothing answers at the same port of 127.0.0.2; b and c are refused so and untouched, for the file; as `BR-261 §3: RECS_PLACE names the service's place for one start of it` has an empty value name no place, `BR-259 §2: A committed file names another place for a system's service` and `BR-258: Every system's service is at one usual place by default` give the usual one, and `UI-143 §5, §11: The reply the service gives when a start fails` the lines. Fails where an empty value leads past the file to the usual place, or where the service at the usual place answers at every address.
14. Run `take t1 127.0.0.1 4800; for e in '' 'http://127.0.0.1:4800\nhttp://127.0.0.1:4801\n' 'http://127.0.0.1:4800\n'; do place "$e"; sha256sum $F; start a http://127.0.0.1:4790 RECS_PLACE=http://127.0.0.1:4790 RECS_STORE=$C/store; stop a; sha256sum $F; done`: the service answers at the usual place each time, whether the file is empty, holds more than one line, or names a place that is taken, and the two sums of each round are the same, as `BR-261 §1: RECS_PLACE names the service's place for one start of it` and its rule give: where `RECS_PLACE` is in the form, the file is not read. Fails where the file is read all the same, or where a `RECS_PLACE` that names the usual place is taken for none.
15. Run `refused a '' RECS_PLACE=http://192.0.2.1:4900 RECS_STORE=$C/store; refused b '' RECS_PLACE=http://records.example:4900 RECS_STORE=$C/store; place 'http://192.0.2.1:4800\n'; refused c '' RECS_STORE=$C/store`: each place is in the form, and its host is not this machine: each shows `ended, status 1`, nothing on standard output, and on standard error one line that begins `the service did not start: ` and says why, and does not say `is taken`, as `IO-187 §host: The file that names the service's place`, `UI-143: The reply the service gives when a start fails` for a cause no other record gives a reply for, and `IO-185 §1: Exit status and stream of a start that fails` give. Whether anything is touched is not asked here. Fails where the service answers at this machine's own address in its place, where the runtime's own report is shown, or where every failure to answer at a place is said to be a place taken.

The proposal file of 3, `$S/lend.org`, written after the set-up, which begins at the margin:

    #+TITLE: Lend a book
    #+SOURCE_RECORD: ?lend

    * ?lend Lend a book
    :PROPERTIES:
    :KIND: UC
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Trigger
    A borrower asks for a book.

    ** Minimal guarantee
    No book is lent twice.

    ** Success guarantee
    The borrower holds the book.

    ** Stakeholders and interests
    - i1. Borrower – wants the book.

    ** Main success scenario
    1. The borrower asks for the book.
    2. The desk hands it over.
