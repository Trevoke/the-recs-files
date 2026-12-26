Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `REV` is the revision checked: the one the epic ends at, or the merged revision once the change is merged. The service and recs-db of the checks are built in a clone `$W` at `REV`; the service runs on a records store of its own under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives, in a network namespace of its own, so that no call of a check can reach the system's own service. The service is given `$S/relate` as its relate, which is the real one, or, after `deaf`, for a relate serve alone, one that says it listens and answers no connection. The service's standard output goes to `$S/out`, its standard error to `$S/err`, and its exit status, once it has ended, to `$S/status`. Lines of the service's log, which begin with a time or continue such a line, are no part of a reply.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; P=http://127.0.0.1:4900; mkdir "$S/home" "$S/tmp" "$S/f"
    git clone -q --no-checkout $R $W && git -C $W checkout -q --detach $(git -C $R rev-parse $REV) && cp -a $R/service/deps $W/service/deps && mv $W/records/store $S/copy-in-checkout
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home TMPDIR=$S/tmp PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$S/relate RECS_STORE=$S/store RECS_PLACE=$P "$@"; }
    apart() { local n; n=$(in_ns readlink /proc/self/ns/net) && [ -n "$n" ] && [ "$n" != "$(readlink /proc/self/ns/net)" ]; }
    apart && in_ns ip -br addr show lo && echo "a network namespace of its own" || echo "STOP: run nothing more"
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    # call: runs recs-db with what it is given and no more; shows its standard output, its standard error and its exit status, each apart
    call() { apart || { echo "STOP: run nothing more"; return 1; }; (cd $W/recs_db && in_ns timeout 60 ./recs-db "$@" </dev/null >$S/c.out 2>$S/c.err; echo $? >$S/c.status)
      echo "out:"; cat $S/c.out; echo "err:"; cat $S/c.err; echo "status: $(cat $S/c.status)"; }
    # db: the same, at the service of the checks
    db() { call --service $P "$@"; }
    # post BODY: sends a record change to the service of the checks; shows the HTTP status, then the answer
    post() { in_ns curl -s -m 60 -o $S/p.out -w '%{http_code}\n' -H 'content-type: application/json' --data-raw "$1" $P/changes; cat $S/p.out; echo; }
    # real, deaf: which relate the service is given
    real() { printf '#!/bin/sh\nexec %s "$@"\n' $R/.relate/bin/relate >$S/relate.new; chmod +x $S/relate.new; mv $S/relate.new $S/relate; }
    deaf() { printf '#!/bin/sh\ncase " $* " in *" serve "*) echo $$ >>'$S'/deaf.pids; echo "serve: Bolt listening on bolt://127.0.0.1:4999 (auth: none)"; exec cat;; esac\nexec %s "$@"\n' $R/.relate/bin/relate >$S/relate.new; chmod +x $S/relate.new; mv $S/relate.new $S/relate; }
    # start: starts the service, and waits, two minutes at most, until its log says that it answers, or it has ended
    start() { rm -f $S/status; : >$S/out; : >$S/err
      (cd $W/service; in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/out 2>$S/err; echo $? >$S/status) &
      for i in $(seq 120); do cat $S/out $S/err | /usr/bin/grep -q 'Running RecsService.Web' && break; [ -e $S/status ] && break; sleep 1; done; sleep 1; }
    # left: ends, by its pid, each relate serve of deaf that the service left behind, and says so
    left() { for p in $(cat $S/deaf.pids 2>/dev/null); do [ "$(cat /proc/$p/comm 2>/dev/null)" = cat ] && echo "left behind: $p" && kill $p; done; rm -f $S/deaf.pids; }
    # serve: the pids of the relate serve on the records store of the checks
    serve() { pgrep -f "relate serve .*$S/store"; }
    # ended: waits, two minutes at most, for the service to end, then shows its status, any reply on standard output, and standard error whole
    ended() { for i in $(seq 120); do [ -e $S/status ] && break; sleep 1; done; echo "status: $(cat $S/status 2>/dev/null || echo 'none, the service runs on')"
      echo "out:"; /usr/bin/grep -E 'the service (ended|did not start)' $S/out; echo "err:"; cat $S/err; }
    # stop: stops the service, where it runs, and waits until it has ended
    stop() { [ -e $S/status ] || kill $(cat $S/service.pid); for i in $(seq 30); do [ -e $S/status ] && break; sleep 1; done; [ -e $S/status ] || { kill -KILL $(cat $S/service.pid); echo "killed"; sleep 2; }; }
    # drawn HANDLE FILE: the identifier written into $S/f/FILE for that handle; trf FILE: the identifier of the proposal made from it
    drawn() { awk -v h="$1" '$1 == "*" {on = ($2 == h)} on && $1 == ":IDENTIFIER:" {print $2; exit}' $S/f/$2; }
    trf() { sed -n 's/^#+PROPOSAL: //p' $S/f/$1; }

    cat >$S/f/loan.org <<'EOF'
    #+TITLE: Renew a loan
    #+SOURCE_RECORD: ?renew

    * ?lending Lending
    :PROPERTIES:
    :KIND: BC
    :END:
    Gives the people who lend a library's books one place to see who holds each book.

    * ?loan Loan
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :END:
    A book lent to a borrower.

    * ?due-date Due date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :USES: ?loan
    :END:
    The day a book on [[?loan][loan]] is due back, see ?loan.

    * ?twice A loan renews twice
    :PROPERTIES:
    :KIND: BR
    :END:
    Rule: A loan renews twice.

    1. The one where a borrower renews a loan a third time
    Given a borrower renewed a loan twice
    When the borrower renews it again
    Then the library refuses the renewal

    #+begin_example
    a block that says ?loan
    #+end_example

    * ?fined A late book is fined
    :PROPERTIES:
    :KIND: BR
    :END:
    Rule: A late book is fined.

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :USES: ?due-date
    :CITES: ?fined; ?twice §1 from 2
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower asks for more days before the [[?due-date][due date]].
    2. The library gives a new day, as [[?twice §1]] gives.

    ** Business rules
    - 1: [[?fined]]
    EOF

    cat >$S/f/book.org <<'EOF'
    #+TITLE: Return a book
    #+SOURCE_RECORD: ?return

    * ?clean A returned book is clean
    :PROPERTIES:
    :KIND: BR
    :END:
    Rule: A returned book is clean.

    * ?whole A returned book is whole
    :PROPERTIES:
    :KIND: BR
    :END:
    Rule: A returned book is whole.

    * ?return Return a book
    :PROPERTIES:
    :KIND: UC
    :CITES: ?clean from 1; ?whole from 1
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower returns the book, as [[?clean]] and [[?whole]] give.
    EOF
    # stops: writes stop.org, the proposal file that retires both business rules of loan.org
    stops() { local t=$(drawn '?twice' loan.org) f=$(drawn '?fined' loan.org)
      printf '%s\n' '#+TITLE: Stop fining and counting renewals' "#+SOURCE_RECORD: $t" '' "* Retire $t A loan renews twice" 'A loan renews as often as asked.' '' "* Retire $f A late book is fined" 'No fine is asked for.' >$S/f/stop.org; }
    # revisions: writes the revision files replace.org, remove.org, never.org and change.org, all but never.org of the proposal made from book.org
    revisions() { local b=$(trf book.org) c=$(drawn '?clean' book.org) w=$(drawn '?whole' book.org) r=$(drawn '?return' book.org)
      printf '%s\n' "#+REVISES: $b" '' '* BR-99 A returned book is dry' ':PROPERTIES:' ':KIND: BR' ':END:' 'Rule: A returned book is dry.' >$S/f/replace.org
      printf '%s\n' "#+REVISES: $b" '' '* Remove BR-99' >$S/f/remove.org
      printf '%s\n' '#+REVISES: TRF-99' '' "* Remove $w A returned book is whole" >$S/f/never.org
      printf '%s\n' "#+REVISES: $b" '#+TITLE: Return a book on its day' '' '* ?day A book is returned by its day' ':PROPERTIES:' ':KIND: BR' ':END:' 'Rule: A book is returned by its day.' '' \
        "* $r Return a book" ':PROPERTIES:' ':KIND: UC' ":CITES: $c from 1; ?day from 1" ':END:' '** Primary actor' 'Borrower' '' '** Scope' 'Lending library' '' '** Level' 'User goal' '' '** Main success scenario' "1. The borrower returns the book, as [[$c]] and [[?day]] give." '' "* Remove $w A returned book is whole" >$S/f/change.org; }

At the end: `stop; left`, `cd /`, `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `rm -rf $S`.

Checks 1 to 7 are run in their order, on one records store. The service is started once, by `real; start`, before check 1, and stopped, by `stop`, after check 6.

A record change

1. Run `db propose $S/f/loan.org; db accept $(trf loan.org); db show $(drawn '?due-date' loan.org); db show $(drawn '?twice' loan.org)`: the proposal is made and accepted, each with status 0. The text of `Due date` holds the identifier drawn for `?loan`, which `drawn '?loan' loan.org` shows, inside its double brackets, with the word loan, as `BR-265 §1: An identifier takes the place of a handle only inside an edge` gives, and ends with "see ?loan.", as `BR-265 §2: An identifier takes the place of a handle only inside an edge` gives. The block in the text of `A loan renews twice` still says "a block that says ?loan", as the Rule of `BR-265: An identifier takes the place of a handle only inside an edge` gives. Fails where the identifier is written outside double brackets, or in the block.
2. Run `db propose $S/f/book.org; db proposal $(trf book.org) --file $S/f/before.org; revisions`, then `db accept TRF-99; db abandon TRF-99; for f in replace remove never; do db revise $S/f/$f.org; done`: each of the five is refused, its answer on standard output, with nothing on standard error and status 1, as `IO-182 §1: Exit statuses and streams of recs-db` gives. The first two and the last name TRF-99, as `BR-264 §2: A record change names only what the records store holds` gives for the agreement and its Rule for the other two; the third and the fourth name BR-99, as `BR-264 §3, §4: A record change names only what the records store holds` give. Then `db proposal $(trf book.org) --file $S/f/after.org; cmp $S/f/before.org $S/f/after.org && echo same` shows "same": the proposal is as it was. Fails where one is made, or refused with no word of what the records store does not hold.
3. Run `for o in agree abandon revise; do post '{"op": "'$o'"}'; done`: each answer is 400, with "malformed" holding "change.proposal" at "at", as `IO-191 §proposal: A revision as sent to the service`, `IO-192 §proposal: An agreement or an abandonment as sent to the service` and `IO-190 §malformed: The service's answer to a record change` give. Then `b=$(trf book.org); post '{"op": "agree", "proposal": "'$b'", "dry_run": true}'; post '{"op": "abandon", "proposal": "'$b'", "dry_run": true}'; post '{"op": "revise", "proposal": "'$b'", "title": "Return a book on its day", "dry_run": true}'`: each answer is 200, of a version and "dry_run" true and no other member, as `IO-190 §dry_run: The service's answer to a record change` gives, and `db proposal $(trf book.org)` still shows the proposal open, with its three records, nothing having been written.
4. Run `db --json revise $S/f/change.org; db --json abandon $(trf book.org)`: each is answered with status 0, as `IO-182 §0: Exit statuses and streams of recs-db` gives, and with one JSON object of version, proposal, title, ids and abandoned, and no attention, as `IO-190 §version, §proposal, §title, §ids, §abandoned, §attention: The service's answer to a record change` give. In the first the title is "Return a book on its day", ids holds `?day` alone, with the identifier drawn for it, and abandoned holds `A returned book is whole` alone, by its identifier and title; in the second the title is the same, ids is empty, and abandoned holds the three records the proposal then proposed, `Return a book`, `A returned book is clean` and `A book is returned by its day`.
5. Run `db check citations; stops; db propose $S/f/stop.org; db --json accept $(trf stop.org); db check citations`: the first says `Every standing record cites only standing records.`, with status 0, as `UI-149 §3: The reply that lists each edge to a record that no longer stands` gives. The agreement's answer holds in attention both retired records, each Retired, with `Renew a loan` under its records, section null for `A late book is fined` and "2" for `A loan renews twice`, and no proposal, as `IO-190 §attention: The service's answer to a record change` gives. The last lists two lines and no other, the edge the whole record holds first, each identifier the one `drawn` gives: `UC-1: Renew a loan, cites BR-2: A late book is fined (Retired)`, then `UC-1: Renew a loan, at 2, cites BR-1 §1: A loan renews twice (Retired)`, as `UI-149 §1, §2: The reply that lists each edge to a record that no longer stands` give, on standard output, with status 1, a check that finds something, as `IO-182 §1: Exit statuses and streams of recs-db` gives.
6. Run `F=$W/docs/records-service.place; echo $P >$F; call projection UC`: with no `--service`, recs-db asks at the place the file holds, and `Renew a loan` is shown, so that an answer below would show that a place was asked. Then `call --service 127.0.0.1:4900 projection UC; call --service '' projection UC; chmod 000 $F; call projection UC; db projection UC; chmod 644 $F; cat $F; rm $F`: the first says `cannot reach the service: --service does not name a place: 127.0.0.1:4900` and the second `cannot reach the service: --service does not name a place: it is empty`, as `BR-266 §3: --service names the service's place for one call of recs-db` and `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails` give; the third says `cannot reach the service: `, the path of the file, and `: permission denied`, as `UI-146 §5: The reply recs-db gives when the service cannot be reached or fails` gives. Each of the three is one line on standard error, with nothing on standard output and status 3, as `IO-182 §3: Exit statuses and streams of recs-db` gives. The fourth shows `Renew a loan` with status 0, the file not being read where `--service` names the place, as the Rule of `BR-266: --service names the service's place for one call of recs-db` gives, and the file still holds `http://127.0.0.1:4900`. Fails where a value out of the form of a place is asked at, or is said to be a place that cannot be reached.

The service where its relate answers no connection

7. Run `deaf; start; ended; left; real; start; db projection UC; stop`: the first start fails, as `UC-242 §4a1: Start the records service` gives, and ends by itself, with status 1, as `IO-185 §1: Exit status and stream of a start that fails` gives. Under `err:` is one line and no other, `the service did not start: ` and why, as `UI-143: The reply the service gives when a start fails` gives: the why is whole, not the opening of a longer text that breaks off, as one ending in a colon does; under `out:` is nothing. The second start answers with `Renew a loan`, nothing that the first started holding the records store, as `BR-256: However the service ends, nothing it started still holds its records store` gives. Then run `start; deaf; kill -KILL $(serve); ended; left; real; start; db projection UC; stop`: the running service ends by itself, as `BR-263: A running service that cannot come back ends, and says why` gives, with status 1, as `IO-189 §1: Exit status and stream of a running service that cannot come back` gives; under `err:` is one line and no other, `the service ended: ` and why, whole in the same way, as `UI-145: The reply a running service gives when it cannot come back` gives, and under `out:` is nothing; the last start answers with `Renew a loan`. Fails where the service runs on, where the line breaks off before the why is said, or where one reply is given for the other.

What the code cites

8. Run `git -C $W grep -nwE 'UC-194|UC-198|UC-236|BR-260|UI-131|UI-132|UI-144|IO-159|DD-56|DD-62' -- service recs_db README.md`: no comment is shown, and no line of README.md, as each of these records is superseded and the reification is brought in line with the change, as `ADR-182 §Consequences: A comment in code or a test is a citation and nothing else` gives. Then `git -C $W grep -hE '^ *(#|//) (UC-243|UC-246|UC-247|BR-264|BR-265|BR-266|UI-146|UI-147|UI-148|UI-149|IO-190|IO-191|IO-192|DD-64|DD-65)\b' -- service recs_db | sed -E 's/^ *(#|\/\/) //; s/^([A-Z]+-[0-9]+)( §[^:]*)?: /\1: /' | sort -u`: each line is one of `UC-243: Send a proposal`, `UC-246: Agree to a proposal`, `UC-247: Abandon a proposal`, `BR-264: A record change names only what the records store holds`, `BR-265: An identifier takes the place of a handle only inside an edge`, `BR-266: --service names the service's place for one call of recs-db`, `UI-146: The reply recs-db gives when the service cannot be reached or fails`, `UI-147: The reply that lists a record's edges`, `UI-148: The reply that lists the records with an edge to a record`, `UI-149: The reply that lists each edge to a record that no longer stands`, `IO-190: The service's answer to a record change`, `IO-191: A revision as sent to the service`, `IO-192: An agreement or an abandonment as sent to the service`, `DD-64: Proposal` and `DD-65: Retirement`, and nothing more, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` gives. Fails where a citation of a superseded record is left, or one names its successor by another title.
