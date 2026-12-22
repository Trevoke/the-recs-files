The checks run in one bash shell, in the order given, on a records store of their own, as `BR-247: Reification checks run on a records store of their own` says. `C` is the scratch checkout of the revision under check, set by whoever runs them; it holds no `records/store`, so the service starts on an empty records store. No port or records store below is that of the running service.

```bash
C=${C:?the scratch checkout, never the main one}
R=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
W=$(mktemp -d); P=4815; B=17815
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
#+TITLE: Renew loans
#+SOURCE_RECORD: ?renew

* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
:CITES: ?twice §1, §2 from 1
:CALLS: ?find from 1
:USES: ?loan; ?loan from 1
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
1. The library [[?find][finds]] the [[?loan][loan]] and renews it, as [[?twice §1, §2]] gives.

* ?find Find a loan
:PROPERTIES:
:KIND: UC
:END:
** Primary actor
Borrower

** Scope
The library

** Level
Subfunction

** Main success scenario
1. The library looks for the loan.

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
#+SOURCE_RECORD: ?renew

* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
:SUPERSEDES: UC-1
:CITES: ?thrice §1 from 1
:CALLS: UC-2 from 1
:USES: UL-1 from 1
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
1. The library [[UC-2][finds]] the [[UL-1][loan]] and renews it, as [[?thrice §1]] gives.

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
EOF

cat >"$W/fine.org" <<'EOF'
#+TITLE: Fine late books
#+SOURCE_RECORD: ?fine

* ?fine Fine a late book
:PROPERTIES:
:KIND: UC
:CITES: ?fined §1 from 1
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
1. The library fines the borrower, as [[?fined §1]] gives.

* ?fined A late book is fined
:PROPERTIES:
:KIND: BR
:END:
Rule: A late book is fined.

1. The one where a borrower asks for fine 1
Given the loan of Dune is open
When the borrower asks for fine 1
Then the library answers by the rule

2. The one where a borrower asks for fine 2
Given the loan of Dune is open
When the borrower asks for fine 2
Then the library answers by the rule
EOF
```

1. `git -C "$C" grep -nE "\b(UI-128|UI-129|ADR-157|ADR-197)\b" -- service recs_db`: it finds nothing, no citation of the four withdrawn records being left in the code or its tests, each replaced by the citation a record supports, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.
2. `git -C "$C" grep -nE "UI-128|UI-129|ADR-157|ADR-197" 1acf153 -- service recs_db` lists the citations before the change; open each place in the checkout: where the code or test it stood on is still there, it now carries the citation of the record that superseded the one it cited, UI-131 for UI-128, UI-132 for UI-129, ADR-205 for ADR-157 and ADR-204 for ADR-197, by its record name and the section carrying the claim, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.
3. `git -C "$C" grep -nE "UI-131" -- service recs_db`: there is at least one, and each reads, after the mark that opens the comment, `UI-131: The reply that lists a record's edges`, with no section, as the record has none, and nothing else on the line, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says of a citation of `UI-131: The reply that lists a record's edges`.
4. `git -C "$C" grep -nE "UI-132" -- service recs_db`: there is at least one, and each reads, after the mark that opens the comment, `UI-132: The reply that lists the records with an edge to a record`, with no section, as the record has none, and nothing else on the line, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says of a citation of `UI-132: The reply that lists the records with an edge to a record`.
5. `git -C "$C" grep -nE "ADR-204" -- service recs_db`: each reads, after the mark that opens the comment, ADR-204, then one or more of §Context, §Decision and §Consequences in that order, then `: Write each record change under a version of its own`, and nothing else on the line, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.
6. `git -C "$C" grep -nE "ADR-205" -- service recs_db`: each reads, after the mark that opens the comment, ADR-205, then one or more of §Context, §Decision and §Consequences in that order, then `: Take each record change's version from Relate's clock`, and nothing else on the line, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.
7. Open each place that cites ADR-204 §Consequences: what it stands on rests on what that section says, such as that no two record changes share a version, that the versions order the changes, that the version of the latest change is that of the records, or that a revision is found by its version on its proposal, as `ADR-204 §Consequences: Write each record change under a version of its own` says and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` asks of the section cited.
8. Open each place that cites ADR-205 §Decision: what it stands on takes a version from `datetime.statement()` through the clock node, or steps on from the last version by a step drawn at random from one nanosecond to one second, or tests that; none of them steps by one fixed nanosecond, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` asks of the section cited.
9. `git -C "$C" diff 1acf153 -- service recs_db`: each comment line added is one citation, of a record or of a heading of `docs/knowledge-base/`, one to a line, and none says in words of its own what it cites, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` says.
10. `start "$W/store"`, `db propose "$W/lend.org"`, then `db cites UC-1`: it says `uses UL-1: Loan (Proposed)`, `1 uses UL-1: Loan (Proposed)`, `1 calls UC-2: Find a loan (Proposed)` and `1 cites BR-1 §1, §2: A loan renews twice (Proposed)`, one to a line: what each edge names does not stand while it is only proposed, as `UI-131: The reply that lists a record's edges` says.
11. `db cited-by UL-1` says `No standing record has an edge to UL-1: Loan.`, and `db uses UL-1` says `No standing record uses UL-1: Loan.`, as `UI-132: The reply that lists the records with an edge to a record` says.
12. `db cited-by BR-1 --all` says `UC-1: Renew a loan, at 1, cites §1, §2 (Proposed)`, as the record that has the edge does not stand, as `UI-132: The reply that lists the records with an edge to a record` says.
13. `db accept TRF-1`, then `db cites UC-1`: it says `uses UL-1: Loan`, `1 uses UL-1: Loan`, `1 calls UC-2: Find a loan` and `1 cites BR-1 §1, §2: A loan renews twice`, one to a line, in that order: the edge the whole record holds first, then those of its section in the order of the identifiers they name, with no status, as each stands, as `UI-131: The reply that lists a record's edges` says.
14. `db cites UL-1` says `belongs_to BC-1: Lending`, the edge's name in lower case and no section key, as the whole record holds it, as `UI-131: The reply that lists a record's edges` says.
15. `db cites BC-1; echo $?` says `BC-1: Lending has no edges.` and ends 0, as `UI-131: The reply that lists a record's edges` says and `IO-182 §0: Exit statuses and streams of recs-db` gives.
16. `db cites UC-99 2>/dev/null; echo $?` and `db cited-by UC-99 2>/dev/null; echo $?` each say `no record UC-99` on standard output and end 1, as `UI-131: The reply that lists a record's edges` and `UI-132: The reply that lists the records with an edge to a record` say and `IO-182 §1: Exit statuses and streams of recs-db` gives.
17. `db cited-by BR-1` says `UC-1: Renew a loan, at 1, cites §1, §2`, and nothing else, as `UI-132: The reply that lists the records with an edge to a record` says.
18. `db cited-by UL-1` names each edge on a line of its own: `UC-1: Renew a loan` for the edge the whole record holds and `UC-1: Renew a loan, at 1` for that of its step 1, neither with `cites`, as each means the whole of UL-1, and then `BR-1: A loan renews twice`, a business rule coming after a use case, as `UI-132: The reply that lists the records with an edge to a record` says.
19. `db uses UL-1` says the same three lines as check 18; `db cited-by UC-2` says `UC-1: Renew a loan, at 1`, and `db uses UC-2` says `No standing record uses UC-2: Find a loan.`, as a calls edge is no uses edge, as `UI-132: The reply that lists the records with an edge to a record` says.
20. `db cited-by UC-3; echo $?` says `No standing record has an edge to UC-3: Return a book.` and ends 0; `db cited-by UC-3 --all` says `No record has an edge to UC-3: Return a book.`; and `db uses UC-3 --all` says `No record uses UC-3: Return a book.`, as `UI-132: The reply that lists the records with an edge to a record` says and `IO-182 §0: Exit statuses and streams of recs-db` gives.
21. `db propose "$W/thrice.org"`, `db accept TRF-2`, then `db cites UC-1`: among its lines, `1 cites BR-1 §1, §2: A loan renews twice (Superseded)`, and those naming UL-1 and UC-2, which stand, carry no status, as `UI-131: The reply that lists a record's edges` says.
22. `db cited-by BR-1 --all`: among its lines, `UC-1: Renew a loan, at 1, cites §1, §2 (Superseded)`, and `db cited-by BR-1` has no line for UC-1, which no longer stands, as `UI-132: The reply that lists the records with an edge to a record` says.
23. `db propose "$W/fine.org"`, `db abandon TRF-3`, then `db cites UC-5` and `db cited-by BR-3 --all`: the first says `1 cites BR-3 §1: A late book is fined (Abandoned)`, and the second `UC-5: Fine a late book, at 1, cites §1 (Abandoned)`, as `UI-131: The reply that lists a record's edges` and `UI-132: The reply that lists the records with an edge to a record` say.
24. `db --json cites UC-1` and `db --json cited-by UL-1` each write one JSON value on one line, which `python3 -m json.tool` reads, as `IO-179: recs-db's answer under --json` gives and `UI-131: The reply that lists a record's edges` and `UI-132: The reply that lists the records with an edge to a record` say.
25. Stop the service with `stop`, then `rm -rf "$W"`: `curl -s 127.0.0.1:4815/projections/ADR` answers nothing, and nothing the checks made is left but the scratch checkout, whose removal is its maker's, as `BR-247: Reification checks run on a records store of their own` gives the checks a records store of their own.
