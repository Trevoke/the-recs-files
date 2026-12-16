---
carried-out: 48debff
---
1. Write a failing test in recs_db/test/recs_db/cli_test.exs, in a describe block of its own, with the tests' fake service answering 200 for propose and for revise of a file recs-db then cannot write back, that under `--json` each ends with status 1 and, on what recs-db returns for standard output, the value the service answered with on one line, then the words recs-db gives without `--json`, and nothing written to standard error, for `IO-179: recs-db's answer under --json`, `IO-178 §1: Exit statuses and streams of recs-db` and inference 14.
2. Change recs_db/lib/recs_db/cli.ex so `send_op/6`, under `--json`, returns the service's value then recs-db's words where the file is not written back, in place of writing the words to standard error, until the test passes, for `IO-179: recs-db's answer under --json` and inference 14.
3. Run recs_db's whole test suite and see it pass, for `BR-241: Work is reported done only on checks run after its last change`.
