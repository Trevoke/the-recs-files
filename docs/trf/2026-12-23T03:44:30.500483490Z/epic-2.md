---
reviewed: false
---
The user stories of docs/trf/2026-12-23T01:03:13.063853084Z/epic-2.md, with their numbers, what it says before them, and their records and inferences, UC-231 read as `UC-232: Start the records service`. The reification checks of the epic and of each user story stay in that folder.

1. Carried out, reviewed at d2a96b4; its files are there.
2. Carried out, reviewed at 40deff2; its files are there.
3. Carried out, reviewed at fc3e450. As there, and: the record keeper whose service was stopped, interrupted or killed, while it started or after, starts it again with nothing to stop by hand, for `UC-232 §4: Start the records service` and `BR-256 §1, §2, §3, §4: However the service ends, nothing it started still holds its records store`. From inferences 39 and 40. Its tasks are in epic-2-story-3.md, here; task 1's plan is there.
4. Under way. As there, and, in a task before the one by which the copy becomes the records store: a records store that is there is never taken for one with no record change. Where a copy is there to compare, a folder that holds data files that no manifest.json names refuses the start, before Relate has written into it, for `BR-249: Starting the records service loses no record change` and `UI-137: The reply the service gives when a start fails`. From inferences 41, 46 and 47, which give how it is told apart and how the copy becomes the records store. Its tasks are in epic-2-story-4.md, here. No check for another Relate database is built, here or in user story 5: people are assumed to connect to the correct database, as the record keeper ruled (rework.org, 2026-12-23).
5. To come. As there. It replaces a records store that holds no record change only where user story 4 has told it is one. Where RECS_STORE is a link to a folder, that folder can be on another filesystem than the link, and a rename beside the link then fails: its plan settles where the clone is made.
