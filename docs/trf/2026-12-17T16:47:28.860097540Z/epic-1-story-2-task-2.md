---
carried-out: 82e0a20
---
Carried out in the worktree of epic 1, on its branch. The service running on 127.0.0.1:4790 is neither stopped nor restarted for it, nor written to. recs-db is run with none of its standard streams closed or open for reading alone. Each step writes its tests before it changes the code.

1. In recs_db/test/recs_db/, beside the tests of the review file, write a failing test of a proposal that moves edges of records of all ten categories, two of one category with numbers letters would order the other way, given shuffled by the service: the review file's text is asserted whole and exact, its Move entries in the order BC, UL, UC, BR, UI, SG, IO, DD, ADR, PERF and then by number, for `IO-183: A review file` and `DD-63: Identifier`; and a test that a Move of a record whose prefix is F, UW or MSG comes after PERF, from inference 2.
2. Change recs_db/lib/recs_db/proposal_file.ex's identifier_order/1 to that order until the tests pass, citing `DD-63: Identifier`; the service gives the entries and the retirements in that order, and recs-db keeps the order it is given.
3. Look for any other place in recs_db/lib/ that sorts records by their identifiers, and report which record gives its order.
4. Run the whole test suites of recs-db and of the service and see them pass, for `BR-241: Work is reported done only on checks run after its last change`.
