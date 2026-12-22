The checks run in one bash shell, in the order given, on a records store of their own, as `BR-247: Reification checks run on a records store of their own` says. `C` is the scratch checkout of the revision under check, set by whoever runs them; it holds no `records/store`, so the service starts on an empty records store. No port or records store below is that of the running service.

```bash
C=${C:?the scratch checkout, never the main one}
R=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
W=$(mktemp -d); P=4812; B=17812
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
```

recs-db writes the identifiers the service drew into each proposal file it sends; those written below are the ones an empty records store draws, and where a file carries others, those are put in their place.

```bash
cat >"$W/lend.org" <<'EOF'
#+TITLE: Renew loans and return books
#+SOURCE_RECORD: ?renew

* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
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
1. The library renews the loan, as [[?twice §1]] gives.

* ?return Return a book
:PROPERTIES:
:KIND: UC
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
1. The library takes the book back.

* ?twice A loan renews twice
:PROPERTIES:
:KIND: BR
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
EOF

cat >"$W/thrice.org" <<'EOF'
#+TITLE: Renew loans three times
#+SOURCE_RECORD: ?thrice

* ?thrice A loan renews three times
:PROPERTIES:
:KIND: BR
:SUPERSEDES: BR-1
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

* Retire UC-2 Return a book
Books go back through the letterbox.
EOF

cat >"$W/r1.org" <<'EOF'
#+REVISES: TRF-2

* BR-2 A loan renews three times
:PROPERTIES:
:KIND: BR
:SUPERSEDES: BR-1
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

cat >"$W/r2.org" <<'EOF'
#+REVISES: TRF-2

* BR-2 A loan renews three times
:PROPERTIES:
:KIND: BR
:SUPERSEDES: BR-1
:END:
Rule: A loan renews three times, and no more.

1. The one where a borrower asks for renewal 1
Given the loan of Dune is open
When the borrower asks for renewal 1
Then the library answers by the rule

2. The one where a borrower asks for renewal 2
Given the loan of Dune is open
When the borrower asks for renewal 2
Then the library answers by the rule
EOF

cat >"$W/r3.org" <<'EOF'
#+REVISES: TRF-2
#+TITLE: Renew loans three times over

* Retire UC-2 Return a book
Books go back through the letterbox.
EOF

cat >"$W/r4.org" <<'EOF'
#+REVISES: TRF-2

* Retire UC-2 Return a book
Books go back through the hatch.
EOF

cat >"$W/r5.org" <<'EOF'
#+REVISES: TRF-2

* Move UC-1 Renew a loan
:PROPERTIES:
:CITES: BR-1 §1 from 1 to BR-2 §2
:END:
EOF

cat >"$W/r6.org" <<'EOF'
#+REVISES: TRF-2

* ?find Find a loan
:PROPERTIES:
:KIND: UC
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
1. The library finds the loan.
EOF

cat >"$W/r7.org" <<'EOF'
#+REVISES: TRF-2

* Remove UC-3 Find a loan
EOF

cat >"$W/pay.org" <<'EOF'
#+TITLE: Pay fines at the desk
#+SOURCE_RECORD: ?pay

* ?pay Pay a fine
:PROPERTIES:
:KIND: UC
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
1. The library takes the payment.
EOF

cat >"$W/bad.org" <<'EOF'
#+TITLE: Print receipts
#+SOURCE_RECORD: ?receipt

* ?receipt Print a receipt for every loan
:PROPERTIES:
:KIND: BR
:END:
Rule: Print a receipt for every loan.

1. The one where a borrower asks for renewal 1
Given the loan of Dune is open
When the borrower asks for renewal 1
Then the library answers by the rule

2. The one where a borrower asks for renewal 2
Given the loan of Dune is open
When the borrower asks for renewal 2
Then the library answers by the rule
EOF
```

1. `start "$W/store"`, then `a=$(db propose "$W/lend.org" | version)`, then `holds "$a"`: the three records UC-1, UC-2 and BR-1 and the status change of each carry the one version `$a`, as `ADR-204 §Decision: Write each record change under a version of its own` says.
2. `db accept TRF-1`, then `b=$(db show UC-1 | version)`: `db show UC-2` and `db show BR-1` say `Accepted since` that same version `$b`; `holds "$b"` lists the three status changes to Accepted, and none of the three records, which still carry `$a`, as `ADR-204 §Decision: Write each record change under a version of its own` says.
3. `gap "$a" "$b"` is over 0: the acceptance has a version of its own, later than that of the proposal it accepts, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
4. `db show UC-1 --as-of "$b"` says `Accepted since $b`, and `db show UC-1 --as-of "$a"` says `Proposed since $a`: the records after a record change are those recorded at its version or before, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
5. Take the version one nanosecond before `$b` as `n=$(python3 -c 'import sys; d, f = sys.argv[1][:-1].split("."); print(d + "." + str(int(f) - 1).zfill(9) + "Z")' "$b")` (where the nine digits of `$b` are all 0, take one second less and `.999999999Z`); `db projection UC --as-of "$n"` says `No use case stands.`, and `db projection UC --as-of "$b"` lists UC-1 and UC-2: the records before the change are those recorded before its version, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
6. `c=$(db propose "$W/thrice.org" | version)`: the proposal is TRF-2 and its record BR-2, though the versions of the changes are times: records and proposals are numbered beside the versions, each from a sequence of its own, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
7. `v1=$(db revise "$W/r1.org" | version)`, then `holds "$v1"`: the record BR-2 carries `$v1`, and the proposal TRF-2 holds `$v1`, as `ADR-204 §Decision: Write each record change under a version of its own` says.
8. `v2=$(db revise "$W/r2.org" | version)`, which replaces BR-2 again, then `holds "$v2"` and `holds "$v1"`: BR-2 carries `$v2` and no longer `$v1`, and the proposal TRF-2 holds both, so the first revision is still found by its version, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
9. Count the nodes with `db read "MATCH (n) RETURN count(n) AS nodes"`, then `v3=$(db revise "$W/r3.org" | version)`, which changes only the title, then `holds "$v3"` and the count again: the proposal TRF-2, now titled Renew loans three times over, holds `$v3`; no record and no status change carries it; and there are as many nodes as before, no change node kept, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
10. `v4=$(db revise "$W/r4.org" | version)`, which changes only the reason of the retirement of UC-2, then `holds "$v4"`: the proposal TRF-2 holds `$v4`, and no record or status change carries it, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
11. `v5=$(db revise "$W/r5.org" | version)`, which changes only the section the edge moves to, then `holds "$v5"`: the proposal TRF-2 holds `$v5`, and no record or status change carries it, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
12. `db since "$b" | head -1` says `$v5`: the version of the latest change, one that wrote no record and no status change, is the version of the records, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
13. `v6=$(db revise "$W/r6.org" | version)`, which adds UC-3, then `holds "$v6"`: the record UC-3 and its status change carry `$v6`, and the proposal TRF-2 holds it, as `ADR-204 §Decision: Write each record change under a version of its own` says.
14. `v7=$(db revise "$W/r7.org" | version)`, which removes UC-3, then `db show UC-3` and `holds "$v7"`: UC-3 is `Abandoned since $v7`, that status change carries `$v7`, and the proposal TRF-2 holds it, as `ADR-204 §Decision: Write each record change under a version of its own` says.
15. `for v in "$v1" "$v2" "$v3" "$v4" "$v5" "$v6" "$v7"; do holds "$v"; done`: the proposal TRF-2 is listed for each of the seven, beside the version of each of its other revisions, as `ADR-204 §Decision: Write each record change under a version of its own` says.
16. Of TRF-2, as `holds "$v5"` shows its node, no property says what the fifth revision changed from: the section §1 the edge moved to before is nowhere on it as a former move. The proposal keeps the version alone, not what the revision changed, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
17. `db revise "$W/r5.org" --dry-run`, then `db since "$b" | head -1`: the first line still says `$v7`, as a dry run is no record change and the version of the latest change is the version of the records, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
18. `db propose "$W/bad.org"`, which the service refuses as no use case leads to its business rule, then `db since "$b" | head -1`: the first line still says `$v7`, as a refused proposal is no record change, and `ADR-204 §Consequences: Write each record change under a version of its own` says the version of the latest change is that of the records.
19. `db accept TRF-2`, then `d=$(db show BR-2 | version)`: BR-2 is `Accepted since $d`, BR-1 `Superseded since $d` and UC-2 `Retired since $d`, the three status changes of one record change under one version, as `ADR-204 §Decision: Write each record change under a version of its own` says.
20. Run check 15 again after the acceptance: the proposal TRF-2 still holds each of the seven versions, by which a revision is found on its proposal, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
21. `e=$(db propose "$W/pay.org" | version)`, `db abandon TRF-3`, then `g=$(db show UC-4 | version)`: UC-4 is `Abandoned since $g`, `$g` is later than `$e`, and `holds "$g"` lists that status change, as `ADR-204 §Decision: Write each record change under a version of its own` says.
22. `printf "%s\n" "$a" "$b" "$c" "$v1" "$v2" "$v3" "$v4" "$v5" "$v6" "$v7" "$d" "$e" "$g" | sort -uc && echo in order`: it says `in order`: no two of the thirteen record changes share a version, and the versions order them as they were sent, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
23. `db read "MATCH (n) RETURN DISTINCT labels(n) AS labels, keys(n) AS properties"`: no label is that of a record change, and no property names who sent one, as `ADR-204 §Consequences: Write each record change under a version of its own` says.
24. Stop the service with `stop`, then `rm -rf "$W"`: `curl -s 127.0.0.1:4812/projections/ADR` answers nothing, and nothing the checks made is left but the scratch checkout, whose removal is its maker's, as `BR-247: Reification checks run on a records store of their own` gives the checks a records store of their own.
