---
carried-out: false
---
1. Write a failing test in recs_db/test/recs_db/cli_test.exs that check form, propose and revise, given a file recs-db refuses for its form, end with status 1 and write the reply on standard output and nothing on standard error, for `IO-147: Exit statuses and streams of recs-db`, where a proposal refused by recs-db for its file's form is an answer of no, and `UI-101: The reply recs-db gives when it refuses a file`.
2. Write a failing test that a file recs-db cannot read still ends with status 2, on standard error, for `IO-147: Exit statuses and streams of recs-db`, where a file it cannot read is a call made wrongly.
3. Change recs_db/lib/recs_db/cli.ex so the refusal of a file's form gives status 1 and a file not read gives status 2, until both tests pass, for `IO-147: Exit statuses and streams of recs-db`.
4. Run check form on a file out of its form against the live service, with standard output and standard error each sent away in turn, and see the status and the stream; run recs_db's whole test suite and see it pass, for `BR-241: Work is reported done only on checks run after its last change`.
