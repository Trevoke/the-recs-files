The reification is brought up to the records standing at 2026-12-26T14:19:29.410978807Z, with the three records TRF-239 brought: `IO-195: The files of a release of the recs files`, which supersedes IO-194 and says the same but for its §program, by which GitHub puts the binaries in the release; `ADR-210: Have GitHub build and make each release when its tag is pushed`; and `ADR-211: Publish each harness's package only once its release is made`. congruence, at bb6466da, holds the code of the changes before, with user story 1 of epic 1 of docs/trf/2026-12-26T13:45:58.265138456Z/. What remains is the rest of that epic, here as epic 1, as the epics are counted anew from 1; the inferences go on from 366.

The places that cite the withdrawn IO-194, with the lines at bb6466da; each is of `IO-195: The files of a release of the recs files` now, at the same sections:
- packaging/build-binary.sh: 3, §program, §platform
- packaging/build-erlang.sh: 2, §platform
- packaging/build-release.sh: 2, §program, §platform, §checksum
- packaging/test-binary.sh: 2, §platform
README.md, CONTRIBUTING.md and docs/knowledge-base/ cite it nowhere, and no row of docs/reification-skills-map.csv names it.

1. The binaries of recs-db and the service are published as files of a release and downloaded: pushing a release's tag has GitHub make the release with them, each harness's package follows it, and a person with no agent downloads both, validates them and puts them in place, for `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed`, `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made`, `IO-195: The files of a release of the recs files`, `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub` and `UC-248: Download the binaries of recs-db and the service`, its steps for a person with no agent. The places above are brought up to date with it.
   Files: .github/workflows/package.yml, packaging/, README.md, CONTRIBUTING.md and docs/knowledge-base/.
   To push a tag is the record keeper's, and no task.

Left for the skills modality, by its own flow: what the changes before left it.

Epic 1 is broken into its user stories in epic-1.md.
