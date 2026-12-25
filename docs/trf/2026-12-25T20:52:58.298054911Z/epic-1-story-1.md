---
reviewed: 915d2375298625a8257ed39b5a585e00200c95b2
---
The tasks of user story 1 of epic-1.md. The line numbers are those of ee91d68, before any task.

1. A running service that has failed for good to come back to its place ends with status 1, and says why in one line on standard error, for `BR-263 §1, §2, §3, §4: A running service that cannot come back ends, and says why`, `UI-145: The reply a running service gives when it cannot come back`, `UI-145 §1: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back` and `BR-256: However the service ends, nothing it started still holds its records store`. From inferences 230 to 236.
   - service/lib/recs_service/application.ex: the supervisor gives up at a fourth restart within 60 seconds; the application's stop, which runs once every part is stopped, has the service end where the supervisor gave up.
   - service/lib/recs_service/start.ex: keeps the supervisor's last failure and whether it gave up, and says why in the words of a failed start, but for a place that is taken; a relate serve that ended is said with its exit status.
   - service/lib/recs_service/service.ex line 50: a place refused is given as what it is, so each reply has its own words for it.
   - service/test/recs_service/start_test.exs: the test at line 930, of a place another service has by then, asserts the end and its line too; new tests of a records store another relate serve holds, of tries that each take long, and of a relate serve that ended; the test at line 899, of a service that comes back, ends it by SIGTERM and asserts that it says nothing.
2. Each citation of `UC-239: Start the records service` in service/ becomes one of `UC-242: Start the records service`, its sections the same: the 90 that task 1 leaves, in the ten files epics.md names. From inference 236. Comments alone change.
