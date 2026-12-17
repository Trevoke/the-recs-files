---
carried-out: 0892a36
---
1. Write a failing test in recs_db/test/recs_db/cli_test.exs, in a describe block of its own, with the tests' fake service answering the record EX-36 (title Loan) and an empty listing of its edges, that each ends with status 0 and says:
   - cites EX-36: 'EX-36: Loan has no edges.', for `UI-115 §3: The reply that lists a record's edges`;
   - cited-by EX-36: 'No standing record has an edge to EX-36: Loan.', for `UI-116 §3: The reply that lists the records with an edge to a record`;
   - uses EX-36: 'No standing record uses EX-36: Loan.', for `UI-116 §4: The reply that lists the records with an edge to a record`;
   - cited-by EX-36 --all and uses EX-36 --all: the same with 'No record' in place of 'No standing record', for `UI-116 §5: The reply that lists the records with an edge to a record`;
   - lineage EX-36, where it supersedes nothing and nothing supersedes it: 'Nothing supersedes it, and it supersedes nothing.', for `UI-117 §2: The reply that lists the records a record supersedes and its successors`;
   each for `IO-178 §0: Exit statuses and streams of recs-db`; and that under `--json` each writes the value the service answered with for the listing, for `IO-179: recs-db's answer under --json`.
2. Write a test that lineage of a record that supersedes nothing and has two successors lists no 'Supersedes:' line, then 'Superseded by:' and each successor, the nearer first, for `UI-117 §1: The reply that lists the records a record supersedes and its successors`; where it passes on the code as it stands, change nothing for it.
3. Change recs_db/lib/recs_db/cli.ex so cites, cited-by and uses name the record, from the answer `held/4` already asks the service for, in the reply where they find no edge, until the tests pass, for `UI-115 §3: The reply that lists a record's edges`, `UI-116 §3, §4, §5: The reply that lists the records with an edge to a record` and inference 6.
4. Run cites, cited-by, uses and lineage, with and without `--all`, of a record no standing record has an edge to and of one that has none, against a service started on a records store of its own; run recs_db's whole test suite and see it pass, for `BR-241: Work is reported done only on checks run after its last change` and `BR-247: Reification checks run on a records store of their own`.
