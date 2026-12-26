Set-up, once for the file; its commands are for bash, and the four spaces before each line of a block are no part of it. `REV` is the revision checked: the one the user story ends at, or the merged revision once the change is merged. The service of the checks is built in a clone `$W` at `REV`, and runs on a records store of its own, empty at first, as `BR-247 §1: Reification checks run on a records store of their own` gives, with a home of its own, in a network namespace of its own, so that no call of a check can reach the system's own service, whatever place it asks at. `db` gives recs-db the place of the service of the checks; `bare` gives it only what the check says, as its checks are of the value of `--service` or of `$F`, the file that names the service's place, and is run in the same namespace and clone. Where the set-up says STOP, run nothing more, but the end.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
    S=$(realpath "$(mktemp -d)"); W=$S/w; P=http://127.0.0.1:4900; F=$W/docs/records-service.place; mkdir "$S/home" "$S/tmp" "$S/empty"
    git clone -q --no-checkout $R $W && git -C $W checkout -q --detach $(git -C $R rev-parse $REV) && cp -a $R/service/deps $W/service/deps && mv $W/records/store $S/not-used
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home TMPDIR=$S/tmp PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_STORE=$S/store RECS_PLACE=$P "$@"; }
    [ -n "$(in_ns readlink /proc/self/ns/net)" ] && [ "$(in_ns readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && in_ns ip -br addr show lo && echo "a network namespace of its own" || echo "STOP: run nothing more"
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    # db: recs-db, asking the service of the checks; its standard output goes through a pipe, so that it comes in its place in a file too
    db() { (cd $W/recs_db && in_ns timeout 60 ./recs-db --service $P "$@" </dev/null) | cat; return ${PIPESTATUS[0]}; }
    # bare: recs-db with only the --service a check gives it, or none; then its exit status, and its standard error, each line end shown as $
    bare() { (cd $W/recs_db && in_ns env -u RECS_PLACE timeout 60 ./recs-db "$@" </dev/null 2>$S/err) | cat; echo "status ${PIPESTATUS[0]}"; echo "err: $(cat -A $S/err)"; }
    # send: sends one object to the service of the checks, as recs-db does, then shows the HTTP status
    send() { in_ns curl -s -m 60 -w '\n%{http_code}\n' -H 'content-type: application/json' -d "$1" $P/changes; }
    # start: starts the service, and waits until its log says that it answers, or it has ended
    start() { rm -f $S/status; : >$S/log
      (cd $W/service; in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/log 2>&1; echo $? >$S/status) &
      for i in $(seq 60); do /usr/bin/grep -q 'Running RecsService.Web' $S/log && break; [ -e $S/status ] && break; sleep 1; done; sleep 1; [ ! -e $S/status ] || { echo "the service did not start"; cat $S/log; }; }
    # stop: stops the service, where it runs, and waits until it has ended
    stop() { [ -e $S/status ] || kill $(cat $S/service.pid); for i in $(seq 60); do [ -e $S/status ] && break; sleep 1; done; }
    # listen PORT: another program answers at that port, and $S/PORT.log gets a line for each request; unlisten PORT ends it
    listen() { in_ns sh -c 'echo $$ >'$S/$1'.pid; exec /usr/bin/python3 -u -m http.server '$1' --bind 127.0.0.1 --directory '$S'/empty' </dev/null >$S/$1.log 2>&1 &
      for i in $(seq 100); do in_ns ss -ltnH "sport = :$1" | /usr/bin/grep -q . && break; sleep 0.1; done; }
    unlisten() { kill $(cat $S/$1.pid); rm -f $S/$1.pid; sleep 1; }
    # asked PORT: how many requests that program got
    asked() { echo "asked at $1: $(/usr/bin/grep -c HTTP/ $S/$1.log)"; }
    cat >$S/loan.org <<'EOF'
    #+TITLE: Define a loan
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

    * ?loan-end Due date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :USES: ?loan
    :END:
    The day a book on [[?loan][loan]] is due back, see ?loan and ?loan-end.

    * ?days A loan lasts 14 days
    :PROPERTIES:
    :KIND: BR
    :END:
    Rule: A book is due back 14 days after it was lent.

    * ?twice A loan renews twice
    :PROPERTIES:
    :KIND: BR
    :CITES: ?days
    :END:
    Rule: A book lent as [[?days]] gives is renewed twice, whatever ?days gives.

    1. The one where a borrower renews a third time
    Given a borrower renewed twice
    When the borrower renews again
    Then the library refuses

    #+begin_example
    The block names [[?days]] and ?twice.
    #+end_example

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :USES: ?loan-end from 2; ?loan from 1
    :CITES: ?twice §1 from 2; ?days from 2; ?twice from 2; ?days
    :END:
    ** Primary actor
    Borrower

    ** Scope
    The lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower asks to renew a [[?loan][loan]].
    2. The library moves the [[?loan-end][due date]], as [[?days]], [[?twice]] and [[?twice §1]] give.
    EOF
    for n in 21 28; do cat >$S/days-$n.org <<EOF
    #+TITLE: Lend for $n days
    #+SOURCE_RECORD: ?longer

    * ?longer A loan lasts $n days
    :PROPERTIES:
    :KIND: BR
    :SUPERSEDES: BR-1
    :END:
    Rule: A book is due back $n days after it was lent.

    * Move BR-2 A loan renews twice
    :PROPERTIES:
    :CITES: BR-1 to ?longer
    :END:

    * Move UC-1 Renew a loan
    :PROPERTIES:
    :CITES: BR-1 to ?longer; BR-1 from 2 to ?longer
    :END:
    EOF
    done
    for n in four three; do cat >$S/renew-$n.org <<EOF
    #+TITLE: Renew $n times
    #+SOURCE_RECORD: ?more

    * ?more A loan renews $n times
    :PROPERTIES:
    :KIND: BR
    :SUPERSEDES: BR-2
    :END:
    Rule: A book is renewed $n times.

    1. The one where a borrower renews once more
    Given a borrower renewed $n times
    When the borrower renews again
    Then the library refuses

    * Move UC-1 Renew a loan
    :PROPERTIES:
    :CITES: BR-2 from 2 to ?more; BR-2 §1 from 2 to ?more §1
    :END:
    EOF
    done
    cat >>$S/renew-three.org <<'EOF'

    * ?note A renewal is noted
    :PROPERTIES:
    :KIND: BR
    :CITES: BR-2
    :END:
    Rule: Each renewal is noted, as it was under [[BR-2]].

    * ?note-all Note a renewal
    :PROPERTIES:
    :KIND: UC
    :CITES: ?note from 1; BR-2 §1 from 1
    :END:
    ** Primary actor
    Borrower

    ** Scope
    The lending library

    ** Level
    User goal

    ** Main success scenario
    1. The library notes the renewal, as [[?note]] and [[BR-2 §1]] give.
    EOF
    for n in Renewal Reservation; do cat >$S/$n.org <<EOF
    #+TITLE: Define a ${n,}
    #+SOURCE_RECORD: ?word

    * ?word $n
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-1
    :END:
    A borrower's claim on a book.

    * ?ask Ask for a ${n,}
    :PROPERTIES:
    :KIND: UC
    :USES: ?word
    :END:
    ** Primary actor
    Borrower

    ** Scope
    The lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower asks for a [[?word][${n,}]].
    EOF
    done
    printf '#+REVISES: TRF-8\n\n* UL-99 Late\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: BC-1\n:END:\nPast its last day.\n' >$S/replace.org
    printf '#+REVISES: TRF-8\n\n* Remove UL-99\n' >$S/remove.org
    start; db propose $S/loan.org; db accept TRF-1

Its last lines say that TRF-1: Define a loan was proposed, then accepted. Run the checks in their order, each once, in the shell of the set-up; the identifiers they give are those drawn in that order. Where a proposal a check makes is refused, or gets another identifier, the check cannot be run.

At the end, and wherever the checks are given up: `for p in 4800 4900; do [ -e $S/$p.pid ] && kill $(cat $S/$p.pid) 2>/dev/null; done; stop; cd /; kill $(cat $S/ns.pid); sleep 1`; `pgrep -af "$S"` shows nothing; `rm -rf "${S:?}"`.

1. Run `listen 4800; echo http://127.0.0.1:4800 >$F; bare --service $P show UL-1; cat $F; asked 4800`: recs-db shows `UL-1: Loan`, which the service at `http://127.0.0.1:4900` holds, with status 0; the file still holds `http://127.0.0.1:4800`, and 0 requests were made there, as `BR-266 §1: --service names the service's place for one call of recs-db` gives.
2. Run `bare show UL-1 >/dev/null; asked 4800; unlisten 4800; bare show UL-1; cat $F`, with no `--service` after the call of check 1: a request was made at `http://127.0.0.1:4800`, the place the file holds, so the count is 1 or more; then, once nothing answers there, the reply is `cannot reach the service at http://127.0.0.1:4800: connection refused`, as `UI-146 §1: The reply recs-db gives when the service cannot be reached or fails` gives, with status 3, and the file is as it was, as `BR-266 §2: --service names the service's place for one call of recs-db` gives.
3. Run `chmod 000 $F; bare show UL-1; bare --json show UL-1; bare --service $P show UL-1 | head -n 1; rm -f $F; mkdir $F; bare show UL-1; bare --service $P show UL-1 | head -n 1; rmdir $F; echo nonsense >$F; bare --service $P show UL-1 | head -n 1; rm -f $F`: with no `--service`, the reply on standard error is `cannot reach the service: `, the path of `$F`, `: ` and why, as the system says it, `permission denied`, and the same under `--json`; then, where a folder is in the file's stead, the same with that why; each on one line, with status 3 and nothing on standard output, as `UI-146 §5: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db` give. With `--service`, `UL-1: Loan` is shown each of the three times, the file not being read, as the Rule of `BR-266: --service names the service's place for one call of recs-db` gives.
4. Run `stop; listen 4800; listen 4900; echo http://127.0.0.1:4800 >$F; bare --service 127.0.0.1:4900 show UL-1; asked 4800; asked 4900; cat $F; bare --service http://127.0.0.1:4900 show UL-1 >/dev/null; asked 4900`: standard error is one line, `cannot reach the service: --service does not name a place: 127.0.0.1:4900`, as `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails` gives, with status 3 and nothing on standard output; 0 requests were made at either place, and the file is as it was, as `BR-266 §3: --service names the service's place for one call of recs-db` gives. The last count is 1 or more, which shows that a request at that place would have been counted.
5. Run `rm -f $F; was=$(asked 4900); for v in http://127.0.0.1 http://127.0.0.1: http://127.0.0.1:4900/ http://127.0.0.1:4900/x 'http://127.0.0.1:4900 ' ' http://127.0.0.1:4900' https://127.0.0.1:4900 http://127.0.0.1:0 http://127.0.0.1:65536 http://127.0.0.1:490000 http://127.0.0.1:49a http://ola@127.0.0.1:4900 http://a_b:4900 http://:4900 'http://[::1]:4900' ' '; do bare --service "$v" show UL-1; done; echo "$was, then $(asked 4900)"`: each of the sixteen values is out of the form of a place `IO-187 §host, §port: The file that names the service's place` gives, so each reply is one line on standard error, `cannot reach the service: --service does not name a place: ` and the value as it was given, its spaces included, with status 3 and nothing on standard output, as `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails` gives; the two counts are the same, no service having been asked.
6. Run `was=$(asked 4900); bare --service '' show UL-1; bare --json --service '' show UL-1; bare --json --service 127.0.0.1:4900 check citations; cp $S/Renewal.org $S/sent.org; bare --service 127.0.0.1:4900 propose $S/sent.org; cmp $S/Renewal.org $S/sent.org && echo "the file is as it was"; echo "$was, then $(asked 4900)"`: the first two replies are `cannot reach the service: --service does not name a place: it is empty`, the same under `--json`, and the next two `cannot reach the service: --service does not name a place: 127.0.0.1:4900`, whatever recs-db is asked for, each on standard error with status 3, as `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails` gives; the file is as it was, and the two counts are the same.
7. Run `unlisten 4800; unlisten 4900; bare --service http://127.0.0.1:1 show UL-1; bare --service http://127.0.0.1:65535 show UL-1; start; bare --service http://localhost:4900 show UL-1 | head -n 1`: the first two values are in the form of a place, their ports the first and the last `IO-187 §port: The file that names the service's place` gives, so recs-db asks there, and says `cannot reach the service at http://127.0.0.1:1: connection refused`, and the same of `http://127.0.0.1:65535`, as `UI-146 §1: The reply recs-db gives when the service cannot be reached or fails` gives, and not that `--service` does not name a place; the third, whose host is a name, shows `UL-1: Loan`.
8. Run `db show UL-2; db show BR-2; db show UC-1`: in the text of UL-2, ?loan inside double brackets is now `[[UL-1][loan]]`, with the word loan, as `BR-265 §1: An identifier takes the place of a handle only inside an edge` gives, and `see ?loan and ?loan-end` is as it was written, as `BR-265 §2: An identifier takes the place of a handle only inside an edge` gives; in the text of BR-2 the rule names BR-1 inside double brackets and still says `whatever ?days gives`, and the block still reads `The block names [[?days]] and ?twice.`, as the Rule of `BR-265: An identifier takes the place of a handle only inside an edge` gives; in the text of UC-1, step 1 names UL-1 with the word loan, and step 2 names UL-2 with the words due date, BR-1, BR-2 and BR-2 §1, with no handle left.
9. Run `db cites UC-1; db cites BC-1; db cites UL-99; db cited-by BR-1; db cited-by BR-2; db uses UL-1; db cited-by UC-1; db uses UC-1; db cited-by UC-1 --all`: the edges of UC-1 are `cites BR-1: A loan lasts 14 days`, `1 uses UL-1: Loan`, `2 uses UL-2: Due date`, `2 cites BR-1: A loan lasts 14 days`, `2 cites BR-2: A loan renews twice` and `2 cites BR-2 §1: A loan renews twice`, in that order; then `BC-1: Lending has no edges.` and `no record UL-99`, as `UI-147 §1, §3, §4: The reply that lists a record's edges` gives. Then, as `UI-148 §1, §3, §4, §5: The reply that lists the records with an edge to a record` gives: `UC-1: Renew a loan`, `UC-1: Renew a loan, at 2` and `BR-2: A loan renews twice`; `UC-1: Renew a loan, at 2` and `UC-1: Renew a loan, at 2, cites §1`; `UL-2: Due date` and `UC-1: Renew a loan, at 1`; `No standing record has an edge to UC-1: Renew a loan.`; `No standing record uses UC-1: Renew a loan.`; `No record has an edge to UC-1: Renew a loan.`
10. Run `db check citations; echo $?; db propose $S/days-21.org; db propose $S/days-28.org; db retire BR-1 --reason "The library sets each length by the book." --title "Stop the 14 days"; db accept TRF-4 >/dev/null; db check citations; echo $?; db abandon TRF-2; db check citations; echo $?; db abandon TRF-3; db check citations; echo $?`: first `Every standing record cites only standing records.`, as `UI-149 §3: The reply that lists each edge to a record that no longer stands` gives, and 0. Then, three times the same, three lines and 1: `UC-1: Renew a loan, cites BR-1: A loan lasts 14 days (Retired)`, `UC-1: Renew a loan, at 2, cites BR-1: A loan lasts 14 days (Retired)` and `BR-2: A loan renews twice, cites BR-1: A loan lasts 14 days (Retired)`, as `UI-149 §1, §2: The reply that lists each edge to a record that no longer stands` gives. No line says `superseded by`: BR-3 and BR-4 were to supersede BR-1, and are first only proposed, then the one abandoned, then both, and a record is superseded once it is withdrawn and replaced, as `UL-136: Superseded` (Record management) gives.
11. Run `db propose $S/renew-four.org; db propose $S/renew-three.org; db accept TRF-6 >/dev/null; db check citations; db abandon TRF-5; db check citations`: BR-5, of TRF-5, and BR-6, of TRF-6, would each supersede BR-2, and only BR-6 is accepted. Each time, the lines of UC-2 and BR-7 are `UC-2: Note a renewal, at 1, cites BR-2 §1: A loan renews twice (Superseded; superseded by BR-6)` and `BR-7: A renewal is noted, cites BR-2: A loan renews twice (Superseded; superseded by BR-6)`, in that order and after those of UC-1, as `UI-149 §1: The reply that lists each edge to a record that no longer stands` gives; BR-5, first only proposed and then abandoned, is in no line. The lines of UC-1 are the two of check 10, and no line begins with BR-2, which no longer stands. A line that begins with BR-6 is no matter of this check.
12. Run `db retire BR-6 --reason "The library sets no limit." --title "Stop the limit"; db accept TRF-7 >/dev/null; db check citations`: the lines of UC-2 and BR-7 still end `(Superseded; superseded by BR-6)`, as BR-6 was accepted in the stead of BR-2 before it was retired, and among the lines of UC-1, after that of its step 2 to BR-1, are now `UC-1: Renew a loan, at 2, cites BR-6: A loan renews three times (Retired)` and `UC-1: Renew a loan, at 2, cites BR-6 §1: A loan renews three times (Retired)`, with nothing after `Retired`, as `UI-149 §2: The reply that lists each edge to a record that no longer stands` gives.
13. Run `db propose $S/Renewal.org; db proposal TRF-8 >$S/was; db accept TRF-99; echo $?; db abandon TRF-99; echo $?; db revise $S/replace.org; echo $?; db revise $S/remove.org; echo $?; db proposal TRF-8 | cmp - $S/was && echo "as it was"; send '{"op": "agree", "proposal": "TRF-99", "dry_run": false}'; send '{"op": "abandon", "proposal": "TRF-99", "dry_run": false}'; send '{"op": "revise", "proposal": "TRF-99", "title": "Define a claim"}'; send '{"op": "revise", "proposal": "TRF-8", "remove": ["UL-99"]}'; db proposals`: each of the four calls of recs-db is refused, with 1, the first two naming TRF-99 and the next two UL-99, and TRF-8 is as it was, as `BR-264 §2, §3, §4: A record change names only what the records store holds` gives; each of the four objects sent is answered 409 with an object of `refused`, a row of which holds TRF-99, or UL-99 for the last, as `IO-190 §refused: The service's answer to a record change` gives; `TRF-8: Define a renewal, for UL-3: Renewal (proposes 2, retires 0)` is the one open proposal.
14. Run `db propose $S/Reservation.org; send '{"op": "agree"}'; send '{"op": "revise", "title": "Define a claim"}'; send '{"op": "agree", "proposal": "TRF-8", "dry_run": true}'; send '{"op": "revise", "proposal": "TRF-8", "title": "Define a claim", "dry_run": true}'; db proposals; send '{"op": "revise", "proposal": "TRF-8", "title": "Define a claim"}'; send '{"op": "agree", "proposal": "TRF-8", "dry_run": false}'; send '{"op": "abandon", "proposal": "TRF-9", "dry_run": false}'; db proposals`: the first two answers are 400, `malformed` with `at` `change.proposal`, as `IO-192 §proposal: An agreement or an abandonment as sent to the service` and `IO-191 §proposal: A revision as sent to the service` give; the next two are 200 with a `version` and `"dry_run": true` and no other member, and both proposals are still open, TRF-8 titled Define a renewal, as `IO-190 §dry_run: The service's answer to a record change` gives. Then three answers of 200, each with its `version`, `proposal`, `title` and empty `ids`: TRF-8 revised, titled Define a claim, with empty `abandoned`; TRF-8 agreed to, as `BR-264 §1: A record change names only what the records store holds` gives, titled Define a claim, with empty `abandoned` and, alone of the three, `attention`, which is empty; TRF-9 abandoned, titled Define a reservation, with `abandoned` holding UL-4, Reservation, and UC-4, Ask for a reservation, each by `id` and `title`, as `IO-190 §proposal, §title, §ids, §abandoned, §attention: The service's answer to a record change` gives. Then `No open proposals.`
15. Run `send '{"op": "propose", "title": " \n ", "source": "UL-1", "retires": [{"id": "UL-1", "reason": "No book is lent."}]}'; send '{"op": "propose", "title": "Stop lending", "source": "UL-1", "retires": [{"id": "UL-1", "reason": " \n "}]}'; send '{"op": "propose", "title": "Stop lending", "source": "UL-2", "retires": [{"id": "UL-1", "reason": "No book is lent."}]}'; db proposals; db show UL-1 | head -n 2`: no answer is 200; the first refuses a title of only spaces and line ends, and the third a source record the proposal does not retire, as `DD-64 §v1, §v8: Proposal` gives, and the second a reason of only spaces and line ends, as `DD-65 §v1: Retirement` gives. There is no open proposal, and UL-1 is accepted as it was.
