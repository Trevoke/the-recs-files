Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `$R` is this system's repository and `REV` the revision checked: the one the user story ends at, or the merged revision once the change is merged. `check N` gives the commands of check N a scratch folder `$C` with a `HOME` of its own, records stores under `$C`, as `BR-247 §1: Reification checks run on a records store of their own` gives, and a network namespace of its own, whose ports are its own too: no service of a check can reach or take the place of the system's own service. Before anything of a check runs, `check` shows that the namespace is not the machine's and that nothing answers at `http://127.0.0.1:4790` in it; where either is not so, it runs nothing of the check.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir $S/older $S/newer
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    # two copies of the records store: newer holds every record change older holds, and the one that accepted UC-241 besides
    git -C $R archive b9a154b records/store | tar -x -C $S/older; git -C $R archive 341e910 records/store | tar -x -C $S/newer
    cat >$S/env.sh <<EOF
    export R=$R S=$S W=$W HOME=\$C/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1
    export RELATE=$R/.relate/bin/relate; OUTSIDE=$(readlink /proc/self/ns/net)
    EOF
    # the stand-in for relate. It numbers each call the service makes of it, and goes on as relate itself, under the same pid. The
    # call that $C/calls/hold names is held: "before", before relate runs, until $C/calls/go is there; "open", from the moment
    # relate has a file of the records store open, by SIGSTOP, until SIGCONT. $C/calls/there then says that it is held, and its pid
    cat >$S/relate <<'EOF'
    #!/usr/bin/python3 -I
    import os, signal, sys, time
    C = os.path.dirname(os.path.abspath(sys.argv[0])); D = C + "/calls"; me = os.getpid(); n = 1
    while True:
        try: os.close(os.open(f"{D}/pid.{n}", os.O_CREAT | os.O_EXCL | os.O_WRONLY)); break
        except FileExistsError: n += 1
    with open(f"{D}/pid.{n}", "w") as f: f.write(f"{me}\n")
    with open(f"{D}/args.{n}", "w") as f: f.write(" ".join(sys.argv[1:]) + "\n")
    def say(name):
        with open(f"{D}/.{name}", "w") as f: f.write(f"{me}\n")
        os.rename(f"{D}/.{name}", f"{D}/{name}")
    def opened():
        for fd in os.listdir(f"/proc/{me}/fd"):
            try: t = os.readlink(f"/proc/{me}/fd/{fd}")
            except OSError: continue
            if t.startswith((C + "/store/", C + "/home/.local/")): return True
        return False
    k, how = open(D + "/hold").read().split()
    if int(k) == n and how == "before":
        say("there")
        while not os.path.exists(D + "/go"): time.sleep(.005)
    if int(k) == n and how == "open":
        r, w = os.pipe(); child = os.fork()
        if child == 0:
            if os.fork(): os._exit(0)
            os.setsid(); null = os.open("/dev/null", os.O_RDWR)
            for fd in (0, 1, 2): os.dup2(null, fd)
            os.closerange(3, w); os.closerange(w + 1, 1024); os.close(w)   # keeps nothing of the service's open
            while True:
                try: state = open(f"/proc/{me}/stat").read().rsplit(")", 1)[1].split()[0]
                except OSError: state = "gone"
                if state in ("Z", "X", "gone"): say("passed"); os._exit(0)
                try: found = opened()
                except OSError: found = False   # /proc shows nothing of it while it becomes relate
                if found and state == "T": say("there"); os._exit(0)
                try:
                    if found: os.kill(me, signal.SIGSTOP)
                    elif state == "T": os.kill(me, signal.SIGCONT)
                except OSError: pass
        os.waitpid(child, 0); os.close(w); os.read(r, 1); os.close(r)
    os.execv(os.environ["RELATE"], [os.environ["RELATE"], *sys.argv[1:]])
    EOF
    # runs a command at a terminal of its own; presses Ctrl-C once $C/ctrl-c is there, and "a", for abort, where Erlang's menu comes
    cat >$S/terminal <<'EOF'
    #!/usr/bin/python3 -I
    import os, pty, select, sys
    C = os.environ["C"]; pid, tty = pty.fork()
    if pid == 0: os.execvp(sys.argv[1], sys.argv[1:])
    with open(C + "/a.pid", "w") as f: f.write(f"{pid}\n")
    seen = b""; pressed = chosen = False
    with open(C + "/a.tty", "wb", 0) as out:
        while True:
            if not pressed and os.path.exists(C + "/ctrl-c"): os.write(tty, b"\x03"); pressed = True; open(C + "/pressed", "w").close()
            if pressed and not chosen and b"BREAK" in seen: os.write(tty, b"a\n"); chosen = True
            if select.select([tty], [], [], .05)[0]:
                try: data = os.read(tty, 4096)
                except OSError: break
                if not data: break
                out.write(data); seen += data
    status = os.waitpid(pid, 0)[1]
    print("the menu came" if chosen else "no menu came", "- ended by itself" if os.WIFEXITED(status) else "- ended by a signal")
    EOF
    chmod +x $S/relate $S/terminal
    cat >>$S/env.sh <<'EOF'
    unset BASH_ENV HISTFILE RECS_PLACE RECS_STORE RECS_HOST RECS_PORT RECS_SERVICE; export RECS_RELATE_BIN=$RELATE
    P=http://127.0.0.1:4790; V=(RECS_STORE=$C/store); STORE=$C/store   # the place, the variables and the records store of each start
    LINE='the service did not start: it was stopped first'
    silent() { curl -s -m 5 -o /dev/null "$1/"; [ $? = 7 ] && echo "nothing at $1" || { echo "$1 is taken"; false; }; }
    up() { curl -s -m 2 -o /dev/null "$P/"; }   # whether the service answers, whatever it answers: it has started
    alive() { kill -0 $1 2>/dev/null; }
    # run NAME [VAR=value ...]: starts the service, and keeps its pid
    run() { n=$1; shift; ( cd $W/service && exec env "${V[@]}" "$@" mix run --no-halt </dev/null >$C/$n.out 2>$C/$n.err ) & pid=$!; echo $pid >$C/$n.pid; }
    show() { echo "  out:"; cat -A $C/$1.out; echo "  err:"; cat -A $C/$1.err; }
    # ends NAME: waits until the service ends, for 60 s at most, and keeps its status in $s
    ends() { for i in $(seq 1200); do alive $pid || { { wait $pid; s=$?; } 2>/dev/null; rm -f "${C:?}/$1.pid"; return 0; }; sleep .05; done
      echo "  $1 STILL RUNS after 60 s"; s=none; return 1; }
    # stop NAME: ends a service that is no longer needed, by the pid kept for it
    stop() { pid=$(cat $C/$1.pid 2>/dev/null) || return 0; release; kill -TERM $pid 2>/dev/null; ends $1 && return; kill -KILL $pid; ends $1; }
    # release: lets go of the call that is held, if one is
    release() { [ -e $C/calls/there ] || return 0; q=$(cat $C/calls/there); touch $C/calls/go
      case $(readlink /proc/$q/exe) in */relate) kill -CONT $q;; esac 2>/dev/null; return 0; }
    # lay STATE: the records store and the copy a start finds
    lay() { rm -rf "${C:?}/store" "${C:?}/home/.local" "${W:?}/records/store"; mkdir -p "$(dirname $STORE)"
      case $1 in behind) cp -a $S/store-older $STORE; copy newer;;   # the copy is to replace the records store
        ahead) cp -a $S/store-newer $STORE; copy older;;   # the records store alone holds the record change that accepted UC-241
        alone) cp -a $S/store-newer $STORE;; first) copy newer;; empty) :;; *) echo "no state $1"; false;; esac; }
    copy() { cp -a $S/$1/records/store $W/records/store; }
    # calling K HOW: starts a on the stand-in, whose Kth call is to be held; with 0, none is
    calling() { rm -rf "${C:?}/calls"; mkdir $C/calls; echo "$1 $2" >$C/calls/hold; cp $S/relate $C/relate; run a RECS_RELATE_BIN=$C/relate; }
    # held K HOW: the same, and waits until that call is held; says so where there is none to hold, and stops a
    held() { calling $1 $2; seen; }
    seen() { for i in $(seq 6000); do
        [ -e $C/calls/there ] && { up || return 0; echo "it had started"; stop a; return 1; }
        [ -e $C/calls/passed ] && { echo "it was not seen to have the records store open"; stop a; return 1; }
        alive $pid || { ends a; echo "NOT HELD: a ended, status $s"; show a; return 1; }
        [ $((i % 20)) = 0 ] && up && { echo "no such call before it had started"; stop a; return 1; }; sleep .01
      done; echo "NOT HELD in time"; stop a; return 1; }
    # told: "told so" where a ended with status 1, nothing on standard output, and the one line on standard error
    told() { if [ $s = 1 ] && [ ! -s $C/a.out ] && printf '%s\n' "$LINE" | cmp -s - <(/usr/bin/grep -v '^erl_child_setup: ' $C/a.err); then echo "  told so"
      else echo "  NOT TOLD SO: status $s"; show a; fi; }
    # again: a starts no more; b is started at once on what a left, with relate itself. Says whether b answers, how UC-241 is shown,
    # and whether a process a started still runs; then stops b
    again() { run b; w=
      for i in $(seq 1200); do up && { w=1; break; }; alive $pid || break; sleep .05; done
      if [ $w ]; then echo "  b answers"; stands; left; stop b; else echo "  b DOES NOT ANSWER"; left; alive $pid && stop b || ends b; show b; fi; }
    stands() { ( cd $W && ./recs_db/recs-db --service $P show UC-241 </dev/null 2>&1 ) | /usr/bin/grep -q '^Accepted since' && echo "  UC-241 stands" || echo "  UC-241 does not stand"; }
    left() { l=; for f in $C/calls/pid.*; do [ -e $f ] || continue; q=$(cat $f)
        case "$(readlink /proc/$q/exe) $(tr '\0' ' ' </proc/$q/cmdline)" in */relate\ *|*$C/relate*) l=1; echo "  STILL RUNS: $q, $(cat ${f/pid./args.})";; esac 2>/dev/null
      done 2>/dev/null; [ $l ] || echo "  nothing a started is left"; }
    # cut K HOW LET SIGNAL ...: stops a while its Kth call is held. LET is on, where the call goes on once the signals are sent,
    # or never, where it is held until a has ended
    cut() { k=$1; how=$2; let=$3; shift 3; echo "call $k, $how, $*: $(cat $C/state)"; held $k $how || return 1
      echo "  held: $(cat $C/calls/args.$k)"; for g; do kill -$g $pid; done
      [ $let = on ] && release; ends a; e=$?; release; [ $e = 0 ] || { kill -KILL $pid; ends a; }
      case $1 in KILL) echo "  status $s";; *) told;; esac; }
    # interrupt K: a, at a terminal, is interrupted with Ctrl-C while its Kth call has the records store open
    interrupt() { rm -rf "${C:?}/calls" "${C:?}/ctrl-c" "${C:?}/pressed"; mkdir $C/calls; echo "$1 open" >$C/calls/hold; cp $S/relate $C/relate
      ( cd $W/service && exec env "${V[@]}" RECS_RELATE_BIN=$C/relate $S/terminal mix run --no-halt </dev/null >$C/a.out 2>$C/a.err ) & pid=$!
      echo "call $1, Ctrl-C:"; seen || return 1; echo "  held: $(cat $C/calls/args.$1)"
      touch $C/ctrl-c; for i in $(seq 200); do [ -e $C/pressed ] && break; sleep .05; done
      release; ends a || return 1; echo "  $(cat $C/a.out)"; }
    # count STATE: starts a on the stand-in, holding nothing; keeps in $N how many calls it makes before it has started, and in $T
    # how many milliseconds go by from the first to then
    count() { lay $1; echo $1 >$C/state; calling 0 none; while ! up; do alive $pid || { ends a; echo "a DOES NOT START"; show a; exit 1; }; sleep .02; done
      T=$(( $(date +%s%3N) - $(date -r $C/calls/pid.1 +%s%3N) )); N=$(ls $C/calls | /usr/bin/grep -c '^pid'); stop a; echo "== $1: $N calls in $T ms"; }
    # sweep STATE HOW LET SIGNAL ...: one start for each of its calls, each stopped while that call is held, then b on what it left
    sweep() { state=$1; shift; count $state; for c in $(seq $N); do lay $state; cut $c "$@" && again; done; }
    # moments STATE SIGNAL: 24 starts, each stopped at a moment of its own between its first call and the time it answers
    moments() { count $1; for j in $(seq 0 23); do moment $1 $2 $((T * j / 24)); done; }
    # moment STATE SIGNAL MS: one start, stopped MS milliseconds after its first call
    moment() { lay $1; echo "$1, $2, $3 ms after the first call:"; held 1 before || return; release; sleep $(printf '%d.%03d' $(($3 / 1000)) $(($3 % 1000)))
      up && { echo "  it had started"; stop a; return; }; alive $pid || echo "  IT HAD ENDED"; kill -$2 $pid; ends a || stop a
      [ $2 = KILL ] && echo "  status $s" || told; again; }
    trap 'stop a; stop b; rm -rf "${W:?}/records/store" "${W:?}/docs/records-service.place"' EXIT
    [ "$(readlink /proc/self/ns/net)" != "$OUTSIDE" ] || { echo "no network namespace of its own: nothing is run"; trap - EXIT; exit 1; }
    ip link set lo up && silent http://127.0.0.1:4790 || { echo "the usual place is not free: nothing is run"; trap - EXIT; exit 1; }
    rm -rf "${W:?}/records/store" "${W:?}/docs/records-service.place"
    EOF
    check() { export C=$S/$1; mkdir -p $C/home; BASH_ENV=$S/env.sh unshare -rn bash -c "$(cat)"; }
    check setup <<'EOF'
    echo lending-library-7k3m9x2q >$W/docs/records-store.name
    (cd $W/service && mix compile) && (cd $W/recs_db && mix escript.build)
    # the two records stores the checks lay down, each made by the service from a copy
    for v in older newer; do copy $v; V=(RECS_STORE=$S/store-$v); again; rm -rf "${W:?}/records/store"; done
    EOF

The set-up ends by showing, for `older`, that b answers and UC-241 does not stand, and, for `newer`, that b answers and UC-241 stands; where it does not, no check is run. Run the commands of check N through `check N <<'EOF'` … `EOF`, one check at a time, since they share the checkout `$W`; the first line shown is `nothing at http://127.0.0.1:4790`. A check makes many starts, so run it in the background and read what it shows once it has ended. To run a check again, `rm -rf "${S:?}/N"` first. A check stops what it started, each by its own pid, as it ends.

What the checks show: `held:` is the call of relate the start was held at, so that the start is known to be under way, in the service's own code, and not to have started. "Told so" means `told so`: the start ended with status 1, `the service did not start: it was stopped first` is the one line on standard error, but for a line of Erlang's own that begins with `erl_child_setup:`, which may stand beside it, as the record keeper ruled (rework.org, 2026-12-24), and nothing is on standard output. "Goes on" means `b answers`, `UC-241 stands` and `nothing a started is left`: the next start, made at once on what the stopped one left, answers. Where it is shown that a call was not seen to have the records store open, that the start had started by then, or that there is no such call, nothing is asked of that start; a line in capitals is a failure, wherever it is shown.

No check stops a start before its first call of relate. At the end: `cd /`; `pgrep -af "$S"` shows nothing, and a process it shows is reported, and ended by its pid; `git -C $R worktree remove --force $W`; and, in a command of its own, `rm -rf "${S:?}"`.

The record keeper is told

1. Run `for state in behind ahead first alone; do sweep $state before on TERM; done`: each start, stopped as it is about to run relate, the first time and each time after, is told so and goes on, as `UC-239 §1a, §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` give. At least one call of each state is held. Fails where the reply is given only at some steps of the start, where relate's own words or the runtime's report are shown with it, or where the start goes on and answers.
2. Run `for state in behind ahead first alone; do sweep $state open on TERM; done`: each start, stopped while relate has the records store open, is told so and goes on, as `UC-239 §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails` and `BR-256: However the service ends, nothing it started still holds its records store` give. At least one call of `ahead` and one of `alone` are held. Fails where the reply is another once the records store is open, or where the relate that has it open outlives the start.
3. Run `sweep behind before never TERM; sweep alone open never TERM`: relate does not go on until the start has ended: each start is told so and goes on, as `UC-239 §1a1: Start the records service` and `UI-143 §4: The reply the service gives when a start fails` give with no condition on what relate does. The 60 s after which a start is shown to run still are this check's own, as no record gives a time. Fails where a start that relate keeps waiting cannot be stopped, which is when a record keeper stops one.
4. Run `moments behind TERM`: a start between two calls, or while the copy replaces the records store: each of the 24 is told so and goes on, or `it had started`, which asks nothing. One that is not told so may have started in the instant before the signal: run `for i in $(seq 10); do moment behind TERM MS; done` with its milliseconds for `MS`; where one of the ten had started, that moment asks nothing, and where none had, the check fails. Fails where a signal that comes while the service is between two steps is taken for another cause, or ends the start with an internal error of the runtime's as its reason.
5. Run `sweep behind before on TERM TERM; sweep alone open on TERM TERM`: the record keeper stops the start twice over: each is told so, the line given once, and goes on, as `UI-143 §4: The reply the service gives when a start fails` says it in one line. Fails where the second signal ends the start with nothing said, or the line is said twice.
6. Run `lay empty; V=(RECS_STORE=$C/store); run a; while ! up; do alive $pid || break; sleep .05; done; up && echo started; kill -TERM $pid; ends a; echo "status $s"; /usr/bin/grep -c 'did not start' $C/a.out $C/a.err`: `started` is shown, the service ends, and each count is 0: `UI-143 §4: The reply the service gives when a start fails` is for a service stopped before it has started, and this one had. Its status is not asked, as `IO-185: Exit status and stream of a start that fails` gives one only for a start that fails. Fails where every stop is said to be a start that failed.
7. Run `V=(); STORE=$HOME/.local/share/the-recs-files/stores/lending-library-7k3m9x2q; sweep behind before on TERM; sweep alone open on TERM; echo http://127.0.0.1:4800 >$W/docs/records-service.place; P=http://127.0.0.1:4800; sweep behind before on TERM; P=http://127.0.0.1:4900; V=(RECS_PLACE=$P); sweep behind before on TERM`: with the records store in the folder the file names, and the service at the usual place, at the one a file names and at the one `RECS_PLACE` names, each start is told so, in the same words, and goes on, as `UC-239 §1a, §1a1, §2: Start the records service` and `UI-143 §4: The reply the service gives when a start fails` give. Fails where the reply hangs on what named the folder or the place.

What a stopped or killed start leaves

8. Run `for state in behind ahead first alone; do sweep $state open on KILL; sweep $state before on KILL; done`: nothing is asked of what a killed start says; each shows `status 137` and goes on, as `BR-256: However the service ends, nothing it started still holds its records store` gives for a service killed while it starts. At least one call of `ahead` and one of `alone` are held open. Fails where relate is ended by the service's own code alone, which a killed service does not run.
9. Run `moments behind KILL; moments first KILL`: whatever the moment, each start goes on, or `it had started`, which asks nothing: `BR-256: However the service ends, nothing it started still holds its records store` has the next start open the records store, and `BR-249 §1, §5: Starting the records service loses no record change` has the copy, which holds the record change that accepted UC-241, replace it or become it. Fails where a start killed while the copy replaces the records store leaves a folder the next start cannot open, or takes a part of a records store for a whole one.
10. Run `for g in TERM KILL; do for state in behind ahead first; do count $state; lay $state; for c in $(seq $N); do cut $c before on $g; done; again; done; done`: the starts are stopped or killed one after another, each on what the one before left, and only then is b started: each of those stopped is told so, and for each state b answers, UC-241 stands and nothing is left, as `BR-249 §1, §2, §5: Starting the records service loses no record change` and the minimal guarantee of `UC-239: Start the records service` give. Fails where a start sweeps away what a stopped one had set aside, and a record change with it: in `ahead` the records store alone holds the one that accepted UC-241.
11. Run `sweep empty before on TERM; sweep empty before on KILL`: with no records store and no copy, each start stopped is told so; each time b answers, UC-241 does not stand, there being no record, and nothing is left, as `UC-239 §1a1, §3d1: Start the records service` and `BR-256: However the service ends, nothing it started still holds its records store` give. Fails where a stopped first start leaves something that is no records store, on which the next cannot start.
12. Run `count alone; for c in $(seq $N); do lay alone; interrupt $c && again; done`: the record keeper interrupts the start with Ctrl-C at a terminal, while relate has the records store open and the service does not answer yet, and chooses abort where Erlang's menu comes: the start ends, and goes on, as `BR-256 §2: However the service ends, nothing it started still holds its records store` gives. What the start says is not asked. At least one call is held. Fails where relate, at the same terminal, outlives the start with the records store open.
