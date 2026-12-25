Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `$R` is this system's repository and `REV` the revision checked: the one the user story ends at, or the merged revision once the change is merged. Each recs-db of a check is `$DB`, built in the checkout `$W` from the code at `REV`, never the main checkout's. `check N` gives the commands of check N a scratch folder `$C`, with a `HOME`, git repositories, git worktrees and records stores of its own, as `BR-247 §1: Reification checks run on a records store of their own` gives, and a network namespace of its own, whose ports are its own too. So no call of a check, a proposal least of all, can reach the system's own service at `http://127.0.0.1:4790`: at that place in the namespace there is only what the check puts there. Before anything of a check is run, `check` shows that the namespace is not the machine's and that nothing answers at the usual place in it; where either is not so, it runs nothing of the check.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    cat >$S/lend.org <<'EOF'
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
    EOF
    sed 's/Lend a book/Show a relic/' $S/lend.org >$S/relic.org; sed 's/Lend a book/Renew a loan/' $S/lend.org >$S/renew.org
    sed 's/^:KIND: UC$/&\n:SUPERSEDES: UC-9/' $S/lend.org >$S/successor.org; sed '2a #+PROPOSAL: TRF-9' $S/lend.org >$S/sent.org
    printf '#+REVISES: TRF-1\n\n* Remove UC-9 Return a book\n' >$S/revision.org
    # what holds a place and is no service: it notes each connection and each call, and answers each call 503, with its own name
    cat >$S/take.py <<'EOF'
    import http.server, socketserver, sys
    name, host, port, log = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
    def note(words):
        with open(log, "a") as f: f.write(words + "\n")
    class Call(http.server.BaseHTTPRequestHandler):
        def answer(self):
            note(self.command + " " + self.path); self.rfile.read(int(self.headers.get("Content-Length") or 0))
            body = ('{"error":"%s"}' % name).encode()
            self.send_response(503); self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
        do_GET = do_HEAD = do_POST = do_PUT = do_PATCH = do_DELETE = answer
        def log_message(self, *a): pass
    class Place(socketserver.ThreadingTCPServer):
        allow_reuse_address = daemon_threads = True
        def get_request(self):
            r = super().get_request(); note("connected"); return r
    Place((host, port), Call).serve_forever()
    EOF
    cat >$S/env.sh <<EOF
    export R=$R S=$S W=$W DB=$W/recs_db/recs-db HOME=\$C/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1
    export RECS_RELATE_BIN=$R/.relate/bin/relate; OUTSIDE=$(readlink /proc/self/ns/net)
    EOF
    cat >>$S/env.sh <<'EOF'
    unset BASH_ENV HISTFILE RECS_PLACE RECS_STORE RECS_HOST RECS_PORT RECS_SERVICE LC_CTYPE LANG; export LC_ALL=C.UTF-8
    unset http_proxy https_proxy all_proxy no_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY $(compgen -e GIT_)
    U=http://127.0.0.1:4790; P=http://127.0.0.1:4800; O=http://127.0.0.1:4900; TAKEN=
    N='cannot reach the service:'; M='does not name a place:'; X=docs/records-service.place
    silent() { curl -s -m 5 -o /dev/null "$1/"; [ $? = 7 ] && echo "nothing at $1" || { echo "$1 is taken"; false; }; }
    ended() { rm "${C:?}/${1:?}.pid"; }
    # start NAME PLACE: a service of the code under check, at PLACE, on a new, empty records store, $C/NAME-store
    start() { ( cd $W/service && exec env RECS_PLACE=$2 RECS_STORE=$C/$1-store mix run --no-halt </dev/null >$C/$1.out 2>$C/$1.err ) & pid=$!; echo $pid >$C/$1.pid
      for i in $(seq 240); do
        kill -0 $pid 2>/dev/null || { wait $pid; echo "$1 ended, status $?"; ended $1; cat $C/$1.out $C/$1.err; return; }
        curl -s -m 5 -o /dev/null "$2/projections/UC" && { echo "$1 answers at $2"; return; }; sleep .25
      done; echo "$1 does not answer at $2"; }
    # take NAME ADDRESS PORT: take.py holds the place; it is first called once, to show that it notes a call, and its notes are emptied
    take() { /usr/bin/python3 -I $S/take.py $1 $2 $3 $C/$1.notes </dev/null >$C/$1.out 2>$C/$1.err & echo $! >$C/$1.pid; TAKEN="$TAKEN $1"
      for i in $(seq 50); do curl -s -m 5 "http://$2:$3/" | /usr/bin/grep -q "\"$1\"" && /usr/bin/grep -q '^GET /' $C/$1.notes && { : >$C/$1.notes; return; }; sleep .1
      done; echo "$1 does NOT hold $2:$3"; cat $C/$1.err; }
    # stop NAME ...: ends each process by the pid kept for it
    stop() { for m; do q=$(cat $C/$m.pid) || continue; kill -TERM $q 2>/dev/null
      for i in $(seq 80); do kill -0 $q 2>/dev/null || break; sleep .25; done
      kill -0 $q 2>/dev/null && echo "$m, pid $q, still runs" || ended $m; done; }
    # repo NAME: a system's git repository, $C/NAME, with a folder docs/loans; commit NAME: commits all it holds
    repo() { git init -q "$C/$1" && mkdir -p "$C/$1/docs/loans" && echo loans >"$C/$1/docs/loans/list.txt" && commit "$1"; }
    commit() { git -C "$C/$1" add -A && git -C "$C/$1" commit -q --allow-empty -m "$1"; }
    # place NAME TEXT: commits the file that names the service's place, holding TEXT; noplace NAME: commits its removal
    place() { printf '%b' "$2" >"$C/$1/$X" && commit "$1"; }
    noplace() { rm -f "${C:?}/${1:?}/docs/records-service.place" && commit "$1"; }
    seen() { stat -c '%y %s' "$C/$1/$X"; sha256sum <"$C/$1/$X"; git -C "$C/$1" status --porcelain; }
    # ask FOLDER ARGUMENT ...: runs recs-db in FOLDER, and keeps its status and both streams; gives: the same, and shows them
    ask() { ( cd "$1" && shift && exec $DB "$@" </dev/null >$C/ask.out 2>$C/ask.err ); s=$?; }
    shown() { echo "  status $s; out:"; cat -A $C/ask.out; echo "  err:"; cat -A $C/ask.err; }
    gives() { ask "$@"; shift; echo "$*"; shown; }
    # asked: the name of each that holds a place and was connected to since asked was last run
    asked() { sleep .2; for m in $TAKEN; do [ -s $C/$m.notes ] && echo $m; : >$C/$m.notes; done; }
    # at FOLDER NAME ARGUMENT ...: runs recs-db in FOLDER; says "NAME alone was asked" where the status is 3, standard output is
    # empty, standard error is the one line that gives NAME's answer, and nothing else that holds a place was connected to
    at() { local f=$1 k=$2 a; shift 2; ask "$f" "$@"; a=$(asked)
      if [ $s = 3 ] && [ ! -s $C/ask.out ] && printf 'the service answered 503: {"error":"%s"}\n' $k | cmp -s - $C/ask.err && [ "$a" = $k ]
      then echo "$k alone was asked: $*"; else echo "NOT $k alone: $*; asked:" $a; shown; fi; }
    # told FOLDER LINE ARGUMENT ...: runs recs-db in FOLDER; says "told so, nothing asked" where the status is 3, standard output
    # is empty, standard error is LINE alone, and nothing that holds a place was connected to
    told() { local f=$1 l=$2 a; shift 2; ask "$f" "$@"; a=$(asked)
      if [ $s = 3 ] && [ ! -s $C/ask.out ] && printf '%s\n' "$l" | cmp -s - $C/ask.err && [ -z "$a" ]
      then echo "told so, nothing asked: $*"; else echo "NOT told so: $*; asked:" $a; shown; fi; }
    # unreached FOLDER PLACE ARGUMENT ...: as told, where the line is "cannot reach the service at PLACE: " and why
    unreached() { local f=$1 l="cannot reach the service at $2: " a e; shift 2; ask "$f" "$@"; a=$(asked); e=$(cat $C/ask.err)
      if [ $s = 3 ] && [ ! -s $C/ask.out ] && [ $(wc -l <$C/ask.err) = 1 ] && [ "${e#"$l"}" != "$e" ] && [ -n "${e#"$l"}" ] && [ -z "$a" ]
      then echo "told so, nothing asked: $*"; else echo "NOT told so: $*; asked:" $a; shown; fi; }
    # every FOLDER NAME [--service PLACE]: each command that asks the service, once, through at
    every() { local f=$1 k=$2 c V; shift 2; V=2026-12-23T19:06:21.417218014Z
      for c in "show UC-9" "search loan" "uses UC-9" "cites UC-9" "cited-by UC-9" "lineage UC-9" "projection UC" "projection UC --proposed" "context UC-9" \
        "since $V" "proposals" "proposal TRF-1" "proposal TRF-1 --file $C/written.org" "propose $S/lend.org" "propose $S/lend.org --dry-run" \
        "supersede $S/successor.org" "revise $S/revision.org" "accept TRF-1" "abandon TRF-1" "check form $S/lend.org" "check citations"
      do at "$f" $k "$@" $c; done
      at "$f" $k "$@" read 'MATCH (n) RETURN count(n)'; at "$f" $k "$@" retire UC-9 --reason 'No book is returned.' --title 'Stop returning books'; }
    # open PLACE: the open proposals the service at PLACE holds
    open() { echo "at $1:"; ( cd $C && $DB --service $1 proposals </dev/null 2>&1 ); }
    trap 'for x in $C/*.pid; do [ -e $x ] && stop $(basename $x .pid); done' EXIT
    [ "$(readlink /proc/self/ns/net)" != "$OUTSIDE" ] || { echo "no network namespace of its own: nothing is run"; exit 1; }
    ip link set lo up && silent $U || { echo "the usual place is not free: nothing is run"; exit 1; }
    git config --global user.name Ola; git config --global user.email ola@library.example; git config --global init.defaultBranch main
    git -C $C rev-parse --show-toplevel 2>/dev/null && { echo "the scratch folder is in a git worktree: nothing is run"; exit 1; }
    EOF
    check() { export C=$S/$1; mkdir -p $C/home; BASH_ENV=$S/env.sh unshare -rnm bash -c "$(cat)"; }
    check setup <<'EOF'
    rm -rf "${W:?}/records/store"; rm -f "${W:?}/docs/records-service.place" "${W:?}/recs_db/recs-db"
    echo lending-library-7k3m9x2q >$W/docs/records-store.name
    (cd $W/service && mix compile) && (cd $W/recs_db && mix escript.build) && ls -l $DB
    EOF

Run the commands of check N through `check N <<'EOF'` … `EOF`; the first line shown is `nothing at http://127.0.0.1:4790`. To run a check again, `rm -rf "${S:?}/N"` first. A check stops what it started, each by its own pid, as it ends. In the checks, `$U` is the usual place, `$P` is `http://127.0.0.1:4800`, `$O` is `http://127.0.0.1:4900`, and `$X` is `docs/records-service.place`; `lend` is the lending library's repository and `museum` the museum's library's. "NAME alone was asked" and "told so, nothing asked" are the words `at`, `told` and `unreached` show; each asks after `IO-182 §3: Exit statuses and streams of recs-db` as well: status 3, the reply on standard error, nothing on standard output. "Nothing asked" is said of every place the check has taken: none was so much as connected to. At the end: `cd /`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; then, in a command of its own, `rm -rf "${S:?}"`.

The place recs-db asks, with nothing to give it

1. Run `repo lend; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; place lend "$P\n"; every $C/lend/docs/loans file; noplace lend; every $C/lend/docs/loans usual`: for each of the 23 calls, reading, writing and checking, `file alone was asked` while the file holds the place, and `usual alone was asked` once there is no such file, as `UC-236 §1: Send a proposal`, `BR-259 §1, §2: A committed file names another place for a system's service` and `BR-258: Every system's service is at one usual place by default` give. Fails where one command finds the service in a way of its own, or where the usual place is asked as well.
2. Run `repo lend; repo museum; start a $U; start b $P; place lend "$P\n"; cp $S/lend.org $S/relic.org $C; gives $C/lend/docs propose $C/lend.org; gives $C/museum propose $C/relic.org; open $U; open $P; gives $C/lend proposals; gives $C/museum proposals`: each `propose` ends 0 and says that its proposal is proposed; the service at the usual place holds `Show a relic` alone and the one at 4800 `Lend a book` alone, and `proposals` lists in each repository its own system's proposal, as `UC-236 §1: Send a proposal` and `BR-259 §1, §2: A committed file names another place for a system's service` give. Fails where a system's proposal is sent to another system's service.
3. Run `repo lend; start a $U; start b $P; place lend "$P\n"; cp $S/lend.org $C; sha256sum $C/lend.org; gives $C/lend check form $C/lend.org; gives $C/lend propose $C/lend.org --dry-run; sha256sum $C/lend.org; open $U; open $P; stop b; unreached $C/lend $P check form $C/lend.org`: each dry run ends 0 and says `The change would be applied; nothing was written.`, the two sums are the same, and each service says `No open proposals.`; once b is stopped, the dry run is told so, though a still answers at the usual place, which shows that it was b it asked, as `UC-236 §1, §2c: Send a proposal`, its variation 2, and `BR-259 §1: A committed file names another place for a system's service` give. Fails where a dry run is answered by recs-db alone, or by the service at the usual place.
4. Run `repo lend; place lend "$P\n"; git -C $C/lend worktree add -q -b desk $C/lend/.worktrees/desk; place lend/.worktrees/desk 'http://127.0.0.1:4801\n'; git -C $C/lend worktree add -q -b shelf $C/lend/.worktrees/shelf; noplace lend/.worktrees/shelf; repo lend/museum; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; take desk 127.0.0.1 4801; for f in . docs/loans; do at $C/lend/$f file projection UC; at $C/lend/.worktrees/desk/$f desk projection UC; at $C/lend/.worktrees/shelf/$f usual projection UC; at $C/lend/museum/$f usual projection UC; done; at $C/lend/.worktrees file projection UC`: `file`, `desk`, `usual` and `usual` alone was asked, in this order, twice, then `file` alone: recs-db reads the file at the root of the git worktree it is run in, and where that one holds none the place is the usual one, though the folders around it are another git worktree's, whose file holds a place, as `BR-259 §1, §2: A committed file names another place for a system's service` and its rule give. Fails where recs-db goes on up the folders until it finds a file, or reads the file of the repository's first git worktree in every other.
5. Run `repo lend; place lend "$P\n"; git -C $C/lend worktree add -q -b desk $C/desk; place desk 'http://127.0.0.1:4801\n'; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; take desk 127.0.0.1 4801; printf '#!/bin/sh\ncd docs/loans && %s projection UC >%s/hook.out 2>&1\necho "in the hook, GIT_DIR is $GIT_DIR"\n' $DB $C >$C/lend/.git/hooks/pre-commit; chmod +x $C/lend/.git/hooks/pre-commit; commit desk; cat $C/hook.out; asked`: the commit runs a git hook, which runs recs-db in a folder of the git worktree `desk`, with `GIT_DIR` set by git; `hook.out` holds `the service answered 503: {"error":"desk"}` and `asked` shows `desk` alone, as the rule of `BR-259 §1: A committed file names another place for a system's service` gives the root of the git worktree recs-db is run in. Fails where git, told of `GIT_DIR`, gives the folder recs-db is run in as the root, so that no file is found and the usual place is asked.
6. Run `repo lend; echo "The service is at $P." >$C/lend/AGENTS.md; commit lend; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; at $C/lend usual projection UC`: `usual alone was asked`, as `BR-259 §3: A committed file names another place for a system's service` gives: a place that AGENTS.md alone names is not one recs-db knows. Fails where recs-db reads AGENTS.md, or asks both.
7. Run `repo lend; place lend "$P\n"; mkdir -p $C/desk/docs/loans; cp $C/lend/$X $C/desk/$X; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; at $C/lend file proposals; for f in $C $C/desk $C/desk/docs $C/desk/docs/loans /; do at $f usual proposals; at $f usual propose $S/lend.org; done`: after a call in the repository that asks 4800, `usual alone was asked` by each of the ten in a folder that is in no git worktree, whether the folder holds the repository, or it or a folder above it holds a file of the same name, as `BR-259 §4: A committed file names another place for a system's service` gives. Fails where recs-db keeps the place of the call before, or looks for the file without a git worktree.
8. Run `repo lend; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; take desk 127.0.0.1 4801; at $C/lend usual proposals; place lend "$P\n"; at $C/lend file proposals; place lend 'http://127.0.0.1:4801\n'; at $C/lend desk proposals; noplace lend; at $C/lend usual proposals`: the record keeper names a place, names another, then takes it back, and each next call asks the place then named, as `BR-259 §1, §2: A committed file names another place for a system's service` gives. Fails where recs-db keeps a place it once read.

The host and the port of the place

9. Run `repo lend; take one 127.0.0.1 4800; take two 127.0.0.2 4800; take low 127.0.0.1 80; take first 127.0.0.1 1; take high 127.0.0.1 65535; while read -r k v; do place lend "$v\n"; at $C/lend $k projection UC; at $C $k --service $v projection UC; done <<<$'one http://127.0.0.1:4800\ntwo http://127.0.0.2:4800\none http://localhost:4800\nlow http://127.0.0.1:80\nfirst http://127.0.0.1:1\nhigh http://127.0.0.1:65535'`: each time the one named first in the line alone was asked, whether the file or `--service` names the place, as `IO-187 §host, §port: The file that names the service's place` and `BR-260 §1: --service names the service's place for one call of recs-db` give. Fails where recs-db asks 127.0.0.1 whatever the host is, or bounds the port closer than 1 to 65535.
10. Run `repo lend; echo '127.0.0.3 records.example' >$C/hosts; echo 'hosts: files' >$C/nsswitch; mount --bind $C/hosts /etc/hosts; mount --bind $C/nsswitch /etc/nsswitch.conf; getent hosts records.example; take usual 127.0.0.1 4790; take far 127.0.0.3 4790; place lend 'http://records.example:4790\n'; at $C/lend far projection UC; stop far; unreached $C/lend http://records.example:4790 projection UC`: `getent` shows 127.0.0.3, the address that stands here for another machine's; `far alone was asked`; and, once nothing holds that place, the reply gives the place by the name the file holds, and the usual place is not asked, as `IO-187 §host: The file that names the service's place` and `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails` give. The two mounts are seen in this check alone. Fails where the name is not looked up, or the reply gives its address in its place.
11. Run `repo lend; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; for v in http://127.0.0.1:04800 HTTP://127.0.0.1:4800; do place lend "$v\n"; at $C/lend file projection UC; done`: `file alone was asked` both times, as `IO-187 §port: The file that names the service's place` gives a port one to five digits, from 1 to 65535, and its form is ABNF as RFC 5234 gives it, in which `"http://"` stands for those letters in either case. Fails where recs-db holds the form narrower than the record gives it, or than the service does.

The place --service names, for one call

12. Run `repo lend; place lend "$P\n"; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; take option 127.0.0.1 4900; every $C/lend/docs/loans option --service $O; at $C/lend file proposals`: for each of the 23 calls `option alone was asked`, and for the next one, without `--service`, `file alone was asked`, as `BR-260 §1, §2: --service names the service's place for one call of recs-db` gives. Fails where a command does not hand on what `--service` names, or the place in the file is asked first.
13. Run `repo lend; place lend "$P\n"; start a $U; start b $P; start c $O; cp $S/lend.org $S/renew.org $C; seen lend; gives $C/lend --service $O propose $C/renew.org; gives $C/lend propose $C/lend.org; seen lend; open $U; open $P; open $O`: each `propose` ends 0; the service at 4900 holds `Renew a loan` alone, the one at 4800 `Lend a book` alone, and the one at the usual place says `No open proposals.`; and what `seen` shows of the file, its time, its size and its sum, with nothing to commit, is the same both times, as `BR-260 §1, §2: --service names the service's place for one call of recs-db` and `UC-236 §1: Send a proposal` give. Fails where a proposal sent with `--service` is made at the file's place, or the place is written into the file.
14. Run `repo lend; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; take option 127.0.0.1 4900; for e in "$P\n" '' '\n\n' "$P\n$P\n" '  \n'; do place lend "$e"; at $C/lend option --service $O proposals; at $C/lend usual --service $U proposals; done; noplace lend; at $C/lend option --service $O proposals; at $C option --service $O proposals`: `option` and `usual` alone was asked, in turn, five times, then `option` alone, twice, and no word of the file: where `--service` names the place the file is not read, whether it is in its form, empty, or holds more than one line, as the rule of `BR-260 §1: --service names the service's place for one call of recs-db` gives; nor is a file or a git worktree needed. Fails where the file is read all the same, or where `--service` that names the usual place is taken for none, and the file's place asked.

A service that is not there

15. Run `repo lend; place lend "$P\n"; take usual 127.0.0.1 4790; take option 127.0.0.1 4900; sha256sum $S/lend.org; for c in "projection UC" "--json projection UC" "propose $S/lend.org" "--json propose $S/lend.org" "check form $S/lend.org"; do unreached $C/lend $P $c; done; stop option; take file 127.0.0.1 4800; for c in "projection UC" "--json projection UC" "propose $S/lend.org"; do unreached $C/lend $O --service $O $c; done; sha256sum $S/lend.org`: each of the eight is told so, with the place it was to ask, 4800 five times and then 4900, and nothing is asked, neither the usual place nor the file's; the two sums are the same; as `UC-236 §2c, §2c1: Send a proposal`, `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`, its reply the same under `--json`, and `BR-260 §1: --service names the service's place for one call of recs-db` give. Fails where recs-db, finding no service at the place named, goes on to another.

A file out of its form, or empty

16. Run `repo lend; git -C $C/lend worktree add -q -b desk $C/desk; place lend "$P\n"; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; take option 127.0.0.1 4900; F=$C/desk/$X; while IFS='|' read -r e l; do place desk "$e"; for c in "projection UC" "--json projection UC" "propose $S/lend.org" "--json propose $S/lend.org" "revise $S/revision.org" "check form $S/lend.org"; do told $C/desk/docs/loans "$N $F $M $l" $c; done; done <<<$'127.0.0.1:4800\\n|127.0.0.1:4800\nhttp://127.0.0.1:4800\\nhttp://127.0.0.1:4900\\n|it holds more than one line\n|it is empty'`: each of the eighteen is told so, nothing asked: whatever the command, and under `--json` too, the reply gives the path of the file of the git worktree recs-db is run in, whole, though it is run two folders below its root, and no place is asked, not the usual one, not one a line holds, not the one the file of the other git worktree holds; as `UC-236 §2c, §2c1: Send a proposal` and `UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails` give. Fails where the usual place is asked in the place of a file that names none, or where the reply is JSON under `--json`.
17. Run `repo lend; F=$C/lend/$X; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; for v in ' http://127.0.0.1:4800' 'http://127.0.0.1:4800 ' 'http://127.0.0.1:48x0' 'http://127.0.0.1:004800' 'http://lending_library:4800' 'http://ola@127.0.0.1:4800' 'http://127.0.0.1:4800#loans' 'http://127.0.0.1:4800?loans' 'http://127.0.0.1:'; do place lend "$v\n"; told $C/lend "$N $F $M $v" projection UC; done; for e in '' '\r\n' '\n\n' '\r\n\r\n'; do place lend "127.0.0.1:4800$e"; told $C/lend "$N $F $M 127.0.0.1:4800" projection UC; done`: each of the thirteen is told so, nothing asked: the line is given as it is, spaces included, and what ends it, or the empty lines after it, is no part of it, as `UI-144 §2: The reply recs-db gives when the service cannot be reached or fails` and `IO-187 §host, §port: The file that names the service's place` give. Fails where the file is trimmed before it is read, where a CR is shown, where an empty line after a line out of the form is said to be more than one line, or where the line is read as any URL is.
18. Run `repo lend; F=$C/lend/$X; take usual 127.0.0.1 4790; take file 127.0.0.1 4800; for e in '\n  \n' '\r\n127.0.0.1:4800\r\n' "$P\n\n$P\n" "$P\r\n\r\n \r\n"; do place lend "$e"; told $C/lend "$N $F $M it holds more than one line" projection UC; done; place lend '\r\n\n'; told $C/lend "$N $F $M it is empty" projection UC`: each of the five is told so, nothing asked: a line after the first that is not empty decides, whether the first line is empty or an empty line comes between; and a line that ends in CR LF is as empty as one that ends in LF; as `UI-144 §3, §4: The reply recs-db gives when the service cannot be reached or fails` gives. Fails where a file of an empty line and a line of spaces is said to be empty, or where only the second line is looked at.
19. Run `repo 'Olas bücherei'; F="$C/Olas bücherei/$X"; take usual 127.0.0.1 4790; for a in C.UTF-8 C; do export LC_ALL=$a; place 'Olas bücherei' 'http://bücherei:4800\n'; told "$C/Olas bücherei/docs" "$N $F $M http://bücherei:4800" projection UC; place 'Olas bücherei' ''; told "$C/Olas bücherei/docs" "$N $F $M it is empty" projection UC; done`: each of the four is told so, nothing asked: a host holds letters of ASCII alone, as `IO-187 §host: The file that names the service's place` gives, and the path and the line are given as they are, letter for letter, whatever the locale, as `UI-144 §2, §4: The reply recs-db gives when the service cannot be reached or fails` gives. Fails where a space cuts the path short, or where a letter outside ASCII is written as a question mark, as an escape or as other bytes, or ends recs-db with the runtime's own report.

When it is told, and what comes after

20. Run `repo lend; take usual 127.0.0.1 4790; cp $S/sent.org $C; for e in '' '127.0.0.1:4800\n' "$P\n"; do place lend "$e"; gives $C/lend propose $C/sent.org; gives $C/lend shw UC-9; gives $C/lend show; gives $C/lend projection EX; gives $C/lend propose $C/none.org; gives $C/lend; done; asked`: whether the file that names the place is empty, out of its form, or names a place where nothing answers, the replies are the same: the first ends 1, with one line on standard output that begins with `$C/sent.org:3: `; the others end 2, with nothing on standard output, and on standard error `shw is no command recs-db reads.` and the list, `show was given the wrong arguments.` and the list, `EX is a prefix that is no category's.`, `cannot read $C/none.org: ` and why, and the list alone; and `asked` shows nothing; as `UC-236 §1a, §1a1, §1b, §1b1: Send a proposal` end the use case at step 1, before §2c, and `UI-125: The reply recs-db gives when it refuses a file` and `UI-126 §1, §3, §5, §6, §7: The reply recs-db gives when it is called wrongly` give the words. Fails where the service's place is looked for first, and a file or a call that is wrong is answered with a service that cannot be reached.
21. Run `repo lend; start a $U; start b $P; cp $S/lend.org $C; F=$C/lend/$X; place lend ''; told $C/lend "$N $F $M it is empty" propose $C/lend.org; place lend '127.0.0.1:4800\n'; told $C/lend "$N $F $M 127.0.0.1:4800" propose $C/lend.org; cmp $S/lend.org $C/lend.org; open $U; open $P; place lend "$P\n"; gives $C/lend propose $C/lend.org; open $U; open $P`: twice told so, the proposal file is as it was, and neither service holds a proposal; then, the place put right and nothing else changed, the same file is sent, `propose` ends 0, and the service at 4800 alone holds `Lend a book`, as `UC-236 §2c, §2c1, §1: Send a proposal` and `UI-144 §2, §4: The reply recs-db gives when the service cannot be reached or fails` give. Fails where the proposal is made at the usual place while the file names none, or where a sending that failed leaves in the proposal file what makes recs-db refuse it the next time.
