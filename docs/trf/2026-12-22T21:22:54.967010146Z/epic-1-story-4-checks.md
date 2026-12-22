The checks run in one bash shell, in the order given, on a records store of their own, as `BR-247: Reification checks run on a records store of their own` says. `C` is the scratch checkout of the revision under check, set by whoever runs them; it holds no `records/store`, so the service starts on an empty records store. No port or records store below is that of the running service.

```bash
C=${C:?the scratch checkout, never the main one}
R=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
W=$(mktemp -d); P=4814; B=17814
rm -rf "$C/records/store"
(cd "$C/service" && mix deps.get && mix compile) && (cd "$C/recs_db" && mix escript.build)
start() { # start FOLDER: the service on the records store in FOLDER
  STORE=$1
  (cd "$C/service" && RECS_RELATE_BIN=$R RECS_STORE=$STORE RECS_PORT=$P RECS_RELATE_ADDRESS=bolt://127.0.0.1:$B exec mix run --no-halt) </dev/null >>"$W/service.log" 2>&1 &
  S=$!
  until curl -s "127.0.0.1:$P/projections/ADR" >/dev/null; do kill -0 $S || { tail "$W/service.log"; return 1; }; sleep 1; done
}
stop() { # the service, and its hold on the records store
  kill $S; wait $S 2>/dev/null
  until "$R" query --database "$STORE" 'RETURN 1 AS ok' >/dev/null 2>&1; do sleep 1; done
}
db() { (cd "$C/recs_db" && ./recs-db --service "http://127.0.0.1:$P" "$@"); }
version() { grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}(\.[0-9]+)?Z' | head -1; } # the first version read
holds() { # holds VERSION: each node of the graph with a property that holds it
  short=$(printf %s "$1" | sed -E 's/\.?0+Z$/Z/')
  db read "MATCH (n) UNWIND keys(n) AS k WITH n, k WHERE toString(n[k]) CONTAINS '$short' OR toString(n[k]) CONTAINS '$1' RETURN labels(n) AS labels, k AS property, properties(n) AS node"
}
gap() { # gap A B: the nanoseconds from version A to version B
  python3 -c '
import sys, datetime
def ns(v):
    d, f = (v[:-1].split(".") + ["0"])[:2]
    t = datetime.datetime.fromisoformat(d + "+00:00")
    return int(t.timestamp()) * 10**9 + int(f.ljust(9, "0"))
print(ns(sys.argv[2]) - ns(sys.argv[1]))' "$1" "$2"
}
nine='^[0-9]{4}-(0[1-9]|1[0-2])-[0-3][0-9]T[0-2][0-9]:[0-5][0-9]:[0-6][0-9]\.[0-9]{9}Z$'
```

recs-db writes the identifiers the service drew into each proposal file it sends; those written below are the ones an empty records store draws, and where a file carries others, those are put in their place.

```bash
cat >"$W/lend.org" <<'EOF'
#+TITLE: Renew loans
#+SOURCE_RECORD: ?renew

* ?twice A loan renews twice
:PROPERTIES:
:KIND: BR
:USES: ?loan
:END:
Rule: A loan renews twice.

1. The one where a borrower asks for renewal 1
Given the loan of Dune is open
When the borrower asks for renewal 1
Then the library answers by the rule

2. The one where a borrower asks for renewal 2
Given the loan of Dune is open
When the borrower asks for renewal 2
Then the library answers by the rule

* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
:USES: ?loan from 1
:CITES: ?twice §1 from 1
:END:
** Primary actor
Borrower

** Scope
The library

** Level
User goal

** Trigger
A borrower comes to the desk.

** Minimal guarantee
Each loan is as it was.

** Success guarantee
The borrower has what they came for.

** Stakeholders and interests
- i1. Borrower – wants to keep reading.

** Main success scenario
1. The library renews the [[?loan][loan]], as [[?twice §1]] gives.

* ?loan Loan
:PROPERTIES:
:KIND: UL
:BELONGS_TO: ?lending
:END:
A book lent to a borrower, due back on its due date.

* ?lending Lending
:PROPERTIES:
:KIND: BC
:END:
Gives the people who lend books one place to see who holds each book.
EOF

cat >"$W/thrice.org" <<'EOF'
#+TITLE: Renew loans three times
#+SOURCE_RECORD: ?thrice

* ?thrice A loan renews three times
:PROPERTIES:
:KIND: BR
:SUPERSEDES: BR-1
:USES: UL-1
:END:
Rule: A loan renews three times.

1. The one where a borrower asks for renewal 1
Given the loan of Dune is open
When the borrower asks for renewal 1
Then the library answers by the rule

2. The one where a borrower asks for renewal 2
Given the loan of Dune is open
When the borrower asks for renewal 2
Then the library answers by the rule

* Move UC-1 Renew a loan
:PROPERTIES:
:CITES: BR-1 §1 from 1 to ?thrice §1
:END:
EOF

cat >"$W/r1.org" <<'EOF'
#+REVISES: TRF-2

* BR-2 A loan renews three times
:PROPERTIES:
:KIND: BR
:SUPERSEDES: BR-1
:USES: UL-1
:END:
Rule: A loan renews three times in all.

1. The one where a borrower asks for renewal 1
Given the loan of Dune is open
When the borrower asks for renewal 1
Then the library answers by the rule

2. The one where a borrower asks for renewal 2
Given the loan of Dune is open
When the borrower asks for renewal 2
Then the library answers by the rule
EOF

{ printf '#+TITLE: Lend ten books\n#+SOURCE_RECORD: ?b1\n'
  for i in $(seq 10); do printf '\n* ?b%s Lend book %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nBorrower\n\n** Scope\nThe library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The library lends the book.\n' $i $i; done
} >"$W/many.org"
```

1. `start "$W/store"`, then `db --json propose "$W/lend.org" >"$W/a.json"` and `python3 -c 'import json, sys; v = json.load(open(sys.argv[1]))["version"]; assert isinstance(v, str); print(v)' "$W/a.json"`, keeping what it prints as `a`: the service passes the version as a string, as `ADR-151 §Decision: Pass each version as a string, to the nanosecond` says, and `printf "%s\n" "$a" | grep -cE "$nine"` says 1, every digit there, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` says.
2. `db accept TRF-1`, then `b=$(db show UC-1 | version)`: `$b` matches `$nine`, and `db --json show UC-1 | grep -cF "\"$b\""` says 1: the same version, in the same spelling, goes out as a string with and without --json, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` says.
3. `stop`; take `z`, half a second into the second after `$b`, as `z=$(date -u -d "${b%.*}Z +1 second" +%Y-%m-%dT%H:%M:%S).500000000Z`; run `"$R" query --database "$STORE" "MATCH (n) UNWIND keys(n) AS k WITH n, k WHERE n[k] = datetime('$b') SET n[k] = datetime('$z') RETURN labels(n) AS labels, k"`, which moves the acceptance, and the last version the clock node holds, to `$z`; `start "$STORE"`, then `db show UC-1`: it says `Accepted since $z`, with all nine digits, though Relate's own spelling of that version ends in `.5Z`: the service gives every version it returns one spelling, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` says.
4. `db since "$a" | head -1` says `$z`, all nine digits: each version in the reply is written as `IO-171: A version file` gives a version, as `UI-130: The reply that names each record standing at one version and not the other` says.
5. `db show UC-1 --as-of "$z"` says `Accepted since $z`, and `db show UC-1 --as-of "${z%.*}.499999999Z"` says `Proposed since $a`: a version comes back to the service with every digit, and two that differ by one nanosecond stay apart, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` says.
6. `db projection UC --as-of "$z"` lists UC-1, where `$z` and what the graph holds are two spellings of one version in Relate: the service compares versions as datetimes, not as strings, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` says.
7. `db since "$a" --as-of "$z"`, given the version of the proposal and that of its acceptance, says `$z`, then `BC-1: Lending, stands`, `UL-1: Loan, stands`, `UC-1: Renew a loan, stands` and `BR-1: A loan renews twice, stands`, one to a line, in that order, though the file proposed them in another, and nothing else, as `UI-130: The reply that names each record standing at one version and not the other` says.
8. `db since "$a"`, with no later version, says the same as check 7, as the later version is then the latest version of the records, as `UI-130: The reply that names each record standing at one version and not the other` says.
9. `db since "$z"` says `$z`, then, on the line after it, `No record stands at one version and not the other.`, and nothing else, as `UI-130: The reply that names each record standing at one version and not the other` says.
10. `db since "$z" --as-of "$a"` says only `$a is earlier than $z.`, as `UI-130: The reply that names each record standing at one version and not the other` says.
11. `db since "${z%.*}.500000001Z" --as-of "$z"` says only `$z is earlier than ${z%.*}.500000001Z.`: versions a nanosecond apart are told apart, and each is written with nine digits, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` and `UI-130: The reply that names each record standing at one version and not the other` say.
12. `c=$(db propose "$W/thrice.org" | version)`, then `db since "$z"`: it says `$c`, then `No record stands at one version and not the other.`: a proposed record does not stand, and the first line is the latest version of the records, as `UI-130: The reply that names each record standing at one version and not the other` says.
13. `v=$(db revise "$W/r1.org" | version)`: `$c` and `$v` each match `$nine`, and `db since "$z" | head -1` says `$v`, the version of the revision, digit for digit, as `ADR-151 §Consequences: Pass each version as a string, to the nanosecond` and `UI-130: The reply that names each record standing at one version and not the other` say.
14. `db accept TRF-2`, then `d=$(db show BR-2 | version)` and `db since "$z"`: it says `$d`, then `BR-1: A loan renews twice, no longer stands` and `BR-2: A loan renews three times, stands`, in that order, and does not name UC-1, UL-1 or BC-1, which stand at both, as `UI-130: The reply that names each record standing at one version and not the other` says.
15. `db since "$a"` says `$d`, then BC-1, UL-1, UC-1 and BR-2 as standing, and does not name BR-1, which stood at neither `$a` nor `$d`, though it stood between them, as `UI-130: The reply that names each record standing at one version and not the other` says.
16. `db propose "$W/many.org"`, `db accept TRF-3`, then `db since "$d"`: after the first line it names the ten use cases as standing, UC-2 to UC-11 in the order of their numbers, UC-10 and UC-11 last, as `UI-130: The reply that names each record standing at one version and not the other` says.
17. `db since "$d" 2>/dev/null; echo $?` and `db since "$(db show UC-11 | version)" 2>/dev/null; echo $?`: each gives its whole reply on standard output and ends 0, a listing that finds no record included, as `IO-182 §0: Exit statuses and streams of recs-db` says and `UI-130: The reply that names each record standing at one version and not the other` gives.
18. `printf "%s\n" "$d" >"$W/a.version"`, then `wc -lc "$W/a.version"`, `grep -cE "$nine" "$W/a.version"` and `db since "$(cat "$W/a.version")"`: the file is one line of 31 bytes, line feed included, that matches, and the reply is that of check 16: a version written as the records service gives it is a version file's, and is given back whole, as `IO-171: A version file` says.
19. `wc -lc "$C/docs/reification-skills.version"` and `grep -cE "$nine" "$C/docs/reification-skills.version"`: the version file of the reification modality `skills` holds one line of 31 bytes, line feed included, and it matches, nine digits of its fraction and a Z, as `IO-171: A version file` says.
20. Stop the service with `stop`, then `rm -rf "$W"`: `curl -s 127.0.0.1:4814/projections/ADR` answers nothing, and nothing the checks made is left but the scratch checkout, whose removal is its maker's, as `BR-247: Reification checks run on a records store of their own` gives the checks a records store of their own.
