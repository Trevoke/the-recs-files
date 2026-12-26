The reification is brought up to the records standing at 2026-12-26T13:45:58.265138456Z, with the one record TRF-238 brought: `IO-194: The files of a release of the recs files`, which supersedes IO-193 and carries at each section what it carried there, but for `IO-194 §platform: The files of a release of the recs files`, whose machines have libgcc_s.so.1 as well. congruence, at 71a5bf2, holds the code of the two changes before, docs/trf/2026-12-26T02:29:43.558049585Z/ with user story 1 of its epic 2, and docs/trf/2026-12-26T05:27:43.642545171Z/. What remains is the rest of that epic 2, here as epic 1, as the epics are counted anew from 1; the inferences go on from 359.

The places that cite the withdrawn IO-193, with the lines at 71a5bf2; each is of `IO-194: The files of a release of the recs files` now, at the same sections:
- packaging/build-binary.sh: 3, §program, §platform
- packaging/build-erlang.sh: 2, §platform
- packaging/test-binary.sh: 2, §platform
README.md cites no record, and says at 100 and 101, without libgcc_s.so.1, which machines the binaries run on. No row of docs/reification-skills-map.csv names IO-193.

1. Whoever uses the recs files on x86-64 Linux with glibc 2.39 or later and libgcc_s.so.1 downloads the two binaries of a release, validates them and runs them, on a machine that never saw this repository, for `IO-194: The files of a release of the recs files`, `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub` and `UC-248: Download the binaries of recs-db and the service`, its steps for a person with no agent. That the binaries run there is carried out; the places above are brought up to date with it.
   Files: packaging/, README.md, CONTRIBUTING.md and docs/knowledge-base/.
   To publish a release is the record keeper's to say, and no task.

Left for the skills modality, by its own flow: what the two changes before left it.

Epic 1 is broken into its user stories in epic-1.md.
