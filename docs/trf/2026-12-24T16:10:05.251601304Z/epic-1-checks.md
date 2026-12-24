Set-up, once for the file; its commands are for bash. `$R` is this system's repository and `REV` the revision of the merged reification. Everything runs in a network namespace of its own, so neither a service nor a recs-db that goes to the wrong place meets the live service at `http://127.0.0.1:4790`; each records store is made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives; `HOME` is a scratch folder; and the checkout's `docs/records-store.name` no longer names the live folder.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<the merged revision>
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir "$S/home" "$S/none"
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    cat >$S/env.sh <<EOF
    export R=$R S=$S W=$W HOME=$S/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1
    export RECS_RELATE_BIN=$R/.relate/bin/relate; unset RECS_PLACE RECS_STORE RECS_HOST RECS_PORT RECS_SERVICE
    EOF
    cat >>$S/env.sh <<'EOF'
    run() { ( cd $W/service && exec env "$@" mix run --no-halt </dev/null >$S/$n.out 2>$S/$n.err ) & pid=$!; echo $pid >$S/$n.pid; }
    # start NAME PLACE [VAR=value ...]: waits until the service answers at PLACE, or ends
    start() { n=$1; p=$2; shift 2; run "$@"
      for i in $(seq 240); do
        kill -0 $pid 2>/dev/null || { wait $pid; echo "$n ended, status $?"; cat $S/$n.err; return; }
        curl -s -o /dev/null "$p/projections/UC" && { echo "$n answers at $p"; return; }; sleep .25
      done; echo "$n does not answer at $p"; }
    # refused NAME [VAR=value ...]: waits until the service ends, and shows its status and both streams
    refused() { n=$1; shift; run "$@"
      for i in $(seq 240); do
        kill -0 $pid 2>/dev/null || { wait $pid; echo "$n ended, status $?"; echo "out:"; cat $S/$n.out; echo "err:"; cat $S/$n.err; return; }; sleep .25
      done; echo "$n still runs"; stop $n; }
    # stop NAME: ends the process whose pid was kept
    stop() { q=$(cat $S/$1.pid); kill -TERM $q 2>/dev/null; for i in $(seq 80); do kill -0 $q 2>/dev/null || return 0; sleep .25; done; echo "$1, pid $q, still runs"; }
    take() { /usr/bin/python3 -m http.server $1 --bind 127.0.0.1 >$S/take-$1.out 2>$S/take-$1.err & echo $! >$S/take-$1.pid; sleep 1; }
    place() { printf '%b' "$1" >$W/docs/records-service.place; }
    noplace() { rm -f $W/docs/records-service.place; }
    # ask FOLDER ARGUMENT ...: runs recs-db in FOLDER, and shows its status and both streams
    ask() { ( cd "$1" && shift && $W/recs_db/recs-db "$@" >$S/ask.out 2>$S/ask.err; echo "status $?"; echo "out:"; cat $S/ask.out; echo "err:"; cat $S/ask.err ); }
    silent() { curl -s -o /dev/null "$1/" && echo "$1 answers" || echo "nothing at $1"; }
    EOF
    ( unshare -rn sh -c 'ip link set lo up; exec sleep infinity' & echo $! >$S/ns.pid ); sleep 1
    printf '#!/bin/sh\nBASH_ENV=%s/env.sh exec nsenter -t $(cat %s/ns.pid) -U -n --preserve-credentials bash "$@"\n' $S $S >$S/in; chmod +x $S/in
    $S/in <<'EOF'
    mv $W/records/store $S/copy-in-checkout; echo lending-library-7k3m9x2q >$W/docs/records-store.name; noplace
    (cd $W/service && mix compile) && (cd $W/recs_db && mix escript.build)
    EOF

Run the commands of each check through `$S/in <<'EOF'` … `EOF`, which loads the functions above. Unless a check says otherwise, the checkout holds no copy at `records/store`, so a service starts on a new, empty records store. After each check: `stop` each name the check started or took, then `noplace`; `stop` ends a process by the pid kept in `$S/<name>.pid`. "Refused with X" means: the service ended with status 1, `err:` shows the one line X and nothing else, and `out:` shows nothing. At the end: `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf $S`.

Where recs-db finds the service, and what it says where it does not

1. With no `docs/records-service.place`, run `start a http://127.0.0.1:4790 RECS_STORE=$S/c1`, then `ask $W projection UC` and `ask $W/docs projection UC`: the service answers at the usual place, and each call ends 0 with nothing on `err:`, as `BR-259 §2: A committed file names another place for a system's service` and `BR-258: Every system's service is at one usual place by default` give. Fails where either has another default, or needs the file.
2. With no file and no service, run `ask $W projection UC`: status 3, nothing on `out:`, and `err:` is one line, `cannot reach the service at http://127.0.0.1:4790: ` and why, as `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails` gives. Fails where the address is left out or is not the one asked.
3. Run `place 'http://127.0.0.1:4800\n'`, `start a http://127.0.0.1:4800 RECS_STORE=$S/c3`, `silent http://127.0.0.1:4790`, then `ask` with `projection UC` in `$W`, `$W/docs` and `$W/recs_db`: the service answers at 4800 and nothing does at 4790, and each call ends 0, as `BR-259 §1: A committed file names another place for a system's service`, `IO-187 §port: The file that names the service's place` and `UC-239 §2: Start the records service` give. Fails where the file is looked for in the folder run in and not at the root of the git worktree, or where only one of the two reads it.
4. Run `place 'http://127.0.0.1:4800\n'`, `mkdir -p $S/none/docs`, `echo http://127.0.0.1:4901 >$S/none/docs/records-service.place`, then `ask $S/none projection UC` with no service running: `err:` names `http://127.0.0.1:4790`, as `BR-259 §4: A committed file names another place for a system's service` gives. Fails where recs-db reads the file of the worktree it was built in (4800), or one in a folder that is in no git worktree (4901).
5. Run `place 'http://127.0.0.1:4800\n'`, `start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c5`, then `ask $W --service http://127.0.0.1:4900 projection UC` and `cat $W/docs/records-service.place`: the call ends 0, and the file still holds `http://127.0.0.1:4800`, as `BR-260 §1: --service names the service's place for one call of recs-db` gives. Fails where the file wins over `--service`, as nothing answers at 4800.
6. Straight after 5, before `stop a`, run `ask $W projection UC`: status 3, and `err:` names `http://127.0.0.1:4800`, as `BR-260 §2: --service names the service's place for one call of recs-db` gives. Fails where the place `--service` named is kept, as 4900 still answers.
7. Run `place '127.0.0.1:4800\n'`, `start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c7`, then `ask $W --service http://127.0.0.1:4900 projection UC`: status 0, and no word of the file, which is not read, as `BR-260: --service names the service's place for one call of recs-db` gives. Fails where recs-db reads the file before it looks at `--service`.
8. Run `place 'http://127.0.0.1:4800\n'`, `take 4900`, then `RECS_PLACE=http://127.0.0.1:4900 ask $W projection UC`: `err:` names `http://127.0.0.1:4800`, and `$S/take-4900.err` shows no request, since `BR-261: RECS_PLACE names the service's place for one start of it` names a place for the service's start alone, and recs-db reads the file, as `BR-259: A committed file names another place for a system's service` gives. Fails where recs-db reads `RECS_PLACE` too.
9. Run `place 'http://127.0.0.1:4800\n'` and `start a http://127.0.0.1:4800 RECS_STORE=$S/c9`; write the proposal file `$S/lend.org` below; run `ask $W propose $S/lend.org`, then `ask $W proposals`: the first ends 0 and says `TRF-1: Lend a book proposed at ` and a version, or the number the service drew in place of 1, the file now holds a line `#+PROPOSAL: ` with that identifier, and the second lists the proposal, as `UC-236 §1: Send a proposal` gives with the place of `BR-259 §1: A committed file names another place for a system's service`. Fails where sending finds the service's place in another way than reading does.
10. Write `$S/lend.org` anew and run `place 'http://127.0.0.1:4800\n'` with no service running, then `ask $W propose $S/lend.org`: status 3, nothing on `out:`, `err:` is one line, `cannot reach the service at http://127.0.0.1:4800: ` and why, and the file holds no `#+PROPOSAL:`, as `UC-236 §2c, §2c1: Send a proposal` and `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails` give. Fails where the reply is another for a command that writes, or the file is written into.
11. For each line L of `127.0.0.1:4800`, `http://127.0.0.1`, `https://127.0.0.1:4800`, `http://127.0.0.1:4800/`, `http://127.0.0.1:0`, `http://127.0.0.1:65536`, `http://:4800`, `http://[::1]:4800`, run `place 'L\n'` and `ask $W projection UC`: status 3, nothing on `out:`, and `err:` is the one line `cannot reach the service: $W/docs/records-service.place does not name a place: L`, with `$W` as its path, as `UI-144 §2: The reply recs-db gives when the service cannot be reached or fails` and `IO-187 §host, §port: The file that names the service's place` give. Fails where a line is read as a URL is and not by the form: a port of 0 or 65536, or a path after the port, is let through.
12. For each of `http://127.0.0.1:4800\nhttp://127.0.0.1:4900\n`, `http://127.0.0.1:4800\n  \n`, `127.0.0.1:4800\nx\n` and `\nhttp://127.0.0.1:4800\n`, run `place` with it and `ask $W projection UC`: status 3, and `err:` is the one line `cannot reach the service: $W/docs/records-service.place does not name a place: it holds more than one line`, as `UI-144 §3: The reply recs-db gives when the service cannot be reached or fails` gives. Fails where the first line alone is read, a line of spaces is taken for an empty one, or the words of §2 are said where the first line is out of the form too.
13. For each of the empty file, `\n`, `\n\n`, `\r\n` and `\r\n\r\n`, run `place` with it (`place ''` for the empty file) and `ask $W projection UC`: status 3, nothing on `out:`, and `err:` is the one line `cannot reach the service: $W/docs/records-service.place does not name a place: it is empty`; then the same with `  \n`, a line of two spaces, which is no empty line: the line ends in `does not name a place: ` and the two spaces; as `UI-144 §2, §4: The reply recs-db gives when the service cannot be reached or fails` gives. Fails where an empty file is taken for no file and the usual place asked, where the words of §2 are said with nothing after them, or where a file of several empty lines is said to hold more than one line.
14. For each of `http://127.0.0.1:4800`, `http://127.0.0.1:4800\n\n`, `http://127.0.0.1:4800\r\n` and `http://127.0.0.1:4800\r\n\r\n`, run `place` with it and `ask $W projection UC` with no service running: `err:` begins `cannot reach the service at http://127.0.0.1:4800: `, with no stray character in the address, as the form `IO-187: The file that names the service's place` gives lets it end in no LF, or in several, LF or CR LF. Fails where the file is refused, or a CR is kept in the place.
15. Run `place 'http://records.example:4790\n'` and `ask $W projection UC`: `err:` begins `cannot reach the service at http://records.example:4790: `, as `IO-187 §host: The file that names the service's place` lets the host be the name of another machine. Fails where a name is refused, or 127.0.0.1 is asked in its place.

Where the service answers, and a start refused for its place

16. For each of the endings of 14, run `place` with it and `start a http://127.0.0.1:4800 RECS_STORE=$S/c16`, then `stop a`: the service answers there each time, as `IO-187 §host, §port: The file that names the service's place` gives. Fails where the service reads the file by another form than recs-db.
17. For each line L of 11, run `place 'L\n'` and `refused a RECS_STORE=$S/c17`: refused with `the service did not start: $W/docs/records-service.place does not name a place: L`, and `$S/c17` is not there, as `UC-239 §2d, §2d1: Start the records service` and `UI-143 §5: The reply the service gives when a start fails` give. Fails where the service falls back on the usual place, or makes the records store before it reads its place.
18. For each file of 12, run `place` with it and `refused a RECS_STORE=$S/c18`: refused with `the service did not start: $W/docs/records-service.place does not name a place: it holds more than one line`, as `UI-143 §6: The reply the service gives when a start fails` gives. Fails where the words of §5 are said for a file whose first line is out of the form as well.
19. For each file of 13, run `place` with it and `refused a RECS_STORE=$S/c19`: refused with `the service did not start: $W/docs/records-service.place does not name a place: it is empty`, and for the line of two spaces with `the service did not start: $W/docs/records-service.place does not name a place: ` and the two spaces; `$S/c19` is not there; as `UC-239 §2d, §2d1: Start the records service` and `UI-143 §5, §11: The reply the service gives when a start fails` give. Fails where the service takes an empty file for no file and answers at the usual place, or ends a line at `does not name a place: ` with nothing after it for an empty file.
20. Run `place 'http://127.0.0.1:4800\n'`, `start a http://127.0.0.1:4800 RECS_STORE=$S/c20a`, `start b http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c20b`, then `ask $W projection UC` and `ask $W --service http://127.0.0.1:4900 projection UC`: both services answer, each at its own place, and `$W/docs/records-service.place` is as it was, as `BR-261 §1: RECS_PLACE names the service's place for one start of it` gives. Fails where the second start is refused, ends the first, or writes the file.
21. Straight after 20, `stop a` and `stop b`, then run `start c http://127.0.0.1:4800 RECS_STORE=$S/c20b` and `silent http://127.0.0.1:4900`: the service answers at 4800, and nothing does at 4900, as `BR-261 §2: RECS_PLACE names the service's place for one start of it` gives. Fails where the place `RECS_PLACE` named is kept, with the records store or elsewhere; the records store is the one started at 4900 for that reason.
22. Run `place 'http://127.0.0.1:4800\n'` and `start a http://127.0.0.1:4800 RECS_PLACE= RECS_STORE=$S/c22`: the service answers at 4800, as `BR-261 §3: RECS_PLACE names the service's place for one start of it` gives. Fails where an empty value is refused as out of the form.
23. For each value V of `127.0.0.1:4900`, `http://127.0.0.1`, `https://127.0.0.1:4900`, `http://127.0.0.1:4900/`, `http://127.0.0.1:0` and `http://127.0.0.1:65536`, run `place 'http://127.0.0.1:4800\n'` and `refused a RECS_PLACE=V RECS_STORE=$S/c23`: refused with `the service did not start: RECS_PLACE does not name a place: V`, and `$S/c23` is not there, as `UC-239 §2e, §2e1: Start the records service`, `UI-143 §7: The reply the service gives when a start fails` and `BR-261 §4: RECS_PLACE names the service's place for one start of it` give. Fails where the service passes over the value and answers at the place the file holds: `refused` then says it still runs.
24. Run `place '127.0.0.1:4800\n'` and `start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c24`: the service answers at 4900, as the file is not read where `RECS_PLACE` is in the form, as `BR-261: RECS_PLACE names the service's place for one start of it` gives. Fails where the file is read first and refused.
25. Run `start a http://127.0.0.2:4900 RECS_PLACE=http://127.0.0.2:4900 RECS_STORE=$S/c25` and `silent http://127.0.0.1:4900`: the service answers at 127.0.0.2 and not at 127.0.0.1; then `stop a`, run `start a http://localhost:4900 RECS_PLACE=http://localhost:4900 RECS_STORE=$S/c25` and `ask $W --service http://localhost:4900 projection UC`: status 0; as `IO-187 §host: The file that names the service's place` lets the host be an IPv4 address or a name. Fails where the port alone is used, and the host is always 127.0.0.1 or every address.
26. Run `start a http://127.0.0.1:65535 RECS_PLACE=http://127.0.0.1:65535 RECS_STORE=$S/c26`: the service answers there, the highest port `IO-187 §port: The file that names the service's place` gives. Fails where the bound is one too low; 11, 17 and 23 try the port one above it.
27. Run `place 'http://127.0.0.1:4800\n'`, `start a http://127.0.0.1:4800 RECS_STORE=$S/c27a`, then `refused b RECS_STORE=$S/c27b` and `ask $W projection UC`: b is refused with `the service did not start: http://127.0.0.1:4800 is taken; to name another place, write it in docs/records-service.place`, `$S/c27b` is not there, and a still answers, as `UC-239 §2f, §2f1: Start the records service` and `UI-143 §8: The reply the service gives when a start fails` give. Fails where the place is found taken only once the records store was opened or replaced, or where the runtime's own report is shown.
28. Run `place 'http://127.0.0.1:4800\n'`, `take 4800`, then `refused a RECS_STORE=$S/c28`: refused with the same line as in 27, as `UI-143 §8: The reply the service gives when a start fails` gives it for a place taken by anything else. Fails where only another service of the system is told from a free place.
29. With no file, run `take 4790`, then `refused a RECS_STORE=$S/c29`: refused with `the service did not start: http://127.0.0.1:4790 is taken; to name another place, write it in docs/records-service.place`, as `UI-143 §8: The reply the service gives when a start fails` and `BR-259 §2: A committed file names another place for a system's service` give. Fails where the service goes on to another port, or names no place where no file does.
30. Run `take 4900`, then, once after `place 'http://127.0.0.1:4800\n'` and once after `place 'http://127.0.0.1:4900\n'`, `refused a RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c30`: each time refused with `the service did not start: http://127.0.0.1:4900 is taken; to name another place, set RECS_PLACE to it`, as `UI-143 §9: The reply the service gives when a start fails` gives. Fails where the words of §8 are said, the second time because the file names the same place.

A start refused for its records store's folder, or stopped

31. With `RECS_STORE` not set, for each line L of `Lending Library-7k3m9x2q`, `lending-library`, `7k3m9x2q`, `library-7k3m9x2`, `library-7k3m9x2qa`, `lending--library-7k3m9x2q`, `library-7K3M9X2Q` and `../library-7k3m9x2q`, run `echo 'L' >$W/docs/records-store.name` and `refused a RECS_PLACE=http://127.0.0.1:4900`: refused with `the service did not start: $W/docs/records-store.name does not name a folder: L`, and nothing is made under `$HOME/.local/share/the-recs-files/stores`, as `UC-239 §2b, §2b1: Start the records service`, `UI-143 §1: The reply the service gives when a start fails` and `IO-186 §readable-name, §drawn: The file that names the records store's folder` give; then write `lending-library-7k3m9x2q` back. Fails where the drawn characters are not counted, a missing readable name is let through (`7k3m9x2q`), or the line is used as a path unread. In `lending-library` the last word has seven characters, so it is no drawn part.
32. With `RECS_STORE` not set, for each of `lending-library-7k3m9x2q\nlibrary-p04tz8wd\n`, `lending-library-7k3m9x2q\n  \n`, `Lending Library\nx\n` and `\nlending-library-7k3m9x2q\n`, run `printf` with it into `$W/docs/records-store.name` and `refused a RECS_PLACE=http://127.0.0.1:4900`: refused with `the service did not start: $W/docs/records-store.name does not name a folder: it holds more than one line`, as `UI-143 §3: The reply the service gives when a start fails` gives; then write the name back. Fails where the first line alone is read, or the words of §1 are said.
33. With `RECS_STORE` not set, for each of the empty file, `\n`, `\n\n`, `\r\n` and `\r\n\r\n`, run `printf` with it into `$W/docs/records-store.name` and `refused a RECS_PLACE=http://127.0.0.1:4900`: refused with `the service did not start: $W/docs/records-store.name does not name a folder: it is empty`; then the same with `  \n`: refused with `the service did not start: $W/docs/records-store.name does not name a folder: ` and the two spaces; as `UC-239 §2b, §2b1: Start the records service` and `UI-143 §1, §10: The reply the service gives when a start fails` give; then write the name back. Fails where an empty file is said to be not there, where the words of §1 are said with nothing after them, or where the service starts on the folder that holds the records stores itself.
34. With `RECS_STORE` not set, for each of `lending-library-7k3m9x2q`, `lending-library-7k3m9x2q\n\n`, `lending-library-7k3m9x2q\r\n` and `a1-00000000\r\n\r\n`, run `printf` with it into `$W/docs/records-store.name`, `start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900`, `ls -b $HOME/.local/share/the-recs-files/stores` and `stop a`: the service starts each time, on the folder `lending-library-7k3m9x2q`, the last time on `a1-00000000`, and at the end these two folders alone are there, as `IO-186 §readable-name, §drawn: The file that names the records store's folder` gives; then write the name back. Fails where a CR is kept: `ls -b` then shows `\r` at the end of a folder's name.
35. Run `refused a RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=library/store`, then `find $W $HOME -path '*library/store*'`: refused with `the service did not start: RECS_STORE is not an absolute path: library/store`, and `find` shows nothing, as `UC-239 §2c, §2c1: Start the records service` and `UI-143 §2: The reply the service gives when a start fails` give. Fails where the path is read from the folder the service runs in.
36. Put a copy in the checkout, `git -C $R archive 341e910 records/store | tar -x -C $W`, so that the start takes longer; then run `n=a; run RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c36; while kill -0 $pid && ! pgrep -f "relate .*$S/c36" >/dev/null; do sleep .02; done; curl -s -o /dev/null http://127.0.0.1:4900/ && echo late; kill -TERM $pid; wait $pid; echo "status $?"; cat $S/a.out $S/a.err`: status 1, and the one line `the service did not start: it was stopped first`; then `pgrep -f "relate .*$S/c36"` shows nothing, and `start b http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c36` answers; as `UC-239 §1a, §1a1: Start the records service` and `UI-143 §4: The reply the service gives when a start fails` give. Where it says `late` the service had started, and the run counts for nothing: remove `$S/c36` and run it again, until three runs were not late. Fails where the service ends with nothing said, or with status 0 or 143. After it, `rm -rf $W/records/store`.

The records store's folder is replaced whole

37. Make a records store that lacks a record change the copy holds: `mkdir $S/c37`, `git -C $R archive b9a154b records/store | tar -x -C $W`, `start a http://127.0.0.1:4900 RECS_PLACE=http://127.0.0.1:4900 RECS_STORE=$S/c37/store`, `ask $W --service http://127.0.0.1:4900 show UC-241`, which does not say `Accepted`, then `stop a`; run `echo mine >$S/c37/store/notes.txt; echo mine >$S/c37/notes.txt; rm -rf $W/records/store` and `git -C $R archive 341e910 records/store | tar -x -C $W`; then the same `start` and `ask` again: the service starts, `UC-241: Start a system's records from its reification` is shown as `Accepted since 2026-12-23T19:06:21.417218014Z`, and `$S/c37/store/notes.txt` is gone, as `BR-257 §1, §2: The records store's folder is the service's own, and is replaced whole` gives. Fails where the start is refused for the file, or the copy's files are written over the folder's and `notes.txt` stays.
38. After 37, run `cat $S/c37/notes.txt; ls $S/c37`: it holds `mine`, and only `notes.txt` and `store` are there, as `BR-257 §4: The records store's folder is the service's own, and is replaced whole` gives. Fails where the folder's parent is replaced, or the folder replaced is left beside it under another name.
39. After 38, `stop a`, run `echo mine >$S/c37/store/notes.txt` and the same `start` again, the copy as it is and so holding no record change the records store lacks: the service starts, `UC-241` is still accepted, and `$S/c37/store/notes.txt` still holds `mine`, as `BR-257 §3: The records store's folder is the service's own, and is replaced whole` gives. Fails where the copy replaces the records store at every start. After it, `rm -rf $W/records/store`.

Settings no record names, by the record keeper's ruling of 2026-12-23: each is ignored, with no reply of its own

40. Run `place 'http://127.0.0.1:4800\n'`, `start a http://127.0.0.1:4800 RECS_HOST=127.0.0.2 RECS_PORT=4901 RECS_STORE=$S/c40`, `silent http://127.0.0.2:4901`, `silent http://127.0.0.1:4901`, `silent http://127.0.0.2:4800` and `/usr/bin/grep -h -e RECS_HOST -e RECS_PORT $S/a.out $S/a.err`: the service answers at 4800 on 127.0.0.1 alone, and `grep` shows nothing, as `BR-259 §1: A committed file names another place for a system's service` gives the place. Fails where either variable still moves the host or the port.
41. With no file, run `start a http://127.0.0.1:4790 RECS_HOST=nowhere RECS_PORT=none RECS_STORE=$S/c41` and the `grep` of 40: the service answers at the usual place, and `grep` shows nothing, as `BR-259 §2: A committed file names another place for a system's service` gives the place. Fails where the values are still read, and refused.
42. Run `place 'http://127.0.0.1:4800\n'`, `take 4901`, then `RECS_SERVICE=http://127.0.0.1:4901 ask $W projection UC`, and, after `noplace`, the same again, with no service running: `err:` is one line each time, naming `http://127.0.0.1:4800` and then `http://127.0.0.1:4790`, and neither names `RECS_SERVICE`; `$S/take-4901.err` shows no request; as `BR-259 §1, §2: A committed file names another place for a system's service` gives the place. Fails where `RECS_SERVICE` still names the place, the second time where it only stands in for a missing file.
43. Run `ask $W` with no arguments: the list of the commands names no `RECS_SERVICE`, which has no effect: `BR-259: A committed file names another place for a system's service` and `BR-260: --service names the service's place for one call of recs-db` give all that names the place. Fails where the list still offers it.

What a system's AGENTS.md says

44. Run `git -C $R ls-tree --name-only $REV docs/records-service.place` and `git -C $R show $REV:AGENTS.md | /usr/bin/grep -n -o -E 'http://[^ ]*|127\.0\.0\.1:[0-9]+' | sort -u`: this system's repository holds no such file, and each place its AGENTS.md gives for the service is `127.0.0.1:4790`, as `BR-258 §1: Every system's service is at one usual place by default` gives where the record keeper has named no other. Fails where the file is there, or AGENTS.md names another place.

What the code, README.md and the skills' reification map cite

45. Run `git -C $R grep -nwE 'UC-225|UC-232|UI-137|UI-122|UI-139|UI-141|IO-184|UC-88|UC-93|UC-101|UC-102' $REV -- service recs_db README.md docs/reification-skills-map.csv`: no line it shows is a citation, each being an identifier in a fixture, an example or recorded output, since a comment cites a superseded record only until the reification is brought in line, as `ADR-182 §Consequences: A comment in code or a test is a citation and nothing else` gives, and a row's record is the one its lines reify, as `IO-170: A reification map` gives. Fails where one place still cites a record its successor replaced.

The proposal file of 9 and 10, `$S/lend.org`, which begins at the margin:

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
