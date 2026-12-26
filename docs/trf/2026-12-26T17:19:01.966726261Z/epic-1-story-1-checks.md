# User story 1 of epic 1: recs-db says whether the copy at records/store holds a record change the records store lacks

Each check runs on a service, a records store, a home folder and a network of its own, as `BR-247 §1: Reification checks run on a records store of their own` gives for the records store; none reaches the system's own service at 127.0.0.1:4790.

## Set-up

Run this once with bash, and run the checks in the same shell, in their order. `REV` is the revision checked. It needs git, asdf's Erlang and Elixir, curl, util-linux, iproute2 and jq. Where it says STOP, run nothing more but the end.

It builds the service and recs-db in a clone `$W` at `REV`, which holds no copy at first, then makes, in `$S/at/`, five copies of one records store, each with `relate clone` while the service runs, as `ADR-203 §Decision: Copy the records store with relate clone while the service runs` gives:

- `agreed`: `UL-1: Loan` stands, and nothing is proposed.
- `proposed`: every record change of `agreed`, and the one that made `TRF-2: Renew a loan`.
- `revised`: every record change of `proposed`, and the one that revised TRF-2, now `TRF-2: Renew a loan once`.
- `accepted`: every record change of `revised`, and the one in which TRF-2 was accepted, so that `UC-2: Renew a loan` stands.
- `abandoned`: every record change of `revised`, and the one in which TRF-2 was abandoned.

```bash
R=/home/stag/src/workbench/recs-files-relatedb; REV=<revision>; unset HISTFILE
S=$(realpath "$(mktemp -d)"); W=$S/w; P=http://127.0.0.1:4900; STORE=$S/store; mkdir "$S/home" "$S/tmp" "$S/at"
git clone -q --no-checkout $R $W && git -C $W checkout -q --detach $(git -C $R rev-parse $REV) && cp -a $R/service/deps $W/service/deps && rm -rf "${W:?}/records/store"
E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns.pid; sleep 1
in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home XDG_CONFIG_HOME=$S/home/.config TMPDIR=$S/tmp PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_STORE=$STORE RECS_PLACE=$P "$@"; }
[ -n "$(in_ns readlink /proc/self/ns/net)" ] && [ "$(in_ns readlink /proc/self/ns/net)" != "$(readlink /proc/self/ns/net)" ] && echo "a network of its own" || echo "STOP: run nothing more"
(cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build) || echo "STOP: not built"
# db: recs-db, run in the git worktree $AT, asking the service of the checks
AT=$W
db() { (cd $AT && in_ns timeout 120 $W/recs_db/recs-db --service $P "$@" </dev/null); }
# shown: what a call of recs-db wrote to each stream, each line end shown as $, and its exit status
shown() { "$@" >$S/out 2>$S/err; echo "status $?"; sed 's/$/$/; s/^/out: /' $S/out; sed 's/$/$/; s/^/err: /' $S/err; }
# start: starts the service in $W, and waits until it answers or has ended; stop: stops it, and waits until it has ended
start() { rm -f $S/status
  (cd $W/service; in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/log 2>&1; echo $? >$S/status) &
  for i in $(seq 120); do [ -e $S/status ] && break; in_ns curl -sf -m 5 -o /dev/null $P/projections/UL && break; sleep 1; done
  if [ -e $S/status ]; then echo "the service did not start"; cat $S/log; else echo "the service answers"; fi; }
stop() { [ -e $S/status ] || kill $(cat $S/service.pid); for i in $(seq 60); do [ -e $S/status ] && break; sleep 1; done; [ -e $S/status ] || echo "STOP: the service still runs"; }
# keep NAME: copies the records store to $S/at/NAME while the service runs
keep() { in_ns $R/.relate/bin/relate clone $STORE $S/at/$1 >/dev/null && echo "$1 made"; }
# copy NAME: puts $S/at/NAME at records/store in $W, in place of what is there; copy none: leaves nothing there
copy() { rm -rf "${W:?}/records/store"; mkdir -p $W/records; [ $1 = none ] || cp -a $S/at/$1 $W/records/store; }
# given STORE COPY: the service runs on a records store as $S/at/STORE, started while no copy was there; then the copy is as $S/at/COPY
given() { stop; STORE=$S/store; copy none; rm -rf "${S:?}/store"; cp -a $S/at/$1 $S/store; start; copy $2; }

cat >$S/loan.org <<'EOF'
#+TITLE: Lend a book
#+SOURCE_RECORD: ?lend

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

* ?lend Lend a book
:PROPERTIES:
:KIND: UC
:USES: ?loan from 1
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The librarian records a [[?loan][loan]].
EOF
cat >$S/renew.org <<'EOF'
#+TITLE: Renew a loan
#+SOURCE_RECORD: ?renew

* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
:USES: UL-1 from 1
:END:
** Primary actor
Borrower

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The borrower asks to renew a [[UL-1][loan]].
EOF
printf '#+REVISES: TRF-2\n#+TITLE: Renew a loan once\n' >$S/once.org
start
db propose $S/loan.org; db accept TRF-1; keep agreed
db propose $S/renew.org; keep proposed
db revise $S/once.org; keep revised
db accept TRF-2; keep accepted
given revised none; db abandon TRF-2; keep abandoned
ls $S/at
```

The set-up went well where its last line names the five copies. Once every check is run, or at a STOP, end so:

```bash
stop; kill $(cat $S/ns.pid); chmod -R u+w $S; rm -rf "${S:?}"
```

## Checks

Each check reads what `shown` prints: the exit status, then each line of standard output after `out: ` and of standard error after `err: `, with `$` at its end.

1. Run `given revised accepted; shown db check copy`: the copy holds the record change in which TRF-2 was accepted, and the records store lacks it. Standard output holds the one line `The copy at records/store holds a record change the records store lacks.`, as `UI-150: The reply that says whether the copy holds a record change the records store lacks` gives and `UC-257 §8b: Agree to a proposal` names.
2. In what check 1 printed, the exit status is 1 and standard error holds nothing, as a copy that holds such a record change is something the check finds, which `UI-150: The reply that says whether the copy holds a record change the records store lacks` says and `IO-182 §1: Exit statuses and streams of recs-db` gives.
3. Run `given agreed proposed; shown db check copy`: what the records store lacks is the record change that made TRF-2, still open. The answer and the exit status are those of checks 1 and 2, as a record change that makes a proposal is one too, which `BR-249: Starting the records service loses no record change` says, and `UI-150: The reply that says whether the copy holds a record change the records store lacks`.
4. Run `given proposed revised; shown db check copy`: what the records store lacks is the record change that revised TRF-2, which both hold. The answer and the exit status are those of checks 1 and 2, as `BR-249: Starting the records service loses no record change` and `UI-150: The reply that says whether the copy holds a record change the records store lacks` say.
5. Run `given revised abandoned; shown db check copy`: what the records store lacks is the record change that abandoned TRF-2. The answer and the exit status are those of checks 1 and 2, as `BR-249: Starting the records service loses no record change` and `UI-150: The reply that says whether the copy holds a record change the records store lacks` say.
6. Run `given accepted abandoned; shown db check copy`: each holds a record change the other lacks. The answer and the exit status are those of checks 1 and 2, as the copy holds one the records store lacks, whatever it lacks itself, which `UI-150: The reply that says whether the copy holds a record change the records store lacks` says.
7. Run `given accepted revised; shown db check copy`: the records store holds every record change the copy holds, and one it lacks. Standard output holds the one line `The copy at records/store holds no record change the records store lacks.`, standard error nothing, and the exit status is 0, as `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks`, `UC-257 §8: Agree to a proposal` and `IO-182 §0: Exit statuses and streams of recs-db` give.
8. Run `given accepted accepted; shown db check copy`: both hold the same record changes. The answer and the exit status are those of check 7, as `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks` gives.
9. Run `given accepted none; shown db check copy`: standard output holds the one line `There is no copy at records/store.`, standard error nothing, and the exit status is 0, as `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks`, `UC-257 §8a: Agree to a proposal` and `IO-182 §0: Exit statuses and streams of recs-db` give.
10. Run `stop; copy accepted; STORE=$W/records/store; start; shown db check copy`: what is at records/store is the records store the service writes. The answer and the exit status are those of check 9, as `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` gives.
11. Run `given accepted accepted; sed -i '8a <<<<<<< HEAD' $W/records/store/manifest.json; in_ns $R/.relate/bin/relate clone $W/records/store $S/half; shown db check copy`: the copy is as a merge git left half done leaves it, and `relate clone` fails, saying `key must be a string`. Standard output holds one line, which opens `The copy at records/store cannot be read: ` and goes on with why, `key must be a string` in it, as `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks` gives and `UC-257 §8c: Agree to a proposal` names.
12. In what check 11 printed after the words of `relate clone`, the exit status is 1 and standard error holds nothing, as a copy that cannot be read is something the check finds, which `UI-150: The reply that says whether the copy holds a record change the records store lacks` says and `IO-182 §1: Exit statuses and streams of recs-db` gives.
13. Run the block. The service runs in `$W`, where no copy is, and `$S/v` is another git worktree, whose copy holds a record change the records store lacks. recs-db run in `$S/v` answers as at checks 1 and 2, and run in `$W` as at check 9, as the reply is about the git worktree recs-db is run in, which `UI-150: The reply that says whether the copy holds a record change the records store lacks` says.

    ```bash
    given revised none
    git -C $W worktree add -q --detach $S/v && rm -rf "${S:?}/v/records/store" && mkdir -p $S/v/records && cp -a $S/at/accepted $S/v/records/store
    AT=$S/v; shown db check copy
    AT=$W; shown db check copy
    git -C $W worktree remove --force $S/v
    ```

14. Run `given accepted accepted; AT=$W/recs_db; shown db check copy; AT=$W`: recs-db, run in a folder within the git worktree, answers as at check 7, as the copy is the one at records/store in the git worktree it is run in, which `UI-150 §1: The reply that says whether the copy holds a record change the records store lacks` and its first sentence give.
15. Run the block. It goes through the four situations, and calls recs-db in each without `--json` and then with it. Each time, the exit status is the same with `--json` as without, and standard error holds nothing, as `IO-182: Exit statuses and streams of recs-db` says; and standard output holds, with `--json`, one line, either one JSON value, the answer the service gave, or, where the answer is recs-db's own, the very line it holds without, as `IO-179: recs-db's answer under --json` says.

    ```bash
    for one in "revised accepted" "accepted revised" "accepted none" "accepted unreadable"; do
      echo "== $one"
      given ${one/unreadable/accepted}
      [ "${one#* }" != unreadable ] || sed -i '8a <<<<<<< HEAD' $W/records/store/manifest.json
      shown db check copy; cp $S/out $S/plain
      shown db --json check copy
      if [ "$(wc -l <$S/out)" != 1 ]; then echo "NO: not one line"
      elif cmp -s $S/out $S/plain; then echo "yes: the line it holds without --json"
      elif [ "$(jq -s length $S/out 2>/dev/null)" = 1 ]; then echo "yes: one JSON value"
      else echo "NO: neither"; fi
    done
    ```

16. Run `given accepted accepted; stop; shown db check copy; shown db --json check copy`: the service cannot be reached. Both times standard error holds the one line that opens `cannot reach the service at http://127.0.0.1:4900: `, standard output nothing, and the exit status is 3, as `IO-182 §3: Exit statuses and streams of recs-db` and `UI-146 §1: The reply recs-db gives when the service cannot be reached or fails` give.
17. Run `given accepted accepted; shown db check copy records/store`: `check copy` was given an argument it does not take. Standard error says that it was given the wrong arguments, then lists the commands recs-db reads, `check copy` among them; standard output holds nothing, and the exit status is 2, as `IO-182 §2: Exit statuses and streams of recs-db` and `UI-126 §3: The reply recs-db gives when it is called wrongly` give.
18. Run `given revised accepted; shown db check copy; stop; start; db show UC-2 | head -n 2`: recs-db says that the copy holds a record change the records store lacks, and the service, started again, replaces the records store with the copy, so that UC-2 stands: its second line opens `Accepted since`, as `BR-249 §1: Starting the records service loses no record change` says.
19. Run `given accepted revised; shown db check copy; stop; start; db show UC-2 | head -n 2`: recs-db says that the copy holds no record change the records store lacks, and the service, started again, starts on the records store it writes, as it is: the second line of UC-2 opens `Accepted since`, as `BR-249 §2: Starting the records service loses no record change` says.
20. Run the block. recs-db says that the copy holds a record change the records store lacks, and the service, started again, refuses to start, saying that each holds a record change the other lacks, as `BR-249 §3: Starting the records service loses no record change` and `UI-133: The reply the service gives when it refuses to start` give. Both are left as they were: `diff` finds nothing between the copy and the one it was made from, and once the copy is taken away the service starts on its records store, where the second line of UC-2 opens `Accepted since`.

    ```bash
    given accepted abandoned; shown db check copy
    stop; start
    diff -r $S/at/abandoned $W/records/store && echo "the copy is as it was"
    copy none; start; db show UC-2 | head -n 2
    ```

21. Run `given accepted none; shown db check copy; stop; start; db show UC-2 | head -n 2`: recs-db says that there is no copy, and the service, started again, starts on the records store it writes, as it is: the second line of UC-2 opens `Accepted since`, as `BR-249 §4: Starting the records service loses no record change` says.
22. Run the block. `$S/v` is a git worktree just checked out, whose copy is as git gives it, without the lock files `relate clone` wrote; a service started there would take the copy as it is, as `BR-249 §5: Starting the records service loses no record change` says, so it is no copy that cannot be read. recs-db run there answers as at checks 1 and 2, as `UI-150: The reply that says whether the copy holds a record change the records store lacks` gives.

    ```bash
    given revised accepted
    git -C $W add -A records && git -C $W -c user.name=Ola -c user.email=ola@example.org -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q -m "A copy"
    git -C $W worktree add -q --detach $S/v; find $S/v/records/store -name '.cypherlite*'
    AT=$S/v; shown db check copy; AT=$W
    git -C $W worktree remove --force $S/v
    ```

    `find` prints nothing, as no lock file is there before recs-db is run.
