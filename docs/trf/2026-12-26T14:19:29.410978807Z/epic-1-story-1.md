---
reviewed: false
---
The tasks of user story 1 of epic-1.md, in order.

1. The four citations of IO-194 are of `IO-195 §program, §platform, §checksum: The files of a release of the recs files`. Files: packaging/build-binary.sh, packaging/build-erlang.sh, packaging/build-release.sh and packaging/test-binary.sh.
2. A pushed tag has GitHub make its release with the three files, and each harness's package is published only once that release is made, in a run started by hand too, for `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` and `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made`. From inferences 369 to 377. Files: .github/workflows/package.yml, CONTRIBUTING.md, README.md and three new entries of docs/knowledge-base/.
