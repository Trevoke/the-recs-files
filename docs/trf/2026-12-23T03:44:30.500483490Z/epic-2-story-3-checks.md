# Epic 2, user story 3: the reification checks of how the service ends

However the service ends, nothing it started still holds its records store, and the next start is on it. The checks in docs/trf/2026-12-23T01:03:13.063853084Z/epic-2-story-3-checks.md, of the rest of the user story, are run beside these, each file with its own set-up, one after the other.

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on the two ports the set-up names, but for the port each service picks for its `relate serve`. Before the set-up, see that `ss -ltn` lists neither port; where it does, take another, never 4790, 4791, 17687 or 17688. The checks are for the service as `ADR-206 §Decision: Run relate serve as the one writer of the records store` says it is, which picks the port of its `relate serve` itself: started on one from before that, the set-up would reach for port 17687, where the live one listens, so run it on no such revision. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

`$L` plays the lending library's repository, `$LIVE` is the records store its service writes, and `$COPY` the copy in the worktree. Two states are made through the service: proposed (the words of lending stand, and Loan is proposed) and accepted (from proposed, Loan accepted).

What the set-up's functions do:

- `place LIVE COPY` puts one of the states in each place, or nothing for "-".
- `start`, `opening` and `fails` each start the service, and take `terminal` first where it is to be started in the terminal the set-up opens, as Ctrl-C needs. `start` waits for its answer; `opening` waits only until a process the service started holds `$LIVE`, and says whether the service answered by then; `fails` waits for it to end, and prints its exit status and its two streams.
- `end WAY` ends the service last started: stopped (SIGTERM), killed (SIGKILL) or interrupted (Ctrl-C typed in the terminal, again each second until the service has ended, as the first may only open the Erlang runtime's own prompt). It signals that one process, and only where it sees that this shell started it.
- `again WAY` ends the service so, starts it again at once, and says which state it runs on.
- `holders DIR` gives each process that has a file open under DIR, whoever its parent now is. `clear` ends each that holds `$LIVE` or `$COPY`, which only what these checks started can, so that what one check leaves does not fail the next; it says what it found.
- `is STATE` says whether the service runs on the records of that state, by the version of their latest record change; `why` says whether standard error of the last start holds one line, "the service did not start: " and why.

After the set-up, `sort -u "$RUN"/s/*.latest | wc -l` gives 2, and `held`, which lists what holds `$LIVE` or `$COPY`, prints nothing.

```bash
CHECKOUT=...   # the scratch checkout of the merged revision, an absolute path
RELATE=...     # the relate binary, an absolute path: .relate/bin/relate of the main checkout
PORT=4801
OTHER=4802
export MIX_HOME="$(cd "$CHECKOUT/service" && elixir -e 'Application.ensure_all_started(:mix); IO.puts Mix.Utils.mix_home()')"
export HEX_HOME="${HEX_HOME:-$HOME/.hex}"
PATH="$(cd "$CHECKOUT/service" && dirname "$(asdf which mix)"):$(cd "$CHECKOUT/service" && dirname "$(asdf which erl)"):$PATH"
(cd "$CHECKOUT/service" && mix deps.get && mix compile) && (cd "$CHECKOUT/recs_db" && mix escript.build)

RUN=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/recs-checks.XXXXXX")" && pwd -P)
mkdir -p "$RUN/bin" "$RUN/home" "$RUN/s" "$RUN/f" "$RUN/sent"
ln -s "$RELATE" "$RUN/bin/relate"
R=$RUN/bin/relate
L=$RUN/library
LIVE=$RUN/srv/library/store
COPY=$L/records/store
export RUN R L LIVE PORT

rel() { HOME="$RUN/home" "$R" "$@"; }
service() {
  cd "$L/service" && exec env -u XDG_DATA_HOME HOME="$RUN/home" RECS_RELATE_BIN="$R" \
    RECS_STORE="$LIVE" RECS_PORT=$PORT "$@" mix run --no-halt
}
export -f service
mkfifo "$RUN/keys"
script -qfc 'unset HISTFILE; exec bash --norc -i' /dev/null <"$RUN/keys" >"$RUN/terminal" 2>&1 &
exec 8>"$RUN/keys"

launch() {
  S=; rm -f "$RUN/pid"; : >"$RUN/out"; : >"$RUN/err"
  if [ "$1" = terminal ]; then
    shift
    echo "( echo \$BASHPID >\"\$RUN/pid\"; service $* 2>\"\$RUN/err\" )" >&8
    until [ -s "$RUN/pid" ]; do sleep 0.05; done
    S=$(cat "$RUN/pid")
  else
    ( service "$@" </dev/null >"$RUN/out" 2>"$RUN/err" ) & S=$!
  fi
}
alive() { kill -0 "$S" 2>/dev/null; }
answers() { curl -s -o /dev/null -m 2 "127.0.0.1:$PORT/projections/UL"; }
gone() { for _ in $(seq 240); do alive || return 0; sleep 0.5; done; echo "not ended after 120 s"; return 1; }
start() {
  curl -s -o /dev/null -m 2 "127.0.0.1:$PORT/" && { echo "another service answers on $PORT"; return 2; }
  launch "$@"
  for _ in $(seq 240); do
    alive || { echo "ended:"; cat "$RUN/err"; return 1; }
    answers && return 0
    sleep 0.5
  done
  echo "no answer after 120 s"; return 2
}
holders() { find /proc/[0-9]*/fd -maxdepth 1 -lname "$1/*" 2>/dev/null | cut -d/ -f3 | sort -u; }
opening() {
  launch "$@"
  while alive; do
    [ -n "$(holders "$LIVE")" ] || continue
    answers && echo "answered already" || echo "opened, no answer yet"
    return
  done
  echo "ended:"; cat "$RUN/err"; return 1
}
fails() {
  launch "$@"
  if gone; then wait "$S"; echo "status $?"; else end killed; fi
  echo "standard output:"; cat "$RUN/out"; echo "standard error:"; cat "$RUN/err"
}
mine() {
  local q=$1
  while [ "${q:-1}" -gt 1 ]; do [ "$q" = $$ ] && return 0; q=$(ps -o ppid= -p "$q" | tr -d ' '); done
  return 1
}
end() {
  mine "$S" || { echo "the service is not there to end"; return 1; }
  case $1 in
    stopped) kill "$S" ;;
    killed) kill -9 "$S" ;;
    interrupted) for _ in $(seq 120); do alive || break; printf '\003' >&8; sleep 1; done ;;
  esac
  gone
}
again() {
  local where=; [ "$1" = interrupted ] && where=terminal
  end "$1" && start $where && echo "$1: $(is accepted)"
}
held() { { holders "$LIVE"; holders "$COPY"; } | sort -u; }
clear() {
  local p
  for p in $(held); do
    echo "still holds a records store: $(ps -o pid=,args= -p "$p")"
    held | grep -qx "$p" && kill -9 "$p"
  done
  for _ in $(seq 50); do [ -z "$(held)" ] && return 0; sleep 0.2; done
  echo "a records store is still held"; return 1
}
db() { (cd "$CHECKOUT/recs_db" && RECS_SERVICE=http://127.0.0.1:$PORT ./recs-db "$@"); }
send() { local c; c=$(mktemp "$RUN/sent/XXXXXX.org"); cp "$RUN/f/$2" "$c"; db "$1" "$c"; }
latest() { db since 2026-01-01T00:00:00.000000000Z | head -1; }
put() { rm -rf "$2"; mkdir -p "$(dirname "$2")"; rel clone "$1" "$2" >/dev/null; }
is() { [ "$(latest)" = "$(cat "$RUN/s/$1.latest")" ] && echo "as $1" || echo "not as $1"; }
why() { [ "$(wc -l <"$RUN/err")" = 1 ] && grep -qE '^the service did not start: .*[^ ]' "$RUN/err" && echo "one line, and why" || echo "not one line that says why"; }
place() {
  rm -rf "$LIVE" "$COPY"
  [ "$1" = - ] || put "$RUN/s/$1" "$LIVE"
  [ "$2" = - ] || put "$RUN/s/$2" "$COPY"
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

git clone -q --no-hardlinks "$CHECKOUT" "$L"
rm -rf "$COPY"
cp -a "$CHECKOUT/service/deps" "$CHECKOUT/service/_build" "$L/service/" && (cd "$L/service" && mix compile)
keep() { latest >"$RUN/s/$1.latest"; end stopped; clear; mv "$LIVE" "$RUN/s/$1"; }
start; send propose lending.org; db accept TRF-1; send propose loan.org; keep proposed
place proposed -; start; db accept TRF-2; keep accepted
```

## Once it has started

1. `place proposed -; start; db accept TRF-2; W=$(latest); end killed; start; [ "$(latest)" = "$W" ] && echo same; db show UL-2; end stopped; clear`: "same", and UL-2 is "Accepted since" a version: the service killed right after Loan was accepted through it, the next start is on that records store, and Loan still stands, as `BR-256 §1: However the service ends, nothing it started still holds its records store` and `UC-232 §4: Start the records service` say.
2. `for w in stopped interrupted; do place accepted -; [ $w = interrupted ] && start terminal || start; again $w; end $w; clear; done`: "stopped: as accepted" and "interrupted: as accepted", as `BR-256: However the service ends, nothing it started still holds its records store` says.

## While it starts

3. `for c in - proposed; do for w in killed stopped interrupted; do place accepted $c; [ $w = interrupted ] && opening terminal || opening; again $w; end stopped; clear; done; done`: six times "opened, no answer yet", then the way and ": as accepted", the first three with no copy in the worktree and the last three with an older one, which the start compares, as `BR-256 §2: However the service ends, nothing it started still holds its records store` and `UC-232 §4: Start the records service` say. Where it says "answered already", the service was ended too late to show this: run that one again.

## What it started

4. `for w in stopped interrupted killed; do place accepted -; [ $w = interrupted ] && start terminal || start; [ -n "$(holders "$LIVE")" ] && echo held; end $w; for _ in $(seq 20); do [ -z "$(holders "$LIVE")" ] && break; sleep 0.5; done; echo "$w: $(holders "$LIVE" | wc -l)"; clear; done`: "held" each time, then "stopped: 0", "interrupted: 0" and "killed: 0": with no service started again, nothing holds the records store ten seconds after the service ended, as `BR-256 §3: However the service ends, nothing it started still holds its records store` says.

## The service has not ended

5. `place accepted -; start; H=$(holders "$LIVE"); FIRST=$S; fails RECS_PORT=$OTHER; why; S=$FIRST; is accepted; [ "$(holders "$LIVE")" = "$H" ] && echo "still held by the first"; end stopped; clear`: the second service's status is 1, its standard output is empty, and `why` says "one line, and why"; then "as accepted" and "still held by the first": the first runs on, as `BR-256 §4: However the service ends, nothing it started still holds its records store`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.

When done, close the terminal with `exec 8>&-`, see that `clear` prints nothing and that `pgrep -f "^$R "` prints nothing, and remove what the checks made: `rm -rf "$RUN"`.
