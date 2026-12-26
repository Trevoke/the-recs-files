---
reviewed: false
---
The user stories of epic 1 of epics.md, in order: 2 waits for a release that 1 makes.

1. The record keeper pushes a release's tag, and GitHub makes the release with the binaries, a prerelease where the tag has a "-", and publishes each harness's package after it, or says what failed and publishes none; a release that is already there stays as it was made, for `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed`, `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made`, `IO-195: The files of a release of the recs files` and `ADR-207 §Decision: Ship the binaries as files of a release on GitHub`.
2. The record keeper with no agent downloads the two binaries, validates the checksum of each and puts them in place, from what README.md says: user story 2 of docs/trf/2026-12-26T14:19:29.410978807Z/epic-1.md, whose tasks, plan and checks are there, in epic-1-story-2.md, epic-1-story-2-task-1.md and epic-1-story-2-checks.md, and stand as written, from inference 382.
