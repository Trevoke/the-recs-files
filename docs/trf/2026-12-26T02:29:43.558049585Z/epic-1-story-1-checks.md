Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `REV` is the revision checked, `B` the binary of recs-db built from it on this machine, and `B2` a second one, built as `B` was, from a checkout of `REV` where the usage alone was changed, by `sed -i 's/The service is at --service/A service is at --service/' recs_db/lib/recs_db/cli.ex`; each is given by its absolute path. The recs-db of today is the one of `OLD`, the revision the change was planned on, built as an escript. The records store is made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives, and everything runs in a network namespace and a home of its own, so that nothing meets the service at `http://127.0.0.1:4790` of this machine. The binary runs where the folder that holds this machine's Erlang is seen empty, and with a `PATH` that finds none.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; B=<path>; B2=<path>; OLD=d67483a; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; O=$S/o; L=$S/lending-library; P=http://127.0.0.1:4900; N=$S/home/.local/share/the-recs-files
    mkdir $S/home $S/old-home $S/tmp $S/bin $S/bin2; cp $B $S/bin/recs-db; cp $B2 $S/bin2/recs-db
    git clone -q --no-checkout $R $W && git -C $W checkout -q --detach $(git -C $R rev-parse $REV) && cp -a $R/service/deps $W/service/deps
    git clone -q --no-checkout $R $O && git -C $O checkout -q --detach $(git -C $R rev-parse $OLD)
    E=$(cd $W/service && dirname "$(asdf which mix)"); X=$(cd $W/service && dirname "$(asdf which erl)"); A=${ASDF_DATA_DIR:-$HOME/.asdf}
    unshare --user --net --mount --map-current-user --keep-caps sh -c 'ip link set lo up; mount -t tmpfs none "$0"; exec sleep infinity' $A >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    # in: with this machine's Erlang, for the service and the recs-db of today; bare: with none, for the binary, in the home $H; both in the network namespace, and with no right a user lacks
    cat >$S/in <<EOF
    #!/bin/bash
    exec nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -u RECS_STORE HOME=$S/old-home LANG=C.UTF-8 TMPDIR=$S/tmp PATH=$E:$X:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_PLACE=$P "\$@"
    EOF
    cat >$S/bare <<EOF
    #!/bin/bash
    exec nsenter -t $(cat $S/ns.pid) -U -n -m --wdns="\$PWD" --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME="\${H:-$S/home}" LANG=C.UTF-8 PATH=/usr/bin:/bin "\$@"
    EOF
    chmod +x $S/in $S/bare
    [ "$($S/in readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && [ "$($S/bare readlink /proc/self/ns/net)" = "$($S/in readlink /proc/self/ns/net)" ] && [ -z "$($S/in ss -Hltn)" ] && echo "a network namespace of its own" || echo "STOP: run nothing more"
    $S/bare sh -c 'command -v erl beam.smp escript elixir; ls -A '$A && echo "nothing above: no Erlang is found"
    (cd $W/service && $S/in mix compile) && (cd $O/recs_db && $S/in mix escript.build)
    db() { $S/bare timeout 60 $S/bin/recs-db "$@" </dev/null; }
    old() { $S/in timeout 60 $O/recs_db/recs-db "$@" </dev/null; }
    # run ARGUMENTS: runs the binary, and shows its exit status and the first lines of each stream
    run() { local f; db "$@" >$S/out 2>$S/err; echo "status $?"; for f in out err; do echo "$f: $(wc -l <$S/$f) lines"; head -3 $S/$f; done; }
    # same ARGUMENTS: runs the binary and the recs-db of today, and compares their exit statuses and streams
    same() { old "$@" >$S/old.out 2>$S/old.err; local o=$?; db "$@" >$S/out 2>$S/err; local n=$?
      if [ $o = $n ] && cmp -s $S/old.out $S/out && cmp -s $S/old.err $S/err; then echo "same, status $n, out $(wc -l <$S/out), err $(wc -l <$S/err): $*"
      else echo "DIFFERS, status $o then $n: $*"; diff $S/old.out $S/out | head -5; diff $S/old.err $S/err | head -5; fi; }
    cat >$S/stand-in.py <<'PY'
    import sys, time
    from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
    folder, port, status, seconds, body = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4]), sys.argv[5].encode()
    class Answer(BaseHTTPRequestHandler):
        def any(self):
            sent = self.rfile.read(int(self.headers.get('content-length') or 0))
            with open(folder + '/asked', 'ab') as f: f.write(f'{self.command} {self.path} '.encode() + sent + b'\n')
            time.sleep(seconds)
            try:
                self.send_response(status); self.send_header('content-type', 'application/json')
                self.send_header('content-length', str(len(body))); self.end_headers(); self.wfile.write(body)
            except OSError: pass
        do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = any
        def log_message(self, *a): pass
    server = ThreadingHTTPServer(('127.0.0.1', port), Answer)
    open(folder + '/ready', 'w').close()
    server.serve_forever()
    PY
    # stand_in PORT STATUS SECONDS BODY: starts a stand-in for the service, which answers every request so, and writes each to $S/asked
    stand_in() { rm -f $S/ready; : >$S/asked; $S/in /usr/bin/python3 $S/stand-in.py $S "$@" >$S/stand-in.log 2>&1 & echo $! >$S/stand-in.pid
      for i in $(seq 40); do [ -e $S/ready ] && return 0; sleep .25; done; echo "the stand-in did not start"; cat $S/stand-in.log; return 1; }
    stand_in_ends() { kill $(cat $S/stand-in.pid); wait $(cat $S/stand-in.pid) 2>/dev/null; }
    # asking: runs the binary in the background until it waits for a slow stand-in's answer; its process is $p
    asking() { stand_in 4900 200 30 '[]' || return 1; $S/bare $S/bin/recs-db --service $P proposals </dev/null >$S/out 2>$S/err & p=$!
      for i in $(seq 80); do [ -s $S/asked ] && return 0; sleep .25; done; echo "recs-db asked nothing"; return 1; }
    # ended: waits, 10 seconds at most, until the process $p has ended
    ended() { for i in $(seq 40); do kill -0 $p 2>/dev/null || { wait $p; echo "ended, status $?"; return 0; }; sleep .25; done; echo "runs on"; return 1; }
    # left: each process whose program lies in a home of the checks
    left() { for d in /proc/[0-9]*; do e=$(readlink $d/exe 2>/dev/null); case "$e" in $S/*home*) echo "${d#/proc/} $e";; esac; done; }
    # start: starts the service of REV on a records store made from the copy the checkout holds, and waits, a minute at most, until its log says that it answers
    start() { rm -f $S/status; : >$S/log
      (cd $W/service; $S/in sh -c 'echo $$ >'$S'/service.pid; RECS_STORE='$S/records' exec mix run --no-halt' </dev/null >$S/log 2>&1; echo $? >$S/status) &
      for i in $(seq 240); do [ -e $S/status ] && { echo "the service did not start"; cat $S/log; return 1; }
        /usr/bin/grep -q 'Running RecsService.Web' $S/log && { echo "the service has started"; return 0; }; sleep .25; done; echo "the service has not started in a minute"; return 1; }
    # stop: stops the service start started, and waits, 20 seconds at most, until it has ended
    stop() { kill $(cat $S/service.pid); for i in $(seq 80); do [ -e $S/status ] && return 0; sleep .25; done; echo "the service runs on"; return 1; }
    mkdir -p $L/docs $L/proposals $L/src; git init -q $L; cd $L
    head_of() { printf '* %s\n:PROPERTIES:\n' "$1"; shift; printf ':%s\n' "$@" END:; }
    # a_proposal CONTEXT TERM USE-CASE: a proposal file of a bounded context, a term of it, and a use case that uses the term
    a_proposal() { printf '#+TITLE: Define a %s\n#+SOURCE_RECORD: ?term\n\n' "$2"
      head_of "?context $1" 'KIND: BC'; printf 'What the library does with its books, and for whom.\n\n'
      head_of "?term $2" 'KIND: UL' 'BELONGS_TO: ?context'; printf 'What a borrower owes the library, until a day it names.\n\n'
      head_of "?case $3" 'KIND: UC' 'USES: ?term from 1'; use_case '[[?term][it]]'; }
    use_case() { printf '** Primary actor\nBorrower\n\n** Scope\nLending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The borrower asks the library about %s.\n2. The library answers.\n' "$1"; }
    a_proposal Lending Loan 'Renew a loan' >proposals/loan.org; a_proposal Fining Fine 'Pay a fine' >$S/fine.org
    printf '#+TITLE: Define a loan\n#+SOURCE_RECORD: ?loan\n\n* ?loan Loan\n:PROPERTIES:\n:KIND: UL\n:USE: UL-1\n:END:\nA book lent to a borrower.\n' >proposals/refused.org

Every command below is run in `$L` unless it says otherwise. The checks are run in their order. `same` shows `same` where the binary answers as the recs-db of today.

One file, and no Erlang

1. Before anything else has run the binary, run `file -b $S/bin/recs-db; ls -A $S/home; db >$S/first.out 2>$S/first.err; echo "status $?"; wc -c <$S/first.out; head -1 $S/first.err`: the binary is one file, the home was empty, the status is 2, standard output is empty and the first line is `usage: recs-db [--service URL] [--json] COMMAND`; so it runs with no Erlang installed, by the name of its program alone, as `ADR-170 §Context: Write the records service in Elixir`, `ADR-208 §Decision: Build each binary with mix release, started by a program of our own` and `IO-193 §program: The files of a release of the recs files` give. Fails where it says that `erl` or a library is not found.
2. Run `cat $S/first.err; same`: `same, status 2, out 0` is shown, and the list in `$S/first.err` is the one `cmp $S/first.err $S/old.err` finds no difference in: the first run, which unpacks, writes nothing of its own to either stream, as `IO-182 §2: Exit statuses and streams of recs-db` and `UI-126 §7: The reply recs-db gives when it is called wrongly` give. Fails where the first run says that it unpacks.
3. Run `uname -m; getconf GNU_LIBC_VERSION; file -bL $S/bin/recs-db`: this machine is x86_64 with glibc 2.39 or later, the machines `linux-amd64` names, as `IO-193 §platform: The files of a release of the recs files` gives, and check 1 found that the binary runs on it. Where this machine is no such one, the checks show nothing.
4. Run `find $S/home -type f | /usr/bin/grep -vc "^$N/"; ls -A $N`: `0` is shown, then a folder: the first run unpacked the binary into a folder under `~/.local/share/the-recs-files/`, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Fails where it unpacked into another place, such as `~/.cache` or `/tmp`.
5. Run `find $N -printf '%p %i %C@\n' | sort >$S/before; db >/dev/null 2>&1; find $N -printf '%p %i %C@\n' | sort | diff $S/before - && echo "as it was"`: `as it was` is shown, as it is the first run that unpacks, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Fails where each run unpacks again.
6. Run `asking; readlink /proc/$p/exe; $S/in ss -Hltn; left`: the program of the process that was started is the VM, under `$N`, so the program of our own became it, and not one that runs the VM as a second process, as `ADR-208 §Decision: Build each binary with mix release, started by a program of our own` gives; the one listener is the stand-in at 4900, and no program of `left` is `epmd`, as the VM has no node name, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Go on with 7.
7. Run `kill -TERM $p; ended; sleep 1; left; $S/in ss -Hltn; stand_in_ends`: `ended` is shown, and `left` shows nothing: the signal reached the VM, and nothing it started runs on, `epmd` included, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. The status shown passes and fails nothing. Fails where `runs on` is shown, or the process ended and a VM is left.
8. Run `asking; kill -USR1 $p; ended; stand_in_ends; find $L -name 'erl_crash.dump*'`: `ended` is shown, and no file: a VM given SIGUSR1 ends as one that crashed does, and it writes no crash dump into the folder it is run in, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Fails where `erl_crash.dump` is in `$L`.

The first run, stopped or run beside another

9. Run the block: each line ends in `status 2, whole`: whatever moment a first run was ended at, the next run answers as it should, as the folder is written whole and then renamed, and no run finds half of one, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Fails where a run ends with a file not found, or waits for one that was ended.

        for d in .01 .03 .06 .1 .15 .2 .3 .4 .6 .8 1.2; do export H=$S/home-$d; mkdir $H; $S/bare $S/bin/recs-db </dev/null >/dev/null 2>&1 & p=$!
          sleep $d; kill -KILL $p 2>/dev/null; wait $p 2>/dev/null
          db >$S/out 2>$S/err; echo "ended after $d: status $?, $(cmp -s $S/err $S/old.err && echo whole || head -2 $S/err)"; rm -rf $H; done; unset H

   `$S/old.err` is the list check 2 left there.
10. Run the block: eight times `status 2, whole`: first runs beside one another each answer, as no run finds half of a folder, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Fails where one of them fails because another had made the folder first.

        export H=$S/home-many; mkdir $H; q=(); for i in 1 2 3 4 5 6 7 8; do (db >$S/many.$i.out 2>$S/many.$i; echo "status $?, $(cmp -s $S/many.$i $S/old.err && echo whole || head -2 $S/many.$i)") & q+=($!); done; wait "${q[@]}"; rm -rf $H; unset H

11. Run `$S/bare timeout 60 $S/bin2/recs-db </dev/null 2>&1 | tail -1; db 2>&1 | tail -1; $S/bare timeout 60 $S/bin2/recs-db </dev/null 2>&1 | tail -1`: the lines begin `A service is at`, `The service is at`, `A service is at`: a second binary's first run unpacks that binary, though the first's folder is there, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives that the first run of a binary unpacks it. Fails where the second binary answers as the first, whose folder it found.

What it is given, and where it is run

12. Run the block: under each locale the two lines are `cannot read proposals/prêt.org: no such file or directory` with status 2, then, once the file is there, a line that begins `proposals/prêt.org:7: ` with status 1, and nothing else: file names are read as UTF-8 whatever the locale, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives, and the path is as given, as `UI-126 §6: The reply recs-db gives when it is called wrongly`, `UI-125: The reply recs-db gives when it refuses a file` and `IO-182 §1, §2: Exit statuses and streams of recs-db` give. Fails where the file is not found, or its name is shown as `prÃªt.org` or `pr?t.org`.

        for l in LC_ALL=C LC_ALL=POSIX LANG= LC_ALL=C.UTF-8; do echo "$l"; rm -f proposals/prêt.org
          $S/bare env $l timeout 60 $S/bin/recs-db check form proposals/prêt.org </dev/null; echo "status $?"; cp proposals/refused.org proposals/prêt.org
          $S/bare env $l timeout 60 $S/bin/recs-db check form proposals/prêt.org </dev/null; echo "status $?"; done; rm proposals/prêt.org

13. Run `export H="$S/home of Zoë"; mkdir "$H"; for l in C C.UTF-8; do $S/bare env LC_ALL=$l timeout 60 $S/bin/recs-db </dev/null 2>&1 | cmp - $S/first.err && echo "as in 1"; done; ls -A "$H/.local/share/the-recs-files"; rm -rf "$H"; unset H`: `as in 1` is shown twice, then the folder: a home whose path holds a letter outside ASCII is found whatever the locale, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives.
14. Run the block: every line begins `same, status 2`: each argument reaches recs-db as it was given, and none is taken by the VM or by the program of our own, as `UI-126 §1, §2, §3, §4, §5: The reply recs-db gives when it is called wrongly` and `IO-182 §2: Exit statuses and streams of recs-db` give. Then run `db --shw 2>&1 | head -1; db shw 2>&1 | head -1; db retire 2>&1 | head -1; same --service http://127.0.0.1:1 search ''; db search ... 2>&1 | head -1; db projection EX 2>&1`: `--shw is no option recs-db reads.`, `shw is no command recs-db reads.`, `retire was given the wrong arguments.`, a line that begins `same, status 2`, `search needs a word.` and `EX is a prefix that is no category's.` are shown. Fails where one starts a shell of Elixir, or shows the version of Erlang.

        while IFS='|' read -ra a; do same --service http://127.0.0.1:1 "${a[@]}"; done <<'EOF'
        shw
        show
        retire
        retire|UL-1|--reason|Two words, "quoted" and $HOME
        search
        search|...
        projection|EX
        proposals|now
        start
        eval|IO.puts(1)
        version
        --version
        --help
        -h
        -eval|halt().
        -noshell
        -s|init|stop
        -extra
        +V
        --no-halt
        propose|proposals/no such file.org
        propose|proposals
        EOF

15. Run `for a in 'two words' '* loan' '$HOME' '"a" b' "it's" 'back\slash' $'two\nlines' 'prêt'; do stand_in 4900 200 0 '[]'; old --service $P search "$a" >/dev/null 2>&1; db --service $P search "$a" >/dev/null 2>&1; stand_in_ends; [ "$(wc -l <$S/asked)" = 2 ] && [ "$(uniq $S/asked | wc -l)" = 1 ] && echo same || cat $S/asked; done`: `same` is shown eight times: the binary asks the service for the words it was given, as the recs-db of today does. Fails where an argument is split at a space, or a `*` is replaced by names of files.
16. Run `stand_in 4790 503 0 '{"error":"timeout"}'; run proposals; cat $S/asked; stand_in_ends; run proposals`: the first run asks the service, so that `$S/asked` holds one line, and the second says `cannot reach the service at http://127.0.0.1:4790: connection refused`, as the repository names no other place, as `BR-259 §2: A committed file names another place for a system's service` gives.
17. Run `printf 'http://127.0.0.1:4800\n' >docs/records-service.place; stand_in 4800 503 0 '{"error":"timeout"}'; (cd src; run proposals); cat $S/asked; (cd $S/tmp; run proposals); run --service $P proposals; wc -l <$S/asked; stand_in_ends`: run in a folder of the repository, the binary asks at 4800, the place the file holds; run outside it, it says that it cannot reach `http://127.0.0.1:4790`; given `--service`, that it cannot reach `http://127.0.0.1:4900`; and the stand-in at 4800 was asked once: the binary runs in the folder it is called in, as `BR-259 §1, §4: A committed file names another place for a system's service` and `BR-266 §1: --service names the service's place for one call of recs-db` give. Fails where the program of our own goes to another folder before recs-db reads the place.

The service not reached, or failing

18. Run `rm docs/records-service.place; run --service http://127.0.0.1:1 proposals; run --json --service http://127.0.0.1:1 proposals; same --service http://127.0.0.1:1 proposals`: twice status 3, nothing on standard output, and on standard error the one line `cannot reach the service at http://127.0.0.1:1: connection refused`; then `same, status 3`; as `UI-146 §1: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db` give.
19. Run `stand_in 4900 503 0 '{"error":"timeout"}'; run --service $P proposals; same --service $P proposals; same --service $P --json show UL-1; same --service $P propose proposals/loan.org; stand_in_ends`: status 3, nothing on standard output, and on standard error the one line `the service answered 503: {"error":"timeout"}`; then `same, status 3` three times; as `UI-146: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db` give.
20. Run the block: each reply is on standard error, with status 3 and nothing on standard output, and after each `same, status 3` is shown. In the order of the block, each opens `cannot reach the service: ` and goes on `[path] does not name a place: 127.0.0.1:4800`, `[path] does not name a place: it holds more than one line`, `[path] does not name a place: it is empty`, `[path]: permission denied`, where the path is that of docs/records-service.place, then `--service does not name a place: 127.0.0.1:4900` and `--service does not name a place: it is empty`; as `UI-146 §2, §3, §4, §5, §6: The reply recs-db gives when the service cannot be reached or fails`, `IO-187 §host, §port: The file that names the service's place` and `BR-266 §3: --service names the service's place for one call of recs-db` give.

        f=docs/records-service.place
        for t in '127.0.0.1:4800\n' 'http://127.0.0.1:4800\nhttp://127.0.0.1:4900\n' '\n'; do printf "$t" >$f; run proposals; same proposals; done
        printf 'http://127.0.0.1:4800\n' >$f; chmod 000 $f; run proposals; same proposals; rm -f $f
        for s in 127.0.0.1:4900 ''; do run --service "$s" proposals; same --service "$s" proposals; done

Answered as by the recs-db of today

21. Run `start`, then the block: every line begins `same`; the status is 1 for `show UL-9999` and 0 for each other line but `check citations`, where it is 1 if it finds something and 0 if not; and err is 0 on every line: the answers are those of the recs-db of today, on standard output, as `IO-182 §0, §1: Exit statuses and streams of recs-db` and `IO-179: recs-db's answer under --json` give.

        while IFS='|' read -ra a; do same --service $P "${a[@]}"; same --service $P --json "${a[@]}"; done <<'EOF'
        show|ADR-208
        show|UC-249
        show|UL-9999
        search|binary|release
        search|binary|--all|--limit|3
        search|zyzzyva
        uses|UL-141
        cites|ADR-208
        cited-by|ADR-170
        cited-by|ADR-170|--all
        lineage|UI-146
        projection|ADR
        projection|UL|--as-of|2026-12-17T14:29:21.472054186Z
        projection|PERF
        projection|UC|--proposed
        context|UC-249
        since|2026-12-26T00:20:38.305825597Z
        proposals
        proposal|TRF-236
        check|citations
        read|MATCH (n) RETURN count(n) AS nodes
        EOF

22. Run `db --service $P show ADR-208 | head -1; db --service $P --json projection UL | { sleep 2; cat; } | cmp - <(old --service $P --json projection UL) && echo whole; db --service $P read 'MATCH (n) RETURN n' >$S/large 2>&1; echo "status $?"; old --service $P read 'MATCH (n) RETURN n' | cmp - $S/large && wc -c <$S/large`: `ADR-208: Build each binary with mix release, started by a program of our own` is shown, then `whole`, `status 0` and the size of a large answer, and no difference: an answer is written whole, to a pipe read late and to a file alike, as `IO-182 §0: Exit statuses and streams of recs-db` gives.
23. Run `db --service $P proposal TRF-236 --file proposals/review.org; old --service $P proposal TRF-236 --file proposals/review-old.org; cmp proposals/review.org proposals/review-old.org && head -2 proposals/review.org`: no difference is shown, and the file, at the path asked for in the folder the binary was called in, opens `#+TITLE: TRF-236: recs-db and the service ship as binaries` and has `#+STATUS: Accepted` for its second line, as `BR-218 §1: recs-db writes a review file whole, at the path asked for` and `IO-183 §proposal-identifier, §proposal-title, §status: A review file` give.
24. Run `cp proposals/loan.org $S/loan.org; same --service $P propose proposals/refused.org; same --service $P propose proposals/loan.org --dry-run; same --service $P check form proposals/loan.org; cat $S/out; cmp $S/loan.org proposals/loan.org && echo "as it was"`: `same, status 1` once and `same, status 0` twice, then `The change would be applied; nothing was written.` and `as it was`, as `UI-125: The reply recs-db gives when it refuses a file`, `UI-124: The reply recs-db gives to a dry run nothing refuses` and `BR-221 §2: recs-db writes the identifiers the service drew into the file` give.
25. Run `run --service $P propose proposals/loan.org; diff $S/loan.org proposals/loan.org; run --service $P propose proposals/loan.org`: status 0 and, on standard output, `TRF-[number]: Define a Loan proposed at [version]`; the file has gained the line `#+PROPOSAL: TRF-[number]` under that of the source record and an `:IDENTIFIER:` line in the edges of each of its three records, and nothing else; sent again, it is refused with status 1, on standard output, at `proposals/loan.org:3`; as `UI-123: The reply recs-db gives when a proposal is made`, `BR-221 §1: recs-db writes the identifiers the service drew into the file`, `BR-230 §1: recs-db does not send a file twice` and `IO-182 §0, §1: Exit statuses and streams of recs-db` give.
26. Run the block: the revision ends 0 and says `[identifier and title of the proposal] revised at [version]`, an `:IDENTIFIER:` line is in the edges of `?due-date`, the agreement ends 0, and the recs-db of today and the binary both show the term as `Accepted` and the proposal; as `UI-92: The reply recs-db gives when a proposal is revised`, `BR-221 §4: recs-db writes the identifiers the service drew into the file`, `UI-119: The reply that shows a record` and `IO-182 §0: Exit statuses and streams of recs-db` give.
        t=$(sed -n 's/^#+PROPOSAL: //p' proposals/loan.org); id() { sed -n "s/^:IDENTIFIER: \($1-.*\)/\1/p" proposals/loan.org; }
        { printf '#+REVISES: %s\n\n' $t; head_of '?due-date Due date' 'KIND: UL' "BELONGS_TO: $(id BC)"; printf 'The day a book on loan is due back.\n\n'
          head_of "$(id UC) Renew a loan" 'KIND: UC' "USES: $(id UL) from 1; ?due-date from 1"; use_case "[[$(id UL)][it]] and its [[?due-date][due date]]"; } >proposals/loan-2.org
        run --service $P revise proposals/loan-2.org; cat proposals/loan-2.org; run --service $P accept $t
        same --service $P show $(id UL); head -2 $S/out; same --service $P proposal $t

27. Run `cp $S/fine.org proposals/kept.org; chmod 444 proposals/kept.org; run --service $P propose proposals/kept.org; cmp $S/fine.org proposals/kept.org && echo "as it was"`: status 0, nothing on standard error, `TRF-[number]: Define a Fine proposed at [version]`, then `TRF-[number]: Define a Fine was proposed, and proposals/kept.org was left as it was`, and `as it was`, as `UI-123 §1: The reply recs-db gives when a proposal is made` and `IO-182 §0: Exit statuses and streams of recs-db` give. Then run `t=$(sed -n '1s/:.*//p' $S/out); run --service $P abandon $t; same --service $P proposal $t; stop`: the abandonment ends 0, and both show the proposal the same.

The knowledge base

28. Run the block: `there` is shown five times: the headings of the knowledge base that `ADR-208 §Context, §Consequences: Build each binary with mix release, started by a program of our own` and `ADR-209 §Consequences: Carry Relate inside the service's binary` quote are each the title of an entry of `$W/docs/knowledge-base`.

        while IFS= read -r h; do e=$(/usr/bin/grep -rlxF "#+TITLE: $h" $W/docs/knowledge-base) && echo "there: $e" || echo "MISSING: $h"; done <<'EOF'
        Burrito 1.6.0 runs the Erlang VM as a second process and passes no signal on to it, where 1.5.0 becomes the VM
        The start command of a mix release loses a SIGTERM for longer than an expression that starts the application
        A SIGTERM that reaches an Erlang VM as it boots is dropped with no trace until kernel has added its handler, and a second one ends the VM
        A mix release names its node unless told not to, and the epmd it starts outlives it
        relate 1.2.0 for x86-64 Linux needs glibc 2.39, and does not start on an older one
        EOF

29. Read each entry 28 found: it says what its heading says, where that comes from, and carries in source blocks the code that shows it, with the output that code gave, as `ADR-184 §Decision, §Consequences: Write the knowledge base in org` gives. Fails where an entry has a heading and no source, or an output with no code.

At the end, whatever was found: where the service or a stand-in still runs, `stop` or `stand_in_ends`; then `cd /; kill $(cat $S/ns.pid); chmod -R u+w $S; rm -rf $S`.
