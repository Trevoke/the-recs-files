---
carried-out: e465c31
---
1. Write a failing test in recs_db/test/recs_db/cli_test.exs, in a describe block of its own, with the tests' fake service answering 500 and then 503 with a JSON body, that a read (show), a write (propose of a file in its form) and check citations each end with status 3 and a reply that says how the service failed, its status and what it answered, with and without `--json`, for `IO-178 §3: Exit statuses and streams of recs-db`, where a service that fails is written to standard error, the same under --json.
2. Change recs_db/lib/recs_db/cli.ex so `failed/1` gives an answer of the service in the 500s status 3, saying how it failed, and every other answer the status it gives now, until the test passes, for `IO-178 §3: Exit statuses and streams of recs-db`.
3. Run recs_db's whole test suite and see it pass, for `BR-241: Work is reported done only on checks run after its last change`.
