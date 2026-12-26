# User story 1 of epic 1: a service that does not know what recs-db asks has failed

Each check runs on a service, a records store, a home folder and a network of its own, as `BR-247 §1: Reification checks run on a records store of their own` gives for the records store; none reaches the system's own service at 127.0.0.1:4790.

## Set-up

Run the set-up of `docs/trf/2026-12-26T17:19:01.966726261Z/epic-1-story-1-checks.md` anew, with bash and with `REV` the revision checked; it went well where its last line names the five copies. Then run this in the same shell, once, and the checks after it, in their order. It needs python3 and procps too. Where it says STOP, run nothing more but the end.

It makes three more things:

- `$S/old`: a git worktree of the clone at 21746808, whose service does not know `check copy`; `started_old` starts that service in place of the one of `REV`.
- `answers STATUS TEXT`: starts, in place of the service, a script that answers every request with that HTTP status and `{"error":"TEXT"}`, the word PATH in TEXT giving way to the path asked for, and that writes each answer it gave to `$S/answered`; `unanswers` ends it.
- `same COMMAND...`: calls recs-db without `--json` and then with it, and prints what `shown` prints of the first, and whether the second wrote the same to each stream with the same exit status.

```bash
git -C $W worktree add -q --detach $S/old 21746808 && rm -rf "${S:?}/old/records/store" && cp -a $R/service/deps $S/old/service/deps && (cd $S/old/service && in_ns mix compile >$S/old.log 2>&1) || echo "STOP: the older service is not built"
# started_old STORE: the service of 21746808 runs on a records store as $S/at/STORE; recs-db stays the one of REV
started_old() { stop; copy none; STORE=$S/store; rm -rf "${S:?}/store"; cp -a $S/at/$1 $S/store; local new=$W; W=$S/old; start; W=$new; }
cat >$S/answers.py <<'EOF'
import http.server, sys
status, text, log = int(sys.argv[1]), sys.argv[2], sys.argv[3]
class Answer(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.rfile.read(int(self.headers.get("Content-Length") or 0))
        body = ('{"error":"%s"}' % text.replace("PATH", self.path.split("?")[0])).encode()
        with open(log, "ab") as f: f.write(body + b"\n")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    do_POST = do_GET
    def log_message(self, *a): pass
http.server.HTTPServer(("127.0.0.1", 4900), Answer).serve_forever()
EOF
answers() { stop; in_ns sh -c 'echo $$ >'$S'/answers.pid; exec /usr/bin/python3 -I "$@"' sh $S/answers.py "$1" "$2" $S/answered </dev/null >$S/answers.log 2>&1 &
  for i in $(seq 20); do in_ns curl -s -m 2 -o /dev/null $P/ && break; sleep 0.5; done; stop; }
unanswers() { kill $(cat $S/answers.pid); sleep 1; }
same() { shown db "$@" | tee $S/first; shown db --json "$@" >$S/second; cmp -s $S/first $S/second && echo "the same under --json" || { echo "OTHER under --json:"; cat $S/second; }; }
# relates: the process ids of the relate serve the service of the checks started
relates() { local p; for p in $(pgrep -P $1); do [ "$(cat /proc/$p/comm)" = relate ] && echo $p; relates $p; done; }

cat >$S/due.org <<'EOF'
#+TITLE: Name the due date
#+SOURCE_RECORD: ?due

* ?due Due date
:PROPERTIES:
:KIND: UL
:BELONGS_TO: BC-1
:END:
The day a loan is to be returned.
EOF
cat >$S/loan-2.org <<'EOF'
#+TITLE: A loan has a borrower and a book
#+SOURCE_RECORD: ?loan

* ?loan Loan
:PROPERTIES:
:KIND: UL
:BELONGS_TO: BC-1
:SUPERSEDES: UL-1
:END:
A book lent to one borrower.
EOF
printf '#+REVISES: TRF-2\n#+TITLE: Renew a loan twice\n' >$S/twice.org
```

Once every check is run, or at a STOP, run the end that the other file's set-up gives.

## Checks

Each check reads what `shown` prints: the exit status, then each line of standard output after `out: ` and of standard error after `err: `, with `$` at its end.

1. Run `started_old accepted; copy accepted; same check copy; same show UL-1 | head -n 3`: a copy is there to check, and the service does not know `check copy`, so it has failed. For `check copy`, standard error holds one line, which opens `the service answered 404: ` and goes on with the service's answer, as `UI-151: The reply recs-db gives when the service cannot be reached or fails` gives; standard output holds nothing, and the exit status is 3, as `IO-182 §3: Exit statuses and streams of recs-db` gives; and it prints `the same under --json`, as both say. `show UL-1`, which that service knows, opens with status 0 and `out: UL-1: Loan$`, as `IO-182 §0: Exit statuses and streams of recs-db` gives.
2. Run the block, which takes about half a minute, as it calls recs-db some fifty times. The script answers whatever it is asked that it does not know it, and each command recs-db reads that asks the service is called, without `--json` and with it. It prints `yes` for each and `NO` for none: standard error holds the one line `the service answered 404: ` and the answer the script gave, as it gave it, standard output nothing, and the exit status is 3, the same with `--json`, as `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db` give.

    ```bash
    answers 404 "nothing at PATH"; copy accepted
    failed() { # failed STATUS COMMAND...: whether recs-db says the service failed, as it answered
      local status=$1 json code; shift
      for json in "" --json; do
        : >$S/answered; db $json "$@" >$S/out 2>$S/err; code=$?
        if [ $code = 3 ] && [ ! -s $S/out ] && [ -s $S/answered ] && [ "$(cat $S/err)" = "the service answered $status: $(tail -n 1 $S/answered)" ]; then echo "yes: $json $*"
        else echo "NO: $json $*: status $code"; sed 's/^/out: /' $S/out; sed 's/^/err: /' $S/err; fi
      done; }
    while read -r line; do failed 404 $line </dev/null; done <<EOF
    show UL-1
    show UL-1 --as-of 2026-12-26T00:00:00Z
    search loan
    uses UC-1
    cites UC-1
    cited-by UL-1
    lineage UL-1
    projection UL
    projection UL --proposed
    context UC-1
    since 2026-12-26T00:00:00Z
    proposals
    proposal TRF-2
    proposal TRF-2 --file $S/review.org
    propose $S/due.org
    propose $S/due.org --dry-run
    supersede $S/loan-2.org
    revise $S/twice.org
    accept TRF-2
    abandon TRF-2
    check form $S/due.org
    check citations
    check copy
    EOF
    failed 404 read "MATCH (n) RETURN count(n)"
    failed 404 retire UL-1 --reason "No loan is made." --title "Retire the loan"
    ls $S/review.org
    unanswers
    ```

    `ls` finds no `$S/review.org`, as the service gave no proposal to write.
3. Run `answers 503 timeout; copy accepted; same show UL-1; same check copy; unanswers`: each time standard error holds the one line `the service answered 503: {"error":"timeout"}`, standard output nothing, the exit status is 3, and it prints `the same under --json`, as `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db` give.
4. Run the block. The service knows what recs-db asks, and holds no UL-99, no UC-99 and no TRF-99: that is an answer, not a service that failed. Each time the exit status is 1, standard error holds nothing, and standard output holds the answer, with `--json` as without, as `IO-182 §1: Exit statuses and streams of recs-db` gives; for `show`, `uses`, `cites`, `cited-by` and `lineage`, it is, without `--json`, the one line `no record UL-99`, as `UI-119 §4: The reply that shows a record`, `UI-147 §4: The reply that lists a record's edges`, `UI-148 §6: The reply that lists the records with an edge to a record` and `UI-117 §3: The reply that lists the records a record supersedes and its successors` give. It does so on the service of `REV`, then on the older one.

    ```bash
    for service in given started_old; do
      echo "== $service"; $service accepted none
      while read -r line; do
        for json in "" --json; do echo "-- $json $line"; shown db $json $line; done </dev/null
      done <<EOF
    show UL-99
    uses UL-99
    cites UL-99
    cited-by UL-99
    lineage UL-99
    context UC-99
    proposal TRF-99
    accept TRF-99
    abandon TRF-99
    EOF
    done
    ```

5. Run the block, which takes about a minute, as the service waits some 15 seconds for its records store before it gives up. The records store does not answer, and the copy, as `relate clone` made it, can be read. Between the two lines of `==`, each time standard error holds one line, which opens `the service answered ` and an HTTP status of 500 or more, and goes on with the service's answer, as it gave it, which may be empty; standard output holds nothing, so that nothing says `The copy at records/store cannot be read`; the exit status is 3; and it prints `the same under --json`, as `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db` give, and as `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks` is of a copy that cannot be read, which this one can. Once the records store answers again, the same call gives the one line `The copy at records/store holds no record change the records store lacks.` on standard output, with exit status 0, as `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks` gives.

    ```bash
    given accepted accepted
    held=$(relates $(cat $S/service.pid)); echo "relate serve: $held"
    [ "$(echo $held | wc -w)" = 1 ] && kill -STOP $held || echo "NO: not one relate serve, so the check was not run"
    echo "== the records store does not answer"; same check copy; same show UL-1
    kill -CONT $held; sleep 5
    echo "== it answers again"; shown db check copy
    ```
