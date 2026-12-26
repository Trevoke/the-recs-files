---
reviewed: e40a55586069d7b30c2f4efce227db4346eba055
---
The tasks of user story 1 of epic-1.md.

1. The service answers whether a copy, named by its path, holds a record change the records store it writes lacks, or why it cannot be read, by the comparison a start makes, for `UC-257 §8, §8a, §8b, §8c: Agree to a proposal`, `UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks` and `BR-249 §1, §2, §3, §4: Starting the records service loses no record change`. From inferences 425 to 429 and 432. Files: service/lib/recs_service/copy.ex, web.ex and service.ex, and service/test/recs_service/check_copy_test.exs, which is new.
2. recs-db reads `check copy`, finds the copy of the git worktree it is run in, says itself where there is none, and otherwise asks the service and gives the reply, for `UI-150: The reply that says whether the copy holds a record change the records store lacks`, `IO-182 §0, §1, §2: Exit statuses and streams of recs-db` and `IO-179: recs-db's answer under --json`. From inferences 426, 430 and 431. Files: recs_db/lib/recs_db/copy.ex, which is new, cli.ex, main.ex and place.ex, and recs_db/test/recs_db/cli_test.exs and main_test.exs.
