---
reviewed: false
---
The user stories of epic 1 of epics.md, in order: 2 waits for a release that 1 makes.

1. The record keeper pushes a release's tag, and GitHub makes the release with the binaries and publishes each harness's package after it, or says what failed and publishes none, for `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed`, `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made`, `IO-195: The files of a release of the recs files` and `ADR-207 §Decision: Ship the binaries as files of a release on GitHub`. The places of epics.md are brought up to date with it.
2. The record keeper with no agent downloads the two binaries, validates the checksum of each and puts them in place, from what README.md says, for `UC-248 §var 3, §1a, §3a: Download the binaries of recs-db and the service`, `IO-195 §program, §platform, §checksum: The files of a release of the recs files` and `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub`.
