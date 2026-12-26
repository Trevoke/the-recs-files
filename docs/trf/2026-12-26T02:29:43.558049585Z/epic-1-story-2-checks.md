What every check keeps to, for whoever runs them:

- Everything runs in a network of its own, which the set-up makes with `unshare`, with loopback brought up and privileges dropped with `setpriv`, and where `curl -s -m 2 http://127.0.0.1:4790/` first gives exit 7. Where the set-up says `STOP`, run nothing more. The service at `http://127.0.0.1:4790` of this machine is never asked, stopped or signalled, and its records store never opened; port 4791, port 17688 and `~/.local/share/recs/` are never touched.
- Every run of `V` has a home of its own under `$S`, never the real `~/.local/share/the-recs-files`, and `RECS_PLACE` is set on every start but those of the checks about the place. Every call of recs-db has `--service`. The records stores are made for the checks, as `BR-247 §1: Reification checks run on a records store of their own` gives.
- Every wait is bounded, nothing asks the service while a start is under way, and a signal goes only to the exact process ids the checks started. None is a load test.
- Everything written is under `$S`, one `mktemp -d` folder, deleted at the end. Each home a binary is unpacked in holds many files, so a home is deleted as soon as its check is done; where `/tmp` has few inodes left, set `TMPDIR` to another folder first.

Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `V` is the file `recs-service-linux-amd64` that `sh packaging/build-binary.sh FOLDER`, run from the root of a checkout of the revision checked, puts in FOLDER, and `B` the binary of recs-db of that revision, as the checks of user story 1 use it; each is given by its absolute path. `R` is the repository. The binary runs where the folder that holds this machine's Erlang, and each folder that holds a Relate or another records store, is seen empty.

    R=/home/stag/src/workbench/recs-files-relatedb; V=<path>; B=<path>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); L=$S/lending-library; P=http://127.0.0.1:4900; export H=$S/home
    mkdir $H $S/db-home $S/tmp $S/bin; cp $V $S/bin/recs-service; cp $B $S/bin/recs-db; chmod +x $S/bin/*
    unshare --user --net --mount --map-current-user --keep-caps sh -c 'ip link set lo up; for d in "$@"; do [ ! -d "$d" ] || mount -t tmpfs none "$d" || exit 1; done; exec sleep infinity' sh ${ASDF_DATA_DIR:-$HOME/.asdf} $R/.relate ~/.local/share/the-recs-files ~/.local/share/recs >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    # bare: runs a command with no Erlang and no Relate, in the home $H, in the network of the checks, and with no right a user lacks; it becomes that command, so its process id is the command's
    cat >$S/bare <<EOF
    #!/bin/bash
    exec nsenter -t $(cat $S/ns.pid) -U -n -m --wdns="\$PWD" --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME="\$H" LANG=C.UTF-8 TMPDIR=$S/tmp PATH=/usr/bin:/bin "\$@"
    EOF
    chmod +x $S/bare
    $S/bare curl -s -m 2 http://127.0.0.1:4790/; [ $? = 7 ] && [ "$($S/bare readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && echo "a network of its own" || echo "STOP: run nothing more"
    $S/bare sh -c 'command -v erl beam.smp epmd escript elixir relate; for d in "$@"; do ls -A "$d" 2>/dev/null; done' sh ${ASDF_DATA_DIR:-$HOME/.asdf} $R/.relate ~/.local/share/the-recs-files ~/.local/share/recs; echo "nothing above: no Erlang and no Relate is found"
    # look.py: lists each process of the checks whose program lies under $S, or that holds a file of a records store under $S open; given a process id, only those it started that hold a records store
    cat >$S/look.py <<'PY'
    import os, sys
    S = os.path.dirname(os.path.abspath(__file__))
    def link(path):
        try: return os.readlink(path)
        except OSError: return ''
    def holds(p):
        try: return any(link(f'/proc/{p}/fd/{f}').startswith(S + '/') and '/stores/' in link(f'/proc/{p}/fd/{f}') for f in os.listdir(f'/proc/{p}/fd'))
        except OSError: return False
    def parent(p):
        try: return int(open(f'/proc/{p}/stat').read().rsplit(')', 1)[1].split()[1])
        except (OSError, IndexError): return 0
    def under(p, top):
        while p > 1:
            p = parent(p)
            if p == top: return True
        return False
    def processes():
        for p in sorted(int(d) for d in os.listdir('/proc') if d.isdigit()):
            program = link(f'/proc/{p}/exe')
            held = holds(p)
            if program.startswith(S + '/') or held: yield p, program, held
    if __name__ == '__main__':
        for p, program, held in processes():
            if len(sys.argv) == 1: print(p, program, 'holds a records store' if held else '')
            elif held and under(p, int(sys.argv[1])): print(p)
    PY
    # give.py FOLDER HOW WHEN SIGNAL [NAME=VALUE...]: starts the service in FOLDER, gives it SIGNAL, and says what came of it.
    # HOW: plain, or terminal, where it runs in a terminal of its own. WHEN: seconds after the binary began, or opened: a process holds a records store open, and nothing answers yet.
    # SIGNAL: TERM, INT, HUP, KILL, or Ctrl-C, typed in that terminal
    cat >$S/give.py <<'PY'
    import fcntl, os, pty, signal, subprocess, sys, termios, time
    from look import S, link, processes
    folder, how, when, name, *given = sys.argv[1:]
    port = 4900
    out, err = open(S + '/out', 'wb'), open(S + '/err', 'wb')
    options = {'stdin': subprocess.DEVNULL}
    if how == 'terminal':
        ours, theirs = pty.openpty()
        options = {'stdin': theirs, 'start_new_session': True, 'preexec_fn': lambda: fcntl.ioctl(0, termios.TIOCSCTTY, 0)}
    s = subprocess.Popen([S + '/bare', 'env', f'RECS_PLACE=http://127.0.0.1:{port}', *given, S + '/bin/recs-service'], cwd=folder, stdout=out, stderr=err, **options)
    def begun():
        try: a = open(f'/proc/{s.pid}/cmdline').read().split('\0')
        except OSError: return False
        return bool(a[0]) and S + '/bare' not in a[:2] and os.path.basename(a[0]) not in ('nsenter', 'setpriv', 'env')
    def answers():
        try: lines = open(f'/proc/{s.pid}/net/tcp').read().splitlines()[1:]
        except OSError: return False
        return any(l.split()[1].endswith(f':{port:04X}') and l.split()[3] == '0A' for l in lines)
    def wait(what, seconds):
        end = time.monotonic() + seconds
        while time.monotonic() < end:
            if what(): return True
            if s.poll() is not None: return what()
            time.sleep(.002)
        return False
    def give(name):
        if name == 'Ctrl-C': os.write(ours, b'\x03')
        else: s.send_signal(getattr(signal, 'SIG' + name))
    def ended(): return s.poll() is not None
    wait(begun, 10)
    if when == 'opened': reached = wait(lambda: any(held for _, _, held in processes()), 60)
    else: time.sleep(float(when)); reached = True
    if ended() or not reached: said = 'NOT SHOWN: it ended, or a minute went by, before the signal'
    elif answers(): said = 'NOT SHOWN: it answered before the signal'
    else:
        program = os.path.basename(link(f'/proc/{s.pid}/exe')); give(name); at = time.monotonic()
        wait(lambda: ended() or answers(), 60)
        said = f'given {name} as {program}: '
        if ended(): said += f'ended after {time.monotonic() - at:.1f} s'
        elif answers(): said += 'LOST, the service answers'
        else: said += 'RUNS ON, answering nowhere'
    if not ended():
        s.terminate()
        if wait(ended, 30): said += '; a further TERM ended it'
        else: s.kill(); s.wait(); said += '; a further TERM did not end it, KILL did'
    print(f'{when}: {said}; status {s.returncode}; out {os.path.getsize(S + "/out")} bytes; err: {open(S + "/err").read().strip()}')
    PY
    # take.py PORT: another program, which takes the port as soon as it is free, two minutes at most
    cat >$S/take.py <<'PY'
    import os, socket, sys, time
    S = os.path.dirname(os.path.abspath(__file__)); end = time.monotonic() + 120
    while time.monotonic() < end:
        s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        try: s.bind(('127.0.0.1', int(sys.argv[1]))); s.listen()
        except OSError: s.close(); time.sleep(.0005); continue
        open(S + '/taken', 'w').close(); time.sleep(600)
    PY
    look() { /usr/bin/python3 $S/look.py "$@"; }
    signalled() { /usr/bin/python3 $S/give.py "$@"; }
    # listens PORT: the listener at a port of the network of the checks, if any
    listens() { $S/bare ss -Hltn "sport = :$1"; }
    # begin FOLDER [NAME=VALUE...]: starts the service in FOLDER; its process is $p
    begin() { local d=$1; shift; pushd "$d" >/dev/null || return 1; $S/bare env RECS_PLACE=$P "$@" $S/bin/recs-service </dev/null >$S/out 2>$S/err & p=$!; popd >/dev/null; }
    # answers [PORT]: waits, a minute at most, until something listens at the port, then asks once
    answers() { local i port=${1:-4900}; for i in $(seq 240); do kill -0 $p 2>/dev/null || { wait $p; echo "did not start, status $?"; cat $S/err; return 1; }
        [ -n "$(listens $port)" ] && { echo "at $port: $($S/bare curl -s -m 20 -o /dev/null -w '%{http_code}' http://127.0.0.1:$port/projections/ADR)"; return 0; }; sleep .25; done; echo "answers nowhere after a minute"; return 1; }
    start() { [ -z "$(listens 4900)" ] || { echo "SOMETHING LISTENS AT 4900 ALREADY: run look, end it, and run the check again"; return 1; }; begin "$@" && answers; }
    # ended [SECONDS]: waits, 30 seconds unless told, until the process $p has ended
    ended() { local i; for i in $(seq $((${1:-30} * 4))); do kill -0 $p 2>/dev/null || { wait $p; echo "ended, status $?"; return 0; }; sleep .25; done; echo "RUNS ON"; return 1; }
    # gone: waits, 5 seconds at most, until no process of the checks is left
    gone() { local i; for i in $(seq 20); do [ -z "$(look)" ] && { echo "nothing is left"; return 0; }; sleep .25; done; echo "LEFT:"; look; return 1; }
    stop() { kill -TERM $p; ended && gone; }
    # refuses REPLY FOLDER [NAME=VALUE...]: starts the service, and compares its status and streams with a start that fails so; a * in REPLY stands for any words
    refuses() { local want=$1 n; shift; begin "$@"; for n in $(seq 240); do kill -0 $p 2>/dev/null || break; sleep .25; done
      kill -0 $p 2>/dev/null && { echo "RUNS ON after a minute: $want"; stop; return 1; }; wait $p; n=$?
      [ $n = 1 ] && [ ! -s $S/out ] && [ "$(wc -l <$S/err)" = "$(wc -l <<<"$want")" ] && [[ "$(cat $S/err)" == $want ]] && echo "as said: $(head -1 $S/err)" || { echo "DIFFERS, status $n, for: $want"; head -5 $S/out $S/err; return 1; }; }
    db() { (export H=$S/db-home; $S/bare timeout 60 $S/bin/recs-db --service ${Q:-$P} "$@" </dev/null); }
    head_of() { printf '* %s\n:PROPERTIES:\n' "$1"; shift; printf ':%s\n' "$@" END:; }
    # adds CONTEXT TERM USE-CASE: a record change that proposes a bounded context, a term of it and a use case, and one that accepts them
    adds() { { printf '#+TITLE: Define a %s\n#+SOURCE_RECORD: ?term\n\n' "$2"
      head_of "?context $1" 'KIND: BC'; printf 'What the library does with its books, and for whom.\n\n'
      head_of "?term $2" 'KIND: UL' 'BELONGS_TO: ?context'; printf 'What a borrower owes the library, until a day it names.\n\n'
      head_of "?case $3" 'KIND: UC' 'USES: ?term from 1'
      printf '** Primary actor\nBorrower\n\n** Scope\nLending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The borrower asks the library about [[?term][it]].\n2. The library answers.\n'; } >$S/$2.org
      db propose $S/$2.org; db accept $(sed -n 's/^#+PROPOSAL: //p' $S/$2.org); }
    # has TERM: shows the term's record name and status, or that no record is that term
    has() { local id=$(db search "$1" | sed -n "s/^\(UL-[0-9]*\): $1\( .*\)\{0,1\}$/\1/p" | head -1); [ -n "$id" ] && db show $id | head -2 || echo "holds no $1"; }
    # home NAME: goes over to a new, empty home; D is the folder the service keeps in it, F that of the lending library's records store
    home() { export H="$S/$1"; mkdir -p "$H"; D=$H/.local/share/the-recs-files; F=$D/stores/lending-library-7k3m9x2q; }
    # copies: makes the copy in the lending library's worktree, while the service runs
    copies() { rm -rf $L/records/store; mkdir -p $L/records; $S/bare "$D/bin/relate" clone "$F" $L/records/store >/dev/null; echo "copied, status $?"; }
    # sums FOLDER: one checksum for the names and the bytes of its files
    sums() { (cd "$1" && find . -type f -exec sha256sum {} + | sort -k 2 | sha256sum); }
    # library FOLDER NAME: a system's repository, whose file names the folder of its records store
    library() { mkdir -p "$1/docs" "$1/src"; git init -q "$1"; echo "$2" >"$1/docs/records-store.name"; echo a book >"$1/src/books"; (cd "$1"; git add .; git -c user.name=Ola -c user.email=ola@example.org commit -qm 'The library'); }
    library $L lending-library-7k3m9x2q; library $S/museum library-p04tz8wd; home home; cd $S

The checks are run in their order, in one shell. `start` shows `at 4900: 200` where the service answers.

One file, with Relate inside it, and no Erlang

1. Run `uname -m; getconf GNU_LIBC_VERSION; basename $V; file -bL $S/bin/recs-service`: this machine is x86_64 with glibc 2.39 or later, the file is named `recs-service-linux-amd64`, and it is one file; as `IO-193 §program, §platform: The files of a release of the recs files` gives. Where this machine is no such one, the checks show nothing.
2. Run `ls -A $H; refuses 'the service did not start: RECS_STORE is not an absolute path: library/store' $L RECS_STORE=library/store`: nothing is listed, then `as said` is shown. The first run, which unpacks, writes nothing of its own to either stream, as the binary's exit status and streams are the VM's own, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives, and the reply is as `UI-143 §2: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` give. Fails where the run says that it unpacks, or that `erl` or a library is not found.
3. Run `start $L; db proposals; db projection UL`: `at 4900: 200`, `No open proposals.` and no term are shown: with no Erlang and no Relate installed, and in a network that reaches nothing, the service starts on a new, empty records store, as `UC-249 §1, §2, §4, §3d, §3d1: Start the records service`, `ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary` and `BR-253 §1: A first start with no copy makes an empty records store` give. Fails where the start waits for the network, or says that Relate is not found. Leave the service running until check 8.
4. Run `ls -A $D $D/stores; ls -l $D/bin/relate; find $H -type f | /usr/bin/grep -vc "^$D/"; git -C $L status --porcelain`: the folder the binary was unpacked into, `bin` and `stores` are in `~/.local/share/the-recs-files/`, `lending-library-7k3m9x2q` is in `stores`, Relate is at `bin/relate`, `0` is shown, and the repository has gained no file; as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own`, `ADR-209 §Consequences: Carry Relate inside the service's binary` and `BR-250 §1: The records store is kept outside the repository by default` give. Fails where something is unpacked into another place of the home, such as `~/.cache`.
5. Run `readlink /proc/$p/exe; look; $S/bare ss -Hltnp`: the program of the process that was started is the VM, under `$D`, so the program of our own became it, and no second VM is listed; one process holds the records store, and its program is Relate, under `$D`; no program is `epmd`, and nothing listens at 4369, as the VM has no node name; and beside 4900 there is the port of Relate, on 127.0.0.1 alone; as `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own` and `ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store` give. Fails where the process that was started runs the VM as a second one.
6. Run `find $D -type f \( -iname '*licen*' -o -iname '*notice*' -o -iname '*copying*' \)`, and read those that are of Relate: its license and its notices are there, each whole, as `ADR-209 §Consequences: Carry Relate inside the service's binary` gives. Fails where only those of Erlang, Elixir or a library are there.
7. Run `adds Lending Loan 'Renew a loan'; has Loan; copies; ls $L/records/store; kill -0 $p && has Loan; rm -rf $L/records`: the proposal is made and accepted, `UL-[number]: Loan` is `Accepted`, the copy is made with status 0 by the Relate the service put at `~/.local/share/the-recs-files/bin/relate`, while the service runs, and the service still answers; as `ADR-209 §Consequences: Carry Relate inside the service's binary` and `ADR-203 §Decision, §Consequences: Copy the records store with relate clone while the service runs` give.
8. Run `stop; $S/bare ss -Hltn`: `ended`, then `nothing is left`, and no listener: the signal reached the VM, and nothing the service started runs on, Relate and `epmd` included, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` and `BR-256: However the service ends, nothing it started still holds its records store` give. The status shown passes and fails nothing.
9. Run `u() { find $D -path $D/stores -prune -o -path $D/bin -prune -o -mindepth 1 -printf '%p %i %C@\n' | sort; }; u >$S/before; start $L; u | diff $S/before - && echo "as it was"; has Loan; stop`: `at 4900: 200`, `as it was` and `Loan`, `Accepted`, are shown: it is the first run that unpacks, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives, and the service starts on the records store it wrote, as `UC-249 §3a: Start the records service` and `BR-249 §4: Starting the records service loses no record change` give.
10. Run `start $L; $S/bare timeout 60 $S/bin/recs-db --service $P proposals; ls -A $D; has Loan; stop; start $L; stop`: recs-db, run for the first time in the home of a running service, answers `No open proposals.`; the service runs on, and starts again: each binary is unpacked, and neither spoils what a running service reads, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives.

The service stopped, interrupted or killed once it has started

11. Run the block: for each signal, `ended`, `nothing is left`, `at 4900: 200`, and `Loan`, `Accepted`: however the service ends, nothing it started still holds the records store, and the next start opens it, as `BR-256 §1: However the service ends, nothing it started still holds its records store` gives. The next start comes at once after the end, as Ola's would. Fails where a start says `storage locked`, or that the place is taken. The statuses pass and fail nothing.

        for s in TERM INT HUP QUIT KILL; do echo "$s"; start $L; kill -$s $p; ended || { kill -KILL $p; ended; }; start $L; has Loan; stop; done

    Where a signal leaves the service running, `RUNS ON` is shown: that fails for TERM, with which the record keeper stops the service, as `ADR-208 §Context, §Consequences: Build each binary with mix release, started by a program of our own` gives.
12. Run `start $L; k=$p; kill -KILL $k; ended; for i in $(seq 20); do [ -z "$(look)" ] && break; sleep .25; done; look`: nothing is listed within 5 seconds: a service that is killed leaves no Relate behind, as `BR-256 §1, §3: However the service ends, nothing it started still holds its records store` gives.
13. Run `start $L; kill -USR1 $p; ended; gone; find $L $S/museum $S/bin -name 'erl_crash.dump*'`: `ended`, `nothing is left`, and no file: a VM given SIGUSR1 ends as one that crashed does, and writes no crash dump into the folder it is run in, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives.

The service stopped, interrupted or killed while it starts

14. Run `for i in 1 2 3; do signalled $L plain opened TERM; gone; start $L; has Loan; stop; done`: three times, `ended`, `status 1`, `out 0 bytes` and `err: the service did not start: it was stopped first`, then `nothing is left`, `at 4900: 200` and `Loan`, `Accepted`; as `UC-249 §1a, §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails` and `BR-256: However the service ends, nothing it started still holds its records store` give. Fails where `LOST` is shown: the records store is open, so the VM's boot is long over. Where a line says `NOT SHOWN`, run it again.
15. Run `for i in 1 2 3; do signalled $L terminal opened Ctrl-C; gone; start $L; has Loan; stop; done`: three times, the service ended, then `nothing is left`, `at 4900: 200` and `Loan`, `Accepted`, as `BR-256 §2: However the service ends, nothing it started still holds its records store` gives. Fails where the terminal is asked what to do and the service runs on. What standard error holds and the status pass and fail nothing.
16. Run `for i in 1 2 3; do signalled $L plain opened KILL; start $L; has Loan; stop; done`: three times, the service ended, and the start that comes at once after it answers, with `Loan`, `Accepted`, as `BR-256: However the service ends, nothing it started still holds its records store` gives.
17. Run `for d in .02 .05 .1 .2 .3 .5 .8 1.2; do signalled $L plain $d TERM; gone; done; start $L; has Loan; stop`: each line shows either `ended`, `status 1`, `out 0 bytes` and `err: the service did not start: it was stopped first`, as `UI-143 §4: The reply the service gives when a start fails` gives; or `LOST, the service answers; a further TERM ended it`, which `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` allows only in the first moments of the VM's own boot. After each, `nothing is left`; and the last start answers, with `Loan`, `Accepted`. Fails where a line shows an end with nothing on standard error, `RUNS ON`, or `LOST` at a moment after one at which a stop was heard. A line that says `NOT SHOWN: it answered before the signal` passes and fails nothing.

The first run, stopped, or run beside another

18. Run the block: each first line shows what check 17 allows, the program shown being the program of our own where it was still unpacking; then `nothing is left` and `at 4900: 200`; as `UC-249 §1a, §1a1: Start the records service` and `UI-143 §4: The reply the service gives when a start fails` give for a stop at any moment of the start, and as no run finds half of a folder, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives.

        for d in .02 .1 .3 .6 1 1.5; do home first; signalled $L plain $d TERM; gone; start $L; stop; rm -rf $H; done; home home

19. Run the block of 18 with `KILL` in place of `TERM`: whatever moment the first run was killed at, the next start answers `at 4900: 200`, as the folder is written whole and then renamed, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Fails where a start says that a file is not found, or waits for the run that was killed.
20. Run the block: `at 4900: 200` and `at 4901: 200`, `Loan` in the one, `holds no Loan` in the other, two folders in `stores`, and `nothing is left` at the end: two services first run beside one another in one home each start, as no run finds half of a folder, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives, each with a Relate of its own at a port of its own, as `ADR-206 §Decision: Run relate serve as the one writer of the records store` gives, on a records store of its own, as `BR-251 §2: A committed file names the records store's folder, once` gives. Fails where one fails because the other was putting Relate at `bin/relate`, or runs it.

        home both; begin $L; a=$p; begin $S/museum RECS_PLACE=http://127.0.0.1:4901; b=$p
        p=$a; answers; p=$b; answers 4901; adds Lending Loan 'Renew a loan'; has Loan; Q=http://127.0.0.1:4901 has Loan; ls $D/stores
        kill -TERM $a $b; p=$a; ended; p=$b; ended; gone; rm -rf $H; home home

The git worktree, the folder of the records store, and the place

21. Run `git -C $L worktree add -q $S/second; start $S/second; has Loan; stop; start $S/second/src; has Loan; stop; ls $D/stores`: `at 4900: 200` and `Loan`, `Accepted`, are shown twice, and the one folder: the service started in a second git worktree, or in a folder of it, writes the one records store the file names, as `UC-249 §1, §2: Start the records service` and `BR-251 §4: A committed file names the records store's folder, once` give.
22. Run the block: under each locale `at 4900: 200` is shown, then a reply that names the file by its path, `prêt` and `Zoë` written as they are here, and the records store is in the home and at the path given: file names are read as UTF-8 whatever the locale, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` gives. Fails where a folder is not found, or one named `prÃªt` or `pr?t` is made.

        library "$S/prêt" library-h5c1r6vn; home 'home of Zoë'
        for l in LC_ALL=C LC_ALL=POSIX LANG= LC_ALL=C.UTF-8; do echo "$l"; start "$S/prêt" $l; stop; start "$S/prêt" $l "RECS_STORE=$S/stores/prêté"; stop
          echo Prêt >"$S/prêt/docs/records-store.name"; refuses "the service did not start: $S/prêt/docs/records-store.name does not name a folder: Prêt" "$S/prêt" $l; git -C "$S/prêt" checkout -q docs; done
        ls "$D/stores" $S/stores; ls -d $S/*pr* $S/home*; rm -rf "$H" $S/stores; home home

23. Run `start $L RECS_STORE=$S/stores/other; has Loan; stop; ls -A $S/stores/other | wc -l; start $L RECS_STORE=; has Loan; stop`: the first start holds no Loan and writes its records store in the folder `RECS_STORE` names; the second, where it is empty, is on the records store the file names, with `Loan`, `Accepted`; as `BR-254 §1, §4: RECS_STORE names another folder for the records store` gives.
24. Run the block: `at 4790: 200`, `at 4800: 200` twice, the second started in a folder of the worktree, then `at 4900: 200`, with nothing listening at 4800: with `RECS_PLACE` empty the service answers at the usual place, or at the one the file holds, and with `RECS_PLACE` set, there; as `BR-258: Every system's service is at one usual place by default`, `BR-259 §1, §2: A committed file names another place for a system's service` and `BR-261 §1, §3: RECS_PLACE names the service's place for one start of it` give. The port 4790 asked is that of the network of the checks.

        begin $L RECS_PLACE=; answers 4790; stop; echo http://127.0.0.1:4800 >$L/docs/records-service.place
        begin $L RECS_PLACE=; answers 4800; stop; begin $L/src RECS_PLACE=; answers 4800; stop; start $L; listens 4800; stop; rm $L/docs/records-service.place

The start that fails

25. Run the block: `as said` is shown on every line: status 1, nothing on standard output, and on standard error the one line; in its order, as `UI-135: The reply the service gives when nothing names its records store's folder`, then `UI-143 §1, §3, §10, §5, §6, §11, §7: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` give, for `UC-249 §2a1, §2b1, §2d1, §2e1: Start the records service`; and `git status` shows nothing, as `BR-252 §1: The records service starts only where its records store's folder is named` gives that the service writes no such file.

        n=$L/docs/records-store.name; o=$L/docs/records-service.place; w='the service did not start:'
        rm $n; refuses "$w $n is not there, and no other folder is named for the records store" $L; ls $n
        echo 'Lending Library-7k3m9x2q' >$n; refuses "$w $n does not name a folder: Lending Library-7k3m9x2q" $L
        printf 'lending-library-7k3m9x2q\nlibrary-p04tz8wd\n' >$n; refuses "$w $n does not name a folder: it holds more than one line" $L
        printf '\n' >$n; refuses "$w $n does not name a folder: it is empty" $L; git -C $L checkout -q docs
        echo 127.0.0.1:4800 >$o; refuses "$w $o does not name a place: 127.0.0.1:4800" $L RECS_PLACE=
        printf 'http://127.0.0.1:4800\nhttp://127.0.0.1:4900\n' >$o; refuses "$w $o does not name a place: it holds more than one line" $L RECS_PLACE=
        printf '\n' >$o; refuses "$w $o does not name a place: it is empty" $L RECS_PLACE=; rm $o
        refuses "$w RECS_PLACE does not name a place: 127.0.0.1:4900" $L RECS_PLACE=127.0.0.1:4900; git -C $L status --porcelain; gone

26. Run the block: `as said` is shown on every line, and the first service answers to the end, with `Loan`, `Accepted`: where the place is taken, by the service of the system or by another program, the start fails as `UC-249 §2f1: Start the records service` and `UI-143 §8, §9: The reply the service gives when a start fails` give; and a second service on the same records store at another place fails too, and the first runs on, as `BR-256 §4: However the service ends, nothing it started still holds its records store` gives.

        w='the service did not start:'; start $L; a=$p
        refuses "$w $P is taken; to name another place, set RECS_PLACE to it" $L
        echo $P >$L/docs/records-service.place; refuses "$w $P is taken; to name another place, write it in docs/records-service.place" $L RECS_PLACE=; rm $L/docs/records-service.place
        refuses "$w *storage locked*" $L RECS_PLACE=http://127.0.0.1:4901
        rm -f $S/taken; $S/bare /usr/bin/python3 $S/take.py 4902 & t=$!; for i in $(seq 40); do [ -e $S/taken ] && break; sleep .25; done
        refuses "$w http://127.0.0.1:4902 is taken; to name another place, set RECS_PLACE to it" $S/museum RECS_PLACE=http://127.0.0.1:4902; kill $t
        p=$a; kill -0 $p && has Loan; stop

27. Run the block: `as said` is shown, then `at 4900: 200`: where another process holds the records store, the service says why it did not start, and it starts once that process has ended, as `UC-249 §4a, §4a1: Start the records service` and `UI-143: The reply the service gives when a start fails` give.

        $S/bare $D/bin/relate serve --database $F --bolt 4950 --auth none >$S/holder.log 2>&1 & k=$!; for i in $(seq 40); do [ -n "$(listens 4950)" ] && break; sleep .25; done
        refuses 'the service did not start: *storage locked*' $L; kill $k; wait $k; start $L; stop

28. Run `home shut; mkdir -p $H/.local/share; chmod 555 $H/.local/share; refuses 'the service did not start: *' $L; chmod 755 $H/.local/share; start $L; stop; rm -rf $H; home home`: `as said`, with why, then `at 4900: 200`: where the binary cannot be unpacked the service does not start, and no other record gives a reply for that cause, so it says so in one line, as `UI-143: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` give. Fails where the reply is that of `mkdir` or `tar` alone, or has more than one line.

The copy in the worktree

29. Run the block: `Loan`, `Accepted`, and `notes.txt` gone: the copy holds every record change the records store holds, and one it lacks, so it replaces the folder whole, as `UC-249 §3b, §3b1: Start the records service`, `BR-249 §1: Starting the records service loses no record change` and `BR-257 §1: The records store's folder is the service's own, and is replaced whole` give.

        home copy; start $L; stop; cp -a $F $S/empty; start $L; adds Lending Loan 'Renew a loan'; copies; stop; cp -a $F $S/loan
        rm -rf $F; cp -a $S/empty $F; echo note >$F/notes.txt; start $L; has Loan; ls $F/notes.txt; stop

30. Run the block: `Loan` and `Fine` are both `Accepted`: the records store holds a record change the copy lacks, and the service starts on it as it is, as `BR-249 §2: Starting the records service loses no record change` gives.

        rm -rf $F; cp -a $S/loan $F; start $L; adds Fining Fine 'Pay a fine'; stop; start $L; has Loan; has Fine; stop

31. Run the block: `as said`, the two lines, and `as they were`: each holds a record change the other lacks, as `UC-249 §3c, §3c1: Start the records service`, `BR-249 §3: Starting the records service loses no record change` and `UI-133: The reply the service gives when it refuses to start` give.

        rm -rf $F; cp -a $S/empty $F; mv $L/records $S/records; start $L; adds Fining Fine 'Pay a fine'; stop; mv $S/records $L/records; sums $F >$S/before; sums $L/records/store >>$S/before
        w="the service did not start: the records store it writes, at $F, and the copy, at $L/records/store, each hold a record change the other lacks; neither was changed"
        refuses "$w"$'\n''to start on one, move the other to another folder and start the service again, then propose again what only the one you moved held' $L
        { sums $F; sums $L/records/store; } | diff $S/before - && echo "as they were"; gone

32. Run the block: `at 4900: 200` and `Loan`, `Accepted`: on a machine where the service has never run, in a clone of the repository that brings the copy as git keeps it, the copy becomes the records store the service writes, as `BR-249 §5: Starting the records service loses no record change` and `BR-253 §2: A first start with no copy makes an empty records store` give. Fails where the service starts empty, or says that the copy cannot be read.

        git -C $L add -f records/store; git -C $L -c user.name=Ola -c user.email=ola@example.org commit -qm 'The copy'; git clone -q $L $S/clone
        home mara; start $S/clone; has Loan; stop; rm -rf $H; home copy

33. Run the block: `as said`, with why, and `as they were`: the copy cannot be read, so the service does not start, and leaves both as they were, as `UC-249 §3e, §3e1: Start the records service` and `UI-143: The reply the service gives when a start fails` give.

        rm -rf $F; cp -a $S/loan $F; find $S/clone/records/store -type f -exec sh -c 'for f; do echo "no records store" >"$f"; done' sh {} +
        sums $F >$S/before; sums $S/clone/records/store >>$S/before; refuses 'the service did not start: *' $S/clone; { sums $F; sums $S/clone/records/store; } | diff $S/before - && echo "as they were"; gone; rm -rf $H $S/clone $S/empty $S/loan; git -C $L reset -q --hard HEAD~1; home home

The running service whose Relate ends

34. Run `start $L; k=$(look $p); echo "$k"; kill -KILL $k; for i in $(seq 120); do n=$(look $p); [ -n "$n" ] && [ "$n" != "$k" ] && [ -n "$(listens 4900)" ] && break; sleep .25; done; echo "$n"; answers; has Loan; stop`: one process id, then another, `at 4900: 200` and `Loan`, `Accepted`: the service starts Relate again, answers at its place, and does not end, as `BR-263 §3: A running service that cannot come back ends, and says why` gives.
35. Run the block: `the place was taken`, `ended, status 1`, nothing on standard output about why, `the service ended: http://127.0.0.1:4900 is taken` on standard error, and `nothing is left`; as `BR-263 §1, §4: A running service that cannot come back ends, and says why`, `UI-145 §1: The reply a running service gives when it cannot come back` and `IO-189 §1: Exit status and stream of a running service that cannot come back` give. Fails where the service runs on, answering nowhere. Where `the place was not taken` is shown, the service never gave up its place, the situation did not come about, and the check shows nothing: say so.

        start $L; rm -f $S/taken; $S/bare /usr/bin/python3 $S/take.py 4900 & t=$!; sleep 1
        for n in 1 2 3 4 5; do k=$(look $p); [ -n "$k" ] && kill -KILL $k; for i in $(seq 12); do [ -e $S/taken ] && break 2; sleep .25; done; done
        [ -e $S/taken ] && echo "the place was taken" || echo "the place was not taken"
        [ -e $S/taken ] && ended 120 || stop; echo "out:"; cat $S/out; echo "err:"; cat $S/err; kill $t; gone; start $L; has Loan; stop

36. Run the block: `the records store was held`, `ended, status 1`, nothing on standard output about why, and on standard error a line that opens `the service ended: ` and says `storage locked`; as `BR-263 §2: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back` and `IO-189 §1: Exit status and stream of a running service that cannot come back` give. Then the service starts again, with `Loan`, `Accepted`. Where `the records store was not held` is shown, run it again; where it never is, the check shows nothing: say so.

        start $L; for j in 1 2 3; do $S/bare bash -c 'for i in $(seq 2000); do "$0" serve --database "$1" --bolt "$2" --auth none && exit; sleep .01; done' $D/bin/relate $F 495$j >/dev/null 2>&1 & h[j]=$!; done; sleep 1
        held() { [ -n "$(listens 4951)$(listens 4952)$(listens 4953)" ]; }
        for n in 1 2 3 4 5; do k=$(look $p); [ -n "$k" ] && kill -KILL $k; for i in $(seq 12); do held && break 2; sleep .25; done; done
        held && echo "the records store was held" || echo "the records store was not held"
        held && ended 120 || { kill -TERM $p; ended; }; echo "out:"; cat $S/out; echo "err:"; cat $S/err
        kill ${h[@]}; wait ${h[@]}; sleep 1; for c in $(look | cut -d' ' -f1); do kill $c; done; gone; start $L; has Loan; stop

At the end, whatever was found: where the service still runs, `stop`; where `look` lists a process, end it by its process id, and only it; then `cd /; kill $(cat $S/ns.pid); chmod -R u+w $S; rm -rf $S`.
