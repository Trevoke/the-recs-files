# Epic 2, user story 1: the reification checks

A start that fails says why.

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on the two ports the set-up names, but for the port each service picks for its `relate serve`. Before the set-up, see that `ss -ltn` lists none of the ports it takes; where it does, take others, never 4790, 4791, 17687 or 17688. The checks are for the service as `ADR-206: Run relate serve as the one writer of the records store` says it is, which picks the port of its `relate serve` itself: started on one from before that, the set-up would reach for port 17687, where the live one listens, so run it on no such revision. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

`$L` plays the lending library's repository, which holds no copy of the records store; each start is told the folder of its records store by RECS_STORE, `$ST` but where a check says another. What the set-up's functions do: `serves PID` gives the process of each `relate serve` started from that one, `$S` being the service last started; `hears PID` gives each address a process listens on; `hold STATE PORT` starts a `relate serve` no service starts, on a records store of its own at `$RUN/held`, at that port, and `unhold` ends it; `put STORE DIR` puts a copy of a records store at DIR, and makes the folder it needs; `start DIR [VAR=value]` starts the service in the checkout DIR and waits for its answer; `fails DIR [VAR=value]` starts it, waits for it to end and prints its exit status and its two streams, or says that it had not ended after 120 seconds, which is no start that ended; `is STATE` says whether the service runs on the records of that state, by the version of their latest record change; `sums DIR` gives the checksum of each file of a records store, but for its lock files and for two statistics in its manifest, which a writer may change where it writes no record change; `why` says whether standard error of the last start holds one line, "the service did not start: " and why. Each check that ends with the service running is followed by `stop`.

The states, each a records store the set-up makes through the service, are: proposed (the words of lending stand, and Loan is proposed); accepted (from proposed, Loan accepted). After the set-up, `wc -l "$RUN"/s/*.latest` gives 1 for each state, and `sort -u "$RUN"/s/*.latest | wc -l` gives as many lines as there are states.

```bash
CHECKOUT=...   # the scratch checkout of the merged revision, an absolute path
RELATE=...     # the relate binary, an absolute path: .relate/bin/relate of the main checkout
PORT=4801 PORT2=4802
export MIX_HOME="$(cd "$CHECKOUT/service" && elixir -e 'Application.ensure_all_started(:mix); IO.puts Mix.Utils.mix_home()')"
export HEX_HOME="${HEX_HOME:-$HOME/.hex}"
PATH="$(cd "$CHECKOUT/service" && dirname "$(asdf which mix)"):$(cd "$CHECKOUT/service" && dirname "$(asdf which erl)"):$PATH"
(cd "$CHECKOUT/service" && mix deps.get && mix compile) && (cd "$CHECKOUT/recs_db" && mix escript.build)

RUN=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/recs-checks.XXXXXX")" && pwd -P)
mkdir -p "$RUN/bin" "$RUN/home" "$RUN/s" "$RUN/f" "$RUN/sent"
ln -s "$RELATE" "$RUN/bin/relate"
R=$RUN/bin/relate
L=$RUN/library

rel() { HOME="$RUN/home" "$R" "$@"; }
fit() { cp -a "$CHECKOUT/service/deps" "$CHECKOUT/service/_build" "$1/service/" && (cd "$1/service" && mix compile); }
service() {
  local dir=$1; shift
  cd "$dir/service" && exec env -u RECS_STORE -u XDG_DATA_HOME HOME="$RUN/home" RECS_RELATE_BIN="$R" \
    RECS_PORT=$PORT "$@" mix run --no-halt </dev/null
}
start() {
  S=; curl -s -o /dev/null "127.0.0.1:$PORT/" && { echo "another service answers on $PORT"; return 2; }
  ( service "$@" >"$RUN/out" 2>"$RUN/err" ) & S=$!
  for _ in $(seq 240); do
    kill -0 $S 2>/dev/null || { wait $S; echo "ended $?"; cat "$RUN/err"; return 1; }
    curl -s -o /dev/null "127.0.0.1:$PORT/projections/UL" && return 0
    sleep 0.5
  done
  echo "no answer after 120 s"; return 2
}
serves() {
  local p q
  for p in $(pgrep -f "^$R serve"); do
    q=$p; while [ "${q:-1}" -gt 1 ]; do
      [ "$q" = "$1" ] && { echo $p; break; }
      q=$(ps -o ppid= -p $q | tr -d ' ')
    done
  done
}
stop() {
  local p; p=$(serves $S)
  kill $S 2>/dev/null; wait $S 2>/dev/null
  [ -n "$p" ] || return 0
  for _ in $(seq 100); do kill -0 $p 2>/dev/null || return 0; sleep 0.2; done
  echo "relate serve still runs"; return 1
}
fails() {
  ( service "$@" >"$RUN/out" 2>"$RUN/err" ) & S=$!
  for _ in $(seq 240); do kill -0 $S 2>/dev/null || break; sleep 0.5; done
  if kill -0 $S 2>/dev/null; then echo "not ended after 120 s"; stop; else wait $S; echo "status $?"; fi
  echo "standard output:"; cat "$RUN/out"; echo "standard error:"; cat "$RUN/err"
}
db() { (cd "$CHECKOUT/recs_db" && RECS_SERVICE=http://127.0.0.1:$PORT ./recs-db "$@"); }
send() { local c; c=$(mktemp "$RUN/sent/XXXXXX.org"); cp "$RUN/f/$2" "$c"; db "$1" "$c"; }
latest() { db since 2026-01-01T00:00:00.000000000Z | head -1; }
put() { rm -rf "$2"; mkdir -p "$(dirname "$2")"; rel clone "$1" "$2" >/dev/null; }
is() { [ "$(latest)" = "$(cat "$RUN/s/$1.latest")" ] && echo "as $1" || echo "not as $1"; }
sums() {
  (cd "$1" && find . -type f ! -name '.cypherlite.*' | LC_ALL=C sort | while read -r f; do
    echo "$f $(LC_ALL=C grep -avE '"bytes_per_(node|rel)"' "$f" | sha256sum)"
  done)
}
why() { [ "$(wc -l <"$RUN/err")" = 1 ] && grep -qE '^the service did not start: .*[^ ]' "$RUN/err" && echo "one line, and why" || echo "not one line that says why"; }
hears() { ss -ltnpH | grep "pid=$1," | awk '{print $4}'; }
hold() {
  put "$RUN/s/$1" "$RUN/held"
  ( exec env HOME="$RUN/home" "$R" serve --database "$RUN/held" --bolt $2 --auth none </dev/null >"$RUN/held.log" 2>&1 ) & H=$!
  for _ in $(seq 100); do [ -n "$(hears $H)" ] && return 0; sleep 0.2; done
  echo "no relate serve on $2"; cat "$RUN/held.log"; return 1
}
unhold() { kill $H 2>/dev/null; wait $H 2>/dev/null; rm -rf "$RUN/held"; }
library() {
  git clone -q --no-hardlinks "$CHECKOUT" "$1"
  git -C "$1" config user.name Ola; git -C "$1" config user.email ola@example.org
  git -C "$1" checkout -q -B main
  git -C "$1" rm -rq --ignore-unmatch records/store docs/records-store.name
  rm -rf "$1/records/store"
  git -C "$1" commit -q --allow-empty -m "A library with no records"
  fit "$1"
}

cat >"$RUN/f/lending.org" <<'E'
#+TITLE: Name the words of lending
#+SOURCE_RECORD: ?lend

* ?lending Lending
:PROPERTIES:
:KIND: BC
:END:
Gives the people who lend a library's books one place to see who holds each book.

* ?borrower Borrower
:PROPERTIES:
:KIND: UL
:BELONGS_TO: ?lending
:END:
A person a library lends books to.

* ?lend Lend a book
:PROPERTIES:
:KIND: UC
:USES: ?borrower from 1
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The librarian hands the [[?borrower][borrower]] a book.

* ?shelve Shelve a returned book
:PROPERTIES:
:KIND: UC
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The librarian puts the book back on its shelf.
E
cat >"$RUN/f/loan.org" <<'E'
#+TITLE: Define a loan
#+SOURCE_RECORD: ?loan

* ?loan Loan
:PROPERTIES:
:KIND: UL
:BELONGS_TO: BC-1
:USES: UL-1
:END:
A book lent to a [[UL-1][borrower]], due back on its due date.

* ?renew Renew a loan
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
1. The librarian moves the due date of the [[?loan][loan]].
E

library "$L"

begin() { [ "$1" = - ] || put "$RUN/s/$1" "$RUN/s/$2"; start "$L" RECS_STORE="$RUN/s/$2"; }
end() { latest >"$RUN/s/$1.latest"; stop; }
begin - proposed; send propose lending.org; db accept TRF-1; send propose loan.org; end proposed
begin proposed accepted; db accept TRF-2; end accepted
ST=$RUN/t/store
```

## What a start that fails says

1. `put "$RUN/s/accepted" "$ST"; start "$L" RECS_STORE="$ST"; S1=$S; W=$(latest); PORT=$PORT2 fails "$L" RECS_STORE="$ST"; why; S=$S1`: the status is 1, standard output is empty, and `why` says "one line, and why"; the line says "storage locked", as `UC-231 §4a, §4a1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
2. After check 1, with its first service running, `[ "$(latest)" = "$W" ] && echo same; pgrep -af "^$R serve"`: "same", and one process is listed, a `relate serve` with `--bolt` and `$ST`, started by the first service: the start that failed left the one writer of the records store as it was, as `ADR-206 §Decision: Run relate serve as the one writer of the records store` says. Then `stop; start "$L" RECS_STORE="$ST"; is accepted` says "as accepted": with the first service stopped, the system starts on the records store, as `UC-231 §4: Start the records service` says.
3. `put "$RUN/s/accepted" "$ST"; fails "$L" RECS_STORE="$ST" RECS_RELATE_BIN="$RUN/bin/none"; why; start "$L" RECS_STORE="$ST"; is accepted`: the status is 1, standard output is empty, and `why` says "one line, and why", there being no relate binary at that path; then "as accepted", as `UC-231 §4a, §4a1, §4: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
4. `put "$RUN/s/accepted" "$ST"; printf '#!/bin/sh\necho "Error: no space left on device" >&2\nexit 1\n' >"$RUN/bin/full"; chmod +x "$RUN/bin/full"; fails "$L" RECS_STORE="$ST" RECS_RELATE_BIN="$RUN/bin/full"; why; grep -c "no space left on device" "$RUN/err"`: the status is 1, standard output is empty, and `why` says "one line, and why", and the grep gives 1: why is said as what failed says it, as `UI-137: The reply the service gives when a start fails` says, and the status and the streams are as `IO-185 §1: Exit status and stream of a start that fails` says.
5. `put "$RUN/s/accepted" "$ST"; cp "$ST/manifest.json" "$RUN/manifest"; echo "{" >"$ST/manifest.json"; fails "$L" RECS_STORE="$ST"; why; cp "$RUN/manifest" "$ST/manifest.json"; start "$L" RECS_STORE="$ST"; is accepted`: the status is 1, standard output is empty, and `why` says "one line, and why", the records store being one relate cannot open; then "as accepted", the start that failed having lost no record change it held, as `UC-231 §4a, §4a1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
6. `rm -rf "$RUN/t"; echo a file >"$RUN/t"; fails "$L" RECS_STORE="$RUN/t/store"; why; cat "$RUN/t"; rm "$RUN/t"`: the status is 1, standard output is empty, and `why` says "one line, and why", no folder being able to be made under a file, and the file still says "a file", as `UC-231 §4a, §4a1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
7. `put "$RUN/s/accepted" "$ST"; put "$RUN/s/proposed" "$RUN/t/other"; start "$L" RECS_STORE="$RUN/t/other"; S1=$S; fails "$L" RECS_STORE="$ST"; why; S=$S1; is proposed; stop; start "$L" RECS_STORE="$ST"; is accepted`: the status is 1, standard output is empty, and `why` says "one line, and why", the port it answers on being taken by the first service; then "as proposed", the first service answering as before, and "as accepted", nothing the failed start left keeping the next from the records store, as `UC-231 §4a, §4a1, §4: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.

## A start that does not fail, and the `relate serve` it starts

8. `put "$RUN/s/accepted" "$ST"; start "$L" RECS_STORE="$ST"; is accepted; serves $S | wc -l; pgrep -af "^$R serve"; hears $(serves $S); grep -c "did not start" "$RUN/err" "$RUN/out"`: "as accepted", then 1, and the one process listed is a `relate serve` with `--bolt` and `$ST`: the service started it itself, on the records store it writes, at the port the address listed ends with, which nothing here named, and neither stream says that it did not start, 0 for each, as `UC-231 §4: Start the records service` and `ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store` say.
9. With the service of check 8 running, `hears $(serves $S)` prints one address, and it opens with "127.0.0.1:" or "[::1]:": `relate serve` listens on the machine it runs on alone, as `ADR-206 §Consequences: Run relate serve as the one writer of the records store` says.
10. `put "$RUN/s/accepted" "$ST"; start "$L" RECS_STORE="$ST"; B=$(hears $(serves $S)); B=${B##*:}; echo $B; stop; hold proposed $B; sums "$RUN/held" >"$RUN/a"; start "$L" RECS_STORE="$ST"; is accepted; hears $(serves $S); stop; sums "$RUN/held" | diff "$RUN/a" -; unhold`: the port, `$B`, then "as accepted", an address with another port, and a diff that prints nothing: with the port the last start took held by another `relate serve`, the service takes one that is free, and neither answers on nor writes that other records store, as `ADR-206 §Decision: Run relate serve as the one writer of the records store` says.
11. `put "$RUN/s/accepted" "$ST"; put "$RUN/s/proposed" "$RUN/t/two"; start "$L" RECS_STORE="$ST"; S1=$S; PORT=$PORT2 start "$L" RECS_STORE="$RUN/t/two"; S2=$S; is accepted; PORT=$PORT2 is proposed; hears $(serves $S1); hears $(serves $S2); PORT=$PORT2 db accept TRF-2; W=$(PORT=$PORT2 latest); is accepted; S=$S1; stop; [ "$(PORT=$PORT2 latest)" = "$W" ] && echo same; S=$S2; stop`: "as accepted", "as proposed", two addresses with ports that differ, "as accepted" again, and "same": two services on one machine, each told its own RECS_STORE and RECS_PORT and no more, run side by side, a record change sent to one reaches the other in no way, and the one goes on when the other stops, as `ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store` says.

When done, remove what the checks made: `rm -rf "$RUN"`, once `pgrep -f "^$R "` prints nothing.
