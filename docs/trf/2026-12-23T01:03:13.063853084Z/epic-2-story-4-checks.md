# Epic 2, user story 4: the reification checks

With no records store yet, the copy becomes the records store.

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on the port the set-up names, but for the port each service picks for its `relate serve`. Before the set-up, see that `ss -ltn` does not list that port; where it does, take another, never 4790, 4791, 17687 or 17688. The checks are for the service as `ADR-206: Run relate serve as the one writer of the records store` says it is, which picks the port of its `relate serve` itself: started on one from before that, the set-up would reach for port 17687, where the live one listens, so run it on no such revision. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

`$L` plays the lending library's repository, its file holding "lending-library-7k3m9x2q"; `$LIVE` is the folder that file names, and `$COPY` the copy in the worktree.

What the set-up's functions do: `serves PID` gives the process of each `relate serve` started from that one, `$S` being the service last started; `place LIVE COPY` puts one of the states in each place, or nothing for "-", and makes the folder each needs; `start DIR [VAR=value]` starts the service in the checkout DIR and waits for its answer; `fails DIR [VAR=value]` starts it, waits for it to end and prints its exit status and its two streams, or says that it had not ended after 120 seconds, which is no start that ended; `is STATE` says whether the service runs on the records of that state, by the version of their latest record change; `sums DIR` gives the checksum of each file of a records store, but for its lock files and for two statistics in its manifest, which a writer may change where it writes no record change; `why` says whether standard error of the last start holds one line, "the service did not start: " and why; `bare DIR` removes the lock files of a records store, as a checkout brings none. Each check that ends with the service running is followed by `stop`.

The states, each a records store the set-up makes through the service, are: proposed (the words of lending stand, and Loan is proposed); accepted (from proposed, Loan accepted); renewed (from proposed, "A loan renews twice" accepted); opened (from accepted, one more open proposal, "Renew loans for a fixed period"); revised (from proposed, the proposal of Loan revised). After the set-up, `wc -l "$RUN"/s/*.latest` gives 1 for each state, and `sort -u "$RUN"/s/*.latest | wc -l` gives as many lines as there are states.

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
why() { [ "$(wc -l <"$RUN/err")" = 1 ] && grep -qE '^the service did not start: .*[^ ]' "$RUN/err" && echo "one line, and why" || echo "not one line that says why"; }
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
begin proposed revised; send revise loan-1.org; end revised
```

## The copy becomes the records store the service writes

1. `place - accepted; rm -rf "$RUN/home/.local"; start "$L"; is accepted; db show UL-2; ls "$LIVE"`: "as accepted", UL-2 is "Accepted since" a version, and the files of a records store are at `$LIVE`: the copy became the records store the service writes, not an empty one, as `BR-249 §5: Starting the records service loses no record change` and `BR-253 §2: A first start with no copy makes an empty records store` say.
2. `place - accepted; git -C "$L" add records/store; git -C "$L" commit -qm "A copy of the records store"; git clone -q "$L" "$RUN/mara"; fit "$RUN/mara"; find "$RUN/mara/records/store" -name ".cypherlite.*"; start "$RUN/mara"; is accepted; db show UL-2; stop; git -C "$RUN/mara" status --short; ls "$LIVE"; rm -rf "$RUN/mara"; git -C "$L" reset -q --hard HEAD~1`: the find prints nothing, as a checkout brings no lock files; then "as accepted", UL-2 is "Accepted since" a version, the git status prints nothing, and the files of a records store are at `$LIVE`, as `BR-249 §5: Starting the records service loses no record change` and `BR-253 §2: A first start with no copy makes an empty records store` say.
3. `place - accepted; sums "$COPY" >"$RUN/b"; start "$L"; is accepted; db retire UC-2 --reason "No one shelves by hand." --title "Shelve no book"; W=$(latest); stop; sums "$COPY" | diff "$RUN/b" -; start "$L"; [ "$(latest)" = "$W" ] && echo same`: "as accepted", the diff prints nothing, and "same": the service writes the records store it made of the copy, and no file of it in the repository, as `BR-250 §1: The records store is kept outside the repository by default` says, and the next start keeps the record change made since, as `BR-249: Starting the records service loses no record change` says.
4. `place - opened; start "$L"; is opened; db proposals; stop; place - revised; start "$L"; is revised; db show UL-2`: "as opened", and "TRF-3: Renew loans for a fixed period" is open; then "as revised", and the text says "due back in fourteen days": the record changes that make and revise a proposal come with the copy, as `BR-249 §5: Starting the records service loses no record change` says.
5. `place - accepted; start "$L" RECS_STORE="$RUN/srv/library/store"; is accepted; stop; ls "$RUN/srv/library/store"; ls "$LIVE"; rm -rf "$RUN/srv"`, no folder being at `$RUN/srv` before: "as accepted", the files of a records store in the folder RECS_STORE names, and `$LIVE` is not there: the copy becomes the records store the service writes, wherever its folder is, as `BR-249 §5: Starting the records service loses no record change` says.
6. `place - accepted; mkdir -p "$LIVE"; start "$L"; is accepted`: "as accepted": an empty folder holds no records store, as `BR-249 §5: Starting the records service loses no record change` and `BR-253 §2: A first start with no copy makes an empty records store` say.
7. `place accepted renewed; mv "$LIVE" "$RUN/moved"; start "$L"; is renewed; rm -rf "$RUN/moved"`: "as renewed": with the records store the service writes moved to another folder, as `UI-133: The reply the service gives when it refuses to start` says to do, the copy becomes the one it writes, as `BR-249 §5: Starting the records service loses no record change` says.

## A start that is refused, or cut off

8. `place - accepted; cp "$COPY/manifest.json" "$RUN/manifest"; sed -i "1i <<<<<<< HEAD" "$COPY/manifest.json"; sums "$COPY" >"$RUN/b"; fails "$L"; why; sums "$COPY" | diff "$RUN/b" -; cp "$RUN/manifest" "$COPY/manifest.json"; start "$L"; is accepted`: the status is 1, standard output is empty, and `why` says "one line, and why", and the diff prints nothing; then "as accepted": the service does not start on an empty records store beside a copy it cannot read, as `UC-231 §3e, §3e1: Start the records service` says, and once the copy can be read it becomes the records store, as `BR-249 §5: Starting the records service loses no record change` says.
9. For each of the seconds 0.3, 0.6, 1, 1.5, 2, 3 and 5: `place - accepted; ( service "$L" >"$RUN/out" 2>"$RUN/err" ) & S=$!; sleep SECONDS; kill -9 $S; pkill -9 -f "^$R "; start "$L"; is accepted; stop`: each says "as accepted": wherever the first start was cut off, the next runs on a records store that holds every record change the copy held, as `UC-231: Start the records service` says in its minimal and its success guarantee.

## The copy made while the service runs

10. `place proposed -; start "$L"; is proposed; mkdir -p "$(dirname "$COPY")"; rel clone "$LIVE" "$COPY"; echo $?; db accept TRF-2; stop; rm -rf "$LIVE"; start "$L"; is proposed`: "as proposed", then 0 while the service runs, and the service answers after it; then "as proposed" again: the copy `relate clone` made becomes the records store, with the records as they were when it was made, as `ADR-203 §Decision: Copy the records store with relate clone while the service runs` and `BR-249 §5: Starting the records service loses no record change` say.

When done, remove what the checks made: `rm -rf "$RUN"`, once `pgrep -f "^$R "` prints nothing.
