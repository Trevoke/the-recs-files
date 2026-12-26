# Epic 1: recs-db and the service each run from one file, with no Erlang installed

The checks take two paths as given: `B`, the binary of recs-db, and `V`, the binary of the service. Run them with bash on x86-64 Linux with glibc 2.39 or later, one after another, never two at once.

## Set-up

Set `B` and `V`, run this once, and keep the path it prints: it is `S`, the folder the checks are made in. It needs git, iproute2 and util-linux.

```bash
B=/path/of/the/binary/of/recs-db
V=/path/of/the/binary/of/the/service
S=$(mktemp -d /tmp/checks.XXXXXX)
install -m 755 "$B" "$S/recs-db"
install -m 755 "$V" "$S/recs-service"

cat >"$S/check" <<'END'
#!/usr/bin/bash
S=$(dirname "$(readlink -f "$0")")
D=$(mktemp -d "$S/one.XXXXXX")
cat >"$D/body.sh"
exec unshare --user --net --mount --map-current-user --keep-caps \
  env -i PATH=/usr/bin:/bin S="$S" D="$D" OWNER_HOME="$HOME" \
  OUTSIDE="$(readlink /proc/self/ns/net)" bash "$S/enter.sh"
END
chmod 755 "$S/check"

cat >"$S/enter.sh" <<'END'
set -eu
[ "$(readlink /proc/self/ns/net)" != "$OUTSIDE" ]
ip link set lo up
for folder in "$OWNER_HOME" /usr/lib/erlang /usr/lib64/erlang /usr/local/lib/erlang /opt/erlang; do
  if [ -d "$folder" ]; then mount -t tmpfs none "$folder"; fi
done
exec setpriv --ambient-caps=-all --inh-caps=-all bash "$S/run.sh"
END

cat >"$S/functions.sh" <<'END'
P=http://127.0.0.1:4900
NAME=lending-library-7k3m9x2q
W=$D/library
H=$D/home
SHARE=.local/share/the-recs-files
run_path=/usr/bin:/bin
db_file=$S/recs-db
service_file=$S/recs-service
db_env=()

is() { local what=$1; shift; if "$@"; then echo "yes: $what"; else echo "NO: $what"; fi; }
not() { ! "$@"; }
empty() { [ ! -s "$1" ]; }
holds() { grep -Fq -- "$2" "$1"; }
only_line() { [ "$(cat "$1")" = "$2" ]; }

new_library() {
  mkdir -p "$W/docs" "$H"
  echo "$NAME" >"$W/docs/records-store.name"
  HOME=$D git -C "$W" init -q
  HOME=$D git -C "$W" add -A
  HOME=$D git -C "$W" -c user.name=Ola -c user.email=ola@example.org commit -qm library
}
unchanged() { [ -z "$(HOME=$D git -C "$W" status --porcelain --ignored)" ]; }

rdb() {
  ( cd "$W" && exec timeout 60 env -i HOME="$H" PATH="$run_path" "${db_env[@]}" "$db_file" "$@" </dev/null )
}
db() { rdb --service "$P" "$@"; }

start() {
  local name=$1; shift
  ( cd "$W" && exec env -i --default-signal HOME="$H" PATH="$run_path" RECS_PLACE="$P" "$@" \
      "$service_file" </dev/null >"$D/$name.out" 2>"$D/$name.err" ) &
  pid=$!
}
ended() {
  local s
  s=$(cat "/proc/$1/stat" 2>/dev/null) || return 0
  s=${s##*) }
  [ "${s:0:1}" = Z ]
}
listens() { [ -n "$(ss -Hltn "sport = :${P##*:}")" ]; }
up() {
  local i
  for ((i = 0; i < 600; i++)); do
    if ended "$pid"; then return 1; fi
    if listens; then return 0; fi
    sleep 0.2
  done
  return 1
}
over() {
  local i
  for ((i = 0; i < 300; i++)); do
    if ended "$1"; then status=0; wait "$1" 2>/dev/null || status=$?; return 0; fi
    sleep 0.2
  done
  status=none
  return 1
}
stop() { kill -TERM "$pid"; over "$pid"; }

others() {
  local here=$BASHPID mine p n
  mine=$(readlink /proc/$$/ns/net)
  [ "$mine" != "$OUTSIDE" ] || return 1
  for p in /proc/[0-9]*; do
    n=${p#/proc/}
    if [ "$n" = "$$" ] || [ "$n" = "$here" ]; then continue; fi
    if [ "$(readlink "$p/ns/net" 2>/dev/null)" = "$mine" ] && ! ended "$n"; then
      echo "$n $(readlink "$p/exe")"
    fi
  done
}
none_left() {
  local i
  for ((i = 0; i < 50; i++)); do
    if [ -z "$(others)" ]; then return 0; fi
    sleep 0.2
  done
  others
  return 1
}
relate_pid() {
  local n exe
  while read -r n exe; do
    if [ "${exe##*/}" = relate ]; then echo "$n"; return 0; fi
  done <<<"$(others)"
  return 1
}
relate_runs() { relate_pid >/dev/null; }

write_loan() {
  cat >"$1" <<'LOAN'
#+TITLE: Define a loan
#+SOURCE_RECORD: ?loan

* ?lending Lending
:PROPERTIES:
:KIND: BC
:END:
Gives the people who lend a library's books one place to see who holds each book, when it is due back, and what is owed for it.

* ?loan Loan
:PROPERTIES:
:KIND: UL
:BELONGS_TO: ?lending
:END:
A book lent to a borrower, due back on its due date.

* ?borrow Borrow a book
:PROPERTIES:
:KIND: UC
:USES: ?loan from 2
:END:
** Primary actor
Borrower

** Scope
The lending library

** Level
User goal

** Trigger
The borrower wants to take a book home.

** Minimal guarantee
The library knows who holds each book.

** Success guarantee
The borrower holds the book.

** Stakeholders and interests
- i1. Borrower – wants to read the book at home.

** Main success scenario
1. The borrower asks for the book.
2. The system records the [[?loan][loan]].
LOAN
}
accept_loan() {
  write_loan "$D/loan.org"
  db propose ../loan.org >"$D/propose.out" 2>"$D/propose.err" || return 1
  trf=$(sed -n 's/^#+PROPOSAL: //p' "$D/loan.org")
  loan=$(awk '/^\* \?loan /{f=1} f && /^:IDENTIFIER:/{print $2; exit}' "$D/loan.org")
  [ -n "$trf" ] && [ -n "$loan" ] || return 1
  db accept "$trf" >"$D/accept.out" 2>"$D/accept.err"
}
loan_stands() {
  db show "$loan" >"$D/show.out" 2>"$D/show.err" || return 1
  [ "$(head -n 1 "$D/show.out")" = "$loan: Loan" ] && grep -q '^Accepted since ' "$D/show.out"
}
END

cat >"$S/run.sh" <<'END'
set -u
. "$S/functions.sh"
clear_up() {
  local n exe
  while read -r n exe; do
    if [ -n "$n" ]; then echo "ended at the close of the check: $n $exe"; kill -KILL "$n"; fi
  done <<<"$(others)"
  sleep 1
  cd "$S" && chmod -R u+w "$D" && rm -rf "$D"
}
trap clear_up EXIT
. "$D/body.sh"
END
echo "$S"
```

Each check below is a block for bash. Set `S` first in each shell the blocks are run in: `S=/tmp/checks.…`, the path the set-up printed. Take a block without its indent, so that its last line is `END` alone. `"$S/check"` runs a block:

- in a network namespace of its own, with the loopback interface alone, so nothing in it reaches the network or any other service;
- with the home of whoever runs it, and each usual folder of an Erlang, hidden, and `PATH` as `/usr/bin:/bin`;
- with a home, a records store, a git worktree and a place, `http://127.0.0.1:4900`, of its own, which it deletes at its end, with what it started that still runs ended by its process id.

A check is found so where every line it prints opens "yes:". A line that opens "NO:" says what was not so. A line that opens "ended at the close of the check" names something the check had to end itself: report it, with any line that opens "NO:". Each wait has a bound, 120 seconds for a start and 60 for an end, which are the checks' own and no record's. A block that shows no line at all was not run: report it as failing. To see more of a failure, add `cat "$D"/*.err` as the block's last line and run it again.

Once every check is run, delete the folder: `rm -rf "$S"`.

## Checks

1. Look for Erlang and Relate where the checks run, and at the machine: there is neither, and the machine is one the binaries are for, x86-64 with glibc 2.39 or later, as `IO-193 §platform: The files of a release of the recs files` gives. Where this check is not found so, the others show nothing.

   ```bash
   "$S/check" <<'END'
   is 'no Erlang is found' not command -v erl epmd beam.smp
   is 'no Elixir is found' not command -v elixir mix
   is 'no Relate is found' not command -v relate
   is 'the machine is x86-64' [ "$(uname -m)" = x86_64 ]
   glibc=$(getconf GNU_LIBC_VERSION)
   is 'its glibc is 2.39 or later' [ "$(printf '2.39\n%s\n' "${glibc#glibc }" | sort -V | head -n 1)" = 2.39 ]
   END
   ```

2. Run the binary of recs-db, one file with nothing beside it that it needs, with no arguments: it runs with no Erlang installed, as `ADR-208 §Decision: Build each binary with mix release, started by a program of our own` and `ADR-170 §Context: Write the records service in Elixir` say, lists its commands on standard error, writes nothing to standard output, and ends with exit status 2, as `IO-182 §2: Exit statuses and streams of recs-db` gives.

   ```bash
   "$S/check" <<'END'
   new_library
   rdb >"$D/out" 2>"$D/err"; status=$?
   is 'the binary is one file' [ -f "$S/recs-db" ]
   is 'the exit status is 2' [ "$status" = 2 ]
   is 'standard output is empty' empty "$D/out"
   is 'standard error lists the commands' holds "$D/err" 'usage: recs-db [--service URL] [--json] COMMAND'
   END
   ```

3. Run recs-db with a command it does not read, then with a service that is not there: the exit statuses, 2 and 3, and the streams come through the binary as `IO-182 §2, §3: Exit statuses and streams of recs-db` gives, since they are the VM's own, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says; the replies are as `UI-126 §1: The reply recs-db gives when it is called wrongly` and `UI-146 §1: The reply recs-db gives when the service cannot be reached or fails` give.

   ```bash
   "$S/check" <<'END'
   new_library
   rdb shw >"$D/out" 2>"$D/err"; status=$?
   is 'a command it does not read ends 2' [ "$status" = 2 ]
   is 'standard output is empty' empty "$D/out"
   is 'standard error says what is wrong' holds "$D/err" 'shw is no command recs-db reads.'
   rdb --service http://127.0.0.1:1 proposals >"$D/out" 2>"$D/err"; status=$?
   is 'a service not reached ends 3' [ "$status" = 3 ]
   is 'standard output is empty again' empty "$D/out"
   is 'standard error says it cannot be reached' holds "$D/err" 'cannot reach the service at http://127.0.0.1:1: '
   END
   ```

4. Run recs-db twice in a home that holds nothing: the first run unpacks it into a folder under `~/.local/share/the-recs-files/`, and the second finds it there and unpacks nothing again, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says.

   ```bash
   "$S/check" <<'END'
   new_library
   is 'the home holds nothing before' [ -z "$(ls -A "$H")" ]
   rdb >"$D/out" 2>"$D/err"
   is 'the first run unpacks a folder' [ -n "$(find "$H/$SHARE" -mindepth 1 -maxdepth 3 -type d -print -quit)" ]
   find "$H/$SHARE" -printf '%P %i %T@\n' | sort >"$D/first"
   rdb >"$D/out" 2>"$D/err"; status=$?
   find "$H/$SHARE" -printf '%P %i %T@\n' | sort >"$D/second"
   is 'the second run ends as the first' [ "$status" = 2 ]
   is 'the second run leaves what the first unpacked' cmp -s "$D/first" "$D/second"
   END
   ```

5. Run recs-db for the first time twice at once in one home, then, five times over, in a home of its own, end a first run while it unpacks and run it again: every run that is left to end answers, since the folder is written whole and then renamed, so no run finds half of one, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says. The last line says how many first runs were ended while they still ran; where it is 0, the second half showed nothing: run the check again.

   ```bash
   "$S/check" <<'END'
   new_library
   rdb >"$D/out.a" 2>"$D/err.a" & a=$!
   rdb >"$D/out.b" 2>"$D/err.b" & b=$!
   wait "$a"; is 'the one run ends 2' [ "$?" = 2 ]
   wait "$b"; is 'the other run ends 2' [ "$?" = 2 ]
   is 'the one lists the commands' holds "$D/err.a" 'usage: recs-db'
   is 'the other lists the commands' holds "$D/err.b" 'usage: recs-db'
   caught=0
   for n in 0 1 2 3 4; do
     H=$D/home-$n; mkdir "$H"
     ( cd "$W" && exec env -i HOME="$H" PATH="$run_path" "$S/recs-db" </dev/null >"$D/out" 2>"$D/err" ) & pid=$!
     for ((i = 0; i < 3000; i++)); do
       if ended "$pid" || [ -n "$(ls -A "$H/$SHARE" 2>/dev/null)" ]; then break; fi
       sleep 0.01
     done
     sleep "0.0$n"
     if ! ended "$pid"; then kill -KILL "$pid" && caught=$((caught + 1)); fi
     over "$pid"
     rdb >"$D/out" 2>"$D/err"; status=$?
     is "the run after ended run $n ends 2" [ "$status" = 2 ]
     is "the run after ended run $n lists the commands" holds "$D/err" 'usage: recs-db'
   done
   is 'nothing is left running' none_left
   is "first runs ended while they ran: $caught" [ "$caught" -gt 0 ]
   END
   ```

6. Start the service from its binary in a git worktree whose file names the records store's folder, on a machine where it never ran, with no copy: it starts on a new, empty records store, as `UC-249 §4, §3d1: Start the records service` and `BR-253 §1: A first start with no copy makes an empty records store` say, with no Erlang and no Relate installed, as `ADR-170 §Context: Write the records service in Elixir` says; it keeps the records store in the default place, as `BR-254 §2: RECS_STORE names another folder for the records store` gives, and writes nothing in the repository, as `BR-250 §1: The records store is kept outside the repository by default` gives.

   ```bash
   "$S/check" <<'END'
   new_library
   start one
   is 'the service answers at its place' up
   db proposals >"$D/out" 2>"$D/err"; status=$?
   is 'recs-db is answered' [ "$status" = 0 ]
   is 'no proposal is open' only_line "$D/out" 'No open proposals.'
   db projection UL >"$D/out" 2>"$D/err"
   is 'no term stands' grep -q '^No .* stands\.$' "$D/out"
   is 'the records store is in the default place' [ -d "$H/$SHARE/stores/$NAME" ]
   is 'the repository is as it was' unchanged
   stop
   is 'the service ends when stopped' ended "$pid"
   END
   ```

7. Look at the process the service was started as, and at everything running beside it: the program that opens the binary has become the process of the VM, as `ADR-208 §Decision: Build each binary with mix release, started by a program of our own` says, so that process is no longer the file that was started; the VM has no node name, so no epmd runs, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says.

   ```bash
   "$S/check" <<'END'
   new_library
   start one
   is 'the service answers at its place' up
   exe=$(readlink "/proc/$pid/exe")
   is "the process started runs another file, under the home: $exe" [ "${exe#"$H/$SHARE/"}" != "$exe" ]
   others >"$D/others"
   is 'no epmd runs' not grep -q '/epmd$' "$D/others"
   is 'nothing listens where epmd does' [ -z "$(ss -Hltn 'sport = :4369')" ]
   stop
   is 'the service ends when stopped' ended "$pid"
   END
   ```

8. With both binaries, send a proposal file given by a path relative to the folder recs-db is run in, agree to it, and show a record of it; then stop the service with SIGTERM and start it again: the record stands, the stop reaches the VM, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says, nothing the service started is left running, no epmd included, and the next start opens the records store and holds the record still, as `BR-256: However the service ends, nothing it started still holds its records store` says.

   ```bash
   "$S/check" <<'END'
   new_library
   start one
   is 'the service answers at its place' up
   is 'the proposal is made and accepted' accept_loan
   is 'recs-db says it was proposed' grep -q ': Define a loan proposed at ' "$D/propose.out"
   is 'the term stands' loan_stands
   is 'a stop ends the service' stop
   is 'nothing it started is left running' none_left
   start two
   is 'the service starts again' up
   is 'the term still stands' loan_stands
   is 'a stop ends it again' stop
   is 'nothing is left running' none_left
   is 'the repository is as it was' unchanged
   END
   ```

9. Kill the service with SIGKILL and start it again at once, then interrupt it with SIGINT and start it again at once: each time it starts on its records store, and the record accepted before still stands, as `BR-256 §1: However the service ends, nothing it started still holds its records store` says.

   ```bash
   "$S/check" <<'END'
   new_library
   start one
   is 'the service answers at its place' up
   is 'the proposal is made and accepted' accept_loan
   kill -KILL "$pid"; over "$pid"
   start two
   is 'it starts after it was killed' up
   is 'the term still stands' loan_stands
   kill -INT "$pid"
   is 'an interrupt ends it' over "$pid"
   start three
   is 'it starts after it was interrupted' up
   is 'the term stands yet' loan_stands
   is 'a stop ends it' stop
   is 'nothing is left running' none_left
   END
   ```

10. Stop the service with SIGTERM once it has started Relate and before it answers: it says that it did not start, in one line on standard error, with nothing on standard output, and ends with exit status 1, as `UC-249 §1a, §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` give; the next start opens the records store, as `BR-256: However the service ends, nothing it started still holds its records store` says. The check tries up to ten times to send the stop in that interval; where it prints that it never did, it was not run.

    ```bash
    "$S/check" <<'END'
    new_library
    caught=no
    for n in 1 2 3 4 5 6 7 8 9 10; do
      start "early-$n"
      for ((i = 0; i < 6000; i++)); do
        if ended "$pid" || relate_runs || listens; then break; fi
        sleep 0.02
      done
      if ! ended "$pid" && ! listens; then
        kill -TERM "$pid"
        if ! listens; then caught=yes; fi
      elif ! ended "$pid"; then
        kill -TERM "$pid"
      fi
      over "$pid"
      if [ "$caught" = yes ]; then break; fi
    done
    is 'a stop was sent before the service answered' [ "$caught" = yes ]
    is 'the exit status is 1' [ "$status" = 1 ]
    is 'standard output is empty' empty "$D/early-$n.out"
    is 'standard error says it was stopped first' only_line "$D/early-$n.err" 'the service did not start: it was stopped first'
    start again
    is 'the next start opens the records store' up
    is 'a stop ends it' stop
    is 'nothing is left running' none_left
    END
    ```

11. Start the service where nothing names its records store's folder: the binary looks in the git worktree it is run in, not where it was unpacked, refuses to start as `UC-249 §2a, §2a1: Start the records service` and `UI-135: The reply the service gives when nothing names its records store's folder` give, ends with exit status 1 with nothing on standard output, as `IO-185 §1: Exit status and stream of a start that fails` gives, and writes no such file, as `BR-252 §1: The records service starts only where its records store's folder is named` gives.

    ```bash
    "$S/check" <<'END'
    new_library
    rm "$W/docs/records-store.name"
    start one
    is 'the start ends' over "$pid"
    is 'the exit status is 1' [ "$status" = 1 ]
    is 'standard output is empty' empty "$D/one.out"
    is 'standard error names the file' only_line "$D/one.err" "the service did not start: $W/docs/records-store.name is not there, and no other folder is named for the records store"
    is 'no such file is written' [ ! -e "$W/docs/records-store.name" ]
    is 'no records store is written' [ ! -e "$H/$SHARE/stores/$NAME" ]
    is 'nothing is left running' none_left
    END
    ```

12. While a service runs, start a second at the same place on a records store and a home of its own, then a third at another place on the first one's records store: the second says that the place is taken, as `UI-143 §9: The reply the service gives when a start fails` gives, the third says that it did not start, as `BR-256 §4: However the service ends, nothing it started still holds its records store` gives, each ends with exit status 1, as `IO-185 §1: Exit status and stream of a start that fails` gives, and the first runs on.

    ```bash
    "$S/check" <<'END'
    new_library
    start one RECS_STORE="$D/store-one"
    is 'the first answers at its place' up
    first=$pid
    mkdir "$D/home-two"
    start two HOME="$D/home-two" RECS_STORE="$D/store-two"
    is 'the second ends' over "$pid"
    is 'its exit status is 1' [ "$status" = 1 ]
    is 'its standard output is empty' empty "$D/two.out"
    is 'it says the place is taken' only_line "$D/two.err" "the service did not start: $P is taken; to name another place, set RECS_PLACE to it"
    start three RECS_STORE="$D/store-one" RECS_PLACE=http://127.0.0.1:4901
    is 'the third ends' over "$pid"
    is 'its exit status is 1 too' [ "$status" = 1 ]
    is 'its standard output is empty too' empty "$D/three.out"
    is 'it says that it did not start' grep -q '^the service did not start: ' "$D/three.err"
    is 'the first runs on' not ended "$first"
    db proposals >"$D/out" 2>"$D/err"; status=$?
    is 'the first still answers' [ "$status" = 0 ]
    pid=$first
    is 'a stop ends the first' stop
    is 'nothing is left running' none_left
    END
    ```

13. Start the service with no Relate installed and no network, and copy its records store with the Relate it puts at `~/.local/share/the-recs-files/bin/relate`: the service brings Relate and needs no network to start, and that file is there and makes the copy while the service runs, as `ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary` and `ADR-203 §Decision: Copy the records store with relate clone while the service runs` say. Then start the service from that worktree in a home where it never ran: it starts on the copy, and the term stands there, as `BR-249 §5: Starting the records service loses no record change` gives.

    ```bash
    "$S/check" <<'END'
    new_library
    is 'no way leads out of the machine' [ -z "$(ip route)" ]
    start one
    is 'the service answers at its place' up
    is 'Relate runs beside it' relate_runs
    is 'the proposal is made and accepted' accept_loan
    is 'Relate is at its path' [ -x "$H/$SHARE/bin/relate" ]
    mkdir "$W/records"
    is 'it makes the copy' timeout 60 env -i HOME="$H" PATH=/usr/bin:/bin "$H/$SHARE/bin/relate" clone "$H/$SHARE/stores/$NAME" "$W/records/store"
    is 'the service still answers' loan_stands
    is 'a stop ends it' stop
    H=$D/home-two; mkdir "$H"
    start two
    is 'the service starts in the other home' up
    is 'the term stands there' loan_stands
    is 'Relate is at the same path there' [ -x "$H/$SHARE/bin/relate" ]
    is 'a stop ends it too' stop
    is 'nothing is left running' none_left
    END
    ```

14. End the Relate the service runs, and wait: the service starts Relate again, as `ADR-170 §Consequences: Write the records service in Elixir` says, answers at its place again and does not end, as `BR-263 §3: A running service that cannot come back ends, and says why` gives, and the record still stands.

    ```bash
    "$S/check" <<'END'
    new_library
    start one
    is 'the service answers at its place' up
    is 'the proposal is made and accepted' accept_loan
    before=$(relate_pid)
    is 'Relate runs beside it' [ -n "$before" ]
    if [ -n "$before" ]; then kill -KILL "$before"; fi
    after=
    for ((i = 0; i < 300; i++)); do
      after=$(relate_pid) && [ "$after" != "$before" ] && listens && break
      sleep 0.2
    done
    is 'Relate runs again, as another process' [ -n "$after" -a "$after" != "$before" ]
    back=no
    for ((i = 0; i < 30; i++)); do
      if loan_stands; then back=yes; break; fi
      sleep 1
    done
    is 'the service answers again, and the term stands' [ "$back" = yes ]
    is 'the service did not end' not ended "$pid"
    is 'a stop ends it' stop
    is 'nothing is left running' none_left
    END
    ```

15. Send the service's process SIGUSR1, on which an Erlang VM ends and writes a crash dump: none is written in the folder the service was run in, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says.

    ```bash
    "$S/check" <<'END'
    new_library
    start one
    is 'the service answers at its place' up
    kill -USR1 "$pid"
    is 'the VM ends' over "$pid"
    is 'no crash dump is in the folder' [ -z "$(find "$W" -name '*crash*')" ]
    is 'the folder is as it was' unchanged
    is 'nothing is left running' none_left
    END
    ```

16. With no locale set, run both binaries with a home, a git worktree, a proposal file and a records store whose paths each hold letters outside ASCII: each path is found, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says, and the records store is in the folder of that very name, where `BR-254 §1, §2: RECS_STORE names another folder for the records store` places it.

    ```bash
    "$S/check" <<'END'
    W=$D/bibliothèque
    H=$D/élan
    new_library
    start one
    is 'the service answers at its place' up
    is 'the records store is in the home named' [ -d "$H/$SHARE/stores/$NAME" ]
    write_loan "$W/prêt.org"
    db propose prêt.org >"$D/out" 2>"$D/err"; status=$?
    is 'the proposal file is found' [ "$status" = 0 ]
    is 'the identifiers drawn are written into it' grep -q '^#+PROPOSAL: ' "$W/prêt.org"
    is 'a stop ends it' stop
    start two RECS_STORE="$D/été/store"
    is 'the service starts on the folder RECS_STORE names' up
    is 'the records store is in that folder' [ -n "$(ls -A "$D/été/store")" ]
    is 'a stop ends it too' stop
    is 'nothing is left running' none_left
    is 'no folder of another name is made' [ "$(ls -d "$D"/*/ | wc -l)" = 3 ]
    END
    ```

17. Run recs-db, with no place given to it, in a folder of a git worktree whose file names the service's place: the binary reads that file at the root of the worktree it is run in, and asks the service there, as `BR-259 §1: A committed file names another place for a system's service` gives.

    ```bash
    "$S/check" <<'END'
    new_library
    echo "$P" >"$W/docs/records-service.place"
    start one
    is 'the service answers at its place' up
    ( cd "$W/docs" && exec timeout 60 env -i HOME="$H" PATH="$run_path" "$S/recs-db" proposals </dev/null >"$D/out" 2>"$D/err" ); status=$?
    is 'recs-db is answered' [ "$status" = 0 ]
    is 'no proposal is open' only_line "$D/out" 'No open proposals.'
    is 'a stop ends the service' stop
    END
    ```

18. Look in what the service's binary unpacks for Relate's license and notices: the binary carries both, as `ADR-209 §Consequences: Carry Relate inside the service's binary` says. The block prints the path and the opening of each license or notice that names Relate: read them, and find among them Relate's license, and its notices.

    ```bash
    "$S/check" <<'END'
    new_library
    start one
    is 'the service answers at its place' up
    is 'a stop ends it' stop
    find "$H/$SHARE" -path "$H/$SHARE/stores" -prune -o -type f \( -iname '*licen[sc]e*' -o -iname '*notice*' -o -ipath '*licen[sc]e*/*' \) -print0 |
      xargs -0 -r grep -liw relate >"$D/found"
    is 'a license or a notice names Relate' [ -s "$D/found" ]
    while read -r file; do echo "== ${file#"$H/"}"; head -n 25 "$file"; done <"$D/found"
    END
    ```
