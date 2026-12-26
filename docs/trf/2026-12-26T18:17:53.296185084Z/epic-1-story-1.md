---
reviewed: false
---
The tasks of user story 1 of epic-1.md that go on from tasks 1 and 2 of docs/trf/2026-12-26T17:19:01.966726261Z/epic-1-story-1.md, which are carried out.

3. Where the records store does not answer, the service's check of a copy fails as any other read does, and does not say that the copy cannot be read, for `UI-151: The reply recs-db gives when the service cannot be reached or fails`, `IO-182 §3: Exit statuses and streams of recs-db` and `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks`; and a test's citation of a section no case of it shows is taken out, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. Both are findings of task 1's review. From inferences 433 to 435. Files: service/lib/recs_service/copy.ex and service/test/recs_service/check_copy_test.exs.
4. recs-db says of a service that does not know what it asks that it failed, with exit status 3, whatever the command, and still answers that a record or a proposal is not held with 1, for `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §1, §3: Exit statuses and streams of recs-db`; the citations of UI-146 in the files it changes are of UI-151. From inference 436. Files: recs_db/lib/recs_db/cli.ex, recs_db/test/recs_db/cli_test.exs and main_test.exs.
