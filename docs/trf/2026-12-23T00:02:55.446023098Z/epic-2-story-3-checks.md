# Epic 2, user story 3: the reification checks

The service compares its records store with the copy, and starts on its own or refuses.

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on the four ports the set-up names. Before the set-up, see that `ss -ltn` lists none of the ports it takes; where it does, take others, never 4790, 4791, 17687 or 17688. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

`$L` plays the lending library's repository, its file holding "lending-library-7k3m9x2q"; `$LIVE` is the folder that file names, and `$COPY` the copy in the worktree.

What the set-up's functions do: `place LIVE COPY` puts one of the states in each place, or nothing for "-", and makes the folder each needs; `start DIR [VAR=value]` starts the service in the checkout DIR and waits for its answer; `fails DIR [VAR=value]` starts it, waits for it to end and prints its exit status and its two streams, or says that it had not ended after 120 seconds, which is no start that ended; `is STATE` says whether the service runs on the records of that state, by the version of their latest record change; `sums DIR` gives the checksum of each file of a records store, but for its lock files and for two statistics in its manifest, which a writer may change where it writes no record change; `why` says whether standard error of the last start holds one line, "the service did not start: " and why; `far STATE` starts a `relate serve` that no service starts, on a records store of its own at `$RUN/far` and on port `$BOLT2`, and `unfar` stops it; `start "$L" $FAR` tells the service to use it; `bare DIR` removes the lock files of a records store, as a checkout brings none. Each check that ends with the service running is followed by `stop`.

The states, each a records store the set-up makes through the service, are: proposed (the words of lending stand, and Loan is proposed); accepted (from proposed, Loan accepted); renewed (from proposed, "A loan renews twice" accepted); opened (from accepted, one more open proposal, "Renew loans for a fixed period"); abandoned (from opened, that proposal abandoned); revised (from proposed, the proposal of Loan revised); retiring (from proposed, an open proposal to retire a use case); reworded (from retiring, that proposal's title and reason revised); reworded-twice (from reworded, both revised once more). After the set-up, `wc -l "$RUN"/s/*.latest` gives 1 for each state, and `sort -u "$RUN"/s/*.latest | wc -l` gives as many lines as there are states.

```bash
CHECKOUT=...   # the scratch checkout of the merged revision, an absolute path
RELATE=...     # the relate binary, an absolute path: .relate/bin/relate of the main checkout
PORT=4801 PORT2=4802 BOLT=17801 BOLT2=17802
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
  cd "$dir/service" && exec env -u RECS_STORE -u XDG_DATA_HOME -u RECS_RUN_RELATE HOME="$RUN/home" RECS_RELATE_BIN="$R" \
    RECS_PORT=$PORT RECS_RELATE_ADDRESS=bolt://127.0.0.1:$BOLT "$@" mix run --no-halt </dev/null
}
start() {
  ( service "$@" >"$RUN/out" 2>"$RUN/err" ) & S=$!
  for _ in $(seq 240); do
    kill -0 $S 2>/dev/null || { wait $S; echo "ended $?"; cat "$RUN/err"; return 1; }
    curl -s -o /dev/null "127.0.0.1:$PORT/projections/UL" && return 0
    sleep 0.5
  done
  echo "no answer after 120 s"; return 2
}
stop() {
  kill $S 2>/dev/null; wait $S 2>/dev/null
  for _ in $(seq 100); do pgrep -f "^$R serve.*$BOLT" >/dev/null || return 0; sleep 0.2; done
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
FAR="RECS_RUN_RELATE=no RECS_RELATE_ADDRESS=bolt://127.0.0.1:$BOLT2"
far() {
  rm -rf "$RUN/far"; put "$RUN/s/$1" "$RUN/far"
  ( exec env HOME="$RUN/home" "$R" serve --database "$RUN/far" --bolt $BOLT2 --auth none >"$RUN/far.log" 2>&1 ) & F=$!
  for _ in $(seq 50); do nc -z 127.0.0.1 $BOLT2 && break; sleep 0.2; done; sleep 1
}
unfar() { kill $F; wait $F 2>/dev/null; }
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
sed -e 's/by hand/at all/' -e 's/A machine/The borrower/' "$RUN/f/shelve-1.org" >"$RUN/f/shelve-2.org"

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
begin reworded reworded-twice; send revise shelve-2.org; end reworded-twice
```

## It starts on the records store it writes

1. `place accepted proposed; start "$L"; is accepted; db show UL-2`: "as accepted", and UL-2 is "Accepted since" a version: the service started on the records store it writes, as it is, as `BR-249 §2: Starting the records service loses no record change` and `UC-230 §3, §4: Start the records service` say.
2. After check 1, `stop; start "$L"; is accepted; stop; start "$L"; is accepted`: "as accepted" twice, as a start at which the copy replaced the records store would lose the record change that accepted Loan, as `BR-249 §8: Starting the records service loses no record change` says.
3. `place accepted proposed; bare "$COPY"; start "$L"; is accepted; stop; rm -rf "$COPY"; put "$RUN/s/accepted" "$COPY"; bare "$COPY"; start "$L"; is accepted`: "as accepted" twice: an older copy and one that holds the same record changes, each as a checkout brings it, with no lock files, leave the service on the records store it writes, as `BR-249 §2: Starting the records service loses no record change` and `UC-230 §3, §4: Start the records service` say.
4. `place accepted accepted; start "$L"; is accepted`: "as accepted": the copy holds no record change the records store lacks, so the service starts on the records store as it is, as `BR-249: Starting the records service loses no record change` says.
5. `place accepted -; start "$L"; is accepted; ls "$COPY"`: "as accepted", and there is still no copy, as `BR-249 §4: Starting the records service loses no record change` and `UC-230 §3a: Start the records service` say.
6. `place opened accepted; start "$L"; is opened; db proposals`: "as opened", and the reply lists "TRF-3: Renew loans for a fixed period" as open, as `BR-249 §6: Starting the records service loses no record change` says.
7. `place revised proposed; start "$L"; is revised; db show UL-2`: "as revised", and the text says "due back in fourteen days", as `BR-249 §7: Starting the records service loses no record change` says.
8. `place reworded-twice reworded; start "$L"; is reworded-twice; db proposal TRF-3`: "as reworded-twice", and the title of the proposal is "Shelve no book at all": the records store holds the latest record change of the copy, a revision that wrote no record and that a later one replaced, as `BR-249 §7: Starting the records service loses no record change` says.
9. `place abandoned opened; start "$L"; is abandoned; db proposals`: "as abandoned", and "No open proposals.", as `BR-249: Starting the records service loses no record change` says of a record change that abandons a proposal.

## Each holds a record change the other lacks

10. `place accepted renewed; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -; printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$LIVE" "$COPY" | diff - "$RUN/err"`: the status is 1, standard output is empty, and no diff prints a line: the reply is the one given, and both are left as they were, as `BR-249 §3: Starting the records service loses no record change`, `UC-230 §3c, §3c1: Start the records service`, `UI-133: The reply the service gives when it refuses to start`, `IO-185 §1: Exit status and stream of a start that fails` and, the service being told to use no `relate serve` that runs elsewhere, `BR-255 §4: The records service compares nothing where its relate serve runs elsewhere` say.
11. After check 10, `fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -; printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$LIVE" "$COPY" | diff - "$RUN/err"`: the same again: the refused start changed nothing the next one reads, as `BR-249 §3: Starting the records service loses no record change` and `UC-230 §3c1: Start the records service` say.
12. After check 11, `mv "$COPY" "$RUN/moved"; start "$L"; is accepted; rm -rf "$RUN/moved"`: "as accepted": with the copy moved, the service starts on the records store it writes, as `UI-133: The reply the service gives when it refuses to start` and `BR-249 §4: Starting the records service loses no record change` say.
13. `place accepted renewed; bare "$COPY"; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -; printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$LIVE" "$COPY" | diff - "$RUN/err"`: the status is 1, standard output is empty, and no diff prints a line: a copy as a checkout brings it, with no lock files, is compared as any other, as `BR-249 §3: Starting the records service loses no record change` and `UI-133: The reply the service gives when it refuses to start` say.
14. `place reworded renewed; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -; printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$LIVE" "$COPY" | diff - "$RUN/err"`: the status is 1, standard output is empty, and no diff prints a line, the records store holding record changes that make and revise a proposal and the copy one that accepts another, as `BR-249: Starting the records service loses no record change` says of record changes that make or revise a proposal.
15. `place revised accepted; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -; printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$LIVE" "$COPY" | diff - "$RUN/err"`: the status is 1, standard output is empty, and no diff prints a line: the records store holds a revision of the proposal of Loan, and the copy the record change that accepted it as it was, as `BR-249: Starting the records service loses no record change` says.
16. `place abandoned retiring; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -; printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$LIVE" "$COPY" | diff - "$RUN/err"`: the status is 1, standard output is empty, and no diff prints a line, the two having each made a proposal numbered TRF-3 of its own, as `BR-249: Starting the records service loses no record change` says.
17. `place - renewed; put "$RUN/s/accepted" "$RUN/srv/library/store"; fails "$L" RECS_STORE="$RUN/srv/library/store"; printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$RUN/srv/library/store" "$COPY" | diff - "$RUN/err"; ls "$LIVE"; rm -rf "$RUN/srv"`: the status is 1, standard output is empty, the diff prints nothing, and `$LIVE` is not there: the records store compared, and named in the reply, is the one the service writes, as `BR-249: Starting the records service loses no record change` and `UI-133: The reply the service gives when it refuses to start` say.

## The copy cannot be read

18. `place accepted proposed; sed -i "1i <<<<<<< HEAD" "$COPY/manifest.json"; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; why; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -`: the status is 1, standard output is empty, and `why` says "one line, and why", and neither diff prints a line, as `UC-230 §3e, §3e1: Start the records service` says, in the words of `UI-137: The reply the service gives when a start fails`.
19. `place accepted proposed; rm "$COPY"/nodes/*; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; why; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -; rm -rf "$COPY"; start "$L"; is accepted`: the status is 1, standard output is empty, and `why` says "one line, and why", and neither diff prints a line; then "as accepted", the refused start having left the records store as it was, as `UC-230 §3e, §3e1, §3a: Start the records service` says.

## Neither a records store nor a copy

20. `place - -; start "$L"; for k in BC UL UC BR UI SG IO DD ADR PERF; do db projection $k; db projection $k --proposed; done; db proposals`: each reply says that none stands or that none is proposed, and the last is "No open proposals.": the records store is new and holds no record, as `BR-253 §1: A first start with no copy makes an empty records store` and `UC-230 §3d, §3d1: Start the records service` say.
21. After check 20, `send propose lending.org; db accept TRF-1; W=$(latest); stop; start "$L"; [ "$(latest)" = "$W" ] && echo same`: "same": the records store the first start made is the one the next start is on, as `UC-230 §3a, §4: Start the records service` says.

## A `relate serve` that runs elsewhere

22. `place - proposed; sums "$COPY" >"$RUN/b"; far accepted; start "$L" $FAR; is accepted; db show UL-2; stop; sums "$COPY" | diff "$RUN/b" -; ls "$LIVE"; unfar`: "as accepted", UL-2 is "Accepted since" a version, the diff prints nothing, and `$LIVE` is not there, as `BR-255 §1: The records service compares nothing where its relate serve runs elsewhere` says.
23. `place - renewed; sums "$COPY" >"$RUN/b"; far accepted; start "$L" $FAR; is accepted; stop; sums "$COPY" | diff "$RUN/b" -; start "$L" $FAR; is accepted; stop; unfar`: "as accepted" twice, and the diff prints nothing: both are left as they were, as `BR-255 §2: The records service compares nothing where its relate serve runs elsewhere` says.
24. `place renewed accepted; sums "$LIVE" >"$RUN/a"; far proposed; start "$L" $FAR; is proposed; stop; sums "$LIVE" | diff "$RUN/a" -; unfar`: "as proposed", and the diff prints nothing: a copy that holds everything that records store holds, and more, replaces it with none, and the records store in the folder the file names is not looked for, as `BR-255: The records service compares nothing where its relate serve runs elsewhere` says.
25. `place - proposed; sed -i "1i <<<<<<< HEAD" "$COPY/manifest.json"; far accepted; start "$L" $FAR; is accepted; stop; unfar`: "as accepted": the service compares that records store with no copy, so one that cannot be read does not keep it from starting, as `BR-255: The records service compares nothing where its relate serve runs elsewhere` says.

## The copy

26. `place proposed -; start "$L"; is proposed; mkdir -p "$(dirname "$COPY")"; rel clone "$LIVE" "$COPY"; echo $?; db accept TRF-2; W=$(latest); stop; start "$L"; [ "$(latest)" = "$W" ] && echo same`: "as proposed", then 0 while the service runs, and "same": the record change made after the copy is in the records store the service writes, and starting beside the older copy keeps it, as `ADR-203 §Decision: Copy the records store with relate clone while the service runs` and `BR-249 §2: Starting the records service loses no record change` say.
27. Read each line `cd "$CHECKOUT" && git grep -nI "records/store" -- AGENTS.md README.md CONTRIBUTING.md service recs_db` prints: each that says how the copy at records/store is made says that `relate clone` makes it while the service runs, and none has its files copied another way, or the service stopped for it, as `ADR-203 §Decision: Copy the records store with relate clone while the service runs` says of the copy `BR-249: Starting the records service loses no record change` places there.

When done, remove what the checks made: `rm -rf "$RUN"`, once `pgrep -f "^$R "` prints nothing.
