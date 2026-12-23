# Epic 2, user story 2: the reification checks

The service finds its records store's folder, or refuses.

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on the four ports the set-up names. Before the set-up, see that `ss -ltn` lists none of the ports it takes; where it does, take others, never 4790, 4791, 17687 or 17688. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

`$L` plays the lending library's repository, its file holding "lending-library-7k3m9x2q"; `$LIVE` is the folder that file names, and `$COPY` the copy in the worktree. The environment variable RECS_STORE, where it is an absolute path, names the folder instead, as `BR-254: RECS_STORE names another folder for the records store` says; `start` and `fails` leave it not set unless they are given it. The branch `old` of `$L` is from before the file.

What the set-up's functions do: `place LIVE COPY` puts one of the states in each place, or nothing for "-", and makes the folder each needs; `start DIR [VAR=value]` starts the service in the checkout DIR and waits for its answer; `fails DIR [VAR=value]` starts it, waits for it to end and prints its exit status and its two streams, or says that it had not ended after 120 seconds, which is no start that ended; `is STATE` says whether the service runs on the records of that state, by the version of their latest record change; `sums DIR` gives the checksum of each file of a records store, but for its lock files and for two statistics in its manifest, which a writer may change where it writes no record change; `far STATE` starts a `relate serve` that no service starts, on a records store of its own at `$RUN/far` and on port `$BOLT2`, and `unfar` stops it; `start "$L" $FAR` tells the service to use it; `library DIR` makes a repository with no records and no file that names a folder. Each check that ends with the service running is followed by `stop`.

The states, each a records store the set-up makes through the service, are: proposed (the words of lending stand, and Loan is proposed); accepted (from proposed, Loan accepted). After the set-up, `wc -l "$RUN"/s/*.latest` gives 1 for each state, and `sort -u "$RUN"/s/*.latest | wc -l` gives as many lines as there are states.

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
FAR="RECS_RUN_RELATE=no RECS_RELATE_ADDRESS=bolt://127.0.0.1:$BOLT2"
far() {
  rm -rf "$RUN/far"; put "$RUN/s/$1" "$RUN/far"
  ( exec env HOME="$RUN/home" "$R" serve --database "$RUN/far" --bolt $BOLT2 --auth none >"$RUN/far.log" 2>&1 ) & F=$!
  for _ in $(seq 50); do nc -z 127.0.0.1 $BOLT2 && break; sleep 0.2; done; sleep 1
}
unfar() { kill $F; wait $F 2>/dev/null; }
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
```

## The file names the folder

1. `rm -rf "$RUN/home/.local"; place - -; start "$L"; send propose lending.org; W=$(latest); stop; ls "$LIVE"; ls "$STORES"; find "$L" -name ".cypherlite*"; ls "$COPY"; git -C "$L" status --short; start "$L"; [ "$(latest)" = "$W" ] && echo same`, RECS_STORE not set: the files of a records store are at `$LIVE`, `$N` is the one folder listed, the find and the git status print nothing, `$COPY` is not there, and the last start says "same": the records store is in the folder the file names, under ~/.local/share/the-recs-files/stores/, and no file of it is in the repository, as `UC-230 §2: Start the records service`, `BR-250 §1: The records store is kept outside the repository by default` and `BR-254 §2: RECS_STORE names another folder for the records store` say.
2. `place accepted -; start "$L"; is accepted; git -C "$L" status --short docs`: "as accepted", and the git status prints nothing: the service starts on the records store in the folder the file names, and changes nothing in the file, as `BR-252 §2: The records service starts only where its records store's folder is named` and `IO-184: The file that names the records store's folder` say.
3. `place accepted -; start "$L" XDG_DATA_HOME="$RUN/xdg"; is accepted; ls "$RUN/xdg"`: "as accepted", and `$RUN/xdg` is not there: nothing but RECS_STORE names another folder than the default one under ~/.local/share/the-recs-files/stores/, as `BR-250: The records store is kept outside the repository by default` and `BR-254: RECS_STORE names another folder for the records store` say.
4. `place accepted -; mkdir -p "$RUN/work"; mv "$L" "$RUN/work/library"; git -C "$RUN/work/library" remote set-url origin https://example.org/another.git; start "$RUN/work/library"; is accepted; stop; mv "$RUN/work/library" "$L"; ls "$STORES"`: "as accepted", and `$N` is the one folder listed: neither the path of the checkout nor its git remote changes the folder, as `BR-251 §1: A committed file names the records store's folder, once` says.
5. `place - -; library "$RUN/museum"; echo library-p04tz8wd >"$RUN/museum/docs/records-store.name"; echo library-7k3m9x2q >"$L/docs/records-store.name"; start "$L"; send propose lending.org; stop; start "$RUN/museum"; db proposals; stop; ls "$STORES"; git -C "$L" checkout -q docs/records-store.name; rm -rf "$RUN/museum" "$STORES"/library-*`: the service of the museum says "No open proposals.", and the folders listed are library-7k3m9x2q and library-p04tz8wd, as `BR-251 §2: A committed file names the records store's folder, once` says.
6. `place accepted -; sums "$LIVE" >"$RUN/a"; echo lending-library-h5c1r6vn >"$L/docs/records-store.name"; start "$L"; db show UL-2; stop; sums "$LIVE" | diff "$RUN/a" -; git -C "$L" checkout -q docs/records-store.name; rm -rf "$STORES/lending-library-h5c1r6vn"`: the reply is "no record UL-2", and the diff prints nothing: with the characters drawn again the service does not find the records store it wrote, which is why the second draw breaks the rule, as `BR-251 §3: A committed file names the records store's folder, once` says.
7. `place proposed proposed; git -C "$L" worktree add -q -b older "$RUN/second"; put "$RUN/s/proposed" "$RUN/second/records/store"; fit "$RUN/second"; start "$L"; db accept TRF-2; W=$(latest); stop; start "$RUN/second"; [ "$(latest)" = "$W" ] && echo same; db show UL-2; stop; git -C "$L" worktree remove --force "$RUN/second"; git -C "$L" branch -qD older`: "same", and UL-2 is "Accepted since" a version, as `BR-251 §4: A committed file names the records store's folder, once` says.
8. `place accepted -; git clone -q "$L" "$RUN/clone"; fit "$RUN/clone"; start "$L"; is accepted; db retire UC-2 --reason "No one shelves by hand." --title "Shelve no book"; W=$(latest); stop; start "$RUN/clone"; [ "$(latest)" = "$W" ] && echo same; stop; rm -rf "$RUN/clone"; ls "$STORES"`: "as accepted", then "same", and `$N` is the one folder listed, as `BR-251 §5: A committed file names the records store's folder, once` says.
9. `cd "$CHECKOUT" && git ls-files docs/records-store.name`: where it prints the file, `wc -l <docs/records-store.name` gives 1 and `LC_ALL=C grep -cxE "[a-z0-9]+(-[a-z0-9]+)*-[a-z0-9]{8}" docs/records-store.name` gives 1, as `IO-184 §readable-name, §drawn: The file that names the records store's folder` says, and `git log --format=%h -- docs/records-store.name` prints one commit, the file being written once, as `BR-251: A committed file names the records store's folder, once` says.

## RECS_STORE names another folder

10. `place accepted -; put "$RUN/s/proposed" "$RUN/srv/library/store"; sums "$LIVE" >"$RUN/a"; start "$L" RECS_STORE="$RUN/srv/library/store"; is proposed; db accept TRF-2; W=$(latest); stop; sums "$LIVE" | diff "$RUN/a" -; start "$L" RECS_STORE="$RUN/srv/library/store"; [ "$(latest)" = "$W" ] && echo same; rm -rf "$RUN/srv"`: "as proposed", the diff prints nothing, and "same": the service writes the records store in the folder RECS_STORE names, and leaves the folder the file names as it was, as `BR-254 §1: RECS_STORE names another folder for the records store` and `BR-250 §2: The records store is kept outside the repository by default` say.
11. `place - -; git -C "$L" checkout -q old; put "$RUN/s/accepted" "$RUN/srv/library/store"; start "$L" RECS_STORE="$RUN/srv/library/store"; is accepted; stop; ls "$L/docs/records-store.name" "$LIVE"; git -C "$L" checkout -q main; rm -rf "$RUN/srv"`: "as accepted", and neither the file nor `$LIVE` is there, as `BR-252 §3: The records service starts only where its records store's folder is named` and `BR-254: RECS_STORE names another folder for the records store` say.
12. `place - -; echo "Lending Library-7k3m9x2q" >"$L/docs/records-store.name"; put "$RUN/s/accepted" "$RUN/srv/library/store"; start "$L" RECS_STORE="$RUN/srv/library/store"; is accepted; stop; git -C "$L" checkout -q docs/records-store.name; rm -rf "$RUN/srv"`: "as accepted": the service writes the records store in the folder RECS_STORE names, whatever name the file holds, as `BR-254: RECS_STORE names another folder for the records store` says.
13. `place - -; start "$L" RECS_STORE="$RUN/srv/library/store"; send propose lending.org; W=$(latest); stop; ls "$LIVE"; start "$L" RECS_STORE="$RUN/srv/library/store"; [ "$(latest)" = "$W" ] && echo same; rm -rf "$RUN/srv"`, no folder being at `$RUN/srv` before: `$LIVE` is not there, and "same": the service writes the records store in the folder named, as `BR-250 §2: The records store is kept outside the repository by default` says.
14. `place accepted -; start "$L" RECS_STORE=; is accepted; stop; place - -; start "$L" RECS_STORE=; send propose lending.org; W=$(latest); stop; start "$L"; [ "$(latest)" = "$W" ] && echo same`: "as accepted", then "same": with RECS_STORE empty the service writes the records store the file names, as it does where RECS_STORE is not set, as `BR-254 §4: RECS_STORE names another folder for the records store` says.
15. `place - -; fails "$L" RECS_STORE=library/store; echo 'the service did not start: RECS_STORE is not an absolute path: library/store' | diff - "$RUN/err"; find "$L" "$RUN/home" -type d -path "*/library/store"; ls "$LIVE"`: the status is 1, standard output is empty, the diff and the find print nothing, and `$LIVE` is not there: no records store was written, neither at library/store nor in the folder the file names, as `BR-254 §5: RECS_STORE names another folder for the records store`, `UC-230 §2c, §2c1: Start the records service`, `UI-137 §2: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails` say.
16. `place accepted -; put "$RUN/s/proposed" "$L/library/store"; sums "$LIVE" >"$RUN/a"; sums "$L/library/store" >"$RUN/b"; fails "$L" RECS_STORE=../library/store; echo 'the service did not start: RECS_STORE is not an absolute path: ../library/store' | diff - "$RUN/err"; sums "$LIVE" | diff "$RUN/a" -; sums "$L/library/store" | diff "$RUN/b" -; rm -rf "$L/library"`: the status is 1, standard output is empty, and no diff prints a line: a relative path is refused also where it leads to a records store, and also where the folder the file names holds one, as `BR-254: RECS_STORE names another folder for the records store` and `UI-137 §2: The reply the service gives when a start fails` say.
17. `place - -; git -C "$L" checkout -q old; fails "$L" RECS_STORE=library/store; echo 'the service did not start: RECS_STORE is not an absolute path: library/store' | diff - "$RUN/err"; git -C "$L" checkout -q main`: the status is 1, standard output is empty, and the diff prints nothing: where the worktree holds no file either, the refusal is still the one for a relative path, as `BR-254: RECS_STORE names another folder for the records store` and `UC-230 §2c, §2c1: Start the records service` say.
18. `place - -; fails "$L" RECS_STORE='~/library/store'; echo 'the service did not start: RECS_STORE is not an absolute path: ~/library/store' | diff - "$RUN/err"; ls "$LIVE"`: the status is 1, standard output is empty, the diff prints nothing, and `$LIVE` is not there: a path that begins with a tilde no shell has replaced is a relative one, as `BR-254: RECS_STORE names another folder for the records store` and `UI-137 §2: The reply the service gives when a start fails` say.

## Nothing names the folder

19. `place - -; git -C "$L" checkout -q old; fails "$L"; printf 'the service did not start: %s/docs/records-store.name is not there, and no other folder is named for the records store\n' "$L" | diff - "$RUN/err"; git -C "$L" status --short; ls "$STORES"; git -C "$L" checkout -q main`: the status is 1, standard output is empty, the diff and the git status print nothing, and the listing names no folder: no file was written in the worktree, and no records store was made, as `UC-230 §2a, §2a1: Start the records service`, `BR-252 §1: The records service starts only where its records store's folder is named`, `BR-254 §3: RECS_STORE names another folder for the records store`, `UI-135: The reply the service gives when nothing names its records store's folder` and `IO-185 §1: Exit status and stream of a start that fails` say.
20. `place - -; git -C "$L" checkout -q old; fails "$L" RECS_STORE=; printf 'the service did not start: %s/docs/records-store.name is not there, and no other folder is named for the records store\n' "$L" | diff - "$RUN/err"; git -C "$L" checkout -q main`: the status is 1, standard output is empty, and the diff prints nothing: an empty RECS_STORE names no other folder, as `BR-254: RECS_STORE names another folder for the records store` and `UI-135: The reply the service gives when nothing names its records store's folder` say.

## The file is out of its form

21. `place accepted -; echo "Lending Library-7k3m9x2q" >"$L/docs/records-store.name"; fails "$L"; printf 'the service did not start: %s/docs/records-store.name does not name a folder: Lending Library-7k3m9x2q\n' "$L" | diff - "$RUN/err"; git -C "$L" checkout -q docs/records-store.name`: the status is 1, standard output is empty, and the diff prints nothing, as `UC-230 §2b, §2b1: Start the records service`, `UI-137 §1: The reply the service gives when a start fails`, `IO-184: The file that names the records store's folder` and `IO-185 §1: Exit status and stream of a start that fails` say.
22. Do as check 21 says with each of these lines in its place: "lending-library-7k3m9x2", "lending-library-7k3m9x2Q", "7k3m9x2q", "-7k3m9x2q", "lending--library-7k3m9x2q", "lending_library-7k3m9x2q", "../library-7k3m9x2q", "lending-library-7k3m9x2q " with a space at its end: each is refused in the same words, with that line at their end, and `ls "$STORES"` lists `$N` alone, as `IO-184 §readable-name, §drawn: The file that names the records store's folder` and `UI-137 §1: The reply the service gives when a start fails` say.
23. `place accepted -; printf %s "$N" >"$L/docs/records-store.name"; fails "$L"; printf 'the service did not start: %s/docs/records-store.name does not name a folder: lending-library-7k3m9x2q\n' "$L" | diff - "$RUN/err"; git -C "$L" checkout -q docs/records-store.name`: the status is 1, standard output is empty, and the diff prints nothing: the line feed at the end of the line is part of the form, as `IO-184: The file that names the records store's folder` and `UI-137 §1: The reply the service gives when a start fails` say.
24. `place accepted -; printf "%s\n%s\n" "$N" lending-library-h5c1r6vn >"$L/docs/records-store.name"; fails "$L"; ls "$STORES"; git -C "$L" checkout -q docs/records-store.name`: the status is 1, standard output is empty, standard error opens with "the service did not start: " and the path of the file, and `$N` is the one folder listed: the file holds one line, as `IO-184: The file that names the records store's folder` and `UC-230 §2b, §2b1: Start the records service` say.
25. With "library-7k3m9x2q", then "2-lending-library-00000000", as the line of the file, `place - -; start "$L"; stop; ls "$STORES"`: the service starts, on a records store in the folder of that name, as `IO-184 §readable-name, §drawn: The file that names the records store's folder` and `BR-251: A committed file names the records store's folder, once` say. Then `git -C "$L" checkout -q docs/records-store.name; rm -rf "$STORES/library-7k3m9x2q" "$STORES/2-lending-library-00000000"`.

## A `relate serve` that runs elsewhere

26. `place - -; git -C "$L" checkout -q old; far accepted; start "$L" $FAR; is accepted; stop; ls "$STORES" "$COPY"; git -C "$L" status --short; git -C "$L" checkout -q main; unfar`: "as accepted", the listing names no folder, `$COPY` is not there, and the git status prints nothing: where nothing names a folder the service starts on the records store that `relate serve` writes, as `BR-255 §3: The records service compares nothing where its relate serve runs elsewhere` and `UC-230 §1a, §1a1: Start the records service` say.
27. `place - -; far accepted; start "$L" $FAR RECS_STORE=library/store; is accepted; stop; echo "Lending Library-7k3m9x2q" >"$L/docs/records-store.name"; start "$L" $FAR; is accepted; stop; git -C "$L" checkout -q docs/records-store.name; ls "$STORES"; unfar`: "as accepted" twice, and the listing names no folder: the service looks for no folder, so neither a relative RECS_STORE nor a file out of its form keeps it from starting, as `UC-230 §1a, §1a1: Start the records service` and `BR-255: The records service compares nothing where its relate serve runs elsewhere` say.

When done, remove what the checks made: `rm -rf "$RUN"`, once `pgrep -f "^$R "` prints nothing.
