# Epic 2, user story 5: the reification checks

A copy that holds everything and more replaces the records store.

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on the port the set-up names, but for the port each service picks for its `relate serve`. Before the set-up, see that `ss -ltn` does not list that port; where it does, take another, never 4790, 4791, 17687 or 17688. The checks are for the service as `ADR-206: Run relate serve as the one writer of the records store` says it is, which picks the port of its `relate serve` itself: started on one from before that, the set-up would reach for port 17687, where the live one listens, so run it on no such revision. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

`$L` plays the lending library's repository, its file holding "lending-library-7k3m9x2q"; `$LIVE` is the folder that file names, and `$COPY` the copy in the worktree.

What the set-up's functions do: `serves PID` gives the process of each `relate serve` started from that one, `$S` being the service last started; `place LIVE COPY` puts one of the states in each place, or nothing for "-", and makes the folder each needs; `start DIR [VAR=value]` starts the service in the checkout DIR and waits for its answer; `fails DIR [VAR=value]` starts it, waits for it to end and prints its exit status and its two streams, or says that it had not ended after 120 seconds, which is no start that ended; `is STATE` says whether the service runs on the records of that state, by the version of their latest record change; `sums DIR` gives the checksum of each file of a records store, but for its lock files and for two statistics in its manifest, which a writer may change where it writes no record change; `bare DIR` removes the lock files of a records store, as a checkout brings none. Each check that ends with the service running is followed by `stop`.

The states, each a records store the set-up makes through the service, are: proposed (the words of lending stand, and Loan is proposed); accepted (from proposed, Loan accepted); renewed (from proposed, "A loan renews twice" accepted); opened (from accepted, one more open proposal, "Renew loans for a fixed period"); abandoned (from opened, that proposal abandoned); revised (from proposed, the proposal of Loan revised); retiring (from proposed, an open proposal to retire a use case); reworded (from retiring, that proposal's title and reason revised). After the set-up, `wc -l "$RUN"/s/*.latest` gives 1 for each state, and `sort -u "$RUN"/s/*.latest | wc -l` gives as many lines as there are states.

```bash
CHECKOUT=...   # the scratch checkout of the merged revision, an absolute path
RELATE=...     # the relate binary, an absolute path: .relate/bin/relate of the main checkout
PORT=4801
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
bare() { find "$1" -name '.cypherlite.*' -delete; }
place() {
  rm -rf "$LIVE" "$COPY"
  [ "$1" = - ] || put "$RUN/s/$1" "$LIVE"
  [ "$2" = - ] || put "$RUN/s/$2" "$COPY"
}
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
cat >"$RUN/f/renews.org" <<'E'
#+TITLE: Renew a loan twice
#+SOURCE_RECORD: ?return

* ?renews A loan renews twice
:PROPERTIES:
:KIND: BR
:END:
Rule: A book is renewed twice.

* ?return Return a book
:PROPERTIES:
:KIND: UC
:CITES: ?renews from 1
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The librarian takes the book back, or renews it as [[?renews]] gives.
E
cat >"$RUN/f/fixed.org" <<'E'
#+TITLE: Renew loans for a fixed period
#+SOURCE_RECORD: ?fixed

* ?fixed Renew a loan for a fixed period
:PROPERTIES:
:KIND: UC
:SUPERSEDES: UC-3
:USES: UL-2 from 1
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The librarian moves the due date of the [[UL-2][loan]] by fourteen days.
E
cat >"$RUN/f/loan-1.org" <<'E'
#+REVISES: TRF-2

* UL-2 Loan
:PROPERTIES:
:KIND: UL
:BELONGS_TO: BC-1
:USES: UL-1
:END:
A book lent to a [[UL-1][borrower]], due back in fourteen days.
E
cat >"$RUN/f/shelve-1.org" <<'E'
#+REVISES: TRF-3
#+TITLE: Shelve no book by hand

* Retire UC-2 Shelve a returned book
A machine puts each book back.
E

N=lending-library-7k3m9x2q
STORES=$RUN/home/.local/share/the-recs-files/stores
LIVE=$STORES/$N
COPY=$L/records/store
library "$L"
git -C "$L" branch old
echo "$N" >"$L/docs/records-store.name"
git -C "$L" add docs/records-store.name; git -C "$L" commit -qm "Name the records store's folder"

begin() { [ "$1" = - ] || put "$RUN/s/$1" "$RUN/s/$2"; start "$L" RECS_STORE="$RUN/s/$2"; }
end() { latest >"$RUN/s/$1.latest"; stop; }
begin - proposed; send propose lending.org; db accept TRF-1; send propose loan.org; end proposed
begin proposed accepted; db accept TRF-2; end accepted
begin proposed renewed; send propose renews.org; db accept TRF-3; end renewed
begin accepted opened; send supersede fixed.org; end opened
begin opened abandoned; db abandon TRF-3; end abandoned
begin proposed revised; send revise loan-1.org; end revised
begin proposed retiring; db retire UC-2 --reason "No one shelves by hand." --title "Shelve no book"; end retiring
begin retiring reworded; send revise shelve-1.org; end reworded
```

## The copy replaces the records store the service writes

1. `place proposed accepted; start "$L"; is accepted; db show UL-2`: "as accepted", and UL-2 is "Accepted since" a version: the copy, which holds every record change the records store held and one it lacked, replaced it, as `BR-249 §1: Starting the records service loses no record change` and `UC-231 §3b, §3b1: Start the records service` say.
2. `place proposed opened; start "$L"; is opened; db show UL-2; db proposals`: "as opened", UL-2 is "Accepted since" a version, and "TRF-3: Renew loans for a fixed period" is open: a copy that holds more than one record change the records store lacks replaces it, as `BR-249: Starting the records service loses no record change` and `UC-231 §3b, §3b1: Start the records service` say.
3. `place accepted opened; start "$L"; is opened; db proposals`: "as opened", and "TRF-3: Renew loans for a fixed period" is open: a record change that only makes a proposal is one the records store lacked, so the copy replaced it, as `BR-249: Starting the records service loses no record change` says.
4. `place proposed revised; start "$L"; is revised; db show UL-2`: "as revised", and the text says "due back in fourteen days": the copy holds the record change that made the proposal and the one that revised it, and the records store only the first, as `BR-249: Starting the records service loses no record change` says.
5. `place retiring reworded; start "$L"; is reworded; db proposal TRF-3`: "as reworded", and the title of the proposal is "Shelve no book by hand", as `BR-249: Starting the records service loses no record change` says of a record change that revises a proposal and no record.
6. `place opened abandoned; start "$L"; is abandoned; db proposals`: "as abandoned", and "No open proposals.", as `BR-249: Starting the records service loses no record change` says of a record change that abandons a proposal.
7. `place proposed accepted; git -C "$L" add records/store; git -C "$L" commit -qm "A copy of the records store"; git clone -q "$L" "$RUN/mara"; fit "$RUN/mara"; find "$RUN/mara/records/store" -name ".cypherlite.*"; start "$RUN/mara"; is accepted; stop; git -C "$RUN/mara" status --short; rm -rf "$RUN/mara"; git -C "$L" reset -q --hard HEAD~1`: the find prints nothing, as a checkout brings no lock files; then "as accepted", and the git status prints nothing, as `BR-249 §1: Starting the records service loses no record change` and `UC-231 §3b, §3b1: Start the records service` say.
8. `place renewed proposed; put "$RUN/s/proposed" "$RUN/srv/library/store"; rm -rf "$COPY"; put "$RUN/s/accepted" "$COPY"; sums "$LIVE" >"$RUN/a"; start "$L" RECS_STORE="$RUN/srv/library/store"; is accepted; stop; sums "$LIVE" | diff "$RUN/a" -; rm -rf "$RUN/srv"`: "as accepted", and the diff prints nothing: the copy replaced the records store in the folder RECS_STORE names, the one the service writes, and not the one in the folder the file names, as `BR-249: Starting the records service loses no record change` says.
9. `place - -; start "$L"; stop; put "$RUN/s/accepted" "$COPY"; start "$L"; is accepted; db show UL-2`: "as accepted", and UL-2 is "Accepted since" a version: a copy that comes after a first start made a new, empty records store holds every record change that one holds, which is none, and replaces it, as `BR-249: Starting the records service loses no record change` and `UC-231 §3b, §3b1: Start the records service` say.

## No start loses a record change

10. `place proposed accepted; start "$L"; is accepted; db retire UC-2 --reason "No one shelves by hand." --title "Shelve no book"; W=$(latest); stop; start "$L"; [ "$(latest)" = "$W" ] && echo same; stop; start "$L"; [ "$(latest)" = "$W" ] && echo same`: "as accepted", then "same" twice: once the copy has replaced the records store, a start beside that copy keeps the record change made since, as a start at which the copy replaced the records store again would lose it, as `BR-249 §8: Starting the records service loses no record change` says.
11. `place accepted proposed; start "$L"; is accepted; stop; start "$L"; is accepted; db show UL-2`: "as accepted" twice, and UL-2 is "Accepted since" a version: a copy that lacks a record change does not replace the records store, as `BR-249 §8: Starting the records service loses no record change` says.
12. `place proposed renewed; put "$RUN/s/accepted" "$RUN/other"; start "$L"; is renewed; stop; rm -rf "$COPY"; mv "$RUN/other" "$COPY"; sums "$LIVE" >"$RUN/a"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -`: "as renewed"; then the status is 1 and the diff prints nothing: the records store the first copy made is compared with the next as any other, and each holds a record change the other lacks, as `BR-249: Starting the records service loses no record change` says.
13. For each of the seconds 0.3, 0.6, 1, 1.5, 2, 3 and 5: `place proposed accepted; ( service "$L" >"$RUN/out" 2>"$RUN/err" ) & S=$!; sleep SECONDS; kill -9 $S; pkill -9 -f "^$R "; start "$L"; is accepted; stop`: each says "as accepted": wherever the first start was cut off, the next runs on a records store that holds every record change either held, as `UC-231: Start the records service` says in its minimal and its success guarantee.

## The copy made while the service runs

14. `place proposed -; start "$L"; is proposed; db accept TRF-2; W=$(latest); mkdir -p "$(dirname "$COPY")"; rel clone "$LIVE" "$COPY"; echo $?; db show UL-2; stop; rm -rf "$LIVE"; put "$RUN/s/proposed" "$LIVE"; start "$L"; [ "$(latest)" = "$W" ] && echo same`: "as proposed", then 0 while the service runs, which answers after it that UL-2 is "Accepted since" a version; then "same": the copy `relate clone` made holds the record change the older records store lacks, and replaces it, as `ADR-203 §Decision: Copy the records store with relate clone while the service runs` and `BR-249 §1: Starting the records service loses no record change` say.

When done, remove what the checks made: `rm -rf "$RUN"`, once `pgrep -f "^$R "` prints nothing.
