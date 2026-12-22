# Epic 1: the reification checks

Every check runs in one bash shell, after the set-up below, on a scratch checkout of the merged revision; `CHECKOUT` and `RELATE` are filled in first. As `BR-247: Reification checks run on a records store of their own` says, each service started has a records store, a HOME and ports of its own, all under `$RUN` or on 4801, 4802, 17801 and 17802. Before the set-up, see that `ss -ltn` lists none of those four ports; where it does, take others, never 4790, 4791, 17687 or 17688. The identifiers below are those a new records store draws, each category's from 1 in the order of the file; where one differs, read the one drawn in its place.

What the set-up's functions do: `on STATE` starts the service on a fresh copy of a records store the set-up made (lending: the lending library's first records; loan-proposed: Loan proposed; loan: Loan accepted; edges: a business rule, an architectural decision and a use case that cites both); `send propose FILE` and `send revise FILE` send a copy of a file; `held ID` gives the version a record has held its status since; `latest` gives the version of the records; `before V` gives the version one nanosecond earlier; `kept TRF-N` prints a proposal's node, on which recs-db prints a time to six digits of its fraction. Each check opens with its `on` and ends with `stop`.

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
PORT=4801 BOLT=17801

rel() { HOME="$RUN/home" "$R" "$@"; }
fit() { cp -a "$CHECKOUT/service/deps" "$CHECKOUT/service/_build" "$1/service/" && (cd "$1/service" && mix compile); }
service() {
  local dir=$1; shift
  cd "$dir/service" && exec env -u RECS_STORE -u XDG_DATA_HOME HOME="$RUN/home" RECS_RELATE_BIN="$R" \
    RECS_PORT=$PORT RECS_RELATE_ADDRESS=bolt://127.0.0.1:$BOLT "$@" mix run --no-halt </dev/null
}
start() {
  ( service "$@" >"$RUN/out" 2>"$RUN/err" ) & S=$!
  for _ in $(seq 240); do
    kill -0 $S 2>/dev/null || { wait $S; RC=$?; echo "ended $RC"; cat "$RUN/err"; return 1; }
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
db() { (cd "$CHECKOUT/recs_db" && RECS_SERVICE=http://127.0.0.1:$PORT ./recs-db "$@"); }
send() { local c; c=$(mktemp "$RUN/sent/XXXXXX.org"); cp "$RUN/f/$2" "$c"; db "$1" "$c"; }
latest() { db since 2026-01-01T00:00:00.000000000Z | head -1; }
held() { db show "$1" | sed -nE 's/^[A-Z][a-z]+ since ([^ ]+Z)(:.*)?$/\1/p' | head -1; }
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
cat >"$RUN/f/edges.org" <<'E'
#+TITLE: Renew a loan twice
#+SOURCE_RECORD: ?return

* ?pubsub Use pub/sub for overdue notices
:PROPERTIES:
:KIND: ADR
:END:
** Context
Overdue notices could go out by pub/sub or by post.
** Decision
We will send overdue notices over pub/sub.
** Consequences
A notice arrives on the day it is sent.

* ?renews A loan renews twice
:PROPERTIES:
:KIND: BR
:USES: UL-2; UL-1 from 1
:CITES: ?pubsub; ?pubsub §Decision, §Consequences from 1
:END:
Rule: A [[UL-2][loan]] renews twice, and its notice goes out as [[?pubsub]] gives.

1. The one where a book is renewed a third time
Given a [[UL-1][borrower]] renewed a book twice
When they renew it again
Then the library refuses, and says so as [[?pubsub §Decision, §Consequences]] gives

* ?return Return a book
:PROPERTIES:
:KIND: UC
:USES: UL-2 from 1; UL-1 from 2
:CALLS: UC-3 from 1
:CITES: ?renews §1 from 1; ?pubsub from 1
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The librarian ends the [[UL-2][loan]], or [[UC-3][renews it]], as [[?renews §1]] and [[?pubsub]] give.
2. The librarian thanks the [[UL-1][borrower]].
E
cat >"$RUN/f/reserve.org" <<'E'
#+TITLE: Reserve a book
#+SOURCE_RECORD: ?reserve

* ?reservation Reservation
:PROPERTIES:
:KIND: UL
:BELONGS_TO: BC-1
:USES: UL-1
:END:
A [[UL-1][borrower's]] claim on the next copy of a book to come back.

* ?reserve Reserve a book
:PROPERTIES:
:KIND: UC
:USES: ?reservation from 1
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Main success scenario
1. The librarian writes down the [[?reservation][reservation]].
E

for n in 01 02 03 04 05 06 07 08 09 10; do
cat >"$RUN/f/shelf-$n.org" <<E
#+TITLE: Shelve the books of shelf $n
#+SOURCE_RECORD: ?shelf

* ?shelf Shelve a book on shelf $n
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
1. The librarian puts the book on shelf $n.
E
done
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
sed 's/fourteen/thirty/' "$RUN/f/loan-1.org" >"$RUN/f/loan-2.org"
cat >"$RUN/f/three.org" <<'E'
#+TITLE: Renew a loan three times
#+SOURCE_RECORD: ?three

* ?three A loan renews three times
:PROPERTIES:
:KIND: BR
:SUPERSEDES: BR-1
:END:
Rule: A book is renewed three times.

1. The one where a book is renewed a third time
Given a book was renewed twice
When it is renewed again
Then the library renews it

2. The one where a book is renewed a fourth time
Given a book was renewed three times
When it is renewed again
Then the library refuses

* Move UC-4 Return a book
:PROPERTIES:
:CITES: BR-1 §1 from 1 to ?three §1
:END:
E
cat >"$RUN/f/three-moved.org" <<'E'
#+REVISES: TRF-4

* Move UC-4 Return a book
:PROPERTIES:
:CITES: BR-1 §1 from 1 to BR-2 §2
:END:
E
cat >"$RUN/f/shelve-1.org" <<'E'
#+REVISES: TRF-3
#+TITLE: Shelve no book by hand

* Retire UC-2 Shelve a returned book
A machine puts each book back.
E

library "$L"
start "$L" RECS_STORE="$RUN/s/grown"
send propose lending.org; db accept TRF-1; put "$RUN/s/grown" "$RUN/s/lending"
send propose loan.org; put "$RUN/s/grown" "$RUN/s/loan-proposed"
db accept TRF-2; put "$RUN/s/grown" "$RUN/s/loan"
send propose edges.org; db accept TRF-3; put "$RUN/s/grown" "$RUN/s/edges"
stop

on() { put "$RUN/s/$1" "$RUN/s/one"; start "$L" RECS_STORE="$RUN/s/one"; }
before() { local f=${1##*.}; f=${f%Z}; printf '%s.%09dZ\n' "${1%.*}" $((10#$f - 1)); }
kept() { db read "MATCH (p:Proposal {id: '$1'}) RETURN properties(p)"; }
```

## Versions

1. `on lending; send propose loan.org`: the reply is "TRF-2: Define a loan proposed at V", V a version; `held UL-2` and `held UC-3` each print V, as every record a record change writes carries its one version, as `ADR-204 §Decision: Write each record change under a version of its own` says.
2. `on loan-proposed; V=$(latest); db accept TRF-2; W=$(latest)`: `held UL-2` and `held UC-3` each print W, and W is later than V, as every status change of one record change carries its one version, as `ADR-204 §Decision: Write each record change under a version of its own` says, and the versions order the changes, as its §Consequences says.
3. `on edges; send propose three.org; db accept TRF-4`: `held BR-1`, now Superseded, and `held BR-2`, now Accepted, print one version, the one `latest` prints, as `ADR-204 §Decision: Write each record change under a version of its own` says.
4. `on loan; W=$(held UL-2); db projection UL --as-of "$W"; db projection UL --as-of "$(before "$W")"`: the first lists "UL-1: Borrower" and "UL-2: Loan", the second "UL-1: Borrower" alone, as the records after a record change are those recorded at its version or before, and the records before it those recorded before its version, as `ADR-204 §Consequences: Write each record change under a version of its own` says, and as versions that differ in their last digit alone stay apart, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` says.
5. `on loan-proposed; send revise loan-1.org; V1=$(latest); send revise loan-2.org; V2=$(latest); kept TRF-2; held UL-2`: the two replies are "TRF-2: Define a loan revised at V1" and "TRF-2: Define a loan revised at V2"; `held UL-2` prints V2 alone, while the proposal's node holds both V1 and V2, each to the digits printed, though the second revision replaced the record the first wrote, as `ADR-204 §Decision, §Consequences: Write each record change under a version of its own` says.
6. `on loan; W=$(held UC-2); db retire UC-2 --reason "No one shelves by hand." --title "Shelve no book"; send revise shelve-1.org; V=$(latest); kept TRF-3; held UC-2`: the reply to the revision, which changes only the proposal's title and the reason of its retirement, gives V; the proposal's node holds V, and `held UC-2` still prints W, as `ADR-204 §Consequences: Write each record change under a version of its own` says of a revision that writes no record.
7. `on edges; send propose three.org; P=$(held BR-2); send revise three-moved.org; V=$(latest); kept TRF-4; held BR-2`: the reply to the revision, which changes only the move of an edge, gives V; the proposal's node holds V, and `held BR-2` still prints P; after `db accept TRF-4`, `db cites UC-4` lists "1 cites BR-2 §2: A loan renews three times", as `ADR-204 §Consequences: Write each record change under a version of its own` says of a revision that changes only the move of an edge.
8. In checks 5, 6 and 7, `latest`, run after each revision, prints the version the revision's reply gave, as the version of the latest record change is the version of the records, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
9. `on lending; for n in 01 02 03 04 05 06 07 08 09 10; do send propose shelf-$n.org >"$RUN/reply-$n" 2>&1 & p[10#$n]=$!; done; wait "${p[@]}"; cat "$RUN"/reply-*`: no two of the replies that say "proposed at" give one version, and each version is later than the one `latest` printed before the ten were sent, as `ADR-204 §Consequences: Write each record change under a version of its own` and `ADR-205 §Consequences: Take each record change's version from Relate's clock` say of changes written at once.
10. `on lending; date -u +%FT%T.%NZ; send propose loan.org; date -u +%FT%T.%NZ`: the version the reply gives lies between the two times printed, as the record change takes the clock's reading where it has passed the last version, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
11. `for c in a b; do put "$RUN/s/lending" "$RUN/s/ahead-$c"; done`, then on each of the two `rel -d "$RUN/s/ahead-$c" "MATCH (k:Clock) SET k.last = datetime('2030-01-01T00:00:00.500000000Z')"`, so that the host's clock is behind the last version; then, for each, `start "$L" RECS_STORE="$RUN/s/ahead-$c"; send propose loan.org; send revise loan-1.org; stop`: on each, the first version is later than 2030-01-01T00:00:00.500000000Z by one second at most, and the second later than the first by one second at most; and the first version on one is not the first on the other, the step being drawn at random, as `ADR-205 §Decision, §Consequences: Take each record change's version from Relate's clock` says.
12. In each reply of checks 1 to 11 that gives a version, in the "since" line of `db show`, and in the first line of `db since`, the version is written in one spelling, a time in UTC ending in nine digits of a second and "Z", as `ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond` says.
13. `put "$RUN/s/loan" "$RUN/s/one"; start "$L" RECS_STORE="$RUN/s/one"; W=$(held UL-2); stop`, then `rel -d "$RUN/s/one" "MATCH (s:StatusChange) WHERE s.at = datetime('$W') SET s.at = datetime('2030-01-01T00:00:00.120000000Z')"` and `rel -d "$RUN/s/one" "MATCH (k:Clock) SET k.last = datetime('2030-01-01T00:00:00.120000000Z')"`, then `start "$L" RECS_STORE="$RUN/s/one"; db show UL-2; latest`: the "since" line and `latest` each give 2030-01-01T00:00:00.120000000Z, every trailing zero kept, as `ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond` says.
14. With the service of check 13 still running, `db projection UL --as-of 2030-01-01T00:00:00.120000000Z` lists "UL-2: Loan", and `db projection UL --as-of 2030-01-01T00:00:00.119999999Z` does not, as versions are compared as times and with every digit, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` says.

## The version file

15. `cd "$CHECKOUT" && for f in $(git ls-files 'docs/reification-*.version'); do wc -l <"$f"; LC_ALL=C grep -cxE '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{9}Z' "$f"; done`: each file prints 1 and 1, holding a version on one line, with nine digits of its fraction, as `IO-171: A version file` says.

## The reply that names each record standing at one version and not the other

16. `on edges; W=$(held UL-2); db since "$W"`: the first line is the version `latest` prints, and the lines after it are "UC-4: Return a book, stands", "BR-1: A loan renews twice, stands" and "ADR-1: Use pub/sub for overdue notices, stands", in that order and no other line, as `UI-130: The reply that names each record standing at one version and not the other` says.
17. `on edges; E=$(held BR-1); send propose three.org; db accept TRF-4; db since "$E"`: after its first line, the later version, the reply is "BR-1: A loan renews twice, no longer stands", then "BR-2: A loan renews three times, stands", and no other line, as `UI-130: The reply that names each record standing at one version and not the other` says.
18. `on edges; db since "$(held UC-1)" --as-of "$(held UL-2)"`: the first line is the version `held UL-2` prints, and the lines after it are "UL-2: Loan, stands" and "UC-3: Renew a loan, stands", and no record accepted later, as `UI-130: The reply that names each record standing at one version and not the other` says.
19. `on lending; E=$(latest); for n in 01 02 03 04 05 06 07 08 09 10; do send propose shelf-$n.org; done; for t in 2 3 4 5 6 7 8 9 10 11; do db accept TRF-$t; done; db since "$E"`: the ten use cases are listed from UC-3 to UC-12 in the order of their numbers, UC-9 before UC-10, as `UI-130: The reply that names each record standing at one version and not the other` says.
20. `on loan; W=$(latest); db retire UC-2 --reason "No one shelves by hand." --title "Shelve no book"; send revise shelve-1.org; V=$(latest); db since "$W"`: the reply is V, then "No record stands at one version and not the other.", V being the version the revision's reply gave, as `UI-130: The reply that names each record standing at one version and not the other` says of the latest version of the records.
21. `on loan; db since "$(held UL-2)" --as-of "$(held UL-1)"`: the reply is only "A is earlier than B.", A the version `held UL-1` prints and B the one `held UL-2` prints, as `UI-130: The reply that names each record standing at one version and not the other` says.

## The replies that list edges

22. `on edges; db cites BR-1`: the reply is "uses UL-2: Loan", "cites ADR-1: Use pub/sub for overdue notices", "1 uses UL-1: Borrower" and "1 cites ADR-1 §Decision, §Consequences: Use pub/sub for overdue notices", in that order, the edges the whole record holds first, each such line opening with the edge's name, as `UI-131: The reply that lists a record's edges` says.
23. `on edges; db cites UC-4`: the reply is "1 uses UL-2: Loan", "1 calls UC-3: Renew a loan", "1 cites BR-1 §1: A loan renews twice", "1 cites ADR-1: Use pub/sub for overdue notices" and "2 uses UL-1: Borrower", in that order, as `UI-131: The reply that lists a record's edges` says.
24. `on edges; send propose reserve.org; db cites UC-5; db abandon TRF-4; db cites UC-5`: the first reply is "1 uses UL-3: Reservation (Proposed)" and the second "1 uses UL-3: Reservation (Abandoned)", as `UI-131: The reply that lists a record's edges` says of what does not stand.
25. `on edges; db cites UC-2; db cites UL-99; echo $?`: the replies are "UC-2: Shelve a returned book has no edges." and "no record UL-99", as `UI-131: The reply that lists a record's edges` says.
26. `on edges; db cited-by UL-2; db uses UL-2`: each reply is "UC-3: Renew a loan, at 1", "UC-4: Return a book, at 1" and "BR-1: A loan renews twice", in that order, the last with no section, the whole record holding the edge, as `UI-132: The reply that lists the records with an edge to a record` says.
27. `on edges; db cited-by ADR-1`: "UC-4: Return a book, at 1" comes first; after it come "BR-1: A loan renews twice" and "BR-1: A loan renews twice, at 1, cites §Decision, §Consequences", and no other line, as `UI-132: The reply that lists the records with an edge to a record` says.
28. `on edges; send propose reserve.org; db cited-by UL-3; db cited-by UL-3 --all; db abandon TRF-4; db cited-by UL-3 --all`: the replies are "No standing record has an edge to UL-3: Reservation.", "UC-5: Reserve a book, at 1 (Proposed)" and "UC-5: Reserve a book, at 1 (Abandoned)", as `UI-132: The reply that lists the records with an edge to a record` says.
29. `on edges; send propose three.org; db accept TRF-4; db cited-by UL-2; db cited-by UL-2 --all`: the first reply does not name BR-1, and the second holds the line "BR-1: A loan renews twice (Superseded)", as `UI-132: The reply that lists the records with an edge to a record` says.
30. `on edges; db cited-by UC-2; db cited-by UC-2 --all; db uses UC-3; db cited-by UL-99`: the replies are "No standing record has an edge to UC-2: Shelve a returned book.", "No record has an edge to UC-2: Shelve a returned book.", "No standing record uses UC-3: Renew a loan." and "no record UL-99", as `UI-132: The reply that lists the records with an edge to a record` says.

## The comments in the code and its tests

31. Read every line `cd "$CHECKOUT" && git grep -nIE '(^|[[:space:]])(#|//)[[:space:]]' -- service recs_db ':!*.md' ':!*.org' ':!*/fixtures/*' ':!*.gitignore'` prints: each that is a comment is a citation and nothing else, one to a line, either of a record, by its record name and the section carrying the claim, or of a heading of the knowledge base; none restates what it cites, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.
32. Put the lock files a checkout lacks into a copy of the checkout's records, and start on it: `cp -a "$CHECKOUT/records/store" "$RUN/s/records"; printf 'CYPHERLITE-LOCK-v1 root\n' >"$RUN/s/records/.cypherlite.lock"; printf 'CYPHERLITE-LOCK-v1 wal\n' >"$RUN/s/records/wal/.cypherlite.lock"; start "$L" RECS_STORE="$RUN/s/records"`. For each record the comments of check 31 cite, `db show ID` says it is Accepted and gives the title the comment gives, and, where the record holds sections, the section the comment names; no comment cites a superseded or a retired record, the reification having been brought in line with the change, as `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else` says.
33. For each comment of check 31 that cites the knowledge base, a file under `$CHECKOUT/docs/knowledge-base/` holds the heading it cites, in its `#+TITLE:` or on a line opening with `*`, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.
34. Read each check of the tests under `$CHECKOUT/service` and `$CHECKOUT/recs_db` that carries a check message: the message says what the check asserts and cites no record, and the record the check rests on is cited on a line above it, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.

When done, remove what the checks made: `stop; rm -rf "$RUN"`.
