# Epic 2: the reification checks

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on 4801, 4802 and 17801, but for the port each service picks for its `relate serve`. Before the set-up, see that `ss -ltn` lists none of those three ports; where it does, take others, never 4790, 4791, 17687 or 17688. The checks are for the service as `ADR-206: Run relate serve as the one writer of the records store` says it is, which picks the port of its `relate serve` itself: started on one from before that, the set-up would reach for port 17687, where the live one listens, so run it on no such revision. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

`$L` plays the lending library's repository, its file holding "lending-library-7k3m9x2q"; `$LIVE` is the folder that file names, and `$COPY` the copy in the worktree. The environment variable RECS_STORE, where it is an absolute path, names the folder instead, whatever name the file holds, as `BR-254: RECS_STORE names another folder for the records store` says; `start` and `fails` leave it not set unless they are given it.

What the set-up's functions do: `place LIVE COPY` puts one of the records stores the set-up made in each place, or nothing for "-"; `start DIR [VAR=value]` starts the service in the checkout DIR and waits for its answer; `fails DIR [VAR=value]` starts it, waits for it to end and prints its exit status and its two streams, or says that it had not ended after 120 seconds, which is no start that ended; `is STATE` says whether the service runs on the records of that state, by the version of their latest record change; `sums DIR` gives the checksum of each file of a records store, but for its lock files and for two statistics in its manifest, which a writer may change where it writes no record change; `serves PID` gives the process of each `relate serve` started from that one, `$S` being the service last started; `hears PID` gives each address a process listens on; `hold STATE PORT` starts a `relate serve` no service starts, on a records store of its own at `$RUN/held`, at that port, and `unhold` ends it. Each check that ends with the service running is followed by `stop`.

The records stores made, each going on from another: proposed (Loan only proposed); accepted (from proposed, Loan accepted); renewed (from proposed, "A loan renews twice" accepted); opened (from accepted, one more open proposal); abandoned (from opened, that proposal abandoned); revised (from proposed, the proposal of Loan revised); retiring (from proposed, an open proposal to retire a use case); reworded and reworded-twice (from retiring, that proposal's title and reason revised once, and once more).

```bash
CHECKOUT=...   # the scratch checkout of the merged revision, an absolute path
RELATE=...     # the relate binary, an absolute path: .relate/bin/relate of the main checkout
export MIX_HOME="$(cd "$CHECKOUT/service" && elixir -e 'Application.ensure_all_started(:mix); IO.puts Mix.Utils.mix_home()')"
export HEX_HOME="${HEX_HOME:-$HOME/.hex}"
PATH="$(cd "$CHECKOUT/service" && dirname "$(asdf which mix)"):$(cd "$CHECKOUT/service" && dirname "$(asdf which erl)"):$PATH"
(cd "$CHECKOUT/service" && mix deps.get && mix compile) && (cd "$CHECKOUT/recs_db" && mix escript.build)

RUN=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/recs-checks.XXXXXX")" && pwd -P)
mkdir -p "$RUN/bin" "$RUN/home" "$RUN/s" "$RUN/f" "$RUN/sent"
ln -s "$RELATE" "$RUN/bin/relate"
R=$RUN/bin/relate
L=$RUN/library
PORT=4801 PORT2=4802 BOLT=17801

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
    kill -0 $S 2>/dev/null || { wait $S; RC=$?; echo "ended $RC"; cat "$RUN/err"; return 1; }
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
db() { (cd "$CHECKOUT/recs_db" && RECS_SERVICE=http://127.0.0.1:$PORT ./recs-db "$@"); }
send() { local c; c=$(mktemp "$RUN/sent/XXXXXX.org"); cp "$RUN/f/$2" "$c"; db "$1" "$c"; }
latest() { db since 2026-01-01T00:00:00.000000000Z | head -1; }
put() { rm -rf "$2"; mkdir -p "$(dirname "$2")"; rel clone "$1" "$2" >/dev/null; }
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
LIVE=$RUN/home/.local/share/the-recs-files/stores/$N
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

place() {
  rm -rf "$LIVE" "$COPY"
  [ "$1" = - ] || put "$RUN/s/$1" "$LIVE"
  [ "$2" = - ] || put "$RUN/s/$2" "$COPY"
}
is() { [ "$(latest)" = "$(cat "$RUN/s/$1.latest")" ] && echo "as $1" || echo "not as $1"; }
sums() {
  (cd "$1" && find . -type f ! -name '.cypherlite.*' | LC_ALL=C sort | while read -r f; do
    echo "$f $(LC_ALL=C grep -avE '"bytes_per_(node|rel)"' "$f" | sha256sum)"
  done)
}
hears() { ss -ltnpH | grep "pid=$1," | awk '{print $4}'; }
hold() {
  put "$RUN/s/$1" "$RUN/held"
  ( exec env HOME="$RUN/home" "$R" serve --database "$RUN/held" --bolt $2 --auth none </dev/null >"$RUN/held.log" 2>&1 ) & H=$!
  for _ in $(seq 100); do [ -n "$(hears $H)" ] && return 0; sleep 0.2; done
  echo "no relate serve on $2"; cat "$RUN/held.log"; return 1
}
unhold() { kill $H 2>/dev/null; wait $H 2>/dev/null; rm -rf "$RUN/held"; }
fails() {
  ( service "$@" >"$RUN/out" 2>"$RUN/err" ) & S=$!
  for _ in $(seq 240); do kill -0 $S 2>/dev/null || break; sleep 0.5; done
  if kill -0 $S 2>/dev/null; then echo "not ended after 120 s"; stop; else wait $S; echo "status $?"; fi
  echo "standard output:"; cat "$RUN/out"; echo "standard error:"; cat "$RUN/err"
}
```

## Which records store the service starts on

1. `place proposed accepted; start "$L"; is accepted; db show UL-2`: the replies are "as accepted" and "Accepted since" with a version: the copy, which holds every record change the records store held and one it lacked, replaced it, as `BR-249 §1: Starting the records service loses no record change` and `UC-231 §3b, §3b1: Start the records service` say.
2. `place accepted proposed; start "$L"; is accepted; db show UL-2`: the replies are "as accepted" and "Accepted since" with a version: the service started on the records store it writes, as it is, as `BR-249 §2: Starting the records service loses no record change` says.
3. After check 2, `stop; start "$L"; is accepted; stop; start "$L"; is accepted`: each says "as accepted", as a start at which the copy replaced the records store would lose the record change that accepted Loan, as `BR-249 §8: Starting the records service loses no record change` says.
4. `place accepted accepted; start "$L"; is accepted`: "as accepted": the copy holds no record change the records store lacks, so the service starts on the records store as it is, as `BR-249: Starting the records service loses no record change` says.
5. `place accepted renewed; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -`: the status is 1, standard output is empty, standard error says what check 6 gives, and neither diff prints a line, both left as they were, as `BR-249 §3: Starting the records service loses no record change`, `UC-231 §3c, §3c1: Start the records service` and `IO-185 §1: Exit status and stream of a start that fails` say.
6. After check 5, `printf 'the service did not start: the records store it writes, at %s, and the copy, at %s, each hold a record change the other lacks; neither was changed\nto start on one, move the other to another folder and start the service again, then propose again what only the one you moved held\n' "$LIVE" "$COPY" | diff - "$RUN/err"` prints nothing, as `UI-133: The reply the service gives when it refuses to start` says.
7. After check 5, `mv "$COPY" "$RUN/moved"; start "$L"; is accepted; stop; place accepted renewed; rm -rf "$RUN/moved"; mv "$LIVE" "$RUN/moved"; start "$L"; is renewed; rm -rf "$RUN/moved"`: the replies are "as accepted" and "as renewed": with the one moved, the service starts on the other, as `UI-133: The reply the service gives when it refuses to start` says.
8. `place accepted -; start "$L"; is accepted; ls "$COPY"`: "as accepted", and there is still no copy, as `BR-249 §4: Starting the records service loses no record change` and `UC-231 §3a: Start the records service` say.
9. `place - accepted; git -C "$L" add records/store; git -C "$L" commit -qm "A copy of the records store"; git clone -q "$L" "$RUN/mara"; fit "$RUN/mara"; start "$RUN/mara"; is accepted; db show UL-2; ls "$LIVE"`: "as accepted", "Accepted since" with a version, and the files of a records store at `$LIVE`: the copy a fresh checkout brings, which holds no lock files, became the records store the service writes, as `BR-249 §5: Starting the records service loses no record change` and `BR-253 §2: A first start with no copy makes an empty records store` say. Then `stop; rm -rf "$RUN/mara"; git -C "$L" reset -q --hard HEAD~1`.
10. `place opened accepted; start "$L"; is opened; db proposals`: "as opened", and the reply lists "TRF-3: Renew loans for a fixed period" as open, as `BR-249 §6: Starting the records service loses no record change` says.
11. `place accepted opened; start "$L"; is opened; db proposals`: "as opened", and the reply lists "TRF-3: Renew loans for a fixed period": a record change that only makes a proposal is one the records store lacked, so the copy replaced it, as `BR-249: Starting the records service loses no record change` says.
12. `place revised proposed; start "$L"; is revised; db show UL-2`: "as revised", and the text says "due back in fourteen days", as `BR-249 §7: Starting the records service loses no record change` says.
13. `place proposed revised; start "$L"; is revised; db show UL-2`: "as revised", and the text says "due back in fourteen days": the copy holds the record change that made the proposal and the one that revised it, and the records store only the first, as `BR-249: Starting the records service loses no record change` says.
14. `place reworded-twice reworded; start "$L"; is reworded-twice; db proposal TRF-3`: "as reworded-twice", and the proposal's title is "Shelve no book at all": the records store holds the copy's latest record change, a revision that wrote no record and that a later one replaced, as `BR-249: Starting the records service loses no record change` says of a record change that revises a proposal.
15. `place retiring reworded; start "$L"; is reworded; db proposal TRF-3`: "as reworded", and the proposal's title is "Shelve no book by hand", as `BR-249: Starting the records service loses no record change` says of a record change that revises a proposal.
16. `place reworded renewed; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -`: the status is 1, standard error opens with "the service did not start: the records store it writes, at ", and neither diff prints a line, the records store holding record changes that make and revise a proposal and the copy one that accepts another, as `BR-249: Starting the records service loses no record change` says.
17. `place abandoned opened; start "$L"; is abandoned; stop; place opened abandoned; start "$L"; is abandoned; db proposals`: "as abandoned" twice, then "No open proposals.", as `BR-249: Starting the records service loses no record change` says of a record change that abandons a proposal.
18. For each of the seconds 0.3, 0.6, 1, 1.5, 2, 3 and 5, and each of `place proposed accepted` and `place - accepted`: after the `place`, `( service "$L" >"$RUN/out" 2>"$RUN/err" ) & S=$!; sleep SECONDS; kill -9 $S; pkill -9 -f "^$R "; start "$L"; is accepted; stop`: each says "as accepted": wherever the first start was cut off, the next runs on a records store that holds every record change either held, as `UC-231: Start the records service` says in its minimal and its success guarantee.

## Where the records store is kept, and what names its folder

19. `place - -; start "$L"; send propose lending.org; ls "$LIVE"; find "$L" -name '.cypherlite*'; ls "$COPY"; git -C "$L" status --short`: the files of a records store are at `$LIVE`, under `$RUN/home/.local/share/the-recs-files/stores/`, the find and the git status print nothing, and `$COPY` is not there: no file of it is in the repository, as `BR-250 §1: The records store is kept outside the repository by default` says.
20. `place accepted -; mkdir -p "$RUN/srv/library"; put "$RUN/s/renewed" "$RUN/srv/library/store"; sums "$LIVE" >"$RUN/a"; start "$L" RECS_STORE="$RUN/srv/library/store"; is renewed; db accept TRF-2; sums "$LIVE" | diff "$RUN/a" -`: "as renewed", and the diff prints nothing: the records store in the folder RECS_STORE names is taken, not the one in the folder the file names; `stop; start "$L"; is accepted` then says "as accepted", the one the file names left as it was, as `BR-254 §1: RECS_STORE names another folder for the records store` and `BR-250 §2: The records store is kept outside the repository by default` say.
21. `place - -; git -C "$L" checkout -q old; rm -rf "$RUN/srv"; mkdir -p "$RUN/srv/library"; put "$RUN/s/accepted" "$RUN/srv/library/store"; start "$L" RECS_STORE="$RUN/srv/library/store"; is accepted; ls "$L/docs/records-store.name" "$LIVE"; stop; git -C "$L" checkout -q main`: "as accepted", and neither the file nor `$LIVE` is there, as `BR-252 §3: The records service starts only where its records store's folder is named` and `BR-254: RECS_STORE names another folder for the records store` say.
22. `place accepted renewed; rm -rf "$RUN/srv"; put "$RUN/s/proposed" "$RUN/srv/library/store"; start "$L" RECS_STORE="$RUN/srv/library/store"; is renewed; stop; rm -rf "$COPY"; start "$L"; is accepted`: "as renewed", then "as accepted": the copy replaced the records store in the folder RECS_STORE names, the one the service then writes, and not the one the file names, as `BR-249: Starting the records service loses no record change` says of the records store the service writes.
23. `place - renewed; rm -rf "$RUN/srv"; put "$RUN/s/accepted" "$RUN/srv/library/store"; fails "$L" RECS_STORE="$RUN/srv/library/store"`: the status is 1, and standard error names the folder `$RUN/srv/library/store` as that of the records store the service writes, and `$COPY` as that of the copy, as `UI-133: The reply the service gives when it refuses to start` says.
24. `place - -; git -C "$L" checkout -q old; fails "$L"; printf 'the service did not start: %s/docs/records-store.name is not there, and no other folder is named for the records store\n' "$L" | diff - "$RUN/err"; git -C "$L" status --short; ls "$RUN/home/.local/share/the-recs-files/stores"; git -C "$L" checkout -q main`: the status is 1, standard output is empty, the diff and the git status print nothing, no file was written in the worktree, and no records store was made, as `BR-254 §3: RECS_STORE names another folder for the records store`, `BR-252 §1: The records service starts only where its records store's folder is named`, `UC-231 §2a, §2a1: Start the records service`, `UI-135: The reply the service gives when nothing names its records store's folder` and `IO-185 §1: Exit status and stream of a start that fails` say.
25. `place accepted -; start "$L"; is accepted; git -C "$L" status --short docs`: "as accepted", and the git status prints nothing: the service starts on the records store in the folder the file names, and changes nothing in the file, as `BR-252 §2: The records service starts only where its records store's folder is named` and `IO-184: The file that names the records store's folder` say.
26. `place accepted -; mkdir -p "$RUN/work"; mv "$L" "$RUN/work/library"; git -C "$RUN/work/library" remote set-url origin https://example.org/another.git; start "$RUN/work/library"; is accepted; stop; mv "$RUN/work/library" "$L"; ls "$RUN/home/.local/share/the-recs-files/stores"`: "as accepted", and `$N` is the one folder listed: neither the checkout's path nor its git remote changes the folder, as `BR-251 §1: A committed file names the records store's folder, once` says.
27. `place - -; library "$RUN/museum"; echo library-p04tz8wd >"$RUN/museum/docs/records-store.name"; echo library-7k3m9x2q >"$L/docs/records-store.name"; start "$L"; send propose lending.org; stop; start "$RUN/museum"; db proposals; stop; ls "$RUN/home/.local/share/the-recs-files/stores"; git -C "$L" checkout -q docs/records-store.name; rm -rf "$RUN/museum" "$RUN"/home/.local/share/the-recs-files/stores/library-*`: the museum's service says "No open proposals.", and the folders listed are library-7k3m9x2q and library-p04tz8wd, as `BR-251 §2: A committed file names the records store's folder, once` says.
28. `place accepted -; sums "$LIVE" >"$RUN/a"; echo lending-library-h5c1r6vn >"$L/docs/records-store.name"; start "$L"; db show UL-2; stop; sums "$LIVE" | diff "$RUN/a" -; git -C "$L" checkout -q docs/records-store.name; rm -rf "$RUN/home/.local/share/the-recs-files/stores/lending-library-h5c1r6vn"`: the reply is "no record UL-2", and the diff prints nothing: with the characters drawn again the service does not find the records store it wrote, which is why the second draw breaks the rule, as `BR-251 §3: A committed file names the records store's folder, once` says.
29. `place proposed proposed; git -C "$L" worktree add -q -b older "$RUN/second"; put "$RUN/s/proposed" "$RUN/second/records/store"; fit "$RUN/second"; start "$L"; db accept TRF-2; W=$(latest); stop; start "$RUN/second"; latest; db show UL-2; stop; git -C "$L" worktree remove --force "$RUN/second"; git -C "$L" branch -qD older`: `latest` prints W, and UL-2 is Accepted, as `BR-251 §4: A committed file names the records store's folder, once` says.
30. `place accepted -; git clone -q "$L" "$RUN/clone"; fit "$RUN/clone"; start "$L"; send propose fixed.org; W=$(latest); stop; start "$RUN/clone"; latest; stop; rm -rf "$RUN/clone"; ls "$RUN/home/.local/share/the-recs-files/stores"`: `latest` prints W, and `$N` is the one folder listed, as `BR-251 §5: A committed file names the records store's folder, once` says.
31. `place - -; start "$L"; for k in BC UL UC BR UI SG IO DD ADR PERF; do db projection $k; db projection $k --proposed; done; db proposals`: each reply says that none stands or that none is proposed, and the last is "No open proposals.": the records store is new and holds no record, as `BR-253 §1: A first start with no copy makes an empty records store` and `UC-231 §3d, §3d1: Start the records service` say.
32. After check 31, `send propose lending.org; db accept TRF-1; W=$(latest); stop; start "$L"; latest`: `latest` prints W: the records store the first start made is the one the next start is on, as `UC-231 §3a, §4: Start the records service` says.
33. `cd "$CHECKOUT" && git ls-files docs/records-store.name`: where it prints the file, `wc -l` gives 1 for it and `LC_ALL=C grep -cxE '[a-z0-9]+(-[a-z0-9]+)*-[a-z0-9]{8}' docs/records-store.name` gives 1, as `IO-184 §readable-name, §drawn: The file that names the records store's folder` says, and `git log --format=%h -- docs/records-store.name` prints one commit, the file being written once, as `BR-251: A committed file names the records store's folder, once` says.

## What a start that fails says

34. `place accepted -; echo "Lending Library-7k3m9x2q" >"$L/docs/records-store.name"; fails "$L"; printf 'the service did not start: %s/docs/records-store.name does not name a folder: Lending Library-7k3m9x2q\n' "$L" | diff - "$RUN/err"; git -C "$L" checkout -q docs/records-store.name`: the status is 1, standard output is empty, and the diff prints nothing, as `UC-231 §2b, §2b1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-184: The file that names the records store's folder` say.
35. Do as check 34 says with each of these lines in its place: "lending-library-7k3m9x2", "lending-library-7k3m9x2Q", "7k3m9x2q", "-7k3m9x2q", "lending--library-7k3m9x2q", "lending_library-7k3m9x2q", "../library-7k3m9x2q": each is refused in the same words, with that line at their end, and `ls "$RUN/home/.local/share/the-recs-files/stores"` lists `$N` alone, as `IO-184 §readable-name, §drawn: The file that names the records store's folder` and `UI-137: The reply the service gives when a start fails` say.
36. With "library-7k3m9x2q", then "2-lending-library-00000000", as the file's line, `place - -; start "$L"; stop`: the service starts, on a records store in the folder of that name under `$RUN/home/.local/share/the-recs-files/stores/`, as `IO-184: The file that names the records store's folder` says. Then `git -C "$L" checkout -q docs/records-store.name` and remove the two folders.
37. `place - -; echo "Lending Library-7k3m9x2q" >"$L/docs/records-store.name"; rm -rf "$RUN/srv"; put "$RUN/s/accepted" "$RUN/srv/library/store"; start "$L" RECS_STORE="$RUN/srv/library/store"; is accepted; stop; git -C "$L" checkout -q docs/records-store.name`: "as accepted": the service writes the records store in the folder RECS_STORE names, whatever the file holds, as `BR-254: RECS_STORE names another folder for the records store` says.
38. `place accepted proposed; sed -i '1i <<<<<<< HEAD' "$COPY/manifest.json"; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -`: the status is 1, standard output is empty, standard error says in one line "the service did not start: " and why the copy cannot be read, and neither diff prints a line, as `UC-231 §3e, §3e1: Start the records service` and `UI-137: The reply the service gives when a start fails` say.
39. `place - proposed; sed -i '1i <<<<<<< HEAD' "$COPY/manifest.json"; fails "$L"; rm -rf "$COPY"; put "$RUN/s/proposed" "$COPY"; start "$L"; is proposed`: the first start ends as check 38 says; the second says "as proposed": the refused start left nothing that keeps the copy, once it can be read, from becoming the records store, as `UC-231 §3e1: Start the records service` and `BR-249 §5: Starting the records service loses no record change` say.
40. `place accepted -; start "$L"; S1=$S; W=$(latest); PORT=$PORT2 fails "$L"; S=$S1; latest`: the second start ends with status 1, nothing on standard output, and on standard error one line that opens "the service did not start: " and says "storage locked"; the first service still answers, and `latest` prints W, as `UC-231 §4a, §4a1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
41. `place accepted -; fails "$L" RECS_RELATE_BIN="$RUN/bin/none"; start "$L"; is accepted`: the first start ends with status 1, nothing on standard output, and on standard error one line that opens "the service did not start: " and says why; the second says "as accepted", as `UI-137: The reply the service gives when a start fails` says of any cause no other record gives a reply for, and `IO-185 §1: Exit status and stream of a start that fails` of its status and streams.

## The one writer, and the copy made while it runs

42. `place accepted -; start "$L"; pgrep -af "^$R serve"`: one process is listed, a `relate serve` with `--bolt` and `$LIVE`, as `ADR-206 §Decision: Run relate serve as the one writer of the records store` says.
43. With the service of check 42 running, `HOME="$RUN/home" timeout 20 "$R" serve --database "$LIVE" --bolt $BOLT --auth none; echo $?`: it is refused with "storage locked", and the status is neither 0 nor 124, as `ADR-206 §Context: Run relate serve as the one writer of the records store` says of a second opener.
44. With the service of check 42 running, `W=$(latest); pkill -9 -f "^$R serve"; for _ in $(seq 60); do sleep 1; db show UL-2 2>/dev/null | grep -q Accepted && break; done; latest; pgrep -af "^$R serve"`: `latest` prints W, and one `relate serve` is listed, which `serves $S` gives as well: the service, which started it, has restarted it, as `ADR-206 §Consequences: Run relate serve as the one writer of the records store` says.
45. `place proposed -; mkdir -p "$L/records"; start "$L"; rel clone "$LIVE" "$COPY"; echo $?; db accept TRF-2; stop; rm -rf "$LIVE"; start "$L"; is proposed`: the clone ends 0 while the service runs, and the service answers after it; then "as proposed": the copy holds the records as they were when it was made, and not the record change made after, as `ADR-203 §Decision, §Consequences: Copy the records store with relate clone while the service runs` says.
46. `place proposed -; mkdir -p "$L/records"; start "$L"; rel clone "$LIVE" "$COPY"; db accept TRF-2; W=$(latest); stop; start "$L"; latest`: `latest` prints W: the record change made after the copy is in the records store the service writes, and starting beside the older copy keeps it, as `ADR-203 §Consequences: Copy the records store with relate clone while the service runs` and `BR-249 §2: Starting the records service loses no record change` say.
47. Read each line `cd "$CHECKOUT" && git grep -nI 'records/store' -- AGENTS.md README.md CONTRIBUTING.md service recs_db` prints: each that says how the copy at records/store is made says that `relate clone` makes it while the service runs, and none has its files copied another way, or the service stopped for it, as `ADR-203 §Decision: Copy the records store with relate clone while the service runs` says of the copy `BR-249: Starting the records service loses no record change` places there.

## What RECS_STORE names

48. `place - -; start "$L"; send propose lending.org; W=$(latest); stop; ls "$LIVE"; ls "$RUN/home/.local/share/the-recs-files/stores"; start "$L"; latest`, RECS_STORE not set: the files of a records store are at `$LIVE`, `$N` is the one folder listed, and `latest` prints W, as `BR-254 §2: RECS_STORE names another folder for the records store` says.
49. `place accepted -; start "$L" RECS_STORE=; is accepted; stop; place - -; start "$L" RECS_STORE=; send propose lending.org; W=$(latest); stop; ls "$LIVE"; start "$L"; latest`: "as accepted", then the files of a records store at `$LIVE`, and `latest` prints W: with RECS_STORE empty the service writes the records store the file names, as it does where RECS_STORE is not set, as `BR-254 §4: RECS_STORE names another folder for the records store` says.
50. `place - -; git -C "$L" checkout -q old; fails "$L" RECS_STORE=; printf 'the service did not start: %s/docs/records-store.name is not there, and no other folder is named for the records store\n' "$L" | diff - "$RUN/err"; git -C "$L" checkout -q main`: the status is 1, standard output is empty, and the diff prints nothing: an empty RECS_STORE names no other folder, as `BR-254: RECS_STORE names another folder for the records store` and `UI-135: The reply the service gives when nothing names its records store's folder` say.
51. `place - -; fails "$L" RECS_STORE=library/store; echo 'the service did not start: RECS_STORE is not an absolute path: library/store' | diff - "$RUN/err"; find "$L" "$RUN/home" -type d -path '*/library/store'; ls "$LIVE"`: the status is 1, standard output is empty, the diff and the find print nothing, and `$LIVE` is not there: no records store was written, neither at library/store nor in the folder the file names, as `BR-254 §5: RECS_STORE names another folder for the records store`, `UC-231 §2c, §2c1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
52. `place proposed accepted; sums "$LIVE" >"$RUN/a"; sums "$COPY" >"$RUN/b"; fails "$L" RECS_STORE=../records/store; echo 'the service did not start: RECS_STORE is not an absolute path: ../records/store' | diff - "$RUN/err"; sums "$LIVE" | diff "$RUN/a" -; sums "$COPY" | diff "$RUN/b" -`: the status is 1, standard output is empty, and no diff prints a line: a relative path is refused also where a records store and a newer copy are there, and also where it leads to one, and the copy replaces nothing, as `BR-254: RECS_STORE names another folder for the records store` and `UI-137: The reply the service gives when a start fails` say.
53. `place - -; git -C "$L" checkout -q old; fails "$L" RECS_STORE=library/store; echo 'the service did not start: RECS_STORE is not an absolute path: library/store' | diff - "$RUN/err"; git -C "$L" checkout -q main`: the status is 1 and the diff prints nothing: where the worktree holds no file either, the refusal is still the one for a relative path, as `BR-254: RECS_STORE names another folder for the records store` says.

## A start after a record change, or after a first start with no copy

54. `place proposed proposed; start "$L"; db accept TRF-2; W=$(latest); stop; start "$L"; [ "$(latest)" = "$W" ] && echo same; db show UL-2`: "same", and UL-2 is "Accepted since" a version: the record change went to the records store the service writes, and the next start, beside a copy that lacks it, keeps it, as `BR-249 §2: Starting the records service loses no record change` and `UC-231: Start the records service`, in its success guarantee, say.
55. `place - -; start "$L"; stop; put "$RUN/s/accepted" "$COPY"; start "$L"; is accepted; db show UL-2`: "as accepted", and UL-2 is "Accepted since" a version: a copy that comes after a first start made a new, empty records store holds every record change that one holds, which is none, and replaces it, as `BR-249: Starting the records service loses no record change` and `UC-231 §3b, §3b1: Start the records service` say.

## The `relate serve` the service starts

56. `place accepted -; start "$L"; is accepted; serves $S | wc -l; pgrep -af "^$R serve"; hears $(serves $S)`: "as accepted", then 1, and the one process listed is a `relate serve` with `--bolt` and `$LIVE`: the service started it itself, on the records store it writes, at the port the address of the last line ends with, which nothing here named, as `ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store` says.
57. With the service of check 56 running, `hears $(serves $S)` prints one address, and it opens with "127.0.0.1:" or "[::1]:": `relate serve` listens on the machine it runs on alone, as `ADR-206 §Consequences: Run relate serve as the one writer of the records store` says.
58. `place accepted -; start "$L"; B=$(hears $(serves $S)); B=${B##*:}; echo $B; stop; hold proposed $B; sums "$RUN/held" >"$RUN/a"; start "$L"; is accepted; hears $(serves $S); stop; sums "$RUN/held" | diff "$RUN/a" -; unhold`: the port, `$B`, then "as accepted", an address with another port, and a diff that prints nothing: with the port the last start took held by another `relate serve`, the service takes one that is free, and neither answers on nor writes that other records store, as `ADR-206 §Decision: Run relate serve as the one writer of the records store` says.
59. `place accepted -; put "$RUN/s/proposed" "$RUN/srv/library/store"; start "$L" RECS_STORE="$LIVE"; S1=$S; PORT=$PORT2 start "$L" RECS_STORE="$RUN/srv/library/store"; S2=$S; is accepted; PORT=$PORT2 is proposed; hears $(serves $S1); hears $(serves $S2); PORT=$PORT2 db accept TRF-2; W=$(PORT=$PORT2 latest); is accepted; S=$S1; stop; [ "$(PORT=$PORT2 latest)" = "$W" ] && echo same; S=$S2; stop`: "as accepted", "as proposed", two addresses with ports that differ, "as accepted" again, and "same": two services on one machine, each told its own RECS_STORE and RECS_PORT and no more, run side by side, a record change sent to one reaches the other in no way, and the one goes on when the other stops, as `ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store` says.
60. `cd "$CHECKOUT" && git grep -nE "RECS_RELATE_ADDRESS|RECS_RUN_RELATE" -- AGENTS.md README.md CONTRIBUTING.md service recs_db ':(exclude)service/test'` prints nothing: no one names the port, and the service always starts its `relate serve` itself, as `ADR-206 §Decision, §Consequences: Run relate serve as the one writer of the records store` says.

When done, remove what the checks made: `stop; rm -rf "$RUN"`.
